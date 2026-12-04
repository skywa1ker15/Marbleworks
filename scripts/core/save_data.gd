extends Node
## Persistent progress / settings / stats. JSON at user://marbleworks_save.json,
## atomic write (temp file + rename), corrupt or missing file -> defaults, versioned.
##
## completion_percent() formula: each of the 30 levels contributes up to 1.0:
##   0.40 if completed + 0.40 * (best_stars / 3) + 0.20 * (best_gems / gems_total, or 1 if the level has no gems)
## and completion % = sum / 30 * 100.
## Star flags from the runtime are [completed, efficient(par moves), challenge]; stars = number of true flags
## (the first is always forced true on a recorded completion).

signal changed()
signal settings_changed(key: String)

const LEVELS_PER_WORLD := 10
const WORLD_COUNT := 3
const LEVEL_COUNT := 30
const SAVE_VERSION := 1
const DEFAULT_SETTINGS := {
	"music_volume": 0.7, "sfx_volume": 0.9, "muted": false, "camera_sensitivity": 1.0,
	"graphics_quality": 1, "haptics": true, "show_hints_indicators": true,
}
const STAT_KEYS := ["playtime", "marbles_released", "levels_completed", "restarts", "hints_used", "gems_total", "distance", "taps"]

var save_path: String = "user://marbleworks_save.json"
var _levels: Dictionary = {}      # "id" -> best record
var _stats: Dictionary = {}
var _settings: Dictionary = {}
var _selected: Dictionary = {}
var _unlocked: Dictionary = {}    # kind -> Array[String]
var _dirty := false
var _urgent := false
var _timer := 0.0

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	load_data()
	set_process(true)

func _process(delta: float) -> void:
	_stats["playtime"] = float(_stats.get("playtime", 0.0)) + delta
	_dirty = true
	if _dirty:
		_timer += delta
		if _timer >= (0.6 if _urgent else 20.0):
			flush()

func _notification(what: int) -> void:
	if what == NOTIFICATION_APPLICATION_PAUSED or what == NOTIFICATION_WM_CLOSE_REQUEST or what == NOTIFICATION_APPLICATION_FOCUS_OUT:
		flush()

# ---------------------------------------------------------------- load / save
func _defaults() -> void:
	_levels = {}
	_stats = {}
	for k in STAT_KEYS:
		_stats[k] = 0.0
	_settings = DEFAULT_SETTINGS.duplicate()
	_selected = {}
	_unlocked = {}
	for kind in Cosmetics.kinds():
		_selected[kind] = Cosmetics.default_id(kind)
		_unlocked[kind] = []

func load_data() -> void:
	_defaults()
	var first_launch := true
	if FileAccess.file_exists(save_path):
		var f := FileAccess.open(save_path, FileAccess.READ)
		if f != null:
			var parsed: Variant = JSON.parse_string(f.get_as_text())
			f.close()
			if parsed is Dictionary:
				_ingest(parsed)
				first_launch = not (parsed.get("settings", {}) is Dictionary and (parsed["settings"] as Dictionary).has("graphics_quality"))
			else:
				push_warning("SaveData: corrupt save file, using defaults")
	if first_launch:
		_settings["graphics_quality"] = Quality.detect()
		_mark_dirty(true)
	_refresh_unlocks()

