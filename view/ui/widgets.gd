class_name UIW
extends RefCounted
## Reusable widget factory (art book §2.4). Every screen builds from these.
##
## Layout note: Godot mirrors anchors and container order under RTL, which pushed
## controls off screen in the earlier build. So layout is always LTR here and
## Arabic text is set with text_direction = RTL on the label itself.

const ICON_DIR := "res://assets/ui/"
const CHARS_DIR := "res://assets/ui/chars/"


static func _rtl(l: Label, align: int) -> Label:
	l.layout_direction = Control.LAYOUT_DIRECTION_LTR
	l.text_direction = Control.TEXT_DIRECTION_RTL
	l.horizontal_alignment = align
	l.add_theme_color_override("font_shadow_color", Color(0, 0, 0, 0.55))
	l.add_theme_constant_override("shadow_offset_x", 0)
	l.add_theme_constant_override("shadow_offset_y", 2)
	return l


static func lbl(text: String, size: int = UIT.BODY, color: Color = UIT.WHITE,
		align: int = HORIZONTAL_ALIGNMENT_RIGHT, heavy: bool = false) -> Label:
	var l := Label.new()
	l.text = text
	l.add_theme_font_override("font", UIT.display_font() if heavy else UIT.label_font())
	l.add_theme_font_size_override("font_size", size)
	l.add_theme_color_override("font_color", color)
	return _rtl(l, align)


static func title(text: String, size: int = UIT.H2, color: Color = UIT.WHITE) -> Label:
	## Heavy display face with the logo's dark outline, like the mockup titles.
	var l := lbl(text, size, color, HORIZONTAL_ALIGNMENT_CENTER, true)
	l.add_theme_color_override("font_outline_color", Color("101A3C"))
	l.add_theme_constant_override("outline_size", maxi(6, int(size * 0.16)))
	l.add_theme_color_override("font_shadow_color", Color(0, 0, 0, 0.5))
	l.add_theme_constant_override("shadow_offset_y", 4)
	return l


static func glyph(kind: String, px: float, tint: Color = UIT.WHITE) -> UIGlyph:
	var g := UIGlyph.new()
	g.kind = kind
	g.tint = tint
	g.custom_minimum_size = Vector2(px, px)
	g.size = Vector2(px, px)
	return g


static func tex_icon(file: String, px: float) -> TextureRect:
	var t := TextureRect.new()
	var path := ICON_DIR + file
	if ResourceLoader.exists(path):
		t.texture = load(path)
	t.custom_minimum_size = Vector2(px, px)
	t.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	t.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	t.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return t


static func tex(file: String, px: Vector2) -> TextureRect:
	var t := TextureRect.new()
	if ResourceLoader.exists(file):
		t.texture = load(file)
	t.custom_minimum_size = px
	t.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	t.stretch_mode = TextureRect.STRETCH_SCALE
	# TextureRect snaps its size to the texture on assignment; re-apply after
	t.set_deferred("size", px)
	t.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return t


static func flip(t: Control) -> void:
	## mirror a texture in place (used for the mosquito facing the fly)
	t.pivot_offset = t.custom_minimum_size * 0.5
	t.scale = Vector2(-1, 1)


static func panel(rect: Rect2, faction: int = -1, alpha: float = 0.92) -> Panel:
	var p := Panel.new()
	p.position = rect.position
	p.size = rect.size
	p.add_theme_stylebox_override("panel", UIT.panel_style(faction, alpha))
	p.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return p


static func card(faction: int = -1, raised: bool = false) -> PanelContainer:
	var p := PanelContainer.new()
	p.add_theme_stylebox_override("panel", UIT.card_style(faction, raised))
	p.mouse_filter = Control.MOUSE_FILTER_PASS
	return p


