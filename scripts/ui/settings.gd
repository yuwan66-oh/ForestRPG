extends "res://scripts/ui/ink.gd"
signal closed
var cursor=0
const ROWS=["背景音乐","音效与环境","画面质量","镜头动效","返回"]
const HINTS=["调整三地的音乐和觉醒变奏","调整水声、脚步、对话和战斗提示音",
    "流畅关闭后处理，标准保留景深，精细加入体积雾和环境遮蔽","减弱摇镜、风摆和震屏，保持探索视角","保存设置并返回上一页"]

func _ready():
    super()
    hide()

func open():
    cursor=0
    show()
    mouse_filter=MOUSE_FILTER_STOP
    queue_redraw()

func close():
    if not Score.testing:Score.save_options()
    Score.cue("return")
    hide()
    mouse_filter=MOUSE_FILTER_IGNORE
    closed.emit()

func adjust(direction):
    match cursor:
        0:Score.music=clampi(Score.music+direction,0,10)
        1:Score.sounds=clampi(Score.sounds+direction,0,10)
        2:Score.quality=posmod(Score.quality+direction,3)
        3:Score.motion=!Score.motion
        4:
            close()
            return
    Score.apply_options()
    Score.cue("letter",-8.,1.23)
    queue_redraw()

func hover(i):
    if cursor!=i:
        cursor=i
        Score.cue("letter",-10.,1.07)
        queue_redraw()

func row(i):
    return Rect2(344,222+i*64,592,53)

func _input(e):
    if not visible or Travel.busy:return
    if e is InputEventKey and e.pressed and not e.echo:
        match e.keycode:
            KEY_UP,KEY_W:hover(posmod(cursor-1,5))
            KEY_DOWN,KEY_S:hover((cursor+1)%5)
            KEY_LEFT,KEY_A:adjust(-1)
            KEY_ENTER,KEY_SPACE,KEY_RIGHT,KEY_D,KEY_KP_ENTER:adjust(1)
            KEY_ESCAPE,KEY_TAB:close()
        get_viewport().set_input_as_handled()
    if e is InputEventMouseButton and e.pressed and e.button_index==MOUSE_BUTTON_RIGHT:
        close()
        get_viewport().set_input_as_handled()
        return
    var click=e is InputEventMouseButton and e.pressed and e.button_index==MOUSE_BUTTON_LEFT
    if not (click or e is InputEventMouseMotion):return
    var hand=false
    for i in 5:
        if row(i).has_point(e.position):
            hand=true
            hover(i)
            if click:
                var x=e.position.x
                if i<2 and x>=587 and x<=852:
                    var v=clampi(roundi((x-591.)/25.),0,10)
                    if i==0:Score.music=v
                    else:Score.sounds=v
                    Score.apply_options()
                    Score.cue("letter",-6.)
                    queue_redraw()
                else:adjust(-1 if x<694 and i!=4 else 1)
    mouse_default_cursor_shape=CURSOR_POINTING_HAND if hand else CURSOR_ARROW
    get_viewport().set_input_as_handled()

func _draw():
    draw_rect(Rect2(0,0,1280,720),Color("040b11aa"))
    cut_panel(Rect2(290,104,700,512),INK,GOLD,19)
    cut_panel(Rect2(297,111,686,498),Color.TRANSPARENT,Color(RIM,.52),15)
    text("音 频 与 画 质",640,177,32,LIGHT,serif,1)
    rule(355,486,165)
    rule(794,925,165)
    for i in 5:
        var r=row(i)
        var y=r.get_center().y
        var selected=cursor==i
        var c=LIGHT if selected else ASH
        if selected:cut_panel(r,Color("51412d"),GOLD,6.)
        if i==4:
            text("返回",640,y+7,21,c,serif,1)
            continue
        rhomb(Vector2(369,y),4,c,!selected)
        text(ROWS[i],392,y+7,20,c,serif)
        knob(Vector2(550,y),c,-1)
        knob(Vector2(907,y),c,1)
        if i<2:
            var n=Score.music if i==0 else Score.sounds
            for j in 10:
                draw_rect(Rect2(593+j*25,y-6,19,12),GOLD if j<n else Color("38505c"))
            text(str(n*10),878,y+6,17,c,num,2)
        else:
            text(["流畅","标准","精细"][Score.quality] if i==2 else ("完整" if Score.motion else "轻柔"),729,y+7,19,c,ui,1)
    text(HINTS[cursor],640,577,16,ASH,ui,1)
