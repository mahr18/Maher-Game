extends SceneTree
var game: Node
var f := 0
func _initialize() -> void:
	game = (load("res://view/main.tscn") as PackedScene).instantiate()
	root.add_child(game)
func _process(_d: float) -> bool:
	f += 1
	if f == 6:
		print("viewport size ", root.get_visible_rect().size)
		print("ui size ", game.ui.size, " current ", game.ui.current_name)
		var s = game.ui.current
		if s:
			print("screen size ", s.size, " children ", s.get_child_count())
			for c in s.get_children():
				print("   ", c.get_class(), " ", c.size, " ", c.name)
		quit(0)
	return false
