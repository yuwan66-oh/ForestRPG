extends Node3D

const Rules = preload("res://scripts/battle/rules.gd")
const StagMotion = preload("res://scripts/battle/stag_motion.gd")
const HUES=[Color("ffdc85"),Color("ff6733"),Color("fff3aa"),Color("5bffc1"),Color("ffcb77"),Color("86deff"),Color("ffeab9"),Color("9dd9ff"),Color("66fbe7"),Color("ffb863"),Color("ffad59"),Color("88efff")]
var rules=Rules.new()
var busy := false
var awakening_count := 0
var event := "ready"
var hitstop_count := 0
var contact_count := 0
var motion
var dawn
var wick
var stars
var lamp_age:=0.
var ultimate_count:=0
var flash_tween:Tween
@onready var hud = $Overlay/HUD
@onready var stage = $Stage
@onready var fx = $Effects
@onready var cam = $Camera3D
@onready var player = $Player
@onready var boss = $Stag
@onready var hero = $Player/Art
@onready var deer = $Stag/Art
@onready var travel = get_node("/root/Travel")

func _ready():
    dawn=load("res://scripts/battle/dawn.gd").new()
    dawn.name="Dawn"
    $Overlay.add_child(dawn)
    $Overlay.move_child(dawn,0)
    rules.configure(Journey.begin_battle())
    if rules.vault:
        stars=preload("res://scripts/growth/starchart.gd").new()
        stars.glimmer(boss,rules.vault-1)
        stage.light(Vector3(-2.9,3.57,-1.71),Color(rules.Zenith.COLORS[rules.vault-1]),1.64,6.2)
    if rules.staff>1:
        wick=MeshInstance3D.new()
        wick.mesh=QuadMesh.new()
        wick.mesh.size=Vector2.ONE*(1.41 if rules.staff==5 else 1.)
        wick.material_override=ShaderMaterial.new()
        wick.material_override.shader=preload("res://scripts/wick.gdshader")
        preload("res://scripts/player.gd").tune_wick(wick,rules.staff)
        wick.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
        wick.position=Vector3(-.77,1.25,.07)
        player.add_child(wick)
    if not rules.warm:
        if rules.ray:motion=preload("res://scripts/post/sky_ray.gd").new()
        elif rules.owl:motion=preload("res://scripts/battle/owl.gd").new()
        elif rules.elite:motion=load("res://scripts/battle/moth.gd").new()
        else:motion=StagMotion.new()
        motion.name="NightFlight" if rules.ray else "FrostOwl" if rules.owl else ("MoonMoth" if rules.elite else "StagMotion")
        add_child(motion)
        motion.setup(self)
    hud.rules=rules
    hud.choose.connect(play_turn)
    hud.boost_requested.connect(boost)
    hud.cancel_requested.connect(cancel)
    hud.finish.connect(leave)
    hud.cursor_sound.connect(func():fx.sound("select"))
    hud.active=true

func _process(dt):
    if wick:
        lamp_age+=dt
        wick.position=hero.position+Vector3(-.77,1.25,.07)
        wick.visible=rules.hp>0 and hero.visible
        wick.material_override.set_shader_parameter("swing",lamp_age if Score.motion else 0.)
    if Journey.relay.active and hud.outcome=="" and not travel.busy and not busy:
        Journey.relay.start()

func wait(s:float):
    await get_tree().create_timer(s,false).timeout

func boost():
    if busy or travel.busy:return
    if not rules.reserve():
        hud.warn("增压已达上限" if rules.boost>=3 else "BP 不足，下回合回复 1 点")
        return
    fx.sound("boost%d"%rules.boost)
    fx.bless(player.position,HUES[0],true)
    hud.border=1
    hud.warn_time=0
    event="boost"

func cancel():
    if busy or travel.busy:return
    if rules.boost>0:
        fx.sound("select")
        rules.refund()
        hud.border=0
        hud.warn_time=0

