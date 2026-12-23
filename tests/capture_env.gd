extends SceneTree
## Capture tool: renders the environment (new env if --new, else legacy
## merged map) from fixed cameras and saves PNGs. Usage:
## godot --path . --script res://tests/capture_env.gd -- --new --out=/abs/dir --prefix=after
var _shots: Array = []
var _idx := 0
var _wait := 0
var _cam: Camera3D
var _out := "/tmp"
var _prefix := "shot"
var _root3d: Node3D

func _init() -> void:
	var args := OS.get_cmdline_user_args()
	var use_new := false
	for a in args:
		if a == "--new":
			use_new = true
		elif a.begins_with("--out="):
			_out = a.trim_prefix("--out=")
		elif a.begins_with("--prefix="):
			_prefix = a.trim_prefix("--prefix=")
	_root3d = Node3D.new()
	get_root().add_child(_root3d)
	# environment + lights mirroring view/main.gd
	var we := WorldEnvironment.new()
	var e := Environment.new()
	e.background_mode = Environment.BG_SKY
	var sky := Sky.new()
	var sm := ProceduralSkyMaterial.new()
	sm.sky_top_color = Color(0.10, 0.10, 0.28)
	sm.sky_horizon_color = Color(0.98, 0.62, 0.42)
	sm.ground_bottom_color = Color(0.16, 0.10, 0.16)
	sm.ground_horizon_color = Color(0.55, 0.36, 0.34)
	sky.sky_material = sm
	e.sky = sky
	e.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	e.ambient_light_color = Color(0.92, 0.78, 0.68)
	e.ambient_light_energy = 0.52
	e.tonemap_mode = Environment.TONE_MAPPER_FILMIC
	e.adjustment_enabled = true
	e.adjustment_brightness = 0.98
	e.adjustment_contrast = 1.07
	e.adjustment_saturation = 1.12
	e.fog_enabled = true
	e.fog_light_color = Color(0.45, 0.34, 0.42)
	e.fog_density = 0.0016
	we.environment = e
	_root3d.add_child(we)
	var sun := DirectionalLight3D.new()
	sun.rotation_degrees = Vector3(-50, -30, 0)
	sun.light_color = Color(1.0, 0.85, 0.68)
	sun.light_energy = 0.9
	sun.shadow_enabled = true
	sun.directional_shadow_max_distance = 160.0
	_root3d.add_child(sun)
	for sx in [-39.15, 39.15]:
		var lamp := OmniLight3D.new()
		lamp.position = Vector3(sx, -2.4, -10.8)
		lamp.light_color = Color(1.0, 0.62, 0.32)
		lamp.light_energy = 1.2
		lamp.omni_range = 46.0
		_root3d.add_child(lamp)
	var fill := OmniLight3D.new()
	fill.position = Vector3(0, 19, 14)
	fill.light_color = Color(1.0, 0.8, 0.6)
	fill.light_energy = 0.6
	fill.omni_range = 74.0
	_root3d.add_child(fill)
	if use_new:
		var env_script: GDScript = load("res://view/sleepy_head_env.gd")
		var env_node: Node3D = env_script.new()
		_root3d.add_child(env_node)
	else:
		var mi := MeshInstance3D.new()
		mi.mesh = load("res://assets/maps/sleepy_head_merged.res") as Mesh
		mi.rotation_degrees.x = 90.0
		mi.scale = Vector3.ONE * 1.35
		_root3d.add_child(mi)
	_cam = Camera3D.new()
	_cam.fov = 62.0
	_cam.far = 400.0
	_root3d.add_child(_cam)
	_cam.current = true
	_shots = [
		["01-overview", Vector3(-47, 23, 35), Vector3(4, -12, -12)],
		["02-bed-sleeper", Vector3(31, 7, 17), Vector3(-2, -12, -8)],
		["03-window-curtains", Vector3(0, 4, -2), Vector3(0, 6, 43)],
		["04-wardrobe-route", Vector3(-14, 18, 16), Vector3(-51, 0, -27)],
		["05-lamp-nightstand", Vector3(20, 4, 12), Vector3(39, -12, -11)],
		["06-pillow-fort", Vector3(0, 2, 40), Vector3(0, -14, 18)],
		["07-high-route", Vector3(44, 24, 30), Vector3(-30, 14, -20)],
		["08-floor-rug", Vector3(-30, -6, 38), Vector3(10, -26, 6)],
	]
	_apply_shot()

func _apply_shot() -> void:
	var s: Array = _shots[_idx]
	_cam.look_at_from_position(s[1], s[2], Vector3.UP)
	_wait = 0

func _process(_delta: float) -> bool:
	_wait += 1
	if _wait < 12:
		return false
	var img := get_root().get_texture().get_image()
	var path := _out.path_join("%s-%s.png" % [_prefix, _shots[_idx][0]])
	var err := img.save_png(path)
	print("CAPTURE ", path, " err=", err, " size=", img.get_size())
	_idx += 1
	if _idx >= _shots.size():
		return true
	_apply_shot()
	return false
