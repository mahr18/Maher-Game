class_name SplashScreen
extends UIScreen
## Splash / loading (art book #4), rebuilt from the Blender motion study.
## His cover art is the plate; the glow pulse, the soft light sweep and the
## bubbles are separate layers on top of it. Every animated value is a pure
## function of `phase` in [0,1), so phase 0 and phase 1 render identical frames:
## the loop is seamless by construction, with no video file anywhere.

const CYCLE := 4.0  # seconds per loop, matches the Blender study (96f @ 24fps)

var phase: float = 0.0
var loop_forever: bool = false  # the shipped build moves on to the login screen
var manual_phase: bool = false
var auto_advance: bool = true
var elapsed: float = 0.0

var plate: TextureRect
var glow: TextureRect
var sweep: TextureRect
var bubbles: Array = []
var band: Control
var bar_track: Panel
var bar_shine: Panel


func _add_blend(tex: TextureRect, mode: int) -> void:
	var m := CanvasItemMaterial.new()
	m.blend_mode = mode
	tex.material = m


func _build() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE

	# ---- layer 1: his cover art, the plate ------------------------------
	plate = TextureRect.new()
	plate.texture = load("res://assets/ui/splash_plate.png")
	plate.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	plate.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	plate.size = Vector2(1600, 900)
	plate.pivot_offset = Vector2(800, 450)
	plate.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(plate)

	# ---- layer 2: glow pulse over the clash point -----------------------
	glow = TextureRect.new()
	glow.texture = load("res://assets/ui/fx_glow.png")
	glow.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	glow.size = Vector2(700, 700)
	glow.pivot_offset = Vector2(350, 350)
	glow.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_add_blend(glow, CanvasItemMaterial.BLEND_MODE_ADD)
	add_child(glow)

	# ---- layer 3: soft light sweep --------------------------------------
	sweep = TextureRect.new()
	sweep.texture = load("res://assets/ui/fx_lightpass.png")
	sweep.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	sweep.size = Vector2(620, 1400)
	sweep.pivot_offset = Vector2(310, 700)
	sweep.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_add_blend(sweep, CanvasItemMaterial.BLEND_MODE_ADD)
	add_child(sweep)

	# ---- layer 4: drifting bubbles --------------------------------------
	var seeds := [
		[0.25, 120.0, 7.5, 0.0], [0.55, 60.0, 2.4, 1.1], [0.95, 210.0, 5.1, 2.3],
		[0.35, 340.0, 1.2, 3.4], [0.70, 30.0, 8.2, 4.2], [0.45, 480.0, 3.6, 5.0],
		[0.85, 150.0, 6.4, 0.7], [0.30, 610.0, 4.4, 1.9], [0.60, 400.0, 9.1, 2.9],
		[0.40, 90.0, 2.8, 3.9], [0.75, 520.0, 7.0, 4.7], [0.20, 250.0, 5.5, 5.6],
		[0.90, 330.0, 3.2, 0.4], [0.50, 700.0, 6.8, 1.4], [0.65, 180.0, 4.0, 2.6],
		[0.33, 430.0, 8.6, 3.1],
	]
	for s in seeds:
		var b := TextureRect.new()
		b.texture = load("res://assets/ui/fx_bubble.png")
		b.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		b.size = Vector2(s[2], s[2])
		b.pivot_offset = b.size * 0.5
		b.mouse_filter = Control.MOUSE_FILTER_IGNORE
		_add_blend(b, CanvasItemMaterial.BLEND_MODE_ADD)
		b.set_meta("x0", float(s[0]) * 1600.0)
		b.set_meta("y0", float(s[1]))
		b.set_meta("sz", float(s[2]))
		b.set_meta("ph", float(s[3]))
		add_child(b)
		bubbles.append(b)

	# ---- loading bar: the middle of the frame stays clean ---------------
	band = Control.new()
	band.set_anchors_preset(Control.PRESET_BOTTOM_WIDE)
	band.offset_top = -230
	band.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(band)
	var grad := Gradient.new()
	grad.set_color(0, Color(0.02, 0.03, 0.08, 0.0))
	grad.set_color(1, Color(0.02, 0.03, 0.08, 0.97))
	grad.add_point(0.55, Color(0.02, 0.03, 0.08, 0.72))
	var gt := GradientTexture2D.new()
	gt.gradient = grad
	gt.fill_from = Vector2(0, 0)
	gt.fill_to = Vector2(0, 1)
	gt.width = 4
	gt.height = 256
	var band_grad := TextureRect.new()
	band_grad.texture = gt
	band_grad.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	band_grad.stretch_mode = TextureRect.STRETCH_SCALE
	band_grad.set_anchors_preset(Control.PRESET_FULL_RECT)
	band_grad.mouse_filter = Control.MOUSE_FILTER_IGNORE
	band.add_child(band_grad)

	bar_track = Panel.new()
	bar_track.size = Vector2(560, 12)
	bar_track.position = Vector2((1600 - 560) * 0.5, 118)
	bar_track.add_theme_stylebox_override("panel",
		UIT.box(Color(0.10, 0.16, 0.34, 0.9), 6, 2, Color(0.35, 0.55, 0.9, 0.35)))
	bar_track.mouse_filter = Control.MOUSE_FILTER_IGNORE
	band.add_child(bar_track)
	bar_shine = Panel.new()
	bar_shine.size = Vector2(150, 12)
	bar_shine.add_theme_stylebox_override("panel", UIT.box(UIT.TEAL, 6))
	bar_shine.mouse_filter = Control.MOUSE_FILTER_IGNORE
	bar_track.add_child(bar_shine)

	apply_phase(0.0)


