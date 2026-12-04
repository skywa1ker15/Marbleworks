class_name ScreenBase
extends Control
## Base for full-screen pages. `column` is a safe-area aware, width-limited, centred Control.

var column: Control
var max_width: float = 1000.0
var screen_name: String = ""

func _init() -> void:
	set_anchors_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_IGNORE

func _ready() -> void:
	column = Control.new()
	column.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(column)
	build(column)
	resized.connect(relayout)
	relayout()

func relayout() -> void:
	if column == null:
		return
	var m := UITheme.safe_margins(self)
	var avail_w := size.x - m.x - m.z
	var w := minf(avail_w, max_width)
	column.position = Vector2(m.x + (avail_w - w) / 2.0, m.y + 18.0)
	column.size = Vector2(w, maxf(10.0, size.y - m.y - m.w - 36.0))

func build(_col: Control) -> void:
	pass

func handle_back() -> bool:
	return false

## Header row: round back button, centred title, optional right-hand control (or an equal spacer).
func header(title: String, on_back: Callable, right: Control = null) -> Control:
	var h := HBoxContainer.new()
	h.custom_minimum_size.y = 112
	h.add_theme_constant_override("separation", 12)
	var back := UIButton.round_icon("back", "cream", 104.0)
	back.click_sfx = &"ui_back"
	back.pressed.connect(on_back)
	h.add_child(back)
	var t := UITheme.label(title, 66, Palette.INK, true, HORIZONTAL_ALIGNMENT_CENTER)
	t.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	h.add_child(t)
	if right:
		h.add_child(right)
	else:
		h.add_child(UITheme.spacer(0, 104))
	return h

## Wraps `content` in a vertical ScrollContainer with side margins so card shadows are not clipped.
func scroll_of(content: Control) -> ScrollContainer:
	var sc := ScrollContainer.new()
	sc.size_flags_vertical = Control.SIZE_EXPAND_FILL
	sc.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	var mc := MarginContainer.new()
	mc.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	mc.size_flags_vertical = Control.SIZE_EXPAND_FILL
	for k in ["left", "right"]:
		mc.add_theme_constant_override("margin_" + k, 22)
	mc.add_theme_constant_override("margin_top", 6)
	mc.add_theme_constant_override("margin_bottom", 34)
	sc.add_child(mc)
	mc.add_child(content)
	return sc

func fill(c: Control) -> void:
	c.set_anchors_preset(Control.PRESET_FULL_RECT)
