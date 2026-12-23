"""Black-box, cross-archive persistence of the 40/40 playthrough on Windows."""
from run_windows_six import *

def decode(file):
    text=file.read_text('utf8')
    assert text.startswith('[adventure]') and 'version=1' in text and 'dawn=true' in text
    data=text.split('best=',1)[1]
    best,camp=data.split('\ncamp=',1)
    assert json.loads(best)['normal']==7
    return json.loads(camp)

def compare_slot(slot,original):
    now=decode(slot)
    for k in ('flags','bells','hp','mp','medals','bag','opened','place'):
        assert now[k]==original[k],(k,now[k],original[k])
    assert now['pin_place'] not in ('','Main') and now['pin_id']=='chimes',now
    return now

def check():
    expected=json.loads((BASE/'package.json').read_text('utf8'))['sha256']
    companion=WORK/'图册验收'/PACKAGE/GAME
    if not companion.is_file():
        companion=DELIVERY/PACKAGE/GAME
    assert digest(companion)==digest(EXE)==expected
    source=WORK/'mounted/epilogue/LanternTraveler6/final_route.cfg'
    original=decode(source)
    trek=json.loads((OUT/'epilogue/trek.json').read_text('utf8'))
    assert original['flags']==trek['flags'] and original['bells']==trek['bells']
    assert len(trek['key_sites'])==40 and trek['percent']==100 and not trek['debug_resume']
    assert original['flags']['guardian'] and original['flags']['windrunner']
    home=WORK/'profiles'/time.strftime('%m%d_%H%M%S')/'postgame'
    folder=profile(home)
    folder.mkdir(parents=True)
    slot=folder/'lantern_trip_v1.cfg'
    shutil.copy2(source,slot)
    with win.Window('finished',companion,home=home) as w:
        w.ready()
        w.shot('finished')
        w.key('enter',delay=3.)
        w.shot('guardian')
        w.key('m',delay=.36)
        w.shot('forty')
        w.key('c')
        w.key('right')
        w.shot('records')
        w.key('e',delay=.42)
        w.shot('marked')
    first=compare_slot(slot,original)
    with win.Window('marked',EXE,flags=['--','--bundled-fonts'],home=home) as w:
        w.ready()
        w.key('enter',delay=3.)
        time.sleep(.55)
        w.shot('route')
        w.key('m',delay=.34)
        w.shot('forty')
        w.key('c')
        w.shot('scores')
        w.key('esc')
        w.key('tab')
        w.shot('reward')
        w.key('left')
        w.key('enter',delay=2.)
        w.shot('retry_menu')
    second=compare_slot(slot,original)
    assert first['pin_place']==second['pin_place']
    bak=Path(str(slot)+'.bak')
    compare_slot(bak,original)
    restore=home.parent/'backup_fixture'
    profile(restore).mkdir(parents=True)
    restore_slot=profile(restore)/slot.name
    restore_slot.write_text('[adventure]\nversion=0\n','utf8')
    shutil.copy2(bak,Path(str(restore_slot)+'.bak'))
    with win.Window('fallback',companion,home=restore) as w:
        w.ready()
        w.shot('recovered')
        w.key('enter',delay=2.7)
        w.shot('route')
        w.key('m')
        w.shot('forty')
        w.key('esc')
        w.key('tab')
        w.key('left')
        w.key('enter',delay=2.)
    restored=compare_slot(restore_slot,original)
    assert restored['pin_place']==first['pin_place']
    report={'source':digest(source),'exe':expected,'names':[str(companion),str(EXE)],
        'clocks':original['bells'],'flags':len(original['flags']),'guardian':original['flags']['guardian'],
        'percent':trek['percent'],'points':len(trek['key_sites']),'best':7,'marker':first['pin_place'],
        'cross_launch':True,'backup_recovered':True}
    put(BASE/'postgame.json',json.dumps(report,ensure_ascii=False,indent=2))
    print('CROSS-ARCHIVE, 40 LOCATIONS AND FALLBACK PASS',report)
if __name__=='__main__':
    check()
