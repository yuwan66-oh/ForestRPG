@tool
extends Node3D
## Builds the walkable extension from the same dimensions as the atlas. Physical
## surfaces and decoration are kept separate so that foliage can be batched.
const Map=preload("res://scripts/overland/atlas.gd")
const Fauna=preload("res://scripts/seven/bestiary.gd")
const Floors=preload("res://scripts/overland/surfaces.gd")
var world
var bounds:Vector2
var channel:Vector2
var place:String
var rng=RandomNumberGenerator.new()
var plates=[]
var wheels=[]
var veils=[]
var elapsed:=0.
var stream:ShaderMaterial
var sky=[]
var undergrowth={}
var hero
var cam
var keylight
var quality:=-1
var passage:=false

func asset(id:String):
    return world.module(id)

func prop(id:String,x:float,z:float,y:=0.,yaw:=0.,s:=1.) -> Node3D:
    var ob=asset("six_"+id).instantiate()
    add_child(ob)
    ob.position=Vector3(x,y,z)
    ob.rotation_degrees.y=yaw
    ob.scale=Vector3.ONE*s
    return ob

func silhouette(ob,cent:Vector3,sides:Vector3):
    for m in ob.find_children("*","MeshInstance3D",true,false):
        var bounds_box=AABB(cent-.5*sides,sides)
        veils.append([ob,m,bounds_box,bounds_box.grow(.48),0.])

func illum(at:Vector3,color:String,intensity:float,span:float):
    var light=OmniLight3D.new()
    light.position=at
    light.light_color=Color(color)
    light.light_specular=0.
    light.light_energy=intensity
    light.omni_range=span
    light.distance_fade_enabled=true
    light.distance_fade_begin=33.
    light.distance_fade_length=6.
    add_child(light)
    return light

func _ready():
    world=get_parent()
    place=String(world.name)
    name="Frontier"
    var rig=world.continent if world.continent else world
    hero=rig.get_node("Player")
    cam=rig.get_node("Camera3D")
    keylight=rig.get_node("Sun")
    rng.seed=4976+Map.OUTDOORS.find(place)*531
    bounds=Map.EXTENT[place]
    channel=Map.WATER[place]
    if not world.continent:
        hero.limits=bounds-Vector2(.12,.12)
        cam.low=-bounds+Vector2(1.75,1.25)
        cam.high=bounds-Vector2(1.75,3.55)
        if not Engine.is_editor_hint():
            cam.snap()
    build_ground()
    for row in Map.LEDGES[place]:platform(row)
    if not world.continent:
        for link in Map.LINKS[place]:waymarker(link)
    elif place=="ForestTrail":deck(34.,6.)
    var sign=Map.STATIONS[place]
    var post=prop("sign",sign.x,sign.z)
    world.obstacle(post,Vector3(.32,2.89,0),Vector3(0,1.445,0),true)
    silhouette(post,Vector3(0,1.48,0),Vector3(1.64,3.05,.49))
    illum(sign+Vector3(0,2.25,.19),"77ffd5",1.7,3.35)
    decorate()
    furnish()
    for tree in world.trees:
        for mesh in tree.find_children("*","MeshInstance3D",true,false):
            mesh.visibility_range_end=161. if world.continent else 64.
            mesh.visibility_range_end_margin=3.
    if not Engine.is_editor_hint():
        view()
        _process(0.)

func build_ground():
    if not world.continent:
        prop(Map.GROUND[place],0,0)
        Floors.soil(self,-bounds.x,-bounds.y,bounds.x,channel.x)
        Floors.soil(self,-bounds.x,channel.y,bounds.x,bounds.y)
    Floors.pad(self,"Water",0,channel.x+(channel.y-channel.x)/2.,-.16,bounds.x*2.,channel.y-channel.x,"water",.15,false,true)
    for bridge in Map.DOCKS[place]:
        deck(bridge[0],bridge[1],place=="ForestTrail")
    if place=="Main":pier(4.3,15.21)
    if place=="ForestTrail":pier(-6.35,7.78)
    if place=="Windward":
        pier(31,-4.82)
        pier(31,-9.18)
        if not world.continent:
            hero.north_drop=11.0
            Floors.pad(self,"Valley",0,-40,-3.65,bounds.x*2,12.,"fall",.16,false,true)
            add_child(preload("res://scripts/overland/valley.gd").new())
    if place=="Tidevault":
        pier(24,3.29)
        pier(24,-3.29)

