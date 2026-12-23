"""Key and register the four supplied action drawings against the original idle.

Run from the project root, with --check to compare generated pixels to the
existing PNGs without writing. No input or idle image is ever re-encoded.
"""
from pathlib import Path
from hashlib import sha256
import argparse
import json

import numpy as np
from PIL import Image, ImageDraw, ImageOps
from scipy import ndimage as nd

from build_stag import key, read_sheet, ROOT, DEST

SOURCE = ROOT / "assets/raw/boss_stag_actions.jpg"
ORIGINAL = DEST / "stag.png"
WIND = ROOT / "assets/sprites/stag_wind.png"
AUDIT = ROOT / "checks/stag"
ACTIONS = ("attack", "cast", "roar", "break")
MIRROR = {"cast", "break"}
TILE = (1168, 876)
CANVAS = (897, 591)
BASE = 569
SCALE = 547 / 812  # The upright roar is as tall as the original 547 px stag.
STEP = 5.3 / 547
# Nose and tail landmarks in the supplied cells. Facing is checked after mirroring.
PROFILE = {"attack": (808, 315), "cast": (450, 805), "roar": (677, 358), "break": (369, 875)}
# Independent landmarks measured on the four right-facing renders. A second
# mirror or the wrong cell leaves the expected eye displaced or transparent.
EYES = {"attack": (666,382), "cast": (536,189), "roar": (494,191), "break": (623,346)}

def checksum(p):
    return sha256(p.read_bytes()).hexdigest()

def clean_fringe(frame):
    # JPEG chroma subsampling leaves a second, *dark* green outline. Limit
    # the correction to pixels bordering transparency. A patch of yellow
    # greens identifies the real moss, where a green tint is intentional.
    pixels = np.asarray(frame, dtype=np.int16).copy()
    r,g,b,a = pixels.transpose(2,0,1)
    solid = a>0
    edge = solid & ~nd.binary_erosion(solid, iterations=4)
    reference = np.maximum(r,b)
    moss = solid & (r>44) & (g>r-8) & (g<r+43) & (r>b+12) & (g-b>25) & (g<190)
    nearby = nd.binary_dilation(moss, iterations=3)
    spill = edge & (g-reference>38) & (g-b>49) & (g>r*1.30)
    # Leave alpha and every detached island intact, including tiny sparks.
    g[spill] = (reference+np.where(nearby,27,7))[spill]
    return Image.fromarray(pixels.astype(np.uint8)),int(spill.sum())

def support(frame):
    # Measure only the connected body. Retain every detached leaf in the PNG.
    mask = np.asarray(frame)[:, :, 3] > 127
    labels, _ = nd.label(mask, structure=np.ones((3, 3)))
    sizes = np.bincount(labels.ravel())
    body = labels == (1 + sizes[1:].argmax())
    y = np.where(body.any(1))[0]
    base = int(y[-1]) + 1
    span = round((base - int(y[0])) * .105)
    footprint = np.flatnonzero(body[base-span:base].any(0))
    runs = [r for r in np.split(footprint, np.where(np.diff(footprint)>1)[0]+1) if len(r)>span*.28]
    assert len(runs) >= 2
    heels = []
    for group in (runs[0], runs[-1]):
        lowest = int(np.where(body[:, group].any(1))[0][-1]) + 1
        hoof = group[body[lowest-round(span*.20):lowest, group].any(0)]
        heels.append(float((hoof[0]+hoof[-1]+1)*.5))
    return sum(heels)*.5, base, int(y[0]), heels

def wind_map(idle, check):
    # A single data channel, sampled nearest, separates tiny detached leaves
    # from the stag. The shader takes all colors from the original idle PNG.
    alpha = np.asarray(idle)[:,:,3]
    regions,total = nd.label(alpha>0, structure=np.ones((3,3)))
    trunk = np.bincount(regions.ravel())[1:].argmax()+1
    loose = (regions>0) & (regions!=trunk)
    assert 2000 < loose.sum() < 6000 and total>40
    wind = np.uint8(loose)*255
    if check:
        assert np.array_equal(np.asarray(Image.open(WIND)),wind)
    else:
        WIND.parent.mkdir(exist_ok=True,parents=True)
        Image.fromarray(wind).save(WIND)
    return dict(islands=total-1,pixels=int(loose.sum()),sha256=checksum(WIND))

def audit_pixels(dst):
    r, g, b, a = np.asarray(dst, dtype=np.int16).transpose(2,0,1)
    excess = g-np.maximum(r,b)
    mask = a>0
    report = {"screen": int((mask & (g>180) & (excess>75)).sum()),
              "moss": int((mask & (g>52) & (g<177) & (g>r) & (b<g-22)).sum()),
              "rune": int((mask & (b>=176) & (g>185) & (r<183)).sum()),
              "gold": int((mask & (r>=196) & (g>134) & (b<132)).sum())}
    assert report["screen"]==0
    return report

