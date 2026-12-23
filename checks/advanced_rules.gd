extends SceneTree
## Independent checks of the combat invariants for every new resource type.
const Rules=preload("res://scripts/battle/rules.gd")
var n=0
var errors=0
var wins=[0,0,0]
var losses=[0,0,0]
var coverage=[0,0,0,0,0,0,0]
var rng=RandomNumberGenerator.new()

func test(ok,note):
    n+=1
    if not ok:
        errors+=1
        if errors<7:push_error(note)

func snapshot(m):
    return [m.turn,m.hp,m.mp,m.bp,m.boost,m.pending,m.shield,m.stag_hp,m.state,m.known.duplicate(),m.bag.duplicate()]

func one_round(m,kind,guard):
    var before=snapshot(m)
    for i in rng.randi_range(0,5):m.reserve()
    test(m.bp+m.boost==before[3] and m.boost<=3,"conserve reserves")
    if rng.randf()<.25:m.refund()
    var choice=rng.randi_range(0,6)
    if m.bp+m.boost==5 and rng.randf()<.61:choice=6
    var held=snapshot(m)
    if not m.begin(choice):
        test(snapshot(m)==held,"no side effects on rejection")
        choice=0
        test(m.begin(choice),"free fallback")
    coverage[choice]+=1
    test(not m.begin(0) and not m.reserve(),"locked while resolving")
    var e=held[4]
    var cost=[0,7,12,10,0,0,0][choice]
    var expected_mp=mini(60,held[2]-cost+(3 if choice==0 else 24 if choice==5 else 0))
    var expected_hp=mini(220,held[1]+(86+e*35 if choice==3 else 88 if choice==4 else 0))
    var expected_bp=0 if choice==6 else held[3]+(e if choice in [4,5] else 0)
    test(m.bp==expected_bp and m.boost==0,"BP committed once")
    test(m.bag.bread==held[10].bread-int(choice==4) and m.bag.dew==held[10].dew-int(choice==5),"item count")
    var max_hits=6 if choice==6 else 1+e if choice<3 else 1
    var protection=m.shield
    var health=m.stag_hp
    var hits=0
    var strikes=0
    var breaks=0
    while m.pending and hits<7:
        var event=m.strike()
        hits+=1
        if choice<3 or choice==6:
            var value=[34,58,77][choice] if choice<3 else (86 if hits==6 else 50)
            var damage=mini(health,value*(2 if not protection else 1))
            test(event.damage==damage and event.double==(protection==0),"guard at hit time")
            test(event.breaks==(protection==1) and event.critical==(choice==6 and hits==6),"break and critical")
            health-=damage
            protection=maxi(0,protection-1)
            strikes+=damage
        breaks+=int(event.breaks)
    test(hits==max_hits or (hits<max_hits and m.stag_hp==0),"lethal ends combo immediately")
    test(m.hp==expected_hp and m.mp==expected_mp,"HP and MP costs and caps")
    test(m.action_damage==strikes and m.stag_hp==health and m.shield==protection,"damage and shield conservation")
    test(breaks<=1 and m.strike().is_empty(),"one break at most")
    if m.state=="victory":
        test(m.stag_hp==0 and not m.phase_intro_pending and m.respond().is_empty(),"victory terminal")
        return
    if m.phase_intro_pending:
        test(kind==0 and m.stag_hp>0 and m.stag_hp<=780 and m.phase==2,"phase threshold")
        m.phase_intro_pending=false
    var intent=m.intent()
    var reply=m.respond()
    test(intent==reply and m.hp==maxi(0,expected_hp-reply.damage),"forecast equals receipt")
    test((reply.kind=="skip")==(breaks==1),"stun")
    if reply.kind=="burst":test(reply.damage==roundi((99 if kind==2 else 82)*(.85 if guard else 1.)),"charged damage")
    if m.state=="defeat":
        test(not m.next_turn() and m.respond().is_empty() and m.hp==0,"defeat terminal")
        return
    test(m.next_turn() and m.turn==before[0]+1 and m.bp==mini(expected_bp+1,5),"turn refill")
    test(m.shield==(0 if breaks else (m.armor if protection==0 else protection)),"guard restore")

func _initialize():
    run.call_deferred()

func run():
    rng.seed=14798
    for trial in 900:
        var mode=trial%3
        var wind=bool(trial%2)
        var model=Rules.new()
        var provisions={"bread":rng.randi_range(0,4),"dew":rng.randi_range(0,3)}
        var first=provisions.duplicate()
        var state={"hp":rng.randi_range(1,220),"mp":rng.randi_range(0,60),"warm":mode==1,"hard":mode==2,
            "wind":wind,"verse":bool(trial%7),"ember":trial%5==0,"bag":provisions}
        model.configure(state)
        test(model.armor==[4,2,5][mode] and model.max_stag==[1560,264,2100][mode],"profile")
        test(model.bp==1+int(state.verse)+int(state.ember),"boons")
        for i in 90:
            one_round(model,mode,wind)
            if model.state in ["victory","defeat"]:break
        test(model.state in ["victory","defeat"],"terminal within bounds")
        test(provisions==first,"no shared inventory mutation")
        if model.state=="victory":wins[mode]+=1
        else:losses[mode]+=1
    for i in 3:test(wins[i]+losses[i]==300 and wins[i]>0 and losses[i]>0,"both outcomes per profile")
    for c in coverage:test(c>0,"commands covered")
    print("ADVANCED tests=",n," failures=",errors," wins=",wins," losses=",losses," commands=",coverage)
    root.get_node("Score").finish(1 if errors else 0)
