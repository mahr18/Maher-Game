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
var touch_special: bool = false
var sensitivity: float = 0.55 # settings slider 0.3..2.5

func set_sensitivity(v: float) -> void:
	sensitivity = clampf(v, 0.3, 2.5)

func on_mouse_motion(rel: Vector2) -> void:
	yaw -= rel.x * 0.0018 * sensitivity
	pitch = clampf(pitch - rel.y * 0.0018 * sensitivity, -1.54, 1.54)

## ---- touch: one entry per finger, so a movement finger and a look finger
## ---- can never take each other's events -------------------------------
const STICK_RADIUS := 96.0
const STICK_DEAD := 0.12

var fingers: Dictionary = {} # index -> {kind, start, pos}
var move_finger: int = -1
var look_finger: int = -1

func begin_finger(idx: int, pos: Vector2, kind: String) -> void:
	fingers[idx] = {"kind": kind, "start": pos, "pos": pos}
	if kind == "move":
		move_finger = idx
		_update_move(idx)
	elif look_finger < 0:
		look_finger = idx

func drag_finger(idx: int, pos: Vector2) -> void:
	if not fingers.has(idx):
		return
	var f: Dictionary = fingers[idx]
	if String(f["kind"]) == "look":
		on_touch_drag(pos - (f["pos"] as Vector2))
	else:
		f["pos"] = pos
		_update_move(idx)
	fingers[idx] = f

func end_finger(idx: int) -> void:
	fingers.erase(idx)
	if idx == move_finger:
		move_finger = -1
		touch_move = Vector2.ZERO
	if idx == look_finger:
		look_finger = -1

func release_all() -> void:
	fingers.clear()
	move_finger = -1
	look_finger = -1
	touch_move = Vector2.ZERO
	touch_fire = false
	touch_dash = false
	touch_up = false
	touch_down = false
	touch_special = false

func _update_move(idx: int) -> void:
	var f: Dictionary = fingers.get(idx, {})
	if f.is_empty():
		return
	var d: Vector2 = (f["pos"] as Vector2) - (f["start"] as Vector2)
	var v := d / STICK_RADIUS
	if v.length() > 1.0:
		v = v.normalized()
	var m := v.length()
	if m < STICK_DEAD:
		touch_move = Vector2.ZERO
	else:
		touch_move = v * ((m - STICK_DEAD) / (1.0 - STICK_DEAD))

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
	if (Input.is_mouse_button_pressed(MOUSE_BUTTON_LEFT) and fingers.is_empty()) or touch_fire:
		f.buttons |= InputFrame.BTN_FIRE
	if touch_special:
		f.buttons |= InputFrame.BTN_SPECIAL
	if Input.is_key_pressed(KEY_SHIFT) or touch_dash:
		f.buttons |= InputFrame.BTN_DASH
	if (Input.is_mouse_button_pressed(MOUSE_BUTTON_RIGHT) and fingers.is_empty()) or hover_toggle:
		f.buttons |= InputFrame.BTN_HOVER
	return f.sanitize()
