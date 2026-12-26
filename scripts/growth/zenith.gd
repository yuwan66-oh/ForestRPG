extends RefCounted
## This expedition is an isolated copy of the hero's battle supplies. The
## overworld record advances only when the fourth encounter is concluded.
const ORDER=["acorn","moth","owl","stag"]
const NAMES=["晴空剑卫","月蚀羽蛾","霜钟古鸮","星冠鹿神"]
const ROOMS=["风之槛","月之镜","雪之钟","星之冕"]
const RULE_SUMMARY=["每三回合发动横空断流","绯月蓄势后施放蝶月蚀","按钟盘提示打断零点寒潮","星印轮转，半血后星陨蓄势"]
const VITALS=[7900,11200,14600,21600]
const SHIELDS=[6,7,8,9]
const STRIKES=[4.6,8.3,9.4,13.7]
const LEVELS=[16,17,18,20]
const REST_HP=116
const REST_MP=29
const GATE=Vector3(-22.6,0,9.4)
const COLORS=["91d5ff","d18dff","60f7e4","ffd275"]
var active:=false
var index:=0
var splits:=[]
var bested:=false
var prize:={}
var cache:={}
var return_to:=Vector3.ZERO

static func requirements(g)->Array:
    return [g.has("cleared"),g.has("moth"),g.has("owl"),g.hero.rank>=16,
        g.hero.forge.made[0]>=4 and g.hero.forge.made[1]>=4]

static func eligible(g)->bool:
    return not g.quick and not g.relay.active and not requirements(g).has(false)

static func valid(data)->Array:
    if not data is Array or data.size()!=4:return []
    for n in data:
        if not n is int or n<=0 or n>99999:return []
    return data.duplicate()

static func sum_rounds(records:Array)->int:
    var n=0
    for t in records:n+=t
    return n

func last()->bool:
    return index==3

func stop():
    active=false
    splits=[]
    prize={}
    cache={}
    index=0
    bested=false

func start(g,anchor:Vector3)->bool:
    if not eligible(g):return false
    stop()
    active=true
    return_to=anchor
    cache={"hp":g.HP,"mp":g.MP,"bag":g.bag.duplicate(),"meals":g.kit.meals,"fed":g.kit.fed}
    prepare(g)
    return true

func prepare(g):
    g.encounter=ORDER[index]
    g.sentinel=index==0
    g.wild_region="Windward" if g.sentinel else ""
    g.ambush=false
    g.battle_start={}
    g.retrying=false
    g.won_before=false
    g.celebration=false
    g.result={}

func inject(data:Dictionary):
    data.vault=index+1
    data.hp=cache.hp
    data.mp=cache.mp
    data.bag=cache.bag.duplicate()
    data.kit.meals=cache.meals
    data.kit.fed=cache.fed

func complete(g,r):
    if not active or r.state!="victory" or r.vault!=index+1 or splits.size()!=index:return
    splits.append(r.turn)
    cache={"hp":mini(g.HP,r.hp+REST_HP),"mp":mini(g.MP,r.mp+REST_MP),"bag":r.bag.duplicate(),"meals":r.meals,"fed":false}
    if not last():return
    var h=g.hero
    var first=h.best_tower.is_empty()
    bested=first or sum_rounds(h.best_tower)>sum_rounds(splits)
    if bested:h.best_tower=splits.duplicate()
    h.ascents=mini(99999,h.ascents+1)
    prize=h.grant(940 if first else 490,{"prism":2})
    var coins=320 if first else 160
    if h.Stars.LUCK in h.nodes:coins=roundi(coins*1.25)
    prize.coins=mini(coins,999999-g.kit.coins)
    prize.stars=mini(16 if first else 8,99999-g.kit.stars)
    g.kit.award(prize.coins,prize.stars)
    if prize.levels>0:g.rest()
    g.mark("zenith")
    g.snapshot("Main",return_to)

func advance(g)->bool:
    if not active or last() or splits.size()!=index+1:return false
    index+=1
    prepare(g)
    return true

func leave(g):
    if not prize.is_empty():
        g.warm_reward="称号    ·    星穹守灯人        最佳  %d 回合"%sum_rounds(g.hero.best_tower)
        if prize.gain>0:g.gains.append(prize)
    else:g.warm_reward="离开星穹深渊    ·    行囊与旅途状态已保留"
    stop()
    g.encounter=""
    g.sentinel=false
    g.wild_region=""
    g.ambush=false
    g.battle_start={}
    g.retrying=false
    g.won_before=false
    g.result={}
