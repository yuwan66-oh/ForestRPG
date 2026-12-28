extends "res://checks/driver.gd"
## Inspect the post-import rendering data. A GLB may have several surfaces,
## per-instance overrides, MultiMesh foliage and a particle draw pass.
var counts={"models":0,"standard":0,"unshaded":0,"billboards":0,"lights":0,"particles":0,"multimesh":0,"issues":0}
var shaders={}
var images={}
var pixels=0

# Look at the imported payload, not just the desired settings in Git.
# The same header is present in a cold import and inside the Win64 pack.
# Godot 4.7.2 GST2 (v1): codec at 36, extra levels at 44, bytes at 56.
func pixel_payloads(dir:String):
    for file in ResourceLoader.list_directory(dir):
        var path=dir+file
        if file.ends_with("/"):
            pixel_payloads(path)
            continue
        if not file.ends_with(".png"):continue
        var cfg=ConfigFile.new()
        if cfg.load(path+".import")!=OK:
            verify(false,"missing import "+path)
            return
        var blob=FileAccess.open(cfg.get_value("remap","path",""),FileAccess.READ)
        if not blob:
            verify(false,"missing texture "+path)
            return
        var header=blob.get_buffer(72)
        blob.close()
        if header.size()!=72 or header.slice(0,4).get_string_from_ascii()!="GST2" or header.decode_u32(4)!=1:
            verify(false,"unexpected texture header "+path)
            return
        verify(header.decode_u32(44)==0,path+" extra mipmap levels "+str(header.decode_u32(44)))
        var kind=header.decode_u32(36)
        var lossless=kind==2 and header.slice(64,72).get_string_from_ascii()=="WEBPVP8L"
        lossless=lossless or (kind==1 and header.slice(57,60).get_string_from_ascii()=="PNG")
        verify(lossless,path+" lossless encoding")
        pixels+=1

func verify(ok:bool,note:String):
    if not ok:counts.issues+=1
    check(ok,note)

func surface(mat:Material,where:String):
    if mat is BaseMaterial3D:
        counts.standard+=1
        verify(mat.roughness>=.95 and mat.metallic==0 and mat.metallic_specular==0,where+" matte")
        verify(mat.texture_filter==BaseMaterial3D.TEXTURE_FILTER_NEAREST,where+" nearest")
        if mat.albedo_texture:images[mat.albedo_texture.resource_path]=true
    elif mat is ShaderMaterial:
        counts.unshaded+=1
        verify(mat.shader!=null,where+" valid shader")
        if mat.shader:
            shaders[mat.shader.resource_path]=true
            var code=mat.shader.code
            verify("unshaded" in code,where+" unshaded effect")
            for ln in code.split("\n"):
                if "sampler2D " in ln:verify("filter_nearest" in ln,where+" sampled nearest")
    else:verify(false,where+" missing surface")

func mesh_pass(mesh,where,owner_node=null):
    verify(mesh!=null,where+" mesh")
    if not mesh:return
    for i in mesh.get_surface_count():
        var mat=owner_node.get_active_material(i) if owner_node else mesh.surface_get_material(i)
        surface(mat,where+" "+str(i))

func visit(node:Node):
    var tag=String(node.name)
    if node is MeshInstance3D:
        mesh_pass(node.mesh,tag,node)
    elif node is MultiMeshInstance3D:
        counts.multimesh+=1
        mesh_pass(node.multimesh.mesh,tag)
    elif node is CPUParticles3D:
        counts.particles+=1
        mesh_pass(node.mesh,tag)
    elif node is GPUParticles3D:
        counts.particles+=1
        for i in node.draw_passes:mesh_pass(node.get_draw_pass_mesh(i),tag)
    elif node is Light3D:
        counts.lights+=1
        verify(node.light_specular==0.,tag+" specular light")
    elif node is SpriteBase3D:
        counts.billboards+=1
        verify(node.texture_filter==BaseMaterial3D.TEXTURE_FILTER_NEAREST and not node.shaded,tag+" matte paper")
        if node.material_override:
            surface(node.material_override,tag+" override")
            if node is Sprite3D and node.get_parent().name=="Stag":
                var mat=node.material_override
                verify(mat.get_shader_parameter("pose_tex")==node.texture,"pose binding")
                var text=mat.shader.code.replace(" ","")
                for v in ["ROUGHNESS=1.0;","SPECULAR=0.0;","METALLIC=0.0;"]:
                    verify(v in text,"explicit paper material "+v)
    elif node is Control and node.get_script()!=null:
        verify(node.texture_filter==CanvasItem.TEXTURE_FILTER_NEAREST,tag+" UI texture filter")
    for child in node.get_children():visit(child)

