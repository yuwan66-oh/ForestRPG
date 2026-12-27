extends "res://scripts/ui/ink.gd"
## Two untimed puzzles. The register, actual hanging bells and audio all use
## the same cue. Mirrors are solved by tracing a ray, never a memorised code.
const CELLS=[Vector2i(1,3),Vector2i(1,1),Vector2i(3,1),Vector2i(3,2),Vector2i(5,2),Vector2i(5,0)]
const START=[false,true,true,false,false,false]
const CALLS=[[0,2,1],[2,0,1,0,2]]
const NAMES=["松针","瓦檐","水塘"]
const CLOSE=Rect2(1110,36,118,40)
const AGAIN=Rect2(842,602,173,43)
const HELP=Rect2(1025,602,172,43)
const WAIT=.69
var f
var p
var music:=false
var round_id:=0
var note:=-1
var beat:=0.
var listening:=false
var phrase:=[]
var rings=[0.,0.,0.]
var idx:=0
var parts:=[]
var route:=[]
var message:=""
var solved:=false
var assist:=false
var miss:=0

func _ready():
    super()
    hide()

func open(post,id):
    f=post.f
    p=post
    f.lock(true)
    f.mode="chamber"
    f.ttl=0.
    f.cam.study(f.absolute(p.sites.gate.position+Vector3.UP*.46),.65 if Score.motion else .18)
    f.cam.scenic=false
    solved=false
    assist=false
    music=id=="ten_lyre"
    miss=0
    idx=0
    round_id=0
    clock=0
    reset()
    mouse_filter=MOUSE_FILTER_STOP
    show()

func reset():
    if music:
        note=-1
        beat=.63
        rings=[0.,0.,0.]
        listening=true
        phrase=[]
        message="先听一遍，记住亮起的顺序"
    else:
        idx=0
        parts=START.duplicate()
        trace()
        message="转动镜片，让左下的光照进右上方的月井"

func leave():
    mouse_filter=MOUSE_FILTER_IGNORE
    hide()
    f.end_talk()

func success():
    var key="chords" if music else "mirror"
    solved=true
    message="雨声已收好    ·    带给青栎" if music else "月光抵达了井底    ·    去告诉昙"
    if p.m.has(key):message="旧邮路  ·  重温成功"
    elif p.m.grant(Journey,key,80,49,{"core":1} if music else {"bell":1},2):
        Journey.checkpoint()
    Score.cue("ten_dawn",-7.,1.12 if music else .87)

func glow(i):
    return rings[i] if music else 0.

func strike(i):
    Score.cue("ten_drop",-6.,[.8,1.,1.38][i])
    rings[i]=1.

func answer(i):
    if listening:return
    strike(i)
    idx=i
    if i!=CALLS[round_id][phrase.size()]:
        miss+=1
        reset()
        message="再听一次   ·   可按 H 查看铃谱"
        return
    phrase.append(i)
    if phrase.size()==CALLS[round_id].size():
        if round_id<1:
            round_id+=1
            reset()
            message="第一场雨已收好   ·   这次听五声"
            beat=1.3
        else:success()

func point(v):
    return Vector2(427+v.x*83,249+v.y*82)

func trace():
    var at=Vector2i(-1,3)
    var dir=Vector2i.RIGHT
    var passed={}
    route=[point(at)]
    while true:
        at+=dir
        route.append(point(at))
        if at.x<0 or at.x>5 or at.y<0 or at.y>3:
            if at!=Vector2i(6,0):route[-1]=route[-2].lerp(route[-1],.69)
            break
        var token=Vector4i(at.x,at.y,dir.x,dir.y)
        if passed.has(token):break
        passed[token]=true
        var id=CELLS.find(at)
        if id!=-1:
            dir=Vector2i(dir.y,dir.x)
            if parts[id]:dir=-dir
    if at==Vector2i(6,0) and dir==Vector2i.RIGHT:success()

func twist(i):
    idx=i
    parts[i]=not parts[i]
    Score.cue("ten_glass",-9.,.96+i*.08)
    trace()

func push(i):
    if music:answer(i)
    else:twist(i)

func bell_rect(i):return Rect2(266+i*253,492,239,65)
func mirror_rect(i):return Rect2(point(CELLS[i])-Vector2(33,33),Vector2(66,66))

func _input(e):
    if not visible or f.mode!="chamber":return
    var key=e is InputEventKey and e.pressed and not e.echo
    var click=e is InputEventMouseButton and e.pressed
    if not (key or click):return
    get_viewport().set_input_as_handled()
    var count=3 if music else 6
    if key and e.keycode==KEY_ESCAPE or click and (e.button_index==MOUSE_BUTTON_RIGHT or CLOSE.has_point(e.position)):
        leave()
        return
    if solved:
        if (key and e.keycode in [KEY_SPACE,KEY_E,KEY_ENTER,KEY_KP_ENTER]) or click:leave()
        return
    if key:
        match e.keycode:
            KEY_R:reset()
            KEY_H:assist=not assist
            KEY_A,KEY_LEFT,KEY_UP,KEY_W:idx=posmod(idx-1,count)
            KEY_D,KEY_RIGHT,KEY_DOWN,KEY_S:idx=(idx+1)%count
            KEY_E,KEY_SPACE,KEY_ENTER,KEY_KP_ENTER:push(idx)
            _:
                if e.keycode>=KEY_1 and e.keycode<KEY_1+count:push(e.keycode-KEY_1)
    elif e.button_index==MOUSE_BUTTON_LEFT:
        if AGAIN.has_point(e.position):reset()
        elif HELP.has_point(e.position):assist=not assist
        else:
            for i in count:
                var r=bell_rect(i) if music else mirror_rect(i)
                if r.has_point(e.position):push(i)

