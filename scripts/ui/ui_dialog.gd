class_name UIDialog
extends Control
## Modal dialog: dim background + centred paper panel + buttons. Use UIDialog.open(parent, ...).

signal closed()

## buttons: Array of {text, variant, cb:Callable} ; every button closes the dialog after its callback.
static func open(parent: Node, title: String, message: String, buttons: Array, accent: Color = Palette.TURQUOISE) -> UIDialog:
	var d := UIDialog.new()
	parent.add_child(d)
	d.build(title, message, buttons, accent)
	return d

func _init() -> void:
	set_anchors_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_STOP
	z_index = 50

func build(title: String, message: String, buttons: Array, accent: Color) -> void:
	var dim := ColorRect.new()
	dim.color = Color(0.1, 0.06, 0.03, 0.55)
	dim.set_anchors_preset(Control.PRESET_FULL_RECT)
	dim.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(dim)
	var center := CenterContainer.new()
	center.set_anchors_preset(Control.PRESET_FULL_RECT)
	center.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(center)
	var panel := UIPanel.new("paper", 44)
	var vw := get_viewport_rect().size.x
	panel.custom_minimum_size = Vector2(minf(vw - 90.0, 900.0), 0)
	center.add_child(panel)
	var vb := VBoxContainer.new()
	vb.add_theme_constant_override("separation", 26)
	panel.add_child(vb)
	var t := UITheme.label(title, 62, accent.darkened(0.25), true, HORIZONTAL_ALIGNMENT_CENTER)
	vb.add_child(t)
	var m := UITheme.label(message, 34, Palette.INK_SOFT, false, HORIZONTAL_ALIGNMENT_CENTER)
	m.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	m.custom_minimum_size.x = 600
	vb.add_child(m)
	vb.add_child(UITheme.spacer(6))
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 22)
	vb.add_child(row)
	for b in buttons:
		var ub := UIButton.new(String(b["text"]), String(b.get("variant", "cream")), 42, "", Vector2(0, 112))
		ub.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		var cb: Callable = b.get("cb", Callable())
		ub.pressed.connect(func():
			if cb.is_valid():
				cb.call()
			close())
		row.add_child(ub)
	AudioMgr.sfx(&"ui_open")
	await get_tree().process_frame
	UITheme.pop_in(panel, 0.0, 0.32)
	var tw := create_tween()
	dim.modulate.a = 0.0
	tw.tween_property(dim, "modulate:a", 1.0, 0.2)

func close() -> void:
	AudioMgr.sfx(&"ui_close")
	closed.emit()
	queue_free()
