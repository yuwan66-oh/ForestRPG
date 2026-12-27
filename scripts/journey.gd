extends Node
## Adventure state has one owner across every map. The battle receives a copy
## of consumables so a failed attempt never spends its retry's provisions.
const Atlas=preload("res://scripts/overland/atlas.gd")
const MAPS=Atlas.NAMES
const Geo=preload("res://scripts/overworld/geography.gd")
const NAMES={"bread":"暖麦面包","dew":"星露草","wind":"林风护符","song":"旧歌残页","ember":"萤火祝福"}
const ITEMS=["bread","dew"]
const Growth=preload("res://scripts/growth/progression.gd")
const Mailbag=preload("res://scripts/post/mailbag.gd")
var letters=Mailbag.new()
var hero=Growth.new()
var result:={}
var gains:=[]
var HP:int:
    get:return hero.sheet().hp
var MP:int:
    get:return hero.sheet().mp
const REWARDS={"west":["dew",2],"east":["wind",1],"glen":["bread",2]}
const Ledger=preload("res://scripts/seven/ledger.gd")
var kit=Ledger.new()
var zenith=Growth.Zenith.new()
var relay=preload("res://scripts/seven/relay.gd").new()
var hp:=220
var mp:=60
var bag={"bread":0,"dew":0}
var flags={}
var opened=[]
var medals=[]
var quick:=false
var hard:=false
const Guide=preload("res://scripts/seven/bestiary.gd")
var sentinel:=false
var wild_region:=""
var sleep_until={}
var last_region:=""
var encounter:=""
var ambush:=false
var respawn:=Vector3.ZERO
var celebration:=false
var warm_reward:=""
var clock:=0.
var saved={}
var unlocked:=false
var best={"normal":0,"hard":0}
var notifications=[]
var battle_start={}
var retrying:=false
var won_before:=false
var pin_place:=""
var pin_id:=""
var best_laps:Dictionary={}

func _ready():
    get_tree().scene_changed.connect(on_map)
    restore_profile()

func _process(delta):
    var world=get_tree().current_scene
    if world and world.name!="Title":clock+=delta

func on_map():
    var world=get_tree().current_scene
    if not world:return
    if world.name=="Overworld":
        world.mount()
        return
    if not MAPS.has(String(world.name)):return
    enter_region(String(world.name))
    mount_field(world)

func enter_region(id:String):
    var here=Atlas.home(id)
    if here!=last_region:
        if not last_region.is_empty():recall_roamers(last_region)
        last_region=here
    mark("visit_"+id)

func mount_field(world):
    var layer=CanvasLayer.new()
    layer.name="JourneyUI"
    layer.layer=12
    world.add_child(layer)
    var overlay=load("res://scripts/ui/field.gd").new()
    overlay.name="Field"
    layer.add_child(overlay)
    return overlay

func fresh(trial:=false,difficult:=false):
    relay.stop()
    zenith.stop()
    letters=Mailbag.new()
    hero=Growth.new()
    result={}
    gains.clear()
    kit=Ledger.new()
    sentinel=false
    wild_region=""
    sleep_until.clear()
    last_region=""
    best_laps.clear()
    pin_place=""
    pin_id=""
    flags.clear()
    opened.clear()
    medals.clear()
    notifications.clear()
    bag={"bread":int(trial),"dew":int(trial)}
    hp=HP
    mp=MP
    clock=0.
    quick=trial
    hard=difficult
    celebration=false
    encounter=""
    ambush=false
    retrying=false
    battle_start={}
    won_before=false
    warm_reward=""
    respawn=Vector3.ZERO

func mark(key):
    flags[key]=true

func has(key):
    return flags.has(key)

func title():
    if hero.ascents>0:return "星穹守灯人"
    if has("guardian"):return "森荫守护者"
    if has("cleared"):return "古树的朋友"
    return "提灯旅人"

func clamp_vitals():
    hp=clampi(hp,1,HP)
    mp=clampi(mp,0,MP)

func recall_roamers(region:String):
    for id in sleep_until.keys():
        if id.begins_with(region+"_"):sleep_until.erase(id)

func rest():
    hp=HP
    mp=MP

