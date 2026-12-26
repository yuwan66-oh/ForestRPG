extends "res://scripts/battle/moth.gd"
## Share the windup / lunge / recovery beats, with a separate 48-pose atlas.
const OWL=preload("res://assets/characters/boss/seven_owl.png")
const REST=0
const SPELL=1
const DIVE=2
const RISE=3
const BREAK=4
const CHIME=5
var used_rows={}

static func feathers(sprite:Sprite3D,scale_px:float):
    sprite.texture=OWL
    sprite.hframes=8
    sprite.vframes=6
    sprite.pixel_size=scale_px
    sprite.texture_filter=BaseMaterial3D.TEXTURE_FILTER_NEAREST
    sprite.offset=Vector2.ZERO
    sprite.billboard=BaseMaterial3D.BILLBOARD_FIXED_Y
    sprite.alpha_cut=SpriteBase3D.ALPHA_CUT_DISCARD
    sprite.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
    sprite.shaded=false
    sprite.modulate=Color(1.15,1.19,1.24)
    sprite.frame=0

func setup(arena):
    actor=arena.boss
    art=arena.deer
    home=actor.position
    reach=arena.player.position-Vector3(2.62,0.,.56)
    stage=arena.stage
    rules=arena.rules
    feathers(art,.02195)
    pulse=stage.light(home+Vector3.UP*2.16,Color("53cdff"),2.6,5.46)
    rest()
    _process(0.)

func _process(dt):
    var amount=1. if Score.motion else .29
    time+=dt
    recoil+=dt
    var broken=rules.shield==0
    row=RISE if stage.phase>.49 or beat=="awakening" else REST
    if beat=="cast":row=CHIME if rules.charging else SPELL
    if beat=="warning" or (rules.charging and beat=="idle"):row=CHIME
    if beat in ["lunge","contact","windup"]:row=DIVE
    if broken:row=BREAK
    used_rows[row]=true
    var rate=[8.,13.,16.,9.,4.,14.][row]
    phase+=dt*rate*(.76+.24*amount)
    art.frame=row*8+int(phase)%8
    var bounce=cos(recoil*21.6)*exp(-recoil*9.56)
    var hit_flash=maxf(0.,1.-recoil*7.7)
    var shade=Color(.93,.94,1.04) if broken else Color(1.1,1.12,1.15)
    art.modulate=shade+Color(.82,.77,.83)*hit_flash
    art.modulate.a=1.
    art.position.y=(2.68 if broken else 2.93)+(lift+.084*sin(time*2.14)+bounce*.06)*amount
    art.position.x=amount*(-.41*bounce+.068*sin(time))
    art.rotation.z=amount*(.081*bounce+.027*sin(1.93*time)+(.116 if row==DIVE else 0.))
    var tint=Color("66eaff").lerp(Color("bf8dfd"),stage.phase)
    if row==CHIME:tint=Color("ff858f")
    pulse.position=actor.position+Vector3.UP*1.92
    pulse.light_color=tint
    pulse.light_energy=.61 if broken else 2.15+sin(time*4.3)*.34
    stage.shadow.scale=Vector3.ONE*(.98-.073*sin(time*2.1))
    tint.a=.046 if broken else .12+.028*sin(time*2.08)
    stage.halo.material_override.set_shader_parameter("tint",tint)

func rise():
    beat="rise"
    lift=-.22
    await create_tween().tween_property(self,"lift",0.,.49).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT).finished
    rest()
