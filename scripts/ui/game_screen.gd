class_name GameScreen
extends Control
## Hosts the 3D LevelRuntime plus HUD and the pause / fail / completion overlays.

var level_id: int = 1
var rt: LevelRuntime
var hud: HUD
var _overlay: Control = null
var _finished: bool = false

func _init(id: int = 1) -> void:
	level_id = id
	set_anchors_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_IGNORE

func _ready() -> void:
	rt = LevelRuntime.new()
	add_child(rt)
	rt.load_level(LevelCatalog.get_level(level_id))
	var touch := Control.new()
	touch.name = "TouchLayer"
	touch.set_anchors_preset(Control.PRESET_FULL_RECT)
	touch.mouse_filter = Control.MOUSE_FILTER_STOP
	add_child(touch)
	if rt.has_method("handle_gui_input"):
		touch.gui_input.connect(Callable(rt, "handle_gui_input"))
	hud = HUD.new()
	add_child(hud)
	hud.insets_changed.connect(func(t: float, b: float):
		if rt.has_method("set_ui_insets"):
			rt.call("set_ui_insets", t, b))
	if rt.has_signal("toast"):
		rt.connect("toast", func(text: String): hud.toast("", text, 3.0))
	hud.bind(rt)
	hud.pause_requested.connect(pause)
	hud.restart_requested.connect(func():
		SaveData.add_stat("restarts")
		restart())
	hud.release_requested.connect(func():
		SaveData.add_stat("marbles_released")
		rt.release_marble())
	hud.hint_requested.connect(func(): rt.request_hint())
	hud.camera_requested.connect(func(): rt.reset_camera())
	rt.hint_shown.connect(func(_i: int, _t: int, _s: String): SaveData.add_stat("hints_used"))
	rt.completed.connect(_on_completed)
	rt.failed.connect(_on_failed)
	AudioMgr.sfx(&"level_start")

func _notification(what: int) -> void:
	if (what == NOTIFICATION_APPLICATION_FOCUS_OUT or what == NOTIFICATION_APPLICATION_PAUSED) and _overlay == null and not _finished:
		if rt and (rt.state == LevelRuntime.State.RUNNING or rt.state == LevelRuntime.State.READY):
			pause()

func _set_overlay(o: Control) -> void:
	if _overlay and is_instance_valid(_overlay):
		_overlay.queue_free()
	_overlay = o
	if o:
		add_child(o)

func pause() -> void:
	if _overlay != null or _finished:
		return
	if rt.state == LevelRuntime.State.INTRO:
		return
	rt.set_paused(true)
	var pm := PauseMenu.new()
	pm.resume_requested.connect(resume)
	pm.restart_requested.connect(func():
		SaveData.add_stat("restarts")
		restart())
	pm.quit_requested.connect(Game.quit_to_menu)
	_set_overlay(pm)

func resume() -> void:
	if _overlay is PauseMenu:
		_set_overlay(null)
		AudioMgr.sfx(&"ui_close")
		rt.set_paused(false)

func restart() -> void:
	_set_overlay(null)
	_finished = false
	AudioMgr.set_ducking(false)
	rt.restart()

func handle_back() -> bool:
	if _overlay is PauseMenu:
		resume()
	elif _overlay != null:
		Game.quit_to_menu()
	else:
		pause()
	return true

func _on_completed(result: Dictionary) -> void:
	if _finished:
		return
	_finished = true
	var rec := SaveData.record_result(level_id, result)
	await get_tree().create_timer(0.9).timeout
	if not is_inside_tree():
		return
	AudioMgr.set_ducking(true)
	var cp := CompletePanel.new(rt.def, result, rec, level_id < SaveData.LEVEL_COUNT)
	cp.next_requested.connect(func():
		AudioMgr.set_ducking(false)
		Game.next_level())
	cp.replay_requested.connect(restart)
	cp.map_requested.connect(func():
		AudioMgr.set_ducking(false)
		Game.quit_to_menu())
	_set_overlay(cp)

func _on_failed(reason: String) -> void:
	if _finished:
		return
	_finished = true
	await get_tree().create_timer(0.7).timeout
	if not is_inside_tree():
		return
	var fp := FailPanel.new(reason)
	fp.retry_requested.connect(restart)
	fp.map_requested.connect(Game.quit_to_menu)
	_set_overlay(fp)

func _exit_tree() -> void:
	AudioMgr.set_ducking(false)
