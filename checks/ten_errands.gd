extends "res://checks/ten_driver.gd"
## No money, rare catches or medicine may vanish when backing out.
func run():
    game.fresh()
    await enter()
    var m=game.letters
    await converse("ten_paws",0,"paws")
    check(game.pin_id=="ten_soot0" and m.has("start0"),"thread")
    for i in 3:
        var id="ten_soot%d"%i
        await approach(id,Vector3(.61,0,.86),36)
        await shot(id)
        if field().nearby==id:
            await key(KEY_E)
            await finish_pages()
        check(m.count("soot",3)==i+1,"following the thread")
    if failed:
        done("ERRANDS")
        return
    await converse("ten_paws",0)
    await frames(22)
    check(m.has("done0") and m.companion==1,"cat companion")
    await stand("Main",Vector3(0,0,4.79))
    Input.action_press("move_down")
    await frames(50)
    release()
    await shot("coal")
    var cat=field().post.sites.passenger
    check(cat.visible and cat.position.distance_to(here())<2.6,"cat trail")
    await converse("ten_cook",0)
    check(game.pin_id=="ten_rod","fishing hint")
    game.kit.basket={8:1,9:3}
    check(m.ingredient(game.kit)==-1,"legend and ancient object protected")
    game.kit.basket[0]=2
    game.bag.bread=2
    await converse("ten_cook",2,"soup")
    check(game.kit.basket[0]==2 and game.bag.bread==2 and not m.has("done1"),"cancel")
    await converse("ten_cook",0)
    check(game.kit.basket[0]==1 and game.bag.bread==2 and game.kit.basket[8]==1 and game.kit.meals==2,"donate one")
    var old=game.hero.xp
    await converse("ten_cook",1)
    check(game.hero.xp==old and game.kit.meals==2,"one payment")
    await converse("ten_nurse",0)
    game.hero.stock.fur=2
    await converse("ten_nurse",1)
    check(game.hero.stock.fur==2 and not m.has("done5"),"fur cancel")
    await converse("ten_nurse",0)
    check(m.has("done5") and game.hero.stock.fur==0 and m.has("fleece"),"supply")
    await key(KEY_L)
    await key(KEY_A)
    await key(KEY_W)
    await key(KEY_E)
    check(m.companion==1 and not m.can_bring(3),"night ray locked")
    await key(KEY_W)
    await key(KEY_W)
    await key(KEY_E)
    check(not m.companion,"cat untether")
    await key(KEY_ENTER)
    await key(KEY_L)
    await frames(3)
    check(m.companion==1 and field().post.sites.partner==1,"cat back")
    check(game.write_trip("user://errands.cfg"),"save")
    var before=m.snapshot()
    await enter("Harbor")
    check(field().post.sites.passenger.visible,"same passenger across districts")
    game.fresh()
    check(game.read_trip("user://errands.cfg"),"read")
    game.resume_trip()
    await arrive("Overworld")
    check(game.letters.snapshot()==before and game.hero.stock.get("fur",0)==0 and game.kit.basket[0]==1,"no rollback")
    check(field().post.sites.partner==1,"cat follows after reload")
    done("ERRANDS")