func decorate():
    match place:
        "Main":village()
        "ForestTrail":trail()
        "Windward":highlands()
        "Tidevault":grotto()
    frontier()
    river()

func deck(x:float,z:float,old:=false):
    if not old:
        prop("span",x,z)
        for s in [-1,1]:
            world.obstacle(self,Vector3(.16,1.03,6.36),Vector3(x+1.5*s,.44,z))
            for dz in [-3.13,3.13]:
                if dz<0 or s<0:continue
                lightpost(x+1.94*s,z+dz+.61,0.,.79)
    Floors.pad(self,"Deck",x,z,0,2.76 if old else 3.16,6.08 if old else 6.48,"timber",.47)

func pier(x:float,z:float):
    prop("pier",x,z)
    Floors.pad(self,"BrokenSpan",x,z,0,3.16,2.59,"timber",.41)
    for s in [-1,1]:
        world.obstacle(self,Vector3(.16,1.03,2.52),Vector3(x+1.5*s,.44,z))

func platform(row):
    var part:String=row[3]
    var size:Vector2=Map.SIZE[part]
    var series="sun" if place=="Windward" else ("moss" if place=="Tidevault" or place=="ForestTrail" else "field")
    var logtop=part=="stump" or part=="crate"
    var x:float=row[0]
    var z:float=row[1]
    var h:float=row[2]
    var visual=prop(part if logtop else series+"_"+part,x,z,h)
    var base={"crate":1.328,"stump":1.58,"stone":2.0,"cliff":4.5,"bank":2.8,"step":1.24}[part]
    if h+.08>base or part=="crate":
        visual.scale.y=(h+.056)/base
    var disk=part in ["stump","stone"]
    var sound="timber" if logtop else ("slate" if part=="stone" else "grass")
    var floor_shape=Floors.pad(self,"Leap",x,z,h,size.x,size.y,sound,h+.83,disk)
    plates.append([floor_shape,visual,row])
    if h>=1.5:
        silhouette(visual,Vector3(0,-h*.5/visual.scale.y,0),Vector3(size.x,h/visual.scale.y,size.y))

func waymarker(row):
    if row.size()>6:
        var toward=signf(row[2])
        for side in [-1.,1.]:
            lightpost(row[1]+2.51*side,row[2]-toward*1.51,0.,.87)
        prop("sign",row[1]-2.54,row[2]-toward*3.19,0.,24.,.84)
        return
    var sign_dir=signf(row[1])
    var px=row[1]-sign_dir*.34
    if place in ["Tidevault","ForestTrail"] and row[3]!="Main":
        var arch=prop("vault",px,row[2],0.,90.,.91)
        silhouette(arch,Vector3(0,3.18,0),Vector3(5.62,6.29,1.4))
    for s in [-1,1]:
        var z=row[2]+s*2.09
        if place!="Tidevault":lightpost(px-sign_dir*.86,z,0.,.77)
        else:spires(px-sign_dir*.9,z,s==1,.7)
        if s<0:prop("sign",px-sign_dir*2.81,z-.53,0.,-14.*sign_dir,.85)

func lightpost(x,z,y=0.,s=1.):
    var l=world.place("lantern",x,z,0,s)
    l.position.y=y
    if world.continent:silhouette(l,Vector3(0,1.56,0),Vector3(1.04,3.14,1.04))
    world.obstacle(l,Vector3(.23,2.87,0),Vector3(0,1.435,0),true)
    illum(Vector3(x,y+2.5*s,z+.12),"ffa453",2.25,3.91)

func windmill(x,z,h,s=.85):
    var base=prop("mill",x,z,h,0.,s)
    world.obstacle(base,Vector3(1.91,5.64,0),Vector3(0,2.82,0),true)
    silhouette(base,Vector3(0,3.5,0),Vector3(3.93,7.5,3.9))
    var wheel=prop("rotor",x,z+2.08*s,h+5.49*s,0.,s)
    wheel.rotation.z=.41
    wheels.append(wheel)
    silhouette(wheel,Vector3.ZERO,Vector3(7.93,7.93,.61))
    illum(Vector3(x,h+1.56*s,z+2.15*s),"ff9145",1.69,3.75)

