extends "res://checks/nine_driver.gd"
## Exactly one start placement on the lighthouse. No transform changes, travel
## calls, physics overrides or camera cuts between that point and the clock.
const ROUTE=[
    [18.49,93.65],[25.98,89.03],[26,88.55,"shine"],[26,85.25,"leap"],[26,82.1,"leap"],
    [26,79.08,"leap"],[26,76.32,"leap"],[26,71.6],[20,70.7],[1,70.96],
    [0,68.1],[0,55],[0,41],[0,36.4],[0,27.6,"jump"],
    [0,13],[0.4,6],[2.6,2.8],[2.65,-2.9],[0,-6],
    [0,-18],[0,-32],[0,-39,"jump"],[0,-47],[0,-63.9],
    [0.61,-66.52],[4.6,-64.32],[14,-66.31],[28,-67],[34,-66],
    [34,-55],[37,-51],[37.3,-43.5],[41.5,-36.7],[48,-33],
    [51.25,-28.9],[52.52,-22.3],[58.5,-18.82],[62,-12.97],[69,-13.01],
    [73,-14],[73,-4],[77,1],[91,3.1],[108,4.6],
    [127,4],[132,3.4],[142,5,"jump"],[152,5],[156,0],
    [156,-3.17],[156,-5.9,"leap"],[156,-8.12,"leap"],[156,-10.42,"leap"],[156,-13.25,"leap"],
    [156,-19],[158.41,-25.5],[158.78,-37.25],[151,-37.45],[141,-44],
    [132,-53.9],[119.6,-55.71],[111,-62.2],[100,-54],[91,-56],
    [88,-60],[88,-77],
]
const ORDER=["Harbor","Main","ForestTrail","Windward","Tidevault","Ridge"]
const FRAMES={2:"departure",4:"lightsteps",9:"port",13:"maples",15:"south_bridge",18:"plaza",
    22:"dusk",24:"brook",26:"glade",30:"east_bridge",34:"valley",37:"windmills",42:"golden",
    47:"orchids",52:"stones",58:"saddle",60:"fir",64:"station",66:"ice"}
var began:=0
var started:=false
var traveled:=0.
var steps:=0
var last=Vector3.ZERO
var route_clock=0
var terrain_coverage={}
var stamps=[]
var peaks={"step":0.,"light":0.,"fog":0.,"music":0.,"angle":0.}
var trace_rows=[]
var nameplate=[]
var serial=0
var black=0
var region_ticks=[]
var phase=0
var quality=2
var last_climate=[]
var last_sound={}
var capture=false
var last_cross=0
var in_air=0
var crossed_air=0
var route_launches=0
var errors=[]
var monitor=false
var film=false
var first_frame=0

func press(code):
    for down in [true,false]:
        var msg=InputEventKey.new()
        msg.keycode=code
        msg.physical_keycode=code
        msg.pressed=down
        Input.parse_input_event(msg)
    Input.flush_buffered_events()

func inspect_sky():
    var sun=world.climate.sun
    var fog=world.climate.env
    var color=sun.light_color
    var exposure=Vector3(color.r,color.g,color.b)*sun.light_energy
    var here_now=[exposure,fog.fog_density,sun.rotation_degrees]
    if last_climate:
        peaks.light=maxf(peaks.light,last_climate[0].distance_to(exposure))
        peaks.fog=maxf(peaks.fog,absf(last_climate[1]-fog.fog_density))
        peaks.angle=maxf(peaks.angle,last_climate[2].distance_to(sun.rotation_degrees))
    last_climate=here_now
    var audio=score.landscape
    if audio:
        var levels=audio.gains
        if last_sound:
            for id in levels:peaks.music=maxf(peaks.music,absf(levels[id]-last_sound[id]))
        last_sound=levels.duplicate()
        for id in audio.mix:
            if audio.mix[id]>.89:terrain_coverage[id]=true

func on_sample(delta):
    if not started or failed:return
    inspect_sky()
    if monitor:measure(delta)

func measure(_delta):pass

func examine():
    if current_scene!=world or travel.busy or travel.fades!=black or travel.shade.modulate.a!=0. or changes!=serial or travel.skirmish:
        check(false,"travel/encounter at "+str(last))
        return
    if not check(actor.is_physics_processing() and not actor.recovering and actor.rescues==0 and field().mode=="free","unbroken movement at "+str(actor.position)):return
    if not check(is_equal_approx(cam.rotation_degrees.x,-29.),"pitch"):return
    if actor.airborne:in_air+=1
    var pos=actor.position
    var stride=pos.distance_to(last)
    peaks.step=maxf(peaks.step,stride)
    check(stride<.34,"position continuity "+str([pos,last]))
    traveled+=Vector2(pos.x-last.x,pos.z-last.z).length()
    if not stamps or stamps.back()!=world.region:
        if stamps and actor.airborne:crossed_air+=1
        stamps.append(world.region)
        last_cross=steps
        region_ticks.append([world.region,steps,str(pos),actor.airborne])
        print("CROSS ",region_ticks.back()," progress ",snappedf(traveled,.01))
    if travel.title.modulate.a>.66 and not travel.title.text in nameplate:nameplate.append(travel.title.text)
    if steps%3==0:trace_rows.append([steps,pos.x,pos.y,pos.z,world.region,phase,actor.airborne,actor.ground_kind,world.climate.env.fog_density,score.theme])
    last=pos
    steps+=1

