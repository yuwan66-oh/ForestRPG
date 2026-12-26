extends MeshInstance3D
const Zenith=preload("res://scripts/growth/zenith.gd")
var clock:=0.
var world_gate:=false
var glow
var initial=-1

func disk(parent:Node3D,size:float,tint:Color):
    mesh=QuadMesh.new()
    mesh.size=Vector2.ONE*size
    material_override=ShaderMaterial.new()
    material_override.shader=preload("res://scripts/growth/starchart.gdshader")
    material_override.set_shader_parameter("hue",tint)
    cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
    parent.add_child(self)

func entrance(f):
    world_gate=true
    var dial=f.world.module("eight_dial").instantiate()
    f.actors.add_child(dial)
    dial.position=Zenith.GATE
    f.world.obstacle(dial,Vector3(3.6,2.83,.93),Vector3(0,1.415,0))
    f.world.frontier.silhouette(dial,Vector3(0,1.58,0),Vector3(3.86,3.27,1.14))
    f.record("zenith",Zenith.GATE,"星穹深渊",2.94,3.71,dial)
    glow=f.world.frontier.illum(Zenith.GATE+Vector3(0,1.44,.75),"84c6ff",1.3,3.41)
    disk(dial,2.25,Color("7e91e9"))
    position=Vector3(0,1.445,.032)
    material_override.set_shader_parameter("full",true)
    update_dial()

func update_dial():
    var lit=Zenith.requirements(Journey).count(true)
    if lit==initial:return
    initial=lit
    material_override.set_shader_parameter("settled",float(lit))
    var c=Color("79edff") if lit==5 else Color("9872ff")
    material_override.set_shader_parameter("hue",c)
    glow.light_color=c
    glow.light_energy=1.15+lit*.19

func glimmer(boss:Node3D,index:int):
    var size=[5.24,6.42,6.93,6.84][index]
    disk(boss,size,Color(Zenith.COLORS[index]))
    position=Vector3(0,size*.365,-1.12)
    rotation_degrees.x=-11.
    material_override.set_shader_parameter("weight",.72)

func _process(dt):
    if Travel.busy:return
    var step=clock
    clock+=dt
    if world_gate and int(step*3)!=int(clock*3):update_dial()
    material_override.set_shader_parameter("clock",clock if Score.motion else 0.)
