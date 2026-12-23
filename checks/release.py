"""Validate the game, original stills, audio masters and movies together.
Use --stills before the encode to build the screenshot set independently.
"""
import argparse
import hashlib
from io import BytesIO
import json
from pathlib import Path
import zipfile

import numpy as np
from PIL import Image
import soundfile as sf

from portable import ROOT, QA, PACKAGE, content
from reel import check_take

STILLS=[
    ("标题 · 提灯旅人","journey_title"),
    ("森荫镇","journey_town"),
    ("榛伯的委托","journey_request"),
    ("藏在栅栏边的护符","journey_charm"),
    ("炉火旅店","journey_room"),
    ("柜台前的热茶","journey_hearth"),
    ("随身行囊","journey_pack"),
    ("旅途手记 · 林道地图","trail_map"),
    ("暮色木桥","journey_bridge"),
    ("巡逻的萤孢灵","journey_patrol"),
    ("林间热身战","journey_warm"),
    ("篝火独白","journey_camp"),
    ("古老石拱门","journey_arch"),
    ("苍林鹿神","journey_arena"),
    ("枝角突袭 · 低头蓄势","stag_attack"),
    ("提灯前的交锋","stag_contact"),
    ("破防碎晶","journey_break"),
    ("垂角 · 护盾破碎","stag_break"),
    ("晨曦提灯 · 圣辉斩","journey_ultimate"),
    ("六段会心","journey_slash"),
    ("极光初现 · 环绕祭坛","stag_orbit_sweep"),
    ("苍林长鸣 · 极光","stag_roar"),
    ("星陨蓄力","stag_warning"),
    ("战斗补给","journey_item"),
    ("星陨森潮 · 昂首施法","stag_cast"),
    ("森林归宁","journey_dawn"),
    ("凯旋回镇","journey_parade"),
    ("森荫守护者","journey_guardian_2"),
    ("拾忆齐全","journey_journal"),
    ("觉醒试炼","hard"),
]

def read(name):
    return json.loads((QA/(name+".json")).read_text(encoding="utf-8-sig"))

def checksum(file):
    h=hashlib.sha256()
    with file.open("rb") as f:
        for block in iter(lambda:f.read(2**20),b""):
            h.update(block)
    return h.hexdigest()

def stills():
    frames=[]
    with zipfile.ZipFile(PACKAGE/"Lantern-Traveler-Stills.zip","w") as z:
        for index,(title,name) in enumerate(STILLS,1):
            p=QA/(name+".png")
            rgb=np.asarray(Image.open(p).convert("RGB"))
            assert rgb.shape==(720,1280,3) and rgb.std()>24,name
            clipped=float((rgb.min(axis=2)>=252).mean())
            assert clipped<.09,(name,clipped)
            z.write(p,f"{index:02d} {title}.png")
            frames.append({"scene":title,"file":p.name,"sha256":checksum(p),"white_percent":round(clipped*100,4)})
    assert len(set(f["sha256"] for f in frames))==len(frames)
    (QA/"stills.json").write_text(json.dumps(frames,ensure_ascii=False,indent=2),encoding="utf8")
    print("STILLS PASS",len(frames),"max white percent",max(i["white_percent"] for i in frames))

def game():
    for name,expected in read("protected").items():
        assert checksum(ROOT/name)==expected,name
    imports=list((ROOT/"assets").rglob("*.png.import"))
    assert len(imports)==len(list((ROOT/"assets").rglob("*.png")))==211
    for f in imports:
        text=f.read_text("utf8")
        assert "compress/mode=0" in text and "mipmaps/generate=false" in text,f
    with zipfile.ZipFile(PACKAGE/"ForestRPG-Godot.zip") as z:
        assert z.testzip() is None
        assert z.namelist()==["ForestRPG/"+p.relative_to(ROOT).as_posix() for p in content()]
        for item in z.namelist():
            assert item.startswith("ForestRPG/") and "/raw/" not in item and "/.godot/" not in item
            path=ROOT/item.split("/",1)[1]
            assert z.read(item)==path.read_bytes(),item
    print("GAME PASS",len(imports),"textures")

def masters():
    with zipfile.ZipFile(PACKAGE/"Lantern-Traveler-Music.zip") as z:
        assert z.testzip() is None
        files=[f for f in z.namelist() if f.endswith(".flac")]
        assert len(files)==3 and z.read("苍林之歌.m3u8").decode("utf8").splitlines()[1:]==files
        for song,duration in zip(files,[64,90,60]):
            raw=z.read(song)
            assert raw==(QA/"audio-master"/song).read_bytes()
            full,sr=sf.read(BytesIO(raw),dtype="float32")
            assert full.shape==(sr*duration,2)
            with sf.SoundFile(BytesIO(raw)) as f:
                assert f.channels==2 and f.subtype=="PCM_24" and f.samplerate==32000 and f.frames==32000*duration
                for sec in [duration-1,7,31,3]:
                    f.seek(sec*sr)
                    assert np.array_equal(f.read(800,dtype="float32"),full[sec*sr:sec*sr+800])
            print("FLAC SEEK PASS",song,duration)

