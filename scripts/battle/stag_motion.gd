extends Node
## Sole owner of the stag's drawing, stance, shadow and rune light.
## A shield break has priority over the pending awakening and a held spell.
enum Pose { IDLE, ATTACK, CAST, ROAR, WEAK }
const IMAGES = [
    preload("res://assets/characters/boss/stag.png"),
    preload("res://assets/characters/boss/stag_attack.png"),
    preload("res://assets/characters/boss/stag_cast.png"),
    preload("res://assets/characters/boss/stag_roar.png"),
    preload("res://assets/characters/boss/stag_break.png")
]
const WIND = preload("res://assets/sprites/stag_wind.png")
const PAPER = preload("res://scripts/battle/stag.gdshader")
const STANCES = [1.0, 1.51, 1.18, 1.25, 1.48]
# Offsets from the two outer supporting hooves measured in tools/build_stag_actions.py.
const ORIGIN_X = [3.5, .25, 0., .25, 0.]
var art:Sprite3D
var actor:Node3D
var stage
var rules
var home:Vector3
var contact:Vector3
var paper:ShaderMaterial
var pose := -1
var beat := ""
var clock_s := 0.
var age := 0.
var since_hit := 100.
var hit_count := 0
var recoil := 0.
var glow := 0.
var lean := 0.
var lift := 0.

func setup(arena):
    art=arena.deer
    actor=arena.boss
    stage=arena.stage
    rules=arena.rules
    home=actor.position
    # Stop at the lantern, before the lowered muzzle covers the traveller.
    contact=arena.player.position-Vector3(2.88,0,.1)
    paper=ShaderMaterial.new()
    paper.shader=PAPER
    paper.set_shader_parameter("wind_mask",WIND)
    art.material_override=paper
    art.flip_h=false
    art.position.y=.024
    art.extra_cull_margin=1.
    rest()

func change(next:int, action:String):
    if rules.shield==0 and next!=Pose.WEAK:
        return
    if pose!=next:
        pose=next
        art.texture=IMAGES[pose]
        art.offset=Vector2(ORIGIN_X[pose],273.5)
        paper.set_shader_parameter("offset_pixels",art.offset)
        paper.set_shader_parameter("pose_tex",art.texture)
        paper.set_shader_parameter("pose_id",pose)
        stage.shadow.scale.x=STANCES[pose]
    beat=action
    age=0.
    update_paper()

func rest():
    actor.position=home
    lean=0.
    lift=0.
    change(Pose.IDLE,"idle")

func hit():
    hit_count+=1
    since_hit=0.
    if rules.shield==0 and pose!=Pose.WEAK:
        change(Pose.WEAK,"stunned")
    else:
        update_paper()

func rise():
    lift=1.
    change(Pose.IDLE,"rise")
    var t=create_tween()
    t.tween_property(self,"lift",0.,.36).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
    await t.finished
    rest()

func roar(awakening:bool):
    change(Pose.ROAR,"awakening" if awakening else "warning")

func casting():
    change(Pose.CAST,"cast")

func windup():
    change(Pose.ATTACK,"windup")
    var t=create_tween().set_parallel().set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
    t.tween_property(actor,"position",home-(contact-home).normalized()*.34,.41)
    t.tween_property(self,"lean",-.98,.41)
    await t.finished

func lunge():
    change(Pose.ATTACK,"lunge")
    var t=create_tween().set_parallel().set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
    t.tween_property(actor,"position",contact,.29)
    t.tween_property(self,"lean",1.,.23)
    await t.finished
    change(Pose.ATTACK,"contact")

func retreat():
    change(Pose.ATTACK,"withdraw")
    var t=create_tween().set_parallel().set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
    t.tween_property(actor,"position",home,.47)
    t.tween_property(self,"lean",-.25,.33)
    await t.finished
    rest()

func _process(delta):
    clock_s+=delta
    age+=delta
    since_hit+=delta
    update_paper()

func update_paper():
    var amount=1. if Score.motion else .38
    # The game clock, including this spring and rune pulse, stops on contact.
    recoil=exp(-since_hit*9.6)*cos(22.*since_hit) if since_hit<.46 else 0.
    var pulse=.5+.5*sin(clock_s*2.27)
    var aura=Color("45f4bd").lerp(Color("ad75ff"),stage.phase)
    aura.a=.062+.027*pulse
    glow=.16+.15*pulse
    match pose:
        Pose.ATTACK:
            glow=.65+.35*pulse
            aura.a=.057
        Pose.CAST:
            glow=1.65+1.1*sin(3.*minf(age,.55))+.38*pulse
            aura=Color(.18,1.,.82,.18+.04*pulse)
        Pose.ROAR:
            var surge=.5+.5*cos(age*8.4)
            glow=1.05+surge*1.8
            aura.a=.115+surge*.106
        Pose.WEAK:
            glow=.016
            aura.a=.012
    stage.halo.material_override.set_shader_parameter("tint",aura)
    paper.set_shader_parameter("clock_s",clock_s)
    paper.set_shader_parameter("motion",amount)
    paper.set_shader_parameter("flash",.88*pow(maxf(0.,1.-since_hit/.14),2.))
    paper.set_shader_parameter("recoil",recoil*amount)
    paper.set_shader_parameter("lean",lean*amount)
    paper.set_shader_parameter("lift",lift*amount)
    paper.set_shader_parameter("glow",glow)
    paper.set_shader_parameter("opacity",1.-art.transparency)
