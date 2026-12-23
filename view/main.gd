extends Node3D
## View only: reads sim, never writes to it. All screens live in view/ui and
## view/screens; this file owns the 3D world, the match loop and the app state.

var world := SimWorld.new()
var bots: Array = [] # BotBrain per entity id (null = player)
var local := LocalInput.new()
var player_id: int
var bot_id: int
## Currency lives in the saved player state, so anything that spends or earns
## writes straight through to disk instead of only changing the screen.
var coins: int:
	get:
		var p := _player_state()
		return p.coins if p != null else 12450
	set(v):
		var p := _player_state()
		if p != null:
			p.coins = v
			p.save_state()
var gems: int:
	get:
		var p := _player_state()
		return p.gems if p != null else 320
	set(v):
		var p := _player_state()
		if p != null:
			p.gems = v
			p.save_state()


func _player_state() -> Node:
	return get_node_or_null("/root/Player")
var accumulator: float = 0.0
var bodies: Array = [] # {root, wings:[l,r], bank, pitch_vis, prev_yaw, flap}
var proj_pool: Array = []
var burst_pool: Array = [] # pooled hit bursts {node,t} (view only)
var pulse_pool: Array = [] # pooled pulse bubbles {node,mat,dir,origin,t} (view only)
const PULSE_BUBBLES := 12
var camera: Camera3D
var playing: bool = false
var paused: bool = false
var match_ticks: int = 0
var buzz_players: Array = []
var prev_proj_count: int = 0
var _hitstop: int = 0            # frames of hit-stop left (view only)
var _target_ring: MeshInstance3D
var _hitmark_pool: Array = []
var _float_labels: Array = []
var force_touch_ui: bool = false # tests / touch devices
var lobby_cam_t: float = 0.0

# ---- app state shared with the screens -----------------------------------
var ui: UIRouter
var hud: HudScreen = null
var hud_note: Label = null
var player_team: int = 0
var match_mode: int = 0        # 0 team battle, 1 clan war (not built)
var match_map: int = 0         # 0 bedroom, 1..3 not built
var pending_team_size: int = 4
var team_size: int = 4
var vfx_density: float = 0.8
var hide_insects: bool = false
var sun: DirectionalLight3D = null
var world_env: Environment = null
var settings := {
	"quality": 2, "fps": 60, "shadows": true, "effects": 0.8,
	"brightness": 1.0, "aa": true, "volume": 0.8, "sensitivity": 0.55,
}

const CHARACTERS := ["res://assets/characters/fly.glb",
	"res://assets/characters/mosquito.glb"]
# v2 trial: rigged FBX candidates live beside (not instead of) the
# current GLB characters. Flip to false to return to the stable pair.
const USE_V2_TRIAL := true
const CHARACTERS_V2 := ["res://assets/characters_v2_trial/fly_v2.fbx",
	"res://assets/characters_v2_trial/mosquito_v2.fbx"]
const USE_NEW_ENV := true


func _ready() -> void:
	player_id = world.add_entity(0)
	bots.append(null)
	_spawn_teams(4)
	_build_room()
	for e in world.entities:
		bodies.append(_build_insect(e.team))
	camera = Camera3D.new()
	camera.fov = 70.0
	add_child(camera)
	var light := DirectionalLight3D.new()
	light.rotation_degrees = Vector3(-50, -30, 0)
	light.light_color = Color(1.0, 0.85, 0.68)
	light.light_energy = 0.9
	light.shadow_enabled = true
	light.directional_shadow_max_distance = 120.0
	sun = light
	var lamp := OmniLight3D.new() # warm lamp glow (Sleepy Head)
	lamp.position = Vector3(39.15, -2.4, -10.8)
	lamp.light_color = Color(1.0, 0.62, 0.32)
	lamp.light_energy = 1.25
	lamp.omni_range = 46.0
	add_child(lamp)
	var lamp2 := OmniLight3D.new()
	lamp2.position = Vector3(-39.15, -2.4, -10.8)
	lamp2.light_color = Color(1.0, 0.62, 0.32)
	lamp2.light_energy = 1.1
	lamp2.omni_range = 46.0
	add_child(lamp2)
	var fill := OmniLight3D.new() # soft warm centre over bed
	fill.position = Vector3(0, 19, 14)
	fill.light_color = Color(1.0, 0.8, 0.6)
	fill.light_energy = 0.6
	fill.omni_range = 74.0
	add_child(fill)
	add_child(light)
	var env := WorldEnvironment.new()
	var e := Environment.new()
	e.background_mode = Environment.BG_SKY
	var sky := Sky.new()
	var sky_mat := ProceduralSkyMaterial.new()
	sky_mat.sky_top_color = Color(0.10, 0.10, 0.28)
	sky_mat.sky_horizon_color = Color(0.98, 0.62, 0.42)
	sky_mat.ground_bottom_color = Color(0.16, 0.10, 0.16)
	sky_mat.ground_horizon_color = Color(0.55, 0.36, 0.34)
	sky.sky_material = sky_mat
	e.sky = sky
	e.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	e.ambient_light_color = Color(0.92, 0.78, 0.68)
	e.ambient_light_energy = 0.52
	e.tonemap_mode = Environment.TONE_MAPPER_FILMIC
	e.adjustment_enabled = true
	e.adjustment_brightness = 0.98
	e.adjustment_contrast = 1.07
	e.adjustment_saturation = 1.12
	e.fog_enabled = true
	e.fog_light_color = Color(0.45, 0.34, 0.42)
	e.fog_density = 0.0016
	env.environment = e
	world_env = e
	add_child(env)
	_build_audio()
	_load_settings()
	_build_ui()


