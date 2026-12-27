extends RefCounted
## Turn rules have no rendering or input dependencies. Each accepted action
## owns its hits, a possible interruption, and exactly one enemy response.
const Zenith=preload("res://scripts/growth/zenith.gd")
const Stars=preload("res://scripts/growth/talents.gd")
const METEOR=10
const AURORA=11
const STAG_HP := 1560
const SHIELD := 4
const MAX_HP := 220
const MAX_MP := 60
var max_hp:=MAX_HP
var max_mp:=MAX_MP
var attributes:={}
var staff:=1
var coat:=1
var rank:=1
var vault:=0
var attuned:=false
var tempo:=0
var haste:=false
const MAX_BP := 5
const MAX_BOOST := 3
const NAMES := ["普通攻击","提灯烈焰","圣辉祷言","森息治愈","暖麦面包","星露草","晨曦提灯 · 圣辉斩","引雷","守灯","炭火烤鱼","星陨连击","极光星爆"]
const BREAD=4
const DEW=5
const DAWN=6
const THUNDER=7
const GUARD=8
const FEAST=9
const DAWN_HITS=[50,50,50,50,50,86]
const PROVISIONS=["bread","dew"]
const ELEMENTS := ["敲击","火焰","光芒","治愈","","","","雷击","反击","料理","敲击","极光"]
const COST := [0,7,12,10,0,0,0,11,6,0,14,18]
const POWER := [34,58,77,86,0,0,0,42,0,0,35,61]
const FIRST := ["枝角突袭","荆棘鞭笞","落叶风刃"]
const HITS := [26,32,28]
const WARM_HP := 264
const Guide=preload("res://scripts/seven/bestiary.gd")
var species:=""
var region:=""
var sentinel:=false
var foe_rank:=0
var owl:=false
# The sky ray carries three receipts. A matching hit can deliver only one per
# action, even for a six-hit lantern art. Merely previewing never consumes one.
const LETTER_SIGNS=[2,0,1]
var ray:=false
var seals:=0
var ink:=-1
var raindrop:=false
var medicine:=false
var bread_boost:=false
var refuge:=false
var sheltered:=0
var restored_mana:=0
var beats:=0
var cycles:=0
var quiet:=false
var interruptions:=0
var warm:=false
var elite:=false
var resonant:=0
var baked:=false
var moon:=false
var gained_hp:=0
var gained_mp:=0
var hard:=false
var protected_by_wind:=false
var max_stag:=STAG_HP
var armor:=SHIELD
var enemy:="苍林鹿神"
var short_name:="鹿神"
var bag={"bread":0,"dew":0}

var hp := max_hp
var mp := max_mp
var bp := 1
var boost := 0
var stag_hp := STAG_HP
var shield := SHIELD
var known := [false,false,false]
var weaknesses:=[0,1,2]
var kit:=[]
var level:=1
var meals:=0
var fed:=0
var bites:=0
var guarding:=false
var reflected:=0
var regrew:=0
var turn := 1
var phase := 1
var stage_step := 0
var charging := false
var stunned := false
var breaks := 0
var nodes:=[]
var dice=RandomNumberGenerator.new()
var echo_ready:=false
var burn:=0
var seared:=0
var ember_used:=false
var rekindled:=false
var action_size:=0
var skill := -1
var pending := 0
var spent := 0
var action_damage := 0
var action_healing := 0
var phase_intro_pending := false
var completed_turns := 0
var state := "choose"

