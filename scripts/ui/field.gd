extends "res://scripts/ui/ink.gd"
const Folk=preload("res://scripts/folk.gd")
const Coffer=preload("res://scripts/coffer.gd")
const Excursions=preload("res://scripts/overland/excursions.gd")
const Atlas=preload("res://scripts/overland/atlas.gd")
const Survey=preload("res://scripts/overland/survey.gd")
const DOOR=Vector3(-8.54,0,-1.52)
const OUTSIDE=Vector3(-8.53,0,-.53)
const HOST=Vector3(-2.18,.28,-2.62)
var world:Node3D
var player:CharacterBody3D
var cam:Camera3D
var place:=""
var actors:Node3D
var objects={}
var nearby:=""
var mode:="free"
var speaker:=""
var who:=""
var page:=0
var chars:=0.
var pages=[]
var toast:=""
var toast_top:=601.
var ttl:=0.
var chosen:=""
var waiting:=0.
var lilt:=0.
var button_hover:=false
var popup_icon:=""
var age:=0.
const PACK_LINK=Rect2(21,659,117,39)
var pack
var talents
var foundry
var wardrobe
var fishing
var desk
const HEARTH=Rect2(1105,659,153,39)
const WATER=preload("res://scripts/seven/ledger.gd")
var extras
var wildlife
var seasons
var pulse
var festival
var bells
var chart
const MAP_LINK=Rect2(146,659,107,39)
var patrol
var roamers=[]
var sentinel
var hunts
var tower
var rewards=preload("res://scripts/growth/rewards.gd").new()
var homecoming:=-1.
var photographing:=false
var souvenir:=""
var orientation:=false
var homing:=-1.

var joined:=false
var post
const MAIL=preload("res://scripts/post/courier.gd")

# The player, sun and lens are unique. Authored points remain local to their
# sector, so items, HUD labels and old save positions share one conversion.
func here()->Vector3:
    return world.to_local(player.global_position)

func absolute(p:Vector3)->Vector3:
    return world.to_global(p)

func project(p:Vector3)->Vector2:
    return cam.unproject_position(absolute(p))

func _ready():
    super()
    world=get_parent().get_parent()
    joined=world.has_meta("sector")
    var rig=world.get_parent() if joined else world
    player=rig.get_node("Player")
    cam=rig.get_node("Camera3D")
    place=String(world.name)
    orientation=place=="Main" and Journey.clock<.92 and not Journey.quick and not Journey.has("oath")
    actors=Node3D.new()
    actors.name="Landmarks"
    world.add_child(actors)
    if place=="Main":
        person("elder",Vector3(-2.47,0,1.06))
        person("baker",Vector3(7.96,0,-1.38))
        person("bard",Vector3(-1.74,0,-5.18))
        record("notice",Vector3(4.6,0,2.5),"阅读告示",2.,2.4)
        record("door",DOOR,"进入炉火旅店",1.81,2.78)
        chest("west",Vector3(-5.92,0,-.15))
        chest("east",Vector3(10.87,0,3.64))
    elif place=="HearthInn":
        person("host",HOST,2.78)
        record("leave",Vector3(0,0,4.66),"离开旅店",1.72,.84)
    elif place=="ForestTrail":
        chest("glen",Vector3(-4.43,0,-8.6))
        record("camp",Vector3(3,0,-4),"篝火休整",2.36,1.97)
        if not Journey.has("spirit"):
            patrol=load("res://scripts/patrol.gd").new()
            patrol.name="Patrol"
            actors.add_child(patrol)
    elif place=="Harbor":
        person("seven_trader",Vector3(-5.25,0,-3.26),2.21)
        objects.seven_trader.label="交易与强化"
        person("seven_fisher",Vector3(-1.08,0,8.57),2.23)
    if place in WATER.SPOTS:
        fishing=preload("res://scripts/ui/angling.gd").new()
        fishing.name="Angling"
        add_child(fishing)
    extras=Excursions.new()
    extras.init(self)
    if place in Atlas.SEASONS or place in ["SnowInn","Watchroom"]:
        seasons=preload("res://scripts/overland/season_visits.gd").new()
        seasons.setup(self)
    if place in Atlas.OUTDOORS:
        foundry=preload("res://scripts/growth/foundry.gd").new()
        foundry.setup(self)
        if place=="Main":preload("res://scripts/growth/starchart.gd").new().entrance(self)
        wildlife=preload("res://scripts/overland/wildlife.gd").new()
        wildlife.spawn(self)
        bells=preload("res://scripts/overland/bells.gd").new()
        bells.setup(self)
        pulse=preload("res://scripts/overland/pulse.gd").new()
        pulse.setup(self)
        if place=="Harbor":
            festival=preload("res://scripts/seven/festival.gd").new()
            festival.setup(self)
        for i in 2:
            var roamer=preload("res://scripts/seven/ranger.gd").new()
            roamer.setup(self,i)
            roamers.append(roamer)
        sentinel=preload("res://scripts/seven/ranger.gd").new()
        sentinel.setup(self,2)
    post=MAIL.new()
    post.setup(self)
    pack=load("res://scripts/ui/pack.gd").new()
    pack.name="Pack"
    add_child(pack)
    if not joined:arrive()

