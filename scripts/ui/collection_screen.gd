class_name CollectionScreen
extends ScreenBase

const KINDS := ["skin", "trail", "theme"]
var kind: String = "skin"
var inspect: String = ""
var _tabs: UISegmented
var _stage: _Stage
var _name: Label
var _desc: Label
var _req: Label
var _equip: UIButton
var _grid: GridContainer
var _prog: UIBar

func _init() -> void:
	super()
	screen_name = "collection"

func handle_back() -> bool:
	Game.go_menu()
	return true

func build(col: Control) -> void:
	var vb := VBoxContainer.new()
	fill(vb)
	vb.add_theme_constant_override("separation", 18)
	col.add_child(vb)
	vb.add_child(header("COLLECTION", Game.go_menu))
	_tabs = UISegmented.new(["Skins", "Trails", "Themes"] as Array[String], 0, 40)
	_tabs.selected.connect(func(i: int):
		kind = KINDS[i]
		inspect = SaveData.selected(kind)
		_refresh())
	vb.add_child(_tabs)
	# detail panel
	var p := UIPanel.new("paper", 24, 40)
	vb.add_child(p)
	var h := HBoxContainer.new()
	h.add_theme_constant_override("separation", 24)
	p.add_child(h)
	_stage = _Stage.new()
	h.add_child(_stage)
	var v := VBoxContainer.new()
	v.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	v.add_theme_constant_override("separation", 6)
	h.add_child(v)
	_name = UITheme.label("", 46, Palette.INK, true)
	_name.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	v.add_child(_name)
	_desc = UITheme.label("", 28, Palette.INK_SOFT)
	_desc.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	v.add_child(_desc)
	_req = UITheme.label("", 28, Palette.ROSE_DEEP, true)
	_req.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	v.add_child(_req)
	_prog = UIBar.new(0.0, Palette.ROSE, 18)
	v.add_child(_prog)
	v.add_child(UITheme.spacer(0, 0, true))
	_equip = UIButton.new("EQUIP", "turq", 42, "", Vector2(0, 96))
	_equip.pressed.connect(func():
		SaveData.select(kind, inspect)
		AudioMgr.sfx(&"ui_unlock")
		_refresh())
	v.add_child(_equip)
	_grid = GridContainer.new()
	_grid.columns = 3
	_grid.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_grid.add_theme_constant_override("h_separation", 18)
	_grid.add_theme_constant_override("v_separation", 18)
	vb.add_child(scroll_of(_grid))
	inspect = SaveData.selected(kind)
	_refresh()

func _refresh() -> void:
	for c in _grid.get_children():
		c.queue_free()
	for it in Cosmetics.list(kind):
		var cell := _Cell.new(kind, it, String(it["id"]) == inspect)
		cell.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		var id := String(it["id"])
		UITheme.make_pressable(cell, func():
			inspect = id
			_refresh())
		_grid.add_child(cell)
	var item := Cosmetics.get_item(kind, inspect)
	var unlocked := SaveData.is_cosmetic_unlocked(kind, inspect)
	_stage.setup(kind, item, unlocked)
	_name.text = String(item.get("name", ""))
	_desc.text = String(item.get("desc", ""))
	_req.visible = not unlocked
	_prog.visible = not unlocked
	if not unlocked:
		_req.text = Cosmetics.requirement_text(kind, inspect) + "\n" + Cosmetics.progress_text(kind, inspect)
		var pv := Cosmetics.progress_values(kind, inspect)
		_prog.value = float(pv["cur"]) / maxf(1.0, float(pv["need"]))
	var equipped := SaveData.selected(kind) == inspect
	_equip.text = "EQUIPPED" if equipped else ("EQUIP" if unlocked else "LOCKED")
	_equip.disabled = equipped or not unlocked
	_equip.set_variant("turq" if unlocked else "cream")

class _Stage extends Control:
	var kind := "skin"
	var item: Dictionary = {}
	var unlocked := true
	var _t := 0.0
	var _lock: UIIcon
	func _init() -> void:
		custom_minimum_size = Vector2(300, 300)
		mouse_filter = Control.MOUSE_FILTER_IGNORE
		_lock = UIIcon.new("lock", 68, Palette.IVORY)
		add_child(_lock)
		resized.connect(func(): _lock.position = (size - Vector2(68, 68)) / 2.0)
	func setup(k: String, it: Dictionary, u: bool) -> void:
		kind = k
		item = it
		unlocked = u
		_lock.visible = not u
		queue_redraw()
	func _process(d: float) -> void:
		_t += d
		queue_redraw()
	func _draw() -> void:
		var sb := StyleBoxFlat.new()
		sb.bg_color = Color("f3e5c4") if kind != "theme" or item.is_empty() else (item["colors"][0] as Color)
		sb.set_corner_radius_all(36)
		sb.anti_aliasing = true
		draw_style_box(sb, Rect2(Vector2.ZERO, size))
		if item.is_empty():
			return
		var c := size / 2.0
		var col: Color = item["preview_color"] if unlocked else Color("b3a281")
		match kind:
			"skin":
				UIDraw.marble(self, c + Vector2(0, -8.0 + sin(_t * 2.0) * 5.0), 84, col, false, _t)
			"trail":
				CollectionScreen.draw_trail(self, c, col, _t, 1.0)
			_:
				var cols: Array = item["colors"]
				draw_circle(c + Vector2(0, 90), 150, (cols[1] as Color).darkened(0.1))
				UIDraw.round_line(self, Vector2(40, 100), Vector2(size.x - 40, 190), 36, cols[2])
				UIDraw.marble(self, Vector2(60 + fposmod(_t * 0.3, 1.0) * (size.x - 120), 70 + fposmod(_t * 0.3, 1.0) * 90), 28, cols[1], false, _t)
		if not unlocked:
			draw_circle(c, 52, Color(0.25, 0.17, 0.1, 0.65))

