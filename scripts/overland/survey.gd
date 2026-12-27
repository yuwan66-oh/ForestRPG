extends RefCounted
const Atlas=preload("res://scripts/overland/atlas.gd")
## Point id -> type, name, surface position (x, height, z), optional content.
## Old chests remain in opened, so the three-folio quest keeps its own denominator.
const SITE={
    "Main":{
        "west":["box","小巷的旧木箱",Vector3(-5.92,0,-.15)],
        "east":["box","栅栏的旧木箱",Vector3(10.87,0,3.64)],
        "box_sun":["box","葵花台的礼物",Vector3(-30.07,3.63,-21.42),"dew"],
        "box_isle":["box","河心岛的干粮",Vector3(-19.28,2.74,25.),"bread"],
        "shard_mill":["shard","磨坊之光",Vector3(27.2,3.64,-14.43)],
        "shard_orchard":["shard","苹果林的晚星",Vector3(31.,2.9,25.)],
        "grain":["harvest","金穗麦田",Vector3(20.77,0,-3.95),"grain"],
        "pome":["harvest","落果小径",Vector3(-31.61,0,4.73),"apple"],
        "mem_town":["echo","猫的屋顶",Vector3(-22.7,2.83,2),"从箱子跳上来才看见，旧瓦上有一行梅花脚印，一路走到炉火旅店的烟囱边。"],
        "mem_chime":["echo","檐下铃",Vector3(18.01,2.58,3.43),"西风掠过磨坊，又回到这枚铜铃。它的背面刻着三个字，别赶路。"],
        "baked":["craft","麦香工坊",Vector3(8.74,0,-2.73)]
    },
    "ForestTrail":{
        "glen":["box","倒木的旧木箱",Vector3(-4.43,0,-8.6)],
        "box_bluff":["box","云杉崖上的药匣",Vector3(-24.14,3.71,-22.13),"dew"],
        "box_sprout":["box","孢子灵的收藏",Vector3(31.96,2.61,18.21),"bread"],
        "shard_moss":["shard","青苔之眼",Vector3(-9.7,2.65,-2.)],
        "shard_brook":["shard","溪上的碎光",Vector3(20.,.47,4.62)],
        "mem_forest":["echo","风穿过荧菇",Vector3(26.7,3.59,-23.5),"每当我吹灭提灯，菇盖就多亮一分。远处的回声来自秘谷，它们在替谁守夜？"],
        "mem_south":["echo","守桥人的鞋",Vector3(-32.1,2.72,11.),"树洞里藏着一双小鞋。鞋跟磨平了一半，大概是每天来河边看水的人留下的。"],
        "dusk_herb":["harvest","露草窝",Vector3(12.61,0,-5.49),"dew"],
        "camp":["camp","林火余温",Vector3(3,0,-4)]
    },
    "Windward":{
        "light_nw":["light","北风灯",Vector3(-25.41,3.6,-25.75)],
        "light_e":["light","东风灯",Vector3(27.55,3.82,21.5)],
        "light_s":["light","南风灯",Vector3(-10.48,3.86,27.4)],
        "orrery":["scope","晴空观星台",Vector3(9.,5.76,-31.86)],
        "box_copse":["box","旧磨坊的暗格",Vector3(-36.56,2.79,12.21),"bread"],
        "box_wind":["box","长风石匣",Vector3(36.37,2.71,-24.86),"dew"],
        "shard_gold":["shard","风车的倒影",Vector3(31.,.61,-7.)],
        "shard_aerie":["shard","隼羽之光",Vector3(6.59,2.66,29.31)],
        "mem_wind":["echo","先行者的信",Vector3(-32.81,0,-17.46),"把信纸折成一只鸟。它会先我一步抵达森荫镇，落在最想念的那个人手里。"],
        "field_herb":["harvest","野风穗",Vector3(-6.1,0,3.46),"bread"]
    },
    "Tidevault":{
        "rune_w":["rune","沉月印",Vector3(-26,2.75,24.75)],
        "rune_e":["rune","流萤印",Vector3(18,2.8,23.86)],
        "rune_n":["rune","潮汐印",Vector3(-27,3.72,-25.74)],
        "moth":["elite","月潮羽蛾",Vector3(0.,3.62,-27.54)],
        "box_cave":["box","涌泉宝盒",Vector3(29.,3.72,-25.26),"dew"],
        "box_lost":["box","水手的便当",Vector3(-14.28,2.70,14.21),"bread"],
        "shard_tide":["shard","浪尖之光",Vector3(24.,.64,-1.48)],
        "shard_vault":["shard","断层之眼",Vector3(28.48,2.8,-19.55)],
        "mem_tide":["echo","空舟",Vector3(-13.26,0,-6.19),"岩壁画着一条小船。船上那盏灯，和我手里的一模一样。"],
        "vapor":["harvest","月下露草",Vector3(13.63,0,-7.18),"dew"]
    },
    "Harbor":{
        "chart_table":["room","守灯人的海图",Vector3(-19.,0,-10.93)],
        "cape":["vista","海岬古灯塔",Vector3(18.47,5.77,25.65)],
        "box_quay":["box","盐商的木箱",Vector3(-29.,2.75,-21.39),"bread"],
        "box_coral":["box","晚霞坡的礼物",Vector3(31.3,2.81,-20.31),"dew"],
        "mem_anchor":["echo","失去风的船",Vector3(-33.42,2.79,26.),"风停时，父亲从不收起船帆。他说若有一只海鸥飞得累了，正好能在帆上歇一歇。"],
        "mem_oars":["echo","渡口的名字",Vector3(-12.9,0,28.14),"八枚小小的手印，从桨柄一直排到桨尖。镇上的孩子都曾在这里学过划船。"],
        "saltgrass":["harvest","盐风草",Vector3(12.47,0,-16.42),"dew"],
        "net":["harvest","渔夫的午饭",Vector3(-35.51,0,-3.54),"bread"],
        "sun_wall":["mural","旧港潮汐画",Vector3(-4.1,0,23.24)],
        "drowned":["veil","星桥的宝匣",Vector3(32.91,0,21.41)]
    },
    "Ridge":{
        "snow_lodge":["room","雪松驿站",Vector3(-7.,0,18.72)],
        "toll_w":["bell","西钟 · 岁暮",Vector3(-22.,2.69,-15.85)],
        "toll_e":["bell","东钟 · 初雪",Vector3(22.,2.74,-15.85)],
        "toll_n":["bell","主钟 · 星辰",Vector3(0.,5.76,-23.9)],
        "owl":["owl","霜冠古鸮",Vector3(0.,5.76,-23.53)],
        "box_frost":["box","霜花石匣",Vector3(-30.81,2.81,28.81),"dew"],
        "box_peak":["box","白云之上",Vector3(34.,3.31,-25.59),"bread"],
        "mem_ice":["echo","雪地的回信",Vector3(25.,2.71,25.92),"信纸上没有字。拿到灯前一照，才读出一行诗。雪落在孤单的木屋，烟却向着远方升起。"],
        "rime":["harvest","雪绒花",Vector3(-12.17,0,-18.07),"dew"],
        "winter_wall":["mural","星钟壁画",Vector3(10.07,0,-24.61)]
    }
}
const LEGEND={"box":"宝箱","shard":"灯芯碎片","light":"风灯","rune":"潮印","scope":"观星台","elite":"秘守","harvest":"采集","echo":"拾忆","craft":"烘焙","camp":"营地",
    "room":"小屋","vista":"观景","mural":"壁画","veil":"隐匣","bell":"古钟","owl":"守卫"}
