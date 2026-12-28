"""Exercise the real Win64 game using a new post route and archived saves."""
from native_nine import FIXTURES, migration, run as shared_run, reopen
from run_windows_seven import *

assert VERSION == 10, 'Use windows_ten.py native'
FIXTURES[9] = SRC.parent/'ForestRPG-Win64-9/work/mounted/eight_journey/LanternTraveler9/route8_ascended.cfg'


def post(home, case):
    """Make the first choice with keyboard input, restart and verify persistence."""
    slot = profile(home)/SLOT
    with win.Window(case, EXE, flags=['--', '--bundled-fonts'], home=home) as w:
        w.ready()
        w.key('enter', delay=3.7)
        outside = entered(w, 'departure', 84)
        w.key('l', delay=.36)
        page = w.shot('story')
        compare(outside, page, 13.)
        w.key('enter', delay=.44)
        w.key('s', hold=.44)
        w.key('a', hold=.90, delay=.64)
        w.shot('mailbox')
        for i in range(3):
            w.key('e', delay=2.3)
            w.shot('dialogue_'+str(i))
        w.key('2', delay=.56)
        w.shot('accepted')
        w.key('l', delay=.39)
        w.shot('chapter')
        w.key('b', delay=.29)
        w.shot('reading')
        w.key('l', delay=.26)
        reopen(w)
    before = slot.read_text('utf8')
    for token in ['"letter"', '"promise"', '"ten_boat"', '"edition": 1']:
        assert token in before, token
    validate_log(home)
    with win.Window(case+'_again', EXE, bare=True, home=home) as w:
        w.ready()
        w.key('enter', delay=3.5)
        entered(w, 'player', 84)
        w.key('l', delay=.3)
        w.shot('chapter_again')
        for section in ('people','letters','companions'):
            w.key('d')
            w.shot(section)
        w.key('l', delay=.26)
        reopen(w)
    after=slot.read_text('utf8')
    for row in before.splitlines():
        if row.startswith(('"marks"', '"coins"', '"xp"', '"pin_id"', '"ink"')):
            assert row in after, row
    assert '"ten_boat"' in after and '"promise"' in after
    print('POST, CHOICE AND RELOAD PASS', flush=True)


def closing(home, case):
    fixture=WORK/'mounted/ten_journey'/PROFILE/'journey10_final.cfg'
    assert fixture.is_file(), 'Run mount ten_journey first'
    signature=digest(fixture)
    profile(home).mkdir(parents=True, exist_ok=True)
    slot=profile(home)/SLOT
    shutil.copy2(fixture, slot)
    before=slot.read_text('utf8')
    assert '"postlude"' in before
    with win.Window(case, EXE, flags=['--','--bundled-fonts'], home=home) as w:
        w.ready()
        w.key('enter', delay=3.6)
        entered(w, 'return', 84)
        w.key('l', delay=.38)
        w.shot('postlude')
        for section in ('six','twelve','party'):
            w.key('d')
            w.shot(section)
        w.key('l')
        reopen(w)
    after=slot.read_text('utf8')
    for row in before.splitlines():
        if row.startswith(('"marks"', '"coins"', '"xp"', '"worn"', '"companion"')):
            assert row in after, row
    assert digest(fixture)==signature
    print('POSTLUDE RESTORED',flush=True)


def concert(home, case):
    """Listen to the actual shipping binary, mute the drum, and bring it
    back into the waltz. Capture only this game process, never system audio."""
    from ten_mix import mono, reference, estimate, verify
    fixture=WORK/'mounted/ten_ensemble'/PROFILE/'company10_ready.cfg'
    assert fixture.is_file(), 'Run mount ten_ensemble first'
    signature=digest(fixture)
    profile(home).mkdir(parents=True, exist_ok=True)
    slot=profile(home)/SLOT
    shutil.copy2(fixture,slot)
    with win.Window(case,EXE,flags=['--','--bundled-fonts'],home=home) as w:
        w.ready()
        w.key('enter',delay=3.6)
        entered(w,'arrival',70)
        w.key('l',delay=.51)
        w.shot('letters')
        with GameAudio(w,'pid') as mic:
            time.sleep(.42)
            mic.mark('play')
            w.key('j',delay=4.64)
            w.shot('all_six')
            mic.mark('mute')
            w.key('5',delay=4.63)
            w.shot('no_drum')
            mic.mark('rejoin')
            w.key('5',delay=5.12)
            w.shot('rejoined')
            w.key('l',delay=.86)
        reopen(w)
    data,hz=sf.read(w.out/'pid.flac',always_2d=True)
    assert hz==48000 and np.max(np.abs(data))<.99996
    mix=mono(data,hz)
    parts=reference(STAGE/'assets/audio/journey')
    first=estimate(mix,parts,.79,3.31)
    timing=first['onset']
    report=[first]
    for key,mute in [('mute',4),('rejoin',None)]:
        start=mic.cues[key]-timing+.76
        report.append(estimate(mix,parts,start,3.2,mute,timing))
    put(w.out/'concert.json',json.dumps(report,indent=2))
    print('Measured',report,flush=True)
    for interval in report:
        verify(interval)
        assert abs(interval['onset']-timing)<.029
    assert digest(fixture)==signature
    print('SIX LIVE PARTS, MUTE AND PHASE PASS',flush=True)


