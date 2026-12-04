class_name FailPanel
extends Control
## "Marble lost" overlay with Retry / Map.

signal retry_requested()
signal map_requested()

var reason: String = "fell"

func _init(r: String = "fell") -> void:
	reason = r
	set_anchors_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_STOP
	z_index = 40

func _ready() -> void:
	var dim := ColorRect.new()
	dim.color = Color(0.2, 0.08, 0.06, 0.38)
	dim.set_anchors_preset(Control.PRESET_FULL_RECT)
	dim.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(dim)
	var center := CenterContainer.new()
	center.set_anchors_preset(Control.PRESET_FULL_RECT)
	center.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(center)
	var p := UIPanel.new("paper", 40, 48)
	p.custom_minimum_size = Vector2(minf(get_viewport_rect().size.x - 100.0, 840.0), 0)
	center.add_child(p)
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 20)
	p.add_child(v)
	var msg := "The marble rolled off the machine." if reason == "fell" else "The marble got stuck."
	v.add_child(UITheme.label("OOPS!", 82, Palette.ROSE_DEEP, true, HORIZONTAL_ALIGNMENT_CENTER))
	var m := UITheme.label(msg, 36, Palette.INK_SOFT, false, HORIZONTAL_ALIGNMENT_CENTER)
	m.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	v.add_child(m)
	v.add_child(UITheme.spacer(8))
	var retry := UIButton.new("TRY AGAIN", "turq", 58, "restart", Vector2(0, 132))
	retry.pressed.connect(func(): retry_requested.emit())
	v.add_child(retry)
	var map := UIButton.new("MAP", "cream", 46, "home", Vector2(0, 108))
	map.pressed.connect(func(): map_requested.emit())
	v.add_child(map)
	AudioMgr.sfx(&"level_fail")
	await get_tree().process_frame
	UITheme.pop_in(p, 0.15, 0.35)
