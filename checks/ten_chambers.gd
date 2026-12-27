extends "res://checks/ten_driver.gd"
## Opening, failing, replaying and completing both chambers with real input.
func awaken(id):
    var where=Roads.DEST[id]
    await stand(where[0],where[2]+Vector3(.97,0,1.4),214)
    await key(KEY_G)
    await frames(51)
    var f=field()
    check(f.nearby==id and f.post.sites.available(id),"lit "+id)
    await shot(id+"_lit")
    await key(KEY_E)
    await frames(18)
    return f.post.puzzle

func tap_path(puzzle,expected:bool):
    var path=[0,2,4,5]
    for i in path:
        if i==4:
            var q=puzzle.mirror_rect(i).get_center()
            await click(q.x,q.y)
        else:await key(KEY_1+i)
    check(puzzle.solved==expected,"trace path to moon well")

func echo(puzzle,notes):
    for i in 370:
        if not puzzle.listening:break
        await process_frame
    check(not puzzle.listening,"visual call ends")
    for note in notes:
        await key(KEY_1+note)
        await frames(9)

func run():
    game.fresh()
    await enter()
    var m=game.letters
    await converse("ten_reed",0)
    var b=await awaken("ten_lyre")
    if not check(b!=null and field().mode=="chamber","open grove"):
        done("CHAMBERS")
        return
    await frames(39)
    await shot("rains")
    await echo(b,[2])
    check(b.miss==1 and not m.has("chords"),"wrong note")
    await key(KEY_ESCAPE)
    check(field().mode=="free" and actor.is_physics_processing(),"cancel")
    await key(KEY_E)
    await echo(b,[0,2,1])
    check(b.round_id==1,"second pattern")
    await key(KEY_H)
    await frames(101)
    await shot("song")
    await echo(b,[2,0,1,0,2])
    check(m.has("chords") and b.solved and game.pin_id=="ten_reed","secret settled")
    await shot("answered")
    await key(KEY_ENTER)
    await converse("ten_reed",0)
    check(m.has("done2"),"report grove")
    var lens=await awaken("ten_lens")
    if not check(lens!=null and field().mode=="chamber","open mirror"):
        done("CHAMBERS")
        return
    await key(KEY_2)
    await key(KEY_R)
    check(not lens.solved and lens.parts==lens.START,"reset")
    await key(KEY_H)
    await shot("lunar")
    await key(KEY_H)
    await tap_path(lens,true)
    await frames(17)
    await shot("moonbeam")
    check(m.has("mirror"),"well recorded")
    await key(KEY_E)
    var xp=game.hero.xp
    await key(KEY_E)
    await tap_path(lens,true)
    await key(KEY_ESCAPE)
    check(field().mode=="free" and game.hero.xp==xp,"no repeat")
    await converse("ten_glass",0)
    await converse("ten_glass",0)
    check(m.has("done4"),"lens before mission")
    await key(KEY_L)
    await key(KEY_D)
    await key(KEY_D)
    await key(KEY_E)
    check(game.pin_id=="ten_mail0","lens finds lost letters")
    materials(world)
    done("CHAMBERS")
