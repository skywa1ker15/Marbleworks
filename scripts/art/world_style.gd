class_name WorldStyle
## Dispatch to the per-world art hooks (StyleW1/2/3).

static func styles_all() -> Dictionary:
	var d := {}
	d.merge(StyleW1.styles())
	d.merge(StyleW2.styles())
	d.merge(StyleW3.styles())
	return d

static func env(world: int) -> Dictionary:
	match world:
		1: return StyleW1.env()
		2: return StyleW2.env()
	return StyleW3.env()

static func table(world: int) -> Dictionary:
	match world:
		1: return StyleW1.table()
		2: return StyleW2.table()
	return StyleW3.table()

static func decor(world: int, q: Dictionary) -> Node3D:
	match world:
		1: return StyleW1.decor(q)
		2: return StyleW2.decor(q)
	return StyleW3.decor(q)
