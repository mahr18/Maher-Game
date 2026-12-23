extends SceneTree
## Headless determinism + fault-injection tests. Exit 0 = all pass.
var failures: int = 0

func check(name: String, cond: bool) -> void:
	print(("PASS " if cond else "FAIL ") + name)
	if not cond:
		failures += 1

func scripted_frame(t: int, tamper: bool = false) -> InputFrame:
	var f := InputFrame.from_angles(sin(t * 0.01) * 1.5, cos(t * 0.013) * 0.4)
	f.move_z = 127
	f.move_x = int(sin(t * 0.02) * 127.0)
	f.move_y = int(cos(t * 0.017) * 80.0)
	if t % 90 < 30:
		f.buttons |= InputFrame.BTN_FIRE
	if t % 200 < 40:
		f.buttons |= InputFrame.BTN_DASH
	if tamper and t == 300:
		f.move_x = -127 # injected fault: must change outcome
	return f.sanitize()

func run_world(tamper: bool) -> SimWorld:
	var w := SimWorld.new()
	var a := w.add_entity(0)
	var b := w.add_entity(1)
	var bot := BotBrain.new(777)
	for t in 600:
		w.step({a: scripted_frame(t, tamper), b: bot.make_frame(w, b)})
	return w

func _init() -> void:
	# Determinism: identical inputs -> identical state (render-FPS independent).
	var w1 := run_world(false)
	var w2 := run_world(false)
	check("determinism_600_steps", w1.state_hash() == w2.state_hash())
	# Fault injection: one tampered input must diverge (tests catch wrong code).
	var w3 := run_world(true)
	check("fault_injection_diverges", w3.state_hash() != w1.state_hash())
	# Hand-computed speed: 1 step from rest, desired 11, k=6, dt=1/60.
	var w := SimWorld.new()
	var id := w.add_entity(0)
	var f := InputFrame.from_angles(-PI / 2.0, 0.0) # facing +X
	f.move_z = 127
	w.step({id: f})
	var expected := 11.0 * (1.0 - exp(-6.0 / 60.0))
	check("hand_computed_first_step_speed",
		absf(w.entities[id].vel.length() - expected) < 0.001)
	# Hover = 40% cruise after settling.
	var wh := SimWorld.new()
	var hid := wh.add_entity(0)
	var hf := InputFrame.from_angles(-PI / 2.0, 0.0)
	hf.move_z = 127
	hf.buttons = InputFrame.BTN_HOVER
	for t in 120:
		wh.step({hid: hf})
	check("hover_40pct", absf(wh.entities[hid].vel.length() - 4.4) < 0.05)
	# Soft bounds: never leaves room.
	var wb := SimWorld.new()
	var bid := wb.add_entity(0)
	var bf := InputFrame.from_angles(-PI / 2.0, 0.0)
	bf.move_z = 127
	bf.buttons = InputFrame.BTN_DASH
	var inside := true
	for t in 600:
		wb.step({bid: bf})
		var p: Vector3 = wb.entities[bid].pos
		var limit := SimConfig.ROOM_HALF - Vector3.ONE * SimConfig.RADIUS
		if absf(p.x) > limit.x or absf(p.y) > limit.y or absf(p.z) > limit.z:
			inside = false
	check("soft_bounds_hold", inside)
	# Bubble damage + elimination + 10s respawn.
	var wc := SimWorld.new()
	var shooter := wc.add_entity(0)
	var victim := wc.add_entity(1)
	wc.entities[shooter].pos = Vector3(0, 0, 0)
	wc.entities[victim].pos = Vector3(10, 0, 0)
	var sf := InputFrame.from_angles(-PI / 2.0, 0.0)
	sf.buttons = InputFrame.BTN_FIRE
	var idle := InputFrame.new()
	for t in 60 * 20:
		wc.step({shooter: sf, victim: idle})
		if not wc.entities[victim].alive:
			break
	check("bubble_eliminates", not wc.entities[victim].alive
		and wc.entities[shooter].eliminations == 1)
	var respawn_at: int = wc.entities[victim].respawn_ticks
	check("respawn_10s", respawn_at > 590 and respawn_at <= 600)
	for t in 601:
		wc.step({shooter: idle, victim: idle})
	check("respawned_full_health", wc.entities[victim].alive
		and wc.entities[victim].health == 100.0)
	# Anomalous input clamped, unknown buttons stripped.
	var bad := InputFrame.new()
	bad.move_x = 99999
	bad.pitch_q = 99999
	bad.buttons = 255
	bad.sanitize()
	check("input_clamped", bad.move_x == 127 and bad.pitch_q == 16254
		and bad.buttons == 15) # mask is FIRE|DASH|HOVER|SPECIAL = 1|2|4|8
	# Floating joystick reaches the same quantized movement as keyboard/bots.
	var touch := LocalInput.new()
	touch.touch_move = Vector2(0.5, -0.75)
	var touch_frame := touch.make_frame(1)
	check("touch_joystick_quantized", touch_frame.move_x == 63 and touch_frame.move_z == 95)
	# Match loop: reaching target score ends match, state freezes, reset is clean.
	var wm := SimWorld.new()
	var ms := wm.add_entity(0)
	var mv := wm.add_entity(1)
	wm.entities[ms].eliminations = SimConfig.MATCH_TARGET_SCORE - 1
	wm.entities[ms].pos = Vector3(0, 0, 0)
	wm.entities[mv].pos = Vector3(10, 0, 0)
	wm.entities[mv].health = 10.0
	var mf := InputFrame.from_angles(-PI / 2.0, 0.0)
	mf.buttons = InputFrame.BTN_FIRE
	for t in 60 * 5:
		wm.step({ms: mf, mv: idle})
		if wm.match_over:
			break
	check("match_ends_at_target", wm.match_over and wm.winner == 0
		and wm.team_scores()[0] == SimConfig.MATCH_TARGET_SCORE
		and wm.entities[mv].deaths == 1)
	var frozen_tick: int = wm.tick
	for t in 120:
		wm.step({ms: mf, mv: idle})
	check("match_state_frozen_after_end", wm.tick == frozen_tick)
	wm.reset_match()
	check("rematch_reset_clean", not wm.match_over and wm.winner == -2
		and wm.match_ticks == 0 and wm.team_scores() == [0, 0]
		and wm.entities[mv].alive and wm.entities[mv].health == 100.0
		and wm.entities[mv].deaths == 0 and wm.projectiles.is_empty())
	# Time limit with equal scores = draw.
	var wt := SimWorld.new()
	var ta := wt.add_entity(0)
	var tb := wt.add_entity(1)
	for t in SimConfig.MATCH_TIME_TICKS:
		wt.step({ta: idle, tb: idle})
	check("match_time_limit_draw", wt.match_over and wt.winner == -1)
	print("RESULT failures=", failures)
	quit(1 if failures > 0 else 0)
