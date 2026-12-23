extends SceneTree
## One frame of the push pulse, for visual checking.
var game: Node
var out := "/tmp/special.png"
var f := 0
func _initialize() -> void:
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--out="):
			out = a.trim_prefix("--out=")
	game = (load("res://view/main.tscn") as PackedScene).instantiate()
	root.add_child(game)
func _process(_d: float) -> bool:
	f += 1
	if f == 8:
		game.player_team = 0
		game.pending_team_size = 4
		game.start_match({"team": 0, "size": 4})
	if f == 30:
		game.local.touch_special = true
	if f == 32:
		game.local.touch_special = false
	if f == 40:
		var img := root.get_texture().get_image()
		print("SHOT ", out, " ", img.get_size(), " err=", img.save_png(out))
		quit(0)
		return true
	return false
