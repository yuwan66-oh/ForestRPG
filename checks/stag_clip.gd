extends "res://checks/stag.gd"
## One continuous 1x input-only take. No edge-case fixtures, chart overlays
## or camera overrides. Only Movie Maker sets the frame clock.
const LOCATION = "res://checks/stag/film/"
var rgb
var stems

func _process(delta):
    if stems:stems.drain()
    return super(delta)

func _finalize():
    if rgb:rgb.close()

func wait_turn(cap:=670):
    await super(cap)
    await frames(29)

func run():
    if not check(rendered and in_movie and OS.has_feature("movie"),"run with Movie Maker"):
        done("STAG CLIP")
        return
    prepare_motion()
    rgb=load("res://checks/rgb.gd").new()
    rgb.begin(root,LOCATION)
    stems=load("res://checks/stems.gd").new()
    stems.begin(score,LOCATION)
    await play()
    await frames(30)
    check(Engine.time_scale==1. and current_scene.rules.turn==7,"six unaccelerated turns")
    check(impulses==10 and current_scene.contact_count==2,"complete performance")
    check(sight.clear_view(),"camera misses all crowns")
    stems.end()
    var file=FileAccess.open("res://checks/stag/take.json",FileAccess.WRITE)
    file.store_string(JSON.stringify({"events":evidence,"beats":trace,"ticks":ticks,"pass":not failed},"  "))
    file.close()
    done("STAG CLIP")