static func draw_trail(ci: CanvasItem, c: Vector2, col: Color, t: float, k: float) -> void:
	for i in 14:
		var f := float(i) / 14.0
		var p := c + Vector2(-90.0 * k + f * 150.0 * k, sin(f * 5.0 + t * 2.0) * 22.0 * k + 30.0 * k * (1.0 - f))
		ci.draw_circle(p, (6.0 + f * 16.0) * k, Color(col, 0.15 + f * 0.7))
	UIDraw.marble(ci, c + Vector2(72.0 * k, 0), 34.0 * k, Palette.TURQUOISE.lerp(Palette.CREAM, 0.2), false, t)

class _Cell extends Control:
	var kind: String
	var item: Dictionary
	var selected: bool
	var unlocked: bool
	var equipped: bool
	func _init(k: String, it: Dictionary, sel: bool) -> void:
		kind = k
		item = it
		selected = sel
		unlocked = SaveData.is_cosmetic_unlocked(k, String(it["id"]))
		equipped = SaveData.selected(k) == String(it["id"])
		custom_minimum_size = Vector2(0, 262)
		mouse_filter = Control.MOUSE_FILTER_PASS
		if not unlocked:
			var li := UIIcon.new("lock", 48, Palette.IVORY)
			li.position = Vector2(0, 0)
			add_child(li)
			resized.connect(func(): li.position = Vector2(size.x / 2.0 - 24.0, 108.0 - 24.0))
	func _draw() -> void:
		var sb := UITheme.panel_style("paper" if unlocked else "soft", 32)
		sb.shadow_size = 12 if unlocked else 0
		sb.shadow_offset = Vector2(0, 6)
		if selected:
			sb.border_color = Palette.TURQUOISE
			sb.set_border_width_all(7)
		draw_style_box(sb, Rect2(Vector2.ZERO, size))
		var c := Vector2(size.x / 2.0, 108)
		var col: Color = item["preview_color"]
		if not unlocked:
			col = Color("bfae8c")
		match kind:
			"skin":
				UIDraw.marble(self, c, 58, col, false, 0.4)
			"trail":
				CollectionScreen.draw_trail(self, c + Vector2(-20, 0), col, 0.0, 0.62)
			_:
				var cols: Array = item["colors"]
				for i in 3:
					var cc: Color = cols[i] if unlocked else Color("bfae8c").darkened(0.05 * float(i))
					var sbb := StyleBoxFlat.new()
					sbb.bg_color = cc
					sbb.set_corner_radius_all(20)
					sbb.border_color = cc.darkened(0.25)
					sbb.border_width_bottom = 4
					draw_style_box(sbb, Rect2(c + Vector2(-92.0 + 64.0 * float(i), -46), Vector2(56, 92)))
		var f := UITheme.font(true)
		var nm := String(item["name"]) if unlocked else Cosmetics.progress_text(kind, String(item["id"]))
		var fs := 30
		var w := f.get_string_size(nm, HORIZONTAL_ALIGNMENT_LEFT, -1, fs).x
		while w > size.x - 24.0 and fs > 20:
			fs -= 2
			w = f.get_string_size(nm, HORIZONTAL_ALIGNMENT_LEFT, -1, fs).x
		draw_string(f, Vector2((size.x - w) / 2.0, size.y - 38), nm, HORIZONTAL_ALIGNMENT_LEFT, -1, fs, Palette.INK if unlocked else Palette.INK_SOFT)
		if not unlocked:
			draw_circle(c, 40, Color(0.25, 0.17, 0.1, 0.7))
		elif equipped:
			var bc := Vector2(size.x - 38, 38)
			draw_circle(bc, 24, Palette.TURQUOISE)
			draw_polyline(PackedVector2Array([bc + Vector2(-9, 1), bc + Vector2(-3, 8), bc + Vector2(10, -8)]), Color.WHITE, 5.0, true)
