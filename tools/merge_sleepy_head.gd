extends SceneTree
## Offline static batching for the room GLB; preserves source and materials.
const SOURCE := "res://assets/maps/sleepy_head.glb"
const OUTPUT := "res://assets/maps/sleepy_head_merged.res"
var builders: Dictionary = {}
var materials: Dictionary = {}
var primitive_count: int = 0
var triangle_count: int = 0

func _initialize() -> void:
	call_deferred("_build")

func _build() -> void:
	var packed := load(SOURCE) as PackedScene
	if packed == null:
		push_error("Could not load room source: " + SOURCE)
		quit(1)
		return
	var room := packed.instantiate()
	_visit(room, Transform3D.IDENTITY)
	room.free()
	var merged := ArrayMesh.new()
	for key in builders:
		var builder: SurfaceTool = builders[key]
		builder.index()
		builder.commit(merged)
		merged.surface_set_material(merged.get_surface_count() - 1, materials[key])
	var err := ResourceSaver.save(merged, OUTPUT)
	if err != OK:
		push_error("Could not save batched room: " + str(err))
		quit(1)
		return
	print("SOURCE primitives=", primitive_count, " triangles=", triangle_count)
	print("MERGED surfaces=", merged.get_surface_count(), " triangles=", _mesh_triangles(merged))
	quit(0)

func _visit(node: Node, parent_transform: Transform3D) -> void:
	var current := parent_transform
	if node is Node3D:
		current = parent_transform * (node as Node3D).transform
	if node is MeshInstance3D:
		var instance := node as MeshInstance3D
		if instance.mesh != null:
			for surface in instance.mesh.get_surface_count():
				var material := instance.get_active_material(surface)
				if material == null:
					material = StandardMaterial3D.new()
					(material as StandardMaterial3D).albedo_color = Color.WHITE
				var key := material.get_instance_id()
				if not builders.has(key):
					var builder := SurfaceTool.new()
					builder.begin(instance.mesh.surface_get_primitive_type(surface))
					builders[key] = builder
					materials[key] = material
				builders[key].append_from(instance.mesh, surface, current)
				primitive_count += 1
				var arrays := instance.mesh.surface_get_arrays(surface)
				var indices: PackedInt32Array = arrays[Mesh.ARRAY_INDEX]
				if indices.is_empty():
					var vertices: PackedVector3Array = arrays[Mesh.ARRAY_VERTEX]
					triangle_count += vertices.size() / 3
				else:
					triangle_count += indices.size() / 3
	for child in node.get_children():
		_visit(child, current)

func _mesh_triangles(mesh: ArrayMesh) -> int:
	var total := 0
	for surface in mesh.get_surface_count():
		var arrays := mesh.surface_get_arrays(surface)
		var indices: PackedInt32Array = arrays[Mesh.ARRAY_INDEX]
		if indices.is_empty():
			var vertices: PackedVector3Array = arrays[Mesh.ARRAY_VERTEX]
			total += vertices.size() / 3
		else:
			total += indices.size() / 3
	return total
