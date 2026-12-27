extends "res://checks/ten_driver.gd"
const Rules=preload("res://scripts/battle/rules.gd")

func use(r,move):
    if not r.begin(move):return false
    while r.pending:r.strike()
    return true

func perks():
    var morning=Rules.new()
    morning.configure({"post":{"ink":0}})
    check(morning.bp==2,"morning")
    var tide=Rules.new()
    tide.configure({"post":{"ink":1,"chords":true},"mp":25})
    tide.shield=1
    check(use(tide,1) and tide.mp==26 and tide.restored_mana==3 and tide.gained_mp==5,"spell and rain")
    tide.respond()
    tide.next_turn()
    tide.shield=1
    check(use(tide,1) and tide.mp==22 and tide.gained_mp==0,"rain once")
    var sunset=Rules.new()
    sunset.configure({"post":{"ink":2}})
    sunset.shield=0
    check(sunset.forecast(0).total==78,"break resonance")
    var nest=Rules.new()
    nest.configure({"post":{"ink":3,"medicine":true},"hp":112,"bag":{"bread":2,"dew":0}})
    use(nest,0)
    nest.respond()
    check(nest.sheltered==55 and nest.hp==141,"refuge")
    nest.next_turn()
    nest.hp=10
    use(nest,4)
    check(nest.hp==128,"first bread")
    nest.respond()
    check(nest.sheltered==0 and nest.hp==96,"no second refuge")
    nest.next_turn()
    use(nest,4)
    check(nest.hp==184,"second bread")
    game.fresh(true)
    game.letters.ink=0
    var trial=Rules.new()
    trial.configure(game.begin_battle())
    check(trial.ink==-1,"trials retain standard rules")
    game.fresh()
    var corrupt=Cases.new()
    corrupt.restore({"edition":1,"ink":99,"companion":-4,"marks":["nonsense","mail1","mail1",false]})
    check(corrupt.ink==-1 and corrupt.companion==0 and corrupt.marks.size()==1,"safe additive save")

func route_test():
    var count=0
    for layer in range(-1,4):
        for marks in range(6):
            for guard in range(7):
                for phase in [1,2]:
                    for attack in [0,1,2,6,7,10,11]:
                        for charge in 4:
                            var r=Rules.new()
                            r.configure({"sky_mail":true,"kit":{"level":4},"attributes":{"nodes":[Rules.Stars.METEOR,Rules.Stars.AURORA]},"post":{"ink":layer}})
                            r.seals=marks
                            r.shield=guard
                            r.phase=phase
                            r.bp=5
                            for j in charge:r.reserve()
                            var pre=r.forecast(attack)
                            check(pre==r.forecast(attack) and r.seals==marks and r.shield==guard,"pure forecast")
                            check(use(r,attack),"valid post art")
                            check(pre.total==r.action_damage and pre.cracks==r.stunned,"forecast delivery")
                            check(r.seals-marks==int(r.attuned),"only one seal per action")
                            if r.attuned and marks%3==2:check(r.shield==0,"complete mail")
                            if r.state=="response":
                                var a=r.intent()
                                if r.attuned and a.kind=="hit":check(a.damage==roundi(r.next_attack().damage*.5),"matched reduction")
                                check(r.respond()==a,"forecast intent")
                            count+=1
                            if failed:return
    print("Verified postmark outcomes ",count)

func balance():
    var result=[]
    for level in [1,5,8,10,12,14,16,20]:
        for style in ["simple","mail","burst"]:
            game.fresh()
            game.hero.xp=game.hero.threshold(level)
            var r=Rules.new()
            r.configure({"attributes":game.hero.sheet(),"sky_mail":true,"bag":{"bread":2,"dew":1}})
            var turns=0
            while r.state=="choose" and turns<42:
                turns+=1
                var action=0
                var boosts=0
                if style!="simple":
                    action=r.sign_element()
                    if r.shield==0:
                        if r.bp==5:action=6
                        else:
                            boosts=mini(3,r.bp)
                            action=2
                    elif style=="burst":boosts=mini(r.bp,2)
                    if r.hp<98 and r.bag.bread>0 and r.shield>0:action=4
                    if r.reason(action)!="":action=0
                for j in boosts:r.reserve()
                check(use(r,action),"balance command")
                if r.state=="response":r.respond()
                r.next_turn()
            var win=r.state=="victory"
            if style=="mail" and level>=12:check(win,"recommended level can win")
            if style=="simple" and level<8:check(not win,"nontrivial challenge")
            result.append({"rank":level,"style":style,"turns":turns,"win":win,"hp":r.hp,"left":r.stag_hp})
    print("Mail builds ",result.filter(func(a):return a.style=="mail"))
    save_report("balance",result)

func run():
    perks()
    if not failed:route_test()
    if not failed:balance()
    done("POSTMARKS")
