extends SceneTree
## Phase A of the restart test: change player state, save, then quit.
## Autoloads are not created for a --script run, so the node is instantiated here.

func _init() -> void:
	var p = load("res://view/player_state.gd").new()
	p.reset_state()
	p.coins = 999
	p.gems = 77
	p.xp = 1234
	p.player_name = "اختبار"
	var ok: bool = p.save_state()
	print("WROTE ok=", ok, " exists=", FileAccess.file_exists(p.PATH))
	p.free()
	quit()
