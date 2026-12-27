extends "res://checks/seven_duel.gd"
## Full playthrough. Outside the first load of the real title the driver
## never sets the scene, position, velocity, inventory, unlocks, HP or MP.
## It reads collision footprints, sends game input and audits every claim.
const Path=preload("res://checks/seven_path.gd")
var paths
var itinerary=[]
var walked=0.
var surface_count=0
var gates=0
var fights=[]
var visited=[]
var trophies=[]
var started_usec=0
var cached=[]

func run():
    cutoff=116000
    started_usec=Time.get_ticks_usec()
    await load_at(ProjectSettings.get_setting("application/run/main_scene"))
    if not check(current_scene.name=="Title" and score.testing and game.saved.is_empty(),"clean title"):done("TREK");return
    await frames(86)
    var debug_start=Array(OS.get_cmdline_user_args())
    debug_start.erase("--bundled-fonts")
    if debug_start.size()==1:debug_start=["--resume-test",debug_start[0]]
    if debug_start.size()==2 and debug_start[0]=="--resume-test":
        check(game.read_trip("user://trek7_"+debug_start[1]+".cfg"),"resume stage "+debug_start[1])
        game.resume_trip()
        await enter(game.saved.place)
    else:
        await shot("departure")
        await key(KEY_ENTER)
        await enter("Main")
    if not failed and field().place=="Main" and not game.has("guardian"):await town_trip()
    if not failed and field().place=="Windward" and not game.has("guardian"):await climb()
    if not failed and field().place=="Tidevault":await tide_trip()
    if not failed and field().place=="ForestTrail":await glen_trip()
    if not failed and not game.has("guardian"):await homecoming()
    if not failed:await extension()
    if not failed:
        check(book.percent()==100 and game.has("windrunner") and game.has("moth") and game.has("guardian"),"complete")
        check(game.unlocked and game.best.normal>0 and game.has("verse"),"unlocks")
        if debug_start.is_empty():
            check(trophies.size()==60 and fights.size()==8 and gates>=39,"one trip")
            check(checked==134 and near_misses.is_empty() and game.best_laps.size()==6,"all landings")
            check(game.kit.casts.size()==4 and game.kit.catches.size()==10,"complete album")
            if not failed:await walk_to_library()
            for id in Atlas.PATH.keys()+["Title"]:check(visited.has(id),"required map "+id)
        await shot("home")
    release()
    Input.action_release("sprint")
    if failed and current_scene!=null:await shot("trek_halt")
    var data={"events":itinerary,"ticks":ticks,"distance_m":walked,"leaps":trace,"misses":near_misses,
            "key_sites":trophies,"battles":fights,"bells":game.best_laps,"portals":gates,"black_transfers":travel.fades,"fast_travel":travel.warps,"wild_encounters":travel.field_battles,
            "standard_surface_visits":surface_count,"flags":game.flags,"percent":book.percent(),
            "gear":game.kit.snapshot(),"places":visited,"debug_resume":debug_start,"test_seconds":(Time.get_ticks_usec()-started_usec)*.000001}
    var file=FileAccess.open("res://checks/seven/trek.json",FileAccess.WRITE)
    file.store_string(JSON.stringify(data,"  "))
    file.close()
    print("TREK ",ticks," ticks ",roundi(walked),"m on foot, ",checked," leaps ",trophies.size()," discoveries ",book.percent(),"% ",gates," verified arrivals ",game.best_laps," ",fights)
    done("TREK")

