class_name MeshFactory
## Procedural geometry for MARBLEWORKS: swept track profiles (rounded rails, bevels, baked AO),
## glass tubes, rounded boxes, lathe solids (cups, bolts, knobs, collars), gears.
## Conventions: UV = (distance around profile, distance along path) in world units;
## COLOR.r = baked ambient occlusion (1 = open), COLOR.g = edge wear (1 = paint worn through).

const TRACK_HW := 0.32      # half inner width of a track (marble radius is 0.2)
const TRACK_RT := 0.12      # rail thickness
const TRACK_RH := 0.36      # rail height above the floor surface
const TRACK_FT := 0.12      # floor thickness (below the rolling surface)

# --------------------------------------------------------------------------- profile helpers
class Prof:
	var strips: Array = []
	var outline := PackedVector2Array()
	var u := 0.0
	var _last := Vector2(1e9, 1e9)

	## pts: Array[Vector2]; nrm: Array[Vector2]; ao/wear: Array[float]
	func strip(pts: Array, nrm: Array, ao: Array, wear: Array) -> void:
		var s: Array = []
		for i in pts.size():
			if i > 0:
				u += (pts[i] as Vector2).distance_to(pts[i - 1])
			s.append([pts[i].x, pts[i].y, nrm[i].x, nrm[i].y, u, ao[i], wear[i]])
			if (pts[i] as Vector2).distance_to(_last) > 1e-4:
				outline.append(pts[i])
				_last = pts[i]
		strips.append(s)

	func line(a: Vector2, b: Vector2, n: Vector2, ao0: float, ao1: float, w0: float = 0.0, w1: float = 0.0, steps: int = 1) -> void:
		var pts := []; var nr := []; var aa := []; var ww := []
		for i in range(steps + 1):
			var t := float(i) / steps
			pts.append(a.lerp(b, t)); nr.append(n); aa.append(lerpf(ao0, ao1, t)); ww.append(lerpf(w0, w1, t))
		strip(pts, nr, aa, ww)

	## arc around centre c radius r from angle a0 to a1 (radians); inward=true flips normals.
	func arc(c: Vector2, r: float, a0: float, a1: float, steps: int, ao0: float, ao1: float, w0: float, w1: float, inward := false) -> void:
		var pts := []; var nr := []; var aa := []; var ww := []
		for i in range(steps + 1):
			var t := float(i) / steps
			var a := lerpf(a0, a1, t)
			var d := Vector2(cos(a), sin(a))
			pts.append(c + d * r); nr.append(-d if inward else d)
			aa.append(lerpf(ao0, ao1, t)); ww.append(lerpf(w0, w1, t))
		strip(pts, nr, aa, ww)

static func _mirror_strip(st: Array) -> Array:
	var o: Array = []
	for q in st:
		o.append([-q[0], q[1], -q[2], q[3], q[4], q[5], q[6]])
	return o

## Cross-section for a standard track. Returns {strips, outline}.
static func track_profile(rail_l := true, rail_r := true, hw := TRACK_HW, rt := TRACK_RT, rh := TRACK_RH, ft := TRACK_FT) -> Dictionary:
	var b := 0.035
	var fil := 0.05
	var rr := rt * 0.5
	var xo := hw + rt
	# Build a half fragment (right side) as a list of strips, ordered from bottom-centre upward to the floor.
	var right := _half_frag(true, xo, hw, rh, ft, b, fil, rr)
	var noRail := _half_frag(false, xo, hw, rh, ft, b, fil, rr)
	var frag_r: Array = right if rail_r else noRail
	var frag_l: Array = right if rail_l else noRail
	var floor_x_r := (hw - fil) if rail_r else (xo - b)
	var floor_x_l := (hw - fil) if rail_l else (xo - b)
	var P := Prof.new()
	# bottom (left→right)
	P.line(Vector2(-(xo - b), -ft), Vector2(xo - b, -ft), Vector2(0, -1), 0.5, 0.5, 0.3, 0.3)
	for st in frag_r:
		_push(P, st, false)
	# floor (right→left)
	P.strip([Vector2(floor_x_r, 0), Vector2(floor_x_r * 0.5, 0), Vector2(0, 0), Vector2(-floor_x_l * 0.5, 0), Vector2(-floor_x_l, 0)],
		[Vector2(0, 1), Vector2(0, 1), Vector2(0, 1), Vector2(0, 1), Vector2(0, 1)],
		[0.72 if rail_r else 0.95, 0.9, 1.0, 0.9, 0.72 if rail_l else 0.95],
		[0.0, 0.0, 0.0, 0.0, 0.0])
	# left fragment: mirrored, traversed in reverse of its stored order
	for i in range(frag_l.size() - 1, -1, -1):
		_push(P, frag_l[i], true)
	return {"strips": P.strips, "outline": P.outline}

