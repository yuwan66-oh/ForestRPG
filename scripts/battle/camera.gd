extends Camera3D

# The resting shot always shares the exploration pitch. Only battle inserts orbit.
const HOME = Vector3(0,1.96,-.26)
const RANGE = 20.7
var framing := HOME
var yaw := 0.0
var pitch := -29.0
var radius := RANGE
var aperture := .038
var shake := 0.0
var focal := RANGE
var tween: Tween
var clock := 0.0
var result_time := -1.0

func _ready():
    snap()

func snap():
    if tween and tween.is_valid(): tween.kill()
    result_time = -1.0
    framing = home_target()
    yaw = 0.0
    pitch = -29
    radius = home_distance()
    aperture = .038
    shake = 0
    focal = radius
    _process(0)

func _process(delta):
    clock += delta
    # A slow, shallow drift continues under the results. It affects neither
    # the input plane nor the world camera and ignores combat fast-forward.
    var pan := 0.0
    var dolly := 0.0
    if result_time >= 0.0 and Score.motion:
        result_time += delta/Engine.time_scale
        pan = sin(result_time*.54)*1.92
        dolly = sin(result_time*.75)*.44
    rotation_degrees = Vector3(pitch,yaw+pan,0)
    position = framing + basis.z*(radius-dolly)
    position += (basis.x*sin(111*clock)+basis.y*cos(83*clock)*.65)*shake*(1. if Score.motion else .16)
    shake = move_toward(shake,0.0,delta*.64)
    var width := 4.1 if aperture < .05 else 1.72
    attributes.dof_blur_near_distance = focal-width
    attributes.dof_blur_far_distance = focal+width
    attributes.dof_blur_amount = aperture

func glide(center:Vector3, distance:float, orbit:float, tilt:float, blur:float, seconds:float):
    if tween and tween.is_valid(): tween.kill()
    # In a close-up the owl's crown extends above the antler framing.
    if Journey.encounter=="owl" and center.x< -1.9:
        center.y+=.61
        distance+=1.23
    if not Score.motion:
        orbit*=.45
        tilt=lerpf(-29.,tilt,.74)
    tween = create_tween().set_parallel().set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
    tween.tween_property(self,"framing",center,seconds)
    tween.tween_property(self,"radius",distance,seconds)
    tween.tween_property(self,"yaw",orbit,seconds)
    tween.tween_property(self,"pitch",tilt,seconds)
    tween.tween_property(self,"aperture",blur,seconds)
    tween.tween_property(self,"focal",distance,seconds)

func home_target():
    return Vector3(0,2.08,-.26) if Journey.encounter=="owl" else HOME

func home_distance():
    return 22.14 if Journey.encounter=="owl" else RANGE

func wide(duration=.44):
    glide(home_target(),home_distance(),0,-29,.038,duration)

func cast(hero:bool):
    if hero:
        glide(Vector3(3.05,1.24,1.13),9.77,-15,-19,.079,.48)
    elif Journey.encounter=="spirit":
        glide(Vector3(-2.77,1.48,-.71),10.9,16,-16,.072,.48)
    else:
        glide(Vector3(-3.62,2.06,-.81),15.87,14,-15,.068,.46)

func brace():
    glide(Vector3(-2.02,1.67,-.58),16.16,-10,-14,.058,.4)

func follow_rush():
    glide(Vector3(1.86,1.79,1.05),14.66,-4,-13,.054,.3)

func full_stature(seconds:float):
    # Make room for the raised crown before the guard actually returns.
    glide(Vector3(-3.69,2.13,-.86),15.91,10,-14,.057,seconds)

func impact(hero:bool,low:=false):
    if hero:
        glide(Vector3(2.06,1.34,1),12.7,16,-23,.078,.33)
    elif Journey.encounter=="spirit":
        glide(Vector3(-2.98,1.42,-.71),10.8,-9,-19,.063,.33)
    elif low:
        glide(Vector3(-3.88,1.91,-.8),15.12,-7,-14,.059,.33)
    else:
        full_stature(.33)
