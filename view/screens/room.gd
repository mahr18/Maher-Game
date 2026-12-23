class_name RoomScreen
extends UIScreen
## Create / join room (art book #12). Settings on the left, the two team
## columns on the right, CREATE at the bottom. Local room only: the online
## join is not built, and the screen says so.

var tab := 0
var team_size := 4
var create_btn: Button
var note: Label
var slots: Array = []
var seg_buttons: Array = []


func _build() -> void:
	make_backdrop("res://assets/ui/bg_bedroom.png", Color(0.14, 0.34, 0.85, 0.45))

	# tabs
	var tab_create := UIW.btn("إنشاء غرفة", "teal", Vector2(280, 58), 24, func() -> void: set_tab(0))
	tab_create.position = Vector2(430, 22)
	add_child(tab_create)
	var tab_join := UIW.btn("انضمام لغرفة", "panel", Vector2(280, 58), 24, func() -> void: set_tab(1))
	tab_join.position = Vector2(720, 22)
	add_child(tab_join)
	seg_buttons = [tab_create, tab_join]
	var back := UIW.icon_button("arrow_forward", 62.0, func() -> void: router.go("lobby"), "panel")
	back.position = Vector2(28, 20)
	add_child(back)

	# ---- left: room settings -------------------------------------------
	var sp := Panel.new()
	sp.position = Vector2(60, 110)
	sp.size = Vector2(420, 600)
	sp.add_theme_stylebox_override("panel", UIT.panel_style(0, 0.9))
	sp.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(sp)
	var st := UIW.lbl("إعدادات الغرفة", UIT.LABEL, UIT.WHITE, HORIZONTAL_ALIGNMENT_RIGHT, true)
	st.position = Vector2(0, 16)
	st.size = Vector2(420, 34)
	sp.add_child(st)

	_field(sp, 66, "اسم الغرفة", "غرفة " + SampleData.PLAYER_NAME)
	_dropdown(sp, 156, "الوضع", "معركة فريق", func() -> void: router.go("mode"))
	_dropdown(sp, 246, "الخريطة", "غرفة النوم", func() -> void: router.go("map"))

	var pl := UIW.lbl("اللاعبون", UIT.SMALL, UIT.GREY, HORIZONTAL_ALIGNMENT_RIGHT)
	pl.position = Vector2(28, 336)
	pl.size = Vector2(360, 24)
	sp.add_child(pl)
	var sx := 268.0
	for i in 3:
		var label: String = ["2v2", "4v4", "6v6"][i]
		var b := UIW.btn(label, "panel", Vector2(108, 48), 20,
			func() -> void: set_team_size([2, 4, 6][i]))
		b.position = Vector2(sx, 362)
		sp.add_child(b)
		seg_buttons.append(b)
		sx -= 116.0

	# private toggle
	var prl := UIW.lbl("غرفة خاصة", UIT.SMALL, UIT.GREY, HORIZONTAL_ALIGNMENT_RIGHT)
	prl.position = Vector2(28, 428)
	prl.size = Vector2(240, 24)
	sp.add_child(prl)
	var tg := Panel.new()
	tg.position = Vector2(28, 452)
	tg.size = Vector2(76, 34)
	tg.add_theme_stylebox_override("panel", UIT.box(UIT.GREEN, 17, 2, Color(1, 1, 1, 0.6)))
	tg.mouse_filter = Control.MOUSE_FILTER_IGNORE
	sp.add_child(tg)
	var knob := Panel.new()
	knob.position = Vector2(46, 4)
	knob.size = Vector2(26, 26)
	knob.add_theme_stylebox_override("panel", UIT.box(Color.WHITE, 13))
	knob.mouse_filter = Control.MOUSE_FILTER_IGNORE
	tg.add_child(knob)
	var on := UIW.lbl("مفعّل", UIT.TINY, UIT.GREEN, HORIZONTAL_ALIGNMENT_LEFT)
	on.position = Vector2(114, 458)
	on.size = Vector2(100, 20)
	sp.add_child(on)

	_field(sp, 512, "كلمة سر الغرفة", "1234")

	# ---- right: room players -------------------------------------------
	var rp := Panel.new()
	rp.position = Vector2(520, 110)
	rp.size = Vector2(1020, 600)
	rp.add_theme_stylebox_override("panel", UIT.panel_style(1, 0.9))
	rp.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(rp)
	var rt := UIW.title("لاعبو الغرفة", 30)
	rt.position = Vector2(0, 12)
	rt.size = Vector2(1020, 44)
	rp.add_child(rt)
	var col_titles := ["الذباب", "الناموس"]
	for c in 2:
		var hdr := Panel.new()
		hdr.position = Vector2(40 + c * 490, 66)
		hdr.size = Vector2(460, 46)
		hdr.add_theme_stylebox_override("panel",
			UIT.box(UIT.TEAL_DEEP if c == 0 else UIT.PURPLE_DEEP, 14, 2,
				UIT.TEAL if c == 0 else UIT.PURPLE))
		hdr.mouse_filter = Control.MOUSE_FILTER_IGNORE
		rp.add_child(hdr)
		var hl := UIW.lbl(col_titles[c], UIT.LABEL, UIT.WHITE, HORIZONTAL_ALIGNMENT_CENTER, true)
		hl.position = Vector2(0, 8)
		hl.size = Vector2(460, 30)
		hdr.add_child(hl)
		for i in 4:
			var slot := Panel.new()
			slot.position = Vector2(40 + c * 490, 124 + i * 92)
			slot.size = Vector2(460, 82)
			var filled: bool = i == 0
			slot.add_theme_stylebox_override("panel",
				UIT.box(Color(0.05, 0.09, 0.22, 0.9), 16, 2,
					Color(0.3, 0.85, 0.95, 0.55) if c == 0 else Color(0.6, 0.4, 1.0, 0.55)))
			slot.mouse_filter = Control.MOUSE_FILTER_IGNORE
			rp.add_child(slot)
			if filled:
				var av := UIW.avatar("res://assets/ui/chars/avatar_" + ("fly" if c == 0 else "mosq") + ".png", 62)
				av.position = Vector2(12, 10)
				slot.add_child(av)
				var nm := UIW.lbl(SampleData.PLAYER_NAME if c == 0 else "StingKing", UIT.LABEL, UIT.WHITE,
					HORIZONTAL_ALIGNMENT_LEFT, true)
				nm.position = Vector2(88, 26)
				nm.size = Vector2(240, 30)
				slot.add_child(nm)
				var dt := Panel.new()
				dt.position = Vector2(88, 58)
				dt.size = Vector2(12, 12)
				dt.add_theme_stylebox_override("panel", UIT.box(UIT.GREEN, 6))
				dt.mouse_filter = Control.MOUSE_FILTER_IGNORE
				slot.add_child(dt)
			else:
				var plus := UIW.glyph("plus", 34, Color(0.35, 0.9, 1.0) if c == 0 else Color(0.7, 0.55, 1.0))
				plus.position = Vector2(213, 24)
				slot.add_child(plus)
			slots.append(slot)

	create_btn = UIW.btn("إنشاء", "gold", Vector2(420, 88), 40, func() -> void: _create())
	create_btn.position = Vector2(620, 736)
	add_child(create_btn)
	var inv := UIW.btn("دعوة أصدقاء", "purple", Vector2(240, 60), 22, func() -> void: router.go("friends"))
	inv.position = Vector2(1310, 748)
	add_child(inv)

	note = UIW.lbl("الغرفة محلية: الانضمام عبر الإنترنت قيد التطوير", UIT.SMALL,
		Color(1, 0.85, 0.55), HORIZONTAL_ALIGNMENT_CENTER)
	note.position = Vector2(300, 842)
	note.size = Vector2(1000, 24)
	add_child(note)

	set_tab(0)
	set_team_size(4)


