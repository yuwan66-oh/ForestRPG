extends "res://checks/ten_ray.gd"
## Offline shot list. Visits are staged between shots only. Every visible
## frame and sound comes from the real scenes, input actions and score buses.
## The unseeded game from title through final save is ten_journey.gd.
var cuts=[]
var start_tick=0
var duration=0
var tape

func begin():
    start_tick=ticks

func keep(label):
    var length=ticks-start_tick
    duration+=length
    cuts.append([label,start_tick,ticks])
    print("CUT ",label," ",start_tick," ",ticks," (",length,")")
    check(length>=60,"shot time "+label)

func release_score():
    if game.letters.companion:game.letters.companion=0
    game.checkpoint()

func introduction():
    await load_at(ProjectSettings.get_setting("application/run/main_scene"))
    await frames(48)
    begin()
    await frames(203)
    keep("title")
    await key(KEY_ENTER)
    await arrive("Main")
    if failed:return
    world=current_scene
    bind_field()
    tape=game.letters
    await frames(96)
    begin()
    aim(Vector2(-.88,.47))
    await frames(63)
    release()
    await frames(23)
    if not check(field().nearby=="ten_scribe","approach by the fountain"):return
    await key(KEY_E)
    await frames(166)
    keep("letter")
    await finish_pages()
    begin()
    await frames(112)
    await key(KEY_1)
    await frames(29)
    keep("pledge")
    tape.grant(game,"start0")
    tape.grant(game,"done0")
    tape.companion=1
    await stand("Main",Vector3(.13,0,7.41),53)
    begin()
    aim(Vector2.DOWN)
    Input.action_press("sprint")
    await frames(145)
    release()
    Input.action_release("sprint")
    await frames(27)
    keep("companion")

func stories():
    await approach("ten_boat",Vector3(.65,0,1.13),94)
    if failed:return
    begin()
    await frames(18)
    await key(KEY_E)
    await frames(168)
    keep("quay")
    await finish_pages()
    await key(KEY_1)
    await frames(52)
    await converse("ten_paws",0)
    if failed:return
    var table=field().post.duel
    await key(KEY_ENTER)
    if not check(await wait_for(func():return table.g.side==0,112),"chess"):return
    begin()
    # Let the player see the hint and its actual footprint. Cut to the next
    # chamber before the fourth move so the answer stays with the viewer.
    for n in 3:
        await frames(9)
        await key(KEY_H)
        await frames(11)
        await key(KEY_E)
        if not check(await wait_for(func():return table.g.side==0,122),"reply"):return
        if not check(table.g.history.size()==3+n*2,"a stamp and its reply"):return
    await frames(11)
    keep("chess")
    await key(KEY_ESCAPE)
    await frames(5)
    if field().mode=="lamps":await key(KEY_ENTER)
    if field().mode=="lamps":await key(KEY_ESCAPE)
    check(field().mode=="free","board closed")

func chambers():
    await stand("ForestTrail",Roads.DEST.ten_lyre[2]+Vector3(.97,0,1.4),147)
    begin()
    await frames(19)
    await key(KEY_G)
    await frames(93)
    await key(KEY_E)
    var chamber=field().post.puzzle
    if not check(chamber and await wait_for(func():return not chamber.listening,290),"listen"):return
    for k in [0,2,1]:
        await key(KEY_1+k)
        await frames(28)
    await frames(39)
    keep("rain")
    await key(KEY_ESCAPE)
    release_score()
    await stand("Windward",Roads.DEST.ten_kite[2]+Vector3(1.64,0,.55),205)
    begin()
    await key(KEY_G)
    await frames(42)
    for pos in field().post.sites.PAD:
        if not check(await jump_to(pos),"deck"):return
    await frames(50)
    keep("skiffs")
    await stand("Tidevault",Roads.DEST.ten_lens[2]+Vector3(.97,0,1.4),128)
    begin()
    await frames(18)
    await key(KEY_G)
    await frames(57)
    await key(KEY_E)
    chamber=field().post.puzzle
    if not check(chamber and chamber.visible and not chamber.music,"moonlight"):return
    for k in [0,2,4,5]:
        await frames(12)
        await key(KEY_1+k)
    if not check(chamber.solved,"moon well illuminated"):return
    await frames(14)
    keep("mirrors")
    await key(KEY_E)

