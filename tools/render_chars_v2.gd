extends SceneTree
## Renders transparent-background character stills from the shipped GLB models.
## Used to build the UI art set (lobby / select / login / splash / results).
## Run: xvfb-run godot --path . -s res://tools/render_chars.gd -- --out=/tmp/chars

var out_dir := "/tmp/chars"
var jobs: Array = []
var index := 0
var vp: SubViewport
var cam: Camera3D
var holder: Node3D
var frame := 0
var aabb := AABB()

func _initialize() -> void:
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--out="):
			out_dir = a.trim_prefix("--out=")
	DirAccess.make_dir_recursive_absolute(out_dir)
	jobs = [
		# name, model, yaw_deg, pitch_deg, size_px, wing_open, margin
		["fly_hero", "res://assets/characters_v2_trial/fly_v2.fbx", 34.0, -8.0, 1024, 1.0, 1.10],
		["fly_front", "res://assets/characters_v2_trial/fly_v2.fbx", 6.0, -4.0, 1024, 1.0, 1.10],
		["mosquito_hero", "res://assets/characters_v2_trial/mosquito_v2.fbx", -34.0, -8.0, 1024, 1.0, 1.10],
		["mosquito_front", "res://assets/characters_v2_trial/mosquito_v2.fbx", -6.0, -4.0, 1024, 1.0, 1.10],
		["fly_side", "res://assets/characters_v2_trial/fly_v2.fbx", 84.0, -6.0, 1024, 1.0, 1.10],
		["mosquito_side", "res://assets/characters_v2_trial/mosquito_v2.fbx", -84.0, -6.0, 1024, 1.0, 1.10],
	]
	_build()

func _build() -> void:
	vp = SubViewport.new()
	vp.size = Vector2i(1024, 1024)
	vp.transparent_bg = true
	vp.own_world_3d = true
	vp.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	vp.msaa_3d = Viewport.MSAA_4X
	root.add_child(vp)
	var we := WorldEnvironment.new()
	var env := Environment.new()
	env.background_mode = Environment.BG_CLEAR_COLOR
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = Color(0.75, 0.80, 0.95)
	env.ambient_light_energy = 0.55
	env.tonemap_mode = Environment.TONE_MAPPER_FILMIC
	env.adjustment_enabled = true
	env.adjustment_contrast = 1.05
	env.adjustment_saturation = 1.10
	we.environment = env
	vp.add_child(we)
	var key := DirectionalLight3D.new()
	key.rotation_degrees = Vector3(-38, -42, 0)
	key.light_energy = 1.35
	key.light_color = Color(1.0, 0.97, 0.92)
	vp.add_child(key)
	var fill := DirectionalLight3D.new()
	fill.rotation_degrees = Vector3(-12, 58, 0)
	fill.light_energy = 0.55
	fill.light_color = Color(0.72, 0.86, 1.0)
	vp.add_child(fill)
	var rim := DirectionalLight3D.new()
	rim.rotation_degrees = Vector3(-20, 175, 0)
	rim.light_energy = 0.9
	rim.light_color = Color(1.0, 0.9, 0.75)
	vp.add_child(rim)
	cam = Camera3D.new()
	cam.projection = Camera3D.PROJECTION_ORTHOGONAL
	vp.add_child(cam)
	holder = Node3D.new()
	vp.add_child(holder)
	_load_job()

func _clear_holder() -> void:
	for c in holder.get_children():
		holder.remove_child(c)
		c.queue_free()

func _load_job() -> void:
	if index >= jobs.size():
		print("DONE ", jobs.size(), " renders -> ", out_dir)
		quit(0)
		return
	var job: Array = jobs[index]
	_clear_holder()
	var model: Node3D = (load(job[1]) as PackedScene).instantiate()
	holder.add_child(model)
	# same wing material the match applies (FBX import drops wing alpha)
	for w in model.find_children("*Wing*", "Node3D", true, false):
		if w is MeshInstance3D:
			var wm := ShaderMaterial.new()
			wm.shader = load("res://assets/shaders/wing.gdshader")
			(w as MeshInstance3D).material_override = wm
	# use the baked body mesh (softer underside, faint banding in vertex colours)
	var baked := "res://assets/characters_v2_trial/fly_body_shaded.res" if String(job[1]).contains("fly") else "res://assets/characters_v2_trial/mosquito_body_shaded.res"
	if ResourceLoader.exists(baked):
		for mi in model.find_children("*Opaque*", "MeshInstance3D", true, false):
			(mi as MeshInstance3D).mesh = load(baked)
	# spread the wings so the silhouette reads (same nodes main.gd animates)
	var open_amt: float = job[5]
	for w in model.find_children("*Wing*", "Node3D", true, false):
		var w3 := w as Node3D
		if w3 == model:
			continue
		var dir := 1.0 if w3.name.to_lower().contains("1") else -1.0
		w3.rotation.z += deg_to_rad(22.0) * open_amt * dir
		w3.rotation.x += deg_to_rad(-6.0) * open_amt
	aabb = _combined_aabb(model)
	model.rotation.y = deg_to_rad(job[2])
	model.rotation.x = deg_to_rad(job[3])
	# frame the model: ortho size from the largest extent, generous margin
	var size: float = maxf(aabb.size.x, maxf(aabb.size.y, aabb.size.z)) * float(job[6])
	var center := aabb.get_center()
	var dist: float = size * 3.0
	cam.look_at_from_position(center + Vector3(0, 0, dist), center, Vector3.UP)
	cam.size = size
	cam.near = 0.05
	cam.far = dist * 4.0
	vp.size = Vector2i(int(job[4]), int(job[4]))
	frame = 0

func _combined_aabb(n: Node) -> AABB:
	var out := AABB()
	var first := true
	for mi in n.find_children("*", "MeshInstance3D", true, false):
		var m := mi as MeshInstance3D
		var box: AABB = m.global_transform * m.get_aabb()
		if first:
			out = box
			first = false
		else:
			out = out.merge(box)
	return out

func _process(_d: float) -> bool:
	frame += 1
	if frame < 6:
		return false
	var job: Array = jobs[index]
	var img := vp.get_texture().get_image()
	var path := out_dir.path_join(String(job[0]) + ".png")
	var err := img.save_png(path)
	print("RENDER ", path, " err=", err, " size=", img.get_size(), " aabb=", aabb)
	index += 1
	_load_job()
	return false
