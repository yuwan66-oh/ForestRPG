extends "res://checks/nine_driver.gd"
func run():
    game.fresh()
    game.hero.xp=game.hero.threshold(5)
    for i in [12,13,15]:check(game.hero.study(i),"speed")
    await enter("Tidevault",Vector3(-21.22,.02,-29.25))
    await frames(48)
    Input.action_press("sprint")
    aim(Vector2(-1,-.026))
    var brightest=0.
    for j in 96:
        await physics_frame
        brightest=maxf(cam.cover,brightest)
        if j in [0,7,14,21,32,46,64,89]:
            print(j," at ",actor.position," cover ",cam.cover," actor ",cam.unproject_position(actor.global_position+Vector3.UP))
            shot("veil_%02d"%j)
    release()
    Input.action_release("sprint")
    check(brightest>.28 and actor.position.x<149. and actor.is_on_floor(),"stepped clear of shelf")
    await frames(12)
    done("VEIL")
