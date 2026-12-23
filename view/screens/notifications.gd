class_name NotificationsScreen
extends UIScreen
## Notifications (art book #24): the ordered list with an action beside each
## row. Every action needs a server, so each one says it is not built.

var note: Label


func _build() -> void:
	make_backdrop("res://assets/ui/bg_bedroom.png", Color(0.14, 0.34, 0.85, 0.45))
	make_header("الإشعارات", "lobby")

	var mark := UIW.btn("تحديد الكل كمقروء", "panel", Vector2(280, 52), 18, func() -> void: _not_built())
	mark.position = Vector2(40, 108)
	add_child(mark)

	var y := 172.0
	for i in SampleData.NOTIFICATIONS.size():
		var n: Dictionary = SampleData.NOTIFICATIONS[i]
		var row := Panel.new()
		row.position = Vector2(40, y)
		row.size = Vector2(1520, 104)
		row.add_theme_stylebox_override("panel",
			UIT.panel_style(0 if i % 2 == 0 else 1, 0.9))
		row.mouse_filter = Control.MOUSE_FILTER_IGNORE
		add_child(row)
		var av := UIW.avatar("res://assets/ui/chars/avatar_" +
			("fly" if i % 2 == 0 else "mosq") + ".png", 60)
		av.position = Vector2(18, 22)
		row.add_child(av)
		var dot := Panel.new()
		dot.position = Vector2(1500, 16)
		dot.size = Vector2(12, 12)
		dot.add_theme_stylebox_override("panel", UIT.box(UIT.RED, 6))
		dot.mouse_filter = Control.MOUSE_FILTER_IGNORE
		row.add_child(dot)
		var g := UIW.glyph(String(n["kind"]), 34, UIT.GOLD)
		g.position = Vector2(1400, 34)
		row.add_child(g)
		var t := UIW.lbl(String(n["title"]), UIT.LABEL, UIT.WHITE, HORIZONTAL_ALIGNMENT_RIGHT, true)
		t.position = Vector2(800, 20)
		t.size = Vector2(560, 30)
		row.add_child(t)
		var who := UIW.lbl(String(n["who"]), UIT.BODY, UIT.GREY, HORIZONTAL_ALIGNMENT_RIGHT)
		who.position = Vector2(800, 56)
		who.size = Vector2(560, 26)
		row.add_child(who)
		var b := UIW.btn(String(n["action"]), "state", Vector2(170, 56), 20,
			func() -> void: _not_built())
		b.position = Vector2(100, 24)
		row.add_child(b)
		y += 118.0

	note = UIW.lbl("إشعارات تجريبية — لا يوجد خادم يرسلها", UIT.SMALL,
		Color(1, 0.85, 0.55), HORIZONTAL_ALIGNMENT_CENTER)
	note.position = Vector2(400, 806)
	note.size = Vector2(800, 24)
	add_child(note)


func _not_built() -> void:
	dev_notice("")


