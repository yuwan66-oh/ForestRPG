extends Node3D
## Shared mail props live on the seamless terrain. They never own or freeze
## the player. Durable secret paths are rebuilt before a saved arrival.
const Roads=preload("res://scripts/post/roads.gd")
const Folk=preload("res://scripts/folk.gd")
const Surfaces=preload("res://scripts/overland/surfaces.gd")
const GATES={"ten_lyre":"grove","ten_kite":"mooring","ten_lens":"hollow"}
const PAD=[Vector3(-29,.88,21.16),Vector3(-30.27,1.76,18.51),Vector3(-28.63,2.64,16.),Vector3(-28.6,3.52,13.2)]
const SOOT=["ten_soot0","ten_soot1","ten_soot2"]
const NOTES=["煤球从面包袋里探出头，一根红线还挂在胡子上。它往镇南桥的木栅栏跑了。",
    "铃铛挂在篱笆上。猫呢？朝旅店西边追去，红线的尽头好像有只旧邮袋。",
    "猫爪缠着线，一针一针拨弄袋口。它在补那根断了十年的带子。回去告诉小桃吧。"]
var f
var m:
    get:return Journey.letters
var letters:={}
var subjects:={}
var bells:=[]
var chimes:=[]
var midnight=[]
var floats=[]
var hidden:=""
var gate
var light
var ended:=false
var t:=0.
var passenger
var partner:=0
var trail:=[]
var path_length:=0.
var doorway
var volume
var box_light
var loan:=0.

func model(id,at,scale_by=1.,yaw=0.):
    var n=f.world.module("ten_"+id).instantiate()
    add_child(n)
    n.position=at
    n.scale=Vector3.ONE*scale_by
    n.rotation_degrees.y=yaw
    return n

func veil(n:Node3D,size:Vector3,y:float):
    f.world.frontier.silhouette(n,Vector3(0,y,0),size)

func base(id:String):
    return Roads.DEST[id][2]

func lantern(at:Vector3,tint:String,power:float,radius:float):
    return f.world.frontier.illum(at,tint,power,radius)

func setup(field):
    f=field
    name="OldMailRoad"
    f.actors.add_child(self)
    var i=f.Atlas.OUTDOORS.find(f.place)*2
    for j in [i,i+1]:
        var id="ten_mail%d"%j
        var where=base(id)
        if m.has("mail%d"%j):continue
        var paper=model("letter",where+Vector3.UP*.8,.92,-14. if j%2==0 else 17.)
        var l=lantern(where+Vector3.UP*.95,"ffbe5d",.7,1.98)
        f.record(id,where,"拾起信笺",1.92,2.24,paper)
        letters[id]=[j,paper,l]
    if f.place=="Main":
        var portal=base("ten_folio")
        var gatepost=model("doorway",portal)
        f.world.obstacle(gatepost,Vector3(.93,2.61,0),Vector3(0,1.31,0),true)
        veil(gatepost,Vector3(2.12,3.54,1.53),1.77)
        f.record("ten_folio",portal,"翻开旧书",2.32,3.61,gatepost)
        doorway=lantern(portal+Vector3(0,2.02,.41),"8edcff",1.48,3.2)
        volume=model("leaf",portal+Vector3.UP*1.14,.83)
        var box=model("post",Vector3(-4.26,0,4.09),.88,12)
        f.world.obstacle(box,Vector3(.37,1.7,0),Vector3(0,.85,0),true)
        veil(box,Vector3(1.15,1.98,1.06),1.)
        box_light=lantern(box.position+Vector3.UP*1.74,"ff9951",.89,2.48)
        for id in SOOT:
            var cat=Folk.new().configure("ten_cat")
            add_child(cat)
            cat.position=base(id)
            cat.visible=false
            f.record(id,base(id),"跟上煤球",1.92,1.33,cat)
            subjects[id]=cat
        refresh_cats()
        if m.has("end"):celebrate()
    if f.place=="Ridge":
        var roost=model("beacon",base("ten_wing"))
        veil(roost,Vector3(3.46,3.46,1.7),1.74)
        f.world.obstacle(roost,Vector3(.75,2.,0),Vector3(0,1.,0),true)
        f.record("ten_wing",roost.position,"夜航灯台",2.64,3.24,roost)
        light=lantern(roost.position+Vector3.UP*1.57,"94eaff",1.6,4.1)
        for s in [-1.,1.]:
            for j in 3:
                var spire=model("spire",roost.position+Vector3(s*(2.72+1.54*j),0.,-1.8+j*1.31),1.22-j*.23)
                veil(spire,Vector3(.91,3.14,.91),1.46)
                f.world.obstacle(spire,Vector3(.38,2.21,0),Vector3(0,1.1,0),true)
    for id in GATES:
        if Roads.zone(id)==f.place:make_secret(id)
    refresh()

