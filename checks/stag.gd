extends "res://checks/driver.gd"
## Play the real combat UI. Observe every rendered/simulated frame, including
## hitstop. Only the final edge-case fixtures seed particular shield/HP pairs.
var Motion
var Pose
var tracked
var previous_clock = -1.
var previous_hits = 0
var impulses = 0
var springs = 0
var stopped = 0
var weak_frames = 0
var held_frames = 0
var seen={}
var trace=[]
var supplied=[]
var last_beat=""
var sight=preload("res://checks/sightlines.gd").new()

func _process(delta):
    if is_instance_valid(tracked) and not failed:
        inspect(tracked)
    return super(delta)

func inspect(a):
    var m=a.motion
    var r=a.rules
    sight.sample(a)
    check(m.art.texture==Motion.IMAGES[m.pose] and not m.art.flip_h,"pose image and right-facing data")
    check(m.paper.get_shader_parameter("pose_tex")==m.art.texture,"drawn texture")
    var center=[207.,448.25,448.5,448.25,448.5][m.pose]
    var floor_y=549. if not m.pose else 569.
    var anchor=Vector2(center,floor_y)-m.art.texture.get_size()*.5
    check(m.art.texture_filter==0 and m.art.offset==Vector2(-anchor.x,anchor.y),"filter and measured foot origin")
    check(m.art.offset==m.paper.get_shader_parameter("offset_pixels"),"shader and sprite alignment")
    check(m.art.scale==Vector3.ONE and is_equal_approx(m.art.position.y,.024),"no rigid bob")
    check(is_equal_approx(m.art.pixel_size,.009689214),"constant world scale")
    if m.beat!=last_beat:
        last_beat=m.beat
        seen[last_beat]=true
        trace.append([ticks,r.turn,last_beat,r.shield,r.stag_hp])
    if r.shield==0:
        weak_frames+=1
        check(m.pose==Pose.WEAK and m.beat=="stunned","no early recovery at zero guard")
        check(m.glow<=.02 and m.stage.halo.material_override.get_shader_parameter("tint").a<.02,"exhausted light")
    else:
        check(m.pose!=Pose.WEAK,"only broken at zero")
    if r.charging and r.state=="choose":
        held_frames+=1
        check(m.pose==Pose.ROAR and m.beat=="warning","charge persists through selection")
    if m.hit_count!=previous_hits:
        check(m.hit_count==previous_hits+1 and m.recoil>.48,"new impulse on each hit")
        check(m.paper.get_shader_parameter("flash")>.39,"hit flash")
        impulses+=1
        previous_hits=m.hit_count
    if m.recoil<-.08:springs+=1
    if stopped>0 and paused and previous_clock>=0:
        check(is_equal_approx(m.clock_s,previous_clock),"shader clock paused")
    if paused:
        stopped+=1
        previous_clock=m.clock_s
        if a.event=="hitstop":check(m.pose==Pose.WEAK,"weak pose from very first hitstop frame")
        else:check(m.beat=="contact" and m.actor.position.is_equal_approx(m.contact),"lunge stops on contact")
    else:previous_clock=-1.
    if m.pose!=Pose.ATTACK:
        check(m.actor.position.is_equal_approx(m.home),"home transform restored")
    if m.pose==Pose.CAST:
        check(m.glow>1.6,"rune power in cast")
    if m.pose==Pose.ROAR:
        check(m.glow>=1.,"roar pulse")

func watch():
    tracked=current_scene
    sight.begin(tracked.stage)
    previous_hits=0
    last_beat=""
    var m=tracked.motion
    check(m and m.pose==Pose.IDLE and m.hit_count==0,"pristine motion on entry")
    check(m.art.material_override==m.paper and m.paper.shader==Motion.PAPER,"stag shader attached")
    check(m.art.billboard==BaseMaterial3D.BILLBOARD_FIXED_Y and not m.art.shaded,"matte Y billboard")
    check(is_equal_approx(547.*m.art.pixel_size,5.3),"idle height")
    check(m.paper.get_shader_parameter("wind_mask")==Motion.WIND,"loose leaves map")
    for i in Motion.IMAGES.size():
        var image=Motion.IMAGES[i]
        check(image.get_size()==(Vector2(421,551) if not i else Vector2(897,591)),"canvas "+str(i))
        supplied.append(image.resource_path)

