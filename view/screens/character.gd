class_name CharacterScreen
extends UIScreen
## Character select (art book #7): two faction cards with the four stat bars,
## the ability line, a gold SELECT, and the avatar row with locks.

var selected := 0
var cards: Array = []
var select_btn: Button

const STATS := [
	{"label": "السرعة", "fly": 0.86, "mosq": 0.62},
	{"label": "القوة", "fly": 0.58, "mosq": 0.84},
	{"label": "الصحة", "fly": 0.72, "mosq": 0.66},
	{"label": "الخاصة", "fly": 0.80, "mosq": 0.78},
]


func _build() -> void:
	make_backdrop("res://assets/ui/bg_bedroom.png", Color(0.14, 0.34, 0.85, 0.45))
	make_header("اختر مقاتلك", "map")

	var fly := _fighter_card(Vector2(150, 130), 0, "الذبابة", "الذباب",
		"فقاعة الانفجار", "res://assets/ui/chars/fly_front.png")
	add_child(fly)
	cards.append(fly)
	var mosq := _fighter_card(Vector2(830, 130), 1, "الناموسة", "الناموس",
		"ضربة الإبرة", "res://assets/ui/chars/mosquito_front.png")
	add_child(mosq)
	cards.append(mosq)

	select_btn = UIW.btn("اختر", "gold", Vector2(420, 86), 40, func() -> void: _confirm())
	select_btn.position = Vector2((1600 - 420) * 0.5, 700)
	add_child(select_btn)

	# avatar row: owned slots then locked ones
	var ax := 130.0
	for i in 4:
		var a := UIW.avatar("res://assets/ui/chars/avatar_fly.png", 74)
		a.position = Vector2(ax, 802)
		add_child(a)
		if i >= 2:
			var lock := UIW.lock_badge(46.0)
			lock.position = Vector2(ax + 14, 816)
			add_child(lock)
		ax += 84.0
	ax = 1600 - 130.0 - 4 * 84.0
	for i in 4:
		var a := UIW.avatar("res://assets/ui/chars/avatar_mosq.png", 74)
		a.position = Vector2(ax, 802)
		add_child(a)
		if i >= 2:
			var lock := UIW.lock_badge(46.0)
			lock.position = Vector2(ax + 14, 816)
			add_child(lock)
		ax += 84.0

	_select(0)


func _fighter_card(pos: Vector2, faction: int, name_text: String, team_text: String,
		ability: String, art: String) -> Control:
	var root := Control.new()
	root.position = pos
	root.size = Vector2(620, 550)
	var p := Panel.new()
	p.size = Vector2(620, 550)
	p.add_theme_stylebox_override("panel", UIT.panel_style(faction, 0.9))
	p.mouse_filter = Control.MOUSE_FILTER_IGNORE
	root.add_child(p)
	var art_rect := UIW.tex(art, Vector2(340, 300))
	art_rect.position = Vector2(140, 20)
	root.add_child(art_rect)
	# name plate
	var plate := Panel.new()
	plate.position = Vector2(120, 300)
	plate.size = Vector2(380, 56)
	plate.add_theme_stylebox_override("panel",
		UIT.box(UIT.TEAL_DEEP if faction == 0 else UIT.PURPLE_DEEP, 16, 3,
			UIT.TEAL if faction == 0 else UIT.PURPLE))
	plate.mouse_filter = Control.MOUSE_FILTER_IGNORE
	root.add_child(plate)
	var nt := UIW.title(name_text, 32)
	nt.position = Vector2(0, 8)
	nt.size = Vector2(380, 44)
	plate.add_child(nt)
	var team := UIW.lbl(team_text, UIT.SMALL, UIT.WHITE, HORIZONTAL_ALIGNMENT_CENTER)
	team.position = Vector2(0, 358)
	team.size = Vector2(620, 24)
	root.add_child(team)
	# stat bars
	var sy := 392.0
	for s in STATS:
		var row := Control.new()
		row.position = Vector2(56, sy)
		row.size = Vector2(508, 28)
		root.add_child(row)
		var gl := UIW.glyph("bolt" if String(s["label"]) == "السرعة" else
			("shield" if String(s["label"]) == "الصحة" else "star"), 22,
			UIT.TEAL if faction == 0 else UIT.PURPLE)
		gl.position = Vector2(480, 3)
		row.add_child(gl)
		var lab := UIW.lbl(String(s["label"]), UIT.SMALL, UIT.WHITE, HORIZONTAL_ALIGNMENT_LEFT)
		lab.position = Vector2(300, 2)
		lab.size = Vector2(160, 24)
		row.add_child(lab)
		var val: float = float(s["fly"] if faction == 0 else s["mosq"])
		var bar := UIW.bar(val, 1.0, UIT.TEAL if faction == 0 else UIT.PURPLE, 280, 16)
		bar.position = Vector2(0, 6)
		row.add_child(bar)
		sy += 32.0
	# ability line
	var ab := Panel.new()
	ab.position = Vector2(56, 500)
	ab.size = Vector2(508, 42)
	ab.add_theme_stylebox_override("panel",
		UIT.box(Color(0.05, 0.08, 0.2, 0.9), 14, 2, Color(1, 1, 1, 0.16)))
	ab.mouse_filter = Control.MOUSE_FILTER_IGNORE
	root.add_child(ab)
	var abl := UIW.lbl("القدرة: " + ability, UIT.SMALL,
		UIT.GOLD, HORIZONTAL_ALIGNMENT_CENTER)
	abl.position = Vector2(0, 10)
	abl.size = Vector2(508, 24)
	ab.add_child(abl)
	var b := Button.new()
	b.flat = true
	b.size = Vector2(620, 550)
	b.focus_mode = Control.FOCUS_NONE
	b.pressed.connect(func() -> void: _select(faction))
	root.add_child(b)
	return root


func _select(i: int) -> void:
	selected = i
	for k in cards.size():
		(cards[k] as Control).modulate = Color(1, 1, 1, 1.0 if k == i else 0.70)


func _confirm() -> void:
	if app != null:
		app.player_team = selected
	router.go("search")
