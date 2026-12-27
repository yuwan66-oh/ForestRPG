extends Control
## All coordinates are logical 1280 x 720 viewport points, shared by painting
## and hit testing. Control receives Godot's already scaled local mouse events.
signal choose(index:int)
signal boost_requested
signal cancel_requested
signal finish(retry:bool)
signal cursor_sound

const GOLD=Color("f1cf8a")
const INK=Color("09151df5")
const PAPER=Color("fff3d8")
const MUTE=Color("abc0c2")
const SEA=Color("87f4e0")
const RED=Color("fd867c")
const COLORS=[Color("ffdc9c"),Color("ff925e"),Color("ffedac"),Color("74e9bc")]
const BOOST_RECT=Rect2(1092,599,162,91)
const Rewards=preload("res://scripts/growth/rewards.gd")
var rang:=false
const ZenithUI=preload("res://scripts/growth/tower_ui.gd")
const RESULT_ACTIONS=[Rect2(381,424,247,54),Rect2(652,424,247,54)]
const ITEM_BUTTON=Rect2(852,551,144,41)
const ULT_BUTTON=Rect2(1006,551,247,41)
const PACE=Rect2(583,20,114,36)
const OPTIONS=[Rect2(791,198,439,49),Rect2(791,252,439,49),Rect2(791,306,439,49),Rect2(791,360,439,49)]
const STAR_ICONS=preload("res://assets/ui/eight/stars.png")
const LAMP_BUTTON=Rect2(25,515,311,43)
const PINS=preload("res://assets/ui/seven/pins.png")
const Ledger=preload("res://scripts/seven/ledger.gd")
var lamp_menu:=false
const FOOD=[preload("res://assets/ui/bread.png"),preload("res://assets/ui/dew.png")]
var inventory:=false
var selection:=0
var hover_tool:=-1
var speed:=1.
var rules
var active := false
var cursor := 0
var result_cursor := 0
var outcome := ""
var result_age := 0.0
var current_enemy := false
var message := ""
var badge := ""
var banner := ""
var banner_alpha := 0.0
var border := 0.0
var reveal_scale := [1.0,1.0,1.0]
var turning := [false,false,false]
var pulse := 0.0
var cinematic := 0.0
var font := SystemFont.new()
var display := SystemFont.new()
var number := SystemFont.new()
var floats := []
var hover_boost := false
var title_tween: Tween
var warn_time := 0.0

func _ready():
    font.font_names=PackedStringArray(["Microsoft YaHei UI","Microsoft YaHei","Noto Sans CJK SC","SimHei"])
    display.font_names=PackedStringArray(["STZhongsong","SimSun","Noto Serif CJK SC"])
    number.font_names=PackedStringArray(["Georgia","Cambria","Times New Roman"])
    number.font_weight=700
    texture_filter=CanvasItem.TEXTURE_FILTER_NEAREST
    mouse_filter=Control.MOUSE_FILTER_STOP
    set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)

func _process(delta):
    pulse+=delta
    if outcome!="":result_age+=delta/Engine.time_scale
    if has_receipt() and not rang and Rewards.roll(Journey.result,result_age).lv>Journey.result.before.rank:
        Score.cue("eight_rise",-4.)
        rang=true
    border=max(0.0,border-delta*1.22)
    warn_time=max(0.0,warn_time-delta)
    for f in floats: f.t+=delta
    while floats.size() and floats[0].t>1.02: floats.pop_front()
    queue_redraw()

func card(i:int) -> Rect2:
    return Rect2(352+i*184,599,176,91)

func select(index:int):
    if outcome!="":
        if result_cursor!=index:
            result_cursor=index
            cursor_sound.emit()
    elif index!=cursor:
        cursor=index
        cursor_sound.emit()
        warn_time=0.0

func switch_pace():
    speed=1.65 if speed==1. else 1.
    Engine.time_scale=speed
    cursor_sound.emit()

func _exit_tree():
    Engine.time_scale=1.

func open_lamp():
    lamp_menu=not lamp_menu
    inventory=false
    warn_time=0.
    selection=0
    cursor_sound.emit()

func option(i):
    if lamp_menu and rules.menu().size()>2:return Rect2(791,194+37*i,439,34)
    return OPTIONS[i]

func entry(i):
    return rules.menu()[i] if lamp_menu else [rules.BREAD,rules.DEW,rules.FEAST][i]

func open_bag():
    lamp_menu=false
    inventory=not inventory
    warn_time=0.
    selection=0
    if rules.reason(rules.BREAD)!="":
        if rules.reason(rules.DEW)=="":selection=1
        elif rules.reason(rules.FEAST)=="":selection=2
    cursor_sound.emit()

func select_item(i):
    if i==selection:return
    selection=i
    warn_time=0.
    cursor_sound.emit()

