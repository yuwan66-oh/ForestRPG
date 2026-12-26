extends RefCounted
## The ledger stores earned EXP, never redundant level / HP caps / point counters.
## A single transaction settles discoveries and combat before any autosave.
const Zenith=preload("res://scripts/growth/zenith.gd")
const Smith=preload("res://scripts/growth/smith.gd")
const Stars=preload("res://scripts/growth/talents.gd")
const CAP=20
const ATTR=["hp","mp","power","magic","guard","speed"]
const LABELS=["生命","魔力","物攻","法攻","防御","速度"]
const Fauna=preload("res://scripts/seven/bestiary.gd")
const REGION=Fauna.GRADE
const QUEST={"guardian":90,"verse":70,"warden":120,"regatta":125,"starlit":85}
const MATERIALS={
    "shell":"坚果硬壳","core":"荧光菌核","carapace":"琥珀晶蟹甲","fur":"霜狐绒毛",
    "iron":"星铁矿石","bell":"古钟碎片","jade":"鹿神枝玉","scale":"月潮羽鳞","crown":"霜冠星翎",
    "honey":"霞光蜂蜡","prism":"守望辉晶"}
const FAMILY={"acorn":"shell","bee":"honey","crab":"carapace","fox":"fur"}
const AREA={"Main":"shell","ForestTrail":"core","Windward":"iron","Harbor":"carapace","Tidevault":"bell","Ridge":"fur"}
const BOSS={"spirit":[94,"core"],"cleared":[350,"jade"],"moth":[450,"scale"],"owl":[560,"crown"]}
var forge=Smith.new()
var nodes:=[]
var xp:=0
var received:={}
var stock:={}
var seams:={}
var ascents:=0
var best_tower:=[]
var sentinels:={}
var wins:=0
var rank:int:
    get:return level_at(xp)

static func threshold(lv:int)->int:
    var n=clampi(lv,1,CAP)-1
    # Sum of 80 + 22k + k², k = levels already earned.
    return 80*n+11*n*(n-1)+roundi(n*(n-1)*(2*n-1)/6.)

static func level_at(total:int)->int:
    for lv in range(CAP,1,-1):
        if total>=threshold(lv):return lv
    return 1

static func meter(total:int)->Dictionary:
    var lv=level_at(total)
    var local=total-threshold(lv)
    var need=threshold(lv+1)-threshold(lv)
    return {"lv":lv,"value":local,"cap":need,"ratio":1. if lv==CAP else float(local)/need,
        "label":"MAX" if lv==CAP else "%d  /  %d"%[local,need]}

func points()->int:
    return rank-1-Stars.cost(nodes)

func study(id:int)->bool:
    if not Stars.ready_for(id,nodes) or Stars.fee(id)>points():return false
    nodes.append(id)
    return true

func sheet(slot:=-1,tier:=1)->Dictionary:
    var n=rank-1
    var bonus=forge.bonus(slot,tier)
    var power=100+5*n+bonus[2]
    var magic=100+5*n+bonus[3]
    return {"rank":n+1,"hp":220+16*n+48*int(Stars.CLOAK in nodes)+bonus[0],"mp":60+3*n+bonus[1],
        "power":roundi(power*1.12) if Stars.EDGE in nodes else power,
        "magic":roundi(magic*1.12) if Stars.FLAME in nodes else magic,
        "guard":10+3*n+10*int(Stars.CLOAK in nodes)+bonus[4],"speed":10+2*n+bonus[5],
        "nodes":nodes.duplicate(),"staff":tier if slot==0 else forge.worn[0],"coat":tier if slot==1 else forge.worn[1]}

func snapshot()->Dictionary:
    return {"xp":xp,"ascents":ascents,"best_tower":best_tower.duplicate(),"nodes":nodes.duplicate(),"forge":forge.snapshot(),"wins":wins,"sentinels":sentinels.duplicate(),"receipts":received.keys(),"stock":stock.duplicate(),"seams":seams.duplicate()}

static func number(src:Dictionary,key:String,cap:int)->int:
    return clampi(src[key],0,cap) if src.get(key) is int else 0

