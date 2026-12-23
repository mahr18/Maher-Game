extends SceneTree
## Bakes a soft top-to-bottom falloff and faint abdominal banding into the
## characters' vertex colours. The imported meshes carry the whole palette in
## vertex colours on one surface, so this edits colour per vertex instead of
## overriding the material, which would flatten the face.
## Run: godot --headless --path . -s tools/bake_body_shading.gd

const JOBS := [
	["res://assets/characters_v2_trial/fly_v2.fbx", "Fly_Opaque", "res://assets/characters_v2_trial/fly_body_shaded.res"],
	["res://assets/characters_v2_trial/mosquito_v2.fbx", "Mosquito_Opaque", "res://assets/characters_v2_trial/mosquito_body_shaded.res"],
]

func _initialize() -> void:
	for job in JOBS:
		_bake(String(job[0]), String(job[1]), String(job[2]))
	quit(0)

func _bake(src: String, node_name: String, dst: String) -> void:
	var model: Node3D = (load(src) as PackedScene).instantiate()
	root.add_child(model)
	var mi: MeshInstance3D = null
	for c in model.find_children(node_name, "MeshInstance3D", true, false):
		mi = c as MeshInstance3D
		break
	if mi == null:
		print("BAKE missing node ", node_name, " in ", src)
		return
	var mesh: Mesh = mi.mesh
	var out := ArrayMesh.new()
	for s in mesh.get_surface_count():
		var arrays: Array = mesh.surface_get_arrays(s)
		var verts: PackedVector3Array = arrays[Mesh.ARRAY_VERTEX]
		var normals: PackedVector3Array = arrays[Mesh.ARRAY_NORMAL]
		var colors: PackedColorArray = arrays[Mesh.ARRAY_COLOR]
		if colors.size() != verts.size():
			print("BAKE no vertex colours on ", node_name, " - skipped")
			return
		# longest local axis carries the banding
		var box := AABB()
		for i in verts.size():
			box = box.expand(verts[i])
		var sz := box.size
		var axis := 0
		if sz.y >= sz.x and sz.y >= sz.z:
			axis = 1
		elif sz.z >= sz.x and sz.z >= sz.y:
			axis = 2
		var span: float = maxf(sz[axis], 0.0001)
		for i in verts.size():
			var c := colors[i]
			var n := normals[i]
			# softer, darker underside
			var down := maxf(0.0, -n.y)
			var falloff := 1.0 - 0.11 * down
			# faint bands along the body
			var t: float = (verts[i][axis] - box.position[axis]) / span
			var band := 1.0 + 0.030 * sin(t * TAU * 3.2)
			var f: float = falloff * band
			colors[i] = Color(clampf(c.r * f, 0.0, 1.0), clampf(c.g * f, 0.0, 1.0),
				clampf(c.b * f, 0.0, 1.0), c.a)
		arrays[Mesh.ARRAY_COLOR] = colors
		out.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arrays)
		if mesh.surface_get_material(s) != null:
			out.surface_set_material(out.get_surface_count() - 1, mesh.surface_get_material(s))
	var err := ResourceSaver.save(out, dst)
	print("BAKE ", dst, " err=", err, " surfaces=", out.get_surface_count(), " verts=", out.surface_get_array_len(0))
