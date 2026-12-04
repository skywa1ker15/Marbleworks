extends Node
## Owns the active screen. Screens are built in code by scripts/ui/*; main.gd hosts them.

signal screen_changed(name: String)

const MUSIC_BY_SCREEN := {"menu": "menu", "worlds": "menu", "levels": "menu", "collection": "menu", "stats": "menu", "settings": "menu"}

var current_level_id: int = 0
var current_world: int = 1
var host: Variant = null           # main.gd root (set by main)
var current_screen_name: String = ""
var _music: String = "<none>"

func _ready() -> void:
	SaveData.settings_changed.connect(_on_setting)
	Quality.apply(int(SaveData.get_setting("graphics_quality")))
	AudioMgr.apply_settings()

func _on_setting(key: String) -> void:
	match key:
		"graphics_quality":
			Quality.apply(int(SaveData.get_setting("graphics_quality")))
		"music_volume", "sfx_volume", "muted":
			AudioMgr.apply_settings()

func _music_for(track: String) -> void:
	if track != _music:
		_music = track
		AudioMgr.play_music(StringName(track))

func _show(screen: Control, screen_name: String, track: String) -> void:
	if host == null:
		screen.queue_free()
		return
	if not host.change_screen(screen, screen_name):
		return
	current_screen_name = screen_name
	_music_for(track)
	screen_changed.emit(screen_name)

func go_menu() -> void:
	_show(MainMenuScreen.new(), "menu", "menu")

func go_world_select() -> void:
	_show(WorldSelectScreen.new(), "worlds", "menu")

func go_level_select(world: int) -> void:
	current_world = clampi(world, 1, SaveData.WORLD_COUNT)
	_show(LevelSelectScreen.new(current_world), "levels", "menu")

func go_collection() -> void:
	_show(CollectionScreen.new(), "collection", "menu")

func go_stats() -> void:
	_show(StatsScreen.new(), "stats", "menu")

func go_settings() -> void:
	_show(SettingsScreen.new(), "settings", "menu")

func start_level(id: int) -> void:
	id = clampi(id, 1, SaveData.LEVEL_COUNT)
	if not SaveData.is_level_unlocked(id):
		return
	current_level_id = id
	current_world = LevelCatalog.world_of(id)
	_show(GameScreen.new(id), "game", "world%d" % current_world)

func next_level() -> void:
	if current_level_id >= SaveData.LEVEL_COUNT:
		go_level_select(current_world)
	else:
		start_level(current_level_id + 1)

func restart_level() -> void:
	if host and host.current_screen is GameScreen:
		(host.current_screen as GameScreen).restart()
	else:
		start_level(current_level_id)

func quit_to_menu() -> void:
	go_level_select(current_world if current_level_id > 0 else 1)

## Android Back / Escape.
func handle_back() -> void:
	if host == null or host.current_screen == null:
		return
	var s: Control = host.current_screen
	if s.has_method("handle_back") and bool(s.call("handle_back")):
		return
	if current_screen_name != "menu":
		go_menu()
