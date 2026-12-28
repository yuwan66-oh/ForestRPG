"""Read the shipped score at the Godot master bus, without sending sound to
hardware. This additional test cannot certify an operating system output device.
It uses the same score matching thresholds as the native Win64 checks.
"""
import argparse
import json
from pathlib import Path
import re
import shutil
import subprocess
import sys
import tempfile

import numpy as np
import soundfile as sf

ROOT=Path(__file__).resolve().parents[1]
sys.path.insert(0,str(ROOT/'tools'))
import pack_seven as pack
pack.target(10)
import check_pack_seven as probe
from run_windows_seven import match
from ten_mix import mono,reference,estimate,verify

CASES={'library':('ten_archive','thebook.cfg'),
       'concert':('ten_ensemble','company10_ready.cfg'),
       'ray':('ten_ray','ten_end.cfg')}


def dump(f,data):
    with f.open('x',encoding='utf8') as out:
        json.dump(data,out,indent=2,ensure_ascii=False)


def run(key,folder):
    test,filename=CASES[key]
    fixture=pack.WORK/'mounted'/test/pack.PROFILE/filename
    before=pack.digest(fixture)
    folder.mkdir(parents=True,exist_ok=False)
    with tempfile.TemporaryDirectory(dir=pack.WORK,prefix='master-') as tmp:
        path=Path(tmp)
        assert path.parent==pack.WORK and path.resolve()==path
        env=pack.child(path)
        env.update(TEN_AUDIO_FIXTURE=fixture.as_posix(),TEN_LISTEN=key)
        cmd=[str(pack.GODOT),'--main-pack',str(probe.EXE),'--max-fps','60','--audio-driver','Dummy',
             '--script',probe.stub('ten_listen'),'--test-source=res://checks/ten_listen.gd','--','--bundled-fonts']
        log=folder/'run.log'
        with log.open('xb') as f:
            rc=subprocess.run(cmd,env=env,cwd=path,stdout=f,stderr=subprocess.STDOUT,
                              creationflags=subprocess.CREATE_NO_WINDOW,timeout=190).returncode
        text=log.read_text('utf8',errors='replace')
        for p in (path/pack.PROFILE).iterdir():
            if p.suffix in ['.json','.png']:
                shutil.copy2(p,folder/p.name)
        assert before==pack.digest(fixture)
        if rc or re.search('ERROR:|WARNING:|FAILED|leaked at exit',text) or 'LISTEN PASS' not in text:
            raise RuntimeError((rc,text[-1200:]))
        report=json.loads((folder/'inspect.json').read_text('utf8'))
        rate=report['rate']
        assert report['lost']==0 and report['driver']=='Dummy' and report['audio_bus']=='Master'
        audio=np.fromfile(path/pack.PROFILE/'master.f32',dtype='<f4').reshape(-1,2)
        assert audio.shape==(report['frames'],2)
        assert np.isfinite(audio).all() and np.max(np.abs(audio))<.99996
        assert 6<=len(audio)/rate<42
        stream=folder/'master.flac'
        sf.write(stream,resample_for_match(audio,rate),48000,subtype='PCM_24')
        data,hz=sf.read(stream,always_2d=True)
        assert hz==48000 and np.max(np.abs(data))<.99996
        # Make a missing or unexpectedly silent second a hard failure, even
        # if the other seconds still correlate with a short reference cue.
        block=hz//4
        # Check every full quarter-second of actual play from scene arrival.
        # Keep the entire transition including title load time in the FLAC.
        active=data[round(hz*report['cue']['ready']):]
        energy=np.std(active[:len(active)//block*block].reshape(-1,block,2),axis=(1,2))
        assert len(energy)>24 and np.min(energy)>.00075,energy
    print(key,report,flush=True)
    if key=='concert':
        mix=mono(data,hz)
        parts=reference(pack.STAGE/'assets/audio/journey')
        first=estimate(mix,parts,.79,3.31)
        origin=first['onset']
        assert 0<=origin-report['cue']['play']<.75
        checks=[first]
        for event,muted in [('mute',4),('rejoin',None)]:
            start=report['cue'][event]-origin+.76
            checks.append(estimate(mix,parts,start,3.2,muted,origin))
        for s in checks:
            verify(s)
            assert abs(s['onset']-origin)<.029
        dump(folder/'concert.json',checks)
    else:
        templates=[('ten_pages',1.08,2.5,1.,.39)] if key=='library' else [
                   ('ten_flight',1.06,1.65,1.,.31),('ten_stamp',.018,.21,1.,.08)]
        match(key,pack.STAGE/'assets/audio',folder,templates,recording=stream.name)
        cues=json.loads((folder/'matched.json').read_text('utf8'))['assets']
        if key=='ray':
            assert cues['ten_flight']['at'] < report['cue']['dive']
            assert 0<cues['ten_stamp']['at']-report['cue']['delivery']<2.5
    dump(folder/'origin.json',dict(app=pack.digest(probe.EXE),source=before,master=pack.digest(stream),
        monitor=pack.digest(Path(__file__).with_suffix('.gd')),checker=pack.digest(Path(__file__)),
        method='Godot master bus after limiter, Dummy driver, no hardware',quarters=len(energy),lowest_quarter=float(np.min(energy))))


def resample_for_match(audio,rate):
    from scipy.signal import resample_poly
    from fractions import Fraction
    factor=Fraction(48000,rate)
    return resample_poly(audio,factor.numerator,factor.denominator,axis=0)


if __name__=='__main__':
    parser=argparse.ArgumentParser(description=__doc__)
    parser.add_argument('label')
    parser.add_argument('tests',nargs='*')
    opts=parser.parse_args()
    if not __debug__ or not re.fullmatch('[a-z0-9-]+',opts.label) or any(t not in CASES for t in opts.tests):
        parser.error('Provide a fresh lowercase label and optional case names')
    meta=json.loads((pack.BASE/'package.json').read_text('utf8'))
    assert pack.digest(probe.EXE)==meta['sha256']==pack.digest(pack.DELIVERY/pack.PACKAGE/pack.GAME)
    dest=ROOT/'checks/ten'/opts.label
    dest.mkdir(parents=True,exist_ok=False)
    probe.PROBE=dest/'harness'
    probe.PROBE.mkdir()
    todo=['ten_listen']
    seen=set()
    while todo:
        name=todo.pop()
        if name in seen:
            continue
        seen.add(name)
        probe.stub(name)
        src=(ROOT/'checks'/(name+'.gd')).read_text('utf8')
        todo.extend(re.findall(r'res://checks/([a-z0-9_]+)\.gd',src))
    for name in opts.tests or CASES:
        run(name,dest/name)
    assert pack.digest(probe.EXE)==meta['sha256']
    print('INTERNAL MASTER PASS',meta['sha256'])
