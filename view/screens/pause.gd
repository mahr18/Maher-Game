class_name PauseScreen
extends UIScreen
## Pause menu (art book #16): panel over the blurred match with the score, the
## timer, resume / settings / controls / leave, and the music + sound toggles.

var blur: ColorRect
var score_label: Label
var timer_label: Label
var music_on := true
var sound_on := true


func _build() -> void:
	mouse_filter = Control.MOUSE_FILTER_STOP
	blur = ColorRect.new()
	blur.set_anchors_preset(Control.PRESET_FULL_RECT)
	blur.color = Color(0.02, 0.03, 0.08, 0.62)
	var sh := Shader.new()
	sh.code = """
shader_type canvas_item;
uniform sampler2D screen_tex : hint_screen_texture, filter_linear_mipmap;
uniform float amount : hint_range(0.0, 4.0) = 1.6;
void fragment() {
	vec2 px = TEXTURE_PIXEL_SIZE * amount;
	vec4 sum = vec4(0.0);
	sum += texture(screen_tex, SCREEN_UV + vec2(-px.x, -px.y));
	sum += texture(screen_tex, SCREEN_UV + vec2(0.0, -px.y));
	sum += texture(screen_tex, SCREEN_UV + vec2(px.x, -px.y));
	sum += texture(screen_tex, SCREEN_UV + vec2(-px.x, 0.0));
	sum += texture(screen_tex, SCREEN_UV);
	sum += texture(screen_tex, SCREEN_UV + vec2(px.x, 0.0));
	sum += texture(screen_tex, SCREEN_UV + vec2(-px.x, px.y));
	sum += texture(screen_tex, SCREEN_UV + vec2(0.0, px.y));
	sum += texture(screen_tex, SCREEN_UV + vec2(px.x, px.y));
	vec4 c = sum / 9.0;
	float g = dot(c.rgb, vec3(0.299, 0.587, 0.114));
	c.rgb = mix(c.rgb, vec3(g), 0.18) * 0.86;
	COLOR = vec4(c.rgb, 0.92);
}
"""
	var mat := ShaderMaterial.new()
	mat.shader = sh
	blur.material = mat
	add_child(blur)

	var fly := UIW.tex("res://assets/ui/chars/fly_hero.png", Vector2(300, 300))
	fly.position = Vector2(180, 380)
	add_child(fly)
	var mosq := UIW.tex("res://assets/ui/chars/mosquito_hero.png", Vector2(300, 300))
	mosq.position = Vector2(1120, 380)
	UIW.flip(mosq)
	add_child(mosq)

	var panel := Panel.new()
	panel.position = Vector2(520, 120)
	panel.size = Vector2(560, 640)
	var ps := UIT.box(Color(0.05, 0.08, 0.20, 0.96), 30, 4, UIT.GOLD)
	ps.shadow_color = Color(0, 0, 0, 0.65)
	ps.shadow_size = 24
	panel.add_theme_stylebox_override("panel", ps)
	panel.mouse_filter = Control.MOUSE_FILTER_STOP
	add_child(panel)

	var title := UIW.title("إيقاف مؤقت", 44)
	title.position = Vector2(0, 18)
	title.size = Vector2(560, 62)
	panel.add_child(title)

	var score_box := Panel.new()
	score_box.position = Vector2(60, 92)
	score_box.size = Vector2(440, 56)
	score_box.add_theme_stylebox_override("panel",
		UIT.box(Color(0.03, 0.05, 0.14, 0.9), 28, 2, Color(0.4, 0.8, 1.0, 0.6)))
	score_box.mouse_filter = Control.MOUSE_FILTER_IGNORE
	panel.add_child(score_box)
	var fl := UIW.lbl("الذباب", UIT.LABEL, UIT.TEAL, HORIZONTAL_ALIGNMENT_LEFT, true)
	fl.position = Vector2(22, 12)
	fl.size = Vector2(110, 30)
	score_box.add_child(fl)
	var ml := UIW.lbl("الناموس", UIT.LABEL, Color(0.78, 0.62, 1.0), HORIZONTAL_ALIGNMENT_LEFT, true)
	ml.position = Vector2(300, 12)
	ml.size = Vector2(120, 30)
	score_box.add_child(ml)
	score_label = UIW.lbl("0 - 0", UIT.H3, UIT.WHITE, HORIZONTAL_ALIGNMENT_CENTER, true)
	score_label.position = Vector2(150, 6)
	score_label.size = Vector2(140, 42)
	score_box.add_child(score_label)

	var timer_box := Panel.new()
	timer_box.position = Vector2(170, 158)
	timer_box.size = Vector2(220, 46)
	timer_box.add_theme_stylebox_override("panel",
		UIT.box(Color(0.03, 0.05, 0.14, 0.9), 23, 2, Color(0.4, 0.8, 1.0, 0.5)))
	timer_box.mouse_filter = Control.MOUSE_FILTER_IGNORE
	panel.add_child(timer_box)
	timer_label = UIW.lbl("0:00", UIT.BODY, UIT.WHITE, HORIZONTAL_ALIGNMENT_CENTER, true)
	timer_label.position = Vector2(0, 10)
	timer_label.size = Vector2(220, 28)
	timer_box.add_child(timer_label)

	var resume := UIW.btn("استئناف", "gold", Vector2(440, 72), 30, func() -> void: _resume())
	resume.position = Vector2(60, 226)
	panel.add_child(resume)
	var rg := UIW.glyph("play", 28, UIT.INK)
	rg.position = Vector2(46, 22)
	resume.add_child(rg)

	var set_btn := UIW.btn("الإعدادات", "panel", Vector2(440, 64), 24, func() -> void: router.go("settings"))
	set_btn.position = Vector2(60, 308)
	panel.add_child(set_btn)
	var ctrl := UIW.btn("التحكم", "panel", Vector2(440, 64), 24, func() -> void: router.go("howto"))
	ctrl.position = Vector2(60, 382)
	panel.add_child(ctrl)

	var leave := UIW.btn("ترك المباراة", "danger", Vector2(440, 68), 26, func() -> void: _leave())
	leave.position = Vector2(60, 456)
	panel.add_child(leave)

	# music + sound toggles
	var music := _toggle("موسيقى", 60, 546, func(v: bool) -> void:
		music_on = v
		AudioServer.set_bus_mute(0, not (music_on and sound_on)))
	panel.add_child(music)
	var snd := _toggle("صوت", 300, 546, func(v: bool) -> void:
		sound_on = v
		AudioServer.set_bus_mute(0, not (music_on and sound_on)))
	panel.add_child(snd)


