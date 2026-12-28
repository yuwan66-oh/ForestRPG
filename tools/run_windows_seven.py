"""Native Windows acceptance for a new, isolated unpack of the shipping ZIP.
Only the foreground client owned by each spawned process and its own audio
session are sampled. The developer's real profiles and old test saves stay intact.
"""
from check_pack_seven import *
import time
from win7_probe import window as win
from win7_probe.loopback import GameAudio
import numpy as np
import soundfile as sf
from scipy.signal import resample_poly, correlate
from fractions import Fraction

win.KEYS['shift']=0x10
def match(name,src,folder,items,recording='pid.flac'):
    rec=folder/recording
    data,hz=sf.read(rec,dtype='float32',always_2d=True)
    assert hz==48000 and data.shape[1]==2
    y=resample_poly(data.mean(axis=1),1,4)
    doc={'seconds':round(len(data)/hz,3),'peak':float(np.max(np.abs(data))),
        'rms':float(np.std(data)),'clipping':int(np.count_nonzero(np.abs(data)>=.99996)),'assets':{}}
    assert doc['rms']>.00075 and not doc['clipping']
    for label,offset,length,pitch,threshold in items:
        files=list(src.rglob(label+'.wav'))+list(src.rglob(label+'.ogg'))
        assert len(files)==1,label
        sig,rate=sf.read(files[0],dtype='float32',always_2d=True)
        ratio=Fraction(12000/(rate*pitch)).limit_denominator(32768)
        z=resample_poly(sig.mean(axis=1),ratio.numerator,ratio.denominator)
        z=z[round(offset*12000):round((offset+length)*12000)]
        z-=z.mean()
        dot=correlate(y,z,'valid',method='fft')
        xx=np.r_[0.,np.cumsum(y.astype('float64')**2)]
        norm=np.sqrt(np.maximum(xx[len(z):]-xx[:-len(z)],.00000001)*np.sum(z*z))
        sim=dot/norm
        i=int(np.argmax(sim))
        doc['assets'][label]=dict(at=round(i/12000,3),correlation=round(float(sim[i]),4),minimum=threshold)
        print(name,label,doc['assets'][label],flush=True)
    put(folder/'matched.json',json.dumps(doc,indent=2))
    assert all(d['correlation']>=d['minimum'] for d in doc['assets'].values())
def profile(home):
    return home/PROFILE
def validate_log(home):
    f=profile(home)/'logs/godot.log'
    if f.exists():
        s=f.read_text('utf8',errors='replace')
        assert not re.search('ERROR:|WARNING:|FAILED|leaked at exit|SCRIPT ERROR',s),s[-1100:]
def get_view(w):
    d=profile(w.path)/'views'
    old=set(d.glob('*.png'))
    w.key('p',delay=.45)
    new=set(d.glob('*.png'))-old
    assert len(new)==1
    taken=next(iter(new))
    assert Image.open(taken).size==(1280,720)
    shutil.copy2(taken,w.out/'landscape.png')
def compare(a,b,minimum):
    d=float(np.abs(np.array(a,dtype='float32')-np.array(b,dtype='float32')).mean())
    print('view change',round(d,3))
    assert d>minimum,d
def entered(w,name,minimum=40):
    """Wait out an allowed title/arena transition, never an outdoor crossing.

    Compiling a cold shader cache can keep the screen black beyond a fixed
    delay. Two stable samples followed by a live capture make the recorded
    entry and the very next keypress observably belong to the new scene.
    """
    if VERSION<9:return w.shot(name)
    previous=None
    for _ in range(80):
        image=w.frame()
        pixels=np.asarray(image)[::6,::6,:3]
        level=float(pixels.mean())
        if previous is not None and level>minimum and pixels.std()>23 and abs(level-previous)<3:
            time.sleep(.32)
            shot=w.shot(name)
            assert np.asarray(shot)[::6,::6,:3].mean()>minimum,name
            return shot
        previous=level
        time.sleep(.14)
    raise RuntimeError('Scene never settled '+name)

