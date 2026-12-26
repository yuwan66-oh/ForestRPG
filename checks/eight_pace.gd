extends "res://checks/driver.gd"
## A separate balance worksheet. Keep level, equipment, talent and encounter
## variables independent. These samples never set a player's save flags.
const G=preload("res://scripts/growth/progression.gd")
const R=preload("res://scripts/battle/rules.gd")
const Guide=preload("res://scripts/seven/bestiary.gd")
const Route=preload("res://checks/eight_plan.gd")
const Kit=preload("res://scripts/seven/ledger.gd")
const Opener={"acorn":2,"bee":0,"crab":2,"fox":1}

func sheet_at(lv,tier,study=[]):
    var h=G.new()
    h.xp=G.threshold(lv)
    h.forge.made=[tier,tier]
    for k in 2:check(h.forge.equip(k,tier),"apply legal equipment")
    for id in study:check(h.study(id),"study path")
    return h.sheet()

func spread():
    var rows=[]
    for index in 6:
        var stats=sheet_at([1,5,10,15,20,20][index],mini(index+1,5),Route.DUET if index==5 else [])
        var row=[stats.rank,stats.staff,stats.hp,stats.mp]
        for k in [0,1,2]:
            var rules=R.new()
            rules.configure({"attributes":stats})
            check(rules.shield==4 and rules.stag_hp==1560 and rules.boost==0,"normal stag from rest")
            var before=rules.stag_hp
            var shown=rules.forecast(k)
            check(shown.hits==1 and rules.begin(k),"single cast")
            var hit=rules.strike()
            check(shown.total==hit.damage and before-rules.stag_hp==hit.damage,"real hit")
            row.append(hit.damage)
            if k==2:
                var predicted=rules.intent().damage
                var reply=rules.respond()
                check(reply.damage==predicted and rules.hp-rules.regrew==stats.hp-predicted,"actual return hit")
                row.append(reply.damage)
        if index:
            for i in range(4,7):check(row[i]>rows.back()[i],"plain damage increases")
            check(row[7]<=rows.back()[7],"first incoming hit")
        rows.append(row)
        print("LADDER ",row)
    check(rows[0].slice(2,7)==[220,60,34,58,77],"starter unchanged")
    check(rows.back()[4]>3*34 and rows.back()[6]>4*77,"mastery")
    return rows

func fight(place,family,lv):
    var r=R.new()
    r.configure({"wild":family,"region":place,"attributes":sheet_at(lv,1)})
    var step=Opener[family]
    check(r.shield>0 and step in r.weaknesses and not r.kit and r.bp==1,"unassisted patrol")
    for j in 20:
        if r.state!="choose":break
        var k=step if r.mp>=r.cost(step) else 0
        check(r.reserve() and r.begin(k),"one BP")
        while r.pending>0:r.strike()
        if r.state=="response":r.respond()
        if r.state=="recover":r.next_turn()
    check(r.state=="victory" and r.hp>0,"regional starting level can win "+place+" "+family)
    return [r.max_stag,r.turn,r.hp]

func bands():
    var total=0
    for area in Guide.ROUTES:
        var lv=[1,5,10][Guide.GRADE[area]]
        for route in Guide.ROUTES[area]:
            var a=fight(area,route[0],lv)
            var b=fight(area,route[0],20)
            check(a[0]==b[0] and b[1]<=a[1],"no scaling")
            print("PATROL ",area," ",route[0]," Lv",lv," ",a," Lv20 ",b)
            total+=1
    check(total==12,"all patrols")

func ledger():
    var survey=load("res://scripts/overland/survey.gd")
    var book=G.new()
    var flags={}
    for area in survey.SITE:
        for k in survey.SITE[area]:flags[k]=true
    check(flags.size()==60,"unique discoveries")
    var chests=["west","east","glen"]
    var kit=Kit.new()
    var items={}
    var visits=book.discover(survey,flags,chests,{},kit,items)
    var laps=book.discover(survey,flags,chests,Guide.GRADE,kit,items)
    for i in kit.FISH.size():kit.catches[i]=1
    var catches=book.discover(survey,flags,chests,Guide.GRADE,kit,items)
    check([visits,laps,catches]==[1960,630,448],"exploration rewards")
    check(book.discover(survey,flags,chests,Guide.GRADE,kit,items)==0,"no duplicate credit")
    print("DISCOVER ",visits," RACES ",laps," ALBUM ",catches," RANK ",G.level_at(visits+laps+catches))
    for fortune in [false,true]:
        var hunter=G.new()
        var stops=[5,10,15,20]
        var fought=0
        var record=[]
        while hunter.rank<G.CAP and fought<100:
            var area="Main" if hunter.rank<5 else ("Windward" if hunter.rank<10 else "Ridge")
            var kind=Guide.ROUTES[area][0][0]
            var stock={}
            var gain=hunter.hunt(kind,area,stock,false)
            hunter.grant(gain,stock)
            fought+=1
            if fortune and hunter.rank in [2,3]:
                var perk=12 if hunter.rank==2 else 13
                var first=perk not in hunter.nodes
                check(hunter.study(perk)==first and hunter.points()==0,"trade unlock once")
            if hunter.rank>=stops[0]:
                record.append(fought)
                stops.pop_front()
        check(record==([6,13,23,37] if fortune else [6,15,26,43]),"patrol bands")
        check(hunter.rank==G.CAP and hunter.xp==7391 and stops.is_empty(),"patrol-only growth")
        print("FARM ",fortune," ",record)

func archetypes():
    # 14 graph cuts per branch. Generate without the game's purchasing filters
    # or point calculator, then check every legal selection and unlock budget.
    var cuts=[[],[0]]
    for fork in [[1],[2],[1,2]]:
        for depth in 4:cuts.append([0]+fork+[3,4,5].slice(0,depth))
    var checked=0
    var pairs=0
    var bad=0
    for sword in cuts:
        for light in cuts:
            for heart in cuts:
                var nodes=[]
                var cost=0
                var group=[sword,light,heart]
                for school in 3:
                    for id in group[school]:
                        nodes.append(school*6+id)
                        cost+=[1,1,1,2,2,3][id]
                var hero=G.new()
                hero.xp=G.threshold(mini(cost+1,20))
                var ok=true
                for n in nodes:
                    if not hero.study(n):
                        ok=false
                        break
                check(ok==(cost<20),"independent budget "+str(nodes))
                if not ok:
                    bad+=1
                    continue
                checked+=1
                check(hero.points()==0,"first level that can afford cut")
                var saved=hero.snapshot()
                var recovered=G.new()
                recovered.restore(saved)
                check(recovered.snapshot()==saved and recovered.sheet()==hero.sheet(),"roundtrip")
                var rules=R.new()
                rules.configure({"attributes":recovered.sheet()})
                check((5 in sword)==(10 in rules.menu()) and (5 in light)==(11 in rules.menu()),"skill access")
                if 5 in sword and 5 in light:pairs+=1
                hero.forge.made=[5,5]
                for hand in 2:
                    for t in range(1,6):
                        var predicted=hero.sheet(hand,t)
                        check(hero.forge.equip(hand,t) and hero.sheet()==predicted,"try on")
    check(checked==2245 and bad==499 and pairs==12,"enumeration")
    print("TREES valid ",checked," over budget ",bad," dual skills ",pairs," previews ",checked*10)

func run():
    spread()
    bands()
    ledger()
    archetypes()
    done("PACING")
