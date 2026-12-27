extends "res://scripts/ui/ink.gd"
## A remote preview can set a pin. Admission itself requires the west-bank dial.
const Spire=preload("res://scripts/growth/zenith.gd")
const OK=Rect2(768,552,391,56)
const EXIT=Rect2(1106,58,77,36)
const LABELS=["古树遗迹   ·   击败苍林鹿神","苍苔秘谷   ·   击败月潮羽蛾","霜星雪岭   ·   击败霜冠古鸮","成长至 Lv.16","武器与披风均锻造至 IV 阶"]
const RULES=Spire.RULE_SUMMARY
var field
var close_by:=false
var ready_now:=false
var admit:=false
var needs=[]
var timer:=0.

func _ready():
    super()
    field=get_parent()
    hide()

func open():
    field.cam.scenic=false
    field.mode="tower"
    field.lock(true)
    timer=0.
    close_by=field.place=="Main" and field.here().distance_to(Spire.GATE)<2.94
    ready_now=Spire.eligible(Journey)
    needs=Spire.requirements(Journey)
    admit=false
    mouse_filter=MOUSE_FILTER_STOP
    Score.cue("page",-8.)
    show()

func close():
    if admit:
        admit=false
        return
    mouse_filter=MOUSE_FILTER_IGNORE
    hide()
    field.mode="free"
    field.lock(false)
    Score.cue("return",-8.)

func accept():
    if not close_by:
        Journey.pin_place="Main"
        Journey.pin_id="zenith"
        field.notify("追踪    ·    森荫镇西木桥北岸的星盘")
        Journey.checkpoint()
        close()
    elif not ready_now:
        timer=1.5
        Score.cue("letter",-6.,.65)
    elif not admit:
        admit=true
        Score.cue("eight_node",-6.)
    elif Journey.zenith.start(Journey,field.world.to_local(field.player.safe_spot)):
        field.mode="travel"
        if Journey.pin_id=="zenith":
            Journey.pin_id=""
            Journey.pin_place=""
        Score.cue("eight_summon",-4.)
        mouse_filter=MOUSE_FILTER_IGNORE
        hide()
        Travel.change(Travel.ARENA)

func _input(e):
    if not visible or Travel.busy:return
    if e is InputEventKey and e.pressed and not e.echo:
        get_viewport().set_input_as_handled()
        match e.keycode:
            KEY_ESCAPE,KEY_TAB,KEY_Y:close()
            KEY_ENTER,KEY_E,KEY_KP_ENTER,KEY_SPACE:accept()
    if e is InputEventMouseButton and e.pressed:
        get_viewport().set_input_as_handled()
        if e.button_index==MOUSE_BUTTON_RIGHT or EXIT.has_point(e.position):close()
        elif e.button_index==MOUSE_BUTTON_LEFT and OK.has_point(e.position):accept()

func _process(dt):
    if visible:
        tick(dt)
        timer=maxf(0.,timer-dt)

func sky():
    var center=Vector2(293,246)
    var spin=.17*clock if Score.motion else 0.
    for j in 32:
        draw_circle(center,154-j*4,Color(.19,.18,.63,.013))
    for j in 108:
        var q=Vector2.from_angle(4.132*j)*sqrt((j*.3854)-floor(j*.3854))*177.
        if absf(q.y)>117:continue
        rhomb(center+q,1+j%2,Color(GOLD,.48+.36*sin(j+spin*9.)))
    for j in [73,108,117]:
        draw_arc(center,j,0,TAU,128,Color(GOLD,.6),1.2,true)
    for j in 40:
        var q=Vector2.from_angle(spin+j*TAU/40.)
        stroke(center+q*108.,center+q*117.,Color(RIM,.81))
        if j%5==0:rhomb(center+q*108,5,LIGHT)
    for j in 5:
        var a=Vector2.from_angle(-PI*.5+j*TAU/5.)
        var b=a.rotated(TAU*.4)
        stroke(center+a*73.,center+b*73.,Color(GOLD,.78))
    for j in 5:
        var dot=center+Vector2.from_angle(-PI*.5+j*TAU/5.)*73.
        var c=GOLD if needs[j] else FAINT
        rhomb(dot,17,INK)
        rhomb(dot,15,c,true)
        rhomb(dot,9,LIGHT if needs[j] else FAINT)
    draw_circle(center,33,BOOK)
    draw_circle(center,33,GOLD,false,1.3,true)
    lantern(center,1.08,LIGHT if ready_now else ASH)
    for s in [-1,1]:branch(Vector2(293+s*49,385),s,1.3,Color(RIM,.86))
    text("%d / 5"%needs.count(true),293,391,21,LIGHT,num,1)
    for j in 5:
        var y=432+j*36
        var c=TEAL if needs[j] else (RED if timer>0 else ASH)
        rhomb(Vector2(133,y-6),7,c,not needs[j])
        text(LABELS[j],160,y,17,c)
        if needs[j]:text("已达成",451,y,15,c,ui,2)