static func _push(P: Prof, st: Array, mirror: bool) -> void:
	# st is stored as the right-side strip in bottom→floor order. For the mirrored (left) side we need
	# floor→bottom order, i.e. reverse the points as well.
	var pts := []; var nr := []; var ao := []; var wr := []
	var seq: Array = st
	if mirror:
		seq = _mirror_strip(st)
		seq.reverse()
	for q in seq:
		pts.append(Vector2(q[0], q[1])); nr.append(Vector2(q[2], q[3])); ao.append(q[5]); wr.append(q[6])
	P.strip(pts, nr, ao, wr)

static func _half_frag(rail: bool, xo: float, hw: float, rh: float, ft: float, b: float, fil: float, rr: float) -> Array:
	# returns right-side strips in order bottom→floor; each strip = Array of [x,y,nx,ny,u(0),ao,wear]
	var out: Array = []
	var P := Prof.new()
	# bevel (bottom edge)
	P.arc(Vector2(xo - b, -ft + b), b, -PI * 0.5, 0.0, 3, 0.6, 0.7, 0.5, 0.6)
	if rail:
		P.line(Vector2(xo, -ft + b), Vector2(xo, rh - rr), Vector2(1, 0), 0.72, 0.95, 0.2, 0.3, 2)
		P.arc(Vector2(hw + rr, rh - rr), rr, 0.0, PI, 6, 1.0, 1.0, 1.0, 1.0)
		P.line(Vector2(hw, rh - rr), Vector2(hw, fil), Vector2(-1, 0), 0.92, 0.68, 0.1, 0.0, 2)
		P.arc(Vector2(hw - fil, fil), fil, 0.0, -PI * 0.5, 3, 0.68, 0.72, 0.0, 0.0, true)
	else:
		P.line(Vector2(xo, -ft + b), Vector2(xo, -b), Vector2(1, 0), 0.8, 0.9, 0.3, 0.6, 1)
		P.arc(Vector2(xo - b, -b), b, 0.0, PI * 0.5, 3, 0.9, 1.0, 0.6, 1.0)
	for st in P.strips:
		out.append(st)
	return out

## Sweep a profile along a path. Closed end caps optional.
static func extrude(path: PathSamples, prof: Dictionary, caps := true, y_offset := 0.0) -> MeshData:
	var m := MeshData.new()
	var N := path.size()
	if N < 2:
		return m
	var strips: Array = prof["strips"]
	for strip in strips:
		var K: int = strip.size()
		if K < 2:
			continue
		var base := m.vertex_count()
		for i in N:
			var U: Vector3 = path.up[i]
			var Rt: Vector3 = path.tan[i].cross(U).normalized()
			for k in K:
				var q: Array = strip[k]
				var p: Vector3 = path.pos[i] + Rt * q[0] + U * (q[1] + y_offset)
				var nn: Vector3 = (Rt * q[2] + U * q[3]).normalized()
				m.add_vertex(p, nn, Vector2(q[4], path.s[i]), Color(q[5], q[6], 0, 1))
		for i in N - 1:
			for k in K - 1:
				var a := base + i * K + k
				var bb := base + i * K + k + 1
				var c := base + (i + 1) * K + k + 1
				var d := base + (i + 1) * K + k
				m.add_quad(a, bb, c, d)
	var outline: PackedVector2Array = prof["outline"]
	if caps and outline.size() >= 3:
		var tri := Geometry2D.triangulate_polygon(outline)
		for end in 2:
			var i := 0 if end == 0 else N - 1
			var U: Vector3 = path.up[i]
			var T: Vector3 = path.tan[i]
			var Rt: Vector3 = T.cross(U).normalized()
			var nn: Vector3 = -T if end == 0 else T
			var base := m.vertex_count()
			for q in outline:
				m.add_vertex(path.pos[i] + Rt * q.x + U * (q.y + y_offset), nn, Vector2(q.x, q.y), Color(0.8, 0.5, 0, 1))
			var j := 0
			while j < tri.size():
				m.add_tri(base + tri[j], base + tri[j + 1], base + tri[j + 2])
				j += 3
	return m