def boot(home):
    with win.Window('fresh',EXE,bare=True,home=home) as w:
        with GameAudio(w,'pid') as audio:
            w.ready()
            time.sleep(3.)
            assert (w.width,w.height)==(1280,720)
            title=w.shot('title')
            audio.mark('start')
            w.key('enter',delay=2.9)
            town=entered(w,'town',95)
            compare(title,town,14.)
            audio.mark('jump')
            w.send('space',True)
            time.sleep(.31)
            air=w.shot('jump')
            w.send('space',False)
            compare(town.crop((510,196,770,483)),air.crop((510,196,770,483)),9.)
            time.sleep(.62)
            w.key('v',delay=1.01)
            w.shot('view')
            get_view(w)
            w.key('v',delay=.93)
            w.key('m',delay=.26)
            atlas=w.shot('atlas')
            compare(town,atlas,21.)
            w.key('c')
            w.shot('course')
            w.key('esc')
            w.send('shift')
            w.key('d',hold=.48,delay=.04)
            w.send('shift',False)
            time.sleep(.34)
            w.key('tab',delay=.31)
            w.shot('bag')
            w.key('left')
            w.key('enter',delay=1.94)
            w.shot('title_saved')
        validate_log(home)
        dest=w.out
    slot=profile(home)/'lantern_trip_v1.cfg'
    saved=slot.read_text('utf8')
    assert f'version={SCHEMA}' in saved and '"place": "Main"' in saved and '"y":' in saved
    dx=float(re.search(r'"x": ([-\d.e+]+)',saved)[1])-.55
    print('Sprint delta',dx,'m',flush=True)
    assert 2.12<dx<4.46,dx
    match('fresh',STAGE/'assets/audio',dest,[('meadow',1.4,2.,1.,.46),('leap',0,.133,1.,.115),('land_slate',0,.157,.985,.088)])
    with win.Window('resume',EXE,flags=['--','--bundled-fonts'],home=home) as w:
        w.ready()
        w.shot('title')
        w.key('enter',delay=2.7)
        entered(w,'continue',95)
        w.key('tab')
        w.shot('inventory')
        w.key('right')
        w.shot('journal')
    assert abs(float(re.search(r'"x": ([-\d.e+]+)',slot.read_text('utf8'))[1])-.55-dx)<.08
    print('FRESH AND RELAUNCH PASS',flush=True)

SLOT='lantern_trip_v1.cfg'
CHAPTERS=WORK/'mounted/seven_trek'/PROFILE

def import_old(home,case):
    """Use genuine playtest profiles from the previous Windows packs, never %APPDATA%."""
    earlier=SRC.parent/'ForestRPG-Win64-6/work/mounted/trek/LanternTraveler6/trek_ForestTrail.cfg'
    first=OLD/'work/profile_complete/LanternTraveler'/SLOT
    fixture=first if case=='old5h' else earlier
    previous=home/('LanternTraveler' if case=='old5h' else 'LanternTraveler6')
    previous.mkdir(parents=True)
    target=previous/SLOT
    if case=='backup6':
        put(target,'[adventure]\nversion=24\n')
        target=target.with_suffix('.cfg.bak')
    shutil.copy2(fixture,target)
    config='[mix]\nmusic=7\nsounds=9\n[view]\nquality=1\nmotion=true\n'
    put(previous/'lantern_options.cfg',config)
    if case=='old6':
        (home/'LanternTraveler').mkdir()
        shutil.copy2(first,home/'LanternTraveler'/SLOT)
    evidence={f:digest(f) for f in home.rglob('*') if f.is_file()}
    slot=profile(home)/SLOT
    with win.Window(case,EXE,flags=['--','--bundled-fonts'],home=home) as w:
        w.ready()
        w.shot('before')
        assert digest(slot)==digest(fixture)
        assert digest(profile(home)/'lantern_options.cfg')==digest(previous/'lantern_options.cfg')
        w.key('enter',delay=3.1)
        entered(w,'legacy')
        w.key('h')
        w.shot('atlas')
        w.key('esc')
        w.key('b')
        w.shot('gear')
        w.key('esc')
        w.key('tab')
        w.key('left')
        w.key('enter',delay=2.0)
    saved=slot.read_text('utf8')
    tags=['"guardian": true','"verse": true','"hp": 117','"mp": 8'] if case=='old5h' else [
        '"place": "ForestTrail"','"hp": 118','"mp": 4','"moth": true','"orrery": true','"Windward": 240']
    for item in [f'version={SCHEMA}','"y":','"kit":']+tags:assert item in saved,(case,item)
    if case=='old6':
        migrated=digest(slot)
        with win.Window('kept'+str(VERSION),EXE,bare=True,home=home) as w:
            w.ready()
            w.shot('resume')
            assert digest(slot)==migrated
    assert all(digest(p)==v for p,v in evidence.items())
    print(case,'LEGACY PASS')