func on_show(_a: Dictionary) -> void:
	elapsed = 0.0
	set_process_input(true)


func _input(event: InputEvent) -> void:
	## Any tap or key skips straight to the login screen.
	if not visible:
		return
	if event is InputEventMouseButton and (event as InputEventMouseButton).pressed:
		get_viewport().set_input_as_handled()
		router.go("login")
	elif event is InputEventScreenTouch and (event as InputEventScreenTouch).pressed:
		get_viewport().set_input_as_handled()
		router.go("login")


func _process(delta: float) -> void:
	if not visible or manual_phase:
		return
	elapsed += delta
	phase = fmod(phase + delta / CYCLE, 1.0)
	apply_phase(phase)
	if auto_advance and elapsed > CYCLE * 1.15 and not loop_forever:
		router.go("login")


func set_phase(t: float) -> void:
	phase = t
	apply_phase(t)


func apply_phase(t: float) -> void:
	var a := t * TAU
	# camera drift: a 1% breathing zoom and a few pixels of sway
	var z := 1.0 + 0.01 * (0.5 - 0.5 * cos(a))
	plate.scale = Vector2(z, z)
	plate.position = Vector2(-800.0 * (z - 1.0) + 6.0 * sin(a),
		-450.0 * (z - 1.0) + 4.0 * sin(a + 1.0))
	# glow pulse: two beats per loop, centred on the clash
	var g := 1.0 + 0.16 * sin(2.0 * a)
	glow.scale = Vector2(g, g)
	glow.position = Vector2(760 - 350 * g, 560 - 350 * g)
	glow.modulate.a = 0.55 + 0.20 * sin(2.0 * a)
	# soft sweep: two passes, both off-screen at the wrap
	var sx := -1100.0 + 2800.0 * fmod(t * 2.0, 1.0)
	sweep.position = Vector2(sx, -200)
	sweep.rotation = deg_to_rad(22.0)
	# bubbles drift up and wrap, each on its own phase
	for b in bubbles:
		var ph: float = b.get_meta("ph")
		var y0: float = b.get_meta("y0")
		var y := fmod(y0 + 1000.0 * t, 1000.0) - 120.0
		var x: float = b.get_meta("x0") + 26.0 * sin(a + ph)
		b.position = Vector2(x, y)
		b.modulate.a = 0.55 + 0.25 * sin(a * 2.0 + ph)
	# loading shimmer
	bar_shine.position.x = 410.0 * (0.5 - 0.5 * cos(a))
