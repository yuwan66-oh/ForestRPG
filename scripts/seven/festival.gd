extends Node3D
## The keeper's evening round. Lanterns are actual meshes, the reflections
## drift with lake wavelets and firework fragments have ballistic trajectories.
const KEY_RECT=Rect2(408,659,123,39)
const STOPS=[Vector3(-21.15,-.111,11.92),Vector3(3.33,-.111,14.91),Vector3(21.91,-.111,9.47)]
const LAMPS=["harbor_w","harbor_m","harbor_e"]
const NAMES=["西长桥","落日栈桥","东栈桥"]
const FOUNTAIN=124
const TRAILS=6
const COLORS=[Color("ff6430"),Color("ffc342"),Color("40e0ff"),Color("fc40b0")]
var f
var land
var env
var origin={}
var evening:=false
var shade:=0.
var time:=0.
var lights=[]
var wishes=[]
var event:Node3D
var next:=0.
var fireworks:MultiMeshInstance3D
var rays=[]
var burst:=0
var since:=8.
var rng=RandomNumberGenerator.new()

func setup(parent):
    name="Regatta"
    f=parent
    land=f.world.frontier
    f.world.add_child(self)
    var weather=(f.world.get_parent() if f.joined else f.world).get_node("WorldEnvironment")
    if not f.joined:weather.environment=weather.environment.duplicate()
    env=weather.environment
    origin={"fog":env.fog_light_color,"sun":land.keylight.light_color,"ambient":env.ambient_light_color}
    rng.seed=70752
    evening=can_light() and Journey.has("starlit")
    if evening:
        shade=1.
        install()
        blend()

func can_light()->bool:
    return Journey.has("chart_table") and Journey.has("cape")

func lifted(i):
    return Journey.has(LAMPS[i])

func toggle():
    if not f.player.can_act() or not can_light() or f.bells.active:return
    if evening and shade<1. or not evening and shade>0.:return
    evening=not evening
    if evening:
        Journey.mark("starlit")
        if not event:install()
        event.show()
        next=1.95
        f.notify("归帆灯会   ·   沿湖岸用 G 唤醒三盏莲灯" if not Journey.has("regatta") else "灯火随船归    ·    按 V 观景，P 留影")
    else:
        Journey.flags.erase("starlit")
        f.notify("晚风吹散星光，渔船又赶上了落日")
    if not f.joined:Score.play_theme("seven_lanterns" if evening else "seven_amber")
    Score.cue("seven_toll_e",-8.,.92 if evening else 1.14)
    Journey.checkpoint()

func hint()->String:
    if not evening or Journey.has("regatta"):return ""
    for i in 3:
        if not lifted(i) and f.pulse.reaches(STOPS[i]):return "G   点亮"+NAMES[i]+"的莲灯"
    return ""

func goal()->String:
    if evening:
        if Journey.has("regatta"):return "归帆灯会   ·   湖上烟花正盛"
        var n=0
        var clue=""
        for i in 3:
            if lifted(i):n+=1
            elif not clue:clue=NAMES[i]
        return "用 G 点亮"+clue+"的莲灯    %d / 3"%n
    if can_light() and not Journey.has("regatta"):return "按 N 入夜，参加归帆灯会"
    return Journey.goal("Harbor")

func hud():
    if not can_light():return
    f.cut_panel(KEY_RECT,Color("0a1720e6"),Color("e4bd7bde"),6.)
    f.keycap("N",431,678,f.LIGHT)
    f.text("看落日" if evening else "灯会",457,684,16,f.LIGHT)

func install():
    event=Node3D.new()
    add_child(event)
    for i in 3:
        var flower=model("lotus",1.15)
        flower.position=STOPS[i]
        var lantern=model("lantern",1.07)
        lantern.position=STOPS[i]+Vector3.UP*.79
        var light=land.illum(STOPS[i]+Vector3.UP*1.39,"ffab53",.1,4.1)
        lights.append([flower,lantern,light])
    for i in 46:
        var body=model("lantern",1.)
        var s=rng.randf_range(.41,.92)
        var x=-40.+i*1.77+rng.randf_range(-.47,.47)
        var z=rng.randf_range(6.78,19.21)
        if absf(x)<2.:x+=signf(x)*2.42
        if absf(x-26.)<1.9:x+=3.3
        if absf(x+18.)<2.1:x+=2.72
        wishes.append([body,Vector3(x,rng.randf_range(1.,8.3),z),s])
    var spark=BoxMesh.new()
    var mat=StandardMaterial3D.new()
    mat.roughness=1.
    mat.metallic_specular=0.
    mat.texture_filter=BaseMaterial3D.TEXTURE_FILTER_NEAREST
    mat.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED
    mat.vertex_color_use_as_albedo=true
    mat.albedo_color=Color(1.41,1.41,1.41)
    spark.material=mat
    var mult=MultiMesh.new()
    mult.transform_format=MultiMesh.TRANSFORM_3D
    mult.use_colors=true
    mult.mesh=spark
    mult.instance_count=FOUNTAIN*TRAILS
    fireworks=MultiMeshInstance3D.new()
    fireworks.multimesh=mult
    fireworks.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
    fireworks.hide()
    event.add_child(fireworks)

func model(id:String,s:float)->Node3D:
    var ob=Travel.cached("res://assets/models/seven_"+id+".glb").instantiate()
    event.add_child(ob)
    ob.scale=Vector3.ONE*s
    for m in ob.find_children("*","MeshInstance3D",true,false):
        m.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
    return ob

