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
		game.ui.go("settings", {}, false)
	if f == 20:
		var s = game.ui.current
		for b in s._all_buttons(s):
			if b.text == "الجرافيكس":
				print("meta=", b.has_meta("guard_off"), " conns=", b.pressed.get_connections().size())
				b.pressed.emit()
	if f == 30:
		var s = game.ui.current
		print("toast=", s._toast != null)
		quit(0)
	return false
