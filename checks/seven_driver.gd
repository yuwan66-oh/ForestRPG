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
    var action=("move_right" if d.x>0 else "move_left") if absf(d.x)>absf(d.y) else ("move_down" if d.y>0 else "move_up")
    var falls=actor.rescues
    var launches=actor.launches
    var apex=0.
    var xz=Vector2(target.x,target.z)
    Input.action_press("sprint")
    Input.action_press(action)
    await key(KEY_SPACE)
    for i in 69:
        await physics_frame
        apex=maxf(actor.position.y,apex)
        var remaining=xz-Vector2(actor.position.x,actor.position.z)
        if remaining.dot(forward)<=.06:Input.action_release(action)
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

func move_gate(place):
    var from=String(current_scene.name)
    for link in Atlas.LINKS[from]:
        if link[3]!=place:continue
        var offset=Vector2(link[1],link[2])
        var d=Vector2(0,signf(offset.y)) if link.size()>6 else Vector2(signf(offset.x),0)
        var start=offset-d*2.9
        await reset_to(start.x,start.y)
        await walk_to(offset.x,offset.y,true,130)
        if failed:return
        await arrive(place)
        bind_field()
        check(actor.position.distance_to(Vector3(link[4],0,link[5]))<.16,place+" gate spawn "+str(actor.position))
        await frames(8)
        check(actor.is_on_floor() and not travel.busy,"grounded and no ping pong")
        return
    check(false,"no gate "+from+" > "+place)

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
