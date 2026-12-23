extends SceneTree

func _init() -> void:
	var p = load("res://view/player_state.gd").new()
	p.load_state()
	var ok: bool = p.coins == 555 and p.gems == 11 and p.player_name == "ماهر"
	print("KILLB coins=", p.coins, " gems=", p.gems, " name=", p.player_name)
	print("SURVIVED_KILL ", "PASS" if ok else "FAIL")
	p.reset_state()
	quit()