func garden(id:String,x:float,z:float,w:float,d:float,count:int,y:=0.,s:=1.):
    var key=id if id.begins_with("seven_") or id in ["wildflowers","shrub","caps","boulder"] else "six_"+id
    for i in count:
        var a=Vector3(x+rng.randf_range(-w,w)*.5,y,z+rng.randf_range(-d,d)*.5)
        var chunk=Vector2i(floori(a.x/12.),floori(a.z/12.))
        var k=key+str(chunk)
        var fac=s*rng.randf_range(.76,1.24)
        var yaw=rng.randf_range(-PI,PI)
        # Keep the same random stream for the rest of the landscape.
        # The temporary concert deck unfolds towards the water from the
        # music rest. Leave its whole footprint clear, even on the far shore
        # approach. Skip only after consuming the seeded placement samples.
        if place=="Harbor" and absf(a.x+1.)<5.5 and a.z>16.67 and a.z<24.98:continue
        var deposits=Map.VEINS.get(place,[])
        var ground=Vector2(a.x,a.z)
        if deposits.size()==2 and minf(ground.distance_to(deposits[0]),ground.distance_to(deposits[1]))<1.6:continue
        if place in Fauna.WATCH and a.distance_to(Fauna.WATCH[place].at)<(3.22 if place in ["Main","Windward"] else 2.06):continue
        if world.continent and (abs(a.x)>bounds.x or abs(a.z)>bounds.y):
            var h=world.continent.terrain.altitude(a+world.position)
            if not is_finite(h):continue
            a.y=h-world.position.y-.023
        if not undergrowth.has(k):undergrowth[k]=[key,[]]
        undergrowth[k][1].append(Transform3D(Basis(Vector3.UP,yaw).scaled(Vector3.ONE*fac),a))

func furnish():
    var registry={}
    for k in undergrowth:
        var info=undergrowth[k]
        if not registry.has(info[0]):
            var obj=asset(info[0]).instantiate()
            var mesh=obj.find_children("*","MeshInstance3D",true,false)[0]
            registry[info[0]]=[mesh.mesh,mesh.transform]
            obj.free()
        var model=registry[info[0]]
        var batch=MultiMesh.new()
        batch.transform_format=MultiMesh.TRANSFORM_3D
        batch.mesh=model[0]
        batch.instance_count=info[1].size()
        var origin=info[1][0].origin
        for i in info[1].size():
            var tr:Transform3D=info[1][i]*model[1]
            tr.origin-=origin
            batch.set_instance_transform(i,tr)
        var group=MultiMeshInstance3D.new()
        group.position=origin
        group.multimesh=batch
        group.visibility_range_end=46.
        group.visibility_range_end_margin=4.
        group.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
        add_child(group)
    undergrowth.clear()

func bank_plant(x,z):
    var s=rng.randf_range(.42,.96)
    var id="bells" if place=="Tidevault" else ("sunny" if place=="Windward" else "shrub")
    garden(id,x,z,1.38,1.12,rng.randi_range(1,3),0,s)
    garden("boulder",x,z,.53,.52,2,-.04,s*.58)

func copse(points:Array,fruit=false):
    for p in points:
        var size=p[2] if p.size()>=3 else rng.randf_range(.82,1.33)
        world.oak(p[0],p[1],size)
        if fruit:
            var apple=prop("orchard",p[0],p[1],0.,rng.randf_range(-92,92),size)
            world.trees.back().set_meta("fruit",apple.find_children("*","MeshInstance3D",true,false)[0])
        garden("shrub",p[0],p[1],2.7,2.4,4)
        garden("poppy" if fruit else "daisy",p[0]+.36,p[1]+.64,2.21,1.49,3,0,.71)

func spires(x,z,violet=false,s=1.,y=0.):
    var b=prop("amethyst" if violet else "beryl",x,z,y,rng.randf_range(-180,180),s)
    world.obstacle(b,Vector3(.74,2.69,0),Vector3(0,1.345,0),true)
    if s>1.:silhouette(b,Vector3(0,1.3,0),Vector3(1.86,2.54,1.7))
    illum(Vector3(x,y+1.59*s,z+.18),"ad87ff" if violet else "4bffed",1.87,4.77*s)

