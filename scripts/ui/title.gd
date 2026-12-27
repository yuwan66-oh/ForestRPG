extends "res://scripts/ui/ink.gd"
const LABELS=["开始冒险","直接挑战苍林鹿神","音频 / 画质设置","退出","继续旅程","高难挑战 · 觉醒鹿神","苍林连战试炼"]
var circuit
var order=[0,1,2,3]
var confirm_new=false
var replace_slot=false
var cursor=0
var ready_for_input=false
var phase=0.
var stars=[]
var flock=[]
const Scribe=preload("res://scripts/folk.gd")
@onready var town=$"../../Town"
@onready var cam=$"../../Town/Camera3D"
@onready var settings=$"../Settings"

func _ready():
    super()
    if Journey.unlocked:order.insert(2,5)
    if Journey.relay_open():
        order.insert(3,6)
        circuit=preload("res://scripts/ui/relay_page.gd").new()
        circuit.name="Circuit"
        add_child(circuit)
    if not Journey.saved.is_empty():order.push_front(4)
    mouse_filter=MOUSE_FILTER_STOP
    town.get_node("Player").set_physics_process(false)
    town.get_node("Player").position=Vector3(-1.08,0,4.44)
    town.get_node("Player").face(Vector2.LEFT)
    # Frame the letter box above the foreground canopy in this title-only town.
    for tree in town.trees:
        if tree.position.z>9. and tree.position.x>-9. and tree.position.x<0.:tree.scale*=.46
    var box=town.place("ten_post",-4.26,4.09,12.,.88)
    var lamp=OmniLight3D.new()
    box.add_child(lamp)
    lamp.position.y=1.96
    town.warm(lamp,1.48,2.7)
    var courier=Scribe.new().configure("ten_scribe")
    town.add_child(courier)
    courier.position=Vector3(-3.24,0,4.92)
    var trail=[Vector3(-3.23,2.72,4.4),Vector3(-2.19,3.69,3.1),Vector3(-.71,4.23,2.71),Vector3(1.54,4.4,1.03),Vector3(2.81,4.98,.42)]
    for i in trail.size():
        var bird=town.place("ten_crane",trail[i].x,trail[i].z,-19.+i*7.,.6 if i<3 else .46)
        flock.append([bird,trail[i]])
    cam.set_process(false)
    cam.attributes.dof_blur_far_distance=26
    cam.attributes.dof_blur_near_distance=14.
    var r=RandomNumberGenerator.new()
    r.seed=773
    for i in 34:stars.append(Vector3(r.randf_range(20.,620.),r.randf_range(10,710),r.randf()))
    _process(0)
    ready_for_input=true
    get_tree().process_frame.connect(_initial_score,CONNECT_ONE_SHOT)

func _initial_score():
    if not Score.ending and Score.theme=="" and get_tree().current_scene==town.get_parent():
        Score.scene_music()

func _process(delta):
    tick(delta)
    phase+=delta*(1. if Score.motion else .27)
    for i in flock.size():
        var s=phase*1.34-i*.75
        flock[i][0].position=flock[i][1]+Vector3(.32*sin(s*.49),.24*sin(s),.19*cos(s*.48))
        flock[i][0].rotation.z=.21*sin(s*1.69)
    var p=Vector3(-5.24+1.27*sin(phase*.112),1.41,.75-.55*sin(phase*.085))
    cam.rotation_degrees=Vector3(-29,-7.8+4.3*sin(phase*.101),0)
    cam.position=p+cam.basis.z*(23.35+1.04*cos(phase*.096))

func item(i):
    if order.size()>6:return Rect2(121,303+46*i,354,42)
    if order.size()>4:return Rect2(121,310+52*i,354,46)
    return Rect2(121,330+60*i,354,52)

func focus(i):
    if cursor==i:return
    cursor=i
    Score.cue("letter",-9.,1.09+cursor*.032)

func accept(row):
    if Travel.busy or not ready_for_input:return
    var i=order[row]
    Score.cue("menu")
    if i==6:circuit.open()
    elif i==2:settings.open()
    elif i==3:Score.finish()
    elif i==4:
        ready_for_input=false
        Journey.resume_trip()
    elif i==0 and not Journey.saved.is_empty() and not confirm_new:
        confirm_new=true
        replace_slot=false
    else:
        ready_for_input=false
        Journey.fresh(i!=0,i==5)
        Travel.change(Travel.TOWN if i==0 else Travel.ARENA)

func confirm_input(e):
    if e is InputEventKey and e.pressed and not e.echo:
        match e.keycode:
            KEY_ESCAPE:confirm_new=false
            KEY_LEFT,KEY_A,KEY_RIGHT,KEY_D:replace_slot=!replace_slot
            KEY_ENTER,KEY_E,KEY_SPACE,KEY_KP_ENTER:
                if replace_slot:accept(cursor)
                else:confirm_new=false
    if e is InputEventMouseButton and e.pressed and e.button_index==MOUSE_BUTTON_LEFT:
        if Rect2(453,376,166,48).has_point(e.position):confirm_new=false
        if Rect2(661,376,166,48).has_point(e.position):accept(cursor)
    get_viewport().set_input_as_handled()

