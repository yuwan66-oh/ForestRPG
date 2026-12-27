extends "res://checks/seven_driver.gd"
## Use the packed continent without any overrides, including the actual collision
## shapes. Only the setup of isolated probes may position the player directly.
const Geo=preload("res://scripts/overworld/geography.gd")
var world
var changes:=0

func count_changes():
    changes+=1

func field():
    if current_scene.name=="Overworld":return current_scene.field
    return super()

func here():
    return field().here()

func enter(place:="Main",point=null):
    if not changes and not scene_changed.is_connected(count_changes):scene_changed.connect(count_changes)
    travel.change(Atlas.PATH[place],false,point)
    await arrive("Overworld")
    if failed:return
    world=current_scene
    bind_field()
    await frames(6)
    check(world.region==place,"entered "+place)

func stand(place:String,local:Vector3,delay=9):
    release()
    Input.action_release("sprint")
    world.arrive(place,Geo.location(place,local)+Vector3.UP*.022,Vector2.DOWN)
    score.scene_music()
    await frames(delay)
    check(world.region==place,"right zone "+place+" at "+str(local))
    check(actor.is_on_floor(),"on floor "+place+" "+str(local)+" => "+str(actor.position))

func aim(direction:Vector2):
    for pair in [["move_right",direction.x],["move_left",-direction.x],["move_down",direction.y],["move_up",-direction.y]]:
        if pair[1]>.001:Input.action_press(pair[0],pair[1])
        else:Input.action_release(pair[0])

func shot(label):
    if not rendered or in_movie:return
    evidence.append([label,ticks])
    await RenderingServer.frame_post_draw
    var img=root.get_texture().get_image()
    check(img.get_size()==Vector2i(1280,720),"viewport "+label)
    check(img.save_png("res://checks/nine/"+label+".png")==OK,label)
    print("Captured ",label)

func save_report(filename,data):
    var output=FileAccess.open("res://checks/nine/"+filename+".json",FileAccess.WRITE)
    output.store_string(JSON.stringify(data,"  "))
    output.close()
