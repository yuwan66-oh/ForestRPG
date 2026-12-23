extends Node2D
## Celestial dial anchored to the lantern. Rings and tapered blade strokes
## project with the moving camera and are drawn below the letterbox and type.
const GOLD=Color("ffcc61")
const LIGHT=Color("fff4c9")
const HOT=Color("ff8532")
var cam:Camera3D
var pivot:Vector3
var time:=0.
var length:=0.
var strikes=[]
var radiance:=0.
var mild:=false

func invoke(camera:Camera3D,anchor:Vector3):
    cam=camera
    pivot=anchor
    mild=not Score.motion
    time=0.
    length=1.72

func cut(at:Vector3,index:int):
    var angle=[-.54,.74,-.31,.38,-1.2,-.69][index]
    strikes.append({"target":at,"angle":angle,"age":0.,"big":index==5})
    radiance=.27 if index==5 else .09

func _process(delta):
    var drawing=time<length or not strikes.is_empty() or radiance>0.
    time+=delta
    while not strikes.is_empty() and strikes.front().age>.56:
        strikes.pop_front()
    for s in strikes:s.age+=delta
    radiance=maxf(0.,radiance-delta*1.53)
    if drawing:queue_redraw()

func jewel(c,dir:Vector2,r:float,w:float,ink:Color):
    if w<.12 or r<.12 or ink.a<.01:return
    var x=dir*r
    var y=dir.orthogonal()*w
    draw_colored_polygon(PackedVector2Array([c-x,c+y,c+x,c-y]),ink)

func dial(at:Vector2,alpha):
    var speed=.21 if mild else 1.
    var scale=1.-.34*pow(1.-smoothstep(0.,.98,time),2)
    var spin=time*.41*speed
    draw_rect(Rect2(0,0,1280,720),Color(.045,.026,.09,.12*alpha))
    for j in 22:
        var s=(j+1)/22.
        draw_circle(at,168*s,Color(1.,.56,.095,.051*alpha*(1.-s)))
    for j in 52:
        var a=TAU*j/52+spin*.44
        var u=Vector2.from_angle(a)
        var w=9+5*cos(j*4.)
        var end=at+u*(593+200*sin(j*72.+spin*3.))
        var c=at+u*53.
        var s=u.orthogonal()*w
        draw_colored_polygon(PackedVector2Array([c,end+s,end-s]),Color(GOLD,alpha*(.038 if j%3 else .088)))
    for j in 3:
        var r=[82.,155.,171.][j]*scale
        draw_arc(at,r,0,TAU,128,Color(GOLD,.74*alpha),1.2 if j!=1 else 2.2,true)
        for i in 8:
            var angle=i*PI/4+(1. if j%2 else -1.)*spin
            draw_arc(at,r+6,angle+.09,angle+.68,16,Color(LIGHT,.67*alpha),1.2,true)
    for j in 72:
        var a=TAU*j/72+spin
        var u=Vector2.from_angle(a)
        var c=at+u*scale*164.
        if j%9==0:
            jewel(c,u,28.*scale,7,Color(GOLD,alpha))
            jewel(c,u,16.*scale,3,Color(LIGHT,alpha))
            jewel(at+u*scale*211.,u,12.,4.,Color(LIGHT,alpha))
        else:
            draw_line(c-u*3.4,c+u*3.4,Color(GOLD,alpha),2,true)
    for j in 12:
        var u=Vector2.from_angle(j*PI/6-spin)
        jewel(at+u*scale*119.,u,27 if j%3==0 else 17,4.1,Color(GOLD,alpha*.95))
    for j in 62:
        var u=Vector2.from_angle(j*2.13+spin*.31)
        var distance=fposmod(j*114.723+time*129*speed,436.)+65.
        var k=(.62+.38*sin(j+time*5.))*alpha
        jewel(at+u*distance,u,2.+j%7,2.8,Color(LIGHT,k))
    for j in 10:
        var dir=Vector2.from_angle(j*PI/5+spin*.35)
        jewel(at+dir*39,dir,73 if j%5==0 else 32,2.6,Color(GOLD,.56*alpha))
    draw_circle(at,11.,Color(LIGHT,.68*alpha))

func slash(s):
    var at=cam.unproject_position(s.target)
    var t=s.age/.56
    var k=1.-smoothstep(.13,1.,t)
    if k<.013:return
    var dir=Vector2.from_angle(s.angle)
    var reach=(464. if s.big else 308.)*(.59+.41*smoothstep(0.,.28,t))
    var width=(14. if s.big else 7.)*k
    for i in 4:
        jewel(at,dir,reach,width*(1+i*1.3),Color(HOT,k*.16))
    jewel(at,dir,reach,width*1.38,Color(GOLD,k))
    jewel(at,dir,reach*.92,width*.77,Color(LIGHT,k))
    for j in 2:
        var c=at+dir.orthogonal()*(j*2-1)*26
        jewel(c,dir,reach*.67,1.26,Color(LIGHT,.87*k))
    if s.big:
        jewel(at,dir.orthogonal(),reach*.64,width*.41,Color(LIGHT,k))
        draw_arc(at,84+t*256,0,TAU,120,Color(GOLD,k*.87),3.,true)

func _draw():
    if not cam:return
    if time<length:
        var a=smoothstep(0.,.38,time)*(1.-smoothstep(1.22,length,time))
        if a>.01:
            # A small orbit carries the seal out of the wick, keeping its
            # outer edge left of the traveller's eyes throughout the shot.
            var wick=cam.unproject_position(pivot)+Vector2(57,7)
            var u=smoothstep(0.,.45,time)
            var at=wick-Vector2(197,12)*u
            dial(at,a)
            jewel(lerp(at,wick,.59),Vector2.RIGHT,96.*u,2.5,Color(LIGHT,a*.68))
            draw_circle(wick,7.,Color(LIGHT,.75*a))
    if radiance>0:
        draw_rect(Rect2(0,0,1280,720),Color(1.,.77,.27,radiance*(.43 if mild else 1.)))
    for s in strikes:slash(s)
