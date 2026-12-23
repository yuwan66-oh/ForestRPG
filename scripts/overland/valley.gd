@tool
extends Node3D
## The farms below the cliff are a distant diorama. They have no physics. The
## separate hazard plane only receives the shadow during the short fall.
const FLOOR=-3.65
var land
var rng=RandomNumberGenerator.new()
var birds=[]
var elapsed:=0.

func _ready():
    land=get_parent()
    name="LowerValley"
    rng.seed=66019
    for i in range(-64,65,4):
        var x=i+rng.randf_range(-1.03,1.05)
        for z in [-66,-72]:
            var hill=land.prop("crag" if z==-66 else "butte",x,z+rng.randf_range(-2.9,2.2),FLOOR-1.06,rng.randf_range(0,360),rng.randf_range(.86,1.84))
            hill.scale.y*=1.62 if z==-72 else .98
        var river=-50.-4.*sin(x*.22)-1.82*sin(x*.47+.76)
        for j in 6:
            var z=river+(-1. if j<3 else 1.)*rng.randf_range(3.66,7.41)
            if j>=4:z=-36.8-rng.randf_range(0,2.65)
            if j==1 and i%3!=0:continue
            if absf(x-7.)<10.4 and z< -40. and z> -51.:continue
            below("oak",x+rng.randf_range(-2.1,2.1),z,rng.randf_range(-180,180),rng.randf_range(.32,.66))
    for row in [[-34.,-41.,.59],[-19.,-41.,.54],[-12.,-43.,.63],[-9.,-57.,.62],
            [-3.,-45.,.54],[2.,-49.,.69],[5.2,-45.,.59],[5.6,-48.8,.51],[8.,-46.42,.55],
            [11.,-44.75,.58],[16.16,-43.,.58],[21.,-54.,.65],[25.,-42.,.61],[33.,-42.,.76]]:
        below("cottage_sample",row[0],row[1],rng.randf_range(-36,36),row[2])
    for pt in [Vector2(-22.,-41.),Vector2(1.35,-45.),Vector2(22.4,-42.)]:
        land.prop("mill",pt.x,pt.y,FLOOR,0,.67)
        var wheel=land.prop("rotor",pt.x,pt.y+1.39,FLOOR+3.66,0,.67)
        land.wheels.append(wheel)
    for x in [-26.,-5.,12.4,29.]:
        var z=-50.-4.*sin(x*.22)-1.82*sin(x*.47+.76)
        var deck=land.prop("span",x,z,FLOOR+.1)
        deck.scale.x=.65
        deck.scale.z=1.34
    for j in 8:
        var root=land.prop("swift",0,0,0,0,rng.randf_range(.75,1.07))
        var pair=[]
        for side in [-1,1]:
            var wing=land.asset("six_wing").instantiate()
            root.add_child(wing)
            wing.scale.z=side
            pair.append(wing)
        birds.append([root,pair,rng.randf()*TAU,rng.randf_range(1.7,3.12)])
    fly()

func below(key,x,z,yaw,sz):
    var ob=land.world.place(key,x,z,yaw,sz)
    ob.position.y=FLOOR
    for piece in ob.find_children("*","MeshInstance3D",true,false):
        piece.visibility_range_end=78.
        piece.visibility_range_end_margin=4.
        piece.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF

func _process(dt):
    if Engine.is_editor_hint():return
    visible=land.hero.position.z< -3.0
    elapsed+=dt*(1. if Score.motion else .55)
    if visible:fly()

func fly():
    for i in birds.size():
        var data=birds[i]
        var root=data[0]
        var t=elapsed*.28+data[2]
        root.position=Vector3(7.5+sin(t)*(12.+i),data[3]+1.27*sin(t*1.54),-42.7+5.4*cos(t))
        root.rotation.y=atan2(5.4*sin(t),(12.+i)*cos(t))
        for j in 2:
            var flap=.25+.47*sin(t*57.)*smoothstep(-.49,.29,sin(t*3.6))
            data[1][j].rotation.x=(1. if j==1 else -1.)*flap
