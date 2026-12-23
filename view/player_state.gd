extends Node
## The player's own progress, and the only thing that survives a restart.
##
## Nothing in the game wrote player state to disk before this: only settings.cfg
## was saved, so level, XP, coins, gems and trophies reset on every launch.
## Screens read this node (autoload name: Player) instead of sample constants.

const PATH := "user://player.json"
const TMP_PATH := "user://player.json.tmp"

## Defaults match the values the screens showed before the save existed, so a
## fresh install looks the same and a returning player keeps what they earned.
var player_name: String = "لاعب جديد"
var level: int = 12
var xp: int = 3000
var xp_next: int = 2450
var coins: int = 12450
var gems: int = 320
var trophies: int = 128
var matches: int = 210
var best_win_pct: int = 61
var best_player: int = 34
var wins: int = 128
var season: int = 1
var season_points: int = 0
var unlocked: Array[String] = ["fly"]

var _dirty: bool = false


func _ready() -> void:
	load_state()
	get_tree().auto_accept_quit = false


func _notification(what: int) -> void:
	# Save on the way out as well as on every change: a phone can be killed
	# without a clean quit, and a timer would lose whatever happened in between.
	if what == NOTIFICATION_WM_CLOSE_REQUEST or what == NOTIFICATION_APPLICATION_PAUSED \
			or what == NOTIFICATION_WM_GO_BACK_REQUEST:
		save_state()
		if what != NOTIFICATION_APPLICATION_PAUSED:
			get_tree().quit()


func to_dict() -> Dictionary:
	return {
		"name": player_name, "level": level, "xp": xp, "xp_next": xp_next,
		"coins": coins, "gems": gems, "trophies": trophies,
		"matches": matches, "wins": wins, "best_win_pct": best_win_pct,
		"best_player": best_player, "season": season,
		"season_points": season_points, "unlocked": Array(unlocked),
	}


func from_dict(d: Dictionary) -> void:
	player_name = str(d.get("name", player_name))
	level = int(d.get("level", level))
	xp = int(d.get("xp", xp))
	xp_next = int(d.get("xp_next", xp_next))
	coins = int(d.get("coins", coins))
	gems = int(d.get("gems", gems))
	trophies = int(d.get("trophies", trophies))
	matches = int(d.get("matches", matches))
	wins = int(d.get("wins", wins))
	best_win_pct = int(d.get("best_win_pct", best_win_pct))
	best_player = int(d.get("best_player", best_player))
	season = int(d.get("season", season))
	season_points = int(d.get("season_points", season_points))
	var u: Array = d.get("unlocked", [])
	unlocked.clear()
	for it in u:
		unlocked.append(str(it))


func save_state() -> bool:
	var f := FileAccess.open(TMP_PATH, FileAccess.WRITE)
	if f == null:
		push_error("PlayerState: cannot open " + TMP_PATH)
		return false
	f.store_string(JSON.stringify(to_dict(), "\t"))
	f.close()
	# write to a temp file first, then swap, so a kill mid-write cannot leave a
	# truncated save behind
	var err := DirAccess.rename_absolute(TMP_PATH, PATH)
	if err != OK:
		push_error("PlayerState: rename failed " + str(err))
		return false
	_dirty = false
	return true


func load_state() -> bool:
	if not FileAccess.file_exists(PATH):
		return false
	var f := FileAccess.open(PATH, FileAccess.READ)
	if f == null:
		return false
	var txt := f.get_as_text()
	f.close()
	var parsed: Variant = JSON.parse_string(txt)
	if typeof(parsed) != TYPE_DICTIONARY:
		push_error("PlayerState: save file is not a dictionary, ignoring it")
		return false
	from_dict(parsed as Dictionary)
	return true


func reset_state() -> void:
	DirAccess.remove_absolute(ProjectSettings.globalize_path(PATH))
	DirAccess.remove_absolute(ProjectSettings.globalize_path(TMP_PATH))
	player_name = "لاعب جديد"
	level = 12
	xp = 3000
	xp_next = 2450
	coins = 12450
	gems = 320
	trophies = 128
	matches = 210
	wins = 128
	best_win_pct = 61
	best_player = 34
	season = 1
	season_points = 0
	unlocked = ["fly"]
