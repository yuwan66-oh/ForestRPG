extends "res://scripts/ui/ink.gd"
## The book pauses encounters, not the trees or water behind the paper.
const HERO=preload("res://assets/characters/hero/walk_S_01.png")
const Book=preload("res://scripts/overland/survey.gd")
const TABS=["随身行囊","旅途手记","声音与画质","返回标题"]
const BOUNDS=Rect2(104,70,1072,579)
const TALENT=Rect2(140,90,199,42)
const GEAR=Rect2(157,490,306,72)
const CLOSE=Rect2(1067,91,73,38)
var field
var cursor:=0
var tab:=0
var settings
var feedback:=""
var elapsed:=0.
var returning:=false
var chart

func _ready():
    super()
    field=get_parent()
    chart=load("res://scripts/ui/chart.gd").new()
    add_child(chart)
    chart.hide()
    settings=load("res://scripts/ui/settings.gd").new()
    add_child(settings)
    hide()

func open():
    field.lock(true)
    field.mode="menu"
    cursor=0
    tab=0
    chart.hide()
    feedback=""
    elapsed=0
    mouse_filter=MOUSE_FILTER_STOP
    Score.cue("page",-6.)
    show()

func close():
    field.lock(false)
    field.mode="free"
    mouse_filter=MOUSE_FILTER_IGNORE
    Score.cue("return",-9.)
    hide()

func _process(delta):
    if not visible:return
    tick(delta)
    elapsed+=delta
    if elapsed>3:feedback=""

func pick(i):
    if i==cursor:return
    cursor=i
    Score.cue("letter",-11.,1.2)
    if i<=1:
        if tab!=i:feedback=""
        tab=i
        chart.visible=i==1
        chart.queue_redraw()

func select():
    match cursor:
        0:pick(4)
        1:open_journal()
        2:
            Score.cue("page",-10.)
            chart.hide()
            settings.closed.connect(func():chart.visible=tab==1,CONNECT_ONE_SHOT)
            settings.open()
        3:
            returning=true
            Journey.checkpoint()
            Score.cue("return")
            Travel.change(Travel.TITLE)
        _:
            elapsed=0.
            feedback=Journey.use(Journey.ITEMS[cursor-4])
            Journey.checkpoint()

func row(i):
    if i<=3:return Rect2(364+169*i,90,155,42)
    return Rect2(536,191+86*(i-4),580,77)

func feature(i):
    return Rect2(425+138*i,602,128,36)

func open_journal():
    hide()
    mouse_filter=MOUSE_FILTER_IGNORE
    field.open_atlas()

func _input(e):
    if not visible or settings.visible or Travel.busy or returning:return
    if e is InputEventKey and e.pressed and not e.echo:
        match e.keycode:
            KEY_B,KEY_J:
                close()
                field.open_desk("gear" if e.keycode==KEY_B else "book")
            KEY_Y:
                close()
                field.open_tower()
            KEY_K:
                close()
                field.open_hunts()
            KEY_F:
                close()
                field.open_forge()
            KEY_T:
                close()
                field.open_talents()
            KEY_M:open_journal()
            KEY_ESCAPE,KEY_TAB:close()
            KEY_LEFT,KEY_A:pick(posmod((0 if cursor>3 else cursor)-1,4))
            KEY_RIGHT,KEY_D:pick((1 if cursor>3 else cursor+1)%4)
            KEY_UP,KEY_W:
                if cursor>=4:pick(0 if cursor==4 else 4)
                else:pick(posmod(cursor-1,4))
            KEY_DOWN,KEY_S:
                if cursor==0:pick(4)
                elif cursor==4:pick(5)
                elif cursor==5:pick(0)
                else:pick((cursor+1)%4)
            KEY_ENTER,KEY_E,KEY_SPACE,KEY_KP_ENTER:select()
        get_viewport().set_input_as_handled()
        return
    if e is InputEventMouseButton and e.pressed and e.button_index==MOUSE_BUTTON_RIGHT:
        close()
        get_viewport().set_input_as_handled()
        return
    var click=e is InputEventMouseButton and e.pressed and e.button_index==MOUSE_BUTTON_LEFT
    if not (click or e is InputEventMouseMotion):return
    var over=CLOSE.has_point(e.position)
    if not feedback and cursor!=3:
        for i in 3:
            if not feature(i).has_point(e.position):continue
            over=true
            if click:
                close()
                if i==0:field.open_forge()
                elif i==1:field.open_hunts()
                else:field.open_tower()
                get_viewport().set_input_as_handled()
                return
    if over and click:close()
    if TALENT.has_point(e.position):
        over=true
        if click:
            close()
            field.open_talents()
            get_viewport().set_input_as_handled()
            return
    if click and tab==0 and GEAR.has_point(e.position):
        close()
        field.open_desk("gear")
        get_viewport().set_input_as_handled()
        return
    if click and tab==1 and Rect2(141,165,492,410).has_point(e.position):
        open_journal()
        get_viewport().set_input_as_handled()
        return
    for i in (6 if tab==0 else 4):
        if row(i).has_point(e.position):
            pick(i)
            if click:select()
            over=true
            break
    mouse_default_cursor_shape=CURSOR_POINTING_HAND if over else CURSOR_ARROW
    get_viewport().set_input_as_handled()

