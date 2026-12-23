class_name InputFrame
extends RefCounted
## Quantized input contract: identical for player, touch and bots.
const BTN_FIRE := 1
const BTN_DASH := 2
const BTN_HOVER := 4
const BTN_SPECIAL := 8
var move_x: int = 0 # -127..127 strafe
var move_y: int = 0 # -127..127 vertical
var move_z: int = 0 # -127..127 forward
var yaw_q: int = 0 # 0..65535 full turn
var pitch_q: int = 0 # -16254..16254 (~ +/-89 deg)
var buttons: int = 0
var tick: int = 0

func sanitize() -> InputFrame:
	move_x = clampi(move_x, -127, 127)
	move_y = clampi(move_y, -127, 127)
	move_z = clampi(move_z, -127, 127)
	yaw_q = ((yaw_q % 65536) + 65536) % 65536
	pitch_q = clampi(pitch_q, -16254, 16254)
	buttons = buttons & (BTN_FIRE | BTN_DASH | BTN_HOVER | BTN_SPECIAL)
	return self

func yaw_rad() -> float:
	return float(yaw_q) / 65536.0 * TAU

func pitch_rad() -> float:
	return float(pitch_q) / 65536.0 * TAU

static func from_angles(yaw: float, pitch: float) -> InputFrame:
	var f := InputFrame.new()
	f.yaw_q = int(round(yaw / TAU * 65536.0))
	f.pitch_q = int(round(pitch / TAU * 65536.0))
	return f.sanitize()
