extends "res://scripts/village.gd"
## The common room. Player coordinates use the same metre units as the square.
var lamp:OmniLight3D
var flame:Node3D
var seconds:=0.

func bulb(pos:Vector3,energy:float,reach:float,color:Color=Color("ffab5b")):
    var n=OmniLight3D.new()
    add_child(n)
    n.position=pos
    warm(n,energy,reach)
    n.light_color=color
    return n

func block(x,z,w,d,h=2.):
    obstacle(forest,Vector3(w,h,d),Vector3(x,h*.5,z))

func _ready():
    forest=Node3D.new()
    forest.name="CommonRoom"
    add_child(forest)
    Surfaces.soil(self,-7.3,-5.,7.3,5.,"timber")
    var room=place("hall",0,0)
    for display in room.find_children("*","MeshInstance3D",true,false):
        for i in display.mesh.get_surface_count():
            var m=display.get_active_material(i)
            if m.resource_name.begins_with("Honey"):
                var amber=m.duplicate()
                amber.emission_energy_multiplier=.65
                display.set_surface_override_material(i,amber)
    var bar=place("counter",-2.21,-1.76)
    bar.scale.y=.78
    place("fireside",3.47,-3.99)
    flame=place("wick",3.47,-3.69)
    flame.position.y=.43
    lamp=bulb(Vector3(3.47,1.5,-2.91),5.,5.6,Color("ff812f"))
    for v in [Vector3(4.81,0,1.04),Vector3(-4.56,0,1.65)]:
        var table=place("oak_table",v.x,v.z)
        obstacle(table,Vector3(1.44,1,0),Vector3(0,.5,0),true)
        bulb(v+Vector3.UP*1.5,1.32,3.4)
    for x in [-5.81,1.14,5.81]:
        bulb(Vector3(x,2.43,-3.62),.7,3.63)
    for x in [-3.46,-1.13]:
        bulb(Vector3(x,2.34,-2.35),1.11,3.48)
    for x in [-1.38,1.38]:
        bulb(Vector3(x,1.22,4.46),.84,2.5)
    for side in [-1,1]:
        block(side*7.24,0,.46,10.4)
        block(side*6.52,4.25,.86,1.07)
        block(side*6.52,-3.73,.84,1.10)
    block(0,-4.48,14.4,.86)
    block(0,5.02,14.4,.41)
    block(-2.21,-1.76,5.43,1.3)
    block(-2.98,-3.41,3.47,1.41)
    block(3.47,-3.97,2.98,2.1)
    block(-5.97,-2.39,1.74,.98)

func _process(delta):
    if not is_instance_valid(lamp):return
    seconds+=delta
    var pulse=sin(12.11*seconds)+.46*sin(18.72*seconds+.51)
    lamp.light_energy=3.1+.37*pulse
    flame.scale=Vector3(1.+.053*sin(seconds*7.),1.+.099*pulse,1.)
