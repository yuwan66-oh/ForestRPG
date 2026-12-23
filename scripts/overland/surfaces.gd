extends RefCounted
## Walkable terrain uses bit 2. Physical rails, walls, trunks and chests keep bit 1.
## A gap has no floor collider. The shadow can still see a low, ray-only plane on bit 4.
static func pad(parent:Node, label:String, x:float, z:float, top:float, w:float, d:float,
        surface:="", depth:=1.0, disk:=false, water:=false) -> StaticBody3D:
    var body=StaticBody3D.new()
    body.name=label
    body.collision_layer=4 if water else 2
    body.collision_mask=0
    body.position=Vector3(x,top-depth*.5,z)
    body.set_meta("ground",surface)
    var node=CollisionShape3D.new()
    if disk:
        var cap=CylinderShape3D.new()
        cap.radius=minf(w,d)*.5
        cap.height=depth
        node.shape=cap
    else:
        var box=BoxShape3D.new()
        box.size=Vector3(w,depth,d)
        node.shape=box
    body.add_child(node)
    parent.add_child(body,true)
    return body

static func soil(parent:Node,x0:float,z0:float,x1:float,z1:float,surface:=""):
    return pad(parent,"Soil",(x0+x1)*.5,(z0+z1)*.5,0.,x1-x0,z1-z0,surface,1.8)

static func bridge(parent:Node):
    soil(parent,-10,-20,10,3.)
    soil(parent,-10,9.,10,20.)
    pad(parent,"Crossing",0,6,0,2.76,6.08,"timber")
    pad(parent,"Water",0,6,-.16,20,6,"water",.15,false,true)
