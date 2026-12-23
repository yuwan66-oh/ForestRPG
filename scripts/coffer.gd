extends Node3D
const BOX=preload("res://assets/models/coffer.glb")
const CAP=preload("res://assets/models/chest_lid.glb")
const GLOW=preload("res://scripts/wick.gdshader")
var lid:Node3D
var opened:=false
var light:OmniLight3D
var seal:MeshInstance3D
var age:=0.

func _ready():
    add_child(BOX.instantiate())
    lid=CAP.instantiate()
    add_child(lid)
    lid.position=Vector3(0,.555,-.4)
    light=OmniLight3D.new()
    light.position.y=1.03
    light.light_color=Color("ffbf50")
    light.light_specular=0.
    light.omni_range=2.28
    add_child(light)
    seal=MeshInstance3D.new()
    seal.mesh=QuadMesh.new()
    seal.mesh.size=Vector2(1.02,1.02)
    seal.material_override=ShaderMaterial.new()
    seal.material_override.shader=GLOW
    seal.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
    seal.position=Vector3(0,.416,.536)
    add_child(seal)
    var body=StaticBody3D.new()
    add_child(body)
    var shape=CollisionShape3D.new()
    shape.shape=BoxShape3D.new()
    shape.shape.size=Vector3(1.23,1.18,.91)
    shape.position.y=.59
    body.add_child(shape)

func _process(delta):
    if opened:return
    age+=delta
    light.light_energy=.41+sin(age*3)*.11
    seal.scale=Vector3.ONE*(.91+.21*sin(age*3))

func open(animated=true):
    if opened:return
    opened=true
    seal.hide()
    if not animated:
        lid.rotation_degrees.x=-108
        light.light_energy=0
        return
    var t=create_tween().set_parallel()
    t.tween_property(lid,"rotation_degrees:x",-108.,.54).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_BACK)
    t.tween_property(light,"light_energy",2.6,.24)
    t.chain().tween_property(light,"light_energy",0.,.64)
