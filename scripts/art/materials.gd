class_name Materials
## Material library. Every surface in the game goes through here so look, theme and quality are consistent.
## Style keys are used by level data ("style": "turq"). All materials are shader based (procedural, no textures).

const SH_WOOD := preload("res://scripts/art/shaders/wood.gdshader")
const SH_TILE := preload("res://scripts/art/shaders/tile.gdshader")
const SH_METAL := preload("res://scripts/art/shaders/metal.gdshader")
const SH_GLASS := preload("res://scripts/art/shaders/glass.gdshader")
const SH_MARBLE := preload("res://scripts/art/shaders/marble.gdshader")
const SH_GLOW := preload("res://scripts/art/shaders/glow.gdshader")

static var _cache: Dictionary = {}
static var theme_id: String = "classic"
static var detail_level: float = 1.0

# Style table: shader + parameters. (paint colours reference Palette.)
static func _styles() -> Dictionary:
	var base := _base_styles()
	base.merge(WorldStyle.styles_all())
	return base

static func _base_styles() -> Dictionary:
	return {
		# ---- World 1: wooden wonders
		"wood": {"sh": "wood", "wood_light": Palette.WOOD_LIGHT, "wood_dark": Palette.WOOD_MID, "paint_amount": 0.0, "roughness_base": 0.55, "clearcoat_amount": 0.0, "seed": 1.0},
		"wood_dark": {"sh": "wood", "wood_light": Palette.WOOD_MID, "wood_dark": Palette.WOOD_DARK, "paint_amount": 0.0, "roughness_base": 0.5, "seed": 2.0},
		"table_wood": {"sh": "wood", "paint_color": Color("ece3cf"), "paint_amount": 1.0, "grain_visibility": 0.35, "wear_strength": 0.0, "paint_roughness": 0.7, "clearcoat_amount": 0.0, "seed": 21.0},
		"table_teal": {"sh": "wood", "paint_color": Color("2a5658"), "paint_amount": 1.0, "grain_visibility": 0.4, "wear_strength": 0.0, "paint_roughness": 0.6, "clearcoat_amount": 0.0, "seed": 22.0},
		"darkwood": {"sh": "wood", "wood_light": Color("7a4a2c"), "wood_dark": Palette.WOOD_DEEP, "paint_amount": 0.0, "roughness_base": 0.45, "seed": 3.0, "clearcoat_amount": 0.0},
		"turq": {"sh": "wood", "wood_light": Palette.WOOD_LIGHT, "wood_dark": Palette.WOOD_MID, "paint_color": Palette.TURQUOISE, "paint_amount": 1.0, "seed": 4.0},
		"mint": {"sh": "wood", "wood_light": Palette.WOOD_LIGHT, "wood_dark": Palette.WOOD_MID, "paint_color": Palette.MINT, "paint_amount": 1.0, "seed": 5.0},
		"cream": {"sh": "wood", "wood_light": Palette.WOOD_LIGHT, "wood_dark": Palette.WOOD_MID, "paint_color": Palette.CREAM, "paint_amount": 1.0, "seed": 6.0},
		"coral": {"sh": "wood", "wood_light": Palette.WOOD_LIGHT, "wood_dark": Palette.WOOD_MID, "paint_color": Color("ee8a74"), "paint_amount": 1.0, "seed": 7.0},
		# ---- World 2: sweet factory (glossy enamel, no grain)
		"rose": {"sh": "wood", "paint_color": Palette.ROSE, "paint_amount": 1.0, "grain_visibility": 0.0, "wear_strength": 0.15, "paint_roughness": 0.22, "clearcoat_amount": 0.7, "seed": 8.0},
		"pink": {"sh": "wood", "paint_color": Palette.PINK, "paint_amount": 1.0, "grain_visibility": 0.0, "wear_strength": 0.15, "paint_roughness": 0.22, "clearcoat_amount": 0.7, "seed": 9.0},
		"sky": {"sh": "wood", "paint_color": Palette.BABY_BLUE, "paint_amount": 1.0, "grain_visibility": 0.0, "wear_strength": 0.15, "paint_roughness": 0.22, "clearcoat_amount": 0.7, "seed": 10.0},
		"sky_deep": {"sh": "wood", "paint_color": Palette.BABY_BLUE_DEEP, "paint_amount": 1.0, "grain_visibility": 0.0, "wear_strength": 0.15, "paint_roughness": 0.22, "clearcoat_amount": 0.7, "seed": 11.0},
		"icing": {"sh": "wood", "paint_color": Palette.CONVEYOR_CREAM, "paint_amount": 1.0, "grain_visibility": 0.0, "wear_strength": 0.15, "paint_roughness": 0.25, "clearcoat_amount": 0.6, "seed": 12.0},
		"tile_pink": {"sh": "tile", "tile_color": Palette.PINK, "tile_color2": Color("fbd0dc"), "grout_color": Color("fff3ee"), "tile_size": 0.8},
		"tile_cream": {"sh": "tile", "tile_color": Palette.CREAM, "tile_color2": Color("fff3dc"), "grout_color": Color("efe2cb"), "tile_size": 0.8},
		"tile_blue": {"sh": "tile", "tile_color": Color("bfe2f7"), "tile_color2": Color("d6eefc"), "grout_color": Color("f3fbff"), "tile_size": 0.8},
		# ---- World 3: clockwork lab
		"ivory": {"sh": "wood", "paint_color": Color("f1e7d2"), "paint_amount": 1.0, "grain_visibility": 0.3, "wear_strength": 0.5, "paint_roughness": 0.3, "clearcoat_amount": 0.6, "wood_light": Palette.WOOD_MID, "wood_dark": Palette.WOOD_DEEP, "seed": 13.0},
		"teal": {"sh": "wood", "paint_color": Palette.TEAL_DEEP, "paint_amount": 1.0, "grain_visibility": 0.2, "wear_strength": 0.6, "paint_roughness": 0.3, "clearcoat_amount": 0.7, "wood_light": Palette.WOOD_MID, "wood_dark": Palette.WOOD_DEEP, "seed": 14.0},
		"brass": {"sh": "metal", "metal_color": Palette.BRASS, "roughness_base": 0.28, "brush": 0.5},
		"brass_dark": {"sh": "metal", "metal_color": Palette.BRASS_DARK, "roughness_base": 0.4, "brush": 0.6},
		"copper": {"sh": "metal", "metal_color": Color("c97a54"), "roughness_base": 0.3, "brush": 0.45},
		"steel": {"sh": "metal", "metal_color": Palette.STEEL, "roughness_base": 0.3, "brush": 0.7},
		"chrome": {"sh": "metal", "metal_color": Color("e8edf2"), "roughness_base": 0.12, "brush": 0.1},
		# ---- glass
		"glass": {"sh": "glass", "tint": Color("d8f2f2"), "alpha_base": 0.08},
		"glass_teal": {"sh": "glass", "tint": Palette.TEAL_GLASS, "alpha_base": 0.16, "emission_amount": 0.25},
		"glass_pink": {"sh": "glass", "tint": Color("ffd6e4"), "alpha_base": 0.10},
		"frosted": {"sh": "glass", "tint": Color("f4fbff"), "alpha_base": 0.14, "frost": 0.6},
		# ---- misc standard
		"rubber": {"sh": "std", "color": Palette.RUBBER, "rough": 0.9, "metal": 0.0},
		"ceramic": {"sh": "std", "color": Color("fffaf0"), "rough": 0.12, "metal": 0.0, "clearcoat": 1.0},
		"ceramic_pink": {"sh": "std", "color": Color("ffd3df"), "rough": 0.14, "metal": 0.0, "clearcoat": 1.0},
		"felt": {"sh": "std", "color": Color("5a7f6e"), "rough": 0.98, "metal": 0.0},
		"glow_gold": {"sh": "emit", "color": Palette.ACCENT_GLOW, "energy": 1.6},
		"glow_green": {"sh": "emit", "color": Palette.GOAL_GLOW, "energy": 1.8},
		"glow_red": {"sh": "emit", "color": Color("ff7a6a"), "energy": 1.6},
		"glow_off": {"sh": "std", "color": Color("8f877a"), "rough": 0.6, "metal": 0.0},
	}