func arrive():
    if Journey.celebration and place=="Main":
        Journey.celebration=false
        homecoming=0.
        cam.zoom=.34 if Score.motion else .05
        Score.cue("songbirds",-9.,1.12)
    elif Journey.quick:notify("试炼旅程   ·   冒险存档将保留")
    if not Journey.warm_reward.is_empty():
        notify(Journey.warm_reward)
        Journey.warm_reward=""

func refresh_wildlife(sounded:bool):
    Journey.recall_roamers(place)
    for mob in roamers+[sentinel]:
        if not mob.visible:mob.sleeping=0.
    if sounded:
        notify("引怪铃    ·    "+Atlas.NAMES[place]+"的巡游兽与守望精英已归位")
        Score.cue("eight_rise",-7.,.81)

func open_tower():
    if bells and bells.active:
        notify("完成或退出风铃连跳后可查看深渊")
        return
    if not tower:
        tower=load("res://scripts/growth/tower.gd").new()
        tower.name="Zenith"
        add_child(tower)
    tower.open()

func open_hunts():
    if not hunts:
        hunts=load("res://scripts/growth/hunts.gd").new()
        hunts.name="Hunts"
        add_child(hunts)
    hunts.enter()

func open_forge():
    if not wardrobe:
        wardrobe=load("res://scripts/growth/equipment.gd").new()
        wardrobe.name="Equipment"
        add_child(wardrobe)
    wardrobe.open()

func open_talents():
    if not talents:
        talents=load("res://scripts/growth/constellation.gd").new()
        talents.name="Talents"
        add_child(talents)
    talents.open()

func open_desk(id):
    if not desk:
        desk=load("res://scripts/ui/workbench.gd").new()
        desk.name="Workbench"
        add_child(desk)
    desk.open(id)

func can_cook():
    return place in ["HearthInn","SnowInn","Bakehouse"] or (place=="ForestTrail" and here().distance_to(objects.camp.pos)<3.34)

func open_atlas(waypoint=false):
    if not chart:
        chart=load("res://scripts/ui/atlas_menu.gd").new()
        chart.name="Atlas"
        add_child(chart)
    chart.open(waypoint)

func record(id,pos:Vector3,label:String,radius:float,h:float,node:Node3D=null):
    objects[id]={"pos":pos,"label":label,"r":radius,"h":h,"node":node}

func person(id,at:Vector3,r=1.93):
    var actor=Folk.new().configure(id)
    actor.position=at
    actor.name=id
    actors.add_child(actor)
    if id=="host":
        actor.shadow.hide()
    else:
        world.obstacle(actor,Vector3(.33,1.6,0),Vector3(0,.8,0),true)
    record(id,at,"交谈",r,2.14,actor)

func chest(id,at:Vector3):
    var n=Coffer.new()
    n.name=id
    n.position=at
    actors.add_child(n)
    if id in Journey.opened:n.open(false)
    record(id,at,"开启宝箱",1.79,1.27,n)

func identify():
    nearby=""
    if player.airborne or player.recovering:
        cam.inspect_at=null
        return
    var best=INF
    for id in objects:
        if id=="watch" and (not sentinel.visible or bells.active):continue
        if foundry and not foundry.available(id):continue
        if id.begins_with("ten_") and not post.available(id):continue
        if id in Journey.opened or not extras.available(id) or (id=="drowned" and Journey.has(id)):continue
        var obj=objects[id]
        if extras.kinds.has(id) and absf(obj.pos.y-here().y)>.38:continue
        var d=here().distance_to(obj.pos)
        if d<=obj.r and d<best:
            nearby=id
            best=d
    var watching=nearby if nearby!="" else post.voices.chosen
    cam.inspect_at=absolute(objects[watching].pos) if watching!="" and not cam.scenic else null

func lock(value:bool):
    if value:
        Travel.clear_caption()
        homecoming=-1.
    player.set_physics_process(not value)
    player.buffered=0.
    player.velocity=Vector3.ZERO
    if value:player.sprite.play("idle"+player.suffix)
    Score.quiet=value

func notify(s:String):
    toast=s
    ttl=3.
    # Travel's caption occupies 614..674. Keep this toast on its own line
    # throughout its lifetime, including the first frame after a return.
    toast_top=546. if Travel.busy or (Travel.title.modulate.a>.01 and Travel.title.text!="") else 601.

func toast_area()->Rect2:
    var w=ui.get_string_size(toast,HORIZONTAL_ALIGNMENT_LEFT,-1,17).x+76
    return Rect2(640-w/2.,toast_top,w,48)

func talk(id:String,label:String,lines:Array,focus=.56,art=""):
    mode="talk"
    lock(true)
    chosen=id
    who=art
    speaker=label
    pages=lines
    page=0
    chars=0.
    ttl=0
    waiting=.13
    Score.cue("page",-9.)
    var p:Vector3=objects[id].pos
    var diff=p-here()
    if diff.length()>.25:player.face(Vector2(diff.x,diff.z))
    if id in ["elder","bard","baker","seven_fisher","seven_trader"] or id in MAIL.Roads.PEOPLE:
        cam.frame_pair(diff)
    var center=here().lerp(p,.57)+Vector3(0,1.07,-.07)
    if id=="camp":
        center=here().lerp(p,.65)+Vector3(0,1.12,-.47)
    cam.study(absolute(center),focus if Score.motion else focus*.52)

