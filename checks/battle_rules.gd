extends SceneTree
const Rules = preload("res://scripts/battle/rules.gd")
var failures := 0
var tests := 0

func check(ok:bool, info:String):
    tests+=1
    if not ok:
        failures+=1
        if failures<8: push_error(info)

func _initialize():
    # Exact threshold and rounding, including a chain crossing zero shield.
    var model=Rules.new()
    model.stag_hp=814
    check(model.begin(0),"begin")
    check(not model.begin(0) and not model.reserve(),"input lock")
    var hit=model.strike()
    check(model.stag_hp==780 and model.phase_intro_pending and model.phase==2,"exact half")
    check(hit.reveal and not hit.double and model.strike().is_empty(),"single hit")
    model.phase_intro_pending=false
    check(model.respond().kind=="charge" and model.charging,"charge")
    check(model.next_turn() and not model.next_turn(),"turn lock")
    check(model.begin(0),"second action")
    check(not model.strike().reveal and not model.phase_intro_pending,"no repeated reveal or phase")
    check(model.respond().damage==82 and model.hp==138 and not model.charging,"charged impact")
    model=Rules.new()
    model.mp=6
    check(model.reserve() and not model.reserve(),"BP deficit")
    check(not model.begin(1) and not model.begin(2) and not model.begin(3),"insufficient MP")
    check(model.state=="choose" and model.boost==1 and model.mp==6 and model.turn==1,"failed cast kept resources")
    model.refund()
    model.refund()
    check(model.bp==1 and model.boost==0,"idempotent refund")
    check(model.begin(0) and model.mp==9,"restore MP")
    model=Rules.new()
    model.bp=5
    model.shield=2
    for j in 3:check(model.reserve(),"boost reserve")
    check(not model.reserve() and model.begin(2),"charge cap")
    for j in 4:
        hit=model.strike()
        check(hit.damage==[77,77,154,154][j] and hit.reveal==(j==0) and hit.breaks==(j==1),"multi-hit")
    check(model.action_damage==462 and model.mp==48 and model.breaks==1,"one MP cost per combo")
    check(model.respond().kind=="skip" and model.shield==0 and model.hp==220,"lost turn")
    model.next_turn()
    model.begin(1)
    check(model.strike().damage==116,"vulnerability persists")
    model.respond()
    check(model.shield==4 and model.hp==188,"shield recovered")
    model=Rules.new()
    model.hp=210
    model.bp=5
    model.begin(3)
    check(model.strike().heal==10 and model.hp==220,"no overheal")
    model.respond()
    model.next_turn()
    check(model.bp==5,"BP cap")
    model=Rules.new()
    model.stag_hp=20
    model.shield=1
    model.reserve()
    model.begin(1)
    model.strike()
    check(model.state=="victory" and model.pending==0 and model.respond().is_empty() and not model.next_turn(),"lethal final hit")
    # Exercise independent deterministic action sequences, including overdraft,
    # healing, refunds and rapid repeated keyboard presses.
    var rng=RandomNumberGenerator.new()
    rng.seed=418993
    var won=0
    var lost=0
    for trial in 300:
        model=Rules.new()
        var transitions=0
        for round_number in range(1,70):
            check(model.turn==round_number and model.state=="choose","round progression")
            for i in rng.randi_range(0,5): model.reserve()
            if rng.randf()<.15:model.refund()
            var index=rng.randi_range(0,3) if trial%4!=0 else 0
            if not model.begin(index):check(model.begin(0),"fallback")
            var old=model.stag_hp
            var count=0
            while model.pending>0 and count<5:
                model.strike()
                count+=1
            check(count>=1 and count<=4 and model.action_damage==old-model.stag_hp,"damage conservation")
            check(model.shield>=0 and model.shield<=4 and model.hp<=220 and model.mp>=0 and model.mp<=60 and model.bp>=0 and model.bp<=5,"resources")
            if model.phase_intro_pending:
                transitions+=1
                model.phase_intro_pending=false
            check(transitions<=1,"single awakening")
            if model.state=="victory":
                won+=1
                break
            model.respond()
            if model.state=="defeat":
                lost+=1
                break
            model.next_turn()
    check(won>0 and lost>0 and won+lost==300,"terminal states")
    print("RULES tests=",tests," failures=",failures," wins=",won," losses=",lost)
    quit(1 if failures else 0)
