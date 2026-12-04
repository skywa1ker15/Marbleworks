class_name StatsScreen
extends ScreenBase

func _init() -> void:
	super()
	screen_name = "stats"

func handle_back() -> bool:
	Game.go_menu()
	return true

func build(col: Control) -> void:
	var vb := VBoxContainer.new()
	fill(vb)
	vb.add_theme_constant_override("separation", 18)
	col.add_child(vb)
	vb.add_child(header("STATISTICS", Game.go_menu))
	var list := VBoxContainer.new()
	list.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	list.add_theme_constant_override("separation", 20)
	vb.add_child(scroll_of(list))
	list.add_child(_summary())
	list.add_child(_tiles())
	list.add_child(_worlds())
	list.add_child(_records())

func _summary() -> Control:
	var p := UIPanel.new("paper", 28, 40)
	var h := HBoxContainer.new()
	h.add_theme_constant_override("separation", 34)
	p.add_child(h)
	var ring := _Ring.new(SaveData.completion_percent() / 100.0)
	h.add_child(ring)
	var v := VBoxContainer.new()
	v.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	v.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	v.add_theme_constant_override("separation", 8)
	h.add_child(v)
	v.add_child(UITheme.label("COMPLETION", 28, Palette.INK_SOFT, true))
	v.add_child(UITheme.label("%.1f%%" % SaveData.completion_percent(), 70, Palette.TURQUOISE_DEEP, true))
	var s := HBoxContainer.new()
	s.add_theme_constant_override("separation", 10)
	s.add_child(UIIcon.new("star", 44))
	s.add_child(UITheme.label("%d / %d stars" % [SaveData.total_stars(), SaveData.LEVEL_COUNT * 3], 34, Palette.INK, true))
	v.add_child(s)
	return p

func _tile(icon: String, value: String, label: String) -> Control:
	var p := UIPanel.new("paper", 20, 32)
	p.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	var h := HBoxContainer.new()
	h.add_theme_constant_override("separation", 16)
	p.add_child(h)
	var ic := UIIcon.new(icon, 62, Palette.TURQUOISE_DEEP)
	ic.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	h.add_child(ic)
	var v := VBoxContainer.new()
	v.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	v.add_theme_constant_override("separation", 0)
	h.add_child(v)
	v.add_child(UITheme.label(value, 44, Palette.INK, true))
	v.add_child(UITheme.label(label, 25, Palette.INK_SOFT))
	return p

func _tiles() -> Control:
	var g := GridContainer.new()
	g.columns = 2
	g.add_theme_constant_override("h_separation", 18)
	g.add_theme_constant_override("v_separation", 18)
	g.add_child(_tile("play", UITheme.fmt_duration(SaveData.get_stat("playtime")), "Play time"))
	g.add_child(_tile("marble", str(int(SaveData.get_stat("marbles_released"))), "Marbles released"))
	g.add_child(_tile("check", "%d / %d" % [SaveData.completed_count(), SaveData.LEVEL_COUNT], "Levels completed"))
	g.add_child(_tile("gem", str(SaveData.total_gems()), "Gems collected"))
	g.add_child(_tile("restart", str(int(SaveData.get_stat("restarts"))), "Restarts"))
	g.add_child(_tile("hint", str(int(SaveData.get_stat("hints_used"))), "Hints used"))
	return g

func _worlds() -> Control:
	var p := UIPanel.new("paper", 26, 36)
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 16)
	p.add_child(v)
	v.add_child(UITheme.label("WORLDS", 30, Palette.INK_SOFT, true))
	for w in range(1, SaveData.WORLD_COUNT + 1):
		var r := VBoxContainer.new()
		r.add_theme_constant_override("separation", 6)
		var top := HBoxContainer.new()
		var nm := UITheme.label(LevelCatalog.world_name(w), 34, Palette.INK, true)
		nm.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		top.add_child(nm)
		top.add_child(UITheme.label("%d/%d  ·  %d" % [SaveData.world_completed_count(w), SaveData.LEVELS_PER_WORLD, SaveData.world_stars(w)], 30, Palette.INK_SOFT, true))
		top.add_child(UIIcon.new("star", 32))
		r.add_child(top)
		r.add_child(UIBar.new(float(SaveData.world_completed_count(w)) / float(SaveData.LEVELS_PER_WORLD), Palette.world_accent(w), 24))
		v.add_child(r)
	return p

func _records() -> Control:
	var p := UIPanel.new("paper", 26, 36)
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 6)
	p.add_child(v)
	v.add_child(UITheme.label("BEST PERFORMANCES", 30, Palette.INK_SOFT, true))
	var any := false
	for id in range(1, SaveData.LEVEL_COUNT + 1):
		var b := SaveData.level_best(id)
		if b.is_empty():
			continue
		any = true
		var row := HBoxContainer.new()
		row.custom_minimum_size.y = 64
		row.add_theme_constant_override("separation", 12)
		var num := UITheme.label("%d" % id, 32, Palette.world_accent(LevelCatalog.world_of(id)).darkened(0.25), true)
		num.custom_minimum_size.x = 52
		row.add_child(num)
		var nm := UITheme.label(String(LevelCatalog.get_level(id).get("name", "")), 28, Palette.INK)
		nm.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		nm.clip_text = true
		row.add_child(nm)
		row.add_child(UIStars.new(int(b["stars"]), 30))
		var info := UITheme.label("%d mv · %s" % [int(b["moves"]), UITheme.fmt_time(float(b["time"]))], 26, Palette.INK_SOFT, false, HORIZONTAL_ALIGNMENT_RIGHT)
		info.custom_minimum_size.x = 200
		row.add_child(info)
		v.add_child(row)
	if not any:
		v.add_child(UITheme.label("Complete a level to see your records here.", 28, Palette.INK_SOFT))
	return p

class _Ring extends Control:
	var frac: float
	func _init(f: float) -> void:
		frac = f
		custom_minimum_size = Vector2(250, 250)
		mouse_filter = Control.MOUSE_FILTER_IGNORE
	func _draw() -> void:
		var c := size / 2.0
		draw_arc(c, 100, 0, TAU, 48, Color("e6d5ab"), 30, true)
		if frac > 0.003:
			draw_arc(c, 100, -PI / 2.0, -PI / 2.0 + TAU * frac, 48, Palette.TURQUOISE, 30, true)
		UIDraw.marble(self, c, 62, Palette.TURQUOISE.lerp(Palette.CREAM, 0.3), false, 0.5)
