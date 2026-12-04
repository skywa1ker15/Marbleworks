class_name MechBase
extends Node3D
## Base class of every mechanism. Mechanisms are built from a definition dictionary (see docs/LEVELS.md)
## and communicate through integer inputs: set_input(source_id, value).

signal state_changed(mech_id: String, new_state: int)

var mech_id: String = ""
var def: Dictionary = {}
var level: Node = null                # LevelRuntime
var interactive := false
var pick_pos := Vector3.ZERO          # world position used for tap picking and the indicator
var pick_radius := 0.8
var inputs: Dictionary = {}
var state := 0
var used := false
var rule: String = "any"              # how multiple inputs combine: any / all / sum / xor
var _indicator: MeshInstance3D
var _indicator_mat: ShaderMaterial
var _hl_t := 0.0
var _visual_root: Node3D

func setup(d: Dictionary, lvl: Node) -> void:
	def = d
	level = lvl
	mech_id = str(d.get("id", ""))
	rule = str(d.get("rule", "any"))
	_visual_root = Node3D.new()
	_visual_root.name = "Visual"
	add_child(_visual_root)
	_build()
	if interactive:
		_make_indicator()

func _build() -> void:
	pass

## Return to initial configuration (level restart).
func reset_mech() -> void:
	inputs.clear()
	state = 0
	used = false

## Player tap. Return true if it counted as a move.
func tap() -> bool:
	return false

func drag(_delta_px: Vector2, _cam: Camera3D) -> void:
	pass

func drag_end() -> bool:
	return false

func is_draggable() -> bool:
	return false

func set_input(src: String, value: int) -> void:
	inputs[src] = value
	_on_inputs_changed()

func effective_input() -> int:
	if inputs.is_empty():
		return 0
	match rule:
		"all":
			var m := 1
			var expected: Array = def.get("sources", [])
			for s in expected:
				m = mini(m, int(inputs.get(s, 0)))
			return m
		"sum":
			var t := 0
			for k in inputs.keys():
				t += int(inputs[k])
			return t
		"xor":
			var t2 := 0
			for k in inputs.keys():
				t2 += 1 if int(inputs[k]) != 0 else 0
			return t2 % 2
		_:
			var mx := 0
			for k in inputs.keys():
				mx = maxi(mx, int(inputs[k]))
			return mx

func _on_inputs_changed() -> void:
	pass

func physics_tick(_dt: float) -> void:
	pass

func world_tick(_dt: float) -> void:
	pass

func set_highlight(on: bool) -> void:
	_hl_t = 4.0 if on else 0.0
	if _indicator_mat:
		_indicator_mat.set_shader_parameter("intensity", 2.2 if on else 0.9)
		_indicator_mat.set_shader_parameter("speed", 5.0 if on else 2.4)

func set_indicator_visible(v: bool) -> void:
	if _indicator:
		_indicator.visible = v and interactive

func press_feedback() -> void:
	used = true
	if _indicator_mat:
		_indicator_mat.set_shader_parameter("intensity", 0.45)
	if _visual_root:
		var tw := create_tween()
		tw.tween_property(_visual_root, "scale", Vector3(0.95, 0.9, 0.95), 0.06)
		tw.tween_property(_visual_root, "scale", Vector3.ONE, 0.16).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)

func _make_indicator() -> void:
	_indicator = MeshInstance3D.new()
	var q := QuadMesh.new()
	q.size = Vector2(1.5, 1.5)
	_indicator.mesh = q
	_indicator_mat = Materials.glow_material(Palette.ACCENT_GLOW, 0.9, 0.7, 2.4, randf() * 6.0, 0.14)
	_indicator.material_override = _indicator_mat
	_indicator.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_indicator.top_level = true
	add_child(_indicator)
	_indicator.global_position = pick_pos + Vector3(0, 0.1, 0)

func move_indicator(p: Vector3) -> void:
	if _indicator:
		_indicator.global_position = p

func emit_to(targets: Array, value: int) -> void:
	for t in targets:
		var m = level.get_mech(str(t))
		if m:
			m.set_input(mech_id, value)

# ------------------------------------------------------------------ helpers
## Add the visuals of a PartGeo under `parent` (offset subtracted so parents with their own origin work).
static func add_geo_visuals(parent: Node3D, g: PartBuilder.PartGeo, offset: Vector3 = Vector3.ZERO, shadows := true) -> Array:
	var out: Array = []
	for e in g.visuals:
		var md: MeshData = e["md"]
		if offset != Vector3.ZERO:
			md = md.transformed(Transform3D(Basis.IDENTITY, -offset))
		var mi := MeshInstance3D.new()
		mi.mesh = md.to_mesh(Materials.get_mat(e["style"]))
		if not shadows:
			mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		parent.add_child(mi)
		out.append(mi)
	return out

static func add_geo_collision(body: CollisionObject3D, g: PartBuilder.PartGeo, offset: Vector3 = Vector3.ZERO) -> void:
	for cm in g.collision:
		var md: MeshData = cm
		if offset != Vector3.ZERO:
			md = md.transformed(Transform3D(Basis.IDENTITY, -offset))
		var cs := CollisionShape3D.new()
		cs.shape = md.trimesh_shape()
		body.add_child(cs)

static func make_static_body(surface: StringName) -> StaticBody3D:
	var b := StaticBody3D.new()
	b.collision_layer = 1
	b.collision_mask = 0
	b.set_meta("surface", surface)
	var pm := PhysicsMaterial.new()
	pm.friction = 0.8
	pm.bounce = 0.25
	b.physics_material_override = pm
	return b
