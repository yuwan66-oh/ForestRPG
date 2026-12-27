"""Original score 《灯落在第几页》, twenty 5/4 measures, 75 beats per minute.
The backwards clock plays two quiet ceramic ticks in the rest after beat 3.
"""
import json
import numpy as np
import compose as s

SHELVES=[
    [41,48,55,60,64], [40,47,55,59,62], [38,45,53,60,64], [34,41,53,57,60],
    [41,48,52,57,64], [45,52,55,59,64], [43,50,55,58,65], [36,43,52,58,62],
    [38,45,53,60,64], [36,43,52,55,62], [34,41,53,57,64], [33,40,52,55,61],
    [38,45,53,57,64], [41,48,52,60,67], [43,50,53,58,65], [46,53,57,60,65],
    [45,52,55,60,64], [43,50,53,58,62], [36,43,53,58,62], [36,43,52,55,60]]
MOTIFS=[
    [0,76,79,77,72], [71,0,74,67,0], [69,72,76,0,69], [65,69,72,0,74],
    [72,0,67,69,76], [79,76,0,71,72], [74,0,70,67,65], [64,67,70,0,72],
    [77,76,72,69,0], [76,79,74,71,0], [69,72,77,76,69], [73,0,76,79,76],
    [81,77,76,0,72], [67,72,76,79,0], [77,74,70,67,74], [72,0,69,70,65],
    [64,67,72,76,0], [74,70,67,0,65], [62,65,70,0,74], [67,64,60,0,72]]
GATES=[[1.5,.5,1.,1.5,.5],[2.,.5,.5,.75,1.25],[1.,1.,.75,1.25,1.],[1.5,1.,.5,1.,1.]]

def porcelain(key):
    t=np.arange(round(2.16*s.SR))/s.SR
    f=440*2**((key-69)/12)
    wave=sum(g*np.sin(np.pi*2*t*f*r)*np.exp(-t*d) for r,g,d in
             [(1,.72,2.67),(2.002,.34,4.6),(3.94,.115,6.51),(5.67,.09,12.)])
    return wave*np.minimum(1,t*290)*np.minimum(1,(2.16-t)*11)

def pages():
    s.rng=np.random.default_rng(71207)
    s.begin(75,100)
    for i,(bass,mid,a,b,c) in enumerate(SHELVES):
        at=i*5
        s.note(at,4.87,bass,'bow',.104,-.21)
        s.note(at+.04,2.78,mid,'harp',.134,.17)
        for j,k in enumerate([a,b,c,b,mid,b,a]):
            s.note(at+.018+(.0,.5,1.5,2.25,3.,3.5,4.5)[j],.89,k,'harp',.078,-.49+.13*j)
        if i in range(4,16):
            s.note(at+.23,4.29,b,'air',.069,.43)
            s.note(at+.39,4.08,a,'bow',.051,-.42)
        line=list(zip(MOTIFS[i],GATES[i%4]))
        if i in range(8,16):
            s.phrase(at,line,'flute',.097,.08,.93)
            s.mix(at+3.5,porcelain(c+12),.076,.48)
            s.mix(at+4.5,porcelain(b+12),.064,-.48)
        else:
            time=at
            for j,(key,dur) in enumerate(line):
                if key:s.mix(time,porcelain(key),.196,(-.12 if j%2 else .12))
                time+=dur
        for j in [0.,.5]:
            s.mix(at+3.14+j,porcelain(c+19 if not j else b+17),.016,.66-2*j)
    s.master("ten_pages",.43,.091)

if __name__=="__main__":
    pages()
    qa=s.BASE/"checks/ten"
    qa.mkdir(parents=True,exist_ok=True)
    (qa/"pages_audio.json").write_text(json.dumps(s.report,indent=2),"utf8")
