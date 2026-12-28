extends "res://checks/ten_driver.gd"
const Band=preload("res://scripts/post/company.gd")
const APPROACH=[Vector3(.2,0,.54),Vector3.ZERO,Vector3(0,0,1.08),Vector3(0,0,-.45),Vector3(-.82,0,0),Vector3.ZERO]
var baseline
var notes=[]

func see(i):
    var person=Band.JOBS[i]
    var desc=Roads.DEST[person]
    var band=world.fields[desc[0]].post.band
    var at=band.musician.position
    await stand(desc[0],at+Vector3(.78,0,1.18),32)
    if not check(field().nearby==person,"visit "+person+" actual "+field().nearby+" at "+str(here())):return
    await key(KEY_E)
    await frames(12)
    check(score.players and score.players.mask==1<<i,"live instrument")
    await finish_pages("musician"+str(i))
    if not check(field().post.choosing(),"dialogue choices"):return
    await key(KEY_1)

func record_voice(i):
    var desc=Roads.DEST[Band.ROOM[i]]
    await stand(desc[0],desc[2]+APPROACH[i],53)
    var f=field()
    if not check(f.post.band.samples() and f.post.band.hint()!="","landmark "+str(i)+" actual "+str(here())):
        await shot("lost_note"+str(i))
        return
    if not check(await wait_for(func():return f.pulse.cooldown<=0.,240),"ready"):return
    await key(KEY_G)
    await frames(13)
    check(game.letters.has("air%d"%i) and not game.letters.has("part%d"%i),"first listen")
    await shot("note"+str(i))
    await frames(74)
    check(not f.post.band.note.visible,"stow sound")
    notes.append([i,desc[0],str(here())])

func album():
    await key(KEY_L)
    await key(KEY_J)
    var f=field()
    var album=f.post.recital
    if not check(album and f.mode=="concert" and album.mask==63,"completed songbook"):return
    await frames(71)
    await shot("songbook")
    var origin=score.players.seconds
    for i in [4,2,3,1]:
        if i==1:
            var p=album.row(i).get_center()
            await click(531,p.y)
        else:await key(KEY_1+i)
    await frames(42)
    check(score.players.seconds>origin+.54 and score.players.mask==33,"unbroken lute and bells")
    for i in 6:
        check(is_equal_approx(score.players.gain[i],1. if i in [0,5] else 0.),"isolated "+str(i))
        var stream=score.players.section.get_sync_stream(i)
        check(stream.loop and absf(stream.get_length()-64.)<.001,"loop "+str(i))
    await shot("duet")
    await key(KEY_SPACE)
    check(album.mask==63,"all")
    await key(KEY_SPACE)
    await frames(38)
    check(not score.players.running and absf(AudioServer.get_bus_volume_db(score.music_bus)-baseline)<.001,"restore mix")
    await key(KEY_R)
    check(f.mode=="free" and game.pin_id=="ten_stage","locate stage")

