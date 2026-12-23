extends Node
## BUZZ WAR audio. One place that owns every sound the player hears.
##
## The pack is pre-levelled: played at 0 dB the mix is already correct, so nothing
## here re-normalises a file. Only the trims the pack's README names are applied.
## World sounds are 3D and positional; UI is 2D. Rotation is round-robin, never
## random, so a fight does not repeat the same sample back to back.

const DIR := "res://assets/audio/"

const BANK := {
	"hit_light": ["impact/hit_light_01", "impact/hit_light_02", "impact/hit_light_03", "impact/hit_light_04"],
	"hit_heavy": ["impact/hit_heavy_01", "impact/hit_heavy_02", "impact/hit_heavy_03", "impact/hit_heavy_04"],
	"hit_crit": ["impact/hit_crit_01", "impact/hit_crit_02", "impact/hit_crit_03"],
	"hit_block": ["impact/hit_block_01", "impact/hit_block_02", "impact/hit_block_03"],
	"hit_death": ["impact/hit_death_01", "impact/hit_death_02"],
	"swing_light": ["swing/swing_light_01", "swing/swing_light_02", "swing/swing_light_03"],
	"swing_heavy": ["swing/swing_heavy_01", "swing/swing_heavy_02", "swing/swing_heavy_03"],
	"swing_swat": ["swing/swing_swat_01", "swing/swing_swat_02", "swing/swing_swat_03"],
	"swing_sting": ["swing/swing_sting_01", "swing/swing_sting_02", "swing/swing_sting_03"],
	"shot": ["char/shot_01", "char/shot_02", "char/shot_03"],
	"dash": ["char/dash_01", "char/dash_02", "char/dash_03"],
	"hurt_fly": ["char/hurt_fly_01", "char/hurt_fly_02"],
	"hurt_mosquito": ["char/hurt_mosquito_01", "char/hurt_mosquito_02"],
	"ui_button": ["ui/ui_button_01", "ui/ui_button_02", "ui/ui_button_03"],
	"ui_back": ["ui/ui_back_01"],
	"ui_confirm": ["ui/ui_confirm_01"],
	"ui_error": ["ui/ui_error_01", "ui/ui_error_02"],
	"ui_menu_open": ["ui/ui_menu_open_01"],
	"ui_menu_close": ["ui/ui_menu_close_01"],
	"ui_tick": ["ui/ui_tick_01"],
	"ui_go": ["ui/ui_go_01"],
	"ui_victory": ["ui/ui_victory_01"],
	"ui_defeat": ["ui/ui_defeat_01"],
}

const LOOPS := {
	"buzz_fly": "char/buzz_fly_loop",
	"buzz_mosquito": "char/buzz_mosquito_loop",
	"arena_bedroom": "amb/arena_bedroom_loop",
}

const MAX_CONCURRENT := {"hit_light": 4, "hit_heavy": 4, "hit_crit": 4, "hit_block": 4,
	"hit_death": 2, "swing_light": 4, "swing_heavy": 4, "swing_swat": 3, "swing_sting": 4,
	"shot": 4, "dash": 3}

var _bank := {}
var _loops := {}
var _rot := {}
var _live := {}
var _pool: Array = []
var _ui_players: Array = []
var _ui_rot := 0
var _next := 0


func _ready() -> void:
	for key in BANK:
		var arr: Array = []
		for p in BANK[key]:
			var path: String = DIR + p + ".ogg"
			if ResourceLoader.exists(path):
				arr.append(load(path))
		if not arr.is_empty():
			_bank[key] = arr
			_rot[key] = 0
			_live[key] = 0
	for key in LOOPS:
		var path: String = DIR + LOOPS[key] + ".ogg"
		if ResourceLoader.exists(path):
			var s = load(path)
			if "loop" in s:
				s.loop = true
			_loops[key] = s
	for i in 18:
		var p := AudioStreamPlayer3D.new()
		p.max_distance = 40.0
		p.unit_size = 1.0
		p.volume_db = 0.0
		add_child(p)
		_pool.append(p)
	for i in 3:
		var u := AudioStreamPlayer.new()
		u.volume_db = 0.0
		add_child(u)
		_ui_players.append(u)
	var streams := 0
	for key in _bank:
		streams += (_bank[key] as Array).size()
	print("[AUDIO] bank %d keys / %d streams, loops %d" % [_bank.size(), streams, _loops.size()])


