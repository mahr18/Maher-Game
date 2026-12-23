extends SceneTree
## One in-match frame at full size, for judging the characters in the real scene.
## Run: xvfb-run godot --path . --rendering-driver opengl3 -s res://tools/shot_match.gd -- --out=/tmp/match.png
var game: Node
var out := "/tmp/match.png"
var frame := 0
var started := false

func _initialize() -> void:
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--out="):
			out = a.trim_prefix("--out=")
	game = (load("res://view/main.tscn") as PackedScene).instantiate()
	root.add_child(game)

func _process(_d: float) -> bool:
	frame += 1
	if not started and frame > 6:
		game.player_team = 0
		game.pending_team_size = 4
		game.start_match({"team": 0, "size": 4})
		started = true
		return false
	if started and frame > 40:
		var img := root.get_texture().get_image()
		print("SHOT ", out, " ", img.get_size(), " err=", img.save_png(out))
		quit(0)
		return true
	return false