func segment(i):
    var item=ROUTE[i]
    var target=Vector2(item[0],item[1])
    var op=item[2] if item.size()>2 else ""
    var dist=target.distance_to(Vector2(actor.position.x,actor.position.z))
    var limit=ceili(dist*12.)+79
    var land=op=="leap"
    var num=actor.launches
    var jump=land or op=="jump"
    if jump:press(KEY_SPACE)
    for t in limit:
        var offset=target-Vector2(actor.position.x,actor.position.z)
        var reached=offset.length()<(.074 if land or op=="shine" else .18)
        if capture and FRAMES.has(i) and t==mini(18,floori(dist*5.)):
            shot(FRAMES[i])
        if reached:
            if land and (actor.airborne or t<6):release()
            else:
                if op=="shine":press(KEY_G)
                if jump:check(actor.launches==num+1,"input was registered at "+str(i))
                if land:check(actor.is_on_floor() and actor.rescues==0,"real stepping stone")
                return
        else:aim(offset.normalized())
        await physics_frame
        examine()
        if failed:break
    if not failed:
        for j in actor.get_slide_collision_count():
            var hit=actor.get_slide_collision(j)
            print("Collided ",hit.get_collider().get_path()," at ",hit.get_position()," n=",hit.get_normal())
        check(false,"segment "+str(i)+" stopped at "+str(actor.position)+" toward "+str(target))
    if rendered and not in_movie:await shot("obstruction")

func start_at_beacon():
    game.fresh()
    # A legitimate Lv.5 explorer build. Talents and equipment use the same
    # rules, stamina and player speeds as the public build.
    var hero=game.hero
    hero.xp=hero.threshold(5)
    for k in [hero.Stars.CLOAK,hero.Stars.LUCK,hero.Stars.BREEZE]:check(hero.study(k),"unlock exploration route")
    game.rest()
    score.quality=quality
    await enter("Harbor",Atlas.bell_landing("Harbor",5))
    if failed:return
    check(actor.is_on_floor() and absf(actor.position.y-5.77)<.025,"summit")
    if film:
        await key(KEY_V)
        await frames(142)
        first_frame=ticks
        print("TAKE_IN ",first_frame)
        check(cam.scenic and cam.panorama>1.18,"opening lighthouse pan")
        if capture:await shot("film_open")
        await frames(50)
        await key(KEY_V)
        await frames(142)
    else:await frames(96)
    if capture:await shot("beacon")
    await physics_frame
    last=actor.position
    serial=changes
    black=travel.fades
    route_launches=actor.launches
    began=ticks
    started=true
    examine()
    print("WALK_START ",began," floor ",actor.position)
    Input.action_press("sprint")

func itinerary():
    await start_at_beacon()
    if failed:return
    for i in range(1,ROUTE.size()):
        if failed:break
        phase=i
        await segment(i)
    release()
    Input.action_release("sprint")
    if not failed:
        for i in 51:
            await physics_frame
            examine()
            if failed:break
    started=false
    print("WALK_END ",ticks," step count ",steps," frame range ",began,"..",ticks," changes ",changes-serial," black ",travel.fades-black)
    print("ROUTE ",stamps," coverage ",terrain_coverage," jumps ",actor.launches-route_launches," air ",crossed_air," length ",traveled," peaks ",peaks)
    if not failed:
        check(stamps==ORDER and changes==serial and travel.fades==black and travel.warps==0 and travel.field_battles==0,"order and world identity")
        check(terrain_coverage.size()==6 and nameplate.size()>=5,"six biomes and title ribbons")
        check(in_air>286 and crossed_air>0 and actor.launches-route_launches>=11 and actor.is_on_floor(),"physical route")
        check(traveled>480 and actor.steps>550 and steps<60*90,"distance and pace")
        check(world.fields.Harbor.pulse.activations>0,"pulse bridge")
        if not monitor:check(peaks.light<.08 and peaks.fog<.00046 and peaks.angle<1.9 and peaks.music<.031,"environment and sound continuity")
        if capture:await shot("arrival")
    var ended=ticks
    if film and not failed:
        await key(KEY_V)
        for j in 111:
            await physics_frame
            check(changes==serial and travel.fades==black and current_scene==world and not actor.recovering,"one take")
        print("TAKE_OUT ",ticks)
        check(cam.scenic and cam.vista>10.7 and ticks-first_frame<5400,"closing view")
        if capture:await shot("film_close")
    var report={"stamps":region_ticks,"peak":peaks,"coverage":terrain_coverage,"labels":nameplate,"air":crossed_air,
        "start":began,"end":ended,"ticks":steps,"metres":traveled,"jumps":actor.launches-route_launches,
        "rescues":actor.rescues,"fades":travel.fades-black,"scene_changes":changes-serial,"warps":travel.warps,
        "fields":travel.field_battles,"samples":trace_rows}
    save_report("hike" if not monitor else "hike_"+str(quality),report)

func _process(dt):
    on_sample(dt)
    return super(dt)

func run():
    cutoff=11500
    capture=rendered and not in_movie
    film=in_movie or "dress" in OS.get_cmdline_user_args()
    await itinerary()
    done("HIKE")
