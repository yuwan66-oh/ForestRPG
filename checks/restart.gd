extends "res://checks/driver.gd"
## Run via restart.ps1 in a separate, explicitly named test profile only.
## No action is sent before checking the engine's resolved user directory.
func run():
    var args=OS.get_cmdline_user_args()
    var location=ProjectSettings.globalize_path("user://").replace("\\","/").trim_suffix("/")
    if not check(args.size()==2 and not score.testing and location.get_file().begins_with("ForestRPG_Probe_") and location==args[1].replace("\\","/"),"isolated profile"):
        done("PROFILE")
        return
    var part=args[0]
    await load_at(travel.TITLE)
    var front=current_scene.get_node("Overlay/Front")
    if part=="write":
        check(game.saved.is_empty(),"fresh profile")
        await key(KEY_DOWN)
        await key(KEY_DOWN)
        await key(KEY_ENTER)
        await key(KEY_LEFT)
        await key(KEY_DOWN)
        await key(KEY_RIGHT)
        await key(KEY_DOWN)
        await key(KEY_LEFT)
        await key(KEY_DOWN)
        await key(KEY_ENTER)
        await key(KEY_ESCAPE)
        check(FileAccess.file_exists(score.OPTIONS),"options written by settings")
        await key(KEY_UP)
        await key(KEY_UP)
        await key(KEY_ENTER)
        await arrive("Main")
        await walk_to(-1.29,1.93)
        await chat("elder")
        for loc in [[2.9,2.11],[3.36,1.06],[7.11,-.16]]:
            await walk_to(loc[0],loc[1])
        await chat("baker")
        await walk_to(9.51,3.64)
        await chat("east")
        await key(KEY_TAB)
        await click(945,110)
        await arrive("Title")
        check(FileAccess.file_exists(game.PROFILE) and FileAccess.file_exists(game.PROFILE+".bak"),"two generations on disk")
    else:
        if not check(front.order[0]==4 and not game.saved.is_empty(),"continue offered at process launch"):
            done("PROFILE")
            return
        if part=="recover":
            check(game.notifications.size()>0 and "备用" in game.notifications[0],"backup read at startup")
        else:check(game.notifications.is_empty(),"primary read at startup")
        await key(KEY_ENTER)
        await arrive("Main")
        if failed:done("PROFILE");return
        check(field().player.position.distance_to(Vector3(9.51,0,3.64))<.13,"position")
        check(game.has("oath") and game.has("baker") and game.has("wind") and game.opened==["east"],"restored quest, item, chest")
        check(game.bag.bread==2 and game.hp==220 and game.mp==60,"restored inventory")
        check(not field().nearby=="east","opened chest no longer invites opening")
        check(game.saved.place=="Main" and game.clock>4.,"world and clock")
    check(score.music==7 and score.sounds==9 and score.quality==1 and not score.motion,"persistent volume, motion and quality")
    print(part," ",game.saved.place," ",game.bag," ",game.flags," music ",score.music," sfx ",score.sounds," quality ",score.quality," motion ",score.motion)
    done("PROFILE")
