extends SceneTree

func _initialize():
    run.call_deferred()

func run():
    var scene = load("res://main.tscn").instantiate()
    root.add_child(scene)
    var player = scene.get_node("Player")
    var cam = scene.get_node("Camera3D")
    await physics_frame
    for tree in scene.trees:
        if tree.find_children("*","CollisionShape3D",true,false).size()!=1:
            quit(1)
            return
    for h in scene.houses:
        player.position = h.to_global(Vector3(0,0,-4))
        var hit = player.move_and_collide(h.basis.z*5.0)
        if not hit or abs(h.to_local(player.position).z+2.46)>.02:
            quit(2)
            return
        # A glancing approach must slide along the wall and clear the corner.
        player.position = h.to_global(Vector3(1,0,-2.55))
        player.set_physics_process(false)
        for i in 75:
            player.velocity = h.basis*Vector3(3,0,.6)
            player.move_and_slide()
        if h.to_local(player.position).x<4.5:
            print("Failed slide ",h.name,h.to_local(player.position))
            quit(3)
            return
        player.set_physics_process(true)
    player.position = Vector3(0,0,3.6)
    player.move_and_collide(Vector3.FORWARD*4)
    print("Fountain stop ",player.position)
    if abs(player.position.z-1.76)>.02:
        quit(4)
        return
    var tree = scene.trees[0]
    player.position = tree.position+Vector3.RIGHT*2
    player.move_and_collide(Vector3.LEFT*3)
    print("Trunk stop ",player.position)
    if abs(player.position.distance_to(tree.position)-tree.scale.x*.46-.26)>.03:
        quit(5)
        return
    player.position = Vector3(0,0,-2)
    cam.snap()
    Input.action_press("move_up")
    for i in 245: await physics_frame
    Input.action_release("move_up")
    print("North exit ",player.position," focus ",cam.focus," trees ",scene.trees.size())
    if abs(player.position.z+13.7)>.01 or abs(cam.focus.z+10)>.1:
        quit(6)
        return
    print("ROUTES PASS")
    quit(0)
