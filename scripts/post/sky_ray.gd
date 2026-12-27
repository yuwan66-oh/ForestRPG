extends "res://scripts/battle/moth.gd"
## Six distinct silhouettes, with a different eight-frame wing cycle per pose.
const RAY=preload("res://assets/characters/boss/ten_ray.png")
const REST=0
const SPELL=1
const DIVE=2
const SUNRISE=3
const WEARY=4
const STORM=5
var used_rows={}
var flight:=0.

func setup(arena):
    actor=arena.boss
    art=arena.deer
    home=actor.position
    reach=arena.player.position-Vector3(2.43,0,.47)
    stage=arena.stage
    rules=arena.rules
    art.texture=RAY
    art.hframes=8
    art.vframes=6
    art.pixel_size=.0222
    art.texture_filter=BaseMaterial3D.TEXTURE_FILTER_NEAREST
    art.offset=Vector2.ZERO
    art.billboard=BaseMaterial3D.BILLBOARD_FIXED_Y
    art.alpha_cut=SpriteBase3D.ALPHA_CUT_DISCARD
    art.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
    art.shaded=false
    pulse=stage.light(home+Vector3.UP*2.1,Color("5cf8f7"),2.6,5.57)
    rest()
    _process(0.)

func _process(dt):
    var amount=1. if Score.motion else .31
    time+=dt
    flight+=dt*amount
    recoil+=dt
    var broken=rules.shield==0
    row=SUNRISE if stage.phase>.49 or beat=="awakening" else REST
    if beat=="cast":row=STORM if rules.charging else SPELL
    if beat=="warning" or (rules.charging and beat=="idle"):row=STORM
    if beat in ["windup","contact","lunge"]:row=DIVE
    if broken:row=WEARY
    used_rows[row]=true
    phase+=dt*[7.2,12.,14.,8.,4.3,14.][row]*(.68+.32*amount)
    art.frame=row*8+int(phase)%8
    var bounce=cos(recoil*20.9)*exp(-recoil*9.68)
    var flash=maxf(0.,1.-recoil*7.7)
    art.modulate=Color(1.12,1.15,1.14)+Color(.92,.83,.80)*flash
    art.modulate.a=1.
    var elevation=1.85 if broken else 2.61
    var drift=sin(flight*2.48)*(.061 if broken else .142)
    art.position=Vector3(-.46*bounce+.15*cos(flight*1.64),lift+drift+.093*bounce,0.)*amount+Vector3.UP*elevation
    art.rotation.z=amount*(.078*bounce+.064*sin(flight*1.77)+(-.13 if row==DIVE else .0))
    var tint=Color("68e9ff").lerp(Color("ffb15d"),stage.phase)
    if row==STORM:tint=Color("ff6386")
    pulse.position=actor.position+Vector3.UP*(1.9+drift)
    pulse.light_color=tint
    pulse.light_energy=.71 if broken else 2.1+sin(time*4.1)*.36
    stage.shadow.scale=Vector3.ONE*(.98-drift*.56)
    tint.a=.04 if broken else .13+.027*sin(time*2.)
    stage.halo.material_override.set_shader_parameter("tint",tint)
