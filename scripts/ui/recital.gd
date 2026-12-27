extends "res://scripts/ui/ink.gd"
## Numbers are instrument switches. E always means the currently highlighted
## destination, keeping music controls separate from navigation.
const Company=preload("res://scripts/post/company.gd")
const Roads=preload("res://scripts/post/roads.gd")
const Cards=preload("res://assets/ui/ten_cards.png")
const Wave=preload("res://assets/ui/ten_levels.png")
const COLORS=[Color("aadd8c"),Color("80dcd6"),Color("f0b1de"),Color("99bfff"),Color("f7b27b"),Color("c1beff")]
const SHEET=Rect2(69,55,1142,607)
const EXIT=Rect2(1061,88,110,38)
const PLAY=Rect2(631,554,144,49)
const SEEK=Rect2(787,554,211,49)
const STAGE=Rect2(1011,554,154,49)
const CURTAIN=Rect2(1099,36,145,39)
var f
var post
var m
var live=false
var from_book=false
var quiet=false
var index=0
var mask=0
var open_parts=0
var twinkle=0.
var art=[]
var levels
var message=""
var age=0.

func _ready():
    super()
    hide()
    for id in Company.JOBS:art.append(load("res://assets/characters/folk/"+id+".png"))
    levels=Wave.get_image()

func open(p,onstage:bool=false,track_id=-1):
    post=p
    f=p.f
    m=Journey.letters
    live=onstage
    from_book=f.mode=="letters"
    f.mode="concert"
    f.lock(true)
    f.cam.scenic=false
    f.ttl=0.
    mouse_filter=MOUSE_FILTER_STOP
    quiet=false
    index=f.Atlas.OUTDOORS.find(f.place)
    if index<0:index=0
    if track_id>=0:index=track_id
    open_parts=0
    for i in 6:
        if m.has("part%d"%i):open_parts|=1<<i
    mask=open_parts if track_id<0 else open_parts&(1<<index)
    age=0.
    twinkle=0.
    if live:post.band.gather()
    show()
    Score.ensemble(self,mask)
    tick(0.)

func finish(book:bool=false):
    if live:post.band.disperse()
    Score.ensemble(self,0)
    hide()
    mouse_filter=MOUSE_FILTER_IGNORE
    if book:
        f.mode="letters"
        if post.book:post.book.show()
        else:post.read_book()
    else:
        f.mode="free"
        f.lock(false)
        Score.cue("return",-14.)

func select_row(i):
    index=posmod(i,6)
    age=0.
    Score.cue("letter",-16.,1.+index*.08)

func switch_voice(i):
    index=i
    var flag=1<<i
    if open_parts&flag:
        mask^=flag
        Score.ensemble(self,mask)
        age=0.
        Score.cue("page",-20.,1.1)
    else:
        message="先带回「"+Company.CUES[i]+"」，再与"+Company.NAMES[i]+"交谈"
        age=1.6
        Score.cue("letter",-13.,.83)

func together():
    if not open_parts:
        message="还没有乐谱。按 E 追踪一位乐手。"
        age=1.9
        return
    mask=0 if mask==open_parts else open_parts
    Score.ensemble(self,mask)
    Score.cue("page",-18.)

func follow(id):
    var already=Journey.pin_id==id
    m.pin(Journey,"" if already else id)
    Journey.checkpoint()
    finish()
    f.notify("已取消追踪" if already else "已追踪    ·    "+f.Atlas.NAMES[Roads.zone(id)]+"    "+Roads.subject(id))

func row(i):
    if live:return Rect2(110+178*i,596,168,73)
    return Rect2(103,173+73*i,486,67)