func interact(id):
    if mode!="free" or Travel.busy or not objects.has(id):return
    if id.begins_with("ten_"):
        post.interact(id)
        return
    if id=="zenith":
        open_tower()
        return
    if id=="watch":
        sentinel.engage()
        return
    if id=="forge":
        open_forge()
        return
    if foundry and id in foundry.veins:
        foundry.harvest(id)
        return
    if pulse and pulse.interact(id):return
    if seasons and seasons.interact(id):return
    if extras.handles(id):
        extras.interact(id)
        return
    var calm=Journey.has("cleared")
    match id:
        "angling":
            fishing.cast()
            return
        "seven_trader":
            open_desk("buy")
            return
        "seven_fisher":
            var kit=Journey.kit
            var lines=[]
            if kit.guild==0:
                kit.guild=1
                lines=["栈桥尽头有鱼影。按 E 抛竿，看到惊叹号再按一次，指针游进金格时按 E 收线。","我想给孙女写一封有水声的信。镇南河、荧光溪、这片湖和北边的冰眼，你肯帮我听听吗？","按 J 查看风物图鉴。每处都钓上一回再回来吧。鱼卖给市集的艾露，或者到炉边按 Q 烤着吃。"]
            elif kit.guild==1 and kit.casts.size()==4:
                kit.guild=2
                var letter=kit.award(96,5)
                Score.cue("seven_coins",-4.)
                lines=["你这一趟带回来四种水声。写到最后一句，她肯定会问，水底还有什么？","完成「四水来信」，收到 %d 枚林币与 %d 点星辉。若能把十种风物都画进手记，再来见我。"%[letter.coins,letter.stars]]
            elif kit.guild==2 and kit.catches.size()==10:
                kit.guild=3
                var journal=kit.award(168,9)
                Score.cue("seven_catch",-4.)
                lines=["星盘的指针也留住了。多年前我的船遇上风暴，就是它把我领回了家。","我把你的十幅小画都描进信里了。收下我的谢礼吧，%d 枚林币，还有从鱼鳞上拣来的 %d 点星辉。"%[journal.coins,journal.stars]]
            else:
                lines=[["","还有 %d 处水域要去。让浮漂先安静一会儿，水下才会热闹起来。"%(4-kit.casts.size()),"最难等的是星盘和龙鱼。每处水域的第六次收获，必有传说。","孙女回信了。她说想学你，背一盏灯去看另一边的湖。"][kit.guild]]
            talk(id,Folk.NAMES[id],lines,.59,id)
        "door","leave":
            mode="travel"
            lock(true)
            Score.cue("door",-8.)
            if id=="door":Travel.change(Travel.INN,false,null,Vector2.UP)
            else:Travel.change(Travel.TOWN,false,OUTSIDE,Vector2.DOWN)
        "notice":
            if Journey.kit.drops>=3 or (Journey.kit.defeated.size()>=4 and not Journey.has("warden")):
                var lines=["告示背后藏着一张新纸。守夜人收集巡游印记，想弄清野兽为何越过了季节的边界。"]
                var paid=Journey.kit.exchange_stamps()
                if paid.stamps:
                    lines.append("上交 %d 枚巡游印记，领到 %d 枚林币和 %d 点星辉。"%[paid.stamps,paid.coins,paid.stars])
                if Journey.kit.drops>=3:
                    lines.append("钱袋装不下下一份奖赏了。余下的巡游印记先留在你手里，等花掉一些林币或星辉再来吧。")
                if Journey.kit.defeated.size()>=4 and not Journey.has("warden"):
                    Journey.mark("warden")
                    var prize=Journey.kit.award(126,8)
                    lines.append("四种足迹齐了。原来它们都在追着雪岭停摆的钟声。完成「季节来客」，额外获得 %d 枚林币与 %d 点星辉。"%[prize.coins,prize.stars])
                Score.cue("seven_coins",-5.)
                talk(id,"守夜人的委托   ·   季节来客",lines)
            elif calm:
                talk(id,"广场告示 · 丰收夜",["今晚请到喷泉边来。麦穗带面包，洛笛弹琴，最后一盏灯留给赶了远路的人。"])
            else:
                talk(id,"广场告示 · 北路来信",["北口以外入夜太早。循石板路过桥，右手边的篝火可以歇脚。青光里的小家伙能绕开。","左边红瓦楼是炉火旅店。右边条纹棚下，面包师每天为过路人留两块面包。"])
            if not Journey.has("warden") and Journey.kit.drops<3 and pages.size()<3:
                pages.append("季节来客    ·    已战胜 %d / 4 种巡游兽。每三枚巡游印记可以在此换取 45 林币与 3 星辉。"%Journey.kit.defeated.size())
        "elder":
            if calm:
                if not Journey.has("guardian"):
                    Journey.mark("guardian")
                    Score.cue("oath",-9.)
                    talk(id,Folk.NAMES[id],["你听，泉水又有回声了。那头鹿的影子，今早从麦田那边走过去了。","我把老守灯人的铜扣别在你披风上。从今天起，森荫镇也有一盏灯为你而留。","获得称号「森荫守护者」。再走进古树遗迹，或从标题选择高难挑战，便能重温这场战斗。"],.72,id)
                else:talk(id,Folk.NAMES[id],["守护者，歇会儿吧。今夜的灯，换我们来点。"],.59,id)
            elif not Journey.has("oath"):
                Journey.mark("oath")
                talk(id,Folk.NAMES[id],["昨夜，喷泉里的月亮碎成了两半。往北看，整座林子都在天黑以前亮了起来。","老鹿守了古树百年，怕是认不出归路了。能替我把这盏灯带过桥，照一照它吗？","沿北路穿过荧光林道，石拱门后就是祭坛。临走前，去面包坊和旅店看看吧。"],.70,id)
            else:talk(id,Folk.NAMES[id],["鹿角上的青纹就是护盾。用敲击、火焰和光芒击碎它，把攒下的 BP 留给破防后的那一击。"],.62,id)
        "baker":
            var n=maxi(0,2-Journey.bag.bread)
            Journey.add("bread",n)
            Journey.mark("baker")
            var first="鹿神回来了！这是用今早第一炉火烤的，给我们的守灯人。" if calm else "带两块暖麦面包走吧。掰开时要小心，里头还藏着炉火。"
            if n:Score.cue("find",-10.)
            talk(id,Folk.NAMES[id],[first,"补给了 %d 块暖麦面包。每块恢复 88 HP，旅途中和战斗中都能用。"%n if n else "包里还有足够的面包。路上饿了就吃，我会帮你补足两块。"],.57,id)
        "bard":
            var lines=["镇口那棵老树，今晚又能听见鹿蹄声了。下一支曲子，我想用你的名字。" if calm else "人们只记得鹿神能唤醒春天。可古树的歌有三段，最后一段，是唱给迷路的它听的。"]
            if Journey.opened.size()==3 and not Journey.has("verse"):
                Journey.mark("verse")
                lines.append("三张残页都找到了！听，风把旋律送回树梢了。愿这段旧歌护住你的灯。")
                lines.append("完成支线「散落的旧歌」。此后每场战斗额外获得 1 点初始 BP。")
                Score.cue("rest",-6.)
            elif not Journey.has("verse"):
                lines.append("歌谱随风落进了三只旧箱子。镇上西侧小路、东边栅栏，还有林道倒木以北，各有一页。")
            Journey.mark("bard")
            talk(id,Folk.NAMES[id],lines,.58,id)
        "host":
            Journey.mark("host")
            Journey.recall_roamers("Main")
            Journey.rest()
            Score.cue("rest",-6.)
            talk(id,Folk.NAMES[id],["旅人回来了！你看炉膛，那把潮湿的木柴，今天也能烧得这样旺。" if calm else "坐到炉边来吧。我放了一片薄荷，热茶凉一点才好喝。走夜路的人，这里不收房钱。","在炉火旅店休整，体力和魔力已回满。南边两盏烛灯之间就是出口。"],.65,id)
        "west","east","glen":
            var receipt={}
            if not Journey.loot(id,receipt):return
            objects[id].node.open()
            var reward=Journey.REWARDS[id]
            var name_id=reward[0]
            Score.cue("find",-5.)
            var find="找到「林风护符」，已自动装备。受到的伤害降低 15%。夹层里还有一张旧歌残页。"
            if name_id!="wind":
                find="找到「%s」× %d，夹层里还有一张旧歌残页。"%[Journey.NAMES[name_id],receipt.units]
                if not receipt.units:find=Journey.NAMES[name_id]+"已满。收下夹层里的一张旧歌残页。"
            talk(id,"旧木箱   ·   残页 %d / 3"%Journey.opened.size(),[find+"  林币 +%d，星辉 +%d。"%[receipt.coins,receipt.stars]],.62,name_id)
        "camp":
            Journey.rest()
            refresh_wildlife(false)
            Journey.mark("camp")
            if Journey.letters.has("done1"):Journey.kit.meals=maxi(Journey.kit.meals,1)
            Score.cue("rest",-6.)
            talk(id,"提灯旅人 · 旅途独白",["我把提灯挪近篝火。两簇火苗一高一低，像是隔着漫长的冬天，终于又见了面。","火星顺着风飘向北方。体力和魔力已回满，再往前就是那座石拱门。"],.95,"lamp")
    if id not in ["door","leave"]:Journey.checkpoint()

