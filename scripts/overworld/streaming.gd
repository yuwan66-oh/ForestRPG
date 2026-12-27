extends RefCounted
## Distance is measured from the edge, not the centre. Never suspend a physical
## surface. Waking a district changes a handful of scripts, not the scene tree.
const Geo=preload("res://scripts/overworld/geography.gd")
const REACH=58.
const SLEEP=69.
var groups={}
var live={}
var anchor=Vector3.INF
var switches:=0

func prepare(world):
    for id in world.zones:
        var zone=world.zones[id]
        var f=world.fields[id]
        var items=[zone.frontier, f.wildlife,f.bells,f.foundry,f.extras,f.pulse]
        if id=="ForestTrail":items.append(zone)
        if zone.has_node("Weather"):items.append(zone.get_node("Weather"))
        if f.festival:items.append(f.festival)
        if f.post and f.post.sites:items.append(f.post.sites)
        var sparks=zone.find_children("*","CPUParticles3D",true,false)
        for light in zone.find_children("*","Light3D",true,false):
            light.distance_fade_enabled=true
            light.distance_fade_begin=38.
            light.distance_fade_length=15.
        for unit in zone.find_children("*","SpriteBase3D",true,false):
            unit.visibility_range_end=56.
            unit.visibility_range_end_margin=5.
        for tree in zone.trees:
            for mesh in tree.find_children("*","MeshInstance3D",true,false):
                mesh.visibility_range_end=161.
                mesh.visibility_range_end_margin=7.
        groups[id]=[items,sparks]
    tick(world,true)

func tick(world,force=false):
    if not groups:return
    var here=world.player.position
    if not force and here.distance_squared_to(anchor)<4.:return
    anchor=here
    for id in groups:
        var near=Geo.distance_to(id,here)<(SLEEP if live.get(id,false) else REACH)
        if live.has(id) and live[id]==near:continue
        live[id]=near
        switches+=1
        var group=groups[id]
        for unit in group[0]:unit.set_process(near)
        for fireflies in group[1]:
            fireflies.visible=near
            fireflies.emitting=near
        var f=world.fields[id]
        f.wildlife.visible=near
        if f.place in Geo.Atlas.SEASONS:f.world.frontier.windfall.visible=near
        for roamer in f.roamers+[f.sentinel]:roamer.set_physics_process(near)
        if f.patrol:f.patrol.set_physics_process(near)
