class_name LevelBuilder
extends RefCounted
## Turns a level definition into scene nodes: static parts (batched per material style), supports, diorama base,
## goal cup, gems, start pad and mechanisms. See docs/LEVELS.md for the DSL.

const MECH_TYPES := {
	"mover": "res://scripts/mech/mover.gd", "switch": "res://scripts/mech/switch_mech.gd",
	"conveyor": "res://scripts/mech/conveyor.gd", "kicker": "res://scripts/mech/kicker.gd",
	"magnet": "res://scripts/mech/magnet_mech.gd", "seq": "res://scripts/mech/seq_mech.gd",
}

class Result:
	var root: Node3D
	var mechs: Dictionary = {}
	var mech_list: Array = []
	var gems: Array = []          # [{node, pos, taken}]
	var goal_pos := Vector3.ZERO
	var goal_r := 0.5
	var goal_glow: MeshInstance3D
	var start_pos := Vector3.ZERO
	var bounds := AABB()
	var kill_y := -1.0

static func build(def: Dictionary, level: Node) -> Result:
	var r := Result.new()
	r.root = Node3D.new()
	r.root.name = "Machine"
	level.add_child(r.root)
	var bounds := AABB()
	var have := false
	var merged: Dictionary = {}       # surface -> MeshData (collision)
	var vis: Dictionary = {}          # style -> MeshData
	var support_geos: Array = []
	for pd in def.get("parts", []):
		var g := PartBuilder.build(pd)
		for e in g.visuals:
			if not vis.has(e["style"]):
				vis[e["style"]] = MeshData.new()
			(vis[e["style"]] as MeshData).append(e["md"])
		for cm in g.collision:
			var s := String(g.surface)
			if not merged.has(s):
				merged[s] = MeshData.new()
			(merged[s] as MeshData).append(cm)
		if g.support and g.path != null:
			support_geos.append(g)
		var bb := g.compute_bounds()
		if bb.size != Vector3.ZERO:
			bounds = bb if not have else bounds.merge(bb)
			have = true
	# supports
	for g in support_geos:
		_add_supports(g, vis)
	for style in vis.keys():
		var mi := MeshInstance3D.new()
		mi.mesh = (vis[style] as MeshData).to_mesh(Materials.get_mat(style))
		r.root.add_child(mi)
	for s in merged.keys():
		var sb := MechBase.make_static_body(StringName(s))
		var cs := CollisionShape3D.new()
		cs.shape = (merged[s] as MeshData).trimesh_shape()
		sb.add_child(cs)
		r.root.add_child(sb)
	# mechanisms
	for md in def.get("mechs", []):
		var t := str(md.get("t", "mover"))
		var scr = load(MECH_TYPES[t]) if MECH_TYPES.has(t) else null
		if scr == null:
			push_warning("unknown mech type " + t)
			continue
		var m: MechBase = scr.new()
		r.root.add_child(m)
		m.setup(md, level)
		r.mechs[m.mech_id] = m
		r.mech_list.append(m)
		if md.has("pos") and not (m is MoverMech):
			var pp := PartBuilder.v3(md["pos"])
			bounds = AABB(pp, Vector3.ZERO) if not have else bounds.expand(pp)
			bounds = bounds.expand(pp + Vector3(0, 0.5, 0))
			have = true
		if m is MoverMech or m is ConveyorMech:
			var a := _mech_bounds(md)
			if a.size != Vector3.ZERO:
				bounds = a if not have else bounds.merge(a)
				have = true
	# start / goal
	var st: Dictionary = def["start"]
	r.start_pos = PartBuilder.v3(st["pos"])
	bounds = bounds.expand(r.start_pos + Vector3(0, 0.5, 0))
	var gd: Dictionary = def["goal"]
	r.goal_pos = PartBuilder.v3(gd["pos"])
	r.goal_r = float(gd.get("r", 0.5))
	_build_goal(r, gd)
	bounds = bounds.expand(r.goal_pos - Vector3(0, 0.3, 0)).expand(r.goal_pos + Vector3(r.goal_r + 0.4, 0.3, r.goal_r + 0.4)).expand(r.goal_pos - Vector3(r.goal_r + 0.4, 0.3, r.goal_r + 0.4))
	# gems
	for gp in def.get("gems", []):
		var gn := _make_gem()
		gn.position = PartBuilder.v3(gp)
		r.root.add_child(gn)
		r.gems.append({"node": gn, "pos": PartBuilder.v3(gp), "taken": false})
		bounds = bounds.expand(PartBuilder.v3(gp))
	# base
	var machine_bounds := bounds.grow(0.5)
	var ground_y := 0.0
	var c := bounds.get_center()
	var sx := maxf(bounds.size.x + 2.4, 4.0)
	var sz := maxf(bounds.size.z + 2.4, 4.0)
	var base_xf := Vector3(c.x, ground_y, c.z)
	var base_style: String = def.get("base_style", ["wood_dark", "rose", "darkwood"][clampi(int(def.get("world", 1)) - 1, 0, 2)])
	var slab := MeshInstance3D.new()
	slab.mesh = MeshFactory.rounded_box(Vector3(sx, 0.3, sz), 0.1, 4, Color.WHITE, 0.6).to_mesh(Materials.get_mat(base_style))
	slab.position = base_xf + Vector3(0, -0.15, 0)
	r.root.add_child(slab)
	var rim := MeshInstance3D.new()
	rim.mesh = MeshFactory.rounded_box(Vector3(sx + 0.2, 0.08, sz + 0.2), 0.04, 3, Color.WHITE, 0.6).to_mesh(Materials.get_mat("brass_dark" if int(def.get("world", 1)) == 3 else ("chrome" if int(def.get("world", 1)) == 2 else "turq")))
	rim.position = base_xf + Vector3(0, -0.34, 0)
	r.root.add_child(rim)
	var bb := make_base_body(sx, sz)
	bb.position = base_xf + Vector3(0, -0.15, 0)
	r.root.add_child(bb)
	bounds = bounds.expand(base_xf + Vector3(sx * 0.5, -0.3, sz * 0.5)).expand(base_xf - Vector3(sx * 0.5, 0.3, sz * 0.5))
	r.bounds = machine_bounds
	r.kill_y = float(def.get("kill_y", -1.2))
	return r

