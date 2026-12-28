extends "res://checks/ten_ray.gd"
## Passive master-bus readback, after the limiter. An independent signal check,
## never a replacement for measuring OS output with the native probe.
var mic:AudioEffectCapture
var rate:int
var marks:={}
var bus_index:int
var label:String

func begin():
    mic=AudioEffectCapture.new()
    mic.buffer_length=42.
    rate=int(AudioServer.get_mix_rate())
    bus_index=AudioServer.get_bus_effect_count(0)
    check(bus_index>0 and AudioServer.get_bus_effect(0,0) is AudioEffectHardLimiter,"production master limiter")
    AudioServer.add_bus_effect(0,mic)

func note(cue):
    marks[cue]=mic.get_frames_available()/float(rate)
    print(cue," at ",marks[cue])

func wait_audio(seconds):
    var n=ceili(seconds*rate)+mic.get_frames_available()
    check(await wait_for(func():return mic.get_frames_available()>=n,ceil(seconds*240.)+150),"sample clock")

func finish_capture():
    var n=mic.get_frames_available()
    var frames_lost=mic.get_discarded_frames()
    check(frames_lost==0 and n>rate*6 and n<rate*42,"duration and overrun")
    var audio=mic.get_buffer(n)
    AudioServer.remove_bus_effect(0,bus_index)
    var out=FileAccess.open("user://master.f32",FileAccess.WRITE)
    out.store_buffer(audio.to_byte_array())
    out.close()
    save_report("inspect",{"cue":marks,"mode":label,"frames":n,"lost":frames_lost,"rate":rate,
        "driver":AudioServer.get_driver_name(),"theme":score.theme,"audio_bus":AudioServer.get_bus_name(0)})

func listen_archive():
    # Give the title its first rendered frames before entering the library.
    await frames(64)
    begin()
    game.resume_trip()
    await arrive("Archive")
    if failed:return
    check(score.current.playing and score.theme=="ten_pages","library music")
    note("ready")
    await wait_audio(3.24)
    await shot("library")
    await key(KEY_V)
    await wait_audio(1.4)
    await shot("shelves")
    await key(KEY_V)
    await wait_audio(1.)
    await key(KEY_L)
    await key(KEY_B)
    await wait_audio(.6)
    await shot("bookmark")
    await key(KEY_C)
    await key(KEY_L)
    await wait_audio(1.45)

func tunes():
    await key(KEY_L)
    await frames(32)
    begin()
    note("ready")
    await wait_audio(.4)
    note("play")
    await key(KEY_J)
    await wait_audio(4.65)
    check(score.players and score.players.mask==63,"all six")
    await shot("all_six")
    note("mute")
    await key(KEY_5)
    await wait_audio(4.65)
    check(score.players.mask==47,"no drum")
    await shot("no_drum")
    note("rejoin")
    await key(KEY_5)
    await wait_audio(5.12)
    check(score.players.mask==63,"six again")
    await shot("rejoined")

func lamp():
    begin()
    await board()
    if failed:return
    note("ready")
    await wait_audio(3.5)
    note("dive")
    await take(KEY_1)
    note("delivery")
    await take(KEY_3)
    check(r.seals==1,"the matching light attack delivered a seal")
    await wait_audio(1.6)
    await shot("received")

func run():
    cutoff=7500
    label=OS.get_environment("TEN_LISTEN")
    var source=OS.get_environment("TEN_AUDIO_FIXTURE")
    if not check(score.audible and score.testing and AudioServer.get_driver_name()=="Dummy" and rendered,"silent real-time mixer with display"):return done("LISTEN")
    if not check(game.read_trip(source),"test fixture"):return done("LISTEN")
    if label=="library":
        await listen_archive()
    else:
        game.resume_trip()
        await arrive(game.saved.place)
        if failed:return done("LISTEN")
        world=current_scene
        bind_field()
        await frames(64)
        if label=="concert":await tunes()
        elif label=="ray":await lamp()
        else:check(false,"select a case")
    if mic:finish_capture()
    done("LISTEN")
