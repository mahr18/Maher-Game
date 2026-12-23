extends SceneTree
var game
var f := 0
func _initialize() -> void:
	game = (load("res://view/main.tscn") as PackedScene).instantiate()
	root.add_child(game)
func _process(_d: float) -> bool:
	f += 1
	if f == 5:
		game.ui.visible = true
		game.player_team = 0
		game.pending_team_size = 4
		game.start_match({"team": 0, "size": 4})
	if f == 75:
		var cam = game.camera
		print("CAM ", cam.global_position, " playing=", game.playing, " ui=", game.ui.visible)
		var vis := 0
		var tot := 0
		var stack := [game]
		while stack.size() > 0:
			var n = stack.pop_back()
			if n is MeshInstance3D:
				tot += 1
				if n.is_visible_in_tree(): vis += 1
			for c in n.get_children(): stack.append(c)
		print("MESH total=", tot, " visible=", vis)
		var img := root.get_texture().get_image()
		img.save_png("/tmp/probe_match.png")
		print("SAVED ", img.get_size())
		quit(0)
	return false
