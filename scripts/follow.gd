extends Camera3D

@export var low := Vector2(-12,-10)
@export var high := Vector2(12,10.5)
@export var room:=false
const DISTANCE = 19.5
var zoom:=0.
var scenic:=false
var vista:=0.
var altitude:=0.
var emphasis:=0.
var interest:=Vector3.ZERO
var inspect_at=null
var dialog_yaw:=0.
var foliage=[]
var clearing:=false
var cover:=0.
var landmark_cover:=0.
@onready var player = $"../Player"
@onready var village = get_parent()
var focus: Vector3
var outline: MeshInstance3D
var joined:=false
var panorama:=0.
var clusters:={}
var fading:={}
var homes:=[]
var focus_cell=Vector2i(9999,9999)
var grove:=[]

func cell(p:Vector3)->Vector2i:
    return Vector2i(floori(p.x/16.),floori(p.z/16.))


func target() -> Vector3:
    if joined:
        var eye=Vector3(player.position.x,altitude+1.25,player.position.z-1.)
        # Place the lookout in the lower third. Everything beyond is the real
        # district across the pass. Pan around Y only, never change pitch.
        eye-=Vector3(sin(rotation.y),0,cos(rotation.y))*panorama*23.
        return eye.lerp(interest,emphasis)
    var point=Vector3(clampf(player.position.x,low.x,high.x),(.98 if room else 1.25)+altitude,clampf(player.position.z-1.0,low.y,high.y))
    if village.name=="Archive":
        point=Vector3(clampf(point.x,-2.93,2.93),2.85+.48*altitude,clampf(point.z,-2.21,.41))
        point=point.lerp(Vector3(0,2.36,-.71),clampf(vista/9.,0.,1.))
    if village.name=="Ridge":
        # Raise the focus (never the pitch) so the clock finial fits in scenic view.
        var belfry=smoothstep(17.,23.,-player.position.z)*(1.-smoothstep(2.,7.,absf(player.position.x)))
        point.y+=smoothstep(2.7,5.7,altitude)*belfry*(.76+1.14*vista/11.)
    if village.name=="Windward":
        # Pan ahead at the overlook. The same fixed pitch frames the valley.
        point.z-=smoothstep(23.,31.,-player.position.z)*smoothstep(2.,5.5,altitude)*(.87+.337*vista)
    return point.lerp(interest,emphasis)

func study(point:Vector3,strength:float=1.):
    interest=point
    emphasis=strength

func frame_pair(diff:Vector3):
    # Separate an actor standing directly behind the hero by moving around
    # them horizontally. The pitch remains exactly -29 degrees.
    var turn=1.-smoothstep(.2,1.21,absf(diff.x))
    var side=-1 if diff.x*diff.z>0 else 1
    dialog_yaw=deg_to_rad(35.)*turn*side*(1. if Score.motion else .5)

func index_trees():
    for tree in village.trees:
        var meshes=tree.find_children("*","MeshInstance3D",true,false)
        if meshes.is_empty():continue
        var pair=[tree,meshes[0]]
        foliage.append(pair)
        var index=cell(tree.global_position)
        if not clusters.has(index):clusters[index]=[]
        clusters[index].append(pair)
    for h in village.houses:homes.append([h,h.find_children("*","MeshInstance3D",true,false)])

func reveal_landmark(delta):
    var explore=joined or village.name in [&"Windward",&"Tidevault",&"ForestTrail",&"Main",&"Ridge",&"Harbor"]
    var tight=inspect_at==null and not player.airborne and player.last_ground<.22
    var at_border=not joined and minf(player.limits.x-absf(player.position.x),player.limits.y-absf(player.position.z))<4.1
    if not explore and inspect_at==null and not clearing and cover==0.:return
    clearing=false
    var soft=0.
    var canopy=AABB(Vector3(-3.15,1.97,-3.15),Vector3(6.3,4.87,6.3))
    if tight:canopy=AABB(Vector3(-1.97,2.37,-1.97),Vector3(3.94,4.03,3.94))
    if at_border:canopy=AABB(Vector3(-3.67,1.12,-3.67),Vector3(7.34,6.18,7.34))
    var index=cell(player.global_position)
    if index!=focus_cell:
        focus_cell=index
        grove.clear()
        for j in range(-1,2):
            for i in range(-1,2):
                grove.append_array(clusters.get(index+Vector2i(i,j),[]))
        for pair in fading.values():
            if pair not in grove:grove.append(pair)
    for pair in grove:
        var tree=pair[0]
        var mesh=pair[1]
        var blocked=false
        if (explore or inspect_at!=null) and tree.global_position.distance_squared_to(player.position)<298:
            var origin=tree.to_local(global_position)
            for test in ([inspect_at,player.position] if inspect_at!=null else [player.position]):
                if canopy.intersects_segment(origin,tree.to_local(test+Vector3.UP*.96))!=null:
                    blocked=true
                    if test==player.position and absf(tree.global_position.x-test.x)<2.12*tree.scale.x:
                        soft=maxf(soft,.72-.6*smoothstep(.83,.99,mesh.transparency))
            if absf(tree.to_local(player.position).x)<.64 and tree.global_position.z>player.position.z and tree.global_position.z-player.position.z<4.8:
                blocked=true
                soft=maxf(soft,1.-.69*smoothstep(.91,.998,mesh.transparency))
        if blocked or mesh.transparency>0.:
            var alpha=.996
            mesh.transparency=move_toward(mesh.transparency,alpha if blocked else 0.,delta*8.6)
            if tree.has_meta("fruit"):tree.get_meta("fruit").transparency=mesh.transparency
            if mesh.transparency>0.:
                fading[tree]=pair
                clearing=true
            else:fading.erase(tree)
    cover=move_toward(cover,maxf(soft if clearing else 0.,landmark_cover),delta*12.)
    landmark_cover=0.
    outline.material_override.set_shader_parameter("soft_cover",cover)

