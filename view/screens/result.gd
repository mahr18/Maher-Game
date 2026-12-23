class_name ResultScreen
extends UIScreen
## Victory (#17) and defeat (#18) as two distinct screens: gold podium with
## three stars and the full reward panel, or purple defeat with the sad fly,
## a small reward and the mosquito celebrating.

var won := true
var score_label: Label


func _build() -> void:
	mouse_filter = Control.MOUSE_FILTER_STOP
	var dim := ColorRect.new()
	dim.set_anchors_preset(Control.PRESET_FULL_RECT)
	dim.color = Color(0.02, 0.03, 0.08, 0.55)
	add_child(dim)


func on_show(a: Dictionary) -> void:
	won = bool(a.get("won", true))
	_build_for_outcome()
	Sfx.ui("ui_victory" if won else "ui_defeat")


func _build_for_outcome() -> void:
	for c in get_children():
		if c != get_child(0):
			c.queue_free()
	if won:
		_build_victory()
	else:
		_build_defeat()


func _build_victory() -> void:
	var bg := UIBackdrop.new()
	bg.set_anchors_preset(Control.PRESET_FULL_RECT)
	bg.top_color = Color("1A1408")
	bg.bottom_color = Color("0A0A18")
	bg.glow_color = Color(1.0, 0.78, 0.25, 0.55)
	bg.glow_at = Vector2(0.5, 0.34)
	bg.still_path = "res://assets/ui/bg_bedroom.png"
	add_child(bg)
	move_child(bg, 1)

	var title := UIW.title("فوز", 96, UIT.GOLD)
	title.position = Vector2(0, 18)
	title.size = Vector2(1600, 120)
	add_child(title)
	var stars := UIW.star_row(3, 62)
	stars.position = Vector2((1600 - 3 * 62 * 1.1) * 0.5, 132)
	add_child(stars)

	# podium + celebrating fly
	var podium := UIW.hex(520.0, Color(0.25, 0.18, 0.05, 0.85), UIT.GOLD, 5.0)
	podium.position = Vector2((1600 - 520) * 0.5, 560)
	add_child(podium)
	var fly := UIW.tex("res://assets/ui/chars/fly_hero.png", Vector2(400, 400))
	fly.position = Vector2((1600 - 400) * 0.5, 240)
	add_child(fly)
	var mosq := UIW.tex("res://assets/ui/chars/mosquito_hero.png", Vector2(260, 260))
	mosq.position = Vector2(1250, 470)
	mosq.rotation = deg_to_rad(16)
	mosq.modulate = Color(0.8, 0.75, 0.95, 0.9)
	add_child(mosq)
	var dizzy := UIW.glyph("star", 40, Color(1, 0.9, 0.6))
	dizzy.position = Vector2(1300, 430)
	add_child(dizzy)

	# rewards panel (left)
	var rw := Panel.new()
	rw.position = Vector2(60, 190)
	rw.size = Vector2(320, 300)
	rw.add_theme_stylebox_override("panel", UIT.panel_style(-1, 0.92))
	rw.get_theme_stylebox("panel").border_color = UIT.GOLD
	rw.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(rw)
	var rt := UIW.lbl("المكافآت", UIT.LABEL, UIT.GOLD, HORIZONTAL_ALIGNMENT_CENTER, true)
	rt.position = Vector2(0, 12)
	rt.size = Vector2(320, 30)
	rw.add_child(rt)
	var lines := [["coin", "+500 عملة"], ["gem", "+20 جوهرة"], ["star", "+120 خبرة"]]
	var y := 56.0
	for l in lines:
		var g := UIW.glyph(String(l[0]), 34, UIT.GOLD)
		g.position = Vector2(34, y)
		rw.add_child(g)
		var tx := UIW.lbl(String(l[1]), UIT.BODY, UIT.WHITE, HORIZONTAL_ALIGNMENT_LEFT, true)
		tx.position = Vector2(90, y + 2)
		tx.size = Vector2(200, 30)
		rw.add_child(tx)
		y += 56.0
	var mvp := Panel.new()
	mvp.position = Vector2(30, 232)
	mvp.size = Vector2(260, 56)
	mvp.add_theme_stylebox_override("panel", UIT.box(Color(0.25, 0.18, 0.04, 0.95), 16, 2, UIT.GOLD))
	mvp.mouse_filter = Control.MOUSE_FILTER_IGNORE
	rw.add_child(mvp)
	var ml := UIW.lbl("الأفضل: " + SampleData.PLAYER_NAME, UIT.BODY, UIT.GOLD, HORIZONTAL_ALIGNMENT_CENTER, true)
	ml.position = Vector2(0, 14)
	ml.size = Vector2(260, 28)
	mvp.add_child(ml)

	# score + buttons
	var sc := Panel.new()
	sc.position = Vector2((1600 - 640) * 0.5, 606)
	sc.size = Vector2(640, 64)
	sc.add_theme_stylebox_override("panel",
		UIT.box(Color(0.05, 0.07, 0.18, 0.95), 32, 2, UIT.GOLD))
	sc.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(sc)
	score_label = UIW.lbl("الذباب 15 - 9 الناموس", UIT.LABEL, UIT.WHITE, HORIZONTAL_ALIGNMENT_CENTER, true)
	score_label.position = Vector2(0, 16)
	score_label.size = Vector2(640, 32)
	sc.add_child(score_label)

	var again := UIW.btn("العب مرة أخرى", "gold", Vector2(360, 80), 32, func() -> void: _again())
	again.position = Vector2((1600 - 360) * 0.5 - 120, 700)
	add_child(again)
	var lobby := UIW.btn("اللوبي", "panel", Vector2(220, 80), 26, func() -> void: _lobby())
	lobby.position = Vector2((1600 - 360) * 0.5 + 260, 700)
	add_child(lobby)
	var share := UIW.icon_button("share", 66.0, func() -> void: _share_note(), "panel")
	share.position = Vector2((1600 - 360) * 0.5 + 500, 707)
	add_child(share)