func icon(id,x,y,r=22):
    draw_texture_rect(ICONS[id],Rect2(x-r,y-r,r*2,r*2),false)

func profile():
    var x=310
    cut_panel(Rect2(140,166,339,414),BOOK,Color(RIM,.66),13)
    for i in 5:draw_circle(Vector2(x,248),84-11*i,Color("71c79e0b"))
    draw_arc(Vector2(x,248),69,0,TAU,60,Color(RIM,.75),1.2,true)
    for side in [-1,1]:
        branch(Vector2(x+side*44,303),side,.82,Color(RIM,.94))
        rhomb(Vector2(x+side*95,227),3,GOLD)
    var bob=round(1.1*sin(clock*2)) if Score.motion else 0
    draw_texture_rect(HERO,Rect2(x-78,183+bob,144,144),false)
    var m=Journey.Growth.meter(Journey.hero.xp)
    text("Lv. %d"%m.lv,166,212,19,GOLD,num)
    text(Journey.title(),x,342,22,LIGHT,serif,1)
    text("EXP",175,369,15,GOLD,num)
    text(m.label,443,369,15,PAPER,num,2)
    bar(Rect2(217,361,125,6),m.ratio,GOLD)
    for j in 2:
        var n=Journey.hp if j==0 else Journey.mp
        var cap=Journey.HP if j==0 else Journey.MP
        var c=TEAL if j==0 else Color("90caff")
        text("HP" if j==0 else "MP",175,399+j*40,18,c,num)
        text("%d  /  %d"%[n,cap],443,399+j*40,18,PAPER,num,2)
        bar(Rect2(175,409+j*40,269,8),n/float(cap),c)
    rule(171,445,479,Color(RIM,.61))
    var has_wind=Journey.has("wind")
    cut_panel(GEAR,Color("182e35"),RIM,8.)
    keycap("B",184,526,GOLD)
    text("双槽装配   ·   提灯 %d 级"%Journey.kit.light,216,518,18,GOLD,serif)
    text(("护符减伤 15%     " if has_wind else "")+"林币 %d"%Journey.kit.coins,216,544,15,ASH)

