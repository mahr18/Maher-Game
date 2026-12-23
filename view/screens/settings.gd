class_name SettingsScreen
extends UIScreen
## Settings (art book #29). The graphics panel is wired to real engine options:
## quality scales the 3D viewport, FPS caps the engine, shadows and anti-aliasing
## toggle, brightness maps to the environment adjustment, effects scale the VFX.

var tab := 0
var tabs: Array = []
var body: Control
var values := {
	"quality": 2,      # 0 low, 1 medium, 2 high, 3 ultra
	"fps": 60,
	"shadows": true,
	"effects": 0.8,
	"brightness": 1.0,
	"aa": true,
	"volume": 0.8,
	"sensitivity": 0.55,
}


func _build() -> void:
	make_backdrop("res://assets/ui/bg_bedroom.png", Color(0.12, 0.30, 0.80, 0.45))
	make_header("الإعدادات", "lobby")

	var names := ["الجرافيكس", "الصوت", "التحكم", "اللغة", "الحساب", "حول"]
	var y := 130.0
	for i in 6:
		var b := UIW.btn(names[i], "panel", Vector2(220, 62), 22, func() -> void: _set_tab(i))
		b.set_meta("guard_off", true)  # pressing the tab you are already on is a no-op by design
		b.position = Vector2(40, y)
		b.alignment = HORIZONTAL_ALIGNMENT_RIGHT
		add_child(b)
		tabs.append(b)
		y += 74.0

	body = Control.new()
	body.position = Vector2(300, 110)
	body.size = Vector2(1240, 720)
	add_child(body)

	var close := UIW.icon_button("close", 60.0, func() -> void: router.go("lobby"), "panel")
	close.position = Vector2(1500, 18)
	add_child(close)
	_set_tab(0)


func _clear_body() -> void:
	for c in body.get_children():
		c.queue_free()


func _set_tab(i: int) -> void:
	tab = i
	for k in tabs.size():
		var b: Button = tabs[k]
		var on := UIT.gold_button_style(false)
		var off := UIT.ghost_button_style("panel")
		b.add_theme_stylebox_override("normal", on if k == i else off)
		b.add_theme_stylebox_override("hover", on if k == i else off)
		b.add_theme_stylebox_override("pressed", on if k == i else off)
		b.add_theme_color_override("font_color", UIT.INK if k == i else UIT.WHITE)
	_clear_body()
	var p := Panel.new()
	p.size = Vector2(1240, 700)
	p.add_theme_stylebox_override("panel", UIT.panel_style(-1, 0.92))
	p.mouse_filter = Control.MOUSE_FILTER_IGNORE
	body.add_child(p)
	match i:
		0: _graphics(p)
		1: _audio(p)
		2: _controls(p)
		3: _language(p)
		4: _account(p)
		_: _about(p)


func _row(parent: Control, y: float, label: String) -> Control:
	var l := UIW.lbl(label, UIT.BODY, UIT.WHITE, HORIZONTAL_ALIGNMENT_RIGHT, true)
	l.position = Vector2(40, y + 12)
	l.size = Vector2(420, 28)
	parent.add_child(l)
	return l


func _seg(parent: Control, y: float, label: String, options: Array, active: int, cb: Callable) -> void:
	_row(parent, y, label)
	var x := 500.0
	for i in options.size():
		var b := UIW.btn(String(options[i]), "panel", Vector2(150, 54), 20,
			func() -> void: cb.call(i))
		b.position = Vector2(x, y + 2)
		var on := UIT.gold_button_style(false)
		var off := UIT.ghost_button_style("panel")
		b.add_theme_stylebox_override("normal", on if i == active else off)
		b.add_theme_stylebox_override("hover", on if i == active else off)
		b.add_theme_color_override("font_color", UIT.INK if i == active else UIT.WHITE)
		parent.add_child(b)
		x += 160.0


