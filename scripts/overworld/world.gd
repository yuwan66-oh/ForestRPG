extends Node3D
## A fixed frame for every outdoor physics step. Sectors are never reparented,
## replaced or translated after _ready; crossing changes only the active journal.
const Geo=preload("res://scripts/overworld/geography.gd")
const Atlas=Geo.Atlas
const Relief=preload("res://scripts/overworld/terrain.gd")
const Climate=preload("res://scripts/overworld/climate.gd")
var terrain:=Relief.new()
var passes:=preload("res://scripts/overworld/passes.gd").new()
var climate:=Climate.new()
var streaming:=preload("res://scripts/overworld/streaming.gd").new()
var zones:={}
var fields:={}
var light_mix:=Vector3.ZERO
var trees:=[]
var houses:=[]
var region:="Main"
var field
var visits:=0
var stamps:=0
var region_pending:=false
@onready var player=$Player
@onready var cam=$Camera3D

func _ready():
    name="Overworld"
    terrain.name="Relief"
    add_child(terrain)
    climate.bind(self)
    for id in Atlas.OUTDOORS:
        var sector=Travel.cached(Atlas.PATH[id]).instantiate()
        climate.register(sector)
        # Reuse each scene's authoring environment, never add duplicate actors,
        # cameras or lights to the live tree (even for a single physics tick).
        for key in ["Player","Camera3D","WorldEnvironment","Sun"]:
            sector.get_node(key).free()
        sector.position=Geo.HOME[id]
        sector.set_meta("sector",true)
        sector.continent=self
        zones[id]=sector
        add_child(sector)
        trees.append_array(sector.trees)
        houses.append_array(sector.houses)
    passes.name="Passes"
    add_child(passes)
    if Travel.destination in zones:region=Travel.destination
    climate.update(self,true)

func mount():
    for id in zones:
        var f=Journey.mount_field(zones[id])
        fields[id]=f
        activate(f,false)
    select(region,false)
    field.arrive()
    streaming.prepare(self)

func activate(f,on:bool):
    f.mode="free" if on else "asleep"
    var layer=f.get_parent()
    layer.visible=on
    layer.process_mode=Node.PROCESS_MODE_INHERIT if on else Node.PROCESS_MODE_DISABLED
    if on:
        f.extras.apply_labels()
        if f.place=="Main" and f.extras.skyfire.is_empty() and (Journey.has("orrery") or Journey.has("moth")):f.extras.festival()
        if Journey.has("windrunner"):f.bells.unlock()
        f.pulse.refresh()
    else:
        f.nearby=""
        f.homing=-1.
        f.ttl=0.
        if f.bells.active:f.bells.finish("已离开赛道")

func select(id:String,announce:=true):
    var old=field
    if old==fields[id]:return
    if old:
        activate(old,false)
        old.refresh_wildlife(false)
    region=id
    field=fields[id]
    if old:
        field.pulse.cooldown=old.pulse.cooldown
        field.pulse.save_on_landing=old.pulse.save_on_landing
        old.pulse.save_on_landing=false
    Journey.enter_region(id)
    activate(field,true)
    cam.inspect_at=null
    visits+=1
    if announce:
        region_pending=true
        Travel.caption_at(id)

func step_at(at:Vector3)->String:
    return terrain.step(at,region)

func after_stride():
    if not field:return
    var next=Geo.region(player.position,region)
    if next!=region:select(next)
    if region_pending and not player.airborne and player.is_on_floor():
        region_pending=false
        stamps+=1
        Journey.checkpoint()

func arrive(id:String,where:Vector3,look:Vector2):
    select(id,false)
    player.mark_spawn(where)
    player.face(look)
    field.mode="free"
    field.homing=-1.
    field.nearby=""
    field.ttl=0. if field.toast.is_empty() else field.ttl
    cam.inspect_at=null
    cam.scenic=false
    cam.snap()
    climate.update(self,true)
    streaming.tick(self,true)
    region_pending=false

func lookout()->Vector2:
    # Perches gaze toward the next actual skyline. Never put a model in the
    # camera or substitute a painted backdrop.
    var p=player.position-Geo.HOME[region]
    # A jump on a narrow ledge must not swing the view around mid-flight.
    var footing=player.last_ground-Geo.HOME[region].y if player.airborne else p.y
    var lift=smoothstep(2.3,5.46,footing)
    match region:
        "Windward":return Vector2(lift,.14)
        "Ridge":
            # From the ice the tower should fit from the first step to the dial.
            # At the top turn south to look back at the windmills.
            var lake=1.-smoothstep(5.5,15.5,Vector2(p.x,p.z+4.).length())
            return Vector2(lerpf(.68*lake,1.,lift),2.54*lift)
        "Harbor":return Vector2(lift*1.21,-.195)
    return Vector2(lift*.51,-.42)

func _process(_delta):
    climate.update(self)
    streaming.tick(self)
