extends CharacterBody3D

@export var limits := Vector2(17.7,13.7)
var suffix := ""
var stride := .37
var steps := 0
var last_surface := ""
var terrain:Image
var mainland
const Coast=preload("res://scripts/overworld/geography.gd")
var lantern:OmniLight3D
var sheen:MeshInstance3D
var staff_tier:=0
const Smith=preload("res://scripts/growth/smith.gd")
var clock:=0.
const COYOTE=0.10
const BUFFER=0.12
const TAKEOFF=7.85
const RUN=5.95
const GRAVITY=21.6
var ground_ray:RayCast3D
var pool:MeshInstance3D
var pointer:MeshInstance3D
var dust:CPUParticles3D
var safe_spot:=Vector3.ZERO
var last_ground:=0.0
var grace:=0.0
var buffered:=0.0
var hang:=0.0
var punch:=0.0
var airborne:=false
var running:=false
var recovering:=false
var launches:=0
var landings:=0
var rescues:=0
var ground_kind:=""
var last_landing:=""
var jump_age:=0.
var lock_jump:=false
var washback:=Vector2.ZERO
var protection:=0.
var north_drop:=0.

func _ready():
    if get_parent().name=="Overworld":
        mainland=get_parent()
        floor_constant_speed=true
    floor_snap_length=.105
    safe_margin=.001
    floor_stop_on_slope=true
    safe_spot=position
    pool=shadow(self,1.14)
    pool.name="FootShadow"
    ground_ray=RayCast3D.new()
    ground_ray.name="LandingRay"
    ground_ray.position=Vector3.UP*.14
    ground_ray.target_position=Vector3.DOWN*32.
    ground_ray.collision_mask=7
    ground_ray.enabled=true
    add_child(ground_ray)
    pointer=MeshInstance3D.new()
    pointer.mesh=QuadMesh.new()
    pointer.mesh.size=Vector2(1.17,1.17)
    pointer.material_override=ShaderMaterial.new()
    pointer.material_override.shader=preload("res://scripts/overland/landing.gdshader")
    pointer.rotation_degrees.x=-90.
    pointer.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
    pointer.hide()
    add_child(pointer)
    make_dust()
    lantern=OmniLight3D.new()
    lantern.light_color=Color("ffab47")
    lantern.light_specular=0
    lantern.omni_range=2.45
    add_child(lantern)
    sheen=MeshInstance3D.new()
    sheen.mesh=QuadMesh.new()
    sheen.mesh.size=Vector2(.89,.89)
    sheen.material_override=ShaderMaterial.new()
    sheen.material_override.shader=preload("res://scripts/wick.gdshader")
    sheen.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
    add_child(sheen)
    # Every map keeps the original 16 texels per metre around its centre.
    var floor_texture:Texture2D
    if get_parent().name=="Town":
        floor_texture=preload("res://assets/models/town_ground_Meadow.png")
    else:
        var key=String(get_parent().name)
        var atlas=preload("res://scripts/overland/atlas.gd")
        if key in atlas.OUTDOORS:
            var id=atlas.GROUND[key]
            if key in atlas.SEASONS:
                floor_texture=load("res://assets/models/seven_%s_VII%s.png"%[id,id.capitalize()])
            else:floor_texture=load("res://assets/models/six_%s_Frontier%s.png"%[id,id.capitalize()])
    if floor_texture: terrain=floor_texture.get_image()

static func shadow(parent:Node3D,width=1.05):
    var pool=MeshInstance3D.new()
    pool.mesh=QuadMesh.new()
    pool.mesh.size=Vector2(width,width*.58)
    pool.material_override=ShaderMaterial.new()
    pool.material_override.shader=preload("res://scripts/battle/haze.gdshader")
    pool.material_override.set_shader_parameter("tint",Color(.07,.04,.12,.49))
    pool.rotation_degrees.x=-90
    pool.position.y=.027
    pool.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
    parent.add_child(pool)
    return pool

