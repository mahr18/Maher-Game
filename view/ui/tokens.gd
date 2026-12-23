class_name UIT
extends RefCounted
## Design tokens for BUZZ WAR (art book §2.2 / §2.3).
## One place for the palette, the type scale, spacing and font loading.
## Every screen composes from here so the look cannot drift between screens.

# ---- palette -------------------------------------------------------------
const BG := Color("0B1230")          # base navy, every screen background
const BG_DEEP := Color("060A1C")     # darkest step (splash band, overlays)
const PANEL := Color("131C46")       # panel body
const PANEL_2 := Color("1A2560")     # raised panel / row
const PANEL_3 := Color("0E1533")     # sunken slot
const LINE := Color("2C3A78")        # panel borders

const TEAL := Color("2BE3E8")        # fly faction
const TEAL_DARK := Color("00A8C0")
const TEAL_DEEP := Color("0B3E52")
const PURPLE := Color("8B5CF6")      # mosquito faction
const PURPLE_DARK := Color("5B21B6")
const PURPLE_DEEP := Color("2A1552")
const GOLD := Color("FFC42E")        # primary action
const GOLD_DARK := Color("F59E0B")
const GOLD_DEEP := Color("7A3D00")
const GREEN := Color("3DDC84")       # online / claimed / plus
const RED := Color("FF4D5E")         # cancel / leave / alert
const RED_DEEP := Color("8C1D2C")
const WHITE := Color("FFFFFF")
const GREY := Color("A9B3D0")        # muted label (70%)
const INK := Color("0B1230")

# ---- type scale (design space is 1600x900) -------------------------------
const H1 := 62
const H2 := 44
const H3 := 32
const LABEL := 25
const BODY := 21
const SMALL := 17
const TINY := 14

# ---- metrics ------------------------------------------------------------
const RADIUS := 22
const RADIUS_SM := 14
const RADIUS_LG := 34
const PAD := 22
const GAP := 14
const SCREEN := Vector2(1600, 900)

const F_DISPLAY := "res://assets/fonts/BalooBhaijaan2.ttf"
const F_LABEL := "res://assets/fonts/Vazirmatn_Bold.woff2"
const F_BODY := "res://assets/fonts/Vazirmatn_Regular.woff2"

static var _f_display: Font = null
static var _f_label: Font = null
static var _f_body: Font = null


static func display_font() -> Font:
	if _f_display == null:
		var base := load(F_DISPLAY) as FontFile
		if base == null:
			_f_display = load(F_LABEL)
			return _f_display
		var v := FontVariation.new()
		v.base_font = base
		v.variation_opentype = {"wght": 800.0}
		v.variation_embolden = 0.35
		_f_display = v
	return _f_display


static func label_font() -> Font:
	if _f_label == null:
		_f_label = load(F_LABEL)
	return _f_label


static func body_font() -> Font:
	if _f_body == null:
		_f_body = load(F_BODY)
	return _f_body


static func with_alpha(c: Color, a: float) -> Color:
	return Color(c.r, c.g, c.b, a)


static func gold_for(_dark: bool = false) -> Color:
	return GOLD_DARK if _dark else GOLD


# ---- styleboxes ---------------------------------------------------------
static func box(bg: Color, radius: int = RADIUS, border: int = 0,
		border_color: Color = LINE) -> StyleBoxFlat:
	var s := StyleBoxFlat.new()
	s.bg_color = bg
	s.set_corner_radius_all(radius)
	if border > 0:
		s.set_border_width_all(border)
		s.border_color = border_color
	return s


static func panel_style(faction: int = -1, alpha: float = 0.92) -> StyleBoxFlat:
	## faction: -1 neutral, 0 fly (teal), 1 mosquito (purple)
	var s := StyleBoxFlat.new()
	s.bg_color = Color(PANEL.r, PANEL.g, PANEL.b, alpha)
	s.set_corner_radius_all(RADIUS)
	s.set_border_width_all(2)
	s.border_color = LINE
	if faction == 0:
		s.border_color = Color(TEAL.r, TEAL.g, TEAL.b, 0.75)
	elif faction == 1:
		s.border_color = Color(PURPLE.r, PURPLE.g, PURPLE.b, 0.75)
	s.shadow_color = Color(0, 0, 0, 0.45)
	s.shadow_size = 12
	s.shadow_offset = Vector2(0, 6)
	s.set_content_margin_all(PAD)
	return s


static func card_style(faction: int = -1, raised: bool = false) -> StyleBoxFlat:
	var s := StyleBoxFlat.new()
	s.bg_color = PANEL_2 if raised else Color(PANEL.r, PANEL.g, PANEL.b, 0.86)
	s.set_corner_radius_all(RADIUS_SM + 4)
	s.set_border_width_all(2)
	s.border_color = Color(LINE.r, LINE.g, LINE.b, 0.9)
	if faction == 0:
		s.border_color = Color(TEAL.r, TEAL.g, TEAL.b, 0.85)
	elif faction == 1:
		s.border_color = Color(PURPLE.r, PURPLE.g, PURPLE.b, 0.85)
	s.shadow_color = Color(0, 0, 0, 0.35)
	s.shadow_size = 8
	s.shadow_offset = Vector2(0, 4)
	s.set_content_margin_all(14)
	return s


static func gold_button_style(disabled: bool = false) -> StyleBoxFlat:
	var s := StyleBoxFlat.new()
	s.bg_color = Color(GOLD_DARK.r, GOLD_DARK.g, GOLD_DARK.b, 0.5) if disabled else GOLD_DARK
	s.set_corner_radius_all(RADIUS)
	s.set_border_width_all(4)
	s.border_color = Color("FFE9A8") if not disabled else Color(1, 1, 1, 0.2)
	s.shadow_color = Color(0, 0, 0, 0.5)
	s.shadow_size = 0
	s.shadow_offset = Vector2(0, 7)
	s.set_content_margin_all(10)
	return s


static func ghost_button_style(kind: String = "panel") -> StyleBoxFlat:
	var s := StyleBoxFlat.new()
	match kind:
		"teal":
			s.bg_color = Color(TEAL_DEEP.r, TEAL_DEEP.g, TEAL_DEEP.b, 0.85)
			s.border_color = Color(TEAL.r, TEAL.g, TEAL.b, 0.9)
		"purple":
			s.bg_color = Color(PURPLE_DEEP.r, PURPLE_DEEP.g, PURPLE_DEEP.b, 0.9)
			s.border_color = Color(PURPLE.r, PURPLE.g, PURPLE.b, 0.9)
		"red":
			s.bg_color = Color(RED_DEEP.r, RED_DEEP.g, RED_DEEP.b, 0.92)
			s.border_color = Color(RED.r, RED.g, RED.b, 0.95)
		_:
			s.bg_color = Color(PANEL_2.r, PANEL_2.g, PANEL_2.b, 0.9)
			s.border_color = Color(LINE.r, LINE.g, LINE.b, 1.0)
	s.set_corner_radius_all(RADIUS_SM + 6)
	s.set_border_width_all(3)
	s.shadow_color = Color(0, 0, 0, 0.35)
	s.shadow_size = 0
	s.shadow_offset = Vector2(0, 5)
	s.set_content_margin_all(8)
	return s
