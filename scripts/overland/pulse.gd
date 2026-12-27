extends Node3D
## Movement, cooldown, effect and puzzle state use the same physics clock.
## Neither time on the bridge nor an enemy's stun elapses in a menu.
const Atlas=preload("res://scripts/overland/atlas.gd")
const Survey=preload("res://scripts/overland/survey.gd")
const Floors=preload("res://scripts/overland/surfaces.gd")
const BRIDGES={
    "Main":[Vector3(-10,.46,15.67),Vector3(-10,.53,18.38)],
    "ForestTrail":[Vector3(-13,.53,4.57),Vector3(-13,.44,7.42)],
    "Windward":[Vector3(-4,.57,-5.63),Vector3(-4,.47,-8.37)],
    "Tidevault":[Vector3(-13,.41,2.53),Vector3(-13,.77,0),Vector3(-13,.43,-2.53)],
    "Harbor":[Vector3(26,.51,11.08),Vector3(26,.87,14.1),Vector3(26,.47,17.25)],
    "Ridge":[Vector3(34,.84,-15.9),Vector3(34,1.73,-18.95),Vector3(34,2.55,-22.03)]
}
const INTERVAL=3.2
const DURATION=9.
const KEY_RECT=Rect2(261,659,139,39)
const CODES=["toll_w","toll_e","toll_n"]
var f
var place:String
var land
var actor
var cooldown:=0.
var remaining:=0.
var time:=0.
var age:=1.
var radius:=7.4
var interval:=INTERVAL
var slabs=[]
var markers=[]
var artifacts=[]
var frozen_gate
var ring:MeshInstance3D
var lamp:OmniLight3D
var sparks:MultiMeshInstance3D
var activations:=0
var chest
var sentinel:Sprite3D
var chest_body
var displaced:=false
var save_on_landing:=false

func setup(field):
    refresh()
    name="LanternWave"
    f=field
    place=f.place
    actor=f.player
    land=f.world.frontier
    f.actors.add_child(self)
    ring=MeshInstance3D.new()
    ring.mesh=QuadMesh.new()
    ring.mesh.size=Vector2.ONE*2.
    ring.material_override=ShaderMaterial.new()
    ring.material_override.shader=preload("res://scripts/overland/pulse.gdshader")
    ring.rotation_degrees.x=-90.
    ring.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
    add_child(ring)
    lamp=land.illum(Vector3.ZERO,"ffd661",0.,7.43)
    sparks=MultiMeshInstance3D.new()
    var shard=land.asset("six_ember").instantiate()
    var batch=MultiMesh.new()
    batch.mesh=shard.find_children("*","MeshInstance3D",true,false)[0].mesh
    shard.free()
    batch.transform_format=MultiMesh.TRANSFORM_3D
    batch.instance_count=52
    sparks.multimesh=batch
    sparks.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
    add_child(sparks)
    ring.hide()
    sparks.hide()
    for at in BRIDGES[place]:
        var tile=land.asset("seven_starstep").instantiate()
        tile.position=at
        add_child(tile)
        tile.hide()
        var body=Floors.pad(self,"StarStep",at.x,at.z,at.y,2.66,2.38,"slate",.247)
        body.set_meta("safe",false)
        body.collision_layer=0
        var marker=hint(at+Vector3.UP*.11)
        slabs.append([tile,body,marker,tile.find_children("*","MeshInstance3D",true,false)[0]])
    if place=="Ridge":
        if not Journey.has("melt"):
            frozen_gate=land.art("seal",-22.,-13.32,2.02)
            f.world.obstacle(frozen_gate,Vector3(4.83,3.61,1.28),Vector3(0,1.805,0))
            land.silhouette(frozen_gate,Vector3(0,1.7,0),Vector3(5.01,3.67,1.83))
        for id in CODES:
            if Journey.has(id):strike(id,false)
        if Journey.has("toll_n"):summit()
    if place in Atlas.SEASONS:
        for id in Survey.SITE[place]:
            var info=Survey.SITE[place][id]
            if info[0] not in ["veil","mural"]:continue
            var hint_node=hint(info[2]+Vector3.UP*.81)
            artifacts.append([id,info,hint_node])
            if Journey.has("shown_"+id) or Journey.has(id):
                unveil(id,info,hint_node,false)

