extends "res://scripts/ui/ink.gd"
## One input for three actions. Each reel attempt starts at its own end of
## the timeline. Keep every time window in seconds regardless of render rate.
const Ledger=preload("res://scripts/seven/ledger.gd")
const ART=preload("res://assets/ui/seven/specimens.png")
const WATER=preload("res://scripts/seven/shoal.gdshader")
const EXIT=Rect2(1090,604,124,46)
var field
var spot
var phase:=""
var timer:=0.
var deadline:=0.
var drift:=0.
var zone_center:=.5
var reach:=.16
var tries:=0
var fish:=0
var rarity:=0
var hits:=0
var misses:=0
var tension:=0.
var tally:=0.
var last:={}
var splash:=0.
var glint:=0.
var message:=""
var water
var age:=0.

func _ready():
    super()
    field=get_parent()
    spot=Ledger.SPOTS[field.place]
    field.record("angling",spot[0],"抛竿钓鱼",1.22,2.51)
    water=field.world.frontier.pane(WATER,spot[1],Vector2(3,3),Vector3(-90,0,0))
    water.set_shader_parameter("ice",field.place=="Ridge")
    hide()

func cast():
    show()
    field.mode="fish"
    field.lock(true)
    field.cam.scenic=false
    var diff=spot[1]-field.player.position
    var focus=field.player.position.lerp(spot[1],.57)+Vector3(0,.23,0)
    if diff.z>0.:focus+=Vector3(0,-.24,1.52)
    field.cam.study(focus,.7 if Score.motion else .48)
    field.player.face(Vector2(diff.x,diff.z))
    fish=Journey.kit.fish_at(field.place)
    rarity=Ledger.FISH[fish][1]
    age=0.
    misses=0
    hits=0
    tries+=1
    tally=0.
    drift=0
    timer=0.
    deadline=1.42+fposmod((tries+fish)*.3874,.81)
    phase="wait"
    message=""
    splash=0.
    glint=0.
    Score.cue("seven_cast",-5.)

func close():
    phase=""
    field.mode="free"
    field.cam.emphasis=0.
    field.lock(false)
    hide()
    Score.cue("return",-9.)

func lose():
    phase="miss"
    timer=0.
    message=""
    Score.cue("seven_splash",-6.,.72)

func next_strike():
    phase="reel"
    timer=0.
    deadline=4.6
    zone_center=([.69,.31,.59] if fish%2==0 else [.41,.66,.32])[hits]
    reach=.172-.026*rarity
    drift=0. if hits%2==0 else 1.
    splash=.39
    Score.cue("seven_reel",-7.,1.+hits*.14)

func hook():
    if phase in ["miss","land"]:
        if timer>.32:cast()
    elif phase=="wait" and timer>.25:
        message="先等浮漂沉下去"
        glint=.66
    elif phase=="bite":
        next_strike()
        message=""
    elif phase=="reel" and timer>.088:
        var error=absf(zone_center-drift)
        if error<=reach:
            hits+=1
            tally+=1.-error/reach
            glint=.48
            message="正中" if error<.045 else "收紧"
            if hits>rarity:
                last=Journey.kit.land_fish(field.place,tally/hits)
                phase="land"
                timer=0.
                splash=.5
                Score.cue("seven_catch",-4.,1.+rarity*.065)
                Journey.checkpoint()
            else:next_strike()
        else:
            if glint>0 and message=="松线":return
            misses+=1
            if misses>=2:lose()
            else:
                glint=.52
                message="松线"
                Score.cue("seven_splash",-6.,.94)

func _process(dt):
    if not visible:return
    tick(dt)
    timer+=dt
    age+=dt
    splash=maxf(0.,splash-dt)
    glint=maxf(0.,glint-dt)
    if phase=="wait":
        if timer>=deadline:
            timer=0.
            deadline=1.46-.14*rarity
            phase="bite"
            glint=0.
            splash=.6
            Score.cue("seven_splash",-4.)
    elif phase=="reel":
        drift=pingpong(timer*(.69+.107*rarity)+float(hits%2),1.)
        if timer>deadline:lose()
    elif phase=="bite" and timer>deadline:lose()

func _input(e):
    if not visible:return
    if e is InputEventKey and e.pressed and not e.echo:
        if e.keycode in [KEY_ESCAPE,KEY_TAB]:close()
        elif e.keycode in [KEY_E,KEY_SPACE,KEY_ENTER,KEY_KP_ENTER]:hook()
        elif e.keycode==KEY_J and phase=="land":
            close()
            field.open_desk("book")
    elif e is InputEventMouseButton and e.pressed:
        if e.button_index==MOUSE_BUTTON_RIGHT or EXIT.has_point(e.position):close()
        elif e.button_index==MOUSE_BUTTON_LEFT:
            if phase=="land" and Rect2(791,579,168,58).has_point(e.position):
                close()
                field.open_desk("book")
            else:hook()
    else:return
    get_viewport().set_input_as_handled()

