extends SceneTree
## Does a synthetic real-mouse click actually reach the segment/tab buttons?
var game: Node
var phase := 0
var wait := 0
var scr := ""
var before_idx := -1
var target: Button

func _initialize() -> void:
	game = (load("res://view/main.tscn") as PackedScene).instantiate()
	root.add_child(game)

func _click(b: BaseButton) -> void:
	var p: Vector2 = b.get_global_transform_with_canvas() * (b.size * 0.5)
	for pressed in [true, false]:
		var ev := InputEventMouseButton.new()
		ev.button_index = MOUSE_BUTTON_LEFT
		ev.pressed = pressed
		ev.position = p
		ev.global_position = p
		root.push_input(ev, true)

func _read_idx() -> int:
	var cur = game.ui.current
	if cur == null:
		return -999
	if "tab" in cur:
		return int(cur.tab)
	return -1

func _process(_d: float) -> bool:
	if phase == 0:
		game.set_3d_visible(false)
		game.ui.visible = true
		game.ui.go("shop", {}, false)
		phase = 1
		wait = 10
		return false
	if phase == 1:
		wait -= 1
		if wait > 0:
			return false
		var cur = game.ui.current
		var tb: Array = cur.tab_buttons
		print("tab_buttons=", tb.size(), " initial tab=", _read_idx())
		target = tb[2]
		print("target text=", target.text, " rect=", target.get_global_rect(), " visible=", target.is_visible_in_tree(), " mouse_filter=", target.mouse_filter)
		before_idx = _read_idx()
		_click(target)
		phase = 2
		wait = 10
		return false
	if phase == 2:
		wait -= 1
		if wait > 0:
			return false
		print("PROBE after click: tab=", _read_idx(), " (was ", before_idx, ")")
		phase = 3
		return false
	if phase == 3:
		quit(0)
		return true
	return false
