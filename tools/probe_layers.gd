extends SceneTree
var game: Node
var f := 0
func _initialize() -> void:
	game = (load("res://view/main.tscn") as PackedScene).instantiate()
	root.add_child(game)
func _process(_d: float) -> bool:
	f += 1
	if f == 8:
		game.player_team = 0
		game.pending_team_size = 4
		game.start_match({"team": 0, "size": 4})
	if f == 25:
		print("LAYERS camera.cull_mask=", game.camera.cull_mask, " camera.layers=", game.camera.layers)
		print("LAYERS camera parent=", game.camera.get_parent().name, " viewport=", game.camera.get_viewport().name, " is_root_viewport=", game.camera.get_viewport() == root)
		var room := game.get_node_or_null("Room")
		print("LAYERS room=", room, " room.layers=", (room as Node3D).layers if room is VisualInstance3D else "n/a")
		for c in game.get_children():
			if c is VisualInstance3D:
				print("LAYERS child=", c.name, " layers=", (c as VisualInstance3D).layers, " viewport=", (c as Node).get_viewport().name)
		quit(0)
		return true
	return false
