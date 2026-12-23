@tool
extends "res://scripts/village.gd"

var fire: OmniLight3D
var flame: Node3D
var elapsed := 0.0

func barrier(at: Vector3, size: Vector3):
    obstacle(forest,size,at + Vector3.UP*size.y*.5)

func glow(x,z,color,energy,reach,height):
    var light = OmniLight3D.new()
    forest.add_child(light)
    light.position = Vector3(x,height,z)
    warm(light,energy,reach)
    light.light_color = color
    return light

func _ready():
    rng.seed = 128
    forest = Node3D.new()
    forest.name = "Glen"
    add_child(forest)
    place("footbridge",0,6)
    for side in [-1,1]:
        barrier(Vector3(side*3.,0,6),Vector3(3.2,2,6.15))
        barrier(Vector3(side*1.48,0,6),Vector3(.3,1.5,6.8))
        for z in [2.6,9.4]:
            var lamp = place("lantern",side*1.87,z,0,.69)
            glow(lamp.position.x,z,Color("ff932c"),2.7,3,1.7)
            obstacle(lamp,Vector3(.27,2,0),Vector3(0,1,0),true)
        for z in range(-32,27,4):
            for row in [0,1]:
                var x = side*(7.3+row*4+rng.randf_range(-1.3,1.3))
                if z==4 or z==8: continue
                if row==1 and z in [-12,-8,-4,0,12,16,20]:continue
                if z in [-8,-4,12,16]:continue
                if side<0 and z==0 and row==0:continue
                oak(x,z+rng.randf_range(-.88,.88),rng.randf_range(.84,1.34))
        for z in [-23,-26,-30]:
            oak(side*2.8,z,1.17)
        for i in range(24):
            var x = rng.randf_range(2.4,10)*side
            var z = (2.72 if i%2 else 9.25)
            place("boulder",x,z+rng.randf_range(-.25,.25),i*32,rng.randf_range(.28,.69))
        for z in [-14,-9,-2,1,11,15,18]:
            var x = side*rng.randf_range(2.45,4.9)
            if side>0 and z in [-2,-9]: continue
            place("caps",x,z,side*25,1.03)
            glow(x,z,Color("2cf9ea"),1.6,2.28,.61)
            for j in 4:
                place("shrub",x+side*rng.randf_range(.48,1.7),z+rng.randf_range(-1,1),j*62,rng.randf_range(.63,1.16))
    # Keep the tent floor clear of undergrowth from bordering trees.
    for item in forest.get_children():
        if item.scene_file_path.ends_with("/shrub.glb") and item.position.distance_to(Vector3(3.8,0,-7.95)) < 2.25:
            item.hide()
    for p in [[-4,12,17],[4,14,-14],[-4,-6,38],[4.25,-5.86,0]]:
        obstacle(place("log",p[0],p[1],p[2]),Vector3(3.28,1,.7),Vector3(0,.5,0))
    for p in [[4,10],[-3,-11],[5,-12],[-4,17],[-4,1],[5,-7]]:
        obstacle(place("boulder",p[0],p[1]),Vector3(.76,1,0),Vector3(0,.5,0),true)
    place("relic",0,-16).scale.y = .79
    obstacle(place("tent",3.8,-7.95,-14),Vector3(2.86,2.1,2.9),Vector3(0,1.05,0))
    for side in [-1,1]:
        barrier(Vector3(side*3.8,0,-16),Vector3(4.5,4,1.56))
        glow(side*2,-15,Color("27efff"),2,3,1.45)
    barrier(Vector3(0,0,-17.55),Vector3(22,2,.4))
    obstacle(place("hearth",3,-4),Vector3(.99,1,0),Vector3(0,.5,0),true)
    flame = place("flame",3,-4)
    fire = glow(3,-4,Color("ff7624"),8,6,1.26)
    # Small drifting lights above the path.
    for z in [-4,6,-13,14]:
        var swarm = CPUParticles3D.new()
        var gem = BoxMesh.new()
        gem.size = Vector3.ONE*.048
        var mat = StandardMaterial3D.new()
        mat.roughness = 1
        mat.metallic_specular = 0
        mat.texture_filter = BaseMaterial3D.TEXTURE_FILTER_NEAREST
        mat.emission_enabled = true
        mat.emission = Color("ffdf59")
        mat.emission_energy_multiplier = 4
        gem.material = mat
        swarm.mesh = gem
        swarm.amount = 48
        swarm.lifetime = 6
        swarm.preprocess = 6
        swarm.emission_shape = CPUParticles3D.EMISSION_SHAPE_BOX
        swarm.emission_box_extents = Vector3(5.8,.6,5.2)
        swarm.gravity = Vector3.ZERO
        swarm.direction = Vector3.UP
        swarm.spread = 75
        swarm.initial_velocity_min = .1
        swarm.initial_velocity_max = .38
        swarm.scale_amount_min = .33
        swarm.position = Vector3(0,1,z)
        forest.add_child(swarm)
    expand()

func _process(delta):
    if not is_instance_valid(fire): return
    elapsed += delta
    var pulse = sin(elapsed*11)+.5*sin(elapsed*19.3)
    fire.light_energy = 8 + pulse
    flame.scale.y = 1 + .085*pulse