func leave(retry:bool):
    if busy or travel.busy or hud.outcome=="": return
    busy=true
    hud.active=false
    Engine.time_scale=1.
    fx.sound("select")
    var won=hud.outcome=="victory"
    if Journey.zenith.active:
        var ascent=Journey.zenith
        if retry:
            var next=ascent.advance.bind(Journey) if won and not ascent.last() else ascent.start.bind(Journey,ascent.return_to)
            await travel.change(travel.ARENA,false,null,Vector2.DOWN,false,next)
        else:
            await travel.change(travel.TOWN,false,ascent.return_to,Vector2.DOWN,false,ascent.leave.bind(Journey))
    elif Journey.relay.active:
        if retry:
            if won and not Journey.relay.last():Journey.relay.advance(Journey)
            else:Journey.relay.restart(Journey,Journey.relay.preset)
            await travel.change(travel.ARENA)
        else:
            Journey.fresh()
            await travel.change(travel.TITLE)
    elif won and retry and (rules.owl or rules.ray):
        Journey.close_battle(true)
        await travel.change(travel.RIDGE,false,Journey.respawn,Vector2.UP)
    elif won and retry and not rules.species.is_empty():
        Journey.close_battle(true)
        await travel.change(Journey.Atlas.PATH[Journey.wild_region],false,Journey.respawn,Vector2.UP)
    elif retry and rules.elite and won:
        Journey.close_battle(true)
        await travel.change(travel.CAVE,false,Journey.respawn,Vector2.UP)
    elif retry and rules.warm and won:
        Journey.close_battle(true)
        await travel.change(travel.TRAIL,false,Journey.respawn,Vector2.UP)
    elif retry:
        Journey.retrying=true
        await travel.change(travel.ARENA)
    else:
        Journey.close_battle(won)
        await travel.change(travel.TOWN)
    # Only reached on a failed load, as a successful transition frees the scene.
    busy=false
    hud.active=true

func blink(sprite:Sprite3D,tint:Color):
    if motion and sprite==deer:
        motion.hit()
        return
    if flash_tween and flash_tween.is_valid():flash_tween.kill()
    sprite.modulate=tint
    flash_tween=sprite.create_tween()
    flash_tween.tween_property(sprite,"modulate",Color(1.25,1.25,1.25),.146)

func floating(text:String,unit:Node3D,color:Color,big:=false,index:=0,note:=""):
    var point=unit.position+Vector3.UP*(2.14 if unit==player else (1.88 if rules.warm else 2.78))
    var pos=cam.unproject_position(point)
    if unit==player:
        if motion and motion.beat=="contact":pos.x+=166
        elif motion and rules.shield==0:pos.x-=302
        else:pos.x-=158
    elif not rules.warm and rules.shield==0 and rules.skill!=rules.DAWN:
        pos.x+=352+(index%3)*64
    else:
        pos.x+=(234 if rules.warm else 285)+(index%3)*88
    pos.y+=(index%3)*35+floor(index/3.)*91
    pos.x=clamp(pos.x,96,1174)
    pos.y=clamp(pos.y,196,478)
    hud.popup(text,pos,color,big,note)

func sunrise(start:Vector3,end:Vector3):
    ultimate_count+=1
    event="vow"
    hud.cinematic=1.
    hud.border=0
    Score.cue("oath",-3.)
    dawn.invoke(cam,start)
    fx.bless(player.position,Color("ffd267"))
    fx.ring(player.position+Vector3.UP*.07,Color("ffe9a1"),2.16,1.)
    cam.glide(Vector3(2.62,1.14,1.21),8.48,-23,-12,.078,.51)
    await wait(.47)
    hud.announce(rules.NAMES[rules.DAWN],.91)
    cam.glide(Vector3(2.84,1.11,1.24),7.96,7,-9,.082,1.13)
    fx.flash(start,Color("ffca64"),3.24,1.12)
    await wait(1.08)
    fx.bolt(start,end,Color("ffdf75"),.41,1.2)
    cam.glide(end+Vector3(.41,0,0),12.7 if not rules.warm else 10.,-6,-14,.055,.39)
    await wait(.42)
    event="daybreak"
    var i=0
    while rules.pending>0:
        var hit=rules.strike()
        dawn.cut(end,i)
        var c=Color("ffe893") if i%2==0 else Color("ffbf50")
        var final=i==5
        fx.scatter(end,c,26 if final else 12,.095 if final else .071,3.14,.39)
        fx.flash(end,c,4.1 if final else 2.65,.24)
        if final:
            fx.ring(boss.position+Vector3.UP*.12,c,4.96,.66)
            fx.skill_impact(2,end,0)
            fx.sound("radiance")
        Score.cue("parry",-5. if final else -10.,.92+i*.106)
        cam.shake=.112 if final else .052
        blink(deer,Color(2.64,2.25,1.92))
        if hit.sigil:skyfall()
        var note=("投递" if rules.ray else "星印") if hit.sigil else ("会心" if hit.critical else (("破防 ×2.5" if rules.Stars.CRACK in rules.nodes else "破防 ×2") if hit.double and i==0 else ""))
        floating(str(hit.damage),boss,Color("ffe29a") if hit.double or final else Color.WHITE,final or hit.double,i,note)
        if hit.reveal:
            hud.flip(hit.slot)
            fx.sound("reveal")
        if hit.breaks:
            await fracture()
            event="daybreak"
        i+=1
        await wait(.19 if rules.pending else .38)
    hud.announce("%d 连击   ·   %d 伤害"%[i,rules.action_damage],.43)
    if motion and rules.stag_hp>0:cam.full_stature(.57)
    await wait(.79)
    hud.cinematic=0.

