extends SceneTree
## Shared input and screenshot harness. Each test owns a fresh SceneTree.
var failed:=false
var rendered:=false
var travel
var score
var game
var ticks=0
var evidence=[]
var in_movie=false
var cutoff=18000

func _initialize():
    rendered=DisplayServer.get_name()!="headless"
    in_movie="--movie" in OS.get_cmdline_user_args()
    start.call_deferred()

func _process(_delta):
    ticks+=1
    if ticks>cutoff:
        push_error("Watchdog at "+str(ticks))
        quit(2)
    return false

func start():
    travel=root.get_node("Travel")
    score=root.get_node("Score")
    game=root.get_node_or_null("Journey")
    run()
func run():pass

func check(ok,tag):
    if not ok:
        failed=true
        push_error("Check failed at %s: %s"%[ticks,tag])
    return ok

func frames(n):
    for i in n:await process_frame

func key(code):
    for pressed in [true,false]:
        var e=InputEventKey.new()
        e.keycode=code
        e.physical_keycode=code
        e.pressed=pressed
        Input.parse_input_event(e)
    await frames(2)

func click(x,y,button=MOUSE_BUTTON_LEFT):
    var pos=Vector2(x,y)
    var move=InputEventMouseMotion.new()
    move.position=pos
    move.global_position=pos
    Input.parse_input_event(move)
    for pressed in [true,false]:
        var e=InputEventMouseButton.new()
        e.position=pos
        e.global_position=pos
        e.pressed=pressed
        e.button_index=button
        Input.parse_input_event(e)
    await frames(2)

func load_outdoor(id:String):
    # Unit probes enter via the production overworld, including all neighbours.
    # Read the authored default spawn rather than duplicating it in the tests.
    var sample=load(game.Atlas.PATH[id]).instantiate()
    var point=sample.get_node("Player").position
    sample.free()
    travel.destination=id
    if not check(change_scene_to_file(travel.OVERWORLD)==OK,"open continental probe"):return
    await scene_changed
    current_scene.arrive(id,point_in_scene(point),Vector2.DOWN)
    await frames(5)

func load_at(path):
    if not check(change_scene_to_file(path)==OK,"load "+str(path)):
        quit(2)
        await process_frame
        return
    await scene_changed
    await frames(4)

func wait_for(fn:Callable,n=180):
    for i in n:
        if fn.call():return true
        await process_frame
    return false

func battle():
    return travel.skirmish if travel.skirmish else current_scene

func reached(id):
    if not current_scene or travel.busy:return false
    if travel.skirmish:return id=="BossArena" and current_scene.name=="Overworld"
    return current_scene.name==id or (current_scene.name=="Overworld" and current_scene.region==id)

func arrive(name_id):
    # 180 physical ticks (three seconds of simulated time). An uncapped
    # empty viewport can render hundreds of frames before the initial fade.
    var ok=false
    for tick in 180:
        if reached(name_id):
            ok=true
            break
        if "--fixed-fps" in OS.get_cmdline_args():await process_frame
        else:await physics_frame
    if not check(ok,"arrive "+name_id):return
    check(travel.shade.modulate.a==0,"transition fade")
    print("Arrived ",name_id," at ",ticks)

func shot(label):
    evidence.append([label,ticks])
    if not rendered or in_movie:return
    await RenderingServer.frame_post_draw
    var img=root.get_texture().get_image()
    check(img.get_size()==Vector2i(1280,720),"viewport "+label)
    check(img.save_png("res://checks/journey/"+label+".png")==OK,label)
    print("Captured ",label)

func district():
    if current_scene.name=="Overworld":return current_scene.zones[current_scene.region]
    return current_scene

func point_in_scene(at:Vector3)->Vector3:
    return district().to_global(at) if current_scene.name=="Overworld" else at

func field():
    if current_scene.name=="Overworld":return current_scene.field
    return current_scene.get_node("JourneyUI/Field")

