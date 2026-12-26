extends "res://checks/seven_driver.gd"
const Growth=preload("res://scripts/growth/progression.gd")
const Rules=preload("res://scripts/battle/rules.gd")
const Summit=preload("res://scripts/growth/zenith.gd")
const Plan=preload("res://checks/eight_plan.gd")
var forecasts=0
var brands=0


func sequence(lv,tier,loadout,path,sample,strong):
    var avatar=Growth.new()
    avatar.xp=avatar.threshold(lv)
    avatar.forge.made=[tier,tier]
    for i in 2:avatar.forge.equip(i,tier)
    for k in path:
        if avatar.points()>=avatar.Stars.fee(k):check(avatar.study(k),"loadout "+str(k))
    var stats=avatar.sheet()
    var splits=[]
    var health=stats.hp
    var mana=stats.mp
    var bag={"bread":2,"dew":3}
    var meals=2
    var lowest=health
    var fractures=0
    for j in 4:
        var r=Rules.new()
        r.configure({"attributes":stats,"roll_seed":sample+71*j,"hp":health,"mp":mana,"bag":bag,
            "kit":{"level":4,"slots":loadout,"meals":meals},"vault":j+1,"wild":"acorn" if j==0 else "",
            "region":"Windward","sentinel":j==0,"elite":j==1,"owl":j==2,
            "wind":true,"baked":true,"moon":true,"north":true,"ember":true,"verse":true,"pairs":4})
        for i in 48:
            if r.state!="choose":break
            var move=Plan.pick(r) if strong else [0,mini(3,r.bp)]
            for n in move[1]:check(r.reserve(),"reserve")
            var preview=r.forecast(move[0]) if move[0] in [0,1,2,6,7,10,11] else {}
            var damage=r.intent().damage
            var old=r.stag_hp
            var cracked=r.breaks
            if not check(r.begin(move[0]),"choice "+str(move)):return []
            var n=0
            var mark=0
            while r.pending>0:
                var info=r.strike()
                if info.get("sigil",false):mark+=1
                n+=1
            check(mark<=1 and r.attuned==bool(mark),"one seal")
            if mark:
                brands+=1
                check(r.stunned or r.intent().damage<=ceili(damage*.5)+1 or r.phase_intro_pending,"seal guard")
            if preview:
                forecasts+=1
                check(r.stag_hp==old-preview.total and n==preview.hits and (r.breaks>cracked)==preview.cracks,"damage and forecast")
            if r.state=="response":
                r.phase_intro_pending=false
                r.respond()
                lowest=mini(lowest,r.hp)
            if r.state=="recover":check(r.next_turn(),"next")
            if failed:return []
        if r.state!="victory":return [j,splits,r.turn,r.stag_hp,lowest]
        splits.append(r.turn)
        fractures+=r.breaks
        health=mini(stats.hp,r.hp+Summit.REST_HP)
        mana=mini(stats.mp,r.mp+Summit.REST_MP)
        meals=r.meals
        bag=r.bag
    return [4,splits,fractures,meals,lowest]

func run():
    var index=0
    for trial in [[16,4,[],[],false],[20,5,["amber","cinder"],Plan.DUET,false],
            [16,4,["watch","shell"],Plan.SWORD,true],
            [18,4,["amber","moon"],Plan.MAGIC,true],[20,5,["amber","moon"],Plan.SWORD,true],
            [20,5,["amber","cinder"],Plan.MAGIC,true],[20,5,["moss","shell"],Plan.HEART,true],
            [20,5,["amber","cinder"],Plan.DUET,true]]:
        var wins=0
        var times=0
        var rows=[]
        var low=10000
        for sample in 36:
            var row=sequence(trial[0],trial[1],trial[2],trial[3],sample,trial[4])
            if row.is_empty() or failed:
                done("BALANCE")
                return
            low=mini(low,row[4])
            if row[0]==4:
                wins+=1
                times+=Summit.sum_rounds(row[1])
            if sample==0:rows.append(row)
        print("Benchmark ",index," / Lv.",trial[0]," kit ",trial[1]," ",trial[2]," wins ",wins,"/36 turns ",snappedf(float(times)/maxi(1,wins),.1)," minimum HP ",low," sample ",rows)
        if index<2:check(wins==0,"basic auto-attacks alone should not clear four rooms")
        if index>=4:check(wins==36 and float(times)/wins>=15 and float(times)/wins<=35,"viable endgame loadout "+str(index))
        index+=1
    check(forecasts>4500 and brands>1600,"campaign coverage")
    print("Checks ",forecasts," seals ",brands)
    done("BALANCE")