def library(home, case):
    """A real high-ledge save must restore both position and the puzzle."""
    fixture=WORK/'mounted/ten_archive'/PROFILE/'thebook.cfg'
    assert fixture.is_file(), 'Run mount ten_archive first'
    signature=digest(fixture)
    profile(home).mkdir(parents=True,exist_ok=True)
    slot=profile(home)/SLOT
    shutil.copy2(fixture,slot)
    before=slot.read_text('utf8')
    assert '"place": "Archive"' in before and '"bound"' in before
    with win.Window(case,EXE,flags=['--','--bundled-fonts'],home=home) as w:
        w.ready()
        with GameAudio(w,'pid') as mic:
            mic.mark('load')
            w.key('enter',delay=3.24)
            high=entered(w,'clock',50)
            w.key('v',delay=1.38)
            gallery=w.shot('gallery')
            compare(high,gallery,13.)
            w.key('v',delay=1.1)
            w.key('l')
            w.key('b',delay=.38)
            page=w.shot('bookmark')
            compare(high,page,17.)
            w.key('c',delay=.4)
            w.shot('colour')
            w.key('l',delay=.74)
            w.shot('lamp')
        reopen(w)
    after=slot.read_text('utf8')
    assert '"place": "Archive"' in after and '"bound"' in after
    assert '"aurora": true' in before and '"aurora": false' in after
    from native_nine import read_scalar
    for axis in 'xyz':
        assert abs(read_scalar(before,axis)-read_scalar(after,axis))<.035
    match(case,STAGE/'assets/audio',w.out,[('ten_pages',1.08,2.5,1.,.39)])
    assert digest(fixture)==signature
    print('LIBRARY CLOCK SAVE AND MUSIC PASS',flush=True)


def ray(home, case):
    fixture=WORK/'mounted/ten_ray'/PROFILE/'ten_end.cfg'
    assert fixture.is_file(), 'Run mount ten_ray first'
    signature=digest(fixture)
    profile(home).mkdir(parents=True,exist_ok=True)
    slot=profile(home)/SLOT
    shutil.copy2(fixture,slot)
    before=slot.read_text('utf8')
    assert '"place": "Ridge"' in before and '"nightwatch"' in before
    with win.Window(case,EXE,flags=['--','--bundled-fonts'],home=home) as w:
        w.ready()
        w.key('enter',delay=3.69)
        peak=entered(w,'summit',70)
        for i in range(3):
            w.key('e',delay=2.23)
            w.shot(f'page{i}')
        with GameAudio(w,'pid') as mic:
            mic.mark('night')
            w.key('1',delay=3.82)
            enemy=entered(w,'folded_sky',40)
            compare(peak,enemy,19.)
            for key,name in [('1','dive'),('3','light'),('1','staff'),('2','fire'),('q','meteor')]:
                mic.mark(name)
                w.key(key,delay=1.29)
                w.shot('hit_'+name)
                time.sleep(2.24)
                w.shot('turn_'+name)
                time.sleep(3.16)
            compare(enemy,w.shot('dawn'),7.)
    match(case,STAGE/'assets/audio',w.out,[('ten_flight',1.06,1.65,1.,.31),
                                          ('ten_stamp',.018,.21,1.,.08)])
    after=slot.read_text('utf8')
    from native_nine import read_scalar
    for token in ['xp','stars','coins']:
        assert read_scalar(after,token)==read_scalar(before,token)
    assert digest(fixture)==signature
    print('NIGHT FLIGHT PASS',flush=True)


def fallback10(home, case):
    """A damaged current test slot must prefer its own backup over an intact
    v9 fixture. Only create throwaway slots inside this case's private home."""
    assert home.resolve().is_relative_to(win.QA.resolve()) and not home.exists()
    good=WORK/'mounted/ten_journey'/PROFILE/'journey10_final.cfg'
    old=FIXTURES[9]
    prior=home/'LanternTraveler9'/SLOT
    prior.parent.mkdir(parents=True)
    shutil.copy2(old,prior)
    assert digest(prior)==digest(old)
    slot=profile(home)/SLOT
    slot.parent.mkdir(parents=True)
    backup=slot.with_suffix('.cfg.bak')
    shutil.copy2(good,backup)
    put(slot,'[adventure]\nversion=99\n')
    assert digest(backup)==digest(good)
    before=good.read_text('utf8')
    protected={file:digest(file) for file in (good,old,prior)}
    assert '"postlude"' in before and '"nightwatch"' in before
    with win.Window(case,EXE,flags=['--','--bundled-fonts'],home=home) as w:
        w.ready()
        w.shot('continue')
        w.key('enter',delay=3.6)
        entered(w,'rescued',70)
        w.key('l', delay=.43)
        w.shot('recovered')
        w.key('l', delay=.3)
        reopen(w)
    after=slot.read_text('utf8')
    assert 'version=4' in after and '"postlude"' in after and '"nightwatch"' in after
    for row in before.splitlines():
        if row.startswith(('"marks"', '"coins"', '"xp"', '"worn"', '"companion"')):
            assert row in after, row
    assert all(digest(p)==signature for p,signature in protected.items())
    report={'fixture':digest(good),'v9':digest(old),'recovered':digest(slot),
            'current_backup':True,'unmodified':True}
    put(w.out/'fallback.json',json.dumps(report,indent=2))
    print('CURRENT BACKUP BEFORE HISTORIC MIGRATION PASS',flush=True)


def run(cases):
    shared_run(cases, {'old9':migration, 'backup9':migration, 'post':post, 'closing':closing, 'concert':concert, 'library':library, 'ray':ray, 'fallback10':fallback10})