def final():
    sources=["stage5-final","5G5","stage5-release","clean3_import","clean3_play","restart","capture_rgb","performance",
             "stag-release","antler2_import","antler2_play","stag-rush","stag-rise","stag-orbit"]
    for label in sources:
        log=(QA/(label+".log")).read_text("utf-8-sig")
        assert not any(word in log for word in ["ERROR:","WARNING:","SCRIPT ERROR","FAILED","leaked at exit"]),label
    assert "SUITE PASS" in (QA/"stage5-final.log").read_text("utf8")
    log=(QA/"stage5-release.log").read_text("utf8")
    assert "SUITE PASS stage5-release" in log and log.count(">>> ")==23
    assert "FRESH CACHE PASS" in (QA/"clean3_play.log").read_text("utf8")
    log=(QA/"stag-release.log").read_text("utf8")
    assert "SUITE PASS stag-release" in log and log.count(">>> ")==24
    assert all(marker in log for marker in ["STAG MATTE PASS","STAG MOTION PASS","STAG PIXELS PASS","ALTERNATE PASS"])
    cold=(QA/"antler2_play.log").read_text("utf8")
    assert min(t["gap"] for t in read("stag")["trees"].values())>=.5
    assert "FRESH CACHE PASS" in cold and "STAG MOTION PASS" in cold and "JOURNEY PASS" in cold
    assert len(STILLS)==30 and read("stag")["pass"]
    assert "res://scripts/battle/stag.gdshader" in read("materials")["shaders"]
    for key,meta in read("stag_pixels")["shots"].items():
        assert checksum(QA/("stag_"+key+".png"))==meta["sha256"]
    stag=json.loads((QA.parent/"stag"/"clip.json").read_text("utf8"))
    assert not stag["flags"] and len(stag["keyframes"])>=17
    orbit=json.loads((QA.parent/"stag"/"orbit.json").read_text("utf8"))
    assert set(orbit)=={"full","preview","stag"}
    assert all(not item["obstructions"] and item["sampled"]==122 for item in orbit.values())
    timing=json.loads((QA.parent/"stag"/"timing.json").read_text("utf8"))
    assert timing["pass"] and len(timing["by_beat"])==10 and timing["hitstop_render_frames"]>0
    live_log=(QA.parent/"stag"/"timing.log").read_text("utf-8-sig")
    assert "STAG TIMING PASS" in live_log and not any(x in live_log for x in ("ERROR:","WARNING:","FAILED"))
    performance=json.loads((QA.parent/"stag"/"take.json").read_text("utf8"))
    stag_log=(QA.parent/"stag"/"capture.log").read_text("utf-8-sig")
    check_take(stag_log,performance,performance["beats"][0][0]+2+int(stag["nb_frames"]))
    assert checksum(PACKAGE/"Lantern-Traveler-Stag.mp4")==stag["sha256"]
    assert stag["min_correlation"]>.93 and max(map(abs,stag["audio_offset_samples"]))<=2
    assert "RESTART PASS" in (QA/"restart.log").read_text("utf8")
    assert "TIMING PASS" in (QA/"performance.log").read_text("utf8")
    assert len(read("performance")["results"])==15
    capture=(QA/"capture_rgb.log").read_text("utf8")
    assert "JOURNEY PASS" in capture and capture.count("lost 0")==2
    assert read("materials")["counts"]["issues"]==0
    for tag in ["journey","take_rgb"]:
        d=read(tag)
        assert d["view_frames"]>1800 and min(t["gap"] for t in d["trees"].values())>=.5
        assert d["route_pass"] and d["guardian"] and len(d["objects"])==3 and len(d["turns"])==12
        assert all(d["flags"].get(k) for k in ["guardian","cleared","verse","baker","oath","host","camp","spirit","wind"])
    assert read("journey")["turns"]==read("take_rgb")["turns"]
    assert read("journey")["events"]==read("take_rgb")["events"]
    stats=read("reel")
    check_take(capture,read("take_rgb"),int(stats["full"]["nb_frames"]))
    assert 60<=float(stats["preview"]["duration"])<=90
    for label,filename in [("preview","Lantern-Traveler.mp4"),("full","Lantern-Traveler-Full.mp4")]:
        movie=PACKAGE/filename
        media=read("media_check")[label]
        assert not media["flags"] and media["frames"]==int(stats[label]["nb_frames"])
        assert len(media["scene_psnr_480x270"])>=26 and media["min_correlation"]>.93
        assert stats[label]["bytes"]==movie.stat().st_size
    assert (QA/"showcase.html").is_file()
    player=read("output/playwright/test")
    assert len(player["videos"])==3 and not player["errors"] and player["shots"]==30 and player["songs"]==3
    assert player["stag"]=={"actual_frames":[225,226,225,0,int(stag["nb_frames"])-1],"rate":.5,"restored":1}
    print("REGRESSION, CAPTURE, VIDEO AND SHOWCASE PASS")
    paths=sorted(f for f in PACKAGE.iterdir() if f.suffix in [".zip",".mp4"])
    assert len(paths)==6
    for path in paths:
        if path.suffix==".zip":
            with zipfile.ZipFile(path) as z:assert z.testzip() is None
    hashes=[f"{checksum(p)}  {p.name}" for p in paths]
    (PACKAGE/"SHA256SUMS.txt").write_text("\n".join(hashes)+"\n",encoding="ascii")
    print("RELEASE PASS",len(paths),"artifacts")

if __name__=="__main__":
    cli=argparse.ArgumentParser()
    cli.add_argument("--stills",action="store_true")
    cli.add_argument("--music",action="store_true")
    args=cli.parse_args()
    if args.music:masters()
    else:
        stills()
        game()
        if not args.stills:
            masters()
            final()
