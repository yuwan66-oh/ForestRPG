extends SceneTree
var failed=false
func _initialize(): run.call_deferred()
func check(cond,info):
    if not cond:failed=true;push_error(info)
func frames(n):
    for i in n:await process_frame
func run():
    var score=root.get_node("Score")
    for pair in [["res://main.tscn","meadow"],["res://scenes/forest_trail.tscn","dusk"],["res://scenes/boss_arena.tscn","antlers"]]:
        change_scene_to_file(pair[0])
        await scene_changed
        await frames(3)
        check(score.theme==pair[1] and score.current.playing and score.current.volume_linear<.44,"new music fade in "+pair[1])
        await frames(55)
        check(score.current.volume_linear>.8,"fade complete")
        print(score.theme," played ",score.current.get_playback_position())
        if pair[1]=="antlers":break
        var p=current_scene.get_node("Player")
        var surface=[]
        for v in [Vector3(0,0,3.6),Vector3(1,0,5.2),Vector3(4,0,11),Vector3(0,0,-4)]:
            surface.append(p.surface(v))
        print("Surface ",surface)
        if pair[1]=="meadow":
            check(surface[0]=="slate" and surface[1]=="earth" and surface[2]=="grass","town steps")
        else:check(surface[1]=="timber","bridge step")
        Input.action_press("move_right")
        await frames(28)
        Input.action_release("move_right")
        check(p.steps>=1 and score.last_sound.begins_with(p.last_surface),"footstep cadence")
        var path="res://checks/journey/audio_"+pair[1]+".png"
        if DisplayServer.get_name()!="headless":
            await RenderingServer.frame_post_draw
            check(root.get_texture().get_image().save_png(path)==OK,path)
    var v=score.current
    var t=v.get_playback_position()
    check(is_equal_approx(score.bank.antlers.get_length(),score.bank.crown.get_length()),"sample counts")
    score.awaken()
    await frames(80)
    check(score.current==v and v.playing and score.battle.get_sync_stream_volume(1)>-.1 and score.rise>.99,"phase continuity")
    print("Stems synchronized ",t," to ",v.get_playback_position())
    score.music=0
    score.sounds=0
    score.apply_options()
    check(AudioServer.is_bus_mute(score.music_bus) and AudioServer.is_bus_mute(score.fx_bus),"mute")
    score.music=8
    score.sounds=6
    score.apply_options()
    check(not AudioServer.is_bus_mute(score.music_bus) and not AudioServer.is_bus_mute(score.fx_bus),"unmute")
    print("AUDIO FAILED" if failed else "AUDIO PASS")
    root.get_node("Score").finish(1 if failed else 0)
