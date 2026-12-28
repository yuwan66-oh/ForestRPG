extends "res://checks/ten_ensemble.gd"
## A real, fully ascended save from the exported ninth chapter. Read the
## fixture without changing it. Teleport only between independent probes.
## No rights, levelling, inventory, quest flags or combat wins are seeded.
var survey_book
const OLD_SHA="4eab2458e5a5c8ebb03127dd8347bfc5d1d8cc92be155db682b979413a9acb4d"
const RELOAD="user://veteran10.cfg"
var initial:={}
var tally:=[]
var combat_log:=[]
var source_path:=""

func recover(path):
    if not check(game.read_trip(path),"read QA fixture"):return
    var origin=game.saved
    var position=Vector3(origin.world_x,origin.world_y,origin.world_z)
    game.resume_trip()
    await arrive(origin.place)
    if failed:return
    world=current_scene
    bind_field()
    await frames(15)
    check(actor.is_on_floor() and actor.position.distance_to(position)<.08,"restored world position")

func compare_original(when:String):
    var growth=game.hero.snapshot()
    var possessions=game.kit.snapshot()
    check(game.hero.rank==20 and growth.xp==7391 and growth.forge.worn==[5,5],"old equipment "+when)
    check(growth.best_tower==[3,3,4,7] and game.has("zenith") and game.relay_open(),"unlocked endgame")
    for k in ["nodes","forge","best_tower","wins","ascents","receipts","sentinels","xp"]:
        check(growth[k]==initial.growth[k],"unchanged "+k+" at "+when)
    for k in ["gear","slots","level","fish","album","sizes","foes","places","guild"]:
        check(possessions[k]==initial.kit[k],"preserved "+k+" at "+when)
    for flag in initial.flags:check(game.has(flag),"old memory "+flag)
    check(game.best_laps==initial.bells and survey_book.ratio()==Vector2i(60,60),"six trails and all sites")
    check(FileAccess.get_sha256(source_path)==OLD_SHA,"read only")
    tally.append([when,game.letters.phase(),game.kit.coins,game.kit.stars,game.letters.count("part",6)])
    print("VETERAN STATE ",tally.back())

func checkpoints(tag:String):
    var snapshot=game.letters.snapshot()
    var pin=game.pin_id
    var purse=game.kit.snapshot()
    var pack_state=game.hero.snapshot()
    game.checkpoint()
    if not check(game.write_trip(RELOAD),"write "+tag):return
    game.fresh()
    await recover(RELOAD)
    if failed:return
    check(game.letters.snapshot()==snapshot and pin==game.pin_id,"mail and compass "+tag)
    check(purse==game.kit.snapshot() and pack_state==game.hero.snapshot(),"no double payment "+tag)
    compare_original(tag)

func collect_post():
    await converse("ten_scribe",1)
    await converse("ten_boat",2)
    if not check(game.pin_id=="ten_diver" and game.letters.has("promise"),"private start"):return
    for i in [2,0,1]:
        var coins=game.kit.coins
        await converse(Roads.WITNESS[i],0,"old_seal"+str(i))
        if failed:return
        check(game.letters.has("seal"+str(i)) and not game.letters.has("ask"+str(i)),"memory accepted")
        check(game.kit.coins==coins+38,"one stamp")
        await converse(Roads.WITNESS[i])
        check(game.kit.coins==coins+38,"second conversation pays nothing")
    if not check(game.pin_id=="ten_warden" and game.letters.phase()==3,"three direct seals"):return
    await checkpoints("seals")
    if failed:return
    for j in [5,8,11]:
        var key_id="ten_mail%d"%j
        var place=Roads.DEST[key_id]
        await stand(place[0],place[2]+Vector3(-.87,0,.89),22)
        if not check(await wait_for(func():return field().pulse.cooldown<=0.,240),"charge"):return
        await key(KEY_G)
        await frames(14)
        if not check(field().nearby==key_id,"seal in reach"):return
        await key(KEY_E)
        await finish_pages()
        check(game.letters.has("mail"+str(j)),"drift letter")
    for button in [KEY_L,KEY_A,KEY_E]:await key(button)
    await shot("old_ink")
    await key(KEY_L)
    check(game.letters.ink==0 and game.letters.count("mail",12)==3,"equipped dawn")
    await converse("ten_warden",0)
    await checkpoints("lantern")

