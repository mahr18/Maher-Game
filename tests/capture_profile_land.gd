extends SceneTree
## Phone-aspect capture of the first screens, for the Android bug report.
var _game: Node
var _frame := 0
var _out := "/tmp"

func _init() -> void:
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--out="):
			_out = a.trim_prefix("--out=")

func _save(name: String) -> void:
	var img := get_root().get_texture().get_image()
	var path: String = _out.path_join(name)
	print("CAPTURE ", path, " err=", img.save_png(path), " size=", img.get_size())

func _process(_delta: float) -> bool:
	_frame += 1
	if _frame == 1:
		_game = (load("res://view/main.tscn") as PackedScene).instantiate()
		get_root().add_child(_game)
		return false
	if _frame == 3:
		_game.ui.go("profile")
	if _frame == 45:
		_save("phone-06-profile-landscape.png")
		print("LOCALE=", OS.get_locale(), " locale_lang=", OS.get_locale_language(),
			" root_size=", get_root().size, " visible_rect=", get_root().get_visible_rect().size)
		var st = _game.ui.get("stage")
		if st != null:
			print("STAGE pos=", st.position, " scale=", st.scale, " size=", st.size,
				" global=", st.get_global_rect())
		if _game.ui.current != null:
			print("SCREEN ", _game.ui.current.screen_name, " pos=", _game.ui.current.position,
				" size=", _game.ui.current.size,
				" layout=", _game.ui.current.layout_direction,
				" global=", _game.ui.current.get_global_rect())
		for ch in _game.ui.current.get_children():
			if ch is Control:
				print("CHILD ", (ch as Control).name, " ", (ch as Control).get_class(),
					" pos=", (ch as Control).position, " size=", (ch as Control).size,
					" global=", (ch as Control).get_global_rect())
		var btn := 0
		var off := 0
		for n in _all(_game.ui):
			if n is BaseButton:
				btn += 1
				var r: Rect2 = (n as Control).get_global_rect()
				if r.position.x < 0 or r.position.x + r.size.x > get_root().get_visible_rect().size.x + 1:
					off += 1
					print("OFFSCREEN ", (n as Control).name, " rect=", r)
		print("BUTTONS=", btn, " offscreen=", off)
		return true
	return false

func _all(n: Node) -> Array:
	var acc: Array = []
	for c in n.get_children():
		acc.append(c)
		acc.append_array(_all(c))
	return acc