func _ingest(d: Dictionary) -> void:
	var lv: Variant = d.get("levels", {})
	if lv is Dictionary:
		for k in lv:
			var id := int(str(k))
			var r: Variant = lv[k]
			if id >= 1 and id <= LEVEL_COUNT and r is Dictionary:
				var flags: Array = []
				var rf: Variant = r.get("star_flags", [])
				for i in 3:
					flags.append(bool(rf[i]) if rf is Array and i < (rf as Array).size() else false)
				_levels[str(id)] = {
					"stars": clampi(int(r.get("stars", 0)), 0, 3), "moves": int(r.get("moves", 0)),
					"time": float(r.get("time", 0.0)), "gems": int(r.get("gems", 0)),
					"gems_total": int(r.get("gems_total", 0)), "star_flags": flags, "plays": int(r.get("plays", 1)),
				}
	var st: Variant = d.get("stats", {})
	if st is Dictionary:
		for k in st:
			if typeof(st[k]) == TYPE_FLOAT or typeof(st[k]) == TYPE_INT:
				_stats[str(k)] = float(st[k])
	var se: Variant = d.get("settings", {})
	if se is Dictionary:
		for k in DEFAULT_SETTINGS:
			if not se.has(k):
				continue
			var dv: Variant = DEFAULT_SETTINGS[k]
			var v: Variant = se[k]
			if typeof(dv) == TYPE_BOOL and typeof(v) == TYPE_BOOL:
				_settings[k] = v
			elif typeof(dv) == TYPE_FLOAT and (typeof(v) == TYPE_FLOAT or typeof(v) == TYPE_INT):
				_settings[k] = float(v)
			elif typeof(dv) == TYPE_INT and (typeof(v) == TYPE_FLOAT or typeof(v) == TYPE_INT):
				_settings[k] = int(v)
		_settings["music_volume"] = clampf(float(_settings["music_volume"]), 0.0, 1.0)
		_settings["sfx_volume"] = clampf(float(_settings["sfx_volume"]), 0.0, 1.0)
		_settings["camera_sensitivity"] = clampf(float(_settings["camera_sensitivity"]), 0.3, 3.0)
		_settings["graphics_quality"] = clampi(int(_settings["graphics_quality"]), 0, 2)
	var sl: Variant = d.get("selected", {})
	if sl is Dictionary:
		for kind in Cosmetics.kinds():
			if sl.has(kind) and not Cosmetics.get_item(kind, str(sl[kind])).is_empty():
				_selected[kind] = str(sl[kind])
	var ul: Variant = d.get("unlocked", {})
	if ul is Dictionary:
		for kind in Cosmetics.kinds():
			if ul.get(kind) is Array:
				for id in ul[kind]:
					if not Cosmetics.get_item(kind, str(id)).is_empty() and not (_unlocked[kind] as Array).has(str(id)):
						(_unlocked[kind] as Array).append(str(id))

func _to_dict() -> Dictionary:
	return {"version": SAVE_VERSION, "levels": _levels, "stats": _stats, "settings": _settings,
		"selected": _selected, "unlocked": _unlocked}

func _mark_dirty(urgent: bool) -> void:
	if not _dirty:
		_timer = 0.0
	_dirty = true
	_urgent = _urgent or urgent

func flush() -> void:
	_dirty = false
	_urgent = false
	_timer = 0.0
	var tmp := save_path + ".tmp"
	var f := FileAccess.open(tmp, FileAccess.WRITE)
	if f == null:
		push_warning("SaveData: cannot write %s" % tmp)
		return
	f.store_string(JSON.stringify(_to_dict()))
	f.close()
	if FileAccess.file_exists(save_path):
		DirAccess.remove_absolute(ProjectSettings.globalize_path(save_path))
	var err := DirAccess.rename_absolute(ProjectSettings.globalize_path(tmp), ProjectSettings.globalize_path(save_path))
	if err != OK:
		push_warning("SaveData: rename failed (%d)" % err)

# ---------------------------------------------------------------- progress queries
func level_best(level_id: int) -> Dictionary:
	return (_levels[str(level_id)] as Dictionary).duplicate(true) if _levels.has(str(level_id)) else {}

func level_stars(level_id: int) -> int:
	return int((_levels[str(level_id)] as Dictionary)["stars"]) if _levels.has(str(level_id)) else 0

func is_level_completed(id: int) -> bool:
	return _levels.has(str(id))

func is_level_unlocked(id: int) -> bool:
	return id == 1 or (id > 1 and id <= LEVEL_COUNT and is_level_completed(id - 1))

func is_world_unlocked(w: int) -> bool:
	return is_level_unlocked((w - 1) * LEVELS_PER_WORLD + 1)

func world_stars(w: int) -> int:
	var s := 0
	for i in LEVELS_PER_WORLD:
		s += level_stars((w - 1) * LEVELS_PER_WORLD + i + 1)
	return s

func world_completed_count(w: int) -> int:
	var c := 0
	for i in LEVELS_PER_WORLD:
		if is_level_completed((w - 1) * LEVELS_PER_WORLD + i + 1):
			c += 1
	return c

func total_stars() -> int:
	var s := 0
	for k in _levels:
		s += int((_levels[k] as Dictionary)["stars"])
	return s

func completed_count() -> int:
	return _levels.size()

func total_gems() -> int:
	var g := 0
	for k in _levels:
		g += int((_levels[k] as Dictionary)["gems"])
	return g

## First level (1..30) that is unlocked but not completed; LEVEL_COUNT when everything is done.
func first_incomplete_level() -> int:
	for i in range(1, LEVEL_COUNT + 1):
		if not is_level_completed(i):
			return i
	return LEVEL_COUNT