func advance():
    if mode!="talk" or waiting>0:return
    var n=pages[page].length()
    if chars<n:
        chars=float(n)
        return
    if post.choosing():return
    page+=1
    if page==pages.size():
        end_talk()
        if chosen=="elder" and Journey.has("guardian"):notify("已获称号  ·  森荫守护者")
        return
    Score.cue("page",-9.)
    waiting=.069
    chars=0.

func end_talk():
    mode="free"
    cam.emphasis=0.
    cam.dialog_yaw=0.
    lock(false)
    post.options=[]
    Score.cue("return",-12.)

func _process(delta):
    tick(delta)
    post.step(delta)
    rewards.step(self,delta)
    if homing>=0.:
        if mode!="free" or Travel.busy or not player.can_act():homing=-1.
        else:
            homing+=delta
            if homing>=1.24:
                homing=-1.
                mode="travel"
                lock(true)
                Score.cue("rescue",-7.,1.09)
                Travel.change(Atlas.PATH[place],false,Atlas.STATIONS[place]+Vector3(-1.04,0,1.01))
                return
    if homecoming>=0:
        homecoming+=delta
        if homecoming>4.25:homecoming=-1.
    age+=delta
    waiting=maxf(0.,waiting-delta)
    ttl=maxf(0.,ttl-delta)
    if mode=="free":
        if not Journey.notifications.is_empty():notify(Journey.notifications.pop_front())
        identify()
    elif mode=="talk":
        var before=int(chars)
        chars=minf(pages[page].length(),chars+delta*29.)
        if int(chars)!=before and int(chars)%3==1:
            Score.cue("letter",-19.,.97+float(int(chars)%5)*.045)

