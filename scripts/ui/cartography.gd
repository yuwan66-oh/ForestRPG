extends "res://scripts/ui/ink.gd"
## The journal and the quick map share a scale, drawing order, and coordinate transform.
const Book=preload("res://scripts/overland/survey.gd")
const Atlas=preload("res://scripts/overland/atlas.gd")
const MAPS={"Main":preload("res://assets/ui/frontier/Main.png"),
    "ForestTrail":preload("res://assets/ui/frontier/ForestTrail.png"),
    "Windward":preload("res://assets/ui/frontier/Windward.png"),
    "Tidevault":preload("res://assets/ui/frontier/Tidevault.png"),
    "Harbor":preload("res://assets/ui/seven/Harbor.png"),"Ridge":preload("res://assets/ui/seven/Ridge.png")}
const SCALE={"Main":3.31,"ForestTrail":3.76,"Windward":3.04,"Tidevault":3.38,"Harbor":3.17,"Ridge":3.04}
const DOT={"box":Color("ffc15e"),"harvest":Color("a2ef99"),"shard":Color("fff3a8"),"rune":Color("8bf5ff"),"light":Color("ff9861"),"elite":Color("e5a7ff"),"camp":Color("ffab62"),"echo":Color("a3d3ff"),"craft":Color("ffc47b"),"scope":Color("ffc37c"),"way":Color("66f2dd"),
    "room":Color("fab377"),"vista":Color("ffd482"),"bell":Color("92f3ff"),"mural":Color("c396ff"),"veil":Color("ffb658"),"owl":Color("ffabe2")}
var field
var inside:Rect2
var area=""
var ratio=1.

func project(pos:Vector3)->Vector2:
    return (inside.get_center()+Vector2(pos.x,pos.z)*SCALE[area]*ratio).round()
func pin(p:Vector2,kind:String,cleared:bool,r=10.):
    var c=Color("84bcb0") if cleared else DOT[kind]
    draw_circle(p,r+1,Color("07171f"))
    if cleared:
        draw_circle(p,r,c,false,1.25,true)
        line([p+Vector2(-.51,0)*r,p+Vector2(-.16,.38)*r,p+Vector2(.53,-.46)*r],c,2.)
        return
    match kind:
        "box","veil":
            var rect=Rect2(p.x-r*.66,p.y-r*.44,r*1.32,r*.91)
            draw_rect(rect,c,false,1.55)
            stroke(p+Vector2(-r*.6,-1),p+Vector2(r*.6,-1),c,1.25)
            rhomb(p,2,c)
        "harvest":
            var q=p+Vector2(0,.42*r)
            for s in [-1,1]:
                stroke(q,p+Vector2(.52*r*s,-.24*r),c,1.7)
                rhomb(p+Vector2(.42*r*s,-.28*r),2.25,c)
            stroke(q,p-Vector2(0,.72*r),c,1.66)
        "light","camp":
            draw_colored_polygon(PackedVector2Array([p+Vector2(-.52*r,.49*r),p+Vector2(-.42*r,-.26*r),p+Vector2(-.18*r,.05*r),p-Vector2(0,.79*r),p+Vector2(.54*r,.21*r),p+Vector2(.36*r,.48*r)]),c)
            stroke(p-Vector2(.6*r,-.69*r),p+Vector2(.6*r,.69*r),c,1.25)
        "way":
            stroke(p-Vector2(0,r*.7),p+Vector2(0,r*.7),c,1.94)
            stroke(p-Vector2(.56*r,.34*r),p+Vector2(.62*r,-.34*r),c,3.)
            stroke(p-Vector2(.56*r,-.12*r),p+Vector2(.54*r,.12*r),c,2.)
        "shard":
            rhomb(p,r*.72,c)
            rhomb(p,r*.36,INK)
        "elite","owl":
            for s in [-1,1]:
                draw_colored_polygon(PackedVector2Array([p,p+Vector2(s*.76*r,-r*.59),p+Vector2(s*.5*r,r*.46)]),c)
            rhomb(p+Vector2(0,3),3,c)
        _:
            draw_circle(p,r*.57,c,false,1.25,true)
            rhomb(p,r*.28,c)
func sticker(label:String,at:Vector2,col=LIGHT):
    var w=ui.get_string_size(label,HORIZONTAL_ALIGNMENT_LEFT,-1,14).x+14
    var r=Rect2(clampf(at.x-w*.5,inside.position.x+4,inside.end.x-w-4),clampf(at.y-12,inside.position.y+6,inside.end.y-27),w,22)
    cut_panel(r,Color("081723c7"),Color(RIM,.62),5,.86)
    text(label,r.get_center().x,r.position.y+16,14,col,ui,1,1)

