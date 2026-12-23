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


func _layout() -> void:
	var vp: Vector2 = get_viewport_rect().size
	size = vp
	fill.position = Vector2.ZERO
	fill.size = vp
	var s: float = minf(vp.x / UIT.SCREEN.x, vp.y / UIT.SCREEN.y)
	stage.scale = Vector2(s, s)
	stage.position = (vp - UIT.SCREEN * s) * 0.5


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
