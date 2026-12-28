"""Compare the encoded film against fresh samples from the Win64 archive.

First run tools/windows_ten.py mount --display ten_reprise using the ZIP.
The trailer has staged entrances and only shows selected, unaccelerated
moments. The uninterrupted expedition is checked separately in ten_journey.
"""
import json
from pathlib import Path
import subprocess
import sys

from PIL import Image
import numpy as np
from ten import runner as r


def read(path):
    return json.loads(path.read_text('utf8'))


def compare(root):
    gallery=read(r.RESULTS/'exhibition.json')
    film=r.RESULTS/gallery['film']
    game=root/'ten_reprise_render'
    archive=read(root.parent/'package.json')
    assert r.digest(film/'chapter.mp4')==gallery['video']
    assert r.digest(r.ROOT.parent/'ForestRPG-Win64-10/release'/archive['zip'])==archive['zip_sha']
    live=read(game/'reel.json')
    prior=read(film/'reel.json')
    trace=read(game/'reprise.json')
    assert not trace['live_mural'] and trace['fountain']
    def outline(reel):
        return [(name,b-a) for name,a,b in reel['cuts']]
    assert len(prior['cuts'])==15 and outline(prior)==outline(live),(outline(live),outline(prior))
    assert prior['frames']==live['frames']==4100
    log=(game/'run.log').read_text('utf8')
    assert 'TRAILER PASS' in log and not r.BAD.search(log)
    order={}
    off=0
    for name,n in outline(live):
        order[name]=list(range(off+15,off+n,30))
        off+=n
    frames=trace['frame_ids']
    assert frames==[i for ids in order.values() for i in ids] and len(frames)>=120
    # Compare the full frame in RGB, averaged over 8x8 cells to tolerate
    # H.264 subsampling, particle timing and different local/bundled glyphs.
    # Keep the expression tree shallow on Windows builds of libavutil.
    # Every shot has its own cadence anchored at its 15th frame.
    select='+'.join(f'between(n,{ids[0]},{ids[-1]})*not(mod(n-{ids[0]},30))'
                    for ids in order.values())
    args=['ffmpeg','-v','error','-i',str(film/'chapter.mp4'),'-an','-vf',
          f"select='{select}',scale=160:90:flags=lanczos",'-fps_mode','passthrough',
          '-f','rawvideo','-pix_fmt','rgb24','pipe:1']
    decoded=subprocess.check_output(args,creationflags=r.NO_WINDOW)
    movie=np.frombuffer(decoded,dtype=np.uint8).reshape(len(frames),90,160,3)
    delta={}
    evidence={}
    for fid,pixels in zip(frames,movie):
        photo=game/f'probe_{fid:04d}.png'
        with Image.open(photo) as im:
            assert im.size==(160,90)
            error=np.abs(np.asarray(im.convert('RGB'),dtype=np.float32)-pixels)
        delta[fid]=round(float(error.mean()),4)
        evidence[str(fid)]=r.digest(photo)
    scenes={}
    for name,ids in order.items():
        errors=[delta[i] for i in ids]
        scenes[name]=dict(samples=len(ids),mean=round(float(np.mean(errors)),4),worst=max(errors))
    print('Win64 replay vs film',len(frames),'frames',scenes)
    assert all(s['samples']>=4 and s['mean']<13 and s['worst']<24 for s in scenes.values())
    return dict(published=gallery['video'],exe=archive['sha256'],scenes=scenes,samples=evidence,
                frames=prior['frames'],comparison='mean absolute RGB difference in 160x90 samples, scale 0 to 255')


if __name__=='__main__':
    if len(sys.argv)!=1 or not __debug__:raise SystemExit(__doc__)
    report=compare(r.ROOT.parent/'ForestRPG-Win64-10/evidence/mounted')
    dest=r.RESULTS/'film-replay.json'
    with dest.open('x',encoding='utf8') as output:
        json.dump(report,output,indent=2)
    print('REPLAY PASS',r.digest(dest))
