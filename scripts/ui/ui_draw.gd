class_name UIDraw
## Static 2D drawing helpers shared by the vector UI.

static func marble(ci: CanvasItem, c: Vector2, r: float, col: Color, shadow: bool = true, swirl: float = 0.0) -> void:
	if shadow:
		ci.draw_circle(c + Vector2(r * 0.12, r * 0.95), r * 0.78, Color(0.23, 0.15, 0.08, 0.16))
	ci.draw_circle(c, r, col.darkened(0.38))
	ci.draw_circle(c + Vector2(r * 0.04, r * 0.05), r * 0.93, col.darkened(0.12))
	ci.draw_circle(c + Vector2(-r * 0.08, -r * 0.1), r * 0.8, col)
	ci.draw_circle(c + Vector2(-r * 0.18, -r * 0.2), r * 0.55, col.lightened(0.18))
	# inner swirl ribbon (rotates with swirl angle)
	ci.draw_arc(c, r * 0.55, swirl, swirl + 2.2, 20, col.lightened(0.45), maxf(2.0, r * 0.07), true)
	ci.draw_arc(c, r * 0.4, swirl + 3.4, swirl + 4.6, 14, col.darkened(0.25), maxf(2.0, r * 0.06), true)
	# glossy highlights
	ci.draw_circle(c + Vector2(-r * 0.36, -r * 0.42), r * 0.2, Color(1, 1, 1, 0.9))
	ci.draw_circle(c + Vector2(-r * 0.2, -r * 0.57), r * 0.07, Color(1, 1, 1, 0.9))
	ci.draw_arc(c, r * 0.82, 0.25, 1.15, 12, Color(1, 1, 1, 0.38), maxf(2.0, r * 0.07), true)

static func star_points(c: Vector2, r: float, rot: float = 0.0, inner: float = 0.5) -> PackedVector2Array:
	var pts := PackedVector2Array()
	for i in 10:
		var a := -PI / 2.0 + rot + float(i) * PI / 5.0
		var rr := r if i % 2 == 0 else r * inner
		pts.append(c + Vector2(cos(a), sin(a)) * rr)
	return pts

static func star(ci: CanvasItem, c: Vector2, r: float, filled: bool, rot: float = 0.0) -> void:
	var pts := star_points(c, r * 0.9, rot, 0.52)
	var loop := pts.duplicate()
	loop.append(pts[0])
	if filled:
		ci.draw_circle(c + Vector2(0, r * 0.08), r * 0.86, Color(0.0, 0.0, 0.0, 0.0))
		var shadow := PackedVector2Array()
		for p in pts:
			shadow.append(p + Vector2(0, r * 0.1))
		ci.draw_colored_polygon(shadow, Color("c58a1d"))
		ci.draw_colored_polygon(pts, Palette.GOLD)
		var hi := star_points(c + Vector2(-r * 0.04, -r * 0.05), r * 0.55, rot, 0.52)
		ci.draw_colored_polygon(hi, Color("fff0a8"))
		ci.draw_polyline(loop, Color("e0a52a"), maxf(2.0, r * 0.1), true)
	else:
		ci.draw_colored_polygon(pts, Color(0.35, 0.25, 0.15, 0.13))
		ci.draw_polyline(loop, Color(0.35, 0.25, 0.15, 0.28), maxf(2.0, r * 0.1), true)

static func round_line(ci: CanvasItem, a: Vector2, b: Vector2, w: float, col: Color) -> void:
	ci.draw_line(a, b, col, w, true)
	ci.draw_circle(a, w * 0.5, col)
	ci.draw_circle(b, w * 0.5, col)

static func ellipse(ci: CanvasItem, c: Vector2, rx: float, ry: float, col: Color) -> void:
	var pts := PackedVector2Array()
	for i in 28:
		var a := TAU * float(i) / 28.0
		pts.append(c + Vector2(cos(a) * rx, sin(a) * ry))
	ci.draw_colored_polygon(pts, col)
