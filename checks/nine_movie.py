"""One continuous real Godot take, including its own mixer, with no cuts inside
the shot. A deliberately explicit output directory keeps the raw sequence out
of both the project and Git. Camera and movement controls live in nine_walk.gd.
Requires ffmpeg, ffprobe, numpy, scipy and soundfile.
"""
from __future__ import annotations
import argparse
import json
import math
import os
from pathlib import Path
import re
import shutil
import subprocess
from fractions import Fraction

import numpy as np
from scipy.signal import resample_poly, correlate
import soundfile as sf
from nine import runner

ROOT = runner.ROOT
RATE = 60
CODEC = ['-c:v','libx264','-preset','medium','-crf','16','-pix_fmt','yuv420p',
         '-c:a','aac','-b:a','224k','-movflags','+faststart']


def run(*args, text=True, **kwargs):
    return subprocess.check_output(list(map(str,args)), text=text,
                                   creationflags=runner.NO_WINDOW, **kwargs)


def write(f,obj):
    f.write_text(json.dumps(obj, indent=2, ensure_ascii=False)+'\n','utf8')


def collect(dest, folder):
    if folder.exists() or dest.exists():
        raise FileExistsError('Use a new take name. Capture never overwrites footage.')
    if folder.resolve()!=folder or not folder.resolve().is_relative_to(runner.WORK.resolve()):
        raise ValueError(folder)
    folder.mkdir(parents=True)
    dest.mkdir(parents=True)
    if runner.mirror():
        runner.invoke('import',['--headless','--import'],dest,False)
    args=['--fixed-fps',str(RATE),'--write-movie',str(folder/'travel.png'),
          '--script','res://checks/nine_walk.gd','--','--movie']
    runner.invoke('take',args,dest,timeout=3600)
    shutil.copy2(runner.QA/'checks/nine/hike.json',dest/'hike.json')
    write(dest/'capture.json',dict(route=runner.digest(ROOT/'checks/nine_walk.gd'),
        land=runner.digest(ROOT/'assets/models/nine_land.glb'),
        frames=len(list(folder.glob('*.png'))), bytes=sum(f.stat().st_size for f in folder.iterdir())))


def sound(song, y, hz, interval):
    d=ROOT/'assets/audio/journey'
    f=d/(song+'.ogg')
    if not f.exists():f=d/(song+'.wav')
    samples,rate=sf.read(f, dtype='float32', always_2d=True)
    start=int(interval[0]*rate)
    end=start+int(rate*interval[1])
    frac=Fraction(hz,rate)
    z=resample_poly(samples[start:end].mean(1),frac.numerator,frac.denominator)
    z=z/max(np.linalg.norm(z),1.e-9)
    dot=correlate(y,z,mode='valid',method='fft')
    power=np.r_[0., np.cumsum(y.astype('float64')**2)]
    similarity=dot / np.sqrt(np.maximum(power[len(z):]-power[:-len(z)],1.e-9))
    j=int(np.argmax(similarity))
    return {'offset':round(j/hz,4), 'correlation':round(float(similarity[j]),4)}


