extends "res://checks/seven_driver.gd"
## Cross-links do not debit or craft. Keyboard routes to first shortage, a
## click targets a specific source, including bosses, ore or a guardian.
func run():
    game.fresh()
    await load_at(ProjectSettings.get_setting("application/run/main_scene"))
    await frames(118)
    await shot("title8")
    await key(KEY_ENTER)
    await arrive("Main")
    bind_field()
    await frames(125)
    await key(KEY_TAB)
    await shot("bag8")
    var h=game.hero
    for i in 3:
        var at=field().pack.feature(i).get_center()
        await click(at.x,at.y)
        if not check(field().mode==["forge","hunts","tower"][i],"button "+str(i)):break
        await key(KEY_ESCAPE)
        if i<2:await key(KEY_TAB)
    var before=h.snapshot()
    var coins=game.kit.coins
    var f=field()
    for j in h.MATERIALS.size():
        var keyname=h.MATERIALS.keys()[j]
        await key(KEY_F)
        await key(KEY_Z)
        var target=f.wardrobe.source(keyname)
        if j==0:await shot("sources8")
        await click(135+j%2*565,162+72*int(j/2.))
        if not check(f.mode=="free" and game.pin_place==target[0] and game.pin_id==target[1],"source "+keyname):break
        check(book.location(target[0],target[1]).size()>=3,"precise")
        if j==3:await shot("pin8")
    await key(KEY_F)
    await key(KEY_R)
    check(game.pin_id=="forge","all present to forge")
    await key(KEY_F)
    await key(KEY_DOWN)
    await key(KEY_R)
    check(game.pin_id=="patrol0" and game.pin_place=="Main","first missing item")
    await key(KEY_F)
    await key(KEY_UP)
    await shot("legend8")
    await click(588,443)
    check(game.pin_place=="ForestTrail" and game.pin_id=="@2","direct jade location")
    check(game.hero.snapshot()==before and game.kit.coins==coins,"no unintended purchase")
    game.checkpoint()
    await key(KEY_TAB)
    await key(KEY_LEFT)
    await key(KEY_ENTER)
    await arrive("Title")
    await frames(50)
    await shot("continue8")
    done("GUIDES")
