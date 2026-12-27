extends "res://checks/ten_driver.gd"
## Check level placement, original terrain and dialogue locks in all six districts.
func run():
    game.fresh()
    await enter()
    if failed:
        done("PEOPLE")
        return
    var n=changes
    var dark=travel.fades
    for id in Roads.CAST+Roads.SIDES:
        await approach(id,Vector3(.75,0,1.08),35)
        await shot(id)
        if field().nearby!=id:continue
        var pos=actor.position
        await key(KEY_E)
        await finish_pages(id+"_talk")
        if field().mode=="talk":await key(KEY_ESCAPE)
        check(field().mode=="free" and actor.is_physics_processing() and actor.position.distance_to(pos)<.02,"released "+id)
        check(game.letters.marks.is_empty(),"no implicit acceptance")
        check(is_equal_approx(cam.rotation_degrees.x,-29.),"fixed pitch")
    check(changes==n and travel.fades==dark,"unchanged overworld")
    materials(world)
    done("PEOPLE")
