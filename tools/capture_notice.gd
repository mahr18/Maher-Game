extends SceneTree
## Captures a screen with the under-development notice visible, to prove the
## press guard actually shows it. Run under xvfb like capture_screens.gd.
var game: Node
var out := "/tmp/notice.png"
var f := 0
func _initialize() -> void:
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--out="):
			out = a.trim_prefix("--out=")
	game = (load("res://view/main.tscn") as PackedScene).instantiate()
	root.add_child(game)
func _process(_d: float) -> bool:
	f += 1
	if f == 6:
		game.ui.visible = true
		game.set_3d_visible(false)
		game.ui.go("shop", {}, false)
		game.ui.stack.clear()
	if f == 20:
		var s = game.ui.current
		for b in s._all_buttons(s):
			if b.text == "قيد التطوير":
				b.pressed.emit()
				break
	if f == 34:
		var img := root.get_texture().get_image()
		print("SHOT ", out, " err=", img.save_png(out))
		quit(0)
	return false
