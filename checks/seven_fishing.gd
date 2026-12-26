extends "res://checks/seven_driver.gd"

func angle(place,limit):
    var water=field().fishing
    var land=water.spot[0]
    if place in ["Main","Harbor","ForestTrail"]:
        await reset_to(land.x,{"Main":12.56,"Harbor":5.03,"ForestTrail":10.48}[place])
        await walk_to(land.x,land.z,false,228)
        check(actor.rescues==0 and actor.ground_kind=="timber","walk onto pier")
    else:await reset_to(land.x,land.z)
    await frames(27)
    await shot("shoal_"+place)
    if not check(field().nearby=="angling","approach "+place+" got "+field().nearby):return
    var count=game.kit.count_fish()
    var use_mouse=place=="Ridge"
    if place=="Harbor":
        await key(KEY_E)
        await frames(238)
        check(water.phase=="miss" and game.kit.count_fish()==count,"no early catch")
    for n in limit:
        if use_mouse:
            var p=field().hint_rect("angling").get_center()
            await click(p.x,p.y)
        else:await key(KEY_E)
        if not check(water.phase=="wait","start rod "+water.phase):return
        check(not actor.is_physics_processing(),"locked feet")
        if not check(await wait_for(func():return water.phase=="bite",150),"bite"):return
        await frames(7)
        if n==0:await shot("bite_"+place)
        if use_mouse:await click(654,551)
        else:await key(KEY_E)
        for j in water.rarity+1:
            if not check(water.phase=="reel","hooked"):return
            if j==0 and n==0:
                await frames(13)
                await shot("reel_"+place)
            if not check(await wait_for(func():return absf(water.drift-water.zone_center)<.026,150),"catch meter"):return
            if use_mouse:await click(567,506)
            else:await key(KEY_E)
        if not check(water.phase=="land" and game.kit.count_fish()==count+n+1,"landed"):return
        check(is_equal_approx(cam.rotation_degrees.x,-29.),"angle")
        if n in [2,5]:check(water.rarity>=1+(1 if n==5 else 0),"guarantee")
        await frames(24)
        if n==limit-1:await shot("catch_"+place)
    await key(KEY_ESCAPE)
    check(field().mode=="free" and actor.is_physics_processing(),"close rod")
    print("Fish ",place," ",game.kit.catches)

func vendor():
    var kit=game.kit
    await reset_to(-5.25,-1.96)
    await frames(22)
    await shot("vendor")
    if not check(field().nearby=="seven_trader","vendor location"):return
    await key(KEY_E)
    if not check(field().mode=="desk","vendor open"):return
    var desk=field().desk
    var before=kit.coins
    await shot("shop")
    await click(486,158)
    if not check(desk.page=="sell","mouse sell"):return
    var id=desk.items[desk.row]
    var quantity=kit.basket[id]
    await click(879,576)
    check(kit.basket[id]==quantity-1 and kit.coins==before+kit.FISH[id][2],"sale")
    await shot("sale")
    for i in 10:
        desk.pick(i)
        desk.activate(true)
    check(kit.count_fish()==0,"sell stacks")
    var paid=kit.coins
    check(kit.sell(id,true)==0 and kit.coins==paid,"do not sell twice")
    await key(KEY_A)
    await key(KEY_E)
    check(game.bag.bread==1,"purchased bread")
    await key(KEY_A)
    await key(KEY_E)
    await key(KEY_E)
    check(kit.gear==["boots"] and kit.coins==paid-69,"buy once")
    await key(KEY_DOWN)
    await key(KEY_ENTER)
    await key(KEY_LEFT)
    await shot("book")
    await key(KEY_LEFT)
    if not check(desk.page=="gear","open gear"):return
    await key(KEY_E)
    await click(1027,278)
    await click(266,271)
    await click(901,572)
    if not check(kit.slots==["boots","moon"],"two slots "+str(kit.slots)):return
    await shot("equipped")
    await key(KEY_1)
    await key(KEY_E)
    check(kit.slots==["moon","boots"],"swap")
    await key(KEY_E)
    check(kit.slots==["","boots"],"remove")
    await key(KEY_E)
    await key(KEY_A)
    await key(KEY_ENTER)
    check(kit.light==2,"forge")
    await shot("forge")
    await key(KEY_ESCAPE)
    await key(KEY_TAB)
    await shot("bag")
    await click(290,529)
    check(desk.visible and desk.page=="gear","pack link")
    await key(KEY_J)
    await key(KEY_ENTER)
    check(field().chart.visible,"album to map")
    await shot("atlas_link")
    await click(737,632)
    check(desk.visible and desk.page=="book","map to album")
    await key(KEY_ESCAPE)
    var record=kit.snapshot()
    game.checkpoint()
    var path="user://seven-fishing-test.cfg"
    check(game.write_trip(path),"save")
    game.fresh()
    game.saved.clear()
    check(game.read_trip(path),"reload")
    game.resume_trip()
    await arrive("Harbor")
    bind_field()
    if game.kit.snapshot()!=record:print(record," -> ",game.kit.snapshot())
    check(game.kit.snapshot()==record,"restored all equipment, album, meals and funds")
    check(game.kit.catches.size()==10,"album full after selling")
    await key(KEY_J)
    await key(KEY_UP)
    await frames(11)
    await shot("collection")
    await key(KEY_J)
    check(field().mode=="free","journaling done")

func run():
    game.fresh()
    await zone("Harbor")
    await reset_to(.18,8.86)
    await chat("seven_fisher","lesson")
    check(game.kit.guild==1,"quest begun")
    for place in ["Harbor","Main","ForestTrail","Ridge"]:
        if place!="Harbor":await zone(place)
        await angle(place,6 if not rendered else (3 if place=="Ridge" else 1))
        if failed:
            done("ANGLING")
            return
        if place=="ForestTrail":
            await reset_to(3,-2.34)
            await key(KEY_Q)
            var stock=game.kit.count_fish()
            await key(KEY_E)
            check(game.kit.meals>0 and game.kit.count_fish()==stock-1,"camp supper")
            game.hp=121
            await shot("cooking")
            await key(KEY_X)
            check(game.hp==game.HP and game.kit.fed,"field meal")
            await key(KEY_ESCAPE)
        if place=="Ridge":
            await reset_to(10,6.93)
            var old=actor.rescues
            Input.action_press("move_up")
            await frames(31)
            release()
            await frames(67)
            check(actor.rescues==old+1 and actor.is_on_floor() and not actor.recovering,"ice hole rescue "+str(actor.position))
            await shot("ice_rescue")
        materials(current_scene)
    # Render run accelerates repeat casts only. The headless run plays every cast.
    if rendered:
        for place in game.kit.SPOTS:
            while game.kit.casts[place]<6:game.kit.land_fish(place,.85)
    await zone("Harbor")
    await reset_to(.28,8.35)
    await chat("seven_fisher")
    await chat("seven_fisher","reunion")
    check(game.kit.guild==3 and game.kit.catches.size()==10,"complete story")
    var old=game.kit.coins
    await chat("seven_fisher")
    check(game.kit.coins==old,"no duplicate quest award")
    check(not game.kit.cook(9),"relic not edible")
    await vendor()
    done("ANGLING")