static func btn(text: String, kind: String = "gold", min_size: Vector2 = Vector2(260, 68),
		font_size: int = UIT.H3, cb: Callable = Callable()) -> Button:
	var b := Button.new()
	b.text = text
	b.custom_minimum_size = min_size
	b.focus_mode = Control.FOCUS_NONE
	b.layout_direction = Control.LAYOUT_DIRECTION_LTR
	b.text_direction = Control.TEXT_DIRECTION_RTL
	b.add_theme_font_override("font", UIT.display_font())
	b.add_theme_font_size_override("font_size", font_size)
	b.add_theme_color_override("font_color", UIT.WHITE)
	b.add_theme_color_override("font_hover_color", UIT.WHITE)
	b.add_theme_color_override("font_pressed_color", UIT.GOLD_DEEP if kind == "gold" else UIT.WHITE)
	b.add_theme_color_override("font_disabled_color", Color(1, 1, 1, 0.45))
	b.add_theme_color_override("font_outline_color", Color("101A3C"))
	b.add_theme_constant_override("outline_size", maxi(4, int(font_size * 0.14)))
	_style_button(b, kind)
	if cb.is_valid():
		b.pressed.connect(cb)
	return b


static func _style_button(b: Button, kind: String) -> void:
	var normal: StyleBoxFlat
	var hover: StyleBoxFlat
	var pressed: StyleBoxFlat
	var disabled: StyleBoxFlat
	match kind:
		"gold":
			normal = UIT.gold_button_style(false)
			hover = UIT.gold_button_style(false)
			hover.bg_color = UIT.GOLD
			pressed = UIT.gold_button_style(false)
			pressed.bg_color = UIT.GOLD_DARK
			pressed.shadow_offset = Vector2(0, 2)
			disabled = UIT.gold_button_style(true)
		"danger":
			normal = UIT.ghost_button_style("red")
			hover = UIT.ghost_button_style("red")
			hover.bg_color = Color("B3283A")
			pressed = UIT.ghost_button_style("red")
			pressed.bg_color = UIT.RED_DEEP
			disabled = UIT.ghost_button_style("red")
		"teal":
			normal = UIT.ghost_button_style("teal")
			hover = UIT.ghost_button_style("teal")
			hover.bg_color = Color("0F5A70")
			pressed = UIT.ghost_button_style("teal")
			disabled = UIT.ghost_button_style("teal")
		"purple":
			normal = UIT.ghost_button_style("purple")
			hover = UIT.ghost_button_style("purple")
			hover.bg_color = Color("43249A")
			pressed = UIT.ghost_button_style("purple")
			disabled = UIT.ghost_button_style("purple")
		"state":
			normal = UIT.ghost_button_style("teal")
			normal.bg_color = Color(0.13, 0.62, 0.45, 0.95)
			normal.border_color = Color(0.24, 0.86, 0.52)
			hover = normal.duplicate()
			hover.bg_color = Color(0.18, 0.72, 0.52)
			pressed = normal.duplicate()
			pressed.bg_color = Color(0.10, 0.50, 0.37)
			disabled = UIT.ghost_button_style("panel")
		_:
			normal = UIT.ghost_button_style("panel")
			hover = UIT.ghost_button_style("panel")
			hover.bg_color = UIT.PANEL_2.lightened(0.12)
			pressed = UIT.ghost_button_style("panel")
			pressed.bg_color = UIT.PANEL_3
			disabled = UIT.ghost_button_style("panel")
	b.add_theme_stylebox_override("normal", normal)
	b.add_theme_stylebox_override("hover", hover)
	b.add_theme_stylebox_override("pressed", pressed)
	b.add_theme_stylebox_override("disabled", disabled)
	b.add_theme_stylebox_override("focus", StyleBoxEmpty.new())


static func icon_button(glyph_kind: String, px: float, cb: Callable = Callable(),
		kind: String = "panel", tint: Color = UIT.WHITE) -> Button:
	var b := btn("", kind, Vector2(px, px), UIT.BODY, cb)
	b.add_child(glyph(glyph_kind, px * 0.56, tint))
	b.get_child(0).set_anchors_preset(Control.PRESET_TOP_LEFT)
	(b.get_child(0) as Control).position = Vector2(px * 0.22, px * 0.22)
	return b


