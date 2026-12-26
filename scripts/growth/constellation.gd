extends "res://scripts/ui/ink.gd"
const Stars=preload("res://scripts/growth/talents.gd")
const Growth=preload("res://scripts/growth/progression.gd")
const STARS=preload("res://assets/ui/eight/stars.png")
const EXIT=Rect2(1110,48,87,38)
const STUDY=Rect2(856,431,307,51)
const RESET=Rect2(857,497,305,46)
const PX=[238,364,364,487,612,742]
const PY=[0,-35,35,0,0,0]
var field
var hero
var cursor:=0
var confirm:=false
var feedback:=""
var remaining:=0.
var flare_id:=-1
var flare:=0.

func _ready():
    super()
    field=get_parent()
    hide()

func open():
    field.lock(true)
    field.mode="talent"
    hero=Journey.hero
    confirm=false
    feedback=""
    flare=0.
    clock=0.
    mouse_filter=MOUSE_FILTER_STOP
    Score.cue("page",-7.)
    show()

func close():
    if confirm:
        confirm=false
        return
    mouse_filter=MOUSE_FILTER_IGNORE
    hide()
    field.mode="free"
    field.lock(false)
    Score.cue("return",-9.)

func _process(delta):
    if not visible:return
    tick(delta)
    remaining=maxf(0.,remaining-delta)
    if remaining<=0:feedback=""
    flare=maxf(0.,flare-delta)

func hearth()->bool:
    return field.place in ["HearthInn","SnowInn"] or (field.place=="ForestTrail" and field.can_cook())

func tell(msg):
    feedback=msg
    remaining=2.8

func refund():
    if not hearth():
        tell("在旅店、雪松驿站或林道篝火旁洗点")
        return
    if hero.nodes.is_empty():
        tell("还没有使用天赋点")
        return
    if not confirm:
        feedback=""
        confirm=true
        Score.cue("page",-6.)
        return
    hero.nodes.clear()
    if field.pulse:field.pulse.refresh()
    Journey.clamp_vitals()
    Journey.checkpoint()
    confirm=false
    flare=0.
    tell("已返还全部 %d 点"%hero.points())
    Score.cue("eight_summon",-8.,1.3)

func choose(id:int):
    if id<0 or id>=18 or id==cursor:return
    cursor=id
    feedback=""
    confirm=false
    Score.cue("letter",-12.,1.15)

func study():
    if confirm:
        refund()
        return
    if cursor in hero.nodes:tell("这颗星已点亮")
    elif not Stars.ready_for(cursor,hero.nodes):tell("需要先点亮"+Stars.previous(cursor))
    elif hero.points()<Stars.fee(cursor):tell("还差 %d 点，升级可获得天赋点"%(Stars.fee(cursor)-hero.points()))
    elif hero.study(cursor):
        if field.pulse:field.pulse.refresh()
        Journey.checkpoint()
        tell("已习得「"+Stars.NAMES[cursor]+"」")
        flare_id=cursor
        flare=.73
        Score.cue("eight_node",-5.,.92+.06*(cursor%6))

func pos(i:int)->Vector2:
    return Vector2(PX[i%6],191+int(i/6.)*147+PY[i%6])

func _input(e):
    if not visible or Travel.busy:return
    if e is InputEventKey and e.pressed and not e.echo:
        var k=e.keycode
        if k in [KEY_TAB,KEY_ESCAPE,KEY_T]:close()
        elif k==KEY_Y:refund()
        elif k in [KEY_ENTER,KEY_KP_ENTER,KEY_SPACE,KEY_E]:study()
        elif not confirm:
            var col=cursor%6
            var row=cursor-col
            if k in [KEY_LEFT,KEY_A]:choose(row+posmod(col-1,6))
            elif k in [KEY_RIGHT,KEY_D]:choose(row+(col+1)%6)
            elif k in [KEY_UP,KEY_W]:choose(posmod(cursor-6,18))
            elif k in [KEY_DOWN,KEY_S]:choose((cursor+6)%18)
        get_viewport().set_input_as_handled()
    if e is InputEventMouseButton and e.pressed and e.button_index==MOUSE_BUTTON_RIGHT:
        close()
        get_viewport().set_input_as_handled()
        return
    var click=e is InputEventMouseButton and e.pressed and e.button_index==MOUSE_BUTTON_LEFT
    if not click and not e is InputEventMouseMotion:return
    var p=e.position
    var hot=true
    if EXIT.has_point(p):
        if click:close()
    elif RESET.has_point(p):
        if click:refund()
    elif STUDY.has_point(p):
        if click:study()
    elif not confirm:
        hot=false
        for i in 18:
            if p.distance_to(pos(i))<=33:
                hot=true
                choose(i)
                if click:study()
                break
    mouse_default_cursor_shape=CURSOR_POINTING_HAND if hot else CURSOR_ARROW
    get_viewport().set_input_as_handled()

func star_icon(id,p,r,tint):
    draw_texture_rect_region(STARS,Rect2(p-Vector2.ONE*r,Vector2.ONE*r*2),Rect2(id*32,0,32,32),tint)