func _build_defeat() -> void:
	var bg := UIBackdrop.new()
	bg.set_anchors_preset(Control.PRESET_FULL_RECT)
	bg.top_color = Color("140A28")
	bg.bottom_color = Color("08060F")
	bg.glow_color = Color(0.55, 0.35, 1.0, 0.5)
	bg.glow_at = Vector2(0.5, 0.34)
	bg.still_path = "res://assets/ui/bg_bedroom.png"
	add_child(bg)
	move_child(bg, 1)

	var title := UIW.title("خسارة", 96, Color(0.72, 0.55, 1.0))
	title.position = Vector2(0, 24)
	title.size = Vector2(1600, 120)
	add_child(title)
	var sub := UIW.lbl("قتال جيد! حاول مرة أخرى", UIT.LABEL, UIT.WHITE, HORIZONTAL_ALIGNMENT_CENTER, true)
	sub.position = Vector2(0, 142)
	sub.size = Vector2(1600, 34)
	add_child(sub)

	var fly := UIW.tex("res://assets/ui/chars/fly_hero.png", Vector2(360, 360))
	fly.position = Vector2(560, 260)
	fly.rotation = deg_to_rad(-14)
	fly.modulate = Color(0.82, 0.85, 0.9, 0.95)
	add_child(fly)
	var dizzy := UIW.glyph("star", 44, Color(0.85, 0.8, 1.0))
	dizzy.position = Vector2(700, 236)
	add_child(dizzy)
	var mosq := UIW.tex("res://assets/ui/chars/mosquito_hero.png", Vector2(400, 400))
	mosq.position = Vector2(1010, 220)
	UIW.flip(mosq)
	add_child(mosq)
	var podium := UIW.hex(420.0, Color(0.24, 0.12, 0.42, 0.9), UIT.PURPLE, 5.0)
	podium.position = Vector2(1000, 540)
	add_child(podium)

	var rw := Panel.new()
	rw.position = Vector2(60, 220)
	rw.size = Vector2(300, 220)
	rw.add_theme_stylebox_override("panel", UIT.panel_style(1, 0.92))
	rw.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(rw)
	var rt := UIW.lbl("المكافآت", UIT.LABEL, Color(0.8, 0.65, 1.0), HORIZONTAL_ALIGNMENT_CENTER, true)
	rt.position = Vector2(0, 12)
	rt.size = Vector2(300, 30)
	rw.add_child(rt)
	var lines := [["coin", "+100 عملة"], ["star", "+40 خبرة"]]
	var y := 60.0
	for l in lines:
		var g := UIW.glyph(String(l[0]), 34, UIT.GOLD)
		g.position = Vector2(34, y)
		rw.add_child(g)
		var tx := UIW.lbl(String(l[1]), UIT.BODY, UIT.WHITE, HORIZONTAL_ALIGNMENT_LEFT, true)
		tx.position = Vector2(90, y + 2)
		tx.size = Vector2(180, 30)
		rw.add_child(tx)
		y += 64.0

	var sc := Panel.new()
	sc.position = Vector2((1600 - 620) * 0.5, 640)
	sc.size = Vector2(620, 64)
	sc.add_theme_stylebox_override("panel",
		UIT.box(Color(0.07, 0.05, 0.16, 0.95), 32, 2, UIT.PURPLE))
	sc.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(sc)
	score_label = UIW.lbl("الذباب 9 - 15 الناموس", UIT.LABEL, UIT.WHITE, HORIZONTAL_ALIGNMENT_CENTER, true)
	score_label.position = Vector2(0, 16)
	score_label.size = Vector2(620, 32)
	sc.add_child(score_label)

	var again := UIW.btn("العب مرة أخرى", "gold", Vector2(340, 78), 30, func() -> void: _again())
	again.position = Vector2((1600 - 340) * 0.5 - 120, 728)
	add_child(again)
	var lobby := UIW.btn("اللوبي", "panel", Vector2(200, 78), 26, func() -> void: _lobby())
	lobby.position = Vector2((1600 - 340) * 0.5 + 240, 728)
	add_child(lobby)
	var share := UIW.icon_button("share", 64.0, func() -> void: _share_note(), "panel")
	share.position = Vector2((1600 - 340) * 0.5 + 460, 735)
	add_child(share)


func _again() -> void:
	router.stack.clear()
	router.go("search")
	if app != null:
		app.prepare_match_ui()


func _lobby() -> void:
	router.stack.clear()
	router.go("lobby")


func _share_note() -> void:
	var l := UIW.lbl("المشاركة قيد التطوير", UIT.SMALL, Color(1, 0.85, 0.55),
		HORIZONTAL_ALIGNMENT_CENTER)
	l.position = Vector2(600, 800)
	l.size = Vector2(400, 24)
	add_child(l)
