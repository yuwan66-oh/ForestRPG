extends Control
## A common drawing vocabulary for the 1280 x 720 field and title overlays.
const GOLD=Color("e8c684")
const LIGHT=Color("ffebbe")
const RIM=Color("8a764e")
const PAPER=Color("fff4dd")
const ASH=Color("aec2c6")
const TEAL=Color("83e3c6")
const FAINT=Color("657782")
const RED=Color("ff967b")
const INK=Color("09161df7")
const BOOK=Color("11242c")
const ICONS={
    "bread":preload("res://assets/ui/bread.png"),"dew":preload("res://assets/ui/dew.png"),
    "wind":preload("res://assets/ui/wind.png"),"ember":preload("res://assets/ui/ember.png"),
    "lamp":preload("res://assets/ui/lamp.png"),"song":preload("res://assets/ui/song.png")
}
const FOUR=[Color("72deb3"),Color("ffb277"),Color("9edaff"),Color("e3aeff")]
static var shared_faces=[]
var serif=SystemFont.new()
var brush=SystemFont.new()
var ui=SystemFont.new()
var num=SystemFont.new()
var clock:=0.
var text_bounds=[]

func _ready():
    texture_filter=CanvasItem.TEXTURE_FILTER_NEAREST
    set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
    # One face cache for all district HUDs: switching fields must not resolve
    # four new Chinese fallback families in the middle of a physics frame.
    mouse_filter=MOUSE_FILTER_IGNORE
    if shared_faces:
        ui=shared_faces[0]
        serif=shared_faces[1]
        brush=shared_faces[2]
        num=shared_faces[3]
        return
    ui.font_names=PackedStringArray(["Microsoft YaHei UI","Microsoft YaHei","Noto Sans CJK SC","SimHei"])
    serif.font_names=PackedStringArray(["STZhongsong","SimSun","Noto Serif CJK SC"])
    brush.font_names=PackedStringArray(["STKaiti","KaiTi","STZhongsong","SimSun","Noto Serif CJK SC"])
    num.font_names=PackedStringArray(["Georgia","Cambria","Times New Roman"])
    shared_faces=[ui,serif,brush,num]

func tick(delta):
    clock+=delta
    queue_redraw()

func text(s:String,x,y,sz:int,c:Color=PAPER,f:Font=null,align=0,edge=3):
    if not f:f=ui
    var width=f.get_string_size(s,HORIZONTAL_ALIGNMENT_LEFT,-1,sz).x
    var pos=Vector2(round(x-align*.5*width),round(y))
    if edge>0:draw_string_outline(f,pos,s,HORIZONTAL_ALIGNMENT_LEFT,-1,sz,edge,Color(.015,.027,.045,c.a*.62))
    draw_string(f,pos,s,HORIZONTAL_ALIGNMENT_LEFT,-1,sz,c)
    return width

func cut_panel(r:Rect2,fill:Color=INK,rim:Color=RIM,k=9.,w=1.3):
    var a=r.position
    var b=r.end
    var pts=PackedVector2Array([Vector2(a.x+k,a.y),Vector2(b.x-k,a.y),Vector2(b.x,a.y+k),
        Vector2(b.x,b.y-k),Vector2(b.x-k,b.y),Vector2(a.x+k,b.y),
        Vector2(a.x,b.y-k),Vector2(a.x,a.y+k),Vector2(a.x+k,a.y)])
    if fill.a>0:draw_colored_polygon(pts,fill)
    if rim.a>0:draw_polyline(pts,rim,w,true)

func rhomb(p:Vector2,r,c:Color=GOLD,open:=false):
    var d=Vector2(r,0)
    var u=Vector2(0,r)
    var v=PackedVector2Array([p-u,p+d,p+u,p-d,p-u])
    if open:draw_polyline(v,c,1.3,true)
    else:draw_colored_polygon(v,c)

func stroke(a:Vector2,b:Vector2,c:Color=GOLD,w=1.3):
    draw_line(a,b,c,w,true)

func line(pts:Array,c=GOLD,w=1.6):
    draw_polyline(PackedVector2Array(pts),c,w,true)

func rule(x1,x2,y,c:Color=RIM):
    stroke(Vector2(x1,y),Vector2(x2,y),c,.93)
    for x in [x1,x2]:rhomb(Vector2(x,y),2.8,c)

func keycap(key:String,x,y,c:Color=LIGHT,w=28.):
    cut_panel(Rect2(x-w*.5,y-13,w,26),Color("13262d"),Color(c,.64),4)
    text(key,x,y+5,14,c,num,1,1)

func branch(at:Vector2,side:int,len_scale=1.,color=GOLD):
    draw_set_transform(at,0,Vector2(len_scale*side,len_scale))
    var p=Vector2(0,0)
    for j in 7:
        var tangent=Vector2.from_angle(-.06-j*.154)
        var q=p+tangent*13
        stroke(p,q,color,1.5)
        var up=tangent.rotated(-1.09)
        var down=tangent.rotated(.79)
        for v in [up,down]:
            var start=p+tangent*6
            var end=start+v*(13-j*.52)+tangent*3
            draw_colored_polygon(PackedVector2Array([start,start.lerp(end,.49)+v.orthogonal()*2.7,end,start.lerp(end,.53)-v.orthogonal()*2.1]),color)
        p=q
    rhomb(p,3,color)
    draw_set_transform(Vector2.ZERO)

func lantern(p:Vector2,k:float,color:Color=GOLD):
    draw_set_transform(p,0,Vector2.ONE*k)
    draw_arc(Vector2(0,-22),7,PI*.89,2.12*PI,16,color,1.9,true)
    line([Vector2(-17,-10),Vector2(-4,-20),Vector2(4,-20),Vector2(17,-10),Vector2(-17,-10)],color,2)
    for side in [-1,1]:
        line([Vector2(side*12,-9),Vector2(side*10,14),Vector2(side*13,19),Vector2(0,19)],color,2)
        stroke(Vector2(0,14),Vector2(side*10,14),color,1.45)
    rhomb(Vector2(0,3),6.,LIGHT)
    rhomb(Vector2(0,25),2.3,color)
    draw_set_transform(Vector2.ZERO)

func spinner(p:Vector2,c=GOLD):
    var j=sin(clock*3.6)*2
    rhomb(p,5.,c)
    rhomb(p,9.+j*.35,Color(c,.76),true)
    stroke(p-Vector2(17+j,0),p-Vector2(10,0),c,1.4)

func bar(r:Rect2,ratio:float,c:Color):
    draw_rect(r.grow(1),Color("020a0f"))
    draw_rect(r,Color("34444c"))
    r.size.x*=clampf(ratio,0,1)
    draw_rect(r,c.darkened(.2))
    draw_rect(Rect2(r.position,r.size*Vector2(1,.25)),c)

func knob(p:Vector2,c:Color,side):
    line([p+Vector2(-4*side,-6),p+Vector2(2*side,0),p+Vector2(-4*side,6)],c,1.65)
