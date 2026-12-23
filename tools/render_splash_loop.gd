extends SceneTree
## Renders one full splash loop as a PNG sequence, driven by the engine's own
## phase function (no video file, no wall clock). Frame N == frame 0 by
## construction, because phase 1.0 is the same state as phase 0.0.

var game: Node
var splash: UIScreen
var frames := 90           # 3.0 s at 30 fps
var i := 0
var out_dir := "/tmp/loop"
var started := false
var wait := 0
var warm := 0


func _initialize() -> void:
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--out="):
			out_dir = a.trim_prefix("--out=")
	DirAccess.make_dir_recursive_absolute(out_dir)
	game = (load("res://view/main.tscn") as PackedScene).instantiate()
	root.add_child(game)


func _process(_d: float) -> bool:
	wait += 1
	if wait < 3:
		return false
	if not started:
		started = true
		game.ui.visible = true
		game.set_3d_visible(false)
		splash = game.ui.go("splash", {}, false)
		splash.manual_phase = true
		splash.auto_advance = false
		splash.loop_forever = true
		splash.set_phase(0.0)
		warm = 0
		return false
	if warm < 3:
		warm += 1
		return false
	# one frame per call, phase stepped explicitly
	if i > frames:
		print("LOOP DONE frames=", frames + 1, " dir=", out_dir)
		quit(0)
		return true
	splash.set_phase(float(i) / float(frames))
	var img := root.get_texture().get_image()
	img.save_png(out_dir.path_join("frame_%04d.png" % i))
	i += 1
	return false