static func chip(glyph_kind: String, text: String, plus: bool = true, px: float = 44.0) -> Control:
	var root := Control.new()
	root.custom_minimum_size = Vector2(px * 3.1 + (px * 0.7 if plus else 0.0), px * 1.35)
	var bg := Panel.new()
	bg.set_anchors_preset(Control.PRESET_FULL_RECT)
	var s := UIT.box(Color(0.04, 0.07, 0.18, 0.85), int(px * 0.7), 2, UIT.LINE)
	bg.add_theme_stylebox_override("panel", s)
	bg.mouse_filter = Control.MOUSE_FILTER_IGNORE
	root.add_child(bg)
	var ic := glyph(glyph_kind, px, UIT.GOLD)
	ic.position = Vector2(px * 0.18, px * 0.17)
	root.add_child(ic)
	var l := lbl(text, int(px * 0.52), UIT.WHITE, HORIZONTAL_ALIGNMENT_LEFT, true)
	l.position = Vector2(px * 1.25, px * 0.30)
	l.size = Vector2(px * 1.7, px * 0.8)
	root.add_child(l)
	if plus:
		var add := glyph("plus", px * 0.5, UIT.INK)
		var dot := Panel.new()
		dot.size = Vector2(px * 0.62, px * 0.62)
		dot.position = Vector2(root.custom_minimum_size.x - px * 0.78, px * 0.36)
		var ds := UIT.box(UIT.GREEN, int(px * 0.31))
		dot.add_theme_stylebox_override("panel", ds)
		dot.mouse_filter = Control.MOUSE_FILTER_IGNORE
		root.add_child(dot)
		add.position = Vector2(px * 0.06, px * 0.06)
		dot.add_child(add)
	return root


static func bar(value: float, maxv: float, color: Color = UIT.GOLD,
		w: float = 200.0, h: float = 14.0) -> Control:
	var root := Control.new()
	root.custom_minimum_size = Vector2(w, h)
	root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var track := Panel.new()
	track.size = Vector2(w, h)
	var ts := UIT.box(Color(0.03, 0.05, 0.12, 0.9), int(h * 0.5), 2, Color(1, 1, 1, 0.10))
	track.add_theme_stylebox_override("panel", ts)
	track.mouse_filter = Control.MOUSE_FILTER_IGNORE
	root.add_child(track)
	var ratio: float = 0.0 if maxv <= 0.0 else clampf(value / maxv, 0.0, 1.0)
	var fill := Panel.new()
	fill.size = Vector2(maxf(h, w * ratio), h)
	var fs := UIT.box(color, int(h * 0.5))
	fill.add_theme_stylebox_override("panel", fs)
	fill.mouse_filter = Control.MOUSE_FILTER_IGNORE
	root.add_child(fill)
	var gloss := Panel.new()
	gloss.size = Vector2(maxf(h, w * ratio), h * 0.42)
	var gs := UIT.box(Color(1, 1, 1, 0.22), int(h * 0.2))
	gloss.add_theme_stylebox_override("panel", gs)
	gloss.mouse_filter = Control.MOUSE_FILTER_IGNORE
	root.add_child(gloss)
	return root


static func avatar(file: String, px: float, ring: Color = UIT.GOLD) -> Control:
	var root := Control.new()
	root.custom_minimum_size = Vector2(px, px)
	var ringp := Panel.new()
	ringp.size = Vector2(px, px)
	var rs := UIT.box(Color(0.05, 0.08, 0.20, 1.0), int(px * 0.5), maxi(3, int(px * 0.06)), ring)
	ringp.add_theme_stylebox_override("panel", rs)
	ringp.mouse_filter = Control.MOUSE_FILTER_IGNORE
	root.add_child(ringp)
	var t := TextureRect.new()
	t.size = Vector2(px * 0.86, px * 0.86)
	t.position = Vector2(px * 0.07, px * 0.07)
	if ResourceLoader.exists(file):
		t.texture = load(file)
	t.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	t.stretch_mode = TextureRect.STRETCH_SCALE
	t.mouse_filter = Control.MOUSE_FILTER_IGNORE
	root.add_child(t)
	return root


static func hex(px: float, fill: Color, border: Color = Color(0, 0, 0, 0), border_w: float = 0.0) -> Control:
	var h := UIHex.new()
	h.custom_minimum_size = Vector2(px, px)
	h.size = Vector2(px, px)
	h.fill = fill
	h.border = border
	h.border_w = border_w
	return h


