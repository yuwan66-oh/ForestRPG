extends "res://scripts/ui/itinerary.gd"
## Keyboard and pointer share the same cursor. E pins a destination, R enters
## the travel page, and only a physical signpost/camp can spend a journey.
const SHEET=Rect2(47,30,1186,660)
const MAP=Rect2(78,119,704,478)
const GO=Rect2(816,542,380,49)
const EXIT=Rect2(1140,55,62,43)
const ALBUM=Rect2(645,613,171,46)
const FAST=Rect2(1001,613,196,46)
const TRIALS=Rect2(831,613,154,46)
const SUB=Color("132934")
const ACCENTS=[Color("9fdaa5"),Color("88e3d7"),Color("ffd185"),Color("bdb1ff"),Color("ffb16a"),Color("93dfff")]
var index=0
var row=0
var mode="journal"
var info=""
var sequence=[]
var timeout=0.
var launching=false
var cursor_id=""
var pointers=[]
var start=0

func _ready():
    super()
    field=get_parent()
    hide()

func open(fast=false):
    field.lock(true)
    field.mode="atlas"
    field.ttl=0.
    field.cam.inspect_at=null
    launching=false
    mouse_filter=MOUSE_FILTER_STOP
    mode="travel" if fast and field.extras.near_station() else "journal"
    info=""
    var here=Atlas.home(field.place)
    set_area(Atlas.OUTDOORS.find(here))
    if mode=="travel":next_visit()
    recenter(true)
    drag_start=Vector2.INF
    dragging=false
    show()
    Score.cue("page",-7.)

func close():
    hide()
    mouse_filter=MOUSE_FILTER_IGNORE
    field.mode="free"
    field.lock(false)
    Score.cue("return",-8.)

func known(place:String):
    return Journey.has("visit_"+place) or Atlas.home(field.place)==place
func here()->bool:return Atlas.home(field.place)==area
func next_visit():
    for i in range(1,Atlas.OUTDOORS.size()):
        var test=(index+i)%Atlas.OUTDOORS.size()
        var dest=Atlas.OUTDOORS[test]
        if known(dest) and dest!=Atlas.home(field.place):
            set_area(test)
            return

func set_area(i):
    index=posmod(i,Atlas.OUTDOORS.size())
    area=Atlas.OUTDOORS[index]
    sequence=Book.SITE[area].keys()
    row=0
    if area==Journey.pin_place and Journey.pin_id in sequence:row=sequence.find(Journey.pin_id)
    elif not Book.found(sequence[0]):row=0
    else:
        for j in sequence.size():
            if not Book.found(sequence[j]):row=j;break
    set_row(row)
    recenter()

func set_row(i):
    row=posmod(i,sequence.size())
    cursor_id=sequence[row]
    start=clampi(row-2,0,sequence.size()-5)
    if mode=="journal":
        var mark=Geo.location(area,Book.SITE[area][cursor_id][2])
        var offset=((uv(mark)-target)*goal).abs()
        if maxf(offset.x,offset.y)>.42:
            focus(mark,goal)

func recenter(snap=false):
    if mode in ["travel","world"]:
        focus(Geo.HOME[area],1. if snap or mode=="travel" else goal,snap)
    elif mode=="bells":
        var run=Atlas.BELLS[area]
        var middle=run[3].lerp(Atlas.bell_landing(area,run[2]-1),.5)
        focus(Geo.location(area,middle),3.9,true)
    else:
        var at=Geo.HOME[area]
        if here() and Geo.distance_to(area,world_here())>0.:at=world_here()
        focus(at,2.78,snap)

func complain(s):
    info=s
    timeout=2.42
    Score.cue("return",-10.,.89)

func toggle():
    if mode=="travel":
        mode="journal"
        info=""
    elif not field.extras.near_station():
        complain("须靠近路标、篝火或已开启的星盘")
        return
    else:
        mode="travel"
        info=""
        if here():next_visit()
    recenter(true)
    Score.cue("page",-7.)

func bells_page():
    mode="journal" if mode=="bells" else "bells"
    info=""
    recenter(true)
    Score.cue("page",-6.,1.08)

