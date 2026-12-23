"""The orchard wind / Cavern nocturne / Lunar wings, plus outdoor soundscapes.
Original instrumental arrangements. Reuse only the synth and circular mixing engine.
"""
import json
import numpy as np
import compose as s
from compose import note,mix,drums,master,phrase,wav,TAU,SR

s.rng=np.random.default_rng(601209)
rng=s.rng
def dulcimer(at,key,pan,amp=.41):
    # Two mallet courses, with a moving node and a short wood attack.
    t=np.arange(round(SR*2.91))/SR
    f=440*2**((key-69)/12.)
    x=np.zeros_like(t)
    for pair in (.998,1.002):
        for i,w in [(1,.58),(2,.28),(3,.14),(4,.052),(5,.076),(7,.027)]:
            x+=w*np.sin(TAU*t*f*pair*i*(1+i*i*.00023)+.11*i)*np.exp(-t*(1.62+i*.657))
    x+=s.noise(len(t),900,6700)*np.exp(-144*t)*.058
    mix(at,x*np.minimum(t*240,1.)*np.minimum((t[-1]-t)*19,1.),amp,pan)

def hill():
    # F lydian, two dotted beats per bar. Repeat the four-note call in inversion.
    s.begin(96,96)
    chords=[(41,53,57,60,67),(36,52,55,60,64),(38,53,57,62,65),(33,52,57,60,64),
        (34,53,58,62,65),(41,53,57,60,65),(43,55,59,62,69),(36,52,55,60,64),
        (38,53,57,62,65),(41,53,57,60,67),(36,52,55,60,64),(43,55,59,62,65),
        (34,53,58,62,65),(36,52,55,60,67),(38,53,57,62,65),(36,52,55,60,64)]
    tune=[
      [(69,.5),(72,.5),(76,.5),(77,1.),(76,.5)],[(72,1.5),(67,1.),(64,.5)],
      [(65,.75),(69,.25),(72,.5),(74,1.5)],[(72,1.),(69,.5),(64,1.),(0,.5)],
      [(65,.5),(70,.5),(74,.5),(77,1.),(74,.5)],[(72,1.),(69,.5),(67,.75),(65,.75)],
      [(67,.5),(71,1.),(74,.5),(79,1.)],[(76,1.5),(74,.75),(72,.75)],
      [(74,.5),(77,.75),(74,.25),(72,.5),(69,1.)],[(72,1.),(69,.5),(65,1.5)],
      [(64,1.),(67,.5),(72,1.),(76,.5)],[(79,1.),(77,.5),(74,1.5)],
      [(77,.75),(74,.75),(70,.5),(65,1.)],[(67,.5),(72,.5),(76,.5),(79,1.5)],
      [(77,.5),(76,.5),(74,.5),(69,1.),(72,.5)],[(67,1.5),(64,.5),(67,.5),(69,.5)]]
    for j in range(32):
        t=3*j;b,a,c,e,g=chords[j%16]
        note(t,1.37,b,'harp',.48,-.234)
        note(t+1.5,1.33,b+7,'pluck',.34,-.113)
        for k,key in enumerate((a,c,e,g,e,c)):
            note(t+k*.5+rng.uniform(0,.016),.53,key,'harp',.131 if k%3 else .205,.39)
        if j>=4:
            note(t,2.96,a,'bow',.082,-.308); note(t,2.85,g,'bow',.074,.21)
        if 8<=j<29:
            drums(t,'low',.139);drums(t+1.5,'snare',.036,-.37)
            for u in [.5,1.,2.5]:drums(t+u,'hat',.021,.24)
        melody=list(tune[j%16])
        v='flute' if j<8 or 16<=j<24 else 'horn'
        if v=='horn':melody=[(k-12 if k else 0,d) for k,d in melody]
        assert phrase(t,melody,v,.278 if v=='flute' else .31,-.14 if v=='flute' else .07,.87)==3.
        if j%4==3 or j>=16:
            dulcimer(t,g+12,.432,.166)
            dulcimer(t+1.52,e+12,.307,.187)
            dulcimer(t+2.52,c+12,.274,.141)
        if j>=16:
            note(t,1.32,e,'air',.124,.056)
            note(t+1.53,1.22,c,'flute' if v=='horn' else 'bow',.119,.396)
    master('six_meadowwind',.235,.114)
def cavern():
    s.begin(60,64)
    chords=[(40,52,59,66,67),(36,52,55,62,71),(33,52,57,60,64),(35,51,57,66,71),
            (40,52,55,62,66),(38,50,57,62,66),(36,48,55,59,64),(35,47,54,59,66)]
    line=[(71,.75),(74,.25),(78,1.5),(79,.75),(78,.75),(74,1.5),(71,1.),(67,1.),(0,.5),
          (69,.5),(71,.5),(72,1.),(76,1.5),(72,.5),(71,2.),(66,1.),(0,1.),
          (67,.75),(71,.25),(76,1.),(74,1.),(71,1.),(69,1.),(74,1.),(78,1.),(81,1.),
          (79,.5),(76,.5),(71,1.),(67,1.5),(64,.5),(66,2.),(63,1.),(0,1.)]
    for j in range(16):
        t=4*j
        b,a,c,e,g=chords[j%8]
        for p,k in enumerate((b,a,c,e)):
            note(t+p*.071,3.8-p*.053,k,'air' if p<3 else 'bow',[.34,.218,.143,.063][p],[-.09,.33,-.46,.58][p])
        for u,k in [(0,g),(1.5,c),(2.25,a),(3.5,e)]:
            note(t+u,.86,k,'harp',.207,.415)
            if j>7:note(t+u+.315,.72,k+12,'glass',.041,-.435)
        if j%2==0:
            note(t+.25,2.5,g+12,'glass',.155,-.33)
        if j>9:
            note(t+.38,1.25,e,'horn',.103,.12)
            note(t+2.11,1.83,c,'horn',.105,.19)
    for j in range(2):
        assert phrase(j*32,line,'glass' if j==0 else 'flute',.216 if j==0 else .168,-.036,.85)==32
    master('six_nocturne',.484,.093)
