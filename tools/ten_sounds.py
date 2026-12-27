"""Physical-sounding single strikes, paper bursts and wing beats for the post road."""
from math import exp, sin, tau, tanh
from pathlib import Path
import random
import struct
import wave

OUT = Path(__file__).resolve().parents[1] / "assets/audio/journey"
RATE=44100

def render(name, duration, partials, attack, hiss, fall, second=0, drop=0):
    rng=random.Random(name)
    samples=[]
    slow=0.
    for i in range(round(RATE*duration)):
        t=i/RATE
        rough=rng.uniform(-1.,1.)
        slow+=.14*(rough-slow)
        y=0.
        for j in range(2 if second else 1):
            a=t-j*second
            if a<=0:continue
            s=sum(gain*sin(tau*f*(a-drop*a*a))*exp(-a/d) for f,gain,d in partials)
            z=(slow*.86+rough*.14)*hiss*exp(-fall*a)
            y+=(s+z)*(1.-exp(-a/attack))*(1. if not j else .48)
        samples.append(tanh(y)*min(1.,(duration-t)*25))
    peak=max(map(abs,samples))
    with wave.open(str(OUT/("ten_"+name+".wav")),"wb") as audio:
        audio.setparams((1,2,RATE,0,'NONE','not compressed'))
        audio.writeframes(b"".join(struct.pack("<h", round(23000*v/peak)) for v in samples))

if __name__=="__main__":
    render("drop",1.25,[(572,.63,.24),(1163,.27,.16),(1719,.1,.12),(2820,.16,.051),(681,.07,.13)],.002,.18,90,.081)
    render("glass",.39,[(1271,.37,.078),(2387,.29,.047),(505,.18,.041)],.002,.94,91,.029)
    render("stamp",.38,[(171,.45,.052),(86,.34,.093),(648,.19,.024)],.003,2.44,30,.077,.49)
    render("wing",1.14,[(72,.21,.45),(260,.19,.34),(407,.08,.33)],.143,2.31,4.72,.27,.38)
    render("dawn",1.93,[(199,.39,.36),(399,.58,.51),(1002,.27,.29),(1380,.091,.31)],.06,.47,5.,.133)
