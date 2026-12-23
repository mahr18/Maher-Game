class_name SleepyHeadEnv
extends Node3D
## Sleepy Head v2 environment (overnight production, 2026-12-22).
## Stylized giant bedroom arena built procedurally and merged by material
## group (~12 static draw calls) so it stays light on Intel HD 2000 /
## mid-range Android. Geometry is aligned to SimConfig.OBSTACLES so
## visual cover matches simulation collision. View only: no sim writes.
## Zones: bed arena, pillow fortress, sleeping giant, nightstands,
## window+curtains, wardrobe, shelf, toy castles, plant, dresser,
## high shelf, book stack, rug/floor, ceiling mobile.
## Routes: A mattress loop (low), B pillow/headboard (mid),
## C curtain rod + wardrobe top (high) — all interconnected.

const FLOOR_Y := -29.7
const CEIL_Y := 29.7
const WALL_X := 59.4
const WALL_Z := 43.2

# Palette (warm wood + teal + coral + mustard + plum; team-readable)
const C_WALL := Color(0.93, 0.76, 0.66)
const C_WALL_LOW := Color(0.36, 0.55, 0.56)
const C_WOOD := Color(0.55, 0.36, 0.22)
const C_WOOD_DARK := Color(0.42, 0.26, 0.16)
const C_WOOD_LIGHT := Color(0.72, 0.50, 0.32)
const C_CREAM := Color(1.0, 0.94, 0.85)
const C_TEAL := Color(0.13, 0.55, 0.58)
const C_TEAL_DARK := Color(0.08, 0.40, 0.44)
const C_CORAL := Color(0.96, 0.45, 0.36)
const C_MUSTARD := Color(0.95, 0.72, 0.28)
const C_PLUM := Color(0.48, 0.30, 0.52)
const C_PINK := Color(0.96, 0.62, 0.68)
const C_SKIN := Color(0.98, 0.80, 0.64)
const C_HAIR := Color(0.30, 0.18, 0.12)
const C_GREEN := Color(0.30, 0.62, 0.34)
const C_GREEN_DARK := Color(0.18, 0.45, 0.26)
const C_WHITE := Color(0.98, 0.97, 0.94)

var _groups: Dictionary = {} # key -> {v,n,c,uv,idx}
var _mats: Dictionary = {}
var _breath: MeshInstance3D
var _breath_base := Vector3.ONE
var _curtains: Array = []
var _mobile: Node3D
var _zzzs: Array = []
var _bulbs: Array = []
var _t := 0.0
var stats := {"static_groups": 0, "triangles": 0, "animated_nodes": 0}

func _ready() -> void:
	_build_materials()
	_build_room_shell()
	_build_bed_arena()
	_build_sleeper()
	_build_nightstand(-1.0)
	_build_nightstand(1.0)
	_build_window()
	_build_wardrobe()
	_build_shelf_unit()
	_build_pillow_fort(-1.0)
	_build_pillow_fort(1.0)
	_build_toy_castle(-1.0)
	_build_toy_castle(1.0)
	_build_high_shelf()
	_build_plant()
	_build_dresser()
	_build_book_stack()
	_build_floor_dressing()
	_build_wall_dressing()
	_build_spawn_markers()
	_commit_groups()
	_build_animated()
	stats.static_groups = _groups.size()
	stats.animated_nodes = _curtains.size() + _zzzs.size() + _bulbs.size() + 2

func _process(delta: float) -> void:
	_t += delta
	if _breath:
		var s := 1.0 + sin(_t * 0.9) * 0.035
		_breath.scale = Vector3(_breath_base.x, _breath_base.y * s, _breath_base.z)
	for i in _curtains.size():
		var c: Node3D = _curtains[i]
		c.rotation.x = sin(_t * 0.7 + i * 1.7) * 0.02
	if _mobile:
		_mobile.rotation.y = _t * 0.12
	for i in _zzzs.size():
		var z: Label3D = _zzzs[i]
		var ph := fmod(_t * 0.22 + i * 0.34, 1.0)
		z.position = Vector3(7.5 + ph * 3.0, -3.0 + ph * 7.0, -7.0)
		z.modulate.a = sin(ph * PI) * 0.9
		var sc := 0.7 + ph * 0.9
		z.scale = Vector3.ONE * sc
	for i in _bulbs.size():
		var b: MeshInstance3D = _bulbs[i]
		var s := 1.0 + sin(_t * 2.3 + i * 2.0) * 0.04
		b.scale = Vector3.ONE * s

# ---------------- materials & procedural textures ----------------
func _tex(size: int, fn: Callable) -> ImageTexture:
	var img := Image.create(size, size, false, Image.FORMAT_RGB8)
	for y in size:
		for x in size:
			img.set_pixel(x, y, fn.call(x, y, size))
	return ImageTexture.create_from_image(img)

func _mat(key: String, rough: float, metallic := 0.0, tex: Texture2D = null,
		uv_scale := 1.0, emission := Color.BLACK, emission_energy := 0.0,
		alpha := false, unshaded := false) -> void:
	var m := StandardMaterial3D.new()
	m.vertex_color_use_as_albedo = true
	m.roughness = rough
	m.metallic = metallic
	if tex:
		m.albedo_texture = tex
		m.uv1_scale = Vector3(uv_scale, uv_scale, 1.0)
		m.texture_filter = BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	if emission_energy > 0.0:
		m.emission_enabled = true
		m.emission = emission
		m.emission_energy_multiplier = emission_energy
	if alpha:
		m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		m.cull_mode = BaseMaterial3D.CULL_DISABLED
	if unshaded:
		m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	_mats[key] = m

func _build_materials() -> void:
	var wood_tex := _tex(256, func(x: int, y: int, s: int) -> Color:
		var plank := (y / 32) % 2
		var grain := 0.92 + 0.08 * sin(float(x) * 0.35 + float(y) * 0.05)
		var seam := 0.55 if y % 32 == 0 else 1.0
		var joint := 0.6 if (x + (y / 32) * 97) % 256 == 0 else 1.0
		var base := Color(0.78, 0.58, 0.40) if plank == 0 else Color(0.70, 0.50, 0.34)
		return base * grain * seam * joint)
	var wall_tex := _tex(256, func(x: int, y: int, s: int) -> Color:
		var dot := (x % 64 == 32 and y % 64 == 32) or (x % 64 == 0 and y % 64 == 0)
		var star := absi(x % 64 - 32) + absi(y % 64 - 32) < 5
		if star:
			return Color(1.0, 0.95, 0.80)
		return Color(0.97, 0.88, 0.80) if dot else Color(1.0, 0.96, 0.92))
	var blanket_tex := _tex(256, func(x: int, y: int, s: int) -> Color:
		var band := (y / 36) % 4
		var cols := [Color(1, 1, 1), Color(0.98, 0.85, 0.72), Color(1, 1, 1),
			Color(0.85, 0.95, 0.94)]
		var weave := 0.96 + 0.04 * sin(float(x) * 1.4) * sin(float(y) * 1.4)
		return cols[band] * weave)
	var rug_tex := _tex(256, func(x: int, y: int, s: int) -> Color:
		var d := Vector2(x - 128, y - 128).length() / 128.0
		var ring := int(d * 7.0) % 3
		var cols := [Color(0.96, 0.55, 0.45), Color(0.99, 0.90, 0.78),
			Color(0.35, 0.65, 0.66)]
		return cols[ring])
	var night_tex := _tex(256, func(x: int, y: int, s: int) -> Color:
		var h := (x * 73856093) ^ (y * 19349663)
		if h % 997 < 3:
			return Color(1.0, 0.97, 0.85)
		var grad := 0.75 + 0.25 * float(y) / float(s)
		return Color(0.10, 0.14, 0.34) * grad)
	_mat("matte", 0.88)
	_mat("satin", 0.48)
	_mat("wood", 0.72, 0.0, wood_tex, 1.6)
	_mat("wood_floor", 0.78, 0.0, wood_tex, 14.0)
	_mat("wall", 0.94, 0.0, wall_tex, 9.0)
	_mat("blanket", 0.92, 0.0, blanket_tex, 1.0)
	_mat("rug", 0.96, 0.0, rug_tex, 1.0)
	_mat("metal", 0.34, 0.65)
	_mat("glow", 0.5, 0.0, null, 1.0, Color(1.0, 0.72, 0.38), 1.5)
	_mat("glow_cool", 0.5, 0.0, null, 1.0, Color(0.75, 0.85, 1.0), 1.1)
	_mat("glass", 0.08, 0.1, null, 1.0, Color.BLACK, 0.0, true)
	_mat("night", 1.0, 0.0, night_tex, 1.0, Color.BLACK, 0.0, false, true)

