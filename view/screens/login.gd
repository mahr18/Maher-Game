class_name LoginScreen
extends UIScreen
## Login (art book #5). Facebook / Google / Guest only: no password field.

var note: Panel


func _build() -> void:
	make_backdrop("res://assets/ui/bg_bedroom.png", Color(0.16, 0.38, 0.85, 0.45))
	backdrop.glow_at = Vector2(0.5, 0.30)

	var logo := UIW.tex("res://assets/ui/logo.png", Vector2(430, 278))
	logo.position = Vector2((1600 - 430) * 0.5, 4)
	add_child(logo)


	# centred login card
	var card := Panel.new()
	card.position = Vector2(600, 236)
	card.size = Vector2(400, 452)
	var cs := UIT.box(Color(0.04, 0.07, 0.19, 0.94), 26, 3, Color(0.35, 0.75, 1.0, 0.65))
	cs.shadow_color = Color(0, 0, 0, 0.6)
	cs.shadow_size = 18
	cs.shadow_offset = Vector2(0, 8)
	card.add_theme_stylebox_override("panel", cs)
	card.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(card)

	var t := UIW.title("تسجيل الدخول", 40)
	t.position = Vector2(0, 26)
	t.size = Vector2(400, 56)
	card.add_child(t)
	var rule := ColorRect.new()
	rule.color = Color(0.35, 0.75, 1.0, 0.5)
	rule.position = Vector2(110, 88)
	rule.size = Vector2(180, 3)
	card.add_child(rule)

	var fb := UIW.btn("المتابعة بفيسبوك", "panel", Vector2(340, 60), 24,
		func() -> void: _show_note("تسجيل فيسبوك قيد التطوير. العب كضيف الآن."))
	fb.position = Vector2(30, 112)
	var fbs := UIT.ghost_button_style("panel")
	fbs.bg_color = Color("1877F2")
	fbs.border_color = Color("5AA9FF")
	fb.add_theme_stylebox_override("normal", fbs)
	fb.add_theme_stylebox_override("hover", fbs)
	fb.add_theme_stylebox_override("pressed", fbs)
	card.add_child(fb)
	var fletter := UIW.lbl("f", 30, UIT.WHITE, HORIZONTAL_ALIGNMENT_CENTER, true)
	fletter.position = Vector2(16, 12)
	fletter.size = Vector2(30, 36)
	fb.add_child(fletter)

	var gg := UIW.btn("المتابعة بقوقل", "panel", Vector2(340, 60), 24,
		func() -> void: _show_note("تسجيل قوقل قيد التطوير. العب كضيف الآن."))
	gg.position = Vector2(30, 186)
	var ggs := UIT.ghost_button_style("panel")
	ggs.bg_color = Color("FFFFFF")
	ggs.border_color = Color("D0D6E4")
	gg.add_theme_stylebox_override("normal", ggs)
	gg.add_theme_stylebox_override("hover", ggs)
	gg.add_theme_stylebox_override("pressed", ggs)
	gg.add_theme_color_override("font_color", UIT.INK)
	gg.add_theme_color_override("font_hover_color", UIT.INK)
	gg.add_theme_color_override("font_outline_color", Color(1, 1, 1, 0))
	card.add_child(gg)
	var gletter := UIW.lbl("G", 26, Color("4285F4"), HORIZONTAL_ALIGNMENT_CENTER, true)
	gletter.position = Vector2(16, 14)
	gletter.size = Vector2(30, 34)
	gg.add_child(gletter)

	var or_row := UIW.hbox(10, BoxContainer.ALIGNMENT_CENTER)
	or_row.position = Vector2(30, 258)
	or_row.size = Vector2(340, 28)
	card.add_child(or_row)
	var l1 := ColorRect.new()
	l1.color = Color(1, 1, 1, 0.18)
	l1.custom_minimum_size = Vector2(120, 2)
	l1.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	or_row.add_child(l1)
	or_row.add_child(UIW.lbl("أو", UIT.LABEL, UIT.GREY, HORIZONTAL_ALIGNMENT_CENTER, true))
	var l2 := ColorRect.new()
	l2.color = Color(1, 1, 1, 0.18)
	l2.custom_minimum_size = Vector2(120, 2)
	l2.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	or_row.add_child(l2)

	var guest := UIW.btn("العب كضيف", "gold", Vector2(340, 66), 28,
		func() -> void: router.go("lobby"))
	guest.position = Vector2(30, 300)
	card.add_child(guest)
	var gl := UIW.glyph("user", 26, UIT.INK)
	gl.position = Vector2(26, 18)
	guest.add_child(gl)

	var dev := UIW.lbl("فيسبوك وقوقل: قيد التطوير", UIT.SMALL, Color(1, 0.85, 0.55),
		HORIZONTAL_ALIGNMENT_CENTER)
	dev.position = Vector2(0, 382)
	dev.size = Vector2(400, 24)
	card.add_child(dev)
	var terms := UIW.lbl("الشروط والخصوصية", UIT.SMALL, UIT.GREY, HORIZONTAL_ALIGNMENT_CENTER)
	terms.position = Vector2(0, 410)
	terms.size = Vector2(400, 24)
	card.add_child(terms)

	# bottom bar: server, version, globe, sound
	var server := Panel.new()
	server.position = Vector2(40, 800)
	server.size = Vector2(210, 46)
	server.add_theme_stylebox_override("panel",
		UIT.box(Color(0.03, 0.06, 0.16, 0.9), 23, 2, Color(0.3, 0.7, 0.9, 0.5)))
	server.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(server)
	var dot := Panel.new()
	dot.position = Vector2(16, 18)
	dot.size = Vector2(12, 12)
	dot.add_theme_stylebox_override("panel", UIT.box(UIT.GREEN, 6))
	dot.mouse_filter = Control.MOUSE_FILTER_IGNORE
	server.add_child(dot)
	var sl := UIW.lbl("الخادم: أوروبا", UIT.SMALL, UIT.WHITE, HORIZONTAL_ALIGNMENT_LEFT)
	sl.position = Vector2(38, 12)
	sl.size = Vector2(160, 24)
	server.add_child(sl)

	var globe := UIW.icon_button("globe", 52.0, func() -> void: _show_note("تغيير الخادم قيد التطوير."), "panel")
	globe.position = Vector2(1600 - 230, 796)
	add_child(globe)
	var snd := UIW.icon_button("sound", 52.0, func() -> void:
		AudioServer.set_bus_mute(0, not AudioServer.is_bus_mute(0)), "panel")
	snd.position = Vector2(1600 - 160, 796)
	add_child(snd)
	var ver := UIW.lbl("v0.6.0-playtest", UIT.SMALL, UIT.GREY, HORIZONTAL_ALIGNMENT_LEFT)
	ver.position = Vector2(1600 - 310, 810)
	ver.size = Vector2(80, 24)
	add_child(ver)

	# honest note panel (hidden until a button needs it)
	note = Panel.new()
	note.visible = false
	note.position = Vector2(560, 720)
	note.size = Vector2(480, 64)
	note.add_theme_stylebox_override("panel",
		UIT.box(Color(0.35, 0.10, 0.12, 0.95), 16, 2, UIT.RED))
	note.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(note)
	var nl := UIW.lbl("", UIT.SMALL, Color(1, 0.9, 0.9), HORIZONTAL_ALIGNMENT_CENTER)
	nl.name = "NoteLabel"
	nl.position = Vector2(12, 18)
	nl.size = Vector2(456, 28)
	note.add_child(nl)


func _show_note(text: String) -> void:
	note.visible = true
	(note.get_node("NoteLabel") as Label).text = text