func mushrooms(x,z,s=1.):
    var b=prop("parasols",x,z,0.,rng.randf_range(-180,180),s)
    world.obstacle(b,Vector3(.34,2.91,0),Vector3(0,1.45,0),true)
    silhouette(b,Vector3(0,2.32,0),Vector3(2.79,2.13,2.68))
    illum(Vector3(x,2.23*s,z+.06),"58ebff",3.,5.02*s)
    garden("bells",x,z,3.96,4.8,17)
    garden("caps",x,z,3.6,3.5,5,0,.87)

func village():
    windmill(25,-17.28,3.64,.814)
    lightpost(22.14,-12.76,3.64,.86)
    lightpost(-30.78,-19.13,3.63,.82)
    for side in [-1,1]:
        lightpost(side*1.87,-12.23,0,.73)
        for z in [-5.,-10.]:
            garden("corn",25+side*5.8,z,4.3,5.03,59)
            garden("poppy",25+side*5.8,z,3.1,4.94,9,0,.84)
        garden("sunny",-28+side*6.23,-16,3.37,8.3,71)
        garden("daisy",-28+side*5.49,-10.,4.2,3.74,22)
        garden("corn",side*12.,22.,5.33,1.94,28)
        for x in [4.,7.8,12.5,16.9]:
            world.oak(x*side,-12.61+rng.randf_range(-.71,.41),rng.randf_range(.95,1.25))
        for z in [-16.24,-20.21,-25.23]:
            world.oak(side*2.73,z,rng.randf_range(1.06,1.4))
        lightpost(side*1.94,12.98,0.,.77)
        lightpost(side*2.11,21.11,0.,.72)
    copse([[-19,-6.29],[-16,-10.64],[-18,-15.9],[-11,-15.1],[-8.97,-23.81],[-19,-24.19],[-9,-26.58],[9,-23.5],[16,-23.48],[20,-20.46],[31,-19.24],[34.69,-15.77],[34.,-7.24],[36.91,-10.53],[30.,-1.65],[-36,-7.63],[-32.,-5.28],[-34,-14.4],[-17,-.31],[15.44,-3.58],[19.,-2.57],[28.19,9.8],[34.,11.23],[23.87,11.71],[11.39,11.51],[-19.47,10.11],[-13.49,11.87],[-32,10.24]])
    copse([[-35.4,10.72,.82],[-32.17,9.65,.75],[-30.76,2.11,.93],[-28.94,6.98,.83],[-20.81,6.65],[-34.61,23.06],[-31.06,26.94],[-31.38,22.3,.88],[-20.8,28.5],[-20.41,21.94,.78],[-8.,28.2],[4.74,21.57],[9.26,28.11],[17.08,27.44],[24.43,22.41],[33.61,22.19],[36.54,28.14]],true)
    for p in [[-8,11.4,5.,3.],[-18.8,5,3,3],[-10,22,5,2],[12.7,25.87,6,3],[30,1.,7,3.6],[22,9,3,5.1],[31.7,-24.3,10,5],[11,-17.4,6,4],[-17,-17.3,4,5],[-11,-23,7,3],[-31,25,4,6],[-34.3,1.4,3,2]]:
        garden("sunny" if p[0]>0 else "poppy",p[0],p[1],p[2],p[3],23)
        garden("daisy",p[0],p[1],p[2],p[3],16)
    for p in [[25,-12.92,3.64],[-28,-23.53,3.63],[31.,24.51,2.9],[-17.,24.6,2.74]]:
        garden("daisy",p[0],p[1],2.32,.71,5,p[2],.74)
    for x in [-32.,-29.96,-27.92,-25.88,-23.84]:
        world.obstacle(world.place("rail",x,-5.),Vector3(2.12,1.1,.21),Vector3(0,.55,0))
    for p in [[19.,-6.6],[31.,-7.21],[-19.,-3.91],[-22.,4.41],[-26.,-5.73],[-29.,20.55],[23.5,24.41],[15.,21.78],[-16.,-18.75]]:
        lightpost(p[0],p[1],0,.79)

