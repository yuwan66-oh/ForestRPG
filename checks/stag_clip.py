"""Encode and audit an uncut 1x Godot performance, including both audio buses."""
from pathlib import Path
import json
import subprocess
from hashlib import sha256

import numpy as np
import soundfile as sf

import media_test
from reel import DELIVERY,FPS,RATE,STEP,check_take,probe

HERE=Path(__file__).resolve().parent/"stag"
SOURCE=HERE/"film"
OUTPUT=DELIVERY/"Lantern-Traveler-Stag.mp4"

def ffmpeg(*options):
    subprocess.run(["ffmpeg","-hide_banner","-nostdin","-y","-v","error",*map(str,options)],check=True)

def main():
    report=json.loads((HERE/"take.json").read_text("utf8"))
    assert report["pass"] and report["beats"][0][2]=="idle"
    log=(HERE/"capture.log").read_text("utf-8-sig")
    assert log.count("lost 0")==2 and "STAG CLIP PASS" in log
    assert not any(w in log for w in ("ERROR:","WARNING:","FAILED","leaked at exit"))
    ffmpeg("-i",SOURCE/"timer.avi","-map","0:a","-c:a","copy",SOURCE/"timer.wav")
    samples,rate=sf.read(SOURCE/"timer.wav",dtype="float32",always_2d=True)
    assert rate==RATE and len(samples)%STEP==0
    total=len(samples)//STEP
    check_take(log,report,total)
    # The first few boot frames precede the loaded arena. The remaining
    # take, including contact pauses, plays without a cut or time change.
    first=report["beats"][0][0]+2
    n=total-first
    assert 22*FPS<=n<=42*FPS
    wave=SOURCE/"live.wav"
    sf.write(wave,samples[first*STEP:],RATE,subtype="PCM_24")
    buses={}
    for key in ("Foley","Score"):
        bus=np.fromfile(SOURCE/(key+".f32"),dtype="<f4")
        assert np.isfinite(bus).all() and abs(len(bus)/(2*STEP)-total)<40
        db=20*np.log10(np.std(bus))
        assert -54.<db<0.
        buses[key]=round(float(db),2)
    DELIVERY.mkdir(exist_ok=True,parents=True)
    vf=(f"trim=start_frame={first}:end_frame={total},setpts=N/({FPS}*TB),"
        "scale=iw:ih:in_range=pc:out_range=tv:out_color_matrix=bt709,format=yuv420p,"
        f"fade=t=out:s={n-18}:n=17")
    ffmpeg("-i",SOURCE/"master.mkv","-i",wave,"-map","0:v","-map","1:a","-vf",vf,
           "-metadata","title=提灯旅人 · 苍林鹿神 | 六回合实战","-c:v","libx264","-crf","15",
           "-threads","5","-preset","medium","-pix_fmt","yuv420p","-r",FPS,
           "-colorspace","bt709","-color_primaries","bt709","-color_trc","bt709","-tag:v","avc1",
           "-c:a","aac","-b:a","224k","-ar",RATE,"-movflags","+faststart",OUTPUT)
    stats=probe(OUTPUT,n)
    info=media_test.probe(OUTPUT,n)
    assert not info["flags"]
    info.update(media_test.audio(OUTPUT,wave))
    names,times=zip(*report["events"])
    source=media_test.samples(SOURCE/"master.mkv",times)
    frames=[t-first for t in times]
    encoded=media_test.samples(OUTPUT,frames)
    quality=-10*np.log10(np.mean(((source-encoded)/255.)**2,axis=(1,2,3)))
    assert len(quality)>=17 and quality.min()>30,quality
    info["keyframes"]={k:{"seconds":round(t/FPS,4),"psnr":round(float(q),2)} for k,t,q in zip(names,frames,quality)}
    info["audio_rms_db"]=buses
    info["sha256"]=sha256(OUTPUT.read_bytes()).hexdigest()
    info.update(stats)
    (HERE/"clip.json").write_text(json.dumps(info,indent=2),encoding="utf8")
    print("STAG CLIP MEDIA PASS",stats,info["audio_offset_samples"],buses,"minimum PSNR",float(quality.min()))

if __name__=="__main__":
    main()