# Extend both historic playthroughs after their original save-and-continue
# assertions. Earn all three letters by walking, then enter the fifth room.
# The 60 old discoveries, four older interiors and exact jump counts still apply.
func walk_to_library():
    var stops=preload("res://scripts/post/roads.gd").DEST
    if not check(field().place=="Main" and game.letters.count("mail",12)==0,"begin detour on the original route"):return
    var before=checked
    await cross("Harbor")
    if failed:return
    for i in [9,0,1]:
        if i==0:await cross("Main")
        if failed:return
        var id="ten_mail%d"%i
        var at=stops[id][2]+Vector3(-.87,0,.89)
        await goto_xz(at.x,at.z)
        if failed:return
        await ring()
        await frames(28)
        await chat(id)
        if not check(game.letters.has("mail%d"%i),"detour post "+str(i)):return
        log_step("receive "+id)
    var gate=stops.ten_folio[2]+Vector3(.34,0,1.69)
    await goto_xz(gate.x,gate.z)
    if failed:return
    await ring()
    await frames(22)
    var f=field()
    if not check(f.nearby=="ten_folio" and game.letters.has("library"),"detour door"):return
    await key(KEY_E)
    await frames(88)
    if not check(f.post.choosing(),"visit the library"):return
    await key(KEY_1)
    await enter("Archive")
    if failed:return
    await frames(45)
    check(score.theme=="ten_pages","book music")
    await shot("detour")
    await walk_to(0.,6.11,false,140)
    if not check(field().nearby=="ten_exit","detour return prompt"):return
    await key(KEY_E)
    await enter("Main")
    if failed:return
    check(game.letters.count("mail",12)==3 and book.percent()==100 and checked==before,"archive preserves survey")
    check(actor.is_on_floor() and field().here().distance_to(stops.ten_folio[2])<2.03,"back on the same doorstep")
    log_step("library round trip")

func log_step(label):
    var at=actor.position if is_instance_valid(actor) else Vector3.ZERO
    itinerary.append([ticks,String(district().name),label,at,game.hp,game.mp,book.percent()])
    print(ticks," | ",district().name," ",label," ",at," (",book.ratio().x,")")

func enter(id):
    if failed:return
    release()
    Input.action_release("sprint")
    await arrive(id)
    if failed:return
    await frames(7)
    visited.append(id)
    gates+=1
    if id=="Title":return
    surface_count+=materials(battle())
    if id=="BossArena":return
    actor=field().player
    cam=field().cam
    paths=null
    check(actor.can_act() and actor.is_on_floor(),"field ready "+id)
    check(is_equal_approx(cam.rotation_degrees.x,-29.) and actor.sprite.pixel_size==.03125,"pitch and scale")
    log_step("arrive")
    if (id in ["Harbor","Ridge"] and not cached.has(id)) or (id=="ForestTrail" and not game.has("camp") or id=="Windward" and not game.has("orrery") or id=="Tidevault" and not game.has("moth")):
        cached.append(id)
        check(game.write_trip("user://trek7_"+id+".cfg"),"write QA slot")

func goto_xz(x,z):
    if failed:return
    var p=Vector3(x,0,z)
    if paths==null:paths=Path.new().setup(district(),book.count(book.TIDE)==3)
    var chain=paths.route(field().here(),p)
    if not check(chain.size()>0,"route "+str(actor.position)+" to "+str(p)):return
    for q in chain:
        if failed:return
        await run_line(q,.077 if q==chain.back() else .14)
    await frames(4)
    check(actor.is_on_floor() and field().here().distance_to(p)<.175,"arrived "+str(p)+" actually "+str(actor.position))

func run_line(target:Vector3,precision=.084,leave=false,absolute=false):
    if failed:return
    if not absolute:target=point_in_scene(target)
    var from=actor.position
    var r=actor.rescues
    var reached=false
    var stuck=0
    var start_id=current_scene.get_instance_id()
    var moving=actor.position
    var length=0.
    Input.action_press("sprint")
    for i in 1500:
        if travel.busy or not current_scene or current_scene.get_instance_id()!=start_id:
            reached=leave
            break
        var dist=Vector2(target.x-actor.position.x,target.z-actor.position.z)
        var ice=actor.ground_kind=="ice" and actor.is_on_floor()
        var carry=Vector2(actor.velocity.x,actor.velocity.z)
        if dist.length()<precision and (not ice or carry.length()<.67):
            reached=not leave
            break
        var dir=dist.normalized()
        if ice:
            var wish=dir*minf(5.8,sqrt(2.*10.*dist.length()))
            if (wish-carry).length()>.31:dir=(wish-carry).normalized()
        for pair in [["move_left",-dir.x],["move_right",dir.x],["move_up",-dir.y],["move_down",dir.y]]:
            if pair[1]>.005:Input.action_press(pair[0],pair[1])
            else:Input.action_release(pair[0])
        await physics_frame
        if actor.rescues!=r:break
        var advanced=actor.position.distance_to(moving)
        if advanced<.002:stuck+=1
        else:stuck=0
        if stuck>12:break
        length+=advanced
        moving=actor.position
    release()
    Input.action_release("sprint")
    walked+=length
    if not check(reached and actor.rescues==r,"walk "+str(from)+" -> "+str(target)+" at "+str(actor.position)+" stuck "+str(stuck)):
        print("Last contact ",actor.get_last_slide_collision().get_collider().get_path() if actor.get_last_slide_collision() else "none")
    await frames(2)

