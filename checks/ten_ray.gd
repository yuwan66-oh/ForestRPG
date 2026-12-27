extends "res://checks/ten_driver.gd"
## The actual gate, rematch, arena, poses and both choices at the post office.
var arena
var r
var logbook={}
var observed={}
var peak=0.
const CAPTURES={"storm":18,"contact":1,"spell":24,"burst":31,"awakening":64,"break":12,"delivered":46}

func _process(dt):
    var ok=super(dt)
    if is_instance_valid(arena) and arena.motion:
        var state=arena.event
        if arena.motion.beat=="contact":state="contact"
        if arena.motion.beat=="cast" and state=="enemy":state="spell"
        var duration=observed.get(state,0)+1
        observed[state]=duration
        peak=maxf(peak,score.rise)
        if state in CAPTURES and duration==CAPTURES[state]:
            logbook[state]=ticks
            shot("ray_"+state)
    return ok

func take(k,n=0):
    if failed or r.state!="choose":return
    for i in n:await key(KEY_E)
    await key(k)
    await wait_turn(800)

func board():
    await converse("ten_wing",0,"night_call",Vector3(1.22,0,1.44))
    await arrive("BossArena")
    if failed:return
    arena=current_scene
    r=arena.rules
    check(travel.title.text=="夜航灯台  ·  折夜","arrival sign")
    check(r.ray and r.sign_element()==2 and r.armor==6 and r.enemy=="夜航鳐","flight state")
    check(score.current.stream==score.flight and score.theme=="ten_flight" and score.rise<.01,"score")
    check(is_equal_approx(score.bank.ten_flight.get_length(),score.bank.ten_squall.get_length()),"stems aligned")
    materials(arena)
    await frames(36)

func fight():
    await shot("ray")
    # First deliberate mismatch. Respond to the upper three seals with
    # regular single hits to exercise the three different poses.
    await take(KEY_1)
    check(r.seals==0,"ordinary")
    await take(KEY_3)
    check(r.seals==1 and r.shield==3,"light")
    await take(KEY_1)
    check(r.seals==2 and r.charging,"hammer")
    await shot("ray_order")
    await take(KEY_2)
    check(r.seals==3 and r.shield==0 and r.breaks==1 and r.bp==5,"three delivered")
    await shot("ray_tired")
    await take(KEY_Q)
    for i in 32:
        if failed or r.state!="choose":break
        if r.hp<128 and r.meals>0:await take(KEY_X)
        elif r.hp<104 and r.mp>=10:await take(KEY_4,1)
        elif r.shield==0 and r.bp==5:await take(KEY_Q)
        elif r.shield==0 and r.mp>=12:await take(KEY_3,mini(3,r.bp))
        elif r.mp>=r.cost(r.sign_element()):await take(KEY_1+r.sign_element())
        else:await take(KEY_1)
    if failed:return
    check(r.state=="victory" and r.phase==2 and arena.awakening_count==1,"two phases")
    check(arena.motion.used_rows.size()==6 and peak>.97,"full choreography "+str(arena.motion.used_rows))
    check(r.seals>=3 and game.letters.has("nightwatch"),"star mail delivered")
    await frames(86)
    await shot("ray_result")
    print("Flight ",logbook," rows ",arena.motion.used_rows," turns ",r.turn," deliveries ",r.seals)
    var before=game.kit.coins
    game.victory(r)
    check(before==game.kit.coins and game.saved.place=="Ridge" and game.pin_id=="ten_scribe","one payment")
    await key(KEY_R)
    await arrive("Ridge")
    world=current_scene
    bind_field()
    await frames(18)
    check(actor.is_on_floor() and field().nearby=="ten_wing","safe return")
    for k in [KEY_L,KEY_A,KEY_W,KEY_E]:await key(k)
    await shot("nightwatch")
    await key(KEY_L)
    await frames(44)
    check(game.letters.companion==3 and field().post.sites.passenger is Sprite3D,"night ray follows")
    await shot("little")

func deliver(ending):
    await converse("ten_scribe",-1,"decide")
    if failed:return
    await key(KEY_1+ending)
    await finish_pages()
    await key(KEY_ESCAPE)
    check(not game.letters.has("end") and field().mode=="free","no irreversible choice on back")
    await converse("ten_scribe",-1)
    await key(KEY_1+ending)
    await finish_pages()
    await key(KEY_1)
    await finish_pages("final"+str(ending))
    await frames(114)
    await shot("birds"+str(ending))
    check(game.letters.has("end") and game.letters.has("public")==bool(ending),"decided")
    check(field().post.sites.midnight.size()==(11 if ending else 3),"visible end")
    check(game.saved.letters==game.letters.snapshot() and game.pin_id=="","end autosave")
    await converse("ten_cook")

func run():
    cutoff=14500
    game.fresh()
    for key in ["letter","boat","seal0","seal1","seal2","bell"]:game.letters.grant(game,key)
    game.hero.xp=game.hero.threshold(12)
    game.kit.meals=2
    game.rest()
    await enter("Ridge")
    await board()
    if failed:return done("RAY")
    await fight()
    if failed:return done("RAY")
    var file="user://ten_end.cfg"
    check(game.write_trip(file),"save before ending")
    await deliver(1)
    if failed:return done("RAY")
    check(game.read_trip(file),"reload choice")
    game.resume_trip()
    await arrive("Ridge")
    world=current_scene
    bind_field()
    await deliver(0)
    save_report("flight",{"casts":logbook,"peak":peak,"motion":observed})
    done("RAY")
