extends SceneTree
## Full black-box path for the arena: enter via the arch, send actual input,
## observe state and rendered frames. No combat stats are patched by this test.
const TOWN="res://main.tscn"
const TRAIL="res://scenes/forest_trail.tscn"
const ARENA="res://scenes/boss_arena.tscn"
var travel
var game
var failed=false
var captures={}
var graphics=true
var alternate=false
var movie=false
var trace=[]
var elapsed=0
var seen={}
var max_shards=0
var flips=[]
var start_sky:Color
var start_ambient:Color

func _initialize():
    alternate="--alternate" in OS.get_cmdline_user_args()
    movie="--movie" in OS.get_cmdline_user_args()
    graphics=DisplayServer.get_name()!="headless"
    if DirAccess.make_dir_recursive_absolute("res://checks/arena")!=OK:
        push_error("Unable to create checks/arena")
        quit(2)
        return
    run.call_deferred()

func _process(_delta):
    elapsed+=1
    if elapsed>14000:
        push_error("Battle test watchdog")
        quit(2)
    return false

func expect(ok,text):
    if not ok:
        failed=true
        push_error(text)

func frames(n):
    for i in n: await process_frame

func shot(id):
    if captures.has(id):return
    captures[id]=true
    if not graphics or movie:return
    # Keep the standard victory and all the main-route reference images intact.
    if alternate and id!="starfall": return
    await RenderingServer.frame_post_draw
    var img=root.get_texture().get_image()
    expect(img.get_size()==Vector2i(1280,720),id+" resolution")
    expect(img.save_png("res://checks/arena/"+id+".png")==OK,id+" output")
    print("Saved ",id)

func key(code):
    for down in [true,false]:
        var k=InputEventKey.new()
        k.keycode=code
        k.physical_keycode=code
        k.pressed=down
        Input.parse_input_event(k)
    await frames(2)

func click(point:Vector2,button:=MOUSE_BUTTON_LEFT):
    var move=InputEventMouseMotion.new()
    move.position=point
    move.global_position=point
    Input.parse_input_event(move)
    for down in [true,false]:
        var m=InputEventMouseButton.new()
        m.position=point
        m.global_position=point
        m.button_index=button
        m.pressed=down
        Input.parse_input_event(m)
    await frames(2)

func walk(action,limit):
    Input.action_press(action)
    for tick in limit:
        await physics_frame
        if travel.busy:break
    Input.action_release(action)

func arrived(path):
    var mid=false
    var peak=0.
    for i in 130:
        await process_frame
        var a=travel.shade.modulate.a
        mid=mid or (a>.1 and a<.9)
        peak=max(a,peak)
        if not travel.busy and i>3:break
    expect(mid and peak>.99 and !travel.busy and travel.shade.modulate.a<.01,"transition")
    expect(current_scene!=null and current_scene.scene_file_path==path,"destination "+path)
    print("Transition: ",path," shade=",peak)

func initial():
    game=current_scene
    var r=game.rules
    expect(r.hp==220 and r.mp==60 and r.bp==1 and r.boost==0 and r.turn==1,"hero reset")
    expect(r.stag_hp==1560 and r.shield==4 and r.phase==1 and r.known.count(true)==0,"stag reset")
    expect(game.stage.phase==0 and game.awakening_count==0 and game.hud.outcome=="" and game.hud.active,"presentation reset")
    start_sky=game.stage.env.sky.sky_material.sky_horizon_color
    start_ambient=game.stage.env.ambient_light_color
    expect(start_sky.is_equal_approx(Color("4e9491")) and start_ambient.is_equal_approx(Color("829cce")),"sky and ambient reset")
    expect(game.fx.crystal_count==0 and not paused,"not frozen")
    expect(game.motion!=null and game.motion.beat=="idle" and game.motion.hit_count==0,"fresh motion")
    expect(game.contact_count==0 and game.boss.position==game.motion.home,"no carry-over from dash")
    expect(game.deer.texture.resource_path=="res://assets/characters/boss/stag.png","original idle")
    expect(game.deer.texture_filter==0 and game.hero.texture_filter==0,"sprites")
    var height=game.deer.pixel_size*547
    expect(height>=4.8 and height<=5.5,"stag size")
    expect(is_equal_approx(game.cam.rotation_degrees.x,-29) and game.cam.attributes.dof_blur_far_enabled,"lens")
    var surfaces=0
    for m in game.stage.find_children("*","MeshInstance3D",true,false):
        for i in m.mesh.get_surface_count():
            var mat=m.get_active_material(i)
            if mat is ShaderMaterial:
                expect(mat.shader.resource_path in ["res://scripts/battle/haze.gdshader","res://scripts/battle/aurora.gdshader"],"shader")
            else:
                expect(mat.roughness>=.95 and mat.metallic_specular==0 and mat.metallic==0 and mat.texture_filter==0 and mat.albedo_texture!=null,"material "+m.name)
                surfaces+=1
    expect(surfaces>200,"missing meshes")
    var dust=game.stage.get_node("Fireflies").mesh.material
    expect(dust.roughness>=.95 and dust.metallic_specular==0 and dust.texture_filter==0,"particle material")
    for cue in game.fx.CUES:expect(game.fx.sounds[cue] is AudioStreamWAV,"audio "+cue)
    print("Checked surfaces=",surfaces," cues=",game.fx.CUES.size()," height=",height)

