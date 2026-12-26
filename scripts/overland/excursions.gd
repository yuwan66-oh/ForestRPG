extends Node3D
## In-world props, interactions, rune contacts and permanent changes to the landscape.
const Book=preload("res://scripts/overland/survey.gd")
const Atlas=preload("res://scripts/overland/atlas.gd")
const LABELS={"box":"打开宝箱","shard":"拾取灯芯","light":"点燃古灯","scope":"拨动星盘","elite":"聆听潮声","echo":"拾忆","harvest":"采集","craft":"进入麦香工坊"}
const ACTIVE=["scope","elite","craft","light","rune","echo"]
var field
var land
var place:String
var local={}
var kinds={}
var floating=[]
var lamps={}
var wheel=[]
var elapsed=0.
var busy_time=0.
var contact=""
var crossing=[]
var flicker=[]
var site_nodes={}
var skyfire=[]
var marker:Node3D
var shrine:Node3D
var sealed=false
var spirit
func init(ui):
    field=ui
    place=field.place
    name="Excursions"
    field.actors.add_child(self)
    if place=="Bakehouse":
        field.record("shop_exit",Vector3(0,0,4.64),"离开工坊",1.64,.89)
        field.record("bake",Vector3(0,0,-2.27),"烘焙面包",2.31,2.42)
        return
    if not place in Atlas.OUTDOORS:return
    land=field.world.frontier
    field.record("waypoint",Atlas.STATIONS[place],"路标传送",2.46,2.94)
    local=Book.SITE[place]
    for id in local:
        if id in Book.LEGACY:continue
        var desc=local[id]
        var kind=desc[0]
        if kind in Book.SPECIAL:continue
        var p:Vector3=desc[2]
        kinds[id]=kind
        var item
        var lift=1.34
        var radius=1.62
        match kind:
            "box":
                field.chest(id,p)
                if Book.found(id):field.objects[id].node.open(false)
                site_nodes[id]=field.objects[id].node
                continue
            "craft":
                radius=1.44
                lift=2.92
            "rune":
                item=make("rune",p)
                item.scale.y=.16
                if Journey.has(id):illuminate(id,p)
                continue
            "light":
                item=make("beacon",p)
                field.world.obstacle(item,Vector3(.48,1.56,0),Vector3(0,.78,0),true)
                land.silhouette(item,Vector3(0,.89,0),Vector3(1.17,1.86,1.17))
                if Journey.has(id):illuminate(id,p)
                lift=2.02
                radius=1.85
            "scope":
                item=make("orrery",p)
                field.world.obstacle(item,Vector3(.81,2.86,0),Vector3(0,1.43,0),true)
                land.silhouette(item,Vector3(0,1.7,0),Vector3(2.32,3.54,1.16))
                shrine=item
                lift=3.58
                radius=2.1
                if Book.count(Book.FIRE)==3:open_pass(false)
            "elite":
                lift=3.65 if Book.count(Book.TIDE)==3 and not Journey.has("moth") else 2.58
                radius=2.45
                marker=make("ember",p+Vector3.UP*1.48,.76)
                floating.append([marker,p.y+1.48])
                item=marker
                if Book.count(Book.TIDE)==3:open_pass(false)
            "shard","echo","harvest":
                if not Book.found(id):
                    var s=.54 if kind=="shard" else .37
                    if kind=="harvest":
                        var art={"dew":"bells","grain":"corn","apple":"poppy","bread":"sunny"}[desc[3]]
                        item=make(art,p,1.13)
                        s=.241
                    if kind=="echo":
                        item=make("rune",p,.59)
                        item.scale.y=.13
                    var charm=make("ember",p+Vector3.UP*.89,s)
                    floating.append([charm,p.y+.89])
                    site_nodes[id]=charm
                    var light=land.illum(p+Vector3.UP*.92,"ffe791" if kind!="echo" else "94ffdf",1.32,2.45)
                    lamps[id]=light
                    lift=1.57
                    radius=1.37
                elif kind=="echo":
                    item=make("rune",p,.59)
                    item.scale.y=.13
                else:continue
        field.record(id,p,LABELS.get(kind,"查看"),radius,lift,item)
    if place=="Main" and (Journey.has("orrery") or Journey.has("moth")):
        festival()
    apply_labels()