func trail():
    copse([[-12,-23.91],[-9.3,-16],[-13.4,-13.61],[-30,-19.5],[-29,-12.65],[-26,-7.6],[-32.5,-3.6],[-14,-6.31],[12.1,-20.58],[16.,-23.95],[17.91,-16.5],[21.65,-8],[13.2,-10.5],[30.6,-18.42],[32.45,-12.81],[28.83,-3.61],[32.3,1.11],[8,-1.51],[12.3,1.2],[-12.,14.2],[-18.4,11.62],[-20.1,20.61],[-24.81,23.71],[-31.84,18.22],[-27.71,17.95],[11.5,18.31],[16.31,22.31],[18.,13.91],[28.4,10.22],[32.3,13.44],[5.3,21.6],[-7.5,22.17]])
    for p in [[-16.8,-12.1,.82],[-28.4,-17.,.73],[-31.26,-4.,1.24],[15.94,-5.31,1.13],[19.01,-9.51,1.37],[24.51,-3.8,.78],[27.64,-5.49,.93],[17.,11.3,.77],[22.47,12.35,.95],[-19.,18.23,1.49],[-24.,12.74,.83],[14.,20.31,1.53],[23.,22.7,.97]]:
        mushrooms(p[0],p[1],p[2])
    for p in [[-30.,-9],[-29.,20.],[27.,14.],[13.,-13.],[17.,-20.],[29.,-23.]]:
        spires(p[0],p[1],p[0]<0,.79)
    for p in [[12.,16.2],[-20.,-6.],[-14.,-19.],[-32.,-8.2],[26.,-6.],[30.,-15.],[12.,-8.42],[-23.,13.76],[16.,-1.]]:
        garden("caps",p[0],p[1],5.4,4.17,8)
        garden("bells",p[0],p[1],5.61,3.87,21,0,.81)
    for p in [[20,9.97],[20,2.07],[-23,-17],[-16,-1.58],[28,20],[29,-9],[13,-4.6]]:
        illum(Vector3(p[0],1.22,p[1]),"4cedee",1.69,4.75)
    for s in [-1,1]:
        for z in [1.92,10.]:
            garden("bells",20+2.3*s,z,2.32,1.55,6,0,.98)
            garden("caps",20+2.3*s,z,.81,1.24,3,0,.81)
        prop("sign",s*2.1,19.76,0.,14.*s,.78)
    # A low rock spine closes the back of the arch, leaving walkable side paths.
    for x in [-8.64,-4.86,0.,4.48,8.66]:
        var rock=prop("crag",x,-19.12,-.73,rng.randf_range(-4.,4.),.55)
        silhouette(rock,Vector3(0,2.55,0),Vector3(6.,4.,2.74))
    world.obstacle(self,Vector3(22.,3.22,2.6),Vector3(0,1.58,-18.87))

func highlands():
    windmill(-27.,-1.06,0.,1.07)
    windmill(33.2,14.,0.,.89)
    windmill(-33.,-20.97,0.,.88)
    for p in [[-32,2,6,4],[-28,11,6,4.9],[-23.,2,4,6],[-30,-12,7,2.63],[14.,17.,7,5.6],[32.,22.,5.7,7.33],[19.,10.31,7,4.37],[-4.31,24.32,4.,9.7],[-16.5,24.,6.,8.],[-3.,3.,7.,4.],[12.,-1.,6.,3.7],[21.,-18.,10.,4.]]:
        garden("corn",p[0],p[1],p[2],p[3],roundi(p[2]*p[3]*1.97))
        garden("poppy",p[0],p[1],p[2],p[3],19,0,.97)
    for p in [[-21.,7.],[-31.,7.5],[-24.,-29.8],[1.2,-16.7],[16.,-21.41],[23.,-25.],[-34.,18.4],[-23.,24.2],[-3.,16.9],[9.,17.6],[27.5,-1.2],[38.5,-16.4],[3.,-1.5],[-12.,4.5],[21.,26.3],[19.,-1.42],[41.,23.],[-27.,29.]]:
        garden("sunny",p[0],p[1],6.91,4.93,47)
        garden("daisy",p[0],p[1],6.91,4.93,22)
    for p in [[-24,-25.71,3.6],[26,21.34,3.82],[-9,27.59,3.86],[9,-30.7,5.76]]:
        for side in [-1,1]:
            garden("poppy",p[0]+side*2.96,p[1],1.87,4.06,11,p[2])
            garden("sunny",p[0]+side*2.86,p[1],1.85,3.71,9,p[2],.81)
            var fence=world.place("rail",p[0]+side*2.64,p[1]-2.32)
            fence.position.y=p[2]
            world.obstacle(fence,Vector3(2.12,1.1,.21),Vector3(0,.55,0))
    copse([[-39.,-2.4],[-35.,-15.8],[-39.,-22.41],[-36.,24.47],[-27.,17.88],[-27.,28.16],[-16.,15.54],[-19.,28.64],[-11.,.31],[-4.,-18.2],[0.,-26.41],[5.,16.71],[1.3,28.6],[17.,30.],[22.1,1.67],[38.2,1.42],[40.1,20.1],[36.4,-1.03],[28.,-14.],[23.,-21.11],[15.9,-17.],[16.16,-27.33],[40.16,-21.32]])
    for p in [[-17.4,7.],[-12.,11.34],[12.,-2.63],[6.84,-11.93],[17.21,-10.89],[31.31,1.21],[19.,24.],[-31.,-14.67],[-25.,20.7],[-25.,-1.71]]:
        lightpost(p[0],p[1],0.,.75)
    for p in [[-30.,-2.5],[-24.6,-2.1],[33.1,10.6],[23.,-21.5],[-32.,-24.2],[-20.,23.4]]:
        for dx in [-1.,1.]:
            var rail=world.place("rail",p[0]+dx,p[1])
            world.obstacle(rail,Vector3(2.12,1.1,.21),Vector3(0,.55,0))
    for p in [[-35.,-28.],[-18.,-29.],[-7.,-27.],[3.,-26.],[-12.,-21.],[24.,-28.],[31.,-28.],[38.,-13.],[38.,28.],[-21.,28.]]:
        crag(p[0],p[1],.9)
    var dom=prop("vault",9,-32.29,5.76,0.,.78)
    silhouette(dom,Vector3(0,3.18,0),Vector3(5.62,6.29,1.4))
    for s in [-1,1]:world.obstacle(dom,Vector3(.785,4.4,0),Vector3(s*2.25,2.21,0),true)

