class_name UIGlyph
extends Control
## Small vector icon set drawn in code so the UI needs no extra image files.
## Set `kind` and `tint`; everything scales with the control's size.

@export var kind: String = "coin":
	set(v):
		kind = v
		queue_redraw()
@export var tint: Color = Color.WHITE:
	set(v):
		tint = v
		queue_redraw()
@export var accent: Color = Color(1, 1, 1, 0.35):
	set(v):
		accent = v
		queue_redraw()
@export var line_width: float = 0.0:  # 0 = auto
	set(v):
		line_width = v
		queue_redraw()


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE


func _draw() -> void:
	var s: float = min(size.x, size.y)
	if s <= 0.0:
		return
	var o := Vector2((size.x - s) * 0.5, (size.y - s) * 0.5)
	var lw: float = line_width if line_width > 0.0 else maxf(1.5, s * 0.085)
	match kind:
		"coin":
			_circle(o + Vector2(s, s) * 0.5, s * 0.44, tint)
			_circle(o + Vector2(s, s) * 0.5, s * 0.33, tint.darkened(0.28))
			_circle(o + Vector2(s, s) * 0.5, s * 0.30, tint)
			_rect(o + Vector2(s * 0.30, s * 0.44), Vector2(s * 0.40, s * 0.12), tint.darkened(0.45))
		"gem":
			var c := o + Vector2(s, s) * 0.5
			_poly([c + Vector2(0, -s * 0.42), c + Vector2(s * 0.34, -s * 0.12),
				c + Vector2(s * 0.20, s * 0.40), c + Vector2(-s * 0.20, s * 0.40),
				c + Vector2(-s * 0.34, -s * 0.12)], tint)
			_poly([c + Vector2(0, -s * 0.42), c + Vector2(s * 0.34, -s * 0.12),
				c + Vector2(0, s * 0.05)], tint.lightened(0.35))
		"bell":
			var c2 := o + Vector2(s * 0.5, s * 0.46)
			_arc(c2, s * 0.30, PI, TAU, lw * 1.6, tint)
			_line(c2 + Vector2(-s * 0.30, 0), c2 + Vector2(-s * 0.30, s * 0.18), lw * 1.6, tint)
			_line(c2 + Vector2(s * 0.30, 0), c2 + Vector2(s * 0.30, s * 0.18), lw * 1.6, tint)
			_line(c2 + Vector2(-s * 0.34, s * 0.18), c2 + Vector2(s * 0.34, s * 0.18), lw * 1.6, tint)
			_circle(o + Vector2(s * 0.5, s * 0.78), s * 0.09, tint)
		"gear":
			var c3 := o + Vector2(s, s) * 0.5
			for i in 8:
				var a := TAU * i / 8.0
				var d := Vector2(cos(a), sin(a))
				_line(c3 + d * s * 0.26, c3 + d * s * 0.44, lw * 1.7, tint)
			_ring(c3, s * 0.26, lw * 1.7, tint)
			_circle(c3, s * 0.10, tint)
		"globe":
			var c4 := o + Vector2(s, s) * 0.5
			_ring(c4, s * 0.40, lw * 1.4, tint)
			_arc_ellipse(c4, Vector2(s * 0.18, s * 0.40), lw * 1.2, tint)
			_line(c4 + Vector2(-s * 0.40, 0), c4 + Vector2(s * 0.40, 0), lw * 1.2, tint)
		"sound":
			var c5 := o + Vector2(s * 0.40, s * 0.5)
			_poly([c5 + Vector2(-s * 0.24, -s * 0.12), c5 + Vector2(-s * 0.06, -s * 0.12),
				c5 + Vector2(s * 0.12, -s * 0.30), c5 + Vector2(s * 0.12, s * 0.30),
				c5 + Vector2(-s * 0.06, s * 0.12), c5 + Vector2(-s * 0.24, s * 0.12)], tint)
			_arc(c5 + Vector2(s * 0.14, 0), s * 0.22, -PI * 0.35, PI * 0.35, lw * 1.4, tint)
		"lock":
			var c6 := o + Vector2(s * 0.5, s * 0.58)
			_rect(o + Vector2(s * 0.24, s * 0.44), Vector2(s * 0.52, s * 0.40), tint)
			_arc(c6 + Vector2(0, -s * 0.16), s * 0.19, PI, TAU, lw * 1.8, tint)
		"check":
			var c7 := o + Vector2(s * 0.5, s * 0.5)
			_line(c7 + Vector2(-s * 0.26, 0), c7 + Vector2(-s * 0.06, s * 0.22), lw * 1.9, tint)
			_line(c7 + Vector2(-s * 0.06, s * 0.22), c7 + Vector2(s * 0.28, -s * 0.24), lw * 1.9, tint)
		"star":
			_star(o + Vector2(s, s) * 0.5, s * 0.46, s * 0.20, tint)
		"arrow_back":
			var c8 := o + Vector2(s * 0.5, s * 0.5)
			_line(c8 + Vector2(s * 0.26, 0), c8 + Vector2(-s * 0.26, 0), lw * 1.8, tint)
			_line(c8 + Vector2(-s * 0.26, 0), c8 + Vector2(s * 0.02, -s * 0.26), lw * 1.8, tint)
			_line(c8 + Vector2(-s * 0.26, 0), c8 + Vector2(s * 0.02, s * 0.26), lw * 1.8, tint)
		"arrow_forward":
			var c9 := o + Vector2(s * 0.5, s * 0.5)
			_line(c9 + Vector2(-s * 0.26, 0), c9 + Vector2(s * 0.26, 0), lw * 1.8, tint)
			_line(c9 + Vector2(s * 0.26, 0), c9 + Vector2(-s * 0.02, -s * 0.26), lw * 1.8, tint)
			_line(c9 + Vector2(s * 0.26, 0), c9 + Vector2(-s * 0.02, s * 0.26), lw * 1.8, tint)
		"close":
			var ca := o + Vector2(s, s) * 0.5
			_line(ca + Vector2(-s * 0.26, -s * 0.26), ca + Vector2(s * 0.26, s * 0.26), lw * 1.9, tint)
			_line(ca + Vector2(s * 0.26, -s * 0.26), ca + Vector2(-s * 0.26, s * 0.26), lw * 1.9, tint)
		"plus":
			var cb := o + Vector2(s, s) * 0.5
			_line(cb + Vector2(-s * 0.30, 0), cb + Vector2(s * 0.30, 0), lw * 1.8, tint)
			_line(cb + Vector2(0, -s * 0.30), cb + Vector2(0, s * 0.30), lw * 1.8, tint)
		"play":
			_poly([o + Vector2(s * 0.34, s * 0.22), o + Vector2(s * 0.34, s * 0.78),
				o + Vector2(s * 0.80, s * 0.5)], tint)
		"pause":
			_rect(o + Vector2(s * 0.30, s * 0.24), Vector2(s * 0.13, s * 0.52), tint)
			_rect(o + Vector2(s * 0.57, s * 0.24), Vector2(s * 0.13, s * 0.52), tint)
		"friends":
			_circle(o + Vector2(s * 0.36, s * 0.36), s * 0.16, tint)
			_arc(o + Vector2(s * 0.36, s * 0.80), s * 0.26, PI, TAU, lw * 1.6, tint)
			_circle(o + Vector2(s * 0.68, s * 0.40), s * 0.13, tint)
			_arc(o + Vector2(s * 0.70, s * 0.78), s * 0.22, PI, TAU, lw * 1.5, tint)
		"missions":
			_ring(o + Vector2(s, s) * 0.5, s * 0.38, lw * 1.3, tint)
			_ring(o + Vector2(s, s) * 0.5, s * 0.20, lw * 1.3, tint)
			_circle(o + Vector2(s, s) * 0.5, s * 0.07, tint)
		"shop":
			_rect(o + Vector2(s * 0.20, s * 0.42), Vector2(s * 0.60, s * 0.40), tint)
			_poly([o + Vector2(s * 0.16, s * 0.42), o + Vector2(s * 0.28, s * 0.18),
				o + Vector2(s * 0.72, s * 0.18), o + Vector2(s * 0.84, s * 0.42)], tint.lightened(0.2))
			_circle(o + Vector2(s * 0.36, s * 0.60), s * 0.06, tint.darkened(0.4))
			_circle(o + Vector2(s * 0.64, s * 0.60), s * 0.06, tint.darkened(0.4))
		"inventory":
			_rect(o + Vector2(s * 0.18, s * 0.34), Vector2(s * 0.64, s * 0.46), tint)
			_arc(o + Vector2(s * 0.50, s * 0.34), s * 0.16, PI, TAU, lw * 1.6, tint)
			_rect(o + Vector2(s * 0.44, s * 0.52), Vector2(s * 0.12, s * 0.14), tint.darkened(0.45))
		"events":
			_rect(o + Vector2(s * 0.20, s * 0.34), Vector2(s * 0.60, s * 0.44), tint)
			_rect(o + Vector2(s * 0.20, s * 0.34), Vector2(s * 0.60, s * 0.10), tint.darkened(0.35))
			_rect(o + Vector2(s * 0.46, s * 0.26), Vector2(s * 0.08, s * 0.52), tint.darkened(0.35))
			_arc(o + Vector2(s * 0.50, s * 0.26), s * 0.12, PI, TAU, lw * 1.4, tint)
		"clock":
			var cc := o + Vector2(s, s) * 0.5
			_ring(cc, s * 0.40, lw * 1.4, tint)
			_line(cc, cc + Vector2(0, -s * 0.24), lw * 1.5, tint)
			_line(cc, cc + Vector2(s * 0.18, 0), lw * 1.5, tint)
		"trophy":
			_rect(o + Vector2(s * 0.34, s * 0.22), Vector2(s * 0.32, s * 0.30), tint)
			_poly([o + Vector2(s * 0.34, s * 0.52), o + Vector2(s * 0.66, s * 0.52),
				o + Vector2(s * 0.56, s * 0.72), o + Vector2(s * 0.44, s * 0.72)], tint)
			_rect(o + Vector2(s * 0.40, s * 0.76), Vector2(s * 0.20, s * 0.08), tint)
			_rect(o + Vector2(s * 0.30, s * 0.84), Vector2(s * 0.40, s * 0.07), tint)
		"crown":
			_poly([o + Vector2(s * 0.16, s * 0.70), o + Vector2(s * 0.24, s * 0.30),
				o + Vector2(s * 0.40, s * 0.50), o + Vector2(s * 0.50, s * 0.24),
				o + Vector2(s * 0.60, s * 0.50), o + Vector2(s * 0.76, s * 0.30),
				o + Vector2(s * 0.84, s * 0.70)], tint)
		"search":
			_ring(o + Vector2(s * 0.44, s * 0.44), s * 0.26, lw * 1.6, tint)
			_line(o + Vector2(s * 0.64, s * 0.64), o + Vector2(s * 0.82, s * 0.82), lw * 1.8, tint)
		"send":
			_poly([o + Vector2(s * 0.16, s * 0.24), o + Vector2(s * 0.86, s * 0.50),
				o + Vector2(s * 0.16, s * 0.76), o + Vector2(s * 0.30, s * 0.50)], tint)
		"chevron_down":
			var cd := o + Vector2(s * 0.5, s * 0.5)
			_line(cd + Vector2(-s * 0.22, -s * 0.10), cd + Vector2(0, s * 0.14), lw * 1.7, tint)
			_line(cd + Vector2(s * 0.22, -s * 0.10), cd + Vector2(0, s * 0.14), lw * 1.7, tint)
		"user":
			_circle(o + Vector2(s * 0.5, s * 0.36), s * 0.17, tint)
			_arc(o + Vector2(s * 0.5, s * 0.84), s * 0.30, PI, TAU, lw * 1.6, tint)
		"bubble":
			_ring(o + Vector2(s * 0.5, s * 0.5), s * 0.36, lw * 1.3, tint)
			_circle(o + Vector2(s * 0.38, s * 0.38), s * 0.07, tint)
		"shield":
			_poly([o + Vector2(s * 0.5, s * 0.16), o + Vector2(s * 0.82, s * 0.30),
				o + Vector2(s * 0.74, s * 0.68), o + Vector2(s * 0.5, s * 0.86),
				o + Vector2(s * 0.26, s * 0.68), o + Vector2(s * 0.18, s * 0.30)], tint)
		"bolt":
			_poly([o + Vector2(s * 0.56, s * 0.12), o + Vector2(s * 0.30, s * 0.54),
				o + Vector2(s * 0.48, s * 0.54), o + Vector2(s * 0.40, s * 0.88),
				o + Vector2(s * 0.70, s * 0.42), o + Vector2(s * 0.50, s * 0.42)], tint)
		"home":
			_poly([o + Vector2(s * 0.5, s * 0.16), o + Vector2(s * 0.88, s * 0.48),
				o + Vector2(s * 0.78, s * 0.48), o + Vector2(s * 0.78, s * 0.84),
				o + Vector2(s * 0.22, s * 0.84), o + Vector2(s * 0.22, s * 0.48),
				o + Vector2(s * 0.12, s * 0.48)], tint)
		"share":
			_circle(o + Vector2(s * 0.28, s * 0.50), s * 0.10, tint)
			_circle(o + Vector2(s * 0.72, s * 0.26), s * 0.10, tint)
			_circle(o + Vector2(s * 0.72, s * 0.74), s * 0.10, tint)
			_line(o + Vector2(s * 0.36, s * 0.45), o + Vector2(s * 0.64, s * 0.31), lw * 1.3, tint)
			_line(o + Vector2(s * 0.36, s * 0.55), o + Vector2(s * 0.64, s * 0.69), lw * 1.3, tint)
		"pencil":
			_poly([o + Vector2(s * 0.22, s * 0.78), o + Vector2(s * 0.28, s * 0.56),
				o + Vector2(s * 0.68, s * 0.16), o + Vector2(s * 0.84, s * 0.32),
				o + Vector2(s * 0.44, s * 0.72)], tint)
		"eye":
			_arc(o + Vector2(s * 0.5, s * 0.42), s * 0.32, 0.25, PI - 0.25, lw * 1.4, tint)
			_arc(o + Vector2(s * 0.5, s * 0.58), s * 0.32, PI + 0.25, TAU - 0.25, lw * 1.4, tint)
			_circle(o + Vector2(s * 0.5, s * 0.5), s * 0.10, tint)
		"swords":
			_line(o + Vector2(s * 0.24, s * 0.76), o + Vector2(s * 0.76, s * 0.24), lw * 1.8, tint)
			_line(o + Vector2(s * 0.76, s * 0.76), o + Vector2(s * 0.24, s * 0.24), lw * 1.8, tint)
			_line(o + Vector2(s * 0.20, s * 0.62), o + Vector2(s * 0.38, s * 0.80), lw * 1.4, tint)
			_line(o + Vector2(s * 0.80, s * 0.62), o + Vector2(s * 0.62, s * 0.80), lw * 1.4, tint)
		_:
			_circle(o + Vector2(s, s) * 0.5, s * 0.34, tint)


