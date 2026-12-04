class_name MarbleLogo
extends Control
## "MARBLE" / "WORKS" lettering with a glossy marble as the O. Letters bob in a gentle wave.

var _t: float = 0.0
const LETTER_COLS := [Palette.TURQUOISE, Palette.ROSE, Palette.GOLD, Palette.BABY_BLUE_DEEP, Palette.MINT, Palette.PINK]

func _init() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	custom_minimum_size = Vector2(900, 420)

func _process(delta: float) -> void:
	if is_visible_in_tree():
		_t += delta
		queue_redraw()

func _draw() -> void:
	var f := UITheme.font(true)
	var fs := int(minf(size.x / 5.0, size.y / 2.25))
	_line("MARBLE", f, fs, size.y * 0.5 - float(fs) * 0.1, 0, -1)
	_line("WORKS", f, int(float(fs) * 1.08), size.y * 0.5 + float(fs) * 1.08 * 0.95, 6, 1)

func _line(txt: String, f: Font, fs: int, baseline: float, idx0: int, marble_at: int) -> void:
	var widths: Array[float] = []
	var total := 0.0
	var gap := float(fs) * 0.02
	for i in txt.length():
		var ch := txt[i]
		var w := f.get_string_size(ch, HORIZONTAL_ALIGNMENT_LEFT, -1, fs).x
		if ch == "O":
			w = float(fs) * 0.82
		widths.append(w)
		total += w + gap
	var x := (size.x - total) / 2.0
	for i in txt.length():
		var ch := txt[i]
		var bob := sin(_t * 2.2 + float(idx0 + i) * 0.75) * float(fs) * 0.03
		var rot := sin(_t * 1.7 + float(idx0 + i) * 1.3) * 0.025
		var col: Color = LETTER_COLS[(idx0 + i) % LETTER_COLS.size()]
		if ch == "O" and marble_at >= 0:
			var r := float(fs) * 0.37
			var mc := Vector2(x + widths[i] / 2.0, baseline - float(fs) * 0.33 + bob)
			draw_circle(mc + Vector2(0, float(fs) * 0.07), r + float(fs) * 0.09, Color("2a1a10"))
			draw_circle(mc, r + float(fs) * 0.07, Palette.INK)
			UIDraw.marble(self, mc, r, Palette.TURQUOISE, false, _t * 1.4)
		else:
			var origin := Vector2(x + widths[i] / 2.0, baseline + bob)
			draw_set_transform(origin, rot, Vector2.ONE)
			var p := Vector2(-widths[i] / 2.0, 0)
			var ol := int(float(fs) * 0.17)
			draw_string_outline(f, p + Vector2(0, float(fs) * 0.075), ch, HORIZONTAL_ALIGNMENT_LEFT, -1, fs, ol, Color("2a1a10"))
			draw_string_outline(f, p, ch, HORIZONTAL_ALIGNMENT_LEFT, -1, fs, ol, Palette.INK)
			draw_string(f, p, ch, HORIZONTAL_ALIGNMENT_LEFT, -1, fs, col)
			draw_string(f, p + Vector2(0, -float(fs) * 0.025), ch, HORIZONTAL_ALIGNMENT_LEFT, -1, fs, Color(1, 1, 1, 0.22))
			draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
		x += widths[i] + gap