func chambers():
    var g=Journey.hero
    var rec=g.best_tower
    for i in 4:
        var c=Color(Spire.COLORS[i])
        var y=144+i*80
        cut_panel(Rect2(537,y,621,71),BOOK,Color(c,.51),9)
        var at=Vector2(574,y+35)
        rhomb(at,24,c,true)
        rhomb(at,18,Color(c,.12))
        text(["I","II","III","IV"][i],at.x,at.y+6,18,c,num,1)
        text(Spire.NAMES[i],618,y+30,20,LIGHT,serif)
        text("Lv.%d"%Spire.LEVELS[i],724,y+28,17,c,num)
        text(RULES[i],618,y+56,16,ASH)
        text("%d HP"%Spire.VITALS[i],1012,y+29,17,PAPER,num,2)
        text("%d 盾"%Spire.SHIELDS[i],1012,y+54,16,c,ui,2)
        stroke(Vector2(1036,y+13),Vector2(1036,y+58),Color(FAINT,.75))
        text("%d 回合"%rec[i] if rec else Spire.ROOMS[i],1097,y+42,17,c,serif,1)
    text("敌方有盾时减伤 26%   ·   对应星印额外削 1 盾，本轮受到的伤害减半",539,496,16,PAPER)
    text("第三层改用钟盘。每层从第八回合起，敌方伤害每回合再加 18%。",539,524,16,ASH)
    text("最佳纪录",541,571,17,GOLD)
    text("%d 回合"%Spire.sum_rounds(rec) if rec else "尚未登顶",541,601,22,LIGHT,serif)
    var caption="追踪森荫镇星盘"
    if close_by:caption="挑战四阶深渊" if ready_now else "点亮五颗星以开启"
    if admit:caption="确认踏入深渊"
    cut_panel(OK,Color("684928") if not close_by or ready_now else BOOK,GOLD if not close_by or ready_now else RIM,9,2.)
    keycap("E",810,580,LIGHT,33)
    text(caption,977,588,21,LIGHT,serif,1)

func _draw():
    draw_rect(Rect2(0,0,1280,720),Color("03091c99"))
    cut_panel(Rect2(59,34,1162,655),Color("09121ff9"),GOLD,22.,1.8)
    cut_panel(Rect2(68,43,1144,637),Color.TRANSPARENT,Color(RIM,.74),17.)
    text("星穹深渊",110,94,31,LIGHT,serif)
    text("森荫镇  /  西桥星盘",287,93,17,GOLD)
    text("四阶试炼    ·    初次登顶获得称号「星穹守灯人」",1074,92,18,PAPER,serif,2)
    keycap("Esc",1141,83,ASH,55)
    rule(101,1177,118)
    stroke(Vector2(503,148),Vector2(503,601),Color(RIM,.62))
    sky()
    chambers()
    rule(101,1177,624)
    var msg="满状态入场   ·   携带当前构筑和行囊副本   ·   每层间恢复 116 HP 与 29 MP   ·   战败从首层再起"
    if admit:msg="中途离开不消耗冒险道具，四层全胜才能获得奖励。再按 E 开战，Esc 取消。"
    text(msg,640,656,17,GOLD if admit else ASH,ui,1)