func _gui_input(e):
    if not active or get_node("/root/Travel").busy: return
    var clicked=e is InputEventMouseButton and e.pressed and e.button_index==MOUSE_BUTTON_LEFT
    if e is InputEventMouseButton and e.pressed and e.button_index==MOUSE_BUTTON_RIGHT and outcome=="":
        if lamp_menu:
            open_lamp()
            return
        if inventory:
            open_bag()
            return
        cancel_requested.emit()
        return
    if not (clicked or e is InputEventMouseMotion):return
    var hand=false
    hover_boost=false
    hover_tool=-1
    if outcome!="":
        for i in 2:
            if button(i).has_point(e.position):
                hand=true
                select(i)
                if clicked:finish.emit(i==0)
    elif PACE.has_point(e.position):
        hand=true
        hover_tool=2
        if clicked:switch_pace()
    elif ITEM_BUTTON.has_point(e.position):
        hand=true
        hover_tool=0
        if clicked:open_bag()
    elif not rules.menu().is_empty() and LAMP_BUTTON.has_point(e.position):
        hand=true
        hover_tool=3
        if clicked:open_lamp()
    elif inventory or lamp_menu:
        for i in (rules.menu().size() if lamp_menu else 3):
            if option(i).has_point(e.position):
                hand=true
                select_item(i)
                if clicked:choose.emit(entry(i))
        if clicked and not hand:
            if lamp_menu:open_lamp()
            else:open_bag()
    elif ULT_BUTTON.has_point(e.position):
        hand=true
        hover_tool=1
        if clicked:choose.emit(rules.DAWN)
    else:
        if BOOST_RECT.has_point(e.position):
            hand=true
            hover_boost=true
            if clicked:boost_requested.emit()
        for i in 4:
            if card(i).has_point(e.position):
                hand=true
                select(i)
                if clicked:choose.emit(i)
    mouse_default_cursor_shape=Control.CURSOR_POINTING_HAND if hand else Control.CURSOR_ARROW

func _unhandled_key_input(e):
    if not active or get_node("/root/Travel").busy or not e.pressed or e.echo: return
    var k=e.keycode
    var back=k in [KEY_LEFT,KEY_UP,KEY_A,KEY_W]
    var forward=k in [KEY_RIGHT,KEY_DOWN,KEY_D,KEY_S]
    var confirm=k in [KEY_ENTER,KEY_KP_ENTER,KEY_SPACE]
    if outcome!="":
        if back or forward: select(1-result_cursor)
        elif confirm: finish.emit(result_cursor==0)
        elif k==KEY_R: finish.emit(true)
        elif k==KEY_ESCAPE: finish.emit(false)
        else: return
    elif k==KEY_F:switch_pace()
    elif k in [KEY_I,KEY_5]:open_bag()
    elif k==KEY_L and not rules.menu().is_empty():open_lamp()
    elif inventory or lamp_menu:
        var n=rules.menu().size() if lamp_menu else 3
        if back or forward:select_item(posmod(selection+(-1 if back else 1),n))
        elif k in [KEY_ESCAPE,KEY_BACKSPACE]:
            if lamp_menu:open_lamp()
            else:open_bag()
        elif k>=KEY_1 and k<KEY_1+n:
            select_item(k-KEY_1)
            choose.emit(entry(selection))
        elif confirm or k==KEY_E:choose.emit(entry(selection))
    elif k==KEY_7:choose.emit(rules.THUNDER)
    elif k==KEY_8:choose.emit(rules.GUARD)
    elif k==KEY_9:choose.emit(rules.METEOR)
    elif k==KEY_0:choose.emit(rules.AURORA)
    elif k==KEY_X:choose.emit(rules.FEAST)
    elif k in [KEY_Q,KEY_6]:choose.emit(rules.DAWN)
    elif k==KEY_E: boost_requested.emit()
    elif k in [KEY_ESCAPE,KEY_BACKSPACE]: cancel_requested.emit()
    elif back or forward:
        hover_boost=false
        select(posmod(cursor+(-1 if back else 1),4))
    elif k>=KEY_1 and k<=KEY_4:
        select(k-KEY_1)
        choose.emit(cursor)
    elif confirm: choose.emit(cursor)
    else: return
    get_viewport().set_input_as_handled()

func announce(text:String, duration:float):
    if title_tween and title_tween.is_valid():title_tween.kill()
    banner=text
    banner_alpha=0
    title_tween=create_tween()
    title_tween.tween_property(self,"banner_alpha",1.0,.11)
    title_tween.tween_interval(duration)
    title_tween.tween_property(self,"banner_alpha",0.0,.24)

func popup(text:String,where:Vector2,color:Color,large:=false,note:=""):
    floats.append({"text":text,"pos":where,"color":color,"large":large,"t":0.0,"note":note})

func warn(text:String):
    message=text
    warn_time=1.45

func flip(i:int):
    turning[i]=true
    var t=create_tween()
    t.tween_method(func(x):reveal_scale[i]=x,1.0,.03,.088)
    t.tween_callback(func():turning[i]=false)
    t.tween_method(func(x):reveal_scale[i]=x,.03,1.0,.29).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)

func label(text:String,x:float,y:float,sz:int,color:Color=PAPER,face:Font=null,align:=0):
    var f=font if face==null else face
    var w=f.get_string_size(text,HORIZONTAL_ALIGNMENT_LEFT,-1,sz).x
    var pos=Vector2(round(x-w*align*.5),round(y))
    draw_string_outline(f,pos,text,HORIZONTAL_ALIGNMENT_LEFT,-1,sz,3,Color(0,0,0,.52*color.a))
    draw_string(f,pos,text,HORIZONTAL_ALIGNMENT_LEFT,-1,sz,color)

func line(a:Vector2,b:Vector2,c:Color,w:=1.0):
    draw_line(a,b,c,w,true)

func path(points:Array,c:Color,w:=1.5):
    draw_polyline(PackedVector2Array(points),c,w,true)

