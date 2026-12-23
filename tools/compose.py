"""Original looping scores and Foley for Lantern Traveller. No sample library.
Render with Python 3, NumPy, SciPy, SoundFile and FFmpeg. Note tails wrap on
the exact bar boundary. Both combat tracks share one transport and arrangement.
"""
from pathlib import Path
import json, subprocess
import numpy as np
from scipy import signal
import soundfile as sf

BASE = Path(__file__).resolve().parents[1]
OUT = BASE/'assets/audio/journey'
OUT.mkdir(parents=True, exist_ok=True)
QA = BASE/'checks/journey'
QA.mkdir(parents=True, exist_ok=True)
SR=32000
TAU=2*np.pi
rng=np.random.default_rng(92827)
report={}
master_sink=None
def noise(n,hz,hi=None):
    cutoff=hz if hi is None else (hz,hi)
    kind='lowpass' if hi is None else 'bandpass'
    x=signal.sosfilt(signal.butter(2,cutoff,kind,fs=SR,output='sos'),rng.normal(size=n))
    return x/(np.std(x)+1.e-8)

def note(t0,dur,midi,voice,level,pan=.0):
    """Pitch in semitones, time in beats. Attacks have independent articulation."""
    f=440*2**((midi-69)/12)
    secs=beat*dur
    release={'harp':1.4,'glass':2.6,'bow':.37,'flute':.14,'horn':.2,'viol':.17,'air':1.1,'pluck':.32}.get(voice,.08)
    t=np.arange(round(SR*(secs+release)))/SR
    a=t*f*TAU
    tail=np.maximum(0,t-secs)/release
    env=(1-np.minimum(1,tail))**2
    if voice in ('flute','horn','air'):
        delayed=1-np.exp(-4*t)
        p=a+delayed*.0026*f/5.1*np.sin(TAU*5.1*t)+.22*np.exp(-26*t)
        if voice=='flute':
            x=np.sin(p)+.213*np.sin(2*p+.25)+.089*np.sin(3*p+.1)+.044*np.sin(4*p)
            x+=noise(len(t),1600,5800)*(.012+.078*np.exp(-35*t))
            x*=np.minimum(1,t/.053)*(1+.026*np.sin(t*31)+.038*np.sin(t*8.4))
        elif voice=='horn':
            x=sum((1.0/k**1.46)*np.sin(p*k+.02*k) for k in range(1,8))
            x*=np.minimum(1,t/.082)*(1-.16*np.exp(-t/.14))
        else:
            x=(np.sin(p)+.6*np.sin(p*1.004)+.32*np.sin(p*2.001)+.16*np.sin(p*3.001))*.61
            x*=np.minimum(1,t/.42)
    elif voice in ('bow','viol'):
        x=0
        for detune,weight in [(-.006,.44),(.001,.56),(.005,.39)]:
            p=a*(1+detune)+rng.uniform(-2,2)+.05*np.sin(t*rng.uniform(26,34))
            x+=weight*sum(np.sin(k*p+.7*k)*k**-1.25 for k in range(1,9))
        x*=np.minimum(1,t/(.23 if voice=='bow' else .026))
        x*=.77+.23*np.exp(-t*6)
        if voice=='viol': x*=np.exp(-t*2.8)
    elif voice=='glass':
        x=sum(np.sin(a*k)*np.exp(-t*s)*v for k,s,v in [(1,1.44,1),(.998,1.94,.22),(2,2.35,.32),(3.016,3,.13),(5.42,5,.072),(6.8,12,.035)])
        x*=np.minimum(1,t/.007)
    else:
        x=sum(v*np.sin(a*k*(1+.000054*k*k))*np.exp(-t*(1.2+.003*f+.6*k)) for k,v in enumerate([0,1,.42,.24,.09,.13,.028,.04],0))
        x+=.034*noise(len(t),1800,6400)*np.exp(-t*64)
        x+=.29*np.sin(a*.998)*np.exp(-t*2.3)
        x*=np.minimum(1,t/.004)
        if voice=='pluck':x*=np.exp(-t*4)
    mix(t0,x*env,level,pan)

def mix(at,x,level,pan):
    start=round(at*beat*SR)%len(track)
    amp=level*np.sqrt(np.array([1-pan,1+pan]))*.707
    data=x[:,None]*amp[None,:]
    n=min(len(x),len(track)-start)
    track[start:start+n]+=data[:n]
    if n<len(x):track[:len(x)-n]+=data[n:]

