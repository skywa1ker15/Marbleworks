class_name UIPanel
extends PanelContainer
## Rounded paper/wood panel with soft shadow and a subtle inner highlight line.

var kind: String = "paper"
var radius: int = 40
var _hi: StyleBoxFlat

func _init(k: String = "paper", margin: int = 28, r: int = 40) -> void:
	kind = k
	radius = r
	add_theme_stylebox_override("panel", UITheme.panel_style(k, r))
	mouse_filter = Control.MOUSE_FILTER_PASS
	if k == "paper" or k == "wood" or k == "glass":
		_hi = StyleBoxFlat.new()
		_hi.bg_color = Color(0, 0, 0, 0)
		_hi.set_border_width_all(3)
		_hi.border_color = Color(1, 1, 1, 0.55) if k != "wood" else Color(1, 0.9, 0.7, 0.28)
		_hi.set_corner_radius_all(maxi(4, r - 9))
		_hi.anti_aliasing = true
	var sb := get_theme_stylebox("panel") as StyleBoxFlat
	sb.content_margin_left = margin
	sb.content_margin_right = margin
	sb.content_margin_top = margin
	sb.content_margin_bottom = margin

func _draw() -> void:
	if _hi:
		draw_style_box(_hi, Rect2(Vector2(9, 9), size - Vector2(18, 18)))
