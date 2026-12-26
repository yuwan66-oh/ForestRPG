extends "res://checks/seven_driver.gd"
const Growth=preload("res://scripts/growth/progression.gd")
const Rules=preload("res://scripts/battle/rules.gd")
const Stars=preload("res://scripts/growth/talents.gd")
const METEOR=[0,1,2,3,4,5]
const AURORA=[6,7,8,9,10,11]
const BOTH=[0,2,3,4,5,6,7,9,10,11,12]

func build(hero,nodes):
    hero.grant(12000,{})
    for id in nodes:check(hero.study(id),"study "+str(id))

func model():
    var outcomes=0
    var echo=0
    for path in [METEOR,AURORA,BOTH]:
        var hero=Growth.new()
        build(hero,path)
        for type in ["stag","moth","owl","acorn","fox"]:
            for n in 4:
                for move in [0,1,2,6,7,10,11]:
                    for ward in 6:
                        var r=Rules.new()
                        var data={"attributes":hero.sheet(),"elite":type=="moth","owl":type=="owl",
                            "roll_seed":200+outcomes,"kit":{"level":4,"slots":["amber","cinder"],"fed":true}}
                        if type in ["fox","acorn"]:data.wild=type
                        r.configure(data)
                        r.shield=mini(ward,r.armor)
                        r.bp=5
                        r.charging=type=="owl"
                        r.cycles=ward%3
                        for j in n:check(r.reserve(),"boost")
                        var available=(move!=10 or 5 in path) and (move!=11 or 11 in path)
                        if not available:
                            check(r.reason(move)!="" and not r.begin(move),"locked")
                            continue
                        var forecast=r.forecast(move)
                        check(forecast==r.forecast(move),"stable forecast")
                        var hp=r.stag_hp
                        var mp=r.mp
                        var cost=r.cost(move)
                        if move==0 and r.echo_ready:echo+=1
                        check(r.begin(move) and r.mp==mp-cost,"skill cost")
                        var hits=0
                        while r.pending:
                            var receipt=r.strike()
                            if move==10 and not hits:check(receipt.chip>=1,"pierces")
                            hits+=1
                        check(r.action_damage==forecast.total and r.stag_hp==hp-forecast.total,"damage "+str([type,move,ward,n]))
                        check(forecast.cracks==(r.breaks>0) and hits==forecast.hits,"shield / count")
                        outcomes+=1
    check(echo>=20 and echo<75,"echo opportunity "+str(echo))
    var walker=Growth.new()
    build(walker,[12,13,14,15,16,17])
    var r=Rules.new()
    r.configure({"attributes":walker.sheet(),"hp":1})
    for i in 2:
        r.hp=1
        r.begin(0)
        r.strike()
        r.respond()
        if not i:
            check(r.rekindled and r.hp==143 and r.next_turn(),"rekindle once")
        else:check(not r.rekindled and r.hp==0 and r.state=="defeat","not invincible")
    var lamp=Growth.new()
    build(lamp,AURORA)
    r=Rules.new()
    r.configure({"attributes":lamp.sheet(),"owl":true,"kit":{"level":3}})
    r.charging=true
    r.cycles=2
    check(r.cost(11)==16 and r.menu()==[7,8,11],"discount and menu")
    check(r.begin(11),"cast")
    for i in 3:r.strike()
    check(r.known==[true,true,true] and r.interruptions==1 and r.shield==1,"cross-element chime")
    check(r.respond().kind=="mute" and r.seared==48 and r.burn==1,"damage over time")
    r.next_turn()
    check(r.mp==106,"start turn regen")
    r.stag_hp=26
    r.begin(8)
    r.strike()
    r.respond()
    check(r.stag_hp==0 and r.state=="victory" and r.burn==0 and r.reflected==26 and r.seared==0,"guard kills before burn")
    r=Rules.new()
    r.configure({"attributes":lamp.sheet()})
    r.hp-=200
    r.stag_hp=32
    r.burn=1
    r.begin(3)
    r.strike()
    r.respond()
    check(r.state=="victory" and r.seared==32 and r.burn==0,"burn kill")
    print("SKILLS ",outcomes," direct previews, ",echo," extra-hit rolls")

func spectacle():
    game.fresh()
    build(game.hero,BOTH)
    game.kit.light=4
    game.kit.gear=["moon","amber"]
    game.kit.slots=game.kit.gear.duplicate()
    game.rest()
    game.encounter="owl"
    await load_at(travel.ARENA)
    await frames(86)
    materials(current_scene)
    var r=current_scene.rules
    var h=current_scene.hud
    await key(KEY_L)
    await key(KEY_UP)
    await frames(14)
    if not check(h.lamp_menu and h.entry(h.selection)==r.AURORA and h.selection==3,"four spells"):return
    await shot("spells")
    var preview=r.forecast(r.AURORA)
    await click(1037,322)
    if not check(await wait_for(func():return current_scene.event=="starburst" and r.pending==0,240),"aurora animation"):return
    await frames(4)
    await shot("starburst")
    await wait_turn()
    check(r.action_damage==preview.total and r.burn==1,"spell resolution")
    await key(KEY_9)
    if not check(await wait_for(func():return current_scene.event=="meteor",145),"meteor animation"):return
    await frames(4)
    await shot("meteor")
    await wait_turn()
    check(r.burn==0,"burn clears")
    game.fresh()
    build(game.hero,[6,7,9,10,11])
    game.rest()
    await load_at(travel.ARENA)
    await frames(32)
    await key(KEY_0)
    await wait_turn()
    check(current_scene.rules.skill==-1 and current_scene.rules.menu()==[11] and current_scene.rules.burn==1,"starburst without upgraded lantern")

func run():
    model()
    if not failed:await spectacle()
    done("SKILLS")
