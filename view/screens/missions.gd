class_name MissionsScreen
extends UIScreen
## Daily missions (art book #22): four mission rows with real progress bars and
## a per-row action, plus the seven day login grid. Progress is sample data:
## nothing is counted from matches yet, and the screen says so.

var note: Label


func _build() -> void:
	make_backdrop("res://assets/ui/bg_bedroom.png", Color(0.14, 0.34, 0.85, 0.45))
	make_header("المهام اليومية", "lobby", true)

	var reset := UIW.lbl("تتجدد بعد 05:32:10", UIT.BODY, UIT.GREY, HORIZONTAL_ALIGNMENT_LEFT)
	reset.position = Vector2(40, 112)
	reset.size = Vector2(420, 26)
	add_child(reset)

	var y := 160.0
	for i in SampleData.MISSIONS.size():
		var m: Dictionary = SampleData.MISSIONS[i]
		var row := Panel.new()
		row.position = Vector2(40, y)
		row.size = Vector2(1040, 110)
		row.add_theme_stylebox_override("panel", UIT.panel_style(0 if i % 2 == 0 else 1, 0.9))
		row.mouse_filter = Control.MOUSE_FILTER_IGNORE
		add_child(row)
		var t := UIW.lbl(String(m["title"]), UIT.LABEL, UIT.WHITE, HORIZONTAL_ALIGNMENT_RIGHT, true)
		t.position = Vector2(24, 14)
		t.size = Vector2(600, 30)
		row.add_child(t)
		var prog := "%d / %d" % [int(m["progress"]), int(m["total"])]
		var pl := UIW.lbl(prog, UIT.SMALL, UIT.GREY, HORIZONTAL_ALIGNMENT_LEFT)
		pl.position = Vector2(24, 74)
		pl.size = Vector2(120, 22)
		row.add_child(pl)
		var bar := UIW.bar(float(m["progress"]), float(m["total"]), UIT.TEAL, 600, 16)
		bar.position = Vector2(160, 78)
		row.add_child(bar)
		var rw := UIW.lbl(String(m["reward"]), UIT.BODY, UIT.GOLD, HORIZONTAL_ALIGNMENT_RIGHT, true)
		rw.position = Vector2(790, 40)
		rw.size = Vector2(230, 28)
		row.add_child(rw)
		var act := UIW.btn(String(m["action"]), "state", Vector2(150, 56), 20,
			func() -> void: _not_built())
		act.position = Vector2(1040 - 170, 26)
		row.add_child(act)
		y += 124.0

	# daily reward grid
	var dp := Panel.new()
	dp.position = Vector2(1100, 160)
	dp.size = Vector2(440, 480)
	dp.add_theme_stylebox_override("panel", UIT.panel_style(1, 0.9))
	dp.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(dp)
	var dt := UIW.lbl("مكافأة يومية", UIT.LABEL, UIT.WHITE, HORIZONTAL_ALIGNMENT_CENTER, true)
	dt.position = Vector2(0, 14)
	dt.size = Vector2(440, 30)
	dp.add_child(dt)
	for i in 7:
		var cell := Panel.new()
		var col := i % 4
		var rw2 := i / 4
		cell.position = Vector2(24 + col * 100, 60 + rw2 * 110)
		cell.size = Vector2(88, 100)
		var sel: bool = i == 4
		cell.add_theme_stylebox_override("panel",
			UIT.box(Color(0.06, 0.10, 0.24, 0.95), 14, 3, UIT.GOLD if sel else Color(0.3, 0.4, 0.8, 0.5)))
		cell.mouse_filter = Control.MOUSE_FILTER_IGNORE
		dp.add_child(cell)
		var dl := UIW.lbl("يوم " + str(i + 1), UIT.TINY, UIT.GREY, HORIZONTAL_ALIGNMENT_CENTER)
		dl.position = Vector2(0, 6)
		dl.size = Vector2(88, 18)
		cell.add_child(dl)
		var g := UIW.glyph("coin" if i % 2 == 0 else "gem", 34, UIT.GOLD)
		g.position = Vector2(27, 34)
		cell.add_child(g)
	var claim := UIW.btn("استلم", "gold", Vector2(280, 64), 24, func() -> void: _not_built())
	claim.position = Vector2(1180, 664)
	add_child(claim)

	note = UIW.lbl("المهام تجريبية — التقدم لا يُحتسب من المباريات بعد", UIT.SMALL,
		Color(1, 0.85, 0.55), HORIZONTAL_ALIGNMENT_RIGHT)
	note.position = Vector2(760, 748)
	note.size = Vector2(800, 26)
	add_child(note)


func _not_built() -> void:
	dev_notice("")