func configure(trip:Dictionary):
    species=trip.get("wild","")
    region=trip.get("region","")
    sentinel=not species.is_empty() and region in Guide.WATCH and trip.get("sentinel",false)
    warm=trip.get("warm",false) or not species.is_empty()
    ray=trip.get("sky_mail",false) and not warm
    var postal=trip.get("post",{})
    ink=postal.get("ink",-1)
    raindrop=postal.get("chords",false)
    medicine=postal.get("medicine",false)
    owl=trip.get("owl",false) and not warm and not ray
    elite=trip.get("elite",false) and not warm and not owl
    hard=trip.get("hard",false) and not warm and not elite and not owl
    baked=trip.get("baked",false)
    moon=trip.get("moon",false)
    resonant=clampi(int(trip.get("pairs",0)),0,4)
    attributes=trip.get("attributes",{}).duplicate(true)
    nodes=attributes.get("nodes",[])
    dice.seed=trip.get("roll_seed",0)
    echo_ready=Stars.ECHO in nodes and dice.randf()<.35
    rank=attributes.get("rank",1)
    staff=attributes.get("staff",1)
    coat=attributes.get("coat",1)
    max_hp=attributes.get("hp",MAX_HP)
    max_mp=attributes.get("mp",MAX_MP)
    hp=clampi(trip.get("hp",max_hp),1,max_hp)
    mp=clampi(trip.get("mp",max_mp),0,max_mp)
    bag=trip.get("bag",bag).duplicate()
    bp=1+int(trip.get("verse",false))+int(trip.get("ember",false))+int(trip.get("north",false))
    if trip.get("ambush",false):bp=mini(MAX_BP,bp+1)
    var gear=trip.get("kit",{})
    level=gear.get("level",1)
    kit=gear.get("slots",[]).duplicate()
    meals=gear.get("meals",0)
    fed=2 if gear.get("fed",false) else 0
    if "watch" in kit:bp=mini(MAX_BP,bp+1)
    protected_by_wind=trip.get("wind",false)
    if ink==0:bp=mini(MAX_BP,bp+1)
    if ray:
        max_stag=3360
        armor=6
        weaknesses=[0,2,1]
        enemy="夜航鳐"
        short_name="折夜"
    elif owl:
        max_stag=1960
        armor=5
        weaknesses=[1,2,7]
        enemy="霜冠古鸮"
        short_name="古鸮"
    elif not species.is_empty():
        var stats=Guide.SPECIES[species]
        foe_rank=Guide.rank_for(region,species,sentinel)
        max_stag=Guide.health(region,species,sentinel)
        armor=Guide.WATCH[region].ward if sentinel else stats.guard
        enemy=Guide.WATCH[region].name if sentinel else stats.name
        short_name=enemy.right(2) if sentinel else stats.short
        weaknesses=stats.weak.duplicate()
        known.resize(weaknesses.size())
        known.fill(false)
    elif warm:
        foe_rank=2
        max_stag=WARM_HP
        armor=2
        enemy="萤孢灵"
        short_name="孢灵"
    elif elite:
        max_stag=1210
        armor=3
        enemy="月潮羽蛾"
        short_name="羽蛾"
    elif hard:
        max_stag=2100
        armor=5
        phase=2
    vault=clampi(trip.get("vault",0),0,4)
    if vault>0:
        max_stag=Zenith.VITALS[vault-1]
        armor=Zenith.SHIELDS[vault-1]
        enemy=Zenith.NAMES[vault-1]
        short_name=enemy.right(2)
    stag_hp=max_stag
    shield=armor

func reserve() -> bool:
    if state!="choose" or boost>=MAX_BOOST or bp==0:
        return false
    boost+=1
    bp-=1
    return true

func refund() -> void:
    if state=="choose":
        bp+=boost
        boost=0

func menu()->Array:
    var list=[THUNDER,GUARD] if level>=2 else []
    if Stars.METEOR in nodes:list.append(METEOR)
    if Stars.AURORA in nodes:list.append(AURORA)
    return list

func cost(which:int)->int:
    return maxi(0,COST[which]-(2 if Stars.LEAN in nodes else 0))

func count_hits(which:int,charge:int)->int:
    match which:
        DAWN:return 6
        THUNDER:return 2+charge
        METEOR:return 4+charge
        AURORA:return 3+charge
        0:return 1+charge+int(echo_ready)
        1,2:return 1+charge
    return 1

func element_at(which:int,step:int)->int:
    if which==METEOR:return 0
    if which==AURORA:return [1,2,7][step] if step<3 else 2
    return 2 if which==DAWN else which

func reason(which:int) -> String:
    if which < 0 or which >= NAMES.size(): return "无效指令"
    if which==METEOR and Stars.METEOR not in nodes:return "在晨曦剑杖系点亮星陨连击"
    if which==AURORA and Stars.AURORA not in nodes:return "在提灯秘术系点亮极光星爆"
    if which==DAWN:return "" if bp+boost==MAX_BP else "圣辉斩需要 5 BP，每回合回复 1 点"
    if which in [BREAD,DEW]:
        if bag[PROVISIONS[which-BREAD]]<=0:return "没有剩余的"+NAMES[which]
        if which==BREAD and hp==max_hp:return "体力已满"
        if which==DEW and mp==max_mp:return "魔力已满"
        return ""
    if which==THUNDER and level<2:return "先在琥珀集市将提灯强化至 2 级"
    if which==GUARD:
        if level<3:return "守灯需要 3 级提灯"
        if intent().damage<=0:return "敌人本回合不会攻击"
    if which==FEAST:
        if not meals:return "没有烤鱼，去炉边按 Q 烹饪"
        if fed>0 and hp==max_hp:return "体力已满，烤鱼的效果还在"
    if mp<cost(which): return "MP 不足，普通攻击可回复 3 MP"
    if which==3 and hp==max_hp: return "体力已满"
    return ""

