extends SceneTree
var game: Node
var f := 0
func _initialize() -> void:
	game = (load("res://view/main.tscn") as PackedScene).instantiate()
	root.add_child(game)
func _process(_d: float) -> bool:
	f += 1
	if f == 6:
		game.ui.visible = true
		game.ui.go("shop", {}, false)
	if f == 16:
		var s = game.ui.current
		var target = null
		for b in s._all_buttons(s):
			if b.text == "قيد التطوير":
				target = b
				break
		print("found=", target != null)
		var n0: int = s._all_nodes(s).size()
		print("nodes before=", n0, " conns=", target.pressed.get_connections().size())
		target.pressed.emit()
		print("after press nodes=", s._all_nodes(s).size())
	if f == 30:
		var s = game.ui.current
		print("nodes now=", s._all_nodes(s).size(), " toast=", s._toast != null)
		quit(0)
	return false
