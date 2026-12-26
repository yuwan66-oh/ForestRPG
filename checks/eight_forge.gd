extends "res://checks/seven_driver.gd"
var sites
const Smith=preload("res://scripts/growth/smith.gd")
const Rules=preload("res://scripts/battle/rules.gd")

func transactions():
    var g=game.Growth.new()
    var kit=game.Ledger.new()
    var s=g.forge
    check(s.worn==[1,1] and s.made==[1,1] and not s.equip(0,2),"defaults")
    for k in 2:
        for t in range(2,6):
            var price=Smith.PRICE[k][t-1]
            var materials=Smith.RECIPE[k][t-1]
            var before=g.snapshot()
            kit.coins=price
            check(not s.forge(k,t,kit,g.stock) and before==g.snapshot() and kit.coins==price,"no ingredients")
            g.stock=materials.duplicate()
            kit.coins-=1
            before=g.snapshot()
            check(not s.forge(k,t,kit,g.stock) and before==g.snapshot() and kit.coins==price-1,"no money")
            kit.coins+=1
            check(not s.forge(k,t+1,kit,g.stock),"no skipping")
            check(s.forge(k,t,kit,g.stock) and kit.coins==0 and g.stock.is_empty(),"pay exactly")
            check(not s.forge(k,t,kit,g.stock) and s.worn[k]==t-1,"one payment")
            var target=g.sheet(k,t)
            var old=g.sheet()
            for id in (["power","magic"] if k==0 else ["hp","guard"]):check(target[id]>old[id],"stronger "+id)
            check(s.equip(k,t) and g.sheet()==target,"preview equals final")
    var upgraded=game.Growth.new()
    upgraded.restore(g.snapshot())
    check(upgraded.sheet()==g.sheet() and upgraded.forge.worn==[5,5],"serializable")
    var old=Rules.new()
    var r=Rules.new()
    r.configure({"attributes":g.sheet()})
    check(r.max_hp==434 and r.max_mp==75 and r.forecast(1).total==122 and r.forecast(7).total==186,"attributes stack")
    r.hp=203
    r.begin(1)
    r.strike()
    r.respond()
    check(r.regrew==20 and r.hp==207,"regen and armor")
    r.turn=3
    check(r.intent().damage==16 and old.intent().damage==26,"resist")
    s.restore({"worn":[5,-1],"made":[2,2]})
    check(s.made==[2,2] and s.worn==[2,1],"illegal equipment ignored")

func hinges():
    var kit=game.kit
    var hero=game.hero
    var f=field()
    var before=kit.coins
    var at=sites.SMITH
    await reset_to(at.x,at.z+1.77)
    await frames(48)
    check(f.nearby=="forge","smith approach "+f.nearby)
    await shot("forge_world")
    await key(KEY_E)
    if not check(f.mode=="forge" and f.wardrobe.available,"world forge"):return
    await key(KEY_ENTER)
    check(kit.coins==before and hero.forge.made[0]==1 and f.wardrobe.feedback=="素材不足","deficient")
    await shot("missing")
    await key(KEY_ESCAPE)
    Input.action_press("move_up")
    await frames(36)
    release()
    check(actor.position.z>at.z+.54,"forge collision")
    await reset_to(-2.,3.8)
    await key(KEY_F)
    check(not f.wardrobe.available,"remote")
    kit.coins=1720
    hero.grant(6800,{})
    for id in hero.MATERIALS:hero.stock[id]=6
    hero.stock.iron=19
    hero.stock.jade=2
    hero.stock.scale=2
    hero.stock.crown=2
    await key(KEY_DOWN)
    await key(KEY_E)
    check(kit.coins==1720 and hero.forge.made==[1,1],"no forging while away")
    await key(KEY_F)
    await reset_to(at.x,at.z+1.77)
    await key(KEY_F)
    var w=f.wardrobe
    for k in 2:
        await key(KEY_1+k)
        for t in range(2,6):
            var prev=hero.sheet()
            var coins=kit.coins
            var materials=hero.stock.duplicate()
            check(w.slot==k and w.tier==t,"tier")
            if k==0 and t==5:
                await frames(92)
                await shot("legend_recipe")
            if k:await click(977,559)
            else:await key(KEY_E)
            check(hero.forge.worn[k]==t and kit.coins==coins-Smith.PRICE[k][t-1],"equipped")
            check(hero.sheet().power>prev.power if k==0 else hero.sheet().guard>prev.guard,"stats")
            check(game.saved.growth.forge.worn==hero.forge.worn,"equipped in profile")
            for id in Smith.RECIPE[k][t-1]:
                check(hero.stock.get(id,0)==materials[id]-Smith.RECIPE[k][t-1][id],"correct debit")
            await frames(10)
            if t==5:await shot("forged_"+str(k))
            if t<5:await key(KEY_DOWN)
    await key(KEY_Z)
    await shot("materials")
    await key(KEY_Z)
    await key(KEY_UP)
    await frames(12)
    await shot("compare")
    await key(KEY_ESCAPE)
    game.rest()
    var path="user://gear8.cfg"
    game.checkpoint()
    check(game.write_trip(path) and game.read_trip(path),"written")
    game.resume_trip()
    await arrive("Main")
    bind_field()
    await frames(90)
    check(game.hero.forge.made==[5,5] and game.hero.forge.worn==[5,5] and actor.staff_tier==5,"saved")
    check(game.hp==game.HP and game.mp==game.MP,"expanded vitals")
    await shot("gold_wick")
    await reset_to(-2.,3.8)
    await key(KEY_F)
    await click(285,172)
    await click(997,568)
    check(game.hero.forge.worn==[1,5] and game.mp==game.MP,"remote gear and clamp")
    await click(285,495)
    await click(997,568)
    check(game.hero.forge.worn==[5,5] and game.mp<game.MP,"no free heal")
    await key(KEY_ESCAPE)

func veins():
    for area in Atlas.OUTDOORS:
        await zone(area)
        var deposits=field().foundry
        for i in 2:
            var p=sites.SOURCE[area][i]
            var id="ore_"+str(i)
            await reset_to(p.x+1.29,p.y+.37)
            await frames(14)
            if not check(field().nearby==id,"reachable "+area+id+" actual "+field().nearby):return
            if i==0:
                materials(current_scene)
                await shot("ore_"+area)
            else:await shot("ore_b_"+area)
            var before=game.hero.stock.get("iron",0)
            await key(KEY_E)
            var gain=3 if area=="Windward" else 2
            check(game.hero.stock.get("iron",0)==before+gain and not deposits.available(id),"harvest")
            var after=game.hero.stock.duplicate()
            deposits.harvest(id)
            check(game.hero.stock==after and game.saved.growth.seams.has(area+id),"cannot farm immediately")
        if area=="Harbor":
            await reset_to(-5.25,-1.84)
            await key(KEY_E)
            check(field().mode=="desk" and field().desk.scope=="buy","trader")
            await shot("dealer")
            await click(542,86)
            check(field().mode=="forge" and field().wardrobe.available,"trader forge")
            await key(KEY_F)
        if failed:return
    await zone("Main")
    check(not field().foundry.available("ore_0"),"mining timer across transition")
    game.clock+=sites.REGROW
    await frames(5)
    check(field().foundry.available("ore_0") and field().foundry.veins.ore_0[1].visible,"renew ore")
    await load_at(travel.ARENA)
    await frames(101)
    materials(current_scene)
    await shot("legend_stag")

func run():
    sites=load("res://scripts/growth/foundry.gd")
    game.fresh()
    transactions()
    await zone("Main")
    await hinges()
    if not failed:await veins()
    done("FORGE")
