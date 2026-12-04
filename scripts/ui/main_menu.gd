class_name MainMenuScreen
extends ScreenBase

var _logo: MarbleLogo

func _init() -> void:
	super()
	screen_name = "menu"

func handle_back() -> bool:
	get_tree().quit()
	return true

func build(col: Control) -> void:
	var vb := VBoxContainer.new()
	fill(vb)
	vb.add_theme_constant_override("separation", 22)
	col.add_child(vb)
	vb.add_child(UITheme.spacer(20))
	_logo = MarbleLogo.new()
	_logo.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_logo.custom_minimum_size = Vector2(0, 420)
	vb.add_child(_logo)
	var next_id := SaveData.first_incomplete_level()
	var any := SaveData.completed_count() > 0
	var play := UIButton.new("PLAY" if not any else "CONTINUE", "turq", 76, "play", Vector2(0, 168))
	play.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	play.custom_minimum_size.x = 780
	play.radius = 56
	play.lip = 14
	play._style()
	play.pressed.connect(func(): Game.start_level(next_id))
	vb.add_child(play)
	var lvl := LevelCatalog.get_level(next_id)
	var sub := UITheme.label("Level %d  ·  %s" % [next_id, String(lvl.get("name", ""))], 32, Palette.INK_SOFT, false, HORIZONTAL_ALIGNMENT_CENTER)
	vb.add_child(sub)
	vb.add_child(UITheme.spacer(4))
	var worlds := UIButton.new("WORLDS", "wood", 54, "", Vector2(780, 124))
	worlds.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	worlds.pressed.connect(Game.go_world_select)
	vb.add_child(worlds)
	var coll := UIButton.new("COLLECTION", "rose", 54, "", Vector2(780, 124))
	coll.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	coll.pressed.connect(Game.go_collection)
	vb.add_child(coll)
	var row := HBoxContainer.new()
	row.alignment = BoxContainer.ALIGNMENT_CENTER
	row.add_theme_constant_override("separation", 20)
	var st := UIButton.new("STATS", "cream", 42, "chart", Vector2(380, 112))
	st.pressed.connect(Game.go_stats)
	row.add_child(st)
	var se := UIButton.new("SETTINGS", "cream", 42, "gear", Vector2(380, 112))
	se.pressed.connect(Game.go_settings)
	row.add_child(se)
	vb.add_child(row)
	vb.add_child(UITheme.spacer(8))
	var foot := UITheme.label("%d%% complete  ·  %d stars" % [int(round(SaveData.completion_percent())), SaveData.total_stars()], 28, Palette.INK_SOFT, false, HORIZONTAL_ALIGNMENT_CENTER)
	vb.add_child(foot)