func turn(which,boost,mouse=false):
    var r=game.rules
    var before=[r.turn,r.hp,r.mp,r.bp,r.shield,r.stag_hp,r.breaks]
    var first_contact=which<3 and not r.known[which]
    var flipped=false
    if movie:
        for i in posmod(which-game.hud.cursor,4):await key(KEY_RIGHT)
        await frames(37)
    if boost>0:
        for j in boost:
            if j==1:await click(game.hud.BOOST_RECT.get_center())
            else:await key(KEY_E)
            expect(r.boost==j+1 and game.fx.last_sound=="boost%d"%(j+1),"reserve")
        if boost==3 and not movie:
            await key(KEY_E)
            expect(r.boost==3 and r.bp==before[3]-3,"cap")
            await key(KEY_ESCAPE)
            expect(r.bp==before[3] and r.boost==0,"refund")
            for j in 3:await key(KEY_E)
            await frames(6)
            expect(game.hud.border>0,"gold border")
            await shot("boost")
    if movie:
        await frames(17)
        await key(KEY_ENTER)
    elif mouse:
        await click(game.hud.card(which).get_center())
    elif r.turn==1:
        for j in game.hud.cursor: await key(KEY_LEFT)
        await key(KEY_RIGHT)
        expect(game.hud.cursor==1,"key selection")
        await key(KEY_LEFT)
        await key(KEY_ENTER)
    else:await key(KEY_1+which)
    expect(game.busy and r.skill==which,"input blocked or wrong skill, turn "+str(r.turn))
    if failed:return
    var tag_ticks=0
    var last=""
    var motion=false
    var focus=false
    if before[0]==1 and not movie:
        await key(KEY_E)
        await key(KEY_3)
        expect(r.skill==which and r.boost==0 and r.mp==before[2],"busy lock")
    for i in 620:
        await process_frame
        if which<3 and game.hud.turning[which]:
            flipped=true
        if game.event!=last:
            last=game.event
            tag_ticks=0
            seen[last]=true
        tag_ticks+=1
        if abs(game.cam.yaw)>5:motion=true
        if game.cam.attributes.dof_blur_far_distance<19:focus=true
        if game.event=="cast" and tag_ticks==24:
            await shot("cast")
            if which==3:await shot("heal")
        if game.event=="burst" and tag_ticks==68:await shot("starfall")

        if game.event=="hitstop":expect(paused,"no hitstop")
        if r.shield==0:
            expect(game.motion.beat=="stunned" and game.motion.glow<.02,"hold weak stance throughout zero guard")
        if game.motion.beat=="rise":expect(r.shield==r.armor,"stand only after full shield")
        if game.event=="aurora" and game.hud.cinematic>0:expect(game.motion.beat=="awakening","awaken with roar")
        if game.event=="break":
            max_shards=max(max_shards,game.fx.crystal_count)
            if tag_ticks==(5 if movie else 10):
                expect(game.fx.crystal_count>=50 and game.cam.shake>0,"shatter or shake")
                var checked=0
                for piece in game.fx.get_children():
                    if not String(piece.name).begins_with("Shard"):continue
                    var mat=piece.material_override
                    expect(piece is MeshInstance3D and mat.roughness>=.95 and mat.metallic_specular==0 and mat.texture_filter==0,"shard material")
                    checked+=1
                expect(checked==62,"shard instances")
                await shot("break")
        if game.event=="aurora" and tag_ticks==24:
            expect(game.stage.phase>.99 and game.cam.yaw>8 and game.hud.banner_alpha>.7,"awakening")
            expect(game.stage.env.sky.sky_material.sky_horizon_color!=start_sky and game.stage.env.ambient_light_color!=start_ambient,"sky and ambient transition")
            expect(game.stage.curtains[3].material_override.get_shader_parameter("strength")>.5,"aurora curtain")
            await shot("awakening")
        if game.event=="enemy" and tag_ticks==31:await shot("enemy")
        if not game.busy:break
    expect(not game.busy and not paused,"turn timeout "+str(before[0]))
    expect(motion and focus,"camera")
    if which<3:
        expect(r.known[which],"reveal")
        expect(flipped==first_contact and is_equal_approx(game.hud.reveal_scale[which],1.0),"flip animation once per weakness")
        if flipped:flips.append(r.ELEMENTS[which])
        var dmg=0
        for j in range(1+boost):
            dmg+=r.POWER[which]*(2 if before[4]<=j else 1)
        expect(before[5]-r.stag_hp==mini(before[5],dmg),"damage")
        if r.breaks>before[6] and r.stag_hp>0:
            expect(r.shield==0 and r.hp==before[1] and !r.charging,"skip or interrupt")
    else:expect(r.action_healing>0 and r.mp==before[2]-10,"healing")
    if r.state=="choose":
        expect(r.turn==before[0]+1 and r.bp==mini(5,before[3]-boost+1) and r.boost==0,"BP economy")
    var record=[before[0],which,boost,r.hp,r.mp,r.bp,r.stag_hp,r.shield,r.breaks,r.phase,r.state]
    trace.append(record)
    print("TURN ",record)

