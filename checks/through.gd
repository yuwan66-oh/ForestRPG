extends SceneTree
func _initialize():
    run.call_deferred()

func run():
    change_scene_to_file("res://scenes/forest_trail.tscn")
    await scene_changed
    await physics_frame
    var p=current_scene.get_node("Player")
    var start=p.position
    var found=false
    for tree in current_scene.trees:
        if tree.position.x>5 and abs(tree.position.z)<2:
            p.position = tree.position + Vector3.LEFT*1.55
            p.move_and_collide(Vector3.RIGHT*2.5)
            print("Tree contact ",p.position.distance_to(tree.position))
            if abs(p.position.distance_to(tree.position)-tree.scale.x*.46-.26)>.04:
                quit(2)
                return
            found=true
            break
    if not found:
        quit(3)
        return
    p.position=start
    # The original backstop remains behind the gate in case a scene load fails.
    var probe=KinematicCollision3D.new()
    var origin=Transform3D(Basis.IDENTITY,Vector3(0,0,-15))
    if not p.test_move(origin,Vector3.FORWARD*4,probe) or abs(-15+probe.get_travel().z+17.09)>.04:
        quit(1)
        return
    var travel=root.get_node("Travel")
    Input.action_press("move_up")
    for i in 690:
        await physics_frame
        if travel.busy:break
    Input.action_release("move_up")
    if not travel.busy or p.position.z > -15.9:
        quit(4)
        return
    print("Arch entry ",p.position)
    for i in 100:
        await process_frame
        if not travel.busy:break
    if travel.busy or current_scene.name!="BossArena":
        quit(5)
        return
    print("TRAIL ROUTE PASS")
    quit(0)
