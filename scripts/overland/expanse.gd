@tool
extends "res://scripts/overland/landscape.gd"
## Built on the original terrain/occlusion system so landing, time trials and
## the survey book always agree about the playable surface.
var snow:=false
var boats=[]
var birds=[]
var hands=[]
var pulsing=[]
var windfall:MultiMeshInstance3D
var weather_seeds=[]
var clock_face:Node3D
var beacon:Node3D
var beam:SpotLight3D
var frozen:StaticBody3D
var beacon_glow:OmniLight3D

func art(id:String,x:float,z:float,y:=0.,yaw:=0.,s:=1.) -> Node3D:
    var item=asset("seven_"+id).instantiate()
    add_child(item)
    item.position=Vector3(x,y,z)
    item.rotation_degrees.y=yaw
    item.scale=Vector3.ONE*s
    return item

func build_ground():
    snow=place=="Ridge"
    if not world.continent:
        art(Map.GROUND[place],0,0)
        Floors.soil(self,-bounds.x,-bounds.y,bounds.x,channel.x)
        Floors.soil(self,-bounds.x,channel.y,bounds.x,bounds.y)
    if snow:
        # Real ice-fishing opening. The outline on the lake is 1.85 m wide.
        frozen=Floors.soil(self,-bounds.x,channel.x,bounds.x,4.01,"ice")
        Floors.soil(self,-bounds.x,5.81,bounds.x,channel.y,"ice")
        Floors.soil(self,-bounds.x,4.01,9.1,5.81,"ice")
        Floors.soil(self,10.9,4.01,bounds.x,5.81,"ice")
        Floors.pad(self,"IceFishing",10.,4.91,.025,1.8,1.8,"water",.15,false,true)
        frozen.name="FrozenLake"
    else:
        Floors.pad(self,"Water",0,13,-.16,84,14,"water",.15,false,true)
        stream=pane(preload("res://scripts/overland/sunset.gdshader"),Vector3(0,-.157,13),Vector2(84 if world.continent else 260,14),Vector3(-90,0,0))
        stream.set_shader_parameter("port",world.global_position)
        quay(-18,13,4)
        quay(0,10,2)
        quay(26,7,1)

func quay(x,z,n):
    var start=z-(n-1)*2
    for j in n:
        var p=start+j*4
        art("jetty",x,p)
        for side in [-1,1]:
            art("post",x+side*1.76,p+1.54)
            world.obstacle(self,Vector3(.31,.92,.31),Vector3(x+side*1.76,.46,p+1.54))
    # A single seamless collider even where the planks overlap the dry bank.
    Floors.pad(self,"Quay",x,z,0.,3.96,n*4.,"timber",.76)
    for side in [-1,1]:
        lightpost(x+side*1.68,start-1.2,0.,.83)

func platform(row):
    var part:String=row[3]
    if part=="crate":
        super(row)
        return
    var size:Vector2=Map.SIZE[part]
    var x:float=row[0]
    var z:float=row[1]
    var height:float=row[2]
    var tower=part=="beacon"
    var sound="timber" if tower else "slate"
    var floor_shape=Floors.pad(self,"Leap",x,z,height,size.x,size.y,sound,height+.65,tower)
    var visual:Node3D
    if tower:
        visual=art("beacon_base",x,z)
        silhouette(visual,Vector3(0,2.85,0),Vector3(4.25,5.68,4.25))
        beacon=art("beacon",x,z,height)
        silhouette(beacon,Vector3(0,2.42,0),Vector3(3.21,5.05,3.21))
        world.obstacle(beacon,Vector3(1.48,4.03,0),Vector3(0,2.015,0),true)
        beacon_glow=illum(Vector3(x,height+2.66,z),"ffbf4a",5.54,8.4)
        pulsing.append(beacon_glow)
        beam=SpotLight3D.new()
        beam.position=Vector3(x,height+2.47,z)
        beam.spot_range=24.
        beam.spot_angle=13.1
        beam.light_energy=18.
        beam.light_specular=0.
        beam.light_color=Color("ffce74")
        beam.light_volumetric_fog_energy=25.
        add_child(beam)
    else:
        visual=art(("frost_" if snow else "cape_")+part,x,z,height)
        var depth={"step":1.24,"cliff":4.5,"bank":2.8}[part]
        visual.scale.y=maxf(1.,(height+.021)/depth)
        if height>=1.5:
            var h=height/visual.scale.y
            silhouette(visual,Vector3(0,-h*.5,0),Vector3(size.x,h,size.y))
    plates.append([floor_shape,visual,row])

