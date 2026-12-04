class_name MarbleTrail
extends MeshInstance3D
## Camera-facing fading ribbon behind the marble. Style ids match Cosmetics.TRAILS.

var style: String = "none"
var target: Node3D
var fx: LevelFx
var _pts: Array[Vector3] = []
var _imm := ImmediateMesh.new()
var _acc := 0.0
var max_points := 26
var width := 0.16
var _sparkle_t := 0.0

func _ready() -> void:
	top_level = true
	mesh = _imm
	cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var m := StandardMaterial3D.new()
	m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	m.vertex_color_use_as_albedo = true
	m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	m.blend_mode = BaseMaterial3D.BLEND_MODE_ADD
	m.cull_mode = BaseMaterial3D.CULL_DISABLED
	m.no_depth_test = false
	material_override = m

func set_style(id: String) -> void:
	style = id
	_pts.clear()
	_imm.clear_surfaces()
	visible = id != "none" and id != ""
	match id:
		"comet": max_points = 22; width = 0.20
		"sparkle": max_points = 14; width = 0.07
		"bubbles": max_points = 16; width = 0.10
		"rainbow": max_points = 30; width = 0.17
		"flame": max_points = 20; width = 0.19
		"stardust": max_points = 22; width = 0.09
		_: max_points = 10

func _color_at(t: float) -> Color:
	# t: 0 head → 1 tail
	var a := (1.0 - t)
	match style:
		"comet": return Color(0.55, 0.85, 1.0, 0.75 * a * a)
		"sparkle": return Color(1.0, 0.9, 0.55, 0.5 * a)
		"bubbles": return Color(0.6, 0.95, 0.9, 0.35 * a)
		"rainbow":
			var c := Color.from_hsv(fmod(t * 0.8 + Time.get_ticks_msec() * 0.0004, 1.0), 0.8, 1.0)
			c.a = 0.8 * a
			return c
		"flame": return Color(1.0, lerpf(0.55, 0.1, t), 0.05, 0.85 * a)
		"stardust": return Color(0.75, 0.6, 1.0, 0.6 * a)
	return Color(1, 1, 1, 0)

func clear() -> void:
	_pts.clear()
	_imm.clear_surfaces()

func _process(delta: float) -> void:
	if not visible or target == null or not is_instance_valid(target) or not target.is_inside_tree() or not is_inside_tree():
		return
	_acc += delta
	if _acc >= 1.0 / 45.0:
		_acc = 0.0
		_pts.push_front(target.global_position)
		if _pts.size() > max_points:
			_pts.pop_back()
		if fx and (style == "sparkle" or style == "stardust"):
			_sparkle_t += 1
			if int(_sparkle_t) % 6 == 0:
				fx.burst("impact", target.global_position, Color(1.0, 0.9, 0.6) if style == "sparkle" else Color(0.8, 0.65, 1.0), 0.5)
	_imm.clear_surfaces()
	if _pts.size() < 2:
		return
	var cam := get_viewport().get_camera_3d()
	if cam == null:
		return
	var cp := cam.global_position
	_imm.surface_begin(Mesh.PRIMITIVE_TRIANGLE_STRIP)
	var n := _pts.size()
	for i in n:
		var p := _pts[i]
		var dir: Vector3 = (_pts[maxi(i - 1, 0)] - _pts[mini(i + 1, n - 1)])
		if dir.length() < 1e-5:
			dir = Vector3.FORWARD
		var side := dir.cross(cp - p).normalized()
		var t := float(i) / float(n - 1)
		var w := width * (1.0 - t * 0.85) * 0.5
		var col := _color_at(t)
		_imm.surface_set_color(col)
		_imm.surface_add_vertex(p + side * w)
		_imm.surface_set_color(col)
		_imm.surface_add_vertex(p - side * w)
	_imm.surface_end()
