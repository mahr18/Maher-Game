extends SceneTree
## Exports the Sleepy Head v2 environment to a GLB asset for delivery /
## Blender inspection. Static merged geometry + animated dressing nodes.
func _init() -> void:
	var env: Node3D = load("res://view/sleepy_head_env.gd").new()
	env.name = "SleepyHeadV2"
	get_root().add_child(env)
	if env.stats.static_groups == 0:
		env._ready()
	var doc := GLTFDocument.new()
	var state := GLTFState.new()
	var err := doc.append_from_scene(env, state)
	print("GLB append err=", err)
	if err == OK:
		var path := "res://assets/maps/sleepy_head_env_v2.glb"
		err = doc.write_to_filesystem(state, path)
		print("GLB write ", path, " err=", err)
	quit(0 if err == OK else 1)
