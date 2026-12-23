class_name SearchScreen
extends UIScreen
## Searching for match (art book #13). Local matchmaking: the timer runs, the
## bot slots fill, then the match starts. Says plainly that opponents are bots.

var t := 0.0
var spin := 0.0
var hex_node: Control
var hex_layer: Control
var timer_label: Label
var slots: Array = []      # [ {panel, team} ... ]
var filled := {"fly": 1, "mosq": 1}
var launched := false
var cancel_btn: Button
var note: Label


func _build() -> void:
	make_backdrop("res://assets/ui/bg_bedroom.png", Color(0.18, 0.32, 0.85, 0.5))

	var logo := UIW.tex("res://assets/ui/logo.png", Vector2(190, 123))
	logo.position = Vector2(26, 12)
	add_child(logo)

	var title := UIW.title("البحث عن مباراة", UIT.H2)
	title.position = Vector2(0, 18)
	title.size = Vector2(1600, 66)
	add_child(title)

	# timer chip
	var chip := Panel.new()
	chip.position = Vector2((1600 - 220) * 0.5, 96)
	chip.size = Vector2(220, 52)
	chip.add_theme_stylebox_override("panel",
		UIT.box(Color(0.05, 0.08, 0.2, 0.95), 26, 2, UIT.GOLD))
	chip.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(chip)
	var cg := UIW.glyph("clock", 24, UIT.GOLD)
	cg.position = Vector2(24, 14)
	chip.add_child(cg)
	timer_label = UIW.lbl("00:00", UIT.H3, UIT.WHITE, HORIZONTAL_ALIGNMENT_CENTER, true)
	timer_label.position = Vector2(40, 10)
	timer_label.size = Vector2(160, 34)
	chip.add_child(timer_label)

	# spinning hex battle badge
	hex_layer = Control.new()
	hex_layer.position = Vector2((1600 - 300) * 0.5, 160)
	hex_layer.size = Vector2(300, 300)
	hex_layer.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(hex_layer)
	hex_node = UIW.hex(220.0, Color(0.10, 0.16, 0.34, 0.95), UIT.TEAL, 4.0)
	hex_node.position = Vector2(40, 40)
	hex_layer.add_child(hex_node)
	var sg := UIW.glyph("swords", 96, UIT.WHITE)
	sg.position = Vector2(102, 102)
	hex_layer.add_child(sg)
	var ring := UIW.hex(268.0, Color(0, 0, 0, 0), Color(0.62, 0.45, 1.0, 0.9), 3.0)
	ring.position = Vector2(16, 16)
	hex_layer.add_child(ring)

	# fighters facing off
	var fly := UIW.tex("res://assets/ui/chars/fly_hero.png", Vector2(300, 300))
	fly.position = Vector2(180, 170)
	add_child(fly)
	var mosq := UIW.tex("res://assets/ui/chars/mosquito_hero.png", Vector2(300, 300))
	mosq.position = Vector2(1120, 170)
	UIW.flip(mosq)
	add_child(mosq)

	var line := Panel.new()
	line.position = Vector2((1600 - 460) * 0.5, 430)
	line.size = Vector2(460, 48)
	line.add_theme_stylebox_override("panel",
		UIT.box(Color(0.05, 0.08, 0.2, 0.95), 24, 2, Color(0.4, 0.8, 1.0, 0.8)))
	line.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(line)
	var ll := UIW.lbl("معركة فريق - غرفة النوم", UIT.BODY, UIT.WHITE, HORIZONTAL_ALIGNMENT_CENTER)
	ll.position = Vector2(0, 11)
	ll.size = Vector2(460, 26)
	line.add_child(ll)

	# two team slot rows
	for team in 2:
		var px := 120.0 if team == 0 else 840.0
		var panel := Panel.new()
		panel.position = Vector2(px, 496)
		panel.size = Vector2(640, 190)
		panel.add_theme_stylebox_override("panel", UIT.panel_style(team, 0.9))
		panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
		add_child(panel)
		var hdr := UIW.lbl("الذباب" if team == 0 else "الناموس", UIT.LABEL,
			UIT.TEAL if team == 0 else Color(0.78, 0.62, 1.0), HORIZONTAL_ALIGNMENT_RIGHT, true)
		hdr.position = Vector2(20, 10)
		hdr.size = Vector2(600, 28)
		panel.add_child(hdr)
		for i in 4:
			var slot := Panel.new()
			slot.position = Vector2(20 + i * 152, 48)
			slot.size = Vector2(136, 124)
			slot.add_theme_stylebox_override("panel",
				UIT.box(Color(0.05, 0.09, 0.22, 0.9), 14, 2,
					Color(0.3, 0.85, 0.95, 0.5) if team == 0 else Color(0.6, 0.4, 1.0, 0.5)))
			slot.mouse_filter = Control.MOUSE_FILTER_IGNORE
			panel.add_child(slot)
			var av := UIW.avatar("res://assets/ui/chars/avatar_" + ("fly" if team == 0 else "mosq") + ".png", 84)
			av.position = Vector2(26, 8)
			slot.add_child(av)
			var chk := UIW.check_badge(30.0)
			chk.position = Vector2(96, 86)
			chk.name = "Check"
			slot.add_child(chk)
			var wait := UIW.lbl("منتظر", UIT.TINY, UIT.GREY, HORIZONTAL_ALIGNMENT_CENTER)
			wait.position = Vector2(0, 96)
			wait.size = Vector2(136, 20)
			wait.name = "Wait"
			slot.add_child(wait)
			slots.append({"node": slot, "team": team})

	cancel_btn = UIW.btn("إلغاء", "danger", Vector2(260, 74), 30, func() -> void: router.go("map"))
	cancel_btn.position = Vector2((1600 - 260) * 0.5, 700)
	add_child(cancel_btn)
	var cg2 := UIW.glyph("close", 26, UIT.WHITE)
	cg2.position = Vector2(36, 24)
	cancel_btn.add_child(cg2)

	note = UIW.lbl("الخصوم لاعبون آليون — اللعب عبر الإنترنت قيد التطوير", UIT.SMALL,
		Color(1, 0.85, 0.55), HORIZONTAL_ALIGNMENT_CENTER)
	note.position = Vector2(300, 800)
	note.size = Vector2(1000, 24)
	add_child(note)
	_refresh_slots()


func on_show(_a: Dictionary) -> void:
	t = 0.0
	launched = false
	filled = {"fly": 1, "mosq": 1}
	_refresh_slots()


func tick(delta: float) -> void:
	if launched:
		return
	t += delta
	spin += delta * 2.2
	if hex_layer != null:
		hex_layer.rotation = spin
	timer_label.text = "00:%02d" % int(min(59.0, t))
	# bots join as the search runs
	if t > 0.8 and filled["fly"] < 4:
		filled["fly"] += 1
		_refresh_slots()
	if t > 1.4 and filled["mosq"] < 4:
		filled["mosq"] += 1
		_refresh_slots()
	if t > 3.2:
		launched = true
		if app != null:
			app.start_match({"team": app.player_team, "size": app.pending_team_size,
				"map": app.match_map, "mode": app.match_mode})


func _refresh_slots() -> void:
	for s in slots:
		var team: int = s["team"]
		var idx := 0
		for k in slots.size():
			if slots[k] == s:
				idx = k % 4
		var is_filled: bool = idx < filled["fly" if team == 0 else "mosq"]
		(s["node"].get_node("Check") as Control).visible = is_filled
		(s["node"].get_node("Wait") as Control).visible = not is_filled
