"""Original, real-time chapter montage. Isolated setup happens off camera.
Capture Godot frames and the actual game mix, keep the declared intervals
at 1x with sub-frame audio alignment. All evidence is outside the index.
    python -B checks/ten_movie.py chapter
"""
from __future__ import annotations
import argparse
import json
import re
import shutil
import subprocess
from fractions import Fraction

import numpy as np
from scipy.signal import resample_poly, correlate
import soundfile as sf
from ten import runner
from ten_mix import reference, estimate, verify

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
    runner.protect()
    if runner.mirror() or not (runner.QA/'.godot/uid_cache.bin').exists():
        runner.invoke('import',['--headless','--import'],dest,False)
    args=['--fixed-fps',str(RATE),'--write-movie',str(folder/'chapter.png'),
          '--script','res://checks/ten_movie.gd','--','--movie']
    runner.invoke('take',args,dest,timeout=7200)
    shutil.copy2(runner.QA/'checks/ten/reel.json',dest/'reel.json')
    write(dest/'capture.json',dict(route=runner.digest(ROOT/'checks/ten_movie.gd'),
        band=runner.digest(ROOT/'assets/models/ten_bandstand.glb'),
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
    video=dest/'chapter.mp4'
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
    # Probe a strip in the central portion of the performance. Only Godot
    # supplies the film's soundtrack. Track analysis never feeds the encoder.
    band=reference()
    at=next(clip['at'] for clip in config['clips'] if clip['name']=='music')
    stage=y[round(at*12000):].astype(np.float64)
    balance=estimate(stage,band,2.36,3.42)
    songs={'meadow':(1.,1.8),'ten_pages':(3.7,1.28),'ten_flight':(2.4,1.34)}
    results={s:sound(s,y,12000,period) for s,period in songs.items()}
    proof=dict(seconds=duration,frames=int(v['nb_frames']),rate=RATE,
               width=v['width'],height=v['height'],issues=issues,
               rms=round(float(np.std(y)),4),audio=results,parts=balance,
               bytes=video.stat().st_size,sha256=runner.digest(video))
    write(dest/'proof.json',proof)
    print('VERIFY',proof,flush=True)
    run('ffmpeg','-y','-loglevel','error','-i',video,'-vf',
        'fps=20/'+str(duration)+',scale=340:-1,tile=4x5','-frames:v','1',dest/'screen.jpg')
    assert not issues and proof['rms']>.005
    verify(balance)
    assert min(results[s]['correlation'] for s in songs)>.105
    print('CHAPTER FILM PASS',flush=True)


def encode(dest,folder):
    log=(dest/'take.log').read_text('utf8')
    assert not runner.BAD.search(log) and 'TRAILER PASS' in log
    reel=json.loads((dest/'reel.json').read_text('utf8'))
    cuts=reel['cuts']
    count=sum(end-start for _,start,end in cuts)
    assert count==reel['frames'] and 60*RATE<=count<=90*RATE
    seq=sorted(folder.glob('*.png'))
    begin=re.fullmatch(r'(\D+)(\d+)\.png',seq[0].name)
    offset=int(begin[2])
    assert offset in (0,1)
    assert all(int(f.stem[len(begin[1]):])==i for i,f in enumerate(seq,offset))
    assert all(1<=start<end<len(seq) for _,start,end in cuts)
    assert all(first[2]<=second[1] for first,second in zip(cuts,cuts[1:]))
    mask=folder/(begin[1]+'%0'+str(len(begin[2]))+'d.png')
    wave,=folder.glob('*.wav')
    data,hz=sf.read(wave,dtype='float32',always_2d=True)
    assert data.shape[1]==2 and abs(len(seq)/RATE-len(data)/hz)<.16
    assert hz%RATE==0
    clips=[]
    audio=[]
    running=0
    for i,(name,start,end) in enumerate(cuts):
        # ticks is measured in the SceneTree process callback, 1-based.
        z=data[(start-1)*hz//RATE:(end-1)*hz//RATE].copy()
        head=round(hz*(.145 if not i else .042))
        tail=round(hz*(.46 if i==len(cuts)-1 else .055))
        z[:head]*=np.linspace(0,1,head)[:,None]
        z[-tail:]*=np.linspace(1,0,tail)[:,None]
        clips.append(dict(name=name,at=running/RATE,frames=end-start,in_tick=start,out_tick=end))
        running+=end-start
        audio.append(z)
    joined=folder/'chapters-stereo.flac'
    mix=np.vstack(audio)
    assert len(mix)==count*hz//RATE
    sf.write(joined,mix,hz,subtype='PCM_24')
    select='+'.join(f'between(n,{start-1},{end-2})' for _,start,end in cuts)
    vf=f"select='{select}',setpts=N/({RATE}*TB),scale=in_range=pc:out_range=tv:out_color_matrix=bt709"
    out=dest/'chapter.mp4'
    cmd=['ffmpeg','-n','-hide_banner','-loglevel','warning','-framerate',str(RATE),
         '-start_number',str(offset),'-i',mask,'-i',joined,'-map','0:v:0','-map','1:a:0',
         '-vf',vf,'-color_primaries','bt709','-color_trc','bt709','-colorspace','bt709',
         *CODEC,'-threads','6',out]
    write(dest/'encoding.json',dict(frames=count,clips=clips,raw_rate=hz,cmd=list(map(str,cmd))))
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
