"""Exercise repeated launches of the extracted EXE with isolated, cold user data.

Run after "windows_eight.py mount --full". Each group includes an unmodified
double-click launch, the repeated challenge profile and two startup capture
timings. No user profile, driver, global audio or other application is touched.
"""
import argparse
import json
import shutil
import time

import numpy as np
import pack_seven as pack


def main():
    parser=argparse.ArgumentParser(description=__doc__)
    parser.add_argument('--candidate',default='')
    parser.add_argument('--rounds',type=int,default=8)
    opts=parser.parse_args()
    if not __debug__ or not 1<=opts.rounds<=30:
        parser.error('Use 1–30 rounds with assertions enabled')
    pack.target(8,opts.candidate)
    from run_windows_seven import win, EXE, SLOT, CHAPTERS, validate_log, profile
    metadata=json.loads((pack.BASE/'package.json').read_text('utf8'))
    assert pack.digest(EXE)==metadata['sha256']==pack.digest(pack.DELIVERY/pack.PACKAGE/pack.GAME)
    assert pack.digest(pack.DELIVERY/pack.ZIP_NAME)==metadata['zip_sha']
    fixture=CHAPTERS/'trek7_return.cfg'
    record=pack.digest(fixture)
    stamp=time.strftime('%m%d_%H%M%S')
    dest=pack.BASE/'startup'/stamp
    dest.mkdir(parents=True)
    win.E=dest
    results=[]
    boxes={}
    # Each pass has the same initial state on disk but no renderer cache
    # belonging to the game. Do not reset a system-level shader cache.
    for cycle in range(opts.rounds):
        for repeated,observe in [(False,False),(True,True),(False,True),(True,False)]:
            key=('unlocked' if repeated else 'fresh')+('_immediate' if observe else '_caption')
            name=f'{cycle+1:02d}_'+key
            home=win.QA/('start_'+stamp)/name
            assert not home.exists() and home.resolve()==home
            slot=profile(home)/SLOT
            if repeated:
                slot.parent.mkdir(parents=True)
                shutil.copy2(fixture,slot)
            result=dict(name=name,repeat=repeated,immediate=observe,ok=False)
            flags=['--','--bundled-fonts'] if repeated else []
            try:
                with win.Window(name,EXE,flags=flags,bare=not repeated,home=home) as w:
                    if not observe:
                        # Match a player's bare launch without requesting an
                        # early PrintWindow before the caption is installed.
                        until=time.monotonic()+30
                        while win.gui.GetWindowText(w.h)!=pack.TITLE:
                            if time.monotonic()>until or w.p.poll() is not None:
                                raise RuntimeError('No live window with the game title',w.p.returncode)
                            time.sleep(.05)
                        time.sleep(.35)
                    w.ready()
                    assert win.gui.GetWindowText(w.h)==pack.TITLE and (w.width,w.height)==(1280,720)
                    result['visible']=w.now()
                    # Same title region with a moving village in the background.
                    title=w.frame()
                    assert title.size==(1280,720)
                    region=title.crop((128,162,428,265))
                    pic=np.asarray(region,dtype=np.int16)
                    assert pic.std()>25.
                    if repeated not in boxes:boxes[repeated]=pic.copy()
                    result['title_error']=round(float(np.abs(pic-boxes[repeated]).mean()),3)
                    assert result['title_error']<8
                    if cycle in (0,opts.rounds-1):w.shot('title',title)
                    region.save(w.out/'logotype.png')
                    result['region']=pack.digest(w.out/'logotype.png')
                    result['pid']=w.p.pid
                validate_log(home)
                assert w.p.returncode==0
                assert not slot.exists() if not repeated else pack.digest(slot)==record
                assert pack.digest(fixture)==record and pack.digest(EXE)==metadata['sha256']
                result['ok']=True
            except Exception as exc:
                result['error']=repr(exc)
                print('STARTUP ERROR',name,exc,flush=True)
            finally:
                results.append(result)
                (dest/'attempts.json').write_text(json.dumps(results,ensure_ascii=False,indent=2),'utf8')
    assert len(results)==4*opts.rounds and all(r['ok'] for r in results)
    checked=dict(exe=metadata['sha256'],save=record,launches=len(results),rounds=opts.rounds,ok=True)
    (dest/'result.json').write_text(json.dumps(checked,indent=2),'utf8')
    print('STARTUP PASS',stamp,checked,flush=True)


if __name__=='__main__':main()
