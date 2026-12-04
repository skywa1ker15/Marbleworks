class_name LevelFx
extends Node3D
## Pooled one-shot particle bursts (sparks, dust, confetti, gem sparkles). Cheap on mobile.

var _pools: Dictionary = {}
var _next: Dictionary = {}
var scale_q: float = 1.0
static var _dot_tex: Texture2D
static var _mats: Dictionary = {}

static func _dot() -> Texture2D:
	if _dot_tex == null:
		var g := Gradient.new()
		g.set_color(0, Color(1, 1, 1, 1))
		g.set_color(1, Color(1, 1, 1, 0))
		g.set_offset(0, 0.0)
		g.set_offset(1, 1.0)
		var t := GradientTexture2D.new()
		t.gradient = g
		t.fill = GradientTexture2D.FILL_RADIAL
		t.fill_from = Vector2(0.5, 0.5)
		t.fill_to = Vector2(1.0, 0.5)
		t.width = 64
		t.height = 64
		_dot_tex = t
	return _dot_tex

static func _mat(additive: bool) -> StandardMaterial3D:
	var key := "add" if additive else "mix"
	if not _mats.has(key):
		var m := StandardMaterial3D.new()
		m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		m.blend_mode = BaseMaterial3D.BLEND_MODE_ADD if additive else BaseMaterial3D.BLEND_MODE_MIX
		m.vertex_color_use_as_albedo = true
		m.albedo_texture = _dot()
		m.billboard_mode = BaseMaterial3D.BILLBOARD_PARTICLES
		m.billboard_keep_scale = true
		m.disable_receive_shadows = true
		_mats[key] = m
	return _mats[key]

func _kind_cfg(kind: String) -> Dictionary:
	match kind:
		"spark": return {"amount": 12, "life": 0.5, "vmin": 1.4, "vmax": 3.2, "grav": -7.0, "smin": 0.05, "smax": 0.10, "add": true, "spread": 180.0, "up": 0.6, "color": Color(1, 0.88, 0.5)}
		"dust": return {"amount": 7, "life": 0.9, "vmin": 0.2, "vmax": 0.7, "grav": 0.4, "smin": 0.16, "smax": 0.3, "add": false, "spread": 180.0, "up": 0.3, "color": Color(0.96, 0.92, 0.84, 0.5)}
		"impact": return {"amount": 8, "life": 0.35, "vmin": 0.8, "vmax": 1.8, "grav": -3.0, "smin": 0.04, "smax": 0.08, "add": true, "spread": 180.0, "up": 0.4, "color": Color(1, 1, 0.9)}
		"gem": return {"amount": 22, "life": 0.8, "vmin": 1.0, "vmax": 3.0, "grav": -2.0, "smin": 0.06, "smax": 0.13, "add": true, "spread": 180.0, "up": 0.5, "color": Color(1, 0.85, 0.35)}
		"confetti": return {"amount": 70, "life": 1.9, "vmin": 3.0, "vmax": 6.5, "grav": -5.5, "smin": 0.07, "smax": 0.13, "add": false, "spread": 55.0, "up": 1.0, "color": Color.WHITE, "rainbow": true}
		"iris": return {"amount": 46, "life": 1.3, "vmin": 1.5, "vmax": 4.2, "grav": -2.5, "smin": 0.05, "smax": 0.11, "add": true, "spread": 120.0, "up": 1.0, "color": Color.WHITE, "iris": true}
		"plume": return {"amount": 34, "life": 1.6, "vmin": 1.6, "vmax": 2.6, "grav": 0.6, "smin": 0.06, "smax": 0.13, "add": true, "spread": 14.0, "up": 1.0, "color": Color.WHITE, "iris": true}
		"glow": return {"amount": 1, "life": 0.9, "vmin": 0.0, "vmax": 0.0, "grav": 0.0, "smin": 1.2, "smax": 1.4, "add": true, "spread": 0.0, "up": 0.0, "color": Color(1, 0.95, 0.7, 0.7), "grow": true}
	return {}