func _input(e):
    if not visible or f.mode!="concert":return
    var key=e is InputEventKey and e.pressed and not e.echo
    var click=e is InputEventMouseButton and e.pressed
    if not key and not click:return
    get_viewport().set_input_as_handled()
    var code=e.keycode if key else KEY_NONE
    if click and e.button_index not in [MOUSE_BUTTON_LEFT,MOUSE_BUTTON_RIGHT]:return
    var p=e.position if click else Vector2(-1,-1)
    if code in [KEY_ESCAPE,KEY_L,KEY_TAB,KEY_J] or (click and e.button_index==MOUSE_BUTTON_RIGHT) or (CURTAIN if live else EXIT).has_point(p):
        finish(from_book and (code in [KEY_ESCAPE,KEY_J] or (click and e.button_index==MOUSE_BUTTON_RIGHT)))
        return
    if code>=KEY_1 and code<=KEY_6:switch_voice(code-KEY_1)
    elif code==KEY_SPACE or (not live and PLAY.has_point(p)):together()
    elif live:
        if code==KEY_V:quiet=not quiet
        elif code==KEY_P:f.photo()
        elif click and not quiet:
            for i in 6:
                if row(i).has_point(p):switch_voice(i)
    elif code in [KEY_W,KEY_UP,KEY_A,KEY_LEFT]:select_row(index-1)
    elif code in [KEY_S,KEY_DOWN,KEY_D,KEY_RIGHT]:select_row(index+1)
    elif code in [KEY_E,KEY_ENTER,KEY_KP_ENTER] or SEEK.has_point(p):follow(Company.where(m,index))
    elif code==KEY_R or STAGE.has_point(p):follow("ten_stage")
    elif click:
        for i in 6:
            var r=row(i)
            if r.has_point(p):
                if p.x>r.end.x-88:switch_voice(i)
                else:select_row(i)
                break

func _process(delta):
    if not visible:return
    tick(delta)
    age=maxf(0.,age-delta)
    twinkle=maxf(0.,twinkle-delta)

func meter(i,offset=0):
    if not Score.players or not Score.players.running:return 0.
    var frame=int(Score.players.seconds*16.)
    return levels.get_pixel(posmod(frame+offset,1024),i).r*Score.players.gain[i]

func bars(i,mid,y):
    for j in 5:
        var h=3.+meter(i,j-2)*18
        draw_rect(Rect2(mid+j*5-12,y-h*.5,3,h),COLORS[i])

func show_band():
    if quiet:return
    cut_panel(Rect2(36,36,302,64),INK,GOLD,10.)
    text("风 寄 归 帆",62,77,25,LIGHT,serif)
    text("湖 畔 场",307,75,17,TEAL,serif,2)
    cut_panel(CURTAIN,INK,RIM,6.)
    text("Esc    散场",1171,62,17,LIGHT,ui,1)
    if twinkle>0:
        cut_panel(Rect2(402,71,476,46),INK,GOLD,9.)
        text("六地合奏    ·    首演纪念    守望辉晶 ×2",640,102,21,LIGHT,serif,1)
    for i in 6:
        var r=row(i)
        var on=mask&(1<<i)
        var x=r.position.x
        cut_panel(r,Color("0c202af3"),COLORS[i] if on else RIM,9.)
        draw_texture_rect_region(art[i],Rect2(x+6,602,60,60),Rect2(0,0,72,72),Color.WHITE if on else ASH)
        text("%d   "%(i+1)+Company.ROLES[i],x+70,625,17,COLORS[i] if on else ASH)
        if on:bars(i,x+99,648)
        else:text("休止",x+82,654,15,ASH)
    cut_panel(Rect2(335,675,610,32),Color("0a1924e8"),RIM,6.)
    text("1 – 6   乐部开关       空格   合奏 / 休止       V   隐藏面板       P   拍照",640,697,17,PAPER,ui,1)

