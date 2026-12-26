"""Capture only selected full resolution frames, plus the actual 60 Hz game mix.
Use the preflight from python checks/seven.py rehearsal --headless seven_movie.
Movie Maker + ffmpeg are needed here only. Run inside a local developer checkout.
"""
from pathlib import Path
import json
import re
import shutil
import subprocess
import sys
import seven as run

ROOT=run.RESULTS
REEL=run.QA/'checks/seven/reel'
TAKE=ROOT/'cinema'
TIMELINE=ROOT/'rehearsal/feature.json'

def read(p):
    return json.loads(Path(p).read_text('utf8'))

def put(p,doc):
    Path(p).write_text(json.dumps(doc,ensure_ascii=False,indent=2)+'\n',encoding='utf8')

def read_probe(p):
    args=['ffprobe','-v','error','-show_streams','-show_format','-of','json',str(p)]
    return json.loads(subprocess.check_output(args,encoding='utf8',creationflags=run.NO_WINDOW))

def intervals(cues,end):
    from seven_cut import coverage
    clips=[]
    for title,a,b in coverage(cues):
        if not b>a:raise ValueError(title)
        clips.append([max(0,a-62),min(end,b+62)])
    merged=[]
    for a,b in sorted(clips):
        if merged and a<=merged[-1][1]+25:merged[-1][1]=max(b,merged[-1][1])
        else:merged.append([a,b])
    return merged

def verify():
    ref=read(TIMELINE)
    data=read(TAKE/'feature.json')
    log=(TAKE/'record.log').read_text('utf8')
    assert data['movie'] and data['graphics'] and data['full'] and data['progress']==100
    assert not run.BAD.search(log) and 'FEATURE PASS' in log
    assert log.count('lost 0')==2
    frames,total=map(int,re.search(r'Retained RGB (\d+) of (\d+)',log).groups())
    assert 0<=total-data['ticks']<=24
    plan=read(TAKE/'intervals.json')
    assert frames==sum(b-a for a,b in plan)
    drift={k:v-ref['cues'][k] for k,v in data['cues'].items() if v!=ref['cues'][k]}
    assert max([0]+[abs(t) for t in drift.values()])<=4,drift
    meta=read_probe(REEL/'master.mkv')
    assert abs(float(meta['format']['duration'])*60-frames)<1.2
    timer=read_probe(REEL/'timer.avi')
    assert any(x['codec_type']=='audio' for x in timer['streams'])
    result=dict(kept=frames,ticks=data['ticks'],draws=total,cue_offsets=drift,
        rgb=meta['streams'][0]['pix_fmt'],frame_rate=meta['streams'][0]['r_frame_rate'],dropped_samples=0,
        scratch_bytes={p.name:p.stat().st_size for p in REEL.iterdir() if p.is_file()})
    put(TAKE/'capture.json',result)
    print(result)

def movie():
    TAKE.mkdir(parents=True,exist_ok=True)
    assert shutil.which('ffmpeg') and shutil.which('ffprobe')
    run.protect()
    run.mirror()
    REEL.mkdir(parents=True,exist_ok=True)
    if REEL.resolve()!=REEL or any(f.is_file() and f.name!='intervals.json' for f in REEL.iterdir()):
        raise RuntimeError('Use an empty scratch folder for this recording')
    if shutil.disk_usage(REEL).free<16*1024**3:raise RuntimeError('Allow 16 GiB of scratch space')
    ref=read(TIMELINE)
    assert ref['full'] and not ref['movie'] and ref['progress']==100
    spans=intervals(ref['cues'],ref['ticks'])
    for loc in [TAKE,REEL]:put(loc/'intervals.json',spans)
    print('Planned RGB',sum(b-a for a,b in spans),'of',ref['ticks'],'frames',flush=True)
    # The reference AVI supplies the speaker mix for timing calibration.
    # The delivery comes from undownsampled RGB and the two in-game buses.
    project=run.QA/'project.godot'
    try:
        with project.open('a',encoding='utf8') as f:f.write('\n[editor]\nmovie_writer/video_quality=0.19\n')
        args=['--fixed-fps','60','--disable-vsync','--write-movie',str(REEL/'timer.avi'),
              '--script','res://checks/seven_movie.gd']
        run.invoke('record',args,TAKE,timeout=3900)
    finally:
        shutil.copy2(run.ROOT/'project.godot',project)
    for name in ['feature.json','trek.json']:shutil.copy2(run.QA/'checks/seven'/name,TAKE/name)
    verify()

if __name__=='__main__':
    if '--verify' in sys.argv:verify()
    else:movie()
