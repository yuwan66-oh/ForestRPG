extends "res://scripts/inn.gd"
## A chartmaker's workshop by the lake and an alpine bunkhouse.
func _ready():
    var frost=name=="SnowInn"
    forest=Node3D.new()
    forest.name="Haven"
    add_child(forest)
    Surfaces.soil(self,-7.3,-5.,7.3,5.,"timber")
    var room=place("hall",0,0)
    for m in room.find_children("*","MeshInstance3D",true,false):
        for i in m.mesh.get_surface_count():
            var src=m.get_active_material(i)
            var mat=src.duplicate()
            if src.resource_name.begins_with("Honey"):
                mat.emission_energy_multiplier=.68 if frost else .99
                if frost:mat.emission=Color("83b5ff")
            else:mat.albedo_color=Color("e5d3de" if frost else "ffdbaf")
            m.set_surface_override_material(i,mat)
    for s in [-1,1]:
        block(s*7.24,0,.46,10.4,3.)
        block(s*6.52,4.25,.86,1.07)
        block(s*6.52,-3.73,.84,1.1)
        bulb(Vector3(s*1.38,1.26,4.46),.86,2.69)
        bulb(Vector3(s*5.1,2.29,-3.38),1.97,5.28,Color("76bcff" if frost else "ffc371"))
        var barrels=place("seven_barrels",s*5.89,3.43)
        obstacle(barrels,Vector3(.84,.97,0),Vector3(0,.485,0),true)
    block(0,-4.48,14.4,.86,3.)
    block(0,5.02,14.4,.41)
    var fire_x=0. if frost else 4.18
    place("fireside",fire_x,-3.99)
    block(fire_x,-3.62,3.17,1.54,3.)
    flame=place("wick",fire_x,-3.69)
    flame.position.y=.43
    lamp=bulb(Vector3(fire_x,1.49,-2.91),4.98,5.73,Color("ff7f3e"))
    if frost:
        for s in [-1,1]:
            place("six_bread",s*4.02,-3.41)
            block(s*4.02,-3.41,2.86,1.07,2.85)
            var table=place("oak_table",s*4.21,.93)
            obstacle(table,Vector3(1.41,.95,0),Vector3(0,.475,0),true)
            bulb(Vector3(s*4.21,1.79,.93),1.38,3.66)
            var loaves=place("six_loaves",s*4.28,1.16,18.,.78)
            loaves.position.y=.97
    else:
        var desk=place("seven_chart",0,-1.68)
        obstacle(desk,Vector3(3.47,1.28,1.62),Vector3(0,.64,0))
        place("seven_trophy",0,-4.).position.y=1.07
        place("seven_trophy",-4.23,-4.).position.y=1.11
        for x in [-5.71,-4.04]:
            place("seven_barrels",x,-2.84)
            block(x,-2.84,1.62,1.62,1.)
        place("seven_cutter",-4.28,.9,22.,.69)
        block(-4.28,.9,3.34,1.74,1.29)
        place("seven_toll",4.83,1.14,0.,1.21)
        block(4.83,1.14,2.,1.86,3.)
        bulb(Vector3(1.45,1.94,-1.9),2.48,4.6)
        bulb(Vector3(-4.51,2.02,.63),1.52,4.65,Color("7affed"))
