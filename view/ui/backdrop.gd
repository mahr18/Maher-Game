class_name UIBackdrop
extends Control
## Screen background: navy gradient, faint honeycomb, radial glow, optional
## dimmed still of the bedroom so inner screens sit in the same world.

@export var glow_color: Color = Color(0.18, 0.45, 0.85, 0.5):
	set(v):
		glow_color = v
		queue_redraw()
@export var glow_at: Vector2 = Vector2(0.5, 0.42):
	set(v):
		glow_at = v
		queue_redraw()
@export var honeycomb: bool = true:
	set(v):
		honeycomb = v
		queue_redraw()
@export var top_color: Color = Color("0B1230")
@export var bottom_color: Color = Color("050818")
@export var still_path: String = "":
	set(v):
		still_path = v
		queue_redraw()

var _still: Texture2D = null


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	set_anchors_preset(Control.PRESET_FULL_RECT)
	if still_path != "" and ResourceLoader.exists(still_path):
		_still = load(still_path)


func _draw() -> void:
	var r := Rect2(Vector2.ZERO, size)
	# vertical gradient in a few bands (cheap, no shader)
	var bands := 24
	for i in bands:
		var t0 := float(i) / bands
		var t1 := float(i + 1) / bands
		var col := top_color.lerp(bottom_color, t0)
		draw_rect(Rect2(0, size.y * t0, size.x, size.y * (t1 - t0) + 1.0), col, true)
	if _still != null:
		draw_texture_rect(_still, r, false, Color(1, 1, 1, 0.30))
		draw_rect(r, Color(top_color.r, top_color.g, top_color.b, 0.55), true)
	# radial glow
	var c := Vector2(size.x * glow_at.x, size.y * glow_at.y)
	var steps := 18
	var base_r := maxf(size.x, size.y) * 0.62
	for i in range(steps, 0, -1):
		var t := float(i) / steps
		var a: float = glow_color.a * (1.0 - t) * 0.55
		draw_circle(c, base_r * t, Color(glow_color.r, glow_color.g, glow_color.b, a * 0.10))
	if honeycomb:
		var s := 78.0
		var rr := s * 0.577
		var dy := rr * 1.5
		var row := 0
		var y := -rr
		while y < size.y + rr:
			var x := -s if row % 2 == 0 else -s * 0.5
			while x < size.x + s:
				var pts := PackedVector2Array()
				for k in 6:
					var a2 := -PI * 0.5 + TAU * k / 6.0
					pts.append(Vector2(x + rr * cos(a2), y + rr * sin(a2)))
				var closed := pts.duplicate()
				closed.append(pts[0])
				draw_polyline(closed, Color(0.45, 0.62, 1.0, 0.055), 1.5, true)
				x += s
			y += dy
			row += 1
	# vignette
	for i in 6:
		var t := float(i) / 6.0
		var inset := size * 0.02 * i
		draw_rect(Rect2(inset.x, inset.y, size.x - inset.x * 2.0, size.y - inset.y * 2.0),
			Color(0, 0, 0, 0.0), false, 0.0)
