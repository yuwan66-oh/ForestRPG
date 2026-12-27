extends "res://checks/driver.gd"
## This replay starts at ProjectSettings' real main scene. All gameplay,
## equipment, inventory and position changes result from input only.
var stamps={}
var turns=[]
var surfaces=0
var stems
var rgb
var bypassed=false
var watch_stag
var lines=preload("res://checks/sightlines.gd").new()

func _process(delta):
    if stems:stems.drain()
    if is_instance_valid(watch_stag):lines.sample(watch_stag)
    return super(delta)

func _finalize():
    if rgb:rgb.close()

func mark(s):
    stamps[s]=ticks
    print("MARK ",s," ",ticks)

func log_action(name_id):
    var r=battle().rules
    turns.append({"enemy":r.enemy,"action":name_id,"hp":r.hp,"mp":r.mp,"bp":r.bp,"turn":r.turn,"boss_hp":r.stag_hp,"shield":r.shield,"state":r.state,"tick":ticks})

func inspect_world():
    surfaces+=materials(battle())
    if not travel.skirmish and district().name in ["Main","ForestTrail","HearthInn"]:
        check(is_equal_approx(field().cam.rotation_degrees.x,-29.),"pitch at "+str(ticks))
        check(is_equal_approx(field().player.sprite.pixel_size,.03125),"scale")

func path_to(points):
    for p in points:
        if failed:return
        await walk_to(p[0],p[1])

func scene_exit(x,z,target):
    if failed:return
    if target=="ForestTrail":
        var world=current_scene
        var before=travel.fades
        Input.action_press("move_up")
        for i in 920:
            await physics_frame
            if world.get_node("Player").position.z<=-48.:break
        release()
        check(current_scene==world and before==travel.fades and world.region==target,"old town gate and boundary crossed on foot")
    else:await walk_to(x,z,true)
    await arrive(target)
    if not failed:inspect_world()

func conversation(id,capture,hold:=56):
    if failed:return
    await frames(10)
    mark("post_"+id if game.has("cleared") else id)
    await chat(id,capture,hold)
    mark(("post_" if game.has("cleared") else "")+id+"_end")

func start_town():
    await load_at(ProjectSettings.get_setting("application/run/main_scene"))
    check(current_scene.name=="Title" and game.saved.is_empty() and score.testing,"clean title")
    inspect_world()
    mark("title")
    await frames(88)
    await shot("journey_title")
    await frames(56)
    await key(KEY_ENTER)
    await arrive("Main")
    inspect_world()
    check(not game.hard and not game.quick and score.theme=="meadow","adventure")
    mark("town")
    await frames(72)
    await shot("journey_town")
    await path_to([[-1.29,1.93]])
    await conversation("elder","journey_request",76)
    check(game.has("oath"),"village quest")
    await path_to([[2.9,2.11],[3.36,1.06],[7.11,-.16]])
    await conversation("baker","journey_baker",44)
    check(game.bag.bread==2,"bakery")
    await path_to([[9.51,3.64]])
    await conversation("east","journey_charm",62)
    check(game.has("wind"),"auto equip")
    await path_to([[7.01,.95],[3.33,1.03],[2.38,2.36],[-3.26,2.47],[-4.19,2.83],[-4.86,2.35],[-4.55,-.04]])
    await conversation("west","journey_loot",57)
    check(game.bag.dew==2,"herbs")
    mark("bag")
    await key(KEY_TAB)
    await key(KEY_DOWN)
    await frames(62)
    await shot("journey_pack")
    await frames(44)
    await key(KEY_RIGHT)
    await frames(27)
    await shot("journey_map")
    await frames(42)
    await key(KEY_TAB)
    mark("inn_walk")
    await path_to([[-4.67,1.09],[-7.54,.99],[-8.54,-.31]])
    if failed:return
    await frames(16)
    check(field().nearby=="door","inn approach")
    await key(KEY_E)
    await arrive("HearthInn")
    inspect_world()
    mark("inn")
    await frames(67)
    await path_to([[-1.21,1.37]])
    await frames(14)
    await shot("journey_room")
    await path_to([[-2.2,-.47]])
    await conversation("host","journey_hearth",64)
    check(game.has("host") and game.hp==220 and game.mp==60,"inn rest")
    await path_to([[0,3.51]])
    if failed:return
    await key(KEY_E)
    await arrive("Main")
    mark("northbound")
    await path_to([[-7.57,1.02],[-4.59,1.16],[-3.78,-1.47],[-1.06,-3.98]])
    await conversation("bard","journey_bard",48)
    await path_to([[0,-5.76]])
    await shot("journey_north")
    await scene_exit(0,-14.05,"ForestTrail")

