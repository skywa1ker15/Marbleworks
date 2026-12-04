class_name UIToggle
extends Control
## Pill switch.

signal toggled(on: bool)

var on: bool = false:
	set(v):
		on = v
		_create_tween_to(1.0 if v else 0.0)
var _k: float = 0.0

func _init(initial: bool = false) -> void:
	custom_minimum_size = Vector2(156, 88)
	on = initial
	_k = 1.0 if initial else 0.0
	mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND

func _create_tween_to(t: float) -> void:
	if not is_inside_tree():
		_k = t
		queue_redraw()
		return
	var tw := create_tween()
	tw.tween_method(_set_k, _k, t, 0.18).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)

func _set_k(v: float) -> void:
	_k = v
	queue_redraw()

func _draw() -> void:
	var r := Rect2(Vector2(0, (size.y - 64) / 2.0), Vector2(size.x, 64))
	var sb := StyleBoxFlat.new()
	sb.bg_color = Color("d9c9a3").lerp(Palette.TURQUOISE, clampf(_k, 0.0, 1.0))
	sb.border_color = Color("bfa97c").lerp(Palette.TURQUOISE_DEEP, clampf(_k, 0.0, 1.0))
	sb.border_width_bottom = 5
	sb.set_corner_radius_all(32)
	sb.anti_aliasing = true
	draw_style_box(sb, r)
	var kx := lerpf(r.position.x + 36.0, r.end.x - 36.0, _k)
	var kc := Vector2(kx, size.y / 2.0)
	draw_circle(kc + Vector2(0, 4), 32, Color(0.25, 0.15, 0.07, 0.25))
	draw_circle(kc, 32, Palette.PAPER)
	draw_circle(kc + Vector2(0, 2), 25, Color("f1e6cb"))
	draw_circle(kc + Vector2(-5, -6), 6, Color(1, 1, 1, 0.9))

func _gui_input(e: InputEvent) -> void:
	if e is InputEventMouseButton and (e as InputEventMouseButton).button_index == MOUSE_BUTTON_LEFT and (e as InputEventMouseButton).pressed:
		on = not on
		AudioMgr.sfx(&"ui_toggle")
		Haptics.tap()
		toggled.emit(on)
		accept_event()