func add(item,n)->int:
    var count=bag.get(item,0)
    bag[item]=mini(9,count+n)
    return bag[item]-count

func use(item):
    if bag.get(item,0)==0:return "背包里没有"+NAMES[item]
    if (item=="bread" and hp>=HP) or (item=="dew" and mp>=MP):return "体力已满" if item=="bread" else "魔力已满"
    var n=mini(88,HP-hp) if item=="bread" else mini(24,MP-mp)
    if item=="bread":hp+=n
    else:mp+=n
    bag[item]-=1
    Score.cue("rest",-7.)
    return "使用%s，恢复 %d %s"%[NAMES[item],n,"HP" if item=="bread" else "MP"]

func loot(id,receipt:Dictionary={})->bool:
    if id in opened:return false
    var reward=REWARDS[id]
    opened.append(id)
    receipt.merge(kit.award(18,1),true)
    if reward[0]=="wind":mark("wind")
    else:receipt.units=add(reward[0],reward[1])
    return true

func goal(place):
    if place=="Archive":return preload("res://scripts/post/bindery.gd").goal(letters)
    if place=="Harbor":
        if not has("chart_table"):return "到市集西北方的守灯人小屋读海图"
        if not has("cape"):return "过西桥，向东登上海岬灯塔"
        return "在栈桥钓鱼，或到市集交易"
    if place=="Ridge":
        if has("owl"):return "古钟重鸣  ·  雪岭已苏醒"
        var count=int(has("toll_w"))+int(has("toll_e"))+int(has("toll_n"))
        if count==3:return "登上钟塔，挑战霜冠古鸮"
        return "用 G 唤醒东西双钟与主钟    %d / 3"%count
    if place=="Watchroom":return "翻阅航海图，或从南门离开"
    if place=="SnowInn":return "在炉边休整，或从南门离开"
    if place=="Windward":
        var n=int(has("light_nw"))+int(has("light_e"))+int(has("light_s"))
        if has("orrery"):return "北辰星针已点亮  ·  自由探索"
        if n==3:return "登上北方六重石阶，拨动星盘"
        return "点亮三座高台的风灯    %d / 3"%n
    if place=="Tidevault":
        var n=int(has("rune_e"))+int(has("rune_n"))+int(has("rune_w"))
        if has("moth"):return "月潮已平息  ·  自由探索"
        if n==3:return "穿过沉桥，到北面挑战秘守"
        return "踏亮高台的三枚潮印    %d / 3"%n
    if place=="Bakehouse":return "到炉边烘焙，或从南门离开"
    if place=="HearthInn":return "与榆娘交谈，或从南门离开"
    if has("cleared"):
        if not has("guardian"):return "向喷泉西边的村长报平安"
        if opened.size()==3 and not has("verse"):return "将三张旧歌残页交给洛笛"
        if place=="Main" and has("owl") and has("moth") and not hero.ascents:
            if hero.rank<16:return "按 K 打开猎记，升至 Lv.16"
            if mini(hero.forge.made[0],hero.forge.made[1])<4:return "按 F 查看配方，将两件装备锻至 IV 阶"
            return "按 Y 追踪西桥星盘，挑战星穹深渊"
        if place=="Main" and hero.ascents:return "深渊最佳 %d 回合   ·   Y 重温挑战"%Growth.Zenith.sum_rounds(hero.best_tower)
        return "自由探索 · 可再次挑战遗迹"
    if place=="ForestTrail":
        if has("camp"):return "穿过北侧石拱门，寻找鹿神"
        return "沿路向北，过桥后到篝火歇脚"
    if not has("oath"):return "与喷泉西边的村长交谈"
    return "从北口出发，调查荧光林道"

func settle_growth(key:="",gold:=0,stars:=0):
    if quick or relay.active:return
    var items={}
    var book=load("res://scripts/overland/survey.gd")
    var amount=hero.discover(book,flags,opened,best_laps,kit,items)
    if key!="":
        amount+=hero.hunt(key,wild_region,items,sentinel)
        if Growth.Stars.LUCK in hero.nodes:gold=roundi(gold*1.25)
        if Growth.Stars.FIND in hero.nodes and randf()<.40:
            Growth.drop(items,Growth.FAMILY[key] if key in Growth.FAMILY else Growth.BOSS[key][1])
    var award=hero.grant(amount,items)
    if award.is_empty():return
    if award.levels>0:rest()
    if key!="":
        award.merge(kit.award(gold,stars),true)
        result=award
    elif award.gain>0 or not award.items.is_empty():gains.append(award)

