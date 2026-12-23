extends SceneTree
## Renders the real main scene: lobby, then a live 3v3 match moment.
var _game: Node
var _frame := 0
var _out := "/tmp"

func _init() -> void:
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--out="):
			_out = a.trim_prefix("--out=")
	# the main scene is loaded on the first frame, after the autoloads exist


func _save(name: String) -> void:
	var img := get_root().get_texture().get_image()
	var path := _out.path_join(name)
	print("CAPTURE ", path, " err=", img.save_png(path), " size=", img.get_size())

func _process(_delta: float) -> bool:
	_frame += 1
	if _frame == 1:
		_game = (load("res://view/main.tscn") as PackedScene).instantiate()
		get_root().add_child(_game)
		return false
	if _frame == 20:
		_save("after-09-lobby.png")
		_game.start_match()
	elif _frame == 110:
		_save("after-10-match.png")
		print("PERF draw_calls=", Performance.get_monitor(Performance.RENDER_TOTAL_DRAW_CALLS_IN_FRAME),
			" objects=", Performance.get_monitor(Performance.RENDER_TOTAL_OBJECTS_IN_FRAME),
			" primitives=", Performance.get_monitor(Performance.RENDER_TOTAL_PRIMITIVES_IN_FRAME),
			" fps=", Engine.get_frames_per_second())
		print("MATCH playing=", _game.playing, " scores=",
			_game.world.team_scores(), " projectiles=",
			_game.world.projectiles.size())
		return true
	return false