func _process(dt):
    if not visible:return
    tick(dt)
    if music:
        for i in 3:rings[i]=move_toward(rings[i],0.,dt*1.74)
        if listening:
            beat-=dt
            if beat<=0:
                note+=1
                if note==CALLS[round_id].size():
                    listening=false
                    message="轮到你了   ·   按刚才的顺序敲响三只铃"
                else:
                    beat=WAIT
                    strike(CALLS[round_id][note])

func _draw():
    if not visible:return
    if music:draw_bells()
    else:draw_mirrors()
    cut_panel(CLOSE,INK,RIM,7)
    text("Esc    离开",1169,62,16,LIGHT,ui,1)
    if solved:
        cut_panel(Rect2(446,602,388,46),Color("6c3f24"),GOLD,9)
        text("E    收下回音，回到旧邮路",640,632,19,LIGHT,ui,1)
        return
    text("数字键或点击    ·    A D   选择    E   确认    ·    不限时",99,630,17,ASH)
    cut_panel(AGAIN,BOOK,RIM,8)
    text("R    "+("重听" if music else "复位"),928,630,18,PAPER,ui,1)
    cut_panel(HELP,BOOK,TEAL if assist else RIM,8)
    text("H    "+("收起提示" if assist else "提示"),1110,630,18,TEAL if assist else PAPER,ui,1)

func draw_bells():
    for j in 21:draw_rect(Rect2(0,325+j*19,1280,19),Color(.015,.044,.077,minf(.94,j*.078)))
    cut_panel(Rect2(410,32,460,64),Color("0b1923ef"),GOLD,9)
    text("雨 铃 庭    ·    "+["初 雨","归 雨"][round_id],640,73,27,LIGHT,serif,1)
    for i in 3:
        var ob=p.sites.bells[i]
        var pos=f.project(ob.position+Vector3.UP*(.91+.014*i))
        var tint=TEAL.lerp(LIGHT,rings[i])
        if rings[i]>.1:draw_circle(pos,37,Color(1.,.82,.32,.52*rings[i]))
        if rings[i]>.01:
            draw_arc(pos,38.+32.*(1.-rings[i]),0,TAU,44,Color(tint,.9*rings[i]),3.)
        var at=f.project(p.sites.gate.position+Vector3((i-1)*1.29,2.83,0))
        keycap(str(i+1),at.x,at.y,tint)
        var r=bell_rect(i)
        cut_panel(r,Color("132732").lerp(Color("835339"),rings[i]),GOLD if idx==i or rings[i]>.1 else RIM,7)
        text("%d     %s"%[i+1,NAMES[i]],r.get_center().x,r.position.y+41,22,LIGHT if idx==i or rings[i]>.1 else PAPER,serif,1)
    cut_panel(Rect2(297,375,686,96),Color("071723e9"),RIM,11)
    text(message,640,410,21,LIGHT if not solved else TEAL,ui,1)
    var row=CALLS[round_id]
    for i in row.size():
        var x=640+(i-(row.size()-1.)*.5)*55.
        var received=i<phrase.size()
        var shown=assist or (listening and i==note) or received
        rhomb(Vector2(x,443),19,TEAL if received else (GOLD if shown else RIM),true)
        if shown:text(str(row[i]+1),x,450,19,TEAL if received else LIGHT,num,1)
        else:rhomb(Vector2(x,443),4,RIM)

func draw_mirrors():
    draw_rect(Rect2(0,0,1280,720),Color("071721bd"))
    cut_panel(Rect2(67,102,1146,561),Color("071824ec"),GOLD,17)
    text("潜 月 镜 厅",640,73,31,LIGHT,serif,1)
    text(message,640,153,22,LIGHT if not solved else TEAL,ui,1)
    rule(113,1167,176)
    for y in 4:
        for x in 6:
            var q=point(Vector2i(x,y))
            cut_panel(Rect2(q-Vector2(37,37),Vector2(74,74)),Color("0e2534"),Color("264352"),7,1)
            rhomb(q,3,RIM)
    var start=point(Vector2i(-1,3))
    var end=point(Vector2i(6,0))
    for i in 3:
        draw_arc(end,19+i*9+5*sin(clock*2.13+i),0,TAU,40,Color(TEAL,.73-i*.17),2.)
    lantern(start,1.04)
    text("提灯",start.x-77,start.y+6,22,GOLD,serif,1)
    text("月井",end.x+75,end.y+6,22,TEAL,serif,1)
    for j in range(1,route.size()):
        var a=route[j-1]
        var b=route[j]
        stroke(a,b,Color("58ead92c"),16.)
        stroke(a,b,TEAL,4.)
        draw_circle(a.lerp(b,fmod(clock*1.42,1.)),4.,LIGHT)
    for i in CELLS.size():
        var q=point(CELLS[i])
        var active=idx==i
        draw_circle(q,31,Color("0f2630ea"))
        draw_arc(q,32,0,TAU,40,GOLD if active else RIM,2.)
        var dir=Vector2(19,-19 if parts[i] else 19)
        stroke(q-dir,q+dir,GOLD if active else ASH,8.)
        stroke(q-dir,q+dir,PAPER,3.)
        keycap(str(i+1),q.x-23,q.y-21,LIGHT,21)
    if assist and not solved:
        cut_panel(Rect2(888,356,287,109),Color("192d35"),TEAL,8)
        text("顺着光线找断点",1031,391,18,TEAL,serif,1)
        text("从第一面开始，依次引光",1031,422,16,PAPER,ui,1)
        text("上、右、下、右、上、右",1031,448,16,LIGHT,ui,1)
    rule(109,1170,571)
