class_name InventoryScreen
extends UIScreen
## Inventory / skins (art book #9): three tabs, a big preview of the same fly,
## six accessory cards, equip button. Accessories are not applied to the 3D
## model yet and the screen says so instead of pretending.

var tab := 0
var tab_buttons: Array = []
var grid: Control
var preview_tag: Label


func _build() -> void:
	make_backdrop("res://assets/ui/bg_bedroom.png", Color(0.14, 0.34, 0.85, 0.45))
	make_header("المخزون", "lobby", true)

	# tabs
	var names := ["السكنات", "الأسلحة", "العناصر"]
	# RTL: the first tab sits at the right end of the row and the row runs leftwards
	var x := 470.0 + 212.0 * 2
	for i in 3:
		var b := UIW.btn(names[i], "panel", Vector2(200, 54), 22,
			func() -> void: _set_tab(i))
		b.position = Vector2(x, 24)
		add_child(b)
		tab_buttons.append(b)
		x -= 212.0

	# preview panel
	var pp := Panel.new()
	pp.position = Vector2(60, 110)
	pp.size = Vector2(420, 640)
	pp.add_theme_stylebox_override("panel", UIT.panel_style(0, 0.9))
	pp.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(pp)
	var fly := UIW.tex("res://assets/ui/chars/fly_front.png", Vector2(380, 420))
	fly.position = Vector2(20, 60)
	pp.add_child(fly)
	var crown := UIW.tex("res://assets/ui/accessory_crown.png", Vector2(120, 120))
	crown.position = Vector2(150, 40)
	crown.size = Vector2(120, 120)
	crown.modulate = Color(1, 1, 1, 0.0)  # not applied to the model yet
	pp.add_child(crown)
	var name_plate := Panel.new()
	name_plate.position = Vector2(30, 500)
	name_plate.size = Vector2(360, 56)
	name_plate.add_theme_stylebox_override("panel",
		UIT.box(Color(0.05, 0.08, 0.2, 0.95), 16, 2, UIT.GOLD))
	name_plate.mouse_filter = Control.MOUSE_FILTER_IGNORE
	pp.add_child(name_plate)
	var nl := UIW.lbl("الذبابة", UIT.H3, UIT.WHITE, HORIZONTAL_ALIGNMENT_CENTER, true)
	nl.position = Vector2(0, 10)
	nl.size = Vector2(360, 34)
	name_plate.add_child(nl)
	preview_tag = UIW.lbl("بدون إكسسوار", UIT.SMALL, UIT.GREY, HORIZONTAL_ALIGNMENT_CENTER)
	preview_tag.position = Vector2(0, 570)
	preview_tag.size = Vector2(420, 24)
	pp.add_child(preview_tag)

	# grid of six skin cards
	grid = Control.new()
	grid.position = Vector2(520, 110)
	grid.size = Vector2(1020, 560)
	add_child(grid)
	var gx := 0.0
	var gy := 0.0
	for i in SampleData.SKINS.size():
		var s: Dictionary = SampleData.SKINS[i]
		var card := Panel.new()
		card.position = Vector2(gx, gy)
		card.size = Vector2(320, 266)
		card.add_theme_stylebox_override("panel",
			UIT.card_style(int(s["faction"]), true))
		card.mouse_filter = Control.MOUSE_FILTER_IGNORE
		grid.add_child(card)
		var art := UIW.tex("res://assets/ui/chars/" +
			("fly_front.png" if int(s["faction"]) == 0 else "mosquito_front.png"),
			Vector2(200, 150))
		art.position = Vector2(60, 6)
		art.modulate = Color(0.55, 0.55, 0.65, 0.9) if bool(s["locked"]) else Color(1, 1, 1, 1)
		card.add_child(art)
		var acc := UIW.tex("res://assets/ui/" + ["accessory_crown.png",
			"accessory_sunglasses.png", "accessory_crown.png",
			"accessory_party_hat.png", "accessory_crown.png",
			"accessory_sunglasses.png"][i], Vector2(80, 80))
		acc.position = Vector2(120, 0)
		acc.size = Vector2(80, 80)
		card.add_child(acc)
		var nm := UIW.lbl(String(s["name"]), UIT.BODY, UIT.WHITE, HORIZONTAL_ALIGNMENT_CENTER, true)
		nm.position = Vector2(0, 160)
		nm.size = Vector2(320, 26)
		card.add_child(nm)
		var label := "قفل" if bool(s["locked"]) else "قيد التطوير"
		var b := UIW.btn(label, "panel", Vector2(240, 42), 18, func() -> void: _not_built())
		b.position = Vector2(40, 200)
		card.add_child(b)
		if bool(s["locked"]):
			var lock := UIW.lock_badge(44.0)
			lock.position = Vector2(262, 8)
			card.add_child(lock)
		gx += 340.0
		if i % 3 == 2:
			gx = 0.0
			gy += 286.0

	var equip := UIW.btn("تجهيز السكن", "gold", Vector2(360, 74), 28, func() -> void: _not_built())
	equip.position = Vector2(620, 770)
	add_child(equip)
	var note := UIW.lbl("تجهيز الإكسسوارات على المجسم قيد التطوير", UIT.SMALL,
		Color(1, 0.85, 0.55), HORIZONTAL_ALIGNMENT_RIGHT)
	note.position = Vector2(1000, 790)
	note.size = Vector2(540, 26)
	add_child(note)
	_set_tab(0)


func _set_tab(i: int) -> void:
	tab = i
	var on := UIT.gold_button_style(false)
	var off := UIT.ghost_button_style("panel")
	for k in tab_buttons.size():
		var b: Button = tab_buttons[k]
		b.add_theme_stylebox_override("normal", on if k == i else off)
		b.add_theme_stylebox_override("hover", on if k == i else off)
		b.add_theme_stylebox_override("pressed", on if k == i else off)
		b.add_theme_color_override("font_color", UIT.INK if k == i else UIT.WHITE)


func _not_built() -> void:
	dev_notice("")


