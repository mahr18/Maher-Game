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
	if f == 30:
		var me = game.world.entities[game.player_id]
		print("SPACE sim_player=", me.pos, " camera=", game.camera.global_position)
		for c in game.get_children():
			if c is Node3D and c.name.to_lower().contains("room") or (c is Node3D and c.scale != Vector3.ONE):
				print("SPACE node=", c.name, " scale=", (c as Node3D).scale, " pos=", (c as Node3D).global_position)
		quit(0)
		return true
	return false
