extends "res://checks/nine_driver.gd"
## Repeat all legacy approach vectors on the real continent, then every timed
## climb, temporary light span, snowbank and lake at its actual world elevation.
const Original=preload("res://checks/seven_leaps.gd")

func run():
    cutoff=32000
    game.fresh()
    await enter()
    var sets=Original.approaches()
    sets.Harbor=[[0,6,35.48,25.65],[6,3,-29,-11.76],[9,3,31,-10.7],[12,3,-25.76,26]]
    sets.Ridge=[[0,6,0,-3.88],[6,3,-22,-6.4],[9,3,22,-6.4],[12,3,-31,18.7],[15,3,25,16.7]]
    var stats={}
    for place in sets:
        await stand(place,Atlas.STATIONS[place]+Vector3(-1.04,0,1.01))
        var start=checked
        for s in sets[place]:
            if place=="Ridge" and s[0]==6:
                await reset_to(-22,-9.,.84)
                await key(KEY_G)
                await frames(43)
                check(game.has("melt"),"real ice seal")
            if place=="Harbor" and s[0]==0:
                await reset_to(s[2],s[3])
                for i in 6:
                    if not await jump_to(Atlas.bell_landing("Harbor",i)):break
            elif place=="Ridge" and s[0] in [0,6,9]:
                await reset_to(s[2],s[3])
                for i in s[1]:
                    var a=Atlas.LEDGES.Ridge[s[0]+i]
                    var p=Vector3(a[0],a[2],a[1]+(.79 if i==2 and s[0]!=0 else 0.))
                    if i==5:p=Atlas.bell_landing("Ridge",i)
                    if not await jump_to(p):break
            else:await chain(s[0],s[1],Vector2(s[2],s[3]))
            if place=="Ridge" and s[0]==12:check(field().nearby=="box_frost","frost chest within reach from centre")
            if s.size()>4 and s[4]=="skip":
                await jump_to(Vector3(20,0,2.2))
        stats[place]=checked-start
        print(place," ledges ",checked-start," cumulative ",checked," at ",ticks)
        if place=="Tidevault":check(checked==99,"original 99 landings")
    check(checked==132,"all permanent ledges and far shore")
    for id in Atlas.OUTDOORS:
        await stand(id,Atlas.STATIONS[id]+Vector3(-1.04,0,1.01))
        await course(id)
        check(field().bells.placed==Atlas.BELLS[id][2],"full timed run")
        var pulse=field().pulse
        var pts=pulse.BRIDGES[id]
        var w=Atlas.WATER[id]
        var dir=signf(pts[1].z-pts[0].z)
        var a=(w.x if dir>0 else w.y)-dir*.67
        var end=Vector3(pts[0].x,0,(w.y if dir>0 else w.x)+dir*.66)
        if id=="Harbor":
            a=8.32
            end=Vector3(26.,0,20.49)
        if id=="Ridge":
            a=-13.39
            end=Vector3(34.,3.31,-24.33)
        await reset_to(pts[0].x,a)
        check(await wait_for(func():return pulse.cooldown<=0.,212),"cooldown")
        await key(KEY_G)
        check(pulse.remaining>8.8,"bridge summoned")
        for p in pts:check(await jump_to(p),"starstep "+id+" "+str(p))
        check(await jump_to(end),"opposite bank "+id)
        check(pulse.remaining>0 and actor.rescues==0,"bridge did not expire early")
    check(game.best_laps.size()==6 and game.has("windrunner"),"six bells")
    for id in Atlas.OUTDOORS:
        await stand(id,Atlas.STATIONS[id]+Vector3(-1.04,0,1.01))
        var x={"Main":12.,"ForestTrail":20.,"Windward":5.,"Tidevault":11.,"Harbor":7.,"Ridge":10.}[id]
        var edge=Atlas.WATER[id].y if id!="Ridge" else 5.81
        await reset_to(x,edge+1.04)
        var count=actor.rescues
        Input.action_press("move_up")
        check(await wait_for(func():return actor.rescues>count,95),"deep water "+id)
        check(await wait_for(func():return not actor.recovering,60),"recover "+id)
        await frames(12)
        release()
        check(here().z>edge+.16 and actor.rescues==count+1 and actor.is_on_floor(),"safe spot "+str(here()))
    save_report("climbs",{"landings":trace,"approaches":stats,"laps":game.best_laps,"rescues":actor.rescues,"misses":near_misses})
    print("Jumps ",checked," misses ",near_misses," falls ",actor.rescues)
    check(changes==1 and not near_misses and actor.rescues==6,"single world, all landings")
    done("CLIMBS")
