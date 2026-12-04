class_name CompletePanel
extends Control
## Level-complete overlay: animated stars with 2D particles, criteria rows, stats, unlock notices.

signal next_requested()
signal replay_requested()
signal map_requested()

var def: Dictionary
var result: Dictionary
var record: Dictionary
var has_next: bool = true
var _stars: _StarStage
var _rows: Array[Control] = []
var _unlock_box: VBoxContainer
var _badge: Control
var _panel: UIPanel

func _init(d: Dictionary, res: Dictionary, rec: Dictionary, next_available: bool) -> void:
	def = d
	result = res
	record = rec
	has_next = next_available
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
	_panel = UIPanel.new("paper", 36, 52)
	_panel.custom_minimum_size = Vector2(minf(get_viewport_rect().size.x - 70.0, 960.0), 0)
	center.add_child(_panel)
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 14)
	_panel.add_child(v)
	v.add_child(UITheme.label("LEVEL COMPLETE!", 68, Palette.TURQUOISE_DEEP, true, HORIZONTAL_ALIGNMENT_CENTER))
	v.add_child(UITheme.label("Level %d  ·  %s" % [int(def.get("id", 0)), String(def.get("name", ""))], 34, Palette.INK_SOFT, true, HORIZONTAL_ALIGNMENT_CENTER))
	var flags: Array = result.get("star_flags", [true, false, false])
	_stars = _StarStage.new(flags)
	v.add_child(_stars)
	# criteria
	var par := int(result.get("par_moves", def.get("par_moves", 0)))
	var challenge := String(def.get("challenge", "Collect all gems"))
	var texts := ["Completed", "Efficient: %d moves or fewer" % par, "Challenge: %s" % challenge]
	for i in 3:
		var r := HBoxContainer.new()
		r.add_theme_constant_override("separation", 14)
		r.custom_minimum_size.y = 62
		var on := bool(flags[i]) if i < flags.size() else false
		var ic := UIIcon.new("star", 46)
		ic.filled = on
		ic.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		r.add_child(ic)
		var l := UITheme.label(texts[i], 32, Palette.INK if on else Palette.INK_SOFT, on)
		l.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		r.add_child(l)
		r.add_child(UIIcon.new("check" if on else "close", 38, Color("3c9d5a") if on else Color(0.5, 0.4, 0.3, 0.45)))
		r.modulate.a = 0.0
		v.add_child(r)
		_rows.append(r)
	# stats chips
	var sr := HBoxContainer.new()
	sr.alignment = BoxContainer.ALIGNMENT_CENTER
	sr.add_theme_constant_override("separation", 14)
	v.add_child(sr)
	sr.add_child(_chip("MOVES", str(int(result.get("moves", 0)))))
	sr.add_child(_chip("TIME", UITheme.fmt_time(float(result.get("time", 0.0)))))
	sr.add_child(_chip("GEMS", "%d/%d" % [int(result.get("gems", 0)), int(result.get("gems_total", 0))]))
	_unlock_box = VBoxContainer.new()
	_unlock_box.add_theme_constant_override("separation", 10)
	v.add_child(_unlock_box)
	v.add_child(UITheme.spacer(4))
	if has_next:
		var nx := UIButton.new("NEXT LEVEL", "turq", 58, "next", Vector2(0, 132))
		nx.pressed.connect(func(): next_requested.emit())
		v.add_child(nx)
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 18)
	v.add_child(row)
	var rp := UIButton.new("REPLAY", "wood" if has_next else "turq", 44, "restart", Vector2(0, 112))
	rp.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	rp.pressed.connect(func(): replay_requested.emit())
	row.add_child(rp)
	var mp := UIButton.new("MAP", "cream", 44, "home", Vector2(0, 112))
	mp.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	mp.pressed.connect(func(): map_requested.emit())
	row.add_child(mp)
	# new best badge (floats over the stars)
	if bool(record.get("new_best", false)):
		_badge = _Badge.new()
		_badge.modulate.a = 0.0
		add_child(_badge)
	AudioMgr.sfx(&"level_complete")
	Haptics.success()
	await get_tree().process_frame
	await get_tree().process_frame
	UITheme.pop_in(_panel, 0.0, 0.4)
	_play_sequence()

