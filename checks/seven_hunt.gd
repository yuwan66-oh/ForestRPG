extends "res://checks/seven_driver.gd"
const Guide=preload("res://scripts/seven/bestiary.gd")
var wins=0

func duel(i,ambush):
    var place=field().place
    var surface=current_scene
    var fades=travel.fades
    var mob=field().roamers[i]
    var foe=mob.kind
    var original=game.kit.coins
    var count=game.kit.defeated.get(foe,0)
    var stars=game.kit.stars
    var copies=game.kit.drops
    var stats=Guide.SPECIES[foe]
    await reset_to(mob.route[1],mob.route[2]+3.28)
    await frames(57)
    if ambush:
        await key(KEY_G)
        check(mob.dazed>3.8,"dazed")
        await frames(20)
        await shot("dazed_"+place)
    Input.action_press("sprint")
    for j in 140:
        if travel.busy:break
        var p=mob.position
        var v=Vector2(p.x-field().here().x,p.z-field().here().z).normalized()
        for pair in [["move_right",v.x],["move_left",-v.x],["move_down",v.y],["move_up",-v.y]]:
            if pair[1]>.01:Input.action_press(pair[0],pair[1])
            else:Input.action_release(pair[0])
        await physics_frame
    release()
    Input.action_release("sprint")
    if not check(travel.busy,"touch "+place):return
    await arrive("BossArena")
    await frames(9)
    check(game.MAPS[place] in travel.title.text,"battle region name")
    var a=battle()
    check(a==travel.skirmish and current_scene==surface and travel.fades==fades,"embedded field fight")
    if not check(a.rules.species==foe and a.rules.weaknesses==stats.weak and game.wild_region==place,"habitat "+place):return
    check(a.rules.known.size()==stats.weak.size() and a.rules.bp==1+int(ambush),"opening advantage "+place)
    materials(a)
    await shot("battle_"+place)
    await key(KEY_F)
    var r=a.rules
    var command=stats.weak.back()
    if not ambush:
        var wrong=1 if command!=1 and 1 not in stats.weak else 2
        if wrong not in stats.weak:
            await key(KEY_1+wrong)
            await wait_turn()
            check(r.shield==stats.guard and r.known.count(true)==0,"no shield damage on wrong type")
    for n in 12:
        if r.state!="choose":break
        if r.hp<46:
            await key(KEY_4 if r.mp>=10 else KEY_X)
        else:
            if r.shield>0:
                for j in mini(3,r.bp):await key(KEY_E)
            await key(KEY_7 if command==7 and r.mp>=11 else KEY_1+stats.weak[0])
        await wait_turn()
        if failed:return
        if n==0 and r.state!="victory":await shot("weak_"+place)
    if not check(r.state=="victory" and r.breaks>=1 and r.known.count(true)>=1,"win "+place):return
    check(game.kit.coins==original+stats.gold and game.kit.stars==stars+(3 if not count else 1),"prize")
    check(game.kit.defeated[foe]==count+1 and game.kit.drops==copies+1,"stamp")
    game.victory(r)
    check(game.kit.coins==original+stats.gold and game.kit.drops==copies+1,"no double prizes")
    await frames(14)
    await shot("prize_"+place)
    await key(KEY_ENTER)
    await arrive(place)
    bind_field()
    await frames(30)
    check(current_scene==surface and not travel.skirmish and travel.fades==fades,"world never changed")
    check(field().here().distance_to(game.respawn)<.24 and actor.is_on_floor(),"return "+place)
    check(not field().roamers[i].visible and not travel.busy,"cooldown")
    check(not game.has("spirit") and not game.has("cleared") and not game.celebration,"separate flags")
    wins+=1

func run():
    cutoff=27000
    game.fresh()
    game.kit.light=3
    game.kit.meals=9
    for place in ["Main","ForestTrail","Windward","Tidevault","Harbor","Ridge"]:
        game.rest()
        await zone(place)
        await duel(0,place!="ForestTrail")
        if failed:
            done("WILDLIFE")
            return
    await zone("Main")
    await reset_to(4.6,3.68)
    var earned=game.kit.coins
    await chat("notice","bounty")
    check(game.has("warden") and game.kit.drops==0 and game.kit.coins==earned+216,"bounty & all four families")
    await chat("notice")
    check(game.kit.coins==earned+216 and wins==6,"turn in once")
    if not rendered:
        game.rest()
        # Remain near a defeated scout for longer than its timer.
        var scout=field().roamers[0]
        await reset_to(scout.route[1],scout.route[2]+3.2)
        await frames(2020)
        check(scout.visible and scout.armed,"patrol returns")
        await duel(0,true)
        var replacement=field().roamers[0]
        await frames(2130)
        check(district().name=="Main" and not replacement.visible,"no spawn on player")
        await reset_to(2.51,3.4)
        check(replacement.visible,"respawn when clear")
    print("Wild victories ",wins," ledger ",game.kit.defeated)
    done("WILDLIFE")
