extends "res://checks/driver.gd"
## Self-contained test for a source checkout without the recorded journey.
const Atlas = preload("res://scripts/overland/atlas.gd")


func run():
    game.fresh()
    for zone in Atlas.OUTDOORS:
        await load_outdoor(zone)
        if not check(district().name == zone and current_scene.name=="Overworld", "load " + zone):
            done("FRONTIER")
            return
        var hero = current_scene.get_node("Player")
        var camera = current_scene.get_node("Camera3D")
        await frames(12)
        check(hero.is_on_floor(), zone + " spawn")
        var start_y = hero.position.y
        var jumps = hero.launches
        var landings = hero.landings
        var rescues = hero.rescues
        var apex = 0.0
        var projected = false
        await key(KEY_SPACE)
        check(hero.launches == jumps + 1 and hero.airborne, zone + " jump")
        for step in 80:
            await physics_frame
            apex = maxf(apex, hero.position.y - start_y)
            check(is_equal_approx(camera.rotation_degrees.x, -29.0), zone + " camera")
            if hero.pointer.visible and hero.ground_ray.is_colliding():
                var contact = hero.ground_ray.get_collision_point()
                projected = projected or (hero.pool.global_position.distance_to(contact + Vector3.UP * 0.027) < 0.002 and hero.pool.scale.x < 0.8)
            if hero.landings > landings:
                break
        check(apex > 1.35 and apex < 1.57 and projected, zone + " arc and shadow")
        check(hero.landings == landings + 1 and hero.is_on_floor(), zone + " touchdown")
        check(hero.rescues == rescues and absf(hero.position.y - start_y) < 0.05, zone + " safe return")
        print(zone, " jump apex ", snappedf(apex, 0.01), " m")
    done("FRONTIER")
