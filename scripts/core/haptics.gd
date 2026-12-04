class_name Haptics
## Thin wrapper over Input.vibrate_handheld that honours the "haptics" setting.

static func _on() -> bool:
	return bool(SaveData.get_setting("haptics"))

static func tap() -> void:
	if _on():
		Input.vibrate_handheld(18, 0.5)

static func success() -> void:
	if _on():
		Input.vibrate_handheld(55, 0.9)