func spirit():
    mark("trail")
    check(score.theme=="dusk","music trail")
    await frames(35)
    await path_to([[0,6.1]])
    await shot("journey_bridge")
    mark("bridge")
    await path_to([[0,-1.44]])
    if failed:return
    await frames(33)
    bypassed=field().patrol!=null and not travel.busy
    check(bypassed,"central lane clear")
    await shot("journey_patrol")
    mark("contact")
    await scene_exit(-3.68,-1.44,"BossArena")
    if failed:return
    check(battle().rules.warm and battle().rules.protected_by_wind,"warm battle with wind")
    mark("warm")
    await frames(71)
    await shot("journey_warm")
    await key(KEY_F)
    for k in [KEY_3,KEY_2,KEY_3]:
        await frames(22)
        await key(k)
        await wait_turn()
        log_action("warm"+str(k))
    check(game.has("spirit") and game.bag.dew==3 and battle().rules.hp==205 and battle().rules.mp==29 and game.hp==236 and game.mp==63 and game.hero.rank==2,"warm reward and costs")
    await frames(55)
    await shot("journey_gift")
    mark("gift")
    await key(KEY_ENTER)
    await arrive("ForestTrail")
    if failed:return
    check(field().ttl>0 and not field().toast_area().intersects(travel.title.get_global_rect()),"re-entry toast")
    await shot("journey_reentry")
    await frames(57)
    mark("after_spirit")
    check(not field().patrol and Engine.time_scale==1. and game.saved.place=="ForestTrail","re-entry")
    await key(KEY_TAB)
    await key(KEY_DOWN)
    await key(KEY_DOWN)
    await shot("journey_herb")
    await frames(22)
    await key(KEY_ENTER)
    check(game.mp==63 and game.bag.dew==3,"full after level-up, herb conserved")
    await frames(48)
    await key(KEY_TAB)
    await path_to([[1.48,-3.13]])
    await conversation("camp","journey_camp",62)
    check(game.hp==236 and game.mp==63 and game.has("camp"),"healed")
    await path_to([[.58,-6.43],[-.09,-7.36],[-3.17,-8.57]])
    await conversation("glen","journey_third",45)
    check(game.opened.size()==3 and game.bag.bread==4,"all chests")
    await path_to([[0,-9.68],[0,-13.33]])
    if failed:return
    await frames(28)
    mark("arch")
    await shot("journey_arch")
    await scene_exit(0,-17.52,"BossArena")

func wait_event(tag,n,delay=0):
    var ok=await wait_for(func():return current_scene.event==tag,n)
    if not check(ok,"event "+tag):return
    mark(tag)
    await frames(delay)

