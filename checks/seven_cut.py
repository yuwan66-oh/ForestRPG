"""Edit the real 60 Hz playthrough. Preserve the movement rate and the
corresponding effects. Use continuous excerpts of the original in-game score
across cuts, including the synchronized awakening layers.
"""
import subprocess,sys
from seven_capture import ROOT, REEL, TAKE, TIMELINE, read_probe, read, put
import hashlib,math
import numpy as np
import soundfile as sf
from scipy.signal import correlate
R=48000
FPS=60
STEP=800
MASTER=REEL/'master.mkv'
DELIVER=ROOT/'Lantern-Traveler-7.mp4'
FF=['ffmpeg','-hide_banner','-loglevel','error','-nostdin','-y']
NO_WINDOW=subprocess.CREATE_NO_WINDOW
def coverage(c):
    # Frames on the game clock, with no speed changes or invented motion.
    return [
        ('提灯旅人',6,c['departure']+86),
        ('南河尽头',c['Harbor_arrive']-69,c['Harbor_arrive']+98),
        ('守灯人的海图',c['ship_log']-73,c['ship_log']+52),
        ('提灯先手',c['stalk_crab']-72,c['skirmish_crab']+47),
        ('潮钳寄蟹',c['skirmish_crab']+50,c['Harbor_arrive_4']-126),
        ('来自湖畔的信',c['post_0']-80,c['post_0']+67),
        ('琥珀湖畔',c['quay']-40,c['quay']+120),
        ('垂钓日冕龙鱼',c['bite']-86,c['caught_Harbor']+84),
        ('琥珀集市',c['market']-43,c['market']+78),
        ('月纹与琥珀',c['moon_amber']-61,c['moon_amber']+111),
        ('踏星渡水',c['solid_Harbor_flight']-89,c['Harbor_bridge']+8),
        ('追逐落日',c['dash_Harbor_flight']-83,c['Harbor_bells']+2),
        ('海岬的最后一缕阳光',c['last_sun']-77,c['moonlit']+85),
        ('第三盏莲灯',c['fest_26']-88,c['fest_26']+85),
        ('霜星雪岭',c['Ridge_arrive']-58,c['Ridge_arrive']+113),
        ('炉火与炭烤鱼',c['hearth']-52,c['supper']+63),
        ('滑过碎星冰眼',c['Ridge_fish_6']+4,c['Ridge_fish_6']+141),
        ('融冰敲钟',c['Ridge_toll_w']-228,c['Ridge_toll_w']+31),
        ('云上星阶',c['solid_Ridge_flight']-56,c['Ridge_bridge']+7),
        ('一刻千年',c['dash_Ridge_flight']-90,c['Ridge_bells']+34),
        ('重启古钟',c['Ridge_toll_n']-92,c['Ridge_toll_n']+86),
        ('群山之巅',c['tower_wide']-42,c['tower_wide']+96),
        ('霜冠古鸮',c['frost']-62,c['frost']+86),
        ('雷鸣破盾',c['overdrive']-14,c['owl_break']+75),
        ('零点降临',c['owl_awakening']-61,c['owl_aurora']+56),
        ('守灯反击',c['owl_guard']-37,c['owl_riposte']+54),
        ('古钟重鸣',c['owl_firstlight']-44,c['owl_firstlight']+101),
        ('九鱼一古物',c['ten']-12,c['ten']+80),
        ('六地足迹',c['six_lands']+1,c['six_lands']+123),
        ('归帆灯会',c['celebrate']-41,c['celebrate']+279)]
def edit(c):
    omit={'守灯人的海图','潮钳寄蟹','群山之巅'}
    # Shorten the stationary reading pauses while retaining the purchases,
    # both slots being equipped, and the atlas opening animation.
    choices={
        '南河尽头':(c['Harbor_arrive']-91,c['Harbor_arrive']+79),
        '琥珀集市':(c['market']-52,c['market']+45),
        '月纹与琥珀':(c['moon_amber']-61,c['moon_amber']+13),
        # Leave the final landing ring in view. Cut before the next interaction.
        '踏星渡水':(c['solid_Harbor_flight']-89,c['Harbor_bridge']-7),
        '云上星阶':(c['solid_Ridge_flight']-56,c['Ridge_bridge']-5),
        '六地足迹':(c['six_lands']-6,c['six_lands']+60)}
    return [(name,*choices.get(name,(a,b))) for name,a,b in coverage(c) if name not in omit]