func node(i,accent):
    var p=pos(i)
    var on=i in hero.nodes
    var selected=i==cursor
    var available=Stars.ready_for(i,hero.nodes) and Stars.fee(i)<=hero.points()
    var c=accent if on else (GOLD if available else Color("587078"))
    var r=31. if i%6==5 else 24.
    if selected or on:
        for j in 5:draw_circle(p,r+4+j*3,Color(accent,.047-j*.006))
    var face=Color("0a1922").lerp(accent,.18 if on else .04)
    draw_circle(p,r+2,Color("071118"))
    draw_circle(p,r,face)
    draw_arc(p,r,0,TAU,40,c,2.1 if on else 1.25,true)
    if i%6==5:
        draw_arc(p,r+4,0,TAU,40,Color(c,.62),1.,true)
        for side in [-1,1]:rhomb(p+Vector2(0,side*(r+4)),3,c)
    if selected:
        draw_arc(p,r+6,0,TAU,44,LIGHT,2.2,true)
        for k in 4:
            var v=Vector2.from_angle(k*PI/2)
            rhomb(p+v*(r+6),4.4,LIGHT)
    var bright=on or available or selected
    star_icon(i,p,25 if i%6==5 else 20,Color.WHITE if bright else Color("93a0abbe"))
    if i==flare_id and flare>.11 and Score.motion:
        var s=1.-flare/.73
        for j in 14:
            var pt=p+Vector2.from_angle(TAU*j/14.+.2)*(21+sqrt(s)*44)
            rhomb(pt,3.5*(1.-s),Color(LIGHT,1.-s))

func board():
    for row in 3:
        var accent=Stars.COLOR[row]
        var k=row*6
        var y=pos(k).y
        cut_panel(Rect2(72,y-70,729,141),Color("0c1c25").lerp(accent,.035),Color(accent,.37),11.,1.)
        for j in 72:
            var dot=Vector2(207+(j*89+row*283)%575,y-62+(j*j*51+row*47)%125)
            draw_circle(dot,.66+(j%5)*.23,Color(accent,.09+.05*(j%4)))
        var count=0
        for n in 6:
            if k+n in hero.nodes:count+=1
        text(Stars.TITLES[row],93,y-15,23,accent,serif)
        text(Stars.STYLES[row],94,y+11,15,ASH)
        for n in 6:rhomb(Vector2(98+n*14,y+36),4,accent if n<count else FAINT,n>=count)
        for pair in Stars.PATHS:
            var a=k+pair[0]
            var b=k+pair[1]
            var link=a in hero.nodes and b in hero.nodes
            var t=accent if link else Color("40525a")
            stroke(pos(a),pos(b),Color(t,.28),5.)
            stroke(pos(a),pos(b),t,1.6)
            rhomb(pos(a).lerp(pos(b),.5),3.,t)
            if link and Score.motion:
                rhomb(pos(a).lerp(pos(b),fposmod(clock*.37+a*.12,1.)),3.,LIGHT)
        for n in 6:node(k+n,accent)

func details():
    var row=int(cursor/6.)
    var accent=Stars.COLOR[row]
    var on=cursor in hero.nodes
    var needed=Stars.fee(cursor)
    var ready=Stars.ready_for(cursor,hero.nodes)
    var open_node=ready and hero.points()>=needed
    var x=1009
    cut_panel(Rect2(818,121,382,435),BOOK,Color(accent,.58),13)
    var p=Vector2(x,186)
    for j in 8:draw_circle(p,28+j*5,Color(accent,.026))
    draw_arc(p,45.,0,TAU,44,Color(accent,.67),1.4,true)
    for s in [-1,1]:branch(p+Vector2(s*48,13),s,.74,accent)
    star_icon(cursor,p,41,Color.WHITE)
    text(Stars.NAMES[cursor],x,272,29,LIGHT,serif,1)
    var kind="主动战技" if cursor in [Stars.METEOR,Stars.AURORA] else "被动天赋"
    text("%s    /    %d 点"%[kind,needed],x,298,16,accent,ui,1)
    for j in 3:text(Stars.INFO[cursor][j],x,333+25*j,18,PAPER,ui,1)
    var pre=Stars.previous(cursor)
    var message="起始节点" if pre=="" else "前置   "+pre
    text(message,x,415,15,ASH if ready or on else RED,ui,1)
    var label="已点亮" if on else ("E     点亮此星" if open_node else ("天赋点不足" if ready else "尚未解锁"))
    cut_panel(STUDY,Color("5c432a") if open_node else INK,GOLD if open_node else FAINT)
    text("确认返还全部天赋点" if confirm else label,x,465,20,LIGHT if open_node else accent,serif,1)
    var res="Y    免费重置" if hearth() else "旅店或篝火旁可洗点"
    text("Enter  确认     Esc  取消" if confirm else res,x,525,17,GOLD if hearth() else ASH,ui,1)
    if feedback:text(feedback,x,605,16,TEAL,ui,1)

func _draw():
    if not hero:return
    draw_rect(Rect2(0,0,1280,720),Color("07101c99"))
    cut_panel(Rect2(42,24,1196,670),INK,GOLD,18.,1.6)
    cut_panel(Rect2(49,31,1182,656),Color.TRANSPARENT,Color(RIM,.65),14.,1.)
    lantern(Vector2(98,69),.91)
    text("星辉天赋树",138,80,31,LIGHT,serif)
    text("Lv. %d"%hero.rank,349,77,24,GOLD,num)
    text("S T A R L I T    P A T H S",625,74,15,ASH,num,1)
    rhomb(Vector2(869,68),8,GOLD)
    text("可用天赋点",893,76,19,PAPER)
    text(str(hero.points()),1034,79,31,GOLD,num,1)
    keycap("Esc",1156,68,LIGHT,52)
    rule(76,1199,103)
    board()
    details()
    var s=hero.sheet()
    for i in 6:
        var x=94+i*120
        text(Growth.LABELS[i],x,602,16,ASH)
        text(str(s[Growth.ATTR[i]]),x+91,603,21,TEAL if i in [0,1] else PAPER,num,2)
    if not feedback:text("每次升级获得 1 点，最多 19 点",1011,605,16,ASH,ui,1)
    rule(76,1199,627)
    text("← →  选星      ↑ ↓  换系      E  点亮      Y  重置      T  收起",86,662,16,GOLD)
    text("分叉任选一颗就能继续向右点亮",1192,662,16,ASH,ui,2)
