class_name StyleW3
## World 3 (Clockwork Lab): dark moody glossy cutaway diorama with neon accents (REF4).
## All new material keys prefixed "w3_".

const FLOOR_Y := -0.55
const WALL_D := 10.0
const WALL_H := 6.0
const CYAN := Color("27e6ff")
const ORANGE := Color("ff7a2e")

static func styles() -> Dictionary:
	return {
		# machine parts tuned to read against the dark: bright, glossy, slightly emissive trim
		"brass": {"sh": "metal", "metal_color": Color("f0c25a"), "roughness_base": 0.24, "brush": 0.4},
		"brass_dark": {"sh": "metal", "metal_color": Color("a67c32"), "roughness_base": 0.35, "brush": 0.5},
		"copper": {"sh": "metal", "metal_color": Color("ee8a5e"), "roughness_base": 0.26, "brush": 0.4},
		"steel": {"sh": "metal", "metal_color": Color("c9d6e2"), "roughness_base": 0.26, "brush": 0.6},
		"teal": {"sh": "wood", "paint_color": Color("22a79f"), "paint_amount": 1.0, "grain_visibility": 0.1, "wear_strength": 0.35, "paint_roughness": 0.25, "clearcoat_amount": 0.9, "wood_light": Color("7a4a2c"), "wood_dark": Color("3a2214"), "seed": 14.0},
		"ivory": {"sh": "wood", "paint_color": Color("fbf1da"), "paint_amount": 1.0, "grain_visibility": 0.2, "wear_strength": 0.35, "paint_roughness": 0.25, "clearcoat_amount": 0.8, "wood_light": Color("7a4a2c"), "wood_dark": Color("3a2214"), "seed": 13.0},
		"darkwood": {"sh": "wood", "wood_light": Color("9a6238"), "wood_dark": Color("4a2c18"), "paint_amount": 0.0, "roughness_base": 0.4, "seed": 3.0, "clearcoat_amount": 0.4},
		"w3_floor": {"sh": "tile", "tile_color": Color("14171d"), "tile_color2": Color("191d25"), "grout_color": Color("1f3340"), "tile_size": 1.0, "grout": 0.02, "checker": 0.3, "gloss": 0.9, "ao_strength": 0.0},
		"w3_wall": {"sh": "std", "color": Color("1b1f27"), "rough": 0.35, "metal": 0.4},
		"w3_slab": {"sh": "std", "color": Color("3a4452"), "rough": 0.22, "metal": 0.3, "clearcoat": 1.0},
		"w3_cyan": {"sh": "emit", "color": CYAN, "energy": 2.6},
		"w3_orange": {"sh": "emit", "color": ORANGE, "energy": 2.4},
		"w3_red": {"sh": "emit", "color": Color("ff3d3d"), "energy": 2.2},
		"w3_screen": {"sh": "emit", "color": Color("1fb8d0"), "energy": 1.5},
		"w3_screen2": {"sh": "emit", "color": Color("ff9a3a"), "energy": 1.4},
		"w3_dark": {"sh": "std", "color": Color("0f1115"), "rough": 0.3, "metal": 0.6},
		"w3_cable": {"sh": "std", "color": Color("090a0d"), "rough": 0.5, "metal": 0.1},
	}

static func env() -> Dictionary:
	return {"top": Color("07090e"), "horizon": Color("0d1119"), "ground": Color("07080b"), "bottom": Color("050608"),
			"fog": Color("0a0e15"), "sun": Color("ffcf9a"), "sun_energy": 1.5, "ambient": 0.85, "fill": Color("8fb4d8")}

static func table() -> Dictionary:
	return {"style": "w3_floor", "uvs": 1.0}

static func _box(size: Vector3, style: String, pos: Vector3, r := 0.04) -> MeshInstance3D:
	var m := MeshInstance3D.new()
	m.mesh = MeshFactory.rounded_box(size, r, 2, Color.WHITE, 1.0).to_mesh(Materials.get_mat(style))
	m.position = pos
	m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	return m

