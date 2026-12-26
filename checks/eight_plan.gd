extends RefCounted
## A deterministic player using current HP, forecast, target and revealed
## mechanics. No action may modify battle state until the key is pressed.
const SWORD=[0,2,3,4,5,6,7,8,9,12,1,10]
const MAGIC=[6,8,9,10,11,7,12,0,2,3,4,1]
const DUET=[0,2,3,4,5,6,8,9,10,11,7]
const HEART=[12,13,15,16,17,6,8,9,10,11,7]
const KEYS=[KEY_1,KEY_2,KEY_3,KEY_4,KEY_1,KEY_2,KEY_Q,KEY_7,KEY_8,KEY_X,KEY_9,KEY_0]

static func pick(r):
    var best=-INF
    var action=[0,0]
    var safe=false
    for k in [0,1,2,7,10,11,6]:
        if not r.reason(k).is_empty():continue
        var power=0 if k==6 else mini(r.bp,3)
        var ward=r.shield
        var matches=false
        var damage=0
        for j in r.count_hits(k,power):
            var next=r.segment(k,j,r.bites+j+1,ward,not matches)
            matches=matches or next.matched or next.sigil
            damage+=next.damage
            ward=maxi(0,ward-next.chip)
        if damage>=r.stag_hp:return [k,power]
        var score=damage+72*(r.shield-ward)
        if k==6:score-=216
        var avoids=(r.shield and ward==0) or (r.owl and matches) or r.stunned
        if avoids:score+=422
        elif matches:score+=192
        if score>best:
            best=score
            action=[k,power]
            safe=avoids
    var threat=r.intent().damage
    if not safe and r.hp<=maxi(roundi(threat*1.1),roundi(r.max_hp*.28)):
        if r.meals>0:return [9,0]
        if r.mp>=r.cost(3):return [3,mini(r.bp,2)]
        if r.hp<=threat and not r.reason(8):return [8,0]
    if not safe and r.mp<15 and r.bag.dew>0 and r.shield>0:return [5,0]
    return action
