class_name UIIcon
extends Control
## Vector icon drawn with _draw. kinds: pause play restart hint camera home back next gear star gem lock
## check music sound vibrate trophy chart close plus unlock marble book

@export var kind: String = "play":
	set(v):
		kind = v
		queue_redraw()
@export var color: Color = Palette.INK:
	set(v):
		color = v
		queue_redraw()
@export var filled: bool = true:      # for "star": filled vs empty
	set(v):
		filled = v
		queue_redraw()
@export var muted: bool = false:      # for music/sound: draws a slash
	set(v):
		muted = v
		queue_redraw()

func _init(k: String = "play", sz: float = 56.0, col: Color = Palette.INK) -> void:
	kind = k
	color = col
	custom_minimum_size = Vector2(sz, sz)
	mouse_filter = Control.MOUSE_FILTER_IGNORE

func _draw() -> void:
	var s := minf(size.x, size.y)
	if s <= 1.0:
		return
	var c := size / 2.0
	var u := s * 0.5          # unit: icon spans -1..1 * u
	var w := s * 0.1
	var col := color
	match kind:
		"pause":
			for sx in [-0.38, 0.38]:
				UIDraw.round_line(self, c + Vector2(sx, -0.5) * u, c + Vector2(sx, 0.5) * u, s * 0.22, col)
		"play":
			var tri := PackedVector2Array([c + Vector2(-0.42, -0.62) * u, c + Vector2(0.7, 0) * u, c + Vector2(-0.42, 0.62) * u])
			draw_colored_polygon(tri, col)
			var l := tri.duplicate()
			l.append(tri[0])
			draw_polyline(l, col, s * 0.12, true)
		"restart":
			draw_arc(c, u * 0.6, -1.2, 3.9 + 1.2, 28, col, w * 1.15, true)
			var tip := c + Vector2(cos(-1.2), sin(-1.2)) * u * 0.6
			var d := Vector2(cos(-1.2 + PI / 2.0), sin(-1.2 + PI / 2.0))
			var n := Vector2(cos(-1.2), sin(-1.2))
			draw_colored_polygon(PackedVector2Array([tip + d * u * 0.34 + n * u * 0.3, tip + d * u * 0.0 - n * u * 0.38 - d * u * 0.12, tip - d * u * 0.46 + n * u * 0.1]), col)
		"hint":
			draw_arc(c + Vector2(0, -0.18) * u, u * 0.5, 0.0, TAU, 28, col, w, true)
			UIDraw.round_line(self, c + Vector2(-0.22, 0.5) * u, c + Vector2(0.22, 0.5) * u, w, col)
			UIDraw.round_line(self, c + Vector2(-0.14, 0.78) * u, c + Vector2(0.14, 0.78) * u, w, col)
			draw_polyline(PackedVector2Array([c + Vector2(-0.2, 0.3) * u, c + Vector2(0, -0.1) * u, c + Vector2(0.2, 0.3) * u]), col, w * 0.7, true)
		"camera":
			draw_arc(c, u * 0.5, 0.0, TAU, 28, col, w, true)
			draw_circle(c, u * 0.14, col)
			for a in 4:
				var dir := Vector2.from_angle(float(a) * PI / 2.0)
				UIDraw.round_line(self, c + dir * u * 0.72, c + dir * u * 0.98, w, col)
		"home":
			var roof := PackedVector2Array([c + Vector2(-0.9, -0.05) * u, c + Vector2(0, -0.85) * u, c + Vector2(0.9, -0.05) * u])
			draw_polyline(roof, col, w, true)
			draw_polyline(PackedVector2Array([c + Vector2(-0.62, -0.1) * u, c + Vector2(-0.62, 0.8) * u, c + Vector2(0.62, 0.8) * u, c + Vector2(0.62, -0.1) * u]), col, w, true)
			UIDraw.round_line(self, c + Vector2(0, 0.8) * u, c + Vector2(0, 0.3) * u, w, col)
		"back":
			UIDraw.round_line(self, c + Vector2(0.55, 0) * u, c + Vector2(-0.6, 0) * u, w, col)
			UIDraw.round_line(self, c + Vector2(-0.6, 0) * u, c + Vector2(-0.1, -0.55) * u, w, col)
			UIDraw.round_line(self, c + Vector2(-0.6, 0) * u, c + Vector2(-0.1, 0.55) * u, w, col)
		"next":
			UIDraw.round_line(self, c + Vector2(-0.55, 0) * u, c + Vector2(0.6, 0) * u, w, col)
			UIDraw.round_line(self, c + Vector2(0.6, 0) * u, c + Vector2(0.1, -0.55) * u, w, col)
			UIDraw.round_line(self, c + Vector2(0.6, 0) * u, c + Vector2(0.1, 0.55) * u, w, col)
		"gear":
			for i in 8:
				var dir := Vector2.from_angle(float(i) * TAU / 8.0)
				UIDraw.round_line(self, c + dir * u * 0.6, c + dir * u * 0.85, s * 0.16, col)
			draw_arc(c, u * 0.52, 0.0, TAU, 32, col, w * 1.1, true)
			draw_arc(c, u * 0.16, 0.0, TAU, 20, col, w * 0.8, true)
		"star":
			UIDraw.star(self, c, u, filled)
		"gem":
			var top := PackedVector2Array([c + Vector2(-0.45, -0.55) * u, c + Vector2(0.45, -0.55) * u, c + Vector2(0.85, -0.1) * u, c + Vector2(-0.85, -0.1) * u])
			draw_colored_polygon(top, color.lightened(0.25))
			draw_colored_polygon(PackedVector2Array([c + Vector2(-0.85, -0.1) * u, c + Vector2(0.85, -0.1) * u, c + Vector2(0, 0.9) * u]), color)
			draw_colored_polygon(PackedVector2Array([c + Vector2(0, -0.1) * u, c + Vector2(0.85, -0.1) * u, c + Vector2(0, 0.9) * u]), color.darkened(0.15))
			draw_polyline(PackedVector2Array([c + Vector2(-0.45, -0.55) * u, c + Vector2(0.45, -0.55) * u, c + Vector2(0.85, -0.1) * u, c + Vector2(0, 0.9) * u, c + Vector2(-0.85, -0.1) * u, c + Vector2(-0.45, -0.55) * u]), color.darkened(0.4), w * 0.5, true)
		"lock":
			draw_arc(c + Vector2(0, -0.2) * u, u * 0.38, PI, TAU, 16, col, w * 1.1, true)
			UIDraw.round_line(self, c + Vector2(-0.38, -0.2) * u, c + Vector2(-0.38, 0.1) * u, w * 1.1, col)
			UIDraw.round_line(self, c + Vector2(0.38, -0.2) * u, c + Vector2(0.38, 0.1) * u, w * 1.1, col)
			var sb := StyleBoxFlat.new()
			sb.bg_color = col
			sb.set_corner_radius_all(int(u * 0.22))
			draw_style_box(sb, Rect2(c + Vector2(-0.68, -0.05) * u, Vector2(1.36, 1.0) * u))
			draw_circle(c + Vector2(0, 0.4) * u, u * 0.12, Color(1, 1, 1, 0.55))
		"unlock":
			draw_arc(c + Vector2(0.18, -0.2) * u, u * 0.38, PI, TAU - 0.4, 16, col, w * 1.1, true)
			var sb2 := StyleBoxFlat.new()
			sb2.bg_color = col
			sb2.set_corner_radius_all(int(u * 0.22))
			draw_style_box(sb2, Rect2(c + Vector2(-0.68, -0.05) * u, Vector2(1.36, 1.0) * u))
		"check":
			draw_polyline(PackedVector2Array([c + Vector2(-0.7, 0.05) * u, c + Vector2(-0.22, 0.55) * u, c + Vector2(0.72, -0.5) * u]), col, w * 1.5, true)
			draw_circle(c + Vector2(-0.7, 0.05) * u, w * 0.75, col)
			draw_circle(c + Vector2(0.72, -0.5) * u, w * 0.75, col)
		"close":
			UIDraw.round_line(self, c + Vector2(-0.55, -0.55) * u, c + Vector2(0.55, 0.55) * u, w * 1.3, col)
			UIDraw.round_line(self, c + Vector2(0.55, -0.55) * u, c + Vector2(-0.55, 0.55) * u, w * 1.3, col)
		"plus":
			UIDraw.round_line(self, c + Vector2(-0.6, 0) * u, c + Vector2(0.6, 0) * u, w * 1.3, col)
			UIDraw.round_line(self, c + Vector2(0, -0.6) * u, c + Vector2(0, 0.6) * u, w * 1.3, col)
		"music":
			UIDraw.round_line(self, c + Vector2(0.35, -0.75) * u, c + Vector2(0.35, 0.4) * u, w, col)
			UIDraw.round_line(self, c + Vector2(0.35, -0.75) * u, c + Vector2(-0.45, -0.55) * u, w, col)
			UIDraw.round_line(self, c + Vector2(-0.45, -0.55) * u, c + Vector2(-0.45, 0.6) * u, w, col)
			draw_circle(c + Vector2(0.12, 0.5) * u, u * 0.28, col)
			draw_circle(c + Vector2(-0.68, 0.68) * u, u * 0.28, col)
			if muted:
				UIDraw.round_line(self, c + Vector2(-0.8, -0.8) * u, c + Vector2(0.8, 0.8) * u, w, col)
		"sound":
			draw_colored_polygon(PackedVector2Array([c + Vector2(-0.85, -0.25) * u, c + Vector2(-0.45, -0.25) * u, c + Vector2(0.0, -0.7) * u, c + Vector2(0.0, 0.7) * u, c + Vector2(-0.45, 0.25) * u, c + Vector2(-0.85, 0.25) * u]), col)
			if muted:
				UIDraw.round_line(self, c + Vector2(0.25, -0.3) * u, c + Vector2(0.85, 0.3) * u, w, col)
				UIDraw.round_line(self, c + Vector2(0.85, -0.3) * u, c + Vector2(0.25, 0.3) * u, w, col)
			else:
				draw_arc(c + Vector2(0.0, 0.0) * u, u * 0.5, -0.8, 0.8, 10, col, w * 0.9, true)
				draw_arc(c + Vector2(0.0, 0.0) * u, u * 0.85, -0.8, 0.8, 12, col, w * 0.9, true)
		"vibrate":
			var sb3 := StyleBoxFlat.new()
			sb3.bg_color = Color(0, 0, 0, 0)
			sb3.border_color = col
			sb3.set_border_width_all(int(maxf(2.0, w * 0.9)))
			sb3.set_corner_radius_all(int(u * 0.2))
			draw_style_box(sb3, Rect2(c + Vector2(-0.38, -0.75) * u, Vector2(0.76, 1.5) * u))
			for sx in [-1.0, 1.0]:
				UIDraw.round_line(self, c + Vector2(0.6 * sx, -0.3) * u, c + Vector2(0.6 * sx, 0.3) * u, w * 0.9, col)
				UIDraw.round_line(self, c + Vector2(0.9 * sx, -0.18) * u, c + Vector2(0.9 * sx, 0.18) * u, w * 0.9, col)
		"trophy":
			var gold := Palette.GOLD
			var cup := PackedVector2Array([c + Vector2(-0.55, -0.7) * u, c + Vector2(0.55, -0.7) * u, c + Vector2(0.45, 0.0) * u, c + Vector2(0.0, 0.35) * u, c + Vector2(-0.45, 0.0) * u])
			draw_arc(c + Vector2(-0.6, -0.35) * u, u * 0.3, PI * 0.5, PI * 1.5, 10, col, w * 0.8, true)
			draw_arc(c + Vector2(0.6, -0.35) * u, u * 0.3, -PI * 0.5, PI * 0.5, 10, col, w * 0.8, true)
			draw_colored_polygon(cup, col)
			UIDraw.round_line(self, c + Vector2(0, 0.3) * u, c + Vector2(0, 0.65) * u, w * 1.2, col)
			UIDraw.round_line(self, c + Vector2(-0.4, 0.78) * u, c + Vector2(0.4, 0.78) * u, w * 1.4, col)
			draw_circle(c + Vector2(-0.14, -0.4) * u, u * 0.1, gold)
		"chart":
			for i in 3:
				var h: float = [0.5, 0.95, 0.72][i]
				var x := -0.55 + float(i) * 0.55
				UIDraw.round_line(self, c + Vector2(x, 0.75) * u, c + Vector2(x, 0.75 - h * 1.4) * u, s * 0.2, col)
		"marble":
			UIDraw.marble(self, c, u * 0.85, color, false)
		"book":
			draw_polyline(PackedVector2Array([c + Vector2(0, -0.6) * u, c + Vector2(-0.85, -0.45) * u, c + Vector2(-0.85, 0.6) * u, c + Vector2(0, 0.75) * u, c + Vector2(0.85, 0.6) * u, c + Vector2(0.85, -0.45) * u, c + Vector2(0, -0.6) * u]), col, w, true)
			UIDraw.round_line(self, c + Vector2(0, -0.6) * u, c + Vector2(0, 0.75) * u, w, col)