def luna(red=False):
    # Complementary stems. 48 bars of 6/8, equal PCM length for AudioStreamSynchronized.
    s.begin(144,144)
    harmony=[(38,50,57,62,65),(34,53,58,62,65),(31,50,55,58,62),(33,52,57,61,64),
             (38,50,57,62,65),(36,52,55,60,64),(34,53,58,62,65),(33,52,57,61,64)]
    motif=[(74,.5),(69,.5),(65,.5),(69,1.),(72,.5),(70,1.5),(65,.5),(62,.5),(65,.5),
        (67,1.),(70,.5),(74,1.),(77,.5),(76,.5),(73,.5),(69,2.),
        (69,.5),(74,.5),(77,.5),(81,.5),(79,.5),(77,.5),(76,.5),(72,1.),(67,1.),(64,.5),
        (65,.5),(70,1.),(74,1.),(70,.5),(73,1.5),(76,1.),(73,.5)]
    for i in range(48):
        b,a,c,e,g=harmony[i%8]
        t=i*3.
        if not red:
            note(t,2.8,b,'bow',.53,-.13)
            note(t+.05,2.67,a,'bow',.31,.35)
            drums(t,'low',.54);drums(t+1.5,'taiko',.32)
            for u,k in enumerate((a,c,e,g,c,e)):
                note(t+u*.5,.38,k,'viol',.38 if u in (0,3) else .21,-.39 if u%2 else .24)
                if i%8 in [3,7]:dulcimer(t+u*.5,k+12,.39,.19)
            if i%4==0:drums(t,'crash',.14,.43)
            if i%2:drums(t+2.5,'snare',.106)
        else:
            for u,k in enumerate((a,c,g,c,e,g)):
                if i%2:drums(t+u*.5,'hat',.097,.46)
                note(t+u*.5,.347,k+12,'viol',.24,-.41)
            drums(t+.5,'taiko',.29,-.12)
            drums(t+2.,'taiko',.43,.16)
            drums(t+2.5,'snare',.19,-.19)
            note(t,2.96,e,'horn',.318,.21)
    for j in range(6):
        v='horn' if j%2==0 else 'flute'
        keys=[(n-12 if v=='horn' else n,d) for n,d in motif]
        if red:
            keys=[(n+12 if v=='horn' else n,d) for n,d in keys]
            v='bow'
        assert phrase(j*24,keys,v,.336 if red else .483,.21 if red else -.053,.91)==24.
    master('six_eclipse' if red else 'six_luna',.317,.087 if red else .121)
def field(night=False):
    s.begin(60,24)
    t=np.arange(24*SR)/SR
    for j in range(2):
        p=-.68 if j else .68
        x=s.noise(len(t),150,690 if night else 1550)
        x+=s.noise(len(t),470,1860)*.34
        x*=.31+.19*np.sin(t*TAU*(3+j)/24)+.051*np.sin(t*TAU*11/24)
        x*=np.minimum(1,np.minimum(t,t[-1]-t)*6.3)
        mix(0,x,.57,p)
    for i in range(31 if night else 16):
        u=i*24./31 if night else i*1.5
        onset=u+rng.uniform(.09,.36)
        if night:
            key=rng.choice([76,78,81,83,86,91])
            note(onset,.24,key,'glass',.072,rng.uniform(-.75,.75))
        tt=np.arange(int(.53*SR))/SR
        mod=np.sin(tt*TAU*(2900+263*j+286*np.exp(-tt*4)))
        trill=np.maximum(0.,np.sin(tt*TAU*13.5))**4
        x=mod*trill*np.sin(np.pi*tt/tt[-1])**2
        mix(onset,x,.102 if night else .059,rng.uniform(-.91,.91))
    master('six_drops' if night else 'six_wind',.34,.084)
def wildlife():
    for animal,f in [('frog',463),('chipmunk',1496),('butterfly',2240)]:
        t=np.arange(int(.36*SR))/SR
        a=TAU*f*(t+.018*np.sin(26*t))
        x=(np.sin(a)+.19*np.sin(2*a))*np.exp(-8*t)*np.minimum(1,t*62)
        x*=np.sin(TAU*t*5.11)**2*np.minimum(1,(t[-1]-t)*28.)
        wav('six_'+animal,x,.23)
if __name__=='__main__':
    hill();cavern();luna();luna(True);field();field(True);wildlife()
    report_path = s.BASE/'checks/six/music.json'
    report_path.parent.mkdir(parents=True, exist_ok=True)
    report_path.write_text(json.dumps(s.report,indent=2),encoding='utf8')
