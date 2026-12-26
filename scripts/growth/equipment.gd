extends "res://scripts/ui/ink.gd"
const Smith=preload("res://scripts/growth/smith.gd")
const Growth=preload("res://scripts/growth/progression.gd")
const ART=preload("res://assets/ui/eight/equipment.png")
const MATERIALS=preload("res://assets/ui/eight/materials.png")
const Atlas=preload("res://scripts/overland/atlas.gd")
const Book=preload("res://scripts/overland/survey.gd")
const EXIT=Rect2(1114,51,81,39)
const OK=Rect2(833,540,342,51)
const SUPPLY=Rect2(76,546,359,47)
var field
var hero
var kit
var gear
var slot:=0
var tier:=1
var supply:=false
var feedback:=""
var delay:=0.
var hot:=0.
var available:=false

func _ready():
    super()
    field=get_parent()
    hide()

func open():
    field.lock(true)
    field.mode="forge"
    field.cam.scenic=false
    hero=Journey.hero
    gear=hero.forge
    kit=Journey.kit
    slot=0
    available=field.foundry!=null and field.foundry.can_forge()
    tier=min(5,gear.made[slot]+1) if available else gear.worn[slot]
    supply=false
    feedback=""
    hot=0.
    mouse_filter=MOUSE_FILTER_STOP
    Score.cue("page",-7.)
    show()

func close():
    if supply:
        toggle_stock()
        return
    mouse_filter=MOUSE_FILTER_IGNORE
    hide()
    field.mode="free"
    field.lock(false)
    Score.cue("return",-8.)

func _process(delta):
    if not visible:return
    tick(delta)
    hot=maxf(0.,hot-delta)
    delay=maxf(0.,delay-delta)
    if delay<=0:feedback=""

func message(s):
    feedback=s
    delay=3.1

func activate():
    if supply:
        toggle_stock()
        return
    var name_id=Smith.NAMES[slot][tier-1]
    var craft=tier>gear.made[slot]
    if craft:
        if not available:
            message("在森荫镇南河桥头或艾露身旁锻造")
            return
        var issue=gear.issue(slot,tier,kit,hero.stock)
        if issue!="":
            message(issue)
            return
        if not gear.forge(slot,tier,kit,hero.stock):return
    elif tier==gear.worn[slot]:
        message("已装备"+name_id)
        return
    if gear.equip(slot,tier):
        Journey.clamp_vitals()
        Journey.checkpoint()
        hot=1.24 if craft else .4
        message(("锻造完成，已装备" if craft else "换上了")+name_id)
        Score.cue("eight_forge" if craft else "eight_ore",-5.,.87+tier*.055)

func toggle_stock():
    feedback=""
    supply=not supply
    Score.cue("page",-7.)

func pick(k,i):
    if k==slot and i==tier and not supply:return
    supply=false
    feedback=""
    hot=0.
    slot=k
    tier=i
    Score.cue("letter",-9.,1.21)

func change(k):
    pick(k,mini(5,gear.made[k]+1) if available else gear.worn[k])

func row(i):
    return Rect2(75,139+(i-1)*80,361,72)

func tab(k):
    return Rect2(407+190*k,51,178,43)

func source(item):
    var home=Atlas.home(field.place)
    if item=="iron":
        var nearest="ore_0"
        var best=INF
        for id in ["ore_0","ore_1"]:
            var at=Book.location(home,id)[2]
            var cost=field.player.position.distance_to(at)
            if hero.seams.get(home+id,0.)>Journey.clock:cost+=200
            if cost<best:
                best=cost
                nearest=id
        return [home,nearest]
    if item=="prism":return [home,"watch"]
    return {"shell":["Main","patrol0"],"core":["ForestTrail","patrol0"],"honey":["ForestTrail","patrol0"],
        "carapace":["Harbor","patrol0"],"fur":["Ridge","patrol0"],"bell":["Tidevault","patrol1"],
        "jade":["ForestTrail","@2"],"scale":["Tidevault","moth"],"crown":["Ridge","owl"]}[item]

func route_to(key):
    get_viewport().set_input_as_handled()
    var dest=source(key) if key else ["Main","forge"]
    var target=Book.location(dest[0],dest[1])
    Journey.pin_place=dest[0]
    Journey.pin_id=dest[1]
    Journey.checkpoint()
    supply=false
    close()
    var need=Growth.MATERIALS[key] if key else "工坊"
    field.notify(need+"    ·    "+Atlas.NAMES[dest[0]]+"    "+target[1])

func guide():
    var recipe=Smith.RECIPE[slot][tier-1]
    if tier>gear.made[slot]:
        for key in recipe:
            if hero.stock.get(key,0)<recipe[key]:
                route_to(key)
                return
    route_to("")

func input_area(i):
    return Rect2(485+i%2*341,406+59*int(i/2.),330,54)