func skyfall():
    if rules.ray:
        Score.cue("ten_stamp",-4.)
        fx.ring(boss.position+Vector3.UP*1.74,Color("ffd271"),3.24,.69)
    else:Score.cue("eight_node",-6.,1.46)
    fx.ring(player.position+Vector3.UP*.38,Color("a1e8ff"),2.74,.64)
    fx.scatter(player.position+Vector3.UP*.49,Color("aecfff"),24,.067,1.84,.59)

func fracture():
    event="hitstop"
    hitstop_count+=1
    # The pause timer alone processes while paused. No global time scale changes.
    get_tree().paused=true
    await get_tree().create_timer(.105,true,false,true).timeout
    get_tree().paused=false
    cam.shake=.127
    fx.shatter(boss.position+Vector3.UP*(1.45 if rules.warm else 2.58))
    hud.announce("BREAK",.79)
    hud.message="破防  ·  "+rules.short_name+"失去本次行动，下一次出手伤害翻倍"
    if rules.gained_hp or rules.gained_mp:
        fx.bless(player.position,HUES[3],true)
        if rules.gained_hp:hud.message+="   HP +%d"%rules.gained_hp
        if rules.gained_mp:hud.message+="   MP +%d"%rules.gained_mp
    event="break"
    await wait(.98)

func awaken():
    rules.phase_intro_pending=false
    Score.awaken()
    awakening_count+=1
    motion.roar(true)
    hud.cinematic=1.0
    fx.sound("awaken")
    event="awakening"
    var t=create_tween()
    t.tween_property(stage,"phase",1.0,.96).set_trans(Tween.TRANS_SINE)
    cam.glide(Vector3(-3.15,2.14,-.8),15.22,-28,-13,.058,.54)
    await wait(.55)
    cam.glide(Vector3(-3.15,2.08,-.8),14.88,32,-9,.058,1.88)
    cam.shake=.14
    fx.gale(boss.position,true)
    fx.ring(boss.position+Vector3.UP*.11,Color("9b68fc"),5.18,1.09)
    fx.bless(boss.position,Color("65fce8"))
    if rules.ray:
        Score.cue("ten_wing",-3.,.77)
        hud.announce("折夜 · 晨昏交界",1.53)
    elif rules.owl:
        Score.cue("seven_owl",-5.,.81)
        hud.announce(rules.enemy+" · 子夜",1.49)
    else:hud.announce(rules.enemy+(" · 绯月" if rules.elite else " · 觉醒"),1.49)
    await wait(1.04)
    event="aurora"
    await wait(.88)
    hud.cinematic=0.0
    cam.wide()
    await wait(.45)

