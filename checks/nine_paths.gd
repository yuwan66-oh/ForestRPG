extends "res://checks/nine_driver.gd"
## Walk secondary and historic roads both ways with a fresh, unmodified party.
## Only the origin of each independent round trip is set directly.
const PATHS=[
    [[-36,-3],[-41,-4],[-43,-10],[-42,-23],[-38.9,-27.6],[-39,-31],[-41,-41],[-38,-47],[-34,-51],[-29,-50]],
    [[30,-75],[35,-75],[39,-78],[44,-82],[50,-84],[58,-83]],
    [[73,-18],[82,-18],[84,-22],[88,-23],[88,-30],[85,-36],[79,-36],[86,-42],[88,-48]],
    [[33,3],[40,2],[44,3],[49,4],[55,4]],
    [[128,4],[134,3],[138,4],[142,5],[149,5]],
    [[141,-44],[135,-50],[130,-52.9],[126,-53],[119,-55],[115.35,-59.65],[110.07,-59.71],[99,-54]],
    [[42,34],[50,34],[60,30],[62,28],[60,24],[63,20],[72,19],[76,17]],
    [[31,68],[33,63],[42,60],[54,56],[61,52],[68,56],[78,53],[87,47],[97,40],[107,36],[117,32],[122,30.85],[127.4,30.3],[133,29.35],[141,25],[152,25],[166,26],[177,23],[176,14]],
    [[34,-69],[34,-59],[34,-52],[37,-51],[37,-43],[45,-38],[41.5,-36.7],[48,-33],[51.25,-28.9],[52.52,-22.3],[58.5,-18.82]],
    [[0,25],[0,34],[0,43]],
    [[0,-25],[0,-45]],
    [[36,-75],[34,-69],[34,-59],[34,-54],[37,-51],[37,-43],[45,-38],[55,-39],[66,-41],[79,-36],[93,-38],[101,-39],[116,-36],[124,-40],[134,-42],[141,-44],[148,-42],[153,-37.38],[158,-37],[164,-35],[174,-36],[174,-29],[173,-22]],
]
var loops=[]
var metres:=0.
var total_ticks:=0
var changes_at_start:=0
var fades_at_start:=0
var switches:=0
var marks=[]
var dormant={}
var awake={}

func point():
    return Vector2(actor.position.x,actor.position.z)

func walk(i,target):
    var destination=Vector2(target[0],target[1])
    var limit=ceili(point().distance_to(destination)*14.)+48
    for tick in limit:
        var delta=destination-point()
        if delta.length()<.13:return
        if world.passes.nearest!=-1 and not world.passes.lit(world.passes.nearest) and field().pulse.cooldown<=0.:
            field().pulse.activate()
        aim(delta.normalized())
        var p=actor.position
        var id=world.region
        await physics_frame
        total_ticks+=1
        if failed:return
        var shift=p.distance_to(actor.position)
        if not check(actor.rescues==0 and shift<.166 and not actor.airborne and actor.is_physics_processing(),"contact "+str([i,p,shift,actor.position,actor.airborne,field().mode,actor.is_physics_processing()])):return
        if not check(changes_at_start==changes and fades_at_start==travel.fades and not travel.busy and world==current_scene and not travel.skirmish,"no cut "+str([i,p])):return
        if not check(is_equal_approx(cam.rotation_degrees.x,-29.) and travel.shade.modulate.a==0.,"camera "+str(i)):return
        metres+=shift
        if id!=world.region:
            switches+=1
            marks.append(world.region)
            check(field().mode=="free" and field().is_visible_in_tree() and not world.fields[id].is_visible_in_tree(),"one active journal")
            check(world.streaming.live[world.region],"must wake before crossing")
    if failed:return
    for j in actor.get_slide_collision_count():
        print("Obstacle ",actor.get_slide_collision(j).get_collider().get_path())
    check(false,"path "+str(i)+" stopped "+str(actor.position)+" to "+str(target))

func observe():
    for region in world.streaming.live:
        var fauna=world.fields[region]
        var status=world.streaming.live[region]
        check(fauna.sentinel.is_physics_processing()==status and fauna.wildlife.visible==status,"ecology "+region)
        if status:awake[region]=true
        else:dormant[region]=true

func hike(i):
    var path=PATHS[i]
    var source=Vector3(path[0][0],0.,path[0][1])
    var finish=Vector3(path[-1][0],0.,path[-1][1])
    source.y=world.terrain.altitude(source)
    var first=Geo.region(source)
    var last=Geo.region(finish)
    await stand(first,source-Geo.HOME[first],16)
    if failed:return
    marks=[first]
    observe()
    Input.action_press("sprint")
    for k in range(1,path.size()):
        await walk(i,path[k])
        if failed:return
    check(world.region==last and last!=first and marks.size()<=3,"forward "+str([i,marks,last]))
    var forward=marks.size()
    observe()
    for k in range(path.size()-2,-1,-1):
        await walk(i,path[k])
        if failed:return
    release()
    Input.action_release("sprint")
    await frames(5)
    check(marks.size()-forward<=2,"no repeated banners along a divide")
    check(actor.position.distance_to(source)<.151 and world.region==first and actor.is_on_floor(),"round trip "+str([i,actor.position,source]))
    print("PATH ",i," ",marks," metres ",snappedf(metres,.01)," lights ",world.passes.count())
    loops.append(marks)

func vista_input():
    await stand("Ridge",Vector3(0,5.76,-22.94))
    await key(KEY_V)
    await frames(138)
    check(cam.rotation.y>2.35,"south-facing view")
    var start=actor.position
    Input.action_press("move_right")
    await frames(6)
    release()
    var side=cam.global_basis.x.dot(actor.position-start)
    print("Ridge lookout screen-right ",side)
    check(side>.21 and actor.is_on_floor(),"controls point right in rotated view")
    await key(KEY_V)

func run():
    cutoff=26000
    game.fresh()
    await enter()
    changes_at_start=changes
    fades_at_start=travel.fades
    for i in PATHS.size():
        await hike(i)
        if failed:return done("PASSES")
    check(world.passes.count()==9 and dormant.size()==6 and awake.size()==6,"all roadside lamps and six sleeping/awake")
    check(travel.warps==0 and switches>=24 and total_ticks>8000 and actor.launches==0,"walk only")
    await vista_input()
    var data={"roundtrips":loops,"crossings":switches,"metres":metres,"ticks":total_ticks,"lights":world.passes.count(),
        "rescues":actor.rescues,"asleep":dormant,"awake":awake,"fades":travel.fades-fades_at_start,"cuts":changes-changes_at_start}
    print("Trail survey ",JSON.stringify(data))
    save_report("passes",data)
    done("PASSES")
