extends RefCounted
## One fork per constellation. At the fork either path can feed the next star.
enum {EDGE, ECHO, CRACK, COMBO, BRIGHT, METEOR, FLAME, LEAN, SPRING, PRISM, SOLAR, AURORA,
    CLOAK, LUCK, FIND, BREEZE, RADIUS, EMBER}
const TITLES=["晨曦剑杖","提灯秘术","旅者之心"]
const STYLES=["连击  /  破防","元素  /  续航","探索  /  生存"]
const COLOR=[Color("ffba72"),Color("88d6ff"),Color("88ebbd")]
const COST=[1,1,1,2,2,3]
const PARENT=[[],[0],[0],[1,2],[3],[4]]
const PATHS=[[0,1],[0,2],[1,3],[2,3],[3,4],[4,5]]
const NAMES=[
    "磨锋","回响","碎甲","踏星","夺势","星陨连击",
    "灯芯","节流","星泉","折光","余焰","极光星爆",
    "厚绒","行商","寻宝","逐风","长明","不屈灯火"]
const INFO=[
    ["物理攻击提高 12%。","普攻、圣辉斩和剑杖战技","都享受这项加成。"],
    ["每回合有 35% 的机会","让普攻额外命中一段。","行动前可查看预计段数。"],
    ["敌方护盾破碎后，","所有直接攻击在双倍伤害","基础上再提高 25%。"],
    ["连续进攻时，第二段起","每一击伤害提高 15%。","增压和奥义同样有效。"],
    ["击破护盾的那一击","追加 60% 直接伤害，","并立刻回复 1 BP。"],
    ["9 键   ·   基础 14 MP","四段敲击，首段必削盾。","每点增压再追击一段。"],
    ["法术攻击提高 12%。","同时提高森息治愈的","生命回复量。"],
    ["所有消耗魔力的战技","减少 2 MP 消耗。","包括守灯和天赋战技。"],
    ["每回合开始恢复 5 MP。","即使上回合未进攻，","也能获得星泉的补给。"],
    ["火、光、雷三种元素","直接伤害提高 16%。","对极光星爆的每段生效。"],
    ["火焰命中时附加灼烧。","连续两轮造成法攻 22%","的伤害，重复命中刷新。"],
    ["0 键   ·   基础 18 MP","依次释放火、光、雷。","每点增压追加一段光芒。"],
    ["生命上限增加 48。","防御提高 10。","旅店和篝火可免费休整。"],
    ["获得的经验提高 20%。","战斗结算的林币","额外增加 25%。"],
    ["每场战斗有 40% 机会","额外找到一件主素材。","不影响保底收获。"],
    ["冲刺速度提高 12%。","跳跃高度提高 8%。","可与风羽短靴叠加。"],
    ["提灯脉冲半径增加 2 米。","冷却时间缩短 0.6 秒。","可与棱光镜叠加。"],
    ["首次遭受致命一击时","保留 25% 最大生命，","每场战斗限一次。"]]

static func fee(id:int)->int:
    return COST[id%6]

static func cost(nodes:Array)->int:
    var spent=0
    for id in nodes:spent+=fee(id)
    return spent

static func ready_for(id:int,nodes:Array)->bool:
    if id<0 or id>=NAMES.size() or id in nodes:return false
    var i=id%6
    if i==0:return true
    for parent in PARENT[i]:
        if id-i+parent in nodes:return true
    return false

static func previous(id:int)->String:
    var i=id%6
    var names=[]
    for p in PARENT[i]:names.append(NAMES[id-i+p])
    return " 或 ".join(names)

static func valid(raw,limit:int)->Array:
    # Preserve verified purchase order. An orphan, duplicate or impossible
    # purchase can never grant an unearned power after a damaged save.
    var result=[]
    if raw is Array:
        for i in raw:
            if i is int and ready_for(i,result) and fee(i)<=limit:
                result.append(i)
                limit-=fee(i)
    return result
