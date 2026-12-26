extends MeshInstance3D

static func place(parent:Node3D,tint:Color,width:float):
    var item=new()
    item.mesh=QuadMesh.new()
    item.mesh.size=Vector2.ONE*width
    item.rotation_degrees.x=-90
    item.position.y=.049
    item.material_override=ShaderMaterial.new()
    item.material_override.shader=preload("res://scripts/growth/corona.gdshader")
    item.material_override.set_shader_parameter("light_color",tint)
    item.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
    parent.add_child(item)
    return item

func roll(clock:float):
    material_override.set_shader_parameter("spin",clock if Score.motion else 0.)
