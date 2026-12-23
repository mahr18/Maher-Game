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
	if f == 14:
		var s = game.ui.current
		var bs: Array = s._all_buttons(s)
		print("buttons=", bs.size())
		var c0 = 0
		for b in bs:
			c0 += b.pressed.get_connections().size()
		print("total connections=", c0)
		print("first button conns=", bs[0].pressed.get_connections().size(), " text=", bs[0].text)
		print("guard busy var exists=", s._guard_busy)
		var target = bs[3]
		print("pressing ", target.text)
		target.pressed.emit()
	if f == 22:
		var s = game.ui.current
		print("toast exists=", s._toast != null)
		quit(0)
	return false
