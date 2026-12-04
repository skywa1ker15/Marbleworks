class_name PauseMenu
extends Control
## Pause overlay: Resume / Restart / Settings / Quit to map.

signal resume_requested()
signal restart_requested()
signal quit_requested()

var _panel: UIPanel
var _body: VBoxContainer
var _title: Label

func _init() -> void:
	set_anchors_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_STOP
	z_index = 40

func _ready() -> void:
	var dim := ColorRect.new()
	dim.color = Color(0.12, 0.08, 0.04, 0.5)
	dim.set_anchors_preset(Control.PRESET_FULL_RECT)
	dim.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(dim)
	var center := CenterContainer.new()
	center.set_anchors_preset(Control.PRESET_FULL_RECT)
	center.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(center)
	_panel = UIPanel.new("paper", 40, 48)
	_panel.custom_minimum_size = Vector2(minf(get_viewport_rect().size.x - 100.0, 860.0), 0)
	center.add_child(_panel)
	_body = VBoxContainer.new()
	_body.add_theme_constant_override("separation", 22)
	_panel.add_child(_body)
	_main_view()
	AudioMgr.sfx(&"ui_open")
	await get_tree().process_frame
	UITheme.pop_in(_panel, 0.0, 0.3)

func _clear() -> void:
	for c in _body.get_children():
		c.queue_free()

func _main_view() -> void:
	_clear()
	_body.add_child(UITheme.label("PAUSED", 76, Palette.INK, true, HORIZONTAL_ALIGNMENT_CENTER))
	_body.add_child(UITheme.spacer(4))
	var resume := UIButton.new("RESUME", "turq", 54, "play", Vector2(0, 124))
	resume.pressed.connect(func(): resume_requested.emit())
	_body.add_child(resume)
	var rs := UIButton.new("RESTART", "wood", 48, "restart", Vector2(0, 112))
	rs.pressed.connect(func(): restart_requested.emit())
	_body.add_child(rs)
	var se := UIButton.new("SETTINGS", "cream", 48, "gear", Vector2(0, 112))
	se.pressed.connect(_settings_view)
	_body.add_child(se)
	var q := UIButton.new("QUIT TO MAP", "cream", 48, "home", Vector2(0, 112))
	q.pressed.connect(func(): quit_requested.emit())
	_body.add_child(q)

func _settings_view() -> void:
	_clear()
	var h := HBoxContainer.new()
	h.add_theme_constant_override("separation", 14)
	var back := UIButton.round_icon("back", "cream", 96.0)
	back.click_sfx = &"ui_back"
	back.pressed.connect(_main_view)
	h.add_child(back)
	var t := UITheme.label("SETTINGS", 56, Palette.INK, true, HORIZONTAL_ALIGNMENT_CENTER)
	t.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	h.add_child(t)
	h.add_child(UITheme.spacer(0, 96))
	_body.add_child(h)
	var sc := ScrollContainer.new()
	sc.custom_minimum_size.y = minf(get_viewport_rect().size.y * 0.6, 1100.0)
	sc.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	_body.add_child(sc)
	sc.add_child(SettingsPanel.new())

func handle_back() -> bool:
	resume_requested.emit()
	return true
