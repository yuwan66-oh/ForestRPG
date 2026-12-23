"""Original 24 kHz mono game cues. Offline, deterministic, no samples."""
from pathlib import Path
import wave

import numpy as np

ROOT = Path(__file__).resolve().parents[1] / 'assets/audio'
RATE = 24000
RNG = np.random.default_rng(628)
ROOT.mkdir(exist_ok=True)


def tone(hz, duration, decay=5, attack=.005, to=None, bright=.1, noise=0.0):
    t = np.arange(round(duration*RATE))/RATE
    u = t/duration
    phase = 2*np.pi*t*(hz+((to or hz)-hz)*u*.5)
    env = np.minimum(t/attack,1)*np.exp(-decay*u)*np.minimum(1,(duration-t)/.022)
    y = np.sin(phase)+bright*np.sin(phase*2.008)+.08*np.sin(phase*3.01)
    return env*(y+noise*RNG.normal(0,1,len(y)))


def cue(name, notes, gain=.68, tail=.12):
    out = np.zeros(max(round(t*RATE)+len(sig) for t,sig in notes)+round(tail*RATE*3))
    for t,sig in notes:
        start = round(t*RATE)
        out[start:start+len(sig)] += sig
    if tail:
        for n in (1,2,3):
            delta = round(tail*n*RATE)
            out[delta:] += (.21**n)*out[:-delta]
    out = np.tanh(out*.85)
    out *= gain/max(abs(out))
    with wave.open(str(ROOT/(name+'.wav')), 'wb') as f:
        f.setparams((1,2,RATE,0,'NONE','NONE'))
        f.writeframes(np.rint(out*32760).astype('<i2').tobytes())


def bells(name,notes,gap,hold,volume=.58):
    cue(name,[(i*gap,tone(f,hold,5,.006,bright=.21)) for i,f in enumerate(notes)],volume)


cue('select',[(0,tone(932,.075,to=1150)),(.014,.3*tone(1568,.078))],.36,0)
for k in range(1,4):
    base = 330*2**((k-1)*4/12)
    bells('boost'+str(k),[base,base*1.5,base*2,base*3],.046,.39)
cue('impact',[(0,tone(183,.23,6,.001,to=48,noise=.26)),(.02,tone(74,.29)),(0,.6*tone(1100,.09,to=230))])
cue('flame',[(0,tone(145,.57,3,.045,to=350,noise=.55)),(.14,.54*tone(240,.46,to=65,noise=.32))])
bells('radiance',[523,784,1046,1568,2093],.046,.53)
cue('reveal',[(0,tone(230,.11,7,.001,to=510,noise=.18)),(.032,tone(1175,.34)),(.076,.7*tone(1760,.42))],.56)
shards = [(0,tone(115,.48,6,.002,to=33,noise=.31)),(.013,tone(310,.23,to=84))]
for i in range(28):
    shards.append((RNG.uniform(.005,.34),RNG.uniform(.12,.39)*tone(RNG.uniform(1320,5800),RNG.uniform(.08,.44),5,.001,noise=.07)))
cue('shatter',shards,.82)
bells('heal',[392,494,587,784,988,1175],.083,.67)
cue('hurt',[(0,tone(265,.4,5,.005,to=72,noise=.18)),(.05,.7*tone(116,.33,to=46))])
cue('charge',[(0,tone(110,.98,1,.22,to=220)),(.11,.62*tone(220,.85,2,.24,to=440)),(.39,.26*tone(1318,.62))])
cue('awaken',[(0,.72*tone(65,2.55,2,.3,to=82)),(.27,tone(147,1.8,2,.28,to=196)),(.5,.65*tone(98,1.94,3,.03,to=55,noise=.12))]+[(.41+i*.102,.47*tone(f,1.2,4,.024)) for i,f in enumerate([294,440,587,880,1046,1318,1760,2349])])
bells('victory',[392,494,587,784,988,1175,1568],.118,1.2)
bells('defeat',[349,294,233,196,147],.2,1.3)
for path in sorted(ROOT.glob('*.wav')):
    with wave.open(str(path),'rb') as f:
        samples = np.frombuffer(f.readframes(f.getnframes()),dtype='<i2')
        assert f.getframerate()==RATE and 0.2 < abs(samples).max()/32768 < .95
        print(path.name,round(samples.size/RATE,2),int(abs(samples).max()))