func stack():
    for i in 12:tape.grant(game,"mail%d"%i)
    for flag in ["library","rainpage","tollpage"]:tape.grant(game,flag)
    await approach("ten_folio",Vector3(.34,0,1.69),84)
    if failed:return
    await key(KEY_E)
    await finish_pages()
    await key(KEY_1)
    await arrive("Archive")
    if failed:return
    world=current_scene
    bind_field()
    await frames(57)
    await key(KEY_V)
    await frames(98)
    begin()
    await frames(92)
    await key(KEY_V)
    await frames(42)
    await walk_to(0.,1.98,false,205)
    if failed:return
    for pos in world.MID:
        if not check(await jump_to(pos),"library"):return
    await frames(49)
    keep("archive")
    await walk_to(0.,6.11,false,320)
    if not check(field().nearby=="ten_exit","library exit"):return
    await key(KEY_E)
    await arrive("Main")
    if failed:return
    world=current_scene
    bind_field()
    await frames(9)

func flight():
    for id in ["letter","boat","seal0","seal1","seal2","bell"]:tape.grant(game,id)
    game.hero.xp=game.hero.threshold(12)
    game.kit.meals=2
    game.rest()
    await board()
    if failed:return
    begin()
    await frames(86)
    await take(KEY_1)
    keep("flight")
    await take(KEY_3)
    await take(KEY_1)
    if not check(r.seals==2 and r.charging,"storm warning"):return
    begin()
    await frames(39)
    await take(KEY_2)
    if not check(r.breaks==1 and r.bp==5,"burst"):return
    await frames(32)
    await take(KEY_Q)
    await frames(33)
    keep("meteor")
    for i in 16:
        if failed or r.state!="choose":break
        if r.hp<128 and r.meals>0:await take(KEY_X)
        elif r.hp<104 and r.mp>=10:await take(KEY_4,1)
        elif r.shield==0 and r.bp==5:await take(KEY_Q)
        elif r.shield==0 and r.mp>=12:await take(KEY_3,mini(3,r.bp))
        elif r.mp>=r.cost(r.sign_element()):await take(KEY_1+r.sign_element())
        else:await take(KEY_1)
    if not check(r.state=="victory" and tape.has("nightwatch"),"carried the mail"):return
    await frames(56)
    await key(KEY_R)
    await arrive("Ridge")
    if failed:return
    world=current_scene
    bind_field()
    await frames(34)
    tape.companion=3
    await approach("ten_scribe",Vector3(1.05,0,1.24),160)
    if failed:return
    await key(KEY_E)
    await finish_pages()
    await key(KEY_2)
    await finish_pages()
    await key(KEY_1)
    await finish_pages()
    if not check(tape.has("public"),"letters for everyone"):return
    begin()
    await frames(49)
    aim(Vector2.DOWN)
    await frames(80)
    release()
    await frames(42)
    keep("birds")

func ensemble():
    for i in 6:
        tape.grant(game,"air%d"%i)
        tape.grant(game,"part%d"%i)
    tape.grant(game,"encore")
    release_score()
    await approach("ten_stage",Vector3(.64,0,1.13),146)
    if failed:return
    # Show where to begin the concert, then let the real conversation
    # introduce the six players. The offline score can be mixed by hand.
    begin()
    await frames(43)
    await key(KEY_E)
    await frames(99)
    if not check(field().mode=="talk","music stand"):return
    keep("parts")
    await finish_pages()
    await key(KEY_1)
    await frames(66)
    if not check(field().mode=="concert" and score.players.mask==63,"all performers"):return
    begin()
    await frames(132)
    await key(KEY_V)
    await frames(327)
    keep("music")
    await key(KEY_ESCAPE)

func run():
    cutoff=26000
    await introduction()
    if not failed:await stories()
    if not failed:await chambers()
    if not failed:await stack()
    if not failed:await flight()
    if not failed:await ensemble()
    if not failed:
        print("Screen time ",duration," frames, ",duration/60.," seconds")
        save_report("reel",{"cuts":cuts,"frames":duration})
        check(duration>=3600 and duration<=5400,"length")
    await frames(10)
    done("TRAILER")
