extends "res://scripts/ui/ink.gd"
## A hunting table separate from the sixty landmarks. A marker targets the
## centre of a patrol's home range, not the monster's moving sprite.
const Guide=preload("res://scripts/seven/bestiary.gd")
const Atlas=preload("res://scripts/overland/atlas.gd")
const Book=preload("res://scripts/overland/survey.gd")
const Ledger=preload("res://scripts/growth/progression.gd")
const MATERIALS=preload("res://assets/ui/eight/materials.png")
const EXIT=Rect2(1116,55,75,37)
const KEYS=["patrol0","patrol1","watch","ore_0","ore_1","forge"]
const REGIONS=["Main","ForestTrail","Windward","Harbor","Tidevault","Ridge"]
var field
var region:=""
var cursor:=0
var tab:=0
var skins=[]

func _ready():
    super()
    field=get_parent()
    hide()

func enter():
    show()
    field.lock(true)
    field.mode="hunts"
    field.cam.scenic=false
    mouse_filter=MOUSE_FILTER_STOP
    var area=Atlas.home(field.place)
    swap(REGIONS.find(area))
    var current=KEYS.find(Journey.pin_id)
    cursor=current if current>=0 and region==Journey.pin_place else 2
    Score.cue("page",-7.)

func close():
    hide()
    mouse_filter=MOUSE_FILTER_IGNORE
    field.mode="free"
    field.lock(false)
    Score.cue("return",-8.)

func swap(i):
    tab=posmod(i,6)
    region=REGIONS[tab]
    skins.clear()
    for k in 3:
        var kind=Guide.WATCH[region].kind if k==2 else Guide.ROUTES[region][k][0]
        skins.append(load(Guide.skin(region,kind,k==2)))

func slot(i):
    return Rect2(88+(i%3)*374,174 if i<3 else 554,356,362 if i<3 else 52)

func header(i):
    return Rect2(88+i*187,111,169,43)

func active(i):
    return Journey.pin_place==("Main" if i==5 else region) and Journey.pin_id==KEYS[i]

func select():
    if active(cursor):
        Journey.pin_place=""
        Journey.pin_id=""
        field.notify("已取消标记")
    else:
        Journey.pin_place="Main" if cursor==5 else region
        Journey.pin_id=KEYS[cursor]
        var target=Book.location(Journey.pin_place,Journey.pin_id)
        field.notify("追踪    ·    "+Atlas.NAMES[Journey.pin_place]+"    "+target[1])
    Journey.checkpoint()
    close()

func _input(e):
    if not visible or Travel.busy:return
    if e is InputEventKey and e.pressed and not e.echo:
        get_viewport().set_input_as_handled()
        match e.keycode:
            KEY_K,KEY_TAB,KEY_ESCAPE:close()
            KEY_Q:swap(tab-1)
            KEY_R:swap(tab+1)
            KEY_LEFT,KEY_A:cursor=cursor-cursor%3+posmod(cursor-1,3)
            KEY_RIGHT,KEY_D:cursor=cursor-cursor%3+(cursor+1)%3
            KEY_UP,KEY_W,KEY_DOWN,KEY_S:cursor=(cursor+3)%6
            KEY_E,KEY_ENTER,KEY_KP_ENTER,KEY_SPACE:select()
            _:
                if e.keycode>=KEY_1 and e.keycode<=KEY_6:swap(e.keycode-KEY_1)
                else:return
        if visible:Score.cue("letter",-9.)
    elif e is InputEventMouseButton and e.pressed:
        get_viewport().set_input_as_handled()
        if e.button_index==MOUSE_BUTTON_RIGHT:close()
        if e.button_index!=MOUSE_BUTTON_LEFT:return
        if EXIT.has_point(e.position):close()
        for i in 6:
            if header(i).has_point(e.position):
                swap(i)
                Score.cue("letter",-9.)
                return
            if slot(i).has_point(e.position):
                cursor=i
                select()
                return
    elif e is InputEventMouseMotion:
        for i in 6:
            if i!=cursor and slot(i).has_point(e.position):
                cursor=i
                Score.cue("letter",-13.)
                break

func _process(dt):
    if visible:tick(dt)

