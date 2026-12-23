extends "res://checks/driver.gd"
## Frame times in a normal window at 1x speed, including charge, contact,
## all six hits, shield recovery and awakening. Capture images only afterward.
var observed
var times={}
var last_usec=0
var all_frames=[]
var stop_frames=0

func _process(delta):
    if observed:
        var now=Time.get_ticks_usec()
        var dt=(now-last_usec)*.001
        last_usec=now
        var label=observed.motion.beat
        if not times.has(label):times[label]=[]
        times[label].append(dt)
        all_frames.append(dt)
        if paused:stop_frames+=1
    return super(delta)

func summarize(frames_ms):
    var n=frames_ms.size()
    var elapsed=frames_ms.reduce(func(s,x):return s+x,0.)
    frames_ms.sort()
    return {"frames":n,"avg_fps":snappedf(n*1000./elapsed,.01),
        "p50_ms":frames_ms[n/2],"p95_ms":frames_ms[ceili(n*.95)-1],
        "p99_ms":frames_ms[ceili(n*.99)-1],"max_ms":frames_ms.back(),
        "over_33_ms":frames_ms.filter(func(dt):return dt>1000./30.).size(),
        "over_50_ms":frames_ms.filter(func(dt):return dt>50.).size()}

func run():
    if not check(rendered and "--fixed-fps" not in OS.get_cmdline_args() and not OS.has_feature("movie"),"live clock"):
        done("STAG TIMING")
        return
    cutoff=50000
    game.fresh(true)
    score.quality=2
    score.motion=true
    await load_at(travel.ARENA)
    score.apply_options()
    await frames(70)
    var a=current_scene
    var start=Time.get_ticks_usec()
    last_usec=start
    observed=a
    for cmd in [KEY_1,KEY_2,KEY_3,KEY_1,KEY_Q,KEY_5]:
        await create_timer(.23,false).timeout
        await key(cmd)
        if cmd==KEY_5:await key(KEY_1)
        await wait_turn(7000)
    observed=null
    var total_sec=(Time.get_ticks_usec()-start)/1000000.
    check(a.rules.turn==7 and a.rules.hp==138 and a.rules.stag_hp==685,"complete real-time route")
    check(a.motion.hit_count==10 and a.contact_count==2 and a.hitstop_count==1 and stop_frames>0,"melee and break pauses")
    check(a.awakening_count==1 and a.motion.beat=="idle" and not paused and Engine.time_scale==1.,"recovered")
    var rows={}
    for tag in ["idle","windup","lunge","contact","withdraw","cast","stunned","rise","awakening","warning"]:
        if check(times.has(tag),"observed "+tag):rows[tag]=summarize(times[tag])
    var totals=summarize(all_frames)
    var data={"pass":not failed,"hardware":RenderingServer.get_video_adapter_name(),
        "quality":score.quality,"viewport":str(root.get_visible_rect().size),"duration":total_sec,
        "hitstop_render_frames":stop_frames,"summary":totals,"by_beat":rows}
    var file=FileAccess.open("res://checks/stag/timing.json",FileAccess.WRITE)
    file.store_string(JSON.stringify(data,"  "))
    file.close()
    print("Live stag ",totals," intentional hitstop render frames ",stop_frames)
    await shot("timing_stag")
    done("STAG TIMING")