func photo():
    if photographing or DisplayServer.get_name()=="headless":return
    photographing=true
    Travel.clear_caption()
    hide()
    await RenderingServer.frame_post_draw
    var image=get_viewport().get_texture().get_image()
    show()
    photographing=false
    var dir=ProjectSettings.globalize_path("user://views")
    if DirAccess.make_dir_recursive_absolute(dir)!=OK:
        notify("未能创建相册，请检查存储空间")
        return
    var stamp=Time.get_datetime_string_from_system().replace(":","-")
    var stem=dir.path_join(stamp+"_"+place)
    var file=stem+".png"
    var index=0
    while FileAccess.file_exists(file):
        index+=1
        file=stem+"_"+str(index)+".png"
    if image.save_png(file)==OK:
        souvenir=file
        Score.cue("page",-9.,1.35)
        notify("风景照已保存    ·    "+file.get_file())
        ttl=1.91
    else:notify("未能保存照片，请检查存储空间")

func _notification(what):
    if what==NOTIFICATION_APPLICATION_FOCUS_OUT:homing=-1.

func _input(e):
    if e is InputEventKey and e.keycode==KEY_BACKSPACE and not e.pressed:homing=-1.
    if Travel.busy or Score.ending:return
    var pressed=e is InputEventKey and e.pressed and not e.echo
    var click=e is InputEventMouseButton and e.pressed and e.button_index==MOUSE_BUTTON_LEFT
    if not (pressed or click):return
    var ok=pressed and e.keycode in [KEY_E,KEY_SPACE,KEY_ENTER,KEY_KP_ENTER]
    if mode=="talk":
        if post.choosing():post.respond(e,pressed,ok)
        elif ok or click or (pressed and e.keycode==KEY_ESCAPE):advance()
        get_viewport().set_input_as_handled()
    elif mode=="free":
        if pressed and e.keycode==KEY_BACKSPACE and player.can_act() and place in Atlas.OUTDOORS:
            homing=0.
            get_viewport().set_input_as_handled()
            return
        if festival and ((pressed and e.keycode==KEY_N) or (click and festival.KEY_RECT.has_point(e.position) and not cam.scenic and festival.can_light())):
            festival.toggle()
            get_viewport().set_input_as_handled()
            return
        if pulse and ((pressed and e.keycode==KEY_G) or (click and pulse.KEY_RECT.has_point(e.position) and not cam.scenic)):
            pulse.activate()
            get_viewport().set_input_as_handled()
            return
        if pressed and e.keycode==KEY_P and not player.recovering:
            get_viewport().set_input_as_handled()
            photo()
            return
        if bells and bells.active and pressed and e.keycode in [KEY_ESCAPE,KEY_C]:
            bells.toggle()
            get_viewport().set_input_as_handled()
            return
        if not player.can_act():return
        if cam.scenic and click:return
        if pressed and e.keycode==KEY_SPACE:return
        if (pressed and e.keycode==KEY_L) or (click and post.link().has_point(e.position)):
            get_viewport().set_input_as_handled()
            post.read_book()
            return
        if pressed and e.keycode==KEY_U and sentinel:
            get_viewport().set_input_as_handled()
            if extras.near_station() and not bells.active:refresh_wildlife(true)
            else:notify("在路标或篝火旁按 U 敲响引怪铃，刷新本区的巡游兽与守望精英")
            return
        if pressed and e.keycode==KEY_Y:
            get_viewport().set_input_as_handled()
            open_tower()
            return
        if pressed and e.keycode==KEY_K:
            get_viewport().set_input_as_handled()
            open_hunts()
            return
        if pressed and e.keycode==KEY_F:
            get_viewport().set_input_as_handled()
            open_forge()
            return
        if (pressed and e.keycode==KEY_T) or (click and not cam.scenic and not show_chimes() and Rect2(22,21,271,52).has_point(e.position)):
            get_viewport().set_input_as_handled()
            open_talents()
            return
        if (pressed and e.keycode in [KEY_B,KEY_J]) or (can_cook() and ((pressed and e.keycode==KEY_Q) or (click and HEARTH.has_point(e.position)))):
            var code=e.keycode if pressed else KEY_Q
            open_desk({KEY_B:"gear",KEY_J:"book",KEY_Q:"cook"}[code])
            get_viewport().set_input_as_handled()
            return
        if pressed and e.keycode==KEY_C and bells:
            cam.scenic=false
            bells.toggle()
            get_viewport().set_input_as_handled()
            return
        if (pressed and e.keycode in [KEY_M,KEY_R,KEY_H]) or (click and MAP_LINK.has_point(e.position)):
            get_viewport().set_input_as_handled()
            if pressed and e.keycode==KEY_R and not extras.near_station():
                notify("靠近路标或篝火按 R 传送    ·    长按退格键返回本区路标" if not cam.room else "先从南门离开，到路标或篝火旁传送")
            else:
                open_atlas(pressed and e.keycode==KEY_R)
                if pressed and e.keycode==KEY_H:chart.overview()
            return
        if pressed and e.keycode==KEY_V and (not cam.room or place=="Archive"):
            cam.scenic=not cam.scenic
            get_viewport().set_input_as_handled()
            return
        if (pressed and e.keycode in [KEY_TAB,KEY_ESCAPE]) or (click and PACK_LINK.has_point(e.position)):
            get_viewport().set_input_as_handled()
            pack.open()
            return
        identify()
        if nearby!="" and (ok or (click and hint_rect(nearby).grow(6).has_point(e.position))):
            interact(nearby)
            get_viewport().set_input_as_handled()

