class_name ProfileScreen
extends UIScreen
## Profile (art book #28): picture, level, rank, stats, badges, season tier and
## favourite fighter. Stats are the file's sample numbers; no account server.

func _build() -> void:
	make_backdrop("res://assets/ui/bg_bedroom.png", Color(0.14, 0.34, 0.85, 0.45))
	make_header("الملف الشخصي", "lobby")

	# left card
	var lp := Panel.new()
	lp.position = Vector2(60, 110)
	lp.size = Vector2(440, 700)
	lp.add_theme_stylebox_override("panel", UIT.panel_style(0, 0.92))
	lp.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(lp)
	var av := UIW.avatar("res://assets/ui/chars/avatar_fly.png", 150)
	av.position = Vector2(145, 24)
	lp.add_child(av)
	var nm := UIW.title(Player.player_name, 34)
	nm.position = Vector2(0, 190)
	nm.size = Vector2(440, 46)
	lp.add_child(nm)
	var lv := UIW.lbl("المستوى " + str(Player.level), UIT.BODY, UIT.TEAL, HORIZONTAL_ALIGNMENT_CENTER, true)
	lv.position = Vector2(0, 240)
	lv.size = Vector2(440, 26)
	lp.add_child(lv)
	var xp := UIW.bar(2450, 3000, UIT.TEAL, 380, 16)
	xp.position = Vector2(30, 274)
	lp.add_child(xp)
	var xpl := UIW.lbl(_num(Player.xp) + " / " + _num(Player.xp_next), UIT.TINY, UIT.GREY, HORIZONTAL_ALIGNMENT_CENTER)
	xpl.position = Vector2(0, 296)
	xpl.size = Vector2(440, 20)
	lp.add_child(xpl)
	var rank := UIW.lbl("رتبة ذهبية", UIT.LABEL, UIT.GOLD, HORIZONTAL_ALIGNMENT_CENTER, true)
	rank.position = Vector2(0, 326)
	rank.size = Vector2(440, 30)
	lp.add_child(rank)
	var en := UIW.btn("تعديل الاسم", "panel", Vector2(180, 50), 18, func() -> void: _not_built())
	en.position = Vector2(30, 372)
	lp.add_child(en)
	var ca := UIW.btn("تغيير الصورة", "panel", Vector2(180, 50), 18, func() -> void: _not_built())
	ca.position = Vector2(230, 372)
	lp.add_child(ca)

	# stats panel
	var sp := Panel.new()
	sp.position = Vector2(30, 440)
	sp.size = Vector2(380, 180)
	sp.add_theme_stylebox_override("panel",
		UIT.box(Color(0.04, 0.07, 0.18, 0.95), 16, 2, Color(0.3, 0.45, 0.9, 0.5)))
	sp.mouse_filter = Control.MOUSE_FILTER_IGNORE
	lp.add_child(sp)
	var st := UIW.lbl("الإحصاءات", UIT.BODY, UIT.GOLD, HORIZONTAL_ALIGNMENT_CENTER, true)
	st.position = Vector2(0, 10)
	st.size = Vector2(380, 26)
	sp.add_child(st)
	var stats := [["انتصارات", str(Player.wins)], ["مباريات", str(Player.matches)],
		["نسبة الفوز", str(Player.best_win_pct) + "%"], ["أفضل لاعب", str(Player.best_player)]]
	var sy := 44.0
	for s in stats:
		var k := UIW.lbl(String(s[0]), UIT.SMALL, UIT.GREY, HORIZONTAL_ALIGNMENT_RIGHT)
		k.position = Vector2(200, sy)
		k.size = Vector2(150, 22)
		sp.add_child(k)
		var v := UIW.lbl(String(s[1]), UIT.SMALL, UIT.WHITE, HORIZONTAL_ALIGNMENT_LEFT, true)
		v.position = Vector2(30, sy)
		v.size = Vector2(150, 22)
		sp.add_child(v)
		sy += 32.0

	# badges
	var bp := Panel.new()
	bp.position = Vector2(30, 636)
	bp.size = Vector2(380, 52)
	bp.add_theme_stylebox_override("panel",
		UIT.box(Color(0.04, 0.07, 0.18, 0.95), 14, 2, Color(0.3, 0.45, 0.9, 0.5)))
	bp.mouse_filter = Control.MOUSE_FILTER_IGNORE
	lp.add_child(bp)
	var bl := UIW.lbl("الشارات", UIT.SMALL, UIT.GREY, HORIZONTAL_ALIGNMENT_RIGHT)
	bl.position = Vector2(240, 14)
	bl.size = Vector2(120, 24)
	bp.add_child(bl)
	for i in 3:
		var g := UIW.glyph("star", 28, UIT.GOLD if i < 2 else Color(0.4, 0.42, 0.52))
		g.position = Vector2(150 - i * 36, 12)
		bp.add_child(g)
	if true:
		var lk := UIW.lock_badge(28.0)
		lk.position = Vector2(78, 12)
		bp.add_child(lk)

	# right: season tier + favourite fighter
	var rp := Panel.new()
	rp.position = Vector2(540, 110)
	rp.size = Vector2(1000, 700)
	rp.add_theme_stylebox_override("panel", UIT.panel_style(1, 0.9))
	rp.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(rp)
	var tier := UIW.lbl("الموسم 1 - المرحلة 8", UIT.LABEL, UIT.WHITE, HORIZONTAL_ALIGNMENT_RIGHT, true)
	tier.position = Vector2(40, 20)
	tier.size = Vector2(920, 30)
	rp.add_child(tier)
	var tbar := UIW.bar(8, 12, UIT.PURPLE, 920, 20)
	tbar.position = Vector2(40, 60)
	rp.add_child(tbar)
	var fav := UIW.lbl("المقاتل المفضل", UIT.LABEL, UIT.GOLD, HORIZONTAL_ALIGNMENT_RIGHT, true)
	fav.position = Vector2(40, 104)
	fav.size = Vector2(920, 30)
	rp.add_child(fav)
	var fly := UIW.tex("res://assets/ui/chars/fly_front.png", Vector2(460, 460))
	fly.position = Vector2(60, 140)
	rp.add_child(fly)
	var mw := UIW.lbl("انتصارات بالناموسة 47", UIT.BODY, UIT.GREY, HORIZONTAL_ALIGNMENT_RIGHT)
	mw.position = Vector2(540, 200)
	mw.size = Vector2(420, 26)
	rp.add_child(mw)
	var mosq := UIW.tex("res://assets/ui/chars/mosquito_front.png", Vector2(280, 280))
	mosq.position = Vector2(640, 240)
	UIW.flip(mosq)
	rp.add_child(mosq)

	# Player-facing, and true: there is no account server yet, and progress now
	# really does survive a restart on this device.
	var note := UIW.lbl("وضع تجريبي — تقدمك محفوظ على هذا الجهاز", UIT.SMALL,
		Color(0.72, 0.95, 1.0), HORIZONTAL_ALIGNMENT_CENTER)
	note.position = Vector2(400, 830)
	note.size = Vector2(800, 24)
	add_child(note)


func _not_built() -> void:
	dev_notice("")


static func _num(v: int) -> String:
	## 2450 -> "2,450"
	var t := str(absi(v))
	var out := ""
	var c := 0
	for i in range(t.length() - 1, -1, -1):
		out = t[i] + out
		c += 1
		if c % 3 == 0 and i > 0:
			out = "," + out
	return ("-" if v < 0 else "") + out
