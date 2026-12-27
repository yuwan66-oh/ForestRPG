extends "res://checks/eight_route.gd"
## Full keyboard/mouse journey from an empty profile. Fixtures are restricted to
## separate tests. This route never assigns a stat, item, actor or quest flag.
const SMITH=preload("res://scripts/growth/smith.gd")
const BEAST=preload("res://scripts/seven/bestiary.gd")
var milestones=[]
var extra_fights=[]
var forged=[]
var scans=[]
var paid=0
var budget={}
var checkpoint_count=0

func remember(tag):
    var h=game.hero
    var record={"event":tag,"frame":ticks,"xp":h.xp,"sheet":h.sheet(),"coins":game.kit.coins,"points":h.points(),"items":h.stock.duplicate(),"place":String(district().name)}
    print("ROUTE8 ",tag," ",record.place," Lv.",h.rank," xp ",h.xp," gear ",h.forge.worn," money ",record.coins," stock ",record.items)
    milestones.append(record)

func archive(tag):
    check(game.write_trip("user://route8_"+tag+".cfg"),"archive "+tag)
    checkpoint_count+=1

func pin(index):
    await key(KEY_K)
    if not check(field().mode=="hunts","hunt log"):return
    var pos=field().hunts.slot(index).get_center()
    var id=field().hunts.KEYS[index]
    await click(pos.x,pos.y)
    if game.pin_id=="": # same spot toggles the bookmark off
        await key(KEY_K)
        await click(pos.x,pos.y)
    check(game.pin_id==id and field().mode=="free","pin "+id)

func kill(index,first=false):
    if failed:return
    await pin(index)
    if failed:return
    var watch=index==2
    var f=field()
    var region=f.place
    var mob=f.sentinel if watch else f.roamers[index]
    var at=game.Atlas.STATIONS[region]
    if not mob.visible:
        await goto_xz(at.x-1.04,at.z+1.01)
        if failed:return
        await key(KEY_U)
        await frames(9)
    if not check(mob.visible,"monster restored"):return
    var target=book.location(region,game.pin_id)[2]
    var kind=mob.kind
    var home=target+(Vector3(1.99,0,1.13) if watch else Vector3(0,0,3.28))
    await goto_xz(home.x,home.z)
    if failed:return
    await frames(8)
    var initial=game.hero.xp
    var prior=game.hero.stock.get("prism",0)
    var expected=game.hero.sentinels.get(region,0)
    var enemy_id=mob.id
    if not check(mob.visible and mob.distance<=5.2,"meet "+enemy_id):return
    await ring()
    if failed:return
    await frames(12)
    if not check(mob.dazed>0.,"advantage"):return
    if watch:
        if not check(field().nearby=="watch","elite ready "+field().nearby):return
        await key(KEY_E)
    else:await run_line(mob.position,.003,true)
    await enter("BossArena")
    if failed:return
    var a=battle()
    var r=a.rules
    if not check(game.ambush and r.sentinel==watch and r.species==kind and r.rank==game.hero.rank,"foe "+kind):return
    if first:check(r.rank==1 and r.hp==220 and r.mp==60 and r.bp==2,"fresh Lv.1")
    var steps=[]
    if a.hud.speed<1.1:await key(KEY_F)
    for i in 32:
        if failed or r.state!="choose":break
        var move=Strategy.pick(r)
        steps.append(move)
        await command(move[0],move[1])
    if not check(r.state=="victory","win "+enemy_id):return
    check(initial==game.hero.threshold(20) or game.hero.xp>initial,"earned xp")
    if watch:
        check(game.hero.sentinels.get(region,0)==expected+1 and game.hero.stock.prism-prior==(1 if expected else 2),"guardian reward")
    if first:
        await frames(16)
        check(a.hud.has_receipt() and game.result.before.rank==1 and game.result.after.rank==2,"level receipt")
        await frames(95)
        check(a.hud.rang and game.hero.points()==1 and game.hp==236 and game.mp==63,"LEVEL UP and full restore")
        await shot("first_victory")
    extra_fights.append({"id":enemy_id,"foe":r.enemy,"rank":r.rank,"level":r.foe_rank,"commands":steps,"turn":r.turn,"xp":game.hero.xp-initial,"drops":game.result.items})
    remember("victory "+enemy_id)
    await key(KEY_ENTER)
    await enter(region)
    if failed:return
    check(not (field().sentinel if watch else field().roamers[index]).visible,"opponent sleeps")
    check(not game.celebration and not game.sentinel and not game.ambush,"encounter cleaned up")

