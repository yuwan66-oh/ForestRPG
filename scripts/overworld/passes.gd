extends Node3D
## There are no triggers here. The old six regions share these physical paths.
const Geo=preload("res://scripts/overworld/geography.gd")
const Data=preload("res://scripts/overworld/pass_data.gd")
const KINDS=["oak","oak","oak","six_parasols","seven_maple","seven_pine","six_beryl","six_amethyst"]
const HERBS=["poppy","bells","sunny","caps","seven_reeds","seven_cotton"]
const ROADS=["红枫坡","暮萤森道","东风麦垄","霜叶桥","雪松关","雾晶隘口","双月山脊","归帆岬","西果园"]
const MESSAGES=[
    "枫叶顺水漂向渔港","有萤光落进了灯芯","磨坊借了你一缕东风",
    "溪面映出第一片雪","远处的钟声穿过山口","薄雾里浮出月亮的倒影",
    "两座山共用一片星空","帆船正在橙色的水面上写信","苹果熟时，旅人会回来"]
var root
var lights=[]
var rng=RandomNumberGenerator.new()
var time:=0.
var nearest:=-1

static func at(row:Array)->Vector3:
    return Vector3(row[0],row[1],row[2])

static func lit(index:int)->bool:
    return Journey.has("road_light_"+str(index))

static func count()->int:
    var n=0
    for i in ROADS.size():n+=int(lit(i))
    return n

func place(kind:String,p:Vector3,size:float,turn:float):
    var obj=root.zones.Main.module(kind).instantiate()
    add_child(obj)
    obj.position=p
    obj.rotation.y=turn
    obj.scale=Vector3.ONE*size
    return obj

func _ready():
    root=get_parent()
    rng.seed=93170
    for row in Data.GROVES:
        var p=at(row)
        var land=root.zones[Geo.region(p)]
        var kind=KINDS[row[3]]
        var ob=place(kind,p-Vector3.UP*.052,row[4],rng.randf_range(-PI,PI))
        if row[3] in [0,1,2,4,5]:
            root.trees.append(ob)
            land.obstacle(ob,Vector3(.42,4.,0),Vector3(0,1.98,0),true)
        else:
            land.obstacle(ob,Vector3(.51,2.63,0),Vector3(0,1.29,0),true)
            land.frontier.silhouette(ob,Vector3(0,1.87,0),Vector3(2.8,3.86,2.8))
            if row[4]>.91:
                land.frontier.illum(p-land.position+Vector3.UP*1.36,"95a9ff" if row[3]==7 else "69fadc",1.67,4.2)
    for row in Data.GARDENS:
        var p=at(row)
        var zone=root.zones[Geo.region(p)]
        var q=p-zone.position
        var kind=HERBS[row[3]]
        zone.frontier.garden(kind,q.x,q.z,2.48,1.81,rng.randi_range(4,10),q.y,rng.randf_range(.48,.89))
        zone.frontier.garden("boulder" if rng.randf()>.55 else "shrub",q.x+.41,q.z,1.91,1.69,3,q.y-.047,.41)
    for sector in root.zones.values():sector.frontier.furnish()
    for row in Data.FLAGS:
        var p=at(row)
        var flag=place("nine_pennant",p,rng.randf_range(.81,1.),rng.randf_range(-.36,.36))
        var zone=root.zones[Geo.region(p)]
        zone.obstacle(flag,Vector3(.31,3.,0),Vector3(0,1.36,0),true)
        zone.frontier.silhouette(flag,Vector3(.32,1.76,0),Vector3(1.98,3.54,.44))
        zone.frontier.illum(p-zone.position+Vector3(-.34,2.29,.22),"ffaf4f",2.07,4.61)
    for row in Data.LAMPS:
        var p=at(row)
        var cairn=place("nine_cairn",p,1.,.041)
        var zone=root.zones[Geo.region(p)]
        zone.obstacle(cairn,Vector3(.48,2.12,0),Vector3(0,.93,0),true)
        zone.frontier.silhouette(cairn,Vector3(0,1.07,0),Vector3(1.01,2.21,.86))
        var glow=zone.frontier.illum(p-zone.position+Vector3(0,1.71,.07),"ffbd50",1.,5.46)
        var mote=place("six_ember",p+Vector3.UP*2.83,.19,0.)
        lights.append([p,cairn,glow,mote])
        refresh(lights.size()-1)
    horizon()

