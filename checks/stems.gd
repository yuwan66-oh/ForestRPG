extends RefCounted
## Optional, passive tap just before the two in-game buses hit the master.
## The game mix remains in Godot's movie WAV. These dry tracks allow clean
## cuts to the playthrough without cutting every bar of the music.
var path="res://checks/journey/film/"
var tracks=[]
var sample_rate=0

func begin(score,folder:="res://checks/journey/film/"):
    path=folder
    DirAccess.make_dir_recursive_absolute(path)
    sample_rate=int(AudioServer.get_mix_rate())
    for bus in [score.fx_bus,score.music_bus]:
        var capture=AudioEffectCapture.new()
        capture.buffer_length=1.2
        var file=FileAccess.open(path+AudioServer.get_bus_name(bus)+".f32",FileAccess.WRITE)
        tracks.append([capture,bus,file])
        AudioServer.add_bus_effect(bus,capture)

func drain():
    for tr in tracks:
        var size=tr[0].get_frames_available()
        if size>0:
            tr[2].store_buffer(tr[0].get_buffer(size).to_byte_array())

func end():
    drain()
    for tr in tracks:
        var audio_bus=tr[1]
        print("Recording ",AudioServer.get_bus_name(audio_bus)," mix ",sample_rate," Hz  stereo frames ",tr[2].get_position()/8," lost ",tr[0].get_discarded_frames())
        if tr[0].get_discarded_frames()>0:push_error("Audio overrun")
        tr[2].close()
        for i in AudioServer.get_bus_effect_count(audio_bus):
            if AudioServer.get_bus_effect(audio_bus,i)==tr[0]:
                AudioServer.remove_bus_effect(audio_bus,i)
                break
    tracks.clear()
