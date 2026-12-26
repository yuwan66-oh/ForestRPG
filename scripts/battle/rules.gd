extends RefCounted
## Turn rules have no rendering or input dependencies. Each accepted action
## owns its hits, a possible interruption, and exactly one enemy response.
const STAG_HP := 1560
const SHIELD := 4
const MAX_HP := 220
const MAX_MP := 60
const MAX_BP := 5
const MAX_BOOST := 3
const NAMES := ["普通攻击","提灯烈焰","圣辉祷言","森息治愈","暖麦面包","星露草","晨曦提灯 · 圣辉斩"]
const BREAD=4
const DEW=5
const DAWN=6
const DAWN_HITS=[50,50,50,50,50,86]
const PROVISIONS=["bread","dew"]
const ELEMENTS := ["敲击","火焰","光芒","治愈"]
const COST := [0,7,12,10]
const POWER := [34,58,77,86]
const FIRST := ["枝角突袭","荆棘鞭笞","落叶风刃"]
const HITS := [26,32,28]
const WARM_HP := 264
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

var hp := MAX_HP
var mp := MAX_MP
var bp := 1
var boost := 0
var stag_hp := STAG_HP
var shield := SHIELD
var known := [false,false,false]
var turn := 1
var phase := 1
var stage_step := 0
var charging := false
var stunned := false
var breaks := 0
var skill := -1
var pending := 0
var spent := 0
var action_damage := 0
var action_healing := 0
var phase_intro_pending := false
var completed_turns := 0
var state := "choose"

func configure(trip:Dictionary):
    warm=trip.get("warm",false)
    elite=trip.get("elite",false) and not warm
    hard=trip.get("hard",false) and not warm and not elite
    baked=trip.get("baked",false)
    moon=trip.get("moon",false)
    resonant=clampi(int(trip.get("pairs",0)),0,4)
    hp=trip.get("hp",MAX_HP)
    mp=trip.get("mp",MAX_MP)
    bag=trip.get("bag",bag).duplicate()
    bp=1+int(trip.get("verse",false))+int(trip.get("ember",false))+int(trip.get("north",false))
    if trip.get("ambush",false):bp=mini(MAX_BP,bp+1)
    protected_by_wind=trip.get("wind",false)
    if warm:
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

func reason(which:int) -> String:
    if which < 0 or which >= NAMES.size(): return "无效指令"
    if which==DAWN:return "" if bp+boost==MAX_BP else "圣辉斩需要 5 BP，每回合回复 1 点"
    if which in [BREAD,DEW]:
        if bag[PROVISIONS[which-BREAD]]<=0:return "没有剩余的"+NAMES[which]
        if which==BREAD and hp==MAX_HP:return "体力已满"
        if which==DEW and mp==MAX_MP:return "魔力已满"
        return ""
    if mp<COST[which]: return "MP 不足，普通攻击可回复 3 MP"
    if which==3 and hp==MAX_HP: return "体力已满"
    return ""

func begin(which:int) -> bool:
    if state!="choose" or reason(which)!="": return false
    if which in [BREAD,DEW,DAWN]:refund()
    state="acting"
    skill=which
    spent=boost
    boost=0
    pending=1 if which==3 else 1+spent
    action_damage=0
    action_healing=0
    if which==DAWN:
        pending=DAWN_HITS.size()
        bp=0
        return true
    if which in [BREAD,DEW]:
        bag[PROVISIONS[which-BREAD]]-=1
        return true
    mp-=COST[which]
    if which==0: mp=mini(MAX_MP,mp+3)
    return true

func adjusted_power(base:int)->int:
    return roundi(base*(1.+.04*resonant))

func strike() -> Dictionary:
    if state!="acting" or pending<=0: return {}
    pending-=1
    var hit={"damage":0,"heal":0,"breaks":false,"reveal":false,"double":false,"critical":false}
    if skill==DEW:
        action_healing=mini(MAX_MP-mp,24)
        mp+=action_healing
        hit.heal=action_healing
    elif skill in [3,BREAD]:
        action_healing=mini(MAX_HP-hp,88 if skill==BREAD else POWER[3]+35*spent)
        hp+=action_healing
        hit.heal=action_healing
    else:
        var element=2 if skill==DAWN else skill
        hit.reveal=not known[element]
        known[element]=true
        # A shield-breaking hit has its usual power. All subsequent hits
        # (including the rest of the same combo) exploit the open shield.
        hit.double=shield==0
        var power=DAWN_HITS[DAWN_HITS.size()-pending-1] if skill==DAWN else POWER[skill]
        hit.critical=skill==DAWN and pending==0
        if moon and hit.critical:power+=60
        power=adjusted_power(power)
        hit.damage=mini(stag_hp,power*(2 if hit.double else 1))
        stag_hp-=hit.damage
        action_damage+=hit.damage
        if shield>0:
            shield-=1
            if shield==0:
                hit.breaks=true
                breaks+=1
                gained_hp=mini(MAX_HP-hp,12) if baked else 0
                gained_mp=mini(MAX_MP-mp,8) if moon else 0
                hp+=gained_hp
                mp+=gained_mp
                stunned=true
                if (hard or elite) and charging:stage_step+=1
                charging=false
        if stag_hp<=0:
            state="victory"
            pending=0
            phase_intro_pending=false
        elif not warm and phase==1 and stag_hp*2<=max_stag:
            phase=2
            stage_step=0
            phase_intro_pending=true
    if pending==0 and state=="acting":
        state="response"
    return hit

func intent() -> Dictionary:
    var skill=next_attack()
    if protected_by_wind:
        skill.damage=roundi(skill.damage*.85)
    return skill

func next_attack() -> Dictionary:
    if stunned: return {"kind":"skip","name":"眩晕","damage":0}
    if elite:
        if charging:return {"kind":"burst","name":"蝶月蚀","damage":78}
        if phase==2 and stage_step%3==0:return {"kind":"charge","name":"引潮鸣","damage":0}
        if turn%2==1:return {"kind":"hit","name":"飞羽流光","damage":31 if phase==1 else 43}
        return {"kind":"hit","name":"鳞翅俯冲","damage":37 if phase==1 else 47,"melee":true}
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
    if stunned:
        # Lose this response. The next player action retains the damage bonus.
        stunned=false
    else:
        restore_shield()
        charging=attack.kind=="charge"
        if phase==2: stage_step+=1
        hp=maxi(0,hp-attack.damage)
    completed_turns+=1
    state="defeat" if hp==0 else "recover"
    return attack

func next_turn() -> bool:
    if state!="recover": return false
    turn+=1
    bp=mini(MAX_BP,bp+1)
    skill=-1
    spent=0
    state="choose"
    return true