func play_turn(which:int):
    if busy or travel.busy or rules.state!="choose":return
    Journey.relay.start()
    if not rules.begin(which):
        hud.warn(rules.reason(which))
        return
    busy=true
    travel.clear_caption()
    hud.active=false
    hud.warn_time=0.0
    hud.inventory=false
    hud.lamp_menu=false
    hud.hover_tool=-1
    if which<4:hud.cursor=which
    hud.message="旅人   ·   "+rules.NAMES[which]
    event="cast"
    var start=player.position+Vector3(-1.12,1.38,0)
    var end=boss.position+Vector3(0,1.39 if rules.warm else 2.47,.34)
    if which==rules.DAWN:
        await sunrise(start,end)
    else:
        await ordinary(which,start,end)
    await finish_action()

func ordinary(which:int,start:Vector3,end:Vector3):
    var tint=HUES[which]
    cam.cast(true)
    if which in [rules.BREAD,rules.DEW,rules.FEAST]:
        Score.cue("rest",-5.,1.25)
    elif which in [rules.METEOR,rules.AURORA]:
        Score.cue("eight_summon",-6.,1.13 if which==rules.METEOR else 1.36)
        hud.announce(rules.NAMES[which],.35)
        for j in 3:
            var hue=tint if which==rules.METEOR else HUES[[1,2,7][j]]
            fx.ring(player.position+Vector3.UP*(.08+j*.36),hue,2.21-j*.45,.57+j*.12)
    elif which==rules.THUNDER:Score.cue("seven_glass",-6.,1.31)
    elif which==rules.GUARD:Score.cue("parry",-6.,.78)
    else:fx.sound(["select","flame","radiance","heal"][which])
    fx.bless(player.position,tint)
    var lean=hero.create_tween()
    lean.tween_property(hero,"position:x",.16,.28)
    lean.tween_property(hero,"position:x",-.31,.23)
    lean.tween_property(hero,"position:x",0.0,.29)
    await wait(.49)
    if which==rules.GUARD:
        rules.strike()
        event="guard"
        fx.ward(player.position)
        hud.message="守灯   ·   伤害降低 68%，受击时反击"
        await wait(.56)
    elif which in [3,rules.BREAD,rules.DEW,rules.FEAST]:
        var hit=rules.strike()
        floating("+%d"%hit.heal,player,tint,true)
        var stat="MP" if which==rules.DEW else "HP"
        hud.message="%s   ·   恢复 %d %s"%[rules.NAMES[which],hit.heal,stat]
        if which==rules.FEAST:hud.message+="   ·   两次进攻增伤 30%"
        if motion and rules.shield==0:cam.full_stature(.49)
        await wait(.57)
    else:
        cam.impact(false,rules.shield>0 and rules.shield<=rules.pending)
        var index=0
        while rules.pending>0:
            var flight=.34 if index==0 else .145
            var element=rules.element_at(which,index)
            if which==rules.METEOR:
                var offset=Vector3((-1. if index%2 else 1.)*(2.6+index*.31),4.3,.15)
                fx.bolt(end+offset,end,tint,flight,.08)
            elif which==rules.AURORA:
                tint=HUES[element]
                fx.bolt(start+Vector3.UP*.69,end,tint,flight,1.02+sin(index))
                fx.bolt(start,end,tint,flight,-1.02-sin(index))
            elif which==rules.THUNDER:fx.bolt(start,end+Vector3.UP*2.,tint,flight,1.7)
            else:fx.bolt(start,end,tint,flight,.32+which*.48)
            await wait(flight)
            var hit=rules.strike()
            fx.sound("impact")
            if which==rules.METEOR:
                event="meteor"
                fx.skill_impact(0,end,index)
                fx.ring(boss.position+Vector3.UP*.12,tint,2.6,.32)
                fx.meteor(end,index)
                Score.cue("parry",-6.,.91+index*.095)
            elif which==rules.AURORA:
                event="starburst"
                if element==7:fx.lightning(end,index)
                else:fx.skill_impact(element,end,index)
                fx.ring(boss.position+Vector3.UP*.21,tint,3.38,.5)
                Score.cue("eight_node",-8.,1.+index*.14)
            elif which==rules.THUNDER:
                event="thunder"
                fx.lightning(end,index)
                Score.cue("seven_glass",-7.,.74+index*.103)
            else:fx.skill_impact(which,end,index)
            fx.scatter(end,tint,17,.072,1.7,.38)
            fx.flash(end,tint,4,.21)
            cam.shake=.05
            blink(deer,Color(2.53,2.16,1.91))
            var note="弱点" if hit.reveal else ("破防 ×2" if hit.double and index==0 else "")
            if hit.sigil:
                note=("三印归位" if rules.seals%3==0 else "盖印") if rules.ray else "星印  −1"
                skyfall()
            elif hit.echo:
                note="对钟  −2"
                Score.cue("seven_toll_n",-4.,1.37)
            elif hit.critical:note="会心" if not hit.double else "破防会心"
            elif not hit.weak and not hit.double:note="穿甲" if hit.chip>0 else "未削盾"
            floating(str(hit.damage),boss,Color("ffdb79") if hit.double or hit.critical else Color.WHITE,hit.double or hit.critical,index,note)
            hud.message="%s   ·   第 %d 段     累计伤害 %d"%[rules.NAMES[which],index+1,rules.action_damage]
            if hit.double:hud.message+="     破防追击 ×2.5" if rules.Stars.CRACK in rules.nodes else "     破防追击 ×2"
            if hit.reveal:
                hud.flip(hit.slot)
                fx.sound("reveal")
                hud.message+="     弱点揭晓   "+rules.ELEMENTS[hit.element]
            if hit.breaks: await fracture()
            index+=1
            await wait(.105 if rules.pending>0 else .4)

