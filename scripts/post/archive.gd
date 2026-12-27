extends "res://scripts/inn.gd"
## A fifth, enclosed interior. All nine steps are real book stacks on top
## of solid flooring. The puzzle can never remove a surface below the player.
const Roads=preload("res://scripts/post/roads.gd")
const WEST=[Vector3(-4.89,.90,2.91),Vector3(-6.41,1.8,.71),Vector3(-6.28,2.7,-1.85)]
const EAST=[Vector3(4.89,.90,2.91),Vector3(6.41,1.8,.71),Vector3(6.28,2.7,-1.85)]
const MID=[Vector3(0,.90,-.58),Vector3(0,1.8,-2.94),Vector3(0,2.7,-5.3)]
const NODES=["ten_left","ten_right","ten_core"]
const LABELS=["取雨页","取钟页","拨动星钟"]
const STORY=["rainpage","tollpage","bound"]
var m:
    get:return Journey.letters
var wheel
var lens
var field
var leaves:=[]
var books:=[]
var sheen:=[]
var built:=false
var now:=0.
var text_lights=[]
var center_glow
var flare:=0.

func _ready():
    forest=Node3D.new()
    forest.name="OpenFolio"
    add_child(forest)
    backdrop()
    place("ten_folio",0,0)
    Surfaces.soil(self,-9.4,-7.11,9.4,7.25,"timber")
    for s in [-1,1]:
        for h in [4.92,8.2]:
            place("ten_case",h*s,-7.04)
        for j in 4:
            var shelf=place("ten_case",s*9.43,-5.21+3.28*j,-90.*s)
            if j>=2:shelf.scale.y=.69 if j==2 else .47
        for j in 3:
            var x=4.13+j*1.98
            var lit=m.has("won%d"%(j+(3 if s>0 else 0)))
            var mark=place("ten_spire",s*x,-5.56,0,.81 if lit else .49)
            var dot=bulb(Vector3(mark.position.x,1.42,-4.94),1.24,3.4,Color("ffb355") if lit else Color("d08b64"))
            text_lights.append([dot,1.85 if lit else .82])
        for j in 3:
            var pos=Vector3(8.44*s,2.91,-3.94+j*4.08)
            text_lights.append([bulb(pos,1.74,5.2),1.92])
        block(s*9.16,0,.871,15.,8.)
        block(6.1*s,-5.57,5.27,.86,3.)
        block(s*5.97,7.17,7.49,.47,2.87)
        for j in 6:
            var i=j+(0 if s<0 else 6)
            if m.has("mail%d"%i):
                var page=place("ten_letter",s*(3.89+j*.87),-5.44,(-11.-j*2.)*s,.79)
                page.position.y=3.64
                books.append([page,3.61+.073*(j%2),.59*i])
    block(0,-6.97,20,.93,8.)
    block(0,7.24,5.1,.32,3.)
    place("ten_rose",0,-7.23)
    wheel=place("ten_iris",0,-6.62)
    wheel.position.y=4.92
    lens=bulb(Vector3(.0,4.26,-4.74),3.36,7.2,Color("55d5ff"))
    center_glow=bulb(Vector3(0,1.8,-.56),2.03,6.,Color("ffc054"))
    for s in [-1,1]:
        bulb(Vector3(s*3.1,2.43,4.67),1.71,4.8,Color("ff9c41"))
        var foot=place("ten_post",s*7.62,4.97,-14*s,.87)
        obstacle(foot,Vector3(.42,1.83,0),Vector3(0,.905,0),true)
    scatter()
    for i in 2:build(i)
    if have_pages():build(2)
    update()

func backdrop():
    var n=MeshInstance3D.new()
    n.name="SeaOfInk"
    n.mesh=QuadMesh.new()
    n.mesh.size=Vector2(2,2)
    n.material_override=ShaderMaterial.new()
    n.material_override.shader=preload("res://scripts/post/archive_sky.gdshader")
    n.material_override.set_shader_parameter("pace",1. if Score.motion else 0.)
    n.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
    n.extra_cull_margin=100.
    n.ignore_occlusion_culling=true
    add_child(n)

func have_pages():return m.has("rainpage") and m.has("tollpage")

