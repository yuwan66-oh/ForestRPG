"""Additional native checks for windows_eight.py. All inputs and recordings
target the unpacked process in a private, unique profile, never the desktop."""
from run_windows_seven import *
assert VERSION == 8, 'Use tools/windows_eight.py native'
ROUTE = WORK/'mounted/eight_journey'/PROFILE
CASES = ['fresh', 'old5h', 'old6', 'backup6', 'old7', 'backup7',
         'Harbor', 'Ridge', 'Summit', 'hard', 'relay', 'growth', 'ascent']


def retell(w):
    w.key('tab', delay=.34)
    w.key('left')
    w.key('enter', delay=2.)
    w.shot('title_saved')


def legacy(home, case):
    """An authentic full v7 save takes priority over a genuine v6 save.
    A damaged primary must also fall through to its v7 backup before v6."""
    base = SRC.parent/'ForestRPG-Win64-7/work/mounted/seven_trek/LanternTraveler7'
    fixture = base/'trek7_return.cfg'
    previous = home/'LanternTraveler7'
    previous.mkdir(parents=True)
    earlier = SRC.parent/'ForestRPG-Win64-6/work/mounted/trek/LanternTraveler6/trek_ForestTrail.cfg'
    (home/'LanternTraveler6').mkdir()
    shutil.copy2(earlier, home/'LanternTraveler6'/SLOT)
    origin = previous/SLOT
    if case == 'backup7':
        put(origin, '[adventure]\nversion=26')
        origin = previous/(SLOT+'.bak')
    shutil.copy2(fixture, origin)
    put(previous/'lantern_options.cfg', '[mix]\nmusic=7\nsounds=8\n[view]\nquality=1\nmotion=true')
    evidence = {f:digest(f) for f in [fixture,earlier,*home.rglob('*')] if f.is_file()}
    slot = profile(home)/SLOT
    with win.Window(case, EXE, flags=['--','--bundled-fonts'], home=home) as w:
        w.ready()
        w.shot('continue')
        assert digest(slot) == digest(fixture)
        assert digest(profile(home)/'lantern_options.cfg') == digest(previous/'lantern_options.cfg')
        w.key('enter', delay=2.91)
        w.shot('inherit')
        w.key('t')
        w.shot('credit')
        w.key('esc')
        w.key('f')
        w.key('z')
        w.shot('supplies')
        w.key('z')
        w.key('esc')
        retell(w)
    body = slot.read_text('utf8')
    for tag in ['version=3', '"place": "Main"', '"hp": 212', '"mp": 53',
                '"coins": 942', '"level": 4', '"guild": 3', '"slots": ["moon", "amber"]',
                '"regatta": true', '"cleared": true', '"moth": true', '"owl": true',
                '"jade": 2', '"scale": 2', '"crown": 2', '"made": [1, 1]', '"nodes": []']:
        assert tag in body, (case, tag)
    xp = int(re.search(r'"xp": (\d+)',body)[1])
    assert xp >= 3406 and 'inherited' not in body
    with win.Window(case+'_again', EXE, bare=True, home=home) as w:
        w.ready()
        w.key('enter', delay=3.)
        w.shot('restored')
        retell(w)
    restored = slot.read_text('utf8')
    for row in body.splitlines():
        if row.startswith(('"xp"', '"coins"', '"wins"', '"receipts"', '"jade"', '"scale"', '"crown"', '"slots"')):
            assert row in restored, (case,'credited twice',row)
    assert all(digest(p)==v for p,v in evidence.items())
    print('v7 -> v8', case, xp, 'EXP, two reads no duplication PASS')


def growth(home, case):
    """Carry a recorded natural campaign into the exe. Check both actions
    using the new on-disk save and align the actual process's sound effects."""
    f = ROUTE / ('route8_traveler.cfg' if case=='growth' else 'route8_ascended.cfg')
    assert f.is_file(), 'Run windows_eight.py mount eight_journey first'
    initial = digest(f)
    slot = profile(home)/SLOT
    slot.parent.mkdir(parents=True)
    shutil.copy2(f,slot)
    with win.Window(case, EXE, flags=['--','--bundled-fonts'], home=home) as w:
        w.ready()
        w.shot('title')
        with GameAudio(w,'pid') as audio:
            w.key('enter',delay=3.26)
            here = w.shot('field')
            if case=='growth':
                w.key('t',delay=.35)
                w.key('right')
                tree = w.shot('talents')
                compare(here,tree,12.)
                audio.mark('study')
                w.key('e',delay=.33)
                w.shot('learned')
                w.key('esc')
                w.key('f',delay=.35)
                forge = w.shot('recipe')
                compare(tree,forge,6.)
                audio.mark('forge')
                w.click(945,565,delay=.54)
                w.shot('forged')
                w.key('z',delay=.3)
                w.shot('drops')
                w.key('k',delay=.3)
                w.key('6')
                w.shot('guardian')
                w.key('esc')
                retell(w)
            else:
                w.key('y',delay=.38)
                gate = w.shot('clear')
                compare(here,gate,10.)
                w.key('e')
                w.shot('offer')
                audio.mark('enter')
                w.key('e',delay=3.9)
                battle = w.shot('opponent')
                compare(gate,battle,12.)
                w.key('l')
                w.shot('skills')
                w.key('esc')
                w.key('e')
                w.key('9',delay=.53)
                compare(battle,w.shot('comet'),1.3)
                time.sleep(3.04)
                w.shot('star')
    assert digest(f)==initial
    final = slot.read_text('utf8')
    if case=='growth':
        assert '"made": [4, 3]' in final and '"worn": [4, 3]' in final and '"xp": 5888' in final
        assert '"nodes": [12, 13, 15, 16, 17, 14, 0, 6, 7, 8, 1]' in final
        assert '"coins": 955' in final
        match(case,STAGE/'assets/audio',w.out,[('eight_node',.04,.17,.98,.12),('eight_forge',.05,.28,1.09,.15)])
    else:
        assert '"best_tower": [3, 3, 4, 7]' in final and '"ascents": 1' in final
        assert '"worn": [5, 5]' in final
    print(case, 'CAMPAIGN PASS')


def run(cases):
    meta=json.loads((BASE/'package.json').read_text('utf8'))
    assert digest(EXE)==meta['sha256']==digest(DELIVERY/PACKAGE/GAME)
    assert digest(DELIVERY/ZIP_NAME)==meta['zip_sha']
    stamp=time.strftime('%m%d_%H%M%S')
    win.E=BASE/'native'/stamp
    cases=cases or CASES
    assert len(cases)==len(set(cases)) and set(cases)<=set(CASES)
    completed=[]
    for name in cases:
        home=win.QA/stamp/name
        assert not home.exists()
        if name=='fresh':boot(home)
        elif name in ('old5h','old6','backup6'):import_old(home,name)
        elif name in ('old7','backup7'):legacy(home,name)
        elif name in ('Harbor','Ridge','Summit'):play(home,name)
        elif name in ('hard','relay'):extras(home,name)
        else:growth(home,name)
        validate_log(home)
        completed.append(name)
        report('native/'+stamp+'/cases.json',dict(passed=completed,exe=meta['sha256']))
    assert digest(EXE)==meta['sha256']
    report('native/'+stamp+'/result.json',dict(cases=cases,exe=meta['sha256'],ok=True))
    print('NATIVE PASS',stamp,flush=True)
