extends Node3D

const MESHES = {
    "floor":preload("res://assets/models/underwood.glb"),
    "bowl":preload("res://assets/models/votive.glb"),
    "circle":preload("res://assets/models/sanctum.glb"),
    "tree":preload("res://assets/models/elderheart.glb"),
    "spire":preload("res://assets/models/stele.glb"),
    "column":preload("res://assets/models/broken_pillar.glb"),
    "oak":preload("res://assets/models/oak.glb"),
    "bush":preload("res://assets/models/shrub.glb"),
    "caps":preload("res://assets/models/caps.glb"),
    "trail":preload("res://assets/models/glen.glb"),
    "log":preload("res://assets/models/log.glb"),
    "lantern":preload("res://assets/models/lantern.glb"),
    "rock":preload("res://assets/models/boulder.glb")
}
var rng := RandomNumberGenerator.new()
var time := 0.0
var phase := 0.0
var clearing:=false
var camp
var roof
var moon:=false
var previous_phase := -1.0
var peace:=0.
var previous_peace:=-1.
var curtains := []
var lights := []
var shadow:MeshInstance3D
var halo:MeshInstance3D
@onready var env:Environment = $"../WorldEnvironment".environment
@onready var sun:DirectionalLight3D = $"../Sun"
@onready var stag:Sprite3D = $"../Stag/Art"
@onready var hero:AnimatedSprite3D = $"../Player/Art"

func item(id:String,pos:Vector3,s:=1.0,angle:=0.0) -> Node3D:
    var n = MESHES[id].instantiate()
    add_child(n)
    n.position=pos
    n.scale=Vector3.ONE*s
    n.rotation_degrees.y=angle
    return n

func light(pos:Vector3, tint:Color, power:float, reach:float) -> OmniLight3D:
    var l=OmniLight3D.new()
    add_child(l)
    l.position=pos
    l.light_color=tint
    l.light_specular=0
    l.light_energy=power
    l.omni_range=reach
    return l

func sheet(parent:Node3D, size:Vector2, pos:Vector3, shader:Shader) -> MeshInstance3D:
    var node=MeshInstance3D.new()
    node.mesh=QuadMesh.new()
    node.mesh.size=size
    node.material_override=ShaderMaterial.new()
    node.material_override.shader=shader
    node.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
    parent.add_child(node)
    node.position=pos
    return node

func pool(parent:Node3D,size:Vector2) -> MeshInstance3D:
    var m=sheet(parent,size,Vector3(0,.021,0),preload("res://scripts/battle/haze.gdshader"))
    m.rotation_degrees.x=-90
    return m

func dust():
    var swarm=CPUParticles3D.new()
    swarm.name="Fireflies"
    var mesh=BoxMesh.new()
    mesh.size=Vector3.ONE*.049
    var mat=StandardMaterial3D.new()
    mat.roughness=1.0
    mat.metallic_specular=0
    mat.texture_filter=BaseMaterial3D.TEXTURE_FILTER_NEAREST
    mat.emission_enabled=true
    mat.emission=Color("ffcd65")
    mat.emission_energy_multiplier=4.0
    mesh.material=mat
    swarm.mesh=mesh
    swarm.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
    swarm.amount=210
    swarm.lifetime=6
    swarm.preprocess=6
    swarm.emission_shape=CPUParticles3D.EMISSION_SHAPE_BOX
    swarm.emission_box_extents=Vector3(12,2.75,8)
    swarm.gravity=Vector3.ZERO
    swarm.direction=Vector3.UP
    swarm.spread=73
    swarm.initial_velocity_min=.12
    swarm.initial_velocity_max=.52
    swarm.scale_amount_min=.28
    swarm.position=Vector3(0,2.84,-2)
    add_child(swarm)

func glade():
    # A clearing on the dry part of the trail. Keep the sunken river out of
    # all three camera frusta, including the low enemy close-up.
    item("trail",Vector3(0,0,11.5))
    for s in [-1,1]:
        for j in 6:
            item("oak",Vector3(s*(11+rng.randf_range(-1.6,.8)),-.47,-17+4.4*j),rng.randf_range(.93,1.61),j*36)
            item("oak",Vector3(s*(1.+j*3.35),-.29,-12+rng.randf_range(-3.,1.7)),rng.randf_range(1.,1.63),j*71)
        item("log",Vector3(s*5.1,0,-5.7),1.09,s*34.)
        item("lantern",Vector3(s*7.,0,1.75),.84)
        light(Vector3(s*7,2,1.75),Color("ffac56"),2.72,3.6)
    for j in 76:
        var t=TAU*j/76
        var at=Vector3(8.53*cos(t),-.05,6.8*sin(t))
        at.z+=rng.randf_range(-.86,.69)
        item("bush" if j%5 else "rock",at,rng.randf_range(.56,1.5),j*33)
    for v in [Vector3(-4.76,0,-3.4),Vector3(5.33,0,-3.24),Vector3(1.7,0,-6),Vector3(-1.88,0,-6.9),Vector3(-6.05,0,2.24),Vector3(5.83,0,3.8)]:
        item("caps",v,1.32,rng.randf_range(0,100))
        light(v+Vector3.UP*.74,Color("42ffde"),2.63,3.09)
    stag.texture=preload("res://assets/characters/folk/spirit.png")
    stag.hframes=6
    stag.offset=Vector2(0,28)
    stag.pixel_size=.047
    stag.flip_h=true
    shadow=pool(stag.get_parent(),Vector2(1.98,.85))
    pool(hero.get_parent(),Vector2(1.42,.65))
    halo=sheet(stag.get_parent(),Vector2(5.44,4.86),Vector3(0,1.93,-.26),preload("res://scripts/battle/haze.gdshader"))
    light(Vector3(-3.12,1.33,-.88),Color("6dfce7"),3.12,4.)
    light(Vector3(2.69,1.43,1.35),Color("ffb34e"),2.36,3.5)
    dust()