func mine(index):
    if failed:return
    await pin(index+3)
    if failed:return
    var ore=game.pin_id
    var at=book.location(field().place,ore)[2]
    await goto_xz(at.x+1.16,at.z+.65)
    if failed:return
    var n=game.hero.stock.get("iron",0)
    if not check(field().nearby==ore,"reach vein "+str(actor.position)):return
    await key(KEY_E)
    check(game.hero.stock.iron>=n+2 and not field().foundry.available(ore),"harvest")
    scans.append(field().place+ore)
    remember("iron "+ore)

func smithy(parts):
    if failed:return
    await pin(5)
    if failed:return
    var at=game.Atlas.SMITH
    await goto_xz(at.x,at.z+1.77)
    if failed:return
    if not check(field().nearby=="forge","workstation"):return
    await key(KEY_E)
    if not check(field().mode=="forge" and field().wardrobe.available,"reachable forge"):return
    var hero=game.hero
    for k in parts:
        var coins=game.kit.coins
        var stock=hero.stock.duplicate()
        var level=hero.forge.made[k]+1
        var price=SMITH.PRICE[k][level-1]
        var bill=SMITH.RECIPE[k][level-1]
        await key(KEY_1+k)
        var w=field().wardrobe
        if not check(w.slot==k and w.tier==level,"automatic plan"):return
        if not check(hero.forge.issue(k,level,game.kit,hero.stock)=="","recipe affordable "+str(stock)):return
        var target=hero.sheet(k,level)
        await shot("plan_%d_%d"%[k,level])
        await key(KEY_E)
        if not check(hero.forge.worn[k]==level and hero.sheet()==target and game.kit.coins==coins-price,"made "+str(level)):return
        for item in bill:check(stock[item]==hero.stock.get(item,0)+bill[item],"spent "+item)
        for item in stock:
            if item not in bill:check(stock[item]==hero.stock[item],"preserve "+item)
        paid+=price
        forged.append([k,level])
        await frames(11)
        remember("forged "+SMITH.NAMES[k][level-1])
    await key(KEY_ESCAPE)

func light(nodes):
    if failed:return
    await key(KEY_T)
    if not check(field().mode=="talent","talents"):return
    var tree=field().talents
    for id in nodes:
        var p=tree.pos(id)
        var count=game.hero.points()
        await click(p.x,p.y)
        check(id in game.hero.nodes and game.hero.points()==count-tree.Stars.fee(id),"learn "+str(id))
        if failed:return
    await frames(16)
    remember("talent "+str(nodes))
    await shot("route_stars_"+str(nodes[0]))
    await key(KEY_T)

func respec():
    if failed:return
    var before=game.kit.coins
    await key(KEY_T)
    await key(KEY_Y)
    if not check(field().talents.confirm,"wash"):return
    await key(KEY_ENTER)
    check(game.hero.points()==game.hero.rank-1 and game.hero.nodes.is_empty() and game.kit.coins==before,"all points no cost")
    await key(KEY_ESCAPE)
    remember("reset at inn")

