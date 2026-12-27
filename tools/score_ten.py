"""原创战斗曲《云端有信》。24 small 6/4 measures rendered as two
sample-aligned layers using the project's instrument and reverb library."""
import json
import numpy as np
import compose as s
from compose import note, mix, phrase, drums
from score_seven import metal

# Roots, harp figures and upper lines are independently voiced. The second
# stem adds the airship drums, answers in brass and an octave countermelody.
HARMONY=[
    (38,[50,57,64,65,69]),(34,[53,58,62,67,69]),(41,[53,60,64,67,69]),(36,[48,55,62,64,67]),
    (43,[50,55,60,62,70]),(41,[53,57,60,65,69]),(34,[50,53,58,62,65]),(33,[52,57,61,64,70]),
    (46,[53,58,60,65,69]),(48,[55,60,64,67,72]),(45,[53,57,64,69,72]),(38,[53,57,62,65,69]),
    (39,[51,55,62,65,70]),(34,[53,58,62,65,72]),(43,[50,55,58,62,69]),(33,[52,57,61,64,69]),
    (38,[50,57,62,65,69]),(41,[53,60,64,67,72]),(43,[50,55,58,62,65]),(36,[52,55,60,62,67]),
    (46,[50,58,65,69,72]),(41,[53,57,60,64,69]),(40,[52,55,58,62,69]),(33,[52,57,61,64,69])]
LINES=[
    [0,69,76,77,74,69],[70,72,74,0,77,79],[81,76,72,76,77,76],[74,72,0,67,71,72],
    [74,70,69,67,74,70],[69,72,77,0,76,72],[70,65,67,69,74,72],[73,76,70,69,0,64],
    [65,70,77,81,79,77],[76,79,83,84,0,79],[76,81,77,72,76,81],[77,74,69,0,72,74],
    [75,79,82,77,74,75],[77,72,70,0,74,77],[79,74,70,69,67,70],[69,76,73,64,0,76],
    [81,74,77,76,0,69],[72,76,79,84,81,79],[82,79,74,70,77,74],[76,79,72,0,67,64],
    [70,72,77,74,65,69],[72,69,64,60,0,65],[64,67,70,74,76,70],[69,73,76,0,64,69]]
RHYTHM=[[1.5,.5,1.,1.5,.5,1.],[2.,.5,.5,1.,.5,1.5],[1.,.5,1.5,1.,1.5,.5],[1.5,.5,1.5,.5,1.,1.]]

def flight(storm):
    s.rng=np.random.default_rng(64081+storm)
    s.begin(135,144)
    for i,(root,h) in enumerate(HARMONY):
        at=i*6
        line=LINES[i]
        rhythm=RHYTHM[i%4]
        if storm:
            for j in [0,1.5,2.5,3,4,5.5]:
                drums(at+j,'taiko',.55 if j in [0,3] else .28,.17 if j>=3 else -.12)
            drums(at,'low',.59)
            drums(at+4.5,'snare',.22,.27)
            if i%4==0:drums(at,'crash',.32,-.22)
            if i%4==3:
                for j in range(6):drums(at+4.5+.25*j,"snare",.076+.021*j,-.44+.13*j)
            for j in range(12):
                pitch=[h[0],h[1],h[2],h[4],h[3],h[1]][j%6]
                note(at+.5*j,.32,pitch+12,'viol',.11 if j%3 else .189,.36)
            note(at,2.46,root+12,'horn',.24,-.27)
            note(at+3.,1.68,h[1],'horn',.19,.18)
            phrase(at,[(k-12 if k else 0,d) for k,d in zip(line,rhythm)],"horn",.27,-.13,.89)
        else:
            note(at,5.82,root,"bow",.26,-.04)
            for j,k in enumerate(h[:4]):
                note(at+.026*j,5.72,k,"air",.105,.147*(-1)**j)
            for j,k in enumerate([0,1,2,4,3,2,1,0,3,2,1,2]):
                note(at+.5*j,.44,h[k]+(12 if i>=8 and j in (4,8,11) else 0),"harp",
                     .177 if j%3 else .234,(-.4 if j<6 else .28))
            if i%2==0:mix(at,metal(h[3]+12,2.75),.113,.28)
            drums(at,'low',.25)
            drums(at+3,'taiko',.17,-.26)
            voice="flute" if i<8 or i>=20 else "viol"
            phrase(at, list(zip(line,rhythm)),voice,.245,.07,.968)
            if i%4==3:
                phrase(at+4.5,[(h[3]+12,.5),(h[1]+12,.5),(h[2]+12,.5)],'glass',.119,-.39)
    s.master("ten_squall" if storm else "ten_flight",.24 if storm else .31,.077 if storm else .112)

if __name__=="__main__":
    for layer in [False,True]:flight(layer)
    assert s.report["ten_flight"]["frames"]==s.report["ten_squall"]["frames"]
    qa=s.BASE/"checks/ten"
    qa.mkdir(parents=True,exist_ok=True)
    (qa/"music.json").write_text(json.dumps(s.report,indent=2),"utf8")