func run():
    pixel_payloads("res://assets/")
    print("Compiled pixel textures ",pixels)
    verify(pixels>=805,"compiled atlas coverage")
    counts["textures"]=pixels
    var dir="res://assets/models/"
    for file in DirAccess.get_files_at(dir):
        if not file.ends_with(".glb"):continue
        var n=load(dir+file).instantiate()
        visit(n)
        n.free()
        counts.models+=1
    for path in [travel.TITLE,travel.OVERWORLD,travel.TOWN,travel.INN,travel.BAKE,travel.TRAIL,travel.HIGH,travel.CAVE,travel.HARBOR,travel.RIDGE,travel.WATCH,travel.LODGE,travel.ARCHIVE,travel.ARENA]:
        await load_at(path)
        visit(current_scene)
        print(path,"  ",counts.standard," total matte surfaces")
    await key(KEY_E)
    await frames(5)
    visit(current_scene.fx)
    await key(KEY_2)
    await frames(52)
    visit(current_scene.fx)
    var a=current_scene
    var attack=await wait_for(func():return a.motion.beat=="windup",90)
    verify(attack,"physical windup")
    visit(a.deer)
    visit(a.fx)
    await wait_turn()
    await key(KEY_E)
    await key(KEY_3)
    await wait_event_break()
    visit(a.deer)
    visit(current_scene.fx)
    await shot("material_shards")
    await wait_turn()
    game.encounter="spirit"
    await load_at(travel.ARENA)
    visit(current_scene)
    game.fresh(true,true)
    await load_at(travel.ARENA)
    visit(current_scene)
    a=current_scene
    await key(KEY_1)
    verify(await wait_for(func():return a.motion.beat=="warning",165),"roar wave")
    visit(a.deer)
    visit(a.fx)
    await wait_turn()
    await key(KEY_2)
    verify(await wait_for(func():return a.motion.beat=="cast",165),"spell")
    visit(a.deer)
    visit(a.fx)
    await wait_turn()
    game.fresh()
    game.mark("cleared")
    game.mark("spirit")
    for id in game.REWARDS:game.loot(id)
    game.celebration=true
    await load_at(travel.TOWN)
    await frames(38)
    visit(current_scene)
    await shot("matte_plaza")
    await load_at(travel.TRAIL)
    await plant(0,6.12)
    await frames(14)
    visit(current_scene)
    await shot("matte_bridge")
    await load_at(travel.INN)
    visit(current_scene)
    for id in ["rune_e","rune_w","rune_n","light_e","light_s","light_nw","orrery"]:game.mark(id)
    for zone in ["Main","ForestTrail","Tidevault","Windward"]:game.best_laps[zone]=160
    for path in [travel.TOWN,travel.HIGH,travel.CAVE]:
        await load_at(path)
        await key(KEY_M)
        visit(current_scene)
        await key(KEY_ESCAPE)
    for path in [travel.HARBOR,travel.RIDGE]:
        await load_at(path)
        var f=field()
        if path==travel.HARBOR:await plant(26,8.34)
        else:await plant(34,-13.4)
        await key(KEY_G)
        await frames(10)
        verify(f.pulse.remaining>8.4,"active star stairs")
        if path==travel.HARBOR:
            game.mark("chart_table")
            game.mark("cape")
            await key(KEY_N)
            await frames(14)
            verify(f.festival.evening and f.festival.event.visible,"regatta assets")
        visit(current_scene)
    verify(shaders.has("res://scripts/overland/pulse.gdshader"),"pulse material")
    verify(shaders.has("res://scripts/seven/shoal.gdshader"),"shoal water")
    for path in [travel.LODGE,travel.WATCH,travel.BAKE,travel.ARCHIVE]:
        await load_at(path)
        visit(current_scene)
    game.encounter="owl"
    await load_at(travel.ARENA)
    visit(current_scene)
    verify(shaders.has("res://scripts/seven/clocksky.gdshader"),"clock aurora")
    game.encounter="ray"
    await load_at(travel.ARENA)
    visit(current_scene)
    verify(shaders.has("res://scripts/post/night_sky.gdshader"),"night flight stars")
    game.encounter="moth"
    await load_at(travel.ARENA)
    visit(current_scene)
    for region in game.Guide.ROUTES:
        game.wild_region=region
        game.encounter=game.Guide.ROUTES[region][0][0]
        await load_at(travel.ARENA)
        visit(current_scene)
    verify(counts.models>=123 and counts.multimesh>=1000 and counts.particles>=25 and counts.lights>500,"model coverage")
    verify(counts.standard>=22000 and counts.billboards>=300 and shaders.size()>=7,"scene and shader coverage")
    verify(shaders.has("res://scripts/battle/stag.gdshader"),"inspected stag shader")
    var log=FileAccess.open("res://checks/journey/materials.json",FileAccess.WRITE)
    log.store_string(JSON.stringify({"counts":counts,"shaders":shaders.keys(),"unique_albedo":images.size()},"  "))
    log.close()
    print(counts)
    done("MATTE")

func wait_event_break():
    var seen=await wait_for(func():return current_scene.event=="break",256)
    verify(seen and current_scene.fx.crystal_count==62,"shard count")
    await frames(10)