func beat(tag:String,delay:=0,cap:=360):
    var ok=await wait_for(func():return tracked.motion.beat==tag,cap)
    if not check(ok,"reached "+tag):return
    if delay:await frames(delay)
    check(tracked.motion.beat==tag,"held "+tag)

func play():
    game.fresh(true)
    await load_at(travel.ARENA)
    watch()
    var a=current_scene
    var m=a.motion
    var r=a.rules
    var initial=m.clock_s
    await frames(21)
    await shot("stag_idle")
    await frames(79)
    await shot("stag_exhale")
    check(m.clock_s>initial+1.5 and m.paper.get_shader_parameter("clock_s")>1.5,"breath advances")
    await key(KEY_1)
    await wait_for(func():return m.hit_count==1,120)
    await frames(4)
    await shot("stag_recoil")
    await beat("windup",31)
    check(a.boss.position.x<m.home.x-.21 and m.lean<-.9,"gather weight")
    await shot("stag_attack")
    await beat("lunge",9)
    check(a.boss.position.x>m.home.x and a.boss.position.x<m.contact.x,"forward travel")
    await shot("stag_lunge")
    await beat("contact",1)
    check(paused and r.hp==194 and a.contact_count==1,"melee hitstop and damage")
    await shot("stag_contact")
    await wait_turn()
    check(m.pose==Pose.IDLE and a.boss.position==m.home and r.shield==3,"idle after melee")
    await key(KEY_2)
    await beat("windup")
    await wait_turn()
    check(a.contact_count==2 and r.hp==162,"whip is physical")
    await key(KEY_3)
    await beat("cast",27)
    check(a.event=="enemy" and r.intent().name=="落叶风刃","magic in first phase")
    materials(a.fx)
    await shot("stag_wind")
    await wait_turn()
    await key(KEY_1)
    await beat("stunned")
    check(paused and r.stunned,"break entry")
    await wait_for(func():return a.event=="break",55)
    await frames(11)
    await shot("stag_shards")
    await frames(27)
    check(a.fx.crystal_count>0 and a.hud.banner=="BREAK","stun with fragments")
    await shot("stag_break")
    await wait_turn()
    check(r.bp==5 and r.shield==0 and not r.stunned and m.pose==Pose.WEAK,"vulnerability held into choice")
    await frames(23)
    await shot("stag_weak")
    await key(KEY_Q)
    await beat("rise",3,450)
    check(r.shield==4 and r.action_damage==672 and m.hit_count==10 and m.lift>0,"all six open hits before standing")
    await shot("stag_rise")
    await beat("awakening",36)
    check(a.cam.shake>0. and a.fx.has_node("WindArc0"),"roar shake and wind")
    check(a.cam.yaw < -26.,"leftmost orbit")
    await shot("stag_orbit_left")
    materials(a.fx)
    await frames(15)
    await shot("stag_orbit_sweep")
    await wait_for(func():return a.event=="aurora",110)
    check(a.hud.banner_alpha>.85 and a.stage.phase>.99 and a.awakening_count==1,"awakening")
    await shot("stag_roar")
    await beat("warning",29)
    check(a.fx.has_node("WindArc1"),"charge wind")
    await shot("stag_warning")
    await wait_turn()
    await frames(35)
    check(r.charging and r.hp==134 and held_frames>=30,"charged target warning")
    await shot("stag_charged")
    await key(KEY_5)
    await key(KEY_1)
    await beat("cast",29)
    check(a.event=="burst" and r.intent().name=="星陨森潮","cast after roar")
    await shot("stag_cast")
    await wait_turn()
    check(r.hp==138 and not r.charging and m.pose==Pose.IDLE and m.hit_count==10,"burst complete")
    check(stopped>=12 and weak_frames>=230 and impulses==10 and springs>20,"hitstop, vulnerability and springs observed")
    check(a.fx.get_child_count()==10 and not paused,"transients cleaned up")
    tracked=null

