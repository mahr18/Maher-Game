extends SceneTree
## Synthetic multi-touch check: three fingers, independent ids, no stealing.
## This proves the engine code paths, NOT iOS behaviour. Run:
##   godot --headless --path . -s tools/touch_test.gd

var game: Node
var step := 0
var wait := 0
var results: Array = []
var yaw0 := 0.0
var move_after_one := Vector2.ZERO
var move_after_two := Vector2.ZERO
var yaw_after_two := 0.0
var yaw_after_release := 0.0

func _initialize() -> void:
	game = (load("res://view/main.tscn") as PackedScene).instantiate()
	root.add_child(game)

func _touch(idx: int, pos: Vector2, pressed: bool) -> void:
	var e := InputEventScreenTouch.new()
	e.index = idx
	e.position = pos
	e.pressed = pressed
	root.push_input(e, true)

func _drag(idx: int, pos: Vector2, rel: Vector2) -> void:
	var e := InputEventScreenDrag.new()
	e.index = idx
	e.position = pos
	e.relative = rel
	root.push_input(e, true)

func _ok(name: String, cond: bool, detail: String) -> void:
	results.append("%s %s (%s)" % ["PASS" if cond else "FAIL", name, detail])

func _process(_d: float) -> bool:
	if wait > 0:
		wait -= 1
		return false
	var local = game.local
	match step:
		0:
			game.player_team = 0
			game.pending_team_size = 4
			game.start_match({"team": 0, "size": 4})
			wait = 12
		1:
			# finger 0: thumb on the stick, pushed forward
			var c: Vector2 = game.hud.joy_base.position + game.hud.joy_base.size * 0.5
			_touch(0, c, true)
			_drag(0, c + Vector2(0, -80), Vector2(0, -80))
			wait = 3
		2:
			move_after_one = local.touch_move
			_ok("finger 0 moves the stick", move_after_one.length() > 0.5,
				"touch_move=%s" % str(move_after_one))
			# finger 1: look around from mid-screen
			yaw0 = local.yaw
			_touch(1, Vector2(800, 300), true)
			_drag(1, Vector2(880, 300), Vector2(80, 0))
			wait = 3
		3:
			move_after_two = local.touch_move
			yaw_after_two = local.yaw
			_ok("finger 1 turns the camera", absf(yaw_after_two - yaw0) > 0.01,
				"yaw %0.3f -> %0.3f" % [yaw0, yaw_after_two])
			_ok("look finger did not steal the stick",
				absf(move_after_two.length() - move_after_one.length()) < 0.001,
				"move %0.3f vs %0.3f" % [move_after_one.length(), move_after_two.length()])
			# finger 2: fire button press (third finger) while both are held
			var b: Button = game.hud.shoot_btn
			var p: Vector2 = b.get_global_transform_with_canvas() * (b.size * 0.5)
			_touch(2, p, true)
			wait = 3
		4:
			_ok("third finger fires while moving and looking", local.touch_fire == true,
				"touch_fire=%s move=%0.2f" % [str(local.touch_fire), local.touch_move.length()])
			# lift the movement finger only
			var c2: Vector2 = game.hud.joy_base.position + game.hud.joy_base.size * 0.5
			_touch(0, c2 + Vector2(0, -80), false)
			wait = 3
		5:
			_ok("lifting the stick finger stops movement", local.touch_move.length() < 0.001,
				"touch_move=%s" % str(local.touch_move))
			yaw_after_release = local.yaw
			_drag(1, Vector2(960, 300), Vector2(80, 0))
			wait = 3
		6:
			_ok("camera finger still works after the stick is released",
				absf(local.yaw - yaw_after_release) > 0.01,
				"yaw %0.3f -> %0.3f" % [yaw_after_release, local.yaw])
			# focus loss must clear everything
			game.notification(NOTIFICATION_APPLICATION_FOCUS_OUT)
			wait = 2
		7:
			_ok("focus loss clears every finger and button",
				local.fingers.is_empty() and local.touch_move == Vector2.ZERO and not local.touch_fire,
				"fingers=%d fire=%s" % [local.fingers.size(), str(local.touch_fire)])
			for r in results:
				print(r)
			var fails := 0
			for r in results:
				if String(r).begins_with("FAIL"):
					fails += 1
			print("TOUCH TEST done: ", results.size(), " checks, ", fails, " failed")
			quit(0)
			return true
	step += 1
	return false