static func make_base_body(sx: float, sz: float) -> StaticBody3D:
	var b := StaticBody3D.new()
	b.collision_layer = 1
	b.collision_mask = 0
	b.set_meta("is_base", true)
	b.set_meta("surface", &"wood")
	var cs := CollisionShape3D.new()
	var bs := BoxShape3D.new()
	bs.size = Vector3(sx, 0.3, sz)
	cs.shape = bs
	b.add_child(cs)
	return b

static func _mech_bounds(md: Dictionary) -> AABB:
	var a := AABB()
	var first := true
	if md.has("parts"):
		for pd in md["parts"]:
			var g := PartBuilder.build(pd)
			var bb := g.compute_bounds()
			a = bb if first else a.merge(bb)
			first = false
	elif md.has("pos"):
		a = AABB(PartBuilder.v3(md["pos"]) - Vector3(1, 0.2, 1), Vector3(2, 0.5, 2))
	return a

static func _add_supports(g: PartBuilder.PartGeo, vis: Dictionary) -> void:
	var path := g.path
	var style := g.support_style
	if not vis.has(style):
		vis[style] = MeshData.new()
	var md: MeshData = vis[style]
	var n := maxi(1, int(path.length / 1.7))
	for i in range(n + 1):
		var d := path.length * float(i) / float(maxi(n, 1))
		var p := path.pos_at(d)
		var top := p.y - 0.13
		if top < 0.25:
			continue
		var post := MeshFactory.cylinder(0.075, top, 12, 0.02)
		md.append(post, Transform3D(Basis.IDENTITY, Vector3(p.x, 0.0, p.z)))
		var cap := MeshFactory.cylinder(0.12, 0.05, 14, 0.015)
		md.append(cap, Transform3D(Basis.IDENTITY, Vector3(p.x, top - 0.03, p.z)))

static func _build_goal(r: Result, gd: Dictionary) -> void:
	var p := r.goal_pos
	var cup := MeshFactory.cup(r.goal_r + 0.25, r.goal_r * 0.6, 0.55, 0.06, 28)
	var mi := MeshInstance3D.new()
	mi.mesh = cup.to_mesh(Materials.get_mat(gd.get("style", "ceramic")))
	mi.position = p + Vector3(0, -0.55, 0)
	r.root.add_child(mi)
	var sb := MechBase.make_static_body(&"ceramic")
	var cs := CollisionShape3D.new()
	cs.shape = cup.trimesh_shape()
	sb.add_child(cs)
	sb.position = p + Vector3(0, -0.55, 0)
	r.root.add_child(sb)
	var ring := MeshInstance3D.new()
	var q := QuadMesh.new(); q.size = Vector2(2.2, 2.2)
	ring.mesh = q
	ring.material_override = Materials.glow_material(Palette.GOAL_GLOW, 1.0, 0.62, 2.0, 0.0, 0.2)
	ring.rotation.x = -PI / 2
	ring.position = p + Vector3(0, 0.02, 0)
	ring.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	r.root.add_child(ring)
	r.goal_glow = ring

static func _make_gem() -> Node3D:
	var n := Node3D.new()
	var top := MeshFactory.cone_frustum(0.17, 0.0, 0.17, 6)
	var bot := MeshFactory.cone_frustum(0.17, 0.0, 0.17, 6).transformed(Transform3D(Basis(Vector3.RIGHT, PI), Vector3(0, 0, 0)))
	var md := MeshData.new()
	md.append(top, Transform3D(Basis.IDENTITY, Vector3(0, 0, 0)))
	md.append(bot, Transform3D(Basis.IDENTITY, Vector3(0, 0, 0)))
	var mi := MeshInstance3D.new()
	mi.mesh = md.to_mesh(Materials.emissive(Color(1.0, 0.72, 0.2), 0.8))
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	n.add_child(mi)
	return n
