"""Synthesize the short, dry take-off and four contrasting contact sounds locally."""
from pathlib import Path
import numpy as np
from scipy.signal import butter,sosfilt
import soundfile as sf
OUT=Path(__file__).resolve().parents[1]/'assets/audio/journey'
S=32000
g=np.random.default_rng(6512)
def make(name,d):
    t=np.arange(round(d*S))/S
    def grain(lo,hi):
        v=sosfilt(butter(2,[lo,hi],fs=S,btype='bandpass',output='sos'),g.standard_normal(len(t)))
        return v/np.std(v)
    def tone(f,decay,phase=0):
        return np.sin(2*np.pi*f*t+phase)*np.exp(-t*decay)
    def hit(x,at=0,volume=1):
        n=round(at*S)
        out=np.zeros_like(x)
        out[n:]=volume*x[:len(x)-n]
        return out
    if name=='leap':
        y=grain(620,3600)*.2*np.sin(np.pi*t/d)**2+.55*np.sin(2*np.pi*(226*t+1120*t*t))*np.sin(np.pi*t/d)**3
        y+=tone(117,40)+.22*tone(937,28)
    elif name=='rescue':
        y=grain(510,2900)*np.exp(-7*t)*.34
        for n in range(12):
            f=g.uniform(235,590)
            y+=hit(.44*np.sin(2*np.pi*f*t*(1+t*2))*np.exp(-t*19),g.random()*.33)
    elif name=='land_slate':
        y=.28*grain(480,3500)*np.exp(-t*41)+.51*tone(1150,31)+.28*tone(1920,29)+tone(119,31)
        y+=hit(y,.049,.38)
    elif name=='land_timber':
        y=tone(145,20)+.6*tone(315,19)+.45*tone(448,31)+.31*grain(960,2600)*np.exp(-t*75)
        y+=hit(y,.056,.31)
    elif name=='land_grass':
        y=.29*grain(2100,6500)*np.exp(-t*12)+.31*grain(310,810)*np.exp(-t*23)+tone(84,45)
        y+=hit(y,.062,.57)
    elif name=='land_earth':
        y=.32*grain(177,960)*np.exp(-t*26)+.13*grain(2500,3600)*np.exp(-t*14)+tone(103,32)
        y+=hit(y,.036,.56)
    y*=np.minimum(t/.002,1)*np.minimum((d-t)/.04,1)
    y=y*.56/max(abs(y))
    sf.write(OUT/(name+'.wav'),y,S,subtype='PCM_16')
if __name__=='__main__':
    for name in ['leap','rescue','land_slate','land_timber','land_grass','land_earth']:
        make(name,.23 if name=='leap' else .76 if name=='rescue' else .31)
