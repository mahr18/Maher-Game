extends SceneTree
## Collision checks for the P0 fix: no upward teleport when fully inside an
## obstacle, walls stay solid, and sliding along a surface keeps the other axis.
var game: Node
var step := 0
var wait := 0
var results: Array = []

func _initialize() -> void:
	game = (load("res://view/main.tscn") as PackedScene).instantiate()
	root.add_child(game)

func _ok(name: String, cond: bool, detail: String) -> void:
	results.append("%s %s (%s)" % ["PASS" if cond else "FAIL", name, detail])

func _inside(pos: Vector3, ob: Array) -> bool:
	var c: Vector3 = ob[0]
	var half: Vector3 = ob[1]
	return absf(pos.x - c.x) < half.x and absf(pos.y - c.y) < half.y and absf(pos.z - c.z) < half.z

func _process(_d: float) -> bool:
	if wait > 0:
		wait -= 1
		return false
	var w = game.world
	var e = w.entities[game.player_id]
	match step:
		0:
			game.set_3d_visible(false)
			wait = 4
		1:
			# 1. inside a tall thin box (wardrobe): the exit must be the shortest
			# face (the side), not the top
			var ob: Array = SimConfig.OBSTACLES[9] # wardrobe, half = 6.75 x 24.3 x 9.45
			var c: Vector3 = ob[0]
			e.pos = Vector3(c.x, c.y, c.z)
			e.vel = Vector3.ZERO
			w._apply_obstacles(e)
			var dy: float = absf(e.pos.y - c.y)
			var dx: float = absf(e.pos.x - c.x)
			_ok("shortest-face exit, not a pop out of the top",
				not _inside(e.pos, ob) and dy < 0.01 and dx > 1.0,
				"pos=%s dx=%0.2f dy=%0.2f" % [str(e.pos), dx, dy])
		2:
			# 2. walls stay solid at speed
			var h: Vector3 = SimConfig.ROOM_HALF
			e.pos = Vector3(h.x - 2.0, 0.0, 0.0)
			e.vel = Vector3(60.0, 0.0, 0.0)
			for i in 30:
				e.pos += e.vel * SimConfig.DT
				w._apply_hard_bounds(e)
			_ok("wall stops a fast body", e.pos.x <= h.x - SimConfig.RADIUS + 0.001,
				"x=%0.2f limit=%0.2f" % [e.pos.x, h.x - SimConfig.RADIUS])
		3:
			# 3. sliding: pushing diagonally into a wall keeps the other axis moving
			var h2: Vector3 = SimConfig.ROOM_HALF
			e.pos = Vector3(h2.x - SimConfig.RADIUS - 0.01, 0.0, 0.0)
			e.vel = Vector3(30.0, 0.0, 12.0)
			var z0: float = e.pos.z
			for i in 10:
				e.pos += e.vel * SimConfig.DT
				w._apply_hard_bounds(e)
			_ok("slide along the wall keeps forward motion", e.pos.z - z0 > 0.5,
				"dz=%0.2f" % (e.pos.z - z0))
			for r in results:
				print(r)
			var fails := 0
			for r in results:
				if String(r).begins_with("FAIL"):
					fails += 1
			print("COLLISION TEST done: ", results.size(), " checks, ", fails, " failed")
			quit(0)
			return true
	step += 1
	return false