def drums(at,kind,power,pan=0):
    t=np.arange(int(SR*{'low':1.23,'taiko':.88,'snare':.35,'crash':1.72,'hat':.15}[kind]))/SR
    if kind in ['low','taiko']:
        f=47.2 if kind=='low' else 85
        p=TAU*(f*t+.98*(1-np.exp(-t*49)))
        x=(np.sin(p)+.42*np.sin(p*1.53)+.22*np.sin(p*2.04))*np.exp(-t*(5.7 if kind=='low' else 8.9))
        x+=noise(len(t),170,2450)*np.exp(-37*t)*.58
    elif kind=='snare':
        x=(.49*np.sin(TAU*t*181)+.33*np.sin(TAU*t*232)+noise(len(t),820,7600))*np.exp(-20*t)
    else:
        x=noise(len(t),4250,12000)*np.exp(-(3.8 if kind=='crash' else 38)*t)
    mix(at,x*np.minimum(1,t*560)*np.minimum(1,(t[-1]-t)*32),power,pan)

def begin(bpm,beats):
    global track,beat
    beat=60/bpm
    track=np.zeros((round(SR*beats*beat),2))

def master(name,wet,volume=.125):
    # Two diffuse rooms with independently panned, decaying early reflections.
    dry=track.copy()
    for ch in range(2):
        t=np.arange(int(2.78*SR))/SR
        ir=noise(len(t),320,7200)*np.exp(-t*3.47)
        ir[:int(SR*.036)]=0
        ir/=np.linalg.norm(ir)
        for delay,strength in [(.041,.53),(.057,.43),(.091,.27),(.133,.18)]:
            ir[round((delay+ch*.006)*SR)]+=strength
        rev=signal.oaconvolve(.7*dry[:,ch]+.3*dry[:,1-ch],ir)
        track[:,ch]+=rev[:len(track)]*wet
        track[:len(ir)-1,ch]+=rev[len(track):]*wet
    # Compress over 60 ms windows without changing the release at loop seams.
    from scipy.ndimage import uniform_filter1d
    level=np.sqrt(np.maximum(uniform_filter1d(np.mean(track**2,axis=1),round(.060*SR),mode='wrap'),1.e-10))
    smooth=uniform_filter1d(level,round(.25*SR),mode='wrap')
    track[:]/=np.maximum(smooth/np.mean(level),1)[:,None]**.52
    merged=.865*np.tanh(track/np.std(track)*volume/.865)
    # A lossless listening edition can tap the same original mix before the
    # game encodes its loop. This never opens the imported audio for writing.
    if master_sink is not None:
        master_sink(name,merged)
        return
    subprocess.run(['ffmpeg','-v','error','-y','-f','f32le','-ar',str(SR),'-ac','2',
                    '-i','pipe:0','-c:a','libvorbis','-q:a','6',str(OUT/(name+'.ogg'))],
                   input=merged.astype('<f4').tobytes(),check=True)
    y,rate=sf.read(OUT/(name+'.ogg'))
    assert len(y)==len(track) and rate==SR and abs(y).max()<.99
    seam=np.max(abs(y[0]-y[-1]))
    rms=20*np.log10(np.std(y))
    assert seam<max(.022,np.percentile(np.abs(np.diff(y,axis=0)),99.999))
    report[name]=dict(seconds=len(y)/rate,frames=len(y),rate=rate,channels=2,rms_db=round(rms,2),peak_db=round(20*np.log10(abs(y).max()),2),loop_boundary=round(float(seam),5))
    print(name,report[name],flush=True)

def phrase(start,notes,voice,volume,pan,gate=.91):
    t=start
    for item in notes:
        key,duration=item
        if key:
            note(t,duration*gate,key,voice,volume*rng.uniform(.88,1.06),pan)
        t+=duration
    return t-start

