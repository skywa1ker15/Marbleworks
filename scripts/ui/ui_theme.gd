class_name UITheme
## Shared look: fonts, StyleBoxes, label/button factories, safe-area helper.

const FONT_DISPLAY := "res://assets/fonts/fredoka-latin-700-normal.woff2"
const FONT_DISPLAY_MED := "res://assets/fonts/fredoka-latin-600-normal.woff2"
const FONT_BODY := "res://assets/fonts/nunito-latin-600-normal.woff2"
const FONT_BODY_BOLD := "res://assets/fonts/nunito-latin-700-normal.woff2"
const TOUCH_MIN := 96.0
const PANEL_EDGE := Color("e6d5ab")
const SHADOW := Color(0.25, 0.15, 0.07, 0.28)

const VARIANTS := {
	"turq": {"face": Palette.TURQUOISE, "lip": Palette.TURQUOISE_DEEP, "text": Palette.IVORY, "outline": Color("17706d")},
	"wood": {"face": Palette.WOOD_MID, "lip": Palette.WOOD_DARK, "text": Palette.IVORY, "outline": Palette.WOOD_DEEP},
	"cream": {"face": Color("fffaf0"), "lip": Color("d6c298"), "text": Palette.INK, "outline": Color(0, 0, 0, 0)},
	"rose": {"face": Palette.ROSE, "lip": Palette.ROSE_DEEP, "text": Palette.IVORY, "outline": Color("9c3e59")},
	"gold": {"face": Palette.GOLD, "lip": Color("d19a25"), "text": Palette.INK, "outline": Color(0, 0, 0, 0)},
	"blue": {"face": Palette.BABY_BLUE_DEEP, "lip": Color("4a8dc2"), "text": Palette.IVORY, "outline": Color("2f6a9c")},
	"danger": {"face": Color("d9534f"), "lip": Color("a53330"), "text": Palette.IVORY, "outline": Color("7d2523")},
}

static var press_pos: Vector2 = Vector2(540, 960)       # last button press (canvas coords) -> iris centre
static var safe_override: Vector4 = Vector4(-1, 0, 0, 0)  # (l,t,r,b) test override when x >= 0
static var _fonts: Dictionary = {}

static func font(display: bool = false, heavy: bool = true) -> Font:
	var path := (FONT_DISPLAY if heavy else FONT_DISPLAY_MED) if display else (FONT_BODY_BOLD if heavy else FONT_BODY)
	if not _fonts.has(path):
		var f: Font = null
		if ResourceLoader.exists(path):
			f = load(path) as Font
		if f == null:
			push_warning("UITheme: missing font %s" % path)
			f = ThemeDB.fallback_font
		_fonts[path] = f
	return _fonts[path]

## Returns (left, top, right, bottom) safe-area insets in canvas units.
static func safe_margins(ci: CanvasItem) -> Vector4:
	if safe_override.x >= 0.0:
		return safe_override
	if not OS.has_feature("mobile"):
		return Vector4.ZERO
	var win := Vector2(DisplayServer.window_get_size())
	if win.x <= 0.0 or win.y <= 0.0:
		return Vector4.ZERO
	var vp := ci.get_viewport().get_visible_rect().size
	var k := vp.x / win.x
	var safe := DisplayServer.get_display_safe_area()
	var l := maxf(0.0, float(safe.position.x)) * k
	var t := maxf(0.0, float(safe.position.y)) * k
	var r := maxf(0.0, win.x - float(safe.end.x)) * k
	var b := maxf(0.0, win.y - float(safe.end.y)) * k
	return Vector4(l, t, r, b)

static func build_theme() -> Theme:
	var th := Theme.new()
	th.default_font = font(false, true)
	th.default_font_size = 32
	th.set_color("font_color", "Label", Palette.INK)
	th.set_color("font_color", "Button", Palette.INK)
	return th

# ------------------------------------------------------------------ styles
static func button_style(variant: String, state: String, radius: int = 36, lip: int = 10) -> StyleBoxFlat:
	var v: Dictionary = VARIANTS.get(variant, VARIANTS["turq"])
	var sb := StyleBoxFlat.new()
	var face: Color = v["face"]
	var lipc: Color = v["lip"]
	sb.set_corner_radius_all(radius)
	sb.anti_aliasing = true
	sb.corner_detail = 12
	match state:
		"hover":
			face = face.lightened(0.06)
		"disabled":
			face = face.lerp(Color("cfc6b2"), 0.75)
			lipc = lipc.lerp(Color("b5ab95"), 0.75)
	sb.bg_color = face
	sb.border_color = lipc
	sb.border_width_bottom = lip if state != "pressed" else 3
	sb.content_margin_left = 24
	sb.content_margin_right = 24
	sb.content_margin_top = 0 if state != "pressed" else lip - 3
	sb.content_margin_bottom = lip if state != "pressed" else 3
	sb.shadow_color = Color(0.25, 0.15, 0.07, 0.30) if state != "pressed" else Color(0.25, 0.15, 0.07, 0.16)
	sb.shadow_size = 14 if state != "pressed" else 5
	sb.shadow_offset = Vector2(0, 8) if state != "pressed" else Vector2(0, 3)
	return sb