func grotto():
    for p in [[-34,-9,1.44],[-33.54,-14.92,1.16],[-36,-21.,1.74],[-19.91,-21.85,1.41],[-18.,-22.9,1.16],[-12.21,-23.2,1.51],[-9.41,-24.29,.97],[7.,-21.,1.39],[11.2,-22.51,.91],[15.,-25.31,1.54],[19.3,-25.11,1.], [33.96,-24.14,.81],[35.,-19.42,1.48],[34.,-9.,.91],[-35.,21.,1.62],[-18.,24.11,1.11],[5.64,22.15,1.3],[10.,27.,1.29],[26.,23.15,1.17],[33.2,16.3,1.23]]:
        # A pass east of the western rune stair lets the stepping stones
        # lead all the way to the northern saddle. Leave the climb intact.
        var shift=3.64 if world.continent and is_equal_approx(p[0],-19.91) else 0.
        crag(p[0]+shift,p[1],p[2])
    for p in [[-29.,7.86],[-34.41,17.3],[-31.6,19.4],[-20.,20.1],[-18.,12.],[-7.1,6.8],[6.26,7.36],[10.67,16.47],[15.6,22.3],[21.6,18.5],[31.,14.6],[29.12,6.43],[-30.2,-8.4],[-17.,-8.7],[-14.97,-17.2],[-10.1,-21.3],[8.4,-19.6],[20.21,-9.81],[34.,-14.11],[28.,-7.1]]:
        spires(p[0],p[1],rng.randf()<.59,rng.randf_range(.56,1.46))
        garden("bells",p[0],p[1],5.91,4.01,23)
    for p in [[-32.,9.61],[-21.,6.93],[-8.,23.],[-2.,21.01],[4.43,19.11],[18.,7.92],[32.,19.12],[-19.,-15.2],[-7.34,-8.93],[14.,-9.52],[24.13,-20.81]]:
        mushrooms(p[0],p[1],rng.randf_range(.82,1.53))
    for p in [[0.,-27.65,3.62],[-24.,-7.,0.],[24.,-6.96,0.]]:
        var arch=prop("vault",p[0],p[1],p[2])
        silhouette(arch,Vector3(0,3.18,0),Vector3(5.62,6.29,1.4))
        for s in [-1,1]:
            world.obstacle(arch,Vector3(.795,4.33,0),Vector3(s*2.25,2.17,0),true)
            illum(Vector3(p[0]+s*2.,p[2]+2.42,p[1]+.51),"49dbc9",2.7,5.31)
    for p in [[-24.,-1.],[-24.,3.],[24.,-2.],[24.,2.],[0.,-5.],[0.,6.],[0.,-13.],[0.,-19.,3.2],[0.,-24.,4.6],[-13.,7.],[-9.,16.],[35.,11.]]:
        illum(Vector3(p[0],p[2] if p.size()>2 else 1.96,p[1]),"8ee5fc",1.72,6.81)

