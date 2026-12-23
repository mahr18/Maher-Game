extends SceneTree
var f := 0
var t: TextureRect
func _initialize() -> void:
	var c := Control.new()
	c.size = Vector2(1600, 900)
	root.add_child(c)
	t = TextureRect.new()
	t.texture = load("res://assets/ui/logo.png")
	t.custom_minimum_size = Vector2(600, 388)
	t.size = Vector2(600, 388)
	t.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	t.stretch_mode = TextureRect.STRETCH_SCALE
	c.add_child(t)
func _process(_d: float) -> bool:
	f += 1
	if f == 4:
		print("size=", t.size, " min=", t.custom_minimum_size, " tex=", t.texture.get_size())
		quit(0)
	return false