# ---------------- merged geometry builder ----------------
func _group(key: String) -> Dictionary:
	if not _groups.has(key):
		_groups[key] = {"v": PackedVector3Array(), "n": PackedVector3Array(),
			"c": PackedColorArray(), "uv": PackedVector2Array(),
			"idx": PackedInt32Array()}
	return _groups[key]

func _geo(mesh: Mesh, xform: Transform3D, color: Color, group := "matte") -> void:
	var arrays := (mesh as PrimitiveMesh).get_mesh_arrays()
	var verts: PackedVector3Array = arrays[Mesh.ARRAY_VERTEX]
	var normals: PackedVector3Array = arrays[Mesh.ARRAY_NORMAL]
	var uvs: PackedVector2Array = arrays[Mesh.ARRAY_TEX_UV]
	var idx: PackedInt32Array = arrays[Mesh.ARRAY_INDEX]
	var g := _group(group)
	var base: int = g.v.size()
	var nbasis := xform.basis.inverse().transposed()
	for i in verts.size():
		g.v.append(xform * verts[i])
		g.n.append((nbasis * normals[i]).normalized())
		g.c.append(color)
		g.uv.append(uvs[i] if i < uvs.size() else Vector2.ZERO)
	if idx.is_empty():
		for i in verts.size():
			g.idx.append(base + i)
	else:
		for i in idx:
			g.idx.append(base + i)
	stats.triangles += (idx.size() if not idx.is_empty() else verts.size()) / 3

func _xf(pos: Vector3, rot := Vector3.ZERO, scl := Vector3.ONE) -> Transform3D:
	return Transform3D(Basis.from_euler(rot) * Basis.from_scale(scl), pos)

func _box(center: Vector3, size: Vector3, color: Color, group := "matte",
		rot := Vector3.ZERO) -> void:
	var m := BoxMesh.new()
	m.size = size
	_geo(m, _xf(center, rot), color, group)

func _sphere(center: Vector3, radii: Vector3, color: Color, group := "matte",
		rot := Vector3.ZERO, seg := 18) -> void:
	var m := SphereMesh.new()
	m.radius = 1.0
	m.height = 2.0
	m.radial_segments = seg
	m.rings = maxi(seg / 2, 6)
	_geo(m, _xf(center, rot, radii), color, group)

func _cyl(center: Vector3, r_top: float, r_bottom: float, height: float,
		color: Color, group := "matte", rot := Vector3.ZERO, seg := 18) -> void:
	var m := CylinderMesh.new()
	m.top_radius = r_top
	m.bottom_radius = r_bottom
	m.height = height
	m.radial_segments = seg
	_geo(m, _xf(center, rot), color, group)

func _torus(center: Vector3, inner: float, outer: float, color: Color,
		group := "matte", rot := Vector3.ZERO, scl := Vector3.ONE) -> void:
	var m := TorusMesh.new()
	m.inner_radius = inner
	m.outer_radius = outer
	m.rings = 24
	m.ring_segments = 10
	_geo(m, _xf(center, rot, scl), color, group)

func _capsule(center: Vector3, radius: float, height: float, color: Color,
		group := "matte", rot := Vector3.ZERO) -> void:
	var m := CapsuleMesh.new()
	m.radius = radius
	m.height = height
	m.radial_segments = 14
	m.rings = 6
	_geo(m, _xf(center, rot), color, group)

func _tri(group: String, a: Vector3, b: Vector3, c: Vector3, color: Color,
		uv_a := Vector2.ZERO, uv_b := Vector2.RIGHT, uv_c := Vector2.UP) -> void:
	var g := _group(group)
	var n := (b - a).cross(c - a).normalized()
	var base: int = g.v.size()
	for p in [a, b, c]:
		g.v.append(p)
		g.n.append(n)
		g.c.append(color)
	g.uv.append_array(PackedVector2Array([uv_a, uv_b, uv_c]))
	g.idx.append_array(PackedInt32Array([base, base + 1, base + 2]))
	stats.triangles += 1

func _quad(group: String, a: Vector3, b: Vector3, c: Vector3, d: Vector3,
		color: Color) -> void:
	# a-b-c-d around the quad
	_tri(group, a, b, c, color, Vector2(0, 1), Vector2(1, 1), Vector2(1, 0))
	_tri(group, a, c, d, color, Vector2(0, 1), Vector2(1, 0), Vector2(0, 0))

func _commit_groups() -> void:
	for key in _groups:
		var g: Dictionary = _groups[key]
		var arrays: Array = []
		arrays.resize(Mesh.ARRAY_MAX)
		arrays[Mesh.ARRAY_VERTEX] = g.v
		arrays[Mesh.ARRAY_NORMAL] = g.n
		arrays[Mesh.ARRAY_COLOR] = g.c
		arrays[Mesh.ARRAY_TEX_UV] = g.uv
		arrays[Mesh.ARRAY_INDEX] = g.idx
		var mesh := ArrayMesh.new()
		mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arrays)
		var mi := MeshInstance3D.new()
		mi.name = "Env_" + key
		mi.mesh = mesh
		mi.material_override = _mats[key]
		mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON
		if key in ["glass", "night", "glow", "glow_cool"]:
			mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		add_child(mi)

# ---------------- room shell ----------------
func _build_room_shell() -> void:
	# Floor + ceiling
	_box(Vector3(0, FLOOR_Y - 0.6, 0), Vector3(WALL_X * 2 + 4, 1.2, WALL_Z * 2 + 4),
		Color(0.92, 0.80, 0.68), "wood_floor")
	_box(Vector3(0, CEIL_Y + 0.6, 0), Vector3(WALL_X * 2 + 4, 1.2, WALL_Z * 2 + 4),
		Color(0.96, 0.90, 0.84), "wall")
	# Ceiling beams
	for bx in [-36.0, 0.0, 36.0]:
		_box(Vector3(bx, CEIL_Y - 1.1, 0), Vector3(3.2, 2.2, WALL_Z * 2),
			C_WOOD_DARK, "wood")
	# Back + side walls (upper wallpaper, lower wainscot, trim, baseboard)
	_wall(Vector3(0, 0, -WALL_Z - 0.6), Vector3(WALL_X * 2 + 4, CEIL_Y * 2, 1.2), 0.0)
	_wall(Vector3(-WALL_X - 0.6, 0, 0), Vector3(1.2, CEIL_Y * 2, WALL_Z * 2 + 4), 1.0)
	_wall(Vector3(WALL_X + 0.6, 0, 0), Vector3(1.2, CEIL_Y * 2, WALL_Z * 2 + 4), 1.0)
	# Front wall with window opening (x -27..27, y -7..24)
	var fz := WALL_Z + 0.6
	_box(Vector3(-43.2, 0, fz), Vector3(32.4, CEIL_Y * 2, 1.2), C_WALL, "wall")
	_box(Vector3(43.2, 0, fz), Vector3(32.4, CEIL_Y * 2, 1.2), C_WALL, "wall")
	_box(Vector3(0, -18.35, fz), Vector3(54, 22.7, 1.2), C_WALL, "wall")
	_box(Vector3(0, 26.85, fz), Vector3(54, 5.7, 1.2), C_WALL, "wall")
	_box(Vector3(0, -24.5, WALL_Z - 0.4), Vector3(WALL_X * 2, 10.4, 0.8),
		C_WALL_LOW, "matte")
	_box(Vector3(0, -19.1, WALL_Z - 0.55), Vector3(WALL_X * 2, 0.9, 1.1),
		C_CREAM, "matte")
	# Oval rug (custom disc, ring texture) centre-front
	var center := Vector3(0, FLOOR_Y + 0.12, 27)
	var seg := 36
	for i in seg:
		var a0 := TAU * float(i) / seg
		var a1 := TAU * float(i + 1) / seg
		var p0 := center + Vector3(cos(a0) * 30.0, 0, sin(a0) * 13.5)
		var p1 := center + Vector3(cos(a1) * 30.0, 0, sin(a1) * 13.5)
		_tri("rug", center, p0, p1, Color.WHITE,
			Vector2(0.5, 0.5),
			Vector2(0.5 + cos(a0) * 0.5, 0.5 + sin(a0) * 0.5),
			Vector2(0.5 + cos(a1) * 0.5, 0.5 + sin(a1) * 0.5))