func _spawn_teams(size: int) -> void:
	## 4v4 by default (art book copy). Rebuilds the roster for 2v2 / 4v4.
	team_size = size
	world.entities.clear()
	bots.clear()
	world.projectiles.clear()
	for b in bodies:
		if b.has("root") and is_instance_valid(b["root"]):
			b["root"].queue_free()
	bodies.clear()
	player_id = world.add_entity(player_team)
	bots.append(null)
	for i in size - 1:
		world.add_entity(player_team)
		bots.append(BotBrain.new(1000 + i * 777))
	bot_id = world.add_entity(1 - player_team)
	bots.append(BotBrain.new(2000))
	for i in size - 1:
		world.add_entity(1 - player_team)
		bots.append(BotBrain.new(3000 + i * 555))



func _build_insect(team: int) -> Dictionary:
	var path: String = CHARACTERS_V2[team] if USE_V2_TRIAL else CHARACTERS[team]
	if USE_V2_TRIAL and not ResourceLoader.exists(path):
		path = CHARACTERS[team]
	if ResourceLoader.exists(path):
		var root := Node3D.new()
		add_child(root)
		var model: Node3D = (load(path) as PackedScene).instantiate()
		model.rotation.y = PI # glTF faces +Z, sim forward is -Z
		model.scale = Vector3.ONE * (0.80 if USE_V2_TRIAL else 0.92) # sim hitbox unchanged
		root.add_child(model)
		# baked body mesh: softer underside and faint banding, painted into the
		# vertex colours so the face materials stay exactly as imported
		var baked := "res://assets/characters_v2_trial/%s_body_shaded.res" % ("fly" if team == 0 else "mosquito")
		if USE_V2_TRIAL and ResourceLoader.exists(baked):
			for mi in model.find_children("*Opaque*", "MeshInstance3D", true, false):
				(mi as MeshInstance3D).mesh = load(baked)
		var wings: Array = []
		for child in model.find_children("*Wing*", "Node3D", true, false):
			wings.append(child)
			if child is MeshInstance3D: # FBX import drops wing alpha
				# same membrane material the character renders use, so the
				# in-match look and the art stills stay one design
				var wm := ShaderMaterial.new()
				wm.shader = load("res://assets/shaders/wing.gdshader")
				(child as MeshInstance3D).material_override = wm
		wings.sort_custom(func(a: Node, b: Node) -> bool: return a.name < b.name)
		var anim: AnimationPlayer = model.find_child("AnimationPlayer", true, false)
		var weapon := _build_bubble_blaster(team)
		root.add_child(weapon)
		return {"root": root, "wings": wings, "weapon": weapon, "bank": 0.0,
			"pitch_vis": 0.0, "prev_yaw": 0.0, "flap": randf() * TAU,
			"recoil": 0.0, "prev_cd": 0, "prev_health": 100.0, "hit_flash": 0.0,
			"anim": anim, "anim_name": "", "team": team}
	return _build_insect_fallback(team)

func _build_insect_fallback(team: int) -> Dictionary:
	var root := Node3D.new()
	add_child(root)
	var body := MeshInstance3D.new()
	var cap := CapsuleMesh.new()
	cap.radius = 0.55 if team == 0 else 0.42
	cap.height = 1.25
	body.mesh = cap
	body.rotation_degrees = Vector3(90, 0, 0) # capsule axis -> forward
	var mat := StandardMaterial3D.new()
	mat.albedo_color = Color(0.12, 0.71, 0.65) if team == 0 else Color(0.36, 0.16, 0.53)
	body.material_override = mat
	root.add_child(body)
	var eye_mat := StandardMaterial3D.new()
	eye_mat.albedo_color = Color(1.0, 0.77, 0.24) if team == 0 else Color(1.0, 0.3, 0.42)
	for s in [-1.0, 1.0]:
		var eye := MeshInstance3D.new()
		var sm := SphereMesh.new()
		sm.radius = 0.2
		sm.height = 0.4
		eye.mesh = sm
		eye.position = Vector3(0.28 * s, 0.18, -0.5)
		eye.material_override = eye_mat
		root.add_child(eye)
	var wings: Array = []
	var wing_mat := StandardMaterial3D.new()
	wing_mat.albedo_color = Color(0.9, 0.97, 1.0, 0.45)
	wing_mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	wing_mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	for s in [-1.0, 1.0]:
		var pivot := Node3D.new()
		pivot.position = Vector3(0.25 * s, 0.35, 0.05)
		root.add_child(pivot)
		var wing := MeshInstance3D.new()
		var sm2 := SphereMesh.new()
		sm2.radius = 0.5
		sm2.height = 1.0
		wing.mesh = sm2
		wing.scale = Vector3(1.5, 0.06, 0.75) # flat oval wing, no boxes
		wing.position = Vector3(0.75 * s, 0, 0.1)
		wing.material_override = wing_mat
		pivot.add_child(wing)
		wings.append(pivot)
	var weapon := _build_bubble_blaster(team)
	root.add_child(weapon)
	return {"root": root, "wings": wings, "weapon": weapon, "bank": 0.0,
		"pitch_vis": 0.0, "prev_yaw": 0.0, "flap": randf() * TAU,
		"recoil": 0.0, "prev_cd": 0, "prev_health": 100.0, "hit_flash": 0.0,
		"anim": null, "anim_name": "", "team": team}

