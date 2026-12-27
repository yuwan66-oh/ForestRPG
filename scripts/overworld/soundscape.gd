extends RefCounted
## Two- or three-way equal-power fades at junctions. Voices with negligible
## gain keep their playhead paused. Turning round does not restart the tune.
var tracks={}
var voices={}
var weather={}
var gains={}
var mix={}
var peak_delta:=0.

func attach(audio,world):
    for id in world.zones:tracks[id]=audio.THEMES[id]
    tracks.Festival="seven_lanterns"
    for id in tracks:
        var song=tracks[id]
        var v=audio.current if song==audio.theme and audio.current else audio.voice("Score")
        if v!=audio.current:
            v.stream=audio.bank[song]
            v.volume_db=-80.
        voices[id]=v
        gains[id]=v.volume_linear
    for k in ["six_drops","six_wind"]:
        var v=audio.voice("Foley")
        v.stream=audio.bank[k]
        v.volume_db=-80.
        weather[k]=v
    tick(audio,world,0.)

func release(audio):
    for v in voices.values():
        if v!=audio.current:audio.retire(v)
    for v in weather.values():audio.retire(v)

func tune(v,target,rate,audible):
    var level=lerpf(v.volume_linear,target,rate)
    if level<.00021 and target<.00021:
        if audible and v.playing:v.stream_paused=true
        v.volume_db=-80.
        return 0.
    if audible:
        if v.stream_paused:v.stream_paused=false
        if not v.playing:v.play()
    v.volume_linear=level
    return level

func tick(audio,world,delta):
    var state=world.climate
    mix=state.weights.duplicate()
    var night=maxf(0.,state.last_lanterns)
    mix.Festival=mix.Harbor*night
    mix.Harbor*=1.-night
    var named="Festival" if world.region=="Harbor" and night>.5 else world.region
    audio.current=voices[named]
    audio.theme=tracks[named]
    var rate=1.-exp(-delta*4.05)
    for id in tracks:
        var target=.86*sqrt(mix[id])
        var out=tune(voices[id],target,rate,audio.audible)
        peak_delta=maxf(peak_delta,absf(out-gains[id]))
        gains[id]=out
    var wind=.103*mix.Main+.24*(mix.Harbor+mix.Festival+mix.Ridge+mix.Windward)
    tune(weather.six_wind,wind,rate,audio.audible)
    tune(weather.six_drops,.103*mix.ForestTrail+.26*mix.Tidevault,rate,audio.audible)
