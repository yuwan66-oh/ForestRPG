extends Node3D
## The twelve veins are repeatable resources. They never change the journal's
## sixty permanent landmarks. Timers use adventure seconds and survive reload.
const SMITH=preload("res://scripts/overland/atlas.gd").SMITH
const SOURCE=preload("res://scripts/overland/atlas.gd").VEINS
const REGROW=85.
var field
var forge_fire:OmniLight3D
var veins:={}
var elapsed:=0.

func setup(f):
    field=f
    name="Foundry"
    f.actors.add_child(self)
    if f.place=="Main":
        var stove=model("smith",SMITH)
        f.world.obstacle(stove,Vector3(1.56,2.92,1.31),Vector3(-.53,1.46,-.18))
        f.world.obstacle(stove,Vector3(.51,1.15,0),Vector3(.63,.575,.24),true)
        f.world.obstacle(stove,Vector3(.16,2.41,0),Vector3(.91,1.21,-.51),true)
        f.world.frontier.silhouette(stove,Vector3(-.28,1.5,-.07),Vector3(2.1,3.,1.56))
        f.record("forge",SMITH,"星铁锻造工坊",2.55,3.36,stove)
        forge_fire=f.world.frontier.illum(SMITH+Vector3(-.53,1.1,.56),"ffa441",2.2,3.35)
    for i in 2:
        var id="ore_"+str(i)
        var p=SOURCE[f.place][i]
        var at=Vector3(p.x,0.,p.y)
        var group=Node3D.new()
        add_child(group)
        group.position=at
        var seam=model("seam",at)
        seam.rotation.y=i*2.19
        f.world.obstacle(group,Vector3(.443,.82,0),Vector3(0,.41,0),true)
        var light=f.world.frontier.illum(at+Vector3.UP*.58,"9ff3ed",.96,1.78)
        veins[id]=[seam,light]
        f.record(id,at,"采集星铁矿",1.92,1.54,group)
        refresh(id)

func model(id:String,at:Vector3)->Node3D:
    var obj=field.world.module("eight_"+id).instantiate()
    add_child(obj)
    obj.position=at
    return obj

func available(id:String)->bool:
    return id not in veins or Journey.hero.seams.get(field.place+id,0.)<=Journey.clock

func refresh(id:String):
    var ready_now=available(id)
    veins[id][1].visible=ready_now
    for node in veins[id][0].find_children("*","MeshInstance3D",true,false):
        for i in node.mesh.get_surface_count():
            var mat=node.mesh.surface_get_material(i)
            if not mat.resource_name.begins_with("Honey"):continue
            if ready_now:node.set_surface_override_material(i,null)
            else:
                var stone=mat.duplicate()
                stone.emission_enabled=false
                stone.albedo_color=Color("535066")
                node.set_surface_override_material(i,stone)

func can_forge()->bool:
    var pos=field.player.position
    if field.place=="Main":return pos.distance_to(SMITH)<=2.65
    return field.place=="Harbor" and pos.distance_to(field.objects.seven_trader.pos)<=2.4

func harvest(id:String):
    if id not in veins or not available(id):return
    var area=field.place
    var value={"iron":2}
    Journey.Growth.drop(value,Journey.Growth.AREA[area])
    var reward=Journey.hero.grant(0,value)
    if reward.items.is_empty():
        field.notify("素材已满    ·    F 查看配方")
        return
    Journey.hero.seams[area+id]=Journey.clock+REGROW
    refresh(id)
    field.notify("采得    "+Journey.hero.loot_line(reward.items)+"     ·     F 查看配方")
    Score.cue("eight_ore",-5.)
    Journey.checkpoint()

func _process(dt):
    elapsed+=dt
    if forge_fire:forge_fire.light_energy=2.1+.23*sin(elapsed*7.3)+.19*sin(elapsed*13.2)
    for id in veins:
        if not veins[id][1].visible and available(id):refresh(id)