# Bubble Blaster view model: cartoon blue body, soap tank, ring nozzle.
# Smooth primitives only (no boxes), 4 meshes per insect, team accent ring.

func _weapon_mat(color: Color, rough: float = 0.35) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.albedo_color = color
	m.roughness = rough
	m.metallic = 0.08
	return m

func _build_bubble_blaster(team: int) -> Node3D:
	var gun := Node3D.new()
	gun.name = "BubbleBlaster"
	gun.position = Vector3(0.48, -0.30, -0.55)
	var blue := _weapon_mat(Color(0.08, 0.45, 0.95))
	var accent := _weapon_mat(Color(1.0, 0.55, 0.10) if team == 0 else Color(1.0, 0.25, 0.55))
	var body := MeshInstance3D.new()
	var cap := CapsuleMesh.new()
	cap.radius = 0.17
	cap.height = 0.78
	cap.radial_segments = 16
	cap.rings = 6
	body.mesh = cap
	body.rotation_degrees = Vector3(90, 0, 0)
	body.material_override = blue
	gun.add_child(body)
	var tank := MeshInstance3D.new()
	var sph := SphereMesh.new()
	sph.radius = 0.23
	sph.height = 0.46
	sph.radial_segments = 20
	sph.rings = 12
	tank.mesh = sph
	tank.position = Vector3(0, 0.24, 0.14)
	var soap := StandardMaterial3D.new()
	soap.albedo_color = Color(0.45, 0.85, 1.0, 0.55)
	soap.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	soap.roughness = 0.08
	soap.rim_enabled = true
	soap.rim = 0.8
	soap.rim_tint = 0.9
	tank.material_override = soap
	gun.add_child(tank)
	var nozzle := MeshInstance3D.new()
	var tor := TorusMesh.new()
	tor.inner_radius = 0.13
	tor.outer_radius = 0.22
	tor.rings = 20
	tor.ring_segments = 10
	nozzle.mesh = tor
	nozzle.position = Vector3(0, 0, -0.42)
	nozzle.material_override = accent
	gun.add_child(nozzle)
	var grip := MeshInstance3D.new()
	var gcap := CapsuleMesh.new()
	gcap.radius = 0.09
	gcap.height = 0.42
	gcap.radial_segments = 12
	gcap.rings = 4
	grip.mesh = gcap
	grip.position = Vector3(0, -0.24, 0.16)
	grip.rotation_degrees = Vector3(24, 0, 0)
	grip.material_override = accent
	gun.add_child(grip)
	return gun

func _hit_marker(pos: Vector3) -> void:
	# a small white ring on the target at the point of contact
	var node: MeshInstance3D = null
	for item in _hitmark_pool:
		if float(item["t"]) >= 1.0:
			node = item["node"]
			item["t"] = 0.0
			break
	if node == null:
		if _hitmark_pool.size() >= 6:
			return
		node = MeshInstance3D.new()
		var tm := TorusMesh.new()
		tm.inner_radius = 0.09
		tm.outer_radius = 0.15
		tm.rings = 16
		tm.ring_segments = 5
		node.mesh = tm
		var m := StandardMaterial3D.new()
		m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		m.albedo_color = Color(1, 1, 1, 0.95)
		node.material_override = m
		add_child(node)
		_hitmark_pool.append({"node": node, "t": 0.0})
	node.global_position = pos
	node.visible = true


func _float_number(pos: Vector3, amount: float) -> void:
	# crits and big hits only; the label carries the number the sim actually took
	var lbl := Label3D.new()
	lbl.text = str(int(round(amount)))
	lbl.font_size = 110
	lbl.pixel_size = 0.0055
	lbl.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	lbl.no_depth_test = true
	lbl.outline_size = 20
	lbl.outline_modulate = Color(0.03, 0.05, 0.14, 1.0)
	lbl.modulate = Color(1.0, 0.82, 0.24, 1.0)
	var at: Vector3 = pos + Vector3(0, 0.85, 0)
	lbl.global_position = at
	add_child(lbl)
	_float_labels.append({"node": lbl, "t": 0.0, "origin": at})