def plan(take):
    timeline=[]
    n=0
    last=0
    for label,a,b in edit(take['cues']):
        assert b>a>=last,(label,a,b,last)
        offset=0
        for left,right in read(TAKE/'intervals.json'):
            if a>=left and b<=right:break
            offset+=right-left
        else:raise ValueError((label,a,b))
        start=offset+a-left
        timeline.append(dict(label=label,source=a,until=b,master=start,length=b-a,first=n,seconds=round(n/60,3)))
        n+=b-a
        last=b
    assert 3600<=n<=5400
    return timeline,n

def execute(args):
    subprocess.run(args,check=True,creationflags=NO_WINDOW)
def db(x):
    return round(20*math.log10(max(float(x),1e-9)),3)
def stereo(f):
    return np.memmap(REEL/(f+'.f32'),dtype='<f4',mode='r').reshape(-1,2)
TITLE='提灯旅人 · 晚潮与霜钟  |  提灯、钓竿与三声钟鸣'

def soundtrack(c,when):
    # These segments come from the synchronized owl and harbor layers.
    return [(0,c['Harbor_arrive_4']+135,'晚潮'),
        (when('第三盏莲灯')-70,c['sunset']+65,'渐入蓝夜'),
        (when('霜星雪岭'),c['Ridge_arrive']+59,'极地'),
        (when('霜冠古鸮'),c['owl_awakening']-(when('零点降临')+61-when('霜冠古鸮')),'古钟与子夜'),
        (when('九鱼一古物'),c['sunset_3']+91,'归帆灯会')]

def compose(take,spans,n):
    master=REEL/'mix.wav'
    if not master.is_file():
        execute(FF+['-i',str(REEL/'timer.avi'),'-vn','-ac','2','-ar','48000','-c:a','pcm_s16le',str(master)])
    music=stereo('Score')
    fx=stereo('Foley')
    source=sf.SoundFile(master)
    assert source.samplerate==R and source.channels==2 and source.frames>=(take['ticks']-2)*STEP
    usable=min(len(music),len(fx),source.frames)
    window=2*R
    offsets=[]
    gains=[]
    errors=[]
    for start in range(R,usable-window-R,10*R):
        source.seek(start)
        y=source.read(window,dtype='float32')[:,0]
        mix=music[start:start+window,0]+fx[start:start+window,0]
        lag=int(correlate(y,mix,'full',method='fft').argmax()-window+1)
        offsets.append(lag)
        assert 0<=lag<=1024,offsets
        x=np.column_stack([music[start:start+window-lag:4,0],fx[start:start+window-lag:4,0]]).astype('float64')
        observed=y[lag::4].astype('float64')
        vector=np.linalg.lstsq(x,observed,rcond=None)[0]
        gains.append(vector)
        errors.append(float(np.std(observed-x@vector)/max(.00001,np.std(observed))))
    source.close()
    assert max(offsets)-min(offsets)<=2,offsets
    gain=np.median(np.array(gains),axis=0)
    assert np.median(errors)<.025 and min(gain)>.36 and max(gain)<1.35,(gain,errors)
    lag=round(float(np.median(offsets)))
    # Synchronized Foley, with tiny envelope ramps only at edit boundaries.
    length=n*STEP
    effects=np.zeros((length,2),dtype='float32')
    song=np.zeros_like(effects)
    for shot in spans:
        i=shot['first']*STEP
        j=shot['source']*STEP-lag
        count=shot['length']*STEP
        out=effects[i:i+count]
        out[:]=fx[j:j+count]*gain[1]
        ramp=np.linspace(0.,1.,960,dtype='float32')[:,None]
        out[:len(ramp)]*=ramp
        out[-len(ramp):]*=ramp[::-1]
    c=take['cues']
    # (first frame in edit, first frame on the game's music bus, name)
    def when(label):
        return next(s['first'] for s in spans if s['label']==label)
    tracks=soundtrack(c,when)
    for i,(dest,begin,name) in enumerate(tracks):
        end=(tracks[i+1][0] if i<len(tracks)-1 else n)*STEP
        a=dest*STEP
        fade=round(.41*R) if i else 0
        b=begin*STEP-lag
        part=music[b-fade:b+end-a].copy()
        assert len(part)==end-a+fade
        if fade:
            theta=np.linspace(0,np.pi*.5,fade)[:,None]
            song[a-fade:a]*=np.cos(theta)
            part[:fade]*=np.sin(theta)
        song[a-fade:end]+=part*gain[0]
    sample=song+effects
    fade=round(.95*R)
    sample[-fade:]*=np.cos(np.linspace(0,np.pi*.5,fade))[:,None]
    sample[:960]*=np.linspace(0,1,960)[:,None]
    # Ceiling with a soft knee on the loudest transients only.
    sample*=min(1.8,.129/max(.00001,np.std(sample)))
    top=np.abs(sample)
    mask=top>.74
    sample[mask]=np.sign(sample[mask])*(.74+.134*np.tanh((top[mask]-.74)/.134))
    sf.write(REEL/'edit.wav',sample,R,subtype='PCM_24')
    return {'music_rms_dbfs':db(np.std(song)),'foley_rms_dbfs':db(np.std(effects)),'mix_dbfs':db(np.std(sample)),
        'peak_dbfs':db(np.abs(sample).max()),'latency_samples':lag,'calibration_samples':offsets,'gains':gain.tolist(),
        'median_reconstruction_error':float(np.median(errors)),'music_beds':tracks,'frames':n,'seconds':n/FPS}