func rolling(start,n,label=""):
    if failed:return
    var place=field().place
    for i in n:
        var row=Atlas.LEDGES[place][start+i]
        var target=Vector3(row[0],row[2],row[1])
        if not await jump_to(target,label if i==n-1 else ""):
            check(false,"leap "+str(target))
            return

func trial():
    if failed:return
    var zone=field().place
    var route=Atlas.BELLS[zone]
    await goto_xz(route[3].x,route[3].z)
    if failed:return
    await key(KEY_C)
    if not check(field().bells.active,"race start "+zone):return
    for i in route[2]:
        if not await jump_to(Atlas.bell_landing(zone,i),"dash_"+zone if i==1 else ""):
            check(false,"race jump "+zone+str(i))
            return
    check(game.best_laps.has(zone),"finish "+zone)
    log_step("bells")

func get_site(id,photo=""):
    if failed:return
    var f=field()
    var row=book.SITE[f.place][id]
    var target:Vector3=row[2]
    var typ=row[0]
    if typ=="rune":
        check(game.has(id),"rune "+id)
        if photo:await shot(photo)
    else:
        if f.nearby!=id:
            var offset=Vector3(0,0,1.08) if typ in ["box","light","scope"] else Vector3(0,0,.21)
            if id=="box_sun":offset=Vector3(.98,0,.73)
            if id=="box_sprout" or id=="box_copse" or id=="box_lost":offset.z=.96
            if id=="orrery":offset.z=1.46
            if typ=="light":offset.z=1.23
            await run_line(target+offset)
            await frames(6)
        if not check(f.nearby==id,"interaction "+id+" actual "+f.nearby+" at "+str(actor.position)):return
        if typ in ["box","camp","light","scope","echo"]:
            await chat(id,photo)
        else:
            if photo:await shot(photo)
            await key(KEY_E)
            await frames(7)
    recorded(id)

func recorded(id):
    check(book.found(id) and not trophies.has(id),"first claim "+id)
    trophies.append(id)
    log_step(id)

func on_platform(id,x,z,start,n,photo=""):
    if failed:return
    await goto_xz(x,z)
    await rolling(start,n)
    await get_site(id,photo)

func cross(new_zone):
    if failed:return
    var from=field().place
    if from=="Tidevault" and new_zone=="ForestTrail":
        # Rejoin the valley through the high road and town. The entire
        # old teleport has to be walked; there is no scene cut at the border.
        await cross("Windward")
        await cross("Main")
        await cross("ForestTrail")
        return
    var lanes=[
        ["Main","Harbor",[[0,27],[0,40]]],
        ["Main","ForestTrail",[[0,-17],[0,-46]]],
        ["Main","Windward",[[35,3],[49,4]]],
        ["Windward","Tidevault",[[127,4],[132,3.4],[142,5],[149,5]]],
        ["Windward","Ridge",[[78,-28],[79,-36],[86,-42],[88,-47]]]]
    var initial=current_scene
    var shifts=travel.fades
    for lane in lanes:
        var road=lane[2]
        if lane[0]==new_zone and lane[1]==from:road.reverse()
        elif lane[0]!=from or lane[1]!=new_zone:continue
        await goto_xz(road[0][0]-district().position.x,road[0][1]-district().position.z)
        for p in road.slice(1):
            await run_line(Vector3(p[0],0,p[1]),.095,false,true)
            if failed:return
        await enter(new_zone)
        check(current_scene==initial and travel.fades==shifts,"no transfer "+from+" -> "+new_zone)
        return
    check(false,"missing pass to "+new_zone)

func threshold(id,scene):
    if failed:return
    if not check(field().nearby==id,"expected "+id+" got "+field().nearby):return
    await key(KEY_E)
    await enter(scene)

