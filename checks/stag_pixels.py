"""Look at real 1280x720 Godot frames, independently of the GDScript clocks.

The camera does not move between the two samples captured by checks/stag.gd.
Track texture details by normalized correlation. A single rigid translation,
an unchanged idle PNG, or a masked-out leaf cannot satisfy all three groups.
"""
from pathlib import Path
import hashlib
import json

import numpy as np
from PIL import Image

QA = Path(__file__).resolve().parent / "journey"
REGIONS = {
    "hoof_l": (399,428,23,23), "hoof_r": (459,428,24,23),
    "chest": (393,298,65,55), "antler_l": (313,152,51,53), "antler_r": (475,151,64,65),
    "leaf_l": (321,312,19,23), "leaf_r": (522,320,16,27),
    "tip_l": (280,210,17,14), "tip_r": (550,186,14,21)
}

def read(tag):
    path=QA/("stag_"+tag+".png")
    with Image.open(path) as im:
        assert im.size==(1280,720)
        return np.asarray(im.convert("RGB"))

def shift(a,b,region,pad=13):
    x,y,w,h=region
    first=a[y:y+h,x:x+w].astype(np.float32)
    first-=first.mean(axis=(0,1),keepdims=True)
    window=b[y-pad:y+h+pad,x-pad:x+w+pad]
    patches=np.lib.stride_tricks.sliding_window_view(window,(h,w),axis=(0,1))
    patches=patches.transpose(0,1,3,4,2).astype(np.float32)
    patches-=patches.mean(axis=(2,3),keepdims=True)
    energy=np.sqrt((patches*patches).sum((2,3,4))*(first*first).sum())
    similarity=(patches*first).sum((2,3,4))/np.maximum(energy,.01)
    dy,dx=np.unravel_index(similarity.argmax(),similarity.shape)
    return [int(dx-pad),int(dy-pad),round(float(similarity[dy,dx]),3)]

def main():
    report=json.loads((QA/"stag.json").read_text("utf8"))
    assert report["pass"] and report["impulses"]>=18 and report["weak_frames"]>=600
    a,b=read("idle"),read("exhale")
    shifts={key:shift(a,b,area) for key,area in REGIONS.items()}
    for key,(dx,dy,score) in shifts.items():
        assert score>.37, (key,dx,dy,score)
        length=np.hypot(dx,dy)
        if key.startswith("hoof"):
            assert length==0, (key,dx,dy)
        elif key.startswith(("leaf","tip")):
            assert 3<=length<=13, (key,dx,dy)
        else:
            assert 1<=length<=6, (key,dx,dy)
    assert shifts["chest"][:2]!=shifts["leaf_r"][:2]
    assert shifts["tip_l"][:2]!=shifts["tip_r"][:2]
    records={}
    for name in ("attack","cast","roar","break","contact","orbit_left","orbit_sweep"):
        image=read(name)
        path=QA/("stag_"+name+".png")
        clipped=float((image.min(axis=2)>=252).mean())
        assert image.std()>25 and clipped<.025, (name,clipped)
        if name.startswith("orbit_"):
            # The old leftmost shot swept through an oak. The face and chest
            # must be bright, textured and have the characteristic teal runes.
            panel=image[151:418,537:786].astype(np.int16)
            r,g,b=panel.transpose(2,0,1)
            assert panel.mean()>74 and panel.std()>36,(name,"covered")
            assert ((g-r>31)&(g>180)&(b>147)).sum()>450,(name,"missing runes")
        records[name]=dict(sha256=hashlib.sha256(path.read_bytes()).hexdigest(),
                           white_percent=round(clipped*100,4))
    assert len({v["sha256"] for v in records.values()})==len(records)
    result=dict(motion=shifts,shots=records)
    (QA/"stag_pixels.json").write_text(json.dumps(result,indent=2),encoding="utf8")
    print("STAG PIXELS PASS",shifts)

if __name__=="__main__":
    main()