func _draw():
    if not visible:return
    if live:
        show_band()
        return
    draw_rect(Rect2(0,0,1280,720),Color("031019be"))
    cut_panel(SHEET,Color("0c1e29fc"),GOLD,16.)
    cut_panel(SHEET.grow(-9.),Color.TRANSPARENT,Color(RIM,.72),10.,1.)
    lantern(Vector2(136,106),.73)
    text("风 寄 归 帆",175,118,31,LIGHT,serif)
    text("六地采风    /    乐部    %d   ·   6"%m.count("part",6),383,114,19,TEAL,serif)
    text("露天首演已完成" if m.has("encore") else "收齐六部可在灯塔西岸开演",1033,113,17,GOLD,ui,2)
    cut_panel(EXIT,INK,RIM,6.)
    text("L   收起",1116,114,17,PAPER,ui,1)
    rule(106,1173,146,RIM)
    for i in 6:
        var r=row(i)
        var c=r.get_center()
        var hot=i==index
        var on=bool(mask&(1<<i))
        var got=open_parts&(1<<i)
        cut_panel(r,Color("3e3430") if hot else Color("152d3a"),GOLD if hot else Color("345563"),7.)
        draw_texture_rect_region(art[i],Rect2(107,c.y-32,64,64),Rect2(72*(int(clock*4)%6 if on else 0),0,72,72))
        text(Company.NAMES[i],179,c.y+7,21,COLORS[i],serif)
        text(Company.ROLES[i],256,c.y+6,17,PAPER)
        var s="已收录" if got else ("带给乐手" if m.has("air%d"%i) else ("去采风" if m.has("met%d"%i) else "未相识"))
        text(s,348,c.y+6,16,TEAL if got else ASH)
        cut_panel(Rect2(508,c.y-19,68,38),INK,COLORS[i] if on else RIM,6.)
        text(str(i+1),523,c.y+6,17,LIGHT if on else ASH,num,1)
        if on:bars(i,550,c.y)
        else:text("停" if got else "锁",552,c.y+6,15,ASH,ui,1)
    var i=index
    var col=COLORS[i]
    var id=Company.where(m,i)
    cut_panel(Rect2(625,172,546,370),BOOK,RIM,8.)
    draw_texture_rect_region(Cards,Rect2(634,181,528,151),Rect2(0,52*i,180,52))
    for n in 88:
        var height=0.
        for k in 6:height+=meter(k,n-84)
        var z=1.+minf(1.,height/(maxf(1.,m.count("part",6))*.75))*17.
        draw_rect(Rect2(636+6*n,354-z,4,2*z),col if n<84 else LIGHT)
    text(Company.CUES[i],652,416,24,LIGHT,serif)
    text(f.Atlas.NAMES[Roads.zone(id)],1143,415,18,col,serif,2)
    text(Company.NOTES[i] if m.has("air%d"%i) else Company.ROAD[i]+"，找"+Roads.subject(Company.JOBS[i])+"。",652,461,18,PAPER)
    var line=Company.HINT[i]+"   ·   站稳后按 G"
    if m.has("air%d"%i):line="带着声音回去见"+Company.NAMES[i]+"    ·    "+Company.ROAD[i]
    if m.has("part%d"%i):line="已收录   ·   按 %d 切换这个声部，不会打断其他乐手。"%(i+1)
    text(message if age>0 else line,652,508,17,GOLD if age>0 else ASH)
    for r in [PLAY,SEEK,STAGE]:cut_panel(r,BOOK,GOLD if r==SEEK else RIM,8.)
    text("空格   休止" if mask and mask==open_parts else "空格   合奏",703,586,17,LIGHT if open_parts else ASH,ui,1)
    text("E    取消追踪" if Journey.pin_id==id else "E   追踪"+Roads.subject(id),892,586,17,LIGHT,ui,1)
    text("R   取消琴台" if Journey.pin_id=="ten_stage" else "R   追踪琴台",1088,586,17,PAPER,ui,1)
    text("↑ ↓  选曲       1 – 6  乐部开关       空格  合奏 / 休止       E  追踪       Esc  返回",111,632,16,ASH)
    text("3 / 4     ·     90 BPM",1163,631,17,RIM,num,2)