func _toggle(label_text: String, x: float, y: float, cb: Callable) -> Control:
	var root := Control.new()
	root.position = Vector2(x, y)
	root.size = Vector2(200, 52)
	var l := UIW.lbl(label_text, UIT.BODY, UIT.WHITE, HORIZONTAL_ALIGNMENT_LEFT, true)
	l.position = Vector2(0, 12)
	l.size = Vector2(110, 28)
	root.add_child(l)
	var tg := Panel.new()
	tg.position = Vector2(120, 10)
	tg.size = Vector2(74, 32)
	tg.add_theme_stylebox_override("panel", UIT.box(UIT.GREEN, 16, 2, Color(1, 1, 1, 0.6)))
	tg.mouse_filter = Control.MOUSE_FILTER_IGNORE
	root.add_child(tg)
	var knob := Panel.new()
	knob.position = Vector2(44, 4)
	knob.size = Vector2(24, 24)
	knob.add_theme_stylebox_override("panel", UIT.box(Color.WHITE, 12))
	knob.mouse_filter = Control.MOUSE_FILTER_IGNORE
	tg.add_child(knob)
	var b := Button.new()
	b.flat = true
	b.size = Vector2(200, 52)
	b.focus_mode = Control.FOCUS_NONE
	var on := true
	b.pressed.connect(func() -> void:
		on = not on
		knob.position.x = 44.0 if not on else 4.0
		(tg.get_theme_stylebox("panel") as StyleBoxFlat).bg_color = UIT.GREEN if on else Color(0.3, 0.33, 0.42)
		cb.call(on))
	root.add_child(b)
	return root


func on_show(_a: Dictionary) -> void:
	if app != null and app.world != null:
		var ts: Array = app.world.team_scores()
		score_label.text = "%d  -  %d" % [ts[0], ts[1]]
		var secs: int = maxi(0, (SimConfig.MATCH_TIME_TICKS - app.world.match_ticks) / 60)
		timer_label.text = "%d:%02d" % [secs / 60, secs % 60]


func _resume() -> void:
	if app != null:
		app.set_paused(false)
	router.go("hud", {}, false)
	router.stack.clear()


func _leave() -> void:
	if app != null:
		app.leave_match()
	router.go("lobby", {}, false)
	router.stack.clear()