func _wall(center: Vector3, size: Vector3, side: float) -> void:
	_box(center, size, C_WALL, "wall")
	# wainscot + chair rail + baseboard on the room-facing side
	var inset := Vector3(0, -24.5, 0)
	var rail := Vector3(0, -19.1, 0)
	var base := Vector3(0, FLOOR_Y + 1.0, 0)
	if side == 0.0:
		_box(center + inset + Vector3(0, 0, 0.85), Vector3(size.x, 10.4, 0.5),
			C_WALL_LOW, "matte")
		_box(center + rail + Vector3(0, 0, 0.95), Vector3(size.x, 0.9, 0.7),
			C_CREAM, "matte")
		_box(center + base + Vector3(0, 0, 0.9), Vector3(size.x, 2.0, 0.6),
			C_WOOD_DARK, "wood")
	else:
		var dir := 1.0 if center.x < 0 else -1.0
		_box(center + inset + Vector3(dir * 0.85, 0, 0), Vector3(0.5, 10.4, size.z),
			C_WALL_LOW, "matte")
		_box(center + rail + Vector3(dir * 0.95, 0, 0), Vector3(0.7, 0.9, size.z),
			C_CREAM, "matte")
		_box(center + base + Vector3(dir * 0.9, 0, 0), Vector3(0.6, 2.0, size.z),
			C_WOOD_DARK, "wood")

# ---------------- bed arena (route A) ----------------
func _build_bed_arena() -> void:
	# Frame + legs + side rails (visual slightly proud of sim obstacle)
	_box(Vector3(0, -18.6, 2.0), Vector3(46, 4.2, 38), C_WOOD, "wood")
	for sx in [-21.0, 21.0]:
		for sz in [-14.0, 18.0]:
			_cyl(Vector3(sx, -25.6, sz), 1.5, 1.9, 8.2, C_WOOD_DARK, "wood")
	_box(Vector3(0, -15.9, 20.6), Vector3(46, 3.4, 1.8), C_WOOD_DARK, "wood")
	# Headboard: padded panels + posts + finials (matches obstacle z -20.5..-17.3)
	_box(Vector3(0, -8.1, -19.4), Vector3(47, 25, 2.2), C_WOOD, "wood")
	for i in 4:
		var px := -16.5 + i * 11.0
		_box(Vector3(px, -6.5, -18.1), Vector3(9.6, 19, 0.9),
			Color(0.62, 0.40, 0.52) if i % 2 == 0 else Color(0.56, 0.35, 0.48), "satin")
		for by in [-13.0, -6.5, 0.0]:
			_sphere(Vector3(px, by, -17.55), Vector3(0.55, 0.55, 0.3),
				C_MUSTARD, "metal", Vector3.ZERO, 10)
	for sx in [-23.8, 23.8]:
		_cyl(Vector3(sx, -6.0, -19.4), 1.7, 1.7, 29, C_WOOD_DARK, "wood")
		_sphere(Vector3(sx, 9.6, -19.4), Vector3(2.3, 2.3, 2.3), C_MUSTARD, "satin")
	# Mattress + piping + sheet fold
	_box(Vector3(0, -14.9, 2.0), Vector3(43.5, 3.6, 35.5), C_CREAM, "matte")
	_torus(Vector3(0, -13.15, 2.0), 20.6, 21.9, C_PINK, "matte",
		Vector3.ZERO, Vector3(1.0, 0.35, 0.82))
	_box(Vector3(0, -13.0, -3.4), Vector3(43.5, 0.7, 4.5), C_WHITE, "matte")
	# Wavy blanket with real folds + hanging sides (route A cover)
	_blanket()
	# Pillows: two sleeping pillows + accent cushions
	_pillow(Vector3(-9.5, -10.6, -9.5), Vector3(8.6, 3.1, 6.4), C_CREAM, 0.10)
	_pillow(Vector3(9.5, -10.6, -9.5), Vector3(8.6, 3.1, 6.4), C_CREAM, -0.08)
	_pillow(Vector3(-15.5, -11.4, -3.0), Vector3(4.6, 2.4, 4.2), C_CORAL, 0.35)
	_pillow(Vector3(15.5, -11.4, -3.0), Vector3(4.6, 2.4, 4.2), C_MUSTARD, -0.3)
	# Plush bunny on bed corner
	var bp := Vector3(-18.5, -11.2, 14.0)
	_sphere(bp, Vector3(2.2, 2.5, 2.0), Color(0.92, 0.85, 0.88), "matte")
	_sphere(bp + Vector3(0, 3.0, 0.4), Vector3(1.7, 1.7, 1.6),
		Color(0.95, 0.89, 0.91), "matte")
	for ex in [-0.8, 0.8]:
		_capsule(bp + Vector3(ex, 5.6, 0.2), 0.55, 4.6, Color(0.92, 0.85, 0.88),
			"matte", Vector3(0.12, 0, ex * 0.22))
		_capsule(bp + Vector3(ex, 5.6, 0.55), 0.28, 3.6, C_PINK,
			"matte", Vector3(0.12, 0, ex * 0.22))
	_sphere(bp + Vector3(0, 2.8, 1.95), Vector3(0.4, 0.3, 0.3), C_PINK, "satin")

func _pillow(center: Vector3, radii: Vector3, color: Color, yaw: float) -> void:
	_sphere(center, radii, color, "matte", Vector3(0, yaw, 0), 22)
	_torus(center, radii.x - 0.55, radii.x + 0.25, color.darkened(0.12), "matte",
		Vector3(0, yaw, 0), Vector3(1.0, 0.30, radii.z / radii.x))
	for sx in [-1.0, 1.0]:
		_sphere(center + Vector3(sx * radii.x * 0.92, 0, 0).rotated(Vector3.UP, yaw),
			Vector3(0.8, 0.8, 0.8), color.darkened(0.08), "matte", Vector3.ZERO, 10)

func _blanket() -> void:
	# Folded top surface: grid with sine folds, teal with striped texture.
	var x0 := -22.4
	var x1 := 22.4
	var z0 := 0.5
	var z1 := 20.8
	var nx := 28
	var nz := 16
	var pts: Array = []
	for j in nz + 1:
		var row: Array = []
		for i in nx + 1:
			var fx := float(i) / nx
			var fz := float(j) / nz
			var x := lerpf(x0, x1, fx)
			var z := lerpf(z0, z1, fz)
			var y := -12.35 + sin(fx * 19.0) * 0.55 + sin(fz * 9.0 + fx * 4.0) * 0.4
			y += sin(fz * PI) * 0.7 # gentle body mound
			row.append(Vector3(x, y, z))
		pts.append(row)
	for j in nz:
		for i in nx:
			var a: Vector3 = pts[j][i]
			var b: Vector3 = pts[j][i + 1]
			var c: Vector3 = pts[j + 1][i + 1]
			var d: Vector3 = pts[j + 1][i]
			var uv := func(p: Vector3) -> Vector2:
				return Vector2((p.x - x0) / 9.0, (p.z - z0) / 9.0)
			_tri("blanket", a, b, c, C_TEAL, uv.call(a), uv.call(b), uv.call(c))
			_tri("blanket", a, c, d, C_TEAL, uv.call(a), uv.call(c), uv.call(d))
	# Hanging skirts (front + sides) with fold ripples
	for i in nx:
		var a: Vector3 = pts[nz][i]
		var b: Vector3 = pts[nz][i + 1]
		var drop := 6.4 + sin(float(i) * 1.3) * 0.8
		_quad("blanket", a, b, b + Vector3(0, -drop, 0.7), a + Vector3(0, -drop, 0.7),
			C_TEAL_DARK)
	for j in nz:
		for side in [0, nx]:
			var a: Vector3 = pts[j][side]
			var b: Vector3 = pts[j + 1][side]
			var out := -0.7 if side == 0 else 0.7
			_quad("blanket", b, a, a + Vector3(out, -6.0, 0), b + Vector3(out, -6.0, 0),
				C_TEAL_DARK)
	# Coral throw stripe across the foot
	_box(Vector3(0, -11.55, 17.6), Vector3(44.6, 0.55, 3.4), C_CORAL, "matte",
		Vector3(0.03, 0, 0))

