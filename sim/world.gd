class_name SimWorld
extends RefCounted
## Pure simulation: no Node, no rendering, no get_tree(). 60 Hz fixed step.

class Entity:
	var id: int
	var team: int
	var pos: Vector3
	var vel: Vector3 = Vector3.ZERO
	var yaw: float = 0.0
	var pitch: float = 0.0
	var health: float = SimConfig.MAX_HEALTH
	var alive: bool = true
	var respawn_ticks: int = 0
	var fire_cooldown: int = 0
	var special_cooldown: int = 0
	var special_ticks: int = 0
	var eliminations: int = 0
	var deaths: int = 0
	# last hit landed on this entity, for the view's feedback layer
	var last_damage: float = 0.0
	var last_crit: bool = false
	var last_hitter: int = -1
	var last_hit_tick: int = -1

var tick: int = 0
var entities: Array = []
var projectiles: Array = [] # {pos,vel,owner,team,life}
var pulses: Array = [] # {pos,team,tick} - view reads and clears this
var match_ticks: int = 0
var match_over: bool = false
var winner: int = -2 # -2 running, -1 draw, 0 flies, 1 mosquitoes

func add_entity(team: int) -> int:
	var e := Entity.new()
	e.id = entities.size()
	e.team = team
	e.pos = SimConfig.SPAWNS[team][entities.size() % 4]
	e.yaw = -PI / 2.0 if team == 0 else PI / 2.0
	entities.append(e)
	return e.id

static func forward_of(yaw: float) -> Vector3:
	return Vector3(-sin(yaw), 0.0, -cos(yaw))

static func right_of(yaw: float) -> Vector3:
	return Vector3(cos(yaw), 0.0, -sin(yaw))

static func aim_dir(yaw: float, pitch: float) -> Vector3:
	return Vector3(-sin(yaw) * cos(pitch), sin(pitch), -cos(yaw) * cos(pitch))

func team_scores() -> Array:
	var ts := [0, 0]
	for e in entities:
		ts[e.team] += e.eliminations
	return ts

func reset_match() -> void:
	# Clean start / rematch: same entities & teams, everything else zeroed.
	tick = 0
	match_ticks = 0
	match_over = false
	winner = -2
	projectiles.clear()
	for e in entities:
		e.pos = SimConfig.SPAWNS[e.team][e.id % 4]
		e.vel = Vector3.ZERO
		e.yaw = -PI / 2.0 if e.team == 0 else PI / 2.0
		e.pitch = 0.0
		e.health = SimConfig.MAX_HEALTH
		e.alive = true
		e.respawn_ticks = 0
		e.fire_cooldown = 0
		e.eliminations = 0
		e.deaths = 0

func _check_match_end() -> void:
	if match_over:
		return
	var ts := team_scores()
	if ts[0] >= SimConfig.MATCH_TARGET_SCORE or ts[1] >= SimConfig.MATCH_TARGET_SCORE \
			or match_ticks >= SimConfig.MATCH_TIME_TICKS:
		match_over = true
		winner = 0 if ts[0] > ts[1] else (1 if ts[1] > ts[0] else -1)