func make(id:String,at:Vector3,s=1.):
    var obj=land.prop(id,at.x,at.z,at.y,0.,s)
    return obj

func handles(id)->bool:
    return id in ["shop_exit","bake","waypoint"] or kinds.has(id)

func available(id)->bool:
    return not kinds.has(id) or kinds[id] in ACTIVE or not Book.found(id)

func near_station()->bool:
    if not place in Atlas.OUTDOORS or field.player.airborne or field.player.recovering:return false
    if field.player.position.distance_to(Atlas.STATIONS[place])<2.52:return true
    if place=="ForestTrail" and field.player.position.distance_to(Vector3(3,0,-4))<2.46:return true
    return place=="Windward" and Journey.has("orrery") and field.player.position.distance_to(local.orrery[2])<2.32

func apply_labels():
    for key in kinds:
        if not field.objects.has(key):continue
        if Book.found(key):
            if kinds[key]=="light":field.objects[key].label="查看灯火"
            if kinds[key]=="echo":field.objects[key].label="重读拾忆"
            if kinds[key]=="elite":field.objects[key].label="聆听余响"
        elif kinds[key]=="elite" and Book.count(Book.TIDE)==3:
            field.objects[key].label="挑战月潮羽蛾"
    if field.objects.has("bake") and Journey.has("baked"):field.objects.bake.label="烤炉休整"

func illuminate(id,pos:Vector3,anim=false):
    var flame=kinds[id]=="light"
    if lamps.has(id):return
    var p:Vector3=pos+Vector3.UP*(1.89 if flame else .37)
    var l=land.illum(p,"ffa335" if flame else "51ffe3",3.1,5.41)
    lamps[id]=l
    if flame:
        var fire=field.world.place("flame",p.x,p.z,0,.91)
        fire.position.y=pos.y+1.5
        flicker.append([fire,l])
    else:
        var w=make("ember",p+Vector3.UP*.24,.36)
        floating.append([w,p.y+.24])
    if anim:
        l.light_energy=8.
        l.create_tween().tween_property(l,"light_energy",3.1,.86)

func open_pass(animated):
    if sealed:return
    sealed=true
    if place=="Tidevault":
        if marker:marker.hide()
        for i in range(3):
            var z=(i-1)*3.01
            var k=make("moss_stone",Vector3(0,-.005,z),1.71)
            var crest=make("rune",Vector3(0,.001,z))
            crest.scale.y=.108
            crossing.append(k)
            if animated:
                var t=create_tween()
                k.position.y=-.81
                crest.position.y=-.8
                t.tween_interval(i*.16)
                t.tween_property(k,"position:y",-.005,.51).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
                t.parallel().tween_property(crest,"position:y",.001,.51)
            land.illum(Vector3(0,1.,z),"65dbff",2.65,4.83)
        call_deferred("stone_walk")
        var at=local.moth[2]
        land.illum(at+Vector3.UP*2.18,"d697ff",4.02,6.04)
        if not Journey.has("moth"):
            summon(at)
    if place=="Windward":
        var at=local.orrery[2]
        land.illum(at+Vector3.UP*2.14,"ffe598",4.45,5.61)
        for i in 5:
            var pos=at+Vector3.UP*2.22
            var w=make("ember",pos,.229)
            wheel.append([w,i*TAU/5.,pos])
        if animated:
            for i in 3:
                var at_lamp=local[Book.FIRE[i]][2]
                land.illum(at_lamp+Vector3.UP*3.1,"ffd345",2.,5.72)
    if animated:Score.cue("rest",-4.,1.09)
    apply_labels()

func stone_walk():
    # Fuse the three new discs into a safe walkway. No seams through the river.
    for i in range(3):
        land.Floors.pad(land,"TideBridge",0,(i-1)*3.01,0.,3.32,3.32,"slate",1.,true)

func summon(at:Vector3):
    spirit=Sprite3D.new()
    spirit.name="Luna"
    preload("res://scripts/battle/moth.gd").dress(spirit,.0211)
    spirit.position=at+Vector3.UP*1.97
    add_child(spirit)
    if field.objects.has("moth"):field.objects["moth"].h=3.65

