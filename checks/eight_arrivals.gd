extends "res://checks/seven_driver.gd"
## Reproduce pre-expansion camps on land now occupied by the smith, the
## astrolabe or a mine. Resolve against the real world during the black fade.
const FILE="user://camp_overlap_v8.cfg"
const PLACES=["Main","ForestTrail","Windward","Tidevault","Harbor","Ridge"]
var results=[]

func old_camp(version:int,place:String,p:Vector3):
    var d={"place":place,"x":p.x,"z":p.z,"hp":121,"mp":35,"bag":{"bread":2,"dew":1},
        "flags":{"cleared":true,"guardian":true},"opened":["east"],"clock":418.125}
    if version==2:
        d.y=p.y
        var kit=game.Ledger.new()
        kit.coins=316
        kit.light=3
        kit.gear=["moon","watch"]
        kit.slots=kit.gear.duplicate()
        kit.defeated={"acorn":2}
        d.kit=kit.snapshot()
    var profile=ConfigFile.new()
    profile.set_value("adventure","version",version)
    profile.set_value("adventure","camp",d)
    profile.set_value("adventure","dawn",true)
    check(profile.save(FILE)==OK and game.read_trip(FILE),"pre-expansion profile")
    var baseline=game.saved.growth.duplicate(true)
    var expected=350+90+24+(168 if version==2 else 0)
    check(baseline.xp==expected and baseline.stock.jade==2,"legacy credit")
    game.resume_trip()
    await arrive(place)
    if failed:return
    bind_field()
    await frames(14)
    var spot=field().here()
    var moved=spot.distance_to(p)
    print("CAMP ",version," ",place," from ",p," to ",spot," moved ",moved)
    check(moved>.5 and moved<2.5,place+" nearest clear patch")
    check(actor.safe_spot.distance_to(point_in_scene(spot))<.025 and actor.is_on_floor(),"safe landing")
    check(actor.ground_ray.is_colliding() and actor.ground_ray.get_collider().collision_layer==2,"walkable ground")
    check(is_equal_approx(cam.rotation_degrees.x,-29.) and actor.can_act(),"camera and control")
    check(game.hero.snapshot()==baseline and game.hp==121 and game.mp==35 and game.bag.bread==2,"preserve resources")
    if version==2:
        check(game.kit.coins==316 and game.kit.slots==["moon","watch"] and game.kit.light==3,"loadout")
    if failed:return
    var before=actor.launches
    await key(KEY_SPACE)
    await frames(15)
    check(actor.airborne and field().here().y>1. and actor.launches==before+1,"free to jump")
    await frames(49)
    check(actor.is_on_floor() and not actor.rescues and field().here().distance_to(spot)<.05,"same landing")
    var away=Vector2(spot.x-p.x,spot.z-p.z)
    var axis="move_down" if away.y>0 else "move_up"
    if absf(away.x)>absf(away.y):axis="move_right" if away.x>0 else "move_left"
    Input.action_press(axis)
    await frames(7)
    release()
    await frames(9)
    check(actor.is_on_floor() and not actor.rescues and field().here().distance_to(spot)>.28,"able to depart")
    game.checkpoint()
    var after=field().here()
    check(game.write_trip(FILE) and game.read_trip(FILE),"write and reopen current format")
    check(not game.saved.has("inherited") and game.saved.growth==baseline,"no double payment")
    check(after.distance_to(Vector3(game.saved.x,game.saved.y,game.saved.z))<.03,"new checkpoint")
    results.append([version,place,str(p),str(spot),str(after)])
    if version==2:await shot("arrival_"+str(results.size())+"_"+place)

func run():
    for version in [1,2]:
        for place in PLACES.slice(0,4 if version==1 else 6):
            var spots=[]
            if place=="Main":
                spots.append(Atlas.SMITH+Vector3(-.53,0,-.18))
                spots.append(game.Growth.Zenith.GATE)
            for xz in Atlas.VEINS[place]:spots.append(Vector3(xz.x,0,xz.y))
            for p in spots:
                await old_camp(version,place,p)
                if failed:
                    done("ARRIVALS")
                    return
    check(results.size()==24,"10 version-one and 14 version-two profiles")
    print("Relocated ",results.size()," obstructed camps")
    done("ARRIVALS")
