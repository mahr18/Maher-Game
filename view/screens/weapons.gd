class_name WeaponsScreen
extends UIScreen
## Weapons (art book #8): the fly holding the bubble launcher on the left,
## bubble cards only on the right. One weapon is built; the rest are labelled.

var equipped := 0


func _build() -> void:
	make_backdrop("res://assets/ui/bg_bedroom.png", Color(0.14, 0.34, 0.85, 0.45))
	make_header("الأسلحة", "lobby")

	# left: the fly holding the launcher
	var lp := Panel.new()
	lp.position = Vector2(60, 120)
	lp.size = Vector2(480, 620)
	lp.add_theme_stylebox_override("panel", UIT.panel_style(0, 0.9))
	lp.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(lp)
	var fly := UIW.tex("res://assets/ui/chars/fly_hero.png", Vector2(400, 400))
	fly.position = Vector2(40, 60)
	lp.add_child(fly)
	var wp := UIW.tex("res://assets/ui/weapon_bubble_blaster.png", Vector2(120, 120))
	wp.position = Vector2(300, 250)
	wp.size = Vector2(150, 150)
	lp.add_child(wp)
	var name_plate := Panel.new()
	name_plate.position = Vector2(40, 470)
	name_plate.size = Vector2(400, 60)
	name_plate.add_theme_stylebox_override("panel",
		UIT.box(UIT.TEAL_DEEP, 16, 3, UIT.TEAL))
	name_plate.mouse_filter = Control.MOUSE_FILTER_IGNORE
	lp.add_child(name_plate)
	var nl := UIW.title("قاذف الفقاعات", 28)
	nl.position = Vector2(0, 10)
	nl.size = Vector2(400, 40)
	name_plate.add_child(nl)
	var eq := Panel.new()
	eq.position = Vector2(120, 546)
	eq.size = Vector2(240, 44)
	eq.add_theme_stylebox_override("panel", UIT.box(UIT.GREEN, 14, 2, Color(1, 1, 1, 0.6)))
	eq.mouse_filter = Control.MOUSE_FILTER_IGNORE
	lp.add_child(eq)
	var eql := UIW.lbl("مجهّز", UIT.BODY, UIT.INK, HORIZONTAL_ALIGNMENT_CENTER, true)
	eql.position = Vector2(0, 8)
	eql.size = Vector2(240, 28)
	eq.add_child(eql)

	# right: six weapon cards
	var x := 580.0
	var y := 120.0
	for i in SampleData.WEAPONS.size():
		var w: Dictionary = SampleData.WEAPONS[i]
		var card := Panel.new()
		card.position = Vector2(x, y)
		card.size = Vector2(300, 300)
		card.add_theme_stylebox_override("panel", UIT.card_style(0 if i % 2 == 0 else 1, true))
		card.mouse_filter = Control.MOUSE_FILTER_IGNORE
		add_child(card)
		var icon := UIW.tex("res://assets/ui/weapon_bubble_blaster.png", Vector2(120, 120))
		icon.position = Vector2(75, 18)
		icon.size = Vector2(150, 150)
		if i > 0:
			icon.modulate = Color(0.7, 0.7, 0.85, 0.75)
		card.add_child(icon)
		var nm := UIW.lbl(String(w["name"]), UIT.BODY, UIT.WHITE, HORIZONTAL_ALIGNMENT_CENTER, true)
		nm.position = Vector2(0, 176)
		nm.size = Vector2(300, 28)
		card.add_child(nm)
		var stars := UIW.star_row(5, 16, int(w["level"]))
		stars.position = Vector2((300 - 5 * 16 * 1.1) * 0.5, 208)
		card.add_child(stars)
		var lvl := UIW.lbl("المستوى " + str(w["level"]), UIT.TINY, UIT.GREY, HORIZONTAL_ALIGNMENT_CENTER)
		lvl.position = Vector2(0, 232)
		lvl.size = Vector2(300, 20)
		card.add_child(lvl)
		var label := "مجهّز" if i == 0 else ("قريباً" if bool(w["locked"]) else "قيد التطوير")
		var b := UIW.btn(label, "state" if i == 0 else "panel", Vector2(240, 44), 18,
			func() -> void: _not_built())
		b.position = Vector2(30, 252)
		card.add_child(b)
		x += 320.0
		if i % 3 == 2:
			x = 580.0
			y += 320.0

	# upgrade strip
	var up := Panel.new()
	up.position = Vector2(580, 760)
	up.size = Vector2(940, 90)
	up.add_theme_stylebox_override("panel", UIT.panel_style(-1, 0.9))
	up.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(up)
	var ubtn := UIW.btn("تطوير — 250", "gold", Vector2(300, 62), 24, func() -> void: _not_built())
	ubtn.position = Vector2(24, 14)
	up.add_child(ubtn)
	var note := UIW.lbl("التطوير قيد التطوير: لا تُخصم عملات", UIT.SMALL,
		Color(1, 0.85, 0.55), HORIZONTAL_ALIGNMENT_RIGHT)
	note.position = Vector2(360, 30)
	note.size = Vector2(556, 26)
	up.add_child(note)


func _not_built() -> void:
	dev_notice("")