func festival():
    for i in 12:
        var a=TAU*i/12
        var pos=Vector3(1.61*cos(a),1.91+.158*cos(3*a),1.61*sin(a))
        var star=make("ember",pos,.191)
        skyfire.append([star,pos,a])
    for p in [Vector3(2.,2.,.3),Vector3(-2.,2.,.3)]:
        land.illum(p,"ffbe58",1.11,3.)

func interact(id):
    if id=="waypoint":
        field.open_atlas(true)
        return
    if id in ["baked","shop_exit"]:
        field.mode="travel"
        field.lock(true)
        Score.cue("door",-8.)
        if id=="baked":Travel.change(Travel.BAKE,false,null,Vector2.UP)
        else:Travel.change(Travel.TOWN,false,Vector3(9.46,0,-1.74),Vector2.DOWN)
        return
    if id=="bake":
        if Journey.has("baked"):
            Journey.rest()
            field.talk(id,"麦香工坊",["炉里的余火还很暖。你把最后一片果皮放在炉边烤干，收进了行囊。体力和魔力已回满。"],.56,"bread")
        elif Journey.has("grain") and Journey.has("pome"):
            Journey.mark("baked")
            var count=Journey.add("bread",3)
            var gift=["行囊里的暖麦面包已满。","带上一份暖麦面包。","带上两份暖麦面包。","带上三份暖麦面包。"][count]
            Journey.rest()
            Score.cue("rest",-6.)
            field.talk(id,"麦香工坊  ·  蜂蜜果包",["面团裹住切碎的果肉。向炉里轻轻一推，麦香就慢慢填满了整间屋子。",gift+"今后每次击破敌方护盾时，果包的余温会为你恢复 12 HP。"],.59,"bread")
        else:
            field.talk(id,"炉边的食谱",["把磨坊下的金穗麦和西边果园的落果各带一份回来，就能烤出暖暖的蜂蜜果包。","金穗麦  %s    ·    香苹果  %s。按 M 打开手记，寻找绿色采集标记。"%["已采集" if Journey.has("grain") else "待寻找","已采集" if Journey.has("pome") else "待寻找"]],.56,"bread")
        Journey.checkpoint()
        return
    var row=local[id]
    var at=row[2]
    var first=not Book.found(id)
    match row[0]:
        "shard":
            collect(id)
            var n=Book.shards()
            var bonus=4*floori(n*.5)
            field.notify("灯芯碎片  %d / 8     ·     %s"%[n,"再集一枚，攻击增幅 +4%" if n%2 else "提灯共鸣，攻击增幅 +%d%%"%bonus])
        "box":
            if not first:return
            Journey.mark(id)
            field.objects[id].node.open()
            var food=row[3]
            var before=Journey.bag[food]
            Journey.add(food,2)
            var prize=Journey.kit.award(24,2)
            Score.cue("find",-6.)
            var note="获得%s × %d。"%[Journey.NAMES[food],Journey.bag[food]-before] if before<9 else "行囊里已经装满了"+Journey.NAMES[food]+"。"
            field.talk(id,row[1],[note+" 箱底还有 %d 枚林币和 %d 点星辉。"%[prize.coins,prize.stars]],.54,food)
        "harvest":
            collect(id)
            var food=row[3]
            if food in ["grain","apple"]:
                field.notify("采到%s   ·   带回镇上的麦香工坊"%("一束金穗麦" if id=="grain" else "一颗香苹果"))
            else:
                var full=Journey.bag[food]>=9
                Journey.add(food,1)
                field.notify(row[1]+"   ·   "+Journey.NAMES[food]+(" 已满" if full else "  +1"))
        "echo":
            if first:collect(id)
            field.talk(id,"拾忆  ·  "+row[1],[row[3]],.42,"song")
        "scope":
            if not sealed:
                field.talk(id,row[1],["星盘还没有转起来。西北、东南和南边的高台各有一盏古灯，已经点亮 %d / 3。"%Book.count(Book.FIRE)],.67,"lamp")
            else:
                Journey.mark("orrery")
                Score.cue("songbirds",-8.,.84)
                field.talk(id,"北辰星盘",["风从三座灯台奔来。星盘映出了水面下的月亮，还有一只守着月亮的蓝色飞蛾。","获得「北辰星针」。每次战斗开场额外获得 1 点 BP。观星台现在也能按 R 传送。"] if first else ["遥远的磨坊像在向群星招手。按 V 拉远镜头，按 R 从这里回到熟悉的路标。"],.62,"lamp")
        "light":
            if first:
                Journey.mark(id)
                illuminate(id,at,true)
                Score.cue("find",-4.,.92+Book.count(Book.FIRE)*.109)
            var n=Book.count(Book.FIRE)
            if n==3:open_pass(first)
            var note="三盏灯都亮了。去北方登上六重石阶，拨动观星台上的星盘。" if n==3 else "还有 %d 盏古灯。顺着麦田去找高处的铜盏，风会指引你。"%(3-n)
            field.talk(id,row[1]+"  ·  %d / 3"%n,[note],.57,"lamp")
        "elite":
            if not sealed:
                field.talk(id,"潮声的封印",["石门回应了 %d / 3 道潮印。踏上西南、东南和西北高台的符文，等脚下传来一声回响。"%Book.count(Book.TIDE)],.53,"lamp")
            elif not first:
                field.talk(id,"秘谷的余响",["蓝色的绒羽落在指尖。潮水很轻，像远处的树林，也像她不再紧张的呼吸。"],.41,"lamp")
            else:
                challenge()
                return
    apply_labels()
    Journey.checkpoint()

