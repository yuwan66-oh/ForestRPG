extends RefCounted
## A route is an ellipse on uninterrupted dry ground. The sign of its last
## component selects the patrol direction. A character may go around or jump.
const ROUTES={
    "Main":[["acorn",-26.65,-1.4,1.7,.81],["bee",14.15,24.83,1.45,-.91]],
    "ForestTrail":[["bee",23.65,15.12,1.31,.83],["acorn",-21.65,15.76,1.64,-.97]],
    "Windward":[["bee",15.28,11.29,1.92,.98],["fox",-18.07,-21.87,1.58,-.81]],
    "Tidevault":[["crab",7.7,12.34,1.26,.92],["fox",11.73,-15.48,1.55,-1.31]],
    "Harbor":[["crab",13.72,.22,1.41,-.94],["bee",-22.7,-5.46,1.26,.86]],
    "Ridge":[["fox",15.89,6.6,1.99,1.09],["crab",-13.71,2.43,1.71,-.94]]
}
const SPECIES={
    "acorn":{"name":"果壳骑士","short":"骑士","hp":303,"guard":2,"weak":[1,2],"gold":25,
        "hits":[["叶枪突刺",18],["橡果飞掷",22],["翠盾反震",29]],"tint":"a0da54"},
    "bee":{"name":"霞翅蜂","short":"霞蜂","hp":337,"guard":3,"weak":[0,7],"gold":29,
        "hits":[["流霞针",22],["振翅",17],["蜜雨连针",34]],"tint":"ffb346"},
    "crab":{"name":"潮钳寄蟹","short":"寄蟹","hp":392,"guard":3,"weak":[0,2,7],"gold":34,
        "hits":[["泡沫潮",21],["螺旋猛钳",27],["浪花回旋",36]],"tint":"55ece4"},
    "fox":{"name":"霜尾雪狐","short":"雪狐","hp":442,"guard":3,"weak":[1,7],"gold":40,
        "hits":[["霜星",26],["雪尾环舞",28],["冰镜折光",42]],"tint":"97d3ff"}
}
static func path_point(route:Array,theta:float)->Vector3:
    return Vector3(route[1]+route[3]*cos(theta),0,route[2]+route[4]*sin(theta))

# Patrols keep their species and fixed level in each region. The guardian never
# scales with the player's current equipment, so it can be outgrown.
const GRADE={"Main":0,"ForestTrail":0,"Windward":1,"Harbor":1,"Tidevault":2,"Ridge":2}
const BANDS=["Lv.1–4","Lv.5–9","Lv.10–14"]
const RANKS={"Main":[1,2,4],"ForestTrail":[2,3,5],"Windward":[5,7,9],"Harbor":[6,7,9],"Tidevault":[10,12,14],"Ridge":[11,13,15]}
const WATCH={
    "Main":{"kind":"acorn","name":"赤穗侯爵","at":Vector3(19,0,7.8),"tint":"ff875c","hp":880,"ward":3,"hit":31,"art":"麦浪穿刺"},
    "ForestTrail":{"kind":"bee","name":"夜萤蜂后","at":Vector3(-16,0,-9),"tint":"76ffc4","hp":1060,"ward":4,"hit":37,"art":"夜雨千针"},
    "Windward":{"kind":"acorn","name":"晴空剑卫","at":Vector3(18.6,0,-19.8),"tint":"78deff","hp":1850,"ward":4,"hit":58,"art":"横空断流"},
    "Harbor":{"kind":"crab","name":"珀壳王蟹","at":Vector3(10,0,-21.6),"tint":"ffaf49","hp":2130,"ward":5,"hit":62,"art":"金汐拍岸"},
    "Tidevault":{"kind":"fox","name":"月影灵狐","at":Vector3(18,0,12.8),"tint":"dc85ff","hp":2940,"ward":5,"hit":85,"art":"月华迷境"},
    "Ridge":{"kind":"fox","name":"雪冕狐王","at":Vector3(16,0,-9),"tint":"88ecff","hp":3570,"ward":6,"hit":94,"art":"封山寒狱"}}
const EXP=[84,138,205]
const BOUNTY=[235,365,535]
const COINS=[68,104,150]

static func band(area:String)->String:
    return BANDS[GRADE[area]]

static func rank_for(area:String,family:String,watch:bool)->int:
    if area not in RANKS:return 0
    return RANKS[area][2 if watch else int(ROUTES[area][1][0]==family)]

static func threat(rank:int,ours:int)->Color:
    if rank-ours>=3:return Color("ff8476")
    if ours-rank>=3:return Color("9bc8ae")
    return Color("ffda83")

static func skin(region:String,foe:String,watch:bool)->String:
    return "res://assets/characters/folk/"+("eight_"+region if watch else "seven_"+foe)+".png"

static func health(area:String,foe:String,watch:bool)->int:
    if watch:return WATCH[area].hp
    return roundi(SPECIES[foe].hp*[1.,1.58,2.42][GRADE.get(area,0)])

static func damage(area:String,base:int)->int:
    return roundi(base*[1.,1.55,2.36][GRADE.get(area,0)])