func diamond(p:Vector2,r:float,c:Color,fill:=true):
    var pts=PackedVector2Array([p+Vector2.UP*r,p+Vector2.RIGHT*r,p+Vector2.DOWN*r,p+Vector2.LEFT*r,p+Vector2.UP*r])
    if fill: draw_colored_polygon(pts,c)
    else:draw_polyline(pts,c,1.5,true)

func plate(rect:Rect2,c:Color,edge:Color,cut:=9.0):
    var p=rect.position
    var b=rect.end
    var shape=PackedVector2Array([Vector2(p.x+cut,p.y),Vector2(b.x-cut,p.y),Vector2(b.x,p.y+cut),Vector2(b.x,b.y-cut),Vector2(b.x-cut,b.y),Vector2(p.x+cut,b.y),Vector2(p.x,b.y-cut),Vector2(p.x,p.y+cut),Vector2(p.x+cut,p.y)])
    draw_colored_polygon(shape,c)
    draw_polyline(shape,edge,1.35,true)

func bar(x,y,width,h,ratio,c):
    draw_rect(Rect2(x-1,y-1,width+2,h+2),Color("060e19"))
    draw_rect(Rect2(x,y,width,h),Color("304451"))
    if ratio>0:
        draw_rect(Rect2(x,y,width*ratio,h),c)
        draw_rect(Rect2(x,y,width*ratio,2),c.lightened(.36))

func skill_icon(i:int,p:Vector2,s:float,c:Color):
    draw_set_transform(p,0,Vector2.ONE*s)
    match i:
        0:
            line(Vector2(-10,12),Vector2(6,-4),c,4)
            path([Vector2(-3,-11),Vector2(12,3),Vector2(17,-2),Vector2(2,-16),Vector2(-3,-11)],c,2.8)
            line(Vector2(-14,8),Vector2(-6,16),c,2.5)
            line(Vector2(-15,-5),Vector2(-9,-5),c,2)
            line(Vector2(-10,-13),Vector2(-7,-9),c,2)
        1:
            path([Vector2(0,16),Vector2(-9,12),Vector2(-13,4),Vector2(-8,-7),Vector2(-5,0),Vector2(0,-8),Vector2(0,-17),Vector2(9,-7),Vector2(13,4),Vector2(9,12),Vector2(0,16)],c,2.5)
            diamond(Vector2(1,6),5,c)
        2:
            diamond(Vector2.ZERO,8,c,false)
            diamond(Vector2.ZERO,3,c)
            for j in 8:
                var v=Vector2.from_angle(j*PI/4)
                line(v*10,v*(18 if j%2==0 else 14),c,2.4)
        7:
            path([Vector2(3,-15),Vector2(-12,3),Vector2(-2,3),Vector2(-6,16),Vector2(13,-4),Vector2(2,-4),Vector2(3,-15)],c,2.5)
        8:
            path([Vector2(0,-16),Vector2(-12,-10),Vector2(-10,6),Vector2(0,15),Vector2(10,6),Vector2(12,-10),Vector2(0,-16)],c,2.5)
            diamond(Vector2(0,-1),5,c)
        3:
            path([Vector2(-8,9),Vector2(-11,-2),Vector2(-5,-9),Vector2(13,-15),Vector2(11,1),Vector2(4,9),Vector2(-8,9)],c,2.3)
            line(Vector2(-14,16),Vector2(7,-8),c,2.1)
            line(Vector2(5,12),Vector2(15,12),c,2.5)
            line(Vector2(10,7),Vector2(10,17),c,2.5)
    draw_set_transform(Vector2.ZERO)

func mark_stag(p:Vector2):
    if rules.elite:
        for s in [-1,1]:
            var w=Vector2.RIGHT*s
            var d=Vector2.UP
            path([p,p+w*13+d*15,p+w*18+d*13,p+w*13+d*2,p+w*4,p+w*11-d*7,p+w*8-d*12,p],SEA,1.97)
            diamond(p+w*10+d*7,3,GOLD)
        diamond(p,4,PAPER)
        return
    for side in [-1,1]:
        var dx=Vector2(side,0)
        var dy=Vector2.DOWN
        path([p+dy*12,p+dx*7+dy*4,p+dx*6-dy*4,p+dx*15-dy*10,p+dx*18-dy*19],GOLD,2.2)
        path([p+dx*13-dy*9,p+dx*10-dy*15,p+dx*11-dy*21],GOLD,1.7)
        path([p+dx*6,p+dx*15-dy*2,p+dx*10+dy*4],GOLD,1.7)
    diamond(p,3,SEA)

func moon_dial(p):
    draw_arc(p,16,0.,TAU,32,GOLD,1.8,true)
    for i in 12:
        var d=Vector2.from_angle(i*PI/6.)
        line(p+d*12,p+d*15,SEA if i%3==0 else GOLD,1.91)
    line(p,p+Vector2(0,-10),SEA,2.34)
    line(p,p+Vector2(9,4),GOLD,2.34)
    diamond(p,3,GOLD)