func checkpoint():
    # Added only at stable field locations. A direct battle is a separate trial.
    if quick:return
    var world=get_tree().current_scene
    if not world or not (world.name=="Overworld" or MAPS.has(String(world.name))):return
    var actor=world.get_node("Player")
    if actor.airborne or actor.recovering:return
    var p=actor.position
    if actor.ground_ray.is_colliding() and not actor.ground_ray.get_collider().get_meta("safe",true):
        p=actor.safe_spot
    if world.name=="Overworld":
        var district=Geo.region(p,world.region)
        snapshot(district,p-Geo.HOME[district])
    else:snapshot(String(world.name),p)

func snapshot(place:String,p:Vector3):
    if quick:return
    settle_growth()
    letters.refresh_pin(self)
    saved={"letters":letters.snapshot(),"growth":hero.snapshot(),"place":place,"x":p.x,"y":p.y,"z":p.z,"hp":hp,"mp":mp,"bag":bag.duplicate(),
           "flags":flags.duplicate(),"opened":opened.duplicate(),"medals":medals.duplicate(),"clock":clock,
           "pin_place":pin_place,"pin_id":pin_id,"bells":best_laps.duplicate(),"kit":kit.snapshot()}
    if place in Geo.HOME:save_world_point(saved,Geo.location(place,p))
    save_profile()

func save_world_point(data:Dictionary,p:Vector3):
    data.world_x=p.x
    data.world_y=p.y
    data.world_z=p.z

func begin_battle():
    result={}
    if not retrying or battle_start.is_empty():
        var book=load("res://scripts/overland/survey.gd")
        battle_start={"sentinel":sentinel,"region":wild_region,"attributes":hero.sheet(),"roll_seed":randi(),"owl":encounter=="owl","wild":encounter if encounter in Guide.SPECIES else "","kit":kit.snapshot(),"ambush":ambush,"warm":encounter=="spirit","elite":encounter=="moth","hard":hard,"hp":hp,"mp":mp,"bag":bag.duplicate(),
            "moon":has("moth"),"baked":has("baked"),"pairs":floori(book.shards()*.5),"north":has("orrery"),
            "verse":has("verse"),"ember":has("spirit"),"wind":has("wind")}
        if zenith.active:zenith.inject(battle_start)
        if not quick and not zenith.active and not relay.active:
            battle_start.sky_mail=encounter=="ray"
            battle_start.post={"ink":letters.ink,"chords":letters.has("done2"),"medicine":letters.has("done5")}
        won_before=false
    retrying=false
    return battle_start

func relay_open()->bool:
    return unlocked and relay.frost

