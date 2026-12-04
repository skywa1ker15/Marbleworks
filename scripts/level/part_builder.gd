class_name PartBuilder
## Pure geometry generation for level parts (no scene nodes). Everything is in WORLD coordinates.
## A PartGeo holds visual MeshData per material style plus collision MeshData and bookkeeping.

class PartGeo:
	var visuals: Array = []         # [{style:String, md:MeshData}]
	var collision: Array = []       # [MeshData]
	var surface: StringName = &"wood"
	var path: PathSamples = null
	var track_hw: float = MeshFactory.TRACK_HW
	var support := false
	var support_style := ""
	var bounds := AABB()
	var meta: Dictionary = {}

	func add_visual(style: String, md: MeshData) -> void:
		if md == null or md.is_empty():
			return
		for e in visuals:
			if e["style"] == style:
				(e["md"] as MeshData).append(md)
				return
		var m := MeshData.new()
		m.append(md)
		visuals.append({"style": style, "md": m})

	func add_collision(md: MeshData) -> void:
		if md and not md.is_empty():
			collision.append(md)

	func merge(o: PartGeo) -> void:
		for e in o.visuals:
			add_visual(e["style"], e["md"])
		collision.append_array(o.collision)

	func compute_bounds() -> AABB:
		var first := true
		var bb := AABB()
		for e in visuals:
			var a: AABB = (e["md"] as MeshData).aabb()
			bb = a if first else bb.merge(a)
			first = false
		bounds = bb
		return bb

	func transform_all_visuals(xf: Transform3D) -> void:
		for e in visuals:
			e["md"] = (e["md"] as MeshData).transformed(xf)

	func transform_all(xf: Transform3D) -> void:
		for e in visuals:
			e["md"] = (e["md"] as MeshData).transformed(xf)
		for i in collision.size():
			collision[i] = (collision[i] as MeshData).transformed(xf)

static func v3(a) -> Vector3:
	if a is Vector3:
		return a
	return Vector3(float(a[0]), float(a[1]), float(a[2]))

static func yaw_from(d: Dictionary) -> float:
	## Direction → yaw (radians) so that local +X maps onto the direction.
	if d.has("dir"):
		var dd = d["dir"]
		return atan2(-float(dd[1]), float(dd[0]))
	return deg_to_rad(float(d.get("rot", 0.0)))

static func default_surface(style: String) -> StringName:
	match style:
		"brass", "brass_dark", "copper", "steel", "chrome": return &"metal"
		"glass", "glass_teal", "glass_pink", "frosted": return &"glass"
		"rubber": return &"rubber"
		"ceramic", "ceramic_pink", "tile_pink", "tile_cream", "tile_blue": return &"ceramic"
	return &"wood"

static func support_style_for(style: String) -> String:
	match style:
		"rose", "pink", "sky", "sky_deep", "icing", "tile_pink": return "chrome"
		"brass", "brass_dark", "ivory", "teal", "copper", "darkwood": return "brass_dark"
	return "wood_dark"

# ----------------------------------------------------------------------------- dispatch
static func build(d: Dictionary) -> PartGeo:
	match str(d.get("t", "")):
		"track": return build_track(d)
		"plate": return build_plate(d)
		"block": return build_block(d)
		"post": return build_post(d)
		"bumper": return build_bumper(d)
		"gateframe": return build_gate_frame(d)
		"gatebars": return build_gate_bars(d)
	push_warning("PartBuilder: unknown part type %s" % str(d.get("t")))
	return PartGeo.new()

