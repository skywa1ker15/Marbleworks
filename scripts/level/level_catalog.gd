class_name LevelCatalog
## Central access to all 30 level definitions (data lives in scripts/levels/world*.gd).

static var _cache: Array[Dictionary] = []

static func _ensure() -> void:
	if not _cache.is_empty():
		return
	_cache.append_array(World1Levels.levels())
	_cache.append_array(World2Levels.levels())
	_cache.append_array(World3Levels.levels())
	_cache.sort_custom(func(a, b): return int(a["id"]) < int(b["id"]))

static func count() -> int:
	_ensure()
	return _cache.size()

static func get_level(id: int) -> Dictionary:
	_ensure()
	for d in _cache:
		if int(d["id"]) == id:
			return d
	return {}

static func world_of(id: int) -> int:
	return (id - 1) / 10 + 1

static func world_levels(w: int) -> Array[Dictionary]:
	_ensure()
	var r: Array[Dictionary] = []
	for d in _cache:
		if int(d["world"]) == w:
			r.append(d)
	return r

static func world_name(w: int) -> String:
	match w:
		1: return "Wooden Wonders"
		2: return "Sweet Factory"
		_: return "The Clockwork Lab"

static func world_blurb(w: int) -> String:
	match w:
		1: return "Warm wooden machines that teach the basics."
		2: return "A pastel factory of conveyors, tubes and timers."
		_: return "Brass, glass and gears: the ultimate puzzles."
