extends "res://checks/ten_movie.gd"
## Replay the film's inputs on a finished game pack. Keep small RGB samples
## for comparison to the final H.264. No second lossless capture is needed.
var sample_cut=false
var sample_ids=[]

func begin():
    super()
    sample_cut=true

func keep(label):
    sample_cut=false
    super(label)

func sample_screen(n):
    await RenderingServer.frame_post_draw
    var raw=root.get_texture().get_image()
    check(raw.get_size()==Vector2i(1280,720),"frame size")
    # Downsample only the measurement. The movie and delivery stills are
    # never read or modified by the game.
    raw.resize(160,90,Image.INTERPOLATE_LANCZOS)
    var tag="probe_%04d"%n
    check(raw.save_png("res://checks/ten/"+tag+".png")==OK,"probe")
    sample_ids.append(n)

func _process(delta):
    var exit_now=super(delta)
    if sample_cut and (ticks-start_tick)%30==15:
        sample_screen(duration+ticks-start_tick)
    return exit_now

func run():
    if not check(rendered,"replay with --display"):return done("REPRISE")
    in_movie=true
    await super()

func done(code):
    if not failed:
        check(cuts.size()==15 and sample_ids.size()>=120,"film coverage")
        save_report("reprise",{"frame_ids":sample_ids,"fountain":game.letters.has("public"),
            "live_mural":field().objects.has("sun_wall")})
        check(game.letters.has("public") and not field().objects.has("sun_wall"),"fresh concert")
    super(code)