const SPECIAL=["room","vista","mural","veil","bell","owl"]
const FIRE=["light_nw","light_e","light_s"]
const TIDE=["rune_w","rune_e","rune_n"]
# Services and trailheads are trackable, outside the sixty collectible records.
const SERVICES={
    "Main":[["南河码头",4.12,15.85],["告示牌",4.6,2.5],["炉火旅店",-8.54,-1.52],["星桥 · 河心岛",-10.,13.31]],
    "ForestTrail":[["荧光溪湾",-6.62,7.21],["篝火营地",3.,-4.],["古树石拱门",0.,-16.92],["星桥 · 林间",-13.,9.64]],
    "Windward":[["北行 · 雪岭",-12.,-33.],["风灯 · 西北",-25.41,-25.75,3.6],["晴空观星台",9.,-31.86,5.76],["星桥 · 梯田",-4.,-3.31]],
    "Tidevault":[["沉月印",-26.,24.75,2.75],["流萤印",18.,23.86,2.8],["月潮羽蛾",0.,-27.54,3.62],["星桥 · 秘谷",-13.,4.71]],
    "Harbor":[["落日栈桥",0.,13.43],["艾露的市集",-5.25,-3.26],["老渔夫",-1.08,8.57],["星桥 · 渔港",26.,8.32]],
    "Ridge":[["碎星冰眼",7.52,5.83],["雪松驿站",-7.,18.72],["古钟塔",0.,-23.53,5.76],["星阶 · 云上",34.,-13.39]]
}
const LEGACY=["west","east","glen","camp"]
const Spire=preload("res://scripts/growth/zenith.gd")
const Guide=preload("res://scripts/seven/bestiary.gd")
const Roads=preload("res://scripts/post/roads.gd")
static func location(place:String,id:String)->Array:
    if id in Roads.DEST and Roads.zone(id)==place:return ["mail",Roads.subject(id),Roads.DEST[id][2]]
    if not SITE.has(place):return []
    if id=="zenith" and place=="Main":return ["gate","西桥星盘",Spire.GATE]
    if id=="forge" and place=="Main":return ["forge","星铁锻造工坊",Atlas.SMITH]
    if id=="watch":return ["watch",Guide.WATCH[place].name,Guide.WATCH[place].at]
    if id in ["patrol0","patrol1"]:
        var route=Guide.ROUTES[place][int(id.right(1))]
        return ["hunt",Guide.SPECIES[route[0]].name,Vector3(route[1],0,route[2])]
    if id in ["ore_0","ore_1"]:
        var at=Atlas.VEINS[place][int(id.right(1))]
        return ["ore","星铁矿脉",Vector3(at.x,0.,at.y)]
    if id=="chimes":return ["bells",Atlas.BELLS[place][0],Atlas.BELLS[place][3]]
    if id in ["@0","@1","@2","@3"]:
        var s=SERVICES[place][int(id[1])]
        return ["service",s[0],Vector3(s[1],s[3] if s.size()>3 else 0.,s[2])]
    return SITE[place].get(id,[])

static func found(id:String)->bool:
    return id in Journey.opened if id in ["west","east","glen"] else Journey.has(id)
static func count(keys:Array)->int:
    var n=0
    for k in keys:
        if found(k):n+=1
    return n
static func by_type(kind:String,place="")->Array:
    var result=[]
    for name_id in SITE:
        if not place.is_empty() and name_id!=place:continue
        for k in SITE[name_id]:
            if SITE[name_id][k][0]==kind:result.append(k)
    return result
static func ratio(place="")->Vector2i:
    var result=Vector2i.ZERO
    for name_id in SITE:
        if not place.is_empty() and name_id!=place:continue
        result.y+=SITE[name_id].size()
        result.x+=count(SITE[name_id].keys())
    return result
static func percent(place="")->int:
    var v=ratio(place)
    return floori(100.*v.x/maxi(1,v.y))
static func shards()->int:
    return count(by_type("shard"))