## Theme recolouring: maps the main paint colours of styles to alternates. Called before first use or on theme change.
static func theme_overrides() -> Dictionary:
	match theme_id:
		"candy":
			return {"turq": Color("ff8fb5"), "mint": Color("ffd3e6"), "cream": Color("fff2f6"), "coral": Color("b99cff"),
				"rose": Color("a98bff"), "pink": Color("ffc6ea"), "sky": Color("ffe39a"), "sky_deep": Color("ffb86b"), "icing": Color("ffffff"),
				"teal": Color("7b3fa0"), "ivory": Color("ffe9f2")}
		"dusk":
			return {"turq": Color("6e7bd6"), "mint": Color("a9b6ff"), "cream": Color("f2e6ff"), "coral": Color("f2a65a"),
				"rose": Color("7d68c9"), "pink": Color("b9a6f2"), "sky": Color("84d5d9"), "sky_deep": Color("4aa9b3"), "icing": Color("f1ecff"),
				"teal": Color("30346a"), "ivory": Color("e6ddf5")}
	return {}

static func set_theme(id: String) -> void:
	if id == theme_id:
		return
	theme_id = id
	var ov := theme_overrides()
	# recolor already-created materials in place (so live objects update)
	for k in _cache.keys():
		var mat = _cache[k]
		if mat is ShaderMaterial and ov.has(k):
			mat.set_shader_parameter("paint_color", ov[k])
		elif mat is ShaderMaterial and not ov.has(k):
			var st: Dictionary = _styles().get(k, {})
			if st.has("paint_color"):
				mat.set_shader_parameter("paint_color", st["paint_color"])

