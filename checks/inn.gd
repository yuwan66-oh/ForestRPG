extends "res://checks/driver.gd"
func surfaces(n):
    var count=0
    for obj in n.find_children("*","MeshInstance3D",true,false):
        for i in obj.mesh.get_surface_count():
            var m=obj.get_active_material(i)
            if m is ShaderMaterial:
                check("unshaded" in m.shader.code,"only unlit VFX shaders")
                continue
            check(m.metallic==0 and m.metallic_specular==0 and m.roughness>=.95 and m.texture_filter==0 and m.albedo_texture!=null,"room material")
            count+=1
    return count
func run():
    await load_at("res://scenes/hearth_inn.tscn")
    var cam=current_scene.get_node("Camera3D")
    var player=current_scene.get_node("Player")
    check(current_scene.has_node("Landmarks/host"),"innkeeper")
    check(score.theme=="meadow" and score.ambient.stream==score.bank.fireplace,"hearth score")
    check(is_equal_approx(cam.rotation_degrees.x,-29.) and player.surface(player.position)=="timber","exploration")
    await frames(29)
    await shot("inn")
    print("Interior surfaces ",surfaces(current_scene))
    for path in [[Vector3(-2,0,1),Vector3.FORWARD*4],[Vector3(3.47,0,-1),Vector3.FORWARD*4],
                 [Vector3(2.1,0,1.05),Vector3.RIGHT*4],[Vector3.ZERO,Vector3.BACK*6],[Vector3.ZERO,Vector3.RIGHT*9]]:
        check(player.test_move(Transform3D(Basis(),path[0]),path[1]),"blocked "+str(path[0]))
    player.position=Vector3(.2,0,-.77)
    cam.study(Vector3(1.18,1.46,-2.26))
    await frames(55)
    await shot("hearth")
    await load_at("res://main.tscn")
    var chest=current_scene.get_node("Landmarks/west")
    player=current_scene.get_node("Player")
    player.position=Vector3(-4.41,0,-.15)
    player.face(Vector2.LEFT)
    cam=current_scene.get_node("Camera3D")
    cam.study(Vector3(-5.37,1.,-.6),.76)
    cam.snap()
    await frames(35)
    check(surfaces(chest)>6 and player.test_move(player.transform,Vector3.LEFT*2),"chest")
    await shot("coffer")
    chest.open()
    await frames(61)
    check(is_equal_approx(chest.lid.rotation_degrees.x,-108) and chest.opened,"hinge")
    await shot("loot")
    done("INN")