func distance():
    if village.name=="Archive":return 24.8-zoom*6.31+vista*.87
    return (20.6 if room else DISTANCE)-zoom*4.65+vista+panorama*65.

func snap():
    altitude=maxf(0.,player.position.y)
    panorama=0.
    rotation.y=0.
    vista=11. if scenic else 0.
    emphasis=0.
    dialog_yaw=0.
    focus = target()
    position = focus + basis.z * distance()

func _ready():
    joined=village.name=="Overworld"
    snap()
    index_trees.call_deferred()
    outline = MeshInstance3D.new()
    outline.mesh = QuadMesh.new()
    outline.mesh.size = Vector2(2.25,2.25)
    outline.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
    outline.material_override = ShaderMaterial.new()
    outline.material_override.shader = preload("res://scripts/locator.gdshader")
    outline.material_override.render_priority = 120
    player.add_child(outline)
    outline.position.y = .875

func _process(delta):
    var height=player.last_ground
    if player.airborne:
        height=lerpf(height,maxf(0,player.position.y),.29)
    else:height=maxf(player.position.y,0.)
    altitude=lerpf(altitude,height,1.-exp(-delta*7.4))
    vista=lerpf(vista,11.0 if scenic and emphasis==0. else 0.,1.-exp(-delta*4.5))
    var yaw=dialog_yaw
    if joined:
        var lookout=village.lookout() if scenic and emphasis==0. else Vector2.ZERO
        panorama=lerpf(panorama,lookout.x,1.-exp(-delta*2.84))
        yaw+=lookout.y*panorama
        if panorama>.001 and lookout.x==0.:yaw=lerp_angle(dialog_yaw,rotation.y,panorama*.58)
    rotation.y=lerp_angle(rotation.y,yaw,1.-exp(-delta*6.2))
    zoom=lerpf(zoom,emphasis,1.-exp(-delta*3.9))
    focus = focus.lerp(target(),1.0-exp(-(4.5 if emphasis>0 else 7.8)*delta))
    position = focus + basis.z * distance()
    attributes.dof_blur_near_distance=(15.8 if room else 14.5)-zoom*3.68+vista*.84+panorama*41.
    attributes.dof_blur_far_distance=(23.6 if room else 24.5)-zoom*6.2+vista*1.46+panorama*137.
    attributes.dof_blur_amount=(.044 if room else .033)+zoom*.021
    if village.name=="Archive":
        attributes.dof_blur_near_distance=16.3+vista*.36-zoom*5.21
        attributes.dof_blur_far_distance=28.38+vista*.98-zoom*6.97
        attributes.dof_blur_amount=.029+zoom*.023
    var sprite = player.sprite
    var mat = outline.material_override
    mat.set_shader_parameter("art",sprite.sprite_frames.get_frame_texture(sprite.animation,sprite.frame))
    mat.set_shader_parameter("flipped",sprite.flip_h)
    outline.rotation.y = atan2(position.x-player.position.x,position.z-player.position.z)
    outline.scale=sprite.scale
    outline.position.y=.875*sprite.scale.y
    outline.rotation.z=sprite.rotation.z
    reveal_landmark(delta)
    for pair in homes:
        var h=pair[0]
        var camera_local = h.to_local(global_position)
        var w = 4.0 if h.name == "Inn" else 3.26
        var blocked = false
        for step in 7:
            var x = step*.5
            var volume = AABB(Vector3(-w+x,0,-2.54),Vector3(2*(w-x),3.0+x*.79,5.1))
            if volume.intersects_segment(camera_local,h.to_local(player.global_position+Vector3.UP*.32)) != null:
                blocked = true
                break
        for m in pair[1]:
            m.transparency = move_toward(m.transparency,.91 if blocked else 0.0,delta*3.6)