def village():
    # G major. A two-beat pickup at each cadence, an answering flute in the B.
    begin(90,32*3)
    chords=[(43,55,59,62,69),(38,54,57,62,64),(40,55,59,64,67),(35,54,59,62,66),
            (36,52,55,60,64),(43,50,55,59,62),(33,52,57,60,64),(38,54,57,62,69),
            (43,55,59,62,67),(47,54,59,62,69),(36,55,60,64,67),(38,54,57,62,69),
            (40,55,59,64,67),(36,52,55,60,64),(38,54,57,62,66),(43,55,59,62,69)]
    A=[[(71,1),(74,.5),(76,.5),(74,1)],[(69,2),(0,.5),(66,.5)],[(67,1.5),(71,.5),(76,1)],[(74,2.5),(0,.5)],
       [(72,1),(76,.5),(79,.5),(76,1)],[(71,1.5),(69,.5),(67,1)],[(64,1),(67,1),(69,1)],[(69,1.5),(0,.5),(66,.5),(69,.5)],
       [(71,1),(74,1),(79,1)],[(78,1.5),(74,.5),(71,1)],[(76,1),(74,.5),(72,.5),(71,.5),(72,.5)],[(69,2),(0,1)],
       [(67,.5),(69,.5),(71,1),(74,1)],[(72,1.5),(71,.5),(67,1)],[(69,.75),(71,.25),(69,1),(66,1)],[(67,2.5),(0,.5)]]
    B=[[(74,1),(79,1.5),(78,.5)],[(76,1),(74,.5),(69,.5),(66,1)],[(67,1),(71,1),(76,1)],[(78,2),(0,1)],
       [(76,1.5),(79,.5),(76,.5),(72,.5)],[(74,1),(71,1),(67,1)],[(69,1.5),(72,.5),(76,1)],[(74,2),(69,.5),(66,.5)]]
    for m in range(32):
        s=m*3
        c=chords[m%16]
        arp=[0,2,3,4,3,1] if m%2==0 else [0,1,2,3,4,2]
        for j,k in enumerate(arp):
            note(s+j*.5+(.014 if j%2 else 0),1.3,c[k],'harp',[.41,.19,.25,.24,.17,.17][j],-.34)
        for j,key in enumerate(c[1:4]):
            note(s+.04*j,2.86,key,'bow',.057,(j-1)*.63)
        if m>=8 or m%4==3:note(s,2.38,c[0],'air',.164,.2)
        part=B[m-16] if 16<=m<24 else A[m%16]
        assert phrase(s,part,'flute',.26,.13)==3
        if m in [3,7,11,15,19,23,27,31]:
            note(s+1.53,1.2,c[3]+12,'glass',.098,.49)
            note(s+2.05,.94,c[2]+12,'harp',.16,.42)
        if m>=16:
            note(s+.52,1.1,c[2],'horn',.095,-.31)
            note(s+2,1.0,c[3],'horn',.088,-.36)
            if m%4!=3: drums(s+2.51,'hat',.018,.64)
    master('meadow',.236,.105)

def mist():
    # Dorian pedal and distant bell calls. A whole breath between replies.
    begin(64,24*4)
    changes=[(38,50,57,60,64),(38,53,57,62,65),(36,48,55,60,64),(43,50,55,59,62),
             (33,48,52,55,60),(41,53,57,60,64),(36,52,55,60,67),(38,50,57,60,64)]
    calls=[[(74,1.5),(76,.5),(77,1),(0,1)],[(69,2),(0,2)],[(0,1),(67,1),(72,2)],[(71,3),(0,1)],
           [(0,2),(64,1),(67,1)],[(69,1.5),(72,.5),(76,1),(0,1)],[(74,1),(72,1),(67,1),(0,1)],[(69,3.5),(0,.5)]]
    for m in range(24):
        c=changes[m%8]
        s=m*4
        for j,key in enumerate(c):
            note(s+j*.075,3.91,key,'air',.17 if j==0 else .068,(j-2)*.31)
        note(s+1.3,2.4,c[2]+12,'glass',.095,.46)
        if m%2==0:note(s+3.075,1.5,c[4]+12,'glass',.087,-.52)
        if m%8 in (2,5,7):
            for j in range(4): note(s+2+j*.38,.83,c[j+1],'harp',.126,-.37)
        if m>=8 or m%4 in (0,1):
            phrase(s,calls[m%8],'flute' if 8<=m<16 else 'air',.163,-.24,.85)
        if m>=16:
            note(s,3.8,c[0]-12 if c[0]>39 else c[0],'bow',.086,.02)
            note(s+2,1.7,c[4],'flute',.091,.29)
    master('dusk',.41,.082)
