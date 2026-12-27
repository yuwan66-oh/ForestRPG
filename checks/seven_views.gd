extends "res://checks/seven_driver.gd"
## Inspect each corner at maximum field of view. The ground mesh is deliberately
## larger than the collision extent. Trees and nearby roofs must fade at -29°.
func run():
    game.fresh()
    for area in Atlas.SEASONS:
        await zone(area)
        var land=district().frontier
        var extent=Atlas.EXTENT[area]
        var home=district().houses[0]
        await reset_to(home.position.x,home.position.z-3.19)
        await frames(32)
        var mesh=home.find_children("*","MeshInstance3D",true,false)[0]
        check(mesh.transparency>.85 and is_equal_approx(cam.rotation_degrees.x,-29.),"house fades")
        await shot("occlusion_"+area)
        await reset_to(0,0)
        await frames(26)
        check(mesh.transparency<.012,"house recovers")
        var tree=district().trees.filter(func(t):return absf(t.position.x)<17 and absf(t.position.z)<25 and t.position.z>0)[0]
        await reset_to(tree.position.x,tree.position.z-1.02)
        await frames(29)
        var leaves=tree.find_children("*","MeshInstance3D",true,false)[0]
        check(leaves.transparency>.88 and cam.outline.visible,"tree outline")
        await shot("canopy_"+area)
        await key(KEY_V)
        await frames(66)
        for k in 4:
            var x=extent.x-.79
            var z=extent.y-.82
            await reset_to(x if k%2 else -x,z if k>=2 else -z)
            await frames(27)
            check(cam.vista>10.8 and is_equal_approx(cam.rotation_degrees.x,-29.),"scenic pitch")
            check(actor.is_on_floor() and actor.rescues==0 and absf(field().here().y)<.06,"corners")
            for u in [0.,1280.]:
                for v in [0.,720.]:
                    var dir=cam.project_ray_normal(Vector2(u,v))
                    var pt=Plane(Vector3.UP,district().position.y).intersects_ray(cam.position,dir)
                    check(pt!=null and absf(pt.x-district().position.x)<165. and absf(pt.z-district().position.z)<162. and pt.distance_to(cam.position)<cam.far,"terrain covers viewport")
            await shot("corner_"+area+str(k))
        print(area," tested: corners 4, trunks ",district().trees.size()," platforms ",land.plates.size())
    done("SEVEN VIEWS")
