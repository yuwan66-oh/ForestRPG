extends "res://checks/ten_driver.gd"
## Compare the compact board to an independent square-by-square reference.
const Game=preload("res://scripts/post/lamps.gd")
var g=Game.new()
var tries:=0
func witness(slot:int,n:int):
    var used=g.hands[g.side][slot]
    var before=g.lights.duplicate()
    var locked=g.fixed
    var side=g.side
    var mask=0
    for i in 16:
        if locked&(1<<i):continue
        var v=Vector2i(i%4-n%4,(i>>2)-(n>>2))
        if v==Vector2i.ZERO or v in Game.RAYS[used]:mask|=1<<i
    check(mask==g.coverage(slot,n) and g.play(slot,n),"footprint "+str([n,slot,used]))
    check(g.lights[side]==(before[side]|mask) and g.lights[1-side]==(before[1-side]&~mask),"colors")
    check((g.lights[0]&g.lights[1])==0 and g.fixed==(locked|(1<<n)),"no shared lamp")
    check(not g.legal(0,n) and not g.play(slot,n),"no overwrite")
    tries+=1

func run():
    var packs=[[0,1,2,3],[1,5,13,15],[0,11,13,15],[4,5,11,15],[12,9,6,4],[10,14,3,8]]
    for mask in 65536:
        check(Game.count(mask)==String.num_int64(mask,2).count("1"),"mask cardinality")
        if failed:return done("LAMPS")
    for stamp in 16:
        for i in 16:
            g.start(4,[stamp,0,2,3])
            witness(0,i)
    var records=[]
    var max_think=0
    for id in 6:
        var scores=[]
        for pack in packs:
            var entry=[]
            for sample in 4:
                g.start(id,pack)
                while not g.over():
                    var start=Time.get_ticks_usec()
                    var move=g.choose(id if g.side==1 else (3 if sample==0 else 6))
                    max_think=maxi(max_think,Time.get_ticks_usec()-start)
                    if not check(g.legal(move.x,move.y),"legal choice"):return done("LAMPS")
                    witness(move.x,move.y)
                check(g.history.size()==8 and Game.count(g.fixed)==8 and g.score(0)>=4 and g.score(1)>=4,"eight lit lamps")
                check(g.choose(6)==Vector2i(-1,-1) and not g.legal(0,0),"locked after settlement")
                entry.append(g.score(0)-g.score(1))
            scores.append(entry)
        print("Rival ",id," results ",scores)
        var wins=false
        for pair in scores:
            if pair.max()>0:wins=true
        check(wins,"defeatable "+str(id))
        records.append(scores)
    print("Validated ",tries," plies and all 65536 score masks, max search time ",max_think," microseconds")
    save_report("lamps",{"matches":records,"max_think_usec":max_think,"plies":tries})
    done("LAMPS")
