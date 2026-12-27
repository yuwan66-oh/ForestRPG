extends "res://checks/eight_route.gd"
## Start at the actual title with an untrained traveller. No seed items, teleports,
## quest flags, combat state or position writes. Only scripted keyboard input.
var ledger
var crossings=[]
var calls=0
var steps=["town","port","trail","cliff","valley","frost","home"]

func shot(label):
    if not rendered or in_movie:return
    evidence.append([label,ticks])
    await RenderingServer.frame_post_draw
    var img=root.get_texture().get_image()
    check(img.get_size()==Vector2i(1280,720),"viewport "+label)
    check(img.save_png("res://checks/ten/"+label+".png")==OK,label)
    print("Captured ",label)

func save_report(filename,data):
    var output=FileAccess.open("res://checks/ten/"+filename+".json",FileAccess.WRITE)
    output.store_string(JSON.stringify(data,"  "))
    output.close()

const Roads=preload("res://scripts/post/roads.gd")
const Cases=preload("res://scripts/post/mailbag.gd")

func approach(id:String,offset=Vector3(.48,0,1.17),settle=12):
    if failed:return
    if not check(Roads.zone(id)==field().place,"on location "+id):return
    var where=Roads.DEST[id][2]+offset
    await goto_xz(where.x,where.z)
    await frames(settle)
    if not check(field().nearby==id,"reached "+id+" got "+field().nearby+" at "+str(field().here())):await shot("miss_"+id)
    calls+=1

func finish_pages(capture=""):
    var f=field()
    check(f.mode=="talk","story active "+str(f.mode))
    for _i in 18:
        if f.mode!="talk":return
        await frames(10)
        if f.chars<f.pages[f.page].length():await key(KEY_E)
        if f.post.choosing():
            if capture!="":
                await frames(16)
                await shot(capture)
            return
        if f.page==f.pages.size()-1 and capture!="":
            await frames(15)
            await shot(capture)
        await key(KEY_E)
    check(false,"stuck in conversation")

func converse(id,answer=-1,capture="",offset=Vector3(.48,0,1.17)):
    await approach(id,offset)
    if failed:return
    await key(KEY_E)
    await finish_pages(capture)
    if answer>=0:
        if not check(field().post.choosing(),"choice "+id):return
        if not check(field().post.options.size()>answer,"answer "+id):return
        await key(KEY_1+answer)
        if field().mode=="talk":await finish_pages()

func lift(id,offset):
    if failed:return
    var at=Roads.DEST[id][2]+offset
    await goto_xz(at.x,at.z)
    if failed:return
    await ring()
    await frames(28)
    if not check(field().nearby==id,"pulse "+id+" actual "+field().nearby):return
    await key(KEY_E)
    await frames(6)

func read_letter(i):
    if failed:return
    await lift("ten_mail%d"%i,Vector3(-.87,0,.89))
    if failed:return
    await finish_pages("address%d"%i if i in [2,11] else "")
    check(ledger.has("mail%d"%i),"sealed "+str(i))
    log_step("letter "+str(i))

func cross(new_zone):
    var old=field().place
    await super(new_zone)
    if not failed:crossings.append([old,new_zone])

func town():
    await converse("ten_scribe",1,"first_letter")
    if failed or not check(ledger.has("promise") and game.pin_id=="ten_boat","accept and guide"):return
    await goto_xz(-1.29,1.93)
    if failed:return
    await chat("elder")
    await goto_xz(7.11,-.16)
    if failed:return
    await chat("baker")
    check(game.bag.bread>=2,"no free lunches")
    await converse("ten_paws",0)
    for i in 3:
        await converse("ten_soot%d"%i,-1,"footprint" if i==1 else "",Vector3(.61,0,.86))
        if failed:return
    await converse("ten_paws",0)
    check(ledger.has("done0") and ledger.companion==1,"cat joined")
    await read_letter(0)
    await read_letter(1)
    if not failed:await cross("Harbor")

func port():
    await converse("ten_boat",0,"the_route")
    await converse("ten_cook",0)
    await converse("ten_cook",0,"bread")
    if failed or not check(ledger.has("done1") and ledger.has("shelter") and game.kit.meals>=2,"bread supper"):return
    await read_letter(9)
    await read_letter(8)
    if failed:return
    await cross("Main")
    if not failed:await cross("ForestTrail")

