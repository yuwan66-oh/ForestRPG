extends "res://checks/ten_driver.gd"

func run():
    game.fresh()
    await enter()
    if failed:
        done("AIR MAIL")
        return
    await approach("ten_scribe",Vector3(1.23,0,.93),59)
    await shot("postbox")
    var places=["ten_lyre","ten_lens","ten_wing","ten_kite"]
    for id in places:
        var p=Roads.DEST[id]
        var delta=Vector3(.75,0,1.65) if id!="ten_kite" else Vector3(1.64,0,.55)
        await stand(p[0],p[2]+delta,44)
        var f=field()
        if id=="ten_wing":
            await shot("snow_light")
            continue
        check(not f.post.available(id) and f.nearby!=id,"dormant "+id)
        await shot(id+"_quiet")
        await frames(212)
        await key(KEY_G)
        await frames(17)
        check(f.nearby==id and f.post.available(id),"awakened "+id+" got "+f.nearby)
        await shot(id+"_pulse")
        await frames(75)
        await shot(id)
    var n=changes
    var sites=field().post.sites
    check(game.saved.letters.marks.has("mooring"),"permanent unlock")
    var i=0
    for platform in sites.PAD:
        if not await jump_to(platform,"skiff"+str(i)):break
        check(actor.last_landing=="timber" and score.bank.has("land_timber") and score.bank.land_timber!=null,"plank contact and audio")
        i+=1
    check(checked==4,"four skiffs reached")
    if checked==4:
        check(field().nearby=="ten_tail" and here().y>3.49,"sky post")
        await key(KEY_E)
        await finish_pages("tail")
        check(game.letters.has("flight") and game.saved.y>3.49,"route before quest")
        check(changes==n,"still in world")
        await converse("ten_flock",0)
        await converse("ten_flock",0)
        await frames(33)
        check(game.letters.has("done3") and field().post.sites.partner==2,"kite follows")
        await shot("kite")
    materials(world)
    done("AIR MAIL")
