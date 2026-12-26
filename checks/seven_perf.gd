extends "res://checks/driver.gd"
## Windowed Forward+, no artificial delta, no screenshots while timing.
var report=[]
const DURATION=4000000
func extra_sites():return []
func prepare_site(_key):pass
func direction(_key,fallback):return fallback
func travel_interval(_key,fallback):return fallback
func initial_attack(_key):return KEY_1

func run():
    if not check(rendered and "--fixed-fps" not in OS.get_cmdline_args() and not in_movie,"live clock"):done("REAL TIME");return
    cutoff=145000
    var hardware=RenderingServer.get_video_adapter_name()
    print("BENCH 1280x720 | ",hardware)
    var scenes=[
        ["square",travel.TOWN,Vector3(.55,0,3.6)],
        ["mill",travel.TOWN,Vector3(25,0,-.43)],
        ["bridge",travel.TRAIL,Vector3(0,0,10.74)],
        ["wind",travel.HIGH,Vector3(-25,0,6.1)],
        ["overlook",travel.HIGH,Vector3(8.,5.76,-29.75)],
        ["cave",travel.CAVE,Vector3(0,0,8.6)],
        ["shop",travel.BAKE,Vector3(0,0,3.)],["inn",travel.INN,Vector3(0,0,3.)],
        ["market",travel.HARBOR,Vector3(0,0,1.39)],
        ["port",travel.HARBOR,Vector3(0,0,13.1)],
        ["lamps",travel.HARBOR,Vector3(-18,0,19.87)],
        ["ice",travel.RIDGE,Vector3(-3.6,0,10.27)],
        ["tower",travel.RIDGE,Vector3(0,5.76,-22.94)],
        ["keeper",travel.WATCH,Vector3(0,0,3.)],["lodge",travel.LODGE,Vector3(0,0,3.)],
        ["crab",travel.ARENA,Vector3.ZERO],["owl",travel.ARENA,Vector3.ZERO],
        ["moth",travel.ARENA,Vector3.ZERO],["stag",travel.ARENA,Vector3.ZERO]]
    var extra=extra_sites()
    scenes.append_array(extra)
    for zone in scenes:
        game.fresh()
        prepare_site(zone[0])
        if zone[0] in ["moth","owl","crab"]:game.encounter=zone[0]
        if zone[0]=="crab":game.wild_region="Harbor"
        if zone[0]=="tower":
            for id in ["toll_w","toll_e","toll_n","melt"]:game.mark(id)
        if zone[0]=="lamps":
            for id in ["chart_table","cape","starlit","harbor_w","harbor_m","harbor_e","regatta"]:game.mark(id)
        if zone[0]=="cave":
            for id in ["rune_n","rune_e","rune_w"]:game.mark(id)
        score.quality=2
        var t=Time.get_ticks_usec()
        await load_at(zone[1])
        var launch=(Time.get_ticks_usec()-t)*.001
        print("Time to first four frames ",zone[0]," ",launch)
        for level in [2,1]:
            if zone[1]==travel.ARENA and level==1:await load_at(zone[1])
            score.quality=level
            score.apply_options()
            if zone[1]!=travel.ARENA:
                var cam=field().cam
                field().player.mark_spawn(zone[2])
                cam.scenic=zone[0] in ["mill","wind","cave","overlook","tower","lamps"]
                cam.snap()
            await frames(96)
            await measure(zone,level,launch)
    var results={"hardware":hardware,"size":str(root.get_visible_rect().size),"debug":OS.is_debug_build(),
        "vsync":DisplayServer.window_get_vsync_mode(),"warmup":96,"duration":4.0,"version":Engine.get_version_info().string,"renderer":RenderingServer.get_current_rendering_method(),"rows":report}
    check(report.size()==38+extra.size()*2,"all high and standard runs")
    var file=FileAccess.open("res://checks/seven/performance.json",FileAccess.WRITE)
    file.store_string(JSON.stringify(results,"  "))
    file.close()
    done("REAL TIME")

func measure(zone,level,launch):
    var keyname=zone[0]
    var action="move_up" if keyname not in ["square","wind","overlook","tower"] else "move_right"
    action=direction(keyname,action)
    var live=zone[1]!=travel.ARENA
    var cam=current_scene.get_node("Camera3D")
    var jump_distance={"tower":.24,"market":.78,"overlook":.52,"square":.77,"cave":.77}
    var stop=1.24 if live and cam.room else travel_interval(keyname,jump_distance.get(keyname,1.86))
    var start=Time.get_ticks_usec()
    var prev=start
    var v=[]
    var calls=0
    var polygons=0
    var step=0
    if live:
        Input.action_press(action)
        if not cam.room:Input.action_press("sprint")
    while prev-start<DURATION:
        var elapsed=(prev-start)*.000001
        if live:
            if (elapsed>.23 and step==0) or (elapsed>1.17 and step==1):
                send(KEY_SPACE)
                step+=1
            if elapsed>stop:release()
            if elapsed>.71 and step==1 and keyname in ["lamps","ice","market","port","tower"]:
                send(KEY_G)
                step=2
        elif elapsed>.12 and not step:
            send(initial_attack(keyname))
            step=1
        await process_frame
        var now=Time.get_ticks_usec()
        v.append((now-prev)*.001)
        prev=now
        calls=maxi(calls,RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_DRAW_CALLS_IN_FRAME))
        polygons=maxi(polygons,RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_PRIMITIVES_IN_FRAME))
    release()
    Input.action_release("sprint")
    var n=v.size()
    v.sort()
    var stats={"site":keyname,"quality":level,"frames":n,"ms":roundi((prev-start)*.001),
        "fps":snappedf(n*1000000./(prev-start),.01),"median":v[n/2],"p95":v[ceili(.95*n)-1],
        "p99":v[ceili(.99*n)-1],"max_ms":v.back(),"over50":v.filter(func(x):return x>50.).size(),
        "draw_calls":calls,"triangles":polygons,"load_ms":roundi(launch)}
    report.append(stats)
    print(keyname," Q",level," ",stats.fps," fps p95 ",stats.p95," p99 ",stats.p99," long frames ",stats.over50," calls ",calls)
    if live:
        check(field().player.rescues==0,"no falls")
        check(is_equal_approx(cam.rotation_degrees.x,-29.),"locked camera")
        check(field().player.position.distance_to(zone[2])>1.,"walk "+keyname)
    else:check(current_scene.rules.stag_hp<current_scene.rules.max_stag,"attack")
    check(stats.fps>=50 and stats.p95<=26. and stats.over50<=2,"smooth frame pacing "+keyname+" "+str(level))
    await shot("bench_"+keyname+str(level))
func send(code):
    for down in [true,false]:
        var k=InputEventKey.new()
        k.keycode=code
        k.physical_keycode=code
        k.pressed=down
        Input.parse_input_event(k)