func cast_line():
    var cam=field.cam
    var hand=cam.unproject_position(field.player.position+Vector3(.25,.89,0))
    var cork=cam.unproject_position(spot[1])
    var bill=.53 if phase=="reel" else (.78 if phase=="bite" else .12)
    var tip=hand+Vector2(117.-bill*25.,-119.+29.*bill+6.*sin(age*5.))
    var elbow=hand+Vector2(47,-99)
    if phase in ["miss","land"]:return
    var rod=[]
    for i in 12:
        var f=i/11.
        rod.append(hand.lerp(elbow,f).lerp(elbow.lerp(tip,f),f))
    line(rod,Color("392738"),4.8)
    line(rod,GOLD,2.1)
    var progress=clampf(age/.41,0.,1.)
    cork=tip.lerp(cork,progress)-Vector2(0,76.*sin(progress*PI)+sin(age*4.)*3.)
    var hang=tip.lerp(cork,.55)+Vector2(0,29.-26.*bill)
    var rope=[]
    for i in 15:
        var f=i/14.
        rope.append(tip.lerp(hang,f).lerp(hang.lerp(cork,f),f))
    line(rope,Color("334058b5"),2.5)
    line(rope,Color("ffe9aeeb"),1.45)
    draw_circle(cork,6,Color("28203a"))
    draw_circle(cork,4.8,LIGHT)
    draw_rect(Rect2(cork+Vector2(-4,-7),Vector2(8,6)),Color("e13b22"))
    if splash>0.:
        for i in 11:
            var a=i*TAU/11.
            var k=1.-splash/.6
            var p=cork+Vector2(cos(a),sin(a)*.56)*k*69.-Vector2(0,26*sin(PI*k))
            rhomb(p,3.,Color(PAPER,1.-k*.65))
    if phase=="bite":
        var p=cork+Vector2(0,-59.-sin(age*16.)*4.)
        rhomb(p,24.,INK)
        rhomb(p,24.,GOLD,true)
        text("!",p.x,p.y+10,32,LIGHT,num,1)

func _draw():
    if not visible:return
    cast_line()
    cut_panel(Rect2(48,41,302,74),Color("0a1823e9"),RIM,9)
    text(spot[2],75,73,22,LIGHT,serif)
    text("今日水色    ·    雪青" if field.place=="Ridge" else "水边小憩    ·    抛竿",75,99,15,ASH)
    text("鱼篓  %d"%Journey.kit.count_fish(),326,84,17,TEAL,ui,2)
    if phase=="land":
        result()
    else:
        cut_panel(Rect2(230,510,820,154),Color("08151ef3"),GOLD,15.)
        var title={"wait":"浮漂入水，等它咬钩","bite":"咬钩了！  按 E 或点击提竿","miss":"鱼溜走了    ·    按 E 再试一次","reel":"指针进入金色区域时收线"}[phase]
        text(title,640,554,24,TEAL if phase=="bite" else LIGHT,serif,1)
        if phase=="reel":
            for j in rarity+1:rhomb(Vector2(291+j*26,544),7,GOLD,j>=hits)
            for j in 2:rhomb(Vector2(981-j*23,544),6,TEAL,j<misses)
            var x=365.
            var w=550.
            var y=591
            cut_panel(Rect2(x-8,y-12,w+16,24),BOOK,RIM,5)
            draw_rect(Rect2(x+w*(zone_center-reach),y-10,w*reach*2.,20),Color("c17b39"))
            draw_rect(Rect2(x+w*(zone_center-.04),y-10,w*.08,20),GOLD)
            for j in 21:stroke(Vector2(x+w*j*.05,y-8),Vector2(x+w*j*.05,y-5),Color(PAPER,.47),1.)
            var p=Vector2(x+drift*w,y)
            stroke(p-Vector2(0,17),p+Vector2(0,17),INK,7.)
            stroke(p-Vector2(0,16),p+Vector2(0,16),PAPER,3.)
            rhomb(p-Vector2(0,18),5,TEAL)
            if glint>0:text(message,309,y+7,17,RED if misses and message=="松线" else TEAL,ui,1)
            bar(Rect2(366,613,548,3),1.-timer/deadline,TEAL)
            text("E  或  鼠标左键    ·    第  %d / %d  次收线"%[hits+1,rarity+1],640,644,16,ASH,ui,1)
        elif phase=="bite":
            bar(Rect2(412,594,456,7),1.-timer/deadline,TEAL)
        elif phase=="wait":
            for i in 5:rhomb(Vector2(590+i*25,590+4*sin(age*7.+i)),4.,TEAL if abs(i-2)<2 else ASH)
            text(message if glint>0 else "看到  !  时提竿",640,632,16,ASH,ui,1)
        else:text("抛早了不要紧，盯住浮漂上方的惊叹号",640,608,17,ASH,ui,1)
    cut_panel(EXIT,INK,RIM,7)
    text("Esc   收竿",1152,634,17,LIGHT,ui,1)

func result():
    var c=[TEAL,Color("adaaff"),GOLD][rarity]
    cut_panel(Rect2(290,462,700,194),INK,GOLD,15)
    cut_panel(Rect2(298,470,684,178),Color.TRANSPARENT,Color(RIM,.61),10.)
    for i in 3:draw_circle(Vector2(434,554),76-i*19,Color(c,.045))
    draw_texture_rect_region(ART,Rect2(338,490+round(3.*sin(age*4.)),192,120),Rect2(fish%5*64,floori(fish/5.)*40,64,40))
    var badge="首次发现" if last.first else ("新的纪录" if last.record else "收入鱼篓")
    text(Ledger.RARITY[rarity]+"   ·   "+badge,565,505,17,c)
    text(Ledger.FISH[fish][0],565,550,31,LIGHT,serif)
    text(("%d cm"%last.cm) if last.cm else "沉底古物",925,546,21,c,ui,2)
    text("鱼篓  × %d       星辉  +%d"%[Journey.kit.basket[fish],last.stars],565,579,17,PAPER)
    rule(566,936,593,Color(RIM,.65))
    text("E   继续垂钓",566,628,17,LIGHT)
    text("J   风物图鉴",925,628,17,TEAL,ui,2)
