extends "res://scripts/ui/ink.gd"
## Vendor, field notebook and camp share a common stock view. Only a visible
## transaction button or a new key press can buy/sell. Hover never trades.
const Ledger=preload("res://scripts/seven/ledger.gd")
const ART=preload("res://assets/ui/seven/specimens.png")
const PINS=preload("res://assets/ui/seven/pins.png")
const LABEL={"gear":"双槽装配","book":"风物图鉴","sell":"出售","buy":"饰品","supply":"补给","light":"强化","cook":"炉边料理"}
const CRAFT=Rect2(485,64,183,42)
const EXIT=Rect2(1118,62,69,42)
const OK=Rect2(735,548,380,49)
const MEAL=Rect2(796,610,332,42)
const COLORS=[TEAL,Color("c5b6ff"),GOLD]
var field
var kit
var scope:=""
var page:=""
var tabs=[]
var items=[]
var row:=0
var slot:=0
var message:=""
var timer:=0.
var live:=false

func _ready():
    super()
    field=get_parent()
    hide()

func open(id):
    kit=Journey.kit
    field.mode="desk"
    field.cam.scenic=false
    field.lock(true)
    scope=id
    slot=0
    tabs=["gear","book"]
    if id=="buy":tabs=["buy","supply","sell","light","gear","book"]
    if id=="cook":tabs=["cook","gear","book"]
    live=true
    show()
    select(id)

func close():
    live=false
    hide()
    field.mode="free"
    field.lock(false)
    Score.cue("return",-9.)
    if field.pulse:field.pulse.refresh()

func select(id):
    page=id
    row=0
    timer=0.
    message=""
    if page in ["buy","gear"]:items=Ledger.GEAR.keys()
    elif page=="supply":items=Ledger.SUPPLIES.keys()
    elif page=="light":items=["light"]
    else:
        items=range(10)
        if page=="cook":items.pop_back()
    for i in items.size():
        var can=(page=="gear" and items[i] in kit.gear) or (page in ["cook","sell"] and kit.basket.get(i,0)>0) or (page=="book" and kit.catches.has(i))
        if can:
            row=i
            break
    Score.cue("page",-7.)

func _process(dt):
    if not visible:return
    tick(dt)
    timer=maxf(0.,timer-dt)
    if timer<=0:message=""

func pick(i):
    i=posmod(i,items.size())
    if row==i:return
    row=i
    Score.cue("letter",-14.,1.12)

func feedback(s:String,ok:=false,sample:="seven_coins"):
    timer=2.45
    message=s
    Score.cue(sample if ok else "return",-6.)
    if ok:Journey.checkpoint()

func eat():
    if kit.meals<1:feedback("还没有烤鱼，可以在炉边烹饪")
    elif kit.fed:feedback("已经享用过烤鱼，下一战有增伤")
    else:
        kit.meals-=1
        Journey.hp=Journey.HP
        kit.fed=true
        feedback("体力已满，下一场战斗前两次进攻增伤 30%",true,"seven_cook")

func activate(stack=false):
    var id=items[row]
    match page:
        "book":
            close()
            field.open_atlas()
        "buy","supply","light":
            var before=kit.coins
            var note=kit.buy(id,Journey.bag)
            feedback(note,kit.coins!=before,"seven_catch" if id=="light" else "seven_coins")
        "sell":
            var cash=kit.sell(id,stack)
            feedback("售出%s   ·   林币  +%d"%[Ledger.FISH[id][0],cash] if cash else "鱼篓里没有这一种，或林币已满",cash>0)
        "gear":
            if id not in kit.gear:
                feedback("在琥珀湖畔市集向旅商艾露购买")
                return
            var next="" if kit.slots[slot]==id else id
            if kit.set_slot(slot,next):
                feedback(("卸下" if next=="" else "装上")+Ledger.GEAR[id][0],true,"page")
        "cook":
            var n=kit.cook(id)
            feedback(("炭火烤鱼  +%d    ·    火候刚好"%n) if n else ("烤鱼已满" if kit.meals>=9 else "还没有捕获这种鱼"),n>0,"seven_cook")

