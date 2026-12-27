extends "res://checks/seven_pulse.gd"

const Combat=preload("res://scripts/battle/rules.gd")
var owl_scene
var rules
var seen=[]
var event_ticks={}
var event_table={"toll":28,"muted":21,"break":15,"awakening":73,"burst":33,"riposte":27,"firstlight":64,"contact":2}

func _process(dt):
    var ret=super(dt)
    if is_instance_valid(owl_scene) and owl_scene.motion:
        var tag=owl_scene.event
        if owl_scene.motion.beat=="contact":tag="contact"
        if owl_scene.motion.beat=="cast" and tag=="enemy":tag="spell"
        var age=event_ticks.get(tag,0)+1
        event_ticks[tag]=age
        if (event_table.has(tag) and age==event_table[tag]) or (tag=="spell" and age==31):
            seen.append(tag)
            shot("owl_"+tag)
    return ret

func exercise():
    var attacks=0
    for lvl in range(1,5):
        for cycle in 6:
            for step in [1,2]:
                for guard in range(1,6):
                    for act in [0,1,2,6,7,8]:
                        if (act==8 and lvl<3) or (act==7 and lvl<2):continue
                        var r=Combat.new()
                        r.configure({"owl":true,"kit":{"level":lvl}})
                        r.phase=step
                        r.shield=guard
                        r.bp=5
                        r.cycles=cycle
                        r.charging=true
                        var target=r.chime()
                        check(target in ([1,2,7] if lvl>=2 else [1,2]),"always attainable")
                        var interrupts=(2 if act==6 else act)==target
                        var forecast=r.forecast(act) if act!=8 else {}
                        var power=96 if step==1 else 124
                        check(r.intent().damage==power,"precast damage")
                        check(r.begin(act),"pay for move")
                        while r.pending:r.strike()
                        if act!=8:check(forecast.total==r.action_damage and forecast.cracks==r.stunned,"forecast")
                        var stop=r.stunned
                        var attack=r.respond()
                        check(r.interruptions==int(interrupts),"on pitch")
                        if stop:
                            check(attack.kind=="skip" and r.hp==220 and r.shield==0,"normal break")
                        elif interrupts:
                            check(attack.kind=="mute" and r.hp==220,"quiet")
                        elif act==8:
                            check(r.hp==220-roundi(power*.32) and r.reflected>0,"guard")
                        else:check(r.hp==220-power,"missed chime")
                        check(r.cycles==cycle+1 and not r.quiet and r.beats==0 and not r.charging,"one reset")
                        attacks+=1
    print("Clockwork outcomes ",attacks)

func move(k,n=0):
    if failed:return
    for i in n:await key(KEY_E)
    await key(k)
    await wait_turn(750)

func run():
    cutoff=13500
    exercise()
    if failed:return done("OWL")
    game.fresh()
    game.kit.gear=["moss","moon"]
    game.kit.slots=game.kit.gear.duplicate()
    game.kit.light=3
    game.kit.meals=3
    await zone("Ridge")
    await ring_side(-1)
    await ring_side(1)
    await course("Ridge")
    await ring()
    await frames(132)
    check(game.has("toll_n") and field().nearby=="owl","summit interaction "+field().nearby)
    await shot("guardian")
    if failed:return done("OWL")
    var before=game.kit.coins
    var stars=game.kit.stars
    await key(KEY_E)
    await arrive("BossArena")
    owl_scene=current_scene
    rules=owl_scene.rules
    check(rules.owl and rules.shield==5 and rules.weaknesses==[1,2,7] and rules.level==3,"unique guardian")
    check(score.theme=="seven_hours" and score.current.stream==score.tower and score.rise<.01,"sync tower")
    await frames(103)
    materials(owl_scene)
    await shot("owl_first")
    await move(KEY_1)
    await move(KEY_1)
    await move(KEY_1)
    check(rules.charging and rules.shield==5 and rules.chime()==1,"wind-up through armor")
    await shot("owl_warning")
    if failed:return done("OWL")
    var hp=rules.hp
    await move(KEY_2)
    check(rules.interruptions==1 and rules.shield==3 and rules.hp>=hp,"match")
    await move(KEY_Q)
    check(rules.shield==0 and rules.breaks==1 and owl_scene.motion.row==4,"droop")
    await shot("owl_tired")
    await move(KEY_3,1)
    check(rules.phase==2 and rules.shield==5 and owl_scene.awakening_count==1 and score.rise>.99,"midnight")
    await shot("owl_midnight")
    if failed:return done("OWL")
    await move(KEY_X)
    check(rules.meals==2 and rules.charging and rules.chime()==7,"second alarm")
    await move(KEY_8)
    check(rules.reflected>130,"reflected wave")
    await move(KEY_7,3)
    # Bell experience makes a boosted light cast lethal before the counter.
    await move(KEY_2,1)
    await move(KEY_1)
    check(rules.charging and rules.stag_hp<150 and rules.stag_hp>0,"final")
    await move(KEY_8)
    if failed:return done("OWL")
    check(rules.reflected>0 and rules.state=="victory" and score.rise<.01,"counter finish")
    check(owl_scene.motion.used_rows.size()==6 and seen.size()==9,"poses "+str(seen))
    await frames(57)
    await shot("owl_reward")
    game.victory(rules)
    check(game.kit.coins==before+155 and game.kit.stars==stars+12 and game.kit.meals==2,"once")
    check(game.has("owl") and game.saved.place=="Ridge" and game.saved.flags.has("owl"),"checkpoint")
    await key(KEY_R)
    await arrive("Ridge")
    bind_field()
    await frames(16)
    check(actor.is_on_floor() and absf(field().here().y-5.76)<.03 and field().nearby=="owl","summit safe return")
    if not rendered and not failed:
        game.hp=1
        await key(KEY_E)
        await arrive("BossArena")
        await move(KEY_1)
        check(current_scene.hud.outcome=="defeat","defeat")
        await key(KEY_R)
        await arrive("BossArena")
        check(current_scene.rules.owl and current_scene.rules.hp==1,"retry")
        await move(KEY_1)
        await key(KEY_ESCAPE)
        await arrive("Main")
        check(game.hp==game.HP and game.mp==game.MP and game.encounter=="" and game.has("owl") and game.kit.coins==before+155,"no double prizes")
    done("OWL")