func _process(delta):
    clock+=delta
    pose(delta)
    var torch=Vector2(.76,1.04)
    if suffix=="_N":torch=Vector2(.665,1.23)
    elif suffix=="_E":torch=Vector2(-.766 if sprite.flip_h else .766,1.24)
    var p=Vector3(torch.x,torch.y,.04)
    p.y=p.y*sprite.scale.y+sprite.position.y
    var energy=1.0+.066*sin(clock*7.6)+.04*sin(clock*16.)
    lantern.position=p
    var local_light=mainland.light_mix if mainland else Vector3(float(get_parent().name=="Tidevault"),float(get_parent().name=="Harbor" and Journey.has("starlit")),float(get_parent().name=="ForestTrail"))
    var tier=Journey.hero.forge.worn[0]
    var display_tier=-tier if Journey.letters.aurora else tier
    if staff_tier!=display_tier:
        staff_tier=display_tier
        lantern.light_color=Color(Smith.COLORS[tier-1])
        tune_wick(sheen,tier)
        if display_tier<0:
            lantern.light_color=Color("86ebf9")
            sheen.material_override.set_shader_parameter("light_color",Vector3(.28,1.69,1.4))
            sheen.material_override.set_shader_parameter("aureole",1.)
    lantern.omni_range=2.45+2.31*local_light.x+1.06*local_light.y+.39*(tier-1)
    lantern.light_energy=energy*(.43+local_light.dot(Vector3(2.26,.55,.55)))*(1.+.12*(tier-1))
    sheen.position=p
    sheen.scale=Vector3.ONE*energy*(1.+.12*(tier-1))
    if tier==5 or display_tier<0:sheen.material_override.set_shader_parameter("swing",clock if Score.motion else 0.)

static func tune_wick(lamp:MeshInstance3D,tier:int):
    var colors=[Vector3(1.21,.63,.07),Vector3(1.4,.81,.18),Vector3(1.83,.54,.11),Vector3(.26,1.04,1.73),Vector3(1.72,1.14,.26)]
    lamp.material_override.set_shader_parameter("light_color",colors[tier-1])
    lamp.material_override.set_shader_parameter("aureole",1. if tier==5 else 0.)

func surface(at:Vector3)->String:
    if not ground_kind.is_empty() and position.distance_squared_to(at)<.01:return ground_kind
    if mainland:return mainland.step_at(at)
    if not terrain:return "timber"
    if get_parent().name=="Ridge":return "grass"
    var trail=get_parent().name=="ForestTrail"
    if trail and at.z>=2.6 and at.z<=9.4 and abs(at.x)<1.54:return "timber"
    if not trail and at.length()<4.31:return "slate"
    var center=terrain.get_width()*.5
    var color=terrain.get_pixel(roundi(center+at.x*16),roundi(center+at.z*16))
    if get_parent().name=="Tidevault":return "slate" if color.b>color.g else "grass"
    if get_parent().name=="Windward":return "grass" if color.g>color.r*.76 else "earth"
    if color.g>color.r:return "grass"
    if trail and color.r-color.b<.21 and color.r-color.g<.10:return "slate"
    return "earth"

func face(direction: Vector2, moving := false):
    if abs(direction.x) >= abs(direction.y):
        suffix = "_E"
        sprite.flip_h = direction.x < 0
    else:
        suffix = "_N" if direction.y < 0 else ""
        sprite.flip_h = false
    sprite.play(("walk" if moving else "idle")+suffix)

@export var speed := 3.2
@onready var sprite: AnimatedSprite3D = $AnimatedSprite3D

func make_dust():
    dust=CPUParticles3D.new()
    dust.name="SoftLanding"
    dust.amount=12
    dust.lifetime=.29
    dust.one_shot=true
    dust.explosiveness=.94
    dust.emitting=false
    dust.local_coords=false
    dust.direction=Vector3.UP
    dust.spread=79.
    dust.initial_velocity_min=1.06
    dust.initial_velocity_max=2.35
    dust.gravity=Vector3.DOWN*6.8
    dust.position.y=.066
    dust.scale_amount_min=.37
    dust.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
    var curve=Curve.new()
    curve.add_point(Vector2(0,1))
    curve.add_point(Vector2(1,0))
    dust.scale_amount_curve=curve
    var chip=BoxMesh.new()
    chip.size=Vector3(.106,.072,.106)
    var matte=StandardMaterial3D.new()
    matte.roughness=1.
    matte.metallic_specular=0.
    matte.texture_filter=BaseMaterial3D.TEXTURE_FILTER_NEAREST
    matte.albedo_color=Color("e6c89c")
    chip.material=matte
    dust.mesh=chip
    add_child(dust)

