@tool
extends Node3D

const Surfaces=preload("res://scripts/overland/surfaces.gd")

var rng := RandomNumberGenerator.new()
var houses := []
var trees := []
var forest: Node3D
var continent:Node3D
var frontier
var modules:Dictionary={}

func module(kind:String)->PackedScene:
    if not modules.has(kind):
        var path="res://assets/models/"+kind+".glb"
        modules[kind]=load(path) if Engine.is_editor_hint() else Travel.cached(path)
    return modules[kind]

func expand():
    if name=="Harbor" or name=="Ridge":
        frontier=preload("res://scripts/overland/expanse.gd").new()
    else:frontier=preload("res://scripts/overland/landscape.gd").new()
    add_child(frontier)

func place(kind: String, x: float, z: float, yaw := 0.0, factor := 1.0) -> Node3D:
    var item = module(kind).instantiate()
    forest.add_child(item)
    item.position = Vector3(x,0,z)
    item.rotation_degrees.y = yaw
    item.scale = Vector3.ONE * factor
    return item

func obstacle(item: Node3D, size: Vector3, center: Vector3, round_body := false):
    var body = StaticBody3D.new()
    item.add_child(body)
    var hit = CollisionShape3D.new()
    body.add_child(hit)
    if round_body:
        var cylinder = CylinderShape3D.new()
        cylinder.radius = size.x
        cylinder.height = size.y
        hit.shape = cylinder
    else:
        var box = BoxShape3D.new()
        box.size = size
        hit.shape = box
    hit.position = center

func house(kind: String, x: float, z: float, yaw: float):
    var h = place(kind,x,z,yaw)
    h.name = {"cottage_sample":"Cottage","inn":"Inn","bakery":"Bakery"}[kind]
    houses.append(h)
    var width = 6.96 if kind == "inn" else 5.65
    obstacle(h,Vector3(width,3,4.4),Vector3(0,1.5,0))
    obstacle(h,Vector3(2.58 if kind == "inn" else 2.1,0.55,1.15),Vector3(0,.275,2.69))
    if kind != "cottage_sample":
        for side in [-1,1]:
            if kind == "bakery" and side == 1:
                obstacle(h,Vector3(1.64,1,1.28),Vector3(1.94,.5,2.82))
            else:
                obstacle(h,Vector3(.22,2,.24),Vector3(side*(3.05 if kind=="inn" else 2.46),1,2.92 if kind=="inn" else 3.17))
    for side in [-1,1]:
        var light = OmniLight3D.new()
        h.add_child(light)
        light.position = Vector3(side*1.8,1.65,2.64)
        warm(light,.68,2.4)

func warm(light: OmniLight3D, energy: float, reach: float):
    light.light_color = Color("ff9a42")
    light.light_energy = energy
    light.omni_range = reach
    light.light_specular = 0

func oak(x: float,z: float,s: float):
    var tree = place("oak",x,z,rng.randf_range(-180,180),s)
    trees.append(tree)
    obstacle(tree,Vector3(.46,3,0),Vector3(0,1.5,0),true)
    if abs(x)<20 and abs(z)<17:
        for i in 3:
            var a = rng.randf()*TAU
            place("shrub",x+cos(a),z+sin(a),a*57,rng.randf_range(.68,1.34))

func _ready():
    rng.seed = 643
    forest = Node3D.new()
    forest.name = "Village"
    add_child(forest)
    if name!="Main":
        Surfaces.soil(self,-18,-14,18,14)
        place("town_ground",0,0)
    house("cottage_sample",-10,5,10)
    house("inn",-9,-5,7)
    house("bakery",8,-6,-8)
    obstacle(place("fountain",0,0),Vector3(1.5,1.4,0),Vector3(0,.7,0),true)
    obstacle(place("notice",4.6,2.5,-16),Vector3(1.82,2,.29),Vector3(0,1,0))
    for p in [[-4,2.1],[3.7,-2.9],[-5.1,-3.2],[5,4],[1.9,-10],[-1.6,-10],[-6.5,8.5],[11.6,-2],[-1.85,9]]:
        var lamp = place("lantern",p[0],p[1])
        obstacle(lamp,Vector3(.24,2.5,0),Vector3(0,1.25,0),true)
        var light = OmniLight3D.new()
        lamp.add_child(light)
        light.position.y = 2.59
        warm(light,2.55,4.2)
    for p in [[-13,9,0],[-11,9,0],[-5,4,90],[-5,6,90],[6,5,-9],[8,5.32,-9],[10,5.64,-9],[12,5.96,-9],[12,-1,0],[14,-1,0],[-4,-9,0],[4,-9,0],[-3,11,0],[3,11,0]]:
        obstacle(place("rail",p[0],p[1],p[2]),Vector3(2.12,1.1,.21),Vector3(0,.55,0))
        for i in 3:
            place("wildflowers",p[0]+rng.randf_range(-.85,.85),p[1]+rng.randf_range(.24,.89),i*43)
    for p in [[-14,0],[-14,-6],[-4,-7],[4,-8],[13,-5],[14,1],[9,8],[13,9],[-6,11],[-14,8],[5,10],[-14,12]]:
        oak(p[0],p[1],rng.randf_range(.82,1.13))
    if name!="Main":old_grove()
    for p in [[-4,-5],[3,-6],[12,0],[8,6],[-6,3],[-12,8],[2.8,6],[-3,10],[-12,-1],[5,-2],[-3,-3],[3.5,3],[12,8]]:
        for i in 8:
            var a = rng.randf()*TAU
            var r = rng.randf_range(.38,1.36)
            place("shrub" if i<3 else "wildflowers",p[0]+r*cos(a),p[1]+r*sin(a),i*41,rng.randf_range(.63,1.15))
    if name=="Main":expand()

func old_grove():
    for z in [-12.1,-16.2,-20.5,-25.0]:
        for x in range(-24,25,4):
            if x!=0:
                oak(x+rng.randf_range(-.7,.7),z+rng.randf_range(-1,1),rng.randf_range(.9,1.46))
    for side in [-1,1]:
        for z in range(-9,17,4):
            for x in [17.5,21.4,25.6]:
                oak(side*x+rng.randf_range(-.7,.7),z+rng.randf_range(-1,1),rng.randf_range(.93,1.39))
        for x in [2.8,7,11,15]:
            oak(x*side,15+rng.randf_range(-.65,.65),rng.randf_range(.84,1.15))