func pulse():
    if not evening:return
    for i in 3:
        if lifted(i) or not f.pulse.reaches(STOPS[i]):continue
        Journey.mark(LAMPS[i])
        Score.cue(["seven_toll_w","seven_toll_e","seven_toll_n"][i],-5.,1.16)
        f.notify(NAMES[i]+"    ·    莲灯亮了")
    if not Journey.has("regatta") and lifted(0) and lifted(1) and lifted(2):
        Journey.mark("regatta")
        var prize=Journey.kit.award(72,4)
        Score.cue("seven_catch",-5.)
        f.notify("归帆灯会    ·    %d 林币与 %d 星辉    ·    沿湖可观赏烟花"%[prize.coins,prize.stars])
        next=.68

func blend():
    var v=smoothstep(0.,1.,shade)
    if not f.joined:
        env.ambient_light_color=origin.ambient.lerp(Color("79a0f3"),v)
        env.ambient_light_energy=lerpf(.69,.62,v)
        env.fog_light_color=origin.fog.lerp(Color("43377c"),v)
        env.fog_density=lerpf(.0052,.0081,v)
        env.volumetric_fog_albedo=Color("ffab6a").lerp(Color("6c63e2"),v)
        land.keylight.light_color=origin.sun.lerp(Color("798ce2"),v)
        land.keylight.light_energy=lerpf(1.37,.48,v)
    land.stream.set_shader_parameter("night",v)
    for shaft in land.sky:shaft.set_shader_parameter("color",Color("ffd08e").lerp(Color("856bb8"),v))
    for b in land.birds:b.visible=v<.79
    event.visible=shade>0.

func volley():
    var hero=f.here()
    burst+=1
    since=0.
    var side=1. if burst%2 else -1.
    var step=[3.9,4.8,3.4][burst%3]
    fireworks.position=Vector3(hero.x+side*step,hero.y+1.98,hero.z-2.52)
    var cape=hero.y>4.
    if cape:fireworks.position=Vector3(hero.x+side*7.94,hero.y+1.97,hero.z-6.38)
    rays.clear()
    for i in FOUNTAIN:
        var a=i*2.39996+burst
        var second=i>=78
        var y=1.-2.*((i-78+.5)/46. if second else (i+.5)/78.)
        var w=sqrt(1.-y*y)
        var v=Vector3(w*cos(a),y,w*sin(a))*rng.randf_range(4.67,6.8)+Vector3.UP*.73
        var palette=COLORS[(burst+(1 if second else 0))%4]
        var offset=Vector3.ZERO
        if second:
            offset=Vector3(-side*(14.4 if cape else step*1.93),-.79,-.94)
            v*=.72
        if not cape:v*=.76
        var c=palette.lerp(Color("fff99f"),rng.randf_range(.0,.78)).srgb_to_linear()
        rays.append([v,rng.randf_range(1.12,1.61),c,offset,.234 if second else 0.])
    if Score.motion:Score.cue("seven_bloom",-12.,rng.randf_range(.89,1.14))
    fireworks.show()

func shower(dt):
    if evening and Journey.has("regatta") and Score.motion and f.mode=="free":
        next-=dt
        if next<=0. and f.here().z>=3.9:
            volley()
            next=rng.randf_range(2.53,4.2)
    since+=dt
    if not fireworks.visible:return
    if since>2.17 or not Score.motion:
        fireworks.hide()
        return
    var mult=fireworks.multimesh
    for i in FOUNTAIN:
        var ray=rays[i]
        for j in TRAILS:
            var index=i*TRAILS+j
            var t=maxf(0.,since-j*.048-ray[4])
            var v=ray[0]*(1.-exp(-t*1.42))*.71
            var p=v+ray[3]-Vector3.UP*(t*t*1.47)
            var k=1.-smoothstep(.51,ray[1],t)
            var size=.076*k*(1.-j*.143)*smoothstep(.0,.04,t)
            mult.set_instance_transform(index,Transform3D(Basis.IDENTITY.scaled(Vector3.ONE*maxf(.0001,size)),p))
            mult.set_instance_color(index,ray[2]*(1.-.124*j))

func _process(dt):
    if not event:return
    var was=shade
    shade=move_toward(shade,1. if evening else 0.,dt*.64)
    if was!=shade:blend()
    if shade==0.:
        for row in lights:row[2].light_energy=0.
        return
    time+=dt*(1. if Score.motion else .22)
    var wins=Vector3()
    for i in 3:
        var row=lights[i]
        var on=lifted(i)
        var bob=sin(time*2.35+i)*.061
        var size=maxf(shade,.001)
        row[0].scale=Vector3.ONE*size*1.21
        row[0].position.y=STOPS[i].y+bob
        row[0].rotation.y=time*.38+i
        row[1].visible=on
        row[1].position.y=.49+bob
        row[1].scale=Vector3.ONE*size*1.31
        row[2].light_color=Color("ff982e" if on else "98cfff")
        row[2].light_energy=shade*((5.4 if on else 2.1)+sin(time*3.+i)*.29)
        if on:wins[i]=1.
    land.stream.set_shader_parameter("boats",wins)
    for k in wishes.size():
        var row=wishes[k]
        var ob=row[0]
        var p=row[1]
        var h=fposmod(p.y+time*row[2]*.49,10.7)
        var pos=Vector3(p.x+sin(k+time*1.27)*.41,h+.51,p.z)
        var size=shade*row[2]*smoothstep(0.,1.5,h)*(1.-smoothstep(7.9,10.7,h))
        if not Journey.has("regatta") and k%2==0:size=0.
        if absf(pos.x-f.here().x)<1.42 and pos.z>f.here().z-1.:size*=.07
        ob.visible=size>.09
        if not ob.visible:continue
        ob.position=pos
        ob.scale=Vector3.ONE*size
        ob.rotation=Vector3(.14*sin(time*.7+k),time*.395+k,.14*cos(time+k))
    shower(dt)