func grove(x,z,s:=1.,solid:=true):
    var tree=art("pine" if snow else "maple",x,z,0.,rng.randf_range(-179.,179.),s)
    world.trees.append(tree)
    if solid:world.obstacle(tree,Vector3(.38,4.,0),Vector3(0,2,0),true)

func house(x,z):
    var h=art("lodge" if snow else "keeper",x,z)
    world.houses.append(h)
    world.obstacle(h,Vector3(5.98,3.72,4.61),Vector3(0,1.86,0))
    for s in [-1,1]:
        pulsing.append(illum(Vector3(x+s*1.84,1.65,z+2.76),"ff8d39",2.46,4.83))
        lightpost(x+s*3.61,z+2.65,0.,.84)

func decorate():
    for side in [-1,1]:
        if not world.continent:
            for i in range(-47,49,4):
                var x=i+rng.randf_range(-1.,1.)
                if (snow and side==1 or not snow and side==-1) and absf(x)<3.:continue
                var z=(bounds.y+rng.randf_range(2.8,4.9))*side
                grove(x,z,rng.randf_range(.84,1.51),false)
                if side<0:
                    var hill=art("massif" if snow else "bluff",x,z-8.,-.36,rng.randf_range(-18.,18.),rng.randf_range(1.46,2.84))
                    hill.scale.y*=1.11 if snow else 1.58
            for j in range(-36,37,4):
                if j>channel.x-1. and j<channel.y+1. and not snow:continue
                var x=(bounds.x+rng.randf_range(2.8,4.26))*side
                if j>channel.x and j<channel.y or j%3==0:
                    art("massif" if snow else "bluff",x+side*2.3,j,-.47,0.,1.33)
                else:grove(x,j,rng.randf_range(.94,1.42),false)
        for j in 45:
            var x=rng.randf_range(-41.,41.)
            if absf(x)<3.5 or absf(x+18.)<3. or absf(x-26.)<3. or (snow and absf(x-11.)<2.):continue
            var z=channel.y+.73 if side==1 else channel.x-.73
            garden("seven_cotton" if snow else "seven_reeds",x,z,2.3,1.32,3,0.,rng.randf_range(.44,1.12))
            garden("boulder",x,z,1.5,.97,2,-.1,.31)
    if snow:winter()
    else:harvest()
    for p in ([[-24.,-16.],[0.,-21.],[20.,-15.],[-10.,19.],[13.,5.]] if snow else [[-18.,11.],[-19.,-11.],[6.,-2.],[15.,23.],[3.,10.]]):
        var shaft=pane(preload("res://scripts/sunshaft.gdshader"),Vector3(p[0],5.4,p[1]),Vector2(4.3,17.),Vector3(0,0,25 if snow else -45))
        shaft.set_shader_parameter("color",Color("98ccff" if snow else "ffd08e"))
        sky.append(shaft)
    precipitation()

