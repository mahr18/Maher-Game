class_name ShopScreen
extends UIScreen
## Shop (art book #20): tab bar, six item cards with prices and state tags, and
## the bundle card on the side. Nothing is for sale yet and the screen says so.

var tab := 0
var tab_buttons: Array = []
var note: Label


func _build() -> void:
	make_backdrop("res://assets/ui/bg_bedroom.png", Color(0.14, 0.34, 0.85, 0.45))
	make_header("المتجر", "lobby", true)

	var names := ["السكنات", "الأسلحة", "الفقاعات", "العملات", "الجواهر"]
	# RTL: the first tab sits at the right end of the row and the row runs leftwards
	var x := 300.0 + 180.0 * 4
	for i in 5:
		var b := UIW.btn(names[i], "panel", Vector2(170, 50), 20,
			func() -> void: _set_tab(i))
		b.position = Vector2(x, 26)
		add_child(b)
		tab_buttons.append(b)
		x -= 180.0

	# item grid
	var gx := 60.0
	var gy := 116.0
	for i in SampleData.SHOP_ITEMS.size():
		var it: Dictionary = SampleData.SHOP_ITEMS[i]
		var card := Panel.new()
		card.position = Vector2(gx, gy)
		card.size = Vector2(320, 300)
		card.add_theme_stylebox_override("panel", UIT.card_style(int(it["faction"]), true))
		card.mouse_filter = Control.MOUSE_FILTER_IGNORE
		add_child(card)
		var art := UIW.tex("res://assets/ui/chars/" +
			("fly_front.png" if int(it["faction"]) == 0 else "mosquito_front.png"),
			Vector2(210, 160))
		art.position = Vector2(55, 8)
		card.add_child(art)
		if String(it["tag"]) != "":
			var tag := Panel.new()
			tag.position = Vector2(12, 12)
			tag.size = Vector2(84, 32)
			tag.add_theme_stylebox_override("panel",
				UIT.box(UIT.RED if String(it["tag"]) == "رائج" else UIT.GREEN, 10))
			tag.mouse_filter = Control.MOUSE_FILTER_IGNORE
			card.add_child(tag)
			var tl := UIW.lbl(String(it["tag"]), UIT.TINY, UIT.WHITE, HORIZONTAL_ALIGNMENT_CENTER, true)
			tl.position = Vector2(0, 6)
			tl.size = Vector2(84, 20)
			tag.add_child(tl)
		var nm := UIW.lbl(String(it["name"]), UIT.BODY, UIT.WHITE, HORIZONTAL_ALIGNMENT_CENTER, true)
		nm.position = Vector2(0, 174)
		nm.size = Vector2(320, 26)
		card.add_child(nm)
		var price := Panel.new()
		price.position = Vector2(40, 208)
		price.size = Vector2(240, 42)
		price.add_theme_stylebox_override("panel",
			UIT.box(Color(0.04, 0.07, 0.18, 0.95), 21, 2, UIT.GOLD))
		price.mouse_filter = Control.MOUSE_FILTER_IGNORE
		card.add_child(price)
		var pl := UIW.lbl(String(it["price"]), UIT.SMALL, UIT.GOLD, HORIZONTAL_ALIGNMENT_CENTER, true)
		pl.position = Vector2(0, 9)
		pl.size = Vector2(240, 24)
		price.add_child(pl)
		var buy := UIW.btn("قيد التطوير", "panel", Vector2(240, 40), 16, func() -> void: _not_built())
		buy.position = Vector2(40, 254)
		card.add_child(buy)
		gx += 340.0
		if i % 3 == 2:
			gx = 60.0
			gy += 320.0

	# bundle card on the right edge
	var bundle := Panel.new()
	bundle.position = Vector2(1100, 116)
	bundle.size = Vector2(440, 620)
	bundle.add_theme_stylebox_override("panel", UIT.panel_style(1, 0.92))
	bundle.get_theme_stylebox("panel").border_color = UIT.GOLD
	bundle.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(bundle)
	var bt := UIW.title("حزمة كبرى", 34)
	bt.position = Vector2(0, 20)
	bt.size = Vector2(440, 46)
	bundle.add_child(bt)
	var off := UIW.lbl("خصم ٥٠٪", UIT.H3, UIT.GOLD, HORIZONTAL_ALIGNMENT_CENTER, true)
	off.position = Vector2(0, 76)
	off.size = Vector2(440, 40)
	bundle.add_child(off)
	var old := UIW.lbl("5,500", UIT.BODY, UIT.GREY, HORIZONTAL_ALIGNMENT_CENTER)
	old.position = Vector2(0, 126)
	old.size = Vector2(440, 26)
	bundle.add_child(old)
	var newp := UIW.lbl("2,750", UIT.H1, UIT.GOLD, HORIZONTAL_ALIGNMENT_CENTER, true)
	newp.position = Vector2(0, 156)
	newp.size = Vector2(440, 70)
	bundle.add_child(newp)
	var art2 := UIW.tex("res://assets/ui/chars/fly_hero.png", Vector2(240, 240))
	art2.position = Vector2(30, 240)
	bundle.add_child(art2)
	var art3 := UIW.tex("res://assets/ui/chars/mosquito_hero.png", Vector2(200, 200))
	art3.position = Vector2(230, 280)
	UIW.flip(art3)
	bundle.add_child(art3)
	var buyb := UIW.btn("قيد التطوير", "gold", Vector2(360, 66), 26, func() -> void: _not_built())
	buyb.position = Vector2(40, 520)
	bundle.add_child(buyb)

	note = UIW.lbl("المتجر قيد التطوير — لا شراء ولا خصم عملات", UIT.SMALL,
		Color(1, 0.85, 0.55), HORIZONTAL_ALIGNMENT_CENTER)
	note.position = Vector2(60, 800)
	note.size = Vector2(1000, 26)
	add_child(note)
	_set_tab(0)


func _set_tab(i: int) -> void:
	tab = i
	var on := UIT.gold_button_style(false)
	var off := UIT.ghost_button_style("panel")
	for k in tab_buttons.size():
		var b: Button = tab_buttons[k]
		b.add_theme_stylebox_override("normal", on if k == i else off)
		b.add_theme_stylebox_override("hover", on if k == i else off)
		b.add_theme_stylebox_override("pressed", on if k == i else off)
		b.add_theme_color_override("font_color", UIT.INK if k == i else UIT.WHITE)


func _not_built() -> void:
	dev_notice("")