func restore(data:Dictionary):
    xp=number(data,"xp",threshold(CAP))
    best_tower=Zenith.valid(data.get("best_tower"))
    ascents=0 if best_tower.is_empty() else maxi(1,number(data,"ascents",99999))
    wins=number(data,"wins",999999)
    sentinels.clear()
    if data.get("sentinels") is Dictionary:
        for place in REGION:
            var n=number(data.sentinels,place,99999)
            if n:sentinels[place]=n
    nodes=Stars.valid(data.get("nodes"),rank-1)
    forge.restore(data.get("forge"))
    seams.clear()
    if data.get("seams") is Dictionary:
        for place in REGION:
            for index in 2:
                var id=place+"ore_"+str(index)
                var stamp=data.seams.get(id)
                if (stamp is int or stamp is float) and is_finite(stamp) and stamp>0:seams[id]=stamp
    received.clear()
    stock.clear()
    if data.get("receipts") is Array:
        for id in data.receipts:
            if id is String and id.length()<=48:received[id]=true
    if data.get("stock") is Dictionary:
        for id in MATERIALS:
            var n=number(data.stock,id,99999)
            if n:stock[id]=n

static func drop(items:Dictionary,key:String,n:=1):
    if key in MATERIALS and n>0:items[key]=mini(99999,items.get(key,0)+n)

func once(key:String,value:int)->int:
    if key in received:return 0
    received[key]=true
    return value

func discover(book,flags:Dictionary,opened:Array,bells:Dictionary,kit,items:Dictionary)->int:
    var total=0
    for area in book.SITE:
        var index=REGION[area]
        for id in book.SITE[area]:
            if (id in ["west","east","glen"] and id not in opened) or (id not in ["west","east","glen"] and id not in flags):continue
            var bonus=once("point/"+id,[24,32,42][index])
            if not bonus:continue
            total+=bonus
            match book.SITE[area][id][0]:
                "harvest":drop(items,AREA[area],2)
                "box","veil":drop(items,"iron")
                "bell":drop(items,"bell")
        if area in bells:total+=once("race/"+area,[85,105,125][index])
    for i in kit.catches:
        if kit.catches[i]>0:total+=once("fish/%d"%i,[28,48,82][kit.FISH[i][1]])
    for step in kit.guild:total+=once("guild/%d"%step,55+25*step)
    for k in QUEST:
        if k in flags:total+=once("quest/"+k,QUEST[k])
    return total

func hunt(key:String,area:String,items:Dictionary,watch:=false)->int:
    wins=mini(999999,wins+1)
    if key in BOSS:
        drop(items,BOSS[key][1],2)
        return BOSS[key][0]
    if key not in FAMILY or area not in REGION:return 0
    drop(items,FAMILY[key],2)
    drop(items,AREA[area])
    if wins%3==0:drop(items,"iron")
    if watch:
        drop(items,"prism",1 if area in sentinels else 2)
        drop(items,AREA[area],2)
        sentinels[area]=mini(99999,sentinels.get(area,0)+1)
        return Fauna.BOUNTY[REGION[area]]
    return Fauna.EXP[REGION[area]]

func grant(amount:int,items:Dictionary)->Dictionary:
    if amount<=0 and items.is_empty():return {}
    if Stars.LUCK in nodes:amount=roundi(amount*1.2)
    var old=sheet()
    var start=xp
    xp=clampi(xp+maxi(0,amount),0,threshold(CAP))
    var actual={}
    for key in items:
        var before=stock.get(key,0)
        drop(stock,key,items[key])
        if stock.get(key,0)>before:actual[key]=stock[key]-before
    return {"before":old,"after":sheet(),"start":start,"end":xp,"gain":xp-start,
        "levels":rank-old.rank,"items":actual,"coins":0,"stars":0}

func inherit_camp(book,data:Dictionary,kit):
    # Pre-v8 camps know species counts, but not the maps or ranks of old kills.
    # Credit a conservative forest victory per patrol, without duplicating money.
    var items={}
    var times=data.get("bells",{})
    var total=discover(book,data.flags,data.opened,times if times is Dictionary else {},kit,items)
    for k in BOSS:
        if k in data.flags:total+=hunt(k,"",items)
    for key in FAMILY:
        var n=kit.defeated.get(key,0)
        if n:
            drop(items,FAMILY[key],2*n)
            total+=84*n
            wins=mini(999999,wins+n)
    grant(total,items)

func loot_line(items:Dictionary)->String:
    var parts=[]
    for id in items:parts.append("%s ×%d"%[MATERIALS[id],items[id]])
    return "    ".join(parts)