def inspect(dest):
    video=dest/'one-take.mp4'
    info=json.loads(run('ffprobe','-loglevel','error','-of','json','-show_streams','-show_format',video))
    write(dest/'streams.json',info)
    v,a=info['streams']
    config=json.loads((dest/'encoding.json').read_text('utf8'))
    assert (v['width'],v['height'],v['codec_name'],a['codec_name'])==(1280,720,'h264','aac')
    assert float(Fraction(v['avg_frame_rate']))==RATE and int(v['nb_frames'])==config['frames']
    duration=float(v['duration'])
    assert 60<=duration<=90 and abs(duration-float(a['duration']))<.035
    assert int(a['channels'])==2
    with (dest/'integrity.log').open('wb') as log:
        run('ffmpeg','-hide_banner','-nostats','-xerror','-i',video,
            '-vf','blackdetect=d=0.015:pic_th=0.98:pix_th=0.08,freezedetect=n=-58dB:d=0.32',
            '-af','silencedetect=n=-48dB:d=0.30,ebur128=peak=true:framelog=verbose','-f','null','-',
            stderr=log)
    body=(dest/'integrity.log').read_text('utf8',errors='replace')
    issues=re.findall(r'.*(?:black_start:|freeze_start:|silence_start:|corrupt|Error while decoding).*',body)
    pcm=run('ffmpeg','-v','error','-i',video,'-vn','-ac','1','-ar','12000','-f','f32le','-',text=False)
    y=np.frombuffer(pcm,dtype='<f4')
    songs=['seven_amber','meadow','dusk','six_meadowwind','six_nocturne','seven_polar']
    results={s:sound(s,y,12000,(3.7,1.6)) for s in songs}
    results['seven_pulse']=sound('seven_pulse',y,12000,(.02,.35))
    proof=dict(seconds=duration,frames=int(v['nb_frames']),rate=RATE,
               width=v['width'],height=v['height'],issues=issues,
               rms=round(float(np.std(y)),4),audio=results,
               bytes=video.stat().st_size,sha256=runner.digest(video))
    write(dest/'proof.json',proof)
    print('VERIFY',proof,flush=True)
    assert not issues and proof['rms']>.005
    assert min(results[s]['correlation'] for s in songs)>.105
    moments=[results[s]['offset'] for s in songs]
    assert moments==sorted(moments)
    assert results['seven_pulse']['correlation']>.06
    print('ONE TAKE PASS')


def encode(dest,folder):
    log=(dest/'take.log').read_text('utf8')
    assert not runner.BAD.search(log) and 'HIKE PASS' in log
    start,end=[int(re.search(r'TAKE_'+k+r' (\d+)',log)[1]) for k in ('IN','OUT')]
    route=json.loads((dest/'hike.json').read_text('utf8'))
    assert start<route['start']<route['end']<end
    assert not any(route[k] for k in ('fades','scene_changes','rescues','warps','fields'))
    seq=sorted(folder.glob('*.png'))
    begin=re.fullmatch(r'(\D+)(\d+)\.png',seq[0].name)
    offset=int(begin[2])
    assert offset in (0,1)
    assert all(int(f.stem[len(begin[1]):])==i for i,f in enumerate(seq,offset))
    assert end<=len(seq) and 60*RATE<=end-start<=90*RATE
    mask=folder/(begin[1]+'%0'+str(len(begin[2]))+'d.png')
    wave,=folder.glob('*.wav')
    audio=sf.info(wave)
    assert audio.channels==2 and abs(len(seq)/RATE-audio.duration)<.16
    low=start-1
    count=end-start
    first=round(low*audio.samplerate/RATE)
    until=round((low+count)*audio.samplerate/RATE)
    band=f'atrim=start_sample={first}:end_sample={until},asetpts=PTS-STARTPTS'
    band+=f',afade=t=in:st=0:d=0.125,afade=t=out:st={count/RATE-.32:.6f}:d=0.32'
    out=dest/'one-take.mp4'
    cmd=['ffmpeg','-n','-hide_banner','-loglevel','warning','-framerate',str(RATE),
         '-start_number',str(low+offset),'-i',mask,'-i',wave,'-map','0:v:0','-map','1:a:0',
         '-frames:v',str(count),'-af',band,*CODEC,'-threads','6',out]
    write(dest/'encoding.json',dict(first=low+offset,frames=count,lead_ticks=route['start']-start,
        shot_ticks=route['ticks'],raw_rate=audio.samplerate,cmd=list(map(str,cmd))))
    with (dest/'encode.log').open('wb') as h:
        run(*cmd,stderr=h)


def main():
    p=argparse.ArgumentParser(description=__doc__)
    p.add_argument('label')
    p.add_argument('--step',choices=['capture','encode','inspect','all'],default='all')
    args=p.parse_args()
    if not __debug__ or not re.fullmatch('[a-z0-9-]+',args.label):
        p.error('Use a new lowercase name and enable assertions')
    dest=runner.RESULTS/args.label
    folder=runner.WORK/('raw-'+args.label)
    if args.step in ('capture','all'):collect(dest,folder)
    if args.step in ('encode','all'):encode(dest,folder)
    if args.step in ('inspect','all'):inspect(dest)


if __name__=='__main__':main()