# ---------------- sleeping giant ----------------
func _build_sleeper() -> void:
	var head := Vector3(0, -9.8, -8.6)
	_sphere(head, Vector3(6.4, 5.9, 6.0), C_SKIN, "satin", Vector3.ZERO, 26)
	# Hair cap + fringe bumps
	_sphere(head + Vector3(0, 2.6, -1.7), Vector3(6.6, 4.4, 6.1), C_HAIR,
		"matte", Vector3(0.35, 0, 0), 24)
	for hx in [-4.2, -1.5, 1.5, 4.2]:
		_sphere(head + Vector3(hx, 4.35, 2.6), Vector3(1.7, 1.35, 1.5), C_HAIR,
			"matte", Vector3.ZERO, 12)
	# Ears, nose, cheeks
	for sx in [-6.15, 6.15]:
		_sphere(head + Vector3(sx, -0.4, 0.2), Vector3(1.15, 1.6, 1.3),
			C_SKIN.darkened(0.05), "satin", Vector3.ZERO, 12)
	_sphere(head + Vector3(0, -0.9, 5.9), Vector3(1.25, 1.5, 1.35),
		C_SKIN.darkened(0.04), "satin", Vector3.ZERO, 14)
	for sx in [-3.9, 3.9]:
		_sphere(head + Vector3(sx, -2.2, 4.9), Vector3(1.65, 1.05, 0.7),
			Color(0.97, 0.58, 0.52), "matte", Vector3(0, sx * 0.06, 0), 14)
	# Closed eyes + brows + mouth as small arcs of thin boxes
	for sx in [-2.9, 2.9]:
		for k in 5:
			var t := float(k) / 4.0
			var ang := lerpf(-0.9, 0.9, t)
			var p := head + Vector3(sx + sin(ang) * 1.55,
				0.55 - cos(ang) * 0.55 + 0.55, 5.55 - absf(sin(ang)) * 0.55)
			_box(p, Vector3(0.85, 0.34, 0.3), Color(0.16, 0.10, 0.08), "matte",
				Vector3(0, sx * 0.05, -ang * 0.8))
		_box(head + Vector3(sx, 2.35, 5.35), Vector3(2.9, 0.5, 0.35), C_HAIR,
			"matte", Vector3(0, sx * 0.05, sx * -0.045))
	for k in 5:
		var t := float(k) / 4.0
		var ang := lerpf(-0.8, 0.8, t)
		var p := head + Vector3(sin(ang) * 1.15, -3.55 - cos(ang) * 0.4 + 0.4, 5.45)
		_box(p, Vector3(0.62, 0.3, 0.28), Color(0.72, 0.34, 0.30), "matte",
			Vector3(0, 0, -ang * 0.7))
	# Hand resting on blanket + pyjama cuff
	_sphere(Vector3(8.6, -11.5, 1.8), Vector3(2.3, 1.25, 2.9), C_SKIN, "satin",
		Vector3(0, 0.4, 0), 16)
	for f in 4:
		_capsule(Vector3(7.3 + f * 0.95, -11.75, 4.35), 0.42, 2.1, C_SKIN,
			"satin", Vector3(PI / 2.15, 0.15, 0))
	_cyl(Vector3(10.6, -11.9, -0.6), 1.9, 1.9, 2.6, C_CORAL, "matte",
		Vector3(PI / 2.3, 0, 0.5))

# ---------------- nightstands + lamps (route B) ----------------
func _build_nightstand(side: float) -> void:
	var cx := side * 39.15
	var cz := -10.8
	_box(Vector3(cx, -22.6, cz), Vector3(13.2, 12.6, 13.2), C_WOOD, "wood")
	_box(Vector3(cx, -16.0, cz), Vector3(14.2, 0.9, 14.2), C_WOOD_LIGHT, "wood")
	for i in 2:
		var dy := -20.4 - i * 5.4
		_box(Vector3(cx, dy, cz + 6.75), Vector3(10.8, 4.3, 0.55),
			C_WOOD_LIGHT if i == 0 else C_WOOD, "wood")
		_sphere(Vector3(cx, dy, cz + 7.35), Vector3(0.85, 0.85, 0.85),
			C_MUSTARD, "metal", Vector3.ZERO, 12)
	for lx in [-5.4, 5.4]:
		for lz in [-5.4, 5.4]:
			_cyl(Vector3(cx + lx, -28.2, cz + lz), 0.8, 1.05, 3.0,
				C_WOOD_DARK, "wood")
	# Lamp: base, stem, shade (emissive inner), finial
	_cyl(Vector3(cx, -15.1, cz), 2.6, 3.3, 1.0, C_MUSTARD, "metal")
	_cyl(Vector3(cx, -9.6, cz), 0.55, 0.55, 10.2, C_MUSTARD, "metal")
	_cyl(Vector3(cx, -1.6, cz), 3.1, 4.9, 6.4, Color(1.0, 0.80, 0.55), "satin",
		Vector3.ZERO, 22)
	_cyl(Vector3(cx, -4.55, cz), 4.75, 4.9, 0.5, C_CORAL, "matte",
		Vector3.ZERO, 22)
	_sphere(Vector3(cx, 2.15, cz), Vector3(0.8, 0.8, 0.8), C_CORAL, "satin")
	# Tabletop dressing differs per side for landmark readability
	if side < 0:
		# Alarm clock
		var ap := Vector3(cx - 3.6, -13.2, cz + 4.6)
		_cyl(ap, 2.5, 2.5, 1.1, C_CORAL, "satin", Vector3(PI / 2, 0, 0), 22)
		_cyl(ap + Vector3(0, 0, 0.62), 2.15, 2.15, 0.25, C_CREAM, "matte",
			Vector3(PI / 2, 0, 0), 22)
		_box(ap + Vector3(0.45, 0.55, 0.85), Vector3(0.32, 1.7, 0.2),
			Color(0.15, 0.12, 0.12), "matte", Vector3(0, 0, -0.7))
		_box(ap + Vector3(-0.5, 0.3, 0.85), Vector3(0.32, 1.25, 0.2),
			Color(0.15, 0.12, 0.12), "matte", Vector3(0, 0, 1.1))
		for bx in [-1.7, 1.7]:
			_sphere(ap + Vector3(bx, 2.75, 0), Vector3(1.0, 1.0, 0.7),
				C_MUSTARD, "metal", Vector3.ZERO, 12)
		_book(Vector3(cx + 3.9, -15.2, cz + 4.2), Vector3(5.2, 1.15, 7.0),
			C_TEAL, 0.28)
	else:
		# Mug + tissue box + phone
		var mp := Vector3(cx + 4.0, -14.1, cz + 4.4)
		_cyl(mp, 1.55, 1.3, 3.0, C_MUSTARD, "satin", Vector3.ZERO, 18)
		_torus(mp + Vector3(1.85, 0, 0), 0.75, 1.25, C_MUSTARD, "satin",
			Vector3(0, PI / 2, 0))
		_box(Vector3(cx - 3.9, -14.3, cz + 4.4), Vector3(5.6, 2.5, 3.6),
			C_PINK, "matte", Vector3(0, -0.18, 0))
		_sphere(Vector3(cx - 3.9, -12.7, cz + 4.4), Vector3(1.5, 1.15, 1.1),
			C_WHITE, "matte", Vector3(0.2, 0.4, 0.15), 12)
		_box(Vector3(cx + 0.4, -15.35, cz + 5.6), Vector3(3.1, 0.35, 6.0),
			Color(0.12, 0.12, 0.16), "satin", Vector3(0, 0.5, 0))
		_box(Vector3(cx + 0.4, -15.12, cz + 5.6), Vector3(2.7, 0.12, 5.5),
			Color(0.55, 0.75, 0.95), "glow_cool", Vector3(0, 0.5, 0))

func _book(center: Vector3, size: Vector3, cover: Color, yaw: float) -> void:
	_box(center, size, C_CREAM, "matte", Vector3(0, yaw, 0))
	_box(center + Vector3(0, size.y * 0.42, 0).rotated(Vector3.UP, yaw),
		Vector3(size.x + 0.35, size.y * 0.28, size.z + 0.35), cover, "satin",
		Vector3(0, yaw, 0))
	_box(center + Vector3(0, -size.y * 0.42, 0).rotated(Vector3.UP, yaw),
		Vector3(size.x + 0.35, size.y * 0.28, size.z + 0.35), cover, "satin",
		Vector3(0, yaw, 0))

