class_name ClanScreen
extends UIScreen
## Clan (art book #26): emblem and level on the left, members with roles in the
## middle, clan war on the right, chat at the bottom. Local shell.

var note: Label


func _build() -> void:
	make_backdrop("res://assets/ui/bg_bedroom.png", Color(0.18, 0.30, 0.85, 0.45))
	make_header("الكلان", "lobby")

	# emblem card
	var ec := Panel.new()
	ec.position = Vector2(40, 110)
	ec.size = Vector2(420, 420)
	ec.add_theme_stylebox_override("panel", UIT.panel_style(1, 0.92))
	ec.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(ec)
	var emb := UIW.hex(180.0, UIT.PURPLE_DEEP, UIT.GOLD, 5.0)
	emb.position = Vector2(120, 24)
	ec.add_child(emb)
	var eg := UIW.glyph("crown", 80, UIT.GOLD)
	eg.position = Vector2(170, 74)
	ec.add_child(eg)
	var ct := UIW.title("Buzz Legends", 30)
	ct.position = Vector2(0, 216)
	ct.size = Vector2(420, 42)
	ec.add_child(ct)
	var lvl := UIW.lbl("كلان المستوى 7", UIT.BODY, UIT.GOLD, HORIZONTAL_ALIGNMENT_CENTER, true)
	lvl.position = Vector2(0, 262)
	lvl.size = Vector2(420, 26)
	ec.add_child(lvl)
	var mem := UIW.lbl("الأعضاء 24 / 30", UIT.SMALL, UIT.GREY, HORIZONTAL_ALIGNMENT_CENTER)
	mem.position = Vector2(0, 296)
	mem.size = Vector2(420, 22)
	ec.add_child(mem)
	var xp := UIW.bar(7850, 12000, UIT.PURPLE, 340, 16)
	xp.position = Vector2(40, 328)
	ec.add_child(xp)
	var xpl := UIW.lbl("7,850 / 12,000", UIT.TINY, UIT.GREY, HORIZONTAL_ALIGNMENT_CENTER)
	xpl.position = Vector2(0, 350)
	xpl.size = Vector2(420, 20)
	ec.add_child(xpl)
	var slogan := UIW.lbl("معاً نطن", UIT.BODY, UIT.WHITE, HORIZONTAL_ALIGNMENT_CENTER, true)
	slogan.position = Vector2(0, 374)
	slogan.size = Vector2(420, 26)
	ec.add_child(slogan)

	# members list
	var ml := Panel.new()
	ml.position = Vector2(480, 110)
	ml.size = Vector2(560, 600)
	ml.add_theme_stylebox_override("panel", UIT.panel_style(-1, 0.9))
	ml.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(ml)
	var mt := UIW.lbl("الأعضاء", UIT.LABEL, UIT.WHITE, HORIZONTAL_ALIGNMENT_CENTER, true)
	mt.position = Vector2(0, 12)
	mt.size = Vector2(560, 30)
	ml.add_child(mt)
	var y := 52.0
	for m in SampleData.CLAN_MEMBERS:
		var row := Panel.new()
		row.position = Vector2(16, y)
		row.size = Vector2(528, 82)
		row.add_theme_stylebox_override("panel",
			UIT.box(Color(0.06, 0.10, 0.24, 0.9), 14, 1, Color(0.3, 0.45, 0.9, 0.5)))
		row.mouse_filter = Control.MOUSE_FILTER_IGNORE
		ml.add_child(row)
		var av := UIW.avatar("res://assets/ui/chars/avatar_fly.png", 54)
		av.position = Vector2(10, 14)
		row.add_child(av)
		var nm := UIW.lbl(String(m["name"]), UIT.BODY, UIT.WHITE, HORIZONTAL_ALIGNMENT_RIGHT, true)
		nm.position = Vector2(280, 14)
		nm.size = Vector2(200, 26)
		row.add_child(nm)
		var role := UIW.lbl(String(m["role"]), UIT.SMALL, UIT.GOLD, HORIZONTAL_ALIGNMENT_RIGHT)
		role.position = Vector2(280, 44)
		role.size = Vector2(200, 22)
		row.add_child(role)
		var dot := Panel.new()
		dot.position = Vector2(500, 34)
		dot.size = Vector2(14, 14)
		dot.add_theme_stylebox_override("panel",
			UIT.box(UIT.GREEN if bool(m["online"]) else Color(0.4, 0.44, 0.55), 7))
		dot.mouse_filter = Control.MOUSE_FILTER_IGNORE
		row.add_child(dot)
		y += 90.0

	# clan war card
	var cw := Panel.new()
	cw.position = Vector2(1060, 110)
	cw.size = Vector2(500, 300)
	cw.add_theme_stylebox_override("panel", UIT.panel_style(0, 0.92))
	cw.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(cw)
	var cwt := UIW.lbl("حرب الكلان", UIT.LABEL, UIT.WHITE, HORIZONTAL_ALIGNMENT_CENTER, true)
	cwt.position = Vector2(0, 16)
	cwt.size = Vector2(500, 30)
	cw.add_child(cwt)
	var score := UIW.lbl("18 - 14", UIT.H1, UIT.GOLD, HORIZONTAL_ALIGNMENT_CENTER, true)
	score.position = Vector2(0, 60)
	score.size = Vector2(500, 70)
	cw.add_child(score)
	var timer := UIW.lbl("باقي 2 يوم", UIT.BODY, UIT.GREY, HORIZONTAL_ALIGNMENT_CENTER)
	timer.position = Vector2(0, 140)
	timer.size = Vector2(500, 26)
	cw.add_child(timer)
	var battle := UIW.btn("حارب", "gold", Vector2(260, 64), 24, func() -> void: _not_built())
	battle.position = Vector2(120, 190)
	cw.add_child(battle)

	# donate + clan shop
	var don := UIW.btn("تبرّع", "panel", Vector2(240, 60), 22, func() -> void: _not_built())
	don.position = Vector2(1060, 430)
	add_child(don)
	var shop := UIW.btn("متجر الكلان", "panel", Vector2(240, 60), 22, func() -> void: _not_built())
	shop.position = Vector2(1320, 430)
	add_child(shop)

	# clan chat
	var chat := Panel.new()
	chat.position = Vector2(1060, 510)
	chat.size = Vector2(500, 200)
	chat.add_theme_stylebox_override("panel", UIT.panel_style(-1, 0.9))
	chat.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(chat)
	var msg := UIW.lbl("BuzzQueen: جاهزون لحرب الكلان؟", UIT.SMALL, UIT.GREY, HORIZONTAL_ALIGNMENT_RIGHT)
	msg.position = Vector2(20, 20)
	msg.size = Vector2(460, 24)
	chat.add_child(msg)
	var input := Panel.new()
	input.position = Vector2(20, 130)
	input.size = Vector2(380, 52)
	input.add_theme_stylebox_override("panel",
		UIT.box(Color(0.04, 0.07, 0.18, 0.95), 16, 2, Color(0.3, 0.45, 0.85, 0.6)))
	input.mouse_filter = Control.MOUSE_FILTER_IGNORE
	chat.add_child(input)
	var il := UIW.lbl("اكتب رسالة", UIT.BODY, UIT.GREY, HORIZONTAL_ALIGNMENT_RIGHT)
	il.position = Vector2(16, 12)
	il.size = Vector2(340, 26)
	input.add_child(il)
	var send := UIW.icon_button("send", 52.0, func() -> void: _not_built(), "purple")
	send.position = Vector2(420, 130)
	chat.add_child(send)

	note = UIW.lbl("الكلان تجريبي — الشات والحرب يحتاجان خادماً", UIT.SMALL,
		Color(1, 0.85, 0.55), HORIZONTAL_ALIGNMENT_CENTER)
	note.position = Vector2(400, 806)
	note.size = Vector2(800, 24)
	add_child(note)


func _not_built() -> void:
	dev_notice("")


