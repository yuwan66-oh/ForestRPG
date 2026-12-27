extends "res://checks/nine_driver.gd"
## Independent collision survey in absolute metres, including non-blocking ledges.
func run():
    game.fresh()
    await enter()
    var floors=[]
    for n in world.find_children("*","CollisionShape3D",true,false):
        var body=n.get_parent()
        if not body is StaticBody3D or not body.collision_layer or n.disabled:continue
        var shape=n.shape
        var size=Vector3.ZERO
        if shape is BoxShape3D:size=shape.size
        elif shape is CylinderShape3D or shape is CapsuleShape3D:
            size=Vector3(shape.radius*2.,shape.height,shape.radius*2.)
        else:continue
        var box=n.global_transform*AABB(-size*.5,size)
        var p=box.get_center()
        floors.append([p.x,p.z,box.size.x,box.size.z,box.end.y,body.collision_layer,str(n.get_path())])
    check(floors.size()>750,"collision hull coverage")
    save_report("solids",floors)
    print("Solids ",floors.size())
    done("SURVEY")
