extends "res://scripts/ui/ink.gd"
## A local game played with collected postmarks. The score is settled
## by the last move; cancelling never consumes a letter or an item.
const Game=preload("res://scripts/post/lamps.gd")
const Roads=preload("res://scripts/post/roads.gd")
const HERO=preload("res://assets/characters/hero/walk_S_01.png")
const SKY=Color("75e4d9")
const SUN=Color("ffba72")
const BLUE=Color("18474c")
const BROWN=Color("633d29")
const START=Rect2(885,581,230,49)
const CHANGE=Rect2(628,581,229,49)
const EXIT=Rect2(1121,53,77,36)
const SKIP=Rect2(533,581,214,49)
var f
var m
var g=Game.new()
var rival:=0
var foe:=""
var face
var mode:="ready"
var hand:=[]
var slot:=0
var pos:=5
var wait:=0.
var gleam:=0.
var note:=""
var won:=false
var prize:=false

func open(post,who:int):
    f=post.f
    m=post.m
    mode="ready"
    f.mode="lamps"
    f.lock(true)
    f.ttl=0.
    f.cam.scenic=false
    rival=who
    foe=Roads.PEOPLE[Roads.SIDES[rival]].get_slice(" · ",1)
    face=f.objects[Roads.SIDES[rival]].node.texture
    hand=m.pack.duplicate()
    note=""
    wait=0.
    gleam=0.
    slot=0
    pos=5
    mouse_filter=MOUSE_FILTER_STOP
    show()
    Score.cue("page",-6.)

func leave():
    if not visible:return
    f.mode="free"
    f.lock(false)
    mouse_filter=MOUSE_FILTER_IGNORE
    hide()
    Score.cue("return",-10.)

func begin():
    if not m.valid_pack(hand):
        note="选出四枚不同的邮票"
        return
    if m.pack!=hand:
        m.pack=hand.duplicate()
        Journey.checkpoint()
    g.start(rival,hand)
    won=false
    prize=false
    mode="playing"
    slot=0
    pos=5
    gleam=.0
    wait=.55 if Score.motion else .23
    note=""
    Score.cue("letter",-5.,1.16)

func change():
    mode="pack"
    pos=0
    note=""

func done():
    if mode!="playing" or not g.over():return
    mode="done"
    wait=0.
    var a=g.score(0)
    var b=g.score(1)
    won=a>b
    prize=won and m.grant(Journey,"won%d"%rival,72,54,{},2)
    m.scores[rival]=maxi(m.scores[rival],a)
    Journey.checkpoint()
    note="首胜    林币 +54   星辉 +2   经验 +72" if prize else ("这枚棋印已经到手" if won else "再试一次，手牌和物资都还在")
    if prize and m.count("won",6)==6:note="六枚棋印已齐    ·    书库里有一盏新灯"
    Score.cue("find" if won else "page",-7.)

func play(k:int,n:int):
    if not g.play(k,n):return
    Score.cue("letter",-6.,.86+g.history.size()*.066)
    gleam=.5
    note=""
    if g.over():done()
    elif g.side==1:wait=.72 if Score.motion else .29
    else:
        slot=g.hands[0].find_custom(func(i):return i>=0)
        if not g.legal(slot,pos):
            for j in 16:
                if g.legal(slot,j):
                    pos=j
                    break

func _process(dt):
    if not visible:return
    tick(dt)
    if mode in ["playing","done"]:gleam=maxf(0.,gleam-dt)
    if mode=="playing" and g.side==1:
        wait=maxf(0.,wait-dt)
        if wait<=0.:
            var pair=g.choose(rival)
            play(pair.x,pair.y)

func pick(n:int):
    if not m.owns(n):
        note="收集「"+Roads.STAMPS[n-4][0]+"」后解锁"
        return
    if hand.has(n):hand.erase(n)
    elif hand.size()==4:
        note="先点一枚已选的邮票将它撤下"
        return
    else:hand.append(n)
    note=""
    Score.cue("letter",-8.,1.+hand.size()*.06)

func cell(n:int)->Rect2:return Rect2(417+(n%4)*113,132+(n>>2)*108,106,101)
func stamp(n:int)->Rect2:return Rect2(108+(n%4)*162,137+(n>>2)*113,150,104)
func handbox(i:int,who:int)->Rect2:
    return Rect2(90+813*who,246+i*79,288,71)
