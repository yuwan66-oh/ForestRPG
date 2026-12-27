extends Node3D
## Optional time trials. Timing and route membership use the physics clock and
## actual RayCast contacts, never wall time, distance travelled or projected UI.
const Map=preload("res://scripts/overland/atlas.gd")
var field
var player
var zone
var run
var origin
var circle
var active:=false
var placed:=0
var ticks:=0
var started:=false
var before:=0
var landed:=0
var t:=0.
var stars=[]
var star_index:=0
var pulse:=0.
var score_time:=0.
var banner:=""

func setup(ui):
    field=ui
    zone=ui.place
    player=ui.player
    run=Map.BELLS[zone]
    origin=run[3]
    name="Bells"
    ui.actors.add_child(self)
    var land=ui.world.frontier
    var post=land.prop("chimes",origin.x+2.31,origin.z-(1.24 if zone=="Windward" else 0.))
    ui.world.obstacle(post,Vector3(.186,2.24,0),Vector3(0,1.12,0),true)
    land.silhouette(post,Vector3(0,1.15,0),Vector3(1.4,2.4,.48))
    circle=MeshInstance3D.new()
    circle.mesh=QuadMesh.new()
    circle.mesh.size=Vector2(1.52,1.52)
    circle.material_override=ShaderMaterial.new()
    circle.material_override.shader=preload("res://scripts/overland/chalk.gdshader")
    circle.rotation_degrees.x=-90.
    circle.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
    add_child(circle)
    seek(origin)
    if Journey.best_laps.size()>=4:unlock()

func unlock():
    if not stars.is_empty():return
    for i in 9:
        var glow=field.world.frontier.prop("ember",0,0,0,0,.054)
        glow.hide()
        stars.append([glow,0.])

func seek(point):
    circle.position=point+Vector3.UP*.033

func near_start():
    var delta=field.here()-origin
    return absf(delta.x)<1.23 and absf(delta.z)<1.23 and absf(delta.y)<.14 and not player.airborne

func toggle():
    if active:
        finish("已结束挑战")
        return
    if not near_start():
        field.open_atlas()
        field.chart.bells_page()
        return
    active=true
    field.ttl=0.
    score_time=0.
    placed=0
    ticks=0
    started=false
    before=player.launches
    landed=player.landings
    seek(Map.bell_landing(zone,0))
    Score.cue("letter",-4.,1.32)

func finish(label):
    active=false
    started=false
    seek(origin)
    banner=label
    score_time=2.87
    Score.cue("return",-10.)

func success():
    var old=Journey.best_laps.get(zone,0)
    var result="新纪录" if old==0 or ticks<old else "完成"
    if result=="新纪录":Journey.best_laps[zone]=ticks
    finish("%s   %.2f 秒   ·   %s"%[result,ticks/60.,"金铃" if ticks<=run[4] else "银铃"])
    if Journey.best_laps.size()>=4 and not Journey.has("windrunner"):
        Journey.mark("windrunner")
        unlock()
        field.notify("四地风铃齐鸣    ·    获得奔跑特效「逐风星屑」")
    Journey.checkpoint()
    Score.cue("find",-5.,1.07)

func _physics_process(_delta):
    if not active:return
    if Travel.busy or field.mode!="free" or player.recovering:
        finish("")
        return
    if not started:
        if player.launches>before:started=true
        elif not near_start():finish("从风铃旁的金圈重新起跳")
        return
    ticks+=1
    if ticks>60*90:
        finish("风停了，再试一次吧")
        return
    if player.landings==landed:return
    landed=player.landings
    var ground=player.ground_ray.get_collider()
    var valid=false
    if zone=="ForestTrail" and placed==2:
        valid=ground!=null and ground.collision_layer==2 and field.here().z<=3. and absf(field.here().x-20.)<1.47 and absf(field.here().y)<.07
    else:
        valid=ground==field.world.frontier.plates[run[1]+placed][0]
    if not valid:
        finish("落在了圈外    ·    回到起点再试一次")
        return
    Score.cue("letter",-3.,.85*pow(2.,[0,2,4,7,9,12][placed]/12.))
    placed+=1
    if placed==run[2]:success()
    else:seek(Map.bell_landing(zone,placed))

func _process(dt):
    t+=dt
    score_time=maxf(0.,score_time-dt)
    circle.material_override.set_shader_parameter("beat",t*3.2)
    circle.visible=(active or field.here().distance_squared_to(origin)<81.) and not field.cam.scenic
    if stars.is_empty():return
    pulse-=dt
    if field.mode=="free" and player.can_act() and player.running and Score.motion and pulse<=0:
        var at=stars[star_index]
        at[0].position=field.here()+Vector3(.28*sin(t*5.),.22,.09)
        at[1]=.43
        at[0].show()
        star_index=(star_index+1)%stars.size()
        pulse=.055
    for slot in stars:
        if slot[1]<=0:continue
        slot[1]-=dt
        slot[0].position.y+=dt*.65
        slot[0].rotation.y+=dt*3.1
        slot[0].scale=Vector3.ONE*maxf(.001,.08*slot[1]/.43)
        if slot[1]<=0:slot[0].hide()
