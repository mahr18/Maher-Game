extends SceneTree
## Diagnostic: does a plain runtime MeshInstance3D child draw at all in the match?
var game: Node
var f := 0
var cube: MeshInstance3D
func _initialize() -> void:
	game = (load("res://view/main.tscn") as PackedScene).instantiate()
	root.add_child(game)
func _process(_d: float) -> bool:
	f += 1
	if f == 8:
		game.player_team = 0
		game.pending_team_size = 4
		game.start_match({"team": 0, "size": 4})
	if f == 25:
		cube = MeshInstance3D.new()
		var bm := SphereMesh.new()
		bm.radius = 2.0
		bm.height = 4.0
		cube.mesh = bm
		var m := StandardMaterial3D.new()
		m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		m.albedo_color = Color(1, 0, 1, 0.55)
		m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		m.no_depth_test = true
		cube.material_override = m
		var me = game.world.entities[game.player_id]
		game.add_child(cube)
		cube.global_position = me.pos
		print("CUBE placed at ", me.pos, " visible=", cube.is_visible_in_tree())
	if f == 35:
		var img := root.get_texture().get_image()
		print("CUBE shot ", img.get_size(), " err=", img.save_png("/tmp/cube.png"))
		quit(0)
		return true
	return false
