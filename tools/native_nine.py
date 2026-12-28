"""Black-box checks shared by the seamless-world Windows releases.

All inputs go to the spawned process. Old QA fixtures are copied into private
APPDATA roots. Verify their hashes again after the child exits.
"""
from run_windows_seven import *
assert VERSION in (9,10), 'Select the matching Windows release before testing'
OLD7 = SRC.parent/'ForestRPG-Win64-7/work/mounted/seven_trek/LanternTraveler7'
OLD8 = SRC.parent/'ForestRPG-Win64-8/work/mounted/eight_journey/LanternTraveler8'
FIXTURES = {
    6: SRC.parent/'ForestRPG-Win64-6/work/mounted/trek/LanternTraveler6/trek_ForestTrail.cfg',
    7: OLD7/'trek7_return.cfg',
    8: OLD8/'route8_ascended.cfg'
}
CASES = ('fresh', 'old5h', 'old6', 'backup6', 'old7', 'backup7', 'old8',
         'backup8', 'height', 'run', 'Harbor', 'Ridge', 'Summit', 'hard', 'relay')


def read_scalar(body, key):
    # ConfigFile preserves a new dictionary member assigned with dot syntax
    # as a StringName (&"world_x"). A string key from an old slot has no &.
    values=re.findall(r'^&?"'+re.escape(key)+r'": ([-\d.e+]+),?$', body, re.M)
    assert len(values)==1,(key,values)
    return float(values[0])


def reopen(w):
    w.key('tab', delay=.36)
    w.key('left')
    w.key('enter', delay=2.4)
    w.shot('saved')


def passage(w):
    """Sprint north from a v8 dock checkpoint with real keys, casting and jumping."""
    frames = []
    w.send('shift')
    w.send('w')
    start = time.monotonic()
    pulse = leap = False
    for i in range(80):
        t = time.monotonic()-start
        if t > 2.88:
            break
        if t >= .16 and not pulse:
            w.key('g', hold=.034, delay=.013)
            pulse = True
        if t >= .68 and not leap:
            w.key('space', hold=.06, delay=.006)
            leap = True
        frame = w.frame()
        lum = np.asarray(frame, dtype=float)[::6, ::6, :3]
        frames.append([round(t, 4), round(float(lum.mean()), 2), round(float(lum.std()), 2)])
        if i in [4, 9, 15, 21, 27]:
            w.shot('bridge_%02d'%i, frame)
        time.sleep(.04)
    w.send('w', False)
    w.send('shift', False)
    time.sleep(.63)
    w.shot('bank')
    put(w.out/'passage.json', json.dumps(frames))
    assert pulse and leap and len(frames)>=10
    assert min(x[1] for x in frames)>25 and min(x[2] for x in frames)>10
    w.key('h', delay=.39)
    atlas=w.shot('continental')
    assert 33<np.asarray(atlas)[::8,::8,:3].mean()<91
    w.key('esc')