func skirmish(which):
    if failed:return
    await enter("BossArena")
    if failed:return
    var a=battle()
    var r=a.rules
    if not check(r.ray==(which=="ray") and (which!="fox" or (r.species=="fox" and game.ambush)),"battle "+which):return
    await frames(41)
    await shot("journey_"+which)
    if a.hud.speed<1.1:await key(KEY_F)
    for i in 45:
        if failed or r.state!="choose":break
        var move=Strategy.pick(r)
        if which=="ray" and r.shield>0 and r.reason(r.sign_element())=="" and r.hp>90:
            move=[r.sign_element(),0]
        await command(move[0],move[1])
    if failed or not check(r.state=="victory","won "+which+" hp "+str(r.hp)+" remaining "+str(r.stag_hp)):return
    fights.append([which,r.turn,r.breaks,r.seals,game.hero.rank])
    await frames(58)
    await shot("won_"+which)
    await key(KEY_ENTER if which=="fox" else KEY_ESCAPE)
    await enter("Ridge" if which=="fox" else "Main")

func trail():
    await read_letter(3)
    await converse("ten_reed",0)
    await lift("ten_lyre",Vector3(.97,0,1.4))
    if failed:return
    var b=field().post.puzzle
    for pattern in [[0,2,1],[2,0,1,0,2]]:
        if not check(await wait_for(func():return not b.listening,370),"listen to rain"):return
        for note in pattern:
            await key(KEY_1+note)
            await frames(9)
    if not check(b.solved,"two phrases"):return
    await key(KEY_ENTER)
    await converse("ten_reed",0)
    await read_letter(2)
    if failed:return
    await goto_xz(0.,-13.32)
    await run_line(Vector3(0,0,-17.52),.06,true)
    await skirmish("stag")
    if failed or not check(game.has("cleared"),"first delivery via original campaign"):return
    await cross("ForestTrail")
    await converse("ten_scout",0)
    if failed or not check(ledger.has("seal0") and ledger.has("done2"),"leaf and rain"):return
    await cross("Main")
    if not failed:await cross("Windward")

func cliff():
    await converse("ten_flock",0)
    var pier=Roads.DEST.ten_kite[2]+Vector3(1.64,0,.55)
    await goto_xz(pier.x,pier.z)
    if failed:return
    await ring()
    await frames(95)
    for pos in field().post.sites.PAD:
        if not check(await jump_to(pos,"skiff" if pos.y>2.5 and pos.y<3. else ""),"climb sky ferry"):return
    if not check(field().nearby=="ten_tail","top of sky ferry"):return
    await key(KEY_E)
    await finish_pages()
    await run_line(Vector3(-25.42,0,13.2))
    await frames(45)
    await converse("ten_flock",0)
    await read_letter(4)
    if failed:return
    await goto_xz(-32.81,-17.25)
    await get_site("mem_wind")
    await converse("ten_pilot",0)
    if failed or not check(ledger.has("seal1") and ledger.has("done3"),"wind and kite"):return
    await read_letter(5)
    if not failed:await cross("Tidevault")

func valley():
    await converse("ten_glass",0)
    await read_letter(6)
    if failed:return
    await goto_xz(24.,4.59)
    await run_line(Vector3(24,0,3.84))
    await rolling(3,2)
    if failed:return
    await get_site("shard_tide")
    if failed or not check(await jump_to(Vector3(24,0,-4.55)),"northern landing"):return
    await read_letter(7)
    await lift("ten_lens",Vector3(.97,0,1.4))
    if failed:return
    for note in [0,2,4,5]:await key(KEY_1+note)
    if not check(field().post.puzzle.solved,"mirror solved"):return
    await key(KEY_E)
    await goto_xz(-13.49,-5.48)
    await get_site("mem_tide")
    await goto_xz(24.,-4.55)
    if failed:return
    for i in [4,3]:
        await rolling(i,1)
        if failed:return
    if not check(await jump_to(Vector3(24,0,3.84)),"southern landing"):return
    await converse("ten_diver",0)
    await converse("ten_glass",0)
    if failed or not check(ledger.has("seal2") and ledger.has("done4"),"tide and glass"):return
    await cross("Windward")
    if not failed:await cross("Ridge")