func relic(id:String,at:Vector3,s=1.,yaw=0.):
    var m=Travel.cached("res://assets/models/six_"+id+".glb").instantiate()
    add_child(m)
    m.position=at
    m.scale=Vector3.ONE*s
    m.rotation_degrees.y=yaw
    return m

func shrine():
    relic("grotto",Vector3(0,-.039,13.31))
    var dais=relic("rune",Vector3(-3.15,-.106,-.8),3.12)
    dais.scale.y=.48
    var plate=relic("rune",Vector3(3.45,-.101,1.22),1.29)
    plate.scale.y=.46
    for i in range(5):
        var x=(i-2)*7.6
        relic("scar",Vector3(x,-.26,-18.53),2.24,i*47)
    relic("vault",Vector3(.27,-.1,-8.39),1.28)
    for s in [-1,1]:
        for j in 6:
            var p=[[9.76,1.69,.84],[8.06,-1.46,1.04],[8.52,-4.62,1.12],[6.51,-7.36,.91],[4.19,-9.62,.64],[1.57,-10.74,.77]][j]
            var at=Vector3(s*p[0],-.031,p[1])
            var crystal=relic("amethyst" if j%2 else "beryl",at,p[2],38*j)
            for m in crystal.find_children("*","MeshInstance3D",true,false):
                for k in m.mesh.get_surface_count():
                    var mat=m.get_active_material(k)
                    if not mat.emission_enabled:continue
                    var softer=mat.duplicate()
                    softer.emission_energy_multiplier=.49
                    softer.albedo_color=Color(.67,.72,.92)
                    m.set_surface_override_material(k,softer)
            lights.append(light(at+Vector3(0,1.67,.45),Color("73eced"),1.42,3.87))
        for j in 14:
            var at=Vector3(s*rng.randf_range(6.8,10.4),0.,rng.randf_range(-8.75,3.11))
            relic("bells",at,rng.randf_range(.56,1.41),j*26)
        relic("parasols",Vector3(6.93*s,-.04,-5.54),1.1)
        light(Vector3(2.87*s,2.53,-7.41),Color("9184ff"),4.8,6.1)
    shadow=pool(stag.get_parent(),Vector2(3.57,1.69))
    pool(hero.get_parent(),Vector2(1.42,.65))
    halo=sheet(stag.get_parent(),Vector2(7.03,6.2),Vector3(0,2.88,-.5),preload("res://scripts/battle/haze.gdshader"))
    light(Vector3(3.14,1.41,1.84),Color("ffaf41"),3.31,4.53)
    var curtain=sheet(self,Vector2(34,14),Vector3(.0,3.72,-11.),preload("res://scripts/battle/aurora.gdshader"))
    curtains.append(curtain)
    dust()