func overview():
    mode="journal" if mode=="world" else "world"
    info=""
    recenter(true)
    Score.cue("page",-7.,.92)

func choose():
    if mode=="world":
        overview()
        return
    if mode=="travel":
        if not field.extras.near_station():
            complain("请回到路标附近")
            return
        if not known(area):
            complain("先步行到这里，点亮这片地图")
            return
        if here():
            complain("你已经在这里了")
            return
        Journey.checkpoint()
        launching=true
        Score.cue("find",-7.,.96)
        var spawn=Atlas.STATIONS[area]+Vector3(-1.04,0,1.01)
        field.mode="travel"
        Travel.change(Atlas.PATH[area],false,spawn)
        return
    track("chimes" if mode=="bells" else cursor_id)

func track(id):
    if Journey.pin_id==id and Journey.pin_place==area:
        Journey.pin_id=""
        Journey.pin_place=""
    else:
        Journey.pin_id=id
        Journey.pin_place=area
    Journey.checkpoint()
    close()
    var title=Book.location(area,id)[1]
    field.notify("已标记  ·  "+title if Journey.pin_id!="" else "已取消标记")

func tab(i):
    return Rect2(264+145*i,55,139,42)
func entry(i):
    return Rect2(817,239+43*i,378,39)

func _input(event):
    if not visible or launching or Travel.busy:return
    if event is InputEventMouseMotion and drag_start!=Vector2.INF:
        if drag_start.distance_to(event.position)>4.:dragging=true
        if dragging:
            target=clamp_center(target-event.relative/(inside.size*goal),goal)
            get_viewport().set_input_as_handled()
        return
    if event is InputEventMouseButton and event.button_index==MOUSE_BUTTON_LEFT:
        if event.pressed and inside.has_point(event.position) and mode in ["world","journal"]:
            drag_start=event.position
            dragging=false
            get_viewport().set_input_as_handled()
            return
        if not event.pressed:
            if drag_start==Vector2.INF:return
            drag_start=Vector2.INF
            get_viewport().set_input_as_handled()
            if dragging or not inside.has_point(event.position):return
    if event is InputEventKey and event.pressed and not event.echo:
        match event.keycode:
            KEY_H:overview()
            KEY_PLUS,KEY_EQUAL,KEY_KP_ADD,KEY_MINUS,KEY_KP_SUBTRACT:
                if mode in ["world","journal"]:
                    var anchor=screen(Geo.HOME[area]) if mode=="world" else project(Book.SITE[area][cursor_id][2])
                    zoom_at(anchor if inside.has_point(anchor) else inside.get_center(),.8 if event.keycode in [KEY_MINUS,KEY_KP_SUBTRACT] else 1.25)
            KEY_HOME:recenter(true)
            KEY_1,KEY_2,KEY_3,KEY_4:
                if mode=="world":track("@"+str(event.keycode-KEY_1))
            KEY_J:
                close()
                field.open_desk("book")
            KEY_ESCAPE,KEY_M,KEY_TAB:close()
            KEY_A,KEY_LEFT:set_area(index-1)
            KEY_D,KEY_RIGHT:set_area(index+1)
            KEY_K:
                close()
                field.open_hunts()
            KEY_W,KEY_UP:
                if mode!="journal":set_area(index-1)
                else:set_row(row-1)
            KEY_S,KEY_DOWN:
                if mode!="journal":set_area(index+1)
                else:set_row(row+1)
            KEY_E,KEY_ENTER,KEY_KP_ENTER,KEY_SPACE:choose()
            KEY_R:toggle()
            KEY_C:bells_page()
            _:pass
        if event.keycode in [KEY_A,KEY_LEFT,KEY_D,KEY_RIGHT,KEY_W,KEY_UP,KEY_S,KEY_DOWN]:Score.cue("letter",-11.,1.12)
        get_viewport().set_input_as_handled()
    if event is InputEventMouseButton and (event.pressed or event.button_index==MOUSE_BUTTON_LEFT):
        var p=event.position
        if event.button_index==MOUSE_BUTTON_RIGHT or EXIT.has_point(p):close()
        elif event.button_index in [MOUSE_BUTTON_WHEEL_UP,MOUSE_BUTTON_WHEEL_DOWN]:
            var delta=-1 if event.button_index==MOUSE_BUTTON_WHEEL_UP else 1
            if inside.has_point(p) and mode in ["world","journal"]:zoom_at(p,.8 if delta>0 else 1.25)
            elif mode!="journal":set_area(index+delta)
            else:set_row(row+delta)
        elif ALBUM.has_point(p):
            close()
            field.open_desk("book")
        elif WORLD.has_point(p):overview()
        elif mode=="world" and DETAIL.has_point(p):choose()
        elif mode!="world" and GO.has_point(p):choose()
        elif FAST.has_point(p):toggle()
        elif TRIALS.has_point(p):bells_page()
        else:
            for i in Atlas.OUTDOORS.size():
                if tab(i).has_point(p):set_area(i);break
            if mode=="world":
                for i in Atlas.OUTDOORS.size():
                    if island_rect(i).has_point(p):
                        if index==i:choose()
                        else:set_area(i)
                        break
                for i in 4:
                    if service_rect(i).has_point(p):track("@"+str(i))
            if mode=="journal":
                for i in 5:
                    if entry(i).has_point(p):
                        set_row(start+i)
                        break
                if MAP.has_point(p):
                    var dist=21.
                    var best=-1
                    for j in sequence.size():
                        var dst=project(Book.SITE[area][sequence[j]][2]).distance_to(p)
                        if dst<dist:
                            best=j
                            dist=dst
                    if best>=0:set_row(best)
        get_viewport().set_input_as_handled()

