class_name UIScreen
extends Control
## Base for every screen: background, header with back/close, content area.
## Screens never touch the 3D world directly; they talk to the app through
## `app` (view/main.gd) and navigate through `router`.

var app: Node = null
var router: UIRouter = null
var screen_name: String = ""
var args: Dictionary = {}

var header: Control
var content: Control
var backdrop: UIBackdrop

const TOP_BAR_H := 96.0


func _ready() -> void:
	set_anchors_preset(Control.PRESET_FULL_RECT)
	layout_direction = Control.LAYOUT_DIRECTION_LTR
	mouse_filter = Control.MOUSE_FILTER_STOP
	_build()
	call_deferred("_arm_guard")


func setup(app_ref: Node, router_ref: UIRouter, name_ref: String) -> void:
	app = app_ref
	router = router_ref
	screen_name = name_ref


## Override in each screen.
func _build() -> void:
	pass


## Called every time the screen becomes visible (with the navigation args).
func on_show(_args: Dictionary) -> void:
	pass


## Called every frame while this screen is the visible one.
func tick(_delta: float) -> void:
	pass


func make_backdrop(still: String = "", glow: Color = Color(0.18, 0.45, 0.85, 0.5)) -> UIBackdrop:
	backdrop = UIBackdrop.new()
	backdrop.glow_color = glow
	backdrop.still_path = still
	backdrop.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(backdrop)
	return backdrop


func make_header(title_text: String, back_to: String = "lobby", show_currency: bool = true) -> Control:
	header = Control.new()
	header.set_anchors_preset(Control.PRESET_TOP_WIDE)
	header.offset_bottom = TOP_BAR_H
	header.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(header)
	if back_to != "":
		var back := UIW.icon_button("arrow_forward", 66.0, func() -> void: router.go(back_to), "panel")
		back.position = Vector2(24, 14)
		header.add_child(back)
	if title_text != "":
		var t := UIW.title(title_text, UIT.H2)
		t.position = Vector2(110, 16)
		t.size = Vector2(700, 64)
		t.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
		header.add_child(t)
	if show_currency:
		var chips := UIW.hbox(12)
		chips.position = Vector2(1600 - 470, 20)
		chips.size = Vector2(440, 56)
		header.add_child(chips)
		chips.add_child(UIW.chip("coin", str(app.coins if app else 0)))
		chips.add_child(UIW.chip("gem", str(app.gems if app else 0)))
	return header


func add_content(rect: Rect2) -> Control:
	content = Control.new()
	content.position = rect.position
	content.size = rect.size
	content.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(content)
	return content


func offline_note(text: String, pos: Vector2, width: float = 520.0) -> Control:
	## Honest label for anything with no server behind it.
	var p := Panel.new()
	p.position = pos
	p.size = Vector2(width, 40)
	var s := UIT.box(Color(0.35, 0.10, 0.12, 0.85), 12, 2, Color(UIT.RED.r, UIT.RED.g, UIT.RED.b, 0.8))
	p.add_theme_stylebox_override("panel", s)
	p.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var l := UIW.lbl(text, UIT.SMALL, Color(1, 0.88, 0.88), HORIZONTAL_ALIGNMENT_CENTER)
	l.position = Vector2(0, 8)
	l.size = Vector2(width, 26)
	p.add_child(l)
	add_child(p)
	return p


# ---- press guard: no control may be silent -------------------------------
## Every button on the screen is watched. If a press produces no visible change
## anywhere on the screen and no navigation, the screen shows the single
## under-development notice instead of doing nothing. This is the safety net
## behind the explicit wiring in each screen.

var _guard_busy := false
var _guard_sig := ""
var _toast: Control = null
var _arm_t := 0.0


func _process(delta: float) -> void:
	_arm_t += delta
	if _arm_t > 0.3:
		_arm_t = 0.0
		_arm_guard()


func _arm_guard() -> void:
	if not is_inside_tree():
		return
	for b in _all_buttons(self):
		# every button clicks; the HUD's gameplay pads opt out (they have their own sound)
		if not b.has_meta("no_sfx") and not b.pressed.is_connected(_on_press_sound):
			b.pressed.connect(_on_press_sound)
		if b.has_meta("guard_off"):
			continue
		if not b.pressed.is_connected(_on_guard_press):
			b.pressed.connect(_on_guard_press.bind(b))