# ----------------------------------------------------------------------------- track
static func build_track(d: Dictionary) -> PartGeo:
	var g := PartGeo.new()
	var style: String = d.get("style", "turq")
	var rail: String = d.get("rail", "both")
	var rl := rail == "both" or rail == "left"
	var rr := rail == "both" or rail == "right"
	var hw: float = float(d.get("hw", MeshFactory.TRACK_HW))
	var tube: bool = d.get("tube", false)
	var path := PathSamples.from_waypoints(d["pts"], float(d.get("r", 0.9)), float(d.get("ds", 0.14)), float(d.get("smooth", 0.6)))
	g.path = path
	g.track_hw = hw
	g.surface = StringName(d.get("surface", String(default_surface(tube_style(style, tube)))))
	g.support = d.get("support", not tube)
	g.support_style = d.get("support_style", support_style_for(style))
	if path.size() < 2:
		return g
	var coll_ds_path := path
	if tube:
		var rin: float = float(d.get("tube_r", 0.36))
		g.add_visual(d.get("tube_style", "glass"), MeshFactory.tube_mesh(path, rin, 0.045, 20))
		g.add_collision(MeshFactory.tube_collision(coll_ds_path, rin, 20))
		# metal collars every ~2.4 m + both ends
		var n_col := maxi(2, int(path.length / 2.4) + 1)
		for i in n_col:
			var dist := path.length * float(i) / float(n_col - 1)
			dist = clampf(dist, 0.1, path.length - 0.1)
			var sl := path.slice(dist - 0.09, dist + 0.09)
			g.add_visual(d.get("collar_style", "chrome"), MeshFactory.tube_mesh(sl, rin + 0.045, 0.06, 20, rin))
		# tubes get a visible floor line so the marble silhouette reads: thin saddle strip
	else:
		g.add_visual(style, MeshFactory.track_mesh(path, rl, rr, hw))
		g.add_collision(MeshFactory.track_collision(path, rl, rr, hw))
		if d.get("collars", true):
			var cs: String = d.get("collar_style", "brass" if style in ["teal", "ivory", "darkwood", "brass", "brass_dark"] else ("chrome" if style in ["rose", "pink", "sky", "sky_deep", "icing"] else "steel"))
			_add_collar(g, path, 0.0, hw, rl, rr, cs)
			_add_collar(g, path, path.length - 0.16, hw, rl, rr, cs)
	g.compute_bounds()
	return g

static func tube_style(style: String, tube: bool) -> String:
	return "glass" if tube else style

static func _add_collar(g: PartGeo, path: PathSamples, d0: float, hw: float, rl: bool, rr: bool, style: String) -> void:
	var sl := path.slice(maxf(d0, 0.0), minf(d0 + 0.16, path.length))
	if sl.size() < 2:
		return
	var prof := MeshFactory.track_profile(rl, rr, hw + 0.035, MeshFactory.TRACK_RT + 0.0, MeshFactory.TRACK_RH + 0.035, MeshFactory.TRACK_FT + 0.035)
	var md := MeshFactory.extrude(sl, prof, true)
	g.add_visual(style, md)
	# bolts on the outer rail faces
	var mid := sl.size() / 2
	var U: Vector3 = sl.up[mid]
	var T: Vector3 = sl.tan[mid]
	var Rt: Vector3 = T.cross(U).normalized()
	var bolt := MeshFactory.dome_bolt(0.042, 0.035, 8)
	var xo := hw + MeshFactory.TRACK_RT + 0.035
	for side in [-1.0, 1.0]:
		if (side < 0 and not rl) or (side > 0 and not rr):
			continue
		var p: Vector3 = sl.pos[mid] + Rt * (xo * side) + U * 0.2
		# dome points along +Y in local space; rotate so +Y → outward (Rt*side)
		var out: Vector3 = (Rt * side).normalized()
		var axis := Vector3.UP.cross(out)
		var ang := Vector3.UP.angle_to(out)
		var b: Basis = Basis.IDENTITY if axis.length() < 1e-4 else Basis(axis.normalized(), ang)
		g.add_visual("steel" if style != "brass" else "brass_dark", bolt.transformed(Transform3D(b, p)))