static func track_mesh(path: PathSamples, rail_l := true, rail_r := true, hw := TRACK_HW) -> MeshData:
	return extrude(path, track_profile(rail_l, rail_r, hw), true)

## Collision geometry for a track: simple boxy cross-section (floor slab + rails) swept along the path.
static func track_collision(path: PathSamples, rail_l := true, rail_r := true, hw := TRACK_HW, ceiling := -1.0) -> MeshData:
	var m := MeshData.new()
	var N := path.size()
	if N < 2:
		return m
	var xo := hw + TRACK_RT
	var ft := TRACK_FT
	var rh := TRACK_RH
	# rectangles (x0,y0,x1,y1)
	var rects: Array = []
	rects.append([-xo, -ft, xo, 0.0])
	if rail_l: rects.append([-xo, 0.0, -hw, rh])
	if rail_r: rects.append([hw, 0.0, xo, rh])
	if ceiling > 0.0:
		rects.append([-xo, ceiling, xo, ceiling + 0.1])
		if not rail_l: rects.append([-xo, 0.0, -hw, ceiling])
		if not rail_r: rects.append([hw, 0.0, xo, ceiling])
	for r in rects:
		var corners := [Vector2(r[0], r[1]), Vector2(r[2], r[1]), Vector2(r[2], r[3]), Vector2(r[0], r[3])]
		var base := m.vertex_count()
		for i in N:
			var U: Vector3 = path.up[i]
			var Rt: Vector3 = path.tan[i].cross(U).normalized()
			for q in corners:
				var p: Vector3 = path.pos[i] + Rt * q.x + U * q.y
				m.add_vertex(p, Vector3.UP, Vector2.ZERO, Color.WHITE)
		for i in N - 1:
			for k in 4:
				var a := base + i * 4 + k
				var bb := base + i * 4 + (k + 1) % 4
				var c := base + (i + 1) * 4 + (k + 1) % 4
				var d := base + (i + 1) * 4 + k
				m.add_quad(a, bb, c, d)
		m.add_quad(base, base + 1, base + 2, base + 3)
		var e := base + (N - 1) * 4
		m.add_quad(e, e + 1, e + 2, e + 3)
	return m

# --------------------------------------------------------------------------- tubes
static func _circle_strip(cx: float, cy: float, r: float, segs: int, inward: bool, u_scale: float, ao: float, wear: float) -> Array:
	var s: Array = []
	for k in range(segs + 1):
		var a := TAU * float(k) / segs - PI * 0.5   # start at the bottom
		var d := Vector2(cos(a), sin(a))
		var nn := -d if inward else d
		s.append([cx + d.x * r, cy + d.y * r, nn.x, nn.y, TAU * r * float(k) / segs * u_scale, ao, wear])
	return s

## Glass tube (outer + inner skin) whose BOTTOM inner surface sits on the path (floor line).
static func tube_mesh(path: PathSamples, r_in := 0.36, wall := 0.05, segs := 20, center_y := -1.0) -> MeshData:
	var cy := r_in if center_y < 0.0 else center_y
	var prof := {"strips": [_circle_strip(0, cy, r_in + wall, segs, false, 1.0, 1.0, 0.0), _circle_strip(0, cy, r_in, segs, true, 1.0, 0.85, 0.0)], "outline": PackedVector2Array()}
	var m := extrude(path, prof, false)
	# rim rings at both ends (annulus)
	for end in 2:
		var i := 0 if end == 0 else path.size() - 1
		var U: Vector3 = path.up[i]
		var T: Vector3 = path.tan[i]
		var Rt: Vector3 = T.cross(U).normalized()
		var nn: Vector3 = -T if end == 0 else T
		var base := m.vertex_count()
		for k in range(segs + 1):
			var a := TAU * float(k) / segs - PI * 0.5
			var d := Vector2(cos(a), sin(a))
			m.add_vertex(path.pos[i] + Rt * (d.x * (r_in + wall)) + U * (cy + d.y * (r_in + wall)), nn, Vector2(k, 0), Color(1, 0, 0, 1))
			m.add_vertex(path.pos[i] + Rt * (d.x * r_in) + U * (cy + d.y * r_in), nn, Vector2(k, 1), Color(1, 0, 0, 1))
		for k in segs:
			m.add_quad(base + k * 2, base + k * 2 + 1, base + k * 2 + 3, base + k * 2 + 2)
	return m