func _spawn_hit_burst(pos: Vector3, team: int) -> void:
	if vfx_density <= 0.01:
		return
	var node: MeshInstance3D = null
	for item in burst_pool:
		if item.t >= 1.0:
			node = item.node
			item.t = 0.0
			break
	if node == null:
		if burst_pool.size() >= 8:
			return
		node = MeshInstance3D.new()
		var sm := SphereMesh.new()
		sm.radius = 0.5
		sm.height = 1.0
		sm.radial_segments = 20
		sm.rings = 12
		node.mesh = sm
		var m := StandardMaterial3D.new()
		m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		node.material_override = m
		add_child(node)
		burst_pool.append({"node": node, "t": 0.0})
	node.global_position = pos
	node.visible = true
	var col := Color(0.35, 0.95, 0.90) if team == 0 else Color(0.85, 0.45, 1.0)
	(node.material_override as StandardMaterial3D).albedo_color = Color(col, 0.55)

func _make_pulse_bubble() -> Dictionary:
	## Same visual language as the projectiles: a translucent bubble, so the
	## pulse reads as part of the game rather than a debug ring.
	var mi := MeshInstance3D.new()
	var sm := SphereMesh.new()
	sm.radius = 0.34
	sm.height = 0.68
	mi.mesh = sm
	var mat := StandardMaterial3D.new()
	mat.albedo_color = Color(0.62, 0.92, 1.0, 0.55)
	mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	mat.roughness = 0.06
	mat.metallic = 0.10
	mat.rim_enabled = true
	mat.rim = 0.95
	mat.rim_tint = 0.95
	mat.emission_enabled = true
	mat.emission = Color(0.30, 0.62, 0.95)
	mat.emission_energy_multiplier = 0.45
	mi.material_override = mat
	mi.visible = false
	add_child(mi)
	return {"node": mi, "mat": mat, "dir": Vector3.ZERO, "origin": Vector3.ZERO, "t": 1.0}


func _spawn_pulse_bubbles(pos: Vector3, team: int) -> void:
	while pulse_pool.size() < PULSE_BUBBLES:
		pulse_pool.append(_make_pulse_bubble())
	var col := Color(0.62, 0.92, 1.0, 0.55) if team == 0 else Color(0.85, 0.62, 1.0, 0.55)
	for i in PULSE_BUBBLES:
		var item: Dictionary = pulse_pool[i]
		var ang: float = TAU * float(i) / float(PULSE_BUBBLES)
		item["dir"] = Vector3(cos(ang), 0.0, sin(ang))
		item["origin"] = pos
		item["t"] = 0.0
		(item["mat"] as StandardMaterial3D).albedo_color = col
		(item["node"] as MeshInstance3D).visible = true


func _update_pulse_bubbles(delta: float) -> void:
	var dur: float = float(SimConfig.SPECIAL_TICKS) / 60.0
	for item in pulse_pool:
		if float(item["t"]) >= 1.0:
			continue
		item["t"] = minf(1.0, float(item["t"]) + delta / dur)
		var t: float = item["t"]
		var node: MeshInstance3D = item["node"]
		var dir: Vector3 = item["dir"]
		var origin: Vector3 = item["origin"]
		var r: float = lerpf(0.7, SimConfig.SPECIAL_RADIUS, t)
		node.position = origin + dir * r
		node.scale = Vector3.ONE * lerpf(1.0, 1.6, t)
		var m := item["mat"] as StandardMaterial3D
		var c := m.albedo_color
		c.a = 0.55 * (1.0 - t * t)
		m.albedo_color = c
		node.visible = t < 1.0


func _update_feedback(delta: float) -> void:
	for item in _hitmark_pool:
		if float(item["t"]) >= 1.0:
			continue
		item["t"] = minf(1.0, float(item["t"]) + delta / 0.22)
		var n: MeshInstance3D = item["node"]
		n.scale = Vector3.ONE * lerpf(0.8, 2.2, float(item["t"]))
		var mm := n.material_override as StandardMaterial3D
		var cc := mm.albedo_color
		cc.a = 0.95 * (1.0 - float(item["t"]))
		mm.albedo_color = cc
		n.visible = float(item["t"]) < 1.0
	for item in _float_labels:
		if float(item["t"]) >= 1.0:
			continue
		item["t"] = minf(1.0, float(item["t"]) + delta / 0.85)
		var l: Label3D = item["node"]
		l.global_position = item["origin"] + Vector3(0, 0.55 * float(item["t"]), 0)
		var col := l.modulate
		col.a = 1.0 - float(item["t"]) * float(item["t"])
		l.modulate = col
		if float(item["t"]) >= 1.0:
			l.queue_free()


func _update_target_ring() -> void:
	if _target_ring == null:
		return
	var best = null
	var best_d := 34.0
	var fwd: Vector3 = -camera.global_transform.basis.z
	for e in world.entities:
		if not e.alive or e.team == player_team:
			continue
		var d: float = e.pos.distance_to(camera.global_position)
		if d > best_d:
			continue
		var dir: Vector3 = (e.pos - camera.global_position).normalized()
		if fwd.dot(dir) < 0.93:
			continue
		best = e
		best_d = d
	_target_ring.visible = best != null and playing
	if best != null:
		_target_ring.global_position = best.pos - Vector3(0, 0.62, 0)


