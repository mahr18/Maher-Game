class_name MapScreen
extends UIScreen
## Map select (art book #11). Four map cards; the bedroom is the main one and
## the only one built, the other three are labelled as under development.

var selected := 0
var cards: Array = []
var note: Label

const MAPS := [
	{"name": "غرفة النوم", "built": true, "tag": "4v4", "faction": 0},
	{"name": "فوضى المطبخ", "built": false, "tag": "4v4", "faction": 1},
	{"name": "رشاش الحمام", "built": false, "tag": "4v4", "faction": 1},
	{"name": "شرفة الليل", "built": false, "tag": "4v4", "faction": 1},
]


func _build() -> void:
	make_backdrop("res://assets/ui/bg_bedroom.png", Color(0.12, 0.30, 0.80, 0.45))
	make_header("اختيار الخريطة", "mode")

	var x := 96.0
	for i in MAPS.size():
		var c := _map_card(Vector2(x, 150), i)
		add_child(c)
		cards.append(c)
		x += 356.0

	var chip := UIW.btn("معركة فريق", "teal", Vector2(300, 56), 24, func() -> void: router.go("mode"))
	chip.position = Vector2((1600 - 300) * 0.5, 660)
	add_child(chip)
	var pg := UIW.glyph("friends", 26, UIT.WHITE)
	pg.position = Vector2(40, 15)
	chip.add_child(pg)

	var play := UIW.btn("العب", "gold", Vector2(380, 90), 44, func() -> void: router.go("character"))
	play.position = Vector2((1600 - 380) * 0.5, 736)
	add_child(play)
	var plg := UIW.glyph("play", 38, UIT.INK)
	plg.position = Vector2(60, 26)
	play.add_child(plg)

	note = UIW.lbl("بقية الخرائط قيد التطوير", UIT.SMALL, Color(1, 0.85, 0.55),
		HORIZONTAL_ALIGNMENT_CENTER)
	note.position = Vector2(400, 840)
	note.size = Vector2(800, 24)
	add_child(note)
	_select(0)


func _map_card(pos: Vector2, i: int) -> Control:
	var m: Dictionary = MAPS[i]
	var root := Control.new()
	root.position = pos
	root.size = Vector2(336, 470)
	var p := Panel.new()
	p.size = Vector2(336, 470)
	p.add_theme_stylebox_override("panel", UIT.card_style(int(m["faction"]), true))
	p.mouse_filter = Control.MOUSE_FILTER_IGNORE
	root.add_child(p)
	# art: the bedroom uses the real still, the rest a tinted plate
	var art := TextureRect.new()
	art.position = Vector2(12, 12)
	art.size = Vector2(312, 340)
	art.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	art.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	if bool(m["built"]):
		art.texture = load("res://assets/ui/bg_bedroom.png")
	else:
		var plate := Panel.new()
		plate.position = Vector2(12, 12)
		plate.size = Vector2(312, 340)
		plate.add_theme_stylebox_override("panel",
			UIT.box(Color(0.06, 0.09, 0.22, 1.0), 14, 2, Color(0.3, 0.4, 0.8, 0.4)))
		plate.mouse_filter = Control.MOUSE_FILTER_IGNORE
		root.add_child(plate)
		var g := UIW.glyph("bubble", 80, Color(0.5, 0.62, 0.95, 0.8))
		g.position = Vector2(128, 130)
		root.add_child(g)
		var dev := UIW.lbl("قيد التطوير", UIT.SMALL, Color(1, 0.85, 0.55),
			HORIZONTAL_ALIGNMENT_CENTER)
		dev.position = Vector2(12, 236)
		dev.size = Vector2(312, 24)
		root.add_child(dev)
	root.add_child(art)
	var name_l := UIW.title(String(m["name"]), 28)
	name_l.position = Vector2(0, 360)
	name_l.size = Vector2(336, 42)
	root.add_child(name_l)
	var tag := Panel.new()
	tag.position = Vector2(96, 408)
	tag.size = Vector2(144, 38)
	tag.add_theme_stylebox_override("panel",
		UIT.box(Color(0.05, 0.08, 0.2, 0.95), 19, 2, UIT.TEAL if int(m["faction"]) == 0 else UIT.PURPLE))
	tag.mouse_filter = Control.MOUSE_FILTER_IGNORE
	root.add_child(tag)
	var tl := UIW.lbl(String(m["tag"]), UIT.SMALL, UIT.WHITE, HORIZONTAL_ALIGNMENT_CENTER)
	tl.position = Vector2(0, 8)
	tl.size = Vector2(144, 22)
	tag.add_child(tl)
	if not bool(m["built"]):
		var lock := UIW.lock_badge(56.0)
		lock.position = Vector2(336 - 74, 12)
		root.add_child(lock)
	var check := UIW.check_badge(44.0)
	check.name = "Check"
	check.position = Vector2(10, 10)
	check.visible = false
	root.add_child(check)
	var b := Button.new()
	b.flat = true
	b.size = Vector2(336, 470)
	b.focus_mode = Control.FOCUS_NONE
	b.pressed.connect(func() -> void: _select(i))
	root.add_child(b)
	return root


func _select(i: int) -> void:
	selected = i
	for k in cards.size():
		var c: Control = cards[k]
		var check := c.get_node_or_null("Check") as Control
		if check != null:
			check.visible = k == i
		c.modulate = Color(1, 1, 1, 1.0 if k == i else 0.72)
	note.visible = not bool(MAPS[i]["built"])
	if app != null:
		app.match_map = i
