extends "res://checks/driver.gd"
## Optional route. Recover the three folios before the first boss and cross
## the forest twice without touching the patrol.
func walk(points):
    for dst in points:
        if failed:return
        await walk_to(dst[0],dst[1])

func zone(name_id,z):
    await walk_to(0,z,true)
    await arrive(name_id)

func run():
    await load_at(travel.TOWN)
    await walk([[2.37,2.18],[3.41,1.07],[7,.88],[9.55,3.46]])
    await chat("east")
    await walk([[7.06,1.02],[3.42,1.04],[2.36,2.37],[-3.26,2.47],[-4.19,2.83],[-4.86,2.35],[-4.55,-.04]])
    await chat("west")
    await walk([[-3.76,-1.54],[-1.05,-3.93]])
    await chat("bard")
    check(game.has("bard") and not game.has("verse") and game.opened.size()==2,"leads")
    if failed:done("ROUNDTRIP");return
    await walk([[0,-5.9]])
    await zone("ForestTrail",-14.4)
    await walk([[0,-6.86],[-3.18,-8.56]])
    check(field().patrol and not game.has("spirit"),"avoid patrol uphill")
    await chat("glen")
    await walk([[0,-7.5],[0,6.18]])
    check(field().patrol and not game.has("spirit"),"avoid patrol downhill")
    await shot("crossing_south")
    await zone("Main",20.1)
    if failed:done("ROUNDTRIP");return
    await walk([[0,-5.94],[-.93,-4.18]])
    await chat("bard","prelude")
    check(game.has("verse") and not game.has("cleared") and not game.has("spirit"),"early blessing")
    await key(KEY_TAB)
    await key(KEY_RIGHT)
    await shot("prelude_map")
    await key(KEY_ESCAPE)
    await walk([[0,-5.9]])
    await zone("ForestTrail",-14.4)
    await walk([[0,-2.68]])
    check(field().patrol and field().objects.glen.node.opened,"persist opened box")
    await zone("BossArena",-18.)
    if failed:done("ROUNDTRIP");return
    var a=current_scene
    await frames(82)
    await shot("verse_bp")
    check(not a.rules.warm and a.rules.bp==2 and a.rules.shield==4,"start BP from song alone")
    check(a.rules.bag.bread==2 and a.rules.bag.dew==2 and a.rules.protected_by_wind,"reentry inventory")
    done("ROUNDTRIP")
