"""Measure FPS printed by the shipping EXE. Run after windows_eight.py mount --full.

Each view gets its own private profile and process. No project, editor, overlay,
frame injection or screenshots are involved while sampling. Keep the window
visible and do not benchmark another instance at the same time.
"""
import argparse
import json
import re
import shutil
import statistics
import time

import pack_seven as pack


def samples(folder):
    """The windowed Godot build may write to stdout and/or its file logger."""
    streams={}
    for key in ('process.log','game.log'):
        p=folder/key
        if not p.is_file():
            continue
        readings=[int(x) for x in re.findall(r'\bFPS:\s*([0-9]+)',p.read_text('utf8',errors='replace'))]
        if readings:
            streams[key]=readings
    assert streams,folder
    if len(streams)>1:
        assert streams['process.log']==streams['game.log'],streams
    return next(iter(streams.values()))


def run():
    parser=argparse.ArgumentParser(description=__doc__)
    parser.add_argument('--candidate',default='')
    parser.add_argument('--pilot',action='store_true',help='one launch to test FPS logging')
    opts=parser.parse_args()
    if not __debug__:
        parser.error('Run with assertions enabled')
    pack.target(8,opts.candidate)
    from native_eight import win,EXE,CHAPTERS,ROUTE,profile,SLOT,validate_log,compare
    pkg=json.loads((pack.BASE/'package.json').read_text('utf8'))
    assert pkg['sha256']==pack.digest(EXE)==pack.digest(pack.DELIVERY/pack.PACKAGE/pack.GAME)
    assert pkg['zip_sha']==pack.digest(pack.DELIVERY/pack.ZIP_NAME)
    fixtures={'town':None,'Harbor':CHAPTERS/'trek7_Harbor.cfg','Ridge':CHAPTERS/'trek7_Ridge.cfg',
              'owl':CHAPTERS/'trek7_Summit.cfg','vault':ROUTE/'route8_ascended.cfg'}
    before={k:pack.digest(v) for k,v in fixtures.items() if v}
    stamp=time.strftime('%m%d_%H%M%S')
    root=pack.BASE/('pilot' if opts.pilot else 'performance')/stamp
    root.mkdir(parents=True)
    win.E=root
    result=dict(exe=pkg['sha256'],sources=before,rows=[])
    # Alternate which quality goes first. Leave the traveler or the command
    # menu idle so that both passes render the same camera and animations.
    tasks=[(site,tier) for i,site in enumerate(fixtures) for tier in ((2,1) if i%2==0 else (1,2))]
    for site,tier in (tasks[:1] if opts.pilot else tasks):
        label=site+'_'+str(tier)
        home=win.QA/('clock_'+stamp)/label
        portable=profile(home)
        assert not home.exists() and home.resolve()==home
        portable.mkdir(parents=True)
        opt=portable/'lantern_options.cfg'
        pack.put(opt,f'[mix]\nmusic=8\nsounds=8\n[view]\nquality={tier}\nmotion=true')
        if fixtures[site]:
            shutil.copy2(fixtures[site],portable/SLOT)
        flags=['--print-fps','--disable-vsync']
        with win.Window(label,EXE,flags=flags,home=home) as w:
            w.ready()
            assert (w.width,w.height)==(1280,720)
            assert win.gui.GetWindowText(w.h)==pack.TITLE
            first=w.shot('title')
            w.key('enter',delay=3.4)
            here=w.shot('map')
            compare(first,here,12.)
            if site=='owl':
                w.key('e',delay=3.9)
                compare(here,w.shot('guardian'),14.)
            if site=='vault':
                w.key('y',delay=.42)
                w.key('e',delay=.34)
                w.key('e',delay=4.)
                compare(here,w.shot('sentinel'),14.)
            time.sleep(1.7)
            assert not win.user.IsIconic(w.h)
            w.shot('warm')
            start=w.now()
            # Keep the final 6 complete one-second intervals of a 9.3 s hold.
            # The start margin absorbs the current interval and image capture.
            while w.now()<start+9.3:
                assert not win.user.IsIconic(w.h) and w.p.poll() is None
                time.sleep(.1)
            end=w.now()
        validate_log(home)
        values=samples(w.out)
        assert 9.25<=end-start<10 and len(values)>=10
        assert all(n>0 for n in values[-6:])
        assert f'quality={tier}' in opt.read_text('utf8')
        row=dict(site=site,quality=tier,start=start,end=end,count=len(values),fps=values[-6:],
                 mean=round(statistics.mean(values[-6:]),2),minimum=min(values[-6:]))
        print('MEASURED',row,flush=True)
        result['rows'].append(row)
        (root/'samples.json').write_text(json.dumps(result,indent=2),'utf8')
    assert all(pack.digest(fixtures[k])==h for k,h in before.items())
    assert pack.digest(EXE)==pkg['sha256']
    assert min(r['minimum'] for r in result['rows'])>=50
    for tier in (2,1):
        values=[n for row in result['rows'] if row['quality']==tier for n in row['fps']]
        if values:
            print('QUALITY',tier,len(values),round(statistics.mean(values),2),min(values),max(values))
    print('WINDOWED PASS',stamp,flush=True)


if __name__=='__main__':run()