func town_trip():
    await goto_xz(-1.29,1.93)
    if failed:return
    await chat("elder","village_elder")
    await goto_xz(7.11,-.16)
    if failed:return
    await chat("baker")
    await goto_xz(9.51,3.64)
    await get_site("east")
    await goto_xz(-4.55,-.04)
    await get_site("west")
    await goto_xz(-8.54,-.31)
    await threshold("door","HearthInn")
    if failed:return
    await walk_to(-2.2,-.47)
    await chat("host","first_meal")
    await walk_to(0,3.51)
    await threshold("leave","Main")
    if failed:return
    await goto_xz(4.12,12.3)
    await run_line(Vector3(4.12,0,15.85))
    await cast_line(6)
    await run_line(Vector3(4.12,0,12.3))
    await goto_xz(-31.61,5.03)
    await get_site("pome")
    await on_platform("mem_town",-15.8,2.,8,3)
    await on_platform("box_sun",-28.,-6.84,4,4,"hilltop_chest")
    await on_platform("box_isle",-8.93,25.,20,3)
    await on_platform("shard_orchard",23.3,25.,15,3)
    await goto_xz(20.77,-3.71)
    await get_site("grain")
    await on_platform("mem_chime",11.74,3.43,11,3)
    if failed:return
    await trial()
    await get_site("shard_mill")
    await goto_xz(9.02,-2.12)
    await threshold("baked","Bakehouse")
    if failed:return
    await walk_to(0,-.93)
    await chat("bake","craft")
    recorded("baked")
    await walk_to(0,3.84)
    await threshold("shop_exit","Main")
    check(book.percent("Main")==100 and game.has("oath") and game.has("wind"),"town checklist")
    await cross("Windward")

func climb():
    await on_platform("box_copse",-28.87,13.,21,3)
    await run_line(Vector3(-35,0,14.94))
    await frames(32)
    await on_platform("light_s",-9.,12.8,11,4)
    await on_platform("shard_aerie",6.,20.8,27,3)
    await on_platform("light_e",26.,6.82,7,4)
    await goto_xz(-6.1,3.6)
    await get_site("field_herb")
    await goto_xz(-32.81,-17.25)
    await get_site("mem_wind")
    await on_platform("light_nw",-24.,-10.79,3,4,"wind_lit")
    if failed:return
    await trial()
    await get_site("orrery","north_star")
    if failed:return
    await key(KEY_V)
    await frames(99)
    await shot("zenith")
    await key(KEY_V)
    await on_platform("box_wind",35.,-15.81,24,3)
    await goto_xz(31.,-10.45)
    if failed:return
    await run_line(Vector3(31,0,-9.15))
    await rolling(2,1)
    await get_site("shard_gold")
    if failed:return
    check(await jump_to(Vector3(31,0,-4.78)),"broken bridge")
    await run_line(Vector3(31,0,-3.25))
    check(book.percent("Windward")==100,"wind checklist")
    await cross("Tidevault")
func tide_trip():
    await on_platform("rune_w",-26.,15.82,5,3)
    await on_platform("box_lost",-5.78,15.,23,3)
    await run_line(Vector3(-12.53,0,16.94))
    await frames(32)
    await on_platform("rune_e",18.,14.82,8,3)
    await goto_xz(24.,4.59)
    await run_line(Vector3(24,0,3.84))
    await rolling(3,2)
    await get_site("shard_tide")
    if failed:return
    check(await jump_to(Vector3(24,0,-4.55)),"cave landing")
    await on_platform("box_cave",27.,-10.82,15,4)
    if failed:return
    await run_line(Vector3(27,0,-19.77))
    await frames(28)
    await get_site("shard_vault")
    await goto_xz(13.63,-6.96)
    await get_site("vapor")
    await goto_xz(-13.49,-5.48)
    await get_site("mem_tide")
    await on_platform("rune_n",-27.,-10.82,11,4,"seal")
    if failed:return
    check(book.count(book.TIDE)==3 and field().extras.crossing.size()==3,"restored causeway")
    paths=null
    await trial()
    if failed:return
    await frames(21)
    await shot("audience")
    await threshold("moth","BossArena")
    await duel("moth")
    if failed:return
    await key(KEY_ENTER)
    await enter("Tidevault")
    recorded("moth")
    check(book.percent("Tidevault")==100 and not game.has("cleared"),"independent secret battle")
    await goto_xz(0.,-6.01)
    if failed:return
    await run_line(Vector3(0,0,6.32))
    check(actor.rescues==0,"walk unbroken causeway")
    await frames(18)
    await shot("causeway")
    await goto_xz(-3.6,12.08)
    if failed:return
    await key(KEY_TAB)
    await key(KEY_LEFT)
    await key(KEY_ENTER)
    await enter("Title")
    if failed:return
    await frames(59)
    var saved_pos=Vector3(game.saved.world_x,game.saved.world_y,game.saved.world_z)
    check(game.write_trip("user://trek7_auto.cfg") and game.read_trip("user://trek7_auto.cfg"),"round trip on disk")
    await shot("continue")
    await key(KEY_ENTER)
    await enter("Tidevault")
    if failed:return
    check(actor.position.distance_to(saved_pos)<.01 and game.has("moth") and game.has("orrery") and game.has("baked"),"restored after return to title")
    check(book.ratio().x==31 and field().extras.crossing.size()==3,"31 checked sites")
    await cross("ForestTrail")

