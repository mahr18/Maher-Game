class_name EventsScreen
extends UIScreen
## Events (art book #23): one big featured event on the left, the smaller events
## on the right, and the reward strip. Local shell: no live events exist.

var note: Label


func _build() -> void:
	make_backdrop("res://assets/ui/bg_bedroom.png", Color(0.16, 0.34, 0.85, 0.45))
	make_header("الأحداث", "lobby", true)

	var ends := UIW.lbl("ينتهي بعد 2 يوم 14 ساعة", UIT.BODY, UIT.GREY, HORIZONTAL_ALIGNMENT_LEFT)
	ends.position = Vector2(40, 110)
	ends.size = Vector2(420, 26)
	add_child(ends)

	# featured event
	var feat := Panel.new()
	feat.position = Vector2(40, 156)
	feat.size = Vector2(900, 500)
	feat.add_theme_stylebox_override("panel", UIT.panel_style(0, 0.92))
	feat.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(feat)
	var ft := UIW.title("مهرجان الفقاعات", 40)
	ft.position = Vector2(0, 18)
	ft.size = Vector2(900, 56)
	feat.add_child(ft)
	var sub := UIW.lbl("معركة فريق - غرفة النوم", UIT.BODY, UIT.WHITE, HORIZONTAL_ALIGNMENT_CENTER)
	sub.position = Vector2(0, 78)
	sub.size = Vector2(900, 26)
	feat.add_child(sub)
	var fly := UIW.tex("res://assets/ui/chars/fly_hero.png", Vector2(300, 300))
	fly.position = Vector2(120, 130)
	feat.add_child(fly)
	var mosq := UIW.tex("res://assets/ui/chars/mosquito_hero.png", Vector2(300, 300))
	mosq.position = Vector2(500, 130)
	UIW.flip(mosq)
	feat.add_child(mosq)
	var goal := UIW.lbl("الهدف: افوز 5 مباريات", UIT.LABEL, UIT.GOLD, HORIZONTAL_ALIGNMENT_CENTER, true)
	goal.position = Vector2(0, 430)
	goal.size = Vector2(900, 30)
	feat.add_child(goal)
	var play := UIW.btn("العب", "gold", Vector2(300, 76), 32, func() -> void: router.go("mode"))
	play.position = Vector2(300, 470)
	feat.add_child(play)

	# side events
	var y := 156.0
	var side := [
		{"title": "دخول يومي", "prog": "3 / 7", "action": "استلم"},
		{"title": "سيد الفقاعات", "prog": "35 / 50", "action": "اذهب"},
		{"title": "حرب الكلان", "prog": "18 - 14", "action": "حارب"},
	]
	for s in side:
		var card := Panel.new()
		card.position = Vector2(960, y)
		card.size = Vector2(600, 152)
		card.add_theme_stylebox_override("panel", UIT.panel_style(1, 0.9))
		card.mouse_filter = Control.MOUSE_FILTER_IGNORE
		add_child(card)
		var t := UIW.lbl(String(s["title"]), UIT.LABEL, UIT.WHITE, HORIZONTAL_ALIGNMENT_RIGHT, true)
		t.position = Vector2(24, 20)
		t.size = Vector2(360, 30)
		card.add_child(t)
		var p := UIW.lbl(String(s["prog"]), UIT.BODY, UIT.GOLD, HORIZONTAL_ALIGNMENT_RIGHT, true)
		p.position = Vector2(24, 70)
		p.size = Vector2(360, 26)
		card.add_child(p)
		var b := UIW.btn(String(s["action"]), "state", Vector2(150, 54), 20,
			func() -> void: _not_built())
		b.position = Vector2(420, 50)
		card.add_child(b)
		y += 172.0

	# reward strip
	var strip := Panel.new()
	strip.position = Vector2(40, 676)
	strip.size = Vector2(1520, 110)
	strip.add_theme_stylebox_override("panel", UIT.panel_style(-1, 0.9))
	strip.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(strip)
	var st := UIW.lbl("مكافآت الحدث", UIT.BODY, UIT.WHITE, HORIZONTAL_ALIGNMENT_RIGHT, true)
	st.position = Vector2(24, 40)
	st.size = Vector2(240, 28)
	strip.add_child(st)
	var rewards := [["coin", "x500"], ["gem", "x20"], ["bubble", "x10"], ["crown", "تاج"]]
	var rx := 300.0
	for r in rewards:
		var g := UIW.glyph(String(r[0]), 40, UIT.GOLD)
		g.position = Vector2(rx, 34)
		strip.add_child(g)
		var l := UIW.lbl(String(r[1]), UIT.BODY, UIT.GOLD, HORIZONTAL_ALIGNMENT_LEFT, true)
		l.position = Vector2(rx + 50, 40)
		l.size = Vector2(120, 28)
		strip.add_child(l)
		rx += 190.0

	note = UIW.lbl("الأحداث تجريبية — لا يوجد حدث حقيقي يعمل الآن", UIT.SMALL,
		Color(1, 0.85, 0.55), HORIZONTAL_ALIGNMENT_CENTER)
	note.position = Vector2(400, 810)
	note.size = Vector2(800, 24)
	add_child(note)


func _not_built() -> void:
	dev_notice("")


