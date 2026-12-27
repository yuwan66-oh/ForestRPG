extends "res://checks/ten_driver.gd"

func run():
    game.fresh()
    await enter()
    var lines={}
    var areas={"Main":Vector3(.21,0,6.4),"Harbor":Vector3(2.53,0,-.72),"ForestTrail":Roads.DEST.ten_reed[2]+Vector3(2.62,0,1.7),
        "Windward":Vector3(-4.89,0,9.08),"Tidevault":Vector3(3.84,0,11.16),"Ridge":Vector3(-.89,0,21.2)}
    for place in areas:
        await stand(place,areas[place])
        if failed:break
        var f=field()
        var v=f.post.voices
        var heard=await wait_for(func():return v.chosen!="" and v.age>.34,270)
        if heard:
            lines[v.chosen]=v.phrase
            check(f.cam.inspect_at==f.absolute(f.objects[v.chosen].pos),"tree fade follows the speaker")
        print(place," ",v.chosen," ",v.phrase," nearby ",f.nearby)
        await shot("voices_"+place.to_lower())
        await key(KEY_L)
        check(v.chosen=="" and f.mode=="letters","no bubble through journal")
        await key(KEY_L)
        await frames(4)
        check(f.mode=="free" and v.chosen=="","quiet on dismiss")
    check(lines.size()==6,"street voices "+str(lines))
    save_report("overheard",lines)
    done("STREET")
