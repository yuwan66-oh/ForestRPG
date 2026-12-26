extends "res://checks/seven_perf.gd"
## Repeat the entire v7 route, including all four rooms, before the new
## landmarks and battles. Quality 2 and 1 run on the wall clock.
const Policy=preload("res://checks/eight_plan.gd")

func extra_sites():
    return [
        ["foundry",travel.TOWN,Vector3(4.46,0,12.17)],
        ["star_dial",travel.TOWN,Vector3(-20.8,0,13.4)],
        ["mantle",travel.HARBOR,Vector3(12.1,0,-17.7)],
        ["crown",travel.RIDGE,Vector3(18.05,0,-5.2)],
        ["sentinel",travel.ARENA,Vector3.ZERO],
        ["meteor",travel.ARENA,Vector3.ZERO],
        ["starburst",travel.ARENA,Vector3.ZERO]]

func direction(site,fallback):
    return "move_right" if site=="foundry" else fallback

func travel_interval(site,fallback):
    if site in ["foundry","star_dial","mantle","crown"]:return .62
    return fallback

func initial_attack(site):
    return {"meteor":KEY_9,"starburst":KEY_0}.get(site,KEY_1)

func prepare_site(site):
    if site=="sentinel":
        game.encounter="fox"
        game.wild_region="Ridge"
        game.sentinel=true
    if site in ["star_dial","mantle","crown","meteor","starburst"]:
        for id in ["cleared","moth","owl"]:game.mark(id)
        var h=game.hero
        h.xp=h.threshold(20)
        h.forge.made=[5,5]
        h.forge.worn=[5,5]
        game.kit.light=4
        for id in Policy.DUET:check(h.study(id),"graduation")
        game.rest()
    if site in ["meteor","starburst"]:
        var z=game.zenith
        check(z.start(game,Vector3.ZERO),"trial")
        z.index=2 if site=="meteor" else 3
        z.prepare(game)

func measure(zone,level,launch):
    if zone[0] in ["foundry","star_dial","mantle","crown"]:
        var p=field().player
        check(p.is_on_floor() and p.ground_ray.is_colliding() and p.ground_ray.get_collider().collision_layer==2,"start on bank")
        check(p.safe_spot.distance_to(zone[2])<.16,"valid origin")
    await super.measure(zone,level,launch)
    if zone[0]=="foundry":check(field().nearby=="forge","walk to smith")
    if zone[0] in ["meteor","starburst"]:
        check(current_scene.rules.vault==(3 if zone[0]=="meteor" else 4),"right floor")
        check(current_scene.rules.mp<game.MP,"special skill performed")
    if zone[0]=="sentinel":check(current_scene.rules.foe_rank==15,"fox")
    if zone[0] in ["mantle","crown"]:check(field().sentinel.visible,"guardian remains")