func forecast_clock():
    var here=rules.charging and not rules.stunned
    var c=RED if here else Color("9cdbff")
    var el=rules.chime()
    var accent=Color("91c7ff") if el==7 else COLORS[el]
    var rect=Rect2(522,66,238,60)
    plate(rect,Color("321e2bf2") if here else INK,c,9)
    var p=Vector2(554,96)
    var sectors=rules.span()
    for i in sectors:
        var a=i*TAU/sectors-PI/2.
        draw_arc(p,20,a+.08,a+TAU/sectors-.08,22,c if i<rules.beats else Color("384853"),3.,true)
    skill_icon(el,p,.65,accent)
    var tag="终钟将鸣" if here else ("钟声中断" if rules.quiet else "钟响  %d / %d"%[rules.beats,sectors])
    if rules.shield==0:tag="钟盘破碎"
    label(tag,591,90,16,c)
    var clue="用"+rules.ELEMENTS[el]+("打断    护盾 −2" if here else "应对蓄势")
    label("本次攻击伤害翻倍" if rules.shield==0 else clue,591,113,15,accent)

func mail_emblem(p:Vector2):
    var q=Vector2(17,11)
    plate(Rect2(p-q,q*2.),Color("642f35"),GOLD,3)
    path([p-q,p+Vector2(0,4),p+Vector2(17,-11)],GOLD,2.)
    diamond(p+Vector2(0,3),4,PAPER)

func mail_order():
    plate(Rect2(497,63,365,70),INK,Color("d2a560"),9)
    var n=rules.seals%3
    for i in 3:
        var which=rules.LETTER_SIGNS[i]
        var c=GOLD if i==n else (SEA if i<n else MUTE)
        var x=553+i*121
        if i==n:plate(Rect2(x-42,68,92,30),Color("573622"),c,6)
        skill_icon(which,Vector2(x-24,84),.52,c)
        label(rules.ELEMENTS[which],x-6,90,16,c)
        if i<2:label("›",x+63,91,20,MUTE,font,1)
    var note="依次盖印减伤一半  ·  三印破盾 +1 BP" if not rules.attuned else "已投递 %d 枚   ·   这一击受伤减半"%rules.seals
    label(note,679,120,16,GOLD if not rules.attuned else SEA,font,1)

func boss_panel():
    plate(Rect2(24,18,450,101),INK,Color("a48756"),13)
    if rules.warm:
        skill_icon(3,Vector2(59,43),.98,SEA)
    elif rules.ray:mail_emblem(Vector2(59,45))
    elif rules.owl:moon_dial(Vector2(59,46))
    else:mark_stag(Vector2(59,50))
    label(rules.enemy,89,53,27,PAPER,display)
    var badge_text="林间精灵" if rules.warm else ("觉醒" if rules.phase==2 else "守护者")
    if rules.ray:badge_text="折夜 · 迎曦" if rules.phase==2 else "折夜 · 巡空"
    if rules.owl:badge_text="子夜" if rules.phase==2 else "钟塔守卫"
    if rules.foe_rank>0:
        badge_text="Lv.%d   "%rules.foe_rank+("偷袭 +1 BP" if Journey.ambush else ("守望精英" if rules.sentinel else "巡游兽"))
    if rules.hard:badge_text="高难 · 觉醒"
    if rules.elite:badge_text="绯月" if rules.phase==2 else "秘谷守望者"
    if rules.vault:badge_text="Lv.%d   "%rules.Zenith.LEVELS[rules.vault-1]+("觉醒" if rules.phase==2 else "试炼")
    label(badge_text,210,51,15,GOLD if rules.sentinel else (Color("dfb3ff") if rules.phase==2 else MUTE))
    label("%d / %d"%[rules.stag_hp,rules.max_stag],452,52,18,GOLD,number,2)
    bar(46,64,406,9,float(rules.stag_hp)/rules.max_stag,Color("c54e55"))
    var c=SEA if rules.shield else RED
    path([Vector2(46,85),Vector2(65,85),Vector2(64,98),Vector2(55,106),Vector2(47,98),Vector2(46,85)],c,1.8)
    label(str(rules.shield),55,100,15,c,number,1)
    label("护盾" if rules.shield else "破防",75,102,16,c)
    for j in rules.armor:
        diamond(Vector2(124+j*minf(14.,54./(rules.armor-1)),95),4.6,c if j<rules.shield else Color("41515a"))
    label("弱点",188,102,16,MUTE)
    for j in rules.weaknesses.size():
        var element=rules.weaknesses[j]
        var x=265+76*j
        var w=69*reveal_scale[j]
        var open=rules.known[j] and not turning[j]
        var tint=(Color("9dd9ff") if element==7 else COLORS[element]) if open else MUTE
        plate(Rect2(x-w/2,82,w,26),Color("203039"),tint.darkened(.38),min(4.0,w*.35))
        if w<48: continue
        if open:
            skill_icon(element,Vector2(x-19,95),.45,tint)
            label(rules.ELEMENTS[element],x+9,101,15,tint,font,1)
        else: label("?",x,102,19,tint,number,1)

