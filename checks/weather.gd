extends SceneTree
var failed=false
func _initialize():run.call_deferred()
func check(ok,label):
    if not ok:failed=true;push_error(label)
func capture(label):
    for j in 8:await RenderingServer.frame_post_draw
    check(root.get_texture().get_image().save_png("res://checks/journey/"+label+".png")==OK,label)
func run():
    for path in ["res://main.tscn","res://scenes/forest_trail.tscn"]:
        change_scene_to_file(path)
        await scene_changed
        await process_frame
        var w=current_scene.get_node("Weather")
        if not w.mounted:
            push_error("No active weather")
            quit(1)
            return
        var player=current_scene.get_node("Player")
        var cam=current_scene.get_node("Camera3D")
        var score=root.get_node("Score")
        check(w.wind.size()>70 and w.skies.size()>=4,"wind and light")
        for batch in [w.drops,w.leaves]:
            for k in batch.mesh.get_surface_count():
                var mat=batch.mesh.surface_get_material(k)
                check(mat.texture_filter==0 and mat.metallic_specular==0 and mat.roughness>=.95 and mat.albedo_texture!=null,"FX material")
        var anchor=current_scene.trees[0]
        var body=anchor.find_children("*","CollisionShape3D",true,false)[0]
        var initial=body.global_transform
        var start=w.drops.get_instance_transform(3)
        var leaf=w.leaves.get_instance_transform(1)
        var name_id="river" if w.trail else "spring"
        if w.trail:player.position.z=9.96
        cam.snap()
        await capture(name_id)
        for i in 45:await process_frame
        check(body.global_transform==initial,"tree collision moved")
        check(w.drops.get_instance_transform(3)!=start and w.leaves.get_instance_transform(1)!=leaf,"stationary FX")
        check(w.water.get_shader_parameter("age")>.55,"water shader clock")
        score.quality=0
        score.apply_options()
        await process_frame
        await process_frame
        check(not current_scene.get_node("WorldEnvironment").environment.volumetric_fog_enabled,"low quality")
        score.quality=2
        score.apply_options()
        await process_frame
        await process_frame
        check(current_scene.get_node("WorldEnvironment").environment.volumetric_fog_enabled,"high quality")
        print(name_id," animated clusters ",w.wind.size())
    print("WEATHER FAILED" if failed else "WEATHER PASS")
    root.get_node("Score").finish(1 if failed else 0)
