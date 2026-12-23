extends "res://checks/driver.gd"
var stems
var rgb
func _process(delta):
    if stems:stems.drain()
    return super(delta)
func run():
    stems=load("res://checks/stems.gd").new()
    var where="res://checks/journey/test-take/"
    rgb=load("res://checks/rgb.gd").new()
    rgb.begin(root,where)
    stems.begin(score,where)
    await load_at(travel.TITLE)
    await frames(35)
    await key(KEY_DOWN)
    await key(KEY_DOWN)
    await frames(31)
    await shot("movie_test")
    stems.end()
    done("TAKE")

func _finalize():
    if rgb:rgb.close()
