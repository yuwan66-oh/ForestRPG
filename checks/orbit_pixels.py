"""Inspect the left approach, sweep and right return of each delivered orbit."""
import argparse
import json
from pathlib import Path
import subprocess
import numpy as np

QA=Path(__file__).resolve().parent/"journey"
STAG=QA.parent/"stag"
OUT=QA/"release"

def read(file):
    return json.loads(file.read_text("utf8"))

def sample(file,frame):
    # Seek before the leftmost view. Sample EVERY frame, including the
    # transition where a large foreground tree could briefly mask the face.
    start=frame-78
    count=122
    video=subprocess.check_output(["ffmpeg","-hide_banner","-v","error","-threads","2",
        "-ss",f"{start/60:.8f}","-i",str(file),"-vf","scale=480:270:flags=area,format=rgb24",
        "-frames:v",str(count),"-an","-f","rawvideo","pipe:1"])
    crop=np.frombuffer(video,dtype=np.uint8).reshape(count,270,480,3)[:,57:157,202:295].astype(np.float32)
    luminance=crop.mean(axis=3)
    mean=luminance.mean(axis=(1,2))
    detail=abs(np.diff(luminance,axis=2)).mean(axis=(1,2))
    r,g,b=crop.transpose(3,0,1,2)
    accents=((g-r>25)&(g>162)&(b>138)).sum(axis=(1,2))
    covered=(mean<69)|(detail<5)|(accents<20)
    result={"first":start,"last":start+count-1,"sampled":count,
        "min_brightness":round(float(mean.min()),2),"min_detail":round(float(detail.min()),2),
        "min_teal":int(accents.min()),"obstructions":(np.where(covered)[0]+start).tolist()}
    print(file.name,result)
    return result

def main():
    cli=argparse.ArgumentParser()
    cli.add_argument("--clip-only",action="store_true")
    args=cli.parse_args()
    key=read(STAG/"clip.json")["keyframes"]["stag_roar"]["seconds"]
    report={"stag":sample(OUT/"Lantern-Traveler-Stag.mp4",round(key*60))}
    if not args.clip_only:
        full=read(QA/"take_rgb.json")["cues"]["aurora"]
        cut=next(c for c in read(QA/"reel.json")["cuts"] if c["from"]<=full<c["until"])
        short=full-cut["from"]+cut["start_frame"]
        report["full"]=sample(OUT/"Lantern-Traveler-Full.mp4",full)
        report["preview"]=sample(OUT/"Lantern-Traveler.mp4",short)
    assert not any(r["obstructions"] for r in report.values()),"obstruction during orbit"
    if not args.clip_only:
        (STAG/"orbit.json").write_text(json.dumps(report,indent=2),encoding="utf8")
    print("ORBIT PASS")

if __name__=="__main__":
    main()
