"""Native Windows acceptance for a new, isolated unpack of the shipping ZIP.
Only the foreground client owned by each spawned process and its own audio
session are sampled. The developer's real profiles and old test saves stay intact.
"""
from check_pack_six import *
import importlib.util
import time, math
import numpy as np
import soundfile as sf
from scipy.signal import resample_poly, correlate
from fractions import Fraction

sys.path.insert(0,str(OLD/'tools'))
import window as win
win.E=BASE/'native'
win.KEYS['shift']=0x10
def recorder():
    # Adapt the earlier, process-only WASAPI receiver to this verified child.
    # Keep both the basename requirement and an exact extracted-path allowlist.
    text=(OLD/'tools/loopback.py').read_text('utf8')
    old="assert w.exe.parent.name=='提灯旅人 5H' and w.exe.parent.parent in [base/'work/r4/unpacked',base/'release']"
    assert text.count(old)==1
    text=text.replace(old,"assert w.exe.resolve()==Path("+repr(str(EXE.resolve()))+")")
    path=WORK/'native_tools/game_audio.py'
    put(path,text)
    spec=importlib.util.spec_from_file_location('game_audio',path)
    game_audio=importlib.util.module_from_spec(spec)
    spec.loader.exec_module(game_audio)
    return game_audio.GameAudio
def match(name,src,folder,items):
    rec=folder/'pid.flac'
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
    return home/'LanternTraveler6'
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
def boot(home):
    with win.Window('fresh',EXE,bare=True,home=home) as w:
        with recorder()(w,'pid') as audio:
            w.ready()
            time.sleep(3.)
            assert (w.width,w.height)==(1280,720)
            title=w.shot('title')
            audio.mark('start')
            w.key('enter',delay=2.9)
            town=w.shot('town')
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
    assert '"place": "Main"' in saved and '"y":' in saved
    dx=float(re.search(r'"x": ([-\d.e+]+)',saved)[1])-.55
    print('Sprint delta',dx,'m',flush=True)
    assert 2.12<dx<4.46,dx
    match('fresh',STAGE/'assets/audio',dest,[('meadow',1.4,2.,1.,.46),('leap',0,.133,1.,.115),('land_slate',0,.157,.985,.088)])
    with win.Window('resume',EXE,flags=['--','--bundled-fonts'],home=home) as w:
        w.ready()
        w.shot('title')
        w.key('enter',delay=2.7)
        w.shot('continue')
        w.key('tab')
        w.shot('inventory')
        w.key('right')
        w.shot('journal')
    assert abs(float(re.search(r'"x": ([-\d.e+]+)',slot.read_text('utf8'))[1])-.55-dx)<.08
    print('FRESH AND RELAUNCH PASS',flush=True)
def inherited(home):
    source=OLD/'work/profile_complete/LanternTraveler/lantern_trip_v1.cfg'
    copied=home/'LanternTraveler'/source.name
    copied.parent.mkdir(exist_ok=True,parents=True)
    shutil.copy2(source,copied)
    old=digest(source)
    with win.Window('compatible',EXE,flags=['--','--bundled-fonts'],home=home) as w:
        w.ready()
        w.shot('legacy_menu')
        assert digest(profile(home)/source.name)==old
        w.key('enter',delay=2.66)
        w.shot('resumed')
        w.key('tab')
        w.shot('status')
        w.key('m')
        w.shot('survey')
    assert digest(copied)==digest(source)==old
    save=(profile(home)/source.name).read_text('utf8')
    for tag in ['"guardian": true','"verse": true','"hp": 117','"mp": 8','"y":']:assert tag in save,tag
    with win.Window('stag',EXE,flags=['--','--bundled-fonts'],home=home) as w:
        w.ready()
        w.key('down')
        w.key('down')
        w.key('down')
        w.shot('hard')
        w.key('enter',delay=3.16)
        first=w.shot('challenge')
        w.key('e',delay=.09)
        w.shot('bp')
        w.key('1')
        time.sleep(.38)
        compare(first,w.shot('strike'),.88)
        time.sleep(2.21)
        w.shot('roar')
    print('LEGACY AND TRIAL PASS',flush=True)
def chapter(home,area,song):
    save=WORK/'mounted/trek/LanternTraveler6'/('trek_'+area+'.cfg')
    profile(home).mkdir(parents=True,exist_ok=True)
    slot=profile(home)/'lantern_trip_v1.cfg'
    shutil.copy2(save,slot)
    with win.Window(area,EXE,flags=['--','--bundled-fonts'],home=home) as w:
        w.ready()
        with recorder()(w,'pid') as audio:
            audio.mark('continue')
            w.key('enter',delay=3.42)
            w.shot('arrival')
            w.key('m')
            w.shot('region')
            w.key('esc')
            audio.mark('return')
            w.key('back',hold=1.52,delay=1.4)
            w.shot('at_sign')
            w.key('r',delay=.36)
            w.shot('fast_travel')
            w.key('esc')
            time.sleep(.6)
    assert '"place": "'+area+'"' in slot.read_text('utf8')
    match(area,STAGE/'assets/audio',w.out,[(song,.97,1.88,1.,.41)])
    print(area,'NATIVE PASS',flush=True)
if __name__=='__main__':
    meta=json.loads((BASE/'package.json').read_text('utf8'))
    assert digest(EXE)==meta['sha256']
    stamp=time.strftime('%m%d_%H%M%S')
    for test in sys.argv[1:] or ['fresh','legacy','Windward','Tidevault','ForestTrail']:
        home=WORK/'profiles'/stamp/test
        if test=='fresh':boot(home)
        elif test=='legacy':inherited(home)
        else:chapter(home,test,dict(Windward='six_meadowwind',Tidevault='six_nocturne',ForestTrail='dusk')[test])
    assert digest(EXE)==meta['sha256']
    print('NATIVE PASS')