func order_panel():
    plate(Rect2(883,18,373,123),INK,Color("9a825a"),13)
    label("回合",908,48,16,MUTE)
    label("%02d"%rules.turn,925,87,33,GOLD,number,1)
    line(Vector2(967,34),Vector2(967,102),Color("776749"))
    for i in 2:
        var y=47+31*i
        label("当前" if i==0 else "下回合",983,y+4,15,PAPER if i==0 else MUTE)
        var actors=["旅人",rules.short_name]
        if i==0 and current_enemy: actors=[rules.short_name]
        if i==0 and rules.stunned: actors[1]="眩晕"
        for j in actors.size():
            var x=1051+j*103
            var c=GOLD if actors[j]=="旅人" else SEA
            if i==1 or j==1:c=c.darkened(.26)
            if actors[j]=="眩晕":c=RED
            plate(Rect2(x,y-16,77,26),Color("34433f") if i+j==0 else Color("152531"),c,5)
            diamond(Vector2(x+14,y-3),4,c)
            label(actors[j],x+29,y+3,15,c)
            if j==0 and actors.size()==2:
                path([Vector2(x+87,y-8),Vector2(x+92,y-3),Vector2(x+87,y+2)],MUTE,1.5)
    var intent = rules.intent()
    var clue = "预兆    "+intent.name
    if intent.damage>0: clue+="  ·  %d 伤害"%intent.damage
    if intent.kind=="charge":clue+="  ·  下次重击"
    if intent.kind=="burst":clue+="   可打断"
    if rules.stunned:clue=rules.short_name+"眩晕  ·  跳过行动"
    elif rules.state=="recover":clue="本回合结束"
    var danger=rules.state!="recover" and (rules.charging or intent.damage>=rules.hp)
    var edge=RED if danger else Color("a48756")
    plate(Rect2(894,97,351,35),Color("592131") if danger else Color("233236"),edge,6)
    label(clue,1069,121,16,(RED.lightened(.4) if danger else GOLD),font,1)
    if rules.owl and not active:return
    plate(PACE,INK,GOLD if hover_tool==2 else Color("967853"),7)
    label("F    ×1.65" if speed>1 else "F    ×1.00",640,44,17,GOLD if speed>1 else MUTE,number,1)

func player_panel():
    plate(Rect2(24,566,312,133),INK,Color("a48756"),13)
    label("提灯旅人",40,596,17,PAPER,display)
    label("Lv.%d"%rules.rank,116,595,14,GOLD,number)
    if rules.rank>1:bar(195,604,116,3,rules.tempo/100.,SEA if not rules.haste else GOLD)
    label("BP",174,595,15,GOLD,number)
    for j in 5:
        var c=GOLD if j<rules.bp else Color("465360")
        if j>=rules.bp and j<rules.bp+rules.boost: c=Color("ff9b39")
        diamond(Vector2(209+23*j,589),8,c,j<rules.bp+rules.boost)
        if j<rules.bp: diamond(Vector2(209+23*j,588),3,Color("fff5be"))
    for j in 2:
        var y=631+j*39
        var ratio=float(rules.hp)/rules.max_hp if j==0 else float(rules.mp)/rules.max_mp
        var tint=Color("55c19b") if j==0 else Color("529bde")
        if j==0 and ratio<.28:tint=RED
        label("HP" if j==0 else "MP",45,y,17,tint.lightened(.28),number)
        bar(82,y-11,128,10,ratio,tint)
        var nums=[rules.hp,rules.max_hp] if j==0 else [rules.mp,rules.max_mp]
        label("%d / %d"%nums,316,y,17,PAPER,number,2)

func commands():
    draw_rect(Rect2(342,550,916,148),Color("0a141edb"))
    var info="敲击  ·  回复 3 MP" if cursor==0 else "%s  ·  消耗 %d MP"%[rules.ELEMENTS[cursor],rules.cost(cursor)]
    if active and warn_time<=0 and lamp_menu:
        label("提灯等级  %d    ·    使用面板内数字键释放战技"%rules.level,357,579,16,GOLD)
    elif active and warn_time<=0 and inventory:
        label("道具占用一次行动，已预留的 BP 自动退回",357,579,16,GOLD)
    elif active and warn_time<=0:
        var forecast=""
        if cursor==3:
            forecast="回复 %d HP"%mini(rules.max_hp-rules.hp,rules.heal_power(rules.boost))
        else:
            var result=rules.forecast(cursor)
            forecast="%d 段 · 预计 %d 伤害"%[result.hits,result.total]
            if rules.shield==0:forecast+="  (×2.5)" if rules.Stars.CRACK in rules.nodes else "  (×2)"
            elif result.cracks:forecast+="  破防"
        info+="     "+forecast
        label(info,357,579,16,PAPER)
    else: label(message,357,579,17,RED if warn_time>0 else GOLD)
    if active:
        build_status()
        var hot=hover_tool==0 or inventory
        plate(ITEM_BUTTON,Color("514129") if hot else Color("172b33"),GOLD if hot else Color("747659"),6)
        label("I",878,578,18,GOLD,number)
        label("收起" if inventory else "道具",907,578,18,PAPER,display)
        label(str(rules.bag.bread+rules.bag.dew+rules.meals),977,578,17,GOLD,number,2)
        if inventory or lamp_menu:
            label("Esc  撤销     Enter  确认",1239,578,16,MUTE,font,2)
        else:
            var full=rules.bp+rules.boost==rules.MAX_BP
            var ink=Color("61411e") if full else Color("17232b")
            var edge=GOLD if full or hover_tool==1 else Color("4d5960")
            plate(ULT_BUTTON,ink,edge,6)
            label("Q",1031,578,18,GOLD if full else MUTE,number)
            skill_icon(2,Vector2(1068,571),.62,GOLD if full else MUTE)
            label("圣辉斩",1092,578,19,PAPER if full else MUTE,display)
            label("5 BP",1231,578,17,GOLD if full else MUTE,number,2)
            if full:diamond(Vector2(1172,571),3.9+sin(pulse*5),GOLD)
        if inventory or lamp_menu:provisions()
    for i in 4:
        var rect=card(i)
        var pos=rect.position
        var chosen=cursor==i and active and not inventory and not lamp_menu
        var allow=rules.reason(i)==""
        var c=COLORS[i] if allow else MUTE.darkened(.31)
        var edge=GOLD if chosen else Color("526271")
        plate(rect,Color("3b3426") if chosen else Color("0e1c28f7"),edge,9)
        if chosen:
            line(pos+Vector2(10,2),pos+Vector2(166,2),GOLD,2)
            diamond(pos+Vector2(88,2),5,GOLD)
        skill_icon(i,pos+Vector2(28,36),.82,c)
        label(rules.NAMES[i],pos.x+53,pos.y+43,20,PAPER if allow else MUTE,display)
        label(str(i+1),pos.x+154,pos.y+23,15,MUTE,number)
        label(rules.ELEMENTS[i],pos.x+18,pos.y+75,15,c)
        label(("+3 MP" if i==0 else "-%d MP"%rules.cost(i)),pos.x+158,pos.y+75,15,SEA if i==0 else MUTE,font,2)
    var r=BOOST_RECT
    var b=rules.boost if active else rules.spent
    plate(r,Color("594024") if hover_boost or b>0 else Color("302b24"),GOLD,10)
    var p=r.position
    plate(Rect2(p+Vector2(17,19),Vector2(28,28)),Color("171d24"),GOLD,4)
    label("E",p.x+31,p.y+40,18,GOLD,number,1)
    label("增压",p.x+59,p.y+42,23,GOLD,display)
    label("×%d"%b,p.x+145,p.y+42,18,GOLD,number,2)
    for j in 3:
        var x=p.x+23+j*41
        draw_rect(Rect2(x,p.y+63,34,7),GOLD if j<b else Color("6b604e"))

