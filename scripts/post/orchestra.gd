extends Node
## One sample clock and six gains. Switching instruments never seeks or
## restarts a stem. The field soundtrack keeps playing behind the crossfade.
var score
var player
var section:AudioStreamSynchronized
var mask:=0
var gain:=[0.,0.,0.,0.,0.,0.]
var fade:=0.
var seconds:=0.
var running:=false
var host
var color_bus:int
const TRIM=[1.14,.97,1.17,1.,.72,1.12]

func setup(audio):
    score=audio
    color_bus=audio.bus("Company")
    section=AudioStreamSynchronized.new()
    section.stream_count=6
    for i in 6:
        var layer=load("res://assets/audio/journey/ten_tune%d.ogg"%i)
        layer.loop=true
        section.set_sync_stream(i,layer)
        section.set_sync_stream_volume(i,-80.)
    player=audio.voice("Company")
    player.stream=section
    player.volume_db=-80.
    set_process(false)

func play(owner_node:Node,bits:int):
    if not bits and host!=owner_node:return
    host=owner_node
    mask=bits&63
    if mask:
        if not running:
            seconds=0.
            if score.audible:player.play()
            running=true
        set_process(true)

func _process(dt):
    if score.ending:return
    # P hides the parent for one rendered frame. The music survives the photo.
    if not is_instance_valid(host) or not host.visible:mask=0
    var vol=maxf(.0001,pow(score.music/10.,1.35))
    var lanes=0
    for i in 6:
        var on=mask&(1<<i)
        if on:lanes+=1
        gain[i]=move_toward(gain[i],1. if on else 0.,dt*6.)
        section.set_sync_stream_volume(i,linear_to_db(maxf(.0001,gain[i]*TRIM[i])))
    fade=move_toward(fade,1. if mask else 0.,dt*2.1)
    var cross=smoothstep(0.,1.,fade)
    AudioServer.set_bus_mute(color_bus,score.music==0)
    AudioServer.set_bus_volume_db(color_bus,linear_to_db(vol))
    AudioServer.set_bus_volume_db(score.music_bus,linear_to_db(maxf(.0001,vol*(1.-cross))))
    var trim=1.12-.04*maxi(1,lanes)
    player.volume_linear=lerpf(player.volume_linear,cross*trim,1.-exp(-dt*12.))
    seconds=fmod(seconds+dt,64.)
    if fade==0. and mask==0:
        running=false
        player.stop()
        player.volume_db=-80.
        host=null
        AudioServer.set_bus_volume_db(score.music_bus,linear_to_db(vol))
        set_process(false)