func frost():
    await converse("ten_nurse",0)
    await read_letter(10)
    if failed:return
    var fox=field().roamers[0]
    await goto_xz(fox.route[1],fox.route[2]+3.28)
    if failed:return
    await ring()
    await frames(16)
    if not check(fox.dazed>3,"fox stunned"):return
    await run_line(fox.position,.003,true)
    await skirmish("fox")
    if failed or not check(ledger.has("fox"),"local task"):return
    await converse("ten_nurse",0)
    await read_letter(11)
    await converse("ten_warden",0,"three_seals")
    if failed or not check(ledger.phase()==4 and ledger.count("done",6)==6 and ledger.count("mail",12)==12,"all errands and letters"):return
    await converse("ten_wing",0,"lighthouse",Vector3(1.22,0,1.44))
    await skirmish("ray")
    if failed:return
    check(ledger.has("nightwatch") and ledger.phase()==5,"saved passenger and letter")

func home():
    await converse("ten_scribe",1,"last_letter")
    if failed or not check(field().post.choosing(),"ending confirmation"):return
    await key(KEY_1)
    await finish_pages()
    if not check(ledger.phase()==6 and ledger.bonus() and ledger.has("public"),"public end and invitation"):return
    await frames(122)
    await shot("village")
    await converse("ten_scribe",0,"yours")
    if failed or not check(ledger.has("postlude"),"epilogue"):return
    await frames(59)
    var remembered=ledger.snapshot()
    var growth=game.hero.snapshot()
    var kit=game.kit.snapshot()
    var at=actor.position
    if not check(game.write_trip("user://journey10_final.cfg"),"epilogue slot"):return
    await key(KEY_TAB)
    await key(KEY_LEFT)
    await key(KEY_ENTER)
    await enter("Title")
    if failed:return
    await frames(40)
    await shot("continued")
    if not check(game.read_trip("user://journey10_final.cfg"),"restore epilogue"):return
    await key(KEY_ENTER)
    await enter("Main")
    if failed:return
    check(at.distance_to(actor.position)<.19 and game.hero.snapshot()==growth and game.kit.snapshot()==kit and game.letters.snapshot()==remembered,"continued at same place with all choices")
    await key(KEY_L)
    await frames(36)
    await shot("complete_book")
    await key(KEY_L)

func run():
    cutoff=97000
    await load_at(ProjectSettings.get_setting("application/run/main_scene"))
    if not check(current_scene.name=="Title" and score.testing and game.saved.is_empty(),"blank test user"):return done("POSTROAD")
    await frames(99)
    await shot("start")
    var resume=Array(OS.get_cmdline_user_args())
    resume.erase("--bundled-fonts")
    var index=0
    if resume.size()==1 and resume.front() in steps:
        index=steps.find(resume.front())
        if not check(game.read_trip("user://journey10_"+steps[index]+".cfg"),"test waypoint"):return done("POSTROAD")
        game.resume_trip()
        await enter(game.saved.place)
    else:
        await key(KEY_ENTER)
        await enter("Main")
        check(game.hero.rank==1 and game.hp==220 and game.mp==60 and game.letters.marks.is_empty(),"new start")
    ledger=game.letters
    for i in range(index,steps.size()):
        if failed:break
        if resume.is_empty() or i>index:
            game.checkpoint()
            check(game.write_trip("user://journey10_"+steps[i]+".cfg"),"waypoint "+steps[i])
        log_step(steps[i])
        await call(steps[i])
    if not failed and index==0:
        var trail_order=[["Main","Harbor"],["Harbor","Main"],["Main","ForestTrail"],
            ["Main","ForestTrail"],["ForestTrail","Main"],["Main","Windward"],
            ["Windward","Tidevault"],["Tidevault","Windward"],["Windward","Ridge"]]
        check(crossings==trail_order and fights.size()==3 and checked==10 and calls==24,"exact six-region itinerary, three battles, 24 talks and ten precise jumps")
    if failed and current_scene:await shot("stop")
    print("Post road ",snappedf(walked,.1),"m, borders ",crossings.size(),", jumps ",checked,", calls ",calls,", Lv.",game.hero.rank," battles ",fights)
    save_report("postroad",{"walked":walked,"borders":crossings,"materials":surface_count,"conversations":calls,"landings":trace,"regions":visited,"letters":game.letters.snapshot(),"fights":fights,"attacks":attacks,"events":itinerary,"failed":failed,"resume":index,"frames":ticks,"captures":evidence})
    done("POSTROAD")
