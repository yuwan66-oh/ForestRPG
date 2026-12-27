extends Node
## Scene-spanning music and ambience. The two combat stems always advance
## together. Only their gains change when the stag awakens.
const OPTIONS="user://lantern_options.cfg"
const AUDIO="res://assets/audio/journey/"
const THEMES={"Archive":"ten_pages","Main":"meadow","Title":"meadow","HearthInn":"meadow","Bakehouse":"meadow",
    "Harbor":"seven_amber","Watchroom":"seven_amber","Ridge":"seven_polar","SnowInn":"seven_polar",
    "ForestTrail":"dusk","Windward":"six_meadowwind","Tidevault":"six_nocturne","BossArena":"antlers"}
var music:=8
var sounds:=8
var quality:=2
var motion:=true
var music_bus:int
var fx_bus:int
var bank={}
var current:AudioStreamPlayer
var theme:=""
var battle:AudioStreamSynchronized
var lunar:AudioStreamSynchronized
var tower:AudioStreamSynchronized
var flight:AudioStreamSynchronized
var weather:AudioStreamPlayer
var rise:=0.0
var blend:Tween
var ambient:AudioStreamPlayer
var near_water:=0.0
var effects:Array[AudioStreamPlayer]=[]
var next_fx:=0
var last_sound:=""
var landscape
var players
var quiet:=false
var audible:=DisplayServer.get_name()!="headless" or OS.has_feature("movie")
var ending:=false
var testing:="res://checks/" in " ".join(OS.get_cmdline_args())

func _ready():
    process_mode=Node.PROCESS_MODE_ALWAYS
    music_bus=bus("Score")
    fx_bus=bus("Foley")
    var limiter=AudioEffectHardLimiter.new()
    limiter.ceiling_db=-1.2
    AudioServer.add_bus_effect(0,limiter)
    for n in 8: effects.append(voice("Foley"))
    for id in ["meadow","dusk","antlers","crown","brook","fireplace","six_meadowwind","six_nocturne","six_luna","six_eclipse","six_drops","six_wind",
        "seven_amber","seven_polar","seven_hours","seven_strike","seven_lanterns","ten_flight","ten_squall","ten_pages"]:
        var stream=load(AUDIO+id+".ogg")
        stream.loop=true
        bank[id]=stream
    battle=AudioStreamSynchronized.new()
    battle.stream_count=2
    battle.set_sync_stream(0,bank.antlers)
    battle.set_sync_stream(1,bank.crown)
    lunar=AudioStreamSynchronized.new()
    lunar.stream_count=2
    lunar.set_sync_stream(0,bank.six_luna)
    lunar.set_sync_stream(1,bank.six_eclipse)
    tower=AudioStreamSynchronized.new()
    tower.stream_count=2
    tower.set_sync_stream(0,bank.seven_hours)
    tower.set_sync_stream(1,bank.seven_strike)
    flight=AudioStreamSynchronized.new()
    flight.stream_count=2
    flight.set_sync_stream(0,bank.ten_flight)
    flight.set_sync_stream(1,bank.ten_squall)
    set_rise(0)
    load_options()
    get_tree().scene_changed.connect(scene_music)
    get_tree().auto_accept_quit=false

func _notification(what):
    if what==NOTIFICATION_WM_CLOSE_REQUEST and is_inside_tree():finish()

func finish(code:=0):
    if ending:return
    ending=true
    if audible:
        # Keep the mixer alive while voices fade, then let it drain before
        # tearing down the driver (also necessary with offline Movie Maker).
        get_tree().paused=true
        var t=create_tween().set_pause_mode(Tween.TWEEN_PAUSE_PROCESS)
        t.tween_method(func(v):AudioServer.set_bus_volume_db(0,v),0.,-61.,.14)
        await t.finished
        for v in get_tree().root.find_children("*","AudioStreamPlayer",true,false):
            v.stop()
            v.stream=null
        for j in 10:await get_tree().process_frame
    get_tree().quit(code)