func begin(which:int) -> bool:
    if state!="choose" or reason(which)!="": return false
    if which in [BREAD,DEW,DAWN,FEAST,GUARD]:refund()
    state="acting"
    skill=which
    spent=boost
    boost=0
    guarding=which==GUARD
    reflected=0
    regrew=0
    sheltered=0
    restored_mana=0
    action_size=count_hits(which,spent)
    pending=action_size
    if which==FEAST:meals-=1
    action_damage=0
    action_healing=0
    if which==DAWN:
        pending=DAWN_HITS.size()
        bp=0
        return true
    if which in [BREAD,DEW]:
        bag[PROVISIONS[which-BREAD]]-=1
        return true
    mp-=cost(which)
    if which==0: mp=mini(max_mp,mp+3)
    return true

func adjusted_power(base:int)->int:
    return roundi(base*(1.+.04*resonant)*(1.10 if level==4 else 1.))

func heal_power(invested:int)->int:
    return roundi((POWER[3]+35*invested)*attributes.get("magic",100)*.01)

func hit_power(which:int,step:int,serial:int)->int:
    var base=DAWN_HITS[step] if which==DAWN else POWER[which]
    if moon and which==DAWN and step==5:base+=60
    var k=1.3 if fed>0 else 1.
    var element=element_at(which,step)
    k*=attributes.get("power" if which in [0,DAWN,METEOR] else "magic",100)*.01
    if staff>=3 and element in [1,2]:k*=1.12
    if staff>=4 and element==7:k*=1.18
    if element==1 and "cinder" in kit:k*=1.3
    if element in [1,2,7] and which!=DAWN and Stars.PRISM in nodes:k*=1.16
    if step>=1 and Stars.COMBO in nodes:k*=1.15
    if serial%3==0 and "amber" in kit:k*=1.45
    return roundi(adjusted_power(base)*k)

func span()->int:
    return 3 if phase==1 else 2

func chime()->int:
    return weaknesses[cycles%(3 if level>=2 else 2)]

func on_pitch(element:int)->bool:
    return owl and charging and chime()==element

# The forecast and the resolution share the per-hit shield calculation.
func sign_element()->int:
    if ray:return LETTER_SIGNS[seals%3]
    if not vault or owl:return -1
    return [0,1,2,7][posmod(turn+vault-2,4 if level>=2 else 3)]

func segment(which:int,i:int,serial:int,ward:int,can_chime:bool)->Dictionary:
    var element=element_at(which,i)
    var weak=element in weaknesses
    var matched=can_chime and on_pitch(element)
    var chip=1+int(matched) if weak else int(which==METEOR and i==0)
    var sigil=can_chime and (vault>0 or ray) and not attuned and sign_element()==element
    if sigil:
        chip+=1
        if ray and seals%3==2:chip=maxi(chip,ward)
    var cracks=ward>0 and chip>=ward
    var power=hit_power(which,i,serial)
    if ward==0:power=roundi(power*(2.5 if Stars.CRACK in nodes else 2.))
    if ward==0 and staff>=4:power=roundi(power*1.12)
    if ink==2 and ward==0:power=roundi(power*1.15)
    if ray:
        if ward>0:power=roundi(power*.72)
        if sigil:power+=110 if seals%3==2 else 48
    if vault>0 and ward>0:power=roundi(power*.74)
    if cracks and Stars.BRIGHT in nodes:power=roundi(power*1.6)
    return {"sigil":sigil,"chip":chip,"damage":power,"element":element,"matched":matched,"weak":weak}

func forecast(which:int)->Dictionary:
    var n=count_hits(which,boost)
    var armor_left=shield
    var total=0
    var chime_open=true
    for i in n:
        var slice=segment(which,i,bites+i+1,armor_left,chime_open)
        total+=slice.damage
        armor_left=maxi(0,armor_left-slice.chip)
        if slice.matched or slice.sigil:chime_open=false
        if total>=stag_hp:
            n=i+1
            break
    return {"hits":n,"total":mini(total,stag_hp),"cracks":shield>0 and armor_left==0}

func check_health():
    if stag_hp<=0:
        burn=0
        state="victory"
        pending=0
        phase_intro_pending=false
    elif not warm and phase==1 and stag_hp*2<=max_stag:
        phase=2
        stage_step=0
        phase_intro_pending=true

