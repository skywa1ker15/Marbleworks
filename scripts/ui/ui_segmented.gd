class_name UISegmented
extends Control
## Segmented control with a sliding highlight.

signal selected(index: int)

var options: Array[String] = []
var index: int = 0:
	set(v):
		index = v
		if is_inside_tree():
			var tw := create_tween()
			tw.tween_method(_set_pos, _pos, float(v), 0.2).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
		else:
			_pos = float(v)
var accent: Color = Palette.TURQUOISE
var font_size: int = 36
var _pos: float = 0.0

func _init(opts: Array[String] = [], sel: int = 0, fs: int = 36) -> void:
	options = opts
	font_size = fs
	index = sel
	_pos = float(sel)
	custom_minimum_size = Vector2(300, 104)
	size_flags_horizontal = Control.SIZE_EXPAND_FILL

func _set_pos(x: float) -> void:
	_pos = x
	queue_redraw()

func _draw() -> void:
	if options.is_empty():
		return
	var track := StyleBoxFlat.new()
	track.bg_color = Color("e4d4ac")
	track.border_color = Color("cdb98a")
	track.border_width_bottom = 4
	track.set_corner_radius_all(int(size.y / 2.0))
	track.anti_aliasing = true
	draw_style_box(track, Rect2(Vector2.ZERO, size))
	var n := options.size()
	var sw := (size.x - 12.0) / float(n)
	var pill := StyleBoxFlat.new()
	pill.bg_color = accent
	pill.border_color = accent.darkened(0.28)
	pill.border_width_bottom = 6
	pill.set_corner_radius_all(int(size.y / 2.0) - 6)
	pill.anti_aliasing = true
	pill.shadow_color = Color(0.25, 0.15, 0.07, 0.25)
	pill.shadow_size = 6
	pill.shadow_offset = Vector2(0, 3)
	draw_style_box(pill, Rect2(Vector2(6.0 + _pos * sw, 6), Vector2(sw, size.y - 12.0)))
	var f := UITheme.font(true)
	for i in n:
		var sel := absf(float(i) - _pos) < 0.5
		var tsz := f.get_string_size(options[i], HORIZONTAL_ALIGNMENT_LEFT, -1, font_size)
		var col := Palette.IVORY if sel else Palette.INK_SOFT
		var pos := Vector2(6.0 + sw * (float(i) + 0.5) - tsz.x / 2.0, size.y / 2.0 + (f.get_ascent(font_size) - f.get_descent(font_size)) / 2.0 - 3.0)
		if sel:
			draw_string_outline(f, pos, options[i], HORIZONTAL_ALIGNMENT_LEFT, -1, font_size, 7, accent.darkened(0.4))
		draw_string(f, pos, options[i], HORIZONTAL_ALIGNMENT_LEFT, -1, font_size, col)

func _gui_input(e: InputEvent) -> void:
	if e is InputEventMouseButton and (e as InputEventMouseButton).button_index == MOUSE_BUTTON_LEFT and (e as InputEventMouseButton).pressed:
		var sw := (size.x - 12.0) / float(options.size())
		var i := clampi(int((e.position.x - 6.0) / sw), 0, options.size() - 1)
		if i != index:
			index = i
			AudioMgr.sfx(&"ui_toggle")
			Haptics.tap()
			selected.emit(i)
		accept_event()
