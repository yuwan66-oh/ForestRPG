extends "res://checks/ten_ensemble.gd"
## One continuous *save*. Start with the actual, unseeded ending from
## ten_journey. stand() is used between isolated outdoor probes. Matches,
## rewards, page puzzles, the nine landings and music use public inputs.
var prior=""
var signature=""
var receipts=[]
var boards=[]
var kept=[]
const SLOT="user://afterword.cfg"

func load_state(path):
    if not check(game.read_trip(path),"read journey"):return
    game.resume_trip()
    await arrive("Main")
    if failed:return
    world=current_scene
    bind_field()
    await frames(44)

func remember(label):
    var before=game.letters.snapshot()
    var kit=game.kit.snapshot()
    var growth=game.hero.snapshot()
    check(game.write_trip(SLOT),"save "+label)
    game.fresh()
    await load_state(SLOT)
    if failed:return
    if not check(game.letters.snapshot()==before and game.kit.snapshot()==kit and game.hero.snapshot()==growth,
        "same letters, kit and growth after "+label):return
    var m=game.letters
    for flag in kept:check(m.has(flag),"preserve "+flag)
    check(FileAccess.get_sha256(prior)==signature,"unchanged journey")
    receipts.append([label,m.marks.size(),m.count("won",6),m.count("part",6),game.hero.rank,game.kit.coins,game.kit.stars])
    print("Afterword ",receipts.back())

func tap(rect):
    var point=rect.get_center()
    await click(point.x,point.y)

func board_trip():
    for seat in [5,1,2,3,4,0]:
        await converse(Roads.SIDES[seat],0)
        if failed or not check(field().mode=="lamps","table "+str(seat)):return
        var t=field().post.duel
        if seat==5:
            await key(KEY_F)
            for i in [0,2,3,5,13,15]:await tap(t.stamp(i))
            check(t.hand==[1,5,13,15],"late deck with four different motifs")
            await key(KEY_F)
        else:await key(KEY_ENTER)
        var coins=game.kit.coins
        for attempt in 6:
            if attempt:await key(KEY_E)
            for j in 4:
                if not check(await wait_for(func():return t.g.side==0,148),"opponent first"):return
                var pick=t.g.choose(3 if not attempt else 6)
                await key(KEY_1+pick.x)
                await tap(t.cell(pick.y))
                check(t.g.history.size()==2+2*j,"moves "+str([seat,j]))
            check(t.mode=="done" and t.g.over(),"eight moves")
            await frames(22)
            if t.won:break
        if not check(t.won and t.prize and game.kit.coins-coins==54,"first win "+str(seat)):return
        boards.append([seat,t.g.score(0),t.g.score(1)])
        if seat==0:await shot("friends")
        await key(KEY_ESCAPE)
        check(field().mode=="free" and game.letters.has("won"+str(seat)),"table exit")
    await remember("winners")

func library():
    await approach("ten_folio",Vector3(.34,0,1.69))
    if failed:return
    if not check(await wait_for(func():return field().pulse.cooldown<=0.,240),"folio cooldown"):return
    await key(KEY_G)
    await frames(50)
    await key(KEY_E)
    await finish_pages()
    await key(KEY_1)
    await arrive("Archive")
    if failed:return
    world=current_scene
    bind_field()
    await frames(62)
    check(world.books.size()==12 and world.leaves.size()==2 and not world.built,"unbound book")
    await walk_to(2.18,2.32)
    if not check(field().nearby=="ten_binder","conversation"):return
    await key(KEY_E)
    await finish_pages("gift")
    await key(KEY_1)
    await finish_pages()
    if not check(game.letters.aurora and game.letters.has("lampgift"),"six lanterns for the binder"):return
    # Revisit the challenge in the opposite order from ten_archive.
    var start=checked
    for i in [1,0,2]:
        var x=[-4.89,4.89,0.][i]
        await walk_to(here().x,5.37,false,280)
        await walk_to(x,5.37,false,320)
        if i==2:await walk_to(x,1.98,false,200)
        if failed:return
        var row=[world.WEST,world.EAST,world.MID][i]
        for point in row:
            if not check(await jump_to(point),"page jump "+str(point)):return
        if not check(field().nearby==world.NODES[i],"right book"):return
        await key(KEY_E)
        await finish_pages()
        if i==1:check(game.letters.has("tollpage") and not world.built,"east came first")
        if i==0:
            check(world.built,"bridge of books")
            await frames(60)
            await shot("opening")
    for button in [KEY_3,KEY_1,KEY_1]:
        await key(button)
        await finish_pages()
    if not check(game.letters.has("bound") and checked-start==9,"correct first time"):return
    await walk_to(0.,6.11,false,340)
    if not check(field().nearby=="ten_exit","normal exit"):return
    await key(KEY_E)
    await arrive("Main")
    if failed:return
    world=current_scene
    bind_field()
    await frames(28)
    await remember("book")

