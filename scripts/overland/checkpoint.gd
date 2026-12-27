extends RefCounted
## The old slot only knew X/Z. Check the *instantiated* world after the flags
## have restored the bridge, boxes and NPCs. Never checkpoint, or repeatedly
## recall to, a point under a new terrace or in unsupported water.
static func resolve(actor:CharacterBody3D,at:Vector3,fallback:Vector3)->Vector3:
    var joined=actor.get_parent().name=="Overworld"
    var space=actor.get_world_3d().direct_space_state
    var ray=PhysicsRayQueryParameters3D.new()
    ray.collision_mask=3
    ray.exclude=[actor.get_rid()]
    var capsule=actor.get_node("CollisionShape3D")
    var query=PhysicsShapeQueryParameters3D.new()
    query.shape=capsule.shape
    query.exclude=ray.exclude
    query.collision_mask=3
    query.collide_with_areas=true
    for ring in 24:
        var n=maxi(1,ring*7)
        for j in n:
            var a=TAU*j/n
            var pos=at+Vector3(sin(a),0,cos(a))*(ring*.32)
            if not joined and (absf(pos.x)>actor.limits.x or absf(pos.z)>actor.limits.y):continue
            ray.from=Vector3(pos.x,18. if joined else 9.,pos.z)
            ray.to=Vector3(pos.x,-.58 if joined else -.105,pos.z)
            var hit=space.intersect_ray(ray)
            if hit.is_empty() or hit.normal.y<(.74 if joined else .92) or not hit.collider.get_meta("safe",true):continue
            var floor_point:Vector3=hit.position
            var matches=ring==0 and absf(floor_point.y-at.y)<.015
            # Preserve legitimate high saves, including an inn table. New
            # fallbacks must be intentionally walkable ground or a platform.
            if not matches and hit.collider.collision_layer!=2:continue
            query.transform=Transform3D(Basis.IDENTITY,floor_point+capsule.position+Vector3.UP*.013)
            if not space.intersect_shape(query,1).is_empty():continue
            if matches:return at
            # Avoid choosing an edge which the hero would immediately walk off.
            var clearance=true
            for side in [Vector3.RIGHT,Vector3.LEFT,Vector3.FORWARD,Vector3.BACK]:
                var around=floor_point+side*.21
                ray.from=around+Vector3.UP*.14
                ray.to=around-Vector3.UP*.14
                var support=space.intersect_ray(ray)
                if support.is_empty() or support.collider.collision_layer!=2:
                    clearance=false
                    break
            if clearance:return floor_point
    return fallback
