extends SceneTree
## Records a short clip driven by synthetic TOUCH events: thumb on the stick,
## second finger on the camera, third finger firing, plus one special pulse.
## Run: xvfb-run godot --path . --rendering-driver opengl3 --resolution 960x432 -s res://tools/touch_video.gd
var game: Node
var f := 0
var out_dir := "/tmp/frames"
var saved := 0

func _initialize() -> void:
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--out="):
			out_dir = a.trim_prefix("--out=")
	DirAccess.make_dir_recursive_absolute(out_dir)
	game = (load("res://view/main.tscn") as PackedScene).instantiate()
	root.add_child(game)

func _touch(idx: int, pos: Vector2, pressed: bool) -> void:
	var e := InputEventScreenTouch.new()
	e.index = idx
	e.position = pos
	e.pressed = pressed
	root.push_input(e, true)

func _drag(idx: int, pos: Vector2, rel: Vector2) -> void:
	var e := InputEventScreenDrag.new()
	e.index = idx
	e.position = pos
	e.relative = rel
	root.push_input(e, true)

func _process(_d: float) -> bool:
	f += 1
	if f == 6:
		game.player_team = 0
		game.pending_team_size = 4
		game.start_match({"team": 0, "size": 4})
		return false
	if f < 14:
		return false
	var stick: Vector2 = game.hud.joy_base.position + game.hud.joy_base.size * 0.5
	# finger 0: thumb on the stick, circling forward
	if f == 14:
		_touch(0, stick, true)
	if f > 14 and f < 150:
		var a := float(f - 14) * 0.05
		_drag(0, stick + Vector2(cos(a), sin(a)) * 70.0, Vector2.ZERO)
	# finger 1: camera, sweeping left and right
	if f == 24:
		_touch(1, Vector2(700, 200), true)
	if f > 24 and f < 150:
		var rel := Vector2(sin(float(f) * 0.08) * 9.0, 0.0)
		_drag(1, Vector2(700 + rel.x * f * 0.1, 200), rel)
	# finger 2: firing from the shoot button
	if f == 40:
		var b: Button = game.hud.shoot_btn
		_touch(2, b.get_global_transform_with_canvas() * (b.size * 0.5), true)
	if f == 110:
		var b2: Button = game.hud.shoot_btn
		_touch(2, b2.get_global_transform_with_canvas() * (b2.size * 0.5), false)
	# one special pulse, through the same touch flag the button sets
	if f == 100:
		game.local.touch_special = true
	if f == 102:
		game.local.touch_special = false
	if f >= 20 and f < 160:
		var img := root.get_texture().get_image()
		img.save_png(out_dir.path_join("f_%04d.png" % saved))
		saved += 1
	if f == 160:
		print("VIDEO frames=", saved, " -> ", out_dir)
		quit(0)
		return true
	return false
