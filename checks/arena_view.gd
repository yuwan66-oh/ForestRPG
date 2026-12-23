extends SceneTree

func _initialize():
    run.call_deferred()

func run():
    change_scene_to_file("res://scenes/boss_arena.tscn")
    await scene_changed
    current_scene.get_node("Overlay").hide()
    var cam=current_scene.get_node("Camera3D")
    cam.glide(Vector3(0,1.86,0),26.5,0,-29,.027,.2)
    for i in 28: await RenderingServer.frame_post_draw
    root.get_node("Score").finish(root.get_texture().get_image().save_png("res://checks/arena/panorama.png"))