func _circle(c: Vector2, r: float, col: Color) -> void:
	draw_circle(c, r, col)


func _rect(p: Vector2, s: Vector2, col: Color) -> void:
	draw_rect(Rect2(p, s), col, true)


func _line(a: Vector2, b: Vector2, w: float, col: Color) -> void:
	draw_line(a, b, col, w, true)


func _poly(pts: Array, col: Color) -> void:
	var packed := PackedVector2Array()
	for p in pts:
		packed.append(p)
	draw_colored_polygon(packed, col)


func _arc(c: Vector2, r: float, a0: float, a1: float, w: float, col: Color) -> void:
	draw_arc(c, r, a0, a1, 24, col, w, true)


func _ring(c: Vector2, r: float, w: float, col: Color) -> void:
	draw_arc(c, r, 0.0, TAU, 32, col, w, true)


func _arc_ellipse(c: Vector2, radii: Vector2, w: float, col: Color) -> void:
	draw_arc(c, radii.x, -PI * 0.5, PI * 0.5, 16, col, w, true)
	draw_arc(c, radii.x, PI * 0.5, PI * 1.5, 16, col, w, true)


func _star(c: Vector2, outer: float, inner: float, col: Color) -> void:
	var pts := PackedVector2Array()
	for i in 10:
		var a := -PI * 0.5 + TAU * i / 10.0
		var r := outer if i % 2 == 0 else inner
		pts.append(c + Vector2(cos(a), sin(a)) * r)
	draw_colored_polygon(pts, col)
