class_name BotBrain
extends RefCounted
## Bot emits the same InputFrame as a player; never moves its body directly.
## Beginner bot: short sight, slow reaction, poor aim, slow flight. Deterministic.
var _seed: int
var _waypoint: Vector3 = Vector3.ZERO
var _wp_ticks: int = 0
var _ticks: int = 0
var _seen_ticks: int = 0

func _init(seed_value: int = 12345) -> void:
	_seed = seed_value

func _rand() -> float:
	_seed = (_seed * 1103515245 + 12345) & 0x7fffffff
	return float(_seed) / 2147483647.0

func make_frame(world: SimWorld, self_id: int) -> InputFrame:
	var me = world.entities[self_id]
	var f := InputFrame.new()
	if not me.alive:
		return f
	var target = null
	_ticks += 1
	var best := 16.0
	for e in world.entities:
		if e.team == me.team or not e.alive:
			continue
		var to: Vector3 = e.pos - me.pos
		var dist := to.length()
		if dist > best:
			continue
		var facing := SimWorld.aim_dir(me.yaw, me.pitch)
		if dist > 0.01 and facing.angle_to(to.normalized()) > deg_to_rad(35.0):
			continue # outside perception cone: no omniscience
		best = dist
		target = e
	var goal: Vector3
	if target != null:
		_seen_ticks += 1
		goal = target.pos
		# 1.25s reaction delay, short bursts only: easy for a beginner.
		if best < 12.0 and _seen_ticks > 75 and (_ticks % 90) < 25:
			f.buttons |= InputFrame.BTN_FIRE
		# push an enemy that has closed right in, when it is ready
		if best < 5.0 and me.special_cooldown <= 0:
			f.buttons |= InputFrame.BTN_SPECIAL
	else:
		_seen_ticks = 0
		_wp_ticks -= 1
		if _wp_ticks <= 0 or me.pos.distance_to(_waypoint) < 3.0:
			_waypoint = SimConfig.HIDE_SPOTS[int(_rand() * SimConfig.HIDE_SPOTS.size()) % SimConfig.HIDE_SPOTS.size()]
			_wp_ticks = 300
		goal = _waypoint
	var to_goal: Vector3 = goal - me.pos
	var yaw := atan2(-to_goal.x, -to_goal.z)
	var pitch := atan2(to_goal.y, Vector2(to_goal.x, to_goal.z).length())
	if target != null: # large deterministic aim error, slowly wandering
		yaw += sin(float(_ticks) * 0.021) * 0.16
		pitch += cos(float(_ticks) * 0.017) * 0.11
	var frame := InputFrame.from_angles(yaw, pitch)
	frame.buttons = f.buttons
	frame.move_z = 48 # beginner: much slower than player
	frame.move_y = int(clampf(to_goal.y * 8.0, -127.0, 127.0))
	return frame.sanitize()