func bus(id:String) -> int:
    if AudioServer.get_bus_index(id)<0:
        AudioServer.add_bus()
        AudioServer.set_bus_name(AudioServer.bus_count-1,id)
    return AudioServer.get_bus_index(id)

func voice(channel:String) -> AudioStreamPlayer:
    var v=AudioStreamPlayer.new()
    add_child(v)
    v.bus=channel
    return v

func load_options():
    var config=ConfigFile.new()
    if not testing and config.load(OPTIONS)==OK:
        music=clampi(int(config.get_value("mix","music",8)),0,10)
        sounds=clampi(int(config.get_value("mix","sounds",8)),0,10)
        quality=clampi(int(config.get_value("view","quality",2)),0,2)
        motion=bool(config.get_value("view","motion",true))
    apply_options()

func save_options():
    var config=ConfigFile.new()
    config.set_value("mix","music",music)
    config.set_value("mix","sounds",sounds)
    config.set_value("view","quality",quality)
    config.set_value("view","motion",motion)
    return config.save(OPTIONS)

func apply_options():
    for pair in [[music_bus,music],[fx_bus,sounds]]:
        AudioServer.set_bus_mute(pair[0],pair[1]==0)
        AudioServer.set_bus_volume_db(pair[0],linear_to_db(maxf(.0001,pow(pair[1]/10.,1.35))))
    apply_view(Travel.skirmish if Travel and Travel.skirmish else get_tree().current_scene)

func apply_view(world):
    if not world:return
    if world.name=="Title":world=world.get_node("Town")
    var light=world.get_node_or_null("Sun")
    if light:light.shadow_enabled=quality>0
    var environment=world.get_node_or_null("WorldEnvironment")
    if environment:
        var env=environment.environment
        env.ssao_enabled=quality>=2
        env.glow_enabled=quality>0
    var cam=world.get_node_or_null("Camera3D")
    if cam and cam.attributes:
        cam.attributes.dof_blur_near_enabled=quality>0
        cam.attributes.dof_blur_far_enabled=quality>0

func retire(v:AudioStreamPlayer):
    if is_instance_valid(v):
        var out=v.create_tween()
        out.tween_property(v,"volume_linear",0.,.68).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN)
        out.tween_callback(v.queue_free)

func scene_music():
    if ending:return
    var world=Travel.skirmish if Travel and Travel.skirmish else get_tree().current_scene
    if not world:return
    apply_view(world)
    if world.name=="Overworld":
        if not landscape:
            retire(weather)
            weather=null
            retire(ambient)
            ambient=voice("Foley")
            ambient.stream=bank.brook
            ambient.volume_db=-80.
            if audible:ambient.play()
            if theme not in THEMES.values() or theme in ["ten_pages","antlers","six_luna","seven_hours","ten_flight"]:
                retire(current)
                current=null
            landscape=preload("res://scripts/overworld/soundscape.gd").new()
            landscape.attach(self,world)
        return
    if landscape:
        landscape.release(self)
        landscape=null
    var name_id=String(world.name)
    var song=THEMES.get(name_id,"")
    if song=="seven_amber" and Journey.has("starlit") and Journey.has("cape") and Journey.has("chart_table"):song="seven_lanterns"
    if song=="antlers" and Journey.encounter=="moth":song="six_luna"
    if song=="antlers" and Journey.encounter=="owl":song="seven_hours"
    if song=="antlers" and Journey.encounter=="ray":song="ten_flight"
    retire(ambient)
    retire(weather)
    weather=null
    ambient=null
    near_water=0.
    if name_id in ["Windward","Tidevault","ForestTrail","Main","Harbor","Ridge"]:
        weather=voice("Foley")
        weather.stream=bank.six_drops if name_id in ["Tidevault","ForestTrail"] else bank.six_wind
        weather.volume_db=-80
        if audible:weather.play()
        var target=.262 if name_id in ["Windward","Tidevault","Ridge","Harbor"] else .103
        weather.create_tween().tween_property(weather,"volume_linear",target,.85)
    if name_id in ["Title","Main","ForestTrail","HearthInn","Windward","Tidevault","Bakehouse","Harbor","SnowInn","Watchroom","Archive"]:
        ambient=voice("Foley")
        ambient.stream=bank.fireplace if name_id in ["HearthInn","Bakehouse","SnowInn","Watchroom","Archive"] else bank.brook
        ambient.volume_db=-80
        if audible:ambient.play()
    if song in ["antlers","six_luna","seven_hours","ten_flight"]:
        if blend and blend.is_valid():blend.kill()
        set_rise(1. if Journey.hard else 0.)
    play_theme(song)

