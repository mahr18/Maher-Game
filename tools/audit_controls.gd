extends SceneTree
## Presses every interactive control on every screen and records what happened.
## Run: godot --headless --path . -s tools/audit_controls.gd -- --out=/tmp/audit.tsv

var game: Node
var out := "/tmp/audit.tsv"
var lines: Array = []
var plan: Array = []
var si := 0
var ci := 0
var phase := 0        # 0 setup, 1 press, 2 record
var controls: Array = []
var before := {}
var pending_name := ""
var last_conns := 0
var frame := 0
var wait := 0
var screen_notes: Array = []

const SCREENS := ["login", "lobby", "character", "mode", "map", "room", "search",
	"howto", "chest", "weapons", "inventory", "shop", "pass", "missions", "events",
	"notifications", "friends", "clan", "leaderboard", "profile", "settings",
	"result", "hud", "pause"]


func _initialize() -> void:
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--out="):
			out = a.trim_prefix("--out=")
	plan = SCREENS.duplicate()
	game = (load("res://view/main.tscn") as PackedScene).instantiate()
	root.add_child(game)
	game.ui.visible = true


func _collect(n: Node, acc: Array) -> void:
	for c in n.get_children():
		if c is BaseButton and not (c as BaseButton).disabled:
			acc.append(c)
		elif c is HSlider or c is LineEdit:
			acc.append(c)
		_collect(c, acc)


func _labels(n: Node, acc: Array) -> void:
	## Full visible-state signature: text, texture, position and colour of every
	## control, so a tab swap or a colour change counts as a real effect.
	for c in n.get_children():
		if c is Label:
			acc.append("L|" + (c as Label).text + "|" + str((c as Label).get_global_rect().position))
		elif c is Button:
			var b := c as Button
			var sb := b.get_theme_stylebox("normal")
			var col := Color(0, 0, 0, 0)
			if sb is StyleBoxFlat:
				col = (sb as StyleBoxFlat).bg_color
			acc.append("B|" + b.text + "|" + str(b.button_pressed) + "|" + str(col))
		elif c is TextureRect:
			var t := (c as TextureRect).texture
			acc.append("T|" + (t.resource_path if t != null else "") + "|" + str((c as TextureRect).get_global_rect().position))
		elif c is Panel:
			var pn := c as Panel
			var psb := pn.get_theme_stylebox("panel")
			var pcol := Color(0, 0, 0, 0)
			if psb is StyleBoxFlat:
				pcol = (psb as StyleBoxFlat).bg_color
			acc.append("P|" + str(pn.get_global_rect().position) + "|" + str(pcol))
		_labels(c, acc)


func _describe(n: Node) -> String:
	if n is Button:
		var b := n as Button
		if b.text.strip_edges() != "":
			return "text=" + b.text
		for c in b.get_children():
			if c is TextureRect:
				var t := (c as TextureRect).texture
				if t != null:
					return "icon=" + t.resource_path.get_file()
		return "icon=?"
	if n is HSlider:
		return "slider=" + str((n as HSlider).value)
	if n is LineEdit:
		return "line=" + (n as LineEdit).placeholder_text
	return n.get_class()


func _goto(name: String) -> void:
	game.set_3d_visible(false)
	if name == "hud" or name == "pause":
		if not game.playing:
			game.player_team = 0
			game.pending_team_size = 4
			game.start_match({"team": 0, "size": 4})
		if name == "pause":
			game.set_paused(true)
			game.ui.go("pause", {}, false)
		game.ui.stack.clear()
		return
	if game.playing:
		game.leave_match()
	if name == "result":
		game.ui.go("result", {"won": true, "score": [15, 9]}, false)
	else:
		game.ui.go(name, {}, false)
	game.ui.stack.clear()


func _process(_d: float) -> bool:
	frame += 1
	if si >= plan.size():
		var f := FileAccess.open(out, FileAccess.WRITE)
		f.store_string("\n".join(lines))
		f.close()
		print("AUDIT DONE rows=", lines.size(), " -> ", out)
		quit(0)
		return false
	var scr: String = plan[si]
	if phase == 0:
		_goto(scr)
		phase = 1
		return false
	if phase == 1:
		var acc: Array = []
		_collect(game.ui.current, acc)
		controls = acc
		ci = 0
		phase = 2
		return false
	if phase == 2:
		if ci >= controls.size():
			si += 1
			phase = 0
			return false
		_goto(scr)
		phase = 5
		wait = 8
		return false
	if phase == 5:
		wait -= 1
		if wait > 0:
			return false
		var acc2: Array = []
		_collect(game.ui.current, acc2)
		if ci >= acc2.size():
			si += 1
			phase = 0
			return false
		var n: Node = acc2[ci]
		var desc: String = _describe(n)
		var last_conns := 0
		if n is BaseButton:
			last_conns = (n as BaseButton).pressed.get_connections().size()
		var lb: Array = []
		_labels(game.ui.current, lb)
		var nodes_before: int = _count(game.ui.current)
		var scr_before: String = String(game.ui.current_name)
		before = {"labels": lb, "nodes": nodes_before, "screen": scr_before}
		pending_name = desc
		if n is BaseButton:
			(n as BaseButton).pressed.emit()
			if n is CheckButton or (n as BaseButton).toggle_mode:
				(n as BaseButton).toggled.emit((n as BaseButton).button_pressed)
		elif n is HSlider:
			var sl2 := n as HSlider
			sl2.value = sl2.max_value if sl2.value < sl2.max_value * 0.5 else sl2.min_value
		phase = 4
		wait = 10
		return false
	if phase == 4:
		wait -= 1
		if wait > 0:
			return false
		phase = 3
		return false
	if phase == 3:
		var scr_now: String = String(game.ui.current_name)
		var lb2: Array = []
		_labels(game.ui.current, lb2)
		var nodes_after: int = _count(game.ui.current)
		var result := "none"
		var sn = game.ui.current
		if sn != null and sn._toast != null:
			result = "notice"
		if scr_now != String(before["screen"]):
			result = "nav:" + scr_now
		elif nodes_after != int(before["nodes"]):
			result = "newnode"
		elif lb2 != (before["labels"] as Array):
			var added := ""
			for t in lb2:
				if not (before["labels"] as Array).has(t):
					added = String(t)
					break
			result = "state" if added == "" else "state:" + added.substr(0, 70)
		lines.append(scr + "\t" + str(ci) + "\t" + pending_name + "\tconns=" + str(last_conns) + "\t" + result)
		ci += 1
		phase = 2
		return false
	return false


func _count(n: Node) -> int:
	var c := 1
	for ch in n.get_children():
		c += _count(ch)
	return c