func refresh_cats():
    for id in subjects:subjects[id].visible=available(id)

func celebrate():
    if ended:return
    ended=true
    var public_end=m.has("public")
    var n=11 if public_end else 3
    for i in n:
        var a=TAU*i/n
        var center=Vector3(0,0,.08) if public_end else Vector3(-4.26,0,4.09)
        var roost=center+Vector3(sin(a)*(3.71 if public_end else 1.27),2.48+.63*sin(3.*a),cos(a)*(3.18 if public_end else .93))
        var bird=model("crane",roost,.67,rad_to_deg(a))
        midnight.append([bird,roost,a])
    box_light.light_energy=2.1

func make_secret(id):
    hidden=id
    var p=base(id)
    if id=="ten_lyre":
        gate=model("grove",p)
        for i in 3:
            var q=p+Vector3((i-1)*1.29,.41+i*.14,0)
            var unit=model("bell",q,1.19-.082*i)
            bells.append(unit)
            chimes.append(lantern(q+Vector3.UP,"ffe39a",.35,1.97))
        for sign_x in [-1,1]:
            f.world.obstacle(gate,Vector3(.32,2.95,0),Vector3(2.52*sign_x,1.46,0),true)
        veil(gate,Vector3(6.31,3.37,.8),1.7)
        f.record(id,p,"听一场雨",2.45,3.87,gate)
    if id=="ten_kite":
        gate=model("moor",p)
        f.world.obstacle(gate,Vector3(.51,1.85,0),Vector3(0,.92,0),true)
        veil(gate,Vector3(1.63,2.,1.25),1.)
        f.record(id,p,"云笺渡",2.09,2.21,gate)
        if m.has("mooring"):raise_boats()
    if id=="ten_lens":
        gate=model("mirror",p)
        f.world.obstacle(gate,Vector3(.83,1.2,0),Vector3(0,.6,0),true)
        veil(gate,Vector3(2.62,3.,1.81),1.5)
        f.record(id,p,"转动潜月镜",2.63,3.13,gate)
        for i in 5:
            var a=PI*(i-2)*.295
            var ob=model("spire",p+Vector3(sin(a)*3.99,0,-cos(a)*3.06),.85+.29*cos(a))
            veil(ob,Vector3(1.,3.2,1.),1.56)
            f.world.obstacle(ob,Vector3(.36,2.25,0),Vector3(0,1.125,0),true)
    light=lantern(p+Vector3.UP*1.65,"9ffbfa" if id=="ten_lens" else "ffbd5e",.48,4.45)

func raise_boats():
    if not floats.is_empty():return
    for i in PAD.size():
        var p=PAD[i]
        var sled=model("sled",p)
        sled.scale.z=1.28
        # Stable physical deck at the exact height of the planks. The kite
        # and lanterns move independently, so the landing shadow never drifts.
        Surfaces.pad(self,"MailDeck"+str(i),p.x,p.z,p.y,2.10,1.91,"timber",.59)
        veil(sled,Vector3(2.3,.7,1.56),-.33)
        floats.append(lantern(p+Vector3(0,-.22,.51),"ffc473",1.12,2.29))
    var kite=model("kite",PAD.back()+Vector3.UP*1.28,1.04)
    kite.visible=not m.has("flight")
    f.record("ten_tail",PAD.back(),"取下尾穗",1.81,2.14,kite)

func available(id)->bool:
    if id in letters:
        var j=letters[id][0]
        return not m.has("mail%d"%j) and m.has("seen%d"%j)
    if id in GATES:return m.has(GATES[id])
    if id=="ten_tail":return not m.has("flight") and absf(f.here().y-base(id).y)<.28
    if id in SOOT:return m.has("start0") and SOOT.find(id)==m.count("soot",3)
    return true