func _chip(title: String, val: String) -> Control:
	var p := UIPanel.new("soft", 12, 26)
	p.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	var vb := VBoxContainer.new()
	vb.add_theme_constant_override("separation", -4)
	p.add_child(vb)
	vb.add_child(UITheme.label(title, 22, Palette.INK_SOFT, true, HORIZONTAL_ALIGNMENT_CENTER))
	vb.add_child(UITheme.label(val, 42, Palette.INK, true, HORIZONTAL_ALIGNMENT_CENTER))
	return p

func _play_sequence() -> void:
	await get_tree().create_timer(0.55).timeout
	await _stars.play()
	for i in _rows.size():
		var tw := create_tween()
		tw.tween_property(_rows[i], "modulate:a", 1.0, 0.25).set_delay(0.1 * float(i))
	if _badge:
		var sp := _stars.get_global_rect()
		_badge.position = sp.position + Vector2(sp.size.x - 250.0, -12.0) - global_position
		_badge.pivot_offset = _badge.size / 2.0
		_badge.rotation = -0.18
		_badge.scale = Vector2(2.2, 2.2)
		var tb := create_tween().set_parallel(true)
		tb.tween_property(_badge, "scale", Vector2.ONE, 0.35).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
		tb.tween_property(_badge, "modulate:a", 1.0, 0.15)
		AudioMgr.sfx(&"ui_unlock", 0.8)
	await get_tree().create_timer(0.5).timeout
	_show_unlocks()

func _show_unlocks() -> void:
	var items: Array[String] = []
	for u in record.get("newly_unlocked", []):
		items.append("%s unlocked: %s" % [String(u["kind"]).capitalize(), String(u["name"])])
	var id := int(def.get("id", 0))
	if id % SaveData.LEVELS_PER_WORLD == 0 and id < SaveData.LEVEL_COUNT and int(record.get("previous_stars", 0)) == 0:
		items.append("New world unlocked: %s" % LevelCatalog.world_name(LevelCatalog.world_of(id) + 1))
	for t in items:
		var p := UIPanel.new("soft", 12, 28)
		var h := HBoxContainer.new()
		h.add_theme_constant_override("separation", 14)
		h.alignment = BoxContainer.ALIGNMENT_CENTER
		p.add_child(h)
		h.add_child(UIIcon.new("unlock", 40, Palette.TURQUOISE_DEEP))
		h.add_child(UITheme.label(t, 30, Palette.INK, true))
		p.modulate.a = 0.0
		_unlock_box.add_child(p)
		await get_tree().process_frame
		p.pivot_offset = p.size / 2.0
		p.scale = Vector2(0.8, 0.8)
		var tw := create_tween().set_parallel(true)
		tw.tween_property(p, "modulate:a", 1.0, 0.2)
		tw.tween_property(p, "scale", Vector2.ONE, 0.3).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
		AudioMgr.sfx(&"ui_unlock")
		Haptics.tap()
		await get_tree().create_timer(0.4).timeout

func handle_back() -> bool:
	map_requested.emit()
	return true

class _Badge extends Control:
	func _init() -> void:
		custom_minimum_size = Vector2(230, 78)
		size = Vector2(230, 78)
		mouse_filter = Control.MOUSE_FILTER_IGNORE
	func _draw() -> void:
		var sb := StyleBoxFlat.new()
		sb.bg_color = Palette.GOLD
		sb.border_color = Color("d19a25")
		sb.border_width_bottom = 6
		sb.set_corner_radius_all(39)
		sb.shadow_color = Color(0.25, 0.15, 0.07, 0.3)
		sb.shadow_size = 10
		sb.shadow_offset = Vector2(0, 5)
		sb.anti_aliasing = true
		draw_style_box(sb, Rect2(Vector2.ZERO, size))
		var f := UITheme.font(true)
		var ts := f.get_string_size("NEW BEST!", HORIZONTAL_ALIGNMENT_LEFT, -1, 38)
		draw_string(f, Vector2((size.x - ts.x) / 2.0, size.y / 2.0 + (f.get_ascent(38) - f.get_descent(38)) / 2.0 - 3.0), "NEW BEST!", HORIZONTAL_ALIGNMENT_LEFT, -1, 38, Palette.INK)