func strike() -> Dictionary:
    if state!="acting" or pending<=0: return {}
    pending-=1
    var hit={"damage":0,"heal":0,"breaks":false,"reveal":false,"double":false,"critical":false}
    if skill==FEAST:
        action_healing=max_hp-hp
        hp=max_hp
        fed=2
        hit.heal=action_healing
    elif skill==GUARD:
        hit.protected=true
    elif skill==DEW:
        action_healing=mini(max_mp-mp,24)
        mp+=action_healing
        hit.heal=action_healing
    elif skill in [3,BREAD]:
        var extra=medicine and skill==BREAD and not bread_boost
        action_healing=mini(max_hp-hp,(118 if extra else 88) if skill==BREAD else heal_power(spent))
        if extra:bread_boost=true
        hp+=action_healing
        hit.heal=action_healing
    else:
        var step=action_size-pending-1
        var slice=segment(skill,step,bites+1,shield,true)
        var element=slice.element
        hit.element=element
        hit.chip=slice.chip
        if element==1 and Stars.SOLAR in nodes:burn=2
        hit.sigil=slice.sigil
        if hit.sigil:
            attuned=true
            if ray:
                seals+=1
                if seals%3==0:bp=mini(MAX_BP,bp+1)
        hit.echo=slice.matched
        if hit.echo:
            quiet=true
            charging=false
            interruptions+=1
            beats=0
        hit.slot=weaknesses.find(element)
        hit.weak=hit.slot>=0
        if hit.weak:
            hit.reveal=not known[hit.slot]
            known[hit.slot]=true
        # A shield-breaking hit has its usual power. All subsequent hits
        # (including the rest of the same combo) exploit the open shield.
        hit.double=shield==0
        bites+=1
        var power=slice.damage
        hit.critical=(skill==DAWN and pending==0) or ("amber" in kit and bites%3==0)
        hit.damage=mini(stag_hp,power)
        stag_hp-=hit.damage
        action_damage+=hit.damage
        if shield>0 and hit.chip>0:
            shield=maxi(0,shield-hit.chip)
            if shield==0:
                if Stars.BRIGHT in nodes:bp=mini(MAX_BP,bp+1)
                if owl:
                    beats=0
                    quiet=false
                    cycles+=1
                hit.breaks=true
                breaks+=1
                gained_hp=mini(max_hp-hp,12) if baked else 0
                gained_mp=mini(max_mp-mp,8*int(moon)+12*int("moon" in kit)+5*int(raindrop and breaks==1))
                hp+=gained_hp
                mp+=gained_mp
                stunned=true
                if (hard or elite) and charging:stage_step+=1
                charging=false
        check_health()
        if pending==0:fed=maxi(0,fed-1)
    if pending==0 and ink==1 and skill in [1,2,THUNDER,AURORA]:
        restored_mana=mini(max_mp-mp,3)
        mp+=restored_mana
    if pending==0 and state=="acting":
        state="response"
    return hit

func intent() -> Dictionary:
    var skill=next_attack()
    if ray and attuned:skill.damage=roundi(skill.damage*.5)
    if vault:
        var pressure=1.+maxi(turn-7,0)*.18
        skill.damage=roundi(skill.damage*Zenith.STRIKES[vault-1]*pressure*(.5 if attuned else 1.))
    skill.damage=roundi(skill.damage*100./(90+attributes.get("guard",10)))
    if coat>=3 and not skill.get("melee",false):skill.damage=roundi(skill.damage*(.88 if coat==5 else .92))
    if protected_by_wind:
        skill.damage=roundi(skill.damage*.85)
    if "shell" in kit:skill.damage=roundi(skill.damage*.88)
    if guarding and skill.damage>0:
        skill.merge(parry(skill.damage),true)
    return skill

func parry(amount:int)->Dictionary:
    var taken=roundi(amount*.32)
    return {"damage":taken,"return_hit":mini(stag_hp,roundi(28+(amount-taken)*1.55))}