func step(inputs: Dictionary) -> void:
	if match_over:
		return # frozen final state until reset_match()
	tick += 1
	match_ticks += 1
	for e in entities:
		if not e.alive:
			e.respawn_ticks -= 1
			if e.respawn_ticks <= 0:
				e.alive = true
				e.health = SimConfig.MAX_HEALTH
				e.pos = SimConfig.SPAWNS[e.team][(e.id + tick / 600) % 4]
				e.vel = Vector3.ZERO
			continue
		var f: InputFrame = inputs.get(e.id, InputFrame.new())
		f.sanitize()
		e.yaw = f.yaw_rad()
		e.pitch = f.pitch_rad()
		var mx := float(f.move_x) / 127.0
		var my := float(f.move_y) / 127.0
		var mz := float(f.move_z) / 127.0
		# Altitude follows pitch while moving forward (inside sim, verifiable).
		my += sin(e.pitch) * mz
		var horiz := right_of(e.yaw) * mx + forward_of(e.yaw) * mz
		if horiz.length() > 1.0:
			horiz = horiz.normalized()
		var speed := SimConfig.CRUISE
		if f.buttons & InputFrame.BTN_HOVER:
			speed *= SimConfig.HOVER_FACTOR
		elif f.buttons & InputFrame.BTN_DASH and (horiz.length() > 0.01 or absf(my) > 0.01):
			speed = SimConfig.DASH
		var desired := horiz * speed
		desired.y = clampf(my, -1.0, 1.0) * SimConfig.VERTICAL * (speed / SimConfig.CRUISE)
		var k := SimConfig.K_ACCEL if desired.length() > 0.01 else SimConfig.K_STOP
		e.vel = e.vel.lerp(desired, 1.0 - exp(-k * SimConfig.DT))
		e.pos += e.vel * SimConfig.DT
		_apply_obstacles(e)
		_apply_hard_bounds(e) # LAST: walls are solid, never exit room
		if e.fire_cooldown > 0:
			e.fire_cooldown -= 1
		if e.special_cooldown > 0:
			e.special_cooldown -= 1
		if e.special_ticks > 0:
			e.special_ticks -= 1
		if (f.buttons & InputFrame.BTN_SPECIAL) and e.alive and e.special_cooldown <= 0:
			_fire_special(e)
		if (f.buttons & InputFrame.BTN_FIRE) and e.fire_cooldown <= 0:
			e.fire_cooldown = SimConfig.BUBBLE_COOLDOWN_TICKS
			projectiles.append({
				"pos": e.pos + aim_dir(e.yaw, e.pitch) * 1.0,
				"vel": aim_dir(e.yaw, e.pitch) * SimConfig.BUBBLE_SPEED,
				"owner": e.id, "team": e.team, "dist": 0.0,
				"life": SimConfig.BUBBLE_RANGE / SimConfig.BUBBLE_SPEED})
	_step_projectiles()
	_check_match_end()

func _fire_special(e: Entity) -> void:
	## Push pulse: shoves nearby enemies away from the player. No damage, never
	## allies, never through a wall (the normal obstacle and wall passes run
	## right after this and clamp them back inside).
	e.special_cooldown = SimConfig.SPECIAL_COOLDOWN_TICKS
	e.special_ticks = SimConfig.SPECIAL_TICKS
	pulses.append({"pos": e.pos, "team": e.team, "tick": tick})
	for other in entities:
		if other.id == e.id or other.team == e.team or not other.alive:
			continue
		var d: Vector3 = other.pos - e.pos
		var dist: float = d.length()
		if dist > SimConfig.SPECIAL_RADIUS:
			continue
		var dir: Vector3 = d / maxf(dist, 0.001)
		var falloff: float = 1.0 - (dist / SimConfig.SPECIAL_RADIUS) * 0.5
		other.vel += dir * SimConfig.SPECIAL_PUSH * falloff


func _apply_hard_bounds(e: Entity) -> void:
	# Solid walls/floor/ceiling: clamp position AND cancel outward velocity,
	# so flying into a wall slides along it and can never leave the room.
	var h := SimConfig.ROOM_HALF
	for axis in 3:
		var limit: float = h[axis] - SimConfig.RADIUS
		var soft: float = limit - SimConfig.SOFT_MARGIN
		if e.pos[axis] > soft and e.vel[axis] > 0.0:
			e.vel[axis] *= maxf(0.0, 1.0 - (e.pos[axis] - soft) / SimConfig.SOFT_MARGIN)
		elif e.pos[axis] < -soft and e.vel[axis] < 0.0:
			e.vel[axis] *= maxf(0.0, 1.0 - (-soft - e.pos[axis]) / SimConfig.SOFT_MARGIN)
		if e.pos[axis] >= limit:
			e.pos[axis] = limit
			if e.vel[axis] > 0.0: e.vel[axis] = 0.0
		elif e.pos[axis] <= -limit:
			e.pos[axis] = -limit
			if e.vel[axis] < 0.0: e.vel[axis] = 0.0