func finish_action():
    if rules.restored_mana:
        floating("+%d MP"%rules.restored_mana,player,Color("9be6f8"),false,0,"月航")
    if rules.state=="victory":
        await settle(true)
        return
    if motion and rules.restore_shield():
        event="rising"
        await motion.rise()
    if rules.phase_intro_pending and rules.shield>0:await awaken()
    await enemy_turn()
    if rules.sheltered:
        fx.bless(player.position,Color("b0ffe6"))
        floating("+%d"%rules.sheltered,player,Color("ffe7a2"),true,1,"归巢")
        Score.cue("ten_drop",-5.)
        await wait(.43)
    if rules.rekindled:
        Score.cue("eight_rise",-4.)
        hud.announce("不屈灯火",.88)
        fx.bless(player.position,Color("a4ffb3"))
        floating("+%d"%rules.hp,player,Color("b6ffc8"),true,1,"重燃")
        await wait(.81)
    if rules.seared:
        fx.skill_impact(1,boss.position+Vector3.UP*1.65,0)
        floating(str(rules.seared),boss,HUES[1],false,1,"灼烧")
        Score.cue("eight_ore",-12.,.68)
        await wait(.54)
    if rules.state=="victory":
        await settle(true)
        return
    if (rules.reflected or rules.seared) and rules.phase_intro_pending and rules.shield>0:await awaken()
    if rules.state=="defeat":
        await settle(false)
        return
    cam.wide(.4)
    await wait(.41)
    rules.next_turn()
    if rules.haste:floating("+1 BP",player,HUES[0],false,1,"疾速")
    hud.current_enemy=false
    hud.active=true
    busy=false
    event="ready"