func has(key: String) -> bool:
	return _bank.has(key)


func loop_stream(key: String):
	return _loops.get(key, null)


func _pick(key: String):
	var arr: Array = _bank.get(key, [])
	if arr.is_empty():
		return null
	var i: int = _rot[key]
	_rot[key] = (i + 1) % arr.size()
	return arr[i]


func _free_player(key: String) -> AudioStreamPlayer3D:
	var cap: int = int(MAX_CONCURRENT.get(key, 99))
	if int(_live.get(key, 0)) >= cap:
		return null
	for p in _pool:
		if not p.playing:
			return p
	# all busy: take the one that started longest ago
	var best: AudioStreamPlayer3D = _pool[0]
	for p in _pool:
		if p.get_playback_position() > best.get_playback_position():
			best = p
	return best


func _play3d(key: String, pos: Vector3, vol_db: float, pitch: float) -> void:
	var s = _pick(key)
	if s == null:
		return
	var p: AudioStreamPlayer3D = _free_player(key)
	if p == null:
		return
	p.stream = s
	p.global_position = pos
	p.volume_db = vol_db
	p.pitch_scale = pitch * randf_range(0.95, 1.05)
	p.play()
	_live[key] = int(_live.get(key, 0)) + 1
	var t := get_tree().create_timer(maxf(0.05, s.get_length() + 0.05))
	t.timeout.connect(func():
		_live[key] = maxi(0, int(_live.get(key, 1)) - 1))


# ---------- world events ----------

func impact(kind: String, pos: Vector3, vol_db := 0.0) -> void:
	if not _bank.has(kind):
		kind = "hit_light"
	_play3d(kind, pos, vol_db, 1.0)


func hit(heavy := false, crit := false, pos := Vector3.ZERO) -> void:
	var kind := "hit_heavy" if heavy else "hit_light"
	if crit:
		kind = "hit_crit"
	impact(kind, pos)


func blocked(pos: Vector3) -> void:
	impact("hit_block", pos)


func death(pos: Vector3) -> void:
	impact("hit_death", pos)


func swing(team: int, pos: Vector3, heavy := false) -> void:
	var kind := "swing_light"
	if heavy:
		kind = "swing_swat" if team == 0 else "swing_heavy"
	else:
		kind = "swing_light" if team == 0 else "swing_sting"
	_play3d(kind, pos, 0.0, 1.0)


func shot(pos: Vector3) -> void:
	_play3d("shot", pos, 0.0, 1.0)


func dash(pos: Vector3) -> void:
	_play3d("dash", pos, 0.0, 1.0)


func hurt(team: int, pos: Vector3) -> void:
	_play3d("hurt_fly" if team == 0 else "hurt_mosquito", pos, -6.0, 1.0)


# ---------- interface ----------

func ui(name := "ui_button") -> void:
	if not _bank.has(name):
		name = "ui_button"
	var arr: Array = _bank.get(name, [])
	if arr.is_empty():
		return
	var i: int = _ui_rot % arr.size()
	_ui_rot += 1
	var p: AudioStreamPlayer = _ui_players[0]
	for u in _ui_players:
		if not u.playing:
			p = u
			break
	p.stream = arr[i]
	p.volume_db = 0.0
	p.pitch_scale = 1.0
	p.play()


# ---------- limiter check (evidence, not a claim) ----------

func limiter_report() -> String:
	var idx := AudioServer.get_bus_index("Master")
	if idx < 0:
		return "Master bus missing"
	var n := AudioServer.get_bus_effect_count(idx)
	for i in n:
		var fx := AudioServer.get_bus_effect(idx, i)
		if fx is AudioEffectLimiter:
			var lim := fx as AudioEffectLimiter
			return "limiter present on Master: threshold %.1f dB, ceiling %.1f dB" % [
				lim.threshold_db, lim.ceiling_db]
	return "no limiter on Master (effects on bus: %d)" % n