func _process(dt):
    if visible:
        slide(dt)
        tick(dt)
        timeout-=dt
        if timeout<=0.:info=""

func _draw():
    if not visible:return
    draw_rect(Rect2(0,0,1280,720),Color("041018ad"))
    cut_panel(SHEET,Color("091720fd"),GOLD,21.,1.75)
    cut_panel(SHEET.grow(-7),Color.TRANSPARENT,Color(RIM,.74),16.,.99)
    lantern(Vector2(100,76),.7)
    text({"world":"苍林全图","journal":"旅途手记","travel":"路标传送","bells":"风铃连跳"}[mode],129,86,27,LIGHT,serif)
    for i in Atlas.OUTDOORS.size():
        var rect=tab(i)
        var place=Atlas.OUTDOORS[i]
        var active=i==index
        cut_panel(rect,Color("443828") if active else BOOK,GOLD if active else Color("394e50"),8)
        rhomb(rect.position+Vector2(13,21),3.5,ACCENTS[i],not known(place))
        text(Atlas.NAMES[place],rect.position.x+24,82,16,PAPER if active else ASH,serif)
        text(("%d%%"%Book.percent(place)) if known(place) else "未至",rect.end.x-8,82,14,ACCENTS[i] if known(place) else FAINT,ui,2)
    keycap("Esc",1173,75,ASH,46)
    rule(76,1202,108,Color(RIM,.7))
    if mode=="world":ports(index,known,ACCENTS)
    else:region_detail()
    footer()

func region_detail():
    if mode=="travel":
        paper(MAP)
        for key in Atlas.OUTDOORS:
            var at=screen(Geo.location(key,Atlas.STATIONS[key]))
            pin(at,"way",false,9.)
            sticker(Atlas.NAMES[key],at-Vector2(0,26.),LIGHT if key==area else (PAPER if known(key) else ASH))
        you(9.)
    else:plot(area,MAP,cursor_id if mode=="journal" else "")
    var progress=Book.ratio(area)
    text(Atlas.NAMES[area],817,151,25,LIGHT,serif)
    text(Journey.Guide.band(area),953,149,18,GOLD,num)
    text("探索度   %02d / %02d"%[progress.x,progress.y],1188,149,17,ACCENTS[index],ui,2)
    bar(Rect2(817,167,377,6),progress.x/float(progress.y),ACCENTS[index])
    var kinds={"Main":["box","shard","harvest"],"ForestTrail":["box","shard","echo"],"Windward":["box","shard","light"],"Tidevault":["box","shard","rune"],
        "Harbor":["box","echo","vista"],"Ridge":["box","bell","owl"]}[area]
    for i in kinds.size():
        var kind=kinds[i]
        var ids=Book.by_type(kind,area)
        var x=827+i*135
        pin(Vector2(x,203),kind,false)
        text("%s  %d/%d"%[("灯芯" if kind=="shard" else Book.LEGEND[kind]),Book.count(ids),ids.size()],x+19,210,16,PAPER)
    rule(817,1194,227,Color(RIM,.54))
    if mode=="journal":journal()
    elif mode=="bells":trial()
    else:wayfarer()

