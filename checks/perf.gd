extends "res://checks/driver.gd"
## Real wall-clock frame times with normal window presentation. Do not run
## concurrently with the encoder, Movie Maker or other graphics tests.
var results=[]
const SCENES=["Title","Main","HearthInn","ForestTrail","BossArena"]
const SAMPLE_US=3400000

func round2(v):
    return round(v*100.)/100.

func capture_times(id,level):
    var values=[]
    var start=Time.get_ticks_usec()
    var last=start
    var sent=false
    var walk=""
    var player=current_scene.get_node_or_null("Player")
    var initial=player.position if player else Vector3.ZERO
    if id=="Main":walk="move_right"
    if id=="ForestTrail":walk="move_up"
    if id=="HearthInn":walk="move_up"
    if walk!="":Input.action_press(walk)
    while last-start<SAMPLE_US:
        var elapsed=last-start
        if not sent and id=="BossArena" and elapsed>90000:
            sent=true
            key(KEY_2)
        if walk!="" and elapsed>(2210000 if id=="ForestTrail" else 770000):
            Input.action_release(walk)
            walk=""
        await process_frame
        var now=Time.get_ticks_usec()
        values.append((now-last)/1000.)
        last=now
    release()
    if id in ["Main","ForestTrail","HearthInn"]:
        check(initial.distance_to(player.position)>1.,"movement in "+id)
        check(is_equal_approx(field().cam.rotation_degrees.x,-29.),"camera pitch "+id)
    if id=="BossArena":check(current_scene.rules.stag_hp<1560,"attack rendered")
    check(current_scene.name==id and not travel.busy,"no transition during "+id)
    values.sort()
    var n=values.size()
    var row={"place":id,"quality":level,"frames":n,"ms":round2((last-start)/1000.),
        "fps":round2(n*1000000./(last-start)),"median_ms":round2(values[n/2]),
        "p95_ms":round2(values[ceili(n*.95)-1]),"p99_ms":round2(values[ceili(n*.99)-1]),
        "max_ms":round2(values.back()),"over_50_ms":values.filter(func(v):return v>50.).size()}
    print(row)
    results.append(row)
    await shot("timing_"+str(level)+"_"+id)

func run():
    if not check(rendered and "--fixed-fps" not in OS.get_cmdline_args() and not in_movie,"use live graphics clock"):
        done("TIMING")
        return
    cutoff=80000
    var gpu=RenderingServer.get_video_adapter_name()
    print("Hardware ",gpu)
    var files=[travel.TITLE,travel.TOWN,travel.INN,travel.TRAIL,travel.ARENA]
    for i in SCENES.size():
        for level in [2,1,0]:
            score.quality=level
            await load_at(files[i])
            score.apply_options()
            if SCENES[i]=="ForestTrail":await plant(0,9.85)
            await frames(55)
            await capture_times(SCENES[i],level)
    var report={"hardware":gpu,"warmup_frames":55,"viewport":[1280,720],
        "vsync_mode":DisplayServer.window_get_vsync_mode(),"results":results}
    var f=FileAccess.open("res://checks/journey/performance.json",FileAccess.WRITE)
    f.store_string(JSON.stringify(report,"  "))
    f.close()
    done("TIMING")
