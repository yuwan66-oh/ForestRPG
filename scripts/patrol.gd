extends Node3D
## A short off-road orbit, deliberately clear of the entire central lane.
const Folk=preload("res://scripts/folk.gd")
const CENTER=Vector3(-2.4,0,-1.41)
const RADIUS=.96
var clock:=0.
var spirit:Sprite3D
var field
var proximity=INF
var grace:=.75
var dazed:=0.

func daze():
    dazed=4.
    spirit.modulate=Color("fff586")*1.41

func _ready():
    field=get_parent().get_parent().get_node("JourneyUI/Field")
    position=CENTER
    spirit=Folk.new().configure("spirit")
    add_child(spirit)
    spirit.scale=Vector3.ONE*1.23

func _physics_process(delta):
    if Travel.busy or field.mode!="free" or Score.ending:return
    if dazed>0.:
        dazed=maxf(0.,dazed-delta)
        if dazed<=0.:spirit.modulate=Color.WHITE
    else:clock+=delta
    grace=maxf(0.,grace-delta)
    var t=clock*1.31
    position=CENTER+Vector3(.58*cos(t),0,.83*sin(t))
    spirit.flip_h=sin(t)>.0
    proximity=position.distance_to(field.here())
    if grace<=0 and proximity<=RADIUS and field.player.can_act():
        field.mode="travel"
        field.lock(true)
        Journey.encounter="spirit"
        Journey.ambush=dazed>0.
        dazed=0.
        spirit.modulate=Color.WHITE
        Journey.respawn=Vector3(-.53,0,-1.56)
        Score.cue("parry",-6.)
        Travel.change(Travel.ARENA)