func god_of_the_grove():
    var a=current_scene
    var r=a.rules
    watch_stag=a
    lines.begin(a.stage)
    check(not r.warm and r.bp==2 and r.hp==252 and r.mp==66 and r.rank==3 and r.bag.bread==4,"boss loadout")
    check(r.shield==4 and r.intent().damage==21,"wind")
    check(a.motion.beat=="idle" and a.motion.hit_count==0,"idle stag on entry")
    mark("arena")
    await frames(74)
    await shot("journey_arena")
    await frames(24)
    await key(KEY_F)
    for code in [KEY_1,KEY_2,KEY_3,KEY_1]:
        await frames(18)
        mark("turn"+str(r.turn))
        await key(code)
        if r.turn==4:
            await wait_event("break",150,7)
            check(a.fx.crystal_count==62,"all break shards")
            check(a.motion.beat=="stunned","head bowed from shatter")
            await shot("journey_break")
        await wait_turn()
        log_action(str(code))
    check(r.breaks==1 and r.shield==0 and r.hp==183 and r.known.count(true)==3 and r.bp==5,"setup")
    check(a.motion.beat=="stunned" and a.contact_count==2 and a.motion.hit_count==4,"two melee and four hits")
    await key(KEY_F)
    await frames(46)
    mark("q")
    await key(KEY_Q)
    await frames(56)
    await shot("journey_ultimate")
    await wait_event("daybreak",124)
    await wait_for(func():return r.pending==0,130)
    await frames(6)
    await shot("journey_slash")
    await wait_event("aurora",260)
    check(a.motion.beat=="awakening" and r.shield==4 and a.motion.hit_count==10,"stand then roar")
    await shot("journey_aurora")
    await wait_turn()
    log_action("Q")
    check(r.action_damage==740 and a.ultimate_count==1 and r.charging and a.awakening_count==1 and score.rise>.99,"awaken")
    check(a.motion.beat=="warning","charge through player choice")
    mark("pre_burst")
    await frames(24)
    await key(KEY_I)
    await frames(32)
    await shot("journey_item")
    await frames(37)
    await click(965,235)
    await wait_event("burst",180,67)
    check(a.motion.beat=="cast","starfall from raised antlers")
    await shot("journey_burst")
    await wait_turn()
    log_action("bread")
    check(r.hp==187 and r.bag.bread==3 and r.shield==4,"item and absorbed burst")
    await key(KEY_F)
    for n in [2,1,1]:
        mark("turn"+str(r.turn))
        await frames(17)
        for i in n:
            await key(KEY_E)
            await frames(7)
        if n==2:
            await shot("journey_boost")
            await frames(14)
        if r.turn==9:await key(KEY_F)
        await key(KEY_3)
        if r.turn==9:
            await wait_event("peace",290)
            await wait_event("sunlit",172)
            await shot("journey_dawn")
        await wait_turn()
        log_action("light+"+str(n))
    check(a.hud.outcome=="victory" and r.breaks==2 and a.hitstop_count==2,"9-turn win")
    check(a.motion.paper.get_shader_parameter("opacity")<.001 and not a.stage.halo.visible and not a.stage.shadow.visible,"no ghost at victory")
    check(lines.clear_view(),"clear view through all nine stag turns")
    watch_stag=null
    check(r.turn==9 and game.has("cleared") and game.bag.bread==3 and r.hp==156 and r.mp==14 and game.hp==game.HP and game.mp==game.MP and game.hero.rank==5,"remaining HP / MP / supplies")
    check(game.saved.place=="Main" and game.saved.flags.has("cleared") and game.unlocked,"win checkpoint")
    mark("victory")
    await frames(40)
    await shot("journey_victory")
    await frames(42)
    await key(KEY_ESCAPE)
    await arrive("Main")

func home():
    mark("return")
    await frames(60)
    inspect_world()
    check(field().homecoming>=0 and score.theme=="meadow","parade")
    await shot("journey_parade")
    await frames(66)
    await path_to([[-1.25,1.91]])
    await conversation("elder","journey_guardian",80)
    check(game.has("guardian") and game.title()=="森荫守护者","guardian")
    await path_to([[-1.42,1.71],[-1.91,.15],[-1.86,-2.34],[-1.02,-3.98]])
    await conversation("bard","journey_verse",50)
    check(game.has("verse") and game.saved.flags.has("guardian"),"song delivered")
    if failed:return
    mark("journal")
    await key(KEY_TAB)
    await frames(44)
    await shot("journey_epilogue")
    await key(KEY_RIGHT)
    await frames(52)
    await shot("journey_journal")
    await frames(89)
    await key(KEY_ESCAPE)
    await frames(73)
    mark("end")

func run():
    if in_movie:
        stems=load("res://checks/stems.gd").new()
        if "--rgb" in OS.get_cmdline_user_args():
            var where="res://checks/journey/reel/"
            rgb=load("res://checks/rgb.gd").new()
            rgb.begin(root,where)
            stems.begin(score,where)
        else:stems.begin(score)
    cutoff=20400
    await start_town()
    if not failed:await spirit()
    if not failed:await god_of_the_grove()
    if not failed:await home()
    if stems:stems.end()
    var report={"events":evidence,"cues":stamps,"ticks":ticks,"seconds":ticks/60.,
        "turns":turns,"guardian":game.has("guardian"),"objects":game.opened,"flags":game.flags,
        "surfaces":surfaces,"route_pass":not failed,"movie":in_movie,"graphics":rendered,
        "view_frames":lines.frames,"trees":lines.worst}
    var id="recording" if in_movie else ("journey" if rendered else "rehearsal")
    if rgb:id="take_rgb"
    var file=FileAccess.open("res://checks/journey/"+id+".json",FileAccess.WRITE)
    file.store_string(JSON.stringify(report,"  "))
    file.close()
    print("Replay ticks=",ticks," seconds=",ticks/60.," surfaces=",surfaces)
    done("JOURNEY")
