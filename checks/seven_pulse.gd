extends "res://checks/seven_driver.gd"

func ring():
    var node=field().pulse
    if node.cooldown>0.:
        check(await wait_for(func():return node.cooldown<=0.,212),"wave ready")
    var prior=node.activations
    await key(KEY_G)
    check(node.activations==prior+1 and node.cooldown>1.,"pulse")
    await key(KEY_G)
    check(node.activations==prior+1,"debounce")

func ring_side(side):
    var pulse=field().pulse
    var x=side*22.
    var first=6 if side<0 else 9
    await reset_to(x,-6.38)
    if side<0 and not game.has("melt"):
        check(pulse.frozen_gate.visible,"original barrier")
        await shot("seal")
        await ring()
        await frames(48)
        check(game.has("melt") and not pulse.frozen_gate.visible,"melt ice")
        check(not game.has("toll_w"),"no ground level shortcut")
    for i in 3:
        var p=Atlas.LEDGES.Ridge[first+i]
        check(await jump_to(Vector3(x,p[2],p[1]+(.79 if i==2 else 0.))),"side steps "+str(p))
    await ring()
    await frames(14)
    check(game.has("toll_w" if side<0 else "toll_e"),"touch bell")
    await shot("west_bell" if side<0 else "east_bell")

func cross_bridge(place):
    var pulse=field().pulse
    var steps=pulse.BRIDGES[place]
    var from=Vector3(26,0,8.32) if place=="Harbor" else Vector3(34.,0,-13.39)
    var to=Vector3(26.,0,20.49) if place=="Harbor" else Vector3(34.,3.31,-24.33)
    await reset_to(from.x,from.z)
    await ring()
    check(pulse.remaining>8.89,"nine second timer")
    for node in pulse.slabs:check(node[1].collision_layer==2 and node[0].visible,"collision follows visibility")
    check(await jump_to(steps[0],place+"_pulse"),"first temporary stair")
    var secs=pulse.remaining
    await key(KEY_M)
    await frames(43)
    check(absf(pulse.remaining-secs)<.068,"menu shields countdown")
    await key(KEY_ESCAPE)
    game.checkpoint()
    check(absf(game.saved.z-from.z)<.1 and absf(game.saved.y)<.1,"safe snapshot")
    for i in range(1,steps.size()):
        check(await jump_to(steps[i],place+"_bridge"+str(i)),"step "+str(i))
    check(await jump_to(to),"completed crossing")
    check(actor.rescues==0,"no water or edge glitch")
    print(place," crossing ",pulse.remaining," s left")

func run():
    cutoff=21000
    game.fresh()
    await zone("Harbor")
    var pulse=field().pulse
    await reset_to(26,8.33)
    check(not pulse.slabs[0][0].visible and pulse.slabs[0][1].collision_layer==0,"no invisible floors")
    await click(317,680)
    await frames(13)
    await shot("cast_light")
    check(await jump_to(pulse.BRIDGES.Harbor[0]),"wait on bridge")
    if not rendered:
        await frames(502)
        check(pulse.remaining<=0 and pulse.slabs[0][1].collision_layer==0,"expired")
        await frames(65)
        check(actor.rescues==1 and actor.is_on_floor() and actor.position.z<9.,"recover to dry land")
    await zone("Harbor")
    await cross_bridge("Harbor")
    if failed:return done("PULSE")
    await reset_to(32.91,22.51)
    check(not field().objects.has("drowned"),"veiled")
    await ring()
    await frames(26)
    await shot("chest_revealed")
    await chat("drowned")
    check(game.has("drowned"),"open once")
    await reset_to(-4.1,24.82)
    await ring()
    await frames(36)
    await shot("ship_mural")
    await chat("sun_wall")
    await zone("Harbor")
    check(field().pulse.chest.opened and field().objects.has("sun_wall"),"permanent secrets")
    await zone("Windward")
    await reset_to(-19.78,-25.71)
    await ring()
    check(game.has("light_nw") and field().extras.lamps.has("light_nw"),"remote torch")
    await zone("Ridge")
    await reset_to(0,-22.99,5.76)
    await ring()
    check(not game.has("toll_n"),"summit locked")
    await ring_side(-1)
    await ring_side(1)
    if failed:return done("PULSE")
    await course("Ridge")
    await ring()
    await frames(14)
    check(game.has("toll_n"),"activated clock")
    await shot("midnight")
    await frames(82)
    check(absf(current_scene.frontier.hands[0].rotation.z)<.021,"clock moved")
    await zone("Ridge")
    check(not field().pulse.frozen_gate and game.has("toll_n"),"gate persisted")
    await cross_bridge("Ridge")
    await chat("box_peak")
    await reset_to(10.,-23.18)
    await ring()
    await frames(33)
    await shot("owl_mural")
    await chat("winter_wall")
    await zone("ForestTrail")
    await reset_to(-.81,-1.29)
    var spirit=field().patrol
    await ring()
    var stunned=spirit.position
    await frames(54)
    check(spirit.dazed>2. and stunned==spirit.position,"stun")
    await reset_to(stunned.x,stunned.z)
    await arrive("BossArena")
    check(current_scene.rules.warm and current_scene.rules.bp==2 and game.ambush,"first strike")
    await shot("ambush_spirit")
    done("PULSE")
