extends "res://checks/seven_trek.gd"
## One run of the input pilot, plus reading time and a last trip to see
## the fireworks. The game remains in control of all camera and combat cuts.
const REEL="res://checks/seven/reel/"
const PAUSES={"departure":90,"ship_log":60,"stalk_crab":23,"skirmish_crab":53,
    "post_0":68,"caught_Harbor":93,"market":89,"blazing":66,"moon_amber":119,
    "found_drowned":49,"last_sun":49,"moonlit":95,"fest_0":32,"fest_26":116,
    "supper":76,"hearth":67,"chime_-1":37,"clockface":93,"frost":78,"new_dawn":74,
    "ten":85,"unlocked":69,"six_lands":126,"post_all":60,"campfire":50,"zenith":60}
var cues={}
var marks={}
var current_battle
var former_event=""
var audio
var tap
var finale=false

func note(label):
    var i=marks.get(label,0)+1
    marks[label]=i
    cues[label+("_"+str(i) if i>1 else "")]=ticks

func _process(dt):
    if audio:audio.drain()
    if is_instance_valid(current_battle) and current_battle.event!=former_event:
        former_event=current_battle.event
        note("owl_"+former_event)
    return super(dt)

func run():
    in_movie=OS.has_feature("movie")
    if in_movie:
        tap=load("res://checks/seven_rgb.gd").new()
        tap.begin(root,REEL)
        audio=load("res://checks/stems.gd").new()
        audio.begin(score,REEL)
    await super()

func log_step(label):
    super(label)
    note(field().place+"_"+label.replace(" ","_"))

func key(code):
    if is_instance_valid(actor) and current_scene and str(current_scene.name)=="Harbor":
        var f=field()
        if f.fishing and f.fishing.phase=="bite" and code==KEY_E and f.fishing.rarity==2:
            note("bite")
            await frames(32)
        if f.mode=="desk" and code in [KEY_E,KEY_D,KEY_DOWN,KEY_2]:
            await frames(14)
        if f.festival and code==KEY_N:note("sunset")
    await super(code)

func shot(label):
    note(label)
    if label in PAUSES:await frames(PAUSES[label])
    if label=="post_0_1":await frames(40)
    if label=="last_sun":await frames(19)
    if label=="clockface":
        await key(KEY_V)
        await frames(91)
        note("tower_wide")
        await frames(112)
        await key(KEY_V)
        await frames(55)
    if label=="home":await encore()

func encore():
    if failed:return
    finale=true
    await cross("Harbor")
    if failed:return
    await key(KEY_N)
    await goto_xz(26,4.66)
    await run_line(Vector3(26.,0.,8.32))
    await crossing()
    await trial()
    if failed:return
    if not check(field().festival.evening,"night crossing"):return
    await key(KEY_V)
    await frames(71)
    check(await wait_for(func():return field().festival.since<.23,270),"fireworks")
    note("celebrate")
    await frames(370)
    await key(KEY_V)
    await frames(21)

func trial():
    if failed:return
    var place=field().place
    await super()
    if failed:return
    if place=="Ridge":await frames(20)

func cast_line(n=1):
    if failed:return
    if field().place=="Harbor":
        await frames(43)
        await key(KEY_V)
        await frames(91)
        note("quay")
        await frames(125)
        await key(KEY_V)
        await frames(55)
    await super(n)

func win_fight(limit=38):
    if failed:return
    var r=current_scene.rules
    if not r.owl:
        await super(limit)
        return
    current_battle=current_scene
    if current_scene.hud.speed>1.:await key(KEY_F)
    await frames(41)
    note("first_move")
    await fight_step(0)
    if failed:return
    await frames(23)
    note("overdrive")
    for i in 3:
        await key(KEY_E)
        await frames(15)
    await key(KEY_7)
    await wait_turn(780)
    await frames(36)
    if failed:return
    check(r.shield==0 and r.state=="choose","stagger")
    await fight_step(2,mini(r.bp,3))
    await frames(22)
    if r.state=="choose":
        if r.intent().damage==0:await fight_step(9)
        if failed:return
        check(r.charging and r.intent().damage>100,"midnight counter")
        await fight_step(8)
        if not failed:await super(limit)
    await frames(11)
    check(r.state=="victory" and r.phase==2 and r.breaks>=1,"owl on film")

func _finalize():
    if tap:tap.close()

func done(_tag):
    if audio:
        audio.end()
        audio=null
    check(trophies.size()==60 and checked==144 and fights.size()==8 and near_misses.is_empty() and finale,"one playthrough plus an encore")
    var f=FileAccess.open("res://checks/seven/feature.json",FileAccess.WRITE)
    f.store_string(JSON.stringify({"ticks":ticks,"cues":cues,"full":not failed,"movie":in_movie,
        "graphics":rendered,"leaps":checked,"progress":book.percent(),"gates":gates,"encounters":fights},"  "))
    f.close()
    print("PLAYTHROUGH ",ticks," ",checked," jumps ",gates," entrances recording ",in_movie)
    super("FEATURE")
