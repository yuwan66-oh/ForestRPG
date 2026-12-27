extends "res://checks/seven_driver.gd"
## Rehydrate a literal pre-v7 camp and check paths that reject a transaction.
func height():
    var peak=0.
    await key(KEY_SPACE)
    for i in 56:
        await physics_frame
        peak=maxf(peak,field().here().y)
    check(actor.is_on_floor(),"jump landed")
    return peak

func run():
    var path="user://seven-v1-test.cfg"
    var previous=ConfigFile.new()
    var legacy={"place":"Main","x":.4,"y":0.,"z":3.65,"hp":83,"mp":17,
        "bag":{"bread":3,"dew":5},"flags":{"oath":true,"guardian":true,"cleared":true,"moth":true},
        "opened":["east","west"],"clock":1023.25,"medals":["verse"],"bells":{"Windward":268},
        "pin_place":"Tidevault","pin_id":"rune_w"}
    previous.set_value("adventure","version",1)
    previous.set_value("adventure","dawn",true)
    previous.set_value("adventure","best",{"normal":9,"hard":21})
    previous.set_value("adventure","camp",legacy)
    check(previous.save(path)==OK and game.read_trip(path),"v1 slot")
    game.resume_trip()
    await arrive("Main")
    bind_field()
    await frames(9)
    check(game.hp==83 and game.mp==17 and game.bag==legacy.bag and game.opened==legacy.opened,"old progress")
    check(game.best=={"normal":9,"hard":21} and game.best_laps==legacy.bells,"old records")
    check(game.pin_place=="Tidevault" and game.pin_id=="rune_w" and game.unlocked and game.has("cleared") and game.has("moth"),"pin + flags")
    var kit=game.kit
    check(kit.coins==42 and kit.stars==0 and kit.slots==["",""] and kit.light==1,"starter wallet")
    var pocket=kit.snapshot()
    check(not kit.set_slot(1,"boots"),"cannot wear what you do not own")
    for id in kit.GEAR.keys()+["light","other"]:kit.buy(id,game.bag)
    check(kit.snapshot()==pocket,"insufficient funds, no debits")
    check(not game.loot("east") and game.kit.coins==42,"opened before update")
    var base=await height()
    kit.award(1700,120)
    for id in kit.GEAR:kit.buy(id,game.bag)
    check(kit.gear.size()==8,"all gear")
    for i in 4:kit.buy("light",game.bag)
    check(kit.light==4 and kit.stars==101,"upgrade costs and cap")
    kit.set_slot(0,"boots")
    kit.set_slot(1,"prism")
    field().pulse.refresh()
    var raised=await height()
    check(absf(raised/base-1.12)<.013,"boot effect")
    await key(KEY_G)
    check(field().pulse.radius==9.4 and is_equal_approx(field().pulse.interval,1.8) and field().pulse.cooldown>1.7,"lens and strongest light")
    await frames(111)
    await key(KEY_G)
    check(field().pulse.activations==2,"short cooldown")
    print("Jump heights ",base," / ",raised)
    for item in ["bread","dew","feast"]:
        for i in 10:kit.buy(item,game.bag)
        var cost=kit.coins
        kit.buy(item,game.bag)
        check(cost==kit.coins and (kit.meals if item=="feast" else game.bag[item])==9,"purchase cap "+item)
    game.checkpoint()
    check(game.write_trip(path),"write v4")
    var current=ConfigFile.new()
    check(current.load(path)==OK and current.get_value("adventure","version")==4 and current.get_value("adventure","camp").has("world_z") and current.get_value("adventure","camp").growth.xp==game.hero.xp,"new schema")
    check(previous.load(path+".bak")==OK and previous.get_value("adventure","camp")==legacy,"v1 backup still intact")
    check(game.write_trip(path),"write twice with backup")
    check(game.read_trip(path) and game.saved.kit==kit.snapshot(),"new slot complete")
    var blank=game.Ledger.new()
    blank.load_saved({"stars":-83,"coins":1e8,"level":9,"gear":[1,"boots","boots","cheat"],"slots":["boots","boots"],"fish":{0:-2,1:4,12:4},"album":false})
    check(blank.slots==["boots",""] and blank.gear==["boots"] and blank.stars==0 and blank.coins==42 and blank.light==4 and blank.count_fish()==4,"sanitized kit")
    done("LEDGER")
