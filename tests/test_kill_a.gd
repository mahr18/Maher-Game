extends SceneTree
## Mid-session kill test: change state the way the game does (property write ->
## save on change), then sit in the frame loop so the process can be SIGKILLed.

var _p

func _init() -> void:
	_p = load("res://view/player_state.gd").new()
	_p.coins = 555
	_p.gems = 11
	_p.player_name = "ماهر"
	_p.save_state()
	print("KILLA saved coins=", _p.coins, " — now idling for the kill")

func _process(_d: float) -> bool:
	return false
