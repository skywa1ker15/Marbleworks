extends Node
## Headless SaveData tests. Run: godot --headless --path . res://tests/test_save.tscn
var _fails := 0
var _checks := 0

func _ok(c: bool, msg: String) -> void:
	_checks += 1
	if not c:
		_fails += 1
		print("FAIL: ", msg)

func _new(path: String) -> Node:
	var sd: Node = load("res://scripts/core/save_data.gd").new()
	sd.save_path = path
	sd.load_data()
	return sd

func _res(moves := 3, flags := [true, false, false], gems := 1) -> Dictionary:
	return {"moves": moves, "time": 12.0, "gems": gems, "gems_total": 3, "star_flags": flags, "hints_used": 0}

func _ready() -> void:
	var p := "user://test_save_tmp.json"
	for f in [p, p + ".tmp"]:
		if FileAccess.file_exists(f):
			DirAccess.remove_absolute(ProjectSettings.globalize_path(f))
	var sd := _new(p)
	_ok(sd.is_level_unlocked(1) and not sd.is_level_unlocked(2), "only level 1 unlocked at start")
	_ok(sd.is_world_unlocked(1) and not sd.is_world_unlocked(2), "world gating")
	_ok(sd.level_best(1).is_empty(), "no best initially")
	var r: Dictionary = sd.record_result(1, _res(3, [true, true, false], 2))
	_ok(r["stars"] == 2 and r["previous_stars"] == 0 and r["new_best"], "first result stars/new_best")
	_ok(sd.is_level_unlocked(2) and sd.level_stars(1) == 2, "level 2 unlocked after 1")
	var r2: Dictionary = sd.record_result(1, _res(5, [true, false, false], 1))
	_ok(not r2["new_best"] and sd.level_stars(1) == 2, "worse result keeps best")
	_ok(sd.level_best(1)["moves"] == 3 and sd.level_best(1)["gems"] == 2 and sd.level_best(1)["plays"] == 2, "best merge")
	var r3: Dictionary = sd.record_result(1, _res(2, [true, true, true], 3))
	_ok(r3["stars"] == 3 and r3["new_best"] and sd.level_stars(1) == 3, "improvement")
	for id in range(2, 11):
		sd.record_result(id, _res(2, [true, true, true], 3))
	_ok(sd.is_world_unlocked(2) and not sd.is_world_unlocked(3), "world 2 unlocks after level 10")
	_ok(sd.world_stars(1) == 30 and sd.world_completed_count(1) == 10 and sd.total_stars() == 30, "world stats")
	_ok(is_equal_approx(sd.completion_percent(), 100.0 / 3.0), "completion percent for perfect world 1: %f" % sd.completion_percent())
	_ok(sd.is_cosmetic_unlocked("skin", "classic") and sd.is_cosmetic_unlocked("skin", "steel") and sd.is_cosmetic_unlocked("skin", "quartz"), "cosmetics unlocked by progress")
	_ok(not sd.is_cosmetic_unlocked("skin", "gold") and sd.is_cosmetic_unlocked("theme", "candy"), "locked / theme unlock")
	sd.select("skin", "gold")
	_ok(sd.selected("skin") == "classic", "cannot select locked")
	sd.select("skin", "steel")
	_ok(sd.selected("skin") == "steel", "select unlocked")
	# newly_unlocked reporting
	var sd2 := _new("user://test_save_tmp2.json")
	sd2.record_result(1, _res())
	sd2.record_result(2, _res())
	var rr: Dictionary = sd2.record_result(3, _res())
	var names: Array = []
	for u in rr["newly_unlocked"]:
		names.append(u["id"])
	_ok(names.has("steel") and names.has("comet") == false, "newly unlocked steel at 3 levels: %s" % str(names))
	# settings + stats
	sd.set_setting("music_volume", 0.25)
	sd.set_setting("haptics", false)
	sd.add_stat("restarts", 4)
	_ok(sd.get_setting("music_volume") == 0.25 and sd.get_stat("restarts") == 4.0, "settings/stat get")
	sd.flush()
	_ok(FileAccess.file_exists(p) and not FileAccess.file_exists(p + ".tmp"), "atomic write leaves no tmp")
	var sd3 := _new(p)
	_ok(sd3.level_stars(1) == 3 and sd3.is_level_unlocked(11), "round-trip progress")
	_ok(sd3.get_setting("music_volume") == 0.25 and sd3.get_setting("haptics") == false, "round-trip settings")
	_ok(sd3.selected("skin") == "steel" and sd3.get_stat("restarts") == 4.0, "round-trip selection/stats")
	_ok(sd3.is_cosmetic_unlocked("skin", "quartz"), "round-trip unlocks")
	# reset keeps settings
	sd3.reset_progress()
	_ok(sd3.total_stars() == 0 and not sd3.is_level_unlocked(2) and sd3.selected("skin") == "classic" and sd3.get_stat("restarts") == 0.0, "reset wipes progress")
	_ok(sd3.get_setting("music_volume") == 0.25, "reset keeps settings")
	_ok(not sd3.is_cosmetic_unlocked("skin", "steel"), "reset relocks cosmetics")
	# corrupt file
	var f := FileAccess.open(p, FileAccess.WRITE)
	f.store_string("{ not json ::: ")
	f.close()
	var sd4 := _new(p)
	_ok(sd4.total_stars() == 0 and sd4.get_setting("sfx_volume") == 0.9, "corrupt file -> defaults")
	f = FileAccess.open(p, FileAccess.WRITE)
	f.store_string('{"version":1,"levels":{"1":"bad","99":{"stars":3},"2":{"stars":9}},"settings":{"music_volume":"loud","graphics_quality":7}}')
	f.close()
	var sd5 := _new(p)
	_ok(sd5.get_setting("music_volume") == 0.7 and int(sd5.get_setting("graphics_quality")) == 2, "bad field types sanitised")
	_ok(sd5.level_stars(99) == 0 and sd5.level_stars(2) == 3, "bad level records handled")
	# catalog sanity
	_ok(Cosmetics.SKINS.size() >= 8 and Cosmetics.TRAILS.size() >= 5 and Cosmetics.THEMES.size() == 3, "catalog sizes")
	_ok(Cosmetics.requirement_text("skin", "steel") == "Complete 3 levels", "requirement text")
	_ok(Cosmetics.requirement_text("skin", "quartz").begins_with("Complete every level"), "world requirement text")
	for q in [0, 1, 2]:
		Quality.apply(q)
		_ok(Quality.get_params().has("decor_level") and Quality.current == q, "quality preset %d" % q)
	_ok(Quality.detect() in [0, 1, 2], "quality detect")
	for fp in [p, p + ".tmp", "user://test_save_tmp2.json", "user://test_save_tmp2.json.tmp"]:
		if FileAccess.file_exists(fp):
			DirAccess.remove_absolute(ProjectSettings.globalize_path(fp))
	for n in [sd, sd2, sd3, sd4, sd5]:
		n.free()
	print("test_save: %d checks, %d failures" % [_checks, _fails])
	get_tree().quit(1 if _fails > 0 else 0)