## Tube collision = the inner skin only (a polygonal pipe the marble rolls inside).
static func tube_collision(path: PathSamples, r_in := 0.36, segs := 20) -> MeshData:
	var prof := {"strips": [_circle_strip(0, r_in, r_in + 0.05, segs, false, 1.0, 1.0, 0.0), _circle_strip(0, r_in, r_in, segs, true, 1.0, 1.0, 0.0)], "outline": PackedVector2Array()}
	return extrude(path, prof, false)

# --------------------------------------------------------------------------- solids
## Rounded box centred at origin. r = corner radius, seg = subdivisions per rounded corner.
static func rounded_box(size: Vector3, r: float = 0.04, seg: int = 3, col := Color(1, 0.3, 0, 1), uv_scale := 1.0) -> MeshData:
	var m := MeshData.new()
	var h := size * 0.5
	r = minf(r, minf(h.x, minf(h.y, h.z)) - 1e-4)
	r = maxf(r, 0.0005)
	for face in 6:
		var axis := face % 3          # 0:x 1:y 2:z axis of the face normal
		var sgn := 1.0 if face < 3 else -1.0
		var a1 := (axis + 1) % 3
		var a2 := (axis + 2) % 3
		var c1 := _round_coords(h[a1], r, seg)
		var c2 := _round_coords(h[a2], r, seg)
		var base := m.vertex_count()
		for j in c2.size():
			for i in c1.size():
				var pc := Vector3.ZERO
				pc[axis] = sgn * h[axis]
				pc[a1] = c1[i]
				pc[a2] = c2[j]
				var inner := Vector3(clampf(pc.x, -(h.x - r), h.x - r), clampf(pc.y, -(h.y - r), h.y - r), clampf(pc.z, -(h.z - r), h.z - r))
				var d := pc - inner
				var nn := d.normalized() if d.length() > 1e-6 else Vector3.ZERO
				if nn == Vector3.ZERO:
					nn[axis] = sgn
				var p := inner + nn * r
				# AO: darker close to the box's lower edges
				var ao := 1.0
				var wear := clampf(1.0 - minf(minf(absf(absf(p.x) - h.x), absf(absf(p.y) - h.y)), absf(absf(p.z) - h.z)) / (r * 2.0 + 1e-4), 0.0, 1.0) * 0.8
				m.add_vertex(p, nn, Vector2(p[a1], p[a2]) * uv_scale, Color(ao, wear, 0, 1))
		var W := c1.size()
		for j in c2.size() - 1:
			for i in W - 1:
				m.add_quad(base + j * W + i, base + j * W + i + 1, base + (j + 1) * W + i + 1, base + (j + 1) * W + i)
	return m

static func _round_coords(half: float, r: float, seg: int) -> PackedFloat32Array:
	var out := PackedFloat32Array()
	var inner := maxf(half - r, 0.0)
	for k in range(seg, -1, -1):
		var t := tan(float(k) / seg * PI * 0.25)
		out.append(-(inner + r * t))
	for k in range(0, seg + 1):
		var t := tan(float(k) / seg * PI * 0.25)
		out.append(inner + r * t)
	return out

## Revolve a profile (Vector2(radius, y)) about the Y axis. Profile must run bottom-axis → … → top-axis so the solid lies to its left.
static func lathe(profile: Array, segs: int = 16, smooth_deg: float = 40.0, col := Color(1, 0.2, 0, 1), uv_scale := 1.0) -> MeshData:
	var m := MeshData.new()
	var cnt := profile.size()
	if cnt < 2:
		return m
	var seg_n: Array[Vector2] = []
	for i in cnt - 1:
		var d: Vector2 = (profile[i + 1] - profile[i])
		d = d.normalized()
		seg_n.append(Vector2(d.y, -d.x))
	# group into smooth strips
	var groups: Array = []
	var cur: Array = [[profile[0], seg_n[0]]]
	for i in range(1, cnt):
		var nrm: Vector2
		if i < cnt - 1:
			var dotv := seg_n[i - 1].dot(seg_n[i])
			if dotv > cos(deg_to_rad(smooth_deg)):
				nrm = (seg_n[i - 1] + seg_n[i]).normalized()
				cur.append([profile[i], nrm])
				continue
			cur.append([profile[i], seg_n[i - 1]])
			groups.append(cur)
			cur = [[profile[i], seg_n[i]]]
		else:
			cur.append([profile[i], seg_n[i - 1]])
	groups.append(cur)
	for g in groups:
		var K: int = g.size()
		if K < 2:
			continue
		var base := m.vertex_count()
		for j in range(segs + 1):
			var a := TAU * float(j) / segs
			var ca := cos(a)
			var sa := sin(a)
			for k in K:
				var pr: Vector2 = g[k][0]
				var nr: Vector2 = g[k][1]
				var p := Vector3(pr.x * ca, pr.y, pr.x * sa)
				var nn := Vector3(nr.x * ca, nr.y, nr.x * sa).normalized()
				m.add_vertex(p, nn, Vector2(a * maxf(pr.x, 0.02) * uv_scale, pr.y * uv_scale), Color(0.9, 0.2, 0, 1))
		for j in segs:
			for k in K - 1:
				m.add_quad(base + j * K + k, base + (j + 1) * K + k, base + (j + 1) * K + k + 1, base + j * K + k + 1)
	return m

