extends RefCounted
## Data saved with the adventure. No disk access or references to scene nodes.
## The original brass lantern, North Star and forest charm remain permanent.
const FISH=[
    ["银线溪鳉",0,9,14,"雨停了，水底还有一束斜斜的雨。"],
    ["红鳍锦鲤",0,13,38,"成双绕过桥墩，尾巴像两片枫叶。"],
    ["琥珀湖鲈",0,16,46,"鳞片藏着落日，过了午夜也不会熄。"],
    ["蓝莓鳟",0,14,35,"躲在发光的菌盖下，偷偷等一颗浆果。"],
    ["霜花鲑",0,19,52,"数一数鳍上的雪花，就知道它几岁。"],
    ["月纹鲷",1,37,43,"弯月每晚都换形状，它身上的月亮从来不换。"],
    ["灯尾鳗",1,42,82,"一盏盏小灯顺流而下，是它在送孩子出门。"],
    ["玻璃鲟",1,49,114,"穿过冰层看它，仿佛河床上游过一座宫殿。"],
    ["日冕龙鱼",2,105,136,"钟敲第七下的时候，它会跃出暮色。"],
    ["古铜星盘",2,89,0,"蚀痕里有双钟的图案。指针仍指向北方。"]
]
const RARITY=["普通","稀有","传说"]
const SPOTS={
    # mark on land, visible shoal, location name, complete six-catch pool
    "Main":[Vector3(4.12,0,15.85),Vector3(5.15,-.121,17.91),"森荫南河",[0,1,5,0,1,9]],
    "ForestTrail":[Vector3(-6.62,0,7.21),Vector3(-4.19,-.092,5.43),"荧光溪湾",[3,0,6,3,5,9]],
    "Harbor":[Vector3(0,0,13.43),Vector3(1.14,-.117,15.51),"落日栈桥",[2,1,5,2,6,8]],
    "Ridge":[Vector3(7.52,0,5.83),Vector3(10,.036,4.91),"碎星冰眼",[4,3,7,4,6,8]]
}
# key -> name, price, text. Owning an item and equipping it are independent.
const GEAR={
    "boots":["风羽短靴",58,"跳跃提高 12%，方向控制不变"],
    "moon":["月纹坠",68,"破防时恢复 12 MP"],
    "amber":["琥珀护符",74,"每第三段攻击暴击，伤害 +45%"],
    "watch":["晨星怀表",64,"战斗开始时额外获得 1 BP"],
    "shell":["潮音贝",62,"受到的伤害减少 12%"],
    "cinder":["余烬戒指",79,"火焰伤害提高 30%"],
    "moss":["常青叶",65,"每次敌方行动后恢复 8 HP"],
    "prism":["棱光镜",84,"脉冲范围 +2 米，冷却缩短 0.8 秒"]
}
const SUPPLIES={
    "bread":["暖麦面包",11,"恢复 88 HP"],
    "dew":["星露草",16,"恢复 24 MP"],
    "feast":["炭火烤鱼",32,"回满 HP，接下来两次进攻增伤 30%"]
}
const LAMP=[[45,3,"解锁雷系技能「引雷」"],[86,6,"解锁反击架势「守灯」"],[140,10,"攻击 +10%，脉冲冷却再减 0.6 秒"]]
var coins:=42
var stars:=0
var light:=1
var basket:={}
var lengths:={}
var catches:={}
var casts:={}
var gear:=[]
var slots:=["",""]
var meals:=0
var fed:=false
var drops:=0
var guild:=0
var defeated:={}

# A receipt reflects the actual change, including capacity limits.
func award(gold:int,points:int)->Dictionary:
    var old_gold=coins
    var old_points=stars
    coins=clampi(coins+gold,0,999999)
    stars=clampi(stars+points,0,99999)
    return {"coins":coins-old_gold,"stars":stars-old_points}

func exchange_stamps()->Dictionary:
    # Exchange whole bundles only. The traveler keeps any stamps whose
    # full value would not fit in the wallet.
    var count=mini(floori(drops/3.),mini(floori((999999-coins)/45.),floori((99999-stars)/3.)))
    var paid=award(count*45,count*3)
    paid.stamps=count*3
    drops-=paid.stamps
    return paid

func wears(id:String)->bool:
    return id in slots

func set_slot(slot:int,id:String)->bool:
    if slot<0 or slot>1 or (id!="" and id not in gear):return false
    var other=1-slot
    if id!="" and slots[other]==id:slots[other]=slots[slot]
    slots[slot]=id
    return true

