extends SceneTree
# This is captured with Godot Movie Maker to check the actual audio stream,
# independent of the UI property and without combat effects in the mix.
func _initialize():run.call_deferred()
func run():
    change_scene_to_file("res://scenes/boss_arena.tscn")
    await scene_changed
    for j in 371:
        if j==151:root.get_node("Score").awaken()
        await process_frame
    root.get_node("Score").finish()
