extends "res://checks/ten_driver.gd"
func run():
    await load_at(ProjectSettings.get_setting("application/run/main_scene"))
    var front=current_scene.get_node("Overlay/Front")
    var street=front.town
    var eye=front.cam
    var post=Vector3(-4.26,1.1,4.09)
    var girl=Vector3(-3.24,1.,4.92)
    var elapsed=0
    var occluders=0
    for moment in [1.,12.,26.,42.,60.]:
        front.phase=moment
        await frames(7)
        print("phase ",moment," projector ",eye.unproject_position(post)," ",eye.unproject_position(girl))
        for tree in street.trees:
            if tree.position.z<6.:continue
            var a=tree.to_local(eye.global_position)
            var vol=AABB(Vector3(-2.55,2.39,-2.55),Vector3(5.1,4.19,5.1))
            if vol.intersects_segment(a,tree.to_local(post))!=null or vol.intersects_segment(a,tree.to_local(girl))!=null:
                occluders+=1
                print("overlay ",tree.position," ",tree.scale," projection ",eye.unproject_position(tree.to_global(Vector3.UP*4.75)))
        await shot("cover"+str(elapsed))
        elapsed+=1
    check(occluders==0,"clear sight lines across five camera poses")
    done("COVER")
