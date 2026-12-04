class_name UISlider
extends Control
## Chunky horizontal slider (0..1 by default) with a marble-like knob; touch + mouse.

signal value_changed(v: float)
signal drag_ended()

var min_value: float = 0.0
var max_value: float = 1.0
var value: float = 0.5:
	set(v):
		value = clampf(v, min_value, max_value)
		queue_redraw()
var accent: Color = Palette.TURQUOISE
var _drag := false

func _init(v: float = 0.5, lo: float = 0.0, hi: float = 1.0) -> void:
	min_value = lo
	max_value = hi
	value = v
	custom_minimum_size = Vector2(300, 84)
	size_flags_horizontal = Control.SIZE_EXPAND_FILL
	mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND

func _frac() -> float:
	return (value - min_value) / maxf(0.0001, max_value - min_value)

func _track() -> Rect2:
	return Rect2(Vector2(40, size.y / 2.0 - 13), Vector2(size.x - 80, 26))

func _draw() -> void:
	var tr := _track()
	var sb := StyleBoxFlat.new()
	sb.bg_color = Color("dcc9a0")
	sb.set_corner_radius_all(13)
	sb.anti_aliasing = true
	draw_style_box(sb, tr)
	var f := _frac()
	if f > 0.001:
		var fb := StyleBoxFlat.new()
		fb.bg_color = accent
		fb.border_color = accent.darkened(0.25)
		fb.border_width_bottom = 4
		fb.set_corner_radius_all(13)
		fb.anti_aliasing = true
		draw_style_box(fb, Rect2(tr.position, Vector2(maxf(26.0, tr.size.x * f), tr.size.y)))
	var kc := Vector2(tr.position.x + tr.size.x * f, size.y / 2.0)
	draw_circle(kc + Vector2(0, 6), 32, Color(0.25, 0.15, 0.07, 0.25))
	draw_circle(kc, 33, Color("c7b186"))
	draw_circle(kc, 29, Palette.PAPER)
	draw_circle(kc + Vector2(0, -2), 20, accent.lightened(0.1))
	draw_circle(kc + Vector2(-6, -9), 6, Color(1, 1, 1, 0.8))

func _gui_input(e: InputEvent) -> void:
	if e is InputEventMouseButton and (e as InputEventMouseButton).button_index == MOUSE_BUTTON_LEFT:
		_drag = (e as InputEventMouseButton).pressed
		if _drag:
			_set_from(e.position.x)
		else:
			drag_ended.emit()
		accept_event()
	elif e is InputEventMouseMotion and _drag:
		_set_from(e.position.x)
		accept_event()

func _set_from(x: float) -> void:
	var tr := _track()
	var f := clampf((x - tr.position.x) / tr.size.x, 0.0, 1.0)
	var nv := min_value + f * (max_value - min_value)
	if absf(nv - value) > 0.0001:
		value = nv
		value_changed.emit(value)
