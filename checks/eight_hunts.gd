extends "res://checks/seven_duel.gd"
const Watch=preload("res://scripts/seven/bestiary.gd")
const ORDER=["Main","ForestTrail","Windward","Harbor","Tidevault","Ridge"]
var claimed=0

func marker():
    await key(KEY_TAB)
    await key(KEY_K)
    if not check(field().mode=="hunts","pack to hunting log"):return
    var panel=field().hunts
    for i in 6:
        await key(KEY_1+i)
        check(panel.region==ORDER[i] and panel.skins[2].get_width()==768,"six frames")
        for j in 6:
            var id=panel.KEYS[j]
            var place="Main" if j==5 else panel.region
            var row=field().Survey.location(place,id)
            check(row and row[2] is Vector3,"track "+id)
        await shot("log_"+panel.region)
    await click(1000,350)
    check(game.pin_place=="Ridge" and game.pin_id=="watch" and field().mode=="free","remote tracking")
    await frames(8)
    await shot("pinned")
    await key(KEY_M)
    await shot("rank_map")
    await key(KEY_H)
    await shot("rank_world")
    await key(KEY_K)
    check(panel.visible,"chart opens log")
    await key(KEY_6)
    await key(KEY_ENTER)
    check(game.pin_id=="","cancel")
    await key(KEY_F)
    await key(KEY_Z)
    await key(KEY_K)
    await key(KEY_DOWN)
    await key(KEY_LEFT)
    await key(KEY_E)
    check(game.pin_place=="Main" and game.pin_id=="ore_1","pin from forge")
    game.pin_place=""
    game.pin_id=""

func fallback_watch(place):
    var target=Watch.WATCH[place].at
    var p=Vector3(target.x+1.99,0,target.z+1.13)
    await reset_to(p.x,p.z)
    await frames(36)
    check(field().here().distance_to(p)<.09 and actor.is_on_floor() and field().nearby=="watch","approach "+place+" "+str(actor.position))
    check(field().sentinel.visible and not travel.busy and field().sentinel.rank==Watch.RANKS[place][2],"guardian")
    var space=current_scene.get_world_3d().direct_space_state
    for j in 18:
        var q=target+Vector3(cos(j*TAU/18.),0,sin(j*TAU/18.))*1.62
        var ray=space.intersect_ray(PhysicsRayQueryParameters3D.create(point_in_scene(q)+Vector3.UP*4,point_in_scene(q)-Vector3.UP,6))
        check(ray and ray.collider.collision_layer==2 and absf(ray.position.y-district().position.y)<.05,place+" stable halo "+str(q))
    await shot("near_"+place)

func challenge(place,repeated=false):
    var enemy=Watch.WATCH[place]
    var g=game.hero
    var original=g.xp
    var before=game.kit.coins
    var prism=g.stock.get("prism",0)
    var stairs=Watch.GRADE[place]
    var rank=Watch.RANKS[place][2]
    var count=g.sentinels.get(place,0)
    var ambush=not repeated and place!="ForestTrail"
    if ambush:
        await key(KEY_G)
        await frames(27)
        check(field().sentinel.dazed>3.25,"pulse")
        await shot("stun_"+place)
    await key(KEY_E)
    await arrive("BossArena")
    if failed:return
    var r=battle().rules
    check(travel.skirmish and current_scene.name=="Overworld","in-place elite")
    check(game.sentinel and r.sentinel and r.bp==1+int(ambush) and r.foe_rank==rank,"elite ambush")
    check(r.enemy==enemy.name and r.max_stag==enemy.hp and r.shield==enemy.ward,"elite scaling")
    check(r.hp==g.sheet().hp and r.mp==g.sheet().mp,"full start")
    materials(battle())
    await frames(68)
    if not repeated:await shot("elite_"+place)
    for i in 19:
        if r.state!="choose" or failed:break
        if r.turn%3==0 and not r.stunned:
            check(r.intent().kind=="burst" and r.intent().name==enemy.art,"third turn special")
            if i==2:await shot("forecast_"+place)
        var k=7 if 7 in r.weaknesses else 1
        if r.shield==0:k=2
        if r.bp==5:k=6
        if r.hp<=r.intent().damage and r.meals:k=9
        if r.reason(k):k=0
        await fight_step(k,0 if k in [6,9] else min(3,r.bp))
    if not check(r.state=="victory" and r.breaks>0,"guardian win "+place):return
    claimed+=1
    check(g.xp==min(g.threshold(20),original+Watch.BOUNTY[stairs]),"guardian experience")
    check(g.sentinels[place]==count+1 and g.stock.prism-prism==(1 if repeated else 2),"guardian drops")
    check(game.kit.coins==before+Watch.COINS[stairs],"bounty")
    game.victory(r)
    check(g.sentinels[place]==count+1 and game.kit.coins==before+Watch.COINS[stairs],"exactly once")
    await frames(107)
    if not repeated:await shot("claimed_"+place)
    await key(KEY_ENTER)
    await arrive(place)
    bind_field()
    await frames(20)
    check(not game.sentinel and not field().sentinel.visible and field().nearby!="watch","grace period")
    await key(KEY_U)
    check(not field().sentinel.visible,"bell out of range")
    var site=Atlas.STATIONS[place]
    await reset_to(site.x+1.26,site.z+.85)
    if not check(field().extras.near_station(),"bell in range"):return
    await key(KEY_U)
    await frames(4)
    check(field().sentinel.visible and place+"_watch" not in game.sleep_until,"recalled "+place)
    if place=="Main":await shot("recall")

func run():
    cutoff=41000
    game.fresh()
    await zone("Main")
    await marker()
    game.kit.light=3
    game.kit.meals=9
    for place in ORDER:
        if failed:break
        await zone(place)
        var g=game.hero
        var lv=Watch.RANKS[place][2]
        g.xp=maxi(g.xp,g.threshold(lv))
        var t=Watch.GRADE[place]+2
        g.forge.made=[t,t]
        g.forge.worn=[t,t]
        game.rest()
        var target=Watch.WATCH[place].at
        await reset_to(target.x+3.82,target.z+1.2)
        await frames(46)
        await shot("guardian_"+place)
        for mob in field().roamers:
            check(mob.rank==Watch.rank_for(place,mob.kind,false),"patrol level")
        materials(current_scene)
        await fallback_watch(place)
        if failed:break
        await challenge(place)
        if failed:break
        if place=="Main":
            game.rest()
            await fallback_watch(place)
            await challenge(place,true)
        if place=="ForestTrail":
            var m=field().roamers[0]
            m.hide()
            m.sleeping=100.
            game.sleep_until[m.id]=game.clock+100.
            await reset_to(3,-2.4)
            await key(KEY_E)
            await skip_chat()
            await frames(9)
            check(m.visible and m.id not in game.sleep_until,"camp rest refresh")
    if not failed:
        game.sleep_until["Ridge_fox"]=game.clock+30.
        await zone("Main")
        check("Ridge_fox" not in game.sleep_until,"cross-region respawn")
        check(claimed==7 and game.hero.sentinels.size()==6 and game.hero.stock.prism==13,"first and repeat rewards")
        var restored=game.Growth.new()
        restored.restore(game.saved.growth)
        check(restored.sentinels==game.hero.sentinels,"persistent medals")
    print("Guardian victories ",claimed,"  ledger ",game.hero.sentinels)
    done("HUNTS")