func fishing_spot():
    var spots=preload("res://scripts/seven/ledger.gd").SPOTS
    if not area in spots:return
    var p=project(spots[area][0])
    draw_circle(p,10.,INK)
    draw_circle(p,10.,TEAL,false,1.3,true)
    draw_circle(p+Vector2(-2.,0.),4.,TEAL)
    draw_circle(p+Vector2(-3.,-1.),1.,INK)
    draw_colored_polygon(PackedVector2Array([p,p+Vector2(6.,-4.),p+Vector2(6.,4.)]),TEAL)
    sticker("冰钓" if area=="Ridge" else "钓鱼",p+Vector2(35.,0),TEAL)

func places():
    fishing_spot()
    for link in Atlas.LINKS[area]:
        var q=project(Vector3(link[1],0,link[2]))
        var dir=-1 if link[1]<0 else 1
        var label=Atlas.NAMES[link[3]]
        if link.size()>6:sticker(("↑ " if link[2]<0 else "↓ ")+label,q+Vector2(48,0))
        else:sticker(("‹ "+label) if dir<0 else (label+" ›"),q+Vector2(42*dir,0))
    if area=="Harbor":
        sticker("市集",project(Vector3(0,0,-10.6)))
        sticker("守灯屋",project(Vector3(-19.,0,-18.61)))
        sticker("灯塔",project(Vector3(10.,0,24.5)))
    if area=="Ridge":
        sticker("驿站",project(Vector3(-12.8,0,15.7)))
        sticker("古钟塔",project(Vector3(-6.7,0,-26.68)))
    if area=="Main":
        sticker("↑ 荧光林道",project(Vector3(0,0,-13.6)))
        sticker("旅店",project(Vector3(-11.,0,-9.5)),PAPER)
        sticker("工坊",project(Vector3(10.3,0,-10.4)),PAPER)
    if area=="ForestTrail":
        sticker("↑ 古树遗迹",project(Vector3(0,0,-16.9)))
        sticker("↓ 森荫镇",project(Vector3(0,0,19.8)))
    var p=inside.position+Vector2(31,35)
    draw_arc(p,14,0.,TAU,24,RIM,1.,true)
    draw_colored_polygon(PackedVector2Array([p-Vector2(0,21),p+Vector2(7,10),p+Vector2(0,5),p+Vector2(-7,10)]),GOLD)
    text("北",p.x,p.y+39,14,LIGHT,serif,1)

func plot(region:String,r:Rect2,selected="",compact=false):
    area=region
    inside=r
    ratio=r.size.x/352.
    var rad=7.0 if compact else 10.
    draw_texture_rect(MAPS[area],inside,false)
    draw_rect(inside,Color(RIM,.74),false,1.5)
    if not compact:places()
    for id in Book.SITE[area]:
        var row=Book.SITE[area][id]
        if compact and not Book.found(id) and row[0] in ["echo","harvest"]:continue
        pin(project(row[2]),row[0],Book.found(id),rad)
    pin(project(Atlas.STATIONS[area]),"way",false,rad)
    if selected!="" or Journey.pin_place==area:
        var id=selected if selected!="" else Journey.pin_id
        var info=Book.location(area,id)
        if not info.is_empty():
            var q=project(info[2])
            var size=rad+5.+sin(clock*3.)
            rhomb(q,size+3.,INK,true)
            rhomb(q,size+3.,LIGHT,true)
            draw_circle(q,rad+2.,GOLD,false,1.4,true)
    if Atlas.home(field.place)==region:
        var pos=field.player.position
        if field.place=="HearthInn":pos=Vector3(-9,0,-5)
        if field.place=="Bakehouse":pos=Vector3(8,0,-6)
        if field.place=="Watchroom":pos=Vector3(-19,0,-14)
        if field.place=="SnowInn":pos=Vector3(-7,0,15.7)
        var you=project(pos)
        draw_circle(you,rad+1,Color("312517"))
        draw_circle(you,rad+1,LIGHT,false,1.44,true)
        draw_circle(you,rad*.64,Color("fff7d9"))
        draw_circle(you,rad+4.+1.4*sin(clock*3.1),Color(LIGHT,.66),false,1.18,true)
