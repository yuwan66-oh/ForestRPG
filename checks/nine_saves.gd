extends "res://checks/nine_driver.gd"
## Real ConfigFiles and real title -> game restores. Only test-specific slots
## under user:// are touched. The runner also isolates APPDATA and LOCALAPPDATA.
const FILE="user://continental_cases.cfg"
var report=[]
var old_gear
var old_hero

func compare(p:Vector3,expected:Vector3,caption:String,tolerance=.025):
    check(p.distance_to(expected)<tolerance,caption+": "+str(p)+" / "+str(expected))

func seed_case(id:String,v:int,local:Vector3):
    var flags={"guardian":true,"cleared":true,"oath":true}
    if v>=2:flags.merge({"regatta":true,"toll_n":true,"cape":true,"chart_table":true,"moth":true,"orrery":true,"owl":true})
    var camp={"place":id,"x":local.x,"z":local.z,"hp":100,"mp":26,"bag":{"bread":3,"dew":2},"opened":["east"],
        "clock":409.375,"flags":flags,"pin_place":"Main","pin_id":"@0","bells":{"Main":201}}
    if v>=2:
        camp.y=local.y
        camp.kit=old_gear.snapshot()
    if v>=3:
        # A genuine v8 checkpoint already contains receipts for every paid
        # discovery, including bells and side quests.
        old_hero.discover(book,flags,camp.opened,camp.bells,old_gear,{})
        camp.growth=old_hero.snapshot()
    var config=ConfigFile.new()
    config.set_value("adventure","camp",camp)
    config.set_value("adventure","version",v)
    config.set_value("adventure","dawn",true)
    check(config.save(FILE)==OK,"old slot")
    return FileAccess.get_sha256(FILE)

func read_case(id:String,v:int,local:Vector3):
    var fingerprint=seed_case(id,v,local)
    if not check(game.read_trip(FILE),"read v"+str(v+5)+" "+id):return
    var g=game.saved.growth.duplicate(true)
    var actual=Geo.location(id,local)
    if id in Geo.HOME:
        compare(Vector3(game.saved.world_x,game.saved.world_y,game.saved.world_z),actual,"translated coordinate")
    else:check(not game.saved.has("world_x"),"interior stays local")
    check(game.read_trip(FILE) and game.saved.growth==g,"idempotent legacy growth")
    game.resume_trip()
    await arrive(id)
    if failed:return
    bind_field()
    await frames(8)
    check(actor.is_on_floor() and actor.can_act() and actor.rescues==0,"high or low ground")
    compare(actor.position,actual,id+" exact safe coordinates")
    check(game.hero.snapshot()==g and game.hero.xp>0,"level retained")
    if v==3:check(g==old_hero.snapshot() and game.hero.rank==17 and game.hero.forge.worn==[5,4],"talent / loadout intact")
    if v>=2:check(game.kit.snapshot()==old_gear.snapshot() and game.has("owl") and game.has("moth") and game.has("regatta"),"dual charms & progress")
    check(game.has("cleared") and game.unlocked and game.hp==100 and game.mp==26 and game.bag.bread==3 and game.best_laps.Main==201,"inherited inventory")
    check(game.pin_place=="Main" and game.pin_id=="@0","pin")
    game.checkpoint()
    check(game.write_trip(FILE) and game.read_trip(FILE),"write continental coordinates")
    var verify=ConfigFile.new()
    check(verify.load(FILE)==OK and verify.get_value("adventure","version")==4 and game.saved.growth==g,"no second reward")
    check(verify.load(FILE+".bak")==OK and FileAccess.get_sha256(FILE+".bak")==fingerprint,"immutable old backup")
    report.append([id,v+5,str(local),str(actual),str(actor.position),g.xp])
    print("v",v+5," ",id," ",local," -> ",actor.position," XP ",g.xp)
    if id=="Harbor" and v==3:await shot("resume_harbor")

func new_point():
    await enter()
    # On rolling terrain, beyond the extent of either old map.
    var p=Vector3(1.2,0.,34.1)
    p.y=world.terrain.altitude(p)
    var id=Geo.region(p)
    await stand(id,p-Geo.HOME[id],24)
    game.checkpoint()
    var original=actor.position
    check(absf(game.saved.z)>Atlas.EXTENT[id].y,"outside old rectangle")
    check(game.write_trip(FILE) and game.read_trip(FILE),"pass read")
    game.resume_trip()
    await arrive(id)
    bind_field()
    await frames(6)
    compare(actor.position,original,"slope restoration")
    var current=game.saved.duplicate(true)
    var config=ConfigFile.new()
    check(config.load(FILE)==OK,"valid reference")
    for error in [Vector3(900,0,0),Vector3(1,0,0),Vector3(0,1,0)]:
        var d=current.duplicate(true)
        d.world_x+=error.x
        d.world_y+=error.y
        config.set_value("adventure","camp",d)
        check(config.save(FILE+".broken")==OK and not game.read_trip(FILE+".broken") and game.saved==current,"reject stale coordinates")
    print("Inter-zone coordinates verified ",original)

func run():
    cutoff=17400
    old_hero=game.Growth.new()
    old_hero.xp=old_hero.threshold(17)+10
    old_hero.forge.made=[5,5]
    old_hero.forge.worn=[5,4]
    old_hero.stock={"jade":2,"prism":6}
    old_hero.sentinels={"Ridge":2,"Main":4}
    old_hero.wins=12
    for i in [0,1,3,6,8,12,14,15]:check(old_hero.study(i),"level 17 fixture")
    old_gear=game.Ledger.new()
    old_gear.light=4
    old_gear.gear=["moon","watch"]
    old_gear.slots=old_gear.gear.duplicate()
    old_gear.coins=914
    for v in [1,2,3]:
        for id in Atlas.OUTDOORS.slice(0,4 if v==1 else 6):
            var p=Atlas.STATIONS[id]+Vector3(-1.04,0,1.01)
            if v==3:p=Atlas.bell_landing(id,Atlas.BELLS[id][2]-1)
            await read_case(id,v,p)
            if failed:return done("SAVES")
    for id in ["HearthInn","Bakehouse","Watchroom","SnowInn"]:
        var fixture=load(Atlas.PATH[id]).instantiate()
        var p=fixture.get_node("Player").position
        fixture.free()
        await read_case(id,3,p)
        if failed:return done("SAVES")
    await new_point()
    for id in Atlas.OUTDOORS:
        # A return from the relay can save a local point near zero on the
        # eastern plateau. Neither the absolute nor local coordinate may drift.
        game.snapshot(id,Vector3(.11,.03125,-.75128))
        var exact=game.saved.duplicate(true)
        for i in 3:
            check(game.write_trip(FILE) and game.read_trip(FILE),"precision write "+id)
            check(exact==game.saved,"round-trip precision "+str([id,i]))
    save_report("saves",report)
    check(report.size()==20,"16 outdoor + 4 indoor save transfers")
    done("SAVES")
