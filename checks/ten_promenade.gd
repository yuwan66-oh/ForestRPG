extends "res://checks/ten_driver.gd"
const Band=preload("res://scripts/post/company.gd")

func run():
    game.fresh()
    await enter()
    var space=actor.get_world_3d().direct_space_state
    var report={}
    for i in 6:
        var id=Band.JOBS[i]
        var row=Roads.DEST[id]
        var base=row[2]
        var area=row[0]
        var edge=-1. if area=="Harbor" or area=="ForestTrail" else 1.
        await stand(area,base+Vector3(-.16,0,3.23*edge),20)
        if failed:break
        var f=field()
        var band=f.post.band
        var pose={}
        var lowest=0.
        var right=-INF
        var left=INF
        var left_seen=false
        var right_seen=false
        for k in 780:
            await physics_frame
            var at=band.musician.position
            var above=f.absolute(at)
            var ray=PhysicsRayQueryParameters3D.create(above+Vector3.UP*2.15,above-Vector3.UP*.25,actor.collision_mask,[actor.get_rid()])
            var hit=space.intersect_ray(ray)
            if hit.is_empty() or absf(hit.position.y-above.y)>.095:
                check(false,"no platform for "+area+" at "+str(at)+" hit "+str(hit.get("position")))
                break
            lowest=maxf(lowest,absf(hit.position.y-above.y))
            check(f.objects[id].pos==at,"name follows steps")
            pose[band.musician.frame]=true
            if at.x-base.x>=2.46 and not right_seen:
                await shot("east"+str(i))
                right_seen=true
            if at.x-base.x<=-2.46 and not left_seen:
                await shot("west"+str(i))
                left_seen=true
            left=minf(at.x,left)
            right=maxf(at.x,right)
            if left_seen and right_seen and pose.size()==12:break
        report[area]=[left,right,pose.keys(),lowest]
        print("WALKING ",area," ",report[area])
        if failed:break
        check(left_seen and right_seen and pose.size()==12,"all performance and walking frames")
        await stand(area,band.musician.position+Vector3(.45,0,.71),28)
        check(f.nearby==id,"can meet at turnaround")
        await key(KEY_E)
        var stop=band.musician.position
        await frames(47)
        check(stop.distance_to(band.musician.position)<.001 and f.mode=="talk","conversation stops walking")
        await shot("greeting"+str(i))
        await finish_pages()
        await key(KEY_ESCAPE)
        await frames(32)
        check(f.mode=="free" and game.letters.marks.is_empty(),"no commitment")
    save_report("promenade",report)
    done("PROMENADE")