func next_attack() -> Dictionary:
    if stunned: return {"kind":"skip","name":"眩晕","damage":0}
    if ray:
        if charging:return {"kind":"burst","name":"星海倒悬","damage":128 if phase==1 else 172}
        if (phase==1 and turn%4==3) or (phase==2 and stage_step%3==0):return {"kind":"charge","name":"长夜引潮","damage":0}
        if turn%2==1:return {"kind":"hit","name":"掠海回风","damage":59 if phase==1 else 75,"melee":true}
        return {"kind":"hit","name":"流星来信","damage":63 if phase==1 else 82}
    if owl:
        if quiet:return {"kind":"mute","name":"钟声中断","damage":0}
        if charging:return {"kind":"burst","name":"零点寒潮","damage":96 if phase==1 else 124}
        if beats>=span()-1:return {"kind":"charge","name":"终钟蓄势","damage":0}
        if turn%2==1:return {"kind":"hit","name":"冰爪俯冲","damage":32 if phase==1 else 43,"melee":true}
        return {"kind":"hit","name":"霜羽星阵","damage":38 if phase==1 else 47}
    if elite:
        if charging:return {"kind":"burst","name":"蝶月蚀","damage":78}
        if phase==2 and stage_step%3==0:return {"kind":"charge","name":"引潮鸣","damage":0}
        if turn%2==1:return {"kind":"hit","name":"飞羽流光","damage":31 if phase==1 else 43}
        return {"kind":"hit","name":"鳞翅俯冲","damage":37 if phase==1 else 47,"melee":true}
    if not species.is_empty():
        var move=Guide.SPECIES[species].hits[(turn-1)%3]
        if sentinel:
            var ruler=Guide.WATCH[region]
            if turn%3==0:return {"kind":"burst","name":ruler.art,"damage":roundi(1.9*ruler.hit)}
            return {"kind":"hit","name":move[0],"damage":ruler.hit+4*(turn%2)}
        return {"kind":"hit","name":move[0],"damage":Guide.damage(region,move[1])}
    if warm:
        return {"kind":"hit","name":"荧粉扑击" if turn%2 else "菌伞回旋","damage":18 if turn%2 else 22}
    if phase==1:
        var i=(turn-1)%3
        return {"kind":"hit","name":FIRST[i],"damage":HITS[i],"melee":i!=2}
    if charging: return {"kind":"burst","name":"星陨森潮","damage":99 if hard else 82}
    match stage_step%4:
        0: return {"kind":"charge","name":"星陨蓄力","damage":0}
        2: return {"kind":"hit","name":"极光奔袭","damage":49 if hard else 39,"melee":true}
        _: return {"kind":"hit","name":"荆棘狂澜","damage":53 if hard else 44}

# Called only once the full follow-up combo has resolved. In the graphical
# arena this leaves a short interval to stand back up before the next move.
func restore_shield() -> bool:
    if state!="response" or stunned or shield!=0 or stag_hp<=0:return false
    shield=armor
    return true

func respond() -> Dictionary:
    if state!="response": return {}
    var attack = intent()
    seared=0
    rekindled=false
    if owl and not stunned:
        if attack.kind in ["mute","burst"]:
            quiet=false
            beats=0
            cycles+=1
        else:beats=mini(beats+1,span())
    if stunned:
        # Lose this response. The next player action retains the damage bonus.
        stunned=false
    else:
        restore_shield()
        charging=attack.kind=="charge"
        if phase==2: stage_step+=1
        hp=maxi(0,hp-attack.damage)
        if hp==0 and Stars.EMBER in nodes and not ember_used:
            hp=ceili(max_hp*.25)
            ember_used=true
            rekindled=true
        if hp>0:
            if ink==3 and not refuge and hp*2<max_hp:
                refuge=true
                sheltered=ceili(max_hp*.25)
                hp+=sheltered
            if "moss" in kit or coat>=4:
                var healing=8*int("moss" in kit)+[0,0,0,0,12,20][coat]
                regrew=mini(healing,max_hp-hp)
                hp+=regrew
            if guarding:
                reflected=attack.get("return_hit",0)
                stag_hp-=reflected
    guarding=false
    completed_turns+=1
    state="defeat" if hp==0 else "recover"
    if hp>0 and burn>0 and stag_hp>0:
        burn-=1
        seared=mini(stag_hp,roundi(attributes.get("magic",100)*.22))
        stag_hp-=seared
    if reflected or seared:check_health()
    return attack

func next_turn() -> bool:
    if state!="recover": return false
    turn+=1
    attuned=false
    echo_ready=Stars.ECHO in nodes and dice.randf()<.35
    if Stars.SPRING in nodes:mp=mini(max_mp,mp+5)
    bp=mini(MAX_BP,bp+1)
    tempo=mini(100,tempo+maxi(0,attributes.get("speed",10)-10))
    haste=tempo>=100 and bp<MAX_BP
    if haste:
        bp+=1
        tempo=0
    skill=-1
    spent=0
    state="choose"
    return true