func handover():
    await converse("ten_wing",0,"old_gate",Vector3(1.22,0,1.44))
    if failed:return
    await arrive("BossArena")
    if failed:return
    var rules=current_scene.rules
    if not check(rules.ray and rules.ink==0 and rules.bp==5,"old build and starting BP "+str([rules.ray,rules.ink,rules.bp])):return
    await shot("old_flight")
    for i in 12:
        if failed or rules.state!="choose":break
        if rules.shield==0 and rules.bp==5:await key(KEY_Q)
        else:await key(KEY_1+rules.sign_element())
        await wait_turn(800)
        combat_log.append([rules.turn,rules.hp,rules.stag_hp,rules.seals,rules.shield])
        if i==2:await shot("old_delivery")
    if not check(rules.state=="victory" and rules.seals>=3 and game.letters.has("nightwatch"),"delivery"):return
    check(game.letters.best==rules.turn,"postmark record")
    await key(KEY_R)
    await arrive("Ridge")
    if failed:return
    world=current_scene
    bind_field()
    await frames(21)
    for button in [KEY_L,KEY_A,KEY_W,KEY_E,KEY_L]:await key(button)
    check(game.letters.companion==3,"little night ray")
    await converse("ten_scribe",0,"old_decision")
    if failed:return
    if not check(field().post.choosing(),"confirmation"):return
    await key(KEY_1)
    await finish_pages("old_private")
    await frames(80)
    check(game.letters.phase()==6 and not game.letters.has("public"),"secret kept")
    check(field().post.sites.midnight.size()==3,"three paper birds")
    await checkpoints("private")
    if failed:return
    await frames(66)
    check(field().post.sites.midnight.size()==3 and field().post.sites.partner==3,"private ending after reload")
    await shot("old_home")

func visit_canvas(tag):
    var harbor=world.fields["Harbor"]
    if not check(game.has("sun_wall") and harbor.objects.has("sun_wall"),"v9 painting"):return
    var painting=harbor.objects.sun_wall
    await stand("Harbor",painting.pos+Vector3(.23,0,1.38),64)
    if not check(field().nearby=="sun_wall" and painting.node.is_visible_in_tree(),"painting in reach "+tag):return
    await shot(tag)
    await key(KEY_E)
    if not check(harbor.chosen=="sun_wall" and harbor.mode=="talk","wall remains readable "+tag):return
    await finish_pages(tag+"_story")
    if failed:return
    check(harbor.mode=="free" and painting.node.is_visible_in_tree(),"finish reading "+tag)

func afterword():
    # Collect the sounds in reverse order and play the six parts on the
    # same save. Restoring halfway must preserve both the music and the
    # ending. No quest marks are granted directly by this script.
    for i in [5,4,3,2,1,0]:
        await record_voice(i)
        if failed:return
        await see(i)
        if failed:return
        await finish_pages()
        if not check(field().post.choosing(),"arrangement completed"):return
        await key(KEY_2)
        await frames(40)
        check(game.letters.has("part%d"%i) and field().mode=="free","written part "+str(i))
        if i==3:await checkpoints("trio")
        if failed:return
    check(game.pin_id=="ten_stage","final invitation")
    await visit_canvas("old_canvas")
    if failed:return
    await stage()
    if failed:return
    await visit_canvas("restored")
    if failed:return
    await checkpoints("encore")
    if failed:return
    await key(KEY_L)
    await key(KEY_J)
    if not check(field().mode=="concert" and field().post.recital.mask==63,"replay after reload"):return
    await frames(42)
    check(field().objects.sun_wall.node.is_visible_in_tree(),"score alone does not hide the mural")
    await shot("old_score")
    await key(KEY_L)
    check(game.letters.has("encore") and game.letters.companion==3 and game.letters.ink==0,"all rewards survive")
    # Earned once, including both theatre visits. The level cap cannot
    # suppress money or stars, or let the same victory pay twice.
    var coins=12+35+3*38+3*18+45+207+180+6*36+180
    var stars=3+3+2+9+7+6+4
    check(game.kit.coins-initial.kit.coins==coins,"gold "+str(game.kit.coins))
    check(game.kit.stars-initial.kit.stars==stars,"stars "+str(game.kit.stars))

func run():
    cutoff=21000
    survey_book=load("res://scripts/overland/survey.gd")
    source_path=OS.get_environment("LANTERN_TEST_V9")
    if not check(score.testing and source_path.is_absolute_path() and FileAccess.file_exists(source_path)
            and FileAccess.get_sha256(source_path)==OLD_SHA,"use v9 route8_ascended fixture"):return done("VETERAN")
    if not check(game.read_trip(source_path) and not game.saved.has("letters"),"historic v9 save"):return done("VETERAN")
    initial=game.saved.duplicate(true)
    await recover(source_path)
    if failed:return done("VETERAN")
    compare_original("arrival")
    check(game.letters.phase()==0 and game.letters.marks.is_empty(),"unstarted letter")
    await shot("old_start")
    if not failed:await collect_post()
    if not failed:await handover()
    if not failed:await afterword()
    if not failed:
        save_report("veteran",{"sha":OLD_SHA,"progress":tally,"fight":combat_log,"items":game.letters.snapshot(),
            "main":game.hero.snapshot(),"percent":survey_book.percent(),"samples":notes,"ticks":ticks})
    done("VETERAN")
