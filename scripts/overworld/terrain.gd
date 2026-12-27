extends Node3D
## The GLB has a separate set of triangles for the actual walking surface.
## One compound floor means no artificial wall along a district boundary.
const Geo=preload("res://scripts/overworld/geography.gd")
const Floors=preload("res://scripts/overland/surfaces.gd")
const EARTH=preload("res://assets/models/nine_land.glb")
const INK=preload("res://assets/models/nine_land_IXEarth.png")
static var relief:ConcavePolygonShape3D
static var texels:Image
static var heights=PackedFloat32Array()
const STRIDE=273
var sea:MeshInstance3D
var blocks:=0

func _ready():
    if not texels:texels=INK.get_image()
    var land=EARTH.instantiate()
    add_child(land)
    var faces=PackedVector3Array()
    for ob in land.find_children("*","MeshInstance3D",true,false):
        ob.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
        if not ob.name.begins_with("Soil"):continue
        blocks+=1
        if not relief:faces.append_array(ob.global_transform*ob.mesh.get_faces())
    if not relief:
        relief=ConcavePolygonShape3D.new()
        relief.set_faces(faces)
        heights.resize(STRIDE*(int(Geo.BOUNDS.size.y)+1))
        heights.fill(NAN)
        for v in faces:
            var index=roundi(v.x-Geo.BOUNDS.position.x)+STRIDE*roundi(v.z-Geo.BOUNDS.position.y)
            heights[index]=v.y
    var base=StaticBody3D.new()
    base.name="Watershed"
    base.collision_layer=2
    base.collision_mask=0
    var collision=CollisionShape3D.new()
    collision.shape=relief
    base.add_child(collision)
    add_child(base)
    Floors.pad(self,"Tide",88,-5,-.58,1200,1200,"water",.3,false,true)
    sea=MeshInstance3D.new()
    sea.mesh=PlaneMesh.new()
    sea.mesh.size=Vector2(1200,1200)
    sea.position=Vector3(88,-.58,-5)
    sea.material_override=ShaderMaterial.new()
    sea.material_override.shader=preload("res://scripts/overworld/tide.gdshader")
    sea.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
    add_child(sea)

# Only for roots of flowers. Gameplay never infers support from this lattice.
static func altitude(p:Vector3)->float:
    var q=Vector2(p.x,p.z)-Geo.BOUNDS.position
    if q.x<0 or q.y<0 or q.x>=Geo.BOUNDS.size.x or q.y>=Geo.BOUNDS.size.y:return NAN
    var i=floori(q.x)+STRIDE*floori(q.y)
    var a=q.x-floorf(q.x)
    var b=q.y-floorf(q.y)
    return lerpf(lerpf(heights[i],heights[i+1],a),lerpf(heights[i+STRIDE],heights[i+STRIDE+1],a),b)

func step(p:Vector3,id:String)->String:
    var local=p-Geo.HOME[id]
    if id=="Ridge" or id=="Main" and local.length()<4.31:return "grass" if id=="Ridge" else "slate"
    var uv=(Vector2(p.x,p.z)-Geo.BOUNDS.position)*16.
    var color=texels.get_pixel(clampi(floori(uv.x),0,texels.get_width()-1),clampi(floori(uv.y),0,texels.get_height()-1))
    if id=="Tidevault":return "slate" if color.b>color.g else "grass"
    if id=="Windward":return "grass" if color.g>color.r*.76 else "earth"
    if color.g>color.r:return "grass"
    if id=="ForestTrail" and color.r-color.b<.21 and color.r-color.g<.10:return "slate"
    return "earth"