func victory(rules):
    # Playing a rematch must not spend supplies twice, nor award extra loot.
    if won_before:return
    won_before=true
    if zenith.active:
        zenith.complete(self,rules)
        return
    hp=rules.hp
    mp=rules.mp
    bag=rules.bag.duplicate()
    kit.meals=rules.meals
    kit.fed=false
    if relay.active:
        if relay.record:save_profile()
        return
    if rules.ray:
        var first=letters.grant(self,"wing")
        var best_time=letters.best==0 or rules.turn<letters.best
        if best_time:letters.best=rules.turn
        if rules.seals>=3:letters.grant(self,"nightwatch")
        if first:
            result=hero.grant(355,{"prism":2,"bell":3})
            result.merge(kit.award(207,9),true)
            if result.levels>0:rest()
            letters.pin(self,"ten_scribe")
        warm_reward="夜航鳐已归航    ·    将信交还给笺禾" if first else "重温夜航    ·    最佳 %d 回合"%letters.best
        snapshot("Ridge",respawn)
    elif rules.owl:
        relay.frost=true
        var first=not has("owl")
        mark("owl")
        settle_growth("owl",155 if first else 90,12 if first else 4)
        if not result.is_empty():
            var chime="古钟重鸣    ·    获得星钟徽章" if first else "古钟再次为你而鸣"
            warm_reward=chime+"    ·    林币 +%d    星辉 +%d"%[result.coins,result.stars]
        snapshot("Ridge",respawn)
    elif not rules.species.is_empty():
        var key=rules.species
        if wild_region=="Ridge" and key=="fox" and letters.has("start5"):letters.grant(self,"fox")
        var gold=Guide.SPECIES[key].gold
        var first=not kit.defeated.has(key)
        kit.defeated[key]=mini(99999,kit.defeated.get(key,0)+1)
        var stamp="巡游印记 +1" if kit.drops<99999 else "巡游印记已满"
        kit.drops=mini(99999,kit.drops+1)
        if sentinel:gold=Guide.COINS[Guide.GRADE[wild_region]]
        settle_growth(key,gold,5 if sentinel else (3 if first else 1))
        sleep_until[wild_region+"_"+("watch" if sentinel else key)]=clock+(65. if sentinel else 32.)
        if not result.is_empty():result.pocket=stamp
        var tail="守望辉晶 +%d    ·    K 猎记"%result.get("items",{}).get("prism",0) if sentinel else stamp+"   ·   可交给镇上告示牌"
        warm_reward="林币 +%d    星辉 +%d    "%[result.get("coins",0),result.get("stars",0)]+tail if not quick else "试炼旅程   ·   冒险存档将保留"
        snapshot(wild_region,respawn)
    elif rules.elite:
        mark("moth")
        settle_growth("moth",112,8)
        award_dew(2,"月纱坠    ·    破防回魔，圣辉斩终击强化")
        snapshot("Tidevault",respawn)
    elif rules.warm:
        mark("spirit")
        settle_growth("spirit",22,2)
        award_dew(1,"萤火祝福    ·    初始 BP +1")
        snapshot("ForestTrail",respawn)
    else:
        mark("cleared")
        unlocked=true
        if hard:mark("hard_clear")
        var bracket="hard" if hard else "normal"
        if not best[bracket] or best[bracket]>rules.turn:best[bracket]=rules.turn
        if quick:save_profile()
        else:
            settle_growth("cleared",105,8)
            snapshot("Main",Vector3(.55,0,3.6))

func award_dew(count:int,note:String):
    var gained=add("dew",count)
    var line="星露草 +%d"%gained if gained else "星露草已满"
    if not result.is_empty():result.pocket=line
    warm_reward=line+"    ·    "+note

func close_battle(won:bool):
    if not won and not won_before:
        rest()
        warm_reward="炉火旅店收留了你   ·   体力和魔力已回满"
    celebration=won_before and encounter not in ["spirit","moth","owl","ray"] and not Guide.SPECIES.has(encounter)
    encounter=""
    sentinel=false
    ambush=false
    hard=false
    retrying=false
    battle_start={}

const PROFILE="user://lantern_trip_v1.cfg"
func save_profile():
    if Score.testing:return
    if not write_trip(PROFILE):notifications.append("旅程记录写入失败，请检查磁盘空间")

func write_trip(path:String) -> bool:
    # Write a complete snapshot before retiring the previous good slot.
    var config=ConfigFile.new()
    config.set_value("adventure","version",4)
    config.set_value("adventure","dawn",unlocked)
    config.set_value("adventure","best",best)
    config.set_value("adventure","relay",relay.history())
    config.set_value("adventure","camp",saved)
    if config.save(path+".tmp")!=OK:return false
    var file=ProjectSettings.globalize_path(path)
    var dir=DirAccess.open(file.get_base_dir())
    if not dir:return false
    if FileAccess.file_exists(path) and dir.rename(file,file+".bak")!=OK:return false
    return dir.rename(file+".tmp",file)==OK

func restore_profile():
    if Score.testing:return
    if not read_trip(PROFILE) and read_trip(PROFILE+".bak"):
        notifications.append("已从上次的备用记录恢复旅程")

