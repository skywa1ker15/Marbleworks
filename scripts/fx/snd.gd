class_name Snd
## Tolerant wrapper around the AudioMgr autoload (works headless / when audio is missing).

static func _mgr() -> Node:
	var ml := Engine.get_main_loop()
	if ml is SceneTree:
		return (ml as SceneTree).root.get_node_or_null("AudioMgr")
	return null

static func sfx(name: StringName, vol: float = 1.0, pitch: float = 1.0) -> void:
	var m := _mgr()
	if m and m.has_method("sfx"):
		m.sfx(name, vol, pitch)

static func loop_start(key: StringName, name: StringName, vol: float = 1.0, pitch: float = 1.0) -> void:
	var m := _mgr()
	if m and m.has_method("loop_start"):
		m.loop_start(key, name, vol, pitch)

static func loop_set(key: StringName, vol: float, pitch: float = 1.0) -> void:
	var m := _mgr()
	if m and m.has_method("loop_set"):
		m.loop_set(key, vol, pitch)

static func loop_stop(key: StringName) -> void:
	var m := _mgr()
	if m and m.has_method("loop_stop"):
		m.loop_stop(key)

static func set_rolling(speed: float, surface: StringName, on_ground: bool) -> void:
	var m := _mgr()
	if m and m.has_method("set_rolling"):
		m.set_rolling(speed, surface, on_ground)

static func impact(surface: StringName, strength: float) -> void:
	var m := _mgr()
	if m and m.has_method("impact"):
		m.impact(surface, strength)

static func haptic(kind: String = "tap") -> void:
	var ml := Engine.get_main_loop()
	if not (ml is SceneTree):
		return
	var sd := (ml as SceneTree).root.get_node_or_null("SaveData")
	if sd and sd.has_method("get_setting") and not sd.get_setting("haptics"):
		return
	match kind:
		"tap": Input.vibrate_handheld(18)
		"bump": Input.vibrate_handheld(10)
		"success": Input.vibrate_handheld(60)
		"fail": Input.vibrate_handheld(90)
