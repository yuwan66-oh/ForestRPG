extends "res://checks/ten_journey.gd"
## Observe the regular fresh-save run. Never drive the player from a map line.
## Disconnect indoor scenes, returns, and the traveller's actual fast travel.
var traces=[]
var trail_index=-1
var last_footprint=Vector2.ZERO
var previous_tick=-1

func _process(delta):
    var stop=super(delta)
    if not is_instance_valid(actor) or not actor.is_inside_tree() or not current_scene or current_scene.name!="Overworld":
        previous_tick=-1
        return stop
    var p=Vector2(actor.global_position.x,actor.global_position.z)
    var dist=last_footprint.distance_to(p)
    if previous_tick<0 or dist>1.1:
        traces.append([])
        trail_index+=1
    elif dist<.35:
        return stop
    traces[trail_index].append([ticks,roundi(p.x*100),roundi(p.y*100)])
    last_footprint=p
    previous_tick=ticks
    return stop

func done(name_id):
    var length=0.
    for segment in traces:
        for i in range(1,segment.size()):
            var p=segment[i-1]
            var q=segment[i]
            length+=Vector2(q[1]-p[1],q[2]-p[2]).length()*.01
    print("Atlas tracks ",traces.size(),", planar length ",snappedf(length,.1))
    check(length>1600. and length<1950. and traces.size()>2,"complete trace across six districts")
    save_report("footprints",{"segments":traces,"length":length,"timeline":itinerary})
    super(name_id)
