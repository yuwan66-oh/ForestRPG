extends "res://scripts/ui/ink.gd"
## Closed challenge circuit. Every preset brings the same provisions.
const PINS=preload("res://assets/ui/seven/pins.png")
const MOTH=preload("res://assets/characters/frontier/luna.png")
const STAG=preload("res://assets/characters/boss/stag.png")
const OWL=preload("res://assets/characters/boss/seven_owl.png")
const COLORS=[Color("b0caff"),Color("ffbe83"),Color("9cedc6")]
const CANCEL=Rect2(180,584,159,51)
const GO=Rect2(842,584,252,51)
var index=0
var pointed=false
var relay

func _ready():
    super()
    relay=Journey.relay
    hide()

func open():
    index=relay.best_loadout
    pointed=false
    show()
    Score.cue("seven_toll_n",-7.)

func _process(dt):
    if visible:tick(dt)

func card(i):
    return Rect2(181+i*311,377,289,135)

func select(i):
    if index==i:return
    Score.cue("letter",-9.,.91+.13*i)
    index=i

func depart():
    if not visible or Travel.busy:return
    get_parent().ready_for_input=false
    Score.cue("oath",-6.)
    relay.restart(Journey,index)
    Travel.change(Travel.ARENA)

func listen(e):
    if e is InputEventKey and e.pressed and not e.echo:
        match e.keycode:
            KEY_ESCAPE,KEY_BACKSPACE:hide()
            KEY_LEFT,KEY_A,KEY_UP,KEY_W:select(posmod(index-1,3))
            KEY_RIGHT,KEY_D,KEY_DOWN,KEY_S:select((index+1)%3)
            KEY_ENTER,KEY_KP_ENTER,KEY_E,KEY_SPACE:depart()
    var click=e is InputEventMouseButton and e.pressed and e.button_index==MOUSE_BUTTON_LEFT
    if click or e is InputEventMouseMotion:
        pointed=GO.has_point(e.position)
        var hand=pointed or CANCEL.has_point(e.position)
        for i in 3:
            if card(i).has_point(e.position):
                hand=true
                if click:select(i)
        get_parent().mouse_default_cursor_shape=CURSOR_POINTING_HAND if hand else CURSOR_ARROW
        if click and pointed:depart()
        if click and CANCEL.has_point(e.position):hide()
    get_viewport().set_input_as_handled()

func _draw():
    draw_rect(Rect2(0,0,1280,720),Color("040c19c7"))
    cut_panel(Rect2(143,52,994,614),INK,GOLD,24)
    cut_panel(Rect2(151,60,978,598),Color.TRANSPARENT,Color(RIM,.6),20)
    var cx=640
    for side in [-1,1]:branch(Vector2(cx+side*126,115),side,.9,GOLD)
    text("苍林连战试炼",cx,122,37,LIGHT,serif,1)
    var note="三战一程   ·   计时从首战开始，转场与结算暂停"
    if relay.personal:note="最佳   "+relay.fmt(relay.personal)+"    /    %d 回合    ·    %s"%[relay.best_turns,relay.ROUTES[relay.best_loadout]]
    text(note,cx,154,17,TEAL,ui,1)
    var frame=int(clock*7.)%8 if Score.motion else 3
    for i in 3:
        var center=Vector2(326+i*311,234)
        var c=[Color("bfa0ff"),Color("74dec1"),Color("86c6ff")][i]
        for j in range(1,19):
            draw_circle(center,4.*j,Color(c,.011))
        draw_arc(center,65.,PI*.03,PI*.97,40,Color(c,.48),.98,true)
        for side in [-1,1]:rhomb(center+Vector2(side*67,0),3.8,c,true)
        if i==0:draw_texture_rect_region(MOTH,Rect2(center-Vector2(76,68),Vector2(152,136)),Rect2(frame*160,0,160,144))
        if i==1:draw_texture_rect(STAG,Rect2(center-Vector2(51,67),Vector2(102,134)),false)
        if i==2:draw_texture_rect_region(OWL,Rect2(center-Vector2(88,67),Vector2(176,134)),Rect2(frame*352,0,352,268))
        if i<2:
            rule(center.x+102,center.x+203,233)
            knob(center+Vector2(208, -1),GOLD,1)
        text(["I","II","III"][i]+"   "+relay.NAMES[i],center.x,323,20,c,serif,1)
        if relay.personal:text(relay.fmt(relay.best_times[i]),center.x,348,16,ASH,num,1)
        var r=card(i)
        var chosen=i==index
        c=COLORS[i] if chosen else ASH
        cut_panel(r,Color(c,.13) if chosen else BOOK,c if chosen else RIM,11,1.7 if chosen else 1.)
        if chosen:spinner(Vector2(center.x-81,402),c)
        text(relay.ROUTES[i],center.x,414,25,c,serif,1)
        for j in 2:
            var slot=relay.BUILDS[i][j]
            var point=Vector2(r.position.x+41+j*122,449)
            var idx=Journey.Ledger.GEAR.keys().find(slot)
            draw_texture_rect_region(PINS,Rect2(point-Vector2(16,16),Vector2(32,32)),Rect2(idx*40,0,40,40))
            text(Journey.Ledger.GEAR[slot][0],point.x+21,455,16,PAPER)
        text(relay.CLUES[i],center.x,493,16,c,ui,1)
    text("四级提灯  ·  仅带面包、星露草、烤鱼各 1 份  ·  场间恢复 64 HP 和 20 MP  ·  冒险存档独立保留",cx,552,17,PAPER,ui,1)
    cut_panel(CANCEL,BOOK,RIM)
    text("Esc    返回",CANCEL.get_center().x,617,18,ASH,ui,1)
    text("←   →    选择配装",577,617,17,ASH,ui,1)
    cut_panel(GO,Color("704420") if pointed else Color("513c24"),GOLD)
    text("Enter    开始连战",GO.get_center().x,618,21,LIGHT,ui,1)