func _unhandled_input(e):
    if not is_physics_processing() or Travel.busy or recovering or lock_jump:return
    if e.is_action_pressed("jump"):
        buffered=BUFFER
        get_viewport().set_input_as_handled()

func mark_spawn(at:Vector3):
    position=at
    safe_spot=at
    last_ground=at.y
    velocity=Vector3.ZERO
    buffered=0.
    grace=0.
    hang=0.
    airborne=false
    punch=0.
    update_shadow()

func update_shadow():
    ground_ray.force_raycast_update()
    var contact=ground_ray.is_colliding() and ground_ray.get_collision_normal().y>.6
    pool.visible=contact
    pointer.visible=false
    ground_kind=""
    if not contact:return
    var point=ground_ray.get_collision_point()
    var collider=ground_ray.get_collider()
    var water=collider.collision_layer==4
    var gap=maxf(0.,global_position.y-point.y)
    var weight=clampf(gap/2.,0.,1.)
    pool.global_position=point+Vector3.UP*.027
    pool.scale=Vector3.ONE*(1.-weight*.52)
    pool.material_override.set_shader_parameter("tint",Color(.05,.03,.09,.62-weight*.39))
    pointer.visible=gap>.09 and airborne
    if pointer.visible:
        pointer.global_position=point+Vector3.UP*.036
        pointer.material_override.set_shader_parameter("hazard",water)
        pointer.material_override.set_shader_parameter("strength",smoothstep(.09,.49,gap)*.88)
    if not water and is_on_floor() and gap<.065:
        ground_kind=collider.get_meta("ground","")
        if collider.collision_layer==2 and collider.get_meta("safe",true):
            last_ground=position.y
            var shape=collider.get_node("CollisionShape3D") if collider.has_node("CollisionShape3D") else collider.get_child(0)
            var inset=collider.to_local(point)
            var is_safe=true
            if shape.shape is CylinderShape3D:
                is_safe=Vector2(inset.x,inset.z).length()<shape.shape.radius-.22
            if shape.shape is BoxShape3D:
                var half=shape.shape.size*.5
                is_safe=absf(inset.x)<half.x-.22 and absf(inset.z)<half.z-.22
            if shape.shape is ConcavePolygonShape3D:
                is_safe=surrounded(collider,point)
            if is_safe:safe_spot=position

func surrounded(floor_body:StaticBody3D,point:Vector3)->bool:
    # A hit in the middle of a triangle says nothing about a precipice a
    # boot-width away. Check all cardinal offsets against the same dry floor.
    var space=get_world_3d().direct_space_state
    var ray=PhysicsRayQueryParameters3D.new()
    ray.collision_mask=2
    for direction in [Vector3.LEFT,Vector3.RIGHT,Vector3.FORWARD,Vector3.BACK]:
        var foot=point+direction*.27
        ray.from=foot+Vector3.UP*.28
        ray.to=foot-Vector3.UP*.28
        var support=space.intersect_ray(ray)
        if support.is_empty() or support.collider!=floor_body:return false
    return true

func pose(delta):
    var h=1.
    if airborne:
        jump_age+=delta
        var up=clampf(velocity.y/TAKEOFF,-1.,1.)
        h=1.+.082*absf(up)-.174*(1.-smoothstep(.0,.067,jump_age))
        sprite.rotation.z=.055*(1. if sprite.flip_h else -1.)*up
    elif punch>0:
        punch=maxf(0,punch-delta)
        h=1.-.114*sin(punch/.154*PI)
    if not airborne:sprite.rotation.z=0.
    if not Score.motion:h=lerpf(1.,h,.48)
    sprite.scale=Vector3(1./sqrt(h),h,1.)

func touch_down():
    punch=.154
    landings+=1
    stride=0.
    last_landing=surface(position)
    Score.cue("land_"+("slate" if last_landing=="ice" else last_landing),-6.,1.36 if last_landing=="ice" else (.985 if landings%2 else 1.036))
    var hues={"grass":"b8cf72","timber":"efc488","earth":"ce9965","slate":"c5cac4","ice":"c6faff"}
    dust.mesh.material.albedo_color=Color(hues[last_landing])
    dust.restart()

func can_act():
    return not recovering and not airborne and is_physics_processing() and not Travel.busy