static func lock_badge(px: float, bg: Color = Color(0.05, 0.07, 0.16, 0.85)) -> Control:
	var root := Control.new()
	root.custom_minimum_size = Vector2(px, px)
	var p := Panel.new()
	p.size = Vector2(px, px)
	p.add_theme_stylebox_override("panel", UIT.box(bg, int(px * 0.3), 2, Color(1, 1, 1, 0.2)))
	p.mouse_filter = Control.MOUSE_FILTER_IGNORE
	root.add_child(p)
	var g := glyph("lock", px * 0.55, UIT.GOLD)
	g.position = Vector2(px * 0.225, px * 0.225)
	root.add_child(g)
	return root


static func check_badge(px: float, col: Color = UIT.GREEN) -> Control:
	var root := Control.new()
	root.custom_minimum_size = Vector2(px, px)
	var p := Panel.new()
	p.size = Vector2(px, px)
	p.add_theme_stylebox_override("panel", UIT.box(col, int(px * 0.5), 2, Color(1, 1, 1, 0.75)))
	p.mouse_filter = Control.MOUSE_FILTER_IGNORE
	root.add_child(p)
	var g := glyph("check", px * 0.62, UIT.INK)
	g.position = Vector2(px * 0.19, px * 0.19)
	root.add_child(g)
	return root


static func star_row(count: int, px: float, filled: int = -1) -> Control:
	var root := Control.new()
	root.custom_minimum_size = Vector2(count * px * 1.1, px)
	var on: int = count if filled < 0 else filled
	for i in count:
		var g := glyph("star", px, UIT.GOLD if i < on else Color(1, 1, 1, 0.22))
		g.position = Vector2(i * px * 1.1, 0)
		root.add_child(g)
	return root


static func hbox(sep: int = UIT.GAP, align: int = BoxContainer.ALIGNMENT_BEGIN) -> HBoxContainer:
	var h := HBoxContainer.new()
	h.add_theme_constant_override("separation", sep)
	h.alignment = align
	h.layout_direction = Control.LAYOUT_DIRECTION_LTR
	return h


static func vbox(sep: int = UIT.GAP, align: int = BoxContainer.ALIGNMENT_BEGIN) -> VBoxContainer:
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", sep)
	v.alignment = align
	v.layout_direction = Control.LAYOUT_DIRECTION_LTR
	return v


static func divider(w: float, col: Color = Color(1, 1, 1, 0.14)) -> ColorRect:
	var r := ColorRect.new()
	r.color = col
	r.custom_minimum_size = Vector2(w, 2)
	r.size = Vector2(w, 2)
	r.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	r.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return r


static func scroll(w: float, h: float) -> ScrollContainer:
	var s := ScrollContainer.new()
	s.custom_minimum_size = Vector2(w, h)
	s.size = Vector2(w, h)
	s.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	s.layout_direction = Control.LAYOUT_DIRECTION_LTR
	return s


## Hexagon shape used for platforms, team slots and the spinning battle badge.
class UIHex extends Control:
	var fill: Color = Color(0.1, 0.2, 0.4, 0.9):
		set(v):
			fill = v
			queue_redraw()
	var border: Color = Color(0, 0, 0, 0):
		set(v):
			border = v
			queue_redraw()
	var border_w: float = 0.0:
		set(v):
			border_w = v
			queue_redraw()

	func _ready() -> void:
		mouse_filter = Control.MOUSE_FILTER_IGNORE

	func _draw() -> void:
		var s: float = min(size.x, size.y)
		if s <= 0.0:
			return
		var c := size * 0.5
		var pts := PackedVector2Array()
		for i in 6:
			var a := -PI * 0.5 + TAU * i / 6.0
			pts.append(c + Vector2(cos(a), sin(a)) * s * 0.48)
		draw_colored_polygon(pts, fill)
		if border_w > 0.0:
			var closed := pts.duplicate()
			closed.append(pts[0])
			draw_polyline(closed, border, border_w, true)