func harvest():
    house(-19,-14)
    for side in [-1,1]:
        var booth=art("market_red" if side<0 else "market_sea",5.25*side,-5.6)
        world.obstacle(booth,Vector3(4.19,3.07,2.39),Vector3(0,1.535,0))
        silhouette(booth,Vector3(0,1.68,0),Vector3(4.47,3.56,3.17))
        pulsing.append(illum(Vector3(side*4.27,1.73,-3.9),"ff993d",1.72,4.33))
        for x in [8.26,13.]:
            var cargo=art("barrels",side*x,-4.73)
            world.obstacle(cargo,Vector3(.8,.91,0),Vector3(0,.455,0),true)
    for p in [[-4.7,10.7,18.,1.02],[4.75,10.,-27.,.79],[-13.7,14.6,-28.,.87],[11.,16.,15.,.93],[31.4,11.65,-7.,.89],[-35.,10.6,4.,1.26]]:
        var tall=boats.size() in [0,3,5]
        var sail=art("cutter" if tall else "dory",p[0],p[1],-.14,p[2],p[3])
        boats.append([sail,p[2],p[0]])
        silhouette(sail,Vector3(0,1.72,0),Vector3(5.3,4.,1.82))
    for j in 10:
        birds.append(art("gull",0,0,0,0,rng.randf_range(.42,.77)))
    for p in [[-26,-9],[-34,-2],[-29,2],[-23,1],[-11,-6],[-8,-13],[10.,-10.],[18,-9],[22,-16],[34,-10],[-36,-20],[-13,-19],[-26,-24],[-33,-27],[7,-21],[17,-23],[31,-27],[38,-21],[-6.,-28],[10,1.6],[17,3.1],[-11.,2.42],[-6,29.],[-24.,23.4],[-36.38,23.1],[7.,26.6],[8.9,23.4],[38.,22.]]:
        grove(p[0],p[1],rng.randf_range(.76,1.15))
        garden("poppy",p[0],p[1],4.73,3.31,14,0.,.81)
        garden("seven_reeds",p[0],p[1],3.4,2.56,6,0.,.67)
    for p in [[-18.,23.8],[-23.,-10.7],[-5.,3.93],[6.,2.],[-3.91,-12.1],[12.,-12.2],[30.,-10.3],[-27,-12.6],[27.,22.],[14.,28.]]:
        lightpost(p[0],p[1],0.,.81)
    for p in [[-35.,-12.54],[-28.,-25.2],[28.,-23.],[33.,-5.],[15.,-5.],[10.,-16.],[-10.,-22.]]:
        garden("sunny",p[0],p[1],5.,3.,19,0.,1.05)
        garden("seven_reeds",p[0],p[1],4.1,4.,13,0.,.91)

func winter():
    house(-7.,15.7)
    for p in [[-22.,-15.36,2.69],[22.,-15.36,2.74]]:
        var bell=art("toll",p[0],p[1]-.49,p[2])
        world.obstacle(bell,Vector3(.68,2.81,0),Vector3(0,1.405,0),true)
        silhouette(bell,Vector3(0,1.48,0),Vector3(1.53,2.91,1.21))
        illum(Vector3(p[0],p[2]+1.35,p[1]+.3),"75c8ff",.53,3.85)
    clock_face=art("clock",0.,-26.46,5.76)
    world.obstacle(clock_face,Vector3(5.81,6.81,3.37),Vector3(0,3.405,.24))
    silhouette(clock_face,Vector3(0,3.65,0),Vector3(5.81,7.49,3.57))
    for id in ["hour","minute"]:
        var needle=art(id,0.,-24.66+hands.size()*.109,9.35)
        hands.append(needle)
        silhouette(needle,Vector3.ZERO,Vector3(3.59,3.59,.35))
    illum(Vector3(0,9.3,-23.7),"8ae2ff",3.21,5.11)
    for p in [[-5.11,-16.2],[5.26,-10.19],[30.51,-28.77],[-27.36,-23.38],[10.14,-26.31],[-18.86,25.36],[29.6,13.3]]:
        var arch=art("ruin",p[0],p[1])
        silhouette(arch,Vector3(0,2.6,0),Vector3(5.2,5.82,1.67))
        for s in [-1,1]:
            world.obstacle(arch,Vector3(1.12,3.6,1.49),Vector3(s*1.96,1.8,0))
        illum(Vector3(p[0]+1.24,1.48,p[1]+1.),"ffbc59",2.47,4.58)
    for p in [[-6.,22.],[-13.,17.],[-8.,10.],[-17.,11.86],[6.,16.6],[15.,15.],[18.,12.8],[34.,18.],[-34.,17.],[-37.,23.],[29.4,25.],[4.98,28.],[-9.,28.],[-24.,26.8],[-24.,14.35],[-35.,13.84],[37.8,29.],[-6.3,-10.51],[-12.,-8.62],[-16.,-17.2],[-27.,-10.],[-30.,-19.87],[-35.,-16.],[-32.,-27.65],[-37.,-6.23],[-8.6,-27.33],[8.4,-19.3],[12.,-15.], [17.,-12.9],[24.18,-21.4],[29.41,-15.55],[32.,-8.], [39.,-13.], [39.,-26.15],[16.7,-28.44]]:
        grove(p[0],p[1],rng.randf_range(.84,1.28))
        garden("seven_cotton",p[0],p[1],4.86,3.18,11,0.,.71)
        garden("seven_crystal",p[0]+.62,p[1]+.4,2.67,2.4,2,0.,.62)
    for side in [-1,1]:
        for p in [[11.,2.4],[25.,12.6],[2.4,25.7],[9.2,-12.],[19.2,-5.21],[3.,-19.54]]:
            var z=p[1] if p[0]!=11. else 10.18
            lightpost(side*p[0],z,0.,.88)
        for p in [[13.,-4.7],[33.,10.4],[18.,10.67],[5.,-4.14],[29.,-4.21],[17.,-20.],[2.68,-28.4]]:
            garden("seven_crystal",p[0]*side,p[1],4.49,1.67,7,0.,.84)
        garden("seven_crystal",side*2.61,-22.3,2.04,.94,5,5.76,.88)

