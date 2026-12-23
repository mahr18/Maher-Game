class_name HudScreen
extends UIScreen
## Match HUD (art book #15). Movement stick bottom-left, gold SHOOT with JUMP,
## DASH and SPECIAL around it bottom-right, three ability slots bottom-centre,
## score + timer + minimap on top. The middle of the screen stays clear.

var health_fill: Control
var health_label: Label
var score_label: Label
var timer_label: Label
var respawn_label: Label
var minimap: Control
var joy_base: Control
var joy_knob: Control
var slots: Array = []
var shoot_btn: Button
var special_btn: Button
var down_btn: Button
var cd_fill: Panel


func _build() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	# ---- health (top-left) ---------------------------------------------
	var av := UIW.avatar("res://assets/ui/chars/avatar_fly.png", 68)
	av.position = Vector2(18, 12)
	add_child(av)
	var hp_bg := Panel.new()
	hp_bg.position = Vector2(92, 20)
	hp_bg.size = Vector2(300, 40)
	hp_bg.add_theme_stylebox_override("panel",
		UIT.box(Color(0.04, 0.07, 0.18, 0.8), 20, 2, Color(0.3, 0.8, 0.95, 0.7)))
	hp_bg.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(hp_bg)
	health_fill = UIW.bar(100, 100, UIT.TEAL, 236, 18)
	health_fill.position = Vector2(54, 11)
	hp_bg.add_child(health_fill)
	health_label = UIW.lbl("100", UIT.SMALL, UIT.WHITE, HORIZONTAL_ALIGNMENT_CENTER, true)
	health_label.position = Vector2(8, 8)
	health_label.size = Vector2(44, 24)
	hp_bg.add_child(health_label)

	# ---- score + timer (top-centre) ------------------------------------
	var score := Panel.new()
	score.position = Vector2(520, 12)
	score.size = Vector2(560, 56)
	score.add_theme_stylebox_override("panel",
		UIT.box(Color(0.04, 0.07, 0.18, 0.85), 28, 2, UIT.GOLD))
	score.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(score)
	var fg := UIW.glyph("friends", 26, UIT.TEAL)
	fg.position = Vector2(20, 15)
	score.add_child(fg)
	var fl := UIW.lbl("الذباب", UIT.LABEL, UIT.TEAL, HORIZONTAL_ALIGNMENT_LEFT, true)
	fl.position = Vector2(52, 14)
	fl.size = Vector2(110, 28)
	score.add_child(fl)
	var mg := UIW.glyph("friends", 26, UIT.PURPLE)
	mg.position = Vector2(514, 15)
	score.add_child(mg)
	var ml := UIW.lbl("الناموس", UIT.LABEL, Color(0.78, 0.62, 1.0), HORIZONTAL_ALIGNMENT_LEFT, true)
	ml.position = Vector2(400, 14)
	ml.size = Vector2(110, 28)
	score.add_child(ml)
	score_label = UIW.lbl("0 - 0", UIT.H3, UIT.WHITE, HORIZONTAL_ALIGNMENT_CENTER, true)
	score_label.position = Vector2(170, 8)
	score_label.size = Vector2(220, 40)
	score.add_child(score_label)

	var tc := Panel.new()
	tc.position = Vector2(700, 74)
	tc.size = Vector2(200, 42)
	tc.add_theme_stylebox_override("panel",
		UIT.box(Color(0.04, 0.07, 0.18, 0.85), 21, 2, Color(0.35, 0.7, 0.95, 0.7)))
	tc.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(tc)
	var cg := UIW.glyph("clock", 20, UIT.GOLD)
	cg.position = Vector2(22, 11)
	tc.add_child(cg)
	timer_label = UIW.lbl("3:00", UIT.BODY, UIT.WHITE, HORIZONTAL_ALIGNMENT_CENTER, true)
	timer_label.position = Vector2(44, 8)
	timer_label.size = Vector2(130, 26)
	tc.add_child(timer_label)

	# ---- minimap + pause + gear (top-right) ----------------------------
	var mm := Panel.new()
	mm.position = Vector2(1330, 12)
	mm.size = Vector2(180, 140)
	mm.add_theme_stylebox_override("panel",
		UIT.box(Color(0.04, 0.08, 0.2, 0.85), 18, 2, Color(0.35, 0.75, 0.95, 0.75)))
	mm.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(mm)
	minimap = Control.new()
	minimap.position = Vector2(10, 10)
	minimap.size = Vector2(160, 120)
	minimap.mouse_filter = Control.MOUSE_FILTER_IGNORE
	minimap.draw.connect(_draw_minimap)
	mm.add_child(minimap)
	var pause := UIW.icon_button("pause", 56.0, func() -> void: _pause(), "panel")
	pause.position = Vector2(1524, 16)
	add_child(pause)
	var gear := UIW.icon_button("gear", 56.0, func() -> void: _pause(), "panel")
	gear.position = Vector2(1524, 80)
	add_child(gear)

	# ---- joystick (bottom-left) ----------------------------------------
	joy_base = Control.new()
	joy_base.position = Vector2(60, 640)
	joy_base.size = Vector2(200, 200)
	joy_base.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(joy_base)
	var jb := Panel.new()
	jb.size = Vector2(200, 200)
	jb.add_theme_stylebox_override("panel",
		UIT.box(Color(0.06, 0.12, 0.26, 0.55), 100, 4, Color(0.3, 0.85, 0.95, 0.8)))
	jb.mouse_filter = Control.MOUSE_FILTER_IGNORE
	joy_base.add_child(jb)
	var jb2 := Panel.new()
	jb2.position = Vector2(26, 26)
	jb2.size = Vector2(148, 148)
	jb2.add_theme_stylebox_override("panel",
		UIT.box(Color(0.04, 0.09, 0.2, 0.5), 74, 2, Color(0.35, 0.9, 1.0, 0.5)))
	jb2.mouse_filter = Control.MOUSE_FILTER_IGNORE
	joy_base.add_child(jb2)
	joy_knob = Panel.new()
	joy_knob.size = Vector2(76, 76)
	joy_knob.position = Vector2(62, 62)
	joy_knob.add_theme_stylebox_override("panel",
		UIT.box(Color(0.16, 0.55, 0.62, 0.95), 38, 3, Color(0.5, 0.95, 1.0, 0.9)))
	joy_knob.mouse_filter = Control.MOUSE_FILTER_IGNORE
	joy_base.add_child(joy_knob)

	# ---- action cluster (bottom-right) ---------------------------------
	shoot_btn = _round_button("SHOOT", "إطلاق", 158.0, UIT.GOLD, UIT.GOLD_DEEP,
		func(down: bool) -> void: _touch("FIRE", down))
	shoot_btn.position = Vector2(1290, 660)
	add_child(shoot_btn)
	var sg := UIW.glyph("bubble", 54, UIT.GOLD_DEEP)
	sg.position = Vector2(52, 34)
	shoot_btn.add_child(sg)

	var jump := _round_button("JUMP", "قفز", 104.0, Color(0.13, 0.42, 0.55), UIT.TEAL,
		func(down: bool) -> void: _touch("UP", down))
	jump.position = Vector2(1156, 640)
	add_child(jump)
	var jg := UIW.glyph("arrow_forward", 40, UIT.TEAL)
	jg.rotation = -PI * 0.5
	jg.position = Vector2(32, 30)
	jump.add_child(jg)

	down_btn = _round_button("DOWN", "نزول", 66.0, Color(0.10, 0.30, 0.42), Color(0.45, 0.85, 0.95),
		func(down: bool) -> void: _touch("DOWN", down))
	down_btn.position = Vector2(1180, 756)
	add_child(down_btn)
	var dg := UIW.glyph("arrow_forward", 26, UIT.TEAL)
	dg.rotation = PI * 0.5
	dg.position = Vector2(20, 20)
	down_btn.add_child(dg)

	var dash := _round_button("DASH", "اندفاع", 104.0, Color(0.16, 0.36, 0.60), Color(0.5, 0.8, 1.0),
		func(down: bool) -> void: _touch("DASH", down))
	dash.position = Vector2(1450, 600)
	add_child(dash)
	var dg2 := UIW.glyph("bolt", 38, Color(0.75, 0.92, 1.0))
	dg2.position = Vector2(33, 28)
	dash.add_child(dg2)

	special_btn = _round_button("SPECIAL", "خاصة", 116.0, Color(0.24, 0.12, 0.44), UIT.PURPLE,
		func(down: bool) -> void: _touch("SPECIAL", down))
	special_btn.position = Vector2(1450, 720)
	add_child(special_btn)
	var spg := UIW.glyph("star", 40, Color(0.95, 0.85, 1.0))
	spg.position = Vector2(38, 26)
	special_btn.add_child(spg)
	var lock := UIW.lock_badge(30.0)
	lock.position = Vector2(78, 6)
	special_btn.add_child(lock)

	# ---- ability slots (bottom-centre) ---------------------------------
	var slots_row := UIW.hbox(10)
	slots_row.position = Vector2(640, 796)
	slots_row.size = Vector2(320, 86)
	add_child(slots_row)
	for i in 3:
		var slot := Panel.new()
		slot.custom_minimum_size = Vector2(92, 86)
		slot.add_theme_stylebox_override("panel",
			UIT.box(Color(0.04, 0.08, 0.18, 0.85), 14, 2,
				Color(0.35, 0.8, 0.95, 0.7) if i == 0 else Color(0.5, 0.5, 0.6, 0.5)))
		slot.mouse_filter = Control.MOUSE_FILTER_IGNORE
		slots_row.add_child(slot)
		var g := UIW.glyph("bubble" if i == 0 else ("shield" if i == 1 else "bolt"), 38,
			UIT.TEAL if i == 0 else Color(0.6, 0.62, 0.72))
		g.position = Vector2(27, 14)
		slot.add_child(g)
		var num := UIW.lbl(str(i + 1), UIT.TINY, UIT.WHITE, HORIZONTAL_ALIGNMENT_CENTER, true)
		num.position = Vector2(6, 62)
		num.size = Vector2(24, 18)
		slot.add_child(num)
		if i > 0:
			var lk := UIW.lock_badge(26.0)
			lk.position = Vector2(60, 6)
			slot.add_child(lk)
		slots.append(slot)
	# cooldown fill on slot 1
	cd_fill = Panel.new()
	cd_fill.position = Vector2(3, 3)
	cd_fill.size = Vector2(86, 0)
	cd_fill.add_theme_stylebox_override("panel", UIT.box(Color(0.1, 0.5, 0.6, 0.55), 12))
	cd_fill.mouse_filter = Control.MOUSE_FILTER_IGNORE
	(slots[0] as Panel).add_child(cd_fill)

	respawn_label = UIW.lbl("", UIT.H2, UIT.WHITE, HORIZONTAL_ALIGNMENT_CENTER, true)
	respawn_label.position = Vector2(600, 420)
	respawn_label.size = Vector2(400, 60)
	add_child(respawn_label)


