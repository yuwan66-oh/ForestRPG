extends RefCounted
## Four lanterns per side. A seal lights a pattern but only the square
## directly under a lantern is permanent. Nothing is drawn at random.
const TITLES=["路灯","篱门","纸桥","春风", "猫爪","拔节","山谷","松针", "乘风","燕归","借月","水镜", "深港","汽笛","钟楼","初雪"]
# Offsets from the amber center, shown in the hand exactly as on the board.
const RAYS=[
    [Vector2i(-1,0),Vector2i(1,0),Vector2i(0,1)],
    [Vector2i(-1,-1),Vector2i(1,-1),Vector2i(0,-1)],
    [Vector2i(-1,0),Vector2i(1,0),Vector2i(2,0)],
    [Vector2i(0,-1),Vector2i(1,0),Vector2i(0,1)],
    [Vector2i(-1,-1),Vector2i(1,-1),Vector2i(0,1),Vector2i(0,2)],
    [Vector2i(0,-1),Vector2i(0,-2),Vector2i(0,1),Vector2i(1,-1)],
    [Vector2i(-2,0),Vector2i(-1,1),Vector2i(1,1),Vector2i(2,0)],
    [Vector2i(-1,0),Vector2i(-1,-1),Vector2i(-1,-2),Vector2i(-2,-1)],
    [Vector2i(0,-1),Vector2i(1,-1),Vector2i(1,-2),Vector2i(2,-2)],
    [Vector2i(-1,1),Vector2i(-2,0),Vector2i(1,-1),Vector2i(0,-2)],
    [Vector2i(-1,0),Vector2i(-1,-1),Vector2i(0,-2),Vector2i(1,-2)],
    [Vector2i(0,1),Vector2i(0,2),Vector2i(1,1),Vector2i(1,2)],
    [Vector2i(-2,0),Vector2i(-1,0),Vector2i(-2,1),Vector2i(0,-1)],
    [Vector2i(-1,0),Vector2i(1,0),Vector2i(0,1),Vector2i(-2,1)],
    [Vector2i(-1,1),Vector2i(1,1),Vector2i(0,-1),Vector2i(0,-2)],
    [Vector2i(-1,1),Vector2i(-1,-1),Vector2i(1,1),Vector2i(1,-1)]
]
const SUITS=[[0,1,4,5],[1,3,12,13],[2,0,6,7],[8,9,3,1],[1,10,11,6],[15,14,7,13]]
const TIPS=[
    "煤球总爱把中间那盏踢翻。你试试先占它？",
    "边角也能亮。别把灯芯都放正中间。",
    "亮着的窗还能换颜色，只有灯芯不会变。",
    "留一枚能越过灯芯的邮票，最后再用。",
    "看我的手牌。选好一格，就能截住我的光。",
    "先算自己的灯，再想想对方能把哪一盏吹灭。"
]
const WON=[
    "我输得心服口服。喏，这一局算煤球请的。",
    "锅都沸了！你的晚饭我请。",
    "一盏一盏，像雨声在屋檐下接力。",
    "真厉害。下次得叫麻雀也来帮忙！",
    "灯光穿过一面镜子，点亮了另一边的窗。",
    "这是雪岭的规矩。赢的人，要替下一位点灯。"
]
var rival:int
var hands:Array
var side:int
var lights:=[0,0]
var fixed:=0
var history:=[]
var cells:=[]
var last:=[]
var serial:=0

func _init():
    # Positions keep a 4x4 bit mask. Edges are clipped, never wrapped.
    for shape in RAYS:
        var masks=[]
        for n in 16:
            var source=Vector2i(n%4,n>>2)
            var mask=1<<n
            for d in shape:
                var p=source+d
                if p.x>=0 and p.x<=3 and p.y>=0 and p.y<=3:mask|=1<<(p.x+4*p.y)
            masks.append(mask)
        cells.append(masks)

func start(who:int,pack:Array):
    rival=who
    hands=[pack.duplicate(),SUITS[who].duplicate()]
    side=1  # Host opens, visitor always has the last lantern.
    lights=[0,0]
    fixed=0
    history.clear()
    last=[]
    serial+=1

static func count(n:int)->int:
    var a=n-((n>>1)&0x5555)
    a=(a&0x3333)+((a>>2)&0x3333)
    return (((a+(a>>4))&0x0f0f)*0x0101>>8)&0x1f

func score(i:int)->int:return count(lights[i])

func over()->bool:return history.size()>=8

func legal(slot:int,n:int)->bool:
    return not over() and slot>=0 and slot<4 and n>=0 and n<16 and hands[side][slot]>=0 and (fixed & (1<<n))==0

func coverage(slot:int,n:int)->int:
    return (cells[hands[side][slot]][n] & ~fixed) if legal(slot,n) else 0

func play(slot:int,n:int)->bool:
    if not legal(slot,n):return false
    var mask=coverage(slot,n)
    last=[side,hands[side][slot],n,mask,mask&lights[1-side]]
    history.append(last)
    lights[side]|=mask
    lights[1-side]&=~mask
    fixed|=1<<n
    hands[side][slot]=-1
    side=1-side
    return true

func reply_gain(who:int,locked:int,mine:int,theirs:int)->int:
    var best=0
    for card in hands[who]:
        if card<0:continue
        for k in 16:
            if locked&(1<<k):continue
            var bit=cells[card][k]&~locked
            var gain=count(bit&~mine)+count(bit&theirs)
            if gain>best:best=gain
    return best

func choose(strength:int)->Vector2i:
    # Everyone sees both hands. Later opponents notice threatened lanes,
    # while the first two prefer their own motifs to spoiling the player's.
    var best:=-99999
    var move=Vector2i(-1,-1)
    var own=lights[side]
    var enemy=lights[1-side]
    for slot in 4:
        if hands[side][slot]==-1:continue
        for n in 16:
            if fixed&(1<<n):continue
            var mask=cells[hands[side][slot]][n]&~fixed
            var gain=count(mask&~own)
            var steals=count(mask&enemy)
            var center=1 if n in [5,6,9,10] else 0
            var phrase=(slot*37+n*19+rival*11+serial*13+history.size()*7)%31
            var value=gain*100+steals*100
            if strength<2:value=gain*53+steals*11+phrase*(5-strength*2)
            elif strength>=4 and history.size()<7:
                var counter=reply_gain(1-side,fixed|(1<<n),enemy&~mask,own|mask)
                value-=counter*[39,71,98][mini(strength-4,2)]
            if history.size()<6 and strength>=2:value+=center*12
            value+=phrase>>2
            if value>best:
                best=int(value)
                move=Vector2i(slot,n)
    return move