func plant(x,z):
    var p=current_scene.get_node("Player")
    p.position=point_in_scene(Vector3(x,0,z))
    p.velocity=Vector3.ZERO
    current_scene.get_node("Camera3D").snap()
    await frames(5)

func release():
    for dir in ["move_left","move_right","move_up","move_down"]:
        Input.action_release(dir)

func walk_to(x,z,exit_map:=false,limit:=700):
    var hero=current_scene.get_node("Player")
    var target=point_in_scene(Vector3(x,0,z))
    var start_pos=hero.position
    var from=current_scene
    for i in limit:
        if travel.busy or current_scene!=from:break
        var d=target-hero.position
        if d.length()<.068:break
        var v=d.normalized()
        for pair in [["move_right",v.x],["move_left",-v.x],["move_down",v.z],["move_up",-v.z]]:
            if pair[1]>.01:Input.action_press(pair[0],pair[1])
            else:Input.action_release(pair[0])
        await physics_frame
    release()
    if exit_map:
        check(travel.busy or from!=current_scene,"exit from "+str(start_pos)+" towards "+str(target))
    else:
        await frames(2)
        check(current_scene==from and hero.position.distance_to(target)<.15,"walking "+str(start_pos)+" -> "+str(target)+" ended "+str(hero.position if is_instance_valid(hero) else null))

func wait_turn(cap:=670):
    var arena=battle()
    if not check(arena.busy,"command accepted on turn %d"%arena.rules.turn):return
    var ok=await wait_for(func():return not arena.busy,cap)
    check(ok and arena.hud.active and arena.rules.state in ["choose","defeat","victory"],"turn completed")
    print("T ",arena.rules.turn," ",arena.rules.state," HP ",arena.rules.hp," MP ",arena.rules.mp," BP ",arena.rules.bp," enemy ",arena.rules.stag_hp," shield ",arena.rules.shield)

func materials(world):
    var count=0
    for m in world.find_children("*","MeshInstance3D",true,false):
        if m.mesh==null:continue
        for i in m.mesh.get_surface_count():
            var mat=m.get_active_material(i)
            if mat is BaseMaterial3D:
                check(mat.roughness>=.95 and mat.metallic_specular==0 and mat.metallic==0 and mat.texture_filter==0,"material "+str(m.get_path()))
                count+=1
            elif mat is ShaderMaterial:
                check(mat.shader!=null,"shader")
            else:
                check(false,"missing material "+str(m.get_path()))
    for s in world.find_children("*","SpriteBase3D",true,false):
        check(s.texture_filter==0,"nearest "+str(s.get_path()))
    print("Materials ",world.name," ",count)
    check(count>5,"meshes present")
    return count

func chat(id,capture="",pause=0):
    var f=field()
    if not check(f.nearby==id,"prompt "+id+" actual "+f.nearby):return
    var anchor=f.player.position
    await key(KEY_E)
    if not check(f.mode=="talk","conversation "+id):return
    await frames(10)
    check(f.chars>1 and f.chars<f.pages[0].length(),"typed text")
    Input.action_press("move_up")
    await frames(4)
    Input.action_release("move_up")
    check(f.player.position==anchor and not f.player.is_physics_processing(),"dialogue locks movement")
    for idx in f.pages.size():
        await frames(6)
        if int(f.chars)<f.pages[f.page].length():await key(KEY_E)
        if not capture.is_empty():
            await frames(21 if not idx else 3)
            check(is_equal_approx(f.cam.rotation_degrees.x,-29.),"dialogue pitch")
            await shot(capture if idx==0 else capture+"_"+str(idx))
        await frames(pause)
        await key(KEY_ENTER)
    check(f.mode=="free" and f.player.is_physics_processing(),"return to field")
    await frames(3)

func done(name_id):
    print(name_id," FAILED" if failed else " PASS")
    score.finish(1 if failed else 0)
