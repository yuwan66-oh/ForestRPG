extends "res://checks/seven_driver.gd"
## Find the nearest clear patch for an interaction using real collision footprints.
const Path=preload("res://checks/seven_path.gd")
const APPROACH={
    "Main":[Vector2(8,7),Vector2(-10,9),Vector2(19,8),Vector2(-12,-11),Vector2(-15,4)],
    "ForestTrail":[Vector2(12,-13),Vector2(-16,19),Vector2(-16,-9)],
    "Windward":[Vector2(-21,7),Vector2(16,20),Vector2(19,-20)],
    "Harbor":[Vector2(-13,-9),Vector2(14,-9),Vector2(9,-21)],
    "Tidevault":[Vector2(-12,12),Vector2(23,12),Vector2(18,17)],
    "Ridge":[Vector2(11,16),Vector2(-17,19),Vector2(16,-9)]}

func site(path,aim,r):
    var best=INF
    var here=null
    var points=[]
    for i in range(-r,r+1):
        for j in range(-r,r+1):
            if i*i+j*j<=r*r:points.append(Vector2i(i,j))
    for i in range(-32,33):
        for j in range(-32,33):
            var d=sqrt(i*i+j*j)
            if d>=best:continue
            var p=Vector2i(aim*5)+Vector2i(i,j)
            if not path.available(p):continue
            var ok=true
            for v in points:
                if not path.available(p+v):
                    ok=false
                    break
            if not ok:continue
            var at=path.world(p)
            for obj in field().objects.values():
                if obj.pos.distance_to(at)<3.8:ok=false
            if not ok:continue
            best=d
            here=at
    return here

func run():
    if "dials" in OS.get_cmdline_user_args():
        await zone("Main")
        var grid=Path.new().setup(current_scene,false)
        var choices=[Vector2(-4,9),Vector2(-14,11),Vector2(-20,9),Vector2(-21,-15),Vector2(12,-14),Vector2(10,24),Vector2(-20,23),Vector2(-3,-10)]
        for i in choices.size():
            var q=site(grid,choices[i],12)
            print("DIAL ",i," ",q)
            if q and rendered:
                await reset_to(q.x,q.z+2.)
                await frames(26)
                await shot("dial_"+str(i))
        done("DIALS")
        return
    for place in Atlas.OUTDOORS:
        await zone(place)
        var path=Path.new().setup(current_scene,false)
        for j in APPROACH[place].size():
            var p=site(path,APPROACH[place][j],12 if j==2 else 8)
            print("SITE ",place," ",j," ",p)
            if p and rendered:
                await reset_to(p.x,p.z+1.4)
                await frames(30)
                await shot("spot_"+place+str(j))
    done("SITES")