class _StarStage extends Control:
	var flags: Array
	var shown: Array[float] = [0.0, 0.0, 0.0]
	var particles: Array[Dictionary] = []

	func _init(f: Array) -> void:
		flags = f
		custom_minimum_size = Vector2(0, 250)
		mouse_filter = Control.MOUSE_FILTER_IGNORE
		set_process(false)

	func _pos(i: int) -> Vector2:
		var dx := minf(size.x * 0.28, 250.0)
		return Vector2(size.x / 2.0 + (float(i) - 1.0) * dx, size.y * (0.56 if i == 1 else 0.68) - (14.0 if i == 1 else 0.0))

	func _rad(i: int) -> float:
		return 104.0 if i == 1 else 78.0

	func play() -> void:
		set_process(true)
		for i in 3:
			var earned: bool = bool(flags[i]) if i < flags.size() else false
			var tw := create_tween()
			tw.tween_method(_set_shown.bind(i), 0.0, 1.0, 0.5 if earned else 0.25).set_trans(Tween.TRANS_BACK if earned else Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
			if earned:
				AudioMgr.sfx(&"ui_star", 1.0, 1.0 + 0.14 * float(i))
				Haptics.tap()
				_burst(_pos(i), 22)
			await get_tree().create_timer(0.5 if earned else 0.2).timeout
		await get_tree().create_timer(0.3).timeout

	func _set_shown(v: float, i: int) -> void:
		shown[i] = v
		queue_redraw()

	func _burst(p: Vector2, n: int) -> void:
		var cols := [Palette.GOLD, Color("fff6c9"), Palette.TURQUOISE, Palette.ROSE, Color.WHITE]
		for k in n:
			var a := randf() * TAU
			var sp := randf_range(180.0, 520.0)
			particles.append({"p": p, "v": Vector2.from_angle(a) * sp, "life": randf_range(0.55, 1.1), "age": 0.0, "r": randf_range(5.0, 12.0), "c": cols[randi() % cols.size()], "star": randf() < 0.4, "rot": randf() * TAU})

	func _process(delta: float) -> void:
		var alive: Array[Dictionary] = []
		for q in particles:
			q["age"] = float(q["age"]) + delta
			if float(q["age"]) < float(q["life"]):
				q["v"] = (q["v"] as Vector2) * (1.0 - 1.8 * delta) + Vector2(0, 700.0 * delta)
				q["p"] = (q["p"] as Vector2) + (q["v"] as Vector2) * delta
				q["rot"] = float(q["rot"]) + delta * 6.0
				alive.append(q)
		particles = alive
		queue_redraw()

	func _draw() -> void:
		for i in 3:
			var earned: bool = bool(flags[i]) if i < flags.size() else false
			var c := _pos(i)
			var r := _rad(i)
			# socket
			draw_circle(c + Vector2(0, 4), r * 1.05, Color(0.45, 0.32, 0.18, 0.12))
			UIDraw.star(self, c, r * 1.05, false)
			var k: float = shown[i]
			if earned and k > 0.0:
				var rot := (1.0 - minf(k, 1.0)) * -0.9
				draw_set_transform(c, rot, Vector2(k, k))
				UIDraw.star(self, Vector2.ZERO, r * 1.05, true)
				draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
		for q in particles:
			var a := 1.0 - float(q["age"]) / float(q["life"])
			var col: Color = q["c"]
			col.a = clampf(a * 1.4, 0.0, 1.0)
			if bool(q["star"]):
				var pts := UIDraw.star_points(q["p"], float(q["r"]) * 1.6, float(q["rot"]), 0.45)
				draw_colored_polygon(pts, col)
			else:
				draw_circle(q["p"], float(q["r"]) * (0.4 + 0.6 * a), col)