static func cylinder(radius: float, height: float, segs := 16, bevel := 0.02) -> MeshData:
	var b := minf(bevel, minf(radius, height * 0.5) * 0.9)
	var prof: Array = [Vector2(0, 0), Vector2(radius - b, 0), Vector2(radius, b), Vector2(radius, height - b), Vector2(radius - b, height), Vector2(0, height)]
	return lathe(prof, segs, 30.0)

static func cone_frustum(r0: float, r1: float, height: float, segs := 16) -> MeshData:
	return lathe([Vector2(0, 0), Vector2(r0, 0), Vector2(r1, height), Vector2(0, height)], segs, 30.0)

static func dome_bolt(radius := 0.05, height := 0.04, segs := 8) -> MeshData:
	var prof: Array = [Vector2(0, 0), Vector2(radius, 0), Vector2(radius, height * 0.4)]
	for k in range(1, 4):
		var a := PI * 0.5 * float(k) / 3.0
		prof.append(Vector2(radius * cos(a), height * 0.4 + (height * 0.6) * sin(a)))
	prof.append(Vector2(0, height))
	return lathe(prof, segs, 50.0)

static func torus(major: float, minor: float, segs := 24, rings := 8) -> MeshData:
	var prof: Array = []
	# lathe profile of a circle: must run so the solid is to the left: go around CCW starting at the axis side bottom
	for k in range(rings + 1):
		var a := -PI * 0.5 + TAU * float(k) / rings
		prof.append(Vector2(major + minor * cos(a), minor * sin(a)))
	# lathe requires axis-to-axis profile, so build manually instead
	var m := MeshData.new()
	var base := m.vertex_count()
	for j in range(segs + 1):
		var ang := TAU * float(j) / segs
		var ca := cos(ang)
		var sa := sin(ang)
		for k in range(rings + 1):
			var a := TAU * float(k) / rings
			var rr := major + minor * cos(a)
			var p := Vector3(rr * ca, minor * sin(a), rr * sa)
			var nn := Vector3(cos(a) * ca, sin(a), cos(a) * sa)
			m.add_vertex(p, nn, Vector2(ang * major, a * minor), Color(1, 0.2, 0, 1))
	var W := rings + 1
	for j in segs:
		for k in rings:
			m.add_quad(base + j * W + k, base + (j + 1) * W + k, base + (j + 1) * W + k + 1, base + j * W + k + 1)
	return m