func _ready():
    rng.seed=850
    if Journey.encounter=="ray":
        roof=preload("res://scripts/post/night_roost.gd").new()
        roof.setup(self)
        return
    if Journey.encounter=="owl":
        roof=preload("res://scripts/seven/clock_roof.gd").new()
        roof.setup(self)
        return
    moon=Journey.encounter=="moth"
    if moon:
        shrine()
        return
    if Journey.hard:phase=1.
    if Journey.encounter in Journey.Guide.SPECIES:
        clearing=true
        camp=preload("res://scripts/seven/encampment.gd").new()
        camp.setup(self,Journey.wild_region,Journey.encounter)
        return
    clearing=Journey.encounter=="spirit"
    if clearing:
        glade()
        return
    item("circle",Vector3.ZERO)
    item("floor",Vector3.ZERO)
    for i in 28:
        item("bush", Vector3(rng.randf_range(-7.8,7.8),-.07,rng.randf_range(-9.8,-7.75)),rng.randf_range(.86,1.69),i*68)
    for s in [-1,1]:
        var base=Vector3(7.25*s,0,2.5)
        item("bowl",base,.88)
        light(base+Vector3.UP*1.8,Color("ff8830"),4.5,4.1)
    item("tree",Vector3(0,-.96,-11.8),1.27)
    for side in [-1,1]:
        for j in range(8):
            # Leave a corridor for the orbit, especially behind the camera's
            # left shoulder at -28 degrees. The nearest crown spans 12.76 m.
            var setback=5.8 if side<0 and j==7 else maxf(0.,j-4.)*.49
            var edge=11.8+rng.randf_range(-.75,.75)+setback
            item("oak",Vector3(side*edge,-1.45,-19+j*3.9),rng.randf_range(1.15,1.92),j*71)
        for j in range(4):
            item("oak",Vector3(side*(1+3.44*j),-1,-17.8),1.92,j*78)
        for p in [[7.40,-5.58,1.03],[8.8,-1.65,.86],[7.5,4.5,.55]]:
            var v=Vector3(side*p[0],0,p[1])
            item("spire" if p[2]>.7 else "column",v,p[2],-side*19)
            lights.append(light(v+Vector3(0,2,1),Color("42dfce"),1.58,3.75))
        for p in [[3.52,-8.24,.87],[8.32,-3.45,.88],[8.92,1.46,.75],[5.66,6.95,.88]]:
            item("column",Vector3(side*p[0],0,p[1]),p[2],side*34)
    for i in 114:
        var a=i*TAU/114
        var r=rng.randf_range(8.34,10.55)
        var v=Vector3(r*cos(a),-.12,r*sin(a))
        if i%6==0 and i!=78:
            item("caps",v+Vector3.UP*.09,1.12)
        else:
            item("rock" if i%4==0 else "bush",v,rng.randf_range(.41,1.16),i*51)
    for i in 4:
        var c=sheet(self,Vector2(39,18),Vector3(0,4,-13.6),preload("res://scripts/battle/aurora.gdshader"))
        if i==3:
            c.position=Vector3(-1,3.7,-6.05)
            c.mesh.size=Vector2(29,10)
        elif i>0:
            c.rotation_degrees.y=90 if i==1 else -90
            c.position=Vector3(-11 if i==1 else 11,3,-4)
        curtains.append(c)
    light(Vector3(0,3.5,-7.1),Color("3dc8c7"),4.2,6.3)
    light(Vector3(3,1.72,1.4),Color("ffb34e"),2.26,3.6)
    light(Vector3(-3.15,2.76,-.85),Color("77f6d2"),2.28,4.4)
    shadow=pool(stag.get_parent(),Vector2(3.4,1.33))
    pool(hero.get_parent(),Vector2(1.42,.65))
    halo=sheet(stag.get_parent(),Vector2(6.1,6.5),Vector3(0,3,-.5),preload("res://scripts/battle/haze.gdshader"))
    dust()

func _process(delta):
    time+=delta
    if roof:
        roof.tick(delta)
        if not is_equal_approx(previous_phase,phase):roof.sky()
        previous_phase=phase
        return
    if clearing:
        if camp:camp.rock(delta)
        stag.frame=int(time*7)%6
        var breath=sin(time*2.38)
        stag.scale.y=1.0+.009*breath
        stag.position.y=.058+.046*breath if not camp or Journey.encounter=="bee" else .018
        shadow.scale=Vector3.ONE*(1.0-.045*breath)
        var tint=Color("45f4bd").lerp(Color("ad75ff"),phase)
        tint.a=.07+.02*breath
        halo.material_override.set_shader_parameter("tint",tint)
    if is_equal_approx(previous_phase,phase) and is_equal_approx(previous_peace,peace):return
    previous_phase=phase
    previous_peace=peace
    env.ambient_light_color=Color("829cce").lerp(Color("9981ff"),phase).lerp(Color("d8c2a3"),peace)
    env.fog_light_color=Color("427089").lerp(Color("7156bc"),phase).lerp(Color("e59e65"),peace)
    env.sky.sky_material.sky_horizon_color=Color("4e9491").lerp(Color("9766ee"),phase).lerp(Color("ffd79f"),peace)
    env.sky.sky_material.sky_top_color=Color("11233b").lerp(Color("26215d"),phase).lerp(Color("5e92a7"),peace)
    sun.light_color=Color("ffcd8d").lerp(Color("62f6ee"),phase).lerp(Color("ffe0a5"),peace)
    sun.light_energy=.63+peace*.37
    for i in curtains.size():
        var strength = phase*.55 if i==3 else .044+phase*.72
        curtains[i].material_override.set_shader_parameter("strength",strength*(1.-peace))
    for l in lights:
        l.light_color=Color("42dfce").lerp(Color("ae5cff"),phase).lerp(Color("ffc492"),peace)
    if camp:camp.sky()
    if moon:
        env.ambient_light_color=Color("869bde").lerp(Color("ca89e8"),phase)
        env.fog_light_color=Color("3a4395").lerp(Color("a44699"),phase)
        env.fog_density=.0102
        sun.light_color=Color("94baff").lerp(Color("ff98bc"),phase)
        sun.light_energy=.61