# ----------------------------------------------------------------------------- plate (flat platform with optional rails)
## {t:plate, pos:[x,y,z] centre of the top surface, size:[sx,sz], dir/rot, rails:"nesw" subset (local sides: n=-z, s=+z, e=+x, w=-x), open:{side:[a,b]}, style, thick}
static func build_plate(d: Dictionary) -> PartGeo:
	var g := PartGeo.new()
	var style: String = d.get("style", "turq")
	var pos := v3(d["pos"])
	var sz = d.get("size", [1.6, 1.6])
	var sx := float(sz[0])
	var sz_ := float(sz[1])
	var thick: float = float(d.get("thick", 0.16))
	var rails: String = d.get("rails", "")
	var openings: Dictionary = d.get("open", {})
	var xf := Transform3D(Basis(Vector3.UP, yaw_from(d)), pos)
	g.surface = StringName(d.get("surface", String(default_surface(style))))
	g.support = d.get("support", false)
	g.support_style = support_style_for(style)
	var slab := MeshFactory.rounded_box(Vector3(sx, thick, sz_), 0.045, 3, Color.WHITE, 1.0)
	g.add_visual(style, slab.transformed(Transform3D(Basis.IDENTITY, Vector3(0, -thick * 0.5, 0))))
	var coll := MeshData.new()
	_add_box_collision(coll, Vector3(sx, thick, sz_), Vector3(0, -thick * 0.5, 0))
	var rt := MeshFactory.TRACK_RT
	var rh := MeshFactory.TRACK_RH
	for side in ["n", "s", "e", "w"]:
		if not rails.contains(side):
			continue
		var along_x: bool = (side == "n" or side == "s")       # rail runs along local X
		var length := sx if along_x else sz_
		var centre_off := Vector3.ZERO
		match side:
			"n": centre_off = Vector3(0, rh * 0.5, -(sz_ * 0.5 - rt * 0.5))
			"s": centre_off = Vector3(0, rh * 0.5, (sz_ * 0.5 - rt * 0.5))
			"e": centre_off = Vector3((sx * 0.5 - rt * 0.5), rh * 0.5, 0)
			"w": centre_off = Vector3(-(sx * 0.5 - rt * 0.5), rh * 0.5, 0)
		var segs: Array = [[-length * 0.5, length * 0.5]]
		if openings.has(side):
			var o = openings[side]
			var a := float(o[0])
			var b := float(o[1])
			segs = []
			if a > -length * 0.5 + 0.05: segs.append([-length * 0.5, a])
			if b < length * 0.5 - 0.05: segs.append([b, length * 0.5])
		for sg in segs:
			var l: float = sg[1] - sg[0]
			var mid: float = (sg[0] + sg[1]) * 0.5
			var size_v := Vector3(l, rh, rt) if along_x else Vector3(rt, rh, l)
			var off := centre_off + (Vector3(mid, 0, 0) if along_x else Vector3(0, 0, mid))
			g.add_visual(style, MeshFactory.rounded_box(size_v, 0.05, 3).transformed(Transform3D(Basis.IDENTITY, off)))
			_add_box_collision(coll, size_v, off)
	g.add_collision(coll.transformed(xf))
	g.transform_all_visuals(xf)
	g.compute_bounds()
	return g

static func _add_box_collision(m: MeshData, size: Vector3, off: Vector3) -> void:
	var h := size * 0.5
	var ps := [Vector3(-h.x, -h.y, -h.z), Vector3(h.x, -h.y, -h.z), Vector3(h.x, h.y, -h.z), Vector3(-h.x, h.y, -h.z),
		Vector3(-h.x, -h.y, h.z), Vector3(h.x, -h.y, h.z), Vector3(h.x, h.y, h.z), Vector3(-h.x, h.y, h.z)]
	var q := [[0, 1, 2, 3], [5, 4, 7, 6], [4, 0, 3, 7], [1, 5, 6, 2], [3, 2, 6, 7], [4, 5, 1, 0]]
	for f in q:
		var base := m.vertex_count()
		for k in 4:
			m.add_vertex(ps[f[k]] + off, Vector3.UP)
		m.idx.append_array([base, base + 1, base + 2, base, base + 2, base + 3])

# ----------------------------------------------------------------------------- block / post / bumper
static func build_block(d: Dictionary) -> PartGeo:
	var g := PartGeo.new()
	var style: String = d.get("style", "wood")
	var sz := v3(d["size"])
	var pos := v3(d["pos"])   # centre
	var xf := Transform3D(Basis(Vector3.UP, yaw_from(d)), pos)
	g.surface = StringName(d.get("surface", String(default_surface(style))))
	var rr: float = float(d.get("round", 0.06))
	g.add_visual(style, MeshFactory.rounded_box(sz, rr, 3, Color.WHITE, 1.0).transformed(xf))
	if d.get("solid", true):
		var cm := MeshData.new()
		_add_box_collision(cm, sz, Vector3.ZERO)
		g.add_collision(cm.transformed(xf))
	g.compute_bounds()
	return g

static func build_post(d: Dictionary) -> PartGeo:
	## vertical cylinder between y0 and y1 at pos[x,z]
	var g := PartGeo.new()
	var style: String = d.get("style", "wood_dark")
	var p := v3(d["pos"])
	var h: float = float(d.get("h", 1.0))
	var r: float = float(d.get("r", 0.09))
	g.add_visual(style, MeshFactory.cylinder(r, h, 14, 0.015).transformed(Transform3D(Basis.IDENTITY, p)))
	if d.get("solid", false):
		var cm := MeshData.new()
		_add_box_collision(cm, Vector3(r * 1.8, h, r * 1.8), Vector3(p.x, p.y + h * 0.5, p.z))
		g.add_collision(cm)
	g.compute_bounds()
	return g