func tab_box(i):return Rect2(114+i*157,132,148,44)
func list_box(i):
    var h=40 if items.size()>=9 else 50
    return Rect2(111,201+i*h,533,h-3)
func slot_box(i):return Rect2(687+i*240,241,230,72)

func _input(e):
    if not visible or not live:return
    if e is InputEventKey and e.pressed and not e.echo:
        match e.keycode:
            KEY_ESCAPE,KEY_TAB:close()
            KEY_F:
                close()
                field.open_forge()
            KEY_B,KEY_J:
                var next="gear" if e.keycode==KEY_B else "book"
                if page==next:close()
                else:select(next)
            KEY_A,KEY_LEFT:select(tabs[posmod(tabs.find(page)-1,tabs.size())])
            KEY_D,KEY_RIGHT:select(tabs[(tabs.find(page)+1)%tabs.size()])
            KEY_W,KEY_UP:pick(row-1)
            KEY_S,KEY_DOWN:pick(row+1)
            KEY_E,KEY_SPACE,KEY_KP_ENTER,KEY_ENTER:activate(e.shift_pressed)
            KEY_1,KEY_2:
                if page=="gear":slot=0 if e.keycode==KEY_1 else 1
            KEY_X:
                if page in ["cook","gear"]:eat()
    elif e is InputEventMouseButton and e.pressed:
        var p=e.position
        if e.button_index==MOUSE_BUTTON_RIGHT or EXIT.has_point(p):close()
        elif e.button_index==MOUSE_BUTTON_WHEEL_UP:pick(row-1)
        elif e.button_index==MOUSE_BUTTON_WHEEL_DOWN:pick(row+1)
        elif e.button_index==MOUSE_BUTTON_LEFT:
            if CRAFT.has_point(p):
                close()
                field.open_forge()
            elif OK.has_point(p):activate(e.shift_pressed)
            elif page in ["gear","cook"] and MEAL.has_point(p):eat()
            else:
                for i in tabs.size():
                    if tab_box(i).has_point(p):
                        select(tabs[i])
                        break
                for i in items.size():
                    if list_box(i).has_point(p):pick(i)
                if page=="gear":
                    for i in 2:
                        if slot_box(i).has_point(p):slot=i
    else:return
    get_viewport().set_input_as_handled()

func pin(i,x,y,k=1.):
    draw_texture_rect_region(PINS,Rect2(x-20*k,y-20*k,40*k,40*k),Rect2(i*40,0,40,40))

func specimen(i,x,y,k=1.,seen=true):
    draw_texture_rect_region(ART,Rect2(x-32*k,y-20*k,64*k,40*k),Rect2(i%5*64,floori(i/5.)*40,64,40),Color.WHITE if seen else Color(.047,.16,.23,1))

func icon(id,x,y,k=1.):
    if id=="light":lantern(Vector2(x,y),k*.69)
    elif id=="feast":pin(8,x,y,k)
    elif Ledger.GEAR.has(id):pin(Ledger.GEAR.keys().find(id),x,y,k)
    else:draw_texture_rect(ICONS[id],Rect2(x-17*k,y-17*k,34*k,34*k),false)

func list_view():
    for i in items.size():
        var rect=list_box(i)
        var y=rect.get_center().y
        var id=items[i]
        var on=i==row
        var c=GOLD if on else Color("34474a")
        cut_panel(rect,Color("4b3926") if on else BOOK,c,6.)
        if on:rhomb(Vector2(125,y),4,LIGHT)
        var label=""
        var over=""
        var price=""
        var tone=ASH
        if id is int:
            var seen=kit.catches.has(id)
            var info=Ledger.FISH[id]
            specimen(i,166,y,.85,seen)
            label=info[0] if seen else "未发现"
            tone=COLORS[info[1]]
            over=Ledger.RARITY[info[1]]
            if page=="book":price="累计   %d"%kit.catches.get(id,0)
            else:price="鱼篓   %d"%kit.basket.get(id,0)
        else:
            icon(id,166,y)
            if id=="light":
                label="旧提灯"
                over="等级   %d / 4"%kit.light
                price="满级" if kit.light==4 else "可强化"
            elif Ledger.GEAR.has(id):
                label=Ledger.GEAR[id][0]
                var j=kit.slots.find(id)
                over="槽位 %d"%(j+1) if j>=0 else ("已购" if id in kit.gear else "未购")
                if j>=0:tone=TEAL
                price="%d   林币"%Ledger.GEAR[id][1] if id not in kit.gear else "唯一"
            else:
                label=Ledger.SUPPLIES[id][0]
                over="持有  %d"%(kit.meals if id=="feast" else Journey.bag[id])
                price="%d   林币"%Ledger.SUPPLIES[id][1]
        text(label,220,y+7,19,LIGHT if on else PAPER,serif)
        text(over,435,y+6,16,tone,ui,1)
        text(price,619,y+6,16,GOLD if on else ASH,ui,2)

