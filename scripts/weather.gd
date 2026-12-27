extends Node3D
## Lightweight scenery effects. Wind only rotates a GLB's visual child, never
## the transform used by its collision body or the camera occlusion test.
const LEAF=preload("res://assets/models/amberleaf.glb")
const DROP=preload("res://assets/models/glint.glb")
var wind=[]
var age:=0.0
var trail:=false
var skies=[]
var water:ShaderMaterial
var leaves:MultiMesh
var drops:MultiMesh
var data=[]
var quality:=-1
var rng:=RandomNumberGenerator.new()
var mounted:=false
@onready var world=get_parent()
@onready var cam:Camera3D=(world.continent if world.continent else world).get_node("Camera3D")

func _ready():
    build.call_deferred()

func bunch(scene,count:int,id:String) -> MultiMesh:
    var model=scene.instantiate()
    var ref=model.find_children("*","MeshInstance3D",true,false)[0]
    var batch=MultiMesh.new()
    batch.transform_format=MultiMesh.TRANSFORM_3D
    batch.instance_count=count
    batch.mesh=ref.mesh
    model.free()
    var node=MultiMeshInstance3D.new()
    node.name=id
    node.multimesh=batch
    node.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
    add_child(node)
    return batch

func veil(shader:Shader,pos:Vector3,size:Vector2,tilt:Vector3)->ShaderMaterial:
    var pane=MeshInstance3D.new()
    pane.mesh=QuadMesh.new()
    pane.mesh.size=size
    pane.material_override=ShaderMaterial.new()
    pane.material_override.shader=shader
    pane.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
    add_child(pane)
    pane.position=pos
    pane.rotation_degrees=tilt
    return pane.material_override

func build():
    if not is_inside_tree():return
    rng.seed=7093
    trail=world.name=="ForestTrail"
    for item in world.forest.get_children():
        var asset=item.scene_file_path.get_file()
        if asset not in ["oak.glb","shrub.glb","wildflowers.glb"] or not item.visible:continue
        var meshes=item.find_children("*","MeshInstance3D",true,false)
        if meshes.is_empty():continue
        var power=.0085 if asset=="oak.glb" else .071 if asset=="shrub.glb" else .14
        wind.append([meshes[0],meshes[0].basis,item.position,.42*item.position.x+.35*item.position.z,power])
    var pos=Vector3(0,-.16,6) if trail else Vector3(0,.637,0)
    water=veil(preload("res://scripts/water.gdshader"),pos,Vector2(72 if world.continent else 93,6) if trail else Vector2(2.56,2.56),Vector3(-90,0,0))
    water.set_shader_parameter("creek",trail)
    drops=bunch(DROP,84 if trail else 112,"Ripples" if trail else "Splash")
    leaves=bunch(LEAF,75 if trail else 112,"Leaves")
    for i in leaves.instance_count:
        var x=rng.randf_range(-9,9) if trail else rng.randf_range(-18,18)
        var z=rng.randf_range(-19,19) if trail else rng.randf_range(-14,13)
        data.append([Vector3(x,0,z),rng.randf(),rng.randf_range(.71,1.26),rng.randf_range(.47,1.03)])
    var beams=[[-5.4,10.4,2.4],[4.4,6,2.1],[-1.6,-3.5,3.8],[6.3,-11.5,2.6],[-3.6,-13,2.4]] if trail else [[-7,-3,3.4],[5.2,-4.2,3.8],[-2,1.3,1.55],[9,2.5,2.25],[-12,8,2.6],[-1.9,-9,2.2]]
    for p in beams:
        var ray=veil(preload("res://scripts/sunshaft.gdshader"),Vector3(p[0],4.3,p[1]),Vector2(p[2],11.8),Vector3(0,0,-24))
        ray.set_shader_parameter("color",Color("85dfff" if trail else "ffde98"))
        skies.append(ray)
    mounted=true
    _process(0)

func view_changed():
    quality=Score.quality
    if not world.continent:
        var env=world.get_node("WorldEnvironment").environment
        env.volumetric_fog_enabled=quality==2
        env.volumetric_fog_density=.00105 if trail else .00086
        env.volumetric_fog_albedo=Color("5179a2" if trail else "ffffc9")
        env.volumetric_fog_length=39
        env.volumetric_fog_detail_spread=2
        env.volumetric_fog_ambient_inject=.1
        world.get_node("Sun").light_volumetric_fog_energy=1.67
    for ray in skies:ray.set_shader_parameter("intensity",(.072 if trail else .085) if quality>0 else .043)
    leaves.visible_instance_count=int(leaves.instance_count*[.38,.72,1.][quality])

func fountain():
    for i in 8:
        var a=PI*i/4.
        var out=Vector3(cos(a),0,sin(a))
        for j in 14:
            var t=fposmod(age*(1.86 if j<6 else 2.44)+j*.173+i*.26,1.)
            var p=out*(.67+.39*t)+Vector3.UP*(1.711-1.043*t*t)
            var s=.065
            if j>=6:
                var side=out.cross(Vector3.UP)*sin(j*12.5+i*.83)*t*.18
                p=out*(1.04+.17*t)+side+Vector3.UP*(.641+(.52+.44*sin(j*1.21))*t*(1.-t))
                s=.048*(1.-t*.63)
            var basis=Basis.IDENTITY.scaled(Vector3(s,s*1.38,s))
            drops.set_instance_transform(i*14+j,Transform3D(basis,p))

func creek():
    for i in drops.instance_count:
        var t=age*(.76+.22*sin(i*81.))+i*21.38
        var x=fposmod(i*4.312+age*.31,24.)-12.
        var z=(3.4 if i%2==0 else 8.6)+.31*sin(i*62.+age*.38)
        var scale=maxf(.001,.057*pow(maxf(0,sin(t*3.1)),3.))
        if abs(x)<1.75:scale=.001
        var at=Vector3(x,-.108+.17*abs(sin(t*.86)),z)
        drops.set_instance_transform(i,Transform3D(Basis.IDENTITY.scaled(Vector3(scale*2,scale*.68,scale)),at))

func _process(delta):
    if not mounted:return
    if quality!=Score.quality:view_changed()
    age+=delta*(1.0 if Score.motion else .42)
    for n in skies.size():skies[n].set_shader_parameter("age",age+n*3.77)
    water.set_shader_parameter("age",age)
    if trail:creek()
    else:fountain()
    var center=world.to_local(cam.global_position)-cam.basis.z*19.5
    for entry in wind:
        if entry[2].distance_squared_to(center)>450:continue
        var sway=sin(age*1.46+entry[3])*.6+sin(age*.95-entry[3]*.6)*.4
        entry[0].basis=Basis(Vector3(0,0,1),entry[4]*sway)*entry[1]
    for i in leaves.visible_instance_count:
        var d=data[i]
        var cycle=fposmod(d[1]+age*d[2]*.137,1.)
        var base=TAU*cycle
        var at=d[0]+Vector3(1.27*sin(base+i*4.1)+cycle*2.2,6.*(1.-cycle),.68*cos(base*2+i*4.2))
        var size=d[3]*smoothstep(0,.08,cycle)*(1-smoothstep(.91,1.,cycle))
        var pose=Basis.from_euler(Vector3(.8*sin(base*3),base*2.+i,base*2.2+i*.63))
        leaves.set_instance_transform(i,Transform3D(pose.scaled(Vector3.ONE*maxf(size,.001)),at))
