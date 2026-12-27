extends "res://checks/seven_driver.gd"
const Guide=preload("res://scripts/seven/bestiary.gd")
var samples=0

func ground_test(route):
    var space=current_scene.get_world_3d().direct_space_state
    var test=PhysicsShapeQueryParameters3D.new()
    var shape=CylinderShape3D.new()
    shape.height=1.52
    shape.radius=.47
    test.shape=shape
    test.collision_mask=1
    for i in 32:
        var p=point_in_scene(Guide.path_point(route,TAU*i/32.))
        var ray=space.intersect_ray(PhysicsRayQueryParameters3D.create(p+Vector3.UP*5,p-Vector3.UP,6))
        var ok=ray and ray.collider.collision_layer==2 and absf(ray.position.y-district().position.y)<.05
        test.transform=Transform3D(Basis.IDENTITY,p+Vector3.UP*.81)
        if not check(ok and space.intersect_shape(test,1).is_empty(),"patrol terrain "+str(current_scene.name)+" "+str(route)+" "+str(p)):return
        samples+=1

func run():
    game.fresh()
    for key in Atlas.OUTDOORS:
        await zone(key)
        check(field().roamers.size()==2,"two patrols "+key)
        for monster in field().roamers:
            ground_test(monster.route)
            await reset_to(monster.route[1],monster.route[2]+3.32)
            await frames(63)
            check(not travel.busy and monster.distance>1.3,"can pass by "+monster.id)
            await shot("patrol_"+monster.id)
            if field().pulse.cooldown>0.:await frames(160)
            await key(KEY_G)
            check(monster.dazed>3.8,"pulse stun "+monster.id)
            var p=monster.position
            await frames(23)
            check(monster.position==p,"frozen")
            await shot("daze_"+monster.id)
            await key(KEY_TAB)
            var duration=monster.dazed
            await frames(33)
            check(monster.dazed==duration,"menu pauses stun")
            await key(KEY_ESCAPE)
            await frames(237)
            check(monster.dazed==0 and monster.position!=p,"wakes")
    print("Grounded patrol samples ",samples)
    check(samples==384,"patrol probe coverage")
    done("PATROLS")