func reservoir(id):
    var known=kit.catches.has(id)
    var d=Ledger.FISH[id]
    var c=COLORS[d[1]]
    var x=923
    var pools=[]
    for water in Ledger.SPOTS.values():
        if id in water[3]:pools.append(water[2])
    var t="古物" if id==9 else "鱼类"
    text("卷 %02d     /     "%(id+1)+t+"     ·     "+Ledger.RARITY[d[1]],x,240,16,c,ui,1)
    for i in 3:draw_circle(Vector2(x,328),76-i*16,Color(c,.038))
    for j in [-1,1]:branch(Vector2(x+105*j,359),j,.74,Color(c,.38))
    specimen(id,x,319+round(sin(clock*2.2)*3.),3.,known)
    text(d[0] if known else "？？？？",x,416,26,LIGHT,serif,1)
    text("  ·  ".join(pools),x,450,16,TEAL,ui,1)
    text(d[4] if known else "在这些水域抛竿，揭开图鉴上的剪影。",x,485,16,PAPER,ui,1)
    var line1="鱼篓  %d     ·     单价  %d 林币"%[kit.basket.get(id,0),d[2]]
    if d[3]>0 and known:line1+="     ·     最大  %d cm"%kit.lengths.get(id,0)
    text(line1,x,520,16,ASH,ui,1)
    if page=="cook":return "烹饪   ·   一条制成 %d 份烤鱼"%(1+d[1])
    return "查看六地地图" if page=="book" else "出售一件    ·    Shift + E   卖出同种"

func outfit(id):
    var info=Ledger.GEAR[id]
    text("提灯等级  %d     ·     星辉 %d"%( [kit.light,kit.stars] ),925,222,17,TEAL,ui,1)
    for i in 2:
        var r=slot_box(i)
        var key=kit.slots[i]
        var x=r.position.x
        cut_panel(r,Color("443827") if i==slot else BOOK,GOLD if i==slot else Color("496265"),9.)
        keycap(str(i+1),x+29,278)
        if key!="":icon(key,x+76,278)
        else:rhomb(Vector2(x+76,278),10,ASH,true)
        text("空位" if key=="" else Ledger.GEAR[key][0],x+108,284,18,PAPER,serif)
    icon(id,923,385,2.6)
    text(info[0],923,469,26,LIGHT,serif,1)
    text(info[2],923,509,18,TEAL,ui,1)
    var op="卸下" if kit.slots[slot]==id else ("交换" if id in kit.slots else "装入")
    return (op+"   ·   槽位 %d"%(slot+1)) if id in kit.gear else "尚未购买"

func store_item(id):
    var kind=Ledger.GEAR.has(id)
    var info=Ledger.GEAR[id] if kind else Ledger.SUPPLIES[id]
    text("工匠手作" if kind else "行路补给",923,251,18,GOLD,serif,1)
    for i in 4:draw_circle(Vector2(923,343),83-i*20,Color(GOLD,.04))
    for j in [-1,1]:branch(Vector2(923+82*j,381),j,.7,Color(RIM,.85))
    icon(id,923,341,3.)
    text(info[0],923,458,28,LIGHT,serif,1)
    text(info[2],923,502,18,TEAL,ui,1)
    if kind and id in kit.gear:return "已经持有"
    return "购买    ·    %d  林币"%info[1]

