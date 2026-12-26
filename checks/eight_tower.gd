extends "res://checks/eight_route.gd"

func ruleset():
    check(not Spire.eligible(game),"locked at level 1")
    for data in [[1,2,3],[4,4,-1,4],["a",5,6,7],{},null,[1.,1,2,3]]:
        check(Spire.valid(data)==[],"record shape")
    var trial=Spire.new()
    check(not trial.start(game,Vector3.ZERO),"no back door")
    await key(KEY_Y)
    if not check(field().mode=="tower","global shortcut"):return
    await shot("sealed")
    await key(KEY_E)
    check(game.pin_id=="zenith" and field().mode=="free","pin")
    await reset_to(Spire.GATE.x,Spire.GATE.z+2.36)
    await frames(39)
    check(field().nearby=="zenith","on site")
    await shot("closed_dial")
    await key(KEY_E)
    await key(KEY_E)
    check(field().tower.timer>0. and not travel.busy,"gate locked")
    await key(KEY_ESCAPE)
    Input.action_press("move_up")
    await frames(48)
    release()
    check(actor.position.z>Spire.GATE.z+.54,"solid dial")
    await reset_to(Spire.GATE.x+1.88,Spire.GATE.z+1.83)
    for id in ["cleared","owl","moth"]:game.mark(id)
    for id in ["west","east","glen"]:game.opened.append(id)
    for id in ["baked","verse","spirit","wind","orrery"]:game.mark(id)
    for id in book.by_type("shard"):game.mark(id)
    var h=game.hero
    h.xp=h.threshold(15)
    h.forge.made=[4,4]
    check(not Spire.eligible(game),"insufficient rank")
    h.xp=h.threshold(16)
    h.forge.made=[4,3]
    check(not Spire.eligible(game),"both items required")
    h.forge.made=[4,4]
    check(Spire.eligible(game),"unlock at threshold")
    h.xp=h.threshold(20)
    h.forge.made=[5,5]
    for k in 2:h.forge.equip(k,5)
    for id in Strategy.DUET:check(h.study(id),"duet")
    game.kit.light=4
    game.kit.gear=["amber","cinder"]
    game.kit.slots=game.kit.gear.duplicate()
    game.kit.meals=2
    game.bag={"bread":2,"dew":3}
    game.hp=67
    game.mp=22
    game.checkpoint()
    await frames(71)
    check(field().nearby=="zenith","unsealed approach")
    materials(current_scene)
    await shot("astral_gate")
    await key(KEY_E)
    if not check(field().tower.ready_now,"admit"):return
    await shot("tower_open")
    await key(KEY_E)
    check(field().tower.admit,"confirm")
    await key(KEY_ESCAPE)
    check(field().tower.visible and not field().tower.admit,"cancel start")
    await click(913,577)
    await click(913,577)

func loss():
    await enter("BossArena")
    if failed:return
    var a=current_scene
    check(a.rules.hp==game.HP and a.rules.mp==game.MP,"project full HP")
    for i in 16:
        if a.rules.state!="choose" or failed:break
        await command(0,0)
    if not check(a.rules.state=="defeat","neglect marks"):return
    check(game.saved.growth.ascents==0 and game.hero.best_tower==[],"no reward on defeat")
    await shot("tower_lost")
    await key(KEY_ENTER)
    await enter("BossArena")
    if failed:return
    check(current_scene.rules.hp==game.HP and current_scene.rules.vault==1,"retry at first")
    await command(9,0)
    check(current_scene.rules.meals==1 and game.kit.meals==2,"consume only copy")
    for i in 16:
        if current_scene.rules.state!="choose" or failed:break
        await command(0,0)
    await key(KEY_ESCAPE)
    await enter("Main")
    if failed:return
    check(game.hp==67 and game.mp==22 and game.kit.meals==2 and game.hero.ascents==0,"fail and leave")
    await key(KEY_Y)
    await key(KEY_E)
    await key(KEY_E)

func run():
    cutoff=54000
    game.fresh()
    await zone("Main")
    await ruleset()
    if not failed and not rendered:await loss()
    if not failed:await summit()
    if not failed:
        check(game.hp==67 and game.mp==22 and game.saved.hp==67 and game.saved.growth.ascents==1,"preserve camp")
        var file="user://summit8.cfg"
        var stats=game.hero.best_tower.duplicate()
        check(game.write_trip(file) and game.read_trip(file) and game.saved.growth.best_tower==stats,"record saves")
        await key(KEY_Y)
        await shot("tower_rank")
        await key(KEY_Y)
        await key(KEY_TAB)
        await shot("keeper")
        await key(KEY_ESCAPE)
    done("ASCENT")