func duel(which):
    if failed:return
    var arena=battle()
    var r=arena.rules
    check(r.elite==(which=="moth") and r.warm==(which=="spirit"),"correct enemy "+which)
    var start_bp=r.bp
    if which=="spirit":check(game.ambush and start_bp==3,"preemptive stun")
    var hits=[]
    var used_item=false
    var dawn=false
    var boosted=false
    await frames(74)
    await shot("foe_"+which)
    await key(KEY_F)
    while r.state=="choose" and r.turn<16 and not failed:
        var code=KEY_3
        var push=0
        if r.warm:code=[KEY_3,KEY_2,KEY_3][(r.turn-1)%3]
        elif r.elite:
            if r.turn<=3:code=[KEY_1,KEY_2,KEY_3][r.turn-1]
            elif r.bp==5:code=KEY_Q
            else:push=mini(3,r.bp)
        else:
            if r.turn==1:
                # An advanced traveler can end this fight on the first Dawn.
                # Spend the BP before the finisher to exercise both commands.
                code=KEY_1
                push=1
            elif r.turn==2:
                await key(KEY_I)
                await frames(5)
                await shot("bread")
                code=KEY_1
            elif r.turn==3:code=KEY_2
            elif r.turn==4:code=KEY_3
            elif r.bp==5:code=KEY_Q
            else:push=mini(3,r.bp)
        if (code==KEY_3 and r.mp<12) or (code==KEY_2 and r.mp<7):code=KEY_1
        for i in push:await key(KEY_E)
        boosted=boosted or push>0
        if code==KEY_Q:dawn=true
        await key(code)
        used_item=used_item or r.skill==r.BREAD
        hits.append(r.skill)
        if code==KEY_Q:
            await frames(24)
            await shot("dawn_"+which)
        await wait_turn()
    if not check(r.state=="victory",which+" defeated"):return
    check(r.breaks>=1,"break "+which)
    if not r.warm:check(dawn and r.phase==2 and r.known.count(true)==3 and r.resonant==(3 if r.elite else 4) and r.resonant*2==book.shards(),"phases "+which)
    if which=="stag":check(used_item and boosted and r.moon and r.baked and start_bp==4,"benefits carried")
    await frames(33)
    await shot("won_"+which)
    fights.append({"enemy":which,"opening_bp":start_bp,"actions":hits,"breaks":r.breaks,"phase":r.phase,"hp":r.hp})
func glen_trip():
    await on_platform("mem_forest",25.,-8.83,9,4)
    await goto_xz(12.61,-5.29)
    await get_site("dusk_herb")
    await goto_xz(.03,-1.44)
    await ring()
    await run_line(field().patrol.position,.003,true)
    if not travel.busy and not failed:check(await wait_for(func():return travel.busy,78),"spirit encountered")
    await enter("BossArena")
    await duel("spirit")
    if failed:return
    await key(KEY_ENTER)
    await enter("ForestTrail")
    await goto_xz(1.48,-3.13)
    await get_site("camp","campfire")
    await goto_xz(-3.2,-8.54)
    await get_site("glen")
    await on_platform("box_bluff",-22.,-6.83,5,4)
    await on_platform("shard_moss",-21.2,-2.,16,3)
    await goto_xz(0.,1.4)
    await run_line(Vector3(0,0,10.37))
    await goto_xz(-6.62,10.41)
    await run_line(Vector3(-6.62,0,7.25))
    await cast_line(6)
    await run_line(Vector3(-6.62,0,10.41))
    await on_platform("mem_south",-23.83,11.,13,3)
    await on_platform("box_sprout",23.78,19.,2,3)
    await run_line(Vector3(30.72,0,21.12))
    await frames(28)
    if failed:return
    var at=Atlas.BELLS.ForestTrail[3]
    await goto_xz(at.x,at.z)
    if failed:return
    await key(KEY_C)
    await rolling(0,2,"skipping")
    await get_site("shard_brook")
    if failed:return
    check(await jump_to(Atlas.bell_landing("ForestTrail",2)),"reach shore")
    check(book.ratio().x==40 and game.best_laps.size()==4 and game.has("windrunner"),"all four older regions")
    await frames(15)
    await key(KEY_M)
    await shot("complete")
    await key(KEY_C)
    await shot("gold_rush")
    await key(KEY_ESCAPE)
    await goto_xz(1.63,-3.12)
    if failed:return
    await key(KEY_R)
    if not check(field().mode=="atlas" and field().chart.mode=="travel","travel from hearth"):return
    await key(KEY_RIGHT)
    await key(KEY_RIGHT)
    await key(KEY_RIGHT)
    await key(KEY_RIGHT)
    check(field().chart.area=="Main","jump home")
    await shot("portals")
    await key(KEY_ENTER)
    await enter("Main")