func forge():
    var level=kit.light
    for i in 3:
        var y=315+i*95
        var info=Ledger.LAMP[i]
        var c=TEAL if level>=i+2 else (LIGHT if i+1==level else ASH)
        text("等级  %d"%(i+2),130,y,20,c,serif)
        text(info[2],232,y,17,c)
        text("已点亮" if level>=i+2 else "%d   林币        %d   星辉"%[info[0],info[1]],232,y+29,16,ASH)
        rule(133,621,y+46,Color(RIM,.53))
    for i in 6:draw_circle(Vector2(924,354),94-i*15,Color(GOLD,.028))
    lantern(Vector2(924,353),2.62,GOLD)
    text("提灯   ·   等级  %d"%level,923,482,26,LIGHT,serif,1)
    text("星辉来自远行、宝箱、鱼获与战斗",923,516,16,TEAL,ui,1)
    text("巡游兽   %d / 4      印记   %d   ·   到森荫镇告示牌交付"%[kit.defeated.size(),kit.drops],135,575,16,TEAL)
    return "已强化至满级" if level==4 else "强化至等级   %d"%(level+1)

func _draw():
    if not visible:return
    draw_rect(Rect2(0,0,1280,720),Color("08141f84"))
    cut_panel(Rect2(73,40,1134,639),INK,GOLD,19.,1.6)
    cut_panel(Rect2(80,47,1120,625),Color.TRANSPARENT,Color(RIM,.58),15.,1.)
    lantern(Vector2(131,88),.76)
    var label="琥珀集市   ·   艾露" if scope=="buy" else ("炉边小憩" if scope=="cook" else "旅途手记   ·   "+LABEL[page])
    text(label,166,98,28,LIGHT,serif)
    cut_panel(CRAFT,BOOK,RIM,7.)
    keycap("F",510,85,GOLD)
    text("锻造工坊" if scope=="buy" else "装备与锻造",542,92,17,GOLD)
    pin(9,710,86,.88)
    text("%d  林币"%kit.coins,738,93,17,GOLD)
    pin(10,916,86,.88)
    text("%d  星辉"%kit.stars,946,93,17,TEAL)
    keycap("Esc",1152,86,ASH,51)
    rule(112,1165,118)
    for i in tabs.size():
        var r=tab_box(i)
        var on=page==tabs[i]
        cut_panel(r,Color("463927") if on else BOOK,GOLD if on else Color("394d51"),6)
        text(LABEL[tabs[i]],r.get_center().x,161,19,LIGHT if on else ASH,serif,1)
    if tabs.size()<6:text("四处水域   %d / 4        图鉴   %d / 10"%[kit.casts.size(),kit.catches.size()],1154,161,17,TEAL,ui,2)
    cut_panel(Rect2(672,201,502,408),Color("10232b"),Color(RIM,.73),14.)
    list_view()
    var id=items[row]
    var button=""
    match page:
        "cook","book","sell":button=reservoir(id)
        "gear":button=outfit(id)
        "light":button=forge()
        _:button=store_item(id)
    cut_panel(OK,Color("473725"),GOLD,9)
    keycap("E",764,572)
    text(button,943,580,18,LIGHT,ui,1)
    if page=="book" and not message:
        var lines=["到落日栈桥找苇叔，听一段湖上的故事。","在四处水域收获，回栈桥找苇叔。","集齐十种风物，再去找苇叔。","四水来信   ·   你和苇叔一起补全了图鉴。"]
        text(lines[kit.guild],1137,643,16,TEAL,ui,2)
    elif page in ["gear","cook"]:
        cut_panel(MEAL,Color("183035"),RIM,7.)
        pin(8,829,631,.9)
        text("X   烤鱼  × %d   ·   "%kit.meals+("已饱餐" if kit.fed else "食用"),876,638,17,TEAL)
    var hint="← →  切页      ↑ ↓  选择      E  确认      B  装配      J  图鉴"
    if page=="gear":hint="1 / 2  选槽位      ↑ ↓  选择      E  穿戴 / 卸下"
    if page=="cook":hint="烤鱼回满 HP，下一战前两次进攻增伤 30%"
    text(message if message else hint,117,643,16,TEAL if message else ASH)
