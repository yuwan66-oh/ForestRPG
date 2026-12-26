"""Additional native checks for windows_eight.py. All inputs and recordings
target the unpacked process in a private, unique profile, never the desktop."""
from run_windows_seven import *
assert VERSION == 8, 'Use tools/windows_eight.py native'
ROUTE = WORK/'mounted/eight_journey'/PROFILE
CASES = ['fresh', 'old5h', 'old6', 'backup6', 'old7', 'backup7',
         'Harbor', 'Ridge', 'Summit', 'hard', 'relay', 'growth', 'ascent', 'fourfold']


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


class MovieMix:
    """The release engine's own stereo mix. Runs even on a muted PC.

    Align UI events to MJPEG packet positions, since the exporter renders at
    a fixed tick rate independent of the machine's wall clock and mixer.
    """
    FPS=30

    def __init__(self, home):
        self.file=home/'fourfold.avi'
        assert home.resolve().is_relative_to(win.QA.resolve()) and not self.file.exists()
        assert shutil.which('ffmpeg') and shutil.which('ffprobe')
        self.offsets={}

    def flags(self):
        return ['--fixed-fps',str(self.FPS),'--write-movie',str(self.file),'--disable-vsync']

    def frames(self, count):
        # Windows can throttle an offscreen window. Count completed
        # interleaved PCM chunks, not seconds spent on the host.
        stop=time.perf_counter()+85.
        chunk=b'01wb'+(48000//self.FPS*4).to_bytes(4,'little')
        with self.file.open('rb') as stream:
            stream.seek(0,2)
            tail=b''
            while count>0:
                if time.perf_counter()>stop:raise TimeoutError('Movie writer stopped advancing')
                time.sleep(.04)
                data=tail+stream.read()
                count-=data.count(chunk)
                tail=data[-7:]

    def mark(self, tag):
        with self.file.open('rb') as f:
            self.offsets[tag]=f.seek(0,2)
        print('movie mark',tag,self.offsets[tag],flush=True)

    def __enter__(self):
        self.mark('start')
        return self

    def __exit__(self, exc, *args):
        if exc is None:self.mark('end')

    def extract(self, folder):
        from bisect import bisect_left
        flags=dict(creationflags=subprocess.CREATE_NO_WINDOW)
        put(folder/'offsets.json',json.dumps(self.offsets,indent=2))
        video=json.loads(subprocess.check_output(['ffprobe','-v','error','-select_streams','v:0',
            '-show_packets','-show_entries','packet=pos,pts_time','-of','json',str(self.file)],**flags))
        frames=video['packets']
        positions=[int(p['pos']) for p in frames]
        assert positions==sorted(positions) and len(positions)>self.FPS*30
        assert all(abs(float(p['pts_time'])-i/self.FPS)<.00001 for i,p in enumerate(frames))
        indices={k:bisect_left(positions,v) for k,v in self.offsets.items()}
        assert list(indices.values())==sorted(set(indices.values()))
        first=indices['start']
        last=indices['end']
        assert first>0 and first<last<=len(positions)
        cuts={k:round((n-first)/self.FPS,5) for k,n in indices.items()}
        samples=48000//self.FPS
        track=folder/'pid.flac'
        subprocess.run(['ffmpeg','-v','error','-xerror','-n','-nostdin','-i',str(self.file),'-map','0:a:0',
            '-af',f'atrim=start_sample={first*samples}:end_sample={last*samples},asetpts=PTS-STARTPTS',
            '-c:a','flac',str(track)],check=True,**flags)
        data,rate=sf.read(track,dtype='float32',always_2d=True)
        assert rate==48000 and np.isfinite(data).all() and data.shape==((last-first)*samples,2)
        proof=dict(method='Windows x64 embedded Movie Maker, stereo before device mute',rate=rate,
            samples=len(data),frames=len(positions),first=first,last=last,frame_rate=self.FPS,
            cues=cuts,discontinuities=[],audio=digest(track),intermediate_size=self.file.stat().st_size)
        put(folder/'pid.json',json.dumps(proof,indent=2))


def verify_tower_audio(folder):
    """Align actual sounds to their input/result events, not arbitrary track peaks."""
    cue=json.loads((folder/'pid.json').read_text('utf8'))
    capture,sr=sf.read(folder/'pid.flac',dtype='float32',always_2d=True)
    assert capture.shape==(cue['samples'],2) and sr==48000
    y=resample_poly(capture.mean(axis=1),1,4)
    marks=cue['cues']
    secs=[round(float(np.std(y[j:j+12000])),7) for j in range(0,len(y)-11999,12000)]
    evidence=dict(rms_1s=secs,drops=cue['discontinuities'],events=[])
    for name,ear,span,pitch in [('eight_summon',.03,.23,1.36),('eight_rise',.05,.35,1.2)]:
        sig,rate=sf.read(STAGE/'assets/audio/journey'/(name+'.wav'),dtype='float32',always_2d=True)
        ratio=Fraction(12000/(rate*pitch)).limit_denominator(32768)
        z=resample_poly(sig.mean(axis=1),ratio.numerator,ratio.denominator)
        z=z[round(ear*12000):round((ear+span)*12000)]
        z-=z.mean()
        for n in range(1,5):
            trigger=f'floor_{n}_turn_1' if name=='eight_summon' else f'won_{n}'
            stamp=marks[trigger]
            a,b=(stamp-.1,stamp+.5) if name=='eight_summon' else (stamp-1.94,stamp-.57)
            p=y[round(a*12000):round((b+span+ear)*12000)]
            dot=correlate(p,z,'valid',method='fft')
            xx=np.r_[0.,np.cumsum(p.astype('float64')**2)]
            norm=np.sqrt(np.maximum((xx[len(z):]-xx[:-len(z)])*np.sum(z*z),.00000001))
            scores=dot/norm
            index=int(np.argmax(scores))
            evidence['events'].append(dict(trigger=trigger,sound=name,cue=stamp,
                onset=round(a+index/12000-ear,4),correlation=round(float(scores[index]),4)))
    put(folder/'events.json',json.dumps(evidence,indent=2))
    print('Voice timing',[(row['trigger'],row['correlation']) for row in evidence['events']])
    assert not evidence['drops'] and min(secs)>.00075,min(secs)
    assert min(e['correlation'] for e in evidence['events'])>=.19,evidence['events']


def check_reopened(home, case):
    """Wait for visible navigation feedback before issuing another command."""
    x=win.user.GetSystemMetrics(76)-1600
    templates=BASE/'mounted/eight_tower_render'
    # Match the same bundled glyphs as the reference captures. The other
    # native startup tests also exercise Windows' regular font selection.
    flags=['--position',f'{x},60','--audio-driver','Dummy','--','--bundled-fonts']
    def expect(name, ref, rect, bound=8.):
        goal=np.asarray(ref.crop(rect).convert('RGB'),dtype='int16')
        start=time.perf_counter()
        while True:
            view=w.frame()
            crop=np.asarray(view.crop(rect).convert('RGB'),dtype='int16')
            error=float(np.abs(crop-goal).mean())
            if error<=bound:
                w.shot(name,view)
                return
            if time.perf_counter()-start>16.:
                w.shot('timeout_'+name,view)
                raise AssertionError((name,error))
            time.sleep(.12)

    with win.Window(case+'_again', EXE, flags=flags, bare=True, home=home) as w:
        w.ready()
        title=w.shot('opening')
        with Image.open(win.E/case/'overworld.png') as field, \
             Image.open(templates/'tower_rank.png') as dial, \
             Image.open(templates/'keeper.png') as bag:
            w.key('enter')
            expect('continued',field,(30,26,275,67))
            time.sleep(.62)
            w.key('y')
            expect('twice',dial,(550,460,746,607))
            w.key('esc')
            expect('back_in_town',field,(30,26,275,67))
            time.sleep(.46)
            w.key('tab')
            expect('restored_pack',bag,(144,94,510,127))
            w.key('left',delay=.47)
            w.key('enter')
            expect('title_saved',title,(127,160,431,266))


def fourfold(home, case):
    """A native replay, watching the real command bar rather than the engine internals.

    The only inputs are the unpacked game's window and a copy of the save made
    by the natural route. Observe each turn, each floor and the next process.
    """
    source=ROUTE/'route8_ascended.cfg'
    backup=digest(source)
    slot=profile(home)/SLOT
    slot.parent.mkdir(parents=True)
    shutil.copy2(source,slot)
    campaign=json.loads((BASE/'mounted/eight_journey/wayfarer.json').read_text('utf8'))
    assert campaign['passed'] and campaign['profile']['best_tower']==[3,3,4,7]
    assert campaign['profile']['ascents']==1 and campaign['album']['coins']==1655
    templates=BASE/'mounted/eight_tower_render'

    def template(number, suffix):
        with Image.open(templates/f'tower_{number}{suffix}.png') as im:
            return np.array(im.convert('RGB'),dtype='int16')

    def same(a, b, area, bound):
        x,y,x2,y2=area
        return np.abs(a[y:y2,x:x2]-b[y:y2,x:x2]).mean()<bound

    def wait_for(name, check, limit=46.0):
        end=time.perf_counter()+limit
        while True:
            picture=w.frame()
            assert picture.size==(1280,720),picture.size
            rgb=np.asarray(picture,dtype='int16')
            if check(rgb):
                return picture,rgb
            if time.perf_counter()>end:
                w.shot('timeout_'+name,picture)
                raise AssertionError('Timed out on '+name)
            time.sleep(.057)

    def bars(rgb):
        return [int((np.abs(rgb[y,82:210]-color).max(axis=-1)<5).sum())
                for y,color in ((624,[85,193,155]),(663,[82,155,222]))]

    def raised(rgb):
        return [bool(rgb[665,1125+41*j,0]>188) for j in range(3)]

    casts=[]
    # Render outside the user's virtual desktop. Only this child receives input.
    x=win.user.GetSystemMetrics(76)-1600
    silent=['--position',f'{x},60','--log-file',str(win.E/case/'game.log')]
    mix=MovieMix(home)
    options=silent+mix.flags()+['--','--bundled-fonts']
    with win.Window(case, EXE, flags=options, bare=True, home=home) as w:
        w.ready()
        w.key('enter',delay=.3)
        mix.frames(56)
        w.key('y')
        dial=templates/'tower_rank.png'
        with Image.open(dial) as reference:
            panel=np.array(reference.convert('RGB'),dtype='int16')
        start,_=wait_for('dial',lambda r:same(r,panel,(88,56,217,101),6.))
        w.shot('start',start)
        w.key('e')
        mix.frames(4)
        with mix as audio:
            w.key('e')
            for level,data in enumerate(campaign['tower'],1):
                hud=template(level,'')
                prize=template(level,'_receipt')
                def available(screen):
                    return (same(screen,hud,(58,520,305,555),8.) and
                            same(screen,hud,(88,25,292,58),7.))
                for _,turn,hp,mp,_,spend,skill,*rest in data['moves']:
                    name=f'floor_{level}_turn_{turn}'
                    wait_for(name,available)
                    mix.frames(10 if turn==1 else 2)
                    image,rgb=wait_for(name,available)
                    w.shot(name,image)
                    lengths=bars(rgb)
                    expected=[round(hp*128/738),round(mp*128/132)]
                    assert max(abs(x-y) for x,y in zip(lengths,expected))<=1,(name,lengths,expected)
                    assert not any(raised(rgb)),(name,raised(rgb))
                    if turn==1:
                        w.key('f')
                        mix.frames(3)
                    for j in range(spend):
                        w.key('e',delay=.07)
                        mix.frames(2)
                    wait_for(name+'_boost',lambda r:available(r) and raised(r)==[i<spend for i in range(3)])
                    key={11:'0',10:'9',1:'2',0:'1'}[skill]
                    audio.mark(name)
                    w.key(key,delay=.02)
                    wait_for(name+'_action',lambda r:not available(r),6.)
                    casts.append(dict(floor=level,turn=turn,key=key,boost=spend,bars=lengths,expected=expected))
                # Only the name and actual victory splits are identical to
                # the first ascent. A repeat awards a different purse.
                receipt,_=wait_for(f'win_{level}',lambda r:same(r,prize,(519,182,759,262),7.)
                                     and same(r,prize,(397,277,882,320),4.))
                w.shot(f'win_{level}',receipt)
                audio.mark(f'won_{level}')
                if level!=4:w.key('r',delay=.5)
            w.key('esc')
            mix.frames(54)
            w.shot('overworld')
        w.key('tab')
        mix.frames(8)
        w.key('left')
        mix.frames(3)
        w.key('enter')
        mix.frames(44)
        w.shot('title_saved')
    assert digest(source)==backup and len(casts)==17
    with Image.open(w.out/'title_saved.png') as saved_title, Image.open(w.out/'overworld.png') as scene:
        compare(scene,saved_title,28.)
    mix.extract(w.out)
    verify_tower_audio(w.out)
    match(case,STAGE/'assets/audio',w.out,[('eight_summon',.03,.23,1.36,.19),
                                         ('eight_rise',.05,.35,1.2,.19)])
    check_reopened(home,case)
    after=slot.read_text('utf8')
    for token in ['"ascents": 2','"best_tower": [3, 3, 4, 7]', '"coins": 1815', '"stars": 196',
                  '"bread": 9', '"dew": 9','"meals": 1','"xp": 7391','"hp": 738','"mp": 132',
                  '"worn": [5, 5]','"slots": ["cinder", "amber"]']:
        assert token in after,token
    count=r'"prism": (\d+)'
    first=int(re.search(count,source.read_text('utf8'))[1])
    assert int(re.search(count,after)[1])==first+2
    assert digest(source)==backup
    put(w.out/'repeat.json',json.dumps(dict(source=backup,restored=digest(slot),moves=casts,
        turns=[3,3,4,7],reward=dict(coins=160,stars=8,prism=2),ascents=2),indent=2))
    # Only our own ephemeral AVI, after validating the FLAC, cues, screenshots
    # and reopened EXE. Never remove historical traces or other QA folders.
    recording=json.loads((w.out/'pid.json').read_text('utf8'))
    if (mix.file.resolve()==home.resolve()/'fourfold.avi' and home.resolve().is_relative_to(win.QA.resolve())
            and not mix.file.is_symlink() and mix.file.stat().st_size==recording['intermediate_size']
            and digest(w.out/'pid.flac')==recording['audio']):
        mix.file.unlink()
        print('Removed temporary movie',recording['intermediate_size'],flush=True)
    print('FOURFOLD PASS',len(casts),'turns, +160 coins, +8 stars, +2 prisms, restored ascents 2')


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
        elif name=='fourfold':fourfold(home,name)
        else:growth(home,name)
        validate_log(home)
        completed.append(name)
        report('native/'+stamp+'/cases.json',dict(passed=completed,exe=meta['sha256']))
    assert digest(EXE)==meta['sha256']
    report('native/'+stamp+'/result.json',dict(cases=cases,exe=meta['sha256'],ok=True))
    print('NATIVE PASS',stamp,flush=True)
