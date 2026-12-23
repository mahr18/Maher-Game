class_name ModeScreen
extends UIScreen
## Game mode (art book #10). Exactly two modes exist: team battle and clan war.

var selected := 0
var cards: Array = []
var note: Label
var play_btn: Button


func _build() -> void:
	make_backdrop("res://assets/ui/bg_bedroom.png", Color(0.16, 0.36, 0.85, 0.45))
	make_header("وضع اللعب", "lobby")

	var team := _mode_card(Vector2(150, 150), "معركة فريق", "ذباب ضد ناموس", "4 ضد 4",
		0, "ذباب", "ناموس")
	add_child(team)
	var clan := _mode_card(Vector2(830, 150), "حرب الكلان", "كلان ضد كلان", "قيد التطوير",
		1, "ذباب", "ناموس")
	add_child(clan)
	cards = [team, clan]

	play_btn = UIW.btn("العب", "gold", Vector2(460, 96), 46, func() -> void: _play())
	play_btn.position = Vector2((1600 - 460) * 0.5, 672)
	add_child(play_btn)
	var pg := UIW.glyph("play", 40, UIT.INK)
	pg.position = Vector2(70, 28)
	play_btn.add_child(pg)
	var sub := UIW.lbl("غرفة النوم", UIT.LABEL, UIT.GOLD, HORIZONTAL_ALIGNMENT_CENTER, true)
	sub.position = Vector2((1600 - 460) * 0.5, 776)
	sub.size = Vector2(460, 30)
	add_child(sub)

	note = UIW.lbl("حرب الكلان قيد التطوير", UIT.SMALL, Color(1, 0.85, 0.55),
		HORIZONTAL_ALIGNMENT_CENTER)
	note.position = Vector2(400, 816)
	note.size = Vector2(800, 26)
	note.visible = false
	add_child(note)
	_select(0)


func _mode_card(pos: Vector2, title_text: String, subtitle: String, badge: String,
		faction: int, left_label: String, right_label: String) -> Control:
	var root := Control.new()
	root.position = pos
	root.size = Vector2(620, 500)
	var p := Panel.new()
	p.size = Vector2(620, 500)
	p.add_theme_stylebox_override("panel", UIT.panel_style(faction, 0.9))
	p.mouse_filter = Control.MOUSE_FILTER_IGNORE
	root.add_child(p)
	# banner
	var ban := Panel.new()
	ban.position = Vector2(60, -6)
	ban.size = Vector2(500, 66)
	var bcol := UIT.TEAL_DEEP if faction == 0 else UIT.PURPLE_DEEP
	var bs := UIT.box(bcol, 18, 3, UIT.TEAL if faction == 0 else UIT.PURPLE)
	ban.add_theme_stylebox_override("panel", bs)
	ban.mouse_filter = Control.MOUSE_FILTER_IGNORE
	root.add_child(ban)
	var t := UIW.title(title_text, 34)
	t.position = Vector2(0, 8)
	t.size = Vector2(500, 48)
	ban.add_child(t)
	var st := UIW.lbl(subtitle, UIT.SMALL, UIT.WHITE, HORIZONTAL_ALIGNMENT_CENTER)
	st.position = Vector2(0, 88)
	st.size = Vector2(620, 24)
	root.add_child(st)
	# the two fighters facing off
	var fly := UIW.tex("res://assets/ui/chars/fly_hero.png", Vector2(240, 240))
	fly.position = Vector2(50, 120)
	UIW.flip(fly)
	root.add_child(fly)
	var mosq := UIW.tex("res://assets/ui/chars/mosquito_hero.png", Vector2(240, 240))
	mosq.position = Vector2(330, 120)
	root.add_child(mosq)
	# vs badge
	var vs := UIW.hex(110.0, UIT.GOLD, UIT.GOLD_DEEP, 4.0)
	vs.position = Vector2(255, 190)
	root.add_child(vs)
	var vst := UIW.lbl("ضد", UIT.H3, UIT.INK, HORIZONTAL_ALIGNMENT_CENTER, true)
	vst.position = Vector2(255, 205)
	vst.size = Vector2(110, 40)
	root.add_child(vst)
	# badge row
	var chip := Panel.new()
	chip.position = Vector2(160, 380)
	chip.size = Vector2(300, 52)
	chip.add_theme_stylebox_override("panel",
		UIT.box(Color(0.05, 0.08, 0.2, 0.95), 26, 2, UIT.GOLD if faction == 0 else UIT.PURPLE))
	chip.mouse_filter = Control.MOUSE_FILTER_IGNORE
	root.add_child(chip)
	var cl := UIW.lbl(badge, UIT.LABEL, UIT.GOLD if faction == 0 else Color(0.85, 0.75, 1.0),
		HORIZONTAL_ALIGNMENT_CENTER, true)
	cl.position = Vector2(0, 10)
	cl.size = Vector2(300, 32)
	chip.add_child(cl)
	# click
	var b := Button.new()
	b.flat = true
	b.size = Vector2(620, 500)
	b.focus_mode = Control.FOCUS_NONE
	b.pressed.connect(func() -> void: _select(faction))
	root.add_child(b)
	var check := UIW.check_badge(46.0)
	check.name = "Check"
	check.position = Vector2(620 - 58, 10)
	check.visible = false
	root.add_child(check)
	return root


func _select(i: int) -> void:
	selected = i
	for k in cards.size():
		var c: Control = cards[k]
		var check := c.get_node_or_null("Check") as Control
		if check != null:
			check.visible = k == i
		c.modulate = Color(1, 1, 1, 1.0 if k == i else 0.75)
	note.visible = i == 1
	if app != null:
		app.match_mode = i


func _play() -> void:
	if selected == 1:
		note.visible = true
		return
	router.go("map")