func homecoming():
    await goto_xz(-1.06,-3.98)
    if failed:return
    await chat("bard","whole_song")
    check(game.has("verse"),"song")
    await key(KEY_TAB)
    await frames(6)
    await shot("equipped")
    await key(KEY_TAB)
    await goto_xz(0.,-10.51)
    await cross("ForestTrail")
    if failed:return
    await goto_xz(0.,-13.32)
    await frames(20)
    await shot("arch")
    await run_line(Vector3(0,0,-17.52),.06,true)
    await enter("BossArena")
    await duel("stag")
    if failed:return
    await key(KEY_ESCAPE)
    await enter("Main")
    if failed:return
    await frames(69)
    await shot("victory_day")
    await goto_xz(-1.25,1.91)
    if failed:return
    await chat("elder","guardian")
    check(game.saved.flags.has("guardian") and game.saved.bells.size()==4 and game.saved.flags.has("moth"),"adventure saved")
    await key(KEY_M)
    await frames(13)
    await shot("homecoming")
    await key(KEY_ESCAPE)
    await frames(27)

func cast_line(n=1):
    if failed:return
    var fishing=field().fishing
    await frames(6)
    if not check(field().nearby=="angling","fishing prompt"):return
    var before=game.kit.count_fish()
    for j in n:
        await key(KEY_E)
        if not check(await wait_for(func():return fishing.phase=="bite",154),"bite"):return
        await key(KEY_E)
        for k in fishing.rarity+1:
            if not check(await wait_for(func():return absf(fishing.drift-fishing.zone_center)<.026,143),"reel"):return
            await key(KEY_E)
        if not check(fishing.phase=="land" and game.kit.count_fish()==before+j+1,"caught by input"):return
        await frames(21)
    await shot("caught_"+field().place)
    await key(KEY_ESCAPE)
    log_step("fish "+str(n))

func extension():
    if field().place=="Main":
        check(game.write_trip("user://trek7_Main.cfg"),"archive")
        await cross("Harbor")
    if failed:return
    if field().place=="Harbor":
        await harbor_trip()
    if failed:return
    if field().place=="Ridge":
        await ridge_trip()

func crossing():
    if failed:return
    var name_id=field().place
    var end=Vector3(26.,0,20.49) if name_id=="Harbor" else Vector3(34.,3.31,-24.33)
    await ring()
    for i in field().pulse.BRIDGES[name_id].size():
        var p=field().pulse.BRIDGES[name_id][i]
        if not check(await jump_to(p,"solid_"+name_id if i==1 else ""),"crossing "+name_id):return
    check(await jump_to(end),"end of pulse bridge")
    log_step("bridge")

func uncover(id,x,z):
    await goto_xz(x,z)
    if failed:return
    await ring()
    await frames(26)
    await chat(id,"found_"+id)
    recorded(id)