func precipitation():
    var chip=BoxMesh.new()
    chip.size=Vector3(.054,.064,.052) if snow else Vector3(.169,.014,.092)
    var mat=StandardMaterial3D.new()
    mat.metallic_specular=0.
    mat.roughness=1.
    mat.texture_filter=BaseMaterial3D.TEXTURE_FILTER_NEAREST
    mat.albedo_color=Color("e7faff" if snow else "ff8f2b")
    mat.emission_enabled=true
    mat.emission=mat.albedo_color
    mat.emission_energy_multiplier=.62 if snow else .26
    chip.material=mat
    var field=MultiMesh.new()
    field.mesh=chip
    field.transform_format=MultiMesh.TRANSFORM_3D
    field.instance_count=440 if snow else 74
    windfall=MultiMeshInstance3D.new()
    windfall.multimesh=field
    windfall.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
    add_child(windfall)
    for i in field.instance_count:
        weather_seeds.append(Vector4(rng.randf()*26.,rng.randf()*13.,rng.randf()*30.,rng.randf_range(.54,1.43)))

func view():
    super()
    if not world.continent:
        var env=world.get_node("WorldEnvironment").environment
        env.volumetric_fog_enabled=quality==2
        env.volumetric_fog_density=.00131 if snow else .00119
        env.volumetric_fog_albedo=Color("788fde" if snow else "ffab6a")
        env.volumetric_fog_length=45
        env.volumetric_fog_ambient_inject=.14
        keylight.light_volumetric_fog_energy=1.16
    windfall.multimesh.visible_instance_count=roundi(weather_seeds.size()*[.36,.72,1.][quality])

func _process(dt):
    if Engine.is_editor_hint():return
    super(dt)
    for i in hands.size():
        if clock_face.has_meta("midnight"):
            hands[i].rotation.z=lerp_angle(hands[i].rotation.z,0.,1.-exp(-dt*3.9))
        else:hands[i].rotation.z=(.96 if i==0 else -1.16)-floorf(elapsed)*TAU/(720. if i==0 else 60.)
    if beam:beam.rotation=Vector3(-.155,elapsed*.73,0)
    for i in pulsing.size():
        pulsing[i].light_energy=(5.54 if pulsing[i]==beacon_glow else 2.21)+.09*sin(elapsed*6.16+i)+.17*cos(elapsed*8.91+i)
    for b in boats:
        var phase=elapsed*1.63+b[2]
        b[0].rotation_degrees=Vector3(cos(phase)*1.76,b[1]+sin(phase*.44)*1.21,sin(phase*.62)*1.49)
        b[0].position.y=-.145+.055*sin(phase)
    for i in birds.size():
        var a=elapsed*.31+i*3.14
        birds[i].position=Vector3((i-4.5)*7.37+6.21*cos(a),3.02+sin(a*1.46),12.+3.88*sin(a))
        birds[i].rotation=Vector3(0,PI-a,.37*cos(3.*a))
    var center=world.to_local(hero.global_position)
    var field=windfall.multimesh
    if world.continent:
        var weight=world.continent.climate.weights.get(place,0.)
        field.visible_instance_count=roundi(weather_seeds.size()*[.36,.72,1.][quality]*weight)
        if not field.visible_instance_count:return
    for i in field.visible_instance_count:
        var seed=weather_seeds[i]
        var t=seed.w*elapsed
        var pos=Vector3(seed.x+t*.75+.51*sin(t+seed.x),seed.y-t*(1.45 if snow else .78),seed.z+.64*cos(t+seed.y))
        pos.x=wrapf(pos.x,center.x-13.,center.x+13.)
        pos.y=wrapf(pos.y,0.,13.)
        pos.z=wrapf(pos.z,center.z-19.,center.z+11.)
        var spin=Basis(Vector3.FORWARD,t*(.93 if snow else 2.16)).scaled(Vector3.ONE*seed.w)
        field.set_instance_transform(i,Transform3D(spin,pos))