func _ensure_pool(kind: String, count: int) -> void:
	if _pools.has(kind):
		return
	var cfg := _kind_cfg(kind)
	var arr: Array[GPUParticles3D] = []
	for i in count:
		var p := GPUParticles3D.new()
		p.one_shot = true
		p.emitting = false
		p.amount = maxi(1, int(round(float(cfg["amount"]) * scale_q))) if kind != "glow" else 1
		p.lifetime = cfg["life"]
		p.explosiveness = 1.0
		p.local_coords = false
		p.visibility_aabb = AABB(Vector3(-6, -6, -6), Vector3(12, 12, 12))
		var pm := ParticleProcessMaterial.new()
		pm.direction = Vector3(0, 1, 0)
		pm.spread = cfg["spread"]
		pm.initial_velocity_min = cfg["vmin"]
		pm.initial_velocity_max = cfg["vmax"]
		pm.gravity = Vector3(0, cfg["grav"], 0)
		pm.scale_min = cfg["smin"]
		pm.scale_max = cfg["smax"]
		pm.damping_min = 0.3 if kind != "confetti" else 0.8
		pm.damping_max = 0.9 if kind != "confetti" else 1.6
		pm.emission_shape = ParticleProcessMaterial.EMISSION_SHAPE_SPHERE
		pm.emission_sphere_radius = 0.06
		var c: Color = cfg["color"]
		var ramp := Gradient.new()
		if cfg.get("rainbow", false):
			ramp.colors = PackedColorArray([Color("ff7a8a"), Color("ffd36b"), Color("7be0b8"), Color("6fb8ff"), Color("c59bff")])
			ramp.offsets = PackedFloat32Array([0.0, 0.25, 0.5, 0.75, 1.0])
			var rt := GradientTexture1D.new(); rt.gradient = ramp
			pm.color_initial_ramp = rt
			c = Color.WHITE
		if cfg.get("iris", false):
			ramp.colors = PackedColorArray([Color("ff3fb4"), Color("ff8a2a"), Color("ffe14a"), Color("39e6e0"), Color("8a5cff")])
			ramp.offsets = PackedFloat32Array([0.0, 0.25, 0.5, 0.75, 1.0])
			var it := GradientTexture1D.new(); it.gradient = ramp
			pm.color_initial_ramp = it
			c = Color.WHITE
		pm.color = c
		var fade := Gradient.new()
		fade.colors = PackedColorArray([Color(1, 1, 1, 1), Color(1, 1, 1, 1), Color(1, 1, 1, 0)])
		fade.offsets = PackedFloat32Array([0.0, 0.55, 1.0])
		var ft := GradientTexture1D.new(); ft.gradient = fade
		pm.color_ramp = ft
		if cfg.get("grow", false):
			var curve := Curve.new()
			curve.add_point(Vector2(0, 0.2)); curve.add_point(Vector2(1, 1.0))
			var ct := CurveTexture.new(); ct.curve = curve
			pm.scale_curve = ct
		p.process_material = pm
		var q := QuadMesh.new()
		q.size = Vector2(1, 1)
		q.material = _mat(cfg["add"])
		p.draw_pass_1 = q
		add_child(p)
		arr.append(p)
	_pools[kind] = arr
	_next[kind] = 0

func setup(q: Dictionary) -> void:
	scale_q = float(q.get("particle_scale", 1.0))

func burst(kind: String, pos: Vector3, color: Color = Color(0, 0, 0, 0), size_scale: float = 1.0) -> void:
	if not _pools.has(kind):
		_ensure_pool(kind, 3 if kind == "confetti" else 4)
	var arr: Array = _pools.get(kind, [])
	if arr.is_empty():
		return
	var i: int = _next[kind]
	_next[kind] = (i + 1) % arr.size()
	var p: GPUParticles3D = arr[i]
	p.global_position = pos
	if color.a > 0.0:
		(p.process_material as ParticleProcessMaterial).color = color
	p.scale = Vector3.ONE * size_scale
	p.restart()
	p.emitting = true

func warm_up() -> void:
	for k in ["spark", "dust", "impact", "gem", "confetti", "glow", "iris", "plume"]:
		_ensure_pool(k, 3 if k == "confetti" else 4)