func _slider(parent: Control, y: float, label: String, value: float, cb: Callable) -> void:
	_row(parent, y, label)
	var s := HSlider.new()
	s.min_value = 0.0
	s.max_value = 1.0
	s.step = 0.05
	s.value = value
	s.position = Vector2(520, y + 10)
	s.size = Vector2(420, 32)
	s.custom_minimum_size = Vector2(420, 32)
	s.value_changed.connect(cb)
	# RTL: the fill has to grow from the right edge, so the whole slider is mirrored
	s.scale = Vector2(-1, 1)
	s.position = Vector2(520 + 420, y + 10)
	parent.add_child(s)


func _toggle_row(parent: Control, y: float, label: String, on: bool, cb: Callable) -> void:
	_row(parent, y, label)
	var tg := Panel.new()
	tg.position = Vector2(520, y + 8)
	tg.size = Vector2(78, 34)
	tg.add_theme_stylebox_override("panel",
		UIT.box(UIT.GREEN if on else Color(0.3, 0.33, 0.42), 17, 2, Color(1, 1, 1, 0.5)))
	tg.mouse_filter = Control.MOUSE_FILTER_IGNORE
	parent.add_child(tg)
	var knob := Panel.new()
	knob.position = Vector2(4 if on else 46, 4)  # RTL: on sits at the reading-start side
	knob.size = Vector2(26, 26)
	knob.add_theme_stylebox_override("panel", UIT.box(Color.WHITE, 13))
	knob.mouse_filter = Control.MOUSE_FILTER_IGNORE
	tg.add_child(knob)
	var state := {"on": on}
	var b := Button.new()
	b.flat = true
	b.position = Vector2(520, y)
	b.size = Vector2(78, 54)
	b.focus_mode = Control.FOCUS_NONE
	b.pressed.connect(func() -> void:
		state["on"] = not bool(state["on"])
		var v: bool = state["on"]
		knob.position.x = 4.0 if v else 46.0
		(tg.get_theme_stylebox("panel") as StyleBoxFlat).bg_color = UIT.GREEN if v else Color(0.3, 0.33, 0.42)
		cb.call(v))
	parent.add_child(b)


func _graphics(p: Control) -> void:
	_seg(p, 30, "الجودة", ["فائق", "عالٍ", "متوسط", "منخفض"], 3 - int(values["quality"]),
		func(i: int) -> void:
			values["quality"] = 3 - i
			_set_tab(0))
	_seg(p, 110, "الإطارات", ["120", "90", "60", "30"],
		[120, 90, 60, 30].find(int(values["fps"])),
		func(i: int) -> void:
			values["fps"] = [120, 90, 60, 30][i]
			_set_tab(0))
	_toggle_row(p, 190, "الظلال", bool(values["shadows"]),
		func(v: bool) -> void: values["shadows"] = v)
	_slider(p, 270, "المؤثرات", float(values["effects"]),
		func(v: float) -> void: values["effects"] = v)
	_slider(p, 350, "السطوع", float(values["brightness"]),
		func(v: float) -> void: values["brightness"] = v)
	_toggle_row(p, 430, "تنعيم الحواف", bool(values["aa"]),
		func(v: bool) -> void: values["aa"] = v)

	var reset := UIW.btn("إعادة ضبط", "panel", Vector2(220, 60), 22, func() -> void:
		values = {"quality": 2, "fps": 60, "shadows": true, "effects": 0.8,
			"brightness": 1.0, "aa": true, "volume": 0.8, "sensitivity": 0.55}
		_set_tab(0))
	reset.position = Vector2(520, 560)
	p.add_child(reset)
	var apply := UIW.btn("تطبيق", "gold", Vector2(220, 60), 22, func() -> void: _apply())
	apply.position = Vector2(760, 560)
	p.add_child(apply)
	var note := UIW.lbl("الإعدادات تُحفظ على هذا الجهاز", UIT.SMALL, UIT.GREY, HORIZONTAL_ALIGNMENT_RIGHT)
	note.position = Vector2(40, 620)
	note.size = Vector2(900, 24)
	p.add_child(note)