func pulse():
    if Journey.quick:return
    f.post.band.hear()
    if doorway and not m.has("library") and f.pulse.reaches(base("ten_folio")) and m.count("mail",12)>=3:
        m.grant(Journey,"library",77,25,{},1)
        f.notify("发现秘境    ·    无址书库     E   翻开旧书")
        Score.cue("ten_dawn",-7.)
    for id in letters:
        var j=letters[id][0]
        if f.pulse.reaches(base(id)) and m.grant(Journey,"seen%d"%j):
            f.notify("显影    ·    "+Roads.subject(id)+"    ·    靠近按 E 拾取")
            Score.cue("find",-8.,1.18)
    if gate and f.pulse.reaches(gate.position) and m.grant(Journey,GATES[hidden]):
        if hidden=="ten_kite":raise_boats()
        f.notify("发现秘境    ·    "+Roads.subject(hidden)+"    ·    "+("向北跳上邮船" if hidden=="ten_kite" else "近前按 E"))
        Score.cue("find",-6.)
        loan=1.
    refresh()

func hint()->String:
    var tune=f.post.band.hint()
    if tune!="":return tune
    if doorway and not m.has("library") and f.pulse.reaches(doorway.position-Vector3.UP*2.):
        return "G   让三封信照亮书页" if m.count("mail",12)>=3 else "旧书的锁    ·    漂流信笺 %d / 3"%m.count("mail",12)
    if gate and not available(hidden) and f.pulse.reaches(gate.position):return "旧邮路  ·  G   唤醒"+Roads.subject(hidden)
    for id in letters:
        var j=letters[id][0]
        if not m.has("seen%d"%j) and f.pulse.reaches(base(id)):return "封蜡在发光  ·  G   显影漂流信笺"
    return ""

func refresh():
    refresh_cats()
    for id in letters:
        var a=letters[id]
        var seen=m.has("seen%d"%a[0])
        a[1].visible=not m.has("mail%d"%a[0])
        a[1].scale=Vector3.ONE*(.9 if seen else .48)
        a[2].visible=a[1].visible
    if doorway:f.objects.ten_folio.label="进入无址书库" if m.has("library") else "翻开旧书"
    if gate:
        for n in bells:n.visible=available(hidden)
        for l in chimes:l.visible=available(hidden)
    if f.objects.has("ten_tail"):f.objects.ten_tail.node.visible=not m.has("flight")
    if box_light and m.has("end"):celebrate()

func _process(delta):
    if not is_instance_valid(f):return
    t+=delta
    var local=f.here()
    if is_instance_valid(passenger) and f.mode=="asleep":passenger.hide()
    if f.mode!="asleep":
        follow(local,delta)
        if box_light and m.has("end") and not ended:celebrate()
    if local.length_squared()>7000.:return
    if volume:
        volume.position.y=1.12+(.66+.13*sin(t*1.97) if m.has("library") else .0)
        doorway.light_energy=2.24+.39*sin(3.2*t) if m.has("library") else .67
    for id in letters:
        var a=letters[id]
        if not a[1].visible:continue
        var wave=t*2.6+a[0]
        var seen=m.has("seen%d"%a[0])
        a[1].position.y=(1.41 if seen else .69)+sin(wave)*.09
        a[1].rotation.z=sin(wave*.52)*.17
        a[2].light_energy=(1.37 if seen else .83)+.36*cos(wave)
    for r in midnight:
        r[0].position=r[1]+Vector3(.21*sin(t+r[2]),.31*sin(t*1.51+r[2]),.11*cos(t*.7+r[2]))
        r[0].rotation.z=.15*sin(t*1.84+r[2])
    if gate:
        loan=maxf(0.,loan-delta)
        var awakened=available(hidden)
        light.light_energy=(1.86 if awakened else .57)+sin(t*2.)*.34+loan*2.
        for i in bells.size():
            var power=f.post.puzzle.glow(i) if f.mode=="chamber" else 0.
            bells[i].rotation.z=.054*sin(t*2.6+i*2.)+power*.19*cos(t*13.)
            chimes[i].light_energy=.49+power*3.3
    elif light:light.light_energy=(2.36 if m.has("bell") else .78)+sin(t*1.91)*.49
    for j in floats.size():floats[j].light_energy=.86+.38*sin(3.*t+2*j)
    if f.objects.has("ten_tail"):
        var kite=f.objects.ten_tail.node
        kite.position.y=PAD.back().y+1.24+.16*sin(t*2.3)
        kite.rotation.z=.26*cos(t*1.5)