func _update_bursts(delta: float) -> void:
	for item in burst_pool:
		if item.t >= 1.0:
			continue
		item.t = minf(1.0, item.t + delta / 0.35)
		var node: MeshInstance3D = item.node
		var s := lerpf(0.7, 2.6, item.t)
		node.scale = Vector3.ONE * s
		var m := node.material_override as StandardMaterial3D
		var c := m.albedo_color
		c.a = 0.55 * (1.0 - item.t)
		m.albedo_color = c
		node.visible = item.t < 1.0

func _box(center: Vector3, half: Vector3, color: Color) -> void:
	var mi := MeshInstance3D.new()
	var bm := BoxMesh.new()
	bm.size = half * 2.0
	mi.mesh = bm
	mi.position = center
	var mat := StandardMaterial3D.new()
	mat.albedo_color = color
	mi.material_override = mat
	add_child(mi)

# Sleepy Head v2 environment: procedural merged arena aligned to sim obstacles.

func _build_room() -> void:
	if USE_NEW_ENV and ResourceLoader.exists("res://view/sleepy_head_env.gd"):
		var env_node: Node3D = load("res://view/sleepy_head_env.gd").new()
		env_node.name = "SleepyHeadV2"
		add_child(env_node)
		return
	var merged_path := "res://assets/maps/sleepy_head_merged.res"
	if ResourceLoader.exists(merged_path):
		var merged_instance := MeshInstance3D.new()
		merged_instance.name = "SleepyHeadMerged"
		merged_instance.mesh = load(merged_path) as Mesh
		merged_instance.rotation_degrees.x = 90.0
		merged_instance.scale = Vector3.ONE * 1.35
		add_child(merged_instance)
		return
	var map_path := "res://assets/maps/sleepy_head.glb"
	if ResourceLoader.exists(map_path):
		var map_node: Node3D = (load(map_path) as PackedScene).instantiate()
		map_node.rotation_degrees.x = 90.0 # Blender Y-up authoring -> Godot upright (was flipped)
		map_node.scale = Vector3.ONE * 1.35 # big room, matches sim bounds exactly
		add_child(map_node)
		return
	var h := SimConfig.ROOM_HALF
	_box(Vector3(0, -h.y - 0.5, 0), Vector3(h.x, 0.5, h.z), Color(0.55, 0.5, 0.45))
	_box(Vector3(0, h.y + 0.5, 0), Vector3(h.x, 0.5, h.z), Color(0.7, 0.68, 0.62))
	for ob in SimConfig.OBSTACLES:
		_box(ob[0], ob[1], Color(0.62, 0.58, 0.52))

# ---------- procedural audio: team buzz + fire (view only) ----------

func _build_audio() -> void:
	# One 3D loop per entity. The pack is pre-levelled, so the buzz plays at 0 dB.
	var loops := ["buzz_fly", "buzz_mosquito"]
	for i in world.entities.size():
		var team_of_i: int = world.entities[i].team
		var pl := AudioStreamPlayer3D.new()
		var stream = Sfx.loop_stream(loops[team_of_i])
		if stream != null:
			pl.stream = stream
		pl.volume_db = 0.0
		pl.max_distance = 24.0
		pl.unit_size = 1.0
		add_child(pl)
		buzz_players.append(pl)
	_target_ring = MeshInstance3D.new()
	var tm := TorusMesh.new()
	tm.inner_radius = 0.60
	tm.outer_radius = 0.70
	tm.rings = 32
	tm.ring_segments = 6
	_target_ring.mesh = tm
	var tmat := StandardMaterial3D.new()
	tmat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	tmat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	tmat.albedo_color = Color(1.0, 0.77, 0.18, 0.72)
	_target_ring.material_override = tmat
	_target_ring.visible = false
	add_child(_target_ring)
	print("[AUDIO] ", Sfx.limiter_report())

func _update_audio() -> void:
	for i in mini(world.entities.size(), buzz_players.size()):
		var e = world.entities[i]
		var pl: AudioStreamPlayer3D = buzz_players[i]
		pl.global_position = e.pos
		pl.pitch_scale = clampf(0.92 + e.vel.length() / 24.0 * 0.18, 0.92, 1.12)
		if playing and e.alive and not pl.playing:
			pl.play()
		elif (not playing or not e.alive) and pl.playing:
			pl.stop()
	if playing and world.projectiles.size() > prev_proj_count:
		var fresh: int = world.projectiles.size() - prev_proj_count
		for k in mini(fresh, 3):
			var pr: Dictionary = world.projectiles[world.projectiles.size() - 1 - k]
			Sfx.shot(pr["pos"])
	prev_proj_count = world.projectiles.size()

# ---------- settings (persisted) ----------