# ---------------- window + curtains (route C) ----------------
func _build_window() -> void:
	var wz := WALL_Z
	# Night sky plane + moon + stars behind opening
	_box(Vector3(0, 8.5, wz + 5.5), Vector3(62, 38, 0.6), Color.WHITE, "night")
	_sphere(Vector3(15, 17.5, wz + 4.6), Vector3(4.6, 4.6, 0.8),
		Color(1.0, 0.94, 0.78), "glow", Vector3.ZERO, 24)
	_sphere(Vector3(13.2, 18.6, wz + 4.75), Vector3(0.8, 0.8, 0.3),
		Color(0.92, 0.84, 0.66), "matte", Vector3.ZERO, 10)
	_sphere(Vector3(16.8, 15.9, wz + 4.75), Vector3(0.6, 0.6, 0.3),
		Color(0.92, 0.84, 0.66), "matte", Vector3.ZERO, 10)
	# Frame, mullions, sill, glass
	_box(Vector3(0, 24.6, wz - 0.4), Vector3(57, 2.2, 2.4), C_CREAM, "matte")
	_box(Vector3(0, -7.6, wz - 0.4), Vector3(57, 2.2, 2.4), C_CREAM, "matte")
	for sx in [-27.6, 27.6]:
		_box(Vector3(sx, 8.5, wz - 0.4), Vector3(2.2, 34, 2.4), C_CREAM, "matte")
	_box(Vector3(0, 8.5, wz - 0.2), Vector3(1.5, 31, 1.4), C_CREAM, "matte")
	_box(Vector3(0, 8.5, wz - 0.2), Vector3(54, 1.5, 1.4), C_CREAM, "matte")
	_box(Vector3(0, -8.9, wz - 2.2), Vector3(60, 1.5, 5.6), C_WOOD_LIGHT, "wood")
	_box(Vector3(0, 8.5, wz + 0.7), Vector3(54, 31, 0.25),
		Color(0.72, 0.85, 1.0, 0.16), "glass")
	# Plant + mug on sill
	_cyl(Vector3(-19, -6.2, wz - 2.4), 1.9, 1.45, 3.4, Color(0.78, 0.42, 0.30),
		"matte", Vector3.ZERO, 16)
	for i in 7:
		var a := TAU * float(i) / 7.0
		_sphere(Vector3(-19 + cos(a) * 1.9, -3.6 + (i % 3) * 0.7,
			wz - 2.4 + sin(a) * 1.9), Vector3(1.35, 0.65, 1.35),
			C_GREEN if i % 2 == 0 else C_GREEN_DARK, "matte",
			Vector3(sin(a) * 0.5, a, cos(a) * 0.5), 10)
	# Curtain rod + finials (curtain cloth is animated, built later)
	_cyl(Vector3(0, 21.4, 32.4), 0.55, 0.55, 74, C_MUSTARD, "metal",
		Vector3(0, 0, PI / 2))
	for sx in [-37.8, 37.8]:
		_sphere(Vector3(sx, 21.4, 32.4), Vector3(1.5, 1.5, 1.5), C_CORAL, "satin")
	for i in 15:
		var rx := -33.6 + i * 4.8
		if absf(rx) > 13.0:
			_torus(Vector3(rx, 21.4, 32.4), 0.75, 1.15, C_MUSTARD, "metal",
				Vector3(0, PI / 2, 0))

# ---------------- wardrobe / shelf (route C tops) ----------------
func _build_wardrobe() -> void:
	var c := Vector3(-51.3, -5.4, -27)
	_box(c, Vector3(13.2, 48.6, 18.6), Color(0.48, 0.60, 0.52), "satin")
	_box(c + Vector3(0, 25.0, 0), Vector3(14.4, 1.8, 19.8), C_WOOD_DARK, "wood")
	_box(c + Vector3(0, -23.6, 0), Vector3(14.0, 2.4, 19.4), C_WOOD_DARK, "wood")
	for i in 2:
		var dz := -4.7 + i * 9.4
		_box(c + Vector3(6.75, 1.0, dz), Vector3(0.55, 42, 8.2),
			Color(0.54, 0.66, 0.57), "satin")
		_box(c + Vector3(7.05, 6.0, dz), Vector3(0.4, 20, 5.6),
			Color(0.44, 0.56, 0.48), "satin")
		_cyl(c + Vector3(7.5, -1.0, dz + (3.4 if i == 0 else -3.4)), 0.45, 0.45,
			5.5, C_MUSTARD, "metal")
	# Storage boxes + hat on top (high-route dressing, below obstacle top 18.9)
	_box(Vector3(-53, 21.6, -32), Vector3(8.5, 4.6, 9.5), C_CORAL, "matte",
		Vector3(0, 0.12, 0))
	_box(Vector3(-49.5, 21.2, -21.5), Vector3(7.0, 3.8, 7.5), C_MUSTARD, "matte",
		Vector3(0, -0.2, 0))
	_cyl(Vector3(-52.5, 25.4, -32), 2.6, 3.4, 2.6, C_PLUM, "matte",
		Vector3.ZERO, 18)
	_cyl(Vector3(-52.5, 24.25, -32), 4.6, 4.6, 0.45, C_PLUM, "matte",
		Vector3.ZERO, 18)

func _build_shelf_unit() -> void:
	var c := Vector3(51.3, -5.4, -27)
	_box(c + Vector3(5.9, 0, 0), Vector3(1.4, 48.6, 18.6), C_WOOD, "wood")
	for sz in [-8.6, 8.6]:
		_box(c + Vector3(0, 0, sz), Vector3(13.2, 48.6, 1.4), C_WOOD, "wood")
	_box(c + Vector3(0, 24.9, 0), Vector3(14.2, 1.8, 19.6), C_WOOD_DARK, "wood")
	_box(c + Vector3(0, -23.9, 0), Vector3(13.6, 1.6, 19.2), C_WOOD_DARK, "wood")
	var book_cols := [C_CORAL, C_TEAL, C_MUSTARD, C_PLUM, C_PINK,
		Color(0.35, 0.55, 0.85), C_GREEN]
	for shelf in 4:
		var sy := -19.5 + shelf * 11.8
		_box(c + Vector3(0, sy, 0), Vector3(12.4, 1.1, 17.4), C_WOOD_LIGHT, "wood")
		var z := -7.6
		var bi := 0
		while z < 6.8:
			var bw := 1.5 + fmod(float(bi * 37 + shelf * 11), 1.3)
			var bh := 6.4 + fmod(float(bi * 53 + shelf * 7), 3.2)
			if bi % 6 != 5:
				_box(c + Vector3(-0.6, sy + 0.55 + bh / 2.0, z + bw / 2.0),
					Vector3(7.6, bh, bw), book_cols[(bi + shelf) % book_cols.size()],
					"matte", Vector3(0.03 if bi % 5 == 4 else 0.0, 0, 0))
			z += bw + 0.28
			bi += 1
	# Globe + storage box on top
	_sphere(Vector3(51.5, 23.6, -31), Vector3(3.4, 3.4, 3.4),
		Color(0.35, 0.62, 0.88), "satin", Vector3(0.4, 0.6, 0.2), 22)
	_sphere(Vector3(49.8, 24.6, -28.6), Vector3(1.7, 1.15, 1.3), C_GREEN,
		"matte", Vector3(0.4, 0.6, 0.2), 12)
	_cyl(Vector3(51.5, 19.9, -31), 0.5, 0.5, 2.2, C_MUSTARD, "metal")
	_box(Vector3(50.5, 21.4, -20.5), Vector3(8.0, 4.2, 8.5), C_TEAL, "matte",
		Vector3(0, 0.18, 0))

# ---------------- pillow fortress / castles / corners ----------------
func _build_pillow_fort(side: float) -> void:
	var cx := side * 18.9
	var cols := [C_CORAL, C_MUSTARD, C_TEAL, C_PLUM]
	_pillow(Vector3(cx - 3.4, -25.6, 18.9), Vector3(5.6, 3.9, 4.3), cols[0], 0.22)
	_pillow(Vector3(cx + 3.8, -25.9, 19.4), Vector3(5.2, 3.6, 4.1), cols[1], -0.3)
	_pillow(Vector3(cx + 0.2, -19.6, 18.6), Vector3(5.8, 3.7, 4.2), cols[2], 0.1)
	_pillow(Vector3(cx - side * 1.2, -13.9, 19.2), Vector3(4.9, 3.3, 3.8), cols[3], -0.18)
	# Draped throw over the top cushion
	_box(Vector3(cx - side * 1.2, -11.15, 19.2), Vector3(7.4, 0.55, 5.6), C_CREAM,
		"matte", Vector3(0.10, 0.15, 0.07))
	_box(Vector3(cx - side * 4.6, -13.4, 19.6), Vector3(0.55, 4.6, 5.2), C_CREAM,
		"matte", Vector3(0, 0.15, 0.10))