func enemy_turn():
    event="enemy"
    var skill=rules.intent()
    if skill.kind=="mute":
        event="muted"
        rules.respond()
        hud.message="对钟成功   ·   冰封的钟声散去，古鸮失去本次行动"
        fx.ring(boss.position+Vector3.UP*.44,Color("9ee2ff"),3.41,.69)
        Score.cue("seven_glass",-6.)
        cam.wide(.49)
        motion.rest()
        await wait(.74)
        return
    if skill.kind=="skip":
        rules.respond()
        hud.message=rules.short_name+"眩晕   ·   本次行动跳过"
        cam.wide(.35)
        await wait(.34)
        return
    hud.current_enemy=true
    hud.message=rules.enemy+"   ·   "+skill.name
    var tint=Color("69efce") if rules.phase==1 else Color("bd8bff")
    if rules.ray:tint=Color("73e3ff") if rules.phase==1 else Color("ff9562")
    if rules.owl:tint=Color("91deff") if rules.phase==1 else Color("ed8eff")
    if not rules.species.is_empty():tint=Color(rules.Guide.SPECIES[rules.species].tint)
    if rules.sentinel:tint=Color(rules.Guide.WATCH[rules.region].tint)
    var start=boss.position+Vector3.UP*(1.6 if rules.warm else 2.98)
    var end=player.position+Vector3.UP
    fx.ring(boss.position+Vector3.UP*.08,tint,2.6,.64)
    fx.flash(start,tint,4.8,.54)
    var melee=skill.get("melee",false)
    if melee:cam.brace()
    else:cam.cast(false)
    if skill.kind=="charge":
        motion.roar(false)
        if rules.ray:
            event="storm"
            Score.cue("ten_wing",-3.,.82)
        if rules.owl:
            event="toll"
            Score.cue("seven_toll_e",-3.)
        cam.shake=.108
        fx.gale(boss.position,false)
        fx.sound("charge")
        fx.bless(boss.position,tint)
        await wait(.63)
        rules.respond()
        hud.message=skill.name+"   ·   下一击 %d 伤害，破防可打断"%rules.intent().damage
        if rules.owl:hud.message="终钟将鸣    ·    用"+rules.ELEMENTS[rules.chime()]+"打断，或击破护盾"
        await wait(.66)
        return
    var strong = skill.kind=="burst"
    if strong: event="burst"
    if melee:
        end+=Vector3(-.48,.20,.02)
        Score.cue("parry",-9.,.68)
        await motion.windup()
        await wait(.14)
        cam.follow_rush()
        fx.scatter(boss.position+Vector3.UP*.32,tint,12,.054,1.84,.31)
        await motion.lunge()
        fx.sound("impact")
    else:
        if motion:
            motion.casting()
            if rules.ray:
                start=boss.position+Vector3(1.15,2.76,.15)
                fx.scatter(start,tint,26,.095,2.14,.7)
                fx.ring(start,tint,3.61,.7)
                Score.cue("ten_wing",-7.,1.44 if not strong else .66)
            elif rules.owl:
                start=boss.position+Vector3(.18,2.96,.24)
                fx.scatter(start,tint,33,.098,2.49,.63)
                fx.ring(start,tint,3.36,.59)
                Score.cue("seven_owl",-7.,.87 if strong else 1.12)
            elif rules.elite:
                start=boss.position+Vector3(.28,2.41,.12)
                fx.scatter(start,Color("a4fffa"),21,.08,2.26,.52)
                fx.ring(boss.position+Vector3.UP*.36,Color("a092ff"),2.6,.79)
            else:
                fx.antler_sparks(boss.position)
                start=boss.position+Vector3(1.11,4.41,.13)
        fx.sound("awaken" if strong else "flame")
        await wait(.57)
        cam.impact(true)
        for j in (5 if strong else 2):
            fx.bolt(start+Vector3.UP*j*.3,end,tint,.39,j*.52)
        await wait(.4)
    rules.respond()
    fx.sound("hurt")
    cam.shake=.16 if strong else .08
    fx.scatter(end,tint,38 if strong else 18,.067 if melee else .092,2.44,.42)
    fx.flash(end,tint,7,.31)
    if strong:
        fx.ring(player.position+Vector3.UP*.12,tint,3.7,.66)
        fx.starfall(player.position,tint)
    hero.modulate=Color(1.8,.48,.44)
    hero.create_tween().tween_property(hero,"modulate",Color.WHITE,.34)
    floating("-%d"%skill.damage,player,Color("ff9d8f"),strong)
    hud.message="%s   ·   旅人受到 %d 伤害"%[skill.name,skill.damage]
    if rules.regrew:
        hud.message+="   ·   回复 +%d"%rules.regrew
        fx.bless(player.position,HUES[3],true)
    if melee:
        contact_count+=1
        get_tree().paused=true
        await get_tree().create_timer(.067,true,false,true).timeout
        get_tree().paused=false
        await wait(.095)
        cam.wide(.52)
        await motion.retreat()
    else:
        await wait(.58)
        if motion:motion.rest()
    if rules.reflected:
        event="riposte"
        var point=boss.position+Vector3.UP*(1.1 if rules.warm else 2.21)
        cam.impact(false,false)
        fx.bolt(player.position+Vector3.UP,point,HUES[8],.29,1.64)
        await wait(.3)
        fx.ring(point,HUES[8],1.49,.49)
        blink(deer,Color(2.53,2.16,1.91))
        fx.scatter(point,HUES[8],20,.085,2.4,.46)
        Score.cue("parry",-4.,1.34)
        floating(str(rules.reflected),boss,HUES[8],true,0,"反击")
        hud.message="守灯    ·    反击造成 %d 伤害"%rules.reflected
        await wait(.53)

