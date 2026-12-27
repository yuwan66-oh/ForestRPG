extends RefCounted
## One coordinate system for physical terrain, the illustrated map, savegame validation and tests.
const NAMES={"Main":"森荫镇","ForestTrail":"荧光林道","Windward":"微风高地","Tidevault":"苍苔秘谷","HearthInn":"炉火旅店","Bakehouse":"麦香工坊",
    "Harbor":"琥珀湖畔","Ridge":"霜星雪岭","Watchroom":"守灯人的小屋","SnowInn":"雪松驿站","Archive":"无址书库"}
const PATH={"Main":"res://main.tscn","ForestTrail":"res://scenes/forest_trail.tscn","Windward":"res://scenes/windward.tscn","Tidevault":"res://scenes/tidevault.tscn","HearthInn":"res://scenes/hearth_inn.tscn","Bakehouse":"res://scenes/bakehouse.tscn",
    "Harbor":"res://scenes/harbor.tscn","Ridge":"res://scenes/ridge.tscn",
    "Watchroom":"res://scenes/watchroom.tscn","SnowInn":"res://scenes/snow_inn.tscn","Archive":"res://scenes/archive.tscn"}
const OUTDOORS=["Main","ForestTrail","Windward","Tidevault","Harbor","Ridge"]
const SEASONS=["Harbor","Ridge"]
const EXTENT={"Main":Vector2(40,31),"ForestTrail":Vector2(36,27),"Windward":Vector2(44,34),"Tidevault":Vector2(40,30),"Harbor":Vector2(42,32),"Ridge":Vector2(44,34)}
const WATER={"Main":Vector2(14,20),"ForestTrail":Vector2(3,9),"Windward":Vector2(-10,-4),"Tidevault":Vector2(-4,4),"Harbor":Vector2(6,20),"Ridge":Vector2(-3,11)}
const GROUND={"Main":"vale","ForestTrail":"stream","Windward":"breeze","Tidevault":"grotto","Harbor":"harbor","Ridge":"ridge"}
const DOCKS={
    "Main":[[0,17],[-26,17]],
    "ForestTrail":[[0,6]],
    "Windward":[[-17,-7]],
    "Tidevault":[],
    "Harbor":[[-18,13]],"Ridge":[]
}
# Node name, exit x/z, destination, safe return x/z on other map.
const LINKS={
    "Main":[["OrchardRoad",-39,-3,"ForestTrail",-32.7,16.6],["EastPass",39,3,"Windward",-40.7,6],["ShoreRoad",0,30,"Harbor",0,-28.8,true]],
    "ForestTrail":[["OrchardReturn",-35,16.6,"Main",-36.7,-3],["MoonGlen",35,-9,"Tidevault",-36.7,12]],
    "Windward":[["WestPass",-43,6,"Main",36.7,3],["FallingStar",43,6,"Tidevault",36.7,11],["SnowPass",-12,-33,"Ridge",0,30.7,true]],
    "Tidevault":[["MoonReturn",-39,12,"ForestTrail",32.7,-9],["StarReturn",39,11,"Windward",40.7,6]],
    "Harbor":[["RiverRoad",0,-31,"Main",0,27.5,true]],
    "Ridge":[["HighPass",0,33,"Windward",-12,-30.5,true]]
}
# x, z, finished top y, mesh family. The vertical side of every ledge goes down to soil.
const LEDGES={
    "Main":[
        [25,-3,.88,"step"],[25,-6.1,1.78,"step"],[25,-9.65,2.7,"bank"],[25,-15.2,3.64,"cliff"],
        [-28,-9,.84,"step"],[-28,-12.1,1.76,"step"],[-28,-15.75,2.68,"bank"],[-28,-21.35,3.63,"cliff"],
        [-18,2,.99,"crate"],[-19.94,2,1.92,"crate"],[-22.7,2,2.83,"step"],
        [13.5,3.43,.83,"stump"],[15.45,3.43,1.69,"crate"],[18.01,3.43,2.58,"step"],
        [19.9,12,.88,"step"],[25.5,25,.96,"stump"],[28,25,1.94,"step"],[31,25,2.9,"step"],
        [20,15.67,.39,"stone"],[20,18.37,.46,"stone"],
        [-11,25,.94,"stump"],[-13.4,25,1.83,"step"],[-17.8,25,2.74,"bank"]
    ],
    "ForestTrail":[
        [20,7.38,.65,"stone"],[20,4.62,.47,"stone"],
        [26,19,.88,"stump"],[28.2,19,1.73,"step"],[31.4,19,2.61,"step"],
        [-22,-9,.94,"step"],[-22,-12.1,1.91,"step"],[-22,-15.7,2.78,"bank"],[-22,-21.25,3.71,"cliff"],
        [25,-11,.86,"step"],[25,-14,1.72,"step"],[25,-17.67,2.62,"bank"],[25,-23.1,3.59,"cliff"],
        [-26,11,.84,"stump"],[-28.7,11,1.76,"step"],[-32.1,11,2.72,"step"],
        [-19,-2,.83,"step"],[-14.62,-2,1.71,"bank"],[-9.7,-2,2.65,"step"]
    ],
    "Windward":[
        [10,-5.64,.42,"stone"],[10,-8.36,.62,"stone"],[31,-7,.61,"stone"],
        # The three winds. Approach each climb from its lane.
        [-24,-13,.88,"step"],[-24,-16,1.81,"step"],[-24,-19.61,2.71,"bank"],[-24,-25.27,3.6,"cliff"],
        [26,9,1.01,"step"],[26,12,1.97,"step"],[26,15.63,2.87,"bank"],[26,21.33,3.82,"cliff"],
        [-9,15,1.0,"step"],[-9,18,1.93,"step"],[-9,21.68,2.91,"bank"],[-9,27.38,3.86,"cliff"],
        # Observatory ridge, six real jumps to the summit.
        [9,-12.19,.94,"step"],[9,-15.24,1.92,"step"],[9,-18.32,2.88,"step"],[9,-21.36,3.86,"step"],
        [9,-25.12,4.81,"bank"],[9,-30.61,5.76,"cliff"],
        [-31,13,.91,"crate"],[-33.3,13,1.81,"stump"],[-36,13,2.79,"step"],
        [35,-18,.9,"step"],[35,-21,1.72,"step"],[35,-24.6,2.71,"bank"],
        [6,23,.83,"step"],[6,26,1.72,"step"],[6,29.6,2.66,"bank"]
    ],
    "Tidevault":[
        [-24,2.1,.49,"stone"],[-24,-.12,.77,"stone"],[-24,-2.42,.44,"stone"],
        [24,1.51,.55,"stone"],[24,-1.48,.64,"stone"],
        [-26,18,.91,"step"],[-26,21,1.84,"step"],[-26,24.62,2.75,"bank"],
        [18,17,.92,"step"],[18,20,1.86,"step"],[18,23.73,2.8,"bank"],
        [-27,-13,.88,"step"],[-27,-16.1,1.79,"step"],[-27,-19.75,2.75,"bank"],[-27,-25.4,3.72,"cliff"],
        [27,-13,.92,"step"],[27,-16.1,1.79,"step"],[27,-19.75,2.8,"bank"],[27,-25.4,3.72,"cliff"],
        [0,-14,.82,"step"],[0,-17.04,1.75,"step"],[0,-20.72,2.68,"bank"],[0,-26.33,3.62,"cliff"],
        [-8,15,.88,"stump"],[-10.61,15,1.81,"step"],[-13.69,15,2.7,"step"]
    ],
    "Harbor":[
        [33,25.65,.94,"step"],[29.9,25.65,1.9,"step"],[26.8,25.65,2.87,"step"],
        [23.7,25.65,3.85,"step"],[20.6,25.65,4.82,"step"],[16.47,25.65,5.77,"beacon"],
        [-29,-14,.87,"step"],[-29,-17.08,1.8,"step"],[-29,-20.74,2.75,"bank"],
        [31,-13,.92,"step"],[31,-16.1,1.87,"step"],[31,-19.78,2.81,"bank"],
        [-28,26,.93,"crate"],[-30.26,26,1.84,"step"],[-33.42,26,2.79,"step"]
    ],
    "Ridge":[
        [0,-6.03,.94,"step"],[0,-9.13,1.89,"step"],[0,-12.23,2.84,"step"],[0,-15.33,3.8,"step"],
        [0,-19,4.79,"bank"],[0,-24.63,5.76,"cliff"],
        [-22,-8.62,.84,"step"],[-22,-11.7,1.76,"step"],[-22,-15.36,2.69,"bank"],
        [22,-8.62,.91,"step"],[22,-11.7,1.82,"step"],[22,-15.36,2.74,"bank"],
        [-31,21,.94,"step"],[-31,24.1,1.87,"step"],[-31,27.83,2.81,"bank"],
        [25,19,.88,"step"],[25,22.08,1.81,"step"],[25,25.8,2.71,"bank"],
        [34,-25.5,3.31,"bank"]
    ]
}
const SIZE={"beacon":Vector2(4.96,4.96),"step":Vector2(3,2.6),"bank":Vector2(5.6,4.2),"cliff":Vector2(8.4,6.4),"stone":Vector2(1.96,1.96),"crate":Vector2(1.47,1.47),"stump":Vector2(1.24,1.24)}
## First step, number of steps, start line, target in physics ticks (60 Hz).
## The final trail landing is on the northern bank.
const BELLS={
    "Main":["磨坊的晨钟",0,4,Vector3(25,0,-.78),222],
    "ForestTrail":["双石渡萤",0,3,Vector3(20,0,9.62),181],
    "Windward":["追风到北辰",15,6,Vector3(9,0,-10.31),322],
    "Tidevault":["月下听潮",19,4,Vector3(0,0,-11.82),222],
    "Harbor":["追逐落日",0,6,Vector3(35.48,0,25.65),310],
    "Ridge":["一刻千年",0,6,Vector3(0,0,-3.88),321]
}
static func bell_landing(place:String,i:int)->Vector3:
    if place=="ForestTrail" and i==2:return Vector3(20,0,2.17)
    if place=="Harbor" and i==5:return Vector3(18.49,5.77,25.65)
    if place=="Ridge" and i==5:return Vector3(0,5.76,-22.94)
    var entry=LEDGES[place][BELLS[place][1]+i]
    return Vector3(entry[0],entry[2],entry[1])