def migration(home, case):
    stage = int(case[-1]) if case[-1].isdigit() else 8
    chosen = {'height': OLD8/'trek7_Summit.cfg', 'run': OLD8/'trek7_Harbor.cfg'}.get(case, FIXTURES[stage])
    for n in range(6, stage+1):
        box = home/f'LanternTraveler{n}'
        box.mkdir(parents=True)
        src = FIXTURES[n] if n!=stage else chosen
        target = box/SLOT
        if n==stage and case.startswith('backup'):
            put(target, '[adventure]\nversion=26')
            target = box/(SLOT+'.bak')
        shutil.copy2(src, target)
        put(box/'lantern_options.cfg', f'[mix]\nmusic={n}\nsounds=8\n[view]\nquality=1\nmotion=true')
    sources = {p:digest(p) for p in [*FIXTURES.values(), chosen, *home.rglob('*')] if p.is_file()}
    slot = profile(home)/SLOT
    with win.Window(case, EXE, flags=['--','--bundled-fonts'], home=home) as w:
        w.ready()
        w.shot('continue')
        assert digest(slot)==digest(chosen)
        assert digest(profile(home)/'lantern_options.cfg')==digest(box/'lantern_options.cfg')
        w.key('enter', delay=3.71)
        entered(w,'inherited',80)
        if case=='run':
            passage(w)
        else:
            if case=='height':
                w.key('v', delay=2.06)
                w.shot('overlook')
                w.key('v', delay=1.65)
            w.key('h', delay=.35)
            atlas=w.shot('position')
            assert 33<np.asarray(atlas)[::8,::8,:3].mean()<91,case
            w.key('esc')
            w.key('t', delay=.29)
            w.shot('talents')
            w.key('esc')
            w.key('f', delay=.27)
            w.shot('loadout')
            w.key('esc')
        reopen(w)
        dest = w.out
    body = slot.read_text('utf8')
    assert 'version=4' in body and '"growth":' in body and 'inherited' not in body
    original = chosen.read_text('utf8')
    actual = [read_scalar(body, 'world_'+k) for k in 'xyz']
    if case=='run':
        assert '"place": "Main"' in body and abs(actual[0])<.25 and 13<actual[2]<29, actual
        assert abs(actual[1]-1.25)<.06
    else:
        expected = [read_scalar(original, k) for k in 'xyz']
        offset = (88.,5.5,-76.) if case=='height' else (0.,1.25,0.)
        limit = [abs(a-b-c) for a,b,c in zip(actual, expected, offset)]
        assert max(limit)<.045, (actual, expected)
    # G at the northern dock is within range of the first new road light.
    # Account for that exact reward, and verify that reading a second time
    # never pays it again. No other migration should affect the balance.
    if case=='run':
        assert '"road_light_0": true' in body and 'road_light_' not in original
    delta={'coins':9,'stars':1} if case=='run' else {}
    for k in ['hp','mp','coins','level','stars']:
        assert read_scalar(body,k)==read_scalar(original,k)+delta.get(k,0), k
    if stage>=8:
        for token in ['xp','wins','made','worn','slots','nodes','ascents','receipts']:
            row = next(line for line in original.splitlines() if line.startswith('"'+token+'":'))
            assert row in body, (token, row)
    else:
        assert read_scalar(body,'xp')>=3406
        for s in ['"slots": ["moon", "amber"]','"jade": 2','"scale": 2','"crown": 2','"regatta": true']:
            assert s in body, s
    if stage>=9:
        assert '"marks": []' in body and '"edition": 1' in body
        assert max(abs(actual[i]-read_scalar(original,'world_'+k)) for i,k in enumerate('xyz'))<.045
    with win.Window(case+'_again', EXE, bare=True, home=home) as w:
        w.ready()
        w.key('enter',delay=3.55)
        entered(w,'reloaded',80)
        reopen(w)
    after = slot.read_text('utf8')
    for row in body.splitlines():
        if row.startswith(('"xp"', '"coins"', '"wins"', '"receipts"', '"jade"', '"scale"', '"crown"', '"slots"', '"worn"', '"ascents"')):
            assert row in after, (case,'changed on second read',row)
    assert read_scalar(after,'stars')==read_scalar(body,'stars')
    if case=='run':assert '"road_light_0": true' in after
    for n,k in enumerate('xyz'):
        assert abs(read_scalar(after, 'world_'+k)-actual[n])<.046
    assert all(digest(p)==v for p,v in sources.items())
    put(dest/'migration.json', json.dumps(dict(source=chosen.name, sha256=digest(chosen),
        unmodified=True, world=actual, xp=read_scalar(after,'xp'), second_read=True),indent=2))
    print(case, 'v'+str(stage), '->', VERSION, actual, 'PASS',flush=True)


def run(cases, additional=None):
    additional = additional or {}
    meta=json.loads((BASE/'package.json').read_text('utf8'))
    assert digest(EXE)==meta['sha256']==digest(DELIVERY/PACKAGE/GAME)
    assert digest(DELIVERY/ZIP_NAME)==meta['zip_sha']
    stamp=time.strftime('%m%d_%H%M%S')
    win.E=BASE/'native'/stamp
    available=CASES+tuple(additional)
    cases=cases or available
    assert len(cases)==len(set(cases)) and set(cases)<=set(available)
    completed=[]
    for name in cases:
        home=win.QA/stamp/name
        assert not home.exists()
        if name in additional:
            additional[name](home, name)
        elif name=='fresh':
            boot(home)
        elif name in ('old5h','old6','backup6'):
            import_old(home,name)
        elif name in ('Harbor','Ridge','Summit'):
            play(home,name)
        elif name in ('hard','relay'):
            extras(home,name)
        else:
            migration(home,name)
        validate_log(home)
        for f in win.E.glob('*/actions.json'):
            for a in json.loads(f.read_text('utf8')):
                if a[1]=='capture':
                    assert a[3]==[1280,720] and a[4]>15 and a[5]>12,(f,a)
        assert digest(EXE)==meta['sha256']
        completed.append(name)
        report('native/'+stamp+'/result.json',dict(cases=completed,exe=meta['sha256'],ok=len(completed)==len(cases)))
    print('NATIVE PASS',stamp,completed,flush=True)
