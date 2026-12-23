extends SceneTree
func _initialize():
    run.call_deferred()
func run():
    var scene = load("res://main.tscn").instantiate()
    root.add_child(scene)
    var cam = scene.get_node("Camera3D")
    cam.set_process(false)
    cam.position = Vector3(0,24,32)
    cam.rotation_degrees.x = -36
    cam.fov = 37
    for i in 8: await RenderingServer.frame_post_draw
    quit(root.get_texture().get_image().save_png("res://checks/layout.png"))