func collect(id):
    Journey.mark(id)
    Score.cue("find",-6.,1.18)
    if id in site_nodes:
        var n=site_nodes[id]
        var t=n.create_tween().set_parallel()
        t.tween_property(n,"scale",Vector3.ONE*.001,.28)
        t.tween_property(lamps[id],"light_energy",0.,.32)
        t.chain().tween_callback(n.hide)

func challenge():
    if Travel.busy or not field.player.can_act():return
    Journey.respawn=Vector3(0,3.62,-25.48)
    Journey.checkpoint()
    Journey.encounter="moth"
    Journey.retrying=false
    field.mode="travel"
    field.lock(true)
    Score.cue("parry",-8.,.79)
    Travel.change(Travel.ARENA)

func _process(dt):
    if not land:return
    elapsed+=dt*(1. if Score.motion else .36)
    if spirit:
        spirit.frame=int(elapsed*10.2)%8
        spirit.position.y=local.moth[2].y+1.98+.124*sin(elapsed*2.25)
        spirit.position.x=.23*cos(elapsed*1.7)
    for pair in floating:
        if pair[0].visible:
            pair[0].position.y=pair[1]+.089*sin(elapsed*2.24+pair[1])
            pair[0].rotation.y=elapsed*1.57
    for pair in flicker:
        pair[0].scale.y=.92+.13*sin(elapsed*11.)
        pair[1].light_energy=3.96+.54*sin(elapsed*8.66)
    for pair in wheel:
        var a=pair[1]+elapsed*.83
        pair[0].position=pair[2]+Vector3(1.49*sin(a),1.39*cos(a),.43*sin(a))
    for pair in skyfire:
        var a=pair[2]+elapsed*.89
        pair[0].position=pair[1]+Vector3(.18*sin(a),.44*sin(a*1.67),.18*cos(a))
    if place!="Tidevault" or Travel.busy or field.mode!="free" or not field.player.can_act():return
    var p=field.player.position
    for id in Book.TIDE:
        if not Journey.has(id) and p.distance_to(local[id][2])<.82:
            Journey.mark(id)
            illuminate(id,local[id][2],true)
            var n=Book.count(Book.TIDE)
            Score.cue("find",-5.,.72+.14*n)
            field.notify(local[id][1]+"  ·  潮印  %d / 3     %s"%[n,"沉桥升起，北方秘守已醒" if n==3 else "脚下传来了一声回响"])
            if n==3:open_pass(true)
            Journey.checkpoint()
