extends SceneTree
func _initialize():
    run.call_deferred()

func run():
    var world = Node3D.new()
    root.add_child(world)
    var cam = Camera3D.new()
    world.add_child(cam)
    cam.position = Vector3(0,12,21)
    cam.rotation_degrees.x = -29
    cam.fov = 34
    var sun = DirectionalLight3D.new()
    sun.rotation_degrees = Vector3(-46,32,0)
    sun.shadow_enabled = true
    world.add_child(sun)
    var locations = {"town_ground":[0,0],"inn":[-7,-2],"bakery":[6,-2],"oak":[0,-2],"shrub":[2,1],"wildflowers":[2,1.5],"rail":[-4,3],"notice":[4,3],"lantern":[-2,3],"fountain":[0,4]}
    for key in locations:
        var node = load("res://assets/models/"+key+".glb").instantiate()
        world.add_child(node)
        node.position = Vector3(locations[key][0],0,locations[key][1])
        var meshes = node.find_children("*","MeshInstance3D",true,false)
        if node is MeshInstance3D: meshes.append(node)
        for mesh in meshes:
            for i in mesh.mesh.get_surface_count():
                var mat = mesh.get_active_material(i)
                if mat.metallic_specular != 0 or mat.roughness < .95 or mat.texture_filter != 0 or not mat.albedo_texture:
                    print("FAIL ",key,mat.resource_name)
                    quit(1)
                    return
                if "Canopy" in mat.resource_name:
                    print(mat.resource_name," alpha=",mat.transparency)
    for i in 6: await RenderingServer.frame_post_draw
    print("ASSETS PASS")
    quit(root.get_texture().get_image().save_png("res://checks/modules.png"))