func crag(x,z,s=1.,outside=false):
    var model="scar" if place=="Tidevault" else ("butte" if place=="Windward" else "crag")
    var art_node=prop(model,x,z,-.76,rng.randf_range(-180,180),s)
    if place=="Tidevault" and z<0 and not outside:
        # Leave one northbound lane and an escape gap around each terrace.
        # Scale the parent's horizontal footprint and use uniform physics below.
        art_node.scale*=.64
        for mesh in art_node.find_children("*","MeshInstance3D",true,false):mesh.scale.y*=1.5625
    if not outside:
        # Large silhouettes also act as solid landmarks.
        var stretch=1.5625 if place=="Tidevault" and z<0 else 1.
        world.obstacle(art_node,Vector3(6.61,5.43*stretch,4.58),Vector3(0,2.56*stretch,0))
        silhouette(art_node,Vector3(0,2.78*stretch,0),Vector3(7.3,5.6*stretch,5.1))
    elif z<0:art_node.scale.y*=1.76 if place=="Tidevault" else 1.
    else:
        # Taper the southern foreground wall below the fixed sight line.
        # Keep cliff height along the sides but clear the view when close.
        if z>=bounds.y:art_node.scale.y=minf(.49,art_node.scale.y*.58)
        silhouette(art_node,Vector3(0,2.82,0),Vector3(7.7,6.96,5.8))

func frontier():
    for side in [-1,1]:
        if not world.continent:
            for i in range(-int(bounds.x)-4,int(bounds.x)+4,4):
                var z=(bounds.y+rng.randf_range(2.39,4.79))*side
                var x=i+rng.randf_range(-.53,.53)
                if side<0 and place=="Windward":continue
                if place=="Main" and side>0 and absf(x)<3.2:continue
                if place=="Tidevault":crag(x,z+3.75*side,rng.randf_range(.86,1.73),true)
                elif place=="Windward":
                    crag(x,z+side*4.35,rng.randf_range(.65,1.29),true)
                    if i%3:world.oak(x,z,rng.randf_range(.89,1.28))
                else:
                    world.oak(x,z,rng.randf_range(.93,1.42))
                    world.oak(x+1.96,z+side*4.41,rng.randf_range(1.12,1.68))
                if side<0:crag(x,z+side*12.,rng.randf_range(1.56,2.84),true)
            for z in range(-int(bounds.y),int(bounds.y)+2,4):
                if z>channel.x-1 and z<channel.y+1:continue
                if absf(z-Map.LINKS[place][0 if side<0 else 1][2])<3:continue
                if z< -29 and place=="Windward":continue
                var x=(bounds.x+rng.randf_range(1.16,2.9))*side
                if place!="Tidevault":world.oak(x,z,rng.randf_range(.98,1.48))
                crag(x+side*5.42,z,rng.randf_range(1.1,1.57),true)
        for x in range(-int(bounds.x),int(bounds.x),2):
            if abs(x)<2 or (place=="Main" and abs(x+26)<2):continue
            if x in [10,20,-24,24,30,-18,-16] and place!="Main":continue
            var z=channel.y+.42 if side>0 else channel.x-.42
            if place=="Main" and side<0 and absf(x-4.3)<1.65:z-=1.97
            if place=="ForestTrail" and side>0 and absf(x+6.35)<1.7:z+=1.76
            bank_plant(x,z)
            if place=="Tidevault":garden("caps",x,z,1.,.86,2,0,.49)
        if world.continent:continue
        # A low, irregular bank of pebbles and flowers blends into the outer tree belts.
        for x in range(-int(bounds.x),int(bounds.x)+1,3):
            if place=="Windward" and side==-1 and (abs(x-9)<5 or abs(x+12)<3):continue
            if place=="Main" and side==1 and abs(x)<3:continue
            bank_plant(x,side*(bounds.y-.08))
        for z in range(-int(bounds.y),int(bounds.y)+1,3):
            if z>=channel.x and z<=channel.y:continue
            if absf(z-Map.LINKS[place][0 if side<0 else 1][2])<3.:continue
            bank_plant((bounds.x-.08)*side,z)