func provisions():
    var count=rules.menu().size() if lamp_menu else 3
    var bottom=225+37*count if lamp_menu and count>2 else 231+54*count
    plate(Rect2(774,154,473,bottom-154),INK,GOLD,14)
    label("战技与提灯术" if lamp_menu else "随身补给",800,185,21,PAPER,display)
    label("↑ ↓  选择      Esc  返回",1212,183,15,MUTE,font,2)
    for j in (rules.menu().size() if lamp_menu else 3):
        var id=entry(j)
        var r=option(j)
        var y=r.get_center().y
        var n=0 if lamp_menu else (rules.meals if j==2 else rules.bag[rules.PROVISIONS[j]])
        var allow=rules.reason(id)==""
        var chosen=selection==j
        var c=PAPER if allow else MUTE.darkened(.18)
        plate(r,Color("4e3a26") if chosen else Color("162631"),GOLD if chosen else Color("415258"),7)
        label(str(j+1),812,y+6,16,GOLD if chosen else MUTE,number,1)
        if id in [rules.METEOR,rules.AURORA]:
            var node_id=rules.Stars.METEOR if id==rules.METEOR else rules.Stars.AURORA
            draw_texture_rect_region(STAR_ICONS,Rect2(835,y-16,32,32),Rect2(node_id*32,0,32,32))
        elif lamp_menu:skill_icon(id,Vector2(851,y),.8,SEA if j else Color("9dd9ff"))
        elif j==2:draw_texture_rect_region(PINS,Rect2(829,y-22,44,44),Rect2(320,0,40,40))
        else:draw_texture_rect(FOOD[j],Rect2(830,y-21,42,42),false)
        label(rules.NAMES[id],890,y+7,19,c,display)
        if lamp_menu:
            label("−%d MP"%rules.cost(id),1041,y+7,15,c,font,2)
            var sub={7:"雷击",8:"守灯",10:"敲击",11:"火光雷"}[id]
            label("减伤 68% 并反击" if id==rules.GUARD else "%s %d 段"%[sub,rules.count_hits(id,rules.boost)],1205,y+6,16,SEA if allow else c,font,2)
        else:
            label("× %d"%n,1030,y+7,18,c,number,2)
            label(["恢复 118 HP" if rules.medicine and not rules.bread_boost else "恢复 88 HP","恢复 24 MP","回满 HP  ·  增伤"][j],1204,y+6,16,(SEA if not j else Color("8bd6ff")) if allow else c,font,2)
    var issue=rules.reason(entry(selection))
    var note="进攻增伤 30%，持续两次进攻" if selection==2 else "确认使用后，敌人将行动"
    if lamp_menu:
        if entry(selection)==rules.GUARD:
            var response=rules.parry(rules.intent().damage)
            note="不消耗 BP    ·    承受 %d 点，反击 %d 点"%[response.damage,response.return_hit]
        else:
            var n=rules.forecast(entry(selection))
            note="预计 %d 段   ·   %d 直接伤害"%[n.hits,n.total]
            if n.cracks:note+="   ·   破防"
    label(issue if issue else note,1009,bottom-14,15,RED if issue else MUTE,font,1)

