extends "res://checks/ten_driver.gd"
## Real render intervals for the new Chapter 10 features. Independent setups
## between stations. The unseeded journey remains in ten_journey.gd.
var group:=""
var last_us:=0
var ms:=PackedFloat64Array()
var record:={}
var table_rows:=[]
var route_order:=[]
var quality:=2
var landing=""
var seen:={}

func _process(delta):
    var ok=super(delta)
    if group!="":
        var now=Time.get_ticks_usec()
        if last_us:
            var elapsed=(now-last_us)*.001
            ms.append(elapsed)
            var subject=group
            if group=="flight":
                subject=current_scene.event
                seen[subject]=true
            table_rows.append([group,ms.size(),elapsed,subject,int(Performance.get_monitor(Performance.RENDER_TOTAL_DRAW_CALLS_IN_FRAME))])
        last_us=now
    return ok

func real_wait(seconds:float):
    var until=Time.get_ticks_usec()+roundi(1.e6*seconds)
    while not failed and Time.get_ticks_usec()<until:await process_frame

func begin(key_id):
    await real_wait(.92)
    check(group=="" and not record.has(key_id) and not travel.busy and not paused,"start "+key_id)
    group=key_id
    last_us=0
    ms.clear()

func end():
    var key_id=group
    group=""
    var n=ms.size()
    if not check(n>0,"measured "+key_id):return
    var total=0.
    for v in ms:total+=v
    var sorted=ms.duplicate()
    sorted.sort()
    var stats={"frames":n,"seconds":total*.001,"fps":1000.*n/total,"p50":sorted[ceili(.5*n)-1],
        "p95":sorted[ceili(.95*n)-1],"p99":sorted[ceili(.99*n)-1],"max":sorted[-1]}
    record[key_id]=stats
    route_order.append(key_id)
    print("STATION ",key_id," ",stats)
    check(stats.seconds>3.95 and stats.fps>=60. and stats.p95<1000./60.,"frame budget "+key_id)
    # Image readback and lossless encoding are deliberately outside the interval.
    await shot(landing+"_"+key_id)

func squares():
    await approach("ten_scribe",Vector3(.61,0,1.2),45)
    if failed:return
    await begin("postbox")
    await key(KEY_E)
    await real_wait(2.)
    await key(KEY_E)
    await real_wait(2.2)
    if not check(field().mode=="talk","postman speaking"):return
    await end()
    await finish_pages()
    await key(KEY_ESCAPE)
    await key(KEY_L)
    await begin("letters")
    for i in 4:
        await real_wait(1.1)
        if i<3:await key(KEY_D)
    if not check(field().mode=="letters","four tabs"):return
    await end()
    await key(KEY_L)
    await converse("ten_paws",0)
    if failed:return
    var table=field().post.duel
    await key(KEY_ENTER)
    if not check(await wait_for(func():return table.g.side==0,650),"host move"):return
    await begin("chess")
    for i in 3:
        await key(KEY_H)
        await real_wait(.76)
        await key(KEY_E)
        if not check(await wait_for(func():return table.g.side==0,650),"reply"):return
    check(table.g.history.size()==7,"seven lights")
    await end()
    await key(KEY_ESCAPE)
    check(field().mode=="free","leave chess")

func library():
    await approach("ten_folio",Vector3(.34,0,1.69))
    if failed:return
    await key(KEY_G)
    await real_wait(1.)
    await key(KEY_E)
    await finish_pages()
    await key(KEY_1)
    await arrive("Archive")
    if failed:return
    world=current_scene
    bind_field()
    await begin("archive")
    await key(KEY_V)
    await real_wait(1.91)
    await key(KEY_V)
    await real_wait(.78)
    await key(KEY_SPACE)
    await real_wait(1.6)
    check(actor.is_on_floor() and is_equal_approx(cam.rotation_degrees.x,-29.),"room and camera")
    await end()
    await walk_to(0.,6.11,false,430)
    if not check(field().nearby=="ten_exit","door"):return
    await key(KEY_E)
    await arrive("Main")
    if failed:return
    world=current_scene
    bind_field()