func follow(p:Vector3,delta:float):
    if partner!=m.companion:
        if is_instance_valid(passenger):
            passenger.hide()
            passenger.queue_free()
        partner=m.companion
        passenger=null
        trail.clear()
        path_length=0.
        if partner==1:
            passenger=Folk.new().configure("ten_cat")
            add_child(passenger)
        elif partner==2:passenger=model("kite",p,.81)
        elif partner==3:
            passenger=Sprite3D.new()
            passenger.texture=preload("res://assets/characters/folk/ten_little.png")
            passenger.hframes=8
            passenger.pixel_size=.03125
            passenger.billboard=BaseMaterial3D.BILLBOARD_ENABLED
            passenger.texture_filter=BaseMaterial3D.TEXTURE_FILTER_NEAREST
            passenger.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
            passenger.shaded=false
            add_child(passenger)
    if not passenger:return
    if not passenger.visible or trail.is_empty() or trail.back().distance_to(p)>3.5:
        trail=[p]
        path_length=0.
        passenger.position=p+Vector3(.73,0,.53)
        passenger.show()
    var step=p.distance_to(trail.back())
    if step>.055:
        path_length+=step
        trail.append(p)
    var delay=1.31 if partner==1 else 1.92
    while trail.size()>2 and path_length>delay+trail[0].distance_to(trail[1]):
        path_length-=trail[0].distance_to(trail[1])
        trail.pop_front()
    var target=trail[0]
    if trail.size()>1 and path_length>delay:target=target.move_toward(trail[1],path_length-delay)
    if partner==1:
        if path_length<.79:return
        # Step to the left of the trail on broad, flat stretches. On ledges
        # the companion retraces the traveller's own jump arc instead.
        if absf(p.x-target.x)<.91 and absf(p.y-target.y)<.15 and not f.player.airborne:
            var aside=to_global(target+Vector3.LEFT*(1.05-absf(p.x-target.x)))
            var ray=PhysicsRayQueryParameters3D.create(aside+Vector3.UP,aside-Vector3.UP*.21,3,[f.player.get_rid()])
            var hit=get_world_3d().direct_space_state.intersect_ray(ray)
            if hit and absf(hit.position.y-aside.y)<.08 and hit.collider.collision_layer==2:target=to_local(hit.position)
        if absf(target.x-passenger.position.x)>.035:passenger.flip_h=target.x>passenger.position.x
        var moving=target.distance_to(passenger.position)>.08
        target.y+=absf(sin(t*14.))*.114 if moving else 0.
        passenger.position=passenger.position.lerp(target,1.-exp(-delta*16.))
        passenger.shadow.visible=absf(target.y-p.y)<.1 and not f.player.airborne
    elif partner==3:
        var idle=path_length<.2 or p.distance_to(target)<.55
        var bob=.19*sin(t*2.1) if Score.motion else 0.
        var flank=-1.
        if f.nearby in Roads.PEOPLE and f.objects[f.nearby].pos.x<=p.x:flank=1.
        var offset=Vector3((1.36 if idle else .36)*flank,1.78+bob,-.14)
        target+=offset
        passenger.frame=int(t*(8.5 if Score.motion else 3.))%8
        if absf(target.x-passenger.position.x)>.17:passenger.flip_h=target.x<passenger.position.x
        passenger.position=passenger.position.lerp(target,1.-exp(-6.*delta))
        passenger.rotation.z=.085*cos(t*1.8) if Score.motion else 0.
    else:
        passenger.position=passenger.position.lerp(target+Vector3(.71,2.24+.28*cos(t*2.1),.03),1.-exp(-7.*delta))
        passenger.rotation.z=.32*sin(t*2.31)
        passenger.rotation.y=.42*cos(t*.83)