func homeward():
    # Return to the original postbox from the live performance without an
    # outdoor scene switch. Keep the last postmark and companion equipped.
    var before=travel.fades
    var id=world.get_instance_id()
    for button in [KEY_L,KEY_B,KEY_R]:await key(button)
    await arrive("Main")
    if failed:return
    await frames(80)
    check(travel.fades==before and current_scene.get_instance_id()==id,"bookmark seamless")
    check(here().distance_to(Roads.DEST.ten_scribe[2])<2. and actor.is_on_floor(),"returned to postbox")
    await shot("morning")
    await remember("encore")
    if failed:return
    var m=game.letters
    if not check(m.has("postlude") and m.has("encore") and m.has("bound") and m.has("nightwatch")
        and m.aurora and m.ink==3 and m.companion==3 and m.pack==[1,5,13,15],"kept all rewards"):return
    for kind in ["air","part","met","won","done","start"]:
        check(m.count(kind,6)==6,"complete "+kind)
    check(m.count("mail",12)==12 and m.count("seen",12)==12 and m.scores.min()>0,"complete set")
    await key(KEY_L)
    await key(KEY_B)
    await frames(24)
    await shot("returned")
    await key(KEY_L)
    save_report("afterword",{"original":signature,"receipts":receipts,"scores":boards,"jumps":checked,
        "book":m.snapshot(),"new_growth":game.hero.snapshot(),"kit":game.kit.snapshot()})

func run():
    cutoff=26500
    prior=OS.get_environment("TEN_FINISHED_ROAD")
    if prior=="":prior=ProjectSettings.globalize_path("user://journey10_final.cfg")
    if not check(score.testing and prior.is_absolute_path() and FileAccess.file_exists(prior),"set TEN_FINISHED_ROAD to journey10_final.cfg"):return done("AFTERWORD")
    signature=FileAccess.get_sha256(prior)
    await load_state(prior)
    if failed:return done("AFTERWORD")
    var m=game.letters
    if not check(m.has("public") and m.has("postlude") and m.best==10 and m.count("won",6)==0 and m.count("part",6)==0
        and m.count("mail",12)==12 and m.count("done",6)==6 and not m.has("bound"),"natural public ending"):return done("AFTERWORD")
    kept=m.marks.keys()
    for button in [KEY_L,KEY_A,KEY_S,KEY_S,KEY_S,KEY_E,KEY_S,KEY_S,KEY_S,KEY_E,KEY_L]:await key(button)
    check(m.ink==3 and m.companion==3,"full album option")
    await remember("arrival")
    if not failed:await board_trip()
    if not failed:await library()
    if not failed:
        for i in [2,5,1,4,3,0]:
            await record_voice(i)
            if failed:break
            await see(i)
            if failed:break
            await finish_pages()
            if not check(field().post.choosing(),"arrangement"):break
            await key(KEY_2)
            await frames(40)
            if not check(game.letters.has("part%d"%i),"learned part"):break
    if not failed:await stage()
    if not failed:await homeward()
    done("AFTERWORD")
