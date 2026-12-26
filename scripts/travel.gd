extends CanvasLayer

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
const LODGE="res://scenes/snow_inn.tscn"
const GATES = {"NorthExit": TRAIL, "SouthExit": TOWN, "AltarGate": ARENA}
const TITLES = {TOWN: "森荫镇", TRAIL: "荧光林道", ARENA: "古树遗迹", TITLE:"",INN:"炉火旅店",HIGH:"微风高地",CAVE:"苍苔秘谷",BAKE:"麦香工坊",
    HARBOR:"琥珀湖畔",RIDGE:"霜星雪岭",WATCH:"守灯人的小屋",LODGE:"雪松驿站"}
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
    if busy or body != gate.get_parent().get_node("Player") or gate.get_parent()!=get_tree().current_scene:
        return
    if body.recovering:return
    if gate.has_meta("route"):
        var row=gate.get_meta("route")
        body.set_physics_process(false)
        await change(Atlas.PATH[row[3]],true,Vector3(row[4],0,row[5]),Vector2(0,-signf(row[5])) if row.size()>6 else Vector2(-signf(row[4]),0))
        return
    if not GATES.has(String(gate.name)): return
    body.set_physics_process(false)
    await change(GATES[String(gate.name)],true)

func clear_caption():
    if caption and caption.is_valid():caption.kill()
    title.modulate.a=0.0

func change(path:String, at_gate:=false, spawn=null, look:=Vector2.DOWN, restoring:=false, at_black:Callable=Callable()):
    if busy or not TITLES.has(path):return
    var salute=Journey.celebration and path==TOWN
    busy=true
    clear_caption()
    await create_tween().tween_property(shade,"modulate:a",1.0,.35).finished
    # Keep the old floor and its receipt immutable while the HUD fades away.
    if at_black.is_valid():at_black.call()
    var result=get_tree().change_scene_to_file(path)
    var player=null
    if result==OK:
        await get_tree().scene_changed
        var world=get_tree().current_scene
        if path!=ARENA and path!=TITLE:
            player=world.get_node("Player")
            player.set_physics_process(false)
            if at_gate:
                player.position=world.get_node("Arrival").position
            if spawn is Vector3:
                if restoring:
                    # Runtime obstacles built in _ready need a physics sync.
                    # The fade remains opaque and input stays locked.
                    await get_tree().physics_frame
                    player.position=preload("res://scripts/overland/checkpoint.gd").resolve(player,spawn,player.position)
                else:player.position=spawn
            player.mark_spawn(player.position)
            player.face(Vector2.UP if path==TRAIL and at_gate and spawn==null else look)
        if path!=TITLE:world.get_node("Camera3D").snap()
        title.text=TITLES[path]
        if salute:title.text=""
        if path==ARENA and Journey.Guide.SPECIES.has(Journey.encounter):
            title.text=Journey.MAPS[Journey.wild_region]+("    ·    偷袭成功" if Journey.ambush else ("    ·    守望精英" if Journey.sentinel else "    ·    巡游遭遇"))
        if path==ARENA and Journey.encounter=="spirit":title.text="林间遭遇"
        if path==ARENA and Journey.encounter=="owl":title.text="星钟之巅  ·  霜冠古鸮"
        if path==ARENA and Journey.encounter=="moth":title.text="秘守  ·  月潮羽蛾"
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