func _build_toy_castle(side: float) -> void:
	var cx := side * 35.1
	var cz := 24.3
	_box(Vector3(cx, -24.2, cz), Vector3(12.6, 11.0, 12.6),
		Color(0.82, 0.74, 0.86), "matte")
	_box(Vector3(cx, -18.2, cz), Vector3(13.4, 1.4, 13.4), C_PLUM, "matte")
	for tx in [-5.2, 5.2]:
		for tz in [-5.2, 5.2]:
			_cyl(Vector3(cx + tx, -20.5, cz + tz), 2.5, 2.8, 18.4,
				Color(0.88, 0.80, 0.92), "matte", Vector3.ZERO, 16)
			_cyl(Vector3(cx + tx, -8.6, cz + tz), 0.25, 3.4, 5.6, C_CORAL,
				"satin", Vector3.ZERO, 16)
			_sphere(Vector3(cx + tx, -5.5, cz + tz), Vector3(0.65, 0.65, 0.65),
				C_MUSTARD, "metal", Vector3.ZERO, 10)
	# Door + windows facing room centre
	_box(Vector3(cx - side * 6.45, -25.6, cz), Vector3(0.5, 7.6, 4.4),
		Color(0.30, 0.20, 0.34), "matte")
	_sphere(Vector3(cx - side * 6.45, -21.8, cz), Vector3(0.35, 2.2, 2.2),
		Color(0.30, 0.20, 0.34), "matte", Vector3.ZERO, 14)
	for wz2 in [-3.6, 3.6]:
		_box(Vector3(cx - side * 6.45, -20.6, cz + wz2), Vector3(0.5, 3.2, 2.2),
			Color(1.0, 0.82, 0.45), "glow")
	# Flag
	_cyl(Vector3(cx, -13.6, cz), 0.22, 0.22, 7.6, C_WOOD_DARK, "wood")
	_tri("matte", Vector3(cx, -10.2, cz), Vector3(cx, -12.3, cz),
		Vector3(cx - side * 4.4, -11.25, cz), C_TEAL if side < 0 else C_CORAL)
	_tri("matte", Vector3(cx, -10.2, cz), Vector3(cx - side * 4.4, -11.25, cz),
		Vector3(cx, -12.3, cz), C_TEAL if side < 0 else C_CORAL)

func _build_high_shelf() -> void:
	_box(Vector3(0, 12.6, -32.4), Vector3(27.5, 1.3, 8.6), C_WOOD, "wood")
	for bx in [-11.5, 11.5]:
		_box(Vector3(bx, 10.6, -34.6), Vector3(1.2, 3.2, 4.4), C_WOOD_DARK, "wood",
			Vector3(0.5, 0, 0))
	var cols := [C_CORAL, C_MUSTARD, C_TEAL, C_PLUM, C_PINK, C_GREEN]
	for i in 7:
		var bh := 5.6 + fmod(float(i * 41), 2.4)
		_box(Vector3(-11.4 + i * 2.15, 13.25 + bh / 2.0, -33.2),
			Vector3(1.75, bh, 5.6), cols[i % cols.size()], "matte",
			Vector3(0, 0, 0.05 if i == 6 else 0.0))
	# Teddy + rocket + plant pot
	var tp := Vector3(6.8, 15.6, -32.2)
	_sphere(tp, Vector3(2.3, 2.7, 2.0), Color(0.72, 0.52, 0.38), "matte")
	_sphere(tp + Vector3(0, 3.4, 0.2), Vector3(1.95, 1.9, 1.8),
		Color(0.76, 0.56, 0.41), "matte")
	for ex in [-1.55, 1.55]:
		_sphere(tp + Vector3(ex, 5.15, 0), Vector3(0.85, 0.85, 0.6),
			Color(0.72, 0.52, 0.38), "matte", Vector3.ZERO, 12)
	_sphere(tp + Vector3(0, 3.0, 1.75), Vector3(0.95, 0.7, 0.6), C_CREAM, "matte")
	var rp := Vector3(11.8, 16.8, -32.4)
	_cyl(rp, 1.55, 1.75, 6.8, C_WHITE, "satin", Vector3.ZERO, 18)
	_cyl(rp + Vector3(0, 4.9, 0), 0.2, 1.55, 3.2, C_CORAL, "satin",
		Vector3.ZERO, 18)
	_sphere(rp + Vector3(0, 1.6, 1.62), Vector3(0.85, 0.85, 0.4),
		Color(0.45, 0.72, 0.95), "glow_cool", Vector3.ZERO, 14)
	for fa in [0.0, TAU / 3.0, 2.0 * TAU / 3.0]:
		_box(rp + Vector3(cos(fa) * 1.9, -3.1, sin(fa) * 1.9),
			Vector3(0.35, 3.0, 1.7), C_CORAL, "satin", Vector3(0, -fa, 0))

func _build_plant() -> void:
	var c := Vector3(-45.9, FLOOR_Y, 10.8)
	_cyl(c + Vector3(0, 4.4, 0), 4.9, 3.7, 8.8, Color(0.78, 0.42, 0.30),
		"matte", Vector3.ZERO, 20)
	_cyl(c + Vector3(0, 8.95, 0), 5.15, 5.15, 0.9, Color(0.68, 0.36, 0.26),
		"matte", Vector3.ZERO, 20)
	_cyl(c + Vector3(0, 13.5, 0), 0.85, 1.25, 9.5, Color(0.42, 0.30, 0.20), "wood")
	for i in 13:
		var a := TAU * float(i) / 13.0
		var lift := 18.5 + (i % 4) * 2.3
		_sphere(c + Vector3(cos(a) * (3.4 + (i % 3)), lift, sin(a) * (3.4 + (i % 3))),
			Vector3(3.4, 1.15, 1.9), C_GREEN if i % 2 == 0 else C_GREEN_DARK,
			"matte", Vector3(sin(a) * 0.55, -a, cos(a) * 0.55), 12)
	_sphere(c + Vector3(0, 25.6, 0), Vector3(3.6, 2.6, 3.6), C_GREEN, "matte",
		Vector3.ZERO, 16)

func _build_dresser() -> void:
	var c := Vector3(45.9, -16.2, 10.8)
	_box(c + Vector3(0, -6.6, 0), Vector3(10.6, 26.4, 10.6), C_WOOD, "wood")
	_box(c + Vector3(0, 7.0, 0), Vector3(11.6, 1.2, 11.6), C_WOOD_LIGHT, "wood")
	for i in 3:
		var dy := -14.6 + i * 8.2
		_box(c + Vector3(-5.45, dy, 0), Vector3(0.55, 6.9, 8.8),
			C_WOOD_LIGHT if i % 2 == 0 else C_WOOD, "wood")
		_sphere(c + Vector3(-6.05, dy, 0), Vector3(0.8, 0.8, 0.8), C_MUSTARD,
			"metal", Vector3.ZERO, 12)
	# Round mirror + bottles on top (obstacle top y -2.7)
	_torus(Vector3(47.5, 3.4, 10.8), 4.5, 5.3, C_MUSTARD, "metal",
		Vector3(0, PI / 2, 0))
	_cyl(Vector3(47.5, 3.4, 10.8), 4.55, 4.55, 0.3, Color(0.78, 0.88, 0.96, 0.55),
		"glass", Vector3(0, 0, PI / 2), 26)
	_cyl(Vector3(43.2, -6.6, 6.4), 1.05, 1.25, 4.6, C_PINK, "satin",
		Vector3.ZERO, 14)
	_cyl(Vector3(43.2, -3.7, 6.4), 0.5, 0.5, 1.4, C_MUSTARD, "metal")
	_cyl(Vector3(44.6, -7.4, 15.2), 0.9, 1.05, 3.2, C_TEAL, "satin",
		Vector3.ZERO, 14)

func _build_book_stack() -> void:
	_book(Vector3(0, -24.6, 32.4), Vector3(20.5, 3.4, 10.2), C_PLUM, 0.06)
	_book(Vector3(-0.8, -21.3, 32.2), Vector3(18.4, 3.1, 9.4), C_TEAL, -0.13)
	_book(Vector3(0.6, -18.25, 32.6), Vector3(16.2, 2.9, 8.6), C_CORAL, 0.2)
	# Giant reading glasses resting on top book
	for gx in [-3.4, 3.4]:
		_torus(Vector3(gx, -16.35, 32.6), 2.5, 3.0, Color(0.25, 0.18, 0.16),
			"satin", Vector3(PI / 2, 0, 0.2))
	_box(Vector3(0, -16.35, 32.6), Vector3(1.9, 0.45, 0.45),
		Color(0.25, 0.18, 0.16), "satin", Vector3(0, 0.2, 0))

