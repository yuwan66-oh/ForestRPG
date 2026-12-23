extends "res://checks/driver.gd"
const Rules=preload("res://scripts/battle/rules.gd")
func cases():
    for armor in range(5):
        var model=Rules.new()
        check(not model.begin(model.DAWN) and model.bp==1,"requires full BP")
        model.shield=armor
        model.bp=5
        model.reserve()
        model.reserve()
        check(model.begin(model.DAWN) and model.bp==0 and model.boost==0 and model.mp==60,"all BP")
        var total=0
        for i in 6:
            var hit=model.strike()
            var amount=(86 if i==5 else 50)*(1 if i<armor else 2)
            total+=amount
            check(hit.damage==amount and hit.critical==(i==5) and hit.reveal==(i==0),"segment %d of shield %d"%[i,armor])
        check(model.action_damage==total and model.known==[false,false,true] and model.breaks==int(armor>0),"exact total")
        check(model.respond().kind==("skip" if armor else "hit"),"counter")
        check(model.next_turn() and model.bp==1,"recharge")
    print("DAWN NUMERIC 5 guard states × 6 strikes")
func run():
    cases()
    game.fresh(true)
    await load_at(travel.ARENA)
    var a=current_scene
    var r=a.rules
    await key(KEY_Q)
    check(not a.busy and a.hud.warn_time>0,"early")
    for cmd in [KEY_1,KEY_2,KEY_3,KEY_1]:
        await key(cmd)
        await wait_turn()
    await shot("full_bp")
    await key(KEY_E)
    await click(1127,569)
    check(a.event=="vow" and r.bp==0 and r.boost==0,"full charge even reserved")
    await key(KEY_1)
    await key(KEY_Q)
    await frames(51)
    await shot("ultimate")
    await frames(21)
    await shot("vow")
    var in_flight=await wait_for(func():return a.event=="daybreak",165)
    check(in_flight and a.ultimate_count==1 and r.skill==r.DAWN,"cast once")
    await frames(17)
    await shot("slash")
    await wait_for(func():return r.pending==0,110)
    await frames(6)
    await shot("critical")
    await frames(27)
    await shot("combo")
    await wait_for(func():return a.event=="aurora",195)
    await shot("after_dawn")
    await wait_turn()
    check(r.action_damage==672 and r.bp==1 and r.mp==44 and r.stag_hp==685,"six open hits")
    check(a.awakening_count==1 and r.charging and r.hp==134,"one awakening")
    await shot("danger")
    await key(KEY_5)
    await key(KEY_1)
    await wait_turn()
    check(r.hp==138 and r.bag.bread==0,"eat then take burst")
    for i in 2:await key(KEY_E)
    await key(KEY_3)
    await wait_turn()
    # Restore a full gauge on a fresh test model to verify the keyboard path
    # and that a mid-combo shield explosion does not strand the battle.
    await load_at(travel.ARENA)
    a=current_scene
    a.rules.bp=5
    await key(KEY_Q)
    await wait_turn()
    check(a.rules.breaks==1 and a.rules.hp==220 and a.rules.action_damage==472 and a.rules.known[2],"interrupt once")
    check(a.dawn.strikes.is_empty() and not paused,"effects clear")
    done("DAWN")
