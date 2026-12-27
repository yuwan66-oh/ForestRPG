extends RefCounted
## Metres. South is +Z. Each old scene is a local authoring frame, never a spawn
## trigger. The relief baker reads these six values too (blender/continent.py).
const Atlas=preload("res://scripts/overland/atlas.gd")
const HOME={
    "Main":Vector3(0,1.25,0),
    "ForestTrail":Vector3(0,2.5,-66),
    "Windward":Vector3(90,3.25,-2),
    "Tidevault":Vector3(180,2.25,-8),
    "Harbor":Vector3(0,0,68),
    "Ridge":Vector3(88,5.5,-76)
}
const BOUNDS=Rect2(-48,-114,272,218)
const LABELS={
    "Main":"森荫镇  ·  磨坊花田","ForestTrail":"荧光林道  ·  暮色溪谷",
    "Windward":"微风高地  ·  逐风原野","Tidevault":"苍苔秘谷  ·  月潮石窟",
    "Harbor":"琥珀湖畔  ·  落日渔港","Ridge":"霜星雪岭  ·  古钟塔遗迹"
}

static func anchor(place:String)->Vector3:
    return HOME.get(place,Vector3.ZERO)

static func location(place:String,point:Vector3)->Vector3:
    return anchor(place)+point

static func from_path(path:String)->String:
    for id in HOME:
        if Atlas.PATH[id]==path:return id
    return ""

static func distance_to(id:String,p:Vector3)->float:
    var v=p-HOME[id]
    var d=Vector2(absf(v.x),absf(v.z))-Atlas.EXTENT[id]
    return d.max(Vector2.ZERO).length()+minf(maxf(d.x,d.y),0.)

static func region(p:Vector3,previous:="")->String:
    var nearest=INF
    var key=""
    for id in HOME:
        var d=distance_to(id,p)
        # Only the title, active UI and visit stamp have hysteresis. Light and
        # colour always follow the same continuous position in either direction.
        if id==previous:d-=1.6
        if d<nearest:
            key=id
            nearest=d
    # Fern Pass meanders between two high ridges. While following the divide
    # keep the last banner until the traveller steps onto the other plateau.
    # The weather and music still follow the true position throughout.
    if previous!=key and previous in ["Ridge","Windward"] and key in ["Ridge","Windward"]:
        if distance_to(key,p)>=-.14:return previous
    return key

static func weights(p:Vector3)->Dictionary:
    var blend={}
    var nearest=INF
    for id in HOME:
        var d=distance_to(id,p)
        nearest=minf(d,nearest)
        blend[id]=d
    var total=0.
    for id in blend:
        var w=pow(1.-smoothstep(0.,23.,blend[id]-nearest),2.)
        blend[id]=w
        total+=w
    for id in blend:blend[id]/=total
    return blend
