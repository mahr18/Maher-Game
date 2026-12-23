class_name LobbyScreen
extends UIScreen
## Lobby (art book #6): player card, currencies, left section rail, the two
## fighters on their faction platforms, team toggle, gold PLAY, mode chip,
## create/join room, friends panel. Fly left teal, mosquito right purple.

var team := 0            # 0 = flies, 1 = mosquitoes
var team_fly_btn: Button
var team_mosq_btn: Button
var fly_sprite: TextureRect
var mosq_sprite: TextureRect
var mode_label: Control
var friend_rows: Array = []


func _build() -> void:
	make_backdrop("res://assets/ui/bg_bedroom.png", Color(0.14, 0.36, 0.85, 0.42))
	backdrop.glow_at = Vector2(0.42, 0.45)

	# ---- centre stage: platforms + fighters -----------------------------
	var plat_fly := UIW.hex(380.0, Color(0.05, 0.55, 0.62, 0.35), Color(0.17, 0.89, 0.91, 0.85), 4.0)
	plat_fly.position = Vector2(300, 520)
	add_child(plat_fly)
	var plat_fly2 := UIW.hex(300.0, Color(0.10, 0.85, 0.90, 0.16), Color(0.35, 0.95, 1.0, 0.5), 3.0)
	plat_fly2.position = Vector2(340, 560)
	add_child(plat_fly2)
	var plat_mosq := UIW.hex(380.0, Color(0.35, 0.16, 0.62, 0.35), Color(0.55, 0.36, 0.96, 0.85), 4.0)
	plat_mosq.position = Vector2(920, 520)
	add_child(plat_mosq)
	var plat_mosq2 := UIW.hex(300.0, Color(0.55, 0.36, 0.96, 0.16), Color(0.72, 0.55, 1.0, 0.5), 3.0)
	plat_mosq2.position = Vector2(960, 560)
	add_child(plat_mosq2)

	fly_sprite = UIW.tex("res://assets/ui/panel_fly.png", Vector2(400, 490))
	fly_sprite.position = Vector2(100, 250)
	fly_sprite.modulate = Color(1, 1, 1, 0.96)
	add_child(fly_sprite)
	mosq_sprite = UIW.tex("res://assets/ui/panel_mosq.png", Vector2(400, 490))
	mosq_sprite.position = Vector2(1100, 250)
	UIW.flip(mosq_sprite)
	add_child(mosq_sprite)

	# three empty team slots between the platforms
	for i in 3:
		var slot := UIW.hex(88.0, Color(0.06, 0.10, 0.24, 0.85), Color(0.30, 0.85, 0.95, 0.75), 3.0)
		slot.position = Vector2(672 + i * 92, 470)
		add_child(slot)
		var plus := UIW.glyph("plus", 34, Color(0.45, 0.90, 1.0))
		plus.position = Vector2(672 + i * 92 + 27, 470 + 27)
		add_child(plus)

	# ---- top-left player card -------------------------------------------
	var card := Panel.new()
	card.position = Vector2(20, 16)
	card.size = Vector2(330, 92)
	card.add_theme_stylebox_override("panel",
		UIT.box(Color(0.04, 0.07, 0.19, 0.88), 46, 2, Color(0.35, 0.75, 1.0, 0.55)))
	card.mouse_filter = Control.MOUSE_FILTER_PASS
	add_child(card)
	var av := UIW.avatar("res://assets/ui/chars/avatar_fly.png", 72)
	av.position = Vector2(10, 10)
	card.add_child(av)
	var name_btn := UIW.lbl(SampleData.PLAYER_NAME, 24, UIT.WHITE, HORIZONTAL_ALIGNMENT_LEFT, true)
	name_btn.position = Vector2(92, 12)
	name_btn.size = Vector2(210, 30)
	card.add_child(name_btn)
	var lvl := UIW.lbl("المستوى " + str(SampleData.LEVEL), UIT.SMALL, Color(0.72, 0.95, 1.0),
		HORIZONTAL_ALIGNMENT_LEFT)
	lvl.position = Vector2(92, 40)
	lvl.size = Vector2(160, 22)
	card.add_child(lvl)
	var xp := UIW.bar(SampleData.XP, SampleData.XP_MAX, UIT.TEAL, 200, 12)
	xp.position = Vector2(92, 66)
	card.add_child(xp)
	var badge := Panel.new()
	badge.position = Vector2(60, 62)
	badge.size = Vector2(30, 30)
	badge.add_theme_stylebox_override("panel", UIT.box(UIT.GOLD, 15, 2, Color(1, 1, 1, 0.7)))
	badge.mouse_filter = Control.MOUSE_FILTER_IGNORE
	card.add_child(badge)
	var bl := UIW.lbl("12", 15, UIT.INK, HORIZONTAL_ALIGNMENT_CENTER, true)
	bl.position = Vector2(0, 4)
	bl.size = Vector2(30, 20)
	badge.add_child(bl)
	# pressing the card opens the profile (art book #28)
	var open_profile := Button.new()
	open_profile.flat = true
	open_profile.size = Vector2(330, 92)
	open_profile.focus_mode = Control.FOCUS_NONE
	open_profile.pressed.connect(func() -> void: router.go("profile"))
	card.add_child(open_profile)

	# ---- top-centre logo ------------------------------------------------
	var logo := UIW.tex("res://assets/ui/logo.png", Vector2(238, 154))
	logo.position = Vector2((1600 - 238) * 0.5, -8)
	add_child(logo)

	# ---- top-right currencies, bell, gear -------------------------------
	var coin := UIW.chip("coin", "12,450")
	coin.position = Vector2(1000, 22)
	add_child(coin)
	var gem := UIW.chip("gem", "320")
	gem.position = Vector2(1188, 22)
	add_child(gem)
	var bell := UIW.icon_button("bell", 54.0, func() -> void: router.go("notifications"), "panel")
	bell.position = Vector2(1352, 18)
	add_child(bell)
	var bell_dot := Panel.new()
	bell_dot.position = Vector2(1388, 14)
	bell_dot.size = Vector2(14, 14)
	bell_dot.add_theme_stylebox_override("panel", UIT.box(UIT.RED, 7))
	bell_dot.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(bell_dot)
	var gear := UIW.icon_button("gear", 54.0, func() -> void: router.go("settings"), "panel")
	gear.position = Vector2(1418, 18)
	add_child(gear)

	# ---- left section rail ---------------------------------------------
	var rail := [
		{"icon": "events", "label": "الأحداث", "go": "events", "dot": true},
		{"icon": "missions", "label": "المهام", "go": "missions", "dot": false},
		{"icon": "inventory", "label": "المخزون", "go": "inventory", "dot": false},
		{"icon": "shop", "label": "المتجر", "go": "shop", "dot": false},
	]
	var y := 140.0
	for item in rail:
		var b := UIW.btn(String(item["label"]), "panel", Vector2(196, 62), 24,
			func() -> void: router.go(String(item["go"])))
		b.position = Vector2(20, y)
		b.alignment = HORIZONTAL_ALIGNMENT_RIGHT
		var g := UIW.glyph(String(item["icon"]), 30, UIT.GOLD)
		g.position = Vector2(14, 16)
		b.add_child(g)
		add_child(b)
		if bool(item["dot"]):
			var d := Panel.new()
			d.position = Vector2(20 + 196 - 14, y - 4)
			d.size = Vector2(16, 16)
			d.add_theme_stylebox_override("panel", UIT.box(UIT.RED, 8, 2, Color(1, 1, 1, 0.6)))
			d.mouse_filter = Control.MOUSE_FILTER_IGNORE
			add_child(d)
		y += 72.0

	# ---- friends panel (right) -----------------------------------------
	var fp := Panel.new()
	fp.position = Vector2(1330, 110)
	fp.size = Vector2(250, 348)
	fp.add_theme_stylebox_override("panel", UIT.panel_style(-1, 0.86))
	fp.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(fp)
	var ft := UIW.lbl("الأصدقاء المتصلون", UIT.LABEL, UIT.WHITE, HORIZONTAL_ALIGNMENT_CENTER, true)
	ft.position = Vector2(0, 12)
	ft.size = Vector2(250, 30)
	fp.add_child(ft)
	var ry := 52.0
	for f in SampleData.FRIENDS.slice(0, 3):
		var row := Panel.new()
		row.position = Vector2(14, ry)
		row.size = Vector2(222, 52)
		row.add_theme_stylebox_override("panel",
			UIT.box(Color(0.07, 0.11, 0.26, 0.9), 14, 1, Color(0.3, 0.45, 0.9, 0.5)))
		row.mouse_filter = Control.MOUSE_FILTER_IGNORE
		fp.add_child(row)
		var av2 := UIW.avatar("res://assets/ui/chars/avatar_" + ("fly" if int(ry) % 2 == 0 else "mosq") + ".png", 38)
		av2.position = Vector2(8, 7)
		row.add_child(av2)
		var nm := UIW.lbl(String(f["name"]), UIT.SMALL, UIT.WHITE, HORIZONTAL_ALIGNMENT_LEFT)
		nm.position = Vector2(54, 14)
		nm.size = Vector2(140, 22)
		row.add_child(nm)
		var dot2 := Panel.new()
		dot2.position = Vector2(200, 20)
		dot2.size = Vector2(12, 12)
		dot2.add_theme_stylebox_override("panel", UIT.box(UIT.GREEN, 6))
		dot2.mouse_filter = Control.MOUSE_FILTER_IGNORE
		row.add_child(dot2)
		friend_rows.append(row)
		ry += 58.0
	var invite := UIW.btn("دعوة الفريق", "purple", Vector2(222, 52), 20,
		func() -> void: router.go("friends"))
	invite.position = Vector2(14, 286)
	fp.add_child(invite)
	var fp_note := UIW.lbl("قائمة تجريبية", UIT.TINY, Color(1, 0.82, 0.5), HORIZONTAL_ALIGNMENT_CENTER)
	fp_note.position = Vector2(0, 320)
	fp_note.size = Vector2(250, 18)
	fp.add_child(fp_note)

	# ---- team toggle ----------------------------------------------------
	team_fly_btn = UIW.btn("الذباب", "teal", Vector2(180, 52), 24, func() -> void: set_team(0))
	team_fly_btn.position = Vector2(610, 636)
	add_child(team_fly_btn)
	team_mosq_btn = UIW.btn("الناموس", "panel", Vector2(180, 52), 24, func() -> void: set_team(1))
	team_mosq_btn.position = Vector2(810, 636)
	add_child(team_mosq_btn)

	# ---- gold PLAY ------------------------------------------------------
	var play := UIW.btn("العب", "gold", Vector2(380, 88), 42, func() -> void: router.go("mode"))
	play.position = Vector2(610, 700)
	add_child(play)
	var pg := UIW.glyph("play", 40, UIT.INK)
	pg.position = Vector2(48, 24)
	play.add_child(pg)

	# ---- mode chip (bottom-left) ---------------------------------------
	var mode := UIW.btn("معركة فريق 4v4", "panel", Vector2(250, 56), 20,
		func() -> void: router.go("mode"))
	mode.position = Vector2(20, 812)
	mode.alignment = HORIZONTAL_ALIGNMENT_RIGHT
	mode_label = mode
	var mg := UIW.glyph("friends", 26, UIT.TEAL)
	mg.position = Vector2(14, 15)
	mode.add_child(mg)
	var chev := UIW.glyph("chevron_down", 22, UIT.WHITE)
	chev.position = Vector2(250 - 34, 17)
	mode.add_child(chev)
	add_child(mode)

	# ---- create / join room (bottom-right) ------------------------------
	var create := UIW.btn("إنشاء غرفة", "panel", Vector2(190, 56), 20, func() -> void: router.go("room", {"tab": 0}))
	create.position = Vector2(1190, 812)
	add_child(create)
	var join := UIW.btn("انضمام لغرفة", "purple", Vector2(180, 56), 20, func() -> void: router.go("room", {"tab": 1}))
	join.position = Vector2(1400, 812)
	add_child(join)

	set_team(0)


