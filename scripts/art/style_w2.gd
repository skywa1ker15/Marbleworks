class_name StyleW2
## World 2 (Sweet Factory): pink ceramic-tiled factory room. All new material keys prefixed "w2_".

const FLOOR_Y := -0.55
const WALL_D := 11.0
const WALL_H := 9.0

static func styles() -> Dictionary:
	return {
		# conveyor / enamel tuning: lighter, glossier candy paint
		"pink": {"sh": "wood", "paint_color": Color("f6a9c2"), "paint_amount": 1.0, "grain_visibility": 0.0, "wear_strength": 0.1, "paint_roughness": 0.18, "clearcoat_amount": 0.8, "seed": 9.0},
		"rose": {"sh": "wood", "paint_color": Color("ee94b0"), "paint_amount": 1.0, "grain_visibility": 0.0, "wear_strength": 0.1, "paint_roughness": 0.18, "clearcoat_amount": 0.8, "seed": 8.0},
		"sky": {"sh": "wood", "paint_color": Color("a9cbe0"), "paint_amount": 1.0, "grain_visibility": 0.0, "wear_strength": 0.1, "paint_roughness": 0.2, "clearcoat_amount": 0.7, "seed": 10.0},
		"icing": {"sh": "wood", "paint_color": Color("fff4ec"), "paint_amount": 1.0, "grain_visibility": 0.0, "wear_strength": 0.08, "paint_roughness": 0.2, "clearcoat_amount": 0.7, "seed": 12.0},
		"glass": {"sh": "glass", "tint": Color("e4f6f8"), "alpha_base": 0.05},
		"w2_floor": {"sh": "tile", "tile_color": Color("f6b4c8"), "tile_color2": Color("f9c4d4"), "grout_color": Color("fffaf6"), "tile_size": 0.8, "grout": 0.045, "checker": 0.35, "gloss": 0.7, "ao_strength": 0.0},
		"w2_wall": {"sh": "tile", "tile_color": Color("f2a6bd"), "tile_color2": Color("f6b6c9"), "grout_color": Color("fff6f2"), "tile_size": 0.9, "grout": 0.05, "checker": 0.25, "gloss": 0.6, "ao_strength": 0.0},
		"w2_slab": {"sh": "std", "color": Color("aebfd6"), "rough": 0.1, "metal": 0.0, "clearcoat": 1.0},
		"w2_pipe": {"sh": "std", "color": Color("e6ecf0"), "rough": 0.3, "metal": 0.35},
		"w2_collar": {"sh": "std", "color": Color("3a4048"), "rough": 0.35, "metal": 0.8},
		"w2_housing": {"sh": "std", "color": Color("8fa3b8"), "rough": 0.4, "metal": 0.2},
		"w2_vent": {"sh": "std", "color": Color("5e6e80"), "rough": 0.5, "metal": 0.3},
		"w2_steel": {"sh": "std", "color": Color("d8dee4"), "rough": 0.25, "metal": 0.7},
		"w2_strip": {"sh": "emit", "color": Color("fff3e0"), "energy": 2.2},
	}

static func env() -> Dictionary:
	return {"top": Color("fbe6ec"), "horizon": Color("fffaf6"), "ground": Color("fbeef1"), "bottom": Color("f4dde5"),
			"fog": Color("fde8ee"), "sun": Color("fff6ec"), "sun_energy": 0.8, "ambient": 0.5, "fill": Color("ffe3ee")}

static func table() -> Dictionary:
	return {"style": "w2_floor", "uvs": 1.0}

static func _mi(mesh: Mesh, style: String, pos: Vector3, rot := Vector3.ZERO) -> MeshInstance3D:
	var m := MeshInstance3D.new()
	m.mesh = mesh
	m.material_override = Materials.get_mat(style)
	m.position = pos
	m.rotation = rot
	m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	return m

static func _box(size: Vector3, style: String, pos: Vector3, r := 0.04) -> MeshInstance3D:
	var mi := _mi(MeshFactory.rounded_box(size, r, 2, Color.WHITE, 1.0).to_mesh(Materials.get_mat(style)), style, pos)
	mi.material_override = null
	return mi

static func _cyl(rad: float, h: float, style: String, pos: Vector3, rot := Vector3.ZERO) -> MeshInstance3D:
	var c := CylinderMesh.new()
	c.top_radius = rad
	c.bottom_radius = rad
	c.height = h
	c.radial_segments = 10
	c.rings = 1
	return _mi(c, style, pos, rot)

