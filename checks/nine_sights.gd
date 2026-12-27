extends "res://checks/nine_driver.gd"

func run():
    game.fresh()
    await enter()
    await frames(44)
    materials(world)
    var views=[]
    for row in [["Harbor","lighthouse",Vector3(18.49,5.77,25.65)],["Windward","orrery",Vector3(9.,5.76,-30.61)],["Ridge","carillon",Vector3(0,5.76,-22.94)]]:
        await stand(row[0],row[2])
        await key(KEY_V)
        await frames(122)
        check(cam.panorama>.98 and is_equal_approx(cam.rotation_degrees.x,-29.),"panorama "+row[1])
        var obj=world.zones.Ridge.frontier.clock_face if row[0]!="Ridge" else world.zones.Windward.frontier.wheels[0]
        if row[0]=="Harbor":obj=world.zones.Main.frontier.wheels[0]
        check(cam.is_position_in_frustum(obj.global_position) and obj.is_visible_in_tree(),"neighbor landmark "+row[1])
        print(row[1]," projection ",cam.unproject_position(obj.global_position+Vector3.UP*2.)," frame ",cam.is_position_in_frustum(obj.global_position)," tris ",Performance.get_monitor(Performance.RENDER_TOTAL_PRIMITIVES_IN_FRAME))
        views.append([row[1],str(cam.global_position),str(obj.global_position),cam.is_position_in_frustum(obj.global_position)])
        await shot(row[1])
    for row in [["amber",0,35.86],["green",0,-33.71],["gold",43.,3.49],["purple",137.,4.04],["cold",82.,-38.51],["brook",34.,-59.],["saddle",142.,-44.5],["east",44.,-43.]]:
        var p=Vector3(row[1],0.,row[2])
        p.y=world.terrain.altitude(p) if row[0]!="brook" else 2.5
        var id=Geo.region(p)
        await stand(id,p-Geo.HOME[id],32)
        check(is_equal_approx(cam.rotation_degrees.x,-29.),"field pitch")
        await shot(row[0])
    await stand("Ridge",Vector3(0,0,-3.38))
    await key(KEY_V)
    await frames(122)
    var crown=world.zones.Ridge.frontier.clock_face.global_position+Vector3.UP*7.25
    var y=cam.unproject_position(crown).y
    check(is_equal_approx(cam.rotation_degrees.x,-29.) and y>54 and y<260 and cam.is_position_in_frustum(crown),"whole clock in frame "+str(y))
    check(cam.unproject_position(actor.global_position).y<652.,"hero also fits")
    await shot("ice_panorama")
    save_report("lookouts",views)
    done("SIGHTS")
