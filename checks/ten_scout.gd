extends "res://checks/ten_driver.gd"
## Physical survey, one sample per metre. Use against the original and new world.
func run():
    game.fresh()
    await enter()
    var out={}
    var space=actor.get_world_3d().direct_space_state
    for place in Atlas.OUTDOORS:
        var result={"points":{},"ground":[]}
        var f=world.fields[place]
        for id in f.objects:
            var pos=f.objects[id].pos
            result.points[id]=[pos.x,pos.z,pos.y]
        var size=Vector2i(Atlas.EXTENT[place])
        for z in range(-size.y,size.y+1):
            var cells=[]
            for x in range(-size.x,size.x+1):
                var origin=Geo.location(place,Vector3(x,0,z))
                var ray=PhysicsRayQueryParameters3D.create(origin+Vector3.UP*14,origin-Vector3.UP*3,actor.collision_mask,[actor.get_rid()])
                var hit=space.intersect_ray(ray)
                cells.append(roundi((hit.position.y-origin.y)*100) if not hit.is_empty() else -999)
            result.ground.append(cells)
        out[place]=result
    save_report("scout",out)
    done("SCOUT")