func early():
    if not check(game.hero.rank==1 and game.hero.xp==0 and not game.kit.defeated and game.hp==220,"blank growth"):return
    remember("departure")
    await kill(0,true)
    if failed:return
    await kill(1)
    if failed:return
    await mine(0)
    await smithy([1])
    if failed:return
    check(game.hero.rank==2 and game.hero.forge.worn==[1,2],"first armor")
    archive("start")
    var n=game.hero.rank
    await town_trip()
    if failed:return
    check(game.hero.rank>n and game.hero.wins==2,"exploration alone gains levels")
    remember("town exploration")
    await climb()
    if failed:return
    await tide_trip()
    if failed:return
    await glen_trip()
    if failed:return
    await homecoming()
    if failed:return
    await smithy([0])
    if failed:return
    archive("oak")
    await extension()
    if failed:return
    remember("sixty")
    archive("world")

func ember_ring():
    await goto_xz(-5.25,-1.96)
    if failed:return
    await key(KEY_E)
    if not check(field().mode=="desk","return to Elu"):return
    var desk=field().desk
    var index=desk.items.find("cinder")
    var p=desk.list_box(index).get_center()
    await click(p.x,p.y)
    await key(KEY_E)
    if not check("cinder" in game.kit.gear,"purchase cinder"):return
    await key(KEY_B)
    await key(KEY_1)
    await click(p.x,p.y)
    await key(KEY_E)
    check(game.kit.slots==["cinder","amber"],"ring + amber")
    await key(KEY_ESCAPE)

func graduate():
    if failed:return
    var g=game.hero
    if not check(book.percent()==100 and game.has("regatta") and game.has("warden"),"six zones done"):return
    budget={"cash":game.kit.coins,"rank":g.rank,"materials":g.stock.duplicate()}
    await light([12,13,15,16,17,14,0,6,7,8])
    if failed:return
    await smithy([0,1])
    if failed:return
    archive("traveler")
    await kill(2)
    if failed:return
    await kill(2)
    if failed:return
    for place in ["ForestTrail","Windward","Harbor","Tidevault","Ridge"]:
        await visit(place)
        if failed:return
        if place=="Harbor":await ember_ring()
        if failed:return
        await kill(2)
        if failed:return
    await visit("Main")
    if failed:return
    archive("sixcrowns")
    check(g.sentinels.size()==6 and g.sentinels.Main==2 and g.rank==20,"all guardians")
    await smithy([0,1,0,1])
    if failed:return
    if not check(g.forge.made==[5,5] and g.forge.worn==[5,5] and paid==735,"eight crafts"):return
    await key(KEY_F)
    await key(KEY_UP)
    var high=g.sheet()
    await key(KEY_E)
    check(g.forge.worn[0]==4 and high.power>g.sheet().power,"equip old staff")
    await key(KEY_DOWN)
    await key(KEY_E)
    check(high==g.sheet(),"re-equip legendary gear")
    await key(KEY_ESCAPE)
    await goto_xz(-8.54,-.31)
    if failed:return
    await threshold("door","HearthInn")
    if failed:return
    await respec()
    await light(Strategy.DUET)
    if failed:return
    await walk_to(-2.2,-.47)
    await chat("host")
    await walk_to(0,3.51)
    await threshold("leave","Main")
    if failed:return
    check(game.hp==game.HP and game.mp==game.MP and g.points()==0 and g.nodes==Strategy.DUET,"hybrid build")
    remember("dual")
    archive("legend")
    await key(KEY_Y)
    await key(KEY_E)
    if not check(game.pin_id=="zenith","west bridge pin"):return
    var door=book.location("Main",game.pin_id)[2]
    await goto_xz(door.x-.85,door.z+2.04)
    if failed:return
    await frames(51)
    if not check(field().nearby=="zenith","west bridge approach"):return
    await key(KEY_E)
    await key(KEY_E)
    if not check(field().tower.admit,"tower confirm"):return
    await key(KEY_E)
    await summit()
    if failed:return
    remember("summit")
    archive("ascended")
    await resume_end()

