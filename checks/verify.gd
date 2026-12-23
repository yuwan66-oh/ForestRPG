extends SceneTree

func _initialize():
    run.call_deferred()

func run():
    var scene = load("res://main.tscn").instantiate()
    root.add_child(scene)
    var count = 0
    if scene.get_node("Camera3D").outline.material_override.shader != load("res://scripts/locator.gdshader"):
        root.get_node("Score").finish(13)
        return
    for node in scene.forest.find_children("*", "MeshInstance3D", true, false):
        if node.name == "Ground":
            continue
        for i in node.mesh.get_surface_count():
            var mat = node.get_active_material(i)
            if mat.roughness < 0.95 or mat.metallic_specular != 0 or mat.texture_filter != BaseMaterial3D.TEXTURE_FILTER_NEAREST or not mat.albedo_texture:
                root.get_node("Score").finish(1)
                return
            count += 1
    print("Material surfaces ",count)
    var cottage = scene.get_node("Village/Cottage")
    if count < 8 or scene.houses.size() != 3 or scene.trees.size() < 80 or cottage.find_children("*","MeshInstance3D",true,false)[0].mesh.get_surface_count() != 8:
        root.get_node("Score").finish(2)
        return
    for frame in 6:
        await RenderingServer.frame_post_draw

    var player = scene.get_node("Player")
    var sprite = player.get_node("AnimatedSprite3D")
    if not is_equal_approx(sprite.pixel_size, 0.03125) or sprite.texture_filter != BaseMaterial3D.TEXTURE_FILTER_NEAREST:
        root.get_node("Score").finish(3)
        return
    var frames: SpriteFrames = sprite.sprite_frames
    if frames.get_frame_count("walk") != 8 or not frames.get_animation_loop("walk") or frames.get_animation_speed("walk") != 9.0 or frames.get_frame_count("idle") != 1:
        root.get_node("Score").finish(9)
        return
    for i in 8:
        var tex = frames.get_frame_texture("walk", i)
        var rect = tex.get_image().get_used_rect()
        if tex.resource_path != "res://assets/characters/hero/walk_S_%02d.png" % (i+1) or rect.size.y != 62 or rect.end.y != tex.get_height()/2.0 + sprite.offset.y:
            push_error("Hero frame or foot anchor mismatch: %d" % (i+1))
            root.get_node("Score").finish(10)
            return
    if frames.get_frame_texture("idle", 0) != frames.get_frame_texture("walk", 2):
        root.get_node("Score").finish(11)
        return
    print("Hero: 8 frames, 9 FPS, 62 px, feet anchored, idle #03")
    if "--house" in OS.get_cmdline_user_args():
        player.hide()
        await RenderingServer.frame_post_draw
        root.get_node("Score").finish(root.get_texture().get_image().save_png("res://checks/house.png"))
        return
    if root.get_texture().get_image().save_png("res://checks/player.png") != OK:
        root.get_node("Score").finish(4)
        return
    var start = player.position
    var directions = [Vector3.LEFT, Vector3.RIGHT, Vector3.FORWARD, Vector3.BACK]
    var keys = [KEY_A, KEY_D, KEY_W, KEY_S, KEY_LEFT, KEY_RIGHT, KEY_UP, KEY_DOWN]
    for i in keys.size():
        var before = player.position
        press(keys[i],true)
        for frame in 9:
            await physics_frame
        var diff = player.position - before
        print(OS.get_keycode_string(keys[i])," ",diff," flip=",sprite.flip_h," ",sprite.animation)
        if diff.dot(directions[i%4]) < 0.2 or sprite.animation != ["walk_E","walk_E","walk_N","walk"][i%4] or (i%4<2 and sprite.flip_h != (i%4==0)):
            root.get_node("Score").finish(5)
            return
        if i==0:
            await RenderingServer.frame_post_draw
            if root.get_texture().get_image().save_png("res://checks/left.png") != OK:
                root.get_node("Score").finish(6)
                return
        press(keys[i],false)
        for frame in 3:
            await physics_frame
        if sprite.animation != ["idle_E","idle_E","idle_N","idle"][i%4] or not player.velocity.is_zero_approx():
            root.get_node("Score").finish(7)
            return
        player.position = start
    press(KEY_D, true)
    var visited := {}
    var wrapped := false
    var previous := -1
    for tick in 70:
        await physics_frame
        if sprite.animation == &"walk_E":
            visited[sprite.frame] = true
            if previous == 7 and sprite.frame == 0:
                wrapped = true
            previous = sprite.frame
    press(KEY_D, false)
    await physics_frame
    if visited.size() != 8 or not wrapped:
        push_error("Incomplete walk loop")
        root.get_node("Score").finish(12)
        return
    print("Walk playback: ", visited.keys(), " wrapped=", wrapped)
    player.position = cottage.to_global(Vector3(0,0,4.55))
    press(KEY_W,true)
    for frame in 48:
        await physics_frame
    press(KEY_W,false)
    print("Steps stop: ",player.position)
    var local_stop = cottage.to_local(player.position)
    if absf(local_stop.z - (2.69 + 1.15 / 2 + 0.26)) > 0.01 or absf(local_stop.x) > 1.05:
        root.get_node("Score").finish(8)
        return
    print("PASS")
    root.get_node("Score").finish(0)

func press(code: int, down: bool):
    var event := InputEventKey.new()
    event.keycode = code
    event.physical_keycode = code
    event.pressed = down
    Input.parse_input_event(event)



