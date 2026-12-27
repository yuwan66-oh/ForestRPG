extends "res://scripts/ui/ink.gd"
## All pages sample the same chart, including the pocket map in the pack.
## One coordinate transform also drives hit testing, tracking and zoom.
const Book=preload("res://scripts/overland/survey.gd")
const Atlas=preload("res://scripts/overland/atlas.gd")
const Geo=preload("res://scripts/overworld/geography.gd")
const Roads=preload("res://scripts/overworld/passes.gd")
const PAPER_MAP=preload("res://assets/ui/nine/mainland.png")
const PAPER_METRES=Rect2(-56,-123,288,236)
const MID=Vector2(.5,.5)
const DOORS={"Archive":preload("res://scripts/post/roads.gd").DEST.ten_folio[2],"HearthInn":Vector3(-9,0,-5),"Bakehouse":Vector3(8,0,-6),"Watchroom":Vector3(-19,0,-14),"SnowInn":Vector3(-7,0,15.7)}
const DOT={"box":Color("ffc15e"),"harvest":Color("a2ef99"),"shard":Color("fff3a8"),"rune":Color("8bf5ff"),"light":Color("ff9861"),"elite":Color("e5a7ff"),"camp":Color("ffab62"),"echo":Color("a3d3ff"),"craft":Color("ffc47b"),"scope":Color("ffc37c"),"way":Color("66f2dd"),
    "room":Color("fab377"),"vista":Color("ffd482"),"bell":Color("92f3ff"),"mural":Color("c396ff"),"veil":Color("ffb658"),"owl":Color("ffabe2")}
var field
var inside:Rect2
var area=""
var ratio=1.
var goal=1.
var center=MID
var target=MID
var drag_start=Vector2.INF
var dragging=false

func uv(p:Vector3)->Vector2:
    return (Vector2(p.x,p.z)-PAPER_METRES.position)/PAPER_METRES.size

func world_here()->Vector3:
    if field.place in DOORS:return Geo.location(Atlas.home(field.place),DOORS[field.place])
    return Geo.location(field.place,field.here())

func screen(p:Vector3)->Vector2:
    return inside.get_center()+(uv(p)-center)*ratio*inside.size

func project(pos:Vector3)->Vector2:
    return screen(Geo.location(area,pos))

func clamp_center(p:Vector2,scale_factor:float)->Vector2:
    var low=MID/scale_factor
    return p.clamp(low,Vector2.ONE-low)

func focus(point:Vector3,factor:float,snap=false):
    goal=factor
    target=clamp_center(uv(point),goal)
    if snap:
        center=target
        ratio=goal

func zoom_at(p:Vector2,factor:float):
    var rel=(p-inside.get_center())/inside.size
    var pivot=center+rel/ratio
    goal=clampf(goal*factor,1.,6.)
    target=clamp_center(pivot-rel/goal,goal)

func slide(dt):
    var t=1.-exp(-16.*dt) if Score.motion else 1.
    ratio=lerpf(ratio,goal,t)
    center=clamp_center(center.lerp(target,t),ratio)
    if absf(ratio-goal)<.0004:ratio=goal
    if center.distance_squared_to(target)<.00000001:center=target

func paper(r:Rect2):
    inside=r
    var src=Rect2((center-MID/ratio)*PAPER_MAP.get_size(),PAPER_MAP.get_size()/ratio)
    draw_texture_rect_region(PAPER_MAP,r,src)
    draw_rect(r,Color(RIM,.95),false,1.5)
    for i in Roads.Data.LAMPS.size():
        var p=screen(Roads.at(Roads.Data.LAMPS[i]))
        if not inside.grow(-10.).has_point(p):continue
        var lit=Roads.lit(i)
        rhomb(p,8.,INK)
        rhomb(p,5.,GOLD if lit else Color("92f6fc"),not lit)
        if lit:rhomb(p,2.5,LIGHT)

func you(radius:float):
    var p=screen(world_here())
    if not inside.grow(-radius-6.).has_point(p):return
    draw_circle(p,radius+4.,INK)
    draw_circle(p,radius+3.,LIGHT,false,1.6,true)
    draw_circle(p,radius+5.+1.4*sin(clock*3.1),Color(LIGHT,.71),false,1.18,true)
    lantern(p+Vector2(0,.5),radius/18.,Color("ffcf6f"))

func cursor(at:Vector2,rad:float):
    if not inside.grow(-rad-7.).has_point(at):return
    rhomb(at,rad+5.,INK,true)
    rhomb(at,rad+5.,LIGHT,true)
    draw_circle(at,rad+sin(clock*3.),GOLD,false,1.55,true)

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
    if not inside.grow(-13.).has_point(p):return
    draw_circle(p,10.,INK)
    draw_circle(p,10.,TEAL,false,1.3,true)
    draw_circle(p+Vector2(-2.,0.),4.,TEAL)
    draw_circle(p+Vector2(-3.,-1.),1.,INK)
    draw_colored_polygon(PackedVector2Array([p,p+Vector2(6.,-4.),p+Vector2(6.,4.)]),TEAL)
    sticker("冰钓" if area=="Ridge" else "钓鱼",p+Vector2(35.,0),TEAL)

func plot(region:String,r:Rect2,selected="",compact=false):
    area=region
    if compact:focus(world_here(),2.82,true)
    paper(r)
    var rad=6.0 if compact else (7. if ratio<1.75 else 10.)
    if not compact:fishing_spot()
    for id in Book.SITE[area]:
        var row=Book.SITE[area][id]
        if compact and not Book.found(id) and row[0] in ["echo","harvest"]:continue
        var pt=project(row[2])
        if inside.grow(-rad-2.).has_point(pt):pin(pt,row[0],Book.found(id),rad)
    var station=project(Atlas.STATIONS[area])
    if inside.grow(-rad-2.).has_point(station):pin(station,"way",false,rad)
    if selected!="" or Journey.pin_place==area:
        var id=selected if selected!="" else Journey.pin_id
        var info=Book.location(area,id)
        if not info.is_empty():cursor(project(info[2]),rad+4.)
    you(rad)