static func set_detail(level: float) -> void:
	detail_level = level
	for k in _cache.keys():
		var mat = _cache[k]
		if mat is ShaderMaterial and mat.shader == SH_WOOD:
			mat.set_shader_parameter("detail", level)

static func get_mat(style: String) -> Material:
	if _cache.has(style):
		return _cache[style]
	var table := _styles()
	var st: Dictionary = table.get(style, table["wood"])
	var mat: Material = _build(st, style)
	_cache[style] = mat
	return mat

static func _build(st: Dictionary, style: String) -> Material:
	var kind: String = st.get("sh", "std")
	if kind == "std" or kind == "emit":
		var m := StandardMaterial3D.new()
		m.albedo_color = st.get("color", Color.WHITE)
		m.roughness = st.get("rough", 0.5)
		m.metallic = st.get("metal", 0.0)
		if st.get("clearcoat", 0.0) > 0.0:
			m.clearcoat_enabled = true
			m.clearcoat = st["clearcoat"]
			m.clearcoat_roughness = 0.1
		if kind == "emit":
			m.emission_enabled = true
			m.emission = st.get("color", Color.WHITE)
			m.emission_energy_multiplier = st.get("energy", 1.0)
			m.albedo_color = st.get("color", Color.WHITE)
		return m
	var sm := ShaderMaterial.new()
	match kind:
		"wood": sm.shader = SH_WOOD
		"tile": sm.shader = SH_TILE
		"metal": sm.shader = SH_METAL
		"glass": sm.shader = SH_GLASS
		_: sm.shader = SH_WOOD
	for k in st.keys():
		if k == "sh":
			continue
		sm.set_shader_parameter(k, st[k])
	var ov := theme_overrides()
	if ov.has(style):
		sm.set_shader_parameter("paint_color", ov[style])
	if kind == "wood":
		sm.set_shader_parameter("detail", detail_level)
	return sm

## Per-instance copy (for mechanisms whose glow/emission changes independently).
static func instance_of(style: String) -> Material:
	return get_mat(style).duplicate()

static func glow_material(color: Color, intensity: float = 1.0, ring_radius: float = 0.72, speed: float = 2.4, phase: float = 0.0, fill: float = 0.12) -> ShaderMaterial:
	var m := ShaderMaterial.new()
	m.shader = SH_GLOW
	m.set_shader_parameter("glow_color", color)
	m.set_shader_parameter("intensity", intensity)
	m.set_shader_parameter("ring_radius", ring_radius)
	m.set_shader_parameter("speed", speed)
	m.set_shader_parameter("phase", phase)
	m.set_shader_parameter("fill", fill)
	return m

static func emissive(color: Color, energy: float = 1.5) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.albedo_color = color
	m.emission_enabled = true
	m.emission = color
	m.emission_energy_multiplier = energy
	m.roughness = 0.4
	return m

static func clear_cache() -> void:
	_cache.clear()