func horizon():
    # Freestanding sea stacks and snowy outcrops just offshore. The navigable
    # capes and every major landmark in front of them stay fully physical.
    for i in range(-158,256,10):
        var x=i+rng.randf_range(-2.,2.)
        var north=x>28. and x<147.
        var z=rng.randf_range(-144.,-127.) if north else rng.randf_range(-127.,-110.)
        var crag=place("seven_massif" if north else "six_crag",Vector3(x,-3.21,z),
            rng.randf_range(1.91,3.07),rng.randf_range(-.44,.44))
        crag.scale.y*=rng.randf_range(1.08,1.88) if north else 1.
    for i in range(-10,23):
        var p=Vector3(226.+rng.randf_range(12.,28.),-2.4,i*5.35)
        var pillar=place("six_scar",p,rng.randf_range(1.02,2.04),rng.randf_range(-1.,1.))
        pillar.scale.y*=rng.randf_range(1.2,2.2)
        if i%4==0:place("six_beryl",p+Vector3(-5.,1.,0.),2.78,0.)
        if i>6 and i%2==0:continue
        place("six_crag",Vector3(rng.randf_range(-73.,-62.),-1.87,i*5.82),rng.randf_range(.78,2.01),0.)
    for i in range(14,34):
        var x=i*6.39
        place("seven_bluff",Vector3(x,-1.86,rng.randf_range(72.,87.)),rng.randf_range(.65,2.12),-.21)

func refresh(i:int):
    var row=lights[i]
    row[2].light_color=Color("ffbb53" if lit(i) else "6feaff")
    row[3].visible=not lit(i)
    for mesh in row[1].find_children("*","MeshInstance3D",true,false):
        for j in mesh.mesh.get_surface_count():
            var material=mesh.mesh.surface_get_material(j)
            if not material.resource_name.begins_with("Honey"):continue
            if lit(i):mesh.set_surface_override_material(j,null)
            else:
                var glass=material.duplicate()
                glass.albedo_color=Color("538dc4")
                glass.emission_enabled=false
                mesh.set_surface_override_material(j,glass)

func hint()->String:
    if nearest<0:return ""
    var status="旅灯已明" if lit(nearest) else "G   点亮旅灯"
    return ROADS[nearest]+"    ·    "+status+"    %d / 9"%count()

func pulse(f):
    for i in lights.size():
        if lit(i) or lights[i][0].distance_to(root.player.position)>f.pulse.radius:continue
        Journey.mark("road_light_"+str(i))
        refresh(i)
        var amount=count()
        var prize=Journey.kit.award(90 if amount==9 else 9,5 if amount==9 else 1)
        var message="九灯长明    ·    山海相连" if amount==9 else MESSAGES[i]
        f.notify("%s    ·    %d / 9    林币 +%d    星辉 +%d"%[message,amount,prize.coins,prize.stars])
        Score.cue("seven_toll_e",-6.,.96+amount*.037)
        return

func _process(dt):
    time+=dt*(1. if Score.motion else .48)
    nearest=-1
    var reach=root.field.pulse.radius if root.field else 7.4
    for i in lights.size():
        var row=lights[i]
        var d=row[0].distance_to(root.player.position)
        if d>=32.:continue
        if d<=reach:
            reach=d
            nearest=i
        row[2].light_energy=(1.21 if row[3].visible else 3.76)+.17*sin(time*5.+i)
        row[3].rotation.y=time*1.54
        row[3].position.y=row[0].y+2.78+.143*cos(time*3.2+i)
