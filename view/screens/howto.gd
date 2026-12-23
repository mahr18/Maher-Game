class_name HowToScreen
extends UIScreen
## How to play (art book #14): four steps that explain only the controls that
## exist. No new buttons, no new play style.

var step := 0
var step_nodes: Array = []
var dots: Array = []
var title_label: Label
var body_label: Label
var icon_holder: Control

const STEPS := [
	{"title": "الحركة", "body": "عصا اليسار تحرّكك في الغرفة", "icon": "user"},
	{"title": "إطلاق الفقاعات", "body": "زر الإطلاق الذهبي يمين الشاشة", "icon": "bubble"},
	{"title": "قفز واندفاع", "body": "قفز للصعود واندفاع للسرعة", "icon": "bolt"},
	{"title": "القدرة الخاصة", "body": "قيد التطوير حالياً", "icon": "star"},
]


func _build() -> void:
	make_backdrop("res://assets/ui/bg_bedroom.png", Color(0.14, 0.34, 0.85, 0.45))
	make_header("طريقة اللعب", "lobby")

	icon_holder = Control.new()
	icon_holder.position = Vector2((1600 - 220) * 0.5, 150)
	icon_holder.size = Vector2(220, 220)
	add_child(icon_holder)
	var disc := UIW.hex(220.0, Color(0.08, 0.14, 0.30, 0.9), UIT.TEAL, 4.0)
	icon_holder.add_child(disc)

	title_label = UIW.title("الحركة", 46)
	title_label.position = Vector2(0, 396)
	title_label.size = Vector2(1600, 62)
	add_child(title_label)
	body_label = UIW.lbl("", UIT.LABEL, UIT.GREY, HORIZONTAL_ALIGNMENT_CENTER)
	body_label.position = Vector2(0, 462)
	body_label.size = Vector2(1600, 34)
	add_child(body_label)

	# four step cards
	var x := 150.0
	for i in 4:
		var card := Panel.new()
		card.position = Vector2(x, 540)
		card.size = Vector2(300, 150)
		card.add_theme_stylebox_override("panel", UIT.card_style(0 if i % 2 == 0 else 1, true))
		card.mouse_filter = Control.MOUSE_FILTER_IGNORE
		add_child(card)
		var g := UIW.glyph(String(STEPS[i]["icon"]), 40, UIT.TEAL if i % 2 == 0 else UIT.PURPLE)
		g.position = Vector2(130, 20)
		card.add_child(g)
		var l := UIW.lbl(String(STEPS[i]["title"]), UIT.LABEL, UIT.WHITE, HORIZONTAL_ALIGNMENT_CENTER, true)
		l.position = Vector2(0, 74)
		l.size = Vector2(300, 30)
		card.add_child(l)
		var num := UIW.lbl(str(i + 1), UIT.SMALL, UIT.GREY, HORIZONTAL_ALIGNMENT_CENTER)
		num.position = Vector2(0, 112)
		num.size = Vector2(300, 22)
		card.add_child(num)
		var b := Button.new()
		b.flat = true
		b.size = Vector2(300, 150)
		b.focus_mode = Control.FOCUS_NONE
		b.pressed.connect(func() -> void: _goto(i))
		card.add_child(b)
		step_nodes.append(card)
		x += 320.0

	# dots + start
	var dx := (1600 - 4 * 34) * 0.5
	for i in 4:
		var d := Panel.new()
		d.position = Vector2(dx + i * 34, 716)
		d.size = Vector2(16, 16)
		d.add_theme_stylebox_override("panel", UIT.box(UIT.GOLD if i == 0 else Color(1, 1, 1, 0.25), 8))
		d.mouse_filter = Control.MOUSE_FILTER_IGNORE
		add_child(d)
		dots.append(d)

	var start := UIW.btn("ابدأ", "gold", Vector2(320, 76), 34, func() -> void: router.go("lobby"))
	start.position = Vector2((1600 - 320) * 0.5, 752)
	add_child(start)

	var foot := UIW.lbl("ساعد فريقك على الفوز في غرفة النوم", UIT.SMALL, UIT.GREY, HORIZONTAL_ALIGNMENT_CENTER)
	foot.position = Vector2(0, 846)
	foot.size = Vector2(1600, 24)
	add_child(foot)

	_goto(0)


func _goto(i: int) -> void:
	step = i
	title_label.text = String(STEPS[i]["title"])
	body_label.text = String(STEPS[i]["body"])
	for k in dots.size():
		(dots[k].get_theme_stylebox("panel") as StyleBoxFlat).bg_color = UIT.GOLD if k == i else Color(1, 1, 1, 0.25)
	for k in step_nodes.size():
		(step_nodes[k] as Control).modulate = Color(1, 1, 1, 1.0 if k == i else 0.6)
	for c in icon_holder.get_children():
		if c is UIGlyph:
			c.queue_free()
	var g := UIW.glyph(String(STEPS[i]["icon"]), 110, UIT.GOLD)
	g.position = Vector2(55, 55)
	icon_holder.add_child(g)