func fish_at(place:String)->int:
    # Each water is a short shuffle bag with a guaranteed rare third catch and
    # a trophy on the sixth. Failed strikes never consume a trophy.
    var pool=SPOTS[place][3]
    var tick=casts.get(place,0)
    var order=[0,1,2,3,4,5] if int(tick/6.)%2==0 else [3,0,4,1,2,5]
    return pool[order[tick%6]]

func land_fish(place:String,accuracy:float)->Dictionary:
    var id=fish_at(place)
    var d=FISH[id]
    var first=not catches.has(id)
    var factor=.84+.29*clampf(accuracy,0.,1.)+.02*float(catches.get(id,0)%7)
    var cm=roundi(d[3]*factor)
    var record=cm>lengths.get(id,0)
    basket[id]=mini(9999,basket.get(id,0)+1)
    catches[id]=mini(999999,catches.get(id,0)+1)
    lengths[id]=maxi(cm,lengths.get(id,0))
    casts[place]=mini(999998,casts.get(place,0)+1)
    var points=1+d[1]+int(first)
    var paid=award(0,points)
    return {"id":id,"cm":cm,"first":first,"record":record,"stars":paid.stars}

func count_fish(edible=false):
    var total=0
    for id in basket:
        if not edible or FISH[id][3]>0:total+=basket[id]
    return total

func sell(id:int,all:=false)->int:
    var stock=basket.get(id,0)
    if stock<=0 or id<0 or id>=FISH.size():return 0
    var n=stock if all else 1
    var income=FISH[id][2]*n
    if coins+income>999999:return 0
    award(income,0)
    basket[id]-=n
    return income

func cook(id:int)->int:
    if id<0 or id>=FISH.size() or FISH[id][3]<=0 or basket.get(id,0)<=0 or meals>=9:return 0
    var n=mini(9-meals,1+FISH[id][1])
    meals+=n
    basket[id]-=1
    return n

func buy(id:String,bag:Dictionary)->String:
    if id=="light":
        if light>LAMP.size():return "提灯已经升至最高等级"
        var lv=LAMP[light-1]
        if coins<lv[0] or stars<lv[1]:return "还需要更多林币或星辉"
        award(-lv[0],-lv[1])
        light+=1
        return "提灯升至 %d 级    ·    "%light+lv[2]
    if not GEAR.has(id) and not SUPPLIES.has(id):return "这里没有这件货物"
    var unique=GEAR.has(id)
    var info=GEAR[id] if unique else SUPPLIES[id]
    if unique and id in gear:return "这件饰品已经在行囊中"
    if not unique and (meals if id=="feast" else bag.get(id,0))>=9:return "行囊中这种补给已满"
    if coins<info[1]:return "林币不足，可出售鱼获"
    if unique:gear.append(id)
    elif id=="feast":meals+=1
    else:bag[id]+=1
    award(-info[1],0)
    return "买下"+info[0]+("    ·    在装配页选择饰品槽" if unique else "  × 1")

func snapshot()->Dictionary:
    return {"coins":coins,"stars":stars,"level":light,"fish":basket,"album":catches,"sizes":lengths,
        "places":casts,"gear":gear,"slots":slots,"meals":meals,"fed":fed,
        "drops":drops,"guild":guild,"foes":defeated}.duplicate(true)

static func number(src:Dictionary,key,ceiling:int,initial:=0)->int:
    var n=src.get(key,initial)
    return clampi(n,0,ceiling) if n is int else initial

func load_saved(src):
    if not src is Dictionary:return
    coins=number(src,"coins",999999,42)
    stars=number(src,"stars",99999)
    light=maxi(1,number(src,"level",4,1))
    meals=number(src,"meals",9)
    drops=number(src,"drops",99999)
    guild=number(src,"guild",3)
    fed=src.get("fed",false)==true
    for pair in [["fish",basket,9999],["album",catches,999999],["sizes",lengths,9999],["places",casts,999998],["foes",defeated,99999]]:
        var record=src.get(pair[0],{})
        if not record is Dictionary:continue
        for key in record:
            if pair[0]=="places":
                if key not in SPOTS:continue
            elif pair[0]=="foes":
                if not key is String or key.length()>48:continue
            elif not key is int or key<0 or key>=FISH.size():continue
            var n=number(record,key,pair[2])
            if n>0 or pair[0] in ["fish","sizes"]:pair[1][key]=n
    if src.get("gear") is Array:
        for id in src.gear:
            if id is String and GEAR.has(id) and id not in gear:gear.append(id)
    if src.get("slots") is Array:
        for i in mini(2,src.slots.size()):
            var id=src.slots[i]
            if id is String and id in gear and id not in slots:slots[i]=id