def picture(spans,n,guide=None):
    select="+".join(f"between(n,{s['master']},{s['master']+s['length']-1})" for s in spans)
    detail=(guide.closeups(spans)+',') if guide else ''
    filters=(f"select='{select}',setpts=N/(60*TB),{detail}scale=iw:ih:in_range=pc:out_range=tv:out_color_matrix=bt709,"
             f"format=yuv420p,fade=t=in:s=0:n=9,fade=t=out:s={n-31}:n=30")
    return filters

def encode(spans,n,small=False,guide=None):
    filters=picture(spans,n,guide)
    if small:filters+=',scale=640:360'
    dst=REEL/'draft.mp4' if small else DELIVER
    inputs,maps=guide.options(TAKE,spans,n) if guide else ([],[])
    args=FF+['-threads','5','-i',str(MASTER),'-i',str(REEL/'edit.wav'),*inputs,
            '-map','0:v:0','-map','1:a:0',*maps,
            '-vf',filters,'-r','60','-fps_mode','cfr','-metadata','title='+TITLE,
            '-c:v','libx264','-crf','19' if small else '17','-threads','6','-preset','veryfast' if small else 'medium',
            '-pix_fmt','yuv420p','-colorspace','bt709','-color_primaries','bt709','-color_trc','bt709','-tag:v','avc1',
            '-c:a','aac','-b:a','224k','-ar','48000','-movflags','+faststart',str(dst)]
    execute(args)
    if guide:guide.optional_text(dst)
def review(path,n,guide=None,spans=None):
    info=read_probe(path)
    if guide:
        extra=guide.inspect(path,info,spans,n)
        vid,aud=info['streams'][:2]
    else:
        extra={}
        vid,aud=info['streams']
    assert vid['codec_name']=='h264' and vid['width']==1280 and vid['height']==720
    assert vid['r_frame_rate']=='60/1' and vid['pix_fmt']=='yuv420p'
    assert int(vid['nb_frames'])==n and abs(float(vid['duration'])-n/FPS)<.01
    assert aud['codec_name']=='aac' and int(aud['sample_rate'])==48000 and aud['channels']==2
    assert abs(float(vid['duration'])-float(aud['duration']))<.028
    test=['ffmpeg','-hide_banner','-v','info','-xerror','-i',str(path),
          '-vf','freezedetect=n=-53dB:d=0.65,blackdetect=d=0.4:pix_th=.04',
          '-af','silencedetect=n=-54dB:d=0.5,ebur128=peak=true:framelog=verbose','-f','null','-']
    log=subprocess.run(test,stdout=subprocess.PIPE,stderr=subprocess.STDOUT,check=True,creationflags=NO_WINDOW).stdout.decode('utf8','replace')
    (TAKE/'decode.log').write_text(log,encoding='utf8')
    alerts=[line.strip() for line in log.splitlines() if any(k in line for k in ['freeze_start','black_start','silence_start'])]
    with path.open('rb') as f:sha=hashlib.file_digest(f,'sha256').hexdigest()
    put(TAKE/'streams.json',info)
    result=dict(name=path.name,codec=vid['codec_name'],audio=aud['codec_name'],seconds=n/60,frames=n,
        size=path.stat().st_size,sha256=sha,alerts=alerts,ebur128=log.split('Summary:')[-1].strip(),**extra)
    put(TAKE/'quality.json',result)
    print(result,flush=True)
    assert not alerts, alerts
def main(guide=None):
    data=read(TAKE/'feature.json' if (TAKE/'feature.json').exists() else TIMELINE)
    spans,n=plan(data)
    print('Duration',n/60,'s',n,'frames',flush=True)
    if '--plan' in sys.argv:sys.exit()
    if '--review' not in sys.argv:
        put(TAKE/'chapters.json',spans)
        report=compose(data,spans,n)
        put(TAKE/'mix.json',report)
        print(report,flush=True)
        encode(spans,n,'--draft' in sys.argv,guide)
    if '--draft' not in sys.argv:review(DELIVER,n,guide,spans)

if __name__=='__main__':main()