## Spur gear extruded along Y (centered on y=0). teeth, outer radius, root radius, thickness, hole radius.
static func gear(teeth: int, r_out: float, r_root: float, thick: float, hole: float = 0.0, bevel := 0.02) -> MeshData:
	var m := MeshData.new()
	var pts := PackedVector2Array()
	for t in teeth:
		var a0 := TAU * float(t) / teeth
		var step := TAU / teeth
		# root-start, tooth-rise, tooth-top-start, tooth-top-end, tooth-fall
		var angs := [0.0, 0.18, 0.28, 0.5, 0.60, 0.80]
		var rads := [r_root, r_root, r_out, r_out, r_root, r_root]
		for k in angs.size():
			var a: float = a0 + step * angs[k] * 1.0
			var rr: float = rads[k]
			pts.append(Vector2(cos(a), sin(a)) * rr)
	var tri := Geometry2D.triangulate_polygon(pts)
	var hy := thick * 0.5
	# top and bottom faces (inset by bevel at the faces -> chamfer)
	var inset := (r_out - bevel) / r_out
	for face in 2:
		var y := hy if face == 0 else -hy
		var nn := Vector3.UP if face == 0 else Vector3.DOWN
		var base := m.vertex_count()
		for p in pts:
			m.add_vertex(Vector3(p.x * inset, y, p.y * inset), nn, p, Color(0.9, 0.3, 0, 1))
		var j := 0
		while j < tri.size():
			m.add_tri(base + tri[j], base + tri[j + 1], base + tri[j + 2])
			j += 3
	# chamfer ring + side walls (flat per edge)
	var n := pts.size()
	for i in n:
		var p0 := pts[i]
		var p1 := pts[(i + 1) % n]
		var edge := (p1 - p0)
		var nrm2 := Vector2(edge.y, -edge.x).normalized()
		var nn3 := Vector3(nrm2.x, 0, nrm2.y)
		# chamfer top
		var c0 := Vector3(p0.x * inset, hy, p0.y * inset)
		var c1 := Vector3(p1.x * inset, hy, p1.y * inset)
		var s0 := Vector3(p0.x, hy - bevel, p0.y)
		var s1 := Vector3(p1.x, hy - bevel, p1.y)
		var cn := (nn3 + Vector3.UP).normalized()
		var base := m.vertex_count()
		m.add_vertex(c0, cn, Vector2.ZERO); m.add_vertex(c1, cn, Vector2.ZERO)
		m.add_vertex(s1, cn, Vector2.ZERO); m.add_vertex(s0, cn, Vector2.ZERO)
		m.add_quad(base, base + 1, base + 2, base + 3)
		# side wall
		var b0 := Vector3(p0.x, -hy + bevel, p0.y)
		var b1 := Vector3(p1.x, -hy + bevel, p1.y)
		base = m.vertex_count()
		m.add_vertex(s0, nn3, Vector2.ZERO); m.add_vertex(s1, nn3, Vector2.ZERO)
		m.add_vertex(b1, nn3, Vector2.ZERO); m.add_vertex(b0, nn3, Vector2.ZERO)
		m.add_quad(base, base + 1, base + 2, base + 3)
		# chamfer bottom
		var bn := (nn3 + Vector3.DOWN).normalized()
		var d0 := Vector3(p0.x * inset, -hy, p0.y * inset)
		var d1 := Vector3(p1.x * inset, -hy, p1.y * inset)
		base = m.vertex_count()
		m.add_vertex(b0, bn, Vector2.ZERO); m.add_vertex(b1, bn, Vector2.ZERO)
		m.add_vertex(d1, bn, Vector2.ZERO); m.add_vertex(d0, bn, Vector2.ZERO)
		m.add_quad(base, base + 1, base + 2, base + 3)
	return m

## A bowl/cup (goal): outer shell + inner surface, open at top. Profile in (radius,height).
static func cup(r_top: float, r_bottom: float, depth: float, wall: float, segs := 24) -> MeshData:
	var prof: Array = []
	prof.append(Vector2(0, 0))
	prof.append(Vector2(r_bottom, 0))
	# outer curve up to the rim
	for k in range(1, 7):
		var t := float(k) / 6.0
		var rr := lerpf(r_bottom, r_top, sin(t * PI * 0.5))
		prof.append(Vector2(rr, depth * t))
	# rim (round)
	prof.append(Vector2(r_top - wall * 0.5, depth + wall * 0.25))
	prof.append(Vector2(r_top - wall, depth))
	# inner curve down
	for k in range(5, -1, -1):
		var t := float(k) / 6.0
		var rr := lerpf(r_bottom - wall, r_top - wall, sin(t * PI * 0.5))
		prof.append(Vector2(rr, wall + (depth - wall) * t))
	prof.append(Vector2(0, wall))
	return lathe(prof, segs, 35.0)

## Collision shape (trimesh) from the cup: inner surface only matters but we use the whole mesh.
static func box_faces(size: Vector3) -> PackedVector3Array:
	var h := size * 0.5
	var m := MeshData.new()
	var ps := [Vector3(-h.x, -h.y, -h.z), Vector3(h.x, -h.y, -h.z), Vector3(h.x, h.y, -h.z), Vector3(-h.x, h.y, -h.z),
		Vector3(-h.x, -h.y, h.z), Vector3(h.x, -h.y, h.z), Vector3(h.x, h.y, h.z), Vector3(-h.x, h.y, h.z)]
	var q := [[0, 1, 2, 3], [5, 4, 7, 6], [4, 0, 3, 7], [1, 5, 6, 2], [3, 2, 6, 7], [4, 5, 1, 0]]
	for f in q:
		for k in 4:
			m.add_vertex(ps[f[k]], Vector3.UP)
		var b := m.vertex_count() - 4
		m.idx.append_array([b, b + 1, b + 2, b, b + 2, b + 3])
	return m.faces()
