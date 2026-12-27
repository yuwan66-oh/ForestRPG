extends "res://checks/ten_ray.gd"
## Travel back after a loss, and replay the fight after a successful delivery.
## Both the saved itinerary and the pre-battle consumables must be preserved.
func run():
    cutoff=15000
    game.fresh()
    for id in ["letter","boat","seal0","seal1","seal2","bell"]:game.letters.grant(game,id)
    game.letters.pin(game,"ten_wing")
    await enter("Ridge")
    game.hp=1
    await board()
    if failed:return done("REPLAY")
    var state=game.battle_start.duplicate(true)
    await take(KEY_1)
    check(r.state=="defeat" and not game.letters.has("wing") and game.letters.best==0,"lost on first turn")
    await shot("wing_loss")
    var previous=arena.get_instance_id()
    await key(KEY_R)
    await arrive("BossArena")
    arena=current_scene
    r=arena.rules
    check(arena.get_instance_id()!=previous and r.ray and r.hp==1 and r.seals==0 and r.turn==1,"fresh retry")
    check(game.battle_start==state and r.bag==state.bag,"restore pre-battle resources")
    await take(KEY_1)
    await key(KEY_ESCAPE)
    await arrive("Main")
    if failed:return done("REPLAY")
    world=current_scene
    bind_field()
    await frames(8)
    check(game.hp>1 and game.pin_id=="ten_wing" and not game.letters.has("wing"),"recover safely with quest")
    game.hero.xp=game.hero.threshold(20)
    game.rest()
    for match_index in 2:
        var coins=game.kit.coins
        var items=game.hero.stock.duplicate(true)
        await board()
        if failed:return done("REPLAY")
        for step in 22:
            if r.state!="choose" or failed:break
            if r.shield==0 and r.bp==5:await take(KEY_Q)
            elif r.shield==0:await take(KEY_3,mini(3,r.bp))
            elif r.reason(r.sign_element())=="":await take(KEY_1+r.sign_element())
            else:await take(KEY_1)
        check(r.state=="victory" and game.letters.has("wing"),"rematch")
        check(game.letters.best<=r.turn and game.letters.best>0,"record")
        if match_index==0:
            check(game.kit.coins>coins and game.hero.stock!=items,"first reward")
        else:
            check(game.kit.coins==coins and game.hero.stock==items and game.result.is_empty(),"no repeated payout")
            await shot("wing_replay")
        await key(KEY_R)
        await arrive("Ridge")
        if failed:return done("REPLAY")
        world=current_scene
        bind_field()
        await frames(14)
        check(game.pin_id=="ten_scribe" and actor.is_on_floor(),"return from flight")
    done("REPLAY")
