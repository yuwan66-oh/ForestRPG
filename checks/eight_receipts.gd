extends "res://checks/seven_duel.gd"
## Supplement the natural campaigns with deliberately nearly full wallets,
## stacks and bags. Also play a complete merchant victory into its return toast.
const Combat=preload("res://scripts/battle/rules.gd")

func funds():
    var purse=game.Ledger.new()
    var cases=0
    for room in [0,1,44,45,46,89,90,91,194,999999]:
        for stars in [0,1,2,3,4,5,6,7,8,99999]:
            for count in [0,1,2,3,5,6,7,99,99999]:
                purse.coins=999999-room
                purse.stars=99999-stars
                purse.drops=count
                var n=0
                while 3*(n+1)<=count and 45*(n+1)<=room and 3*(n+1)<=stars:n+=1
                var change=purse.exchange_stamps()
                check(change=={"stamps":n*3,"coins":n*45,"stars":n*3},"redeem only whole bundles")
                check(purse.drops==count-3*n and purse.coins==999999-room+n*45 and purse.stars==99999-stars+n*3,"wallet balance")
                check(purse.exchange_stamps().stamps==0,"repeated visit")
                cases+=1
    check(cases==900,"exchange grid")
    purse.stars=99998
    check(purse.land_fish("Main",.9).stars==1 and purse.land_fish("Harbor",.87).stars==0,"actual fishing income")
    print("Wallet combinations ",cases)

func controlled_win(foe:String,free:int):
    game.fresh()
    game.hero.grant(1000,{})
    check(game.hero.study(12) and game.hero.study(13),"merchant prerequisites")
    game.rest()
    game.encounter=foe
    var slots=mini(9,free)
    game.bag.dew=9-slots
    game.kit.coins=999999-free
    game.kit.stars=99999-free
    game.kit.drops=99999-free
    game.wild_region="Main"
    var battle=Combat.new()
    battle.configure(game.begin_battle())
    var next=mini(free,2 if foe=="moth" else 1)
    game.victory(battle)
    var r=game.result
    var gold=mini(free,{"owl":194,"moth":140,"spirit":28,"acorn":31}[foe])
    var stars=mini(free,{"owl":12,"moth":8,"spirit":2,"acorn":3}[foe])
    check(r.coins==gold and r.stars==stars and game.kit.coins==999999-free+gold and game.kit.stars==99999-free+stars,"currency caps "+foe+" "+str(free))
    if foe=="owl":
        check(("林币 +%d    星辉 +%d"%[gold,stars]) in game.warm_reward,"owl limited wallet")
    elif foe=="acorn":
        var msg="巡游印记 +1" if free else "巡游印记已满"
        check(game.kit.drops==99999-free+next and msg==r.pocket and msg in game.warm_reward,"actual stamps")
    else:
        var msg="星露草 +%d"%next if next else "星露草已满"
        check(game.bag.dew==9-slots+next and msg==r.pocket and msg in game.warm_reward,"actual herbs")
    var settled=game.saved.duplicate(true)
    game.victory(battle)
    check(settled==game.saved and game.hero.snapshot()==settled.growth,"single settlement")

func storage():
    game.fresh()
    game.kit.award(999955,99999)
    game.bag.dew=8
    game.kit.drops=5
    game.hero.stock={"shell":99999,"iron":99999}
    await zone("Main")
    await frames(88)
    await reset_to(-5.93,1.)
    check(field().nearby=="west","west chest")
    await key(KEY_E)
    if not check(field().mode=="talk","chest interaction"):return
    check(game.bag.dew==9 and game.kit.coins==999999 and game.kit.stars==99999,"one available slot")
    var note=field().pages.front()
    check("星露草」× 1" in note and "林币 +2，星辉 +0" in note,"chest text "+note)
    await frames(84)
    await shot("last_slot")
    await skip_chat()
    check(not game.loot("west"),"no repeat chest")
    await reset_to(4.6,3.56)
    await key(KEY_E)
    check(field().mode=="talk" and field().chosen=="notice","board")
    if failed:return
    check(game.kit.drops==5 and "余下的巡游印记" in field().pages[1],"full wallet retains stamps")
    await skip_chat()
    game.kit.award(-45,-3)
    await key(KEY_E)
    check(game.kit.drops==2 and game.kit.coins==999999 and game.kit.stars==99999,"exchange once there is room")
    await skip_chat()
    var p=Atlas.VEINS.Main[0]
    await reset_to(p.x+1.29,p.y+.37)
    await frames(14)
    await key(KEY_E)
    var mine=field().foundry
    check(mine.available("ore_0") and game.hero.seams.is_empty() and "已满" in field().toast,"full storage keeps the ore")
    await frames(27)
    await shot("stock_full")
    game.hero.stock.iron-=1
    await key(KEY_E)
    check(game.hero.stock.iron==99999 and not mine.available("ore_0"),"one slot consumes vein")
    check("星铁矿石 ×1" in field().toast and not "硬壳" in field().toast,"ore cap")
    await frames(28)
    await shot("one_iron")
    check(game.saved.growth.stock==game.hero.stock and game.saved.kit.drops==2,"saved")
    materials(current_scene)

func first_toll():
    game.fresh()
    game.hero.grant(5000,{})
    game.hero.forge.made=[4,4]
    game.hero.forge.worn=[4,4]
    check(game.hero.study(12) and game.hero.study(13),"merchant")
    game.kit.light=4
    game.rest()
    for mark in ["melt","toll_w","toll_e","toll_n"]:game.mark(mark)
    await zone("Ridge")
    await reset_to(.04,-22.87,5.76)
    await frames(48)
    if not check(field().nearby=="owl","summit"):return
    await key(KEY_E)
    await arrive("BossArena")
    if failed:return
    var gold=game.kit.coins
    var stars=game.kit.stars
    await win_fight()
    if failed:return
    var note=game.warm_reward
    check(game.result.coins==194 and game.kit.coins==gold+194 and game.kit.stars==stars+12,"real first win with LUCK")
    check("林币 +194    星辉 +12" in note and "星钟徽章" in note,"return hint "+note)
    await frames(86)
    await shot("pouch")
    await key(KEY_R)
    await arrive("Ridge")
    bind_field()
    await frames(32)
    check(field().toast==note and field().toast_area().size.x<1200.,"field agrees with receipt")
    var pending=field().rewards
    check(pending.receipt.end<game.hero.xp and pending.receipt.gain==151,"deferred exploration credit")
    var actual=pending.field_progress()
    check(actual==game.Growth.meter(game.hero.xp) and actual.lv==18 and actual.value==25 and game.hero.points()==15,"no stale rank after a two-level jump")
    print("Clock reward deferred, current level ",actual.lv," ",actual.label)
    check(game.saved.kit.coins==gold+194 and game.warm_reward.is_empty(),"persisted")
    await shot("chime")
    materials(current_scene)
    print("Merchant chime ",note)
    await key(KEY_E)
    await arrive("BossArena")
    if failed:return
    await win_fight()
    check(game.result.coins==113 and game.result.stars==4 and game.kit.coins==gold+194+113,"rematch income")
    check("林币 +113    星辉 +4" in game.warm_reward and not "徽章" in game.warm_reward,"rematch hint")
    await key(KEY_R)
    await arrive("Ridge")
    bind_field()
    await frames(32)
    await shot("chime_again")
    print("Encore ",field().toast)

func run():
    funds()
    for foe in ["acorn","spirit","moth","owl"]:
        for space in [0,1,2,3,15,100,200]:controlled_win(foe,space)
    if not failed:await storage()
    if not failed:await first_toll()
    done("RECEIPTS")
