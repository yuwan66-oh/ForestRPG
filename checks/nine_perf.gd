extends "res://checks/nine_walk.gd"
## Use --real-time --disable-vsync. Every render interval from the first input
## to the final coast across the ice counts, including the slowest frame.
var readings=PackedFloat64Array()
var rows=[]
var wall=0
var hardware=""
var basename=""
var receipts=0
var disk_us=[]

func examine():
    super()
    # Score.testing protects the player's profile. Charge real file IO at
    # exactly the same landing/switch points using a disposable test slot.
    if monitor and world.stamps>receipts:
        var then=Time.get_ticks_usec()
        check(game.write_trip("user://route_timing_slot.cfg"),"crossing save")
        disk_us.append(Time.get_ticks_usec()-then)
        receipts=world.stamps

func measure(_delta):
    var now=Time.get_ticks_usec()
    if wall:
        var ms=(now-wall)*.001
        readings.append(ms)
        var calls=int(Performance.get_monitor(Performance.RENDER_TOTAL_DRAW_CALLS_IN_FRAME))
        var faces=int(Performance.get_monitor(Performance.RENDER_TOTAL_PRIMITIVES_IN_FRAME))
        var pos=actor.position
        rows.append([ticks-began,steps,ms,world.region,pos.x,pos.z,calls,faces,world.streaming.switches])
    wall=now

func quant(xs,ratio):
    return xs[clampi(ceili(ratio*xs.size())-1,0,xs.size()-1)]

func run():
    var opts=OS.get_cmdline_user_args()
    quality=1 if "standard" in opts else 2
    basename="performance_"+("standard" if quality==1 else "high")
    cutoff=46000
    monitor=true
    hardware=RenderingServer.get_video_adapter_name()
    check(rendered and root.size==Vector2i(1280,720) and not "--fixed-fps" in OS.get_cmdline_args(),"wall clock Arc probe")
    if not failed:await itinerary()
    if failed or readings.is_empty():return done("PERF")
    var csv=FileAccess.open("res://checks/nine/"+basename+".csv",FileAccess.WRITE)
    csv.store_csv_line(["draw_frame","physics_step","ms","region","x","z","draw_calls","triangles","wake_events"])
    var total=0.
    var borders={}
    for entry in rows:
        total+=entry[2]
        csv.store_csv_line(PackedStringArray(entry))
    csv.close()
    var values=readings.duplicate()
    values.sort()
    var summary={"saves":receipts,"device":hardware,"size":str(root.size),"quality":score.quality,
        "ssao":world.climate.env.ssao_enabled,"volumetric":world.climate.env.volumetric_fog_enabled,
        "save_us":disk_us,"seconds":total*.001,"frames":values.size(),"fps":values.size()*1000./total,"ms_p50":quant(values,.5),
        "ms_p95":quant(values,.95),"ms_p99":quant(values,.99),"ms_max":values[-1]}
    check(receipts==5,"five real commits")
    check(summary.ssao==(quality==2) and summary.volumetric==(quality==2),"active profile")
    check(absf(total*.001-steps/60.)<1.2,"real time")
    for stamp in region_ticks.slice(1):
        var xs=[]
        var entry_time=0.
        for row in rows:
            if not entry_time and row[3]==stamp[0]:entry_time=row[2]
            if absi(row[1]-stamp[1])<=60:xs.append(row[2])
        xs.sort()
        borders[stamp[0]]={"physics_tick":stamp[1],"frames":xs.size(),"p95":quant(xs,.95),"max":xs[-1],"first_ms":entry_time}
    summary["crossings"]=borders
    print("BENCHMARK ",JSON.stringify(summary))
    save_report(basename,summary)
    check(summary.fps>=60. and summary.ms_p95<1000./60.,"sustained 60 Hz")
    for district in borders:
        var timing=borders[district]
        check(timing.first_ms>0. and timing.max<1000./30. and timing.p95<1000./60.,"two-second crossing budget "+district)
    done("PERF")
