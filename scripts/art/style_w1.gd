class_name StyleW1
## World 1 (Wooden Wonders) art direction hooks. Owned by the World 1 art pass.
## Look: light natural-wood tabletop, chunky half-wood / half-painted track, soft grey-cream backdrop.

const TURQ := Color("35bdb0")
const MINT_C := Color("b4e8d2")
const CREAM_C := Color("f7e7a8")
const WOOD_L := Color("e8c391")
const WOOD_M := Color("cf9a62")

## Extra/override material styles (merged into Materials._styles()).
static func styles() -> Dictionary:
	var painted := {"sh": "wood", "wood_light": WOOD_L, "wood_dark": WOOD_M, "paint_amount": 1.0,
		"grain_visibility": 0.8, "wear_strength": 1.1, "paint_roughness": 0.34, "clearcoat_amount": 0.25, "roughness_base": 0.5}
	var d := {}
	d["turq"] = painted.merged({"paint_color": TURQ, "seed": 4.0})
	d["mint"] = painted.merged({"paint_color": MINT_C, "seed": 5.0})
	d["cream"] = painted.merged({"paint_color": CREAM_C, "seed": 6.0})
	d["wood"] = {"sh": "wood", "wood_light": WOOD_L, "wood_dark": WOOD_M, "paint_amount": 0.0, "roughness_base": 0.5,
		"clearcoat_amount": 0.0, "grain_scale": 8.0, "seed": 1.0}
	d["wood_dark"] = {"sh": "wood", "wood_light": Color("c48a54"), "wood_dark": Color("9a6438"), "paint_amount": 0.0,
		"roughness_base": 0.5, "clearcoat_amount": 0.0, "grain_scale": 8.0, "seed": 2.0}
	d["w1_table"] = {"sh": "wood", "wood_light": Color("e2b985"), "wood_dark": Color("c48f58"), "paint_amount": 0.0,
		"grain_scale": 55.0, "grain_stretch": 0.02, "roughness_base": 0.62, "clearcoat_amount": 0.0, "ao_strength": 0.0, "seed": 31.0}
	d["w1_slab"] = {"sh": "wood", "wood_light": Color("c9955c"), "wood_dark": Color("a8743f"), "paint_amount": 0.0,
		"grain_scale": 14.0, "grain_stretch": 0.06, "roughness_base": 0.55, "clearcoat_amount": 0.0, "seed": 32.0}
	d["w1_wire"] = {"sh": "metal", "metal_color": Color("c9cdd0"), "roughness_base": 0.25, "brush": 0.3}
	return d

## Overrides for EnvFactory.sky_colors(world) (any subset of keys: top horizon ground bottom fog sun sun_energy ambient fill).
static func env() -> Dictionary:
	return {"top": Color("c9cdd0"), "horizon": Color("e6e2da"), "ground": Color("d8d2c6"), "bottom": Color("bdb8ae"),
		"fog": Color("e4e0d8"), "sun": Color("fff0dc"), "sun_energy": 1.0, "ambient": 0.78, "fill": Color("dfe8f0")}

## Table description: {style:String, uvs:float} (return {} to keep the default).
static func table() -> Dictionary:
	return {"style": "w1_table", "uvs": 1.0}

static func _mi(md: MeshData, style: String, pos: Vector3, parent: Node3D, rot_y := 0.0) -> MeshInstance3D:
	var m := MeshInstance3D.new()
	m.mesh = md.to_mesh(Materials.get_mat(style))
	m.position = pos
	m.rotation.y = rot_y
	parent.add_child(m)
	return m

## Optional extra scenery added to the Stage (props around the machine). q = Quality.get_params().
static func decor(q: Dictionary) -> Node3D:
	var lvl := int(q.get("decor_level", 1))
	if lvl <= 0:
		return null
	var root := Node3D.new()
	root.name = "W1Decor"
	var rng := RandomNumberGenerator.new()
	rng.seed = 1001
	var n_dowel := 3 if lvl == 1 else 5
	var n_badge := 2 if lvl == 1 else 4
	var n_panel := 1 if lvl == 1 else 3
	# stacked dowels (lying wooden cylinders)
	for i in n_dowel:
		var a := TAU * (float(i) / n_dowel) + 0.4
		var r := rng.randf_range(9.0, 12.0)
		var c := Vector3(cos(a) * r, 0.0, sin(a) * r)
		var rot := rng.randf() * PI
		for k in 3:
			var h := 0.0
			var off := Vector3((k - 1) * 0.5, 0.0, 0.0)
			if k == 2:
				off = Vector3(0.0, 0.0, 0.0)
				h = 0.4
			var md := MeshFactory.cylinder(0.25, 2.2, 14, 0.03)
			var node := _mi(md, "wood" if k != 1 else "turq", Vector3.ZERO, root, rot)
			node.rotation = Vector3(0, rot, PI * 0.5)
			node.position = c + (off + Vector3(1.1, 0, 0)).rotated(Vector3.UP, rot) + Vector3(0, 0.25 + h, 0)
	# perforated panels: cream slab with dark hole discs
	for i in n_panel:
		var a := TAU * (float(i) + 0.5) / n_panel + 1.1
		var r := rng.randf_range(10.0, 13.0)
		var c := Vector3(cos(a) * r, 0.0, sin(a) * r)
		var rot := -a
		var holder := Node3D.new()
		holder.position = c
		holder.rotation.y = rot
		root.add_child(holder)
		_mi(MeshFactory.rounded_box(Vector3(2.4, 0.3, 1.6), 0.08, 3, Color.WHITE, 0.6), "cream", Vector3(0, 0, 0), holder)
		var hole := MeshFactory.cylinder(0.11, 0.04, 10, 0.01).to_mesh(Materials.get_mat("darkwood"))
		for ix in 5:
			for iz in 3:
				var h := MeshInstance3D.new()
				h.mesh = hole
				h.position = Vector3(-0.8 + ix * 0.4, 0.3, -0.5 + iz * 0.5)
				holder.add_child(h)
	# round turquoise button badges on thin stems
	for i in n_badge:
		var a := TAU * (float(i) + 0.2) / n_badge + 2.3
		var r := rng.randf_range(8.5, 12.5)
		var c := Vector3(cos(a) * r, 0.0, sin(a) * r)
		_mi(MeshFactory.cylinder(0.05, 1.3, 8, 0.01), "w1_wire", c, root)
		_mi(MeshFactory.cylinder(0.4, 0.14, 20, 0.04), "turq", c + Vector3(0, 1.3, 0), root)
		_mi(MeshFactory.cylinder(0.22, 0.05, 16, 0.015), "cream", c + Vector3(0, 1.44, 0), root)
	return root
