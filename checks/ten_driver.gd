extends "res://checks/nine_driver.gd"

func shot(label):
    if not rendered or in_movie:return
    evidence.append([label,ticks])
    await RenderingServer.frame_post_draw
    var img=root.get_texture().get_image()
    check(img.get_size()==Vector2i(1280,720),"viewport "+label)
    check(img.save_png("res://checks/ten/"+label+".png")==OK,label)
    print("Captured ",label)

func save_report(filename,data):
    var output=FileAccess.open("res://checks/ten/"+filename+".json",FileAccess.WRITE)
    output.store_string(JSON.stringify(data,"  "))
    output.close()

const Roads=preload("res://scripts/post/roads.gd")
const Cases=preload("res://scripts/post/mailbag.gd")
func approach(id:String,offset=Vector3(.48,0,1.17),settle=12):
    var where=Roads.DEST[id]
    await stand(where[0],where[2]+offset,settle)
    if not check(field().nearby==id,"reached "+id+" got "+field().nearby+" at "+str(here())):await shot("miss_"+id)

func finish_pages(capture=""):
    var f=field()
    check(f.mode=="talk","story active "+str(f.mode))
    for _i in 18:
        if f.mode!="talk":return
        await frames(10)
        if f.chars<f.pages[f.page].length():await key(KEY_E)
        if f.post.choosing():
            if capture!="":
                await frames(16)
                await shot(capture)
            return
        if f.page==f.pages.size()-1 and capture!="":
            await frames(15)
            await shot(capture)
        await key(KEY_E)
    check(false,"stuck in conversation")

func converse(id,answer=-1,capture="",offset=Vector3(.48,0,1.17)):
    await approach(id,offset)
    if failed:return
    await key(KEY_E)
    await finish_pages(capture)
    if answer>=0:
        if not check(field().post.choosing(),"choice "+id):return
        if not check(field().post.options.size()>answer,"answer "+id):return
        await key(KEY_1+answer)
        if field().mode=="talk":await finish_pages()
