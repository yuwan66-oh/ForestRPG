extends "res://scripts/inn.gd"
func _ready():
    forest=Node3D.new()
    forest.name="Bakery"
    add_child(forest)
    Surfaces.soil(self,-7.3,-5.,7.3,5.,"timber")
    var room=place("hall",0,0)
    for m in room.find_children("*","MeshInstance3D",true,false):
        for i in m.mesh.get_surface_count():
            var src=m.get_active_material(i)
            var mat=src.duplicate()
            if src.resource_name.begins_with("Honey"):mat.emission_energy_multiplier=.84
            else:mat.albedo_color=Color("ffe9cc")
            m.set_surface_override_material(i,mat)
    place("six_oven",0,-3.34)
    flame=place("wick",0,-2.22,0,.66)
    flame.position.y=.836
    lamp=bulb(Vector3(0,1.48,-1.94),3.13,5.9,Color("ff883d"))
    for side in [-1,1]:
        place("six_bread",side*3.73,-3.43,side*-7)
        block(side*3.73,-3.43,2.8,.94,2.7)
        place("six_bread",side*6.19,-1.14,side*-90,.89)
        block(side*6.19,-1.14,.95,2.53,2.58)
        bulb(Vector3(side*3.77,2.18,-2.33),1.63,3.3,Color("ffbe79"))
        var table=place("oak_table",side*3.74,1.13)
        obstacle(table,Vector3(1.39,.934,0),Vector3(0,.467,0),true)
        bulb(Vector3(side*4.23,1.89,.97),1.53,4.28)
        var pile=place("six_crate",side*5.64,3.74,side*8,.85)
        pile.position.y=1.12
        Surfaces.pad(self,"Box",side*5.64,3.74,1.12,1.25,1.25,"timber",1.14)
        bulb(Vector3(side*1.47,1.22,4.46),.84,2.5)
        block(side*7.24,0,.46,10.4)
        block(side*6.52,4.25,.86,1.07)
        block(side*6.52,-3.73,.84,1.1)
    block(0,-4.48,14.4,.86)
    block(0,5.02,14.4,.41)
    block(0,-3.21,3.26,2.42,4.41)