func point(obj)->Vector2:
    return project(obj.pos+Vector3.UP*obj.h)

func hint_rect(id):
    var p=point(objects[id])
    if id=="angling" and place=="Harbor":p.x+=96
    var w=80+objects[id].label.length()*17
    if id=="watch":w=72+ui.get_string_size(objects[id].label,HORIZONTAL_ALIGNMENT_LEFT,-1,17).x
    return Rect2(clampf(round(p.x-w*.5),12,1268-w),clampf(round(p.y-42),15,642),w,36)

func tips():
    for enemy in roamers:enemy.banner()
    if sentinel:sentinel.banner()
    if patrol and patrol.proximity<4.85 and nearby=="":
        var p=project(patrol.position+Vector3.UP*1.98)
        var msg="Lv.2   萤孢灵   ·   "+("触碰偷袭" if patrol.dazed>0 else "触碰迎战")
        var r=Rect2(round(p.x)-105,round(p.y)-28,210,33)
        cut_panel(r,Color("0c202be2"),TEAL,7)
        text(msg,r.get_center().x,r.position.y+22,15,TEAL,ui,1)
        rhomb(r.get_center()+Vector2(0,20),4,TEAL)
    for id in objects:
        if id=="watch" and (not sentinel.visible or bells.active):continue
        if foundry and not foundry.available(id):continue
        if id.begins_with("ten_") and not post.available(id):continue
        if id in Journey.opened or not extras.available(id) or (id=="drowned" and Journey.has(id)):continue
        var obj=objects[id]
        var p=point(obj)
        if cam.is_position_behind(absolute(obj.pos)) or p.x<25 or p.x>1250 or p.y<32 or p.y>702:continue
        if id==nearby:
            var r=hint_rect(id)
            var tint=Journey.Guide.threat(sentinel.rank,Journey.hero.rank) if id=="watch" else GOLD
            cut_panel(r,Color("0b1922f2"),tint,6)
            keycap("E",r.position.x+26,r.get_center().y,LIGHT,24.)
            text(obj.label,r.position.x+48,r.position.y+24,17,tint if id=="watch" else PAPER)
            var q=r.get_center()+Vector2(0,23+sin(clock*4.)*1.6)
            rhomb(q,4,GOLD)
        elif (id in Journey.REWARDS or extras.kinds.get(id)=="box") and obj.pos.distance_to(here())<5.3:
            rhomb(p,6,GOLD,true)
            rhomb(p,3,LIGHT)
        elif (id in Folk.NAMES or id in ["zenith","forge","ore_0","ore_1","door","camp","leave","notice","baked","shop_exit","bake","waypoint","keeper","lodge","passage","stove","charts","sun_wall","winter_wall","owl","angling","ten_folio","ten_left","ten_right","ten_core","ten_exit","ten_wing","ten_stage"]) and obj.pos.distance_to(here())<11.4:
            var q=p-Vector2(0,13+sin(clock*2.+obj.pos.x)*1.8)
            if q.y<72 and q.x>895:continue
            if nearby!="" and hint_rect(nearby).grow(16).has_point(q):continue
            if post.voices.speech(self,id,p):continue
            var quest=id=="elder" and (not Journey.has("oath") or (Journey.has("cleared") and not Journey.has("guardian")))
            if id.begins_with("ten_"):quest=post.expects(id)
            var c=GOLD if quest else ASH
            cut_panel(Rect2(q.x-14,q.y-10,28,20),Color("0b1725ed"),Color(c,.9),5,1.)
            if quest:text("!",q.x,q.y+6,17,GOLD,num,1)
            elif id in ["door","leave","baked","shop_exit","keeper","lodge","passage","ten_folio","ten_exit"]:
                knob(q,Color(c,.93),1 if id in ["door","baked","keeper","lodge"] else -1)
            elif id=="zenith":text("Y",q.x,q.y+6,15,GOLD,num,1)
            elif id=="forge":text("F",q.x,q.y+6,15,GOLD,num,1)
            elif id.begins_with("ore_"):rhomb(q,5,TEAL)
            elif id=="angling":text("≈",q.x,q.y+6,19,TEAL,ui,1)
            elif id=="waypoint":text("R",q.x,q.y+6,15,TEAL,num,1)
            else:
                for dx in [-6,0,6]:draw_circle(q+Vector2(dx,0),1.5,c)
            rhomb(q+Vector2(0,10),3,c)