func peace():
    event="peace"
    hud.cinematic=1.
    Score.reunion()
    var dawn_light=create_tween()
    dawn_light.tween_property(stage,"peace",1.,1.84).set_trans(Tween.TRANS_SINE)
    cam.glide(Vector3(-.46,2.31,-.35),17.05,12.,-15.,.048,.98)
    var gold=Color("ffe998")
    fx.ring(boss.position+Vector3.UP*.1,gold,6.1,1.1)
    await wait(.71)
    fx.scatter(boss.position+Vector3.UP*2.26,gold,52,.055,3.68,1.55)
    cam.glide(Vector3(.41,2.7,-1.1),18.7,-4.,-10.5,.037,2.12)
    hud.announce("风停了，林间又有鸟鸣",1.53)
    await wait(1.03)
    event="sunlit"
    fx.bless(player.position,gold,true)
    await wait(1.06)
    hud.cinematic=0.

func settle(won:bool):
    Journey.relay.finish(won,rules.turn)
    event="settling"
    cam.wide(.72)
    var fallen=deer if won else hero
    fx.sound("victory" if won else "defeat")
    hud.message=rules.enemy+"已被击败" if won else "旅人失去了战斗能力"
    if won:
        Journey.victory(rules)
        fx.scatter(boss.position+Vector3.UP*2.41,Color("a2efd5"),40,.063,3.55,1.2)
        var t=create_tween()
        t.tween_property(fallen,"transparency",1.0,.86)
        stage.shadow.hide()
        stage.halo.hide()
        if stars:stars.hide()
        if stage.camp and stage.camp.crest:stage.camp.crest.hide()
    else:
        hero.create_tween().tween_property(hero,"rotation:z",-.95,.4)
    if won and Journey.zenith.active:
        hud.cinematic=1.
        var finish=Journey.zenith.last()
        var tone=Color(rules.Zenith.COLORS[rules.vault-1])
        fx.ring(boss.position+Vector3.UP*.16,tone,6.38,1.17)
        fx.bless(player.position,tone,true)
        hud.announce("星穹守灯人" if finish else "星印归位",1.21)
        Score.cue("eight_rise",-7.,1.2)
        await wait(1.58)
        hud.cinematic=0.
    elif won and Journey.relay.active:
        fx.ring(boss.position+Vector3.UP*.16,Color("ffc15a"),5.91,.74)
        await wait(.94)
    elif won and rules.ray:
        event="delivered"
        hud.cinematic=1.
        hud.message="折夜卸下了最后一封信"
        Score.cue("ten_dawn",-4.)
        Score.awaken(false)
        stage.create_tween().tween_property(stage,"phase",1.,1.63)
        fx.bless(player.position,Color("ffdba1"),true)
        fx.ring(player.position+Vector3.UP*.1,Color("ffaf68"),5.4,1.39)
        hud.announce("夜航终有归期",1.48)
        await wait(2.08)
        hud.cinematic=0.
    elif won and rules.owl:
        hud.cinematic=1.
        event="firstlight"
        hud.announce("第一缕晨光",1.38)
        stage.create_tween().tween_property(stage,"phase",0.,1.33)
        Score.awaken(false)
        Score.cue("seven_toll_n",-4.)
        fx.ring(boss.position+Vector3.UP*.2,Color("ffddb0"),7.38,1.46)
        await wait(1.93)
        hud.cinematic=0.
    elif won and rules.elite:
        hud.cinematic=1.
        hud.announce("潮水退去，月光落入掌心",1.32)
        fx.ring(player.position+Vector3.UP*.09,Color("9ef5ff"),4.76,1.33)
        fx.bless(player.position,Color("74ffd5"),true)
        await wait(1.63)
        hud.cinematic=0.
    elif won and not rules.warm:
        await peace()
    else:await wait(1.14)
    cam.result_time=0.0
    hud.outcome=rules.state
    hud.active=true
    busy=false
    event=rules.state