func _update_bodies(delta: float) -> void:
	for i in bodies.size():
		var e = world.entities[i]
		var b: Dictionary = bodies[i]
		var root: Node3D = b.root
		root.visible = (e.alive or not playing) and not hide_insects
		# Fire recoil + hit feedback (view only; sim untouched).
		if playing and e.fire_cooldown > int(b.prev_cd):
			b.recoil = 1.0
			Sfx.swing(e.team, e.pos)
		b.prev_cd = e.fire_cooldown
		b.recoil = maxf(0.0, float(b.recoil) - delta * 7.0)
		var gun: Node3D = b.weapon
		gun.position = Vector3(0.48, -0.30 + float(b.recoil) * 0.05,
			-0.55 + float(b.recoil) * 0.14)
		gun.rotation.x = -float(b.recoil) * 0.20
		if playing and e.health < float(b.prev_health) - 0.1:
			var dmg: float = float(b.prev_health) - e.health
			var crit: bool = bool(e.last_crit)
			b.hit_flash = 1.0
			_spawn_hit_burst(e.pos, e.team)
			# positional: the impact comes from the body, not from the camera
			Sfx.hit(crit, crit, e.pos)
			Sfx.hurt(e.team, e.pos)
			_hit_marker(e.pos)
			if crit:
				_float_number(e.pos, dmg)
			if int(e.last_hitter) == player_id:
				_hitstop = 4 if crit else 3   # landed hits only
			if not e.alive:
				Sfx.death(e.pos)
		b.prev_health = e.health
		b.hit_flash = maxf(0.0, float(b.hit_flash) - delta * 6.0)
		# Hover bob + banking from yaw rate & lateral velocity (damped spring).
		var yaw_rate := wrapf(e.yaw - b.prev_yaw, -PI, PI) / maxf(delta, 0.001)
		b.prev_yaw = e.yaw
		var lateral: float = e.vel.dot(SimWorld.right_of(e.yaw))
		var target_bank := clampf(yaw_rate * 0.22 + lateral * 0.02, -0.61, 0.61) # <=35 deg
		b.bank = lerpf(b.bank, target_bank, 1.0 - exp(-9.0 * delta))
		var accel_pitch := clampf(-e.vel.dot(SimWorld.forward_of(e.yaw)) * 0.012, -0.2, 0.24)
		b.pitch_vis = lerpf(b.pitch_vis, e.pitch + accel_pitch, 1.0 - exp(-7.0 * delta))
		var bob := sin(Time.get_ticks_msec() * 0.012 + i * 2.1) * 0.045
		if playing:
			root.scale = Vector3.ONE * (1.0 + float(b.hit_flash) * 0.14)
			root.position = e.pos + Vector3.UP * bob
			root.rotation = Vector3(b.pitch_vis, e.yaw, clampf(b.bank, -0.4, 0.4))
		else: # lobby pose: flies left of sleeper, mosquitoes right, facing camera
			var slot := i % 3
			var side_x := -20.0 if e.team == 0 else 20.0
			root.position = Vector3(side_x + (slot - 1) * 8.5, -2.5 + bob * 2.0,
				10.0 - absf(slot - 1) * 3.0)
			root.rotation = Vector3(0, PI + (0.22 if e.team == 0 else -0.22), 0)
			root.scale = Vector3.ONE * 5.4
		# Procedural flap: rate/amplitude follow speed, capped to avoid aliasing.
		var speed: float = e.vel.length()
		var flap_hz := clampf(14.0 + speed * 0.9, 14.0, 34.0)
		b.flap += delta * flap_hz * TAU
		var amp := lerpf(0.52, 0.34, clampf(speed / 24.0, 0.0, 1.0))
		var a := sin(b.flap) * amp
		if b.wings.size() >= 2 and b.anim == null:
			(b.wings[0] as Node3D).rotation.z = a
			(b.wings[1] as Node3D).rotation.z = -a
		_update_anim(b, e, speed)

# v2 rig animation state (view only): hover / forward / dash / hit / fire.

func _update_anim(b: Dictionary, e, speed: float) -> void:
	var ap: AnimationPlayer = b.anim
	if ap == null:
		return
	var prefix := "Fly_Rig|Fly_" if int(b.team) == 0 else "Mosquito_Rig|Mosquito_"
	var want := "Hover"
	if not e.alive:
		want = "Fall"
	elif float(b.hit_flash) > 0.45:
		want = "Hit"
	elif float(b.recoil) > 0.55:
		want = "Fire"
	elif speed > 16.0:
		want = "Dash"
	elif speed > 3.0:
		want = "FlyForward"
	if want != str(b.anim_name) and ap.has_animation(prefix + want):
		b.anim_name = want
		var a := ap.get_animation(prefix + want)
		a.loop_mode = Animation.LOOP_LINEAR
		ap.play(prefix + want, 0.12)
	ap.speed_scale = clampf(0.8 + speed * 0.05, 0.8, 2.0)

