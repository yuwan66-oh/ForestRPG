extends Node
## An eight-pose wing cycle independent of the stag's five painted stances.
const SHEET=preload("res://assets/characters/frontier/luna.png")
var actor:Node3D
var art:Sprite3D
var stage
var rules
var beat:="idle"
var time:=0.
var phase:=0.
var recoil:=5.
var home:Vector3
var reach:Vector3
var lift:=0.
var pulse:OmniLight3D
var row=0
var hit_count=0

static func dress(sprite:Sprite3D,unit:float):
    sprite.texture=SHEET
    sprite.pixel_size=unit
    sprite.offset=Vector2.ZERO
    sprite.hframes=8
    sprite.vframes=3
    sprite.billboard=BaseMaterial3D.BILLBOARD_FIXED_Y
    sprite.alpha_cut=SpriteBase3D.ALPHA_CUT_DISCARD
    sprite.texture_filter=BaseMaterial3D.TEXTURE_FILTER_NEAREST
    sprite.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
    sprite.shaded=false
    sprite.modulate=Color(1.16,1.18,1.25)
    sprite.frame=0

func setup(arena):
    actor=arena.boss
    art=arena.deer
    home=actor.position
    reach=arena.player.position-Vector3(2.39,0.,.32)
    stage=arena.stage
    rules=arena.rules
    dress(art,.03475)
    art.position.y=2.81
    pulse=stage.light(home+Vector3.UP*2.12,Color("72dbef"),2.7,4.84)
    rest()
    _process(0.)

func _process(dt):
    time+=dt
    recoil+=dt
    var power=1. if Score.motion else .37
    var weak=rules.shield==0
    var red=beat in ["awakening","warning","cast"] or (stage.phase>.5 and beat!="rise")
    row=2 if weak else (1 if red else 0)
    phase+=dt*(5. if weak else (16. if beat in ["cast","warning","lunge"] else 10.3))
    art.frame=row*8+(int(phase)%8)
    var shake=exp(-10.3*recoil)*cos(19.7*recoil)
    var flash=Color(1.09,1.16,1.19)*maxf(0.,1.-recoil*7.)
    var rest_y=2.38 if weak else 2.81
    var breathing=sin(time*2.43)
    art.modulate=Color(1.13,1.16,1.21)+flash
    art.modulate.a=1.
    art.position.x=(-.32*shake+.08*sin(time*1.96))*power
    art.position.y=rest_y+(lift+.119*breathing+.091*shake)*power
    art.rotation.z=(.031*sin(time*2.1)+.09*shake+(.084 if weak else 0.))*power
    var hue=Color("9cfdf0").lerp(Color("e85ac5"),stage.phase)
    pulse.light_energy=(.56 if weak else 2.1+.73*sin(time*4.92))
    pulse.light_color=hue
    stage.shadow.scale=Vector3.ONE*(.89-.071*breathing)
    hue.a=.055 if weak else .139+.042*breathing
    stage.halo.material_override.set_shader_parameter("tint",hue)

func hit():
    hit_count+=1
    recoil=0.
    if rules.shield==0:beat="stunned"

func rest():
    beat="idle"
    lift=0.
    actor.position=home

func rise():
    beat="rise"
    lift=-.43
    await create_tween().tween_property(self,"lift",0.,.38).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT).finished
    rest()

func roar(awakening:bool):
    lift=.08
    beat="awakening" if awakening else "warning"

func casting():
    beat="cast"

func windup():
    beat="windup"
    var t=create_tween().set_parallel().set_trans(Tween.TRANS_SINE)
    t.tween_property(self,"lift",.46,.41)
    t.tween_property(actor,"position",home+Vector3(-.31,0,0),.41)
    await t.finished

func lunge():
    beat="lunge"
    var t=create_tween().set_parallel().set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
    t.tween_property(actor,"position",reach,.29)
    t.tween_property(self,"lift",-.67,.29)
    await t.finished
    beat="contact"

func retreat():
    beat="withdraw"
    var t=create_tween().set_parallel().set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
    t.tween_property(actor,"position",home,.49)
    t.tween_property(self,"lift",0.,.49)
    await t.finished
    rest()
