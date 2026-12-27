extends CanvasLayer

const OVERWORLD="res://scenes/overworld.tscn"
const Geo=preload("res://scripts/overworld/geography.gd")
var destination:=""
var gleam:=ColorRect.new()
var fades:=0
var warps:=0
var skirmish
var field_battles:=0
const TOWN = "res://main.tscn"
const TITLE = "res://scenes/title.tscn"
const INN = "res://scenes/hearth_inn.tscn"
const TRAIL = "res://scenes/forest_trail.tscn"
const ARENA = "res://scenes/boss_arena.tscn"
const Atlas=preload("res://scripts/overland/atlas.gd")
const HIGH="res://scenes/windward.tscn"
const CAVE="res://scenes/tidevault.tscn"
const BAKE="res://scenes/bakehouse.tscn"
const HARBOR="res://scenes/harbor.tscn"
const RIDGE="res://scenes/ridge.tscn"
const WATCH="res://scenes/watchroom.tscn"
const ARCHIVE="res://scenes/archive.tscn"
const LODGE="res://scenes/snow_inn.tscn"
const GATES = {"AltarGate": ARENA}
const TITLES = {TOWN: "森荫镇", TRAIL: "荧光林道", ARENA: "古树遗迹", TITLE:"",INN:"炉火旅店",HIGH:"微风高地",CAVE:"苍苔秘谷",BAKE:"麦香工坊",
    HARBOR:"琥珀湖畔",RIDGE:"霜星雪岭",WATCH:"守灯人的小屋",LODGE:"雪松驿站",ARCHIVE:"无址书库"}
var busy := false
var shade := ColorRect.new()
var title := Label.new()
var caption: Tween
var modules:Dictionary={}
## An instantiated GLB keeps its meshes alive but not the PackedScene. Hold
## templates across transitions so a 180-tree forest only decodes its oak once.
func cached(path:String):
    if not modules.has(path):modules[path]=load(path)
    return modules[path]
func _ready():
    layer = 90
    add_child(shade)
    shade.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
    shade.color = Color.BLACK
    shade.modulate.a = 0
    shade.mouse_filter = Control.MOUSE_FILTER_IGNORE
    add_child(gleam)
    gleam.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
    gleam.mouse_filter=Control.MOUSE_FILTER_IGNORE
    gleam.material=ShaderMaterial.new()
    gleam.material.shader=preload("res://scripts/overworld/gleam.gdshader")
    gleam.modulate.a=0.
    add_child(title)
    title.mouse_filter = Control.MOUSE_FILTER_IGNORE
    title.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_WIDE)
    title.offset_top = -106
    title.offset_bottom = -46
    title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
    title.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
    var font := SystemFont.new()
    font.font_names = PackedStringArray(["Microsoft YaHei","SimHei","Noto Sans CJK SC"])
    title.add_theme_font_override("font",font)
    title.add_theme_font_size_override("font_size",26)
    title.add_theme_constant_override("outline_size",8)
    title.add_theme_color_override("font_outline_color",Color("151527"))
    title.add_theme_color_override("font_color",Color("ffe4a6"))
    title.modulate.a = 0


func cross(body, gate):
    var world=get_tree().current_scene
    if busy or not world or body!=world.get_node_or_null("Player"):return
    if body.recovering or not GATES.has(String(gate.name)):return
    if world.name=="Overworld" and world.field.mode!="free":return
    body.set_physics_process(false)
    await change(GATES[String(gate.name)],true)

func caption_at(id:String,fade_time:=.32):
    clear_caption()
    title.offset_top=-106
    title.offset_bottom=-46
    title.text=Geo.LABELS[id]
    caption=create_tween()
    caption.tween_property(title,"modulate:a",1.,fade_time)
    caption.tween_interval(1.18)
    caption.tween_property(title,"modulate:a",0.,.56)

func fast_travel(world,id:String,spawn,look):
    busy=true
    warps+=1
    clear_caption()
    var f=world.field
    f.lock(true)
    if f.chart and f.chart.visible:
        f.chart.hide()
        f.chart.launching=false
    var flash=create_tween()
    flash.tween_property(gleam,"modulate:a",.78,.12)
    await flash.finished
    var site=spawn if spawn is Vector3 else Atlas.STATIONS[id]+Vector3(-1.04,0,1.01)
    world.arrive(id,Geo.location(id,site),look)
    Score.scene_music()
    caption_at(id)
    create_tween().tween_property(gleam,"modulate:a",0.,.36)
    world.field.lock(false)
    busy=false
    Journey.checkpoint()

func clear_caption():
    if caption and caption.is_valid():caption.kill()
    title.modulate.a=0.0

