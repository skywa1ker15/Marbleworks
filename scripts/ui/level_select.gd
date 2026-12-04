class_name LevelSelectScreen
extends ScreenBase

var world: int = 1

func _init(w: int = 1) -> void:
	super()
	world = w
	screen_name = "levels"

func handle_back() -> bool:
	Game.go_world_select()
	return true

func build(col: Control) -> void:
	var accent := Palette.world_accent(world)
	var vb := VBoxContainer.new()
	fill(vb)
	vb.add_theme_constant_override("separation", 20)
	col.add_child(vb)
	vb.add_child(header(LevelCatalog.world_name(world).to_upper(), Game.go_world_select))
	# progress strip
	var strip := UIPanel.new("soft", 18, 36)
	var sh := HBoxContainer.new()
	sh.add_theme_constant_override("separation", 14)
	strip.add_child(sh)
	sh.add_child(UIIcon.new("star", 52))
	sh.add_child(UITheme.label("%d / %d" % [SaveData.world_stars(world), SaveData.LEVELS_PER_WORLD * 3], 38, Palette.INK, true))
	var bar := UIBar.new(float(SaveData.world_stars(world)) / float(SaveData.LEVELS_PER_WORLD * 3), accent, 28)
	bar.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	sh.add_child(bar)
	sh.add_child(UITheme.label("%d/%d done" % [SaveData.world_completed_count(world), SaveData.LEVELS_PER_WORLD], 30, Palette.INK_SOFT))
	vb.add_child(strip)
	var grid := GridContainer.new()
	grid.columns = 2
	grid.size_flags_vertical = Control.SIZE_EXPAND_FILL
	grid.add_theme_constant_override("h_separation", 22)
	grid.add_theme_constant_override("v_separation", 22)
	vb.add_child(grid)
	var current := SaveData.first_incomplete_level()
	for i in SaveData.LEVELS_PER_WORLD:
		var id := (world - 1) * SaveData.LEVELS_PER_WORLD + i + 1
		var cell := _Cell.new(id, accent, id == current)
		cell.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		cell.size_flags_vertical = Control.SIZE_EXPAND_FILL
		grid.add_child(cell)
		cell.modulate.a = 0.0
		var tw := create_tween()
		tw.tween_property(cell, "modulate:a", 1.0, 0.25).set_delay(0.04 * float(i))

class _Cell extends Control:
	var id: int
	var accent: Color
	var is_current: bool
	var unlocked: bool
	var done: bool
	var stars: int
	var _t := 0.0
	var _nm: Label
	var _icon: UIIcon

	func _init(level_id: int, acc: Color, cur: bool) -> void:
		id = level_id
		accent = acc
		is_current = cur
		unlocked = SaveData.is_level_unlocked(id)
		done = SaveData.is_level_completed(id)
		stars = SaveData.level_stars(id)
		custom_minimum_size = Vector2(0, 170)
		_nm = UITheme.label(String(LevelCatalog.get_level(id).get("name", "Level %d" % id)), 31, Palette.INK if unlocked else Palette.INK_SOFT, false)
		_nm.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		_nm.max_lines_visible = 2
		_nm.vertical_alignment = VERTICAL_ALIGNMENT_BOTTOM
		add_child(_nm)
		var st := UIStars.new(stars, 40)
		st.name = "Stars"
		add_child(st)
		_icon = UIIcon.new("lock", 48, Color("8a7560"))
		_icon.visible = not unlocked
		add_child(_icon)
		resized.connect(_layout)
		UITheme.make_pressable(self, _tap)

	func _layout() -> void:
		_nm.position = Vector2(148, size.y / 2.0 - 70)
		_nm.size = Vector2(size.x - 148 - 16, 76)
		var st: Control = get_node("Stars")
		st.position = Vector2(148, size.y / 2.0 + 14)
		st.size = Vector2(130, 40)
		st.visible = unlocked
		_icon.position = Vector2(76 - 24, size.y / 2.0 - 24)

	func _tap() -> void:
		if unlocked:
			Game.start_level(id)
		else:
			AudioMgr.sfx(&"ui_error")
			UITheme.shake(self)

	func _process(delta: float) -> void:
		if is_current:
			_t += delta
			queue_redraw()

	func _draw() -> void:
		var sb := UITheme.panel_style("paper" if unlocked else "soft", 36)
		sb.shadow_size = 16 if unlocked else 0
		sb.shadow_offset = Vector2(0, 8)
		if is_current:
			var p := 0.5 + 0.5 * sin(_t * 4.0)
			sb.border_color = Palette.GOLD.lerp(Color("ffb92e"), p)
			sb.set_border_width_all(7)
			sb.shadow_color = Color(1.0, 0.8, 0.2, 0.25 + 0.2 * p)
			sb.shadow_size = 24
			sb.shadow_offset = Vector2.ZERO
		draw_style_box(sb, Rect2(Vector2.ZERO, size))
		var c := Vector2(76, size.y / 2.0)
		var col := accent if unlocked else Color("cdbd9b")
		draw_circle(c + Vector2(0, 6), 56, col.darkened(0.3) if unlocked else Color("b9a883"))
		draw_circle(c, 56, col)
		draw_circle(c + Vector2(-12, -18), 16, Color(1, 1, 1, 0.25))
		if unlocked:
			var f := UITheme.font(true)
			var s := str(id)
			var fs := 58 if id < 10 else 52
			var ts := f.get_string_size(s, HORIZONTAL_ALIGNMENT_LEFT, -1, fs)
			var pos := Vector2(c.x - ts.x / 2.0, c.y + (f.get_ascent(fs) - f.get_descent(fs)) / 2.0)
			draw_string_outline(f, pos, s, HORIZONTAL_ALIGNMENT_LEFT, -1, fs, 8, accent.darkened(0.45))
			draw_string(f, pos, s, HORIZONTAL_ALIGNMENT_LEFT, -1, fs, Palette.IVORY)
		if done:
			var bc := Vector2(c.x + 40, c.y - 42)
			draw_circle(bc, 25, Palette.PAPER)
			draw_circle(bc, 20, Color("4cae6a"))
			var u := 20.0
			draw_polyline(PackedVector2Array([bc + Vector2(-0.45, 0.05) * u, bc + Vector2(-0.12, 0.4) * u, bc + Vector2(0.5, -0.38) * u]), Color.WHITE, 5.0, true)
		if is_current:
			var f2 := UITheme.font(true)
			draw_string(f2, Vector2(size.x - 92, size.y - 22), "NEXT", HORIZONTAL_ALIGNMENT_LEFT, -1, 26, Color("c58a1d"))