func recall():
    if recovering or Travel.busy:return
    recovering=true
    rescues+=1
    velocity=Vector3.ZERO
    Score.cue("rescue",-6.)
    Travel.clear_caption()
    var curtain=Travel.gleam if mainland else Travel.shade
    await create_tween().tween_property(curtain,"modulate:a",.48 if mainland else 1.,.18).finished
    mark_spawn(safe_spot)
    get_parent().get_node("Camera3D").snap()
    await create_tween().tween_property(curtain,"modulate:a",0.,.26).finished
    recovering=false
    protection=.74
    washback=Input.get_vector("move_left","move_right","move_up","move_down").normalized()
    var ui=mainland.field if mainland else get_parent().get_node_or_null("JourneyUI/Field")
    if ui:ui.notify("提灯照亮了归路   ·   已回到安全落脚处")

func _physics_process(delta:float):
    if recovering or Travel.busy:return
    var direction=Input.get_vector("move_left","move_right","move_up","move_down")
    if protection>0.:
        protection-=delta
        if direction.dot(washback)>.72:direction=Vector2.ZERO
        else:protection=0.
    running=Input.is_action_pressed("sprint") and not direction.is_zero_approx()
    var breeze=Journey.Growth.Stars.BREEZE in Journey.hero.nodes
    var pace=RUN*(1.12 if breeze else 1.) if running else speed
    var horizontal=direction*pace
    # At the summit V can turn the camera to face the neighbouring district.
    # Right remains screen right even when the view is looking south.
    if mainland and absf(mainland.cam.rotation.y)>.001:
        horizontal=horizontal.rotated(-mainland.cam.rotation.y)
    if ground_kind=="ice" and is_on_floor():
        # Retain momentum when the stick is released. Turning or braking
        # actively has more grip than coasting. Dry banks stop the glide.
        var carry=Vector2(velocity.x,velocity.z)
        horizontal=carry.move_toward(horizontal,delta*(9.6 if direction.is_zero_approx() else 15.2))
    velocity.x=horizontal.x
    velocity.z=horizontal.y
    if is_on_floor():
        grace=COYOTE
        hang=0.
    var jumping=buffered>0 and grace>0 and not lock_jump
    if jumping:
        launches+=1
        velocity.y=TAKEOFF*(sqrt(1.12) if Journey.kit.wears("boots") else 1.)*(sqrt(1.08) if breeze else 1.)
        grace=0.
        buffered=0.
        jump_age=0.
        Score.cue("leap",-10.,1.06 if running else 1.)
    else:
        velocity.y=maxf(-19.,velocity.y-delta*(GRAVITY if velocity.y>0. else 25.4))
    buffered=maxf(0.,buffered-delta)
    var before=position
    move_and_slide()
    if not mainland:
        position.x=clampf(position.x,-limits.x,limits.x)
        position.z=clampf(position.z,-limits.y-north_drop,limits.y)
    var previous_air=airborne
    airborne=not is_on_floor()
    if airborne:
        if not previous_air and not jumping:jump_age=1.
        hang+=delta
        if previous_air:grace=maxf(0.,grace-delta)
    update_shadow()
    if mainland:mainland.after_stride()
    var submerged=ground_ray.is_colliding() and ground_ray.get_collider().collision_layer==4 and position.y<ground_ray.get_collision_point().y-.025
    if position.y<-.73 or hang>2.6 or (mainland and airborne and (submerged or (not ground_ray.is_colliding() and position.y<safe_spot.y-2.6))):
        recall()
        return
    if not airborne:
        if previous_air and hang>.14:touch_down()
        stride+=Vector2(position.x-before.x,position.z-before.z).length()
        if stride>=.705:
            stride-=.705
            last_surface=surface(position)
            if last_surface=="ice":Score.cue("slate"+str(steps%3),-13.,1.39)
            else:Score.cue(last_surface+str(steps%3),-9.5 if last_surface!="grass" else -8.,.976 if steps%2==0 else 1.026)
            steps+=1
    sprite.speed_scale=1.37 if running else 1.
    if not direction.is_zero_approx():face(direction,true)
    if airborne:
        sprite.play("walk"+suffix)
        sprite.pause()
        sprite.frame=1 if velocity.y>1. else (5 if velocity.y< -2. else 3)
    elif direction.is_zero_approx():sprite.play("idle"+suffix)