func _input(e):
    if not visible or Travel.busy:return
    if e is InputEventKey and e.pressed and not e.echo:
        match e.keycode:
            KEY_ESCAPE,KEY_TAB,KEY_F:close()
            KEY_Z:toggle_stock()
            KEY_R:guide()
            KEY_K:
                supply=false
                close()
                field.open_hunts()
            KEY_B:
                supply=false
                close()
                field.open_desk("gear")
            KEY_1,KEY_2:change(e.keycode-KEY_1)
            KEY_LEFT,KEY_A,KEY_RIGHT,KEY_D:change(1-slot)
            KEY_UP,KEY_W:pick(slot,posmod(tier-2,5)+1)
            KEY_DOWN,KEY_S:pick(slot,tier%5+1)
            KEY_ENTER,KEY_E,KEY_SPACE,KEY_KP_ENTER:activate()
        get_viewport().set_input_as_handled()
    if not e is InputEventMouseButton or not e.pressed:return
    var p=e.position
    if e.button_index==MOUSE_BUTTON_RIGHT or EXIT.has_point(p):close()
    elif e.button_index==MOUSE_BUTTON_LEFT:
        if not supply and SUPPLY.has_point(p):toggle_stock()
        elif supply:
            for j in Growth.MATERIALS.size():
                if Rect2(80+j%2*565,137+72*int(j/2.),545,63).has_point(p):
                    route_to(Growth.MATERIALS.keys()[j])
                    return
            toggle_stock()
        elif OK.has_point(p):activate()
        else:
            if tier>gear.made[slot]:
                var recipe=Smith.RECIPE[slot][tier-1]
                for i in recipe.size():
                    if input_area(i).has_point(p):
                        route_to(recipe.keys()[i])
                        return
            for i in 2:
                if tab(i).has_point(p):change(i)
            for i in range(1,6):
                if row(i).has_point(p):pick(slot,i)
    elif e.button_index==MOUSE_BUTTON_WHEEL_DOWN:pick(slot,tier%5+1)
    elif e.button_index==MOUSE_BUTTON_WHEEL_UP:pick(slot,posmod(tier-2,5)+1)
    get_viewport().set_input_as_handled()

func gear_art(which,i,x,y,r):
    draw_texture_rect_region(ART,Rect2(x-r,y-r,2*r,2*r),Rect2(32*(which*5+i-1),0,32,32))

func ore(id,p,r=20.):
    var j=Growth.MATERIALS.keys().find(id)
    draw_texture_rect_region(MATERIALS,Rect2(p.x-r,p.y-r,2*r,2*r),Rect2(j*32,0,32,32))

func header():
    draw_rect(Rect2(0,0,1280,720),Color("070d1895"))
    cut_panel(Rect2(42,25,1196,668),INK,GOLD,19.,1.6)
    cut_panel(Rect2(50,33,1180,652),Color.TRANSPARENT,Color(RIM,.65),14.,1.)
    gear_art(0,5,101,72,26)
    text("星铁锻造工坊" if available else "旅人装备",149,82,30,LIGHT,serif)
    for k in 2:
        var bounds=tab(k)
        cut_panel(bounds,Color("51412a") if slot==k else BOOK,GOLD if slot==k else RIM)
        keycap(str(k+1),bounds.position.x+29,72)
        text(Smith.TYPES[k],bounds.position.x+58,80,20,LIGHT,serif)
    text("Lv. %d"%hero.rank,846,79,21,TEAL,num)
    text("%d  林币"%kit.coins,1081,80,19,GOLD,ui,2)
    keycap("Esc",1157,72,LIGHT,50)
    rule(77,1202,113)

func list_view():
    for i in range(1,6):
        var r=row(i)
        var p=r.position
        var c=Smith.TINT[i-1]
        var now=tier==i
        var y=r.get_center().y
        cut_panel(r,Color("463728") if now else BOOK,GOLD if now else Color("445358"))
        if now:rhomb(Vector2(74,y),6,LIGHT)
        gear_art(slot,i,117,y,31)
        text(Smith.NAMES[slot][i-1],158,y-3,21,c,serif)
        text(Smith.RANKS[i-1]+"    /    "+Smith.RARITY[i-1],159,y+21,15,ASH)
        var ready=gear.issue(slot,i,kit,hero.stock)==""
        var tag="装备中" if i==gear.worn[slot] else ("已拥有" if i<=gear.made[slot] else ("可打造" if ready else "未打造"))
        text(tag,417,y+6,15,TEAL if i==gear.worn[slot] else (GOLD if ready else ASH),ui,2)
    cut_panel(SUPPLY,Color("1a3538"),RIM,8.)
    keycap("Z",109,570)
    text("查看素材与产地",154,577,18,LIGHT)

