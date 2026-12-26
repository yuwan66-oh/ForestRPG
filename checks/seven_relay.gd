extends "res://checks/seven_duel.gd"

var camp
var relay
var front

func prepare(loadout):
    front=current_scene.get_node("Overlay/Front")
    check(front.order==[4,0,1,5,6,2,3],"new title")
    var point=front.item(front.order.find(6)).get_center()
    await click(point.x,point.y)
    check(front.circuit.visible and not relay.active,"lobby only")
    if loadout==0:
        await key(KEY_RIGHT)
        await key(KEY_ESCAPE)
        await shot("relay_title")
        check(not front.circuit.visible and front.cursor==4,"back")
        await key(KEY_ENTER)
        await key(KEY_LEFT)
        await key(KEY_RIGHT)
        await frames(13)
        await shot("relay_pick")
    else:
        var p=front.circuit.card(loadout).get_center()
        await click(p.x,p.y)
    if not check(front.circuit.index==loadout,"kit selection"):return
    if loadout==1:await click(950,607)
    else:await key(KEY_ENTER)
    await arrive("BossArena")
    await frames(4)
    check(relay.active and relay.leg==0 and current_scene.rules.kit==relay.BUILDS[loadout],"loadout")
    check(relay.start_us>0 and relay.elapsed()>0 and game.quick,"active timer")

func circuit(loadout):
    var hp=220
    var mp=60
    var items={"bread":1,"dew":1}
    var meals=1
    for lap in 3:
        var a=current_scene
        var r=a.rules
        check(relay.leg==lap and r.enemy==relay.NAMES[lap] and r.level==4,"boss order")
        check(hp==r.hp and mp==r.mp and items==r.bag and meals==r.meals,"remaining supplies")
        check(r.bp==(4 if loadout==0 else 3),"opening")
        await key(KEY_F)
        check(Engine.time_scale>1.6,"pace")
        if rendered:
            await frames(61)
            await shot("relay_"+relay.ORDER[lap])
        await win_fight()
        if failed:return
        hp=mini(220,r.hp+64)
        mp=mini(60,r.mp+20)
        items=r.bag.duplicate()
        meals=r.meals
        var stopped=relay.elapsed()
        await frames(20)
        check(stopped>0 and relay.elapsed()==stopped and relay.splits.size()==lap+1,"time frozen")
        check(camp==game.saved and game.best.normal==11,"no side effects")
        if lap==0:await shot("relay_rest")
        if lap==2:await shot("relay_result")
        if lap<2:
            if lap==0:await key(KEY_R)
            else:await click(527,452)
            await arrive("BossArena")
            await frames(4)
    check(relay.personal<=relay.total and relay.personal>0 and relay.best_times.size()==3,"record")
    print(relay.ROUTES[loadout]," ",relay.fmt(relay.total)," total turns ",relay.turns," times ",relay.splits)
    await key(KEY_ESCAPE)
    await arrive("Title")
    check(not game.quick and not relay.active and game.saved==camp,"safe exit")

func run():
    cutoff=36500
    game.fresh()
    relay=game.relay
    game.unlocked=true
    game.best.normal=11
    game.mark("cleared")
    game.kit.coins=345
    game.kit.meals=6
    game.snapshot("Harbor",Vector3(.11,0.,-.75))
    await load_at(travel.TITLE)
    check(not current_scene.get_node("Overlay/Front").order.has(6),"requires frost")
    relay.frost=true
    game.unlocked=false
    check(not game.relay_open(),"requires stag")
    game.unlocked=true
    game.mark("owl")
    game.snapshot("Harbor",Vector3(.11,0.,-.75))
    camp=game.saved.duplicate(true)
    await load_at(travel.TITLE)
    for build in (1 if rendered else 3):
        await prepare(build)
        if failed:return done("RELAY")
        if build==0 and not rendered:
            await key(KEY_F)
            for j in 12:
                if current_scene.rules.state!="choose":break
                await fight_step(0)
            check(current_scene.rules.state=="defeat" and relay.personal==0,"fail awards nothing")
            await key(KEY_R)
            await arrive("BossArena")
            check(relay.leg==0 and not relay.total and relay.splits.is_empty(),"restart clears clock")
        var pb=relay.personal
        await circuit(build)
        if failed:return done("RELAY")
        if pb:check(relay.personal<=pb,"fastest only")
    var history=relay.history()
    var path="user://v7-separate-record-test.cfg"
    check(game.write_trip(path),"PB saved")
    relay.restore({},false)
    check(not game.relay_open() and not relay.personal,"clear in memory")
    check(game.read_trip(path) and game.relay_open(),"unlock persisted")
    check(relay.history()==history,"same PB and splits "+str(history)+" / "+str(relay.history()))
    for k in camp:
        if game.saved.get(k)!=camp[k]:print("Serialized change ",k," ",var_to_str(camp[k])," -> ",var_to_str(game.saved.get(k)))
    check(game.saved==camp,"serialized adventure")
    await load_at(travel.TITLE)
    for j in 4:await key(KEY_DOWN)
    await key(KEY_ENTER)
    await frames(20)
    await shot("relay_history")
    await key(KEY_ESCAPE)
    await click(288,320)
    await arrive("Harbor")
    check(game.kit.meals==6 and game.kit.coins==345 and game.has("owl") and not game.quick,"old camp intact")
    done("RELAY")
