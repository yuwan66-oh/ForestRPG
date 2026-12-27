extends "res://checks/nine_driver.gd"
func run():
    game.fresh()
    await enter("ForestTrail",Vector3(0,0,15.41))
    var glen=district()
    var p=actor
    var start=p.position
    var black=travel.fades
    var found=false
    for tree in glen.trees:
        if tree.position.x>5 and abs(tree.position.z)<2:
            p.position = tree.global_position + Vector3.LEFT*1.55
            p.move_and_collide(Vector3.RIGHT*2.5)
            print("Tree contact ",p.position.distance_to(tree.global_position))
            if abs(p.position.distance_to(tree.global_position)-tree.scale.x*.46-.26)>.04:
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
    var origin=Transform3D(Basis.IDENTITY,point_in_scene(Vector3(0,0,-15)))
    if not p.test_move(origin,Vector3.FORWARD*4,probe) or abs(-15+probe.get_travel().z+17.09)>.04:
        quit(1)
        return
    Input.action_press("move_up")
    for i in 690:
        await physics_frame
        if travel.busy:break
    Input.action_release("move_up")
    if not travel.busy or field().here().z > -15.9:
        quit(4)
        return
    print("Arch entry ",p.position)
    for i in 100:
        await process_frame
        if not travel.busy:break
    if travel.busy or current_scene.name!="BossArena":
        quit(5)
        return
    check(travel.fades==black+1 and current_scene.rules.enemy=="苍林鹿神","only boss entrance fades")
    done("TRAIL ROUTE")
