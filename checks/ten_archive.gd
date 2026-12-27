extends "res://checks/ten_driver.gd"
## One complete climb including mid-puzzle and high-ledge saves. Only reaching
## the exterior test point uses a probe. Indoors the player never teleports.
var ledger="user://thebook.cfg"

func check_save(n:int,expected:Vector3):
    check(game.write_trip(ledger),"saved book")
    var state=game.letters.snapshot()
    game.fresh()
    check(game.read_trip(ledger),"read book")
    game.resume_trip()
    await arrive("Archive")
    if failed:return
    world=current_scene
    bind_field()
    await frames(12)
    check(game.letters.snapshot()==state and world.leaves.size()==n,"built pages")
    check(actor.is_on_floor() and here().distance_to(expected)<.155,"saved ledge "+str(here()))

func answer(k):
    await key(KEY_1+k)
    await finish_pages()

func run():
    cutoff=12000
    game.fresh()
    for i in 6:
        for kind in ["start","done","won"]:game.letters.grant(game,kind+str(i))
    for i in 12:game.letters.grant(game,"mail"+str(i))
    await enter()
    for k in [KEY_L,KEY_B]:await key(k)
    await shot("directions")
    await key(KEY_R)
    check(not travel.busy and field().mode=="letters","no early recall")
    await key(KEY_E)
    check(game.pin_id=="ten_folio","track")
    await approach("ten_folio",Vector3(.34,0,1.69))
    await key(KEY_G)
    await frames(49)
    await key(KEY_E)
    await finish_pages()
    await key(KEY_1)
    await arrive("Archive")
    if failed:return done("ARCHIVE")
    world=current_scene
    bind_field()
    await frames(82)
    check(world.books.size()==12 and world.leaves.size()==2 and not world.built,"twelve memories, two shelves")
    await shot("stacks")
    await walk_to(2.18,2.32)
    if not check(field().nearby=="ten_binder","binder in range"):return done("ARCHIVE")
    await key(KEY_E)
    await finish_pages("binder")
    await answer(0)
    check(game.letters.aurora and game.letters.has("lampgift"),"lamps prize")
    for j in 3:
        var x=[-4.89,4.89,0.][j]
        var z=5.39 if j<2 else 1.98
        if j:
            await walk_to(here().x,5.37,false,250)
            await walk_to(x,5.37,false,220)
        elif not j:await walk_to(1.,5.21)
        await walk_to(x,z,false,210)
        if failed:return done("ARCHIVE")
        var row=[world.WEST,world.EAST,world.MID][j]
        for index in 3:
            if not await jump_to(row[index],"stack"+str(j) if index==2 else ""):
                check(false,"blocked "+str(row[index]))
                return done("ARCHIVE")
        if not check(field().nearby==world.NODES[j],"page "+str([field().nearby,j])):return done("ARCHIVE")
        await key(KEY_E)
        await finish_pages(["rain_page","toll_page","puzzle"][j])
        if j==0:await check_save(2,row[2])
        if j==1:
            check(world.built,"raise the third staircase")
            await frames(53)
            await key(KEY_V)
            await frames(89)
            await shot("unfold")
            await key(KEY_V)
        if failed:return done("ARCHIVE")
    for i in 3:await answer(0)
    check(not game.letters.has("bound") and field().post.options[0][1]=="arc_again","try again")
    await answer(0)
    await answer(2)
    await answer(0)
    await answer(0)
    check(game.letters.has("bound") and checked==9,"book")
    await check_save(3,world.MID.back())
    if failed:return done("ARCHIVE")
    await frames(21)
    await shot("clock")
    await key(KEY_L)
    await key(KEY_B)
    await key(KEY_R)
    check(field().mode=="letters","no indoor recall")
    await key(KEY_C)
    check(not game.letters.aurora,"original wick")
    await key(KEY_C)
    check(game.letters.aurora and game.saved.letters.aurora,"custom wick")
    await key(KEY_L)
    await walk_to(0.,6.11,false,320)
    if not check(field().nearby=="ten_exit","normal exit"):return done("ARCHIVE")
    await key(KEY_E)
    await arrive("Main")
    if failed:return done("ARCHIVE")
    world=current_scene
    bind_field()
    await frames(12)
    check(here().distance_to(Roads.DEST.ten_folio[2])<2.03 and actor.is_on_floor(),"safe door")
    await stand("Harbor",Vector3(.07,0,2.96))
    var dark=travel.fades
    var n=changes
    await key(KEY_L)
    await key(KEY_B)
    await shot("bookmark")
    await key(KEY_R)
    await arrive("Main")
    await frames(17)
    check(here().distance_to(Roads.DEST.ten_scribe[2])<2. and actor.is_on_floor() and actor.can_act(),"home")
    check(travel.fades==dark and n==changes,"no black")
    await frames(94)
    await shot("starlight")
    save_report("book_progress",{"state":game.letters.snapshot(),"jumps":checked,"trace":trace})
    done("ARCHIVE")
