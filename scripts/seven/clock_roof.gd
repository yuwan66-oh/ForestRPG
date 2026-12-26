extends RefCounted
## A suspended observatory. The hand positions are keyed to the combat clock.
const Curtain=preload("res://scripts/seven/clocksky.gdshader")
const Haze=preload("res://scripts/battle/haze.gdshader")
var stage
var hands=[]
var wheels=[]
var skies=[]
var lamps=[]
var time:=0.
var active:=0.
var snow:MultiMeshInstance3D
var flakes=[]

func piece(id:String,at:Vector3,s:=1.,spin:=0.):
    var ob=Travel.cached("res://assets/models/seven_"+id+".glb").instantiate()
    stage.add_child(ob)
    ob.position=at
    ob.rotation_degrees.y=spin
    ob.scale=Vector3.ONE*s
    return ob

func setup(parent):
    stage=parent
    piece("zodiac",Vector3.ZERO)
    piece("clock",Vector3(3.38,-1.51,-11.61),1.26)
    for id in ["hour","minute"]:
        hands.append(piece(id,Vector3(3.38,3.012,-9.36+hands.size()*.161),1.26))
    for a in [0.,PI*.5,-PI*.5,PI]:
        var pos=Vector3(0,9.,-25.3).rotated(Vector3.UP,a)
        var curtain=stage.sheet(stage,Vector2(109,57),pos,Curtain)
        curtain.rotation.y=a
        skies.append(curtain.material_override)
    for s in [-1,1]:
        piece("ruin",Vector3(s*7.54,-1.51,-12.3),1.93,-17.*s)
        for j in 4:
            var at=Vector3(s*(4.72+j*3.43),-2.54,-16.64+j*.84)
            piece("pine",at,1.38+.11*j,j*-26.)
        for n in 3:
            var data=[[6.02,1.78,-10.36,1.26],[9.28,4.2,-11.,.86],[12.12,1.11,-8.,1.58]][n]
            var wheel=piece("escapement",Vector3(s*data[0],data[1],data[2]),data[3])
            wheel.rotation.x=PI/2.
            wheels.append(wheel)
        for j in 3:
            var at=Vector3(s*[7.42,8.53,5.57][j],0.,[-4.46,1.8,-6.81][j])
            if j!=1:piece("toll",at,.86 if j==2 else 1.2,-21.*s)
            else:piece("post",at,1.3)
            lamps.append(stage.light(at+Vector3.UP*1.95,Color("70cafa"),1.66,4.92))
        for j in 9:
            var angle=(j-6)*.13
            var at=Vector3(cos(angle)*8.95*s,-.06,sin(angle)*8.95)
            piece("crystal",at,.44+.52*absf(sin(j*2.31)),38.*j)
    stage.shadow=stage.pool(stage.stag.get_parent(),Vector2(4.21,1.83))
    stage.pool(stage.hero.get_parent(),Vector2(1.42,.61))
    stage.halo=stage.sheet(stage.stag.get_parent(),Vector2(8.56,6.67),Vector3(0,2.57,-.26),Haze)
    stage.light(Vector3(3.38,3.7,-7.12),Color("5de4ff"),3.17,6.84)
    stage.light(Vector3(3.45,1.24,1.69),Color("ffba58"),2.72,3.19)
    snowfall()

func snowfall():
    snow=MultiMeshInstance3D.new()
    snow.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
    var batch=MultiMesh.new()
    var box=BoxMesh.new()
    var mat=StandardMaterial3D.new()
    mat.roughness=1.
    mat.metallic_specular=0.
    mat.texture_filter=BaseMaterial3D.TEXTURE_FILTER_NEAREST
    mat.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED
    mat.albedo_color=Color("b1e3ff")
    box.material=mat
    batch.mesh=box
    batch.transform_format=MultiMesh.TRANSFORM_3D
    batch.instance_count=143
    snow.multimesh=batch
    stage.add_child(snow)
    for i in batch.instance_count:
        var at=Vector3(stage.rng.randf_range(-13.,13.),stage.rng.randf_range(.2,10.72),stage.rng.randf_range(-14.8,-.62))
        flakes.append(at)

func tick(dt):
    time+=dt
    var rules=stage.get_parent().rules
    var fixed=rules.shield<=0
    active=lerpf(active,1. if rules.charging else 0.,1.-exp(-dt*4.))
    var energy=.19 if fixed else (1.21+2.51*active+.35*cos(time*3.1))
    var rate=1. if Score.motion else .32
    for i in wheels.size():
        if fixed:continue
        var gear=wheels[i]
        gear.rotate_object_local(Vector3.UP,(1. if i%2 else -1.)*dt*rate*(.17+active*.48))
    for i in hands.size():
        var f=rules.beats/float(rules.span()) if not fixed else 0.
        var angle=TAU*f if i==0 else (-TAU*(1.-f)*.25)
        hands[i].rotation.z=lerp_angle(hands[i].rotation.z,angle,1.-exp(-dt*4.))
    for l in lamps:
        l.light_energy=energy
        l.light_color=Color("76dbff").lerp(Color("fe7893"),active)
    for i in flakes.size():
        var p=flakes[i]
        var at=Vector3(p.x+sin(time*rate*.96+i)*.85,fposmod(p.y-time*rate*(.58+.21*(i%5)),10.9),p.z)
        var s=.018+.008*(i%4)
        snow.multimesh.set_instance_transform(i,Transform3D(Basis.IDENTITY.scaled(Vector3(s,s*1.23,s)),at))

func sky():
    var phase=stage.phase
    stage.env.ambient_light_color=Color("7795cc").lerp(Color("ad82ef"),phase)
    stage.env.ambient_light_energy=.52
    stage.env.fog_light_color=Color("5573cb").lerp(Color("9758d7"),phase)
    stage.env.fog_density=.008
    stage.env.fog_light_energy=.62
    stage.sun.light_color=Color("a0ccff").lerp(Color("e39eff"),phase)
    stage.sun.light_energy=.64
    for material in skies:
        material.set_shader_parameter("midnight",phase)
        material.set_shader_parameter("motion",1. if Score.motion else .2)