func footer():
    rule(77,1198,608,Color(RIM,.65))
    var p=world_here()
    text("%s   X%+.1f   Z%+.1f   高 %.1f m"%[Atlas.NAMES[field.place],p.x,p.z,p.y],79,636,15,LIGHT)
    text("世界 %d%%    灯芯 %d/8    共鸣 +%d%%"%[Book.percent(),Book.shards(),floori(Book.shards()*.5)*4],79,662,15,TEAL)
    text("← →   切区",410,636,15,ASH)
    text("M   合起" if mode=="world" else "↑ ↓  选点   M  合起",505,662,14,ASH,ui,2)
    cut_panel(WORLD,BOOK,GOLD if mode=="world" else RIM,8.)
    keycap("H",543,637,LIGHT)
    text("手记" if mode=="world" else "总图",568,644,17,LIGHT)
    cut_panel(ALBUM,BOOK,RIM,8.)
    keycap("J",677,637,LIGHT)
    text("风物图鉴",702,644,17,LIGHT)
    cut_panel(TRIALS,BOOK,GOLD if mode=="bells" else RIM,8.)
    keycap("C",862,637,LIGHT)
    text("返回手记" if mode=="bells" else "风铃连跳",887,644,17,LIGHT)
    cut_panel(FAST,BOOK,GOLD if field.extras.near_station() else Color("475557"),8.)
    keycap("R",1030,637,LIGHT if field.extras.near_station() else ASH)
    text("返回手记" if mode=="travel" else ("路标传送" if field.extras.near_station() else "靠近路标传送"),1058,644,17,LIGHT if field.extras.near_station() else ASH)
    if info:
        cut_panel(Rect2(228,527,410,48),INK,GOLD,8)
        text(info,433,558,17,LIGHT,ui,1)

func trial():
    var course=Atlas.BELLS[area]
    var start_pos=course[3]
    var global_start=Geo.location(area,start_pos)
    var start_dot=project(start_pos)
    var last=start_dot
    for i in course[2]:
        var step=project(Atlas.bell_landing(area,i))
        stroke(last,step,INK,6.)
        stroke(last,step,LIGHT,2.)
        draw_circle(step,4.,LIGHT)
        last=step
    draw_circle(start_dot,8.,INK)
    draw_circle(start_dot,4.,GOLD)
    draw_circle(start_dot,11.+sin(clock*3.),LIGHT,false,1.35,true)
    sticker("起点",start_dot+Vector2(-43,4),LIGHT)
    text(course[0],819,266,23,LIGHT,serif)
    text("%d 连跳"%course[2],1188,266,17,GOLD,ui,2)
    var record=Journey.best_laps.get(area,0)
    text("最佳  %.2f 秒"%(record/60.) if record else "尚未完成",819,308,18,TEAL if record else ASH)
    text("金铃  %.2f 秒"%(course[4]/60.),1187,308,18,GOLD,ui,2)
    rule(817,1194,329,Color(RIM,.54))
    text("到风铃木架旁按 C，起跳时开始计时。",819,366,17,PAPER)
    text(("朝西" if area=="Harbor" else "朝北")+"逐个落上标记平台，中途可按 C 退出。",819,398,17,PAPER)
    text("起点    X %+.1f    Z %+.1f"%[global_start.x,global_start.z],819,438,16,GOLD)
    text("任选四地完赛，让星屑跟随你的脚步。",819,473,16,ASH)
    for i in Atlas.OUTDOORS.size():
        var key=Atlas.OUTDOORS[i]
        var tag=Journey.best_laps.get(key,0)
        var offset=Vector2((i%3)*121,floori(i/3.)*24)
        rhomb(Vector2(829,494)+offset,5,GOLD if tag and tag<=Atlas.BELLS[key][4] else ASH,not tag)
        text(Atlas.NAMES[key],843+offset.x,500+offset.y,15,LIGHT if tag else ASH,ui)
    cut_panel(GO,Color("473828"),GOLD,8.)
    keycap("E",857,566,LIGHT)
    text("取消追踪" if Journey.pin_id=="chimes" and area==Journey.pin_place else "追踪起点",1013,574,19,PAPER,serif,1)

