extends SceneTree
## Renders the bedroom backdrop still used behind the 2D screens.

var game: Node
var frame := 0


func _initialize() -> void:
	game = (load("res://view/main.tscn") as PackedScene).instantiate()
	root.add_child(game)


func _process(_d: float) -> bool:
	frame += 1
	if frame == 3:
		# hide the UI and the insects: this is a room plate, not a lobby shot
		if game.ui != null:
			game.ui.visible = false
		game.hide_insects = true
		var cam: Camera3D = game.camera
		cam.fov = 68.0
		cam.position = Vector3(0, 6.0, 34.0)
		cam.look_at(Vector3(0, -9.0, -6.0), Vector3.UP)
		return false
	if frame == 9:
		var img := root.get_texture().get_image()
		var err := img.save_png("/tmp/bg_raw.png")
		print("BG ", img.get_size(), " err=", err)
		quit(0)
		return true
	return false