# Patrol fights temporarily own the viewport. The overworld and its physics
# stay mounted; no SceneTree change, black shutter or re-building of sectors.
func field_battle(world,path:String,spawn,look):
    busy=true
    clear_caption()
    await create_tween().tween_property(gleam,"modulate:a",.82,.145).finished
    var f=world.field
    if skirmish:
        skirmish.get_parent().remove_child(skirmish)
        skirmish.queue_free()
        skirmish=null
    if path==ARENA:
        field_battles+=1
        world.hide()
        f.get_parent().hide()
        world.get_node("WorldEnvironment").environment=null
        skirmish=cached(ARENA).instantiate()
        add_child(skirmish)
        skirmish.cam.make_current()
        skirmish.cam.snap()
        var intro=Journey.MAPS[f.place]+("    ·    偷袭成功" if Journey.ambush else ("    ·    守望精英" if Journey.sentinel else "    ·    巡游遭遇"))
        if Journey.encounter=="spirit":intro="林间遭遇"
        title.offset_top=-219
        title.offset_bottom=-159
        title.text=intro
        title.modulate.a=1.
        caption=create_tween()
        caption.tween_interval(.92)
        caption.tween_property(title,"modulate:a",0.,.31)
    else:
        world.get_node("WorldEnvironment").environment=world.climate.env
        world.show()
        world.cam.make_current()
        if f.patrol and Journey.has("spirit"):
            f.patrol.queue_free()
            f.patrol=null
        for mob in f.roamers+[f.sentinel]:
            mob.sleeping=maxf(0.,Journey.sleep_until.get(mob.id,0.)-Journey.clock)
            mob.armed=false
            if mob.sleeping>0.:
                mob.hide()
                mob.glow.hide()
        var local=spawn if spawn is Vector3 else Vector3(.55,0,3.6)
        world.arrive(destination,Geo.location(destination,local),look)
        world.field.get_parent().show()
        caption_at(destination,.14)
        world.field.arrive()
        world.field.lock(false)
        Journey.checkpoint()
    Score.scene_music()
    Score.quiet=false
    await create_tween().tween_property(gleam,"modulate:a",0.,.19).finished
    busy=false

func change(path:String, at_gate:=false, spawn=null, look:=Vector2.DOWN, restoring:=false, at_black:Callable=Callable()):
    if busy or not TITLES.has(path):return
    destination=Geo.from_path(path)
    var source=get_tree().current_scene
    var wild=Journey.encounter=="spirit" or Journey.encounter in Journey.Guide.SPECIES
    if source and source.name=="Overworld" and (skirmish or (path==ARENA and wild and not Journey.zenith.active and not Journey.relay.active)):
        await field_battle(source,path,spawn,look)
        return
    if not restoring and source and source.name=="Overworld" and not destination.is_empty():
        await fast_travel(source,destination,spawn,look)
        return
    fades+=1
    var salute=Journey.celebration and path==TOWN
    busy=true
    clear_caption()
    await create_tween().tween_property(shade,"modulate:a",1.0,.35).finished
    # Keep the old floor and its receipt immutable while the HUD fades away.
    if at_black.is_valid():at_black.call()
    var result=get_tree().change_scene_to_file(OVERWORLD if not destination.is_empty() else path)
    var player=null
    if result==OK:
        await get_tree().scene_changed
        var world=get_tree().current_scene
        if path!=ARENA and path!=TITLE:
            player=world.get_node("Player")
            player.set_physics_process(false)
            var continent=world.name=="Overworld"
            var p=player.position
            if continent and destination!="Main":
                p=Geo.location(destination,Atlas.STATIONS[destination]+Vector3(-1.04,0,1.01))
            if spawn is Vector3:
                var point=Geo.location(destination,spawn)
                if restoring:
                    # The complete terrain, bodies and unlocked bridge must have
                    # reached physics before a historic point can be trusted.
                    await get_tree().physics_frame
                    p=preload("res://scripts/overland/checkpoint.gd").resolve(player,point,p)
                else:p=point
            if continent:world.arrive(destination,p,look)
            else:
                player.mark_spawn(p)
                player.face(look)
        if path!=TITLE and world.name!="Overworld":world.get_node("Camera3D").snap()
        title.text=TITLES[path]
        if salute:title.text=""
        if path==ARENA and Journey.Guide.SPECIES.has(Journey.encounter):
            title.text=Journey.MAPS[Journey.wild_region]+("    ·    偷袭成功" if Journey.ambush else ("    ·    守望精英" if Journey.sentinel else "    ·    巡游遭遇"))
        if path==ARENA and Journey.encounter=="spirit":title.text="林间遭遇"
        if path==ARENA and Journey.encounter=="owl":title.text="星钟之巅  ·  霜冠古鸮"
        if path==ARENA and Journey.encounter=="moth":title.text="秘守  ·  月潮羽蛾"
        if path==ARENA and Journey.encounter=="ray":title.text="夜航灯台  ·  折夜"
        if path==ARENA and Journey.relay.active:
            title.text="苍林连战   ·   第 %d 战    %s"%[Journey.relay.leg+1,Journey.relay.NAMES[Journey.relay.leg]]
        if path==ARENA and Journey.zenith.active:
            var vault=Journey.zenith
            title.text="星穹深渊   ·   "+vault.ROOMS[vault.index]+"    "+vault.NAMES[vault.index]
        title.offset_top=-219 if path==ARENA else -106
        title.offset_bottom=title.offset_top+60
        title.modulate.a=1
        caption=create_tween()
        caption.tween_interval(1.05)
        caption.tween_property(title,"modulate:a",0.0,.4)
    else:
        push_error("Scene load failed: "+path)
        if at_gate:player=get_tree().current_scene.get_node("Player")
    await create_tween().tween_property(shade,"modulate:a",0.0,.35).finished
    if player:
        player.set_physics_process(true)
        Journey.checkpoint()
    Score.quiet=false
    busy=false
