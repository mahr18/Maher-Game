extends SceneTree
## Sleepy Head v2 environment checks: structure, budgets, cover/spawn
## validity, and flight-route clearance against sim obstacles.
var failures := 0

func check(name: String, ok: bool, detail := "") -> void:
	print(("PASS " if ok else "FAIL ") + name + (" " + detail if detail != "" else ""))
	if not ok:
		failures += 1

func inside_obstacle(p: Vector3, margin := 0.0) -> bool:
	for ob in SimConfig.OBSTACLES:
		var c: Vector3 = ob[0]
		var h: Vector3 = ob[1]
		if absf(p.x - c.x) < h.x + margin and absf(p.y - c.y) < h.y + margin \
				and absf(p.z - c.z) < h.z + margin:
			return true
	return false

func route_clear(points: Array) -> bool:
	for i in points.size() - 1:
		var a: Vector3 = points[i]
		var b: Vector3 = points[i + 1]
		var steps := int(a.distance_to(b) / 1.5) + 1
		for s in steps + 1:
			var p := a.lerp(b, float(s) / float(steps))
			if inside_obstacle(p, SimConfig.RADIUS):
				print("  route blocked at ", p)
				return false
			var h := SimConfig.ROOM_HALF
			if absf(p.x) > h.x - 1.0 or absf(p.y) > h.y - 1.0 or absf(p.z) > h.z - 1.0:
				print("  route out of room at ", p)
				return false
	return true

func _init() -> void:
	var env: Node3D = load("res://view/sleepy_head_env.gd").new()
	get_root().add_child(env)
	# _ready runs on entering tree; in SceneTree script it may defer.
	if env.stats.static_groups == 0:
		env._ready()
	var mesh_instances := 0
	var surfaces := 0
	var tris := 0
	var stack: Array = [env]
	while not stack.is_empty():
		var n: Node = stack.pop_back()
		for ch in n.get_children():
			stack.append(ch)
		if n is MeshInstance3D:
			mesh_instances += 1
			var m := (n as MeshInstance3D).mesh
			if m:
				surfaces += m.get_surface_count()
				for s in m.get_surface_count():
					var arr := m.surface_get_arrays(s)
					var v: PackedVector3Array = arr[Mesh.ARRAY_VERTEX]
					if arr[Mesh.ARRAY_INDEX] == null:
						tris += v.size() / 3
					else:
						tris += (arr[Mesh.ARRAY_INDEX] as PackedInt32Array).size() / 3
	print("ENV mesh_instances=", mesh_instances, " surfaces=", surfaces,
		" triangles=", tris, " stats=", env.stats)
	check("env_static_groups_merged", env.stats.static_groups >= 8
		and env.stats.static_groups <= 16, str(env.stats.static_groups))
	check("env_draw_surfaces_budget", surfaces <= 45, str(surfaces))
	check("env_triangle_budget", tris > 20000 and tris <= 115000, str(tris))
	for node_name in ["SleeperBreathing", "CeilingMobile", "DustMotes"]:
		check("env_node_" + node_name, env.get_node_or_null(node_name) != null)
	var curtains := 0
	for ch in env.get_children():
		if ch.name.begins_with("Curtain"):
			curtains += 1
	check("env_two_curtains", curtains == 2, str(curtains))
	# Cover + spawn validity
	var hide_ok := true
	for p in SimConfig.HIDE_SPOTS:
		if inside_obstacle(p, 0.2):
			hide_ok = false
			print("  hide spot inside obstacle: ", p)
	check("hide_spots_clear", hide_ok, str(SimConfig.HIDE_SPOTS.size()))
	var spawn_ok := true
	for team in SimConfig.SPAWNS:
		for p in team:
			if inside_obstacle(p, 1.0):
				spawn_ok = false
				print("  spawn inside obstacle: ", p)
	check("spawns_clear", spawn_ok)
	# Flight routes A/B/C + connectors (waypoints in open air)
	var route_a := [Vector3(-30, -8, 26), Vector3(-14, -9, 24), Vector3(0, -8, 25),
		Vector3(14, -9, 24), Vector3(30, -8, 26), Vector3(30, -6, 6),
		Vector3(27, -4, -14), Vector3(0, -2, -13), Vector3(-27, -4, -14),
		Vector3(-30, -6, 6), Vector3(-30, -8, 26)]
	var route_b := [Vector3(-30, 2, 10), Vector3(-19, 0, 13), Vector3(0, 2, 8),
		Vector3(19, 0, 13), Vector3(30, 2, 10), Vector3(33, 4, -8),
		Vector3(20, 6, -15), Vector3(0, 8, -13), Vector3(-20, 6, -15),
		Vector3(-33, 4, -8), Vector3(-30, 2, 10)]
	var route_c := [Vector3(-45, 23, -27), Vector3(-24, 24, 10),
		Vector3(-24, 24, 27), Vector3(0, 25, 27), Vector3(24, 24, 27),
		Vector3(24, 24, 10), Vector3(45, 23, -27), Vector3(24, 22, -32),
		Vector3(0, 23, -27), Vector3(-24, 22, -32), Vector3(-45, 23, -27)]
	check("route_a_mattress_loop_clear", route_clear(route_a))
	check("route_b_pillow_headboard_clear", route_clear(route_b))
	check("route_c_curtain_wardrobe_clear", route_clear(route_c))
	var connector := [Vector3(0, -8, 25), Vector3(0, 2, 8), Vector3(0, 14, 18),
		Vector3(0, 25, 27)]
	check("routes_connected_vertically", route_clear(connector))
	print("RESULT failures=", failures)
	quit(1 if failures > 0 else 0)
