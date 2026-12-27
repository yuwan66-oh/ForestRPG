extends RefCounted
## Test pilot only. Reads collision shapes and steers through the same gaps
## as a walking player. No collider, player property or game state is edited.
const Atlas=preload("res://scripts/overland/atlas.gd")
const SCALE=5
const GAP=.394
var mesh=AStarGrid2D.new()
var zone
var limits
var tree_id=0
func point(p:Vector3)->Vector2i:
    return Vector2i(roundi(p.x*SCALE),roundi(p.z*SCALE))
func world(i:Vector2i)->Vector3:
    return Vector3(float(i.x)/SCALE,0,float(i.y)/SCALE)
func available(cell):
    return mesh.is_in_boundsv(cell) and not mesh.is_point_solid(cell)
func setup(scene,solved):
    tree_id=scene.get_instance_id()
    zone=String(scene.name)
    limits=Vector2i(Atlas.EXTENT[zone]*SCALE)-Vector2i(2,2)
    mesh.region=Rect2i(-limits,limits*2+Vector2i.ONE)
    mesh.diagonal_mode=AStarGrid2D.DIAGONAL_MODE_ONLY_IF_NO_OBSTACLES
    mesh.default_compute_heuristic=AStarGrid2D.HEURISTIC_OCTILE
    mesh.default_estimate_heuristic=AStarGrid2D.HEURISTIC_OCTILE
    mesh.update()
    var banks=Atlas.WATER[zone]
    for z in range(int(banks.x*SCALE)-1,int(banks.y*SCALE)+2):
        for x in range(-limits.x,limits.x+1):
            var passable=zone=="Tidevault" and solved and abs(x)<=2
            for dock in Atlas.DOCKS[zone]:
                if absf(float(x)/SCALE-dock[0])<.84:passable=true
            if not passable:mesh.set_point_solid(Vector2i(x,z))
    if zone=="Ridge":
        mesh.fill_solid_region(Rect2i(-limits.x,-16,limits.x*2,73),false)
        mesh.fill_solid_region(Rect2i(41,14,18,22))
    for roamer in scene.get_node("JourneyUI/Field").roamers:
        var patrol=roamer.route
        var radius=Vector2i(ceili((absf(patrol[3])+1.26)*5.),ceili((absf(patrol[4])+1.26)*5.))
        var pivot=point(Vector3(patrol[1],0,patrol[2]))
        mesh.fill_solid_region(Rect2i(pivot-radius,radius*2+Vector2i.ONE))
    var solids=scene.find_children("*","CollisionShape3D",true,false)
    if scene.continent:solids.append_array(scene.continent.passes.find_children("*","CollisionShape3D",true,false))
    for col in solids:
        var parent=col.get_parent()
        var gate=parent is Area3D
        if not (gate or parent is StaticBody3D) or col.disabled:continue
        if not gate and parent.collision_layer==4:continue
        if parent is StaticBody3D and parent.collision_layer==0:continue
        if parent is StaticBody3D and parent.collision_layer==2 and parent.get_meta("ground","") in ["","water"]:continue
        var shape=col.shape
        var center=scene.to_local(col.global_position)
        var size:Vector3
        if shape is CylinderShape3D:size=Vector3(shape.radius,shape.height*.5,shape.radius)
        elif shape is BoxShape3D:size=shape.size*.5
        else:continue
        var scale3=col.global_basis.get_scale().abs()
        if center.y+size.y*scale3.y<.061 or center.y-size.y*scale3.y>1.3:continue
        var dims=Vector2(size.x*scale3.x,size.z*scale3.z)
        var radius=ceili((dims.length()+GAP)*SCALE)
        var f=point(center)
        var rot=col.global_basis.orthonormalized().transposed()
        var r2=(dims.x+GAP)*(dims.x+GAP)
        for x in range(maxi(-limits.x,f.x-radius),mini(limits.x,f.x+radius)+1):
            for z in range(maxi(-limits.y,f.y-radius),mini(limits.y,f.y+radius)+1):
                var cell=Vector2i(x,z)
                var p=rot*(world(cell)-center)
                if shape is CylinderShape3D:
                    if p.x*p.x+p.z*p.z>r2:continue
                elif absf(p.x)>dims.x+GAP or absf(p.z)>dims.y+GAP:continue
                mesh.set_point_solid(cell)
    return self

func nearest(here:Vector3,next:Vector3,limit:int=35):
    var origin=point(here)
    if available(origin):return origin
    var best=null
    var cost=INF
    for i in range(1,limit+1):
        for dx in range(-i,i+1):
            for dz in range(-i,i+1):
                if abs(dx)!=i and abs(dz)!=i:continue
                var cell=origin+Vector2i(dx,dz)
                if not available(cell):continue
                var x=world(cell)
                var dist=Vector2(x.x-here.x,x.z-here.z).length()+.17*x.distance_to(next)
                if dist<cost:
                    best=cell
                    cost=dist
        if best!=null and i>Vector2(best-origin).length()+1.3:break
    return best

func clear_line(a,b):
    var v=Vector2(b-a)
    var n=ceili(v.length()*2.1)
    for i in range(1,n):
        var f=Vector2(a)+v*float(i)/n
        if not available(Vector2i(f.round())):return false
    return true

func route(a:Vector3,b:Vector3):
    var from=nearest(a,b)
    var to=nearest(b,a,6)
    var result=[]
    if from==null or to==null:return result
    var chain=mesh.get_id_path(from,to)
    if chain.is_empty():
        print("No connection from ",world(from)," to ",world(to))
        return result
    if Vector2(world(from).x-a.x,world(from).z-a.z).length()>.18:result.append(world(from))
    var i=0
    while i<chain.size()-1:
        var j=i+1
        while j<chain.size()-1 and clear_line(chain[i],chain[j+1]):j+=1
        result.append(world(chain[j]))
        i=j
    if result.size()>0 and result.back().distance_to(b)<.158:result.pop_back()
    result.append(b)
    return result
