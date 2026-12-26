"""Three original v7 compositions and interactive sounds. No recorded samples.
Usage: python tools/score_seven.py [--fx] [--songs]. All times are in beats.
"""
import json
import sys
import numpy as np
import compose as s
from compose import note, drums, phrase, master, wav, TAU, SR, mix


def reed(at, key, beats, pan, gain):
    """Small free reed, two detuned tongues on one slowly moving bellows."""
    f = 440 * 2 ** ((key - 69) / 12)
    t = np.arange(round((s.beat * beats + .156)*SR)) / SR
    phase = t * TAU * f + .043*np.sin(29.*t)
    body = .0
    for tune, weight in [(1., .66), (1.0034, .45)]:
        for k, v in enumerate([0, 1, .156, .27, .089, .083, .039, .028]):
            body += weight * v * np.sin(k*tune*phase + .28*k)
    envelope = np.minimum(t*20, 1.) * np.minimum((t[-1]-t)/.156, 1.) ** 2
    mix(at, body*envelope*(.95+.038*np.sin(8*t+at)), gain, pan)


def metal(key, seconds=3.1):
    f = 440 * 2 ** ((key - 69) / 12)
    t = np.arange(round(seconds*SR)) / SR
    x = sum(w * np.sin(TAU*f*t*k) * np.exp(-t*v) for k, w, v in [
        (.503, .32, 2.3), (1., .85, 1.41), (1.002, .24, 1.3),
        (1.502, .14, 2.6), (2.11, .27, 2.44), (2.66, .078, 2.7), (4.21, .07, 4.11)])
    return x * np.minimum(1., t*972) * np.minimum(1., (t[-1]-t)*8.)