func joy_hit(p: Vector2) -> bool:
	## generous hit area around the stick so the thumb does not need to be exact
	return Rect2(joy_base.position - Vector2(56, 56), joy_base.size + Vector2(112, 112)).has_point(p)


func _round_button(_tag: String, label_text: String, px: float, fill: Color, rim: Color,
		on_press: Callable) -> Button:
	var b := Button.new()
	b.text = ""
	b.set_meta("no_sfx", true) # the shot/sting sound is the feedback, not a click
	b.custom_minimum_size = Vector2(px, px)
	b.size = Vector2(px, px)
	b.focus_mode = Control.FOCUS_NONE
	var s := UIT.box(fill, int(px * 0.5), 4, rim)
	s.shadow_color = Color(0, 0, 0, 0.45)
	s.shadow_offset = Vector2(0, 5)
	b.add_theme_stylebox_override("normal", s)
	var h := s.duplicate() as StyleBoxFlat
	h.bg_color = fill.lightened(0.12)
	b.add_theme_stylebox_override("hover", h)
	var pr := s.duplicate() as StyleBoxFlat
	pr.bg_color = fill.darkened(0.12)
	b.add_theme_stylebox_override("pressed", pr)
	b.add_theme_stylebox_override("disabled", s)
	b.button_down.connect(func() -> void: on_press.call(true))
	b.button_up.connect(func() -> void: on_press.call(false))
	var l := UIW.lbl(label_text, int(px * 0.20), UIT.WHITE, HORIZONTAL_ALIGNMENT_CENTER, true)
	l.position = Vector2(0, px * 0.60)
	l.size = Vector2(px, px * 0.3)
	b.add_child(l)
	return b