def play(home,area):
    profile(home).mkdir(parents=True,exist_ok=True)
    fixture=CHAPTERS/('trek7_'+area+'.cfg')
    assert fixture.is_file(),'Run check_pack_seven.py seven_trek first'
    slot=profile(home)/SLOT
    shutil.copy2(fixture,slot)
    with win.Window(area,EXE,flags=['--','--bundled-fonts'],home=home) as w:
        w.ready()
        with GameAudio(w,'pid') as audio:
            audio.mark('continue')
            front=w.shot('title')
            w.key('enter',delay=3.3)
            here=entered(w,'arrival')
            compare(front,here,12.)
            audio.mark('pulse')
            w.key('g',delay=.17)
            w.shot('wave')
            time.sleep(.58)
            if area=='Summit':
                audio.mark('boss')
                w.key('e',delay=3.85)
                owl=entered(w,'guardian')
                compare(here,owl,14.)
                w.key('7',delay=.51)
                w.shot('lightning')
                time.sleep(2.85)
                compare(owl,w.shot('chime'),.55)
            else:
                w.key('h',delay=.35)
                w.shot('world')
                w.key('esc')
                w.key('j')
                w.shot('journal')
                w.key('j')
                w.key('b')
                w.shot('gear')
                w.key('esc')
                audio.mark('return')
                w.key('back',hold=1.55,delay=1.6)
                w.shot('signpost')
                w.key('r',delay=.32)
                w.shot('travel')
                w.key('esc')
                time.sleep(.48)
    assert '"place": "'+('Ridge' if area=='Summit' else area)+'"' in slot.read_text('utf8')
    song='seven_amber' if area=='Harbor' else 'seven_polar'
    samples=[(song,.97,1.72,1.,.34),('seven_pulse',.018,.37,1.,.12)]
    if area=='Summit':samples.append(('seven_hours',1.02,2.,1.,.30))
    match(area,STAGE/'assets/audio',w.out,samples)
    print(area,'NATIVE PASS',flush=True)

def extras(home,mode):
    profile(home).mkdir(parents=True)
    original=CHAPTERS/'trek7_return.cfg'
    slot=profile(home)/SLOT
    shutil.copy2(original,slot)
    with win.Window(mode,EXE,flags=['--','--bundled-fonts'],home=home) as w:
        w.ready()
        w.shot('unlocked')
        for i in range(3 if mode=='hard' else 4):w.key('down')
        w.shot('choice')
        if mode=='relay':
            w.key('enter')
            w.key('right')
            w.shot('presets')
        w.key('enter',delay=3.04)
        start=entered(w,'fight',22)
        w.key('e',delay=.09)
        w.shot('boost')
        w.key('1',delay=.27)
        compare(start,w.shot('strike'),.88)
        time.sleep(2.1)
        w.shot('reply')
    assert digest(slot)==digest(original)
    print(mode,'CHALLENGE PASS')

if __name__=='__main__':
    meta=json.loads((BASE/'package.json').read_text('utf8'))
    assert digest(EXE)==meta['sha256']
    stamp=time.strftime('%m%d_%H%M%S')
    win.E=BASE/'native'/stamp
    cases=sys.argv[1:] or ['fresh','Harbor','Ridge','Summit','hard','relay']
    for name in cases:
        home=win.QA/stamp/name
        if name=='fresh':boot(home)
        elif name in ['old5h','old6','backup6']:import_old(home,name)
        elif name in ['Harbor','Ridge','Summit']:play(home,name)
        elif name in ['hard','relay']:extras(home,name)
        else:raise ValueError(name)
        validate_log(home)
    assert digest(EXE)==meta['sha256']
    report('native/'+stamp+'/result.json',dict(cases=cases,exe=meta['sha256'],ok=True))
    print('NATIVE PASS',stamp,flush=True)