func stage():
    await approach("ten_stage",Vector3(.64,0,1.13))
    if failed:return
    var f=field()
    var relief=f.objects.get("sun_wall",{}).get("node")
    var curtain_up=func():return not relief or not relief.is_visible_in_tree()
    var visible_before=relief.visible if relief else false
    var unchanged=func():return f.objects.get("sun_wall",{}).get("node")==relief and (not relief or relief.visible==visible_before)
    await key(KEY_E)
    await finish_pages("overture")
    await key(KEY_1)
    var concert=f.post.recital
    if not check(f.mode=="concert" and concert and concert.live and f.post.band.active,"raise curtain"):return
    var where=actor.position
    await frames(122)
    check(curtain_up.call(),"sightline from the front")
    await shot("ensemble")
    await key(KEY_2)
    await frames(40)
    check(not game.letters.has("encore") and not f.post.band.signs[1].visible,"wait for wind")
    await key(KEY_2)
    await frames(146)
    await shot("encore")
    var xp=game.hero.xp
    if not check(game.letters.has("encore"),"debut"):return
    await key(KEY_V)
    await frames(46)
    await shot("evening")
    materials(world)
    if rendered:
        await key(KEY_P)
        await frames(16)
        check(score.players.mask==63 and score.players.running,"photo does not pause or mute")
        check(f.souvenir!="" and FileAccess.file_exists(f.souvenir),"live photograph")
    await key(KEY_ESCAPE)
    await frames(62)
    check(is_equal_approx(cam.rotation_degrees.x,-29.) and actor.position.distance_to(where)<.08,"no forced displacement")
    check(not f.post.band.active and f.mode=="free" and actor.can_act() and score.players.mask==0 and not score.players.running,"dismissed")
    check(unchanged.call(),"original mural after opening night")
    await approach("ten_stage",Vector3(-.64,0,-1.75))
    if failed:return
    where=actor.position
    await key(KEY_E)
    await finish_pages()
    await key(KEY_1)
    await frames(260)
    for musician in f.post.band.seats:
        check(actor.global_position.z-musician.global_position.z>3.06,"sightline from behind the rest")
    var audited=0
    for patch in f.world.frontier.get_children():
        if not patch is MultiMeshInstance3D or patch.visibility_range_end!=46.:continue
        for n in patch.multimesh.instance_count:
            var center=patch.to_global(patch.multimesh.get_instance_transform(n).origin)
            var v=f.post.band.joint.to_local(center)
            check(absf(v.x)>4.7 or absf(v.z)>2.27,"clear deck "+str(v))
            audited+=1
    check(audited>20,"foliage sample")
    print("Bandstand vegetation checked ",audited)
    check(curtain_up.call(),"sightline from behind")
    await shot("matinee")
    await key(KEY_ESCAPE)
    await frames(44)
    check(unchanged.call(),"original mural after replay")
    check(game.hero.xp==xp,"no repeat payout")
    check(actor.position.distance_to(where)<.08,"same seat on replay")

func run():
    cutoff=13500
    await enter()
    baseline=AudioServer.get_bus_volume_db(score.music_bus)
    await key(KEY_L)
    await click(681,621)
    if not check(field().mode=="concert","open from letters"):return done("ENSEMBLE")
    await shot("score_empty")
    await key(KEY_ESCAPE)
    check(field().mode=="letters" and field().post.book.visible,"return to book")
    await key(KEY_J)
    await key(KEY_1)
    check(not score.players,"locked")
    await key(KEY_E)
    check(field().mode=="free" and game.pin_id=="ten_song0","first meeting")
    for i in 6:
        if i%2==0:
            await see(i)
            if failed:break
            check(game.pin_id==Band.ROOM[i],"track sound")
        await record_voice(i)
        if failed:break
        if i%2==0:check(game.pin_id==Band.JOBS[i],"retarget performer")
        await see(i)
        if failed:break
        await finish_pages("phrase" if i==3 else "")
        await key(KEY_1)
        if not check(field().mode=="concert" and field().post.recital.mask==1<<i,"solo from dialogue"):break
        await frames(34)
        if i==2:await shot("solo")
        if i==2:await key(KEY_ESCAPE)
        else:await key(KEY_L)
        check(field().mode=="free","solo closes to world")
        await frames(39)
        check(game.letters.count("part",6)==i+1 and field().mode=="free","music stored")
    if failed:return done("ENSEMBLE")
    if game.pin_id=="ten_stage":
        await key(KEY_L)
        await key(KEY_J)
        await key(KEY_R)
        check(game.pin_id=="","can stop tracking")
    await album()
    if failed:return done("ENSEMBLE")
    check(game.write_trip("user://company10_ready.cfg"),"save stage")
    await stage()
    if failed:return done("ENSEMBLE")
    var state=game.letters.snapshot()
    check(game.write_trip("user://company10_final.cfg"),"save")
    game.fresh()
    check(game.read_trip("user://company10_final.cfg"),"read")
    game.resume_trip()
    await arrive("Overworld")
    check(game.letters.snapshot()==state and not field().post.band.active and not score.players.running,"clean load")
    save_report("chorus",{"marks":state,"samples":notes,"shots":evidence,"phase":game.letters.phase()})
    done("ENSEMBLE")