func build(i:int):
    var trail=[WEST,EAST,MID][i]
    if i==2:built=true
    for j in 3:
        var top=trail[j]
        var count=(j+1)*2
        for k in count:
            var vol=place("ten_tome",top.x,top.z,0 if k==count-1 else 4*sin(3.47*k+j))
            vol.scale.y=.90/1.04
            if k%2==0 or i>0:
                for mesh in vol.find_children("*","MeshInstance3D",true,false):
                    for layer in mesh.mesh.get_surface_count():
                        var mat=mesh.get_active_material(layer)
                        var value=mat.resource_name
                        if "Red" in value or "Brick" in value or "Roof" in value:
                            var copy=mat.duplicate()
                            copy.albedo_color=Color(["b28adb","548ff3","9ad7d3"][i])
                            mesh.set_surface_override_material(layer,copy)
            vol.position.y=(k+1)*.45
        Surfaces.pad(self,"Stack",top.x,top.z,top.y,2.16,1.84,"timber",top.y)
    var v=trail[2]
    var page=place("ten_leaf",v.x,v.z-.46,0,.64)
    leaves.append(page)
    var power=bulb(v+Vector3(0,.96,-.38),1.69,3.,Color("ffad41"))
    sheen.append(power)
    if field:register(i)

func register(i):
    var v=[WEST,EAST,MID][i][2]
    field.record(NODES[i],v,LABELS[i],1.21,2.04,leaves[i])

func populate(f):
    field=f
    f.person("ten_binder",Vector3(2.43,0,1.2),2.17)
    f.objects.ten_binder.label="装订师岚页"
    f.record("ten_exit",Vector3(0,0,6.74),"回到森荫镇",2.02,.89)
    for i in leaves.size():register(i)
    update()

func available(id):
    if id not in NODES:return true
    return absf(field.here().y-2.7)<.16

func update():
    if have_pages() and not built:build(2)
    if field:
        for i in leaves.size():
            if m.has(STORY[i]):field.objects[NODES[i]].label=["重读雨页","重读钟页","重读归页"][i]
    for i in leaves.size():sheen[i].light_color=Color("6cf3ee") if m.has(STORY[i]) else Color("ffac46")

func reveal():
    flare=1.
    Score.cue("ten_dawn",-8.,.86)
    update()

func scatter():
    var flakes=CPUParticles3D.new()
    var art=QuadMesh.new()
    art.size=Vector2(.047,.082)
    var ink=StandardMaterial3D.new()
    ink.transparency=BaseMaterial3D.TRANSPARENCY_ALPHA
    ink.billboard_mode=BaseMaterial3D.BILLBOARD_ENABLED
    ink.vertex_color_use_as_albedo=true
    ink.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED
    ink.metallic_specular=0.
    ink.roughness=1.
    ink.texture_filter=BaseMaterial3D.TEXTURE_FILTER_NEAREST
    ink.albedo_color=Color(2.36,1.44,.58,.85)
    art.material=ink
    flakes.mesh=art
    flakes.position=Vector3(0,2.39,0)
    flakes.emission_shape=CPUParticles3D.EMISSION_SHAPE_BOX
    flakes.emission_box_extents=Vector3(9,3.1,7.)
    flakes.direction=Vector3(.45,1,0)
    flakes.gravity=Vector3.ZERO
    flakes.spread=36.
    flakes.initial_velocity_min=.14
    flakes.initial_velocity_max=.39
    flakes.scale_amount_min=.28
    flakes.scale_amount_max=1.26
    flakes.amount=98 if Score.quality>=2 else 62
    flakes.lifetime=7.
    flakes.preprocess=4.
    flakes.randomness=.81
    flakes.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
    flakes.speed_scale=1. if Score.motion else .29
    var fade=Gradient.new()
    fade.colors=PackedColorArray([Color(1,1,1,0),Color.WHITE,Color.WHITE,Color(1,1,1,0)])
    fade.offsets=PackedFloat32Array([0.,.2,.64,1.])
    flakes.color_ramp=fade
    add_child(flakes)

func _process(dt):
    if not wheel:return
    now+=dt*(1. if Score.motion else .23)
    flare=maxf(0.,flare-.44*dt)
    wheel.rotation.z-=dt*(.071 if Score.motion else .01)*(2.34 if m.has("bound") else 1.)+dt*flare*2.
    lens.light_energy=2.84+.38*sin(now*1.71)+.94*flare
    center_glow.light_color=Color("ffd685") if not m.has("bound") else Color("83f8ff")
    center_glow.light_energy=2.19+.51*sin(now*2.16)+1.3*flare
    var i=0
    for leaf in leaves:
        leaf.position.y=3.33+.106*cos(now*2.07+i)
        leaf.rotation.y=.22*sin(now*1.12+float(i))
        sheen[i].light_energy=1.39+.25*sin(now*3.04+i)
        i+=1
    for b in books:
        b[0].position.y=b[1]+.18*sin(now*1.65+b[2])
        b[0].rotation.z=.094*sin(now*1.62+b[2])
    for c in text_lights:c[0].light_energy=c[1]*(1.+.06*cos(now*9.7+c[1]))
