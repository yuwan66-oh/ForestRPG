extends "res://checks/seven_driver.gd"
## Preserve the original 98 jumps and the final shore landing.
static func approaches():
    return {
        "Main":[[0,4,25,-.78,"windmill"],[4,4,-28,-6.84],[8,3,-15.8,2],[11,3,11.74,3.43],[14,1,19.9,10],[15,3,23.3,25],[18,2,20,13.44,"townwater"],[20,3,-8.93,25]],
        "ForestTrail":[[0,2,20,9.62,"skip"],[2,3,23.78,19],[5,4,-22,-6.83,"bluff"],[9,4,25,-8.83],[13,3,-23.83,11],[16,3,-21.2,-2]],
        "Windward":[[0,2,10,-3.42],[2,1,31,-4.96],[3,4,-24,-10.79],[7,4,26,6.82],[11,4,-9,12.8],[15,6,9,-10.31,"spire"],[21,3,-28.87,13],[24,3,35,-15.8],[27,3,6,20.8]],
        "Tidevault":[[0,3,-24,4.4,"crossing"],[3,2,24,3.81],[5,3,-26,15.82],[8,3,18,14.82],[11,4,-27,-10.82],[15,4,27,-10.82],[19,4,0,-11.82,"vault"],[23,3,-5.78,15]]
    }

func run():
    cutoff=26000
    var sets=approaches()
    for place in sets:
        await load_at(Atlas.PATH[place])
        actor=field().player
        cam=field().cam
        var results=checked
        for s in sets[place]:
            await chain(s[0],s[1],Vector2(s[2],s[3]),s[4] if s.size()>4 else "")
            if s.size()>4 and s[4]=="skip":
                await jump_to(Vector3(20,0,2.2),"drybank")
        print(place," successful ",checked-results)
        var w=Atlas.WATER[place]
        var x={"Main":12.,"ForestTrail":20.,"Windward":5.,"Tidevault":11.}[place]
        await reset_to(x,w.y+1.04)
        var count=actor.rescues
        Input.action_press("move_up")
        check(await wait_for(func():return actor.rescues>count,95),"failed crossing without jump "+place)
        check(await wait_for(func():return not actor.recovering,60),"recovered "+place)
        await frames(12)
        release()
        check(actor.position.z>w.y+.17 and actor.rescues==count+1 and actor.is_on_floor(),"safe margin "+str(actor.position))
        if place=="ForestTrail":await shot("retreat")
    print("Successful landings ",checked," failures ",near_misses)
    var log=FileAccess.open("res://checks/seven/landings.json",FileAccess.WRITE)
    log.store_string(JSON.stringify(trace,"  "))
    log.close()
    check(checked==99 and not near_misses,"all 98 + shore")
    done("LEAPS")