# ---------------- floor / wall dressing / spawns ----------------
func _build_floor_dressing() -> void:
	# Slippers by the bed
	for sx in [-13.0, -8.6]:
		_sphere(Vector3(sx, FLOOR_Y + 1.15, 25.5), Vector3(2.1, 1.15, 4.6),
			C_PINK, "matte", Vector3(0, 0.16, 0), 16)
		_torus(Vector3(sx, FLOOR_Y + 1.9, 23.9), 1.35, 2.05, C_CORAL, "matte",
			Vector3(0.5, 0.16, 0), Vector3(1, 0.55, 1))
	# Toy blocks + ball
	var cols := [C_CORAL, C_TEAL, C_MUSTARD, C_PLUM, C_GREEN]
	for i in 5:
		_box(Vector3(-30.0 + i * 4.6, FLOOR_Y + 2.1, 36.5 - (i % 2) * 4.4),
			Vector3(4.2, 4.2, 4.2), cols[i], "satin", Vector3(0, i * 0.37, 0))
	_box(Vector3(-23.2, FLOOR_Y + 6.3, 34.3), Vector3(4.2, 4.2, 4.2), C_PINK,
		"satin", Vector3(0, 0.5, 0))
	_sphere(Vector3(29, FLOOR_Y + 3.6, 37.5), Vector3(3.6, 3.6, 3.6), C_CORAL,
		"satin", Vector3.ZERO, 22)
	_torus(Vector3(29, FLOOR_Y + 3.6, 37.5), 3.35, 3.75, C_CREAM, "satin",
		Vector3(0.7, 0.3, 0))
	_torus(Vector3(29, FLOOR_Y + 3.6, 37.5), 3.35, 3.75, C_TEAL, "satin",
		Vector3(-0.5, 1.1, 0.4))
	# Laundry basket with clothes mound
	_cyl(Vector3(-52, FLOOR_Y + 4.6, 33), 5.6, 4.5, 9.2,
		Color(0.85, 0.72, 0.55), "matte", Vector3.ZERO, 20)
	_sphere(Vector3(-52, FLOOR_Y + 9.6, 33), Vector3(4.7, 2.2, 4.7), C_TEAL,
		"matte", Vector3(0.1, 0.4, 0), 16)
	_sphere(Vector3(-50.4, FLOOR_Y + 10.6, 31.8), Vector3(2.9, 1.8, 2.9), C_PINK,
		"matte", Vector3.ZERO, 14)

func _build_wall_dressing() -> void:
	# Picture frames on back wall
	_picture(Vector3(-38, 13, -WALL_Z + 0.9), 15, 11, Color(0.35, 0.55, 0.80), 0)
	_picture(Vector3(38, 13, -WALL_Z + 0.9), 15, 11, Color(0.98, 0.80, 0.55), 1)
	_picture(Vector3(-38, -4, -WALL_Z + 0.9), 11, 14, Color(0.62, 0.82, 0.66), 2)
	_picture(Vector3(38, -4, -WALL_Z + 0.9), 11, 14, Color(0.92, 0.66, 0.72), 3)
	# Bunting across back wall
	var cols := [C_CORAL, C_MUSTARD, C_TEAL, C_PINK, C_PLUM]
	for i in 17:
		var fx := float(i) / 16.0
		var x := lerpf(-52.0, 52.0, fx)
		var y := 24.5 - sin(fx * PI) * 4.5
		var c: Color = cols[i % cols.size()]
		_tri("matte", Vector3(x - 2.3, y, -WALL_Z + 1.1),
			Vector3(x + 2.3, y, -WALL_Z + 1.1),
			Vector3(x, y - 4.6, -WALL_Z + 1.1), c)
		_tri("matte", Vector3(x + 2.3, y, -WALL_Z + 1.1),
			Vector3(x - 2.3, y, -WALL_Z + 1.1),
			Vector3(x, y - 4.6, -WALL_Z + 1.1), c)
	# Glow star decals on side walls (deterministic scatter)
	for i in 26:
		var side := -1.0 if i % 2 == 0 else 1.0
		var y := -8.0 + fmod(float(i * 29), 30.0)
		var z := -34.0 + fmod(float(i * 47), 68.0)
		_sphere(Vector3(side * (WALL_X - 0.35), y, z), Vector3(0.32, 0.95, 0.95),
			Color(1.0, 0.88, 0.55), "glow", Vector3.ZERO, 8)
	# Wall clock on right wall
	var cp := Vector3(WALL_X - 0.7, 16, 18)
	_cyl(cp, 5.2, 5.2, 0.9, C_TEAL_DARK, "satin", Vector3(0, 0, PI / 2), 26)
	_cyl(cp + Vector3(-0.55, 0, 0), 4.6, 4.6, 0.35, C_CREAM, "matte",
		Vector3(0, 0, PI / 2), 26)
	_box(cp + Vector3(-0.85, 1.15, 0.55), Vector3(0.3, 3.1, 0.5),
		Color(0.15, 0.12, 0.12), "matte", Vector3(0.45, 0, 0))
	_box(cp + Vector3(-0.85, -0.35, -1.25), Vector3(0.3, 0.5, 3.4),
		Color(0.15, 0.12, 0.12), "matte")

func _picture(center: Vector3, w: float, h: float, art: Color, kind: int) -> void:
	_box(center, Vector3(w + 1.4, h + 1.4, 0.8), C_WOOD_DARK, "wood")
	_box(center + Vector3(0, 0, 0.5), Vector3(w, h, 0.35), art, "matte")
	var fz := center.z + 0.85
	match kind:
		0: # moon + stars
			_sphere(center + Vector3(-w * 0.22, h * 0.18, 0.85),
				Vector3(2.1, 2.1, 0.35), Color(1.0, 0.94, 0.78), "glow",
				Vector3.ZERO, 18)
			_sphere(center + Vector3(w * 0.25, -h * 0.2, 0.85),
				Vector3(0.8, 0.8, 0.3), C_WHITE, "glow", Vector3.ZERO, 8)
		1: # sun over hills
			_sphere(center + Vector3(0, h * 0.22, 0.85), Vector3(2.4, 2.4, 0.35),
				C_MUSTARD, "glow", Vector3.ZERO, 18)
			_sphere(center + Vector3(-w * 0.28, -h * 0.52, 0.8),
				Vector3(w * 0.42, h * 0.3, 0.3), C_GREEN, "matte", Vector3.ZERO, 14)
			_sphere(center + Vector3(w * 0.3, -h * 0.55, 0.8),
				Vector3(w * 0.4, h * 0.26, 0.3), C_GREEN_DARK, "matte",
				Vector3.ZERO, 14)
		2: # rocket
			_cyl(Vector3(center.x, center.y + 0.6, fz), 1.15, 1.35, 5.6, C_WHITE,
				"satin", Vector3(0, 0, 0.5), 14)
			_cyl(Vector3(center.x + 1.45, center.y + 3.1, fz), 0.15, 1.15, 2.4,
				C_CORAL, "satin", Vector3(0, 0, 0.5), 14)
		_: # heart-ish pair of circles + triangle
			_sphere(center + Vector3(-1.5, 1.5, 0.85), Vector3(1.9, 1.9, 0.35),
				C_CORAL, "matte", Vector3.ZERO, 16)
			_sphere(center + Vector3(1.5, 1.5, 0.85), Vector3(1.9, 1.9, 0.35),
				C_CORAL, "matte", Vector3.ZERO, 16)
			_tri("matte", Vector3(center.x - 3.2, center.y + 1.2, fz),
				Vector3(center.x + 3.2, center.y + 1.2, fz),
				Vector3(center.x, center.y - 3.8, fz), C_CORAL)

func _build_spawn_markers() -> void:
	# Team banners + glowing spawn rings (readability, no UI arrows)
	var team_cols := [C_TEAL, Color(0.72, 0.38, 0.78)]
	for team in 2:
		var side := -1.0 if team == 0 else 1.0
		_box(Vector3(side * (WALL_X - 0.55), 8, 4), Vector3(0.7, 17, 13),
			team_cols[team], "satin")
		_box(Vector3(side * (WALL_X - 1.0), 8, 4), Vector3(0.35, 14.5, 10.5),
			team_cols[team].lightened(0.18), "matte")
		_sphere(Vector3(side * (WALL_X - 1.35), 11.5, 4), Vector3(0.4, 2.6, 2.6),
			C_CREAM, "glow", Vector3.ZERO, 16)
		# Floor ring under the spawn cluster (never in the player's face)
		_torus(Vector3(side * 46.0, FLOOR_Y + 0.35, 12.0), 5.2, 6.1,
			team_cols[team].lightened(0.25), "glow")

