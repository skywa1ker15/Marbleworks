class_name SettingsPanel
extends VBoxContainer
## Settings rows (used by the Settings screen and the in-game pause sheet).

func _init() -> void:
	add_theme_constant_override("separation", 18)
	size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_build()

func _card() -> VBoxContainer:
	var p := UIPanel.new("paper", 24, 36)
	p.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 6)
	p.add_child(v)
	add_child(p)
	return v

func _head(icon: String, text: String, right: Control = null) -> HBoxContainer:
	var h := HBoxContainer.new()
	h.add_theme_constant_override("separation", 18)
	var ic := UIIcon.new(icon, 60, Palette.TURQUOISE_DEEP)
	ic.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	h.add_child(ic)
	var l := UITheme.label(text, 40, Palette.INK, true)
	l.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	h.add_child(l)
	if right:
		right.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		h.add_child(right)
	return h

func _slider_row(icon: String, text: String, key: String, lo: float, hi: float, fmt: Callable, on_end: Callable = Callable()) -> void:
	var v := _card()
	var val := UITheme.label(fmt.call(SaveData.get_setting(key)), 36, Palette.INK_SOFT, true, HORIZONTAL_ALIGNMENT_RIGHT)
	val.custom_minimum_size.x = 110
	v.add_child(_head(icon, text, val))
	var s := UISlider.new(float(SaveData.get_setting(key)), lo, hi)
	s.value_changed.connect(func(x: float):
		SaveData.set_setting(key, x)
		val.text = fmt.call(x))
	if on_end.is_valid():
		s.drag_ended.connect(on_end)
	v.add_child(s)

func _toggle_row(icon: String, text: String, key: String, invert: bool = false) -> void:
	var v := _card()
	var t := UIToggle.new(bool(SaveData.get_setting(key)) != invert)
	t.toggled.connect(func(on: bool): SaveData.set_setting(key, (not on) if invert else on))
	var h := _head(icon, text, t)
	v.add_child(h)

func _build() -> void:
	var pct := func(x: float) -> String: return "%d%%" % int(round(x * 100.0))
	_slider_row("music", "Music", "music_volume", 0.0, 1.0, pct)
	_slider_row("sound", "Sound effects", "sfx_volume", 0.0, 1.0, pct, func(): AudioMgr.sfx(&"ui_click"))
	_toggle_row("sound", "Mute all", "muted")
	_slider_row("camera", "Camera sensitivity", "camera_sensitivity", 0.4, 2.0, func(x: float) -> String: return "%.1fx" % x)
	var g := _card()
	g.add_child(_head("gear", "Graphics quality"))
	var seg := UISegmented.new(["Low", "Medium", "High"] as Array[String], int(SaveData.get_setting("graphics_quality")), 38)
	seg.selected.connect(func(i: int): SaveData.set_setting("graphics_quality", i))
	g.add_child(seg)
	_toggle_row("vibrate", "Haptics", "haptics")
	var r := UIButton.new("RESET PROGRESS", "danger", 40, "", Vector2(0, 108))
	r.pressed.connect(_reset_step1)
	add_child(r)
	var cr := UITheme.label("MARBLEWORKS  ·  made with Godot Engine\nFonts: Fredoka & Nunito (SIL Open Font License)", 26, Palette.INK_SOFT, false, HORIZONTAL_ALIGNMENT_CENTER)
	add_child(cr)

func _reset_step1() -> void:
	UIDialog.open(Game.host, "Reset progress?", "All levels, stars and unlocked cosmetics will be erased. Your settings are kept.", [
		{"text": "KEEP", "variant": "cream"},
		{"text": "CONTINUE", "variant": "danger", "cb": func(): _reset_step2.call_deferred()},
	], Palette.ROSE_DEEP)

func _reset_step2() -> void:
	UIDialog.open(Game.host, "Really erase?", "This cannot be undone. Everything you have earned will be gone.", [
		{"text": "CANCEL", "variant": "cream"},
		{"text": "ERASE", "variant": "danger", "cb": func():
			SaveData.reset_progress()
			Game.go_menu()},
	], Palette.ROSE_DEEP)