func _field(parent: Control, y: float, label: String, value: String) -> void:
	var l := UIW.lbl(label, UIT.SMALL, UIT.GREY, HORIZONTAL_ALIGNMENT_RIGHT)
	l.position = Vector2(28, y)
	l.size = Vector2(360, 24)
	parent.add_child(l)
	var f := Panel.new()
	f.position = Vector2(28, y + 24)
	f.size = Vector2(364, 50)
	f.add_theme_stylebox_override("panel",
		UIT.box(Color(0.04, 0.07, 0.18, 0.95), 14, 2, Color(0.3, 0.45, 0.85, 0.6)))
	f.mouse_filter = Control.MOUSE_FILTER_IGNORE
	parent.add_child(f)
	var v := UIW.lbl(value, UIT.BODY, UIT.WHITE, HORIZONTAL_ALIGNMENT_RIGHT)
	v.position = Vector2(16, 12)
	v.size = Vector2(300, 26)
	f.add_child(v)
	var g := UIW.glyph("pencil", 20, UIT.GREY)
	g.position = Vector2(330, 15)
	f.add_child(g)


func _dropdown(parent: Control, y: float, label: String, value: String, cb: Callable) -> void:
	var l := UIW.lbl(label, UIT.SMALL, UIT.GREY, HORIZONTAL_ALIGNMENT_RIGHT)
	l.position = Vector2(28, y)
	l.size = Vector2(360, 24)
	parent.add_child(l)
	var b := UIW.btn(value, "panel", Vector2(364, 50), 20, cb)
	b.position = Vector2(28, y + 24)
	parent.add_child(b)
	var g := UIW.glyph("chevron_down", 20, UIT.WHITE)
	g.position = Vector2(14, 15)
	b.add_child(g)


func set_tab(t: int) -> void:
	tab = t
	var on := UIT.ghost_button_style("teal")
	var off := UIT.ghost_button_style("panel")
	seg_buttons[0].add_theme_stylebox_override("normal", on if t == 0 else off)
	seg_buttons[0].add_theme_stylebox_override("hover", on if t == 0 else off)
	seg_buttons[1].add_theme_stylebox_override("normal", on if t == 1 else off)
	seg_buttons[1].add_theme_stylebox_override("hover", on if t == 1 else off)
	create_btn.text = "إنشاء" if t == 0 else "انضمام"
	if t == 1:
		note.text = "الانضمام بكود غرفة قيد التطوير — الغرف الحالية محلية"
	else:
		note.text = "الغرفة محلية: الانضمام عبر الإنترنت قيد التطوير"


func set_team_size(n: int) -> void:
	team_size = n
	var on := UIT.ghost_button_style("teal")
	var off := UIT.ghost_button_style("panel")
	for i in 3:
		var b: Button = seg_buttons[2 + i]
		var active: bool = [2, 4, 6][i] == n
		b.add_theme_stylebox_override("normal", on if active else off)
		b.add_theme_stylebox_override("hover", on if active else off)
		b.add_theme_stylebox_override("pressed", on if active else off)
	if n == 6:
		note.text = "٦ ضد ٦ قيد التطوير — المتاح الآن ٢ ضد ٢ و٤ ضد ٤"


func _create() -> void:
	if tab == 1:
		note.text = "الانضمام بكود غرفة قيد التطوير"
		return
	if team_size == 6:
		note.text = "٦ ضد ٦ قيد التطوير — المتاح الآن ٢ ضد ٢ و٤ ضد ٤"
		return
	if app != null:
		app.pending_team_size = team_size
	router.go("search")
