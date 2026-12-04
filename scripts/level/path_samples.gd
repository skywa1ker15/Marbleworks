class_name PathSamples
extends RefCounted
## A smooth 3D path sampled at (roughly) uniform spacing. Built from waypoints that are
## "rounded polylines": horizontal corners are filleted with a radius, heights are interpolated
## along the path and smoothed so slope changes never create a bump the marble could hop over.
## pos = point on the FLOOR centre line (where the marble's lowest point touches).

var pos := PackedVector3Array()
var tan := PackedVector3Array()
var up := PackedVector3Array()
var s := PackedFloat32Array()     # cumulative 3D arc length
var length: float = 0.0

func size() -> int:
	return pos.size()

## pts: Array of Vector3 or [x,y,z] / [x,y,z,radius]
static func from_waypoints(pts: Array, default_radius: float = 0.9, ds: float = 0.14, y_smooth: float = 0.6) -> PathSamples:
	var P: Array[Vector3] = []
	var R: Array[float] = []
	for p in pts:
		if p is Vector3:
			P.append(p); R.append(default_radius)
		else:
			P.append(Vector3(p[0], p[1], p[2]))
			R.append(float(p[3]) if p.size() > 3 else default_radius)
	var out := PathSamples.new()
	if P.size() < 2:
		return out
	# ---- 1. horizontal polyline with fillets (xz plane)
	var poly: Array[Vector2] = []
	var wp_station_pt: Array[int] = []       # index into poly closest to each waypoint
	poly.append(Vector2(P[0].x, P[0].z)); wp_station_pt.append(0)
	for i in range(1, P.size() - 1):
		var A := Vector2(P[i - 1].x, P[i - 1].z)
		var B := Vector2(P[i].x, P[i].z)
		var C := Vector2(P[i + 1].x, P[i + 1].z)
		var ab := B - A
		var bc := C - B
		if ab.length() < 1e-5 or bc.length() < 1e-5:
			continue
		var d1 := ab.normalized()
		var d2 := bc.normalized()
		var phi := acos(clampf(d1.dot(d2), -1.0, 1.0))
		if phi < 0.02 or R[i] < 0.01:
			poly.append(B); wp_station_pt.append(poly.size() - 1)
			continue
		var t := R[i] * tan(phi * 0.5)
		var tmax := minf(ab.length(), bc.length()) * 0.5
		if i == 1: tmax = minf(ab.length() * 0.95, bc.length() * 0.5)
		if i == P.size() - 2: tmax = minf(ab.length() * 0.5, bc.length() * 0.95)
		t = minf(t, tmax)
		var r := t / tan(phi * 0.5)
		var T1 := B - d1 * t
		var T2 := B + d2 * t
		var bis := (d2 - d1).normalized()
		var Cc := B + bis * (r / cos(phi * 0.5))
		var a0 := (T1 - Cc).angle()
		var a1 := (T2 - Cc).angle()
		var da := wrapf(a1 - a0, -PI, PI)
		var steps := maxi(2, ceili(r * absf(da) / ds))
		var mid_idx := poly.size() + steps / 2
		for k in range(steps + 1):
			var a := a0 + da * float(k) / float(steps)
			poly.append(Cc + Vector2(cos(a), sin(a)) * r)
		wp_station_pt.append(mid_idx)
	poly.append(Vector2(P[P.size() - 1].x, P[P.size() - 1].z)); wp_station_pt.append(poly.size() - 1)
	# ---- 2. cumulative horizontal station of the polyline
	var hs: Array[float] = [0.0]
	for i in range(1, poly.size()):
		hs.append(hs[i - 1] + poly[i].distance_to(poly[i - 1]))
	var htotal: float = hs[hs.size() - 1]
	if htotal < 1e-4:
		return out
	# waypoint (station,y) control list; waypoints with identical station keep the last
	var ctrl_s: Array[float] = []
	var ctrl_y: Array[float] = []
	for i in P.size():
		var st: float = hs[clampi(wp_station_pt[i], 0, hs.size() - 1)]
		if not ctrl_s.is_empty() and st <= ctrl_s[ctrl_s.size() - 1] + 1e-4:
			ctrl_y[ctrl_y.size() - 1] = P[i].y
		else:
			ctrl_s.append(st); ctrl_y.append(P[i].y)
	# ---- 3. uniform resample
	var n := maxi(2, ceili(htotal / ds) + 1)
	var step := htotal / float(n - 1)
	var xs := PackedVector2Array(); xs.resize(n)
	var ys := PackedFloat32Array(); ys.resize(n)
	var seg := 0
	var ci := 0
	for i in n:
		var st := step * i
		while seg < poly.size() - 2 and hs[seg + 1] < st:
			seg += 1
		var segl: float = hs[seg + 1] - hs[seg]
		var tt: float = 0.0 if segl < 1e-7 else clampf((st - hs[seg]) / segl, 0.0, 1.0)
		xs[i] = poly[seg].lerp(poly[seg + 1], tt)
		while ci < ctrl_s.size() - 2 and ctrl_s[ci + 1] < st:
			ci += 1
		if ctrl_s.size() == 1:
			ys[i] = ctrl_y[0]
		else:
			var cl: float = ctrl_s[ci + 1] - ctrl_s[ci]
			var ct: float = 0.0 if cl < 1e-7 else clampf((st - ctrl_s[ci]) / cl, 0.0, 1.0)
			ys[i] = lerpf(ctrl_y[ci], ctrl_y[ci + 1], ct)
	# ---- 4. smooth heights (box blur, 2 passes) and re-pin the ends
	var win := int(round(y_smooth / maxf(step, 1e-3)))
	if win >= 1:
		for _pass in 2:
			var tmp := ys.duplicate()
			for i in n:
				var acc := 0.0
				var cnt := 0
				for k in range(-win, win + 1):
					var j := clampi(i + k, 0, n - 1)
					acc += ys[j]; cnt += 1
				tmp[i] = acc / cnt
			ys = tmp
		var d0 := P[0].y - ys[0]
		var d1y := P[P.size() - 1].y - ys[n - 1]
		for i in n:
			var w0 := maxf(0.0, 1.0 - float(i) / float(win * 2 + 1))
			var w1 := maxf(0.0, 1.0 - float(n - 1 - i) / float(win * 2 + 1))
			ys[i] += d0 * w0 + d1y * w1
	# ---- 5. 3D samples
	out.pos.resize(n); out.tan.resize(n); out.up.resize(n); out.s.resize(n)
	for i in n:
		out.pos[i] = Vector3(xs[i].x, ys[i], xs[i].y)
	var acc_s := 0.0
	for i in n:
		if i > 0:
			acc_s += out.pos[i].distance_to(out.pos[i - 1])
		out.s[i] = acc_s
		var a := out.pos[maxi(i - 1, 0)]
		var b := out.pos[mini(i + 1, n - 1)]
		var tv := (b - a).normalized()
		out.tan[i] = tv
		var u := Vector3.UP - tv * Vector3.UP.dot(tv)
		out.up[i] = u.normalized() if u.length() > 1e-4 else Vector3.BACK
	out.length = acc_s
	return out

func index_at(dist: float) -> int:
	var lo := 0
	var hi := s.size() - 1
	while lo < hi:
		var mid := (lo + hi) / 2
		if s[mid] < dist:
			lo = mid + 1
		else:
			hi = mid
	return clampi(lo, 0, s.size() - 1)

func pos_at(dist: float) -> Vector3:
	var i := index_at(dist)
	if i == 0:
		return pos[0]
	var t := inverse_lerp(s[i - 1], s[i], dist)
	return pos[i - 1].lerp(pos[i], clampf(t, 0.0, 1.0))

func tan_at(dist: float) -> Vector3:
	var i := index_at(dist)
	return tan[i]

func up_at(dist: float) -> Vector3:
	return up[index_at(dist)]

## Sub-path between two distances (inclusive), used to cut rails or place collars.
func slice(d0: float, d1: float) -> PathSamples:
	var o := PathSamples.new()
	var i0 := index_at(d0)
	var i1 := index_at(d1)
	for i in range(i0, i1 + 1):
		o.pos.append(pos[i]); o.tan.append(tan[i]); o.up.append(up[i]); o.s.append(s[i])
	if o.pos.size() > 0:
		o.length = o.s[o.s.size() - 1] - o.s[0]
	return o
