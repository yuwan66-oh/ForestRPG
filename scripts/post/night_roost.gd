extends RefCounted
## A compass deck high above the valley. Ring of distant pennants and moving
## paper birds with no per-frame spawning. Phase two warms the whole horizon.
const HAZE=preload("res://scripts/battle/haze.gdshader")
const SKY=preload("res://scripts/post/night_sky.gdshader")
var s
var skies=[]
var lamps=[]
var birds=[]
var time:=0.

func piece(id,at,b=1.,yaw=0.):
    var n=Travel.cached("res://assets/models/"+id+".glb").instantiate()
    s.add_child(n)
    n.position=at
    n.scale=Vector3.ONE*b
    n.rotation_degrees.y=yaw
    return n

func setup(scene):
    s=scene
    piece("ten_compass",Vector3.ZERO)
    for a in [0.,PI*.5,PI,PI*1.5]:
        var sky_card=s.sheet(s,Vector2(73,48),Vector3(0,10.,-29.).rotated(Vector3.UP,a),SKY)
        sky_card.rotation.y=a
        sky_card.material_override.set_shader_parameter("front",1. if a==0. else 0.)
        skies.append(sky_card.material_override)
    for side in [-1,1]:
        for j in 5:
            var a=(j-1)*.34
            var pos=Vector3(cos(a)*side*8.25,-.047,-sin(a)*8.25)
            var type="ten_moor" if j%2==0 else "ten_spire"
            piece(type,pos,1.33 if j==3 else .89,side*-11)
            lamps.append(s.light(pos+Vector3.UP*1.26,Color("5edff2"),2.21,4.13))
        for j in 5:
            piece("seven_ruin",Vector3(side*(5.17+j*3.78),-7.1,-15.-j%2*5.),1.37+j*.08,j*57)
        piece("nine_pennant",Vector3(5.31*side,-.032,-5.7),1.32,-side*31)
    piece("ten_beacon",Vector3(0,-.01,-7.52),1.)
    for j in 18:
        var n=piece("ten_crane" if j%3!=2 else "ten_letter",Vector3.ZERO,.42+(j%6)*.083,j*27)
        birds.append(n)
    s.shadow=s.pool(s.stag.get_parent(),Vector2(4.93,1.74))
    s.pool(s.hero.get_parent(),Vector2(1.41,.64))
    s.halo=s.sheet(s.stag.get_parent(),Vector2(8.37,7.02),Vector3(0,2.72,-.28),HAZE)
    s.light(Vector3(3.22,1.61,1.62),Color("ffbd78"),2.95,3.92)
    s.light(Vector3(0,2.3,-7.28),Color("ff9861"),3.46,4.34)
    s.dust()
    sky()

func tick(dt):
    var rate=.92 if Score.motion else .19
    time+=dt*rate
    for i in birds.size():
        var a=time*(.39 if i%3==0 else .26)+i*8.53
        var n=birds[i]
        n.position=Vector3(12.*sin(a),1.41+.58*(i%7)+.55*sin(2.26*a),-12.73+3.22*cos(a+i))
        n.rotation=Vector3(.13*cos(time+i),a,.28*sin(3.*a))
    for i in lamps.size():
        lamps[i].light_energy=1.36+.41*sin(time*1.7+i*3.)

func sky():
    s.env.ambient_light_color=Color("709ad7").lerp(Color("eb8fbc"),s.phase)
    s.env.ambient_light_energy=.54
    s.env.fog_light_color=Color("4661a2").lerp(Color("bc6a96"),s.phase)
    s.env.fog_density=.0094
    s.env.fog_light_energy=.53
    s.sun.light_color=Color("a7e3ff").lerp(Color("ffbf97"),s.phase)
    s.sun.light_energy=.59
    for mat in skies:
        mat.set_shader_parameter("dawn",s.phase)
        mat.set_shader_parameter("motion",1. if Score.motion else .18)
    for l in lamps:l.light_color=Color("5edff2").lerp(Color("ffa65e"),s.phase)