func stalk(slot):
    if failed:return
    var place=field().place
    var mob=field().roamers[slot]
    var kind=mob.kind
    await goto_xz(mob.route[1],mob.route[2]+3.28)
    if failed:return
    await ring()
    check(mob.dazed>3.8,"stun "+kind)
    await frames(16)
    await shot("stalk_"+kind)
    await run_line(mob.position,.003,true)
    await enter("BossArena")
    if failed:return
    var r=battle().rules
    check(game.ambush and r.bp==5 and r.species==kind,"preempt "+kind)
    await key(KEY_F)
    await frames(40)
    await shot("skirmish_"+kind)
    await win_fight()
    if failed:return
    fights.append({"enemy":kind,"preemptive":game.ambush,"breaks":r.breaks,"turns":r.turn})
    await key(KEY_ENTER)
    await enter(place)
    check(game.kit.defeated.has(kind),"wild reward "+kind)
    log_step("hunted "+kind)

func vendor_trip():
    await goto_xz(-5.25,-1.96)
    if failed:return
    var kit=game.kit
    var fish=kit.count_fish()
    await key(KEY_E)
    if not check(field().mode=="desk","trade"):return
    await shot("market")
    for k in [KEY_D,KEY_D]:await key(k)
    var desk=field().desk
    check(desk.page=="sell" and kit.basket.has(8),"dragonfish")
    await click(321,539)
    await key(KEY_E)
    check(kit.count_fish()==fish-1,"successful sale")
    print("Trading ",kit.coins," / ",kit.stars)
    for k in [KEY_A,KEY_A,KEY_DOWN,KEY_E,KEY_DOWN,KEY_E,KEY_D,KEY_D,KEY_D,KEY_E,KEY_E,KEY_E]:await key(k)
    if not check(kit.light==4 and kit.gear==["moon","amber"],"forge and purchase "+str(kit.snapshot())):return
    await shot("blazing")
    for k in [KEY_D,KEY_E,KEY_2,KEY_DOWN,KEY_E]:await key(k)
    check(kit.slots==["moon","amber"],"equip")
    await shot("moon_amber")
    await key(KEY_ESCAPE)
    log_step("market")

func visit(there):
    if failed:return
    var f=field()
    var station=Atlas.STATIONS[f.place]
    await goto_xz(station.x-1.04,station.z+1.01)
    if failed:return
    await key(KEY_R)
    if not check(f.mode=="atlas" and f.chart.mode=="travel","fast travel at "+str(station)):return
    for i in 6:
        if f.chart.area==there:break
        await key(KEY_RIGHT)
    if not check(f.chart.area==there,"fast travel to "+there):return
    await key(KEY_ENTER)
    await enter(there)

func fisher():
    await goto_xz(0,4.65)
    await run_line(Vector3(.16,0,8.86))
    if failed:return
    await chat("seven_fisher","post_"+str(game.kit.guild))
    if game.kit.guild==1:
        await run_line(Vector3(0,0,13.44))
        await cast_line(6)
    elif game.kit.guild==2:
        await chat("seven_fisher","post_all")
    await run_line(Vector3(0,0,4.52))

func harbor_trip():
    await on_platform("box_quay",-29,-11.84,6,3)
    await goto_xz(-35.51,-3.54)
    await get_site("net")
    await goto_xz(-19,-9.74)
    await threshold("keeper","Watchroom")
    if failed:return
    await walk_to(0,.19)
    await chat("charts","ship_log")
    recorded("chart_table")
    await walk_to(0,3.95)
    await threshold("passage","Harbor")
    await stalk(1)
    await on_platform("box_coral",31,-10.78,9,3)
    await goto_xz(12.47,-16.42)
    await get_site("saltgrass")
    await stalk(0)
    await fisher()
    await vendor_trip()
    await goto_xz(26,4.66)
    await run_line(Vector3(26.,0.,8.32))
    await crossing()
    await uncover("drowned",32.91,22.51)
    await trial()
    if failed:return
    await key(KEY_E)
    recorded("cape")
    await frames(96)
    await shot("last_sun")
    await key(KEY_N)
    await frames(125)
    await shot("moonlit")
    if not check(cam.scenic and game.has("starlit"),"blue hour"):return
    await key(KEY_V)
    await run_line(Vector3(22,0,28.12))
    await frames(36)
    await uncover("sun_wall",-4.1,24.82)
    await goto_xz(-12.9,28.14)
    await get_site("mem_oars")
    await on_platform("mem_anchor",-25.85,26,12,3)
    if failed:return
    check(book.percent("Harbor")==100,"port of call")
    await goto_xz(-18,21.63)
    await run_line(Vector3(-18,0,12))
    if failed:return
    await ring()
    await run_line(Vector3(-18,0,4.75))
    for path in [Vector2(0,13.5),Vector2(26.,8.22)]:
        await goto_xz(path.x,4.72)
        await run_line(Vector3(path.x,0,path.y))
        if failed:return
        await ring()
        await frames(55)
        await shot("fest_"+str(int(path.x)))
        await run_line(Vector3(path.x,0,4.72))
    if failed:return
    check(game.has("regatta"),"the night of lights")
    await key(KEY_N)
    await visit("Windward")
    await stalk(1)
    await cross("Ridge")

