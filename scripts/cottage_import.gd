@tool
extends EditorScenePostImport

func _post_import(scene: Node) -> Object:
    var meshes = scene.find_children("*", "MeshInstance3D", true, false)
    if scene is MeshInstance3D:
        meshes.append(scene)
    for node in meshes:
        for index in node.mesh.get_surface_count():
            var mat = node.mesh.surface_get_material(index)
            mat.roughness = 1.0
            mat.metallic = 0.0
            mat.metallic_specular = 0.0
            mat.texture_filter = BaseMaterial3D.TEXTURE_FILTER_NEAREST
            if mat.resource_name.begins_with("Canopy"):
                mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA_SCISSOR
                mat.alpha_scissor_threshold = 0.5
                mat.cull_mode = BaseMaterial3D.CULL_DISABLED
            if mat.resource_name.begins_with("Honey"):
                mat.emission_enabled = true
                mat.emission_energy_multiplier = 2.1
    return scene

