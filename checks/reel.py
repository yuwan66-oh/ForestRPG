"""Assemble the two Godot Movie Maker deliveries without changing game speed.

Run in the project root after the checks/journey.gd --movie recording.
A cut sheet references replay cue names, not wall-clock times. All images,
the stereo master, the score and the individual effects come from that run.
"""
from __future__ import annotations
import argparse
import json
import math
from pathlib import Path
import subprocess

import numpy as np
import soundfile as sf
from scipy.signal import correlate

ROOT=Path(__file__).resolve().parent / "journey"
FILM=ROOT / "film"
DELIVERY=ROOT / "release"
HIGHLIGHT=DELIVERY / "Lantern-Traveler.mp4"
LONG=DELIVERY / "Lantern-Traveler-Full.mp4"
RATE=48000
FPS=60
STEP=RATE//FPS

def check_take(log,report,frames):
    # The 60 Hz Movie Maker run draws through Score.finish's master fade and
    # mixer drain. At 4.7.2 this adds 18 frames after the final gameplay tick.
    # A minimized window can silently skip draws while input ticks continue.
    expected=report["ticks"]+18
    if frames!=expected or f"RGB frames {expected} saved" not in log:
        raise ValueError(f"Capture incomplete: need {expected} drawn frames, got {frames}. Record again with the game visible.")
    if log.count("lost 0")!=2 or any(s in log for s in ("ERROR:","WARNING:","FAILED","leaked at exit")):
        raise ValueError("Check Godot output and both live audio buses before encoding.")

def scenes(c):
    # [start, end) at 60 fps. From the arch through to the medal the game
    # picture and its stereo mix play uninterrupted.
    return [
        ("提灯旅人",0,c["elder"]+201),
        ("面包坊",c["baker"]-21,c["baker"]+83),
        ("林风护符",c["east"]-37,c["east"]+102),
        ("行囊",c["bag"],c["bag"]+105),
        ("炉火旅店",c["inn"]-63,c["host"]+100),
        ("向北",c["trail"]-139,c["trail"]+12),
        ("木桥与萤孢灵",c["bridge"]-95,c["after_spirit"]-30),
        ("营火",c["camp"]-36,c["camp"]+102),
        ("石拱门至授勋",c["arch"]-65,c["post_elder_end"]-10),
    ]

def info(report):
    spans=scenes(report["cues"])
    out=[]
    cursor=0
    for (label,a,b) in spans:
        out.append({"scene":label,"video_second":round(cursor/FPS,3),"from":a,"until":b,"start_frame":cursor})
        cursor+=b-a
    assert 60*FPS<=cursor<=90*FPS
    return out,cursor

def stem(key):
    path=FILM/(key+".f32")
    with path.open("rb") as f:
        n=f.seek(0,2)//8
    return np.memmap(path,mode="r",dtype="<f4",shape=(n,2))

def audio(spans,n,source):
    music,foley=stem("Score"),stem("Foley")
    window=RATE*2
    # Recover the mixer's fixed look-ahead and bus gains from the saved WAV.
    lag=int(correlate(source[:window,0],music[:window,0]+foley[:window,0],method="fft").argmax()-window+1)
    if not 0<=lag<=1024:raise ValueError("Audio tap drift")
    end=min(len(source)-lag,len(music),len(foley),RATE*20)
    x=np.column_stack([music[:end:8,0],foley[:end:8,0]]).astype(float)
    y=source[lag:lag+end:8,0]
    gains=np.linalg.lstsq(x,y,rcond=None)[0]
    err=float(np.std(y-x@gains)/np.std(y))
    assert err<.02 and min(gains)>.3 and max(gains)<1.5,(lag,gains,err)
    offsets=[]
    for tick in range(0,min(len(source),len(music),len(foley))-window,10*RATE):
        raw=source[tick:tick+window,0]
        tap=music[tick:tick+window,0]+foley[tick:tick+window,0]
        offsets.append(int(correlate(raw,tap,method='fft').argmax()-window+1))
    assert offsets and max(abs(v-lag) for v in offsets)<3,offsets
    samples=n*STEP
    sfx=np.zeros((samples,2),np.float32)
    for span in spans:
        src=span["from"]*STEP
        dst=span["start_frame"]*STEP
        length=(span["until"]-span["from"])*STEP
        count=max(0,lag-src)
        z=sfx[dst:dst+length]
        z[count:]=foley[src+count-lag:src+length-lag]*gains[1]
        k=round(RATE*.021)
        z[:k]*=np.linspace(0,1,k)[:,None]
        z[-k:]*=np.linspace(1,0,k)[:,None]
    tune=np.zeros_like(sfx)
    tune[lag:]=music[:samples-lag]*gains[0]
    # Keep each musical phrase intact as the picture jumps. Both battle cues
    # and the awakening continue at their original frame offsets.
    for index,lead,tail in [(6,44,7),(8,20,24)]:
        point=spans[index]["start_frame"]*STEP
        frame=spans[index]["from"]*STEP
        left=point-lead*STEP
        right=point+tail*STEP
        needed=min(samples-left,len(music)-(frame-lag-lead*STEP))
        take=music[frame-lag-lead*STEP:frame-lag-lead*STEP+needed]*gains[0]
        theta=np.linspace(0,math.pi/2,right-left)[:,None]
        old=tune[left:right]*np.cos(theta)
        tune[left:left+needed]=take
        tune[left:right]=old+tune[left:right]*np.sin(theta)
    mix=tune+sfx
    # Preserve the master limiter exactly during the long continuous shot.
    exact=spans[-1]
    a=exact["start_frame"]*STEP
    b=exact["from"]*STEP
    t=np.linspace(0,1,round(.8*RATE))[:,None]
    k=len(t)
    mix[a:a+k]=mix[a:a+k]*(1.-t)+source[b:b+k]*t
    mix[a+k:]=source[b+k:exact["until"]*STEP]
    k=round(.75*RATE)
    mix[-k:]*=np.cos(np.linspace(0,math.pi/2,k))[:,None]
    peak=float(np.max(np.abs(mix)))
    gain=min(1.,.91/peak)
    mix*=gain
    sf.write(FILM/"short.wav",mix,RATE,subtype="PCM_24")
    meta={"mixer_latency_samples":lag,"offsets":offsets,"reconstruction_error":err,
        "gain":gains.tolist(),"peak":peak,"short_seconds":len(mix)/RATE,
        "master_rms_db":float(20*np.log10(np.std(source))),"score_rms_db":float(20*np.log10(np.std(tune))),
        "foley_rms_db":float(20*np.log10(np.std(sfx)))}
    return meta

