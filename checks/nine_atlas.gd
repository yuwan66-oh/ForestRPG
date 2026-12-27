extends "res://checks/nine_driver.gd"
const JOURNAL_SLOT="user://nine_world_atlas.cfg"
var chart_data=[]

func observe_travel():
    var count=0
    var brightest=0.
    while travel.busy and count<55:
        brightest=maxf(brightest,travel.gleam.modulate.a)
        check(travel.shade.modulate.a==0. and current_scene==world,"no cut during fast travel")
        await physics_frame
        count+=1
    check(not travel.busy and count<21 and brightest>.24,"golden warp in under .35 s")
    await frames(26)
    check(actor.is_physics_processing() and actor.is_on_floor() and field().mode=="free","controls restored")

func drag(p:Vector2,rel:Vector2):
    for down in [true,false]:
        var button=InputEventMouseButton.new()
        button.button_index=MOUSE_BUTTON_LEFT
        button.position=p if down else p+rel
        button.pressed=down
        Input.parse_input_event(button)
        if down:
            var motion=InputEventMouseMotion.new()
            motion.position=p+rel
            motion.relative=rel
            motion.button_mask=MOUSE_BUTTON_MASK_LEFT
            Input.parse_input_event(motion)
    await frames(40)

func atlas():
    var base=changes
    var black=travel.fades
    for id in Atlas.OUTDOORS:
        await stand(id,Atlas.STATIONS[id]+Vector3(-1.04,0,1.01))
        check(game.has("visit_"+id),"known region "+id)
    await stand("Main",Atlas.STATIONS.Main+Vector3(-1.04,0,1.01))
    for j in 6:
        var from=world.region
        var place=Atlas.OUTDOORS[(j+1)%6]
        var start=actor.position
        await key(KEY_H)
        var chart=field().chart
        check(chart.mode=="world" and chart.world_here().distance_to(start)<.0005,"true map position "+from)
        var at=chart.screen(start)
        var panels=[]
        for i in 6:
            var r=chart.island_rect(i)
            check(r.has_area() and not r.grow(16.).has_point(at),"unobstructed label "+str(i)+" from "+from)
            for rect in panels:check(not rect.intersects(r),"distinct labels")
            panels.append(r)
        if j==0:
            await shot("mainland")
            var p=chart.REGIONS.get_center()
            var initial=chart.ratio
            await click(p.x,p.y,MOUSE_BUTTON_WHEEL_UP)
            check(chart.ratio>initial and chart.ratio<chart.goal,"progressive wheel zoom")
            await frames(38)
            await key(KEY_EQUAL)
            await frames(36)
            check(absf(chart.ratio-1.5625)<.01,"keys and wheel combine")
            var center=chart.center
            await drag(p,Vector2(-95.,65.))
            check(chart.center.x>center.x and chart.center.y<center.y and chart.mode=="world","map drag")
            await shot("zoom")
            await key(KEY_MINUS)
            await frames(30)
            check(absf(chart.ratio-1.25)<.01,"keyboard zoom out")
            await key(KEY_HOME)
            check(chart.ratio==1. and chart.center==chart.MID,"whole continent")
            await key(KEY_H)
            check(chart.mode=="journal" and chart.PAPER_MAP.get_width()==792,"same sheet")
            await key(KEY_RIGHT)
            await frames(42)
            var site=chart.project(book.SITE[chart.area][chart.sequence[2]][2])
            await click(site.x,site.y)
            check(chart.row==2,"pick site on panned map")
            await shot("detail")
            await key(KEY_H)
        await key(KEY_R)
        check(chart.mode=="travel","R from "+from)
        await key(KEY_ESCAPE)
        await key(KEY_R)
        check(chart.mode=="travel" and field().extras.near_station(),"R in field")
        var t=chart.tab((j+1)%6).get_center()
        await click(t.x,t.y)
        check(chart.area==place,"pick road sign")
        if j==1:await shot("golden_route")
        await key(KEY_E)
        await observe_travel()
        if failed:return
        check(world.region==place and field().here().distance_to(Atlas.STATIONS[place])<1.7,"warped to "+place)
        check(game.saved.place==place and travel.warps==j+1,"saved travel")
        chart_data.append([from,place,at,travel.warps])
    check(changes==base and travel.fades==black and actor.rescues==0,"same resident scene")

func beacons():
    var roads=world.passes
    var before=game.kit.coins
    for i in 9:
        var item=roads.lights[i][0]
        var p=item+Vector3.RIGHT*1.23
        var id=Geo.region(p)
        p.y=world.terrain.altitude(p)
        await stand(id,p-Geo.HOME[id],18)
        check(await wait_for(func():return field().pulse.cooldown<=0.,202),"charge")
        check(roads.nearest==i and not roads.lit(i),"dark "+str(i))
        await key(KEY_G)
        await frames(14)
        check(roads.lit(i) and roads.count()==i+1,"light "+str(i))
        if i==1 or i==8:await shot("light_"+str(i))
    check(game.kit.coins-before==162 and book.ratio().y==60,"nine lamps separate from legacy progress")
    var funds=game.kit.coins
    await frames(212)
    await key(KEY_G)
    check(game.kit.coins==funds,"no duplicate payment")
    game.checkpoint()
    check(game.write_trip(JOURNAL_SLOT) and game.read_trip(JOURNAL_SLOT),"save in a pass")
    for i in 9:check(game.saved.flags.has("road_light_"+str(i)),"saved lamp "+str(i))

func run():
    game.fresh()
    await enter()
    await atlas()
    if not failed:await beacons()
    print("FAST ",chart_data.size()," lamps ",world.passes.count())
    save_report("atlas",chart_data)
    done("ATLAS")
