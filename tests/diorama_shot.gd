extends SceneTree
func _init() -> void:
	_go.call_deferred()
func _go() -> void:
	var out: String = OS.get_cmdline_user_args()[0]
	var hb := HBoxContainer.new()
	hb.set_anchors_preset(Control.PRESET_FULL_RECT)
	root.add_child(hb)
	for w in [1, 2, 3]:
		var h := Control.new()
		h.custom_minimum_size = Vector2(300, 300)
		h.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		hb.add_child(h)
		var pv := WorldPreview.new()
		pv.set_anchors_preset(Control.PRESET_FULL_RECT)
		h.add_child(pv)
		pv.setup(w)
	for i in 40:
		await process_frame
	root.get_texture().get_image().save_png(out)
	quit()