func objective():
    cut_panel(PACK_LINK,Color("09151acb"),Color("c9a768ab"),6.)
    keycap("Tab",51,678,LIGHT,39)
    text("行囊",83,684,16,PAPER)
    cut_panel(MAP_LINK,Color("09151acb"),Color("c9a768ab"),6.)
    keycap("M",173,678,LIGHT,27)
    text("手记",197,684,16,PAPER)
    post.shortcut()
    var guide=""
    if place in Atlas.OUTDOORS and not Travel.busy and ttl<=0 and Travel.title.modulate.a<.01:
        if joined:guide=world.continent.passes.hint()
        for link in [] if joined else Atlas.LINKS[place]:
            if here().distance_to(Vector3(link[1],0,link[2]))<6.5:
                guide=Atlas.heading(link)+"  ·  "+Atlas.NAMES[link[3]]
        if extras.near_station():guide="R   路标传送     U   引怪铃     K   猎记     Y   深渊"
        elif guide.is_empty() and not player.airborne:
            var w=Atlas.WATER[place]
            if player.ground_kind=="ice":
                guide="冰面滑行    ·    反向按键可制动"
            elif minf(absf(w.x-here().z),absf(w.y-here().z))<2.2 and absf(here().x)>5:
                guide="Shift   助跑      空格   跳跃"
        if orientation and age<10. and guide=="" and not Journey.has("oath"):
            guide="WASD  移动     Shift  跑     空格  跳跃     V  观景     P  拍照"
    if pulse:
        pulse.hud()
        var context=pulse.affordance()
        var secret=post.sites.hint()
        if secret!="":context=secret
        if context!="":guide=context
    if bells and bells.near_start() and not bells.active:guide="C   风铃连跳    ·    "+bells.run[0]
    if bells and bells.active:guide="Shift   助跑      空格   跳跃      C   退出"
    if festival and not bells.active:
        festival.hud()
        if festival.hint()!="":guide=festival.hint()
    if can_cook() and not (bells and bells.active):
        guide=""
        cut_panel(HEARTH,Color("09151ad8"),Color("c9a768ab"),6.)
        keycap("Q",1135,678,LIGHT,28)
        text("炉边料理",1160,684,16,LIGHT)
    if guide!="":
        var gw=ui.get_string_size(guide,HORIZONTAL_ALIGNMENT_LEFT,-1,16).x+38
        var g=Rect2(1258-gw,659,gw,39)
        cut_panel(g,Color("09151ad8"),Color("c9a768ab"),6.)
        text(guide,g.get_center().x,684,16,LIGHT,ui,1)
    var s=festival.goal() if festival else Journey.goal(place)
    if place in Atlas.OUTDOORS and Journey.pin_id in MAIL.Roads.DEST:s=Journey.letters.goal(Journey)
    var width=clamp(ui.get_string_size(s,HORIZONTAL_ALIGNMENT_LEFT,-1,16).x+74,282,410)
    var x=1258-width
    cut_panel(Rect2(x,21,width,62),Color("09151acd"),Color("c9a768ab"),9.)
    rhomb(Vector2(x+25,52),10.,GOLD,true)
    rhomb(Vector2(x+25,52),4.,GOLD)
    text(Journey.MAPS[place]+("     "+Journey.Guide.band(place) if place in Atlas.OUTDOORS else ""),x+47,44,15,GOLD,serif)
    text(s,x+47,68,16,PAPER)
    if show_chimes():chimes()
    if Journey.pin_id!="" and not Survey.location(Journey.pin_place,Journey.pin_id).is_empty() and not (bells and bells.active):
        tracking()
    if ttl>0:
        cut_panel(toast_area(),Color("0b1820ed"),RIM,8.)
        text(toast,640,toast_top+31,17,LIGHT,ui,1)

func show_chimes()->bool:
    return bells!=null and (bells.active or (bells.score_time>0 and bells.banner!=""))

func chimes():
    var r=Rect2(26,24,296,78)
    cut_panel(r,Color("0b1923ed"),RIM,8.)
    var lap=bells.run
    text(lap[0],46,52,19,GOLD,serif)
    if not bells.active:
        text(bells.banner,46,82,17,PAPER)
        return
    text("%.2f s"%(bells.ticks/60.),302,52,20,TEAL,num,2)
    if not bells.started:
        text(("向西" if place=="Harbor" else "向北")+"连跳    ·    起跳后开始计时",46,82,16,PAPER)
    else:
        for i in lap[2]:
            rhomb(Vector2(53+i*24,78),6,GOLD if i<=bells.placed else ASH,i>=bells.placed)
        text("金铃 %.2f s"%(lap[4]/60.),301,84,15,ASH,ui,2)