static func panel_style(kind: String = "paper", radius: int = 40) -> StyleBoxFlat:
	var sb := StyleBoxFlat.new()
	sb.set_corner_radius_all(radius)
	sb.anti_aliasing = true
	sb.corner_detail = 12
	sb.shadow_color = SHADOW
	sb.shadow_size = 26
	sb.shadow_offset = Vector2(0, 12)
	match kind:
		"glass":
			sb.bg_color = Color(1.0, 0.98, 0.93, 0.9)
			sb.shadow_size = 12
			sb.shadow_offset = Vector2(0, 5)
			sb.set_border_width_all(3)
			sb.border_color = Color(1, 1, 1, 0.8)
		"wood":
			sb.bg_color = Palette.WOOD_MID
			sb.set_border_width_all(4)
			sb.border_color = Palette.WOOD_DARK
		"soft":
			sb.bg_color = Color("f3e5c4")
			sb.shadow_size = 0
			sb.set_border_width_all(3)
			sb.border_color = Color("e2cf9f")
		"dark":
			sb.bg_color = Color(0.1, 0.2, 0.22, 0.92)
			sb.set_border_width_all(3)
			sb.border_color = Color("3b6a6c")
		_:
			sb.bg_color = Palette.PAPER
			sb.set_border_width_all(4)
			sb.border_color = PANEL_EDGE
	return sb

# ------------------------------------------------------------------ factories
static func label(text: String, size: int = 32, color: Color = Palette.INK, display: bool = false, align: int = HORIZONTAL_ALIGNMENT_LEFT) -> Label:
	var l := Label.new()
	l.text = text
	l.horizontal_alignment = align as HorizontalAlignment
	l.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	l.add_theme_font_override("font", font(display))
	l.add_theme_font_size_override("font_size", size)
	l.add_theme_color_override("font_color", color)
	return l

static func spacer(h: float = 0.0, w: float = 0.0, expand: bool = false) -> Control:
	var c := Control.new()
	c.custom_minimum_size = Vector2(w, h)
	c.mouse_filter = Control.MOUSE_FILTER_IGNORE
	if expand:
		c.size_flags_vertical = Control.SIZE_EXPAND_FILL
		c.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	return c

static func fmt_time(t: float) -> String:
	var s := int(round(t))
	return "%d:%02d" % [s / 60, s % 60]

static func fmt_duration(t: float) -> String:
	var s := int(t)
	if s >= 3600:
		return "%dh %02dm" % [s / 3600, (s % 3600) / 60]
	return "%dm %02ds" % [s / 60, s % 60]

static func pop_in(n: Control, delay: float = 0.0, dur: float = 0.35) -> void:
	n.pivot_offset = n.size / 2.0
	n.scale = Vector2(0.001, 0.001)
	n.modulate.a = 0.0
	var tw := n.create_tween().set_parallel(true)
	tw.tween_property(n, "scale", Vector2.ONE, dur).set_delay(delay).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	tw.tween_property(n, "modulate:a", 1.0, dur * 0.5).set_delay(delay)

## Makes any Control behave like a button with a squish animation; cb fires on a clean tap (not a drag).
static func make_pressable(c: Control, cb: Callable, sfx: StringName = &"ui_click") -> void:
	c.mouse_filter = Control.MOUSE_FILTER_PASS
	c.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	c.resized.connect(func(): c.pivot_offset = c.size / 2.0)
	c.gui_input.connect(func(e: InputEvent):
		if e is InputEventMouseButton and (e as InputEventMouseButton).button_index == MOUSE_BUTTON_LEFT:
			var tw := c.create_tween()
			if (e as InputEventMouseButton).pressed:
				c.set_meta("press_at", (e as InputEventMouseButton).global_position)
				press_pos = c.get_global_rect().get_center()
				tw.tween_property(c, "scale", Vector2(0.975, 0.975), 0.06)
			else:
				tw.tween_property(c, "scale", Vector2.ONE, 0.25).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
				var start: Vector2 = c.get_meta("press_at", Vector2(-9999, -9999))
				if start.distance_to((e as InputEventMouseButton).global_position) < 28.0 and Rect2(Vector2.ZERO, c.size).has_point((e as InputEventMouseButton).position):
					AudioMgr.sfx(sfx)
					Haptics.tap()
					cb.call())

static func shake(c: Control) -> void:
	var x0 := c.position.x
	var tw := c.create_tween()
	for d in [14.0, -12.0, 8.0, -5.0, 0.0]:
		tw.tween_property(c, "position:x", x0 + d, 0.05)