func hint(pos):
    var mote=land.prop("ember",pos.x,pos.z,pos.y,0.,.129)
    markers.append([mote,pos])
    return mote

func unveil(id,info,marker,animate):
    marker.hide()
    Journey.mark("shown_"+id)
    var pos:Vector3=info[2]
    var obj
    if info[0]=="veil":
        f.chest(id,pos)
        chest=f.objects[id].node
        chest_body=chest.find_children("*","StaticBody3D",true,false)[0]
        if f.here().distance_to(pos)<1.24:
            displaced=true
            chest_body.collision_layer=0
        if Journey.has(id):chest.open(false)
        obj=chest
    else:
        obj=land.art("relief_owl" if place=="Ridge" else "relief_sail",pos.x,pos.z)
        # An apparition. It can be read from both sides, and never pushes the hero.
        land.silhouette(obj,Vector3(0,1.21,0),Vector3(3.37,2.46,.72))
        f.record(id,pos,"阅读壁画",2.21,2.65,obj)
    if animate:
        obj.position.y-=.52
        obj.create_tween().tween_property(obj,"position:y",pos.y,.43).set_trans(Tween.TRANS_SINE)
    land.illum(pos+Vector3(0,1.52,.64),"ffa64a",2.1,3.87)

func strike(id:String,play:=true):
    var d=Survey.SITE.Ridge[id]
    var point=d[2]
    Journey.mark(id)
    var obj=land.prop("ember",point.x,point.z+.21,point.y+2.81,0.,.36)
    markers.append([obj,obj.position])
    var l=land.illum(point+Vector3(0,2.12,.34),"ffc55c",.91,3.38)
    if play:
        l.light_energy=1.94
        l.create_tween().tween_property(l,"light_energy",.91,1.12)
        Score.cue("seven_"+id,-4.)
        f.notify(d[1]+"    ·    古钟  %d / 3"%Survey.count(CODES))
    if id=="toll_n":
        land.clock_face.set_meta("midnight",true)
        if play:summit()

func summit():
    var pos=Survey.SITE.Ridge.owl[2]
    land.illum(pos+Vector3.UP*.68,"66dbff",2.36,5.25)
    var r=land.prop("rune",pos.x,pos.z,pos.y+.013,0.,1.11)
    r.scale.y=.1
    sentinel=Sprite3D.new()
    sentinel.name="FrostCrown"
    preload("res://scripts/battle/owl.gd").feathers(sentinel,.0094)
    sentinel.position=pos+Vector3(-1.91,1.87,-.43)
    sentinel.modulate=Color(1.09,1.15,1.24)
    add_child(sentinel)
    f.record("owl",pos,"再战霜冠古鸮" if Journey.has("owl") else "挑战霜冠古鸮",1.94,2.63)

func interact(id)->bool:
    if id=="owl":
        if not Journey.has("toll_n") or f.here().y<5.61:return true
        f.mode="travel"
        f.lock(true)
        Journey.checkpoint()
        Journey.encounter="owl"
        Journey.ambush=false
        Journey.respawn=Vector3(.04,5.76,-22.87)
        Score.cue("seven_owl",-4.)
        Travel.change(Travel.ARENA)
        return true
    if id not in ["sun_wall","winter_wall","drowned"]:return false
    var data=Survey.SITE[place][id]
    if id=="drowned":
        if Journey.has(id):return true
        chest.open()
        var taken=Journey.add("dew",2)
        var paid=Journey.kit.award(54,4)
        var detail=["星露草已满。","收下一株星露草。",""][taken]
        Score.cue("find",-5.)
        f.talk(id,data[1],["沉底的木匣里，星露草还裹着一层薄薄的金纸。"+detail+"还找到 %d 枚林币与 %d 点星辉。"%[paid.coins,paid.stars]],.49,"dew")
    elif id=="sun_wall":
        f.talk(id,data[1],["古画里的守灯人并没有等来船。他把一盏灯折成三片，铺在东栈桥的尽头。从此连走路的人也能渡水。"],.5,"song")
    else:
        f.talk(id,data[1],["画中的古鸮拢着两只翅膀，护住一颗停摆的心。两翼的钟声汇入主钟，冰封的时光才会继续。","西塔有一堵薄冰墙，提灯的辉光能融化它。先走上两侧钟台，最后到最高处按 G。"],.51,"lamp")
    Journey.mark(id)
    Journey.checkpoint()
    return true