def encode(spans,n,rgb=False):
    choose="+".join(f"between(n,{s['from']},{s['until']-1})" for s in spans)
    graph=("[0:v]scale=iw:ih:in_range=pc:out_range=tv:out_color_matrix=bt709,"
        "format=yuv420p,split=2[raw][pick];"
        f"[pick]select='{choose}',setpts=N/({FPS}*TB),fade=t=out:s={n-19}:n=18[preview]")
    cmd=["ffmpeg","-hide_banner","-y","-loglevel","error"]
    if rgb:
        cmd+=["-i",str(FILM/"master.mkv")]
    else:
        cmd+=["-framerate",str(FPS),"-start_number","0","-i",str(FILM/"frame%08d.png")]
    cmd+=["-i",str(FILM/"frame.wav"),"-i",str(FILM/"short.wav"),"-filter_complex",graph]
    for video,channel,title,path in [
        ("[preview]","2:a","提灯旅人 · 苍林之歌 | 冒险实录",HIGHLIGHT),
        ("[raw]","1:a","提灯旅人 · 苍林之歌 | 从启程到旧歌重圆",LONG)]:
        cmd+=["-map",video,"-map",channel,"-metadata","title="+title,
            "-c:v","libx264","-crf","15","-threads","5","-preset","medium","-pix_fmt","yuv420p",
            "-colorspace","bt709","-color_primaries","bt709","-color_trc","bt709","-tag:v","avc1",
            "-c:a","aac","-b:a","224k","-ar",str(RATE),"-movflags","+faststart",str(path)]
    subprocess.run(cmd,check=True)

def probe(path,frames):
    data=json.loads(subprocess.check_output(["ffprobe","-loglevel","error","-show_streams",
        "-show_format","-of","json",str(path)],encoding="utf8"))
    v,a=data["streams"]
    assert v["codec_name"]=="h264" and v["width"]==1280 and v["height"]==720
    assert v["avg_frame_rate"]=="60/1" and int(v["nb_frames"])==frames
    assert a["codec_name"]=="aac" and a["channels"]==2 and int(a["sample_rate"])==RATE
    assert abs(float(v["duration"])-float(a["duration"]))<.045
    return {k:v[k] for k in ["width","height","codec_name","pix_fmt","avg_frame_rate","nb_frames","duration"]} | {
        "audio":a["codec_name"],"channels":2,"sample_rate":a["sample_rate"],"bytes":path.stat().st_size}

def main():
    global FILM
    parser=argparse.ArgumentParser()
    parser.add_argument("--plan",action="store_true")
    parser.add_argument("--check",action="store_true")
    parser.add_argument("--rgb",action="store_true")
    args=parser.parse_args()
    if args.rgb:FILM=ROOT/"reel"
    report_name="take_rgb.json" if args.rgb else "recording.json"
    report=json.loads((ROOT/("journey.json" if args.plan else report_name)).read_text(encoding="utf8"))
    spans,n=info(report)
    print(spans, n, "frames",n/FPS,"seconds",flush=True)
    if args.plan:return
    assert report["movie"] and report["route_pass"] and report["guardian"]
    data={"cuts":spans}
    dest=ROOT/"reel.json"
    DELIVERY.mkdir(exist_ok=True)
    if args.check:
        data=json.loads(dest.read_text(encoding="utf8"))
        total=int(data["full"]["nb_frames"])
    else:
        if args.rgb:
            subprocess.run(["ffmpeg","-hide_banner","-v","error","-y","-i",str(FILM/"timer.avi"),
                "-map","0:a","-c:a","copy",str(FILM/"frame.wav")],check=True)
        source,sr=sf.read(FILM/"frame.wav",dtype="float32",always_2d=True)
        total=len(source)//STEP
        assert sr==RATE and len(source)==total*STEP and abs(total-report["ticks"])<=28
        if args.rgb:check_take((ROOT/"capture_rgb.log").read_text("utf-8-sig"),report,total)
        if not args.rgb:assert all((FILM/f"frame{i:08}.png").exists() for i in range(total))
        data["mix"]=audio(spans,n,source)
        print(data["mix"],flush=True)
        encode(spans,n,args.rgb)
    data["preview"]=probe(HIGHLIGHT,n)
    data["full"]=probe(LONG,total)
    dest.write_text(json.dumps(data,ensure_ascii=False,indent=2),encoding="utf8")
    print(data["preview"],data["full"],"FILM PASS")

if __name__=="__main__":
    main()