func _touch(label: String, down: bool) -> void:
	if app == null:
		return
	match label:
		"FIRE": app.local.touch_fire = down
		"DASH": app.local.touch_dash = down
		"UP": app.local.touch_up = down
		"DOWN": app.local.touch_down = down
		"SPECIAL": app.local.touch_special = down


func _special_note() -> void:
	pass # replaced by the real ability; kept so old callers do not break


func _pause() -> void:
	if app != null:
		app.set_paused(true)
	router.go("pause")


func update_from(world, player_id: int, local) -> void:
	if world == null:
		return
	var me = world.entities[player_id]
	var hp: float = maxf(me.health, 0.0)
	health_label.text = str(int(hp))
	var ratio: float = clampf(hp / SimConfig.MAX_HEALTH, 0.0, 1.0)
	var bar_children := health_fill.get_children()
	if bar_children.size() >= 2:
		var fill := bar_children[1] as Panel
		fill.size.x = maxf(18.0, 236.0 * ratio)
		var gloss := bar_children[2] as Panel
		gloss.size.x = fill.size.x
		fill.modulate = UIT.TEAL if ratio > 0.5 else (UIT.GOLD if ratio > 0.25 else UIT.RED)
	var ts: Array = world.team_scores()
	score_label.text = "%d  -  %d" % [ts[0], ts[1]]
	var secs: int = maxi(0, (SimConfig.MATCH_TIME_TICKS - world.match_ticks) / 60)
	timer_label.text = "%d:%02d" % [secs / 60, secs % 60]
	respawn_label.text = "" if me.alive else "العودة بعد %d" % int(ceil(me.respawn_ticks / 60.0))
	# joystick knob follows input
	var mv: Vector2 = local.touch_move if local != null else Vector2.ZERO
	joy_knob.position = Vector2(62, 62) + mv * 62.0
	# fire cooldown on slot 1
	var cd: float = clampf(float(me.fire_cooldown) / float(SimConfig.BUBBLE_COOLDOWN_TICKS), 0.0, 1.0)
	cd_fill.size.y = 80.0 * cd
	if special_btn != null:
		# dim the button while the push pulse is on cooldown
		var ready: bool = int(me.special_cooldown) <= 0
		special_btn.modulate = Color(1, 1, 1, 1) if ready else Color(0.65, 0.65, 0.7, 1)
	minimap.queue_redraw()


func _draw_minimap() -> void:
	if app == null or app.world == null:
		return
	var half: Vector3 = SimConfig.ROOM_HALF
	var sz: Vector2 = minimap.size
	minimap.draw_rect(Rect2(Vector2.ZERO, sz), Color(0.08, 0.16, 0.32, 0.55), true)
	minimap.draw_rect(Rect2(Vector2.ZERO, sz), Color(0.4, 0.8, 1.0, 0.35), false, 1.5)
	for e in app.world.entities:
		var p: Vector3 = e.pos
		var x: float = (p.x / half.x * 0.5 + 0.5) * sz.x
		var y: float = (p.z / half.z * 0.5 + 0.5) * sz.y
		var col: Color = UIT.TEAL if e.team == 0 else UIT.PURPLE
		if e.id == app.player_id:
			col = UIT.GOLD
			minimap.draw_circle(Vector2(x, y), 5.0, col)
		elif e.alive:
			minimap.draw_circle(Vector2(x, y), 3.5, col)
