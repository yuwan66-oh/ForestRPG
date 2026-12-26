extends "res://checks/eight_journey.gd"
## An alternate, patrol-only run. Travel, ambush, learn the merchant perk,
## recall sleeping enemies and equip crafted items using actual game inputs.
## No story, quest, ore, discovery, meal, accessory, camp or test-stat grants.
var merchant=false
var recalls=0
var levels=[]
var regions={}
var income=0
var looted={}

func series(index,count):
    for j in count:
        if failed:return
        var p=field().place
        var mob=field().roamers[index]
        var kind=mob.kind
        var asleep=not mob.visible
        var before=game.hero.rank
        var purse=game.kit.coins
        var xp=game.hero.xp
        var rich=merchant and extra_fights.size()>=3
        var n=[84,138,205][BEAST.GRADE[p]]
        var change=roundi(n*1.2) if rich else n
        var coins=BEAST.SPECIES[kind].gold
        if rich:coins=roundi(coins*1.25)
        await kill(index,extra_fights.is_empty())
        if failed:return
        var g=game.hero
        if asleep:recalls+=1
        var a=extra_fights.back()
        regions[p]=regions.get(p,0)+1
        var wins=extra_fights.size()
        check(g.wins==wins and g.sentinels.is_empty() and game.kit.drops==wins,"patrol "+str(wins))
        check(a.rank==before and a.level==BEAST.RANKS[p][index],"fixed enemy level")
        check(g.received.is_empty() and book.ratio().x==0,"no other progress "+str(g.received))
        check(g.xp==mini(xp+change,7391) and a.xp==g.xp-xp,"EXP "+str(wins))
        check(game.kit.coins==purse+coins,"purse")
        income+=coins
        for key in a.drops:
            looted[key]=looted.get(key,0)+a.drops[key]
        if g.rank>before:
            levels.append(wins)
            check(g.rank==before+1 and game.hp==game.HP and game.mp==game.MP,"level refill")
        if wins==3:
            check(g.rank==3,"first fork")
            await light([12,13] if merchant else [12,6])
        if g.rank==14 and before==13:
            await light([11,0] if merchant else [11])
        if g.rank==20:
            check(j==count-1,"do not count surplus wins")
            await key(KEY_TAB)
            await shot("patrol_limit")
            await key(KEY_ESCAPE)

func smith_round(tier):
    if failed:return
    await visit("Main")
    if failed:return
    await smithy([0,1])
    check(game.hero.forge.worn==[tier,tier],"tier "+str(tier))
    var stock=looted.duplicate()
    for row in forged:
        var bill=SMITH.RECIPE[row[0]][row[1]-1]
        for k in bill:
            stock[k]-=bill[k]
            if stock[k]==0:stock.erase(k)
    check(stock==game.hero.stock and game.kit.coins+paid==income,"loot and charges")

func patrols():
    income=game.kit.coins
    await series(0,1)
    await series(1,1)
    await cross("ForestTrail")
    await series(0,4)
    if failed:return
    check(game.hero.rank==5,"after 6 patrols")
    await light([6,8] if merchant else [8,7])
    await smith_round(2)
    await cross("Windward")
    await series(0,3)
    await visit("Main")
    await cross("Harbor")
    await series(0,4 if merchant else 6)
    if failed:return
    check(game.hero.rank==10,"middle")
    await light([7,9,10] if merchant else [9,10,0])
    await smith_round(3)
    await visit("Windward")
    await cross("Tidevault")
    await series(0,5)
    await visit("Windward")
    await cross("Ridge")
    await series(0,19 if merchant else 23)
    if failed:return
    check(game.hero.rank==20 and game.hero.xp==7391,"cap")
    await smith_round(4)
    if failed:return
    check(game.kit.light==1 and game.kit.slots==["",""] and game.hero.forge.made==[4,4],"two IV with base lamp")
    check(11 in game.hero.nodes and game.hero.received.is_empty() and game.hero.wins==extra_fights.size(),"combat only")
    check(regions.size()==6 and paid==405 and scans.is_empty() and not game.hero.ascents,"all regions")
    check(game.saved.growth==game.hero.snapshot() and game.saved.kit==game.kit.snapshot(),"checkpoint")
    var at=[]
    for i in [5,10,15,20]:at.append(levels[i-2])
    check(at==([6,13,23,37] if merchant else [6,15,26,43]),"pace "+str(at))
    check(recalls==game.hero.wins-7,"bell on every repeat")

func shot(label):
    if rendered and root.mode==Window.MODE_MINIMIZED:
        # Ask the GPU for a real post-draw frame when desktop presentation
        # has been suppressed. The usual harness still validates the viewport.
        (func():RenderingServer.force_draw(false,1./60.)).call_deferred()
    await super(label)

func run():
    if rendered and "offscreen" in OS.get_cmdline_user_args():
        root.unfocusable=true
        root.mode=Window.MODE_MINIMIZED
    merchant="merchant" in OS.get_cmdline_user_args()
    cutoff=147000
    await load_at(ProjectSettings.get_setting("application/run/main_scene"))
    if not check(current_scene.name=="Title" and score.testing and game.saved.is_empty(),"empty profile"):
        done("GRIND")
        return
    await frames(86)
    await key(KEY_ENTER)
    await enter("Main")
    if not failed:await patrols()
    release()
    Input.action_release("sprint")
    if failed and current_scene:await shot("grind_halt")
    var report={"passed":not failed,"merchant":merchant,"ticks":ticks,"distance":walked,"inputs":attacks,
        "levels":levels,"recalls":recalls,"regions":regions,"wins":extra_fights,"steps":milestones,
        "payments":paid,"forged":forged,"loot":looted,"profile":game.hero.snapshot(),
        "ledger":game.kit.snapshot(),"materials":surface_count,"gates":gates}
    var path="merchant" if merchant else "regular"
    var file=FileAccess.open("res://checks/eight/grind_"+path+".json",FileAccess.WRITE)
    file.store_string(JSON.stringify(report,"  "))
    file.close()
    print("FARM ",path," ",regions," beats ",levels," recalls ",recalls," ticks ",ticks," wallet ",game.kit.coins)
    done("GRIND")
