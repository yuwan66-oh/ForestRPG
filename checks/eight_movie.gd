extends "res://checks/eight_journey.gd"
## The cut comes from the full input-only campaign. Pause on readable decisions,
## not in flight. Both rehearsal and Movie Maker go through identical game inputs.
const REEL="res://checks/eight/reel/"
const STILL={"first_victory":104,"plan_1_2":56,"plan_0_2":49,"plan_0_3":54,
    "plan_0_4":62,"plan_0_5":94,"plan_1_5":79,"route_stars_0":112,"route_stars_12":46,
    "tower_4_receipt":180,"journey_best":155,"fest_26":90,"six_lands":88,"clockface":44}
var audio
var tap
var cues={}
var counts={}
var focus
var prefix:=""
var motion:=""
var held_title=false
var offline_draw:=false
var recovered:=0
var sync_error:=false

func note(label):
    var i=counts.get(label,0)+1
    counts[label]=i
    cues[label+("_"+str(i) if i>1 else "")]=ticks

func _process(dt):
    # A minimized window can skip rendering whole transitions. Movie Maker
    # keeps mixing those ticks. Only draw when one callback was actually missed.
    if offline_draw and tap:
        if tap.frame_count==ticks-1:
            RenderingServer.force_draw(false,dt)
            recovered+=1
        if tap.frame_count!=ticks and not sync_error:
            sync_error=true
            check(false,"recording desynchronized at %d draws"%tap.frame_count)
    if audio:audio.drain()
    if is_instance_valid(focus) and focus.event!=motion:
        motion=focus.event
        note(prefix+"_"+motion)
    return super(dt)

func run():
    in_movie=OS.has_feature("movie")
    if in_movie:
        offline_draw="offscreen" in OS.get_cmdline_user_args()
        if offline_draw:
            root.unfocusable=true
            root.mode=Window.MODE_MINIMIZED
        tap=load("res://checks/seven_rgb.gd").new()
        tap.begin(root,REEL)
        audio=load("res://checks/stems.gd").new()
        audio.begin(score,REEL)
    await super()

func log_step(label):
    super(label)
    note(field().place+"_"+label.replace(" ","_"))

func enter(id):
    await super(id)
    if failed or id!="BossArena":return
    focus=current_scene
    var r=focus.rules
    prefix="depth"+str(r.vault) if r.vault else (r.species if not r.sentinel else game.wild_region+"_elite")
    motion=""
    note(prefix+"_fight")
    if r.sentinel and not r.vault:await frames(80)
    if game.hero.rank==1:await frames(55)

func key(code):
    if not held_title and current_scene and current_scene.name=="Title":
        held_title=true
        await frames(102)
        note("begin")
    var after=""
    if current_scene and current_scene.name!="BossArena" and current_scene.name!="Title":
        var f=field()
        var where=String(current_scene.name)
        if code==KEY_K and f.mode=="free":
            note("log_"+where)
            after="log"
        elif code==KEY_G and is_instance_valid(f.pulse) and f.pulse.cooldown<=0:
            note(where+"_pulse")
            if game.pin_id=="watch":
                note(where+"_roam")
                after="pulse"
        elif code==KEY_E and f.mode=="free":
            note("engage_"+str(f.nearby))
            if f.nearby=="ore_0":after="extract"
        elif f.mode=="forge" and code==KEY_E:
            note("strike_"+str(f.wardrobe.slot)+"_"+str(f.wardrobe.tier))
            after="forge"
        elif f.mode=="tower" and code==KEY_E:
            note("check_dial")
            await frames(55)
        elif f.mode=="talent" and code==KEY_Y:
            note("reset")
            after="refund"
    await super(code)
    match after:
        "forge":await frames(84)
        "refund":await frames(57)
        "log":await frames(64 if game.hero.xp>0 else 131)
        "pulse":await frames(36)
        "extract":await frames(90)

func click(x,y,button=MOUSE_BUTTON_LEFT):
    var talent=current_scene and current_scene.name=="HearthInn" and field().mode=="talent"
    var hunt=current_scene and String(current_scene.name) in BEAST.WATCH and field().mode=="hunts"
    if talent:note("kindle")
    if hunt:note("track_"+String(current_scene.name))
    await super(x,y,button)
    if talent:await frames(16)
    if hunt:await frames(10)

func shot(label):
    note(label)
    if label in STILL:await frames(STILL[label])

func command(skill,n,_tag=""):
    if game.zenith.active and game.zenith.last() and current_scene.rules.turn==1:
        await key(KEY_L)
        note("specials")
        await frames(126)
        await key(KEY_ESCAPE)
        await frames(16)
    await frames(18)
    note(prefix+"_use"+str(skill))
    await super(skill,n)
    await frames(18)

func _finalize():
    if tap:
        print("Synchronized ",tap.frame_count," RGB ticks · ",recovered," offscreen redraws")
        tap.close()

func done(tag):
    if audio:
        audio.end()
        audio=null
    check(tag=="WAYFARER" and trophies.size()==60 and checked==134 and game.hero.rank==20
        and game.hero.ascents==1 and paid==735 and climbs.size()==4 and game.hero.sentinels.size()==6,"complete playthrough")
    var f=FileAccess.open("res://checks/eight/feature.json",FileAccess.WRITE)
    f.store_string(JSON.stringify({"ticks":ticks,"cues":cues,"full":not failed,"movie":in_movie,
        "graphics":rendered,"leaps":checked,"progress":book.percent(),"gates":gates,"tower":climbs},"  "))
    f.close()
    print("CAMPAIGN ",ticks," ticks, ",cues.size()," cues, ",checked," jumps, ",gates," entrances, recording ",in_movie)
    super("FEATURE")