def battle(climax=False):
    begin(128,32*4)
    progression=[(38,50,53,57,62),(34,46,53,58,62),(41,48,53,57,60),(36,48,52,55,60),
                 (38,50,53,57,62),(34,46,53,58,65),(31,43,50,55,58),(33,45,52,57,61),
                 (38,50,57,62,65),(36,48,55,60,64),(34,46,53,58,62),(33,45,52,57,61),
                 (31,43,50,55,58),(34,46,53,58,62),(33,45,52,57,64),(33,45,52,57,61)]
    themes=[[(62,1.5),(65,.5),(69,1),(67,1)],[(65,2),(62,1),(58,1)],
            [(60,1.5),(65,.5),(69,.5),(72,.5),(69,1)],[(67,2.5),(0,.5),(64,1)],
            [(65,.75),(67,.25),(69,1),(74,1),(72,1)],[(70,1.5),(69,.5),(65,1),(62,1)],
            [(67,1),(70,1),(74,1),(70,1)],[(69,2),(61,1),(64,1)],
            [(74,2),(69,.5),(65,.5),(62,1)],[(72,1),(67,1),(64,1),(60,1)],
            [(62,1),(65,.5),(69,.5),(70,1),(74,1)],[(73,2.5),(0,.5),(64,1)],
            [(67,1.5),(69,.5),(70,1),(74,1)],[(77,1),(74,1.5),(70,.5),(65,1)],
            [(64,1),(69,1),(76,1),(74,1)],[(73,2),(69,1),(0,1)]]
    for m in range(32):
        c=progression[m%16]
        s=4*m
        if not climax:
            for j,key in enumerate(c):
                note(s,3.79,key,'bow',.173 if not j else .081,(j-2)*.23)
            for j,k in enumerate([0,2,1,3,1,2,3,2]):
                note(s+j*.5,.46,c[k],'viol',.236 if j in (0,3,6) else .144,-.29)
            assert phrase(s,themes[m%16],'horn',.28,.12)==4
            if m>=16: phrase(s,themes[m%16],'flute',.134,-.43,.88)
            for at in [0,1.5,2.5] if m%2==0 else [0,2,3.5]:
                drums(s+at,'low',.53)
            for j in [1,3]: drums(s+j,'taiko',.225,.35)
            if m%4==0: drums(s,'crash',.084,-.35)
        else:
            for j in range(16):
                k=[1,2,4,3,2,1,3,4][j%8]
                note(s+j*.25,.24,c[k]+12,'viol',.114 if j%4 else .18,.54)
            for j in range(8):
                drums(s+j*.5,'hat',.039 if j%2 else .021,-.38)
            for j in [1.,3.]:drums(s+j,'snare',.23)
            for j in ([2.5,3,3.25,3.5,3.75] if m%4==3 else [.75,2.75]):
                drums(s+j,'taiko',.30,-.32)
            if m%4==0:drums(s,'crash',.155,.45)
            for j in range(3):note(s+.015*j,3.83,c[j+1]+12,'air',.10,.49*j-.49)
            high=[(p+12 if p else 0,d) for p,d in themes[m%16]]
            phrase(s,high,'flute',.178,-.18,.93)
            if m%2==0:note(s,1.7,c[4]+12,'glass',.127,.42)
    master('crown' if climax else 'antlers',.20,.078 if climax else .12)

def wav(name,x,gain=.56):
    y=x/max(.001,abs(x).max())*gain
    sf.write(OUT/(name+'.wav'),y,SR,subtype='PCM_16')
