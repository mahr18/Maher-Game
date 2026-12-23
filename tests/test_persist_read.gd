extends SceneTree
## Phase B: a fresh process must see what phase A wrote.

func _init() -> void:
	var p = load("res://view/player_state.gd").new()
	var loaded: bool = p.load_state()
	print("READ loaded=", loaded, " coins=", p.coins, " gems=", p.gems,
		" xp=", p.xp, " name=", p.player_name)
	var ok: bool = loaded and p.coins == 999 and p.gems == 77 and p.xp == 1234 \
		and p.player_name == "اختبار"
	print("PERSIST ", "PASS" if ok else "FAIL")
	p.reset_state()
	p.free()
	quit()
