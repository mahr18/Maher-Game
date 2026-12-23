class_name LeaderboardScreen
extends UIScreen
## Leaderboard (art book #27): top-three podium, the list under it, and the
## player's own row highlighted. Sample season data: no server ranks players.

var tab := 0
var tab_buttons: Array = []


func _build() -> void:
	make_backdrop("res://assets/ui/bg_bedroom.png", Color(0.18, 0.30, 0.85, 0.45))
	make_header("المتصدرون", "lobby")

	var names := ["العالمي", "الأصدقاء", "الكلان"]
	var x := 1600.0 - 40.0 - 200.0  # RTL: first tab at the right edge
	for i in 3:
		var b := UIW.btn(names[i], "panel", Vector2(200, 50), 20,
			func() -> void: _set_tab(i))
		b.position = Vector2(x, 106)
		add_child(b)
		tab_buttons.append(b)
		x -= 212.0
	var ends := UIW.lbl("ينتهي الموسم بعد 6 أيام", UIT.BODY, UIT.GREY, HORIZONTAL_ALIGNMENT_LEFT)
	ends.position = Vector2(1200, 118)
	ends.size = Vector2(360, 26)
	add_child(ends)

	# podium: three columns, middle one taller
	var podium := [
		{"i": 1, "x": 520.0, "h": 150.0, "col": Color(0.72, 0.75, 0.85)},
		{"i": 0, "x": 720.0, "h": 200.0, "col": UIT.GOLD},
		{"i": 2, "x": 920.0, "h": 120.0, "col": Color(0.80, 0.55, 0.35)},
	]
	for p in podium:
		var d: Dictionary = SampleData.LEADERBOARD[int(p["i"])]
		var base_y := 400.0
		var col: Color = p["col"]
		var block := Panel.new()
		block.position = Vector2(float(p["x"]), base_y - float(p["h"]))
		block.size = Vector2(160, float(p["h"]))
		block.add_theme_stylebox_override("panel",
			UIT.box(Color(0.08, 0.12, 0.28, 0.95), 16, 3, col))
		block.mouse_filter = Control.MOUSE_FILTER_IGNORE
		add_child(block)
		var av := UIW.avatar("res://assets/ui/chars/avatar_" +
			("fly" if int(p["i"]) % 2 == 0 else "mosq") + ".png", 96)
		av.position = Vector2(float(p["x"]) + 32, base_y - float(p["h"]) - 110)
		add_child(av)
		var cr := UIW.glyph("crown", 40, col)
		cr.position = Vector2(float(p["x"]) + 60, base_y - float(p["h"]) - 156)
		add_child(cr)
		var nm := UIW.lbl(String(d["name"]), UIT.BODY, UIT.WHITE, HORIZONTAL_ALIGNMENT_CENTER, true)
		nm.position = Vector2(float(p["x"]), base_y - float(p["h"]) + 16)
		nm.size = Vector2(160, 26)
		add_child(nm)
		var sc := UIW.lbl(str(d["score"]), UIT.LABEL, col, HORIZONTAL_ALIGNMENT_CENTER, true)
		sc.position = Vector2(float(p["x"]), base_y - float(p["h"]) + 50)
		sc.size = Vector2(160, 30)
		add_child(sc)
		var rk := UIW.lbl("#" + str(int(p["i"]) + 1), UIT.SMALL, UIT.GREY, HORIZONTAL_ALIGNMENT_CENTER)
		rk.position = Vector2(float(p["x"]), base_y - 28)
		rk.size = Vector2(160, 22)
		add_child(rk)

	# rows 4-7
	var y := 430.0
	for d in SampleData.LEADERBOARD.slice(3):
		var me := bool(d.get("me", false))
		var row := Panel.new()
		row.position = Vector2(220, y)
		row.size = Vector2(1160, 82)
		var st := UIT.box(Color(0.10, 0.16, 0.36, 0.95) if me else Color(0.06, 0.09, 0.22, 0.9),
			16, 3, UIT.GOLD if me else Color(0.3, 0.42, 0.85, 0.5))
		row.add_theme_stylebox_override("panel", st)
		row.mouse_filter = Control.MOUSE_FILTER_IGNORE
		add_child(row)
		var rl := UIW.lbl(str(d["rank"]), UIT.LABEL, UIT.GOLD if me else UIT.GREY,
			HORIZONTAL_ALIGNMENT_CENTER, true)
		rl.position = Vector2(20, 24)
		rl.size = Vector2(60, 34)
		row.add_child(rl)
		var av2 := UIW.avatar("res://assets/ui/chars/avatar_fly.png", 56)
		av2.position = Vector2(96, 13)
		row.add_child(av2)
		var nm2 := UIW.lbl(String(d["name"]), UIT.BODY, UIT.WHITE, HORIZONTAL_ALIGNMENT_RIGHT, true)
		nm2.position = Vector2(700, 24)
		nm2.size = Vector2(300, 28)
		row.add_child(nm2)
		if me:
			var you := UIW.lbl("أنت", UIT.TINY, UIT.INK, HORIZONTAL_ALIGNMENT_CENTER, true)
			var youp := Panel.new()
			youp.position = Vector2(1010, 26)
			youp.size = Vector2(60, 28)
			youp.add_theme_stylebox_override("panel", UIT.box(UIT.GOLD, 14))
			youp.mouse_filter = Control.MOUSE_FILTER_IGNORE
			row.add_child(youp)
			you.position = Vector2(0, 4)
			you.size = Vector2(60, 20)
			youp.add_child(you)
		var sc2 := UIW.lbl(str(d["score"]), UIT.LABEL, UIT.GOLD if me else UIT.WHITE,
			HORIZONTAL_ALIGNMENT_CENTER, true)
		sc2.position = Vector2(170, 22)
		sc2.size = Vector2(160, 34)
		row.add_child(sc2)
		var move := int(d.get("move", 0))
		if move != 0:
			var g := UIW.glyph("chevron_down", 22, UIT.GREEN if move > 0 else UIT.RED)
			g.position = Vector2(340, 30)
			if move > 0:
				g.rotation = PI
			row.add_child(g)
		y += 92.0

	var note := UIW.lbl("ترتيب تجريبي — لا يوجد خادم يحسب النقاط", UIT.SMALL,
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