func _update_projectiles() -> void:
	while proj_pool.size() < world.projectiles.size():
		var mi := MeshInstance3D.new()
		var sm := SphereMesh.new()
		sm.radius = 0.32
		sm.height = 0.64
		mi.mesh = sm
		var mat := StandardMaterial3D.new()
		mat.albedo_color = Color(0.55, 0.85, 1.0, 0.38)
		mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		mat.roughness = 0.06
		mat.metallic = 0.10
		mat.rim_enabled = true
		mat.rim = 0.95
		mat.rim_tint = 0.95
		mat.emission_enabled = true
		mat.emission = Color(0.25, 0.55, 0.9)
		mat.emission_energy_multiplier = 0.35
		mi.material_override = mat
		add_child(mi)
		proj_pool.append(mi)
	for i in proj_pool.size():
		var mi: MeshInstance3D = proj_pool[i]
		mi.visible = i < world.projectiles.size()
		if mi.visible:
			mi.position = world.projectiles[i].pos
			var pulse := 1.0 + sin(Time.get_ticks_msec() * 0.02 + i * 1.7) * 0.07
			mi.scale = Vector3.ONE * pulse

func _aim_assist() -> void:
	# Gentle beginner help: only nudges aim when already near the bot.
	var me = world.entities[player_id]
	var foe = world.entities[bot_id]
	for e in world.entities:
		if e.team == 1 and e.alive and me.pos.distance_to(e.pos) < me.pos.distance_to(foe.pos):
			foe = e
	if not me.alive or not foe.alive:
		return
	var to: Vector3 = foe.pos - me.pos
	if to.length() > 32.0:
		return
	var want_yaw := atan2(-to.x, -to.z)
	var want_pitch := atan2(to.y, Vector2(to.x, to.z).length())
	var dy := wrapf(want_yaw - local.yaw, -PI, PI)
	var dp := want_pitch - local.pitch
	if absf(dy) < 0.22 and absf(dp) < 0.22:
		local.yaw += dy * 0.045
		local.pitch += dp * 0.045

# =========================================================================
# UI layer: one router, every screen from the art book.
# =========================================================================
func _build_ui() -> void:
	var layer := CanvasLayer.new()
	layer.layer = 2
	add_child(layer)
	ui = UIRouter.new()
	ui.app = self
	layer.add_child(ui)
	ui.go("splash")


func prepare_match_ui() -> void:
	## Called before a match: rebuild the roster for the chosen team size and
	## put the camera/state back to a clean match start.
	if team_size != pending_team_size:
		_spawn_teams(pending_team_size)
		for e in world.entities:
			bodies.append(_build_insect(e.team))


func start_match(cfg: Dictionary = {}) -> void:
	prepare_match_ui()
	var team: int = int(cfg.get("team", player_team))
	player_team = team
	world.reset_match()
	world.tick = 0
	match_ticks = 0
	accumulator = 0.0
	prev_proj_count = 0
	local.yaw = -PI / 2.0
	local.pitch = 0.0
	local.touch_move = Vector2.ZERO
	local.touch_fire = false
	local.touch_dash = false
	local.touch_up = false
	local.touch_down = false
	playing = true
	paused = false
	set_3d_visible(true)
	_set_mouse_capture(true)
	ui.go("hud", {}, false)
	ui.stack.clear()
	hud = ui.current as HudScreen


func leave_match() -> void:
	playing = false
	paused = false
	_set_mouse_capture(false)
	set_3d_visible(false)


func _set_mouse_capture(on: bool) -> void:
	# Safari/iOS has no pointer lock; asking for it there is meaningless
	if OS.has_feature("web"):
		return
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED if on else Input.MOUSE_MODE_VISIBLE


func set_paused(v: bool) -> void:
	paused = v
	_set_mouse_capture(not v)


func set_3d_visible(v: bool) -> void:
	for c in get_children():
		if c is Node3D and not (c is Camera3D):
			(c as Node3D).visible = v


func apply_settings(s: Dictionary) -> void:
	settings = s.duplicate()
	Engine.max_fps = int(s.get("fps", 60))
	if sun != null:
		sun.shadow_enabled = bool(s.get("shadows", true))
	if world_env != null:
		world_env.adjustment_brightness = float(s.get("brightness", 1.0))
	vfx_density = clampf(float(s.get("effects", 0.8)), 0.0, 1.0)
	var vp := get_viewport()
	var aa: bool = bool(s.get("aa", true))
	vp.msaa_3d = Viewport.MSAA_4X if aa else Viewport.MSAA_DISABLED
	var q: int = int(s.get("quality", 2))
	vp.scaling_3d_scale = [0.7, 0.85, 1.0, 1.0][clampi(q, 0, 3)]
	local.set_sensitivity(lerpf(0.3, 2.5, float(s.get("sensitivity", 0.55))))
	_apply_volume(float(s.get("volume", 0.8)))
	_save_settings()


func _load_settings() -> void:
	var cfg := ConfigFile.new()
	if cfg.load("user://settings.cfg") == OK:
		for k in settings.keys():
			settings[k] = cfg.get_value("game", k, settings[k])
	apply_settings(settings)


