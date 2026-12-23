class_name UIRouter
extends Control
## Navigation graph for every screen in the art book, with a real back stack.
## Screens live inside a fixed 1600x900 stage that is scaled and centred to the
## window, so every layout matches the mockup at any resolution.

const REGISTRY := {
	"splash": "res://view/screens/splash.gd",
	"login": "res://view/screens/login.gd",
	"lobby": "res://view/screens/lobby.gd",
	"character": "res://view/screens/character.gd",
	"mode": "res://view/screens/mode.gd",
	"map": "res://view/screens/map.gd",
	"room": "res://view/screens/room.gd",
	"search": "res://view/screens/search.gd",
	"howto": "res://view/screens/howto.gd",
	"hud": "res://view/screens/hud.gd",
	"pause": "res://view/screens/pause.gd",
	"result": "res://view/screens/result.gd",
	"chest": "res://view/screens/chest.gd",
	"weapons": "res://view/screens/weapons.gd",
	"inventory": "res://view/screens/inventory.gd",
	"shop": "res://view/screens/shop.gd",
	"pass": "res://view/screens/pass.gd",
	"missions": "res://view/screens/missions.gd",
	"events": "res://view/screens/events.gd",
	"notifications": "res://view/screens/notifications.gd",
	"friends": "res://view/screens/friends.gd",
	"clan": "res://view/screens/clan.gd",
	"leaderboard": "res://view/screens/leaderboard.gd",
	"profile": "res://view/screens/profile.gd",
	"settings": "res://view/screens/settings.gd",
}

signal changed(name: String)

var app: Node = null
var screens: Dictionary = {}
var current: UIScreen = null
var current_name: String = ""
var stack: Array = []
var log: Array = []  # navigation log, used by the smoke test
var stage: Control
var fill: ColorRect


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	layout_direction = Control.LAYOUT_DIRECTION_LTR
	fill = ColorRect.new()
	fill.color = UIT.BG_DEEP
	fill.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(fill)
	stage = Control.new()
	stage.size = UIT.SCREEN
	stage.layout_direction = Control.LAYOUT_DIRECTION_LTR
	stage.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(stage)
	get_viewport().size_changed.connect(_layout)
	_layout()


func _safe_rect(vp: Vector2) -> Rect2:
	## The usable part of the screen: phone notch, home bar and rounded corners
	## excluded. Everything inside the 1600x900 stage is fitted into this rect,
	## so no button can land under the notch.
	var safe := Rect2(Vector2.ZERO, vp)
	# Only phones have a meaningful safe area. On desktop the OS "safe area" is the
	# whole display, which would shrink the stage for no reason.
	if OS.has_feature("mobile") and DisplayServer.get_name() != "headless":
		var win: Vector2i = DisplayServer.window_get_size()
		var sa: Rect2i = DisplayServer.get_display_safe_area()
		if win.x > 0 and win.y > 0 and sa.size.x > 0 and sa.size.y > 0:
			var k: Vector2 = vp / Vector2(win)
			safe = Rect2(Vector2(sa.position) * k, Vector2(sa.size) * k)
	# tests and captures can force insets: --safe=left,top,right,bottom (screen px)
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--safe="):
			var parts: PackedStringArray = a.trim_prefix("--safe=").split(",")
			if parts.size() == 4:
				safe = Rect2(Vector2(float(parts[0]), float(parts[1])),
					vp - Vector2(float(parts[0]) + float(parts[2]), float(parts[1]) + float(parts[3])))
	return safe


func _layout() -> void:
	var vp: Vector2 = get_viewport_rect().size
	size = vp
	fill.position = Vector2.ZERO
	fill.size = vp
	var safe := _safe_rect(vp)
	var s: float = minf(safe.size.x / UIT.SCREEN.x, safe.size.y / UIT.SCREEN.y)
	stage.scale = Vector2(s, s)
	stage.position = safe.position + (safe.size - UIT.SCREEN * s) * 0.5
	_fit_backdrops()


func _fit_backdrops() -> void:
	## A 16:9 stage letterboxes on a tall phone. Every screen's own backdrop is
	## stretched past the stage so it paints the whole viewport instead of leaving
	## flat navy bands above and below. Same scale, same origin, so the honeycomb
	## runs continuously across the seam.
	var vp: Vector2 = get_viewport_rect().size
	var s: float = stage.scale.x
	if s <= 0.0:
		return
	var inv := 1.0 / s
	var origin := -stage.position * inv
	var full := vp * inv
	for key in screens:
		var scr = screens[key]
		if scr == null:
			continue
		var b = scr.get("backdrop")
		if b is Control:
			var bc := b as Control
			bc.set_anchors_preset(Control.PRESET_TOP_LEFT)
			bc.position = origin
			bc.size = full


func go(name: String, args: Dictionary = {}, remember: bool = true) -> UIScreen:
	if not REGISTRY.has(name):
		push_error("UIRouter: unknown screen " + name)
		return null
	if current != null and remember and current_name != "":
		stack.append({"name": current_name, "args": current.args})
	if current != null:
		current.visible = false
	var s: UIScreen = screens.get(name)
	if s == null:
		var script: Script = load(REGISTRY[name])
		s = script.new()
		s.setup(app, self, name)
		screens[name] = s
		stage.add_child(s)
		s.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	s.args = args
	# the match HUD and the pause overlay sit on top of the live 3D scene,
	# so the router's opaque background must step out of the way for them
	fill.visible = not (name == "hud" or name == "pause")
	_fit_backdrops()
	current = s
	current_name = name
	s.visible = true
	s.move_to_front()
	log.append(name)
	s.on_show(args)
	changed.emit(name)
	return s


func back() -> void:
	if stack.is_empty():
		return
	var prev: Dictionary = stack.pop_back()
	go(prev["name"], prev["args"], false)


func can_back() -> bool:
	return not stack.is_empty()


func hide_all() -> void:
	for k in screens.keys():
		(screens[k] as UIScreen).visible = false
	current = null
	current_name = ""


func _process(delta: float) -> void:
	if current != null and current.visible:
		current.tick(delta)


func _input(event: InputEvent) -> void:
	if event is InputEventKey and event.pressed and not event.echo \
			and event.keycode == KEY_ESCAPE:
		if can_back():
			back()
			get_viewport().set_input_as_handled()