func tablet(i):
    var elite=i==2
    var area=Guide.GRADE[region]
    var route=Guide.WATCH[region] if elite else Guide.ROUTES[region][i]
    var species=route.kind if elite else route[0]
    var info=route if elite else Guide.SPECIES[species]
    var rank=Guide.RANKS[region][i]
    var tint=Color(info.tint)
    var r=slot(i)
    var x=r.get_center().x
    var c=Guide.threat(rank,Journey.hero.rank)
    var hp=Guide.health(region,species,elite)
    cut_panel(r,Color("173038") if i==cursor else BOOK,GOLD if i==cursor else Color(tint,.46),12.,2. if i==cursor else 1.)
    cut_panel(Rect2(x-157,193,77,31),INK,c,5)
    text("Lv. %d"%rank,x-119,215,18,c,num,1)
    var kind="守望精英" if elite else "巡游兽"
    text(kind,x+151,215,17,GOLD if elite else ASH,serif,2)
    var center=Vector2(x,267)
    for ring in 3:
        draw_circle(center,71.-ring*13,Color(tint,.04))
    draw_circle(center,74.,Color(tint,.45),false,1.15,true)
    var pix=128 if elite else 96
    var size=158 if elite else 128
    draw_texture_rect_region(skins[i],Rect2(center-Vector2.ONE*size*.5,Vector2.ONE*size),Rect2(int(clock*6)%6*pix,0,pix,pix))
    text(info.name,x,369,23,LIGHT,serif,1)
    var xp=Guide.BOUNTY[area] if elite else Guide.EXP[area]
    var coins=Guide.COINS[area] if elite else info.gold
    text("%d HP    ·    %d EXP    ·    %d 林币"%[hp,xp,coins],x,396,16,ASH,ui,1)
    rule(x-147,x+147,411,Color(RIM,.6))
    var key="prism" if elite else Ledger.FAMILY[species]
    var index=Ledger.MATERIALS.keys().find(key)
    draw_texture_rect_region(MATERIALS,Rect2(x-146,418,39,39),Rect2(32*index,0,32,32))
    var entries=[Ledger.MATERIALS[key]]
    for k in [Ledger.FAMILY[species],Ledger.AREA[region]]:
        if not Ledger.MATERIALS[k] in entries:entries.append(Ledger.MATERIALS[k])
    text(" · ".join(entries),x-100,443,15,PAPER)
    var killed=Journey.hero.sentinels.get(region,0)
    var id=region+"_"+("watch" if elite else species)
    var left=ceili(Journey.sleep_until.get(id,0.)-Journey.clock)
    var hint=("首胜辉晶 ×2   ·   靠近按 E 挑战" if killed==0 else "战胜 %d 次   ·   每 3 回合重击"%killed) if elite else "触碰迎战    ·    G 偷袭额外 +1 BP"
    if left>0:hint="归来还需 %d 秒    ·    路标 U 引怪铃"%left
    text(hint,x,472,15,ASH,ui,1)
    var label="取消追踪" if active(i) else "追踪位置"
    cut_panel(Rect2(x-151,485,302,35),Color("634626") if i==cursor else INK,GOLD if i==cursor else Color(RIM,.58),6.)
    text(label,x,509,17,TEAL if active(i) else LIGHT,ui,1)

func _draw():
    draw_rect(Rect2(0,0,1280,720),Color("09131c94"))
    cut_panel(Rect2(52,32,1176,656),INK,GOLD,18)
    cut_panel(Rect2(60,40,1160,640),Color.TRANSPARENT,Color(RIM,.64),14,1.)
    lantern(Vector2(112,75),.82)
    text("六境猎记",151,85,29,LIGHT,serif)
    text("建议  "+Guide.band(region),324,82,18,GOLD)
    text("旅人 Lv.%d      守望精英  %d / 6     "%[Journey.hero.rank,Journey.hero.sentinels.size()],1094,82,18,PAPER,ui,2)
    keycap("Esc",1154,74,ASH,61)
    for i in 6:
        var b=header(i)
        var hot=i==tab
        cut_panel(b,Color("543b24") if hot else BOOK,GOLD if hot else Color("415358"),7.)
        text(str(i+1),b.position.x+18,140,18,TEAL if hot else ASH,num)
        text(Atlas.NAMES[REGIONS[i]],b.get_center().x+12,140,18,LIGHT if hot else ASH,serif,1)
        if i<3:
            tablet(i)
            continue
        var a=slot(i)
        cut_panel(a,Color("594127") if cursor==i else BOOK,GOLD if cursor==i else Color(RIM,.64),8.)
        var where="Main" if i==5 else region
        var title=Book.location(where,KEYS[i])[1]
        if i<5:title+="  ·  "+["一","二"][i-3]
        var state="取消" if active(i) else "追踪"
        text(title,a.position.x+24,587,18,LIGHT)
        text(state,a.end.x-23,587,16,TEAL if active(i) else ASH,ui,2)
    rule(90,1190,621)
    text("Q / R  翻页     方向键  选择     E  追踪     K  收起",92,657,16,GOLD)
    text("基础奖励   ·   路标或篝火旁按 U 刷新本区敌人",1188,657,16,ASH,ui,2)
