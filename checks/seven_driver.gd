extends "res://checks/driver.gd"
## Scripted input only between the approach marker and the last ledge in each line.
const Atlas=preload("res://scripts/overland/atlas.gd")
var actor
var cam
var checked:=0
var near_misses=[]
var trace=[]
func reset_to(x,z,h=0.):
    release()
    Input.action_release("sprint")
    actor.mark_spawn(point_in_scene(Vector3(x,h+.038,z)))
    cam.snap()
    await frames(8)

func jump_to(target:Vector3,capture=""):
    target=point_in_scene(target)
    var pos=actor.position
    var delta=target-pos
    var d=Vector2(delta.x,delta.z)
    var forward=d.normalized()
    var falls=actor.rescues
    var launches=actor.launches
    var apex=0.
    var xz=Vector2(target.x,target.z)
    Input.action_press("sprint")
    for pair in [["move_right",forward.x],["move_left",-forward.x],["move_down",forward.y],["move_up",-forward.y]]:
        if pair[1]>.0001:Input.action_press(pair[0],pair[1])
    await key(KEY_SPACE)
    for i in 69:
        await physics_frame
        apex=maxf(actor.position.y,apex)
        var remaining=xz-Vector2(actor.position.x,actor.position.z)
        if remaining.dot(forward)<=.06:release()
        if i==15 and not capture.is_empty():
            await shot(capture+"_flight")
        if actor.rescues!=falls:break
        if not actor.airborne and i>8 and remaining.length()<.19:break
    release()
    Input.action_release("sprint")
    await frames(6)
    var good=actor.launches==launches+1 and actor.rescues==falls and actor.position.distance_to(target)<.192 and actor.is_on_floor()
    if not good:
        near_misses.append([str(current_scene.name),pos,target,actor.position,apex])
        print("Miss ",near_misses.back())
    else:
        checked+=1
        check(absf(actor.pool.global_position.y-target.y-.027)<.017,"landing shadow "+str(target))
        check(absf(cam.rotation_degrees.x+29.)<.001,"constant pitch")
    trace.append([str(current_scene.name),pos,target,actor.position,apex,actor.last_landing,good])
    if not capture.is_empty():await shot(capture+"_rest")
    return good

func chain(first:int,n:int,start:Vector2,tag=""):
    await reset_to(start.x,start.y)
    for i in n:
        var a=Atlas.LEDGES[String(district().name)][first+i]
        if not await jump_to(Vector3(a[0],a[2],a[1]),tag if i==n-1 else ""):break

var book

func start():
    book=load("res://scripts/overland/survey.gd")
    super()

func bind_field():
    actor=field().player
    cam=field().cam

func zone(place):
    if place in Atlas.OUTDOORS:await load_outdoor(place)
    else:await load_at(Atlas.PATH[place])
    bind_field()
    await frames(6)
    check(actor.is_on_floor() and is_equal_approx(cam.rotation_degrees.x,-29.),place+" safe spawn & camera")

func traverse(place):
    # Former gates are now ordinary roads. Place the traveller at the approach,
    # walk across the complete pass via physics and check continuity in both directions.
    var before=current_scene
    var threshold=travel.fades
    var visits=before.visits
    var old=String(district().name)
    var roads=[
        ["Main","Harbor",[[0,26],[0,42]]],
        ["Main","Windward",[[35,3],[49,4]]],
        ["Windward","Ridge",[[78,-28],[79,-36],[86,-42],[88,-47]]]
    ]
    var path=[]
    for line in roads:
        if [old,place]==line.slice(0,2):path=line[2]
        if [place,old]==line.slice(0,2):
            path=line[2].duplicate()
            path.reverse()
    if not check(path.size()>1,"pass "+old+" to "+place):return
    var origin=Vector3(path[0][0],0,path[0][1])-district().position
    await reset_to(origin.x,origin.z)
    var recoveries=actor.rescues
    Input.action_press("sprint")
    for dest in path.slice(1):
        var goal=Vector2(dest[0],dest[1])
        for t in 235:
            var delta=goal-Vector2(actor.position.x,actor.position.z)
            if delta.length()<.12:break
            var dir=delta.normalized()
            for pair in [["move_right",dir.x],["move_left",-dir.x],["move_down",dir.y],["move_up",-dir.y]]:
                if pair[1]>.001:Input.action_press(pair[0],pair[1])
                else:Input.action_release(pair[0])
            await physics_frame
            if not check(before==current_scene and not travel.busy and travel.shade.modulate.a==0.,"continuous travel"):return
        if not check(goal.distance_to(Vector2(actor.position.x,actor.position.z))<.15,"road to "+place+" at "+str(actor.position)):break
    release()
    Input.action_release("sprint")
    await frames(8)
    check(actor.is_on_floor() and actor.rescues==recoveries and travel.fades==threshold,"safe uncut crossing")
    check(before.region==place and before.visits==visits+1,"exactly one new region "+place)

func step_in(id,place):
    check(field().nearby==id,"action "+id+" got "+field().nearby)
    await key(KEY_E)
    if failed:return
    await arrive(place)
    bind_field()
    await frames(6)
    check(actor.is_on_floor() and game.has("visit_"+place),"entered "+place)

func skip_chat():
    while field().mode=="talk":
        await frames(10)
        await key(KEY_E)
    await frames(3)

func course(zone_id):
    var route=Atlas.BELLS[zone_id]
    await reset_to(route[3].x,route[3].z)
    await key(KEY_C)
    check(field().bells.active,"start "+zone_id)
    for i in route[2]:
        var dest=Atlas.bell_landing(zone_id,i)
        if not check(await jump_to(dest,"leap_"+zone_id if i==route[2]-1 else ""),"landing "+str(i)+" at "+zone_id):return
    check(not field().bells.active and game.best_laps.get(zone_id,0)>0,"course "+zone_id)
    print(zone_id," chimes ",game.best_laps)
