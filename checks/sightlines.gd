extends RefCounted
## Conservative top-down sight lines. Bound every bent leaf card by the
## greatest measured distance of an oak vertex from the trunk (before
## opacity clipping). Test centre and both outer edges of each billboard.
const REACH = [Vector2(-2.06,2.06),Vector2(-1.8,4.07),Vector2(-1.5,2.48),Vector2(-1.84,2.37),Vector2(-1.91,3.30)]
var base_radius:=0.
var trees=[]
var worst={}
var frames:=0

func begin(stage):
    trees.clear()
    for child in stage.get_children():
        if not child.scene_file_path.ends_with("/oak.glb"):continue
        if base_radius<=0.:
            for part in child.find_children("*","MeshInstance3D",true,false):
                var to_oak=child.global_transform.affine_inverse()*part.global_transform
                for vertex in part.mesh.get_faces():
                    var point=to_oak*vertex
                    base_radius=maxf(base_radius,Vector2(point.x,point.z).length())
        var center=Vector2(child.position.x,child.position.z)
        var radius=base_radius*absf(child.scale.x)
        if center.y+radius> -4.:trees.append([center,radius])

func sample(arena):
    frames+=1
    var cam=arena.cam
    var eye=Vector2(cam.position.x,cam.position.z)
    var tangent=Vector2(cam.basis.x.x,cam.basis.x.z).normalized()
    var extent=REACH[arena.motion.pose]
    # Allow for the shader's up-to-31px hit impulse, antler sway and lean.
    var body=Vector2(arena.boss.position.x,arena.boss.position.z)
    var hero=Vector2(arena.player.position.x,arena.player.position.z)
    for p in [body,body+tangent*(extent.x-.37),body+tangent*(extent.y+.37),
              hero,hero-tangent*1.12,hero+tangent*1.12]:
        for tree in trees:
            var nearest=Geometry2D.get_closest_point_to_segment(tree[0],eye,p)
            var gap=nearest.distance_to(tree[0])-tree[1]
            var tag=str(tree[0])
            if not worst.has(tag) or gap<worst[tag].gap:
                worst[tag]={"gap":gap,"beat":arena.motion.beat,"yaw":cam.yaw,"radius":tree[1]}

func clear_view() -> bool:
    if base_radius<2.8 or frames<1000 or trees.size()<6:return false
    for row in worst.values():
        if row.gap<.5:return false
    return true
