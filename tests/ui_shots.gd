extends Node
## Boots every UI screen and saves PNG screenshots. Usage (see tools/ui_shots.sh):
##   godot --path . --rendering-driver vulkan --resolution 1080x1920 res://tests/ui_shots.tscn -- --shots out_dir [--notch]

var _dir := "user://shots"
var _tag := ""
var _main: Control

func _ready() -> void:
	var args := OS.get_cmdline_user_args()
	var i := args.find("--shots")
	if i >= 0 and i + 1 < args.size():
		_dir = args[i + 1]
	if args.has("--notch"):
		UITheme.safe_override = Vector4(0, 90, 0, 40)
	DirAccess.make_dir_recursive_absolute(_dir)
	var win := DisplayServer.window_get_size()
	_tag = "%dx%d" % [win.x, win.y]
	_run.call_deferred()

func _wait(t: float) -> void:
	await get_tree().create_timer(t).timeout

func _shot(name: String) -> void:
	await _wait(0.15)
	var img := get_tree().root.get_texture().get_image()
	img.save_png("%s/%s_%s.png" % [_dir, name, _tag])

func _seed() -> void:
	var sd: Node = get_tree().root.get_node("SaveData")
	sd.save_path = "user://ui_shots_save.json"
	sd.reset_progress()
	for id in range(1, 15):
		var flags := [true, id % 2 == 0, id % 3 == 0]
		sd.record_result(id, {"moves": 2 + id % 4, "time": 10.0 + id * 3.7, "gems": 1 + id % 3, "gems_total": 3, "star_flags": flags, "hints_used": 0})

func _run() -> void:
	_seed()
	var scene: PackedScene = load("res://scenes/main.tscn")
	_main = scene.instantiate()
	add_child(_main)
	var game: Node = get_tree().root.get_node("Game")
	await _wait(1.6)
	await _shot("01_menu")
	game.go_world_select()
	await _wait(1.4)
	await _shot("02_worlds")
	game.go_level_select(1)
	await _wait(1.6)
	await _shot("03_levels_w1")
	game.go_level_select(2)
	await _wait(1.4)
	await _shot("04_levels_w2")
	game.go_collection()
	await _wait(1.4)
	await _shot("05_collection_skins")
	var cs: Control = _main.current_screen
	cs._tabs.index = 1
	cs._tabs.selected.emit(1)
	await _wait(0.5)
	await _shot("06_collection_trails")
	cs._tabs.index = 2
	cs._tabs.selected.emit(2)
	await _wait(0.5)
	await _shot("07_collection_themes")
	game.go_stats()
	await _wait(1.4)
	await _shot("08_stats")
	game.go_settings()
	await _wait(1.4)
	await _shot("09_settings")
	var dlg := UIDialog.open(_main, "Reset progress?", "All levels, stars and unlocked cosmetics will be erased. Your settings are kept.", [{"text": "KEEP", "variant": "cream"}, {"text": "CONTINUE", "variant": "danger"}], Palette.ROSE_DEEP)
	await _wait(0.8)
	await _shot("10_dialog")
	dlg.queue_free()
	game.go_menu()
	await _wait(1.4)
	game.start_level(15)
	await _wait(1.8)
	await _shot("11_game_hud")
	var gs: GameScreen = _main.current_screen
	gs.rt.request_hint()
	await _wait(0.8)
	await _shot("12_game_hint")
	gs.pause()
	await _wait(0.8)
	await _shot("13_pause")
	gs.resume()
	gs.rt.failed.emit("fell")
	await _wait(1.8)
	await _shot("14_fail")
	gs.restart()
	await _wait(0.5)
	gs.rt.release_marble()
	await _wait(4.2)
	await _shot("15_complete_a")
	await _wait(2.5)
	await _shot("16_complete_b")
	get_tree().quit()
