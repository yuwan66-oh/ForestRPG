"""Original chamber waltz for six wandering performers, 32 measures in 3/4.
All stems share one 64-second loop. Only these mixes are written by this script.
"""
import json
import numpy as np
import soundfile as sf
import compose as s
from compose import note, drums

# Progression, bass to the top string. Each two-bar question is answered
# by a different player. Local tuning variation lives in the attack, not
# in the clock: muted musicians can come back in on any beat of a phrase.
C = {
    "d":(38,45,50,54,57,64), "g":(43,50,55,59,62,66),
    "b":(35,42,50,54,57,62), "a":(33,40,49,52,57,59),
    "e":(40,47,50,55,59,62), "f":(42,49,52,57,61,64),
    "m":(42,45,50,54,57,62), "t":(37,45,52,55,57,62),
    "u":(33,40,50,52,57,62), "h":(35,42,51,57,59,66)
}
BARS='dgbf emut bgda gbua bmgh egut dgbf emua'.replace(' ','')
WIND=[
    (66,69,76,74),(71,74,69),(66,64,62,66,71),(69,64),
    (67,71,76),(78,76,74,69),(71,69,64,62),(61,None,64),
    (66,71,73,74),(71,69,67),(69,74,76,78,76),(73,None),
    (71,74,79),(78,73,71,66),(64,69,74,76),(73,69,None),
    (None,62,66,69),(69,66,64),(67,69,71,69,67),(66,63),
    (64,67,74),(76,74,71,67),(69,71,74,76),(73,None,69),
    (78,76,74,69),(71,74,81),(78,76,74,73,71),(69,None),
    (67,76,74),(69,66,64,62),(64,69,71,69),(61,62,None)
]
DURS=[(1.,.5,.5,1.),(1.5,.5,1.),(.5,.5,.5,.5,1.),(2.,1.),
      (.5,1.,1.5),(.75,.25,1.5,.5),(.5,1.,.5,1.),(1.5,1.,.5)]
PAN=[-.40,.19,.43,-.16,-.02,.31]
RMS=[.043,.066,.042,.061,.032,.040]


def write(part):
    s.rng=np.random.default_rng(89120+part)
    s.begin(90,96)
    for i,symbol in enumerate(BARS):
        t=i*3
        chord=C[symbol]
        pan=PAN[part]
        energy=(.81 if i<8 else (.74 if i in range(16,21) else 1.))*(.72 if i==31 else 1.)
        if part==0:   # fretted lute, with a left-hand hammer on beat three
            note(t,1.43,chord[0]+12,'harp',.51*energy,pan)
            for k in (2,3,4):
                for offset,power in [(1.,.38),(2.02,.27)]:
                    note(t+offset+(k-2)*.032,.6,chord[k],'pluck',power*energy,pan)
            if i%4!=3:note(t+2.5,.37,chord[4]+(2 if i%2 else 0),'pluck',.28,pan)
        if part==1:   # reed flute
            lengths=DURS[i%8]
            assert len(WIND[i])==len(lengths) and sum(lengths)==3.
            for j,(pitch,n) in enumerate(zip(WIND[i],lengths)):
                if pitch:
                    where=t+.015*np.cos(t+j)
                    if j==0 and i in (2,9,14,22,25,28):
                        note(where-.112,.108,pitch-2,'flute',.159*energy,pan)
                    note(where,n*.915,pitch,'flute',(.38 if j==0 else .31)*energy,pan)
                t+=n
        if part==2:   # lap harp
            form=([2,4,5,3,4,5],[1,3,4,5,4,3],[3,4,5,4,2,4])[i%3]
            for j,k in enumerate(form):
                pitch=chord[k]+(12 if k>1 else 0)
                note(t+j/2+.016*(j%2),1.19,pitch,'harp',(.48 if j in (0,3) else .31)*energy,pan)
        if part==3:   # cello, legato to a short up-bow
            alt=16<=i<24
            note(t-.024,2.11 if not alt else 1.35,chord[0],'bow',.39*energy,pan)
            note(t+2.11,.74,chord[1],'bow',.25*energy,pan)
            if alt:
                note(t+.85,.85,chord[2],'bow',.23,pan)
                note(t+1.57,.91,chord[3],'bow',.27,pan)
        if part==4:   # a soft frame drum, brushed rims and a wooden beater
            drums(t,'taiko',.49*energy,pan)
            drums(t+1.04,'hat',.071*energy,.16)
            drums(t+2.01,'snare',.098*energy,-.23)
            note(t+1.54,.19,74,'pluck',.108*energy,-.25)
            if i%2:drums(t+2.53,'hat',.049,.15)
            if i%8==6:drums(t+2.49,'taiko',.181,pan)
        if part==5:   # suspended bells answer in the rests
            if i%2==0:
                note(t+.09,1.74,chord[4]+12,'glass',.22*energy,pan)
                note(t+2.48,.69,chord[5]+12,'glass',.135*energy,-pan)
            else:
                for j,k in enumerate([5,4,3]):
                    note(t+1.46+j*.5,.93,chord[k]+12,'glass',(.22-j*.036)*energy,pan*(j-1))
    name='ten_tune'+str(part)
    s.master(name,.15 if part==4 else .275,RMS[part])
    return sf.read(s.OUT/(name+'.ogg'),dtype='float32')[0]


def envelope():
    from PIL import Image
    # One brightness value per sixteenth of a second, measured after Vorbis.
    # Quantised here so the HUD needn't decode music on the main thread.
    meter=[]
    for i in range(6):
        y,rate=sf.read(s.OUT/f'ten_tune{i}.ogg',dtype='float32')
        assert rate==32000 and y.shape==(2048000,2)
        values=np.sqrt(np.mean(y.reshape(1024,-1)**2,axis=1))
        row=np.clip(np.sqrt(values/max(.0001,np.percentile(values,99))),0,1)
        meter.append(np.rint(row*255).astype(np.uint8))
    Image.fromarray(np.array(meter)).convert('RGB').save(s.BASE/'assets/ui/ten_levels.png')


if __name__=='__main__':
    assert len(BARS)==len(WIND)==32
    waves=np.stack([write(i) for i in range(6)])
    assert waves.shape==(6,s.SR*64,2)
    envelope()
    full=waves.sum(axis=0)
    data={'song':'风寄归帆','parts':s.report,'samples':len(full),'peak':float(abs(full).max()),
          'rms_db':float(20*np.log10(full.std())),'seam':float(abs(full[0]-full[-1]).max())}
    bound=np.abs(waves).sum(axis=0).max()
    assert bound<.99 and data['peak']<.96 and -23<data['rms_db']<-15
    data['any_subset_peak_bound']=float(bound)
    out=s.BASE/'checks/ten'
    out.mkdir(parents=True,exist_ok=True)
    (out/'ensemble.json').write_text(json.dumps(data,ensure_ascii=False,indent=2),'utf8')
    print('All six parts',data['rms_db'],data['peak'],data['seam'],bound)
