extends "res://checks/seven_trek.gd"
## Optional focused replay after seven_trek or eight_journey. The entire
## detour is also exercised from scratch at the end of both full runs.
func run():
    cutoff=10200
    await load_at(ProjectSettings.get_setting("application/run/main_scene"))
    await frames(48)
    var slot="route8_ascended" if "ascended" in OS.get_cmdline_user_args() else "trek7_return"
    if not check(game.read_trip("user://"+slot+".cfg"),"first run the corresponding full journey"):return done("DETOUR")
    game.resume_trip()
    await enter("Main")
    if not failed:await walk_to_library()
    check(visited==["Main","Harbor","Main","Archive","Main"],"round trip "+str(visited))
    done("DETOUR")
