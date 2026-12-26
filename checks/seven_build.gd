extends "res://checks/seven_driver.gd"

const Rules=preload("res://scripts/battle/rules.gd")
const Gear=preload("res://scripts/seven/ledger.gd")
var samples:=0

func setup_model(slots:Array,light:=4)->RefCounted:
    var model=Rules.new()
    model.configure({"kit":{"slots":slots,"level":light,"meals":2}})
    return model

func compare():
    # All 28 pairs, every offensive spell, every boost, every shield count.
    for a in 8:
        for b in range(a+1,8):
            var pair=[Gear.GEAR.keys()[a],Gear.GEAR.keys()[b]]
            for charge in 4:
                for guard in 5:
                    for move in [0,1,2,6,7]:
                        for feast in 2:
                            var r=setup_model(pair)
                            check(r.bp==1+int("watch" in pair),"watch")
                            r.bp=5
                            r.fed=feast
                            r.weaknesses=[0,1,2] if (a+b)%2 else [0,2,7]
                            r.shield=guard
                            r.mp=24
                            for k in charge:r.reserve()
                            var preview=r.forecast(move)
                            check(r.begin(move),"accepted")
                            var hits=0
                            var crits=0
                            var total=0
                            var expected=0
                            var count=guard
                            while r.pending>0:
                                var hit=r.strike()
                                total+=hit.damage
                                var base=[50,50,50,50,50,86][hits] if move==6 else {0:34,1:58,2:77,7:42}[move]
                                var crit="amber" in pair and (hits+1)%3==0
                                var mult=(1.3 if feast else 1.)*(1.3 if move==1 and "cinder" in pair else 1.)*(1.45 if crit else 1.)
                                expected+=roundi(roundi(base*1.1)*mult)*(1 if count else 2)
                                if count>0 and (2 if move==6 else move) in r.weaknesses:count-=1
                                crits+=int(hit.critical)
                                hits+=1
                            check(r.shield==count and total==mini(1560,expected),"gear formula")
                            check(r.fed==0 and preview.total==total and preview.hits==hits and preview.cracks==(r.breaks>0),"accurate preview")
                            if "amber" in pair and hits>=3:check(crits>=1,"critical")
                            if "moon" in pair and r.breaks:check(r.gained_mp==12,"moon pendant")
                            samples+=1
    print("Forecast and receipts ",samples)
    var test=setup_model(["shell","moss"],3)
    check(not test.begin(99) and not test.begin(-1),"bounds")
    test.reserve()
    check(test.begin(8) and test.bp==1 and test.mp==54,"guard refunds BP")
    test.strike()
    var hit=test.intent()
    check(hit.damage==7 and hit.return_hit==53,"shell counter")
    check(test.respond()==hit and test.regrew==7 and test.hp==test.MAX_HP and test.reflected==53,"guard + leaf")
    test.next_turn()
    test.stag_hp=30
    test.begin(8)
    test.strike()
    test.respond()
    check(test.state=="victory" and test.stag_hp==0 and not test.next_turn(),"counter kill")
    test=setup_model([],2)
    check(test.begin(7),"thunder level two")
    test=setup_model([],1)
    check(not test.begin(7) and not test.begin(8),"locked techniques")
    test.stunned=true
    test.level=4
    check(not test.begin(8),"do not waste MP on skipped response")
    test.stunned=false
    test.hp=100
    check(test.begin(9) and test.meals==1,"use fish")
    test.strike()
    check(test.fed==2 and test.hp==220,"feast benefit")
    test.respond()
    test.next_turn()
    test.begin(3)
    test.strike()
    check(test.fed==2,"healing does not spend meal bonus")

func run():
    compare()
    game.fresh()
    var kit=game.kit
    kit.gear=["amber","watch"]
    kit.slots=kit.gear.duplicate()
    kit.light=3
    kit.meals=2
    game.hp=101
    await load_at(travel.ARENA)
    var a=current_scene
    var r=a.rules
    await frames(12)
    check(r.bp==2 and r.hp==101 and r.meals==2,"battle loadout")
    await key(KEY_E)
    await key(KEY_I)
    await key(KEY_3)
    await frames(35)
    await shot("meal")
    await wait_turn()
    check(r.fed==2 and r.meals==1 and kit.meals==2 and r.hp==194 and r.bp==3,"temporary battle supplies")
    await key(KEY_E)
    await key(KEY_E)
    await key(KEY_L)
    await shot("arts")
    var preview=r.forecast(r.THUNDER)
    await click(911,231)
    if not check(await wait_for(func():return a.event=="thunder"),"first thunder"):
        done("BUILD")
        return
    await frames(4)
    await shot("lightning")
    materials(a)
    await wait_turn()
    check(r.action_damage==preview.total and r.fed==1 and r.shield==4,"nonweak lightning and food")
    await click(139,543)
    await key(KEY_DOWN)
    await shot("guard_menu")
    await key(KEY_ENTER)
    await wait_for(func():return a.event=="guard")
    await frames(25)
    await shot("ward")
    await wait_for(func():return a.event=="riposte")
    await frames(20)
    await shot("riposte")
    await wait_turn()
    check(r.reflected>0 and r.fed==1,"counter resolves after incoming attack")
    await key(KEY_I)
    check(a.hud.selection==2 and a.hud.OPTIONS[2].end.y<369,"find only available provision")
    await shot("three_supplies")
    await key(KEY_ESCAPE)
    await key(KEY_8)
    await wait_turn()
    check(r.reflected>0,"key guard")
    await key(KEY_E)
    await key(KEY_E)
    await key(KEY_E)
    await key(KEY_2)
    await wait_turn()
    check(r.shield==0 and r.fed==0,"normal break still works")
    done("BUILD")