func play_theme(song):
    if theme==song:return
    retire(current)
    current=null
    theme=song
    if theme!="":
        current=voice("Score")
        match theme:
            "antlers":current.stream=battle
            "six_luna":current.stream=lunar
            "seven_hours":current.stream=tower
            "ten_flight":current.stream=flight
            _:current.stream=bank[theme]
        current.volume_db=-80
        if audible:current.play()
        current.create_tween().tween_property(current,"volume_linear",.86,.84).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)

func reunion():
    play_theme("meadow")
    cue("songbirds",-7.)

func _process(delta):
    if not ambient:return
    var world=get_tree().current_scene
    var target=0.
    if landscape and world and world.name=="Overworld":landscape.tick(self,world,delta)
    if world and world.name=="Title":target=.10
    elif world and world.has_node("Player"):
        var p=world.get_node("Player").position
        var id=world.region if world.name=="Overworld" else String(world.name)
        if world.name=="Overworld":p-=world.Geo.HOME[id]
        if id=="ForestTrail":
            target=.49*smoothstep(12.,2.,abs(p.z-6))
        elif id in [&"HearthInn",&"Bakehouse",&"SnowInn",&"Watchroom",&"Archive"]:
            target=.45
        elif id=="Tidevault":target=.4*smoothstep(14.,2.,abs(p.z))
        elif id=="Harbor":target=.48*smoothstep(17.,4.,abs(p.z-13.))
        elif id=="Windward":target=.46*smoothstep(13.,2.,abs(p.z+7))
        else:target=maxf(.34*smoothstep(9.,1.,p.length()),.45*smoothstep(10.,2.,abs(p.z-17.)))
    near_water=lerpf(near_water,target,1-exp(-delta*4))
    ambient.volume_linear=near_water*(.58 if quiet else 1.)

func set_rise(x:float):
    rise=x
    battle.set_sync_stream_volume(0,-1.1*x)
    battle.set_sync_stream_volume(1,linear_to_db(maxf(.0001,x)))
    lunar.set_sync_stream_volume(0,-1.35*x)
    lunar.set_sync_stream_volume(1,linear_to_db(maxf(.0001,x)))
    tower.set_sync_stream_volume(0,-1.6*x)
    tower.set_sync_stream_volume(1,linear_to_db(maxf(.0001,x)))
    flight.set_sync_stream_volume(0,-1.33*x)
    flight.set_sync_stream_volume(1,linear_to_db(maxf(.0001,x)))

func awaken(on:=true):
    if blend and blend.is_valid():blend.kill()
    blend=create_tween()
    blend.tween_method(set_rise,rise,1.0 if on else 0.0,1.12).set_trans(Tween.TRANS_SINE)

func ensemble(host:Node,mask:int):
    if ending or (not players and not mask):return
    if not players:
        players=preload("res://scripts/post/orchestra.gd").new()
        add_child(players)
        players.setup(self)
    players.play(host,mask)

func cue(id:String,db:float=-5.0,pitch:float=1.0):
    if ending:return
    if not bank.has(id):bank[id]=load(AUDIO+id+".wav")
    var v=effects[next_fx]
    next_fx=(next_fx+1)%effects.size()
    v.stream=bank[id]
    v.volume_db=db
    v.pitch_scale=pitch
    if audible:v.play()
    last_sound=id
