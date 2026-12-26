extends "res://checks/seven_trek.gd"
## Shared keyboard-only policy for the four floors and the continuous campaign.
const Spire=preload("res://scripts/growth/zenith.gd")
const Strategy=preload("res://checks/eight_plan.gd")
var climbs=[]
var attacks=[]
var crystal_shots=[]

func command(skill,n,tag=""):
    var a=current_scene
    var r=a.rules
    if not check(r.reason(skill)=="","usable "+str(skill)):return
    for j in n:await key(KEY_E)
    if not check(r.boost==n,"BP spent "+str(skill)):return
    if skill in [4,5]:await key(KEY_I)
    attacks.append([r.enemy,r.turn,r.hp,r.mp,r.bp,n,skill,r.shield,r.phase])
    await key(Strategy.KEYS[skill])
    if tag!="":
        for k in 620:
            if not a.busy:break
            if not a.event in crystal_shots and a.event in ["starburst","meteor","awakening","aurora","burst","rising","casting","daybreak","hitstop"]:
                crystal_shots.append(a.event)
                await shot(tag+"_"+a.event)
            await process_frame
        check(not a.busy and a.hud.active,"end "+tag)
    else:await wait_turn(920)
    if not check(r.state in ["choose","victory","defeat"],"turn status"):return

func summit():
    var trial=game.zenith
    var bag=game.bag.duplicate()
    var meal=game.kit.meals
    var old=game.hero.ascents
    var coins=game.kit.coins
    var drops=game.hero.stock.get("prism",0)
    for floor_index in 4:
        await enter("BossArena")
        if failed:return
        var a=current_scene
        var r=a.rules
        var label="tower_"+str(floor_index+1)
        if not check(trial.active and r.vault==floor_index+1 and r.enemy==Spire.NAMES[floor_index],"floor"):return
        check(r.hp==trial.cache.hp and r.mp==trial.cache.mp and r.meals==trial.cache.meals and trial.cache.bag==r.bag,"carry supplies")
        check(r.max_stag==Spire.VITALS[floor_index] and r.shield==Spire.SHIELDS[floor_index],"boss values")
        check(not game.relay.active and not game.quick,"separate campaign")
        await frames(94)
        await shot(label)
        if a.hud.speed<1.1:await key(KEY_F)
        var h=attacks.size()
        for n in 36:
            if r.state!="choose" or failed:break
            if n==1:await shot(label+"_turn")
            if r.phase==2 and not label in crystal_shots:
                crystal_shots.append(label)
                await shot(label+"_phase")
            var move=Strategy.pick(r)
            await command(move[0],move[1],label if rendered else "")
        if not check(r.state=="victory" and r.breaks>=1,"defeated "+r.enemy):return
        check(trial.splits.size()==floor_index+1 and trial.splits.back()==r.turn,"recorded once")
        if floor_index<3:
            check(game.hero.ascents==old and game.kit.coins==coins,"no early loot")
        check(game.bag==bag and game.kit.meals==meal,"trial does not use adventure supplies")
        var entry={"foe":r.enemy,"turns":r.turn,"hp":r.hp,"mp":r.mp,"breaks":r.breaks,"phase":r.phase,
            "moves":attacks.slice(h),"calls":r.interruptions}
        climbs.append(entry)
        await frames(21)
        await shot(label+"_receipt")
        if floor_index<3:await key(KEY_R)
    if failed:return
    check(game.title()=="星穹守灯人" and game.has("zenith"),"title")
    check(game.hero.ascents==old+1 and game.hero.best_tower.size()==4 and game.hero.stock.get("prism",0)==drops+2,"completion")
    check(game.kit.coins==coins+trial.prize.coins and trial.prize.coins>0,"prize")
    print("SUMMIT ",trial.splits," turns ",trial.sum_rounds(trial.splits)," EXP ",trial.prize.gain)
    await key(KEY_ESCAPE)
    await enter("Main")
    if failed:return
    check(actor.position.distance_to(trial.return_to)<.27 and not game.sentinel and not game.celebration,"return to gate")
    check(not game.zenith.active and not game.ambush and game.encounter.is_empty(),"reset encounter")
