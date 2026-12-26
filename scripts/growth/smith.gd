extends RefCounted
## Equipment tiers are permanent unlocks. Crafting and changing a slot are
## independent operations, so comparing pieces cannot consume materials twice.
const STAFF=0
const COAT=1
const RANKS=["I","II","III","IV","V"]
const TYPES=["提灯杖","旅人披风"]
const RARITY=["初始","精制","稀有","史诗","传说"]
const TINT=[Color("c6bd9c"),Color("97df95"),Color("65d6eb"),Color("c2adff"),Color("ffce68")]
const COLORS=["ffab47","ffd16c","ff863a","82e4ff","ffda65"]
const NAMES=[
    ["初始木提灯","橡木星纹杖","琥珀流光杖","霜星钟鸣杖","苍林拂晓杖"],
    ["森林布篷","韧壳轻甲","潮纹斗篷","霜狐大氅","星穹守灯袍"]]
const NOTE=[
    ["照亮林道的第一盏灯","暖金灯焰，扩大照明范围","火焰与光芒伤害提高 12%","保留火光，雷伤 +18%，破防追击 +12%","继承钟鸣，六项属性提升，点亮拂晓金环"],
    ["陪你离开故乡的旧布篷","轻巧的硬壳，提升生命和防御","非近战伤害降低 8%","保留潮纹，敌方行动后回复 12 HP","非近战减伤 12%，敌方行动后回 20 HP"]]
const PRICE=[[0,32,70,118,175],[0,25,58,102,155]]
const RECIPE=[
    [{},{"shell":2,"core":1},{"iron":3,"honey":2,"carapace":2},{"iron":4,"bell":3,"fur":2},
        {"jade":1,"scale":1,"crown":1,"prism":2}],
    [{},{"shell":2,"honey":1},{"carapace":3,"iron":2},{"iron":3,"bell":2,"fur":3},
        {"jade":1,"scale":1,"crown":1,"prism":2}]]
const SOURCE={
    "shell":"果壳骑士 · 森荫镇","core":"孢子灵 / 林道巡游","honey":"霞翅蜂 · 林道 / 高地",
    "iron":"六地矿脉 / 高地巡游","carapace":"潮钳寄蟹 · 湖畔","bell":"古钟 / 秘谷巡游",
    "fur":"霜尾雪狐 · 雪岭","jade":"古树遗迹 · 苍林鹿神","scale":"苍苔秘谷 · 月潮羽蛾",
    "crown":"霜星雪岭 · 霜冠古鸮","prism":"六地守望精英"}
const BASE=[
    [[0,0,0,0,0,0],[0,3,17,12,0,1],[0,6,34,34,0,3],[0,10,54,58,0,6],[24,15,82,88,6,9]],
    [[0,0,0,0,0,0],[40,0,0,0,10,0],[82,0,0,0,22,0],[130,0,0,0,37,0],[190,0,0,0,54,0]]]
var made:=[1,1]
var worn:=[1,1]

func snapshot()->Dictionary:
    return {"made":made.duplicate(),"worn":worn.duplicate()}

func restore(src):
    for k in 2:
        made[k]=1
        worn[k]=1
        if not src is Dictionary:continue
        for name_id in ["made","worn"]:
            var pair=src.get(name_id)
            if pair is Array and k<pair.size() and pair[k] is int:
                if name_id=="made":made[k]=clampi(pair[k],1,5)
                else:worn[k]=clampi(pair[k],1,made[k])

func bonus(slot:=-1,tier:=1)->Array:
    var staff=BASE[0][(tier if slot==0 else worn[0])-1]
    var coat=BASE[1][(tier if slot==1 else worn[1])-1]
    var result=[]
    for j in 6:result.append(staff[j]+coat[j])
    return result

func issue(k:int,tier:int,kit,stock:Dictionary)->String:
    if k not in [0,1] or tier<1 or tier>5:return "无效配方"
    if tier<=made[k]:return "已拥有"
    if tier!=made[k]+1:return "需要先打造"+NAMES[k][tier-2]
    if kit.coins<PRICE[k][tier-1]:return "林币不足"
    var recipe=RECIPE[k][tier-1]
    for key in recipe:
        if stock.get(key,0)<recipe[key]:return "素材不足"
    return ""

func forge(k:int,tier:int,kit,stock:Dictionary)->bool:
    if issue(k,tier,kit,stock)!="":return false
    var recipe=RECIPE[k][tier-1]
    kit.award(-PRICE[k][tier-1],0)
    for key in recipe:
        stock[key]-=recipe[key]
        if stock[key]==0:stock.erase(key)
    made[k]=tier
    return true

func equip(k:int,tier:int)->bool:
    if k not in [0,1] or tier<1 or tier>made[k]:return false
    worn[k]=tier
    return true
