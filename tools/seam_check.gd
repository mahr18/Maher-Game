extends SceneTree
var game
var f := 0
var shots := []
func _initialize() -> void:
	game = (load("res://view/main.tscn") as PackedScene).instantiate()
	root.add_child(game)
func _process(_d: float) -> bool:
	f += 1
	if f == 4:
		game.ui.visible = true
		game.ui.go("splash", {}, false)
		var s = game.ui.current
		s.manual_phase = true
		s.apply_phase(0.0)
	if f == 6:
		root.get_texture().get_image().save_png("/tmp/seam_a.png")
		var s = game.ui.current
		s.apply_phase(0.999999)
	if f == 8:
		root.get_texture().get_image().save_png("/tmp/seam_b.png")
		var a := Image.load_from_file("/tmp/seam_a.png")
		var b := Image.load_from_file("/tmp/seam_b.png")
		var maxd := 0.0
		for y in range(0, a.get_height(), 3):
			for x in range(0, a.get_width(), 3):
				var ca := a.get_pixel(x, y)
				var cb := b.get_pixel(x, y)
				maxd = maxf(maxd, maxf(absf(ca.r - cb.r), maxf(absf(ca.g - cb.g), absf(ca.b - cb.b))))
		print("SEAM max channel diff phase0 vs phase1 = ", maxd)
		quit(0)
	return false
