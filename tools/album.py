"""Offline listening edition. Run in a fresh process to reuse compose's seed."""
from pathlib import Path
import subprocess
import zipfile
import json
import numpy as np
import soundfile as sf
import compose as music

SR=music.SR
DEST=music.QA/"release"
DEST.mkdir(exist_ok=True)
PCM={}
QA={"reference_correlation":{},"tracks":[]}

def receive(key,track):
    ref,rate=sf.read(music.OUT/(key+".ogg"))
    assert rate==SR and ref.shape==track.shape
    corr=float(np.corrcoef(ref[::8].ravel(),track[::8].ravel())[0,1])
    assert corr>.98,(key,corr)
    QA["reference_correlation"][key]=corr
    PCM[key]=track.astype(np.float32)

def export(number,title,source):
    t=np.arange(len(source))/SR
    # Listening cuts have a soft release. Godot keeps the original loop seams.
    x=source.copy()
    x*=np.minimum(1.,t/.055)[:,None]
    x*=np.minimum(1.,(t[-1]-t)/1.52)[:,None]
    x*=min(.125/np.std(x),.85/np.max(np.abs(x)))
    name=f"{number:02d} {title}.flac"
    # Use a seekable target. A streaming FLAC cannot backfill total samples
    # in STREAMINFO, which would prevent seeking in some desktop players.
    target=music.QA/"audio-master"/name
    target.parent.mkdir(exist_ok=True)
    subprocess.run(["ffmpeg","-v","error","-y","-f","f32le","-ar",str(SR),"-ac","2","-i","pipe:0",
        "-metadata","album=提灯旅人 · 苍林之歌","-metadata","title="+title,"-metadata","track="+str(number),
        "-c:a","flac","-compression_level","8","-sample_fmt","s32","-bits_per_raw_sample","24",
        "-f","flac",str(target)],input=x.astype("<f4").tobytes(),check=True)
    metadata=sf.info(target)
    assert metadata.frames==len(x) and metadata.samplerate==SR and metadata.subtype=="PCM_24"
    data=target.read_bytes()
    # Decode the encoded bytes to verify channel order, time base and samples.
    raw=subprocess.run(["ffmpeg","-v","error","-i","pipe:0","-c:a","pcm_f32le","-f","f32le","pipe:1"],
        input=data,capture_output=True,check=True).stdout
    restored=np.frombuffer(raw,dtype="<f4").reshape(-1,2)
    assert restored.shape==x.shape
    diff=float(np.max(abs(restored-x)))
    assert diff<=2**-22 and np.max(abs(restored))<=.86,diff
    entry={"file":name,"seconds":len(x)/SR,"channels":2,"sample_rate":SR,"bits":24,
           "peak_db":round(float(20*np.log10(abs(x).max())),3),"rms_db":round(float(20*np.log10(np.std(x))),3),"max_delta":diff}
    QA["tracks"].append(entry)
    print(entry,flush=True)
    return name,data

def main():
    music.master_sink=receive
    music.village()
    music.mist()
    music.battle()
    music.battle(True)
    # Fifteen seconds per eight bars. Bring the second stem in at bar 17.
    u=np.clip((np.arange(len(PCM["crown"]))/SR-30.)/1.12,0.,1.)
    v=(.5-.5*np.cos(np.pi*u))[:,None]
    third=PCM["antlers"]*10**(-1.1*v/20.)+PCM["crown"]*v
    songs=[("森荫镇 · 炉火与麦香",PCM["meadow"]),("荧光林道 · 桥下的星河",PCM["dusk"]),("古树遗迹 · 鹿角上的晨曦",third)]
    album=music.QA/"mix.zip"
    with zipfile.ZipFile(album,"w",compression=zipfile.ZIP_STORED) as z:
        for i,(title,x) in enumerate(songs,1):
            name,data=export(i,title,x)
            z.writestr(name,data)
        z.writestr("苍林之歌.m3u8","\n".join(["#EXTM3U"]+z.namelist())+"\n")
    with zipfile.ZipFile(album) as z:
        assert z.testzip() is None
    album.replace(DEST/"Lantern-Traveler-Music.zip")
    (music.QA/"album.json").write_text(json.dumps(QA,indent=2,ensure_ascii=False),encoding="utf8")
    print("ALBUM PASS",DEST/"Lantern-Traveler-Music.zip")

if __name__=="__main__":
    main()