func build_status():
    if not rules.menu().is_empty():
        var lit=lamp_menu or hover_tool==3
        plate(LAMP_BUTTON,Color("354347") if lit else INK,SEA if lit else Color("658699"),9)
        skill_icon(7,Vector2(49,536),.82,Color("aae1ff"))
        label("L   战技",73,544,18,PAPER)
        var numbers=[]
        for action in rules.menu():
            if action==rules.GUARD and rules.level<3:continue
            numbers.append({7:"7 雷",8:"8 守",10:"9 陨",11:"0 星"}[action])
        label("   ".join(numbers),311,543,15,SEA,font,2)
    var tags=[]
    for key in rules.kit:
        if key!="":tags.append(Ledger.GEAR[key][0])
    if rules.fed:tags.append("烤鱼 ×%d"%rules.fed)
    if rules.burn>0:
        plate(Rect2(28,128,127,32),INK,RED,6)
        label("灼烧   %d 轮"%rules.burn,92,150,16,RED,font,1)
    if tags.size():
        var y=490 if not rules.menu().is_empty() else 535
        plate(Rect2(25,y-17,311,35),Color("0b1923ea"),Color("736546"),6)
        label("  ·  ".join(tags),180,y+6,15,GOLD,font,1)

func result_lights(accent:Color,win:bool):
    var t=result_age*(1. if Score.motion else .24)
    var center=Vector2(640,207)
    var fade=smoothstep(0.,.40,result_age)
    draw_rect(Rect2(0,0,1280,720),Color(.012,.035,.09,.44+.22*fade))
    var shimmer=.5+.5*sin(t*2.7)
    for j in 18:
        draw_circle(center,22+j*(3.7+.57*shimmer),Color(accent,.023-j*.001))
    for j in 23:
        var a=PI+.11+j*(PI-.22)/22.
        var v=Vector2.from_angle(a)
        var length=51.+(21. if j%2 else 0.)+sin(1.7*t+j)*6.
        line(center+v*39.,center+v*length,Color(accent,.5+.19*sin(j+t*2.)),1.2)
    draw_arc(center,36.,PI,TAU,44,Color(accent,.72),1.2,true)
    if not Score.motion:return
    for i in 40:
        var cycle=fposmod(.618034*i+t*(.12+.017*(i%5)),1.)
        var x=640+(1 if i%2 else -1)*(232+(i*61)%363+18*sin(i*.88+t*1.3))
        var y=100+cycle*540
        var pos=Vector2(x,720-y if win else y)
        var a=sin(PI*cycle)*(.59+.29*sin(i*3.+t*3.4))
        var r=1.7+i%4
        diamond(pos,r*2.1,Color(accent,a*.12))
        diamond(pos,r,Color(accent,a))

func has_receipt()->bool:
    return outcome=="victory" and not Journey.result.is_empty()

func button(index:int)->Rect2:
    var r=RESULT_ACTIONS[index]
    if has_receipt():r.position.y+=109
    return r

func results():
    var win=outcome=="victory"
    var accent=(SEA if rules.warm else GOLD) if win else RED
    result_lights(accent,win)
    if Journey.zenith.active:
        ZenithUI.receipt(self,Journey.zenith,Journey.hero,win)
        choices(win)
        return
    if has_receipt():
        Rewards.victory(self)
        choices(win)
        return
    plate(Rect2(322,207,636,306),Color("09151ef5"),GOLD,25)
    diamond(Vector2(640,196),29,INK)
    diamond(Vector2(640,196),29,accent,false)
    if not win:diamond(Vector2(640,196),9,RED,false)
    elif rules.warm:skill_icon(3,Vector2(640,196),.92,SEA)
    elif rules.ray:mail_emblem(Vector2(640,196))
    elif rules.owl:moon_dial(Vector2(640,196))
    else:mark_stag(Vector2(640,199))
    for s in [-1,1]:
        line(Vector2(640+58*s,246),Vector2(640+137*s,246),GOLD.darkened(.42))
    var region="苍 苔 秘 谷" if rules.elite else ("荧 光 林 道" if rules.warm else "古 树 遗 迹")
    var relay=Journey.relay
    if rules.ray:region="夜 航 灯 台"
    if rules.owl:region="星 钟 之 巅"
    if rules.species!="":region=Journey.MAPS[Journey.wild_region]
    if relay.active:region="苍林连战   ·   第 %d 战"%[relay.leg+1]
    label(region,640,254,17,MUTE,display,1)
    var title="萤孢灵的赠礼" if rules.warm else "苍林重归宁静"
    if rules.ray:title="夜航归来"
    if rules.owl:title="古钟重鸣"
    if rules.species!="":title="巡游告捷"
    if rules.elite:title="月潮的余音"
    if relay.active:title=("连战告捷" if relay.last() else rules.enemy+"   ·   胜")
    label(title if win else "旅人已倒下",640,325,42,GOLD if win else RED,display,1)
    var gift="星露草 ×1    ·    萤火祝福，战斗初始 BP +1" if rules.warm else "胜利   ·   已解锁「觉醒鹿神」"
    if rules.ray:gift="卸下 %d 枚邮印    ·    最快归航 %d 回合"%[rules.seals,Journey.letters.best]
    if rules.owl:gift=Journey.warm_reward
    if rules.species!="":gift="林币 +%d     星辉 +%d     巡游印记 +1   ·   回镇交付"%[rules.Guide.SPECIES[rules.species].gold,3 if Journey.kit.defeated.get(rules.species,0)==1 else 1]
    elif rules.warm:gift="林币 +22  ·  星辉 +2  ·  星露草 +1  ·  初始 BP +1"
    if rules.hard:gift="高难试炼通过   ·   最佳纪录 %d 回合"%Journey.best.hard
    if rules.elite:gift="月纱坠   ·   破防恢复 8 MP，圣辉斩终击威力 +60"
    var detail="第 %d 回合    ·    破防 %d 次    ·    弱点 %d / %d"%[rules.turn,rules.breaks,rules.known.count(true),rules.known.size()]
    if not win:gift="战败"
    if relay.active:
        gift="挑战中断    ·    再试一次，从首战重新启程"
        if win and relay.last():
            gift="刷新最快纪录" if relay.record else "最佳成绩   "+relay.fmt(relay.personal)
        elif win:
            gift="下一战   %s     ·     休整   HP +%d   MP +%d"%[relay.NAMES[relay.leg+1],mini(rules.max_hp-rules.hp,relay.REST_HP),mini(rules.max_mp-rules.mp,relay.REST_MP)]
        detail="累计   %s    /    %d 回合    ·    %s"%[relay.fmt(relay.total),relay.turns,relay.ROUTES[relay.preset]]
    label(gift,640,365,19,PAPER,display,1)
    label(detail,640,398,17,MUTE,font,1)
    choices(win)