## Adds pipes / strips / props along one wall. along = unit direction of the wall, out = unit normal into the room.
static func _dress_wall(root: Node3D, origin: Vector3, along: Vector3, out: Vector3, len: float, lvl: int) -> void:
	var rotz := Vector3(0, 0, PI * 0.5) if absf(along.x) > 0.5 else Vector3(PI * 0.5, 0, PI * 0.5)
	# horizontal pipes with dark collars
	var heights := [2.2, 3.0] if lvl >= 1 else [2.6]
	for hy in heights:
		var p := origin + out * 0.35 + Vector3(0, hy, 0)
		root.add_child(_cyl(0.13, len, "w2_pipe", p, rotz))
		if lvl >= 1:
			for k in range(-3, 4):
				root.add_child(_cyl(0.18, 0.18, "w2_collar", p + along * (k * 3.4), rotz))
	# glowing strip lights
	var n := 3 if lvl >= 1 else 2
	for k in n:
		var t := (float(k) - (n - 1) * 0.5) * 7.0
		var sz := Vector3(3.2, 0.12, 0.12) if absf(along.x) > 0.5 else Vector3(0.12, 0.12, 3.2)
		root.add_child(_box(sz, "w2_strip", origin + along * t + out * 0.3 + Vector3(0, 5.6, 0), 0.05))
	if lvl < 1:
		return
	# blue-grey housings with vents
	for k in [-1, 1]:
		var t: float = k * 6.0
		var hs := Vector3(2.6, 3.2, 1.4) if absf(along.x) > 0.5 else Vector3(1.4, 3.2, 2.6)
		root.add_child(_box(hs, "w2_housing", origin + along * t + out * 0.9 + Vector3(0, 1.6, 0), 0.12))
		var vs := Vector3(1.6, 0.9, 0.1) if absf(along.x) > 0.5 else Vector3(0.1, 0.9, 1.6)
		root.add_child(_box(vs, "w2_vent", origin + along * t + out * 1.62 + Vector3(0, 2.1, 0), 0.03))

static func decor(q: Dictionary) -> Node3D:
	var lvl: int = int(q.get("decor_level", 1))
	var root := Node3D.new()
	root.name = "W2Room"
	var span := 2.0 * WALL_D + 4.0
	# back wall (along x) and left wall (along z) form the corner
	var wa := _box(Vector3(span, WALL_H, 0.4), "w2_wall", Vector3(2.0, FLOOR_Y + WALL_H * 0.5, -WALL_D), 0.05)
	var wb := _box(Vector3(0.4, WALL_H, span), "w2_wall", Vector3(-WALL_D, FLOOR_Y + WALL_H * 0.5, 2.0), 0.05)
	root.add_child(wa)
	root.add_child(wb)
	# skirting
	root.add_child(_box(Vector3(span, 0.35, 0.5), "w2_slab", Vector3(2.0, FLOOR_Y + 0.17, -WALL_D + 0.3), 0.06))
	root.add_child(_box(Vector3(0.5, 0.35, span), "w2_slab", Vector3(-WALL_D + 0.3, FLOOR_Y + 0.17, 2.0), 0.06))
	_dress_wall(root, Vector3(0, FLOOR_Y, -WALL_D + 0.2), Vector3(1, 0, 0), Vector3(0, 0, 1), span - 2.0, lvl)
	_dress_wall(root, Vector3(-WALL_D + 0.2, FLOOR_Y, 0), Vector3(0, 0, 1), Vector3(1, 0, 0), span - 2.0, lvl)
	# floor props outside the play area
	if lvl >= 1:
		var props := [Vector3(-8.5, 0, -7.5), Vector3(-6.0, 0, -9.6), Vector3(-9.6, 0, -4.5)]
		for i in props.size():
			var p: Vector3 = props[i] + Vector3(0, FLOOR_Y, 0)
			if i == 1:
				var bowl := SphereMesh.new()
				bowl.radius = 0.8
				bowl.height = 1.0
				bowl.radial_segments = 14
				bowl.rings = 5
				bowl.is_hemisphere = true
				root.add_child(_mi(bowl, "w2_steel", p + Vector3(0, 0.5, 0), Vector3(PI, 0, 0)))
			else:
				root.add_child(_cyl(0.55, 1.5, "w2_steel", p + Vector3(0, 0.75, 0)))
				root.add_child(_cyl(0.58, 0.12, "w2_collar", p + Vector3(0, 1.5, 0)))
	return root