func completion_percent() -> float:
	var sum := 0.0
	for k in _levels:
		var r: Dictionary = _levels[k]
		var gt := int(r["gems_total"])
		var gem_part := 1.0 if gt <= 0 else clampf(float(r["gems"]) / float(gt), 0.0, 1.0)
		sum += 0.4 + 0.4 * float(r["stars"]) / 3.0 + 0.2 * gem_part
	return clampf(sum / float(LEVEL_COUNT) * 100.0, 0.0, 100.0)

# ---------------------------------------------------------------- recording
func record_result(level_id: int, result: Dictionary) -> Dictionary:
	var flags: Array = [true, false, false]
	var rf: Variant = result.get("star_flags", [])
	if rf is Array:
		for i in range(1, 3):
			flags[i] = bool((rf as Array)[i]) if i < (rf as Array).size() else false
	var stars := 0
	for b in flags:
		if b:
			stars += 1
	var key := str(level_id)
	var prev: Dictionary = _levels.get(key, {})
	var prev_stars := int(prev.get("stars", 0))
	var moves := int(result.get("moves", 0))
	var time := float(result.get("time", 0.0))
	var gems := int(result.get("gems", 0))
	var new_best := prev.is_empty() or stars > prev_stars or moves < int(prev.get("moves", 1 << 30))
	var rec: Dictionary
	if prev.is_empty():
		rec = {"stars": stars, "moves": moves, "time": time, "gems": gems, "gems_total": int(result.get("gems_total", 0)),
			"star_flags": flags, "plays": 1}
		_stats["levels_completed"] = float(_stats.get("levels_completed", 0.0)) + 1.0
	else:
		rec = prev
		rec["stars"] = maxi(prev_stars, stars)
		rec["moves"] = mini(int(prev["moves"]), moves) if int(prev["moves"]) > 0 else moves
		rec["time"] = minf(float(prev["time"]), time) if float(prev["time"]) > 0.0 else time
		rec["gems"] = maxi(int(prev["gems"]), gems)
		rec["gems_total"] = maxi(int(prev["gems_total"]), int(result.get("gems_total", 0)))
		var of: Array = prev["star_flags"]
		for i in 3:
			of[i] = bool(of[i]) or bool(flags[i])
		rec["plays"] = int(prev["plays"]) + 1
	_levels[key] = rec
	_stats["gems_total"] = float(total_gems())
	var unlocked := _refresh_unlocks()
	_mark_dirty(true)
	changed.emit()
	return {"stars": stars, "previous_stars": prev_stars, "new_best": new_best, "newly_unlocked": unlocked}

func _unlock_met(u: Dictionary) -> bool:
	var n := int(u.get("n", 0))
	match String(u.get("type", "start")):
		"stars": return total_stars() >= n
		"levels": return completed_count() >= n
		"gems": return total_gems() >= n
		"world": return world_completed_count(n) >= LEVELS_PER_WORLD
	return true

func _refresh_unlocks() -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	for kind in Cosmetics.kinds():
		for it in Cosmetics.list(kind):
			var id := String(it["id"])
			if not (_unlocked[kind] as Array).has(id) and _unlock_met(it["unlock"]):
				(_unlocked[kind] as Array).append(id)
				if String(it["unlock"]["type"]) != "start":
					out.append({"kind": kind, "id": id, "name": String(it["name"])})
	return out

# ---------------------------------------------------------------- stats / settings / cosmetics
func add_stat(key: String, amount: float = 1.0) -> void:
	_stats[key] = float(_stats.get(key, 0.0)) + amount
	_mark_dirty(false)

func get_stat(key: String) -> float:
	return float(_stats.get(key, 0.0))

func get_setting(key: String) -> Variant:
	return _settings.get(key, DEFAULT_SETTINGS.get(key))

func set_setting(key: String, v: Variant) -> void:
	if DEFAULT_SETTINGS.has(key) and typeof(DEFAULT_SETTINGS[key]) == TYPE_FLOAT:
		v = float(v)
	_settings[key] = v
	_mark_dirty(true)
	settings_changed.emit(key)

func selected(kind: String) -> String:
	return String(_selected.get(kind, Cosmetics.default_id(kind)))

func select(kind: String, id: String) -> void:
	if is_cosmetic_unlocked(kind, id):
		_selected[kind] = id
		_mark_dirty(true)
		changed.emit()

func is_cosmetic_unlocked(kind: String, id: String) -> bool:
	return _unlocked.has(kind) and (_unlocked[kind] as Array).has(id)

func reset_progress() -> void:
	var keep := _settings.duplicate()
	_defaults()
	_settings = keep
	_refresh_unlocks()
	flush()
	changed.emit()