func _apply_obstacles(e: Entity) -> void:
	for ob in SimConfig.OBSTACLES:
		var c: Vector3 = ob[0]
		var half: Vector3 = ob[1]
		var closest := Vector3(
			clampf(e.pos.x, c.x - half.x, c.x + half.x),
			clampf(e.pos.y, c.y - half.y, c.y + half.y),
			clampf(e.pos.z, c.z - half.z, c.z + half.z))
		var d := e.pos - closest
		var dist := d.length()
		if dist < SimConfig.RADIUS:
			if dist < 0.0001:
				# fully inside the box: leave through the nearest face instead of
				# always popping out of the top (that pop read as a sudden jump)
				var best_axis := 0
				var best_dist := INF
				var best_sign := 1.0
				for a in 3:
					var to_pos: float = (c[a] + half[a]) - e.pos[a]
					var to_neg: float = e.pos[a] - (c[a] - half[a])
					if to_pos < best_dist:
						best_dist = to_pos
						best_axis = a
						best_sign = 1.0
					if to_neg < best_dist:
						best_dist = to_neg
						best_axis = a
						best_sign = -1.0
				e.pos[best_axis] = c[best_axis] + best_sign * (half[best_axis] + SimConfig.RADIUS)
				if e.vel[best_axis] * best_sign < 0.0:
					e.vel[best_axis] = 0.0
			else:
				e.pos = closest + d / dist * SimConfig.RADIUS
				var n := d / dist
				if e.vel.dot(n) < 0.0:
					e.vel -= n * e.vel.dot(n)

func _step_projectiles() -> void:
	var kept: Array = []
	for p in projectiles:
		p.pos += p.vel * SimConfig.DT
		p.life -= SimConfig.DT
		p["dist"] = float(p.get("dist", 0.0)) + p.vel.length() * SimConfig.DT
		var h := SimConfig.ROOM_HALF
		var dead: bool = p.life <= 0.0 or absf(p.pos.x) > h.x or absf(p.pos.y) > h.y or absf(p.pos.z) > h.z
		if not dead: # cover blocks bubbles: hiding actually works
			for ob in SimConfig.OBSTACLES:
				var c: Vector3 = ob[0]
				var half: Vector3 = ob[1]
				if absf(p.pos.x - c.x) < half.x and absf(p.pos.y - c.y) < half.y \
						and absf(p.pos.z - c.z) < half.z:
					dead = true
					break
		if not dead:
			for e in entities:
				if e.alive and e.team != p.team and e.pos.distance_to(p.pos) < 0.9:
					var crit: bool = float(p.get("dist", 0.0)) >= SimConfig.CRIT_DISTANCE
					var dmg: float = SimConfig.BUBBLE_DAMAGE * (SimConfig.CRIT_MULT if crit else 1.0)
					e.health -= dmg
					e.last_damage = dmg
					e.last_crit = crit
					e.last_hitter = p.owner
					e.last_hit_tick = tick
					dead = true
					if e.health <= 0.0:
						e.alive = false
						e.respawn_ticks = SimConfig.RESPAWN_TICKS
						entities[p.owner].eliminations += 1
						e.deaths += 1
					break
		if not dead:
			kept.append(p)
	projectiles = kept

func state_hash() -> int:
	var h := 1469598103
	for e in entities:
		for v in [e.pos.x, e.pos.y, e.pos.z, e.vel.x, e.vel.y, e.vel.z, e.health]:
			h = (h ^ int(round(v * 1000.0))) * 16777619 & 0x7fffffff
		h = (h ^ (e.respawn_ticks + e.eliminations * 1000)) * 16777619 & 0x7fffffff
	return h