func edge_cases():
    game.fresh(true)
    await load_at(travel.ARENA)
    watch()
    var a=current_scene
    var r=a.rules
    # Crossing half HP and breaking on the same contact. Defer the roar so
    # it cannot overwrite WEAK in the vulnerable player turn.
    r.stag_hp=814
    r.shield=1
    await key(KEY_F)
    await key(KEY_1)
    await wait_turn()
    check(r.stag_hp==780 and r.phase==2 and r.phase_intro_pending and not a.awakening_count,"pending at exactly half")
    check(r.shield==0 and a.motion.pose==Pose.WEAK,"coincident break wins")
    await key(KEY_1)
    await wait_turn()
    check(r.action_damage==68 and r.charging and a.awakening_count==1 and not r.phase_intro_pending,"delayed roar once")
    for i in 3:await key(KEY_E)
    await key(KEY_1)
    await wait_turn()
    check(r.shield==0 and not r.charging and r.hp==220 and a.motion.pose==Pose.WEAK,"cancel starfall")
    await key(KEY_1)
    await wait_turn()
    check(r.shield==4 and not paused and a.motion.pose==Pose.IDLE,"second recovery")
    # Healing spends a vulnerable action too. It must reveal the rise with
    # the camera on the stag before the next telegraph, without an extra hit.
    r.shield=1
    await key(KEY_1)
    await wait_turn()
    var hits=a.motion.hit_count
    await key(KEY_4)
    await beat("rise",4)
    check(a.cam.framing.x< -3. and r.shield==4 and a.motion.hit_count==hits,"heal into a visible recovery")
    await shot("stag_heal_rise")
    await wait_turn()
    check(a.contact_count>=1,"phase two physical rush")
    tracked=null
    game.fresh(true,true)
    await load_at(travel.ARENA)
    watch()
    check(current_scene.rules.armor==5 and current_scene.rules.phase==2,"hard entry")
    score.motion=false
    await key(KEY_1)
    await wait_turn()
    check(current_scene.motion.pose==Pose.ROAR and current_scene.motion.paper.get_shader_parameter("motion")<.5,"motion preference")
    score.motion=true
    tracked=null
    game.fresh()
    game.encounter="spirit"
    await load_at(travel.ARENA)
    check(current_scene.motion==null and current_scene.deer.material_override==null,"no stag state in warmup")
    check(current_scene.deer.hframes==6 and current_scene.deer.flip_h,"keep warmup sprites")

func prepare_motion():
    # A SceneTree test starts before autoloads. Resolve the gameplay script
    # after Score is present, exactly as a scene change does in the game.
    Motion=load("res://scripts/battle/stag_motion.gd")
    Pose=Motion.Pose

func run():
    prepare_motion()
    await play()
    if not failed:await edge_cases()
    print("Sight clearance ",sight.worst)
    check(sight.clear_view(),"unobstructed across the full camera path")
    for tag in ["idle","windup","lunge","contact","withdraw","cast","stunned","rise","awakening","warning"]:
        check(tag in seen,"covered "+tag)
    var report={"pass":not failed,"sequence":trace,"stopped_frames":stopped,"weak_frames":weak_frames,
        "view_frames":sight.frames,"trees":sight.worst,
        "warning_frames":held_frames,"impulses":impulses,"rebound_frames":springs,"drawings":supplied.slice(0,5),"shots":evidence}
    if rendered:
        var file=FileAccess.open("res://checks/journey/stag.json",FileAccess.WRITE)
        file.store_string(JSON.stringify(report,"  "))
        file.close()
    print("Observed hits ",impulses,", BREAK frames ",weak_frames,", paused ",stopped,", charge frames ",held_frames)
    done("STAG MOTION")
