class_name PassScreen
extends UIScreen
## Battle pass (art book #21): season header, free and premium rows of tiers,
## the XP bar and the buy-tier button. Local shell: the season has no server.

func _build() -> void:
	make_backdrop("res://assets/ui/bg_bedroom.png", Color(0.20, 0.30, 0.85, 0.45))
	make_header("باتل باس", "lobby", true)

	var head := Panel.new()
	head.position = Vector2(60, 110)
	head.size = Vector2(1480, 92)
	head.add_theme_stylebox_override("panel", UIT.panel_style(1, 0.92))
	head.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(head)
	var t := UIW.title("الموسم الأول", 32)
	t.position = Vector2(24, 12)
	t.size = Vector2(400, 44)
	head.add_child(t)
	var left := UIW.lbl("باقي 18 يوم", UIT.BODY, UIT.GREY, HORIZONTAL_ALIGNMENT_RIGHT)
	left.position = Vector2(1000, 20)
	left.size = Vector2(240, 26)
	head.add_child(left)
	var up := UIW.btn("ترقية للمميز", "gold", Vector2(230, 54), 20, func() -> void: _not_built())
	up.position = Vector2(1230, 18)
	head.add_child(up)

	# two reward rows
	var row_names := ["مجاني", "مميز"]
	for r in 2:
		var row := Panel.new()
		row.position = Vector2(60, 220 + r * 210)
		row.size = Vector2(1480, 190)
		row.add_theme_stylebox_override("panel",
			UIT.panel_style(0 if r == 0 else 1, 0.86))
		row.mouse_filter = Control.MOUSE_FILTER_IGNORE
		add_child(row)
		var rl := UIW.lbl(row_names[r], UIT.LABEL, UIT.GOLD if r == 0 else Color(0.8, 0.65, 1.0),
			HORIZONTAL_ALIGNMENT_LEFT, true)
		rl.position = Vector2(20, 14)
		rl.size = Vector2(120, 30)
		row.add_child(rl)
		for i in 6:
			var slot := Panel.new()
			slot.position = Vector2(140 + i * 220, 24)
			slot.size = Vector2(190, 142)
			var current: bool = i == 2
			slot.add_theme_stylebox_override("panel",
				UIT.box(Color(0.06, 0.10, 0.24, 0.95), 16, 3,
					UIT.GOLD if current else Color(0.3, 0.4, 0.8, 0.5)))
			slot.mouse_filter = Control.MOUSE_FILTER_IGNORE
			row.add_child(slot)
			var tier := UIW.lbl("المرحلة " + str(i + 1), UIT.TINY, UIT.GREY, HORIZONTAL_ALIGNMENT_CENTER)
			tier.position = Vector2(0, 8)
			tier.size = Vector2(190, 20)
			slot.add_child(tier)
			var g := UIW.glyph("coin" if i % 3 == 0 else ("gem" if i % 3 == 1 else "crown"),
				46, UIT.GOLD)
			g.position = Vector2(72, 40)
			slot.add_child(g)
			var val := UIW.lbl(["+500", "+20", "تاج", "+300", "+10", "أجنحة"][i], UIT.SMALL,
				UIT.WHITE, HORIZONTAL_ALIGNMENT_CENTER, true)
			val.position = Vector2(0, 100)
			val.size = Vector2(190, 24)
			slot.add_child(val)
			if i < 2:
				var chk := UIW.check_badge(30.0)
				chk.position = Vector2(154, 6)
				slot.add_child(chk)
			elif i > 2:
				var lk := UIW.lock_badge(34.0)
				lk.position = Vector2(150, 6)
				slot.add_child(lk)

	# XP bar
	var xp := Panel.new()
	xp.position = Vector2(60, 650)
	xp.size = Vector2(1480, 90)
	xp.add_theme_stylebox_override("panel", UIT.panel_style(-1, 0.9))
	xp.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(xp)
	var xl := UIW.lbl("المرحلة القادمة", UIT.BODY, UIT.WHITE, HORIZONTAL_ALIGNMENT_RIGHT, true)
	xl.position = Vector2(24, 14)
	xl.size = Vector2(400, 26)
	xp.add_child(xl)
	var bar := UIW.bar(450, 1000, UIT.GOLD, 1200, 22)
	bar.position = Vector2(24, 52)
	xp.add_child(bar)
	var xv := UIW.lbl("450 / 1000", UIT.SMALL, UIT.GOLD, HORIZONTAL_ALIGNMENT_LEFT, true)
	xv.position = Vector2(1250, 46)
	xv.size = Vector2(200, 26)
	xp.add_child(xv)

	var buy := UIW.btn("شراء مرحلة", "panel", Vector2(260, 62), 22, func() -> void: _not_built())
	buy.position = Vector2((1600 - 260) * 0.5, 764)
	add_child(buy)
	var note := UIW.lbl("الموسم قيد التطوير — لا مشتريات ولا جوائز فعلية", UIT.SMALL,
		Color(1, 0.85, 0.55), HORIZONTAL_ALIGNMENT_CENTER)
	note.position = Vector2(400, 838)
	note.size = Vector2(800, 24)
	note.name = "Note"
	add_child(note)


func _not_built() -> void:
	dev_notice("")