static func build_bumper(d: Dictionary) -> PartGeo:
	## round peg the marble bounces off (solid cylinder collision as 12-gon prism)
	var g := PartGeo.new()
	var style: String = d.get("style", "rubber")
	var p := v3(d["pos"])
	var r: float = float(d.get("r", 0.22))
	var h: float = float(d.get("h", 0.6))
	g.surface = &"rubber"
	g.add_visual(style, MeshFactory.cylinder(r, h, 20, 0.04).transformed(Transform3D(Basis.IDENTITY, p)))
	g.add_visual("brass", MeshFactory.cylinder(r * 0.6, 0.05, 16, 0.015).transformed(Transform3D(Basis.IDENTITY, p + Vector3(0, h, 0))))
	var cm := MeshFactory.cylinder(r, h, 12, 0.0).transformed(Transform3D(Basis.IDENTITY, p))
	g.add_collision(cm)
	g.compute_bounds()
	return g

# ----------------------------------------------------------------------------- gates
## Static frame: two posts + lintel. {pos: floor centre at the gate, dir/rot, width (inner), height}
static func build_gate_frame(d: Dictionary) -> PartGeo:
	var g := PartGeo.new()
	var style: String = d.get("frame_style", d.get("style", "wood"))
	var pos := v3(d["pos"])
	var w: float = float(d.get("width", 2.0 * (MeshFactory.TRACK_HW + MeshFactory.TRACK_RT)))
	var h: float = float(d.get("height", 0.95))
	var xf := Transform3D(Basis(Vector3.UP, yaw_from(d)), pos)
	var pw := 0.13
	for s in [-1.0, 1.0]:
		g.add_visual(style, MeshFactory.rounded_box(Vector3(0.22, h + 0.2, pw), 0.04, 3).transformed(xf * Transform3D(Basis.IDENTITY, Vector3(0, (h + 0.2) * 0.5 - 0.1, s * (w * 0.5 + pw * 0.5)))))
	g.add_visual(style, MeshFactory.rounded_box(Vector3(0.26, 0.14, w + pw * 2.0 + 0.04), 0.05, 3).transformed(xf * Transform3D(Basis.IDENTITY, Vector3(0, h + 0.17, 0))))
	g.add_visual("brass", MeshFactory.dome_bolt(0.04, 0.03, 8).transformed(xf * Transform3D(Basis(Vector3.BACK, deg_to_rad(90)), Vector3(0.13, h + 0.17, 0))))
	var cm := MeshData.new()
	for s in [-1.0, 1.0]:
		_add_box_collision(cm, Vector3(0.22, h + 0.2, pw), Vector3(0, (h + 0.2) * 0.5 - 0.1, s * (w * 0.5 + pw * 0.5)))
	g.add_collision(cm.transformed(xf))
	g.compute_bounds()
	return g

## Moving part: bars (visual) + blocking slab (collision) in world coords at the closed pose.
static func build_gate_bars(d: Dictionary) -> PartGeo:
	var g := PartGeo.new()
	var style: String = d.get("bar_style", "brass" if d.get("style", "wood") in ["teal", "ivory", "darkwood", "brass"] else ("chrome" if d.get("style", "wood") in ["rose", "pink", "sky", "icing"] else "wood_dark"))
	var pos := v3(d["pos"])
	var w: float = float(d.get("width", 2.0 * (MeshFactory.TRACK_HW + MeshFactory.TRACK_RT)))
	var h: float = float(d.get("height", 0.95))
	var xf := Transform3D(Basis(Vector3.UP, yaw_from(d)), pos)
	var n := maxi(3, int(round(w / 0.17)))
	for i in n:
		var z := lerpf(-w * 0.5 + 0.09, w * 0.5 - 0.09, float(i) / float(n - 1))
		g.add_visual(style, MeshFactory.cylinder(0.035, h, 10, 0.012).transformed(xf * Transform3D(Basis.IDENTITY, Vector3(0, 0.02, z))))
	g.add_visual(style, MeshFactory.rounded_box(Vector3(0.09, 0.09, w), 0.03, 2).transformed(xf * Transform3D(Basis.IDENTITY, Vector3(0, h * 0.78, 0))))
	g.add_visual(style, MeshFactory.rounded_box(Vector3(0.09, 0.09, w), 0.03, 2).transformed(xf * Transform3D(Basis.IDENTITY, Vector3(0, h * 0.25, 0))))
	var cm := MeshData.new()
	_add_box_collision(cm, Vector3(0.1, h + 0.02, w), Vector3(0, h * 0.5 + 0.02, 0))
	g.add_collision(cm.transformed(xf))
	g.surface = &"metal" if style in ["brass", "chrome"] else &"wood"
	g.compute_bounds()
	return g
