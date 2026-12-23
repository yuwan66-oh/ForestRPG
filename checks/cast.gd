extends "res://checks/driver.gd"
func run():
    var Folk=load("res://scripts/folk.gd")
    await load_at("res://main.tscn")
    current_scene.get_node("Landmarks").hide()
    current_scene.get_node("JourneyUI").hide()
    var hero=current_scene.get_node("Player")
    var cam=current_scene.get_node("Camera3D")
    var actors=[]
    hero.position=Vector3(-.27,0,4.25)
    cam.snap()
    cam.set_process(false)
    cam.position=Vector3(-.27,1.39,4.41)+cam.basis.z*14.1
    cam.attributes.dof_blur_near_distance=10.
    cam.attributes.dof_blur_far_distance=15.
    for row in [["elder",-3.68],["baker",-1.91],["host",1.36],["bard",2.94],["spirit",.25]]:
        var actor=Folk.new().configure(row[0])
        actor.position=Vector3(row[1],0,4.25 if row[0]!="spirit" else 6.56)
        current_scene.add_child(actor)
        check(actor.shadow!=null,"contact shadow")
        actors.append(actor)
        check(actor.texture_filter==0 and actor.texture.get_size()==Vector2(432,72),"folk format")
        if row[0]!="spirit":
            for j in 6:
                var cut=actor.texture.get_image().get_region(Rect2i(72*j,0,72,72))
                check(cut.get_used_rect().end.y==64,"feet")
    await frames(7)
    await shot("cast")
    var visited=[{},{},{},{},{}]
    for i in 125:
        await process_frame
        for j in 5:visited[j][actors[j].frame]=true
    for track in visited:check(track.size()==6,"animation coverage")
    done("CAST")