func on_rect(p:Vector2,rect:Callable)->int:
    for n in 16:
        if rect.call(n).has_point(p):return n
    return -1

func hint():
    if mode!="playing" or g.side==1:return
    var pair=g.choose(3)
    slot=pair.x
    pos=pair.y
    note="建议落点"
    Score.cue("page",-12.)

func _input(e):
    if not visible or f.mode!="lamps":return
    if e is InputEventMouseMotion:
        if mode=="playing" and g.side==0:
            var hovered=on_rect(e.position,cell)
            if hovered!=-1:pos=hovered
        elif mode=="pack":
            var hovered=on_rect(e.position,stamp)
            if hovered!=-1:pos=hovered
        return
    var key=e is InputEventKey and e.pressed and not e.echo
    var click=e is InputEventMouseButton and e.pressed
    if not (key or click):return
    get_viewport().set_input_as_handled()
    var ok=key and e.keycode in [KEY_E,KEY_ENTER,KEY_KP_ENTER,KEY_SPACE]
    var mouse=e.position if click else Vector2(-1,-1)
    if (key and e.keycode==KEY_ESCAPE) or (click and (e.button_index==MOUSE_BUTTON_RIGHT or EXIT.has_point(mouse))):
        if mode=="pack":
            hand=m.pack.duplicate()
            mode="ready"
            note=""
        else:leave()
        return
    if click and e.button_index!=MOUSE_BUTTON_LEFT:return
    if mode in ["ready","done"]:
        if ok or START.has_point(mouse):begin()
        elif (key and e.keycode==KEY_F) or CHANGE.has_point(mouse):change()
        return
    if mode=="playing" and g.side!=0:return
    if key:
        var dx=int(e.keycode in [KEY_D,KEY_RIGHT])-int(e.keycode in [KEY_A,KEY_LEFT])
        var dy=int(e.keycode in [KEY_S,KEY_DOWN])-int(e.keycode in [KEY_W,KEY_UP])
        if dx or dy:
            pos=posmod(pos%4+dx,4)+4*posmod((pos>>2)+dy,4)
            note=""
            Score.cue("page",-15.)
            return
    if mode=="pack":
        if (key and e.keycode==KEY_F) or START.has_point(mouse):
            begin()
            return
        var i=on_rect(mouse,stamp)
        if i>=0:pos=i
        if ok or i!=-1:pick(pos)
        return
    if (key and e.keycode==KEY_H) or SKIP.has_point(mouse):
        hint()
        return
    for i in 4:
        if (key and e.keycode==KEY_1+i) or handbox(i,0).has_point(mouse):
            if g.hands[0][i]>=0:
                slot=i
                note=""
                Score.cue("letter",-9.)
            return
    var n=on_rect(mouse,cell)
    if n!=-1:pos=n
    if ok or n!=-1:
        if g.legal(slot,pos):play(slot,pos)
        else:note="灯芯不可覆盖"

func shape(id:int,p:Vector2,k:float,c:Color):
    for z in range(-2,3):
        for x in range(-2,3):
            var coord=Vector2i(x,z)
            var h=p+Vector2(coord)*k
            var lit=coord in Game.RAYS[id]
            if coord==Vector2i.ZERO:
                rhomb(h,k*.61,LIGHT)
            elif lit:draw_rect(Rect2(h-Vector2.ONE*k*.36,Vector2.ONE*k*.72),c)
            else:draw_circle(h,k*.095,Color(c,.38))

func button(rect:Rect2,title:String,hot:bool):
    cut_panel(rect,Color("4f3926") if hot else INK,GOLD if hot else RIM,8)
    text(title,rect.get_center().x,rect.get_center().y+7,18,LIGHT if hot else PAPER,ui,1)