func journal():
    for j in 5:
        var i=start+j
        var key=sequence[i]
        var d=Book.SITE[area][key]
        var r=entry(j)
        var active=i==row
        var won=Book.found(key)
        if active:cut_panel(r,Color("334340"),GOLD,7)
        var center=r.get_center().y
        pin(Vector2(839,center),d[0],won)
        text(d[1],863,center+6,17,LIGHT if active else PAPER,serif)
        text("已发现" if won else Book.LEGEND[d[0]],1174,center+6,15,TEAL if won else ASH,ui,2)
    var slider=167.*start/float(maxi(1,sequence.size()-5))
    stroke(Vector2(1201,240),Vector2(1201,450),Color(FAINT,.48),1.)
    stroke(Vector2(1201,240+slider),Vector2(1201,281+slider),GOLD,2.)
    var d=Book.SITE[area][cursor_id]
    var q=Geo.location(area,d[2])
    var h="海拔 %.1f m"%q.y
    text("第 %02d 项   ·   %s     X %+.1f   Z %+.1f"%[row+1,h,q.x,q.z],819,482,16,GOLD)
    var clues={"box":"听见木匣声后，靠近按 E 开启。","light":"从小径助跑连跳，靠近灯盏按 E。","shard":"每两枚灯芯使攻击增强 4%。","camp":"按 E 休整，在篝火旁按 R 传送。","rune":"踏上圆形符文，唤回水下的石桥。","elite":"踏亮三道潮印，寻找月下守望者。","craft":"收集金穗麦与香苹果，送至镇上的炉边。","echo":"靠近星点按 E，可再次回味此处的记忆。","scope":"点亮三盏古灯，登上六重石阶。","harvest":"寻找摇曳的金色灯芯，靠近后按 E。"}
    clues.merge({"room":"按 E 推门，进屋后查看海图或在炉边休整。","vista":"从东面向西跳上灯塔，按 E 看海。","bell":"登上高台用 G 敲钟。先敲两侧，再敲主钟。","owl":"在钟塔的星盘前与古鸮决斗。","mural":"用 G 照出画中的记忆。","veil":"向水面施放 G，循星光寻找隐匣。"})
    if cursor_id=="box_peak":clues.box="在高台南面按 G，借星光步上浮阶。"
    text(clues[d[0]],819,516,16,ASH)
    cut_panel(GO,Color("453622"),GOLD,8.)
    keycap("E",857,566,LIGHT)
    text("取消标记" if Journey.pin_id==cursor_id else "在旅途中追踪",1015,574,19,PAPER,serif,1)

func wayfarer():
    var ok=known(area) and not here()
    var q=project(Atlas.STATIONS[area])
    draw_circle(q,16+sin(clock*3)*3,TEAL,false,1.76,true)
    for s in [-1,1]:branch(Vector2(1006+s*32,327),s,.81,Color(GOLD,.87))
    lantern(Vector2(1006,298),1.12)
    text("前往 "+Atlas.NAMES[area],1006,375,24,LIGHT,serif,1)
    text("传送至已发现的路标" if ok else ("已在此区域" if here() else "尚未到访，请先步行抵达"),1006,420,18,TEAL if ok else ASH,ui,1)
    text("切换地区后，按 E 确认",1006,497,17,ASH,ui,1)
    cut_panel(GO,Color("453622") if ok else BOOK,GOLD if ok else RIM,8.)
    keycap("E",857,566,LIGHT if ok else ASH)
    text("提灯引路" if ok else "暂不可用",1015,574,19,PAPER if ok else ASH,serif,1)