func tracking():
    var region=Journey.pin_place
    var id=Journey.pin_id
    var d=Survey.location(region,id)
    var at:Vector3=d[2]
    var msg=d[1]
    if place not in Atlas.OUTDOORS:
        at=Vector3(0,0,6.74 if place=="Archive" else 4.6)
        msg="前往南门"
    elif place!=region and joined:
        at+=world.continent.Geo.HOME[region]-world.position
    elif place!=region:
        var leg=Atlas.next_leg(place,region)
        msg="经由 "+Atlas.NAMES[leg]
        if place=="Main" and leg=="ForestTrail":at=Vector3(0,0,-13.6)
        elif place=="ForestTrail" and leg=="Main":at=Vector3(0,0,19.8)
        else:
            for gate in Atlas.LINKS[place]:
                if gate[3]==leg:at=Vector3(gate[1],0,gate[2])
    var offset=at-here()
    var delta=Vector2(offset.x,offset.z)
    var heading=delta.normalized()
    if delta.length()<.5:heading=Vector2.UP
    var pos=Vector2(998,110)
    cut_panel(Rect2(976,91,282,38),Color("0c1c24db"),Color("83e3c68c"),7.)
    draw_circle(pos,13,Color("233d41"))
    var tip=heading*10
    var wing=tip.orthogonal()*.61
    draw_colored_polygon(PackedVector2Array([pos+tip,pos-tip*.7+wing,pos-tip*.39,pos-tip*.7-wing]),TEAL)
    text(msg,1023,116,15,PAPER)
    text(("↑ " if offset.y>.48 else ("↓ " if offset.y<-.48 else ""))+"%.1f m"%delta.length(),1244,116,15,TEAL,ui,2)

func portrait(id,x,y):
    if id in Folk.NAMES:
        var art=objects[chosen if id=="ten_cat" else id].node.texture
        draw_texture_rect_region(art,Rect2(x-70,y-66,144,144),Rect2(0,0,72,72))
    elif id!="":
        var art=ICONS[id]
        draw_texture_rect(art,Rect2(x-48,y-48,96,96),false)
    else:
        for s in [-1,1]:branch(Vector2(x+s*6,y+25),s,.47)
        lantern(Vector2(x,y),1.31)

func dialogue():
    for j in 26:
        draw_rect(Rect2(0,490+j*9,1280,9),Color(.014,.025,.04,j*.029))
    cut_panel(Rect2(93,521,1094,168),Color("08151ef5"),GOLD,17.)
    cut_panel(Rect2(100,528,1080,154),Color.TRANSPARENT,Color(RIM,.51),13.,1.)
    cut_panel(Rect2(117,536,138,138),Color("183037"),Color(RIM,.69),9.)
    portrait(who,186,604)
    text(speaker,282,568,24,LIGHT,serif)
    rule(283,1134,580,Color(RIM,.71))
    var full:String=pages[page]
    var visible_chars=full.left(int(chars))
    var wrap=36
    # Break at a clause boundary once for the full page so typewriter text
    # never jumps, and a single final syllable never occupies a new line.
    if full.length()>wrap:
        for i in range(35,15,-1):
            if full[i] in "。？！，、」" and full.length()-i>7 and full.length()-i<28:
                wrap=i+1
                break
        if wrap==36 and full.length()<43:wrap=26
        if full[wrap] in "。？！，、」":wrap+=1
    text(visible_chars.left(wrap),282,616,21,PAPER)
    text(visible_chars.substr(wrap),282,650,21,PAPER)
    text("%d / %d"%[page+1,pages.size()],1133,563,16,ASH,num,2)
    var tip="继续" if page+1<pages.size() else "结束"
    if post.choosing():tip="选定"
    if int(chars)<full.length():tip="显示"
    keycap("E",1085,651)
    text(tip,1112,657,16,ASH)
    rhomb(Vector2(1157,651+2*sin(clock*4.)),4,GOLD)

func parade():
    var t=homecoming
    var a=smoothstep(.19,.7,t)*(1.-smoothstep(3.36,4.2,t))
    if a<.01:return
    for i in 57:
        var theta=i*7.21+t*(2.1 if Score.motion else .48)
        var x=fposmod(314.38*i+37.*t+26*sin(theta*.61),1300.)-10
        var y=fposmod(91.3*i+(.84 if not Score.motion else 1.7)*t*(51+i%3*22),750.)-15
        if x>490 and x<790 and y>230 and y<492:continue
        var p=Vector2(x,y)
        var d=Vector2.from_angle(theta)
        var r=d.orthogonal()*(2.6+.8*cos(theta))
        var c=Color([LIGHT,GOLD,TEAL,Color("ff9540")][i%4],a*.96)
        draw_colored_polygon(PackedVector2Array([p-d*6,p+r,p+d*6,p-r]),c)
    var y=553+13*(1.-a)
    cut_panel(Rect2(396,y,488,99),Color(.03,.08,.105,.93*a),Color(GOLD,a),15.)
    for side in [-1,1]:
        branch(Vector2(640+side*129,y+51),side,.82,Color(GOLD,a))
    text("凯 旋   ·   森 荫 镇",640,y+44,28,Color(LIGHT,a),serif,1)
    text("晨光穿过林间，泉水又有了回声",640,y+75,17,Color(PAPER,a),ui,1)

func _draw():
    if not world:return
    if mode=="talk":
        dialogue()
        if post.choosing():post.responses()
    elif mode=="free":
        if homing>.06:
            cut_panel(Rect2(467,566,346,71),Color("0b1820ed"),RIM,8.)
            text("回到本区路标    ·    松开退格键取消",640,596,17,LIGHT,ui,1)
            bar(Rect2(492,610,296,7),homing/1.24,TEAL)
            return
        if cam.scenic:
            if ttl>0:
                cut_panel(toast_area(),Color("0b1820ed"),RIM,8.)
                text(toast,640,toast_top+31,17,LIGHT,ui,1)
            return
        tips()
        objective()
        rewards.field_meter(self)
        if homecoming>=0:parade()
