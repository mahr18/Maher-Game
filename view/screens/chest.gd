class_name ChestScreen
extends UIScreen
## Reward chest (art book #19): open gold chest spilling coins, gems and
## bubbles, the two characters cheering, four reward cards, CLAIM. The chest
## economy is not built yet, so claiming changes nothing and says so.

var note: Label
var t := 0.0
var chest: Control
var burst: Control


func _build() -> void:
	make_backdrop("res://assets/ui/bg_bedroom.png", Color(0.45, 0.32, 0.10, 0.5))
	backdrop.glow_at = Vector2(0.5, 0.42)

	var title := UIW.title("صندوق المكافآت", UIT.H1, UIT.GOLD)
	title.position = Vector2(0, 16)
	title.size = Vector2(1600, 90)
	add_child(title)

	burst = Control.new()
	burst.set_anchors_preset(Control.PRESET_FULL_RECT)
	burst.mouse_filter = Control.MOUSE_FILTER_IGNORE
	burst.draw.connect(_draw_burst)
	add_child(burst)

	# chest: a gold hex body with a lid
	chest = Control.new()
	chest.position = Vector2((1600 - 320) * 0.5, 200)
	chest.size = Vector2(320, 280)
	add_child(chest)
	var body := Panel.new()
	body.position = Vector2(20, 120)
	body.size = Vector2(280, 150)
	body.add_theme_stylebox_override("panel",
		UIT.box(Color("C8862A"), 22, 6, UIT.GOLD))
	body.mouse_filter = Control.MOUSE_FILTER_IGNORE
	chest.add_child(body)
	var lid := Panel.new()
	lid.position = Vector2(10, 40)
	lid.size = Vector2(300, 90)
	lid.add_theme_stylebox_override("panel",
		UIT.box(Color("E0A33C"), 26, 6, UIT.GOLD))
	lid.mouse_filter = Control.MOUSE_FILTER_IGNORE
	chest.add_child(lid)
	var lock := UIW.glyph("lock", 40, UIT.GOLD_DEEP)
	lock.position = Vector2(140, 140)
	chest.add_child(lock)

	var fly := UIW.tex("res://assets/ui/chars/fly_hero.png", Vector2(320, 320))
	fly.position = Vector2(170, 260)
	add_child(fly)
	var mosq := UIW.tex("res://assets/ui/chars/mosquito_hero.png", Vector2(320, 320))
	mosq.position = Vector2(1110, 260)
	UIW.flip(mosq)
	add_child(mosq)

	# reward cards
	var rewards := [["coin", "+500 عملة"], ["gem", "+20 جوهرة"],
		["bubble", "فقاعات قوس قزح"], ["crown", "التاج الذهبي"]]
	var x := 420.0
	for r in rewards:
		var card := Panel.new()
		card.position = Vector2(x, 600)
		card.size = Vector2(180, 180)
		card.add_theme_stylebox_override("panel", UIT.card_style(0, true))
		card.mouse_filter = Control.MOUSE_FILTER_IGNORE
		add_child(card)
		var g := UIW.glyph(String(r[0]), 56, UIT.GOLD)
		g.position = Vector2(62, 30)
		card.add_child(g)
		var l := UIW.lbl(String(r[1]), UIT.SMALL, UIT.WHITE, HORIZONTAL_ALIGNMENT_CENTER, true)
		l.position = Vector2(0, 110)
		l.size = Vector2(180, 50)
		l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		card.add_child(l)
		x += 196.0

	var claim := UIW.btn("استلم", "gold", Vector2(360, 80), 34, func() -> void: _claim())
	claim.position = Vector2((1600 - 360) * 0.5, 796)
	add_child(claim)

	note = UIW.lbl("الصندوق قيد التطوير — الاستلام لا يضيف مكافآت بعد", UIT.SMALL,
		Color(1, 0.85, 0.55), HORIZONTAL_ALIGNMENT_CENTER)
	note.position = Vector2(400, 690)
	note.size = Vector2(800, 24)
	add_child(note)

	var close := UIW.icon_button("close", 60.0, func() -> void: router.go("lobby"), "panel")
	close.position = Vector2(1520, 20)
	add_child(close)


func tick(delta: float) -> void:
	t += delta
	if chest != null:
		chest.position.y = 200.0 + sin(t * 2.0) * 6.0
	if burst != null:
		burst.queue_redraw()


func _draw_burst() -> void:
	var c := Vector2(800, 330)
	for i in 18:
		var seed := float(i) * 0.618
		var rise := fmod(t * 0.5 + seed, 1.0)
		var x := c.x + sin(seed * 31.0) * 260.0 * rise
		var y := c.y - rise * 420.0
		var col := UIT.GOLD if i % 3 == 0 else (UIT.TEAL if i % 3 == 1 else UIT.PURPLE)
		burst.draw_circle(Vector2(x, y), 7.0 - rise * 3.0, Color(col.r, col.g, col.b, 1.0 - rise))


func _claim() -> void:
	note.text = "الاستلام قيد التطوير — لم تُضف مكافآت"
