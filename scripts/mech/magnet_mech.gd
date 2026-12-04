class_name MagnetMech
extends MechBase
## Electromagnet pulling the (steel) marble. def: {t:"magnet", id, pos:[x,y,z] centre, radius:1.6, strength:14, tap:bool (toggle), sources:[ids], on:false}
var radius := 1.6
var strength := 14.0
var on := false
var center := Vector3.ZERO
var _glow: MeshInstance3D
var _gm: ShaderMaterial
func _build() -> void:
	center = PartBuilder.v3(def["pos"])
	radius = float(def.get("radius", 1.6))
	strength = float(def.get("strength", 14.0))
	interactive = def.get("tap", false)
	pick_pos = center + Vector3(0, 0.2, 0)
	var mi := MeshInstance3D.new()
	mi.mesh = MeshFactory.torus(0.2, 0.08, 20, 10).to_mesh(Materials.get_mat("copper"))
	mi.position = center
	add_child(mi)
	var core := MeshInstance3D.new()
	core.mesh = MeshFactory.cylinder(0.14, 0.2, 16, 0.02).to_mesh(Materials.get_mat("steel"))
	core.position = center + Vector3(0, -0.1, 0)
	add_child(core)
	_glow = MeshInstance3D.new()
	var q := QuadMesh.new(); q.size = Vector2(radius * 1.6, radius * 1.6)
	_glow.mesh = q
	_gm = Materials.glow_material(Color(0.5, 0.8, 1.0), 0.0, 0.6, 3.0, 0.0, 0.1)
	_glow.material_override = _gm
	_glow.top_level = true
	add_child(_glow)
	_glow.global_position = center + Vector3(0, -0.05, 0)
	_glow.rotation.x = -PI / 2
	set_on(def.get("on", false))
func set_on(v: bool) -> void:
	on = v
	_gm.set_shader_parameter("intensity", 1.2 if on else 0.0)
	if v: Snd.sfx(&"magnet_on")
func tap() -> bool:
	set_on(not on)
	return true
func _on_inputs_changed() -> void:
	set_on(effective_input() > 0)
func reset_mech() -> void:
	super.reset_mech()
	set_on(def.get("on", false))
func physics_tick(_dt: float) -> void:
	if not on: return
	var m: Marble = level.marble
	if m == null or m.held: return
	var d := center - m.global_position
	var l := d.length()
	if l < radius and l > 0.05:
		m.add_accel(d / l * strength * (1.0 - l / radius))
