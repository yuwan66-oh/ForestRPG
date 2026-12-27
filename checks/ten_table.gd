extends "res://checks/ten_driver.gd"
## The board can only be offered after helping the villager. All stamp
## edits, retreats and matches below go through actual game inputs.
var table
func tap_box(box):
    await click(box.get_center().x,box.get_center().y)

func settle():
    check(await wait_for(func():return table.mode=="done" or table.g.side==0,115),"waiting for opponent")

func choose(i:int,device:=0):
    if device:await tap_box(table.handbox(i,0))
    else:await key(KEY_1+i)

func place(idx:int,device:=0):
    if device:
        await tap_box(table.cell(idx))
    else:
        for i in posmod(idx%4-table.pos%4,4):await key(KEY_D)
        for i in posmod((idx>>2)-(table.pos>>2),4):await key(KEY_DOWN)
        await key(KEY_E)

func one_match(id,device,style=6):
    var board=table.g
    for n in 4:
        await settle()
        if failed:return
        if id==0 and n==0:
            await key(KEY_H)
            check(board.legal(table.slot,table.pos) and table.note!="","hint")
            var history=board.history.size()
            await tap_box(table.cell(board.last[2]))
            check(board.history.size()==history,"occupied square")
        var move=board.choose(style)
        await choose(move.x,device)
        if id==0 and n==2:
            await key(KEY_H)
            await shot("board")
            await choose(move.x,device)
        await place(move.y,device)
        check(board.history.size()==2+2*n,"move "+str([move,n]))
        if failed:return
    check(board.over() and table.mode=="done","end")
    check(table.won==(board.score(0)>board.score(1)),"victory")
    if table.won:check(game.letters.has("won%d"%id),"first stamp")
    await frames(15)

func run():
    cutoff=16500
    game.fresh()
    var m=game.letters
    var file="user://lamps.cfg"
    await enter()
    await converse("ten_paws",-1)
    check(field().post.options[0][1]=="take","help first")
    await key(KEY_ESCAPE)
    for i in 6:
        m.grant(game,"start%d"%i)
        m.grant(game,"done%d"%i)
    for id in 6:
        await converse(Roads.SIDES[id],0)
        if not check(field().mode=="lamps","play with "+str(id)):return done("TABLE")
        table=field().post.duel
        if id==0:
            await shot("invitation")
            await key(KEY_F)
            await tap_box(table.stamp(12))
            check(table.hand==[0,1,2,3] and table.note.begins_with("收集"),"protected deck")
            await key(KEY_ESCAPE)
            for i in 12:m.grant(game,"mail%d"%i)
            await tap_box(table.CHANGE)
            for i in [0,2,3,5,13,15]:await tap_box(table.stamp(i))
            check(table.hand==[1,5,13,15] and table.mode=="pack","four unique stamps")
            await shot("stampbook")
            await key(KEY_F)
        else:await key(KEY_ENTER)
        var coins=game.kit.coins
        for attempt in 6:
            if attempt:await key(KEY_E)
            await one_match(id,(attempt+id)%2,3 if attempt==0 else 6)
            if failed:return done("TABLE")
            if table.won:break
        check(table.won and table.prize and game.kit.coins==coins+54,"earned first reward "+str(id))
        if failed:return done("TABLE")
        if id==0:
            await shot("chess_prize")
            await tap_box(table.START)
            await one_match(0,1,6)
            check(not table.prize and game.kit.coins==coins+54,"no double reward")
        if id==5:await shot("master")
        await key(KEY_E)
        await key(KEY_ESCAPE)
        check(field().mode=="free" and game.saved.letters==m.snapshot(),"clean retreat")
    check(m.pack==[1,5,13,15] and m.count("won",6)==6,"tour")
    var data=m.snapshot()
    check(game.write_trip(file),"write")
    game.fresh()
    check(game.read_trip(file),"read")
    game.resume_trip()
    await arrive("Overworld")
    check(game.letters.snapshot()==data,"mail profile")
    var clone=Cases.new()
    clone.restore({"edition":1,"pack":[1,1,2,3],"marks":["mail2"],"scores":[11,12,32,11,0,3]})
    check(clone.pack==[0,1,2,3] and clone.scores.max()==0 and not clone.owns(15),"invalid data")
    save_report("table",data)
    done("TABLE")