func reaches(p:Vector3,reach:=0.)->bool:
    return f.here().distance_squared_to(p)<=pow(reach if reach>0 else radius,2)

func bridge_near()->bool:
    for part in slabs:
        if reaches(part[0].position,radius-2.24):return true
    return false

func keep_bridge(on:bool):
    for part in slabs:
        part[0].visible=on
        part[1].collision_layer=2 if on else 0
        part[2].visible=not on
        part[3].transparency=0.

func awaken_stones():
    remaining=DURATION
    keep_bridge(true)
    Score.cue("seven_glass",-11.,.84)

func light_wind():
    for id in Survey.FIRE:
        var at=Survey.SITE.Windward[id][2]
        if not Journey.has(id) and reaches(at):
            Journey.mark(id)
            var quests=f.extras
            quests.illuminate(id,at,true)
            quests.apply_labels()
            var count=Survey.count(Survey.FIRE)
            if count==3:quests.open_pass(true)
            f.notify("提灯共鸣    ·    "+Survey.SITE.Windward[id][1]+"    %d / 3"%count)

func ring_bells():
    if frozen_gate and not Journey.has("melt") and reaches(frozen_gate.position):
        Journey.mark("melt")
        frozen_gate.find_children("*","StaticBody3D",true,false)[0].collision_layer=0
        var t=frozen_gate.create_tween()
        t.tween_property(frozen_gate,"position:y",-2.5,.61).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_IN)
        t.tween_callback(frozen_gate.hide)
        Score.cue("seven_glass",-5.)
        f.notify("寒冰消融    ·    登上高台，再用 G 让西钟鸣响")
    for id in CODES:
        var at=Survey.SITE.Ridge[id][2]
        if Journey.has(id) or not reaches(at,3.28):continue
        if not actor.is_on_floor() or f.here().y<at.y-.08:
            f.notify("登上铜钟所在的高台，再释放脉冲")
            continue
        if id=="toll_n" and not (Journey.has("toll_w") and Journey.has("toll_e")):
            f.notify("主钟沉默    ·    先让冰湖北岸的东西双钟鸣响")
            continue
        strike(id)

func refresh():
    var talent=Journey.Growth.Stars.RADIUS in Journey.hero.nodes
    radius=(9.4 if Journey.kit.wears("prism") else 7.4)+(2. if talent else 0.)
    interval=INTERVAL-(.8 if Journey.kit.wears("prism") else 0.)-(.6 if Journey.kit.light==4 else 0.)-(.6 if talent else 0.)
    cooldown=minf(interval,cooldown)

func activate():
    refresh()
    if cooldown>0 or f.mode!="free" or actor.recovering or Travel.busy or not actor.is_physics_processing():return
    cooldown=interval
    age=0.
    activations+=1
    ring.position=f.here()+Vector3.UP*(.28 if actor.airborne else .15)
    ring.scale=Vector3.ONE*radius
    ring.material_override.set_shader_parameter("age",0.)
    ring.material_override.set_shader_parameter("intensity",(.68 if place=="Ridge" else 1.)*(1. if Score.motion else .66))
    ring.show()
    lamp.position=ring.position+Vector3.UP*1.2
    sparks.position=ring.position
    sparks.show()
    Score.cue("seven_pulse",-6.)
    if bridge_near():awaken_stones()
    if f.festival:f.festival.pulse()
    if f.post and f.post.sites:f.post.sites.pulse()
    if f.joined:f.world.continent.passes.pulse(f)
    if place=="Windward":light_wind()
    elif place=="Ridge":ring_bells()
    for slot in artifacts:
        if not slot[2].visible or not reaches(slot[1][2]):continue
        unveil(slot[0],slot[1],slot[2],true)
        f.notify("显形    ·    "+slot[1][1])
    for roamer in f.roamers+[f.sentinel]:
        if roamer.visible and reaches(roamer.position):
            roamer.daze()
            f.notify("震慑   ·   "+roamer.data.name+("    4 秒内按 E 挑战，开场 +1 BP" if roamer.sentinel else "    4 秒内触碰，开场 +1 BP"))
    if f.patrol and reaches(f.patrol.position):
        f.patrol.daze()
        f.notify("敌人短暂眩晕    ·    触碰偷袭，开场额外获得 1 BP")
    if actor.airborne:save_on_landing=true
    else:Journey.checkpoint()

