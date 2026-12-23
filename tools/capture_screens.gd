extends SceneTree
## Captures every screen from the running build at 1600x900.
## Run: xvfb-run godot --path . -s res://tools/capture_screens.gd -- --out=/tmp/shots

var game: Node
var out_dir := "/tmp/shots"
var plan: Array = []
var index := 0
var frame := 0
var settle := 0
var captured: Array = []
var pause_pending := false


func _initialize() -> void:
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--out="):
			out_dir = a.trim_prefix("--out=")
		if a.begins_with("--only="):
			for n in a.trim_prefix("--only=").split(","):
				only.append(n.strip_edges())
	DirAccess.make_dir_recursive_absolute(out_dir)
	plan = [
		["01-splash", "splash", {}, 0],
		["02-login", "login", {}, 0],
		["03-lobby", "lobby", {}, 0],
		["04-character-select", "character", {}, 0],
		["05-mode", "mode", {}, 0],
		["06-map", "map", {}, 0],
		["07-room", "room", {}, 0],
		["08-search", "search", {}, 0],
		["09-weapons", "weapons", {}, 0],
		["10-inventory", "inventory", {}, 0],
		["11-shop", "shop", {}, 0],
		["12-pass", "pass", {}, 0],
		["13-missions", "missions", {}, 0],
		["14-events", "events", {}, 0],
		["15-notifications", "notifications", {}, 0],
		["16-friends", "friends", {}, 0],
		["17-clan", "clan", {}, 0],
		["18-leaderboard", "leaderboard", {}, 0],
		["19-profile", "profile", {}, 0],
		["20-settings", "settings", {}, 0],
		["21-howto", "howto", {}, 0],
		["22-chest", "chest", {}, 0],
		["23-victory", "result", {"won": true, "score": [15, 9]}, 0],
		["24-defeat", "result", {"won": false, "score": [9, 15]}, 0],
		["25-hud", "MATCH", {}, 0],
		["26-pause", "MATCH_PAUSE", {}, 0],
	]
	game = (load("res://view/main.tscn") as PackedScene).instantiate()
	root.add_child(game)
	if game.get("ui") != null:
		game.ui.visible = false  # start hidden until the first screen is set


var only: Array = []


func _process(_d: float) -> bool:
	frame += 1
	if frame < 4:
		return false
	if settle > 0:
		settle -= 1
		if settle == 0:
			_save()
			if pause_pending:
				pause_pending = false
				_setup()
				return false
			index += 1
			_setup()
		return false
	_setup()
	return false


func _setup() -> void:
	if index >= plan.size():
		print("CAPTURED ", captured.size(), " -> ", out_dir)
		quit(0)
		return
	var step: Array = plan[index]
	if only.size() > 0 and not only.has(String(step[0])):
		index += 1
		_setup()
		return
	var name: String = step[0]
	var screen: String = step[1]
	game.ui.visible = true
	if screen == "MATCH":
		game.player_team = 0
		game.pending_team_size = 4
		game.start_match({"team": 0, "size": 4})
		settle = 26
		return
	if screen == "MATCH_PAUSE":
		if not game.playing:
			game.player_team = 0
			game.pending_team_size = 4
			game.start_match({"team": 0, "size": 4})
			settle = 26
			pause_pending = true
			return
		game.set_paused(true)
		game.ui.go("pause", {}, false)
		game.ui.stack.clear()
		settle = 4
		return
	# leaving a match state if needed
	if game.playing:
		game.leave_match()
	game.set_3d_visible(false)
	game.ui.go(screen, step[2], false)
	game.ui.stack.clear()
	# let the search screen fill its slots so the shot shows the real state
	if screen == "search":
		var s = game.ui.current
		if s != null:
			s.filled = {"fly": 4, "mosq": 4}
			s._refresh_slots()
			s.t = 1.0
			s.timer_label.text = "00:12"
	settle = 3


func _save() -> void:
	var img := root.get_texture().get_image()
	var name: String = plan[index][0]
	var path := out_dir.path_join(name + ".png")
	var err := img.save_png(path)
	print("SHOT ", path, " ", img.get_size(), " err=", err)
	captured.append(name)
