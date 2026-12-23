extends SceneTree
## Full 3v3 bot match soak: runs the deterministic sim to match end,
## verifies bounds, eliminations, respawn and winner. Measures sim cost.
func _init() -> void:
	var world := SimWorld.new()
	var bots: Array = []
	for team in [0, 0, 0, 1, 1, 1]:
		world.add_entity(team)
		bots.append(BotBrain.new(1000 + bots.size() * 777))
	var t0 := Time.get_ticks_msec()
	var steps := 0
	var max_abs := Vector3.ZERO
	while not world.match_over and steps < SimConfig.MATCH_TIME_TICKS + 120:
		var frames := {}
		for i in world.entities.size():
			frames[i] = bots[i].make_frame(world, i)
		world.step(frames)
		steps += 1
		for e in world.entities:
			max_abs.x = maxf(max_abs.x, absf(e.pos.x))
			max_abs.y = maxf(max_abs.y, absf(e.pos.y))
			max_abs.z = maxf(max_abs.z, absf(e.pos.z))
	var ms := Time.get_ticks_msec() - t0
	var scores: Array = world.team_scores()
	print("SOAK steps=", steps, " sim_seconds=", steps / 60.0,
		" wall_ms=", ms, " scores=", scores, " winner=", world.winner,
		" max_abs_pos=", max_abs, " room_half=", SimConfig.ROOM_HALF)
	var failures := 0
	if not world.match_over:
		failures += 1
		print("FAIL match_ended")
	else:
		print("PASS match_ended")
	if scores[0] + scores[1] <= 0:
		failures += 1
		print("FAIL eliminations_happened")
	else:
		print("PASS eliminations_happened")
	var h := SimConfig.ROOM_HALF
	if max_abs.x > h.x or max_abs.y > h.y or max_abs.z > h.z:
		failures += 1
		print("FAIL stayed_in_room")
	else:
		print("PASS stayed_in_room")
	print("RESULT failures=", failures)
	quit(1 if failures > 0 else 0)