func pane(shader:Shader,at:Vector3,dims:Vector2,rot=Vector3.ZERO):
    var q=MeshInstance3D.new()
    q.mesh=QuadMesh.new()
    q.mesh.size=dims
    q.material_override=ShaderMaterial.new()
    q.material_override.shader=shader
    q.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
    q.position=at
    q.rotation_degrees=rot
    add_child(q)
    return q.material_override

func river():
    if place!="ForestTrail":
        stream=pane(preload("res://scripts/water.gdshader"),Vector3(0,-.157,(channel.y+channel.x)*.5),Vector2(bounds.x*2 if world.continent else bounds.x*2+48,channel.y-channel.x),Vector3(-90,0,0))
    var shafts={"Main":[[25,-12,4.1],[-26,3,3.62],[-21.,25.,4.],[19.,15.,2.8],[-26.,-16.,3.7]],
        "ForestTrail":[[19.,7.,2.1],[20.,-8.,3.9],[-22.,-20.,3.5],[-16.,17.,3.]],
        "Windward":[[-23.,2.,3.6],[12.,-22.,4.3],[28.,18.,3.4],[-11.,23.,3.7],[-24.,-23.,3.4],[34.,7.,3.5],[-14.,-5.,3.5]],
        "Tidevault":[[0.,-23.,4.76],[23.,-1.,2.62],[-26.,-18.,4.1],[18.,23.,3.51],[-24.,4.,2.71],[-2.,13.,4.1]]}
    for p in shafts[place]:
        var light=pane(preload("res://scripts/sunshaft.gdshader"),Vector3(p[0],5.,p[1]),Vector2(p[2],14.2),Vector3(0,0,-24))
        light.set_shader_parameter("color",Color("89d6ff" if place in ["ForestTrail","Tidevault"] else "ffde9a"))
        sky.append(light)

func view():
    quality=Score.quality
    if not world.continent and place in ["Windward","Tidevault"]:
        var env=world.get_node("WorldEnvironment").environment
        env.volumetric_fog_enabled=quality==2
        env.volumetric_fog_density=.00182 if place=="Tidevault" else .00087
        env.volumetric_fog_albedo=Color("735b94" if place=="Tidevault" else "fce7b1")
        env.volumetric_fog_length=42
        env.volumetric_fog_detail_spread=2
        env.volumetric_fog_ambient_inject=.16
        keylight.light_volumetric_fog_energy=1.28
    for beam in sky:beam.set_shader_parameter("intensity",(.086 if place!="Tidevault" else .104) if quality>0 else .034)

func _process(dt):
    if Engine.is_editor_hint():return
    if quality!=Score.quality:view()
    elapsed+=dt*(1. if Score.motion else .48)
    for n in sky.size():sky[n].set_shader_parameter("age",elapsed+n*3.7)
    if stream:stream.set_shader_parameter("age",elapsed)
    for n in wheels:n.rotation.z=.42+elapsed*.39
    var head=hero.global_position+Vector3.UP*.63
    for slot in veils:
        var ob=slot[0]
        var mesh=slot[1]
        var blocked=false
        if ob.global_position.distance_squared_to(head)<365.:
            var eye=ob.to_local(cam.global_position)
            var at=ob.to_local(head)
            # Begin clearing a little before a shoulder touches the silhouette.
            blocked=slot[3].intersects_segment(eye,at)!=null
            if blocked and world.continent and slot[2].intersects_segment(eye,at)!=null:
                cam.landmark_cover=maxf(cam.landmark_cover,.89-.57*smoothstep(.66,.96,mesh.transparency))
            # A close-up can swing a post in front of the speaker. Check
            # their sightline too, excluding the object being inspected.
            if not blocked and world.continent and cam.inspect_at!=null and cam.emphasis>.07:
                var q=cam.inspect_at
                if ob.global_position.distance_squared_to(q)>.32:
                    blocked=slot[3].intersects_segment(eye,ob.to_local(q+Vector3.UP*1.09))!=null
        if world.continent and cam.panorama>.74 and hero.position.y>world.position.y+4.6:blocked=false
        if blocked or mesh.transparency>0.:
            mesh.transparency=move_toward(mesh.transparency,(.961 if world.continent else .81) if blocked else 0.,dt*(9.31 if blocked else 5.41))