func ledger():
    for i in 16:
        var r=stamp(i)
        var c=r.get_center()
        var picked=i in hand
        var a=m.owns(i)
        cut_panel(r,BLUE if picked else (BOOK if a else INK),GOLD if pos==i else (SKY if picked else FAINT),8.,2.4 if pos==i else 1.)
        shape(i,c-Vector2(0,15),12.,SKY if a else FAINT)
        text(Game.TITLES[i] if a else ("信笺 %02d"%(i-3)),c.x,c.y+39,16,PAPER if a else ASH,ui,1)
        if picked:rhomb(c+Vector2(56,-35),5,GOLD)
    text("随身邮票    %d / 4"%hand.size(),824,163,24,LIGHT,serif)
    for i in 4:
        var rect=Rect2(824,185+i*68,316,60)
        cut_panel(rect,BOOK,Color(RIM,.7),6.)
        if i<hand.size():
            shape(hand[i],rect.position+Vector2(42,30),10.,SKY)
            text(Game.TITLES[hand[i]],913,rect.position.y+37,20,PAPER,serif)
        else:text("未选择",913,rect.position.y+37,18,ASH)
    var message="旅程自带的邮票" if pos<4 else "出自「"+Roads.STAMPS[pos-4][0]+"」"
    text(message,824,488,18,GOLD)
    text(note if note!="" else "选中已有邮票可撤下，凑齐四枚开局。",824,528,17,RED if note!="" else ASH)
    button(START,"F    带上邮票开局",hand.size()==4)

func player_panel(who:int):
    var ours=who==0
    var c=SKY if ours else SUN
    var x=90+813*who
    cut_panel(Rect2(x,132,288,102),BOOK,c,13.)
    draw_texture_rect_region(HERO if ours else face,Rect2(x+1,138,90,90),Rect2(0,0,HERO.get_width(),HERO.get_height()) if ours else Rect2(0,0,72,72))
    text("提灯旅人" if ours else foe,x+94,167,22,c,serif)
    text("蓝灯" if ours else "橙灯",x+94,210,16,ASH)
    text(str(g.score(who)),x+256,207,37,c,num,2)
    for i in 4:
        var b=handbox(i,who)
        var id=g.hands[who][i]
        var sel=ours and i==slot and g.side==0 and mode=="playing"
        cut_panel(b,BLUE if sel else BOOK,c if sel else Color(c,.32) if id>=0 else Color(RIM,.35),8.,2. if sel else 1.)
        if id==-1:
            text("已盖印",b.get_center().x,b.get_center().y+6,16,FAINT,ui,1)
            continue
        shape(id,b.position+Vector2(57,35),12.,c)
        text(Game.TITLES[id],x+116,b.position.y+43,22,LIGHT if sel else PAPER,serif)
        if ours:keycap(str(i+1),x+248,b.position.y+35,c,28)
        elif g.last and g.last[1]==id:rhomb(b.get_center()+Vector2(104,0),4,c)

func draw_game():
    player_panel(0)
    player_panel(1)
    var preview=g.coverage(slot,pos) if mode=="playing" and g.side==0 else 0
    cut_panel(Rect2(406,121,468,447),Color("0b1a21"),GOLD,13.)
    for i in 16:
        var r=cell(i)
        var p=r.get_center()
        var bit=1<<i
        var ours=bool(g.lights[0]&bit)
        var lit=ours or bool(g.lights[1]&bit)
        var c=(SKY if ours else SUN) if lit else FAINT
        var sealed=bool(g.fixed&bit)
        var active=pos==i and mode=="playing" and g.side==0
        var edge=GOLD if active else (SKY if preview&bit else Color(c,.65))
        var bg=(BLUE if ours else BROWN) if lit else (Color("193342") if (i%4+(i>>2))%2 else Color("1b2b34"))
        cut_panel(r,bg,edge,8.,3. if active else (2. if preview&bit else 1.))
        if g.last and gleam>0. and g.last[3]&bit:cut_panel(r.grow(-3),Color(c,gleam*.61),Color.TRANSPARENT,6.)
        if sealed:lantern(p+Vector2(0,3),1.2,c)
        elif lit:
            for j in 6:draw_circle(p,9+j*4,Color(c,.043))
            rhomb(p,12,c)
            rhomb(p,19,c,true)
        else:rhomb(p,5,Color(ASH,.32),true)
        if preview&bit:
            if active:rhomb(p,29,GOLD,true)
            else:
                for side in [-1,1]:rhomb(p+Vector2(side*31,0),4,SKY)
    if mode=="playing":
        var explain=foe+"正在落子…" if g.side==1 else ("选中蓝框    ·    点亮 %d 格"%Game.count(preview) if preview else "这里已有一盏灯")
        text(note if note!="" else explain,93,614,18,SKY if preview else LIGHT)
        button(SKIP,"H    提示落点",false)
        var stolen=Game.count(preview&g.lights[1])
        var detail="其中可以翻转 %d 盏橙灯"%stolen if stolen else "每个人共四枚灯芯"
        text(detail,1185,614,17,SUN if stolen else ASH,ui,2)
    else:
        text(note,93,613,18,GOLD if prize else SKY)
        button(CHANGE,"F    调整邮票",false)
        button(START,"E    再来一局",true)

