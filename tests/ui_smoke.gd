extends SceneTree
## Headless smoke check for the new screen router: every screen in the art book
## exists, navigation and back work, and a match starts and ends cleanly.

var failures := 0


func check(name: String, ok: bool) -> void:
	print(("PASS " if ok else "FAIL ") + name)
	if not ok:
		failures += 1


func _initialize() -> void:
	call_deferred("_run")


func _run() -> void:
	var packed := load("res://view/main.tscn") as PackedScene
	check("main_scene_loads", packed != null)
	if packed == null:
		quit(1)
		return
	var game := packed.instantiate()
	root.add_child(game)
	await process_frame
	await process_frame
	var ui: UIRouter = game.ui
	check("router_built", ui != null)
	check("splash_is_first_screen", ui.current_name == "splash")
	check("25_screens_registered", UIRouter.REGISTRY.size() == 25)
	var missing: Array = []
	for name in UIRouter.REGISTRY.keys():
		var s = ui.go(String(name), {"won": true})
		if s == null or not s.visible:
			missing.append(name)
	check("every_screen_instantiates", missing.is_empty())
	if not missing.is_empty():
		print("   missing: ", missing)
	# back stack
	ui.stack.clear()
	ui.go("lobby", {}, false)
	ui.go("shop")
	ui.go("friends")
	check("back_stack_grows", ui.stack.size() == 2)
	ui.back()
	check("back_returns_to_previous", ui.current_name == "shop")
	ui.back()
	check("back_returns_to_lobby", ui.current_name == "lobby")
	check("back_stack_empty", not ui.can_back())
	# match: 4v4 roster (art book copy), hud, pause, leave
	game.player_team = 0
	game.pending_team_size = 4
	game.start_match({"team": 0, "size": 4})
	await process_frame
	check("team_battle_is_4v4", game.world.entities.size() == 8)
	var flies := 0
	for e in game.world.entities:
		if e.team == 0:
			flies += 1
	check("four_per_team", flies == 4)
	check("hud_visible_in_match", ui.current_name == "hud" and game.playing)
	game.set_paused(true)
	ui.go("pause", {}, false)
	check("pause_opens", ui.current_name == "pause" and game.paused)
	game.world.entities[game.player_id].eliminations = SimConfig.MATCH_TARGET_SCORE
	game.world._check_match_end()
	game._end_match()
	await process_frame
	check("result_screen_after_match", ui.current_name == "result" and not game.playing)
	game.leave_match()
	ui.go("lobby", {}, false)
	check("back_to_lobby", ui.current_name == "lobby" and not game.playing)
	print("RESULT failures=", failures)
	quit(1 if failures > 0 else 0)