def register(frame, name, data):
    x, bottom, _, hooves = support(frame)
    w, h = CANVAS
    # The Godot Sprite3D offset is 273.5 for both canvases. The taller canvas
    # allows room below the hooves for the loose leaves in the stunned pose.
    inv = 1/SCALE
    result = frame.transform(CANVAS, Image.Transform.AFFINE,
        (inv,0,x-w*.5*inv,0,inv,bottom-BASE*inv),Image.Resampling.NEAREST)
    if name in MIRROR:
        result=ImageOps.mirror(result)
    cx, foot, top, output_hooves = support(result)
    assert foot==BASE and abs(cx-w*.5)<=.25,(name,cx,foot)
    l,t,r,b=result.getbbox()
    assert min(l,t,w-r,h-b)>6, "sprite cut off"
    visible=audit_pixels(result)
    for label,source in (("rune","rune"),("gold","gold"),("moss","leaf")):
        assert visible[label] >= data["protected"][source]*SCALE**2*.75,(name,label)
    nose,tail=PROFILE[name]
    sign=-1 if name in MIRROR else 1
    assert (nose-tail)*sign>0
    ex,ey=EYES[name]
    er,eg,eb,ea=np.asarray(result.crop((ex-12,ey-12,ex+12,ey+12))).transpose(2,0,1)
    assert ex>cx and np.min(ea)>200,(name,"face alignment")
    assert ((eg>150)&(eb>120)&(eb>er)).sum() >= (12 if name=="break" else 70),(name,"eye")
    assert np.asarray(result)[ey-12:ey+12,w-ex-12:w-ex+12,3].mean()<170,(name,"direction")
    data.update(mirrored=name in MIRROR, facing="right", source_hooves=hooves,
        source_base=bottom, source_center=x, output_bounds=(l,t,r,b),
        output_hooves=output_hooves, center=cx, base=foot, body_height=foot-top,
        sprite_offset=[w*.5-cx,foot-h*.5],
        height_m=round(STEP*(foot-top),4), output=visible)
    return result

def main(check=False):
    # Git checkouts omit the historical QA report. Keep its two input hashes
    # here so a fresh clone still rejects modified art before processing it.
    manifest = ROOT / "checks/journey/protected.json"
    guard = json.loads(manifest.read_text(encoding="utf-8-sig")) if manifest.is_file() else {
        "assets/raw/boss_stag_actions.jpg": "c325a51fa78c3b3ede51935cac7626cee89d1e5415d9a19acebf090fc6f53b71",
        "assets/characters/boss/stag.png": "74047b0b4635efeac3684b8acdf9300a271929257bbc4f29d0bc966c76b880c3",
    }
    for p in (SOURCE, ORIGINAL):
        if checksum(p) != guard[p.relative_to(ROOT).as_posix()]:
            raise ValueError(f"Review changed artwork before processing: {p.name}")
    src=read_sheet(SOURCE)
    tw,th=TILE
    assert src.size==(2*tw,2*th)
    idle=Image.open(ORIGINAL).convert("RGBA")
    idle_x,idle_y,idle_top,_=support(idle)
    assert idle.size==(421,551) and (idle_x,idle_y,idle_top)==(207.,549,2)
    assert idle_y-idle.height*.5==BASE-CANVAS[1]*.5==273.5
    stats={"source":SOURCE.name,"sha256":checksum(SOURCE),"idle_sha256":checksum(ORIGINAL),
           "size":src.size,"canvas":CANVAS,"scale":SCALE,"pixel_size":STEP,
           "idle_offset":[idle.width*.5-idle_x,idle_y-idle.height*.5],
           "origin":[CANVAS[0]/2,BASE],"wind":wind_map(idle,check),"actions":{}}
    samples={}
    for i,name in enumerate(ACTIONS):
        x,y=i%2*tw,i//2*th
        tile=src.crop((x,y,x+tw,y+th))
        image,meta=key(tile)
        image,meta["rim_corrected"]=clean_fringe(image)
        out=register(image,name,meta)
        dest=DEST/("stag_"+name+".png")
        if check:
            assert np.array_equal(np.asarray(Image.open(dest)),np.asarray(out)), name
        else:
            out.save(dest)
        meta["sha256"]=checksum(dest)
        stats["actions"][name]=meta
        samples[name]=out
        print(name,"anchor",meta["center"],meta["base"],"height",meta["height_m"],"m",meta["output"])
    if not check:
        AUDIT.mkdir(exist_ok=True,parents=True)
        # Two background colors and a shared ground line help expose key spill
        # and pose-dependent height changes without changing the actual art.
        view=Image.new("RGB",(CANVAS[0]*2,CANVAS[1]*4))
        draw=ImageDraw.Draw(view)
        for row,(name,pic) in enumerate(samples.items()):
            ty=row*CANVAS[1]
            for j,color in enumerate(("#102335","#e2d4bf")):
                tx=j*CANVAS[0]
                view.paste(color,(tx,ty,tx+pic.width,ty+pic.height))
                draw.line((tx+14,ty+BASE,tx+pic.width-14,ty+BASE),fill="#90764b")
                draw.line((tx+448,ty+BASE,tx+448,ty+BASE+14),fill="#e38c40",width=2)
                view.paste(pic,(tx,ty),pic)
                draw.text((tx+16,ty+15),name.upper(),fill="#ddaa66" if not j else "#403126")
        view.save(AUDIT/"matte.png")
        (AUDIT/"matte.json").write_text(json.dumps(stats,indent=2),encoding="utf8")
    elif (AUDIT/"matte.json").is_file():
        assert json.loads(json.dumps(stats))==json.loads((AUDIT/"matte.json").read_text("utf8"))
    else:
        # Same v6 report, canonicalized before hashing. No QA files in Git.
        encoded = json.dumps(stats, sort_keys=True, separators=(",", ":"), allow_nan=False)
        expected = "e9e793d2e4da4d25480a841d7b86664750de78ff9e3083af23cb1ab74dd6ea1b"
        if sha256(encoded.encode("ascii")).hexdigest() != expected:
            raise ValueError("Stag measurements differ from the v6 reference report")
    print("STAG MATTE PASS")

if __name__=="__main__":
    parser=argparse.ArgumentParser()
    parser.add_argument("--check",action="store_true")
    main(parser.parse_args().check)