static func _cyl(rad: float, h: float, style: String, pos: Vector3, rot := Vector3.ZERO, seg := 12) -> MeshInstance3D:
	var c := CylinderMesh.new()
	c.top_radius = rad
	c.bottom_radius = rad
	c.height = h
	c.radial_segments = seg
	c.rings = 1
	var m := MeshInstance3D.new()
	m.mesh = c
	m.material_override = Materials.get_mat(style)
	m.position = pos
	m.rotation = rot
	m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	return m

static func _lamp(root: Node3D, pos: Vector3, col: Color, energy: float, rng: float) -> void:
	var l := OmniLight3D.new()
	l.light_color = col
	l.light_energy = energy
	l.omni_range = rng
	l.shadow_enabled = false
	l.position = pos
	root.add_child(l)

## One wall: along = unit direction along the wall, out = unit normal into the room.
static func _wall(root: Node3D, origin: Vector3, along: Vector3, out: Vector3, len: float, lvl: int) -> void:
	var is_x := absf(along.x) > 0.5
	var thick := Vector3(len, WALL_H, 0.4) if is_x else Vector3(0.4, WALL_H, len)
	root.add_child(_box(thick, "w3_wall", origin + Vector3(0, WALL_H * 0.5, 0), 0.05))
	var o := origin + out * 0.25
	# neon accent lines along the wall
	var ls := Vector3(len * 0.9, 0.07, 0.07) if is_x else Vector3(0.07, 0.07, len * 0.9)
	root.add_child(_box(ls, "w3_cyan", o + Vector3(0, 0.25, 0), 0.02))
	if lvl >= 1:
		root.add_child(_box(ls, "w3_orange", o + Vector3(0, WALL_H - 0.4, 0), 0.02))
	# glowing screen quads
	var n := 2 if lvl < 1 else 4
	for k in n:
		var t := (float(k) - (n - 1) * 0.5) * 4.6
		var ss := Vector3(2.4, 1.3, 0.08) if is_x else Vector3(0.08, 1.3, 2.4)
		var st := "w3_screen" if k % 2 == 0 else "w3_screen2"
		var y := 2.3 + (0.7 if k % 2 == 1 else 0.0)
		root.add_child(_box(ss, "w3_dark", o + along * t + Vector3(0, y, 0), 0.04))
		var ss2 := Vector3(2.1, 1.0, 0.1) if is_x else Vector3(0.1, 1.0, 2.1)
		root.add_child(_box(ss2, st, o + along * t + out * 0.03 + Vector3(0, y, 0), 0.03))
	if lvl >= 1:
		# small red status dots
		for k in range(-3, 4):
			root.add_child(_box(Vector3(0.14, 0.14, 0.14), "w3_red", o + along * (k * 2.6) + Vector3(0, 1.0, 0), 0.03))

static func decor(q: Dictionary) -> Node3D:
	var lvl: int = int(q.get("decor_level", 1))
	var root := Node3D.new()
	root.name = "W3Lab"
	var span := 2.0 * WALL_D + 4.0
	_wall(root, Vector3(2.0, FLOOR_Y, -WALL_D), Vector3(1, 0, 0), Vector3(0, 0, 1), span, lvl)
	_wall(root, Vector3(-WALL_D, FLOOR_Y, 2.0), Vector3(0, 0, 1), Vector3(1, 0, 0), span, lvl)
	# lamp pools (few, unshadowed)
	_lamp(root, Vector3(-7, 3.5, -7), CYAN, 1.2, 9.0)
	if lvl >= 1:
		_lamp(root, Vector3(7, 3.5, -8), ORANGE, 1.2, 9.0)
		# hanging cables and gear silhouettes at a distance
		for i in 5:
			var x := -8.0 + i * 3.8
			root.add_child(_cyl(0.05, 4.0, "w3_cable", Vector3(x, FLOOR_Y + WALL_H - 2.0, -WALL_D + 0.9), Vector3.ZERO, 6))
		for g in [Vector3(-8.2, 0, -6.5), Vector3(-5.5, 0, -9.0)]:
			var gp: Vector3 = g + Vector3(0, FLOOR_Y + 0.15, 0)
			root.add_child(_cyl(1.1, 0.3, "w3_dark", gp, Vector3.ZERO, 16 if lvl >= 2 else 10))
			root.add_child(_cyl(0.3, 0.4, "w3_cyan", gp + Vector3(0, 0.1, 0), Vector3.ZERO, 8))
	return root
