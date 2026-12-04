class_name UIStars
extends Control
## Row of three stars (filled count n).

var count: int = 0:
	set(v):
		count = v
		queue_redraw()
var flags: Array = []
var star_size: float = 40.0

func _init(n: int = 0, sz: float = 40.0) -> void:
	count = n
	star_size = sz
	custom_minimum_size = Vector2(sz * 3.1, sz)
	mouse_filter = Control.MOUSE_FILTER_IGNORE

func _draw() -> void:
	var step := minf(star_size * 1.05, size.x / 3.0)
	var x0 := (size.x - step * 3.0) / 2.0
	for i in 3:
		var on := (bool(flags[i]) if not flags.is_empty() else i < count)
		UIDraw.star(self, Vector2(x0 + step * (float(i) + 0.5), size.y / 2.0), star_size * 0.5, on)
