extends SceneTree
## Real mouse click-through: dispatches left-button press+release at the centre
## of every button on the busiest screens and records what the click did.
## Run: godot --headless --path . -s tools/click_test.gd -- --out=/tmp/click.tsv

var game: Node
var out := "/tmp/click.tsv"
var lines: Array = []
var screens := ["friends", "lobby", "shop", "inventory", "room", "settings", "weapons", "notifications"]
var si := 0
var ci := 0
var phase := 0
var wait := 0
var controls: Array = []
var before := {}
var pending := ""

func _initialize() -> void:
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--out="):
			out = a.trim_prefix("--out=")
	game = (load("res://view/main.tscn") as PackedScene).instantiate()
	root.add_child(game)


func _sig(n: Node) -> String:
	var parts: PackedStringArray = []
	var stack: Array = [n]
	while stack.size() > 0:
		var cur: Node = stack.pop_back()
		if cur is Label:
			parts.append("L" + (cur as Label).text + str((cur as Control).get_global_rect().position))
		elif cur is Panel:
			parts.append("P" + str((cur as Control).get_global_rect().position))
		if cur is BaseButton:
			var bb := cur as BaseButton
			var sb := bb.get_theme_stylebox("normal")
			var bg := ""
			if sb is StyleBoxFlat:
				bg = str((sb as StyleBoxFlat).bg_color)
			parts.append("B" + bb.text + str(bb.button_pressed) + str(bb.get_global_rect().position)
				+ str(bb.modulate) + bg)
		for c in cur.get_children():
			stack.append(c)
	return "|".join(parts)


func _buttons(n: Node) -> Array:
	var acc: Array = []
	var stack: Array = [n]
	while stack.size() > 0:
		var cur: Node = stack.pop_back()
		if cur is BaseButton and not (cur as BaseButton).disabled:
			acc.append(cur)
		for c in cur.get_children():
			stack.append(c)
	return acc


func _click(b: BaseButton) -> void:
	var p: Vector2 = b.get_global_transform_with_canvas() * (b.size * 0.5)
	for pressed in [true, false]:
		var ev := InputEventMouseButton.new()
		ev.button_index = MOUSE_BUTTON_LEFT
		ev.pressed = pressed
		ev.position = p
		ev.global_position = p
		root.push_input(ev, true)


func _process(_d: float) -> bool:
	if si >= screens.size():
		var f := FileAccess.open(out, FileAccess.WRITE)
		f.store_string("\n".join(lines))
		f.close()
		print("CLICK DONE rows=", lines.size())
		quit(0)
		return false
	var scr: String = screens[si]
	if phase == 0:
		if game.playing:
			game.leave_match()
		game.set_3d_visible(false)
		game.ui.visible = true
		game.ui.go(scr, {}, false)
		game.ui.stack.clear()
		phase = 1
		wait = 8
		return false
	if phase == 1:
		wait -= 1
		if wait > 0:
			return false
		controls = _buttons(game.ui.current)
		ci = 0
		phase = 2
		return false
	if phase == 2:
		if ci >= controls.size():
			si += 1
			phase = 0
			return false
		if game.playing:
			game.leave_match()
		game.ui.go(scr, {}, false)
		game.ui.stack.clear()
		phase = 3
		wait = 8
		return false
	if phase == 3:
		wait -= 1
		if wait > 0:
			return false
		var bs := _buttons(game.ui.current)
		if ci >= bs.size():
			si += 1
			phase = 0
			return false
		var b: BaseButton = bs[ci]
		pending = (b.text if b.text.strip_edges() != "" else "icon")
		var cur0 = game.ui.current
		if cur0 != null and cur0._toast != null:
			cur0._toast.queue_free()
			cur0._toast = null
		before = {"sig": _sig(game.ui.current), "screen": String(game.ui.current_name)}
		_click(b)
		phase = 4
		wait = 10
		return false
	if phase == 4:
		wait -= 1
		if wait > 0:
			return false
		var cur = game.ui.current
		var res := "silent"
		if cur != null and cur._toast != null:
			res = "notice"
		if String(game.ui.current_name) != String(before["screen"]):
			res = "nav:" + String(game.ui.current_name)
		elif res == "silent" and _sig(cur) != String(before["sig"]):
			res = "state"
		lines.append(scr + "\t" + str(ci) + "\t" + pending + "\t" + res)
		ci += 1
		phase = 2
		return false
	return false
