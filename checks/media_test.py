"""Decode the exported movies. Check picture order, CFR cadence, sync and signal."""
from pathlib import Path
import json
import math
import subprocess
import re

import numpy as np
import soundfile as sf
from scipy.signal import correlate

from reel import RATE, FPS, ROOT, HIGHLIGHT, LONG

FILM=ROOT/"reel"
KEYS=["title","request","baker","charm","pack","room","hearth","bridge","patrol","warm","gift","reentry","camp",
      "arch","arena","break","ultimate","slash","aurora","item","burst","boost","dawn","victory","parade","guardian_2"]
def cmd(args):
    return subprocess.check_output(args)

def probe(path,n):
    ts=cmd(["ffprobe","-loglevel","error","-select_streams","v:0","-show_entries","frame=best_effort_timestamp_time",
        "-of","csv=p=0",str(path)]).decode()
    times=np.array([float(row.split(",")[0]) for row in ts.splitlines() if row and row[0].isdigit()])
    assert len(times)==n,(path,len(times),n)
    error=abs(np.diff(times)-1/FPS).max()
    assert error<.000002,error
    # Decode every frame, including transitions. A 105 ms shield hitstop is
    # intentional, so only a continuous freeze longer than 400 ms is flagged.
    p=subprocess.run(["ffmpeg","-hide_banner","-nostats","-v","info","-i",str(path),
        "-vf","freezedetect=n=-62dB:d=0.4,blackdetect=d=0.12:pix_th=0.035",
        "-af","silencedetect=n=-62dB:d=0.8,ebur128=peak=true:framelog=verbose","-f","null","-"],
        check=True,capture_output=True)
    log=p.stderr.decode("utf8",errors="replace")
    (ROOT/(path.stem+"_decode.log")).write_text(log,encoding="utf8")
    errors=[l for l in log.splitlines() if any(k in l for k in ("freeze_start","silence_start","black_start","corrupt","Error while","invalid data"))]
    print("Stream",path.name,"flags",errors,flush=True)
    summary=log.rsplit("Summary:",1)[-1]
    peak=float(re.search(r"Peak:\s+([-.0-9]+) dBFS",summary)[1])
    integrated=float(re.search(r"I:\s+([-.0-9]+) LUFS",summary)[1])
    assert peak<0 and -36<integrated<-8,(peak,integrated)
    return {"frames":n,"max_cadence_error_ms":round(float(1000*error),5),
            "flags":errors,"lufs":integrated,"true_peak_db":peak}

def samples(path,nums):
    choices="+".join(f"eq(n,{i})" for i in nums)
    data=cmd(["ffmpeg","-loglevel","error","-i",str(path),"-an","-vf",
        f"select='{choices}',scale=480:270:flags=area,format=rgb24","-fps_mode","passthrough",
        "-f","rawvideo","pipe:1"])
    rgb=np.frombuffer(data,dtype=np.uint8).reshape(-1,270,480,3)
    assert len(rgb)==len(nums),(len(rgb),len(nums))
    return rgb.astype(np.float32)

def audio(path,wave):
    source,sr=sf.read(FILM/wave,dtype="float32",always_2d=True)
    decoded=cmd(["ffmpeg","-v","error","-i",str(path),"-vn","-ac","2","-ar",str(RATE),"-f","f32le","pipe:1"])
    y=np.frombuffer(decoded,dtype="<f4").reshape(-1,2)
    assert sr==RATE and abs(len(y)-len(source))<=1024
    lags=[]
    corr=[]
    for t in range(1,len(source)//RATE-2,9):
        block=slice(t*RATE,(t+2)*RATE)
        original=source[block,0]
        copy=y[block,0]
        lag=int(correlate(copy,original,method="fft").argmax()-len(original)+1)
        lags.append(lag)
        corr.append(round(float(np.corrcoef(original,copy)[1,0]),5))
    assert max(map(abs,lags))<=2 and min(corr)>.93,(lags,corr)
    return {"audio_offset_samples":lags,"min_correlation":min(corr)}

def main():
    report=json.loads((ROOT/"take_rgb.json").read_text("utf8"))
    edit=json.loads((ROOT/"reel.json").read_text("utf8"))
    cues=dict(report["events"])
    source=[cues["journey_"+key] for key in KEYS]
    output=[]
    for n in source:
        span=next(s for s in edit["cuts"] if s["from"]<=n<s["until"])
        output.append(n-span["from"]+span["start_frame"])
    # Read the lossless RGB acquisition at all named events. Frame-to-frame
    # comparisons use the same presentation timestamp in both deliveries.
    baseline=samples(FILM/"master.mkv",source)
    results={}
    for label,movie,frames,wave in [("preview",HIGHLIGHT,output,"short.wav"),("full",LONG,source,"frame.wav")]:
        info=probe(movie,int(edit[label]["nb_frames"]))
        comp=samples(movie,frames)
        quality=-10*np.log10(np.mean(((baseline-comp)/255.)**2,axis=(1,2,3)))
        info["scene_psnr_480x270"]={k:round(float(v),2) for k,v in zip(KEYS,quality)}
        info.update(audio(movie,wave))
        print(label,"PSNR",min(quality),"minimum audio correlation",info["min_correlation"],"LUFS",info["lufs"],flush=True)
        assert min(quality)>30
        results[label]=info
    (ROOT/"media_check.json").write_text(json.dumps(results,indent=2),encoding="utf8")
    assert not any(v["flags"] for v in results.values())
    print("MEDIA PASS")

if __name__=="__main__":
    main()