func stage():
    await approach("ten_stage",Vector3(.64,0,1.13))
    if failed:return
    # An intermediate legacy state. Reveal the tide painting with G but
    # leave it unread throughout both the songbook and live performance.
    var f=field()
    if not check(not f.objects.has("sun_wall") and not game.has("sun_wall"),"undiscovered shore"):return
    if not check(await wait_for(func():return f.pulse.cooldown<=0.,1500),"cooldown"):return
    await key(KEY_G)
    await real_wait(1.26)
    if not check(game.has("shown_sun_wall") and f.objects.has("sun_wall"),"visible apparition"):return
    var painting=f.objects.sun_wall.node
    await key(KEY_L)
    await key(KEY_J)
    if not check(f.mode=="concert" and f.post.recital.mask==63,"score"):return
    check(painting.is_visible_in_tree(),"score leaves the tide painting in place")
    await begin("parts")
    for i in 6:
        await key(KEY_S)
        await real_wait(.7)
    await end()
    await key(KEY_L)
    await real_wait(.8)
    await key(KEY_E)
    await finish_pages()
    await key(KEY_1)
    if not check(f.mode=="concert" and f.post.recital.live,"band"):return
    check(not painting.is_visible_in_tree(),"live show takes the stage")
    await begin("concert")
    await real_wait(4.1)
    await key(KEY_5)
    await real_wait(1.)
    await key(KEY_5)
    await real_wait(.7)
    check(score.players.mask==63 and game.letters.has("encore"),"six voices")
    await end()
    await key(KEY_V)
    await begin("evening")
    await real_wait(4.1)
    await end()
    await key(KEY_ESCAPE)
    await real_wait(.85)
    check(f.mode=="free" and actor.can_act(),"walk again")
    check(painting.is_visible_in_tree() and not game.has("sun_wall"),"revealed, still unread after concert")

func night():
    for id in ["letter","boat","seal0","seal1","seal2","bell"]:game.letters.grant(game,id)
    game.hero.xp=game.hero.threshold(12)
    game.kit.meals=2
    game.rest()
    await converse("ten_wing",0,"",Vector3(1.22,0,1.44))
    if failed:return
    await arrive("BossArena")
    if failed:return
    var r=current_scene.rules
    if not check(r.ray and r.state=="choose","flight"):return
    await begin("flight")
    var opening=[KEY_1,KEY_3,KEY_1,KEY_2,KEY_Q]
    for i in 24:
        if failed or r.state!="choose":break
        if i<opening.size():await key(opening[i])
        elif r.hp<128 and r.meals>0:await key(KEY_X)
        elif r.hp<104 and r.mp>=10:
            if r.bp:await key(KEY_E)
            await key(KEY_4)
        elif r.shield==0 and r.bp==5:await key(KEY_Q)
        elif r.shield==0 and r.mp>=12:
            for j in mini(3,r.bp):await key(KEY_E)
            await key(KEY_3)
        elif r.mp>=r.cost(r.sign_element()):await key(KEY_1+r.sign_element())
        else:await key(KEY_1)
        await wait_turn(5000)
    if failed:return
    await end()
    check(r.state=="victory" and r.breaks>=1 and r.seals>=3 and current_scene.awakening_count==1,"full battle")
    check(current_scene.motion.used_rows.size()==6 and seen.has("awakening") and seen.has("break"),"six action sets")

func run():
    cutoff=65000
    quality=1 if "standard" in OS.get_cmdline_user_args() else 2
    landing="stations_"+("standard" if quality==1 else "high")
    if not check(rendered and root.size==Vector2i(1280,720) and DisplayServer.window_get_vsync_mode()==DisplayServer.VSYNC_DISABLED and not "--fixed-fps" in OS.get_cmdline_args(),"real time probe"):return done("STATIONS")
    score.quality=quality
    game.fresh()
    for i in 12:game.letters.grant(game,"mail"+str(i))
    for i in 6:
        for job in ["start","done","met","air","part"]:game.letters.grant(game,job+str(i))
    game.letters.companion=1
    await enter()
    if failed:return done("STATIONS")
    var env=world.climate.env
    check(score.quality==quality and env.ssao_enabled==(quality==2) and env.volumetric_fog_enabled==(quality==2),"quality")
    await squares()
    if not failed:await library()
    if not failed:await stage()
    if not failed:await night()
    var csv=FileAccess.open("res://checks/ten/"+landing+".csv",FileAccess.WRITE)
    csv.store_csv_line(["station","frame","ms","activity","draws"])
    for row in table_rows:csv.store_csv_line(PackedStringArray(row))
    csv.close()
    save_report(landing,{"profile":quality,"ssao":env.ssao_enabled,"fog":env.volumetric_fog_enabled,
        "vsync":DisplayServer.window_get_vsync_mode(),"size":str(root.size),"device":RenderingServer.get_video_adapter_name(),
        "order":route_order,"timing":record,"events":seen})
    check(record.size()==8 and route_order.size()==evidence.size(),"eight real scenes")
    done("STATIONS")