func affordance()->String:
    if remaining>0. and bridge_near():return "星阶   %.1f 秒    ·    再按 G 可续时"%remaining
    if bridge_near():return "G   照亮星阶    ·    Shift + 空格   跳跃"
    for thing in artifacts:
        if thing[2].visible and reaches(thing[1][2]):return "附近有微光    ·    G   显形"
    if place=="Windward":
        for id in Survey.FIRE:
            if not Journey.has(id) and reaches(Survey.SITE.Windward[id][2]):return "G   隔空点灯"
    if place=="Ridge":
        if not Journey.has("melt") and frozen_gate and reaches(frozen_gate.position):return "G   融化薄冰"
        for id in CODES:
            if not Journey.has(id) and reaches(Survey.SITE.Ridge[id][2],3.3):return "在高台上按 G 敲响古钟"
    for roamer in f.roamers+[f.sentinel]:
        if roamer.visible and roamer.dazed<=0 and reaches(roamer.position) and not f.bells.active:return "G   震慑精英    ·    E  偷袭" if roamer.sentinel else "G   震慑敌人    ·    触碰偷袭"
    if f.patrol and reaches(f.patrol.position) and f.patrol.dazed<=0:return "G   震慑敌人    ·    触碰偷袭"
    return ""

func hud():
    var ready_color=f.GOLD if cooldown<=0. else f.ASH
    f.cut_panel(KEY_RECT,Color("09151adb"),Color(ready_color,.7),6.)
    f.keycap("G",284,678,ready_color,27)
    if cooldown<=0.:
        f.text("提灯脉冲",311,684,16,f.PAPER)
    else:
        f.text("脉冲   %.1f"%cooldown,311,681,15,ready_color)
        f.bar(Rect2(311,688,75,3),1.-cooldown/interval,f.GOLD)

func _physics_process(dt):
    if Travel.busy or f.mode not in ["free","asleep"]:return
    if save_on_landing and actor.can_act():
        Journey.checkpoint()
        save_on_landing=false
    cooldown=maxf(0.,cooldown-dt)
    if remaining>0.:
        remaining=maxf(0.,remaining-dt)
        if remaining<=0.:
            keep_bridge(false)
        elif remaining<2.25:
            for part in slabs:part[3].transparency=.22+.21*cos(19.*remaining)
    if displaced and f.here().distance_to(chest.position)>1.32:
        displaced=false
        chest_body.collision_layer=1

func _process(dt):
    time+=dt
    if sentinel:
        sentinel.frame=int(time*8)%8
        sentinel.position.y=7.66+.093*sin(3.*time)
    for entry in markers:
        var node=entry[0]
        if not node.visible:continue
        node.position.y=entry[1].y+.149*sin(time*2.13+entry[1].z)
        node.rotation.y=time*1.65
    if age>=1.:return
    age=minf(1.,age+dt/.92)
    ring.material_override.set_shader_parameter("age",age)
    lamp.light_energy=sin(age*PI)*(.74 if place=="Ridge" else 3.42)*(1. if Score.motion else .52)
    var r=radius*(1.-pow(1.-age,2.23))
    for j in sparks.multimesh.instance_count:
        var a=j*2.4
        var at=Vector3(sin(a)*r*(.93+.067*sin(j)),.07+sin(age*PI)*(.8+.58*cos(j)),cos(a)*r)
        var basis3=Basis(Vector3.UP,a+age*6).scaled(Vector3.ONE*(.111+.042*cos(a))*sin(age*PI))
        sparks.multimesh.set_instance_transform(j,Transform3D(basis3,at))
    if age>=1.:
        ring.hide()
        sparks.hide()
        lamp.light_energy=0.