func resume_end():
    var kit=game.kit.snapshot()
    var data=game.hero.snapshot()
    var p=actor.position
    var hp=game.hp
    var mp=game.mp
    var flags=game.flags.duplicate()
    await key(KEY_TAB)
    await key(KEY_LEFT)
    await key(KEY_ENTER)
    await enter("Title")
    if failed:return
    await frames(26)
    if not check(game.read_trip("user://route8_ascended.cfg"),"read saved game"):return
    await key(KEY_ENTER)
    await enter("Main")
    if failed:return
    if not check(game.hero.snapshot()==data and game.kit.snapshot()==kit and game.hp==hp and game.mp==mp,"round trip hero, materials and equipment"):return
    check(game.flags==flags and game.title()=="星穹守灯人" and actor.position.distance_to(p)<.05,"final camp")
    await key(KEY_Y)
    await shot("journey_best")
    await key(KEY_Y)
    remember("resumed")

func run():
    cutoff=148000
    started_usec=Time.get_ticks_usec()
    await load_at(ProjectSettings.get_setting("application/run/main_scene"))
    if not check(current_scene.name=="Title" and score.testing and game.saved.is_empty(),"empty profile at title"):
        done("WAYFARER")
        return
    await frames(86)
    var rehearsal="after_world" in OS.get_cmdline_user_args()
    if rehearsal:
        check(game.read_trip("user://route8_world.cfg"),"rehearsal after 60 points")
        game.resume_trip()
        await enter("Main")
        paid=57
    else:
        await key(KEY_ENTER)
        await enter("Main")
        if not failed:await early()
    if not failed:await graduate()
    if not failed and not rehearsal:
        check(book.percent()==100 and book.ratio().y==60 and trophies.size()==60,"60 discoveries")
        check(checked==134 and near_misses.is_empty() and game.best_laps.size()==6,"134 jumps 6 courses")
        check(game.has("guardian") and game.unlocked and game.has("windrunner") and game.has("owl") and game.has("moth") and game.relay_open(),"story & relay")
        check(game.kit.casts.size()==4 and game.kit.catches.size()==10 and game.kit.guild==3,"ten catches")
        check(game.hero.wins==17 and fights.size()==8 and extra_fights.size()==9 and climbs.size()==4,"21 battles")
        check(forged.size()==8 and scans.size()==1 and game.hero.ascents==1 and game.hero.nodes==Strategy.DUET,"gear, ore, record and talents")
        if not failed:await walk_to_library()
        for id in Atlas.PATH.keys()+["Title","BossArena"]:check(visited.has(id),"places "+id)
    release()
    Input.action_release("sprint")
    if failed and current_scene:await shot("wayfarer_halt")
    var data={"events":itinerary,"milestones":milestones,"payments":paid,"forged":forged,"ticks":ticks,
        "distance_m":walked,"jumps":checked,"landings":trace,"misses":near_misses,"sites":trophies,"mines":scans,
        "legacy":fights,"new":extra_fights,"tower":climbs,"laps":game.best_laps,"gates":gates,"profile":game.hero.snapshot(),
        "title":game.title(),"archive_count":checkpoint_count,"visits":visited,"standard_materials":surface_count,
        "flags":game.flags,"album":game.kit.snapshot(),"six_zone_budget":budget,"percent":book.percent(),
        "rehearsal":rehearsal,"passed":not failed,"seconds":(Time.get_ticks_usec()-started_usec)*.000001}
    var path="rehearsed" if rehearsal else "wayfarer"
    var out=FileAccess.open("res://checks/eight/"+path+".json",FileAccess.WRITE)
    out.store_string(JSON.stringify(data,"  "))
    out.close()
    print("WAYFARER ",ticks," ticks, ",roundi(walked)," m, ",checked," jumps, ",trophies.size()," points, ",gates," scenes, ",fights.size()+extra_fights.size()+climbs.size()," fights")
    done("REHEARSAL" if rehearsal else "WAYFARER")
