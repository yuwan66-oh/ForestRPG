extends "res://checks/driver.gd"
## A rotating selection of actual GLB modules shot at the gameplay angle.
func run():
    await load_at("res://scenes/windward.tscn")
    var stage=Node3D.new()
    current_scene.add_child(stage)
    stage.position.y=64.
    var camera=current_scene.get_node("Camera3D")
    camera.set_process(false)
    camera.position=stage.position+Vector3.UP*3.+camera.basis.z*23.
    camera.attributes.dof_blur_near_enabled=false
    camera.attributes.dof_blur_far_enabled=false
    var env=current_scene.get_node("WorldEnvironment").environment
    env.volumetric_fog_enabled=false
    env.fog_density=.001
    env.background_color=Color("7b90b3")
    var field_ui=field()
    field_ui.hide()
    for group in [
        [["harbor",0,0],["maple",-7,-.85],["keeper",0,-1],["market_red",6.,.45],["barrels",-4.,2.]],
        [["ridge",0,0],["pine",-7,0],["lodge",0,0],["toll",4,1],["pine",6,-1]],
        [["ridge",0,0],["clock",0,-1],["minute",0,.86,3.59],["hour",0,.91,3.59],["ruin",-6,1],["seal",6,1]],
        [["harbor",0,0],["beacon_base",-5,0],["beacon",-5,0,5.77],["cutter",1,0],["dory",6,1],["jetty",3,-3]]
    ]:
        for prop in group:
            var model=load("res://assets/models/seven_"+prop[0]+".glb").instantiate()
            model.position=Vector3(prop[1],prop[3] if prop.size()>3 else 0.,prop[2])
            if prop[0]=="hour":model.rotation.z=.93
            if prop[0]=="minute":model.rotation.z=-1.24
            if prop[0] in ["dory","cutter"]:model.rotation.y=.57
            stage.add_child(model)
            if prop[0] in ["pine","maple"]:
                var mesh=model.find_children("*","MeshInstance3D",true,false)[0]
                var found=false
                for j in mesh.mesh.get_surface_count():
                    var m=mesh.get_active_material(j)
                    if not m.resource_name.begins_with("Canopy"):continue
                    found=true
                    check(m.transparency==BaseMaterial3D.TRANSPARENCY_ALPHA_SCISSOR,"cutout")
                    check(m.cull_mode==BaseMaterial3D.CULL_DISABLED,"leaf card backs")
                    check(m.albedo_texture.get_image().detect_alpha()!=Image.ALPHA_NONE,"alpha mask")
                check(found,"foliage canopies")
        if group[1][0]=="clock":
            camera.position=stage.position+Vector3.UP*4.1+camera.basis.z*24.
        if group[1][0]=="beacon_base":
            camera.position=stage.position+Vector3.UP*5.8+camera.basis.z*29.
        await frames(9)
        materials(stage)
        await shot("kit_"+group[1][0])
        for child in stage.get_children():child.queue_free()
        await frames(2)
    done("SEVEN ART")