func intro():
    cut_panel(Rect2(96,138,488,427),Color("1b333b"),Color(RIM,.8),13.)
    draw_texture_rect_region(face,Rect2(119,149,133,133),Rect2(0,0,72,72))
    text(Roads.PEOPLE[Roads.SIDES[rival]],268,206,25,LIGHT,serif)
    text("棋友   %02d     ·     最佳   %d 盏"%[rival+1,m.scores[rival]],268,248,17,SKY)
    rule(130,551,289,RIM)
    var tip=Game.TIPS[rival]
    var split=tip.find("。")+1
    if split<=0:split=18
    text(tip.left(split),137,334,20,PAPER,serif)
    text(tip.substr(split),137,365,20,PAPER,serif)
    for i in 4:
        var x=186+102*i
        shape(Game.SUITS[rival][i],Vector2(x,428),14.,SUN)
        text(Game.TITLES[Game.SUITS[rival][i]],x,490,17,SUN,ui,1)
    text("对手的邮票",340,537,17,ASH,ui,1)
    text("一枚邮票，照亮几扇窗",645,182,29,GOLD,serif)
    for i in 3:
        var y=244+i*67
        rhomb(Vector2(658,y-6),15,RIM,true)
        text(str(i+1),658,y,17,LIGHT,num,1)
        text(["棋友先行。每人四手，每手一枚灯芯。","邮票花纹内的窗换成你的颜色，灯芯锁定。","四手后，比谁点亮的格子多。蓝色是你。"][i],690,y,20,PAPER)
    text("你的邮票",644,437,18,SKY)
    for i in 4:
        var x=709+119*i
        shape(hand[i],Vector2(x,484),13.,SKY)
        text(Game.TITLES[hand[i]],x,544,17,SKY,ui,1)
    text("棋印    %d / 6     ·     漂流信笺可以解锁新邮票"%m.count("won",6),98,613,17,ASH)
    button(CHANGE,"F    调整邮票",false)
    button(START,"E    开局",true)

func _draw():
    if not visible or not f:return
    draw_rect(Rect2(0,0,1280,720),Color("04111bbc"))
    cut_panel(Rect2(51,28,1178,664),Color("0d202bfa"),GOLD,19.)
    cut_panel(Rect2(60,37,1160,646),Color.TRANSPARENT,Color(RIM,.52),13.,1.)
    lantern(Vector2(113,75),.75)
    text("邮 路 棋",150,84,26,LIGHT,serif)
    rule(89,1192,111,RIM)
    var title="灯下对弈    ·    "+foe
    var help="E   开局       F   换邮票       Esc   离席"
    if mode=="pack":
        title="选择四枚邮票     /     已有 %d 枚"%(4+m.count("mail",12))
        help="方向键   选择       E   加入或撤下       F   开局       Esc   返回"
        ledger()
    elif mode=="ready":intro()
    else:
        if mode=="done":
            var outcome="你赢了" if won else ("平局" if g.score(0)==g.score(1) else foe+"赢了")
            title=outcome+"    ·    %d 比 %d"%[g.score(0),g.score(1)]
            help=Game.WON[rival] if won else Game.TIPS[rival]
        else:
            title="第 %d 手    ·    "%(1+(g.history.size()>>1))+("点亮你的蓝灯" if g.side==0 else foe+"执橙灯")
            help="1 至 4  选择邮票      方向键  移动      E  点灯      H  提示      Esc  离席"
        draw_game()
    text(title,674,83,23,GOLD,serif,1)
    text(help,640,664,17,LIGHT if mode=="done" else ASH,ui,1)
    cut_panel(EXIT,INK,RIM,5.)
    text("返回" if mode=="pack" else "离席",1160,77,16,PAPER,ui,1)