func bag():
    profile()
    text("可用补给",539,177,19,GOLD,serif)
    text("使用",1084,176,15,ASH,ui,2)
    for i in 2:
        var r=row(i+4)
        var id=Journey.ITEMS[i]
        var y=r.get_center().y
        var n=Journey.bag[id]
        var chosen=cursor==i+4
        cut_panel(r,Color("4a3928") if chosen else BOOK,GOLD if chosen else Color("4a5150"),8.)
        if chosen:spinner(Vector2(519,y))
        icon(id,586,y,30)
        text(Journey.NAMES[id],637,y-3,21,PAPER if n else ASH,serif)
        text(["恢复 88 HP","恢复 24 MP"][i],637,y+22,16,ASH)
        text("×  %d"%n,990,y+7,22,GOLD if n else ASH,num,2)
        if chosen:keycap("E",1064,y,LIGHT)
        else:knob(Vector2(1064,y),GOLD if n else FAINT,1)
    icon("lamp",555,392,21)
    text(Journey.goal(field.place),591,400,19,PAPER)
    rule(537,1114,422,Color(RIM,.68))
    var n=Book.shards()
    var bonuses=[
        ["verse","旧歌","开场 BP +1","残页  %d / 3"%Journey.opened.size()],
        ["spirit","萤火祝福","开场 BP +1","桥北的萤孢灵"],
        ["orrery","北辰星针","开场 BP +1","观星台的星盘"],
        ["baked","蜂蜜果包","击破回复 12 HP","原料  %d / 2"%Book.count(["grain","pome"])],
        ["moth","月纱坠","击破回魔 · 终击强化","秘谷的守护者"],
        ["","灯芯 %d/8"%n,"攻击 +%d%%"%(4*floori(n*.5)),"集齐一对共鸣"]]
    for i in bonuses.size():
        var item=bonuses[i]
        var on=Journey.has(item[0]) if i!=5 else n>=2
        var x=553+i%2*294
        var y=458+int(i/2.)*48
        rhomb(Vector2(x,y-6),5,GOLD if on else FAINT,not on)
        text(item[1],x+16,y,17,LIGHT if on else ASH,serif)
        text(item[2] if on else item[3],x+106,y,15,TEAL if on else ASH)

func _draw():
    if settings.visible:return
    draw_rect(Rect2(0,0,1280,720),Color("07132091"))
    cut_panel(BOUNDS,INK,GOLD,19.,1.6)
    cut_panel(BOUNDS.grow(-7),Color.TRANSPARENT,Color(RIM,.6),15.,.9)
    cut_panel(TALENT,BOOK,RIM,7)
    keycap("T",164,111,GOLD)
    text("天赋树",193,119,20,LIGHT,serif)
    rhomb(Vector2(284,111),5,GOLD)
    text(str(Journey.hero.points()),310,118,19,GOLD,num,1)
    for i in 4:
        var r=row(i)
        var hot=cursor==i
        if hot:cut_panel(r,Color("59442e"),GOLD,6)
        var c=LIGHT if hot else (GOLD if tab==i else ASH)
        text(TABS[i],r.get_center().x,r.get_center().y+7,20,c,serif,1)
        if tab==i and not hot:rhomb(Vector2(r.get_center().x,137),4,GOLD)
    keycap("Esc",1103,111,ASH,48)
    rule(142,1138,147,Color(RIM,.76))
    if tab==0:bag()
    rule(142,1138,596,Color(RIM,.66))
    var seconds=int(Journey.clock)
    text("%02d : %02d : %02d"%[seconds/3600,seconds/60%60,seconds%60],157,624,17,ASH,num)
    text(Journey.MAPS[field.place],290,624,16,GOLD)
    var hint="← →  切页    ↑ ↓  选择    E  确认"
    if not feedback and cursor!=3:
        for i in 3:
            var box=feature(i)
            var hue=TEAL if i==2 and Journey.zenith.eligible(Journey) else GOLD
            cut_panel(box,BOOK,Color(hue,.61),6.)
            keycap(["F","K","Y"][i],box.position.x+22,620,hue,26.)
            text(["装备锻造","六境猎记","星穹深渊"][i],box.position.x+43,626,17,PAPER)
    if cursor==3:hint="试炼将结束，保留冒险记录" if Journey.quick else "保存当前位置并返回标题"
    text(feedback if feedback else hint,1123,625,16,TEAL if feedback else ASH,ui,2)
