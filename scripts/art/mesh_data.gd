class_name MeshData
extends RefCounted
## CPU-side triangle soup. Keeps the arrays so we can (a) batch/merge static geometry,
## (b) build collision shapes without reading GPU data (works in headless mode).
## Winding is auto-corrected from the supplied vertex normals, so callers never worry about it.

var v := PackedVector3Array()
var n := PackedVector3Array()
var uv := PackedVector2Array()
var c := PackedColorArray()
var idx := PackedInt32Array()

func vertex_count() -> int:
	return v.size()

func add_vertex(p: Vector3, nrm: Vector3, uvc: Vector2 = Vector2.ZERO, col: Color = Color(1, 1, 0, 1)) -> int:
	v.append(p)
	n.append(nrm)
	uv.append(uvc)
	c.append(col)
	return v.size() - 1

func add_tri(a: int, b: int, d: int) -> void:
	# Godot front faces are clockwise. Make winding agree with the vertex normals.
	var g: Vector3 = (v[b] - v[a]).cross(v[d] - v[a])
	var avg: Vector3 = n[a] + n[b] + n[d]
	if g.length_squared() < 1e-14:
		return
	if g.dot(avg) > 0.0:
		idx.append(a); idx.append(d); idx.append(b)
	else:
		idx.append(a); idx.append(b); idx.append(d)

func add_quad(a: int, b: int, d: int, e: int) -> void:
	add_tri(a, b, d)
	add_tri(a, d, e)

## Flat-shaded triangle with its own vertices.
func add_flat_tri(p0: Vector3, p1: Vector3, p2: Vector3, uv0 := Vector2.ZERO, uv1 := Vector2.ZERO, uv2 := Vector2.ZERO, col := Color(1, 1, 0, 1)) -> void:
	var nn: Vector3 = (p1 - p0).cross(p2 - p0).normalized()
	var a := add_vertex(p0, nn, uv0, col)
	var b := add_vertex(p1, nn, uv1, col)
	var d := add_vertex(p2, nn, uv2, col)
	idx.append(a); idx.append(d); idx.append(b)   # CCW normal -> CW front, flipped relative to add_tri logic
	# (g = (p1-p0)x(p2-p0) == nn direction, so reverse to make front face visible from the normal side)

func add_flat_quad(p0: Vector3, p1: Vector3, p2: Vector3, p3: Vector3, uv0 := Vector2.ZERO, uv1 := Vector2.ZERO, uv2 := Vector2.ZERO, uv3 := Vector2.ZERO, col := Color(1, 1, 0, 1)) -> void:
	add_flat_tri(p0, p1, p2, uv0, uv1, uv2, col)
	add_flat_tri(p0, p2, p3, uv0, uv2, uv3, col)

func append(o: MeshData, xf: Transform3D = Transform3D.IDENTITY) -> void:
	var base := v.size()
	var basis_n := xf.basis.inverse().transposed()
	for i in o.v.size():
		v.append(xf * o.v[i])
		n.append((basis_n * o.n[i]).normalized())
	uv.append_array(o.uv)
	c.append_array(o.c)
	var flip := xf.basis.determinant() < 0.0
	var i := 0
	while i < o.idx.size():
		if flip:
			idx.append(o.idx[i] + base); idx.append(o.idx[i + 2] + base); idx.append(o.idx[i + 1] + base)
		else:
			idx.append(o.idx[i] + base); idx.append(o.idx[i + 1] + base); idx.append(o.idx[i + 2] + base)
		i += 3

func transformed(xf: Transform3D) -> MeshData:
	var m := MeshData.new()
	m.append(self, xf)
	return m

func is_empty() -> bool:
	return idx.is_empty()

func to_mesh(mat: Material = null) -> ArrayMesh:
	var mesh := ArrayMesh.new()
	if idx.is_empty():
		return mesh
	var arr := []
	arr.resize(Mesh.ARRAY_MAX)
	arr[Mesh.ARRAY_VERTEX] = v
	arr[Mesh.ARRAY_NORMAL] = n
	arr[Mesh.ARRAY_TEX_UV] = uv
	arr[Mesh.ARRAY_COLOR] = c
	arr[Mesh.ARRAY_INDEX] = idx
	mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arr)
	if mat:
		mesh.surface_set_material(0, mat)
	return mesh

## Triangle soup (3 vertices per triangle) for ConcavePolygonShape3D.
func faces() -> PackedVector3Array:
	var f := PackedVector3Array()
	f.resize(idx.size())
	for i in idx.size():
		f[i] = v[idx[i]]
	return f

func aabb() -> AABB:
	if v.is_empty():
		return AABB()
	var lo := v[0]
	var hi := v[0]
	for p in v:
		lo = lo.min(p)
		hi = hi.max(p)
	return AABB(lo, hi - lo)

func trimesh_shape() -> ConcavePolygonShape3D:
	var s := ConcavePolygonShape3D.new()
	s.backface_collision = true
	s.set_faces(faces())
	return s
