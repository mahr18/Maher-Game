extends SceneTree
## Special ability rules: pushes enemies, never allies, respects the cooldown,
## and never puts an enemy outside the room.
var game: Node
var step := 0
var wait := 0
var results: Array = []

func _initialize() -> void:
	game = (load("res://view/main.tscn") as PackedScene).instantiate()
	root.add_child(game)

func _ok(n: String, c: bool, d: String) -> void:
	results.append("%s %s (%s)" % ["PASS" if c else "FAIL", n, d])

func _process(_d: float) -> bool:
	if wait > 0:
		wait -= 1
		return false
	var w = game.world
	var me = w.entities[game.player_id]
	var mate = null
	var foe = null
	for e in w.entities:
		if e.id == me.id:
			continue
		if e.team == me.team and mate == null:
			mate = e
		if e.team != me.team and foe == null:
			foe = e
	match step:
		0:
			game.set_3d_visible(false)
			wait = 4
		1:
			me.pos = Vector3(0, 0, 0)
			me.special_cooldown = 0
			foe.pos = Vector3(3, 0, 0)
			foe.vel = Vector3.ZERO
			mate.pos = Vector3(0, 0, 3)
			mate.vel = Vector3.ZERO
			var f := InputFrame.from_angles(0.0, 0.0)
			f.buttons = InputFrame.BTN_SPECIAL
			var inputs := {me.id: f}
			for e in w.entities:
				if e.id != me.id:
					inputs[e.id] = InputFrame.from_angles(0.0, 0.0)
			w.step(inputs)
			_ok("enemy is pushed away from the player", foe.vel.length() > 5.0 and foe.vel.x > 0.0,
				"foe.vel=%s" % str(foe.vel))
			_ok("ally is never pushed", mate.vel.length() < 0.01, "mate.vel=%s" % str(mate.vel))
			_ok("cooldown starts after use", me.special_cooldown == SimConfig.SPECIAL_COOLDOWN_TICKS,
				"cd=%d" % me.special_cooldown)
		2:
			# second press while on cooldown must do nothing
			var before: Vector3 = foe.vel
			var f2 := InputFrame.from_angles(0.0, 0.0)
			f2.buttons = InputFrame.BTN_SPECIAL
			var inputs2 := {me.id: f2}
			for e in w.entities:
				if e.id != me.id:
					inputs2[e.id] = InputFrame.from_angles(0.0, 0.0)
			foe.vel = Vector3.ZERO
			w.step(inputs2)
			_ok("no second pulse while on cooldown", foe.vel.length() < 0.01,
				"foe.vel=%s cd=%d" % [str(foe.vel), me.special_cooldown])
		3:
			# an enemy near the wall must not be pushed outside the room
			var h: Vector3 = SimConfig.ROOM_HALF
			me.pos = Vector3(h.x - 4.0, 0, 0)
			me.special_cooldown = 0
			foe.pos = Vector3(h.x - 1.5, 0, 0)
			foe.vel = Vector3.ZERO
			var f3 := InputFrame.from_angles(0.0, 0.0)
			f3.buttons = InputFrame.BTN_SPECIAL
			var inputs3 := {me.id: f3}
			for e in w.entities:
				if e.id != me.id:
					inputs3[e.id] = InputFrame.from_angles(0.0, 0.0)
			for i in 40:
				w.step(inputs3)
				inputs3[me.id] = InputFrame.from_angles(0.0, 0.0)
			_ok("enemy is never pushed through the wall", foe.pos.x <= SimConfig.ROOM_HALF.x - SimConfig.RADIUS + 0.01,
				"foe.x=%0.2f limit=%0.2f" % [foe.pos.x, SimConfig.ROOM_HALF.x - SimConfig.RADIUS])
			for r in results:
				print(r)
			var fails := 0
			for r in results:
				if String(r).begins_with("FAIL"):
					fails += 1
			print("SPECIAL TEST done: ", results.size(), " checks, ", fails, " failed")
			quit(0)
			return true
	step += 1
	return false