func on_show(_a: Dictionary) -> void:
	set_team(team)


func set_team(t: int) -> void:
	team = t
	if app != null:
		app.player_team = t
	var on := UIT.ghost_button_style("teal")
	var off := UIT.ghost_button_style("panel")
	team_fly_btn.add_theme_stylebox_override("normal", on if t == 0 else off)
	team_fly_btn.add_theme_stylebox_override("hover", on if t == 0 else off)
	team_fly_btn.add_theme_stylebox_override("pressed", on if t == 0 else off)
	var onp := UIT.ghost_button_style("purple")
	team_mosq_btn.add_theme_stylebox_override("normal", onp if t == 1 else off)
	team_mosq_btn.add_theme_stylebox_override("hover", onp if t == 1 else off)
	team_mosq_btn.add_theme_stylebox_override("pressed", onp if t == 1 else off)
	if fly_sprite != null:
		fly_sprite.modulate = Color(1, 1, 1, 1.0 if t == 0 else 0.65)
	if mosq_sprite != null:
		mosq_sprite.modulate = Color(1, 1, 1, 1.0 if t == 1 else 0.65)


func tick(_delta: float) -> void:
	# gentle idle float on the two showcase fighters (view only)
	var t := Time.get_ticks_msec() / 1000.0
	if fly_sprite != null:
		fly_sprite.position.y = 290.0 + sin(t * 1.6) * 6.0
	if mosq_sprite != null:
		mosq_sprite.position.y = 290.0 - sin(t * 1.6) * 6.0
