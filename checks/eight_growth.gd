extends "res://checks/seven_duel.gd"
const Growth=preload("res://scripts/growth/progression.gd")
const Rules=preload("res://scripts/battle/rules.gd")

func curve():
    var hero=Growth.new()
    var previous=hero.sheet()
    check(previous.hp==220 and previous.mp==60 and hero.points()==0,"starter")
    var cumulative=0
    for lv in range(1,20):
        var d=lv-1
        var step=80+22*d+d*d
        cumulative+=step
        check(Growth.threshold(lv+1)==cumulative and Growth.level_at(cumulative-1)==lv,"boundary")
        var prize=hero.grant(step,{})
        var now=hero.sheet()
        for key_id in Growth.ATTR:check(now[key_id]>previous[key_id],"growth "+key_id)
        check(prize.before==previous and prize.after==now and prize.levels==1 and hero.points()==lv,"one point per level")
        previous=now
    check(hero.grant(9000,{}).gain==0 and hero.rank==20 and hero.xp==cumulative,"cap")
    var r=Rules.new()
    r.configure({"attributes":hero.sheet()})
    check(r.hp==524 and r.mp==117 and r.intent().damage==17 and r.forecast(2).total==150,"real effects")
    for i in 3:
        check(r.begin(0),"chase")
        r.strike()
        r.respond()
        r.next_turn()
    check(r.hp<524 and r.bp==5 and r.haste and r.tempo==0,"speed grants BP")
    print("CURVE 20 / ",cumulative," ",previous)

func migration():
    var path="user://growth_v2.cfg"
    var legacy=game.Ledger.new()
    legacy.gear=["watch","moon"]
    legacy.slots=legacy.gear.duplicate()
    legacy.light=3
    legacy.catches={0:3,7:1}
    legacy.basket={0:1,7:1}
    legacy.guild=2
    legacy.defeated={"acorn":3,"bee":1}
    var camp={"place":"Main","x":0.,"z":3.6,"hp":96,"mp":22,"bag":{"bread":1,"dew":2},
        "flags":{"camp":true,"guardian":true,"cleared":true,"owl":true,"moth":true},
        "kit":legacy.snapshot(),"opened":["east"],"bells":{"Harbor":194},"clock":321.625}
    var config=ConfigFile.new()
    config.set_value("adventure","version",2)
    config.set_value("adventure","camp",camp)
    config.set_value("adventure","dawn",true)
    check(config.save(path)==OK and game.read_trip(path),"actual v2 file")
    var earned=24+24+42+42+90+350+560+450+28+48+55+80+105+4*84
    check(game.saved.growth.xp==earned and game.read_trip(path) and game.saved.growth.xp==earned,"no doubled credits")
    game.resume_trip()
    await arrive("Main")
    bind_field()
    await frames(12)
    var hero=game.hero
    check(hero.stock.jade==2 and hero.stock.scale==2 and hero.stock.crown==2 and hero.stock.shell==6,"old drops")
    check(game.hp==96 and game.mp==22 and hero.xp==earned and game.kit.snapshot()==legacy.snapshot(),"no resource mutation")
    check(hero.rank==Growth.level_at(earned) and hero.points()==hero.rank-1,"retroactive talent points")
    await key(KEY_TAB)
    await key(KEY_DOWN)
    await key(KEY_DOWN)
    await key(KEY_ENTER)
    check(game.mp==46 and game.bag.dew==1,"field consumption, partial MP")
    await key(KEY_TAB)
    game.checkpoint()
    check(game.write_trip(path),"new profile")
    var before=hero.snapshot()
    check(game.read_trip(path) and game.saved.growth==before and not game.saved.has("inherited"),"migrated slot marker")
    check(config.load(path+".bak")==OK and config.get_value("adventure","camp")==camp,"old profile intact")
    game.resume_trip()
    await arrive("Main")
    bind_field()
    await frames(9)
    check(game.hero.snapshot()==before and game.mp==46,"migrated repeat load")
    print("MIGRATE ",earned," EXP / ",hero.rank," level / ",hero.points()," points")

func run():
    curve()
    game.fresh()
    await zone("Main")
    await frames(115)
    materials(current_scene)
    await shot("first_steps")
    var guard=field().roamers[0]
    await reset_to(guard.position.x,guard.position.z)
    await arrive("BossArena")
    if failed:return done("GROWTH")
    var arena=battle()
    check(arena.rules.rank==1 and arena.rules.species=="acorn","starter fight")
    await fight_step(0)
    check(arena.rules.hp==202 and arena.rules.shield==2,"nonweak opening and incoming damage")
    await win_fight()
    var gain=game.result
    check(gain.gain==84 and gain.levels==1 and game.hp==236 and game.mp==63 and game.hero.points()==1,"victory refill")
    check(arena.rules.hp<220 and arena.rules.mp<60 and game.kit.coins==67,"spent before refill")
    await frames(32)
    await shot("experience")
    await frames(62)
    check(arena.hud.rang,"level cue")
    await shot("level_up")
    game.victory(arena.rules)
    check(game.hero.xp==84 and game.kit.coins==67 and game.hero.wins==1,"no duplicated victory")
    await click(507,558)
    await arrive("Main")
    bind_field()
    await frames(85)
    await key(KEY_TAB)
    await frames(17)
    await shot("beginner")
    await key(KEY_TAB)
    var total=game.hero.xp
    game.kit.land_fish("Main",.6)
    game.checkpoint()
    check(game.hero.xp==total+28,"first fish")
    game.kit.casts.Main=3
    game.kit.land_fish("Main",.82)
    game.checkpoint()
    check(game.hero.xp==total+28,"duplicates do not pay")
    game.hp=2
    game.mp=1
    game.mark("verse")
    game.loot("west")
    game.checkpoint()
    check(game.hero.xp==total+122 and game.hero.rank==3 and game.hp==252 and game.mp==66,"quest & chest")
    await frames(225)
    await shot("field_level")
    game.best_laps.Main=260
    game.checkpoint()
    game.best_laps.Main=235
    game.checkpoint()
    check(game.hero.xp==total+207,"race awards once")
    await migration()
    done("GROWTH")