func run():
    travel=root.get_node("Travel")
    if "--full" in OS.get_cmdline_user_args():
        change_scene_to_file(TOWN)
        await scene_changed
        await walk("move_right",35)
        await walk("move_up",175)
        await walk("move_left",45)
        await walk("move_up",175)
        await arrived(TRAIL)
        if failed:
            quit(1)
            return
        await walk("move_up",680)
    else:
        change_scene_to_file(TRAIL)
        await scene_changed
        current_scene.get_node("Player").position=Vector3(0,0,-13.5)
        current_scene.get_node("Camera3D").snap()
        await walk("move_up",78)
    await arrived(ARENA)
    if failed:
        quit(1)
        return
    initial()
    await shot("arrival")
    await frames(74)
    await shot("arena")
    if movie:
        for cmd in [[0,0],[1,0],[2,0],[0,0],[2,3],[1,3],[2,1],[3,0],[0,2],[0,1]]:
            await turn(cmd[0],cmd[1])
            if failed:
                quit(1)
                return
        await frames(65)
        print("MOVIE VICTORY ",game.hud.outcome)
        root.get_node("Score").finish(0 if game.hud.outcome=="victory" else 1)
        return
    if alternate:
        for j in 13:
            await turn(0,0,j==1)
            if failed or game.rules.hp<=0:break
        expect(game.hud.outcome=="defeat","defeat")
        await key(KEY_R)
        await arrived(ARENA)
        if failed:
            quit(1)
            return
        initial()
    await click(game.hud.BOOST_RECT.get_center())
    expect(game.rules.boost==1,"boost click")
    await click(Vector2(800,365),MOUSE_BUTTON_RIGHT)
    expect(game.rules.bp==1 and game.rules.boost==0,"mouse refund")
    await key(KEY_4)
    expect(!game.busy and game.rules.mp==60,"full-health heal should not spend MP")
    var sequence=[[0,0],[1,0],[2,0],[0,0],[2,3],[1,3],[2,1],[3,0],[0,2],[0,1]]
    if alternate:sequence=[[0,0],[1,0],[2,0],[0,0],[2,3],[0,0],[3,1],[2,2],[2,3]]
    for cmd in sequence:
        await turn(cmd[0],cmd[1],game.rules.turn%2==0)
        if alternate and game.rules.turn==7: expect(game.rules.hp==52 and seen.has("burst"),"82 damage burst")
        if failed:break
        if game.rules.turn==4 and game.rules.state=="choose":
            expect(game.rules.known.count(true)==3,"all weaknesses")
            await shot("revealed")
        if game.rules.turn==6:expect(game.rules.charging,"phase 2 charge")
    if failed:
        quit(1)
        return
    expect(game.rules.state=="victory" and game.hud.outcome=="victory","victory")
    expect(seen.has("hitstop") and max_shards==62 and game.hitstop_count>=2,"break")
    expect(game.fx.crystal_count==0,"shards cleared")
    expect(game.awakening_count==1 and game.stage.phase>.99,"awaken once")
    await shot("victory")
    if alternate:
        await click(game.hud.RESULT_ACTIONS[1].get_center())
        await arrived(TOWN)
        var report=FileAccess.open("res://checks/arena/alternate.json",FileAccess.WRITE)
        report.store_string(JSON.stringify({"turns":trace,"events":seen.keys(),"reveals":flips,"pass":not failed},"  "))
        report.close()
        print("ALTERNATE FAILED" if failed else "ALTERNATE PASS")
        root.get_node("Score").finish(1 if failed else 0)
        return
    await click(game.hud.RESULT_ACTIONS[0].get_center())
    await arrived(ARENA)
    if failed:
        quit(1)
        return
    initial()
    for j in 13:
        await turn(0,0,j==1)
        if failed or game.rules.hp<=0:break
    expect(game.rules.state=="defeat" and game.hud.outcome=="defeat","defeat")
    await shot("defeat")
    await key(KEY_RIGHT)
    await key(KEY_ENTER)
    await arrived(TOWN)
    if not failed:
        expect(current_scene.get_node("Player").position.distance_to(Vector3(.55,0,3.6))<.01,"town plaza")
        await shot("home")
    var log=FileAccess.open("res://checks/arena/results_"+("rendered" if graphics else "headless")+".json",FileAccess.WRITE)
    log.store_string(JSON.stringify({"turns":trace,"shots":captures.keys() if graphics else [],"max_shards":max_shards,"events":seen.keys(),"reveals":flips,"pass":not failed},"  "))
    log.close()
    print("BATTLE FAILED" if failed else "BATTLE PASS")
    root.get_node("Score").finish(1 if failed else 0)


