class_name FriendsScreen
extends UIScreen
## Friends (art book #25): tabs, search + add, friend rows with invite and join.
## No presence service exists, so the list is the file's sample data and says so.

var tab := 0
var tab_buttons: Array = []
var note: Label


func _build() -> void:
	make_backdrop("res://assets/ui/bg_bedroom.png", Color(0.14, 0.34, 0.85, 0.45))
	make_header("الأصدقاء", "lobby")

	# RTL: the first tab sits at the right edge and the row runs leftwards
	var names := ["المتصلون", "الكل", "الطلبات (3)", "المحجوبون"]
	var x := 1600.0 - 40.0 - 210.0
	for i in 4:
		var b := UIW.btn(names[i], "panel", Vector2(210, 50), 18,
			func() -> void: _set_tab(i))
		b.position = Vector2(x, 106)
		add_child(b)
		tab_buttons.append(b)
		x -= 220.0

	# search + add
	var sf := Panel.new()
	sf.position = Vector2(40, 176)
	sf.size = Vector2(660, 54)
	sf.add_theme_stylebox_override("panel",
		UIT.box(Color(0.04, 0.07, 0.18, 0.95), 16, 2, Color(0.3, 0.45, 0.85, 0.6)))
	sf.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(sf)
	var sg := UIW.glyph("search", 24, UIT.GREY)
	sg.position = Vector2(16, 15)
	sf.add_child(sg)
	var sl := UIW.lbl("ابحث باسم اللاعب", UIT.BODY, UIT.GREY, HORIZONTAL_ALIGNMENT_RIGHT)
	sl.position = Vector2(50, 14)
	sl.size = Vector2(560, 26)
	sf.add_child(sl)
	var add := UIW.btn("أضف", "state", Vector2(160, 54), 20, func() -> void: _not_built())
	add.position = Vector2(716, 176)
	add_child(add)

	var y := 254.0
	for f in SampleData.FRIENDS:
		var row := Panel.new()
		row.position = Vector2(40, y)
		row.size = Vector2(1000, 96)
		row.add_theme_stylebox_override("panel",
			UIT.panel_style(0 if bool(f["online"]) else -1, 0.9))
		row.mouse_filter = Control.MOUSE_FILTER_IGNORE
		add_child(row)
		var av := UIW.avatar("res://assets/ui/chars/avatar_" +
			("fly" if y < 500.0 else "mosq") + ".png", 62)
		av.position = Vector2(16, 17)
		row.add_child(av)
		var nm := UIW.lbl(String(f["name"]), UIT.LABEL, UIT.WHITE, HORIZONTAL_ALIGNMENT_RIGHT, true)
		nm.position = Vector2(560, 18)
		nm.size = Vector2(360, 30)
		row.add_child(nm)
		var st := "المستوى " + str(f["level"])
		var stl := UIW.lbl(st, UIT.SMALL, UIT.GREY, HORIZONTAL_ALIGNMENT_RIGHT)
		stl.position = Vector2(560, 52)
		stl.size = Vector2(300, 22)
		row.add_child(stl)
		var dot := Panel.new()
		dot.position = Vector2(930, 42)
		dot.size = Vector2(14, 14)
		dot.add_theme_stylebox_override("panel",
			UIT.box(UIT.GREEN if bool(f["online"]) else Color(0.4, 0.44, 0.55), 7))
		dot.mouse_filter = Control.MOUSE_FILTER_IGNORE
		row.add_child(dot)
		var inv := UIW.btn("ادعُ", "state", Vector2(120, 52), 18, func() -> void: _not_built())
		inv.position = Vector2(300, 22)
		row.add_child(inv)
		var join := UIW.btn("انضم", "panel", Vector2(120, 52), 18, func() -> void: _not_built())
		join.position = Vector2(160, 22)
		row.add_child(join)
		y += 110.0

	# invite via link panel
	var lp := Panel.new()
	lp.position = Vector2(1080, 254)
	lp.size = Vector2(480, 300)
	lp.add_theme_stylebox_override("panel", UIT.panel_style(1, 0.9))
	lp.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(lp)
	var lt := UIW.lbl("دعوة برابط", UIT.LABEL, UIT.WHITE, HORIZONTAL_ALIGNMENT_CENTER, true)
	lt.position = Vector2(0, 18)
	lt.size = Vector2(480, 30)
	lp.add_child(lt)
	var link := UIW.lbl("BUZZWAR-4F7K2", UIT.H3, UIT.GOLD, HORIZONTAL_ALIGNMENT_CENTER, true)
	link.position = Vector2(0, 70)
	link.size = Vector2(480, 40)
	lp.add_child(link)
	var copy := UIW.btn("نسخ", "panel", Vector2(200, 54), 20, func() -> void: _not_built())
	copy.position = Vector2(140, 130)
	lp.add_child(copy)
	var expl := UIW.lbl("الرابط محلي ولا يعمل عبر الإنترنت", UIT.SMALL,
		Color(1, 0.85, 0.55), HORIZONTAL_ALIGNMENT_CENTER)
	expl.position = Vector2(0, 200)
	expl.size = Vector2(480, 24)
	lp.add_child(expl)
	var lk := UIW.lock_badge(44.0)
	lk.position = Vector2(410, 14)
	lp.add_child(lk)

	note = UIW.lbl("قائمة تجريبية — لا يوجد خادم أصدقاء", UIT.SMALL,
		Color(1, 0.85, 0.55), HORIZONTAL_ALIGNMENT_CENTER)
	note.position = Vector2(400, 806)
	note.size = Vector2(800, 24)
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


