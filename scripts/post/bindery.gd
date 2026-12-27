extends RefCounted
## No. 13, the bookbinder. The order of memories follows the two notes
## verbatim and the traveller can re-read both at any time.
const Roads=preload("res://scripts/post/roads.gd")
const INDOORS=["ten_binder","ten_left","ten_right","ten_core","ten_exit"]
const MEMORY=["钟声","纸船","雨滴"]
const ORDER=[2,0,1]
const VERSE=[
    "雨落得太急，连写好的地址都化在水里。小小的手撑开一把伞，伞下挤着六家人。",
    "山上敲响了钟。一个人从人堆里钻出来，说，让我再跑一趟。",
    "最后一只船解开了缆绳。很久以后，船头那盏小灯还在亮。"
]
var sequence:=[]

static func goal(m):
    if m.has("bound"):return "书已装订   ·   南门返回森荫镇"
    if m.has("rainpage") and m.has("tollpage"):return "沿中央的书堆跃上星钟台"
    if m.has("rainpage"):return "登上东侧书堆，取下钟页"
    if m.has("tollpage"):return "登上西侧书堆，取下雨页"
    return "从南向北跃上两侧书堆，找回残页"

static func doorstep():
    return Roads.DEST.ten_folio[2]+Vector3(0,0,1.57)

func move(p,path:String,outside:bool):
    if p.f.mode=="talk":p.f.end_talk()
    p.f.mode="travel"
    p.f.lock(true)
    Journey.checkpoint()
    Travel.change(path,false,doorstep() if outside else null,Vector2.DOWN if outside else Vector2.UP)

func meet(p):
    var m=p.m
    var world=p.f.world
    var id=p.subject
    if id=="ten_exit":
        move(p,Travel.TOWN,true)
        return
    if id=="ten_folio":
        if not m.has("library"):
            p.say(["书页间夹着三张空信封。收齐三封漂流信笺，在书前用 G 照亮这行小字。","「致那些不记得地址、却仍想把信投出去的人。」"],[],"没有地址的书")
        else:
            p.say(["眼前的书脊裂开一道窄窄的光。你听见了无数人一起翻页的声音。"],[["走进无址书库","arc_enter"],["留在镇上","back"]],"无址书库")
        return
    if id=="ten_binder":
        var marks=m.count("won",6)
        if marks==6 and not m.has("lampgift"):
            p.say(["六次对弈，六枚棋印。你走过的每一扇窗都为你亮了灯。","这是把窗外那片海的颜色染进灯芯的小把戏。按 L，再按 B，就能在原色和星墨之间切换。"],
                [["接过星墨灯芯","arc_lamp"],["先放在这里","back"]])
            return
        if m.has("bound"):
            p.say(["你修好的书，已经放到够得着的第一层。小孩子来翻的时候，手上沾着面粉。","有一天，书页上多了一句「我记得回家的路」。下面是六种不同的笔迹。"])
            return
        var hint="与六位委托人下邮路棋，每赢一位，北墙就多一盏灯。你已经点亮了 %d 盏。"%marks
        p.say(["欢迎来到无址书库。我叫岚页，专门替没有地址的信缝书脊，等写信的人来找。","两册旧书把涨水那晚的先后次序弄乱了。南边的矮书能站人，试着一路跳到北边的高处。","记住两页上的话，再到正中的星钟下，替它们排好顺序。",hint])
        return
    if id in ["ten_left","ten_right"]:
        var rain=id=="ten_left"
        var k="rainpage" if rain else "tollpage"
        var first=m.grant(Journey,k,48,30,{},1)
        if first:
            world.reveal()
            Journey.checkpoint()
        var cue="钟响时，雨水已经没过了门槛。雨滴在钟声之前。" if rain else "钟声过去了很久，那只纸船才离开码头。纸船在钟声之后。"
        var next="两页齐了。书脊中央升起三摞书，沿红毯往北跳，去拨动星钟。" if world.have_pages() else "对面的书堆上，还有一页残信。"
        if m.has("bound"):next="旧日的笔迹在纸背浮了出来。再见，旅人。"
        p.say([cue,next],[],"褪色的雨页" if rain else "停摆的钟页")
        return
    if id=="ten_core":
        if m.has("bound"):
            p.say(VERSE+["书签上的字很小。迷路时，按 L、B，再按 R，折回森荫镇。"],[],"无址书库  ·  归页")
        elif world.have_pages():
            sequence.clear()
            puzzle(p)

func puzzle(p):
    var choices=[]
    var trace=[]
    for k in sequence:trace.append(MEMORY[k])
    for k in 3:
        if not sequence.has(k):choices.append([MEMORY[k],"arc_add"+str(k)])
    p.say(["把涨水之夜缝成一本书。最先该读到哪一页？" if not sequence else "已经写下了"+"、".join(trace)+"。接下来呢？"],choices,"星钟  ·  第 %d 页   /   3"%(sequence.size()+1))

func answer(p,command):
    if command=="arc_enter":
        if p.m.has("library"):
            if Journey.pin_id=="ten_folio":p.m.pin(Journey,"")
            move(p,Travel.ARCHIVE,false)
    elif command=="arc_lamp":
        if p.m.count("won",6)==6 and p.m.grant(Journey,"lampgift",104,80,{"prism":2},4):
            p.m.aurora=true
            Journey.checkpoint()
            p.f.world.reveal()
        p.say(["细细的蓝光从灯芯淌下来，落到你手背上。像一滴不肯蒸发的海水。"])
    elif command=="arc_again":
        sequence.clear()
        puzzle(p)
    elif command.begins_with("arc_add"):
        sequence.append(int(command.right(1)))
        if sequence.size()<3:
            puzzle(p)
        elif sequence!=ORDER:
            p.say(["线头卡住了。钟响时，门槛已经淹了。船离开时，钟声已经停了。"],[["拆线重排","arc_again"],["稍后再来","back"]],"星钟  ·  倒转的书页")
        else:
            if p.m.grant(Journey,"bound",166,90,{"prism":2},5):
                p.f.world.reveal()
                Journey.checkpoint()
            p.say(VERSE+["得到书签「归页」。在室外站稳，按 L 打开信册，再按 B 和 R，即可回到森荫镇邮筒。"],[],"书已装订  ·  归页")
