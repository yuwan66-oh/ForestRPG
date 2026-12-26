extends "res://checks/seven_pulse.gd"
## An input policy based on visible turn data. The actual simulation, defense,
## hitstop, UI, animation and damage paths run for every choice.
const Buttons=[KEY_1,KEY_2,KEY_3,KEY_4,KEY_1,KEY_2,KEY_Q,KEY_7,KEY_8,KEY_X]

func fight_step(k,n=0):
    var a=current_scene
    var r=a.rules
    if not check(r.reason(k)=="","usable "+str(k)):return
    for j in n:
        await key(KEY_E)
    if not check(r.boost==n,"BP allocation"):return
    if k in [4,5]:await key(KEY_I)
    await key(Buttons[k])
    await wait_turn(780)

func plan(r):
    var power=mini(r.bp,3)
    var danger=r.intent().damage
    if r.bp==5:return [6,0]
    if r.shield==0:
        if "cinder" in r.kit and r.mp>=7:return [1,power]
        if r.mp>=12:return [2,power]
        if r.mp>=7:return [1,power]
        return [0,power]
    if r.charging and r.owl and not r.reason(r.chime()):return [r.chime(),power]
    if r.owl and r.shield<=power+2 and r.mp>=11:return [7,power]
    if (not r.owl and r.shield<=power+1) or (r.owl and r.shield<=power+1 and r.mp>=7):
        if "cinder" in r.kit and r.mp>=7:return [1,power]
        if r.mp>=12:return [2,power]
        if r.mp>=7:return [1,power]
        return [0,power]
    if r.hp<102 and r.meals:return [9,0]
    if r.hp<85 and r.bag.bread:return [4,0]
    if r.charging and not r.reason(8) and r.hp>danger*.32:return [8,0]
    if r.mp<14 and r.bag.dew:return [5,0]
    if r.hp<maxi(danger+1,62) and r.mp>=10:return [3,0]
    if r.owl and r.mp>=11:return [7,0]
    if r.mp>=27 and "cinder" in r.kit:return [1,0]
    return [0,0]

func win_fight(limit=38):
    var r=current_scene.rules
    for i in limit:
        if r.state!="choose" or failed:break
        var move=plan(r)
        await fight_step(move[0],move[1])
    check(r.state=="victory" and r.hp>0,"defeated "+r.enemy)
