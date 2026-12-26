extends RefCounted
## Six small stages use the same models, terrain and surface shaders as the
## exploration maps. Offsets keep the contestants on the dry part of each bank.
const Atlas=preload("res://scripts/overland/atlas.gd")
const Guide=preload("res://scripts/seven/bestiary.gd")
const Water=preload("res://scripts/overland/sunset.gdshader")
const Haze=preload("res://scripts/battle/haze.gdshader")
var stage
var region:=""
var bob=[]
var crest
var rotor
var time:=0.

func prop(id,at,scale=1.,yaw=0.):
    var obj=Travel.cached("res://assets/models/"+id+".glb").instantiate()
    stage.add_child(obj)
    obj.position=at
    obj.scale=Vector3.ONE*scale
    obj.rotation_degrees.y=yaw
    return obj

func marker(at):
    prop("seven_post",at,.91)
    stage.light(at+Vector3.UP*2,Color("ffb158"),1.88,4.6)

func sky():
    var colors={
        "Main":["b3c1de","edc597","ffe4aa",.98],
        "ForestTrail":["829cce","427089","ffcd8d",.63],
        "Windward":["95b2da","b2deea","ffe698",1.07],
        "Tidevault":["869bde","3a4395","94baff",.65],
        "Harbor":["bd9dba","ff9b69","ffc170",1.03],
        "Ridge":["8395c6","7a9bdb","b6eeff",.66]
    }[region]
    stage.env.ambient_light_color=Color(colors[0])
    stage.env.fog_light_color=Color(colors[1])
    stage.env.sky.sky_material.sky_horizon_color=Color(colors[1])
    stage.env.fog_density=.005 if region!="Tidevault" else .008
    stage.env.fog_light_energy=.58
    stage.sun.light_color=Color(colors[2])
    stage.sun.light_energy=colors[3]

func setup(parent:Node3D,zone:String,foe:String):
    stage=parent
    region=zone
    var snow=region=="Ridge"
    var shore=region=="Harbor"
    var cave=region=="Tidevault"
    var wind=region=="Windward"
    var y_offset={"Main":4.,"ForestTrail":11.5,"Windward":-8.,"Tidevault":13.31,"Harbor":-27.,"Ridge":15.}[region]
    var id=("seven_" if region in Atlas.SEASONS else "six_")+Atlas.GROUND[region]
    prop(id,Vector3(0,-.02,y_offset))
    if shore:
        var surface=QuadMesh.new()
        surface.size=Vector2(150.,14.)
        var mat=ShaderMaterial.new()
        mat.shader=Water
        var lake=MeshInstance3D.new()
        lake.mesh=surface
        lake.material_override=mat
        lake.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
        lake.position=Vector3(0,-.157,-14.)
        lake.rotation_degrees.x=-90.
        stage.add_child(lake)
        for s in [-1,1]:
            bob.append(prop("seven_cutter",Vector3(s*3.5,-.12,-11.5),1.12,-15*s))
            prop("seven_jetty",Vector3(7.5*s,0,-8.8))
            prop("seven_barrels",Vector3(6.73*s,0,-5.34),1.09)
        prop("seven_beacon",Vector3(-1.,-.1,-24.),1.36)
    if wind:
        prop("six_mill",Vector3(3.22,-.04,-10.45),.83)
        rotor=prop("six_rotor",Vector3(3.22,4.52,-8.72),.83)
    if snow:
        prop("seven_ruin",Vector3(0,-.13,-9.),1.5)
        prop("seven_massif",Vector3(-2,-.1,-21.),2.)
    if cave:prop("six_vault",Vector3(1.,0,-8.56),1.22)
    for s in [-1,1]:
        for j in 6:
            var x=s*(j*3.87+1.7)
            var z=(-23.3 if shore else -14.31)+sin(j*8.65)*1.4
            if cave:prop("six_scar",Vector3(x,-.24,z),1.81,j*45)
            elif snow or shore:prop("seven_pine" if snow else "seven_maple",Vector3(x,-.26,z),1.28,j*71)
            else:stage.item("oak",Vector3(x,-.27,z),1.43,j*51)
        var at=Vector3(7.8*s,-.01,-6.84)
        if cave:prop("six_parasols",at,1.45)
        elif snow or shore:prop("seven_pine" if snow else "seven_maple",at,1.18 if snow else .92)
        else:stage.item("oak",at,1.32)
        marker(Vector3(7.2*s,0,1.69))
        marker(Vector3(4.16*s,0,-6.1))
        for j in 23:
            at=Vector3(s*stage.rng.randf_range(6.3,11.),-.01,stage.rng.randf_range(-6.,4.33))
            var sprig="seven_cotton" if snow else ("seven_reeds" if shore else ("six_bells" if cave else "six_poppy"))
            if j%4==0:
                if snow:sprig="seven_crystal"
                elif cave:sprig="six_beryl"
                elif shore:sprig="boulder"
                else:sprig="shrub"
            prop(sprig,at,stage.rng.randf_range(.73,1.42),j*97)
    var art=stage.stag
    art.texture=load(Guide.skin(region,foe,Journey.sentinel))
    art.hframes=6
    art.offset=Vector2(0,36)
    art.pixel_size=.0388
    art.flip_h=false
    if Journey.sentinel:
        art.offset=Vector2(0,45)
        art.pixel_size=.036
        crest=preload("res://scripts/growth/corona.gd").place(art.get_parent(),Color(Guide.WATCH[region].tint),4.7)
    stage.shadow=stage.pool(art.get_parent(),Vector2(2.98,1.19))
    stage.pool(stage.hero.get_parent(),Vector2(1.42,.65))
    stage.halo=stage.sheet(art.get_parent(),Vector2(5.2,4.18),Vector3(0,1.59,-.26),Haze)
    stage.light(Vector3(-3.12,1.44,-.88),Color(Guide.WATCH[region].tint if Journey.sentinel else Guide.SPECIES[foe].tint),1.9,4.)
    stage.light(Vector3(2.69,1.43,1.35),Color("ffb34e"),1.94,3.46)
    stage.dust()

func rock(dt):
    time+=dt
    if crest:crest.roll(time)
    if rotor:rotor.rotation.z=time*.42
    for i in bob.size():
        bob[i].position.y=-.134+.048*sin(time*1.9+i*3.35)
        bob[i].rotation.z=.034*sin(time*1.41+i*4.57)
