extends SceneTree
var scene
var cam
var player
var failed = false
func _initialize():
    run.call_deferred()
func check(ok, message):
    if not ok:
        push_error(message)
        failed = true
func shot(label):
    for tick in 5: await RenderingServer.frame_post_draw
    var img = root.get_texture().get_image()
    check(img.save_png("res://checks/"+label+".png")==OK,label)
    print("Captured ",label)
func run():
    scene = load("res://main.tscn").instantiate()
    root.add_child(scene)
    cam = scene.get_node("Camera3D")
    player = scene.get_node("Player")
    await physics_frame
    await shot("plaza")
    check(is_equal_approx(cam.rotation_degrees.x,-29.0),"pitch")
    for h in scene.houses:
        player.position = h.to_global(Vector3(0,0,-3.2))
        cam.snap()
        for tick in 20: await process_frame
        var mesh = h.find_children("*","MeshInstance3D",true,false)[0]
        check(mesh.transparency>.85,"fade "+h.name)
        if h.name=="Inn": await shot("behind")
        player.position = h.to_global(Vector3(0,0,4.2))
        cam.snap()
        for tick in 19: await process_frame
        check(is_zero_approx(mesh.transparency),"restore "+h.name)
    for x in [-17.7,17.7]:
        for z in [-13.7,13.7]:
            player.position = Vector3(x,0,z)
            cam.snap()
            check(cam.is_position_in_frustum(player.position),"feet off screen")
            for corner in [Vector2.ZERO,Vector2(1280,0),Vector2(0,720),Vector2(1280,720)]:
                var ray = cam.project_ray_normal(corner)
                var hit = cam.position-ray*cam.position.y/ray.y
                check(abs(hit.x)<48 and abs(hit.z)<48,"terrain edge "+str(hit))
    player.position = Vector3(0,0,-12.4)
    cam.snap()
    await shot("north")
    player.position = Vector3(.55,0,3.6)
    cam.snap()
    for tick in 20: await process_frame
    cam.set_process(false)
    cam.position = Vector3(0,21.5,36)
    cam.fov = 32
    cam.attributes.dof_blur_far_distance = 47
    await shot("town")
    cam.position = Vector3(14,10.85,12.65)
    cam.fov = 31
    cam.attributes.dof_blur_near_distance = 7
    cam.attributes.dof_blur_far_distance = 14
    await shot("canopy")
    cam.set_process(true)
    player.position = Vector3(14,0,-2.7)
    cam.snap()
    await shot("grove")
    print("TOWN FAILED" if failed else "TOWN PASS")
    root.get_node("Score").finish(1 if failed else 0)