const SMITH=Vector3(8.4,0,10.4)
const VEINS={
    "Main":[Vector2(-9.4,11.),Vector2(-15.2,4.)],
    "ForestTrail":[Vector2(10.6,-13.6),Vector2(-16.,19.)],
    "Windward":[Vector2(-21.,7.),Vector2(16.,20.)],
    "Harbor":[Vector2(-13.,-9.),Vector2(14.,-9.)],
    "Tidevault":[Vector2(-8.2,11.8),Vector2(23.,12.)],
    "Ridge":[Vector2(11.,16.),Vector2(-20.,19.)]}
const STATIONS={"Main":Vector3(5.4,0,7.9),"ForestTrail":Vector3(6.25,0,-3.85),"Windward":Vector3(-15.15,0,5.12),"Tidevault":Vector3(-2.15,0,11.34),
    "Harbor":Vector3(3.,0,1.76),"Ridge":Vector3(2.47,0,16.14)}
static func home(place:String)->String:
    if place=="Watchroom":return "Harbor"
    if place=="SnowInn":return "Ridge"
    return place if place in OUTDOORS else "Main"

static func heading(link:Array)->String:
    if link.size()>6:return "北行" if link[2]<0 else "南行"
    return "西行" if link[1]<0 else "东行"

static func next_leg(start:String,destination:String)->String:
    # Breadth-first, with the historic routes first when two paths tie.
    var queue=[start]
    var steps={start:start}
    while not queue.is_empty():
        var town=queue.pop_front()
        for link in LINKS[town]:
            var peer=link[3]
            if steps.has(peer):continue
            steps[peer]=peer if town==start else steps[town]
            if peer==destination:return steps[peer]
            queue.append(peer)
    return start
