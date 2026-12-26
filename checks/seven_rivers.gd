extends "res://checks/seven_driver.gd"
func run():
    for place in ["Main","ForestTrail","Windward","Tidevault"]:
        game.fresh()
        await zone(place)
        var pts=field().pulse.BRIDGES[place]
        var water=Atlas.WATER[place]
        var dir=signf(pts[1].z-pts[0].z)
        await reset_to(pts[0].x, (water.x if dir>0 else water.y)-dir*.67)
        check(actor.is_on_floor(),"approach "+place)
        await key(KEY_G)
        for p in pts:
            check(await jump_to(p),"pulse stone "+place+str(p))
        var dry=Vector3(pts[0].x,0.,(water.y if dir>0 else water.x)+dir*.66)
        check(await jump_to(dry),"far bank "+place)
        check(actor.rescues==0,"dry traversal")
    done("RIVERS")