func bench():
    var current=hero.sheet()
    var preview=hero.sheet(slot,tier)
    var c=Smith.TINT[tier-1]
    cut_panel(Rect2(458,137,744,455),BOOK,Color(RIM,.67),12.)
    var p=Vector2(568,256)
    for j in 8:draw_circle(p,36+j*8,Color(c,.027))
    draw_arc(p,77.,0,TAU,60,c,1.3,true)
    draw_arc(p,83.,0,TAU,60,Color(c,.35),1.1,true)
    for i in 8:rhomb(p+Vector2.from_angle(i*PI/4.)*83,3.+2.*int(i%2==0),c)
    gear_art(slot,tier,p.x,p.y,69)
    if hot>0. and Score.motion:
        for j in 22:
            var q=Vector2.from_angle(j*TAU/22.)
            var f=1.-minf(1.,hot/1.24)
            rhomb(p+q*(45+f*(54+j%3*8)),maxf(1,4*(1.-f)),Color(c,1.-f))
    text(Smith.RARITY[tier-1]+"  ·  "+Smith.NAMES[slot][tier-1],682,186,26,c,serif)
    text(Smith.NOTE[slot][tier-1],682,218,17,PAPER)
    rule(682,1163,236,Color(RIM,.64))
    for j in 6:
        var id=Growth.ATTR[j]
        var x=683+(j%2)*248
        var y=269+34*int(j/2.)
        var delta=preview[id]-current[id]
        var ink=TEAL if delta>0 else (RED if delta<0 else ASH)
        text(Growth.LABELS[j],x,y,17,PAPER)
        text(str(current[id]),x+100,y,18,ASH,num,2)
        text("→",x+119,y,16,ink)
        text(str(preview[id]),x+182,y,19,ink,num,2)
        if delta:text("%+d"%delta,x+195,y,15,ink,num)
    rule(487,1170,360,Color(RIM,.75))
    var recipe=Smith.RECIPE[slot][tier-1]
    var price=Smith.PRICE[slot][tier-1]
    var owned=tier<=gear.made[slot]
    text("锻造所需" if not owned else "旅人构筑",490,393,18,GOLD,serif)
    if owned:
        text("已解锁   ·   随时更换",1166,393,16,TEAL,ui,2)
        for i in 2:
            var x=523+i*348
            gear_art(i,gear.worn[i],x,434,24)
            text(Smith.NAMES[i][gear.worn[i]-1],x+42,441,19,Smith.TINT[gear.worn[i]-1],serif)
            var charm=kit.slots[i]
            text("饰品 %d   "%(i+1)+(kit.GEAR[charm][0] if charm!="" else "空"),x-20,491,17,ASH)
    else:
        text("点击素材追踪产地",862,393,15,ASH,ui,1)
        text("%d 林币"%price,1167,392,17,GOLD if kit.coins>=price else RED,ui,2)
        for j in recipe.size():
            var key=recipe.keys()[j]
            var x=508+j%2*341
            var y=431+59*int(j/2.)
            var n=hero.stock.get(key,0)
            ore(key,Vector2(x,y))
            text(Growth.MATERIALS[key],x+32,y-1,17,PAPER)
            text("%d / %d"%[n,recipe[key]],x+270,y-1,17,TEAL if n>=recipe[key] else RED,num,2)
            text(Smith.SOURCE[key],x+32,y+21,15,ASH)
    var issue=gear.issue(slot,tier,kit,hero.stock)
    var allowed=available and issue==""
    var button="锻造并装备" if allowed else ("需要前往工坊" if not available else issue)
    if owned:
        allowed=gear.worn[slot]!=tier
        button="换上此装备" if allowed else "当前装备"
    cut_panel(OK,Color("60462a") if allowed else INK,GOLD if allowed else FAINT,8)
    keycap("E",862,565,GOLD if allowed else ASH)
    text(button,1023,573,18,LIGHT if allowed else ASH,ui,1)
    text(feedback if feedback else "提灯 Lv.%d    ·    已点亮 %d 颗星"%[kit.light,hero.nodes.size()],485,571,16,TEAL if feedback else ASH)

func stock_view():
    for j in Growth.MATERIALS.size():
        var key=Growth.MATERIALS.keys()[j]
        var x=80+j%2*565
        var y=165+72*int(j/2.)
        cut_panel(Rect2(x,y-28,545,63),BOOK,Color(RIM,.67),8)
        ore(key,Vector2(x+38,y+2),25)
        text(Growth.MATERIALS[key],x+81,y+10,19,PAPER,serif)
        text("× %d"%hero.stock.get(key,0),x+264,y+10,18,GOLD,num,2)
        text(Smith.SOURCE[key],x+300,y+9,16,ASH)
    text("点击素材追踪产地    ·    Z 返回配方",922,536,18,LIGHT,ui,1)

func _draw():
    header()
    if supply:stock_view()
    else:
        list_view()
        bench()
    rule(77,1204,618)
    text("← →  部位     ↑ ↓  选择     E  确认     R  追踪缺料或工坊     K  猎记     B  饰品     F  收起",82,657,16,GOLD)
    var place="森荫镇南河桥头或琥珀集市可锻造"
    if available:place="更换装备不消耗素材，已打造的装备永久保留"
    text(place,1191,657,16,ASH,ui,2)