# ---------------- animated dressing ----------------
func _build_animated() -> void:
	# Breathing body mound under blanket edge
	var mound := SphereMesh.new()
	mound.radius = 1.0
	mound.height = 2.0
	mound.radial_segments = 22
	mound.rings = 12
	_breath = MeshInstance3D.new()
	_breath.name = "SleeperBreathing"
	_breath.mesh = mound
	var mound_mat := StandardMaterial3D.new()
	mound_mat.albedo_color = C_TEAL
	mound_mat.roughness = 0.92
	_breath.material_override = mound_mat
	_breath.position = Vector3(0, -13.6, 1.6)
	_breath_base = Vector3(12.5, 2.6, 5.4)
	_breath.scale = _breath_base
	add_child(_breath)
	# Curtains: folded cloth, pivot at rod, gentle sway
	_curtains.append(_make_curtain(-24.3))
	_curtains.append(_make_curtain(24.3))
	# Lamp bulbs (pulse)
	for sx in [-39.15, 39.15]:
		var bm := SphereMesh.new()
		bm.radius = 1.55
		bm.height = 3.1
		bm.radial_segments = 16
		bm.rings = 10
		var bulb := MeshInstance3D.new()
		bulb.name = "LampBulb"
		bulb.mesh = bm
		bulb.material_override = _mats["glow"]
		bulb.position = Vector3(sx, -2.4, -10.8)
		bulb.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		add_child(bulb)
		_bulbs.append(bulb)
	# Zzz labels drifting from sleeper
	for i in 3:
		var z := Label3D.new()
		z.text = "Z"
		z.font_size = 128
		z.pixel_size = 0.045
		z.modulate = Color(0.75, 0.85, 1.0, 0.0)
		z.outline_size = 12
		z.outline_modulate = Color(0.25, 0.32, 0.55, 0.55)
		z.billboard = BaseMaterial3D.BILLBOARD_ENABLED
		z.no_depth_test = false
		add_child(z)
		_zzzs.append(z)
	# Ceiling mobile: ring + hanging stars/moon, slow rotation
	_mobile = Node3D.new()
	_mobile.name = "CeilingMobile"
	_mobile.position = Vector3(0, CEIL_Y - 0.4, 6)
	add_child(_mobile)
	var rod := MeshInstance3D.new()
	var rod_mesh := CylinderMesh.new()
	rod_mesh.top_radius = 0.22
	rod_mesh.bottom_radius = 0.22
	rod_mesh.height = 6.5
	rod.mesh = rod_mesh
	rod.material_override = _mats["metal"]
	rod.position.y = -3.25
	_mobile.add_child(rod)
	var ring := MeshInstance3D.new()
	var ring_mesh := TorusMesh.new()
	ring_mesh.inner_radius = 6.4
	ring_mesh.outer_radius = 7.0
	ring_mesh.rings = 28
	ring_mesh.ring_segments = 8
	ring.mesh = ring_mesh
	ring.material_override = _mats["metal"]
	ring.position.y = -6.6
	_mobile.add_child(ring)
	var hang_cols := [C_MUSTARD, C_CORAL, C_TEAL, C_PINK, C_PLUM, C_CREAM]
	for i in 6:
		var a := TAU * float(i) / 6.0
		var hx := cos(a) * 6.7
		var hz := sin(a) * 6.7
		var drop := 3.2 + (i % 3) * 1.5
		var string := MeshInstance3D.new()
		var sm := CylinderMesh.new()
		sm.top_radius = 0.07
		sm.bottom_radius = 0.07
		sm.height = drop
		string.mesh = sm
		string.material_override = _mats["matte"]
		string.position = Vector3(hx, -6.6 - drop / 2.0, hz)
		_mobile.add_child(string)
		var star := MeshInstance3D.new()
		var stm := SphereMesh.new()
		stm.radius = 1.0
		stm.height = 2.0
		stm.radial_segments = 8
		stm.rings = 4
		star.mesh = stm
		var star_mat := StandardMaterial3D.new()
		star_mat.albedo_color = hang_cols[i]
		star_mat.emission_enabled = true
		star_mat.emission = hang_cols[i]
		star_mat.emission_energy_multiplier = 0.55
		star_mat.roughness = 0.6
		star.material_override = star_mat
		star.scale = Vector3(1.25, 1.25, 0.42)
		star.position = Vector3(hx, -6.9 - drop, hz)
		star.rotation.y = -a
		_mobile.add_child(star)
	# Dust motes drifting in lamp light (cheap, compatibility-safe)
	var dust := GPUParticles3D.new()
	dust.name = "DustMotes"
	dust.amount = 70
	dust.lifetime = 9.0
	dust.preprocess = 9.0
	dust.position = Vector3(0, 2, 2)
	var pm := ParticleProcessMaterial.new()
	pm.emission_shape = ParticleProcessMaterial.EMISSION_SHAPE_BOX
	pm.emission_box_extents = Vector3(42, 16, 30)
	pm.direction = Vector3(0, -1, 0)
	pm.spread = 24.0
	pm.initial_velocity_min = 0.25
	pm.initial_velocity_max = 0.7
	pm.gravity = Vector3(0, -0.06, 0)
	pm.scale_min = 0.5
	pm.scale_max = 1.0
	dust.process_material = pm
	var quad := QuadMesh.new()
	quad.size = Vector2(0.2, 0.2)
	var qm := StandardMaterial3D.new()
	qm.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	qm.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	qm.albedo_color = Color(1.0, 0.88, 0.66, 0.15)
	qm.billboard_mode = BaseMaterial3D.BILLBOARD_PARTICLES
	quad.material = qm
	dust.draw_pass_1 = quad
	dust.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(dust)

func _make_curtain(cx: float) -> MeshInstance3D:
	# Folded cloth: grid, z ripples, gathered at tieback height.
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var nx := 22
	var ny := 14
	var width := 18.6
	var height := 23.6
	var pts: Array = []
	for j in ny + 1:
		var row: Array = []
		var fy := float(j) / ny
		var gather := 1.0 - 0.34 * exp(-pow((fy - 0.72) * 4.2, 2.0))
		for i in nx + 1:
			var fx := float(i) / nx
			var x := (fx - 0.5) * width * gather
			var y := -fy * height
			var z := sin(fx * PI * 9.0) * (0.85 + fy * 0.75)
			z += sin(fy * 5.0 + fx * 3.0) * 0.22
			row.append(Vector3(x, y, z))
		pts.append(row)
	var col_a := Color(0.52, 0.34, 0.58)
	var col_b := Color(0.42, 0.26, 0.48)
	for j in ny:
		for i in nx:
			var shade := 0.5 + 0.5 * sin(float(i) / nx * PI * 9.0)
			st.set_color(col_a.lerp(col_b, shade))
			st.set_uv(Vector2(float(i) / nx * 3.0, float(j) / ny * 3.0))
			st.add_vertex(pts[j][i])
			st.add_vertex(pts[j + 1][i + 1])
			st.add_vertex(pts[j][i + 1])
			st.add_vertex(pts[j][i])
			st.add_vertex(pts[j + 1][i])
			st.add_vertex(pts[j + 1][i + 1])
	st.generate_normals()
	var mi := MeshInstance3D.new()
	mi.name = "CurtainLeft" if cx < 0 else "CurtainRight"
	mi.mesh = st.commit()
	var m := StandardMaterial3D.new()
	m.vertex_color_use_as_albedo = true
	m.roughness = 0.94
	m.cull_mode = BaseMaterial3D.CULL_DISABLED
	mi.material_override = m
	mi.position = Vector3(cx, 20.9, 32.4)
	add_child(mi)
	# Tieback band
	var tie := MeshInstance3D.new()
	var tm := TorusMesh.new()
	tm.inner_radius = 1.35
	tm.outer_radius = 1.9
	tm.rings = 18
	tm.ring_segments = 8
	tie.mesh = tm
	var tmat := StandardMaterial3D.new()
	tmat.albedo_color = C_MUSTARD
	tmat.roughness = 0.5
	tie.material_override = tmat
	tie.position = Vector3(cx + signf(cx) * 6.4, 3.9, 32.9)
	tie.rotation = Vector3(0.3, 0.4, 0.9)
	add_child(tie)
	return mi