func choices(win):
    var relay=Journey.relay
    for i in 2:
        var c=GOLD if result_cursor==i else MUTE
        plate(button(i),Color("473926") if result_cursor==i else INK,c,8)
        if result_cursor==i:
            var shift=3.*sin(result_age*4.) if Score.motion else 0.
            for s in [-1,1]:diamond(button(i).get_center()+Vector2(s*(97+shift),0),4.,GOLD)
        var primary="继续前进" if rules.warm and win else "R   重新挑战"
        if rules.ray and win:primary="R   返回灯台"
        if rules.owl and win:primary="返回钟塔"
        if rules.elite and win:primary="返回秘谷"
        if relay.active:primary="R   下一战" if win and not relay.last() else "R   再战三关"
        if Journey.zenith.active:primary="R   下一层" if win and not Journey.zenith.last() else "R   重登四层"
        var back="Esc   返回标题" if relay.active else ("Esc   返回星盘" if Journey.zenith.active else "Esc   返回森荫镇")
        label([primary,back][i],button(i).get_center().x,button(i).get_center().y+7,20,c,font,1)

func _draw():
    if not rules:return
    # A dim peripheral vignette and a short amber edge pulse on BP use.
    for i in 24:
        var a=1.0-i/24.0
        draw_rect(Rect2(i*2,i*2,1280-4*i,720-4*i),Color(.01,.03,.06,.25*a*a),false,2)
    if border>0 or rules.boost>0:
        var energy=max(border,.32+.09*sin(5*pulse) if rules.boost>0 else 0.0)
        for j in 34:
            var a=1.0-j/34.0
            draw_rect(Rect2(j,j,1280-j*2,720-j*2),Color(1,.66,.12,a*a*.76*energy),false,2)
        draw_rect(Rect2(6,6,1268,708),Color(1,.87,.49,energy),false,3)
    if cinematic<.5 and outcome=="":
        boss_panel()
        order_panel()
        if rules.ray and not current_enemy:mail_order()
        if rules.owl and active:forecast_clock()
        if rules.vault:ZenithUI.indicator(self)
        if Journey.relay.active:
            var relay=Journey.relay
            plate(Rect2(714,20,151,36),INK,GOLD,7)
            label("%d/3"%[relay.leg+1],739,44,16,GOLD,number,1)
            label(relay.fmt(relay.elapsed()),809,44,17,PAPER,number,1)
        for i in 42:
            draw_rect(Rect2(0,516+i*5,1280,5),Color(.01,.034,.055,min(1.0,i*.038)))
        player_panel()
        commands()
    elif cinematic>=.5 and outcome=="":
        draw_rect(Rect2(0,0,1280,37),Color("030915"))
        draw_rect(Rect2(0,683,1280,37),Color("030915"))
    for f in floats:
        var a=clamp((.92-f.t)*5,0,1)
        var pos=f.pos+Vector2((19. if f.pos.x<640 else -18.)*f.t,32.*f.t-95*sqrt(f.t))
        var punch=1.+.31*sin(minf(1.,f.t/.23)*PI)
        label(f.text,pos.x,pos.y,roundi((40 if f.large else 30)*punch),Color(f.color,a),number,1)
        if f.note!="":label(f.note,pos.x,pos.y-44,17,Color(GOLD,a),font,1)
    if banner_alpha>0:
        var broken=banner=="BREAK"
        var side=broken and not rules.warm
        var y=(345 if side else 436) if broken else (608 if cinematic>=.5 else 430)
        var x=(264 if side else 916) if broken else 640
        var half=198 if side else 241
        var c=SEA if broken else GOLD
        plate(Rect2(x-half,y-47,half*2,103),Color(.015,.03,.065,.86*banner_alpha),Color(c,.82*banner_alpha),18)
        for s in [-1,1]: diamond(Vector2(x+s*(half-18),y+5),6,Color(c,banner_alpha))
        label(banner,x,y+9 if broken else y+15,48 if broken else 38,Color(c,banner_alpha),number if broken else display,1)
        if broken:label("眩晕一回合    /    受到伤害 ×2.5" if rules.Stars.CRACK in rules.nodes else "眩晕一回合    /    受到伤害 ×2",x,y+39,17,Color(PAPER,banner_alpha),font,1)
    if outcome!="": results()


