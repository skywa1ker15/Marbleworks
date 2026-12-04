class_name UIButton
extends Button
## Chunky toy button: coloured face + darker lip. On press the face drops onto the lip, shadow shrinks
## and the whole button squishes slightly. Plays the click sound and a haptic tap.

var variant: String = "turq"
var lip: int = 10
var radius: int = 36
var click_sfx: StringName = &"ui_click"
var icon_kind: String = ""
var _icon: UIIcon
var _tween: Tween

func _init(t: String = "", v: String = "turq", font_size: int = 44, ik: String = "", min_size: Vector2 = Vector2(0, 104)) -> void:
	text = t
	variant = v
	icon_kind = ik
	custom_minimum_size = min_size
	focus_mode = Control.FOCUS_NONE
	action_mode = BaseButton.ACTION_MODE_BUTTON_RELEASE
	add_theme_font_override("font", UITheme.font(true))
	add_theme_font_size_override("font_size", font_size)
	_style()
	if ik != "":
		_icon = UIIcon.new(ik, 50.0, VARIANTS_TEXT(v))
		add_child(_icon)
		if t != "":
			alignment = HORIZONTAL_ALIGNMENT_CENTER
	resized.connect(_on_resized)
	button_down.connect(_on_down)
	button_up.connect(_on_up)
	pressed.connect(_on_pressed)
	mouse_exited.connect(_on_up)

static func VARIANTS_TEXT(v: String) -> Color:
	return (UITheme.VARIANTS.get(v, UITheme.VARIANTS["turq"]) as Dictionary)["text"]

## Round icon-only button helper.
static func round_icon(ik: String, v: String = "cream", d: float = 104.0) -> UIButton:
	var b := UIButton.new("", v, 40, ik, Vector2(d, d))
	b.radius = int(d / 2.0)
	b._style()
	return b

func set_variant(v: String) -> void:
	variant = v
	_style()
	if _icon:
		_icon.color = VARIANTS_TEXT(v)

func _style() -> void:
	var tc: Color = VARIANTS_TEXT(variant)
	var oc: Color = (UITheme.VARIANTS[variant] as Dictionary)["outline"]
	var pad := int(14.0 + minf((custom_minimum_size.y - float(lip)) * 0.5, 54.0)) if (icon_kind != "" and text != "") else 0
	for st in [["normal", "normal"], ["hover", "hover"], ["pressed", "pressed"], ["hover_pressed", "pressed"], ["disabled", "disabled"]]:
		var sb := UITheme.button_style(variant, st[1], radius, lip)
		sb.content_margin_left += pad
		add_theme_stylebox_override(st[0], sb)
	add_theme_stylebox_override("focus", StyleBoxEmpty.new())
	for k in ["font_color", "font_hover_color", "font_pressed_color", "font_hover_pressed_color", "font_focus_color"]:
		add_theme_color_override(k, tc)
	add_theme_color_override("font_disabled_color", Color(tc, 0.55))
	add_theme_color_override("font_outline_color", oc)
	add_theme_constant_override("outline_size", 8 if oc.a > 0.0 else 0)

func _on_resized() -> void:
	pivot_offset = size / 2.0
	_layout_icon()

func _layout_icon() -> void:
	if _icon == null:
		return
	var drop := float(lip - 3) if get_draw_mode() == BaseButton.DRAW_PRESSED or get_draw_mode() == BaseButton.DRAW_HOVER_PRESSED else 0.0
	var face_h := size.y - float(lip)
	var isz := minf(face_h * 0.5, 54.0)
	if text == "":
		isz = minf(size.x, face_h) * 0.5
	_icon.size = Vector2(isz, isz)
	var cx := size.x / 2.0
	if text != "":
		var f := get_theme_font("font")
		var tw := f.get_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, -1, get_theme_font_size("font_size")).x
		cx = size.x / 2.0 - (tw + isz + 14.0) / 2.0 + isz / 2.0
	_icon.position = Vector2(cx - isz / 2.0, (face_h - isz) / 2.0 + drop)
	_icon.modulate.a = 1.0 if not disabled else 0.5

func _on_down() -> void:
	if disabled:
		return
	UITheme.press_pos = get_global_rect().get_center()
	_layout_icon()
	_spring(Vector2(0.972, 0.972), 0.06, Tween.TRANS_QUAD)

func _on_up() -> void:
	_layout_icon()
	_spring(Vector2.ONE, 0.28, Tween.TRANS_BACK)

func _spring(target: Vector2, dur: float, trans: Tween.TransitionType) -> void:
	if not is_inside_tree():
		return
	if _tween and _tween.is_valid():
		_tween.kill()
	_tween = create_tween()
	_tween.tween_property(self, "scale", target, dur).set_trans(trans).set_ease(Tween.EASE_OUT)

func _on_pressed() -> void:
	AudioMgr.sfx(click_sfx)
	Haptics.tap()

func _notification(what: int) -> void:
	if what == NOTIFICATION_DRAW:
		_layout_icon()
