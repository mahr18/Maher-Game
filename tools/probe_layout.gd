extends SceneTree
var game: Node
var step := 0
func _initialize() -> void:
	game = (load("res://view/main.tscn") as PackedScene).instantiate()
	root.add_child(game)
func _process(_d: float) -> bool:
	step += 1
	if step == 12:
		var r = game.ui
		print("LAYOUT viewport=", root.get_visible_rect().size, " stage_scale=", r.stage.scale, " stage_pos=", r.stage.position)
		quit(0)
		return true
	return false