func belfry(side):
    if failed:return
    var x=22.*side
    await goto_xz(x,-6.38)
    if failed:return
    if side<0:
        await ring()
        await frames(50)
        check(game.has("melt"),"pass the barrier")
        paths=null
    for i in 3:
        var p=Atlas.LEDGES.Ridge[(6 if side<0 else 9)+i]
        if not check(await jump_to(Vector3(x,p[2],p[1]+(.79 if i==2 else 0.))),"clock stairs"):return
    await ring()
    await frames(23)
    recorded("toll_w" if side<0 else "toll_e")
    await shot("chime_"+str(side))

func ridge_trip():
    await goto_xz(-31.,18.76)
    await rolling(12,2)
    if failed or not check(await jump_to(Vector3(-31.,2.81,27.1)),"frost chest approach"):return
    await get_site("box_frost")
    await on_platform("mem_ice",25,16.84,15,3)
    await goto_xz(-7,19.52)
    await threshold("lodge","SnowInn")
    if failed:return
    await walk_to(0,-1.99)
    await chat("stove","hearth")
    recorded("snow_lodge")
    await key(KEY_Q)
    await key(KEY_E)
    check(game.kit.meals>=1 and field().mode=="desk","make supper")
    await shot("supper")
    await key(KEY_ESCAPE)
    await walk_to(0,3.9)
    await threshold("passage","Ridge")
    await goto_xz(7.52,5.83)
    if failed:return
    check(actor.ground_kind=="ice","reached frozen lake")
    await cast_line(6)
    await goto_xz(-12.17,-18.07)
    await get_site("rime")
    await belfry(-1)
    await uncover("winter_wall",10.07,-23.18)
    await belfry(1)
    await goto_xz(34,-13.39)
    await crossing()
    await get_site("box_peak")
    await trial()
    if failed:return
    await ring()
    await frames(109)
    recorded("toll_n")
    await shot("clockface")
    await threshold("owl","BossArena")
    if failed:return
    var r=battle().rules
    check(r.owl and r.level==4,"owl adventure")
    await frames(53)
    await shot("frost")
    await key(KEY_F)
    await win_fight()
    if failed:return
    fights.append({"enemy":"owl","level":r.level,"breaks":r.breaks,"turns":r.turn,"phase":r.phase})
    check(r.breaks>0 and r.phase==2 and game.relay_open(),"unlocked rush")
    await frames(29)
    await shot("new_dawn")
    await key(KEY_R)
    await enter("Ridge")
    if failed:return
    recorded("owl")
    check(game.write_trip("user://trek7_Summit.cfg"),"save the summit for external EXE playback")
    check(book.percent("Ridge")==100 and game.best_laps.size()==6,"the bells")
    await visit("Harbor")
    await fisher()
    if failed:return
    check(game.kit.catches.size()==10 and game.kit.guild==3,"journal")
    await key(KEY_J)
    await key(KEY_UP)
    await frames(16)
    await shot("ten")
    await key(KEY_J)
    await cross("Main")
    await stalk(0)
    await goto_xz(4.6,3.68)
    if failed:return
    await chat("notice","bounty")
    check(game.has("warden") and game.kit.defeated.size()==4,"visitors")
    await key(KEY_H)
    await frames(16)
    await shot("six_lands")
    await key(KEY_ESCAPE)
    var kit=game.kit.snapshot()
    var saved_pos=actor.position
    await key(KEY_TAB)
    await key(KEY_LEFT)
    await key(KEY_ENTER)
    await enter("Title")
    if failed:return
    await frames(51)
    check(game.write_trip("user://trek7_return.cfg") and game.read_trip("user://trek7_return.cfg"),"disk save")
    await shot("unlocked")
    await key(KEY_ENTER)
    await enter("Main")
    if failed:return
    check(actor.position.distance_to(saved_pos)<.04 and kit==game.kit.snapshot() and game.has("regatta") and game.has("warden"),"final save and continue")