func _audio(p: Control) -> void:
	_slider(p, 40, "مستوى الصوت", float(values["volume"]), func(v: float) -> void:
		values["volume"] = v
		AudioServer.set_bus_volume_db(0, linear_to_db(maxf(0.0001, v))))
	_toggle_row(p, 140, "كتم الصوت", AudioServer.is_bus_mute(0),
		func(v: bool) -> void: AudioServer.set_bus_mute(0, v))
	var apply := UIW.btn("تطبيق", "gold", Vector2(220, 60), 22, func() -> void: _apply())
	apply.position = Vector2(520, 300)
	p.add_child(apply)


func _controls(p: Control) -> void:
	_slider(p, 40, "حساسية النظر", float(values["sensitivity"]), func(v: float) -> void:
		values["sensitivity"] = v
		if app != null:
			app.local.set_sensitivity(lerpf(0.3, 2.5, v)))
	var guide := UIW.lbl("W A S D للحركة • الماوس للنظر • زر أيسر للإطلاق • Shift للاندفاع\nمسافة للصعود • Ctrl للنزول • Esc للإيقاف", UIT.BODY, UIT.GREY, HORIZONTAL_ALIGNMENT_RIGHT)
	guide.position = Vector2(40, 160)
	guide.size = Vector2(1140, 80)
	p.add_child(guide)
	var apply := UIW.btn("تطبيق", "gold", Vector2(220, 60), 22, func() -> void: _apply())
	apply.position = Vector2(520, 300)
	p.add_child(apply)


func _language(p: Control) -> void:
	_seg(p, 40, "اللغة", ["العربية", "English"], 0, func(_i: int) -> void: pass)
	var note := UIW.lbl("الإنجليزية قيد التطوير — الواجهة عربية فقط الآن", UIT.SMALL,
		Color(1, 0.85, 0.55), HORIZONTAL_ALIGNMENT_RIGHT)
	note.position = Vector2(40, 130)
	note.size = Vector2(1140, 24)
	p.add_child(note)


func _account(p: Control) -> void:
	var name_l := UIW.lbl("اللاعب: " + SampleData.PLAYER_NAME, UIT.BODY, UIT.WHITE, HORIZONTAL_ALIGNMENT_RIGHT, true)
	name_l.position = Vector2(40, 40)
	name_l.size = Vector2(1000, 28)
	p.add_child(name_l)
	var mode := UIW.lbl("الدخول: ضيف على هذا الجهاز", UIT.BODY, UIT.GREY, HORIZONTAL_ALIGNMENT_RIGHT)
	mode.position = Vector2(40, 84)
	mode.size = Vector2(1000, 28)
	p.add_child(mode)
	var note := UIW.lbl("الحسابات السحابية وربط فيسبوك وقوقل قيد التطوير", UIT.SMALL,
		Color(1, 0.85, 0.55), HORIZONTAL_ALIGNMENT_RIGHT)
	note.position = Vector2(40, 130)
	note.size = Vector2(1140, 24)
	p.add_child(note)


func _about(p: Control) -> void:
	var t := UIW.title("BUZZ WAR", 46)
	t.position = Vector2(40, 30)
	t.size = Vector2(1140, 60)
	t.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	p.add_child(t)
	var lines := ["الإصدار 1.0.0", "محرك Godot 4.8", "ذبابة تركوزاية ضد ناموسة بنفسجية",
		"غرفة النوم هي الخريطة الأساسية"]
	var y := 110.0
	for l in lines:
		var lb := UIW.lbl(l, UIT.BODY, UIT.GREY, HORIZONTAL_ALIGNMENT_RIGHT)
		lb.position = Vector2(40, y)
		lb.size = Vector2(1140, 26)
		p.add_child(lb)
		y += 38.0


func _apply() -> void:
	if app != null and app.has_method("apply_settings"):
		app.apply_settings(values)
	var done := UIW.lbl("تم التطبيق", UIT.SMALL, UIT.GREEN, HORIZONTAL_ALIGNMENT_RIGHT)
	done.position = Vector2(40, 660)
	done.size = Vector2(1140, 24)
	body.add_child(done)
