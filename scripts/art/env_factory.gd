class_name EnvFactory
## Builds the lighting rig + environment + table "diorama stage" for each world.

static func sky_colors(world: int) -> Dictionary:
	var d := _sky_base(world)
	d.merge(WorldStyle.env(world), true)
	return d

static func _sky_base(world: int) -> Dictionary:
	match world:
		1: return {"top": Color("a9d8d6"), "horizon": Color("fff1d8"), "ground": Color("e6d2ad"), "bottom": Color("cdb48c"),
				"fog": Color("f7ead0"), "sun": Color("fff0d0"), "sun_energy": 1.25, "ambient": 0.9, "fill": Color("bfe0ff")}
		2: return {"top": Color("f9c4d8"), "horizon": Color("fff0f4"), "ground": Color("f6d3df"), "bottom": Color("e9b6c8"),
				"fog": Color("fde6ee"), "sun": Color("fff4f0"), "sun_energy": 1.0, "ambient": 0.6, "fill": Color("c8e6ff")}
		_: return {"top": Color("183b42"), "horizon": Color("5f8f88"), "ground": Color("26443f"), "bottom": Color("162b2d"),
				"fog": Color("1c3a3f"), "sun": Color("ffd9a0"), "sun_energy": 1.7, "ambient": 1.25, "fill": Color("7fd0d0")}

## Returns a Node3D containing WorldEnvironment, key + fill light, and the table.
static func build(world: int, q: Dictionary = {}) -> Node3D:
	var root := Node3D.new()
	root.name = "Stage"
	var c := sky_colors(world)
	var env := Environment.new()
	var sky := Sky.new()
	var sm := ProceduralSkyMaterial.new()
	sm.sky_top_color = c["top"]
	sm.sky_horizon_color = c["horizon"]
	sm.sky_curve = 0.18
	sm.ground_horizon_color = c["ground"]
	sm.ground_bottom_color = c["bottom"]
	sm.ground_curve = 0.1
	sm.sun_angle_max = 0.0
	sm.sun_curve = 0.01
	sky.sky_material = sm
	sky.radiance_size = Sky.RADIANCE_SIZE_128
	env.sky = sky
	env.background_mode = Environment.BG_SKY
	env.ambient_light_source = Environment.AMBIENT_SOURCE_SKY
	env.ambient_light_energy = c["ambient"]
	env.reflected_light_source = Environment.REFLECTION_SOURCE_SKY
	env.tonemap_mode = Environment.TONE_MAPPER_FILMIC
	env.tonemap_exposure = 1.0
	env.tonemap_white = 6.0
	var glow_on: bool = q.get("glow", true)
	env.glow_enabled = glow_on
	env.glow_intensity = 0.55
	env.glow_strength = 0.9
	env.glow_bloom = 0.04
	env.glow_hdr_threshold = 1.05
	env.glow_blend_mode = Environment.GLOW_BLEND_MODE_SCREEN
	env.adjustment_enabled = true
	env.adjustment_contrast = 1.05
	env.adjustment_saturation = 1.12
	env.fog_enabled = true
	env.fog_light_color = c["fog"]
	env.fog_density = 0.0045
	env.fog_sky_affect = 0.0
	var we := WorldEnvironment.new()
	we.environment = env
	root.add_child(we)
	# key light
	var sun := DirectionalLight3D.new()
	sun.name = "Key"
	sun.light_color = c["sun"]
	sun.light_energy = c["sun_energy"]
	sun.rotation_degrees = Vector3(-52, -38, 0)
	sun.shadow_enabled = q.get("shadows", true)
	sun.directional_shadow_mode = DirectionalLight3D.SHADOW_ORTHOGONAL
	sun.directional_shadow_max_distance = 40.0
	sun.shadow_bias = 0.03
	sun.shadow_normal_bias = 1.2
	sun.shadow_blur = 1.6
	sun.light_angular_distance = 0.5
	sun.sky_mode = DirectionalLight3D.SKY_MODE_LIGHT_ONLY
	root.add_child(sun)
	# soft fill from the opposite side, no shadows
	var fill := DirectionalLight3D.new()
	fill.name = "Fill"
	fill.light_color = c["fill"]
	fill.light_energy = 0.28
	fill.rotation_degrees = Vector3(-28, 140, 0)
	fill.shadow_enabled = false
	fill.sky_mode = DirectionalLight3D.SKY_MODE_LIGHT_ONLY
	root.add_child(fill)
	root.add_child(_table(world))
	var dec := WorldStyle.decor(world, q)
	if dec != null:
		root.add_child(dec)
	return root

static func _table(world: int) -> Node3D:
	var n := Node3D.new()
	n.name = "Table"
	var style := "wood"
	var uvs := 0.12
	match world:
		1:
			style = "table_wood"
			uvs = 0.3
		2:
			style = "tile_cream"
			uvs = 0.5
		_:
			style = "table_teal"
			uvs = 0.3
	var ov := WorldStyle.table(world)
	if ov.has("style"):
		style = ov["style"]
		uvs = float(ov.get("uvs", uvs))
	var md := MeshFactory.rounded_box(Vector3(400, 1.0, 400), 0.2, 2, Color.WHITE, uvs)
	var mi := MeshInstance3D.new()
	mi.mesh = md.to_mesh(Materials.get_mat(style))
	mi.position = Vector3(0, -0.55 - 0.5, 0)
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	n.add_child(mi)
	return n
