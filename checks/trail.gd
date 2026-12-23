extends SceneTree
var failed = false
var travel
func _initialize():
    run.call_deferred()
func check(ok, info):
    if not ok:
        failed = true
        push_error(info)
func shot(label):
    for i in 5: await RenderingServer.frame_post_draw
    check(root.get_texture().get_image().save_png("res://checks/"+label+".png")==OK,label)
    print("Saved ",label)
func validate():
    var frames = current_scene.get_node("Player/AnimatedSprite3D").sprite_frames
    for k in ["S","N","E"]:
        var anim = "walk" if k=="S" else "walk_"+k
        check(frames.get_frame_count(anim)==8 and frames.get_animation_loop(anim) and frames.get_animation_speed(anim)==9,anim)
        for i in 8:
            var t = frames.get_frame_texture(anim,i)
            check(t.resource_path.ends_with("walk_%s_%02d.png" % [k,i+1]) and t.get_image().get_used_rect().end.y==64,anim+" feet")
    var n = 0
    for node in current_scene.forest.find_children("*","MeshInstance3D",true,false):
        for i in node.mesh.get_surface_count():
            var m = node.get_active_material(i)
            check(m.roughness>=.95 and m.metallic_specular==0 and m.texture_filter==0 and m.albedo_texture!=null,node.name)
            n+=1
    print(current_scene.name," surfaces ",n)
    check(n>100,"missing models")
    check(is_equal_approx(current_scene.get_node("Camera3D").rotation_degrees.x,-29),"pitch")
    for tree in current_scene.trees:
        check(tree.find_children("*","CollisionShape3D",true,false).size()==1,"tree")
func cross(action,expected,spawn):
    Input.action_press(action)
    for i in 60:
        await physics_frame
        if travel.busy: break
    Input.action_release(action)
    check(travel.busy,"did not trigger")
    var peak = 0.0
    var mid = false
    for i in 90:
        await process_frame
        peak = max(peak,travel.shade.modulate.a)
        mid = mid or (travel.shade.modulate.a>.1 and travel.shade.modulate.a<.9)
        if not travel.busy: break
    check(mid and peak>.99 and travel.shade.modulate.a==0 and not travel.busy,"fade")
    check(current_scene.name==expected,"destination")
    var p = current_scene.get_node("Player")
    check(p.position.distance_to(spawn)<.01 and p.is_physics_processing(),"spawn")
    print(current_scene.name," spawn ",p.position," caption ",travel.title.text)
    await shot(expected)
func run():
    travel = root.get_node("Travel")
    change_scene_to_file("res://main.tscn")
    await scene_changed
    validate()
    current_scene.get_node("Player").position = Vector3(0,0,-11.2)
    current_scene.get_node("Camera3D").snap()
    await cross("move_up","ForestTrail",Vector3(0,0,17.3))
    if failed:
        quit(1)
        return
    validate()
    var player = current_scene.get_node("Player")
    var cam = current_scene.get_node("Camera3D")
    for x in [-3,3]:
        for s in [-1,1]:
            player.position=Vector3(x,0,6+4*s)
            player.move_and_collide(Vector3(0,0,-s*4))
            check(abs(player.position.z-6)>3,"bank")
    player.position = Vector3(0,0,6)
    player.move_and_collide(Vector3.RIGHT*3)
    check(player.position.x>1 and player.position.x<1.15,"rail")
    player.position=Vector3(0,0,10.5)
    Input.action_press("move_up")
    for i in 170: await physics_frame
    Input.action_release("move_up")
    print("Bridge end ",player.position)
    check(player.position.z<2,"bridge")
    await physics_frame
    for data in [["bridge",0,9.6],["camp",1.6,-1.5],["arch",0,-12.8]]:
        player.position = Vector3(data[1],0,data[2])
        cam.snap()
        await shot(data[0])
    player.position = Vector3(0,0,17.3)
    cam.snap()
    await cross("move_down","Main",Vector3(0,0,-11.2))
    print("TRAIL FAILED" if failed else "TRAIL PASS")
    root.get_node("Score").finish(1 if failed else 0)
