extends "res://checks/driver.gd"
## Optional offline fitting room. Export the actual runtime sheet and opening
## hits so the HTML view never copies the growth or combat formula.
const Hero=preload("res://scripts/growth/progression.gd")
const Stars=Hero.Stars
const Smith=Hero.Smith
const Rules=preload("res://scripts/battle/rules.gd")
const Gear=preload("res://scripts/seven/ledger.gd")
const Plan=preload("res://checks/eight_plan.gd")
const VIEW="res://checks/eight/planner.json"
const TRAITS=[Stars.EDGE,Stars.FLAME,Stars.CLOAK]
var tables:=[]
var hits:=[]
var coverage:=0

func profile(lv,rod,coat,bits):
    var hero=Hero.new()
    hero.xp=hero.threshold(lv)
    hero.forge.made=[rod,coat]
    for k in 2:check(hero.forge.equip(k,hero.forge.made[k]),"wear")
    for i in 3:
        if bits&(1<<i):hero.nodes.append(TRAITS[i])
    return hero

func first_hit(r,index):
    var result=r.segment(index,0,1,r.armor,true)
    return result.damage

func arrays():
    # Factor the table along the two independent inputs. Rows for partial
    # modifiers are internal probes, never offered as talent configurations.
    for lv in range(1,Hero.CAP+1):
        for rod in range(1,6):
            for coat in range(1,6):
                for bits in 8:
                    var stats=profile(lv,rod,coat,bits).sheet()
                    var r=Rules.new()
                    r.configure({"attributes":stats})
                    var row=[]
                    for k in Hero.ATTR:row.append(stats[k])
                    row.append(r.intent().damage)
                    r.kit=["shell"]
                    row.append(r.intent().damage)
                    tables.append(row)
            for bits in 32:
                var h=profile(lv,rod,1,bits&3)
                if bits&4:h.nodes.append(Stars.PRISM)
                var r=Rules.new()
                r.configure({"attributes":h.sheet(),"kit":{"level":4 if bits&16 else 1,
                    "slots":["cinder"] if bits&8 else []}})
                hits.append([first_hit(r,0),first_hit(r,1),first_hit(r,2)])

func verify(lv,rod,coat,stars,slots,lamp):
    var h=profile(lv,rod,coat,0)
    for id in stars:check(h.study(id),"legal path")
    var stats=h.sheet()
    var kit={"level":lamp,"slots":slots}
    var a=(lv-1)*5+rod-1
    var root=int(Stars.EDGE in h.nodes)+2*int(Stars.FLAME in h.nodes)
    var i=(a*5+coat-1)*8+root+4*int(Stars.CLOAK in h.nodes)
    var j=a*32+root+4*int(Stars.PRISM in h.nodes)+8*int("cinder" in slots)+16*int(lamp==4)
    for attr in 6:check(tables[i][attr]==stats[Hero.ATTR[attr]],"sheet")
    for skill in 3:
        var r=Rules.new()
        r.configure({"attributes":stats,"kit":kit})
        check(tables[i][6+int("shell" in slots)]==r.intent().damage,"raw damage")
        check(r.begin(skill) and r.strike().damage==hits[j][skill],"first segment")
        coverage+=1

func run():
    arrays()
    var levels=[]
    for i in range(1,Hero.CAP+1):levels.append(Hero.threshold(i))
    var presets=[
        ["镇西初胜",2,1,1,1,["",""],[]],
        ["行商练级",10,3,3,2,["boots","prism"],[12,13,14,15,16,6]],
        ["剑杖破盾",20,5,5,4,["amber","moon"],Plan.SWORD],
        ["秘术续航",18,4,4,4,["amber","moon"],Plan.MAGIC.slice(0,11)], # 17 points at Lv.18.
        ["守灯长旅",20,5,5,4,["moss","shell"],Plan.HEART],
        ["双星破阵",20,5,5,4,["amber","cinder"],Plan.DUET]]
    for p in presets:verify(p[1],p[2],p[3],p[6],p[5],p[4])
    var rng=RandomNumberGenerator.new()
    rng.seed=81283
    for i in 2500:
        var h=Hero.new()
        h.xp=levels[i%20]
        for step in 24:h.study(rng.randi_range(0,17))
        var ids=Gear.GEAR.keys()
        var x=rng.randi_range(0,7)
        var gear=[ids[x],ids[(x+rng.randi_range(1,7))%8]]
        verify(h.rank,rng.randi_range(1,5),rng.randi_range(1,5),h.nodes,gear,rng.randi_range(1,4))
    check(tables.size()==4000 and hits.size()==3200 and coverage==7518,"verification size")
    var data={"levels":levels,"tables":tables,"hits":hits,"labels":Hero.LABELS,"presets":presets,
        "star":{"titles":Stars.TITLES,"price":Stars.COST,"name":Stars.NAMES,"paths":Stars.PATHS,
            "info":Stars.INFO,"parent":Stars.PARENT,"root":TRAITS,"element":Stars.PRISM},
        "smith":{"type":Smith.TYPES,"name":Smith.NAMES,"notes":Smith.NOTE,"tiers":Smith.RANKS,
            "price":Smith.PRICE,"recipe":Smith.RECIPE,"source":Smith.SOURCE,"items":Hero.MATERIALS},
        "gear":Gear.GEAR,"lamp":Gear.LAMP,"samples":coverage}
    var f=FileAccess.open(VIEW,FileAccess.WRITE)
    f.store_string(JSON.stringify(data,"",false))
    f.close()
    print("FITTING ",tables.size()," sheets, ",hits.size()," hit rows, ",coverage," checked attacks")
    done("TABLES")