func _save_settings() -> void:
	var cfg := ConfigFile.new()
	for k in settings.keys():
		cfg.set_value("game", k, settings[k])
	cfg.save("user://settings.cfg")


func _apply_volume(v: float) -> void:
	AudioServer.set_bus_volume_db(0, linear_to_db(maxf(v, 0.001)))
	AudioServer.set_bus_mute(0, v <= 0.01)


func _touch_kind(pos: Vector2) -> String:
	# left thumb inside the stick circle moves; anything else looks around
	if hud != null and hud.joy_hit(pos):
		return "move"
	return "look"


func _notification(what: int) -> void:
	# Safari/iOS can take focus away mid-press; never leave a control stuck on
	if what == NOTIFICATION_APPLICATION_FOCUS_OUT or what == NOTIFICATION_WM_WINDOW_FOCUS_OUT:
		if local != null:
			local.release_all()
	if what == NOTIFICATION_WM_GO_BACK_REQUEST:
		# Android back / browser back should reach the pause menu, not quit
		if playing and not paused:
			set_paused(true)
			ui.go("pause", {}, false)
		elif paused:
			set_paused(false)
			ui.go("hud", {}, false)


func _unhandled_input(event: InputEvent) -> void:
	# touch drags also arrive as emulated mouse motion; while a finger is down the
	# touch path owns the camera, so the same drag is never applied twice
	if event is InputEventMouseMotion and playing and not paused \
			and Input.mouse_mode == Input.MOUSE_MODE_CAPTURED \
			and (local == null or local.fingers.is_empty()):
		local.on_mouse_motion(event.relative)
	if event is InputEventScreenTouch:
		var t := event as InputEventScreenTouch
		if playing and not paused:
			if t.pressed:
				local.begin_finger(t.index, t.position, _touch_kind(t.position))
			else:
				local.end_finger(t.index)
			get_viewport().set_input_as_handled()
		return
	if event is InputEventScreenDrag:
		var d := event as InputEventScreenDrag
		if playing and not paused:
			local.drag_finger(d.index, d.position)
			get_viewport().set_input_as_handled()
		return
	if event is InputEventKey and event.pressed and not event.echo and event.keycode == KEY_M:
		AudioServer.set_bus_mute(0, not AudioServer.is_bus_mute(0))
	if event is InputEventKey and event.pressed and not event.echo \
			and event.keycode == KEY_ESCAPE and playing and not paused:
		set_paused(true)
		ui.go("pause", {}, false)
		get_viewport().set_input_as_handled()


func _process(delta: float) -> void:
	if playing and not paused:
		accumulator += delta
		var steps := 0
		if _hitstop > 0:
			_hitstop -= 1
			accumulator = 0.0
		while _hitstop == 0 and accumulator >= SimConfig.DT and steps < 4: # excess dropped, no spiral
			_aim_assist()
			var inputs := {}
			for e in world.entities:
				inputs[e.id] = local.make_frame(world.tick) if e.id == player_id \
					else bots[e.id].make_frame(world, e.id)
			world.step(inputs)
			match_ticks += 1
			accumulator -= SimConfig.DT
			steps += 1
		if steps == 4:
			accumulator = 0.0
		if world.match_over:
			_end_match()
	_update_bodies(delta)
	_update_projectiles()
	_update_bursts(delta)
	_update_feedback(delta)
	_update_target_ring()
	if world != null and not world.pulses.is_empty():
		for pu in world.pulses:
			_spawn_pulse_bubbles(pu["pos"], int(pu["team"]))
			Sfx.impact("hit_heavy", pu["pos"])
			Sfx.swing(0 if int(pu["team"]) == 0 else 1, pu["pos"], true)
		world.pulses.clear()
	_update_pulse_bubbles(delta)
	_update_audio()
	if not playing:
		return
	var me = world.entities[player_id]
	var back := SimWorld.aim_dir(local.yaw, local.pitch)
	var want: Vector3 = me.pos - back * 6.5 + Vector3.UP * 1.6
	camera.position = camera.position.lerp(want, 1.0 - exp(-10.0 * delta))
	camera.look_at(me.pos + back * 10.0, Vector3.UP) # upright, never flipped
	var ch := SimConfig.ROOM_HALF - Vector3(1.6, 1.6, 1.6)
	camera.position = camera.position.clamp(-ch, ch)
	# Dash FOV kick (view only).
	var speed: float = me.vel.length()
	camera.fov = lerpf(camera.fov, 70.0 + clampf((speed - 11.0) / 13.0, 0.0, 1.0) * 10.0,
		1.0 - exp(-6.0 * delta))
	if hud != null and is_instance_valid(hud) and hud.is_visible_in_tree():
		hud.update_from(world, player_id, local)


func _end_match() -> void:
	playing = false
	paused = false
	_set_mouse_capture(false)
	var ts := world.team_scores()
	var me = world.entities[player_id]
	var won: bool = world.winner == player_team
	ui.go("result", {"won": won, "score": ts, "winner": world.winner,
		"kills": me.eliminations, "deaths": me.deaths}, false)
	ui.stack.clear()
