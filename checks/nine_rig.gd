extends "res://checks/nine_driver.gd"

func run():
    cutoff=1150
    game.fresh()
    await enter()
    if failed:
        done("RIG")
        return
    check(world.terrain.blocks>=42,"imported earth")
    check(world.find_children("*","Camera3D",true,false).size()==1,"unique camera")
    check(world.find_children("*","CharacterBody3D",true,false).size()==1,"unique traveller")
    for gate in world.find_children("*","Area3D",true,false):
        check(gate.name=="AltarGate","unexpected gate "+str(gate.get_path()))
    var report={"land":world.terrain.blocks,"material_count":materials(world)}
    check(absf(actor.position.y-1.25)<.013,"town altitude")
    print("Land ",world.terrain.blocks," triangles ",world.terrain.relief.get_faces().size()/3.0," trees ",world.trees.size()," nodes ",get_node_count())
    await frames(71)
    var base=changes
    for id in Atlas.OUTDOORS:
        var start=Atlas.STATIONS[id]+Vector3(-1.04,0,1.01)
        await stand(id,start,16)
        check(field().place==id and field().visible and field().is_processing(),"live field")
        check(start.distance_to(here())<.025,"anchor "+id)
        check(is_equal_approx(cam.rotation_degrees.x,-29.),"pitch")
        check(field().extras.near_station(),"station "+id)
        check(world.climate.weights[id]>.95,"core climate")
        await shot(id)
        report[id]=[str(actor.position),str(here()),field().nearby,world.climate.weights]
    await stand("Main",Vector3(0,0,-28))
    var before=actor.launches
    var black=travel.fades
    Input.action_press("move_up")
    Input.action_press("sprint")
    await frames(58)
    await key(KEY_G)
    await key(KEY_SPACE)
    var in_air=false
    var last=actor.position
    for i in 109:
        await physics_frame
        if world.region=="ForestTrail" and not in_air:
            in_air=actor.airborne
            check(field().pulse.cooldown>1.,"pulse retained")
            if in_air:await shot("crossing")
        check(actor.position.distance_to(last)<.265 and actor.velocity.z< -4.7,"smooth motion")
        check(travel.shade.modulate.a==0 and not travel.busy,"no fade")
        last=actor.position
    release()
    Input.action_release("sprint")
    await frames(6)
    check(in_air and world.region=="ForestTrail" and actor.is_on_floor() and before+1==actor.launches,"unbroken jump")
    check(actor.rescues==0 and changes==base and travel.fades==black,"no reload")
    report["crossing"]=[changes-base,actor.rescues,travel.fades-black,in_air,actor.position]
    save_report("rig",report)
    done("RIG")
