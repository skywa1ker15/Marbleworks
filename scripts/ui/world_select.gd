class_name WorldSelectScreen
extends ScreenBase

func _init() -> void:
	super()
	screen_name = "worlds"

func handle_back() -> bool:
	Game.go_menu()
	return true

func build(col: Control) -> void:
	var vb := VBoxContainer.new()
	fill(vb)
	vb.add_theme_constant_override("separation", 22)
	col.add_child(vb)
	vb.add_child(header("WORLDS", Game.go_menu))
	var list := VBoxContainer.new()
	list.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	list.size_flags_vertical = Control.SIZE_EXPAND_FILL
	list.alignment = BoxContainer.ALIGNMENT_CENTER
	list.add_theme_constant_override("separation", 30)
	vb.add_child(scroll_of(list))
	for w in range(1, SaveData.WORLD_COUNT + 1):
		list.add_child(_card(w))

func _card(w: int) -> Control:
	var unlocked := SaveData.is_world_unlocked(w)
	var accent := Palette.world_accent(w)
	var panel := UIPanel.new("paper", 24, 44)
	panel.custom_minimum_size = Vector2(0, 470)
	panel.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	var hb := HBoxContainer.new()
	hb.add_theme_constant_override("separation", 28)
	hb.mouse_filter = Control.MOUSE_FILTER_IGNORE
	panel.add_child(hb)
	# preview
	var pv_holder := Control.new()
	pv_holder.custom_minimum_size = Vector2(390, 0)
	pv_holder.mouse_filter = Control.MOUSE_FILTER_IGNORE
	hb.add_child(pv_holder)
	var pv := WorldPreview.new()
	pv.set_anchors_preset(Control.PRESET_FULL_RECT)
	pv_holder.add_child(pv)
	pv.setup(w)
	if not unlocked:
		var dim := _LockOverlay.new()
		dim.set_anchors_preset(Control.PRESET_FULL_RECT)
		pv_holder.add_child(dim)
	# text
	var vb := VBoxContainer.new()
	vb.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	vb.add_theme_constant_override("separation", 10)
	vb.mouse_filter = Control.MOUSE_FILTER_IGNORE
	hb.add_child(vb)
	var chip := UITheme.label("WORLD %d" % w, 28, accent.darkened(0.2), true)
	vb.add_child(chip)
	var name_l := UITheme.label(LevelCatalog.world_name(w), 50, Palette.INK, true)
	name_l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	vb.add_child(name_l)
	var blurb := UITheme.label(LevelCatalog.world_blurb(w), 29, Palette.INK_SOFT)
	blurb.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	vb.add_child(blurb)
	vb.add_child(UITheme.spacer(0, 0, true))
	if unlocked:
		var done := SaveData.world_completed_count(w)
		var prog := HBoxContainer.new()
		prog.add_theme_constant_override("separation", 10)
		prog.mouse_filter = Control.MOUSE_FILTER_IGNORE
		vb.add_child(prog)
		prog.add_child(UITheme.label("%d/%d levels  ·  %d" % [done, SaveData.LEVELS_PER_WORLD, SaveData.world_stars(w)], 32, Palette.INK, true))
		prog.add_child(UIIcon.new("star", 38))
		vb.add_child(UIBar.new(float(done) / float(SaveData.LEVELS_PER_WORLD), accent, 24))
	else:
		var need := (w - 1) * SaveData.LEVELS_PER_WORLD
		var req := UITheme.label("Complete level %d of %s" % [need, LevelCatalog.world_name(w - 1)], 30, Palette.ROSE_DEEP, true)
		req.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		var hr := HBoxContainer.new()
		hr.add_theme_constant_override("separation", 12)
		hr.mouse_filter = Control.MOUSE_FILTER_IGNORE
		hr.add_child(UIIcon.new("lock", 44, Palette.ROSE_DEEP))
		req.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		hr.add_child(req)
		vb.add_child(hr)
	UITheme.make_pressable(panel, func():
		if unlocked:
			Game.go_level_select(w)
		else:
			AudioMgr.sfx(&"ui_error")
			UITheme.shake(panel))
	return panel

class _LockOverlay extends Control:
	func _init() -> void:
		mouse_filter = Control.MOUSE_FILTER_IGNORE
		var ic := UIIcon.new("lock", 96, Color("fffaf0"))
		add_child(ic)
		resized.connect(func(): ic.position = (size - Vector2(96, 96)) / 2.0)
	func _draw() -> void:
		var sb := StyleBoxFlat.new()
		sb.bg_color = Color(0.1, 0.07, 0.04, 0.55)
		sb.set_corner_radius_all(30)
		sb.anti_aliasing = true
		draw_style_box(sb, Rect2(Vector2.ZERO, size))
