class_name UIToast
extends PanelContainer
## Small floating message pill (hint text, unlock notices). Fades itself out.

var _title: Label
var _body: Label

## Creates a toast; add it to a parent that lays it out (e.g. anchored container) and call play().
static func make(title: String, body: String, accent: Color = Palette.TURQUOISE_DEEP, max_w: float = 900.0) -> UIToast:
	var t := UIToast.new()
	t.build(title, body, accent, max_w)
	return t

func build(title: String, body: String, accent: Color, max_w: float) -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	var sb := UITheme.panel_style("glass", 34)
	sb.content_margin_left = 34
	sb.content_margin_right = 34
	sb.content_margin_top = 20
	sb.content_margin_bottom = 22
	add_theme_stylebox_override("panel", sb)
	var vb := VBoxContainer.new()
	vb.add_theme_constant_override("separation", 4)
	vb.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(vb)
	if title != "":
		_title = UITheme.label(title, 30, accent, true, HORIZONTAL_ALIGNMENT_CENTER)
		vb.add_child(_title)
	_body = UITheme.label(body, 32, Palette.INK, false, HORIZONTAL_ALIGNMENT_CENTER)
	_body.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_body.custom_minimum_size.x = max_w - 100.0
	vb.add_child(_body)

func play(hold: float = 4.0) -> void:
	modulate.a = 0.0
	await get_tree().process_frame
	pivot_offset = size / 2.0
	scale = Vector2(0.85, 0.85)
	var tw := create_tween()
	tw.set_parallel(true)
	tw.tween_property(self, "modulate:a", 1.0, 0.18)
	tw.tween_property(self, "scale", Vector2.ONE, 0.3).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	tw.chain().tween_interval(hold)
	tw.chain().tween_property(self, "modulate:a", 0.0, 0.35)
	tw.chain().tween_callback(queue_free)