func _on_press_sound() -> void:
	Sfx.ui("ui_button")


func _all_buttons(n: Node) -> Array:
	var acc: Array = []
	_collect_buttons(n, acc)
	return acc


func _collect_buttons(n: Node, acc: Array) -> void:
	for c in n.get_children():
		if c is BaseButton:
			acc.append(c)
		_collect_buttons(c, acc)


func _sig() -> String:
	var parts: PackedStringArray = []
	for n in _all_nodes(self):
		if n is Label:
			parts.append("L" + (n as Label).text + str((n as Control).get_global_rect().position))
		elif n is Button:
			var b := n as Button
			var cols := ""
			for st_name in ["normal", "hover", "pressed", "disabled", "focus"]:
				var sb := b.get_theme_stylebox(st_name)
				if sb is StyleBoxFlat:
					cols += str((sb as StyleBoxFlat).bg_color)
			parts.append("B" + b.text + str(b.button_pressed) + cols + str(b.modulate) + str(b.self_modulate))
		elif n is TextureRect:
			var t := (n as TextureRect).texture
			parts.append("T" + (t.resource_path if t != null else "") + str((n as Control).get_global_rect().position))
		elif n is Panel:
			var psb := (n as Panel).get_theme_stylebox("panel")
			var pcol := Color(0, 0, 0, 0)
			if psb is StyleBoxFlat:
				pcol = (psb as StyleBoxFlat).bg_color
			parts.append("P" + str((n as Control).get_global_rect().position) + str(pcol))
	return "|".join(parts)


func _all_nodes(n: Node) -> Array:
	var acc: Array = []
	_collect_nodes(n, acc)
	return acc


func _collect_nodes(n: Node, acc: Array) -> void:
	for c in n.get_children():
		acc.append(c)
		_collect_nodes(c, acc)


func _on_guard_press(b: BaseButton) -> void:
	if _guard_busy or not is_inside_tree():
		return
	_guard_busy = true
	_guard_sig = _sig()
	await get_tree().process_frame
	await get_tree().process_frame
	_guard_busy = false
	if not is_inside_tree():
		return
	if _sig() == _guard_sig:
		dev_notice(_label_of(b))
	_arm_guard()


func _label_of(b: BaseButton) -> String:
	if b.text.strip_edges() != "":
		return b.text.strip_edges()
	for c in b.get_children():
		if c is Label and (c as Label).text.strip_edges() != "":
			return (c as Label).text.strip_edges()
	return "هذه الميزة"


## The one notice used everywhere for anything with no server behind it.
func dev_notice(what: String) -> void:
	var nm := what.strip_edges()
	var text := ""
	if nm == "" or nm == "هذه الميزة" or nm.contains("قيد التطوير"):
		text = "هذه الميزة قيد التطوير — تحتاج خادماً"
	else:
		text = "«" + nm + "» قيد التطوير — يحتاج خادماً"
	if _toast != null and is_instance_valid(_toast):
		_toast.queue_free()
		_toast = null
	# full-width band: nothing may show through behind the notice
	var p := Panel.new()
	p.position = Vector2(0, 792)
	p.size = Vector2(1600, 76)
	var st := UIT.box(Color(0.04, 0.06, 0.16, 1.0), 0, 2, Color(UIT.GOLD.r, UIT.GOLD.g, UIT.GOLD.b, 0.85))
	p.add_theme_stylebox_override("panel", st)
	p.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(p)
	var l := UIW.lbl(text, UIT.LABEL, UIT.WHITE, HORIZONTAL_ALIGNMENT_CENTER, true)
	l.position = Vector2(40, 24)
	l.size = Vector2(1520, 30)
	p.add_child(l)
	_toast = p
	var tw := create_tween()
	tw.tween_interval(2.4)
	tw.tween_property(p, "modulate:a", 0.0, 0.35)
	tw.tween_callback(func() -> void:
		if is_instance_valid(p):
			p.queue_free())