def foley():
    global track,beat
    for kind in ['slate','grass','earth','timber']:
        for variation in range(3):
            t=np.arange(int(.34*SR))/SR
            f=[1,.934,1.061][variation]
            tap=np.sin(TAU*(118*f*t+.3*(1-np.exp(-68*t))))*np.exp(-30*t)
            rub=noise(len(t),340,2350)*np.exp(-((t-.045)/.027)**2)
            if kind=='slate':
                x=tap+.65*noise(len(t),1210,7600)*np.exp(-83*t)+.61*np.sin(938*f*TAU*t)*np.exp(-52*t)+.29*rub
            elif kind=='timber':
                x=tap*.52+np.sin(f*TAU*236*t)*np.exp(-18*t)+.48*np.sin(f*TAU*467*t)*np.exp(-23*t)+.37*noise(len(t),240,1660)*np.exp(-68*t)
            elif kind=='grass':
                x=tap*.28+.4*rub+.53*noise(len(t),1750,8350)*np.exp(-((t-.063)/.056)**2)
                for _ in range(23):
                    k=rng.uniform(.0,.165)
                    x+=.36*np.sin(TAU*t*rng.uniform(1700,6700))*np.exp(-((t-k)/.0022)**2)
            else:
                x=tap+.35*rub+.57*noise(len(t),140,1170)*np.exp(-23*t)+.26*noise(len(t),500,3600)*np.exp(-((t-.091)/.04)**2)
            wav(kind+str(variation),x*np.minimum(t*420,1)*np.minimum(1,(t[-1]-t)*18),.46)
    for name,keys,dist,voice in [('letter',[74],.062,'pluck'),('page',[69,76],.064,'harp'),('find',[71,74,78,83],.093,'glass'),
                                ('rest',[62,69,74,78,81],.144,'harp'),('oath',[62,65,69,72,74,81,86],.052,'glass'),
                                ('parry',[70,76,82],.034,'glass'),('menu',[62,69],.038,'harp'),('return',[69,62],.047,'harp')]:
        begin(60,2.8)
        for i,p in enumerate(keys):note(.02+i*dist,dist*1.5,p,voice,1)
        end=int((.13 if name=='letter' else min(2.2,dist*len(keys)+(.43 if name in ('page','menu','return') else .95)))*SR)
        sig=track[:end,0]
        sig[-1200:]*=np.linspace(1,0,1200)
        wav(name,sig,.46)
    # Diffuse water and hearth textures, with short-lived bubbles and embers.
    for key in ['brook','fireplace']:
        begin(60,10)
        for ch in range(2):
            n=len(track)
            bed=noise(n,260,4900) if key=='brook' else noise(n,80,440)
            bed=bed*.042
            bed[:1000]*=np.linspace(0,1,1000)
            bed[-1000:]*=np.linspace(1,0,1000)
            track[:,ch]+=bed
        for i in range(440 if key=='brook' else 116):
            t=np.arange(int(SR*.147))/SR
            if key=='brook':
                p=rng.uniform(580,2450)*t*(1+1.73*t)
                x=np.sin(p*TAU)*np.exp(-52*t)*np.minimum(1,t*444)
            else:
                x=noise(len(t),470,6800)*np.exp(-rng.uniform(42,188)*t)
            mix(rng.uniform(0,10),x,rng.uniform(.03,.16),rng.uniform(-1,1))
        master(key,.19,.078)
    t=np.arange(int(SR*.68))/SR
    y=(noise(len(t),140,550)*.24+np.sin(TAU*t*(236-105*t)))*np.exp(-((t-.23)/.145)**2)
    y+=noise(len(t),175,1060)*np.exp(-64*np.maximum(0,t-.41))*(t>.41)*.74
    wav('door',y*np.minimum(t*120,1))

def songbirds():
    """Two birds at opposite edges of the glade answer the harp cadence."""
    call=np.zeros((round(SR*4.45),2))
    for time,dur,base,pan in [(.13,.22,2220,-.59),(.44,.105,2880,-.61),(.59,.24,2320,-.66),
                              (1.23,.15,1840,.51),(1.48,.28,2320,.62),(2.21,.18,2205,-.48),
                              (2.46,.10,3070,-.55),(2.61,.21,2460,-.56),(3.11,.34,1920,.79)]:
        t=np.arange(round(SR*dur))/SR
        u=t/dur
        f=base*(1+.19*np.sin(u*4.91)-.047*u+.012*np.sin(t*TAU*47))
        ph=TAU*np.cumsum(f)/SR
        tone=(np.sin(ph)+.095*np.sin(2*ph+.71))*np.sin(np.pi*u)**1.42
        tone*=.89+.11*np.sin(TAU*32*t)
        for delay,gain in [(0.,1.),(.102,.163),(.286,.087),(.353,.05)]:
            i=round((time+delay)*SR)
            call[i:i+len(t)]+=gain*tone[:,None]*np.sqrt([.5-pan*.5,.5+pan*.5])
    wav('songbirds',call,.27)

if __name__=='__main__':
    village()
    mist()
    battle()
    battle(True)
    foley()
    songbirds()
    (QA/'music.json').write_text(json.dumps(report,indent=2))