func read_trip(path:String) -> bool:
    var config=ConfigFile.new()
    if config.load(path)!=OK or config.get_value("adventure","version",0) not in [1,2,3,4]:return false
    var data=config.get_value("adventure","camp",{})
    if not data is Dictionary:return false
    if not data.is_empty():
        if not MAPS.has(data.get("place","")) or not data.get("flags") is Dictionary:return false
        if not data.get("bag") is Dictionary or not data.get("opened") is Array:return false
        if not data.get("medals",[]) is Array:return false
        for key in ["x","z","hp","mp","clock"]:
            if not (data.get(key) is int or data.get(key) is float) or not is_finite(float(data[key])):return false
        for id in ITEMS:
            if not data.bag.get(id) is int:return false
        var height=data.get("y",0.)
        var revision=config.get_value("adventure","version")
        if not (height is int or height is float) or not is_finite(height):return false
        var point=Vector3(data.x,height,data.z)
        if revision>=4 and data.place in Geo.HOME:
            for key in ["world_x","world_y","world_z"]:
                if not (data.get(key) is int or data.get(key) is float) or not is_finite(float(data[key])):return false
            var p=Vector3(data.world_x,data.world_y,data.world_z)
            if not Geo.BOUNDS.grow(.4).has_point(Vector2(p.x,p.z)) or p.y<-.56 or p.y>16.:return false
            if p.distance_to(Geo.location(data.place,point))>.002 or Geo.region(p,data.place)!=data.place:return false
            # ConfigFile parses decimal scalars as doubles. Restore both
            # validated Vector3 snapshots at their original float precision.
            # Subtracting a 180 m offset would lose low bits of a local spawn.
            save_world_point(data,p)
        else:
            var limit=Atlas.EXTENT.get(data.place,Vector2(10,8))
            if absf(data.x)>limit.x or absf(data.z)>limit.y or height<-.12 or height>8.:return false
            if data.place in Geo.HOME:save_world_point(data,Geo.location(data.place,point))
        # Keep the old point too, for local quest and interior coordinates.
        data.x=point.x
        data.z=point.z
        if data.has("y"):data.y=point.y
        if config.get_value("adventure","version")<3:
            var old_kit=Ledger.new()
            old_kit.load_saved(data.get("kit",{}))
            var growth=Growth.new()
            growth.inherit_camp(load("res://scripts/overland/survey.gd"),data,old_kit)
            data.growth=growth.snapshot()
            data.inherited=true
        elif not data.get("growth") is Dictionary or not data.growth.get("xp") is int:return false
    unlocked=config.get_value("adventure","dawn",false)==true
    var records=config.get_value("adventure","best",{})
    if records is Dictionary:
        for key in best:
            if records.get(key) is int:best[key]=maxi(0,records[key])
    relay.restore(config.get_value("adventure","relay",{}),data.get("flags",{}).has("owl"))
    saved=data
    return true

func resume_trip():
    if saved.is_empty():return
    fresh()
    letters.restore(saved.get("letters",{}))
    kit.load_saved(saved.get("kit",{}))
    hero.restore(saved.get("growth",{}))
    if saved.get("inherited",false):
        notifications.append("旧旅程已继承    ·    Lv.%d    ·    星辉天赋点 +%d"%[hero.rank,hero.points()])
    hp=clampi(int(saved.get("hp",HP)),1,HP)
    mp=clampi(int(saved.get("mp",MP)),0,MP)
    for id in ITEMS:bag[id]=clampi(int(saved.bag.get(id,0)),0,9)
    for k in saved.flags:mark(k)
    for id in saved.opened:
        if REWARDS.has(id) and not opened.has(id):opened.append(id)
    medals=saved.get("medals",[]).duplicate()
    pin_id=str(saved.get("pin_id",""))
    pin_place=str(saved.get("pin_place",""))
    letters.refresh_pin(self)
    var records=saved.get("bells",{})
    if records is Dictionary:
        for k in Atlas.OUTDOORS:
            if records.get(k) is int and records[k]>0:best_laps[k]=records[k]
    clock=float(saved.get("clock",0))
    var travel=get_node("/root/Travel")
    var path=Atlas.PATH[saved.place]
    travel.change(path,false,Vector3(saved.get("x",0.),saved.get("y",0.),saved.get("z",0.)),Vector2.DOWN,true)
