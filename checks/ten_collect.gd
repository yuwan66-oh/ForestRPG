extends "res://checks/ten_driver.gd"
## All twelve clues must be accessible via the actual pulse. Search and
## collection are distinct transactions (save, reload, charge, read).
func run():
    game.fresh()
    await enter()
    var m=game.letters
    var landings=[]
    var code=changes
    for j in 12:
        var id="ten_mail%d"%j
        var dest=Roads.DEST[id]
        var first=dest[2]+Vector3(.31,0,.97)
        await stand(dest[0],first,10)
        check(field().here().distance_to(first)<.16,"south approach "+id)
        var where=dest[2]+Vector3(-.87,0,.89)
        await stand(dest[0],where,22)
        var f=field()
        if not check(f.here().distance_to(where)<.16,"clear approach "+id+" actually "+str(f.here())):await shot("blocked"+str(j))
        check(not f.post.available(id) and f.post.sites.hint()!="","unexposed "+id)
        for _i in 212:
            if f.pulse.cooldown<=0:break
            await physics_frame
        await key(KEY_G)
        await frames(14)
        await shot(id)
        check(f.nearby==id and f.post.available(id) and game.saved.letters.marks.has("seen%d"%j),"identify "+id+" got "+f.nearby)
        if f.nearby!=id:continue
        await key(KEY_E)
        await finish_pages("rescue" if j==2 else "")
        check(m.count("mail",12)==j+1 and not f.post.available(id) and not f.post.sites.letters[id][1].visible,"sealed "+id)
        landings.append([id,str(here())])
        var num=floori((j+1)/3.)
        for i in 4:check(m.can_wear(i)==(i<num),"threshold "+str(i))
    check(m.count("mail",12)==12 and changes==code,"continuous post hunt")
    await key(KEY_L)
    await key(KEY_D)
    await key(KEY_D)
    await key(KEY_W)
    await shot("album")
    await key(KEY_D)
    for i in 4:
        await key(KEY_E)
        check(m.ink==i and game.saved.letters.ink==i,"applied "+str(i))
        if i==3:await shot("seal")
        await key(KEY_S)
    await key(KEY_L)
    check(game.write_trip("user://post_collection.cfg"),"write")
    var current=m.snapshot()
    game.fresh()
    check(game.read_trip("user://post_collection.cfg"),"read")
    game.resume_trip()
    await arrive("Overworld")
    await frames(16)
    check(game.letters.snapshot()==current and field().post.sites.letters.is_empty(),"reconstructed collection")
    save_report("album",landings)
    done("ALBUM")