def harbor():
    # A slow swaying 6/8. The boatman's free reed is answered by a reed flute
    # from the opposite bank. The second pass has a low countermelody.
    s.begin(84, 96)
    chords = [
        (43,50,59,62,69), (38,50,57,62,66), (40,52,55,59,67), (36,52,55,60,64),
        (33,52,57,60,67), (35,50,55,59,62), (36,48,55,60,64), (38,50,57,60,66),
        (40,52,55,59,66), (35,51,57,59,63), (36,48,55,60,64), (43,50,55,59,62),
        (33,52,57,60,64), (38,50,54,57,64), (43,50,55,59,62), (38,50,54,60,69)]
    lines = [
        [(0,.5),(71,.5),(74,.5),(76,.75),(74,.25),(71,.5)], [(69,1.5),(66,.5),(0,.5),(69,.5)],
        [(67,.75),(71,.25),(69,.5),(67,.5),(64,1)], [(64,.5),(67,1),(72,1),(0,.5)],
        [(76,1),(72,.5),(69,.5),(67,.5),(69,.5)], [(71,1.5),(67,.75),(66,.25),(62,.5)],
        [(64,.5),(67,.5),(71,.5),(72,.5),(76,.5),(74,.5)], [(69,1.5),(0,.5),(67,.5),(66,.5)],
        [(64,1),(67,.5),(71,1),(74,.5)],[(75,.75),(71,.25),(69,.5),(66,1),(0,.5)],
        [(67,.5),(72,.5),(76,.5),(79,1.5)],[(78,.5),(74,1),(71,.5),(67,.5),(0,.5)],
        [(64,.75),(69,.25),(72,.5),(71,.5),(67,.5),(69,.5)],[(66,1),(69,.5),(74,1),(72,.5)],
        [(71,.5),(67,.5),(62,.5),(64,.5),(67,.5),(71,.5)], [(69,1),(66,.5),(62,1),(0,.5)]]
    for j in range(32):
        t = j*3
        b, lo, mid, hi, colour = chords[j%16]
        for i, key in enumerate([b,mid,hi,lo,colour,mid]):
            note(t+i*.5+(.016 if i in [1,4] else .0), .83, key, 'harp',
                 [.45,.21,.16,.32,.22,.159][i], -.42 if i % 2 else .26)
        for dt, key in [(.99,hi-12),(2.52,mid)]:
            note(t+dt, .34, key, 'pluck', .128, .43)
        if j%8 > 2 or j>=16:
            drums(t, 'low', .16)
            drums(t+1.5, 'snare', .045, .48)
            drums(t+2.5, 'hat', .034, -.34)
            note(t, 2.97, lo, 'bow', .094, -.11)
        if j>=16:
            note(t+.05, 1.46, hi, 'horn', .11, -.44)
            note(t+1.57, 1.1, mid, 'horn', .109, -.39)
        line = lines[j%16]
        if (j//4)%2 == 0:
            off = 0.
            for key, d in line:
                if key:reed(t+off, key, d*.875, -.14, .226)
                off += d
            assert off == 3
        else:
            assert phrase(t,line,'flute',.244,.16,.87)==3.
        if j%4==3 or 12<=j<16:
            note(t+1.47,1.14,hi+12,'glass',.091,-.26)
    master('seven_amber', .228, .112)


def ridge():
    # Spacious 4/4. Clock chimes resolve into a viola pedal and a rising horn call.
    s.begin(72, 80)
    harmony = [(35,47,54,59,62),(31,50,55,59,66),(38,50,54,57,64),(33,52,57,61,64),
               (40,52,55,59,66),(38,50,54,57,62),(31,50,55,59,62),(30,49,54,58,61),
               (35,50,54,59,62),(33,49,52,57,61)]
    air = [
        [(0,1),(66,.5),(71,.5),(74,2)],[(78,1.5),(76,.5),(74,1),(71,1)],
        [(69,.5),(66,.5),(62,1.5),(64,.5),(66,1)],[(64,1),(61,.5),(64,.5),(69,1.5),(0,.5)],
        [(67,2),(71,.5),(76,.5),(78,1)],[(81,1),(78,.5),(74,1.5),(69,1)],
        [(71,1.5),(74,.5),(79,1.5),(78,.5)],[(73,1.5),(70,.5),(66,1),(0,1)],
        [(71,.5),(74,.5),(78,2),(76,.5),(74,.5)],[(73,1.5),(69,.5),(64,1.5),(0,.5)]]
    for j in range(20):
        t=4*j
        b,a,c,e,g=harmony[j%10]
        for k,key in enumerate([b,a,c,e]):
            note(t+k*.049,3.95-k*.04,key,'air' if k<2 else 'bow',[.44,.27,.151,.084][k],[-.09,.27,-.44,.36][k])
        for k,key in enumerate([a,c,e,g,c,g,e,c]):
            note(t+k*.5,.49,key,'harp',.115 if k%4 else .225,.52)
            if j>=10 and k%2:note(t+k*.5+.05,.83,key+12,'glass',.058,-.51)
        if j%2==0:mix(t,metal(g+12),.113,-.26)
        if 5<=j<=17:
            drums(t,'low',.331)
            drums(t+2.5,'taiko',.132,-.22)
            if j>=10:drums(t+3.5,'taiko',.097,.43)
        if j<10:phrase(t,air[j],'flute',.187,.06,.91)
        else:
            phrase(t,[(n-12 if n else 0,d) for n,d in air[j%10]],'horn',.25,.09,.92)
            phrase(t,air[j%10],'bow',.097,-.23,.94)
    master('seven_polar',.459,.103)


def clockwork(urgent=False):
    # Seven eighths grouped 3+2+2. The two stems have the same clock, even
    # when voice counts change after the meteor warning.
    s.begin(126, 126)
    chords=[(35,47,50,54,59),(31,43,50,55,59),(40,47,52,55,59),
            (30,42,49,54,58),(38,50,54,57,62),(33,45,52,57,61),
            (31,43,50,55,59),(30,42,49,52,58),(35,47,50,54,59)]
    fanfare=[
        [(71,.5),(74,.5),(78,1.5),(76,.5),(74,.5)], [(67,1.5),(71,1),(74,1)],
        [(76,.5),(79,.5),(78,.5),(76,1),(71,1)],[(73,1.5),(70,.5),(66,.5),(0,1)],
        [(74,.5),(76,.5),(78,.5),(81,1),(78,1)],[(76,1.5),(73,.5),(69,.5),(73,1)],
        [(71,.5),(74,1),(79,1.5),(78,.5)],[(76,.5),(73,1),(70,1),(66,1)],
        [(71,2),(66,.5),(71,.5),(73,.5)]]
    for j in range(36):
        base, a, b, c, d=chords[j%9]
        t=3.5*j
        if urgent:
            for i,key in enumerate((d,c,b,a,b,c,b)):
                note(t+i*.5,.405,key+12,'viol',.202,.5 if i%2 else -.49)
                drums(t+i*.5,'hat',.059,-.41)
            for k in [1.,2.,3.]:drums(t+k,'taiko',.36,.27)
            if j%3==2:drums(t+2.5,'crash',.087,.38)
            note(t,3.23,c,'horn',.27,-.45)
            assert phrase(t,fanfare[j%9],'bow',.267,.09,.936)==3.5
        else:
            note(t,3.38,base,'bow',.52,-.26)
            drums(t,'low',.66)
            drums(t+1.5,'taiko',.38,.25)
            drums(t+2.5,'snare',.13,.29)
            if j%3==0:mix(t,metal(a+12),.216,-.46)
            for i,key in enumerate((a,c,b,d,a,c,b)):
                note(t+i*.5,.42,key,'viol',.32 if i in (0,3,5) else .155,.24)
            if 9<=j<18 or j>=27:
                phrase(t,fanfare[j%9],'flute',.26,.32,.855)
                note(t,3.31,a,'bow',.28,.43)
            else:
                motif=[(k-12 if k else 0,beats) for k,beats in fanfare[j%9]]
                phrase(t,motif,'horn',.382,-.02,.91)
    master('seven_strike' if urgent else 'seven_hours',.287,.079 if urgent else .117)


def cues():
    s.rng=np.random.default_rng(708122)
    for name,key in [('toll_w',59),('toll_e',66),('toll_n',71)]:
        wav('seven_'+name,metal(key,2.32),.44)
    for name,duration,keys in [
            ('pulse',.91,[47,59,66,71,74,78]),('coins',.31,[85,90]),
            ('reel',.3,[76,83]),('glass',.68,[86,90,93,97]),
            ('owl',1.32,[50,57,62,45]),('catch',1.,[62,69,71,78,81])]:
        t=np.arange(round(duration*SR))/SR
        x=s.noise(len(t),275,3600)*np.exp(-t*9)*.083
        for i,key in enumerate(keys):
            u=np.maximum(t-duration*.43*i/len(keys),0)
            f=440*2**((key-69)/12.)
            x+=np.sin(TAU*f*u+.69*np.sin(3.04*TAU*f*u)*np.exp(-u*16))*np.exp(-u*5.4/duration)
        wav('seven_'+name,x*np.minimum((t[-1]-t)*19,1)*np.minimum(1,t*580),.52)
    t=np.arange(SR//2)/SR
    for name,hz,hi in [('splash',710,4500),('cast',220,1700),('cook',1360,7200)]:
        v=s.noise(len(t),hz,hi)*np.minimum(1.,t*39.)*np.exp(-t*8.)
        v+=np.sin(TAU*(413*t+86*t*t))*.09*np.exp(-t*13)
        wav('seven_'+name,v*np.minimum((t[-1]-t)*21,1.),.61)


if __name__ == '__main__':
    if '--fx' not in sys.argv:
        for i, generate in enumerate([harbor,ridge,clockwork,lambda:clockwork(True)]):
            s.rng=np.random.default_rng(731004+i)
            generate()
        p=s.BASE/'checks/seven'
        p.mkdir(parents=True,exist_ok=True)
        (p/'music.json').write_text(json.dumps(s.report,indent=2),'utf8')
    if '--songs' not in sys.argv:
        cues()