func _input(e):
    if not ready_for_input or settings.visible or Travel.busy or Score.ending:return
    if circuit and circuit.visible:
        circuit.listen(e)
        return
    if confirm_new:
        confirm_input(e)
        return
    if e is InputEventKey and e.pressed and not e.echo:
        match e.keycode:
            KEY_UP,KEY_W:focus(posmod(cursor-1,order.size()))
            KEY_DOWN,KEY_S:focus((cursor+1)%order.size())
            KEY_ENTER,KEY_KP_ENTER,KEY_SPACE,KEY_E:accept(cursor)
            KEY_ESCAPE:focus(order.size()-1)
        get_viewport().set_input_as_handled()
        return
    var click=e is InputEventMouseButton and e.pressed and e.button_index==MOUSE_BUTTON_LEFT
    if not (click or e is InputEventMouseMotion):return
    var hand=false
    for i in order.size():
        if item(i).has_point(e.position):
            hand=true
            focus(i)
            if click:accept(i)
    mouse_default_cursor_shape=CURSOR_POINTING_HAND if hand else CURSOR_ARROW

func _draw():
    # The town is rendered underneath the translucent ink wash at all times.
    for i in 212:
        var a=1.-smoothstep(12.,207.,float(i))
        draw_rect(Rect2(i*4,0,4,720),Color(.018,.055,.076,.985*sqrt(a)))
    for i in 50:
        var a=1.-smoothstep(0.,49.,i)
        draw_rect(Rect2(0,i*2,1280,2),Color(.04,.08,.095,.44*a))
        draw_rect(Rect2(0,718-i*2,1280,2),Color(.016,.032,.055,.66*a))
    for p in stars:
        var k=.09+.22*(.5+.5*sin(clock*1.3+p.y))
        rhomb(Vector2(p.x+8*sin(phase*.46+p.x),704-fposmod(p.y+phase*(3+p.z*6),682)),p.z*2.3,Color(GOLD,k))
    for x in [28,1252]:
        for y in [28,692]:
            var o=Vector2(x,y)
            var sx=1 if x<640 else -1
            var sy=1 if y<360 else -1
            var c=Color(GOLD,.67)
            stroke(o+Vector2(sx*10,0),o+Vector2(sx*89,0),c,1.)
            stroke(o+Vector2(0,sy*10),o+Vector2(0,sy*69),c,1.)
            line([o+Vector2(0,sy*30),o+Vector2(sx*30,0)],c,1.)
            rhomb(o+Vector2(5*sx,5*sy),5,GOLD,true)
    if settings.visible or (circuit and circuit.visible):return
    var xmid=298.
    var ymid=108.
    for i in 38:
        draw_circle(Vector2(xmid,ymid),2.1*i,Color(.95,.52,.14,.006*(1.-i/38.)))
    for side in [-1,1]:
        branch(Vector2(xmid+side*18,ymid+22),side,.78,GOLD)
    lantern(Vector2(xmid,ymid),1.2)
    text("提灯旅人",xmid+2,239,86,Color("543b21"),serif,1,6)
    text("提灯旅人",xmid,235,86,LIGHT,serif,1,1)
    text("第  七  封  信",xmid,283,22,GOLD,serif,1)
    rule(125,207,275)
    rule(389,471,275)
    for j in order.size():
        var r=item(j)
        var p=r.get_center()
        var chosen=j==cursor
        if chosen:
            var c=Color(GOLD,.78+sin(clock*3)*.17)
            cut_panel(r,Color("6d4c28a6"),c,10.,1.1)
            cut_panel(r.grow(-4),Color.TRANSPARENT,Color(GOLD,.29),7.,.85)
            spinner(p+Vector2(-141,0))
            rhomb(p+Vector2(141,0),4,GOLD)
        text(LABELS[order[j]],xmid,p.y+8,22,LIGHT if chosen else Color("deddd1"),serif,1)
    var hint="↑  ↓   选择      Enter   确认"
    if order[cursor]==4:
        var data=Journey.saved.get("growth",{})
        var rank=Journey.Growth.level_at(data.get("xp",0))
        var who="星穹守灯人" if data.get("ascents",0)>0 else "提灯旅人"
        hint="Lv.%d  %s     ·     "%[rank,who]+Journey.MAPS[Journey.saved.place]
    if order[cursor]==0 and not Journey.saved.is_empty():hint="将从头开始这段旅程"
    if order[cursor] in [1,5]:hint="独立试炼   ·   冒险记录将保留"
    if order[cursor]==5:hint="开场觉醒   ·   5 点护盾   ·   2,100 HP"
    if order[cursor] in [1,5]:
        var turns=Journey.best.hard if order[cursor]==5 else Journey.best.normal
        if turns>0:hint="独立试炼   ·   最佳纪录  %d 回合"%turns
    if order[cursor]==6:
        hint="月潮羽蛾   /   苍林鹿神   /   霜冠古鸮"
        if Journey.relay.personal:hint="最佳连战   ·   "+Journey.relay.fmt(Journey.relay.personal)
    text(hint,298,650 if order.size()>=6 else 633,15,ASH,ui,1)
    text("森 荫 镇",1202,658,18,PAPER,serif,2)
    rule(1077,1200,670,Color(GOLD,.82))
    text("苍林之歌     /    10",1200,689,15,LIGHT,serif,2,1)
    if confirm_new:
        draw_rect(Rect2(0,0,1280,720),Color("051019c4"))
        cut_panel(Rect2(350,252,580,213),INK,GOLD,15)
        text("重新启程",640,310,28,LIGHT,serif,1)
        text("新冒险将替换上次的旅程记录，保留已解锁的挑战。",640,348,17,PAPER,ui,1)
        for i in 2:
            var selected=int(replace_slot)==i
            cut_panel(Rect2(453+i*208,376,166,48),Color("59432d") if selected else BOOK,GOLD if selected else RIM)
            text(["取消","重新开始"][i],536+i*208,408,20,LIGHT if selected else ASH,ui,1)
