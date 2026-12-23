class_name LocalInput
extends RefCounted
## Keyboard/mouse + touch state -> same quantized InputFrame.
var yaw: float = -PI / 2.0
var pitch: float = 0.0
var hover_toggle: bool = false
var touch_move := Vector2.ZERO # joystick x/y
var touch_fire: bool = false
var touch_dash: bool = false
var touch_up: bool = false
var touch_down: bool = false
var sensitivity: float = 0.55 # settings slider 0.3..2.5

func set_sensitivity(v: float) -> void:
	sensitivity = clampf(v, 0.3, 2.5)

func on_mouse_motion(rel: Vector2) -> void:
	yaw -= rel.x * 0.0018 * sensitivity
	pitch = clampf(pitch - rel.y * 0.0018 * sensitivity, -1.54, 1.54)

func on_touch_drag(rel: Vector2) -> void:
	yaw -= rel.x * 0.0035 * sensitivity
	pitch = clampf(pitch - rel.y * 0.0035 * sensitivity, -1.54, 1.54)

func make_frame(tick: int) -> InputFrame:
	var f := InputFrame.from_angles(yaw, pitch)
	f.tick = tick
	if Input.is_key_pressed(KEY_W): f.move_z += 127
	if Input.is_key_pressed(KEY_S): f.move_z -= 127
	if Input.is_key_pressed(KEY_D): f.move_x += 127
	if Input.is_key_pressed(KEY_A): f.move_x -= 127
	if Input.is_key_pressed(KEY_SPACE): f.move_y += 127
	if Input.is_key_pressed(KEY_CTRL): f.move_y -= 127
	f.move_x += int(touch_move.x * 127.0)
	f.move_z += int(-touch_move.y * 127.0)
	if touch_up: f.move_y += 127
	if touch_down: f.move_y -= 127
	if Input.is_mouse_button_pressed(MOUSE_BUTTON_LEFT) or touch_fire:
		f.buttons |= InputFrame.BTN_FIRE
	if Input.is_key_pressed(KEY_SHIFT) or touch_dash:
		f.buttons |= InputFrame.BTN_DASH
	if Input.is_mouse_button_pressed(MOUSE_BUTTON_RIGHT) or hover_toggle:
		f.buttons |= InputFrame.BTN_HOVER
	return f.sanitize()
