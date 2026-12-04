class_name UIBar
extends Control
## Rounded progress bar.

var value: float = 0.0:
	set(v):
		value = clampf(v, 0.0, 1.0)
		queue_redraw()
var accent: Color = Palette.TURQUOISE:
	set(v):
		accent = v
		queue_redraw()

func _init(v: float = 0.0, col: Color = Palette.TURQUOISE, h: float = 28.0) -> void:
	value = v
	accent = col
	custom_minimum_size = Vector2(60, h)
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	size_flags_horizontal = Control.SIZE_EXPAND_FILL

func _draw() -> void:
	var r := int(size.y / 2.0)
	var sb := StyleBoxFlat.new()
	sb.bg_color = Color("e2d1a7")
	sb.set_corner_radius_all(r)
	sb.anti_aliasing = true
	draw_style_box(sb, Rect2(Vector2.ZERO, size))
	if value > 0.002:
		var fb := StyleBoxFlat.new()
		fb.bg_color = accent
		fb.border_color = accent.darkened(0.25)
		fb.border_width_bottom = 4
		fb.set_corner_radius_all(r)
		fb.anti_aliasing = true
		draw_style_box(fb, Rect2(Vector2.ZERO, Vector2(maxf(size.y, size.x * value), size.y)))
		draw_rect(Rect2(Vector2(r, 5), Vector2(maxf(0.0, size.x * value - size.y), 4)), Color(1, 1, 1, 0.35))
