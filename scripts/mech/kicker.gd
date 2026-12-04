class_name KickerMech
extends MechBase
## Spring launcher / flipper. Fires when triggered; if the marble sits on it it gets launched.
## def: {t:"kicker", id, pos:[x,y,z] marble rest point on the pad (floor), dir:[dx,dz], power:5.5, lift:2.0, tap:bool, sources:[ids], style}
var power := 5.5
var lift := 2.0
var dir := Vector3.RIGHT
var base_pos := Vector3.ZERO
var _paddle: MeshInstance3D
var _prev_in := 0
func _build() -> void:
	base_pos = PartBuilder.v3(def["pos"])
	power = float(def.get("power", 5.5))
	lift = float(def.get("lift", 2.0))
	var yaw := PartBuilder.yaw_from(def)
	dir = Vector3(cos(yaw), 0, -sin(yaw))
	interactive = def.get("tap", false)
	pick_pos = base_pos + Vector3(0, 0.3, 0)
	var style: String = def.get("style", "coral")
	var d := {"t": "plate", "pos": def["pos"], "size": [0.9, 0.9], "rot": rad_to_deg(yaw), "style": style, "rails": "nsw", "thick": 0.14}
	var body := make_static_body(&"wood")
	add_child(body)
	var g := PartBuilder.build_plate(d)
	add_geo_visuals(body, g)
	add_geo_collision(body, g)
	_paddle = MeshInstance3D.new()
	_paddle.mesh = MeshFactory.cylinder(0.3, 0.05, 24, 0.015).to_mesh(Materials.get_mat("brass"))
	_paddle.position = base_pos + Vector3(0, 0.03, 0)
	add_child(_paddle)
func tap() -> bool:
	_fire()
	return true
func _on_inputs_changed() -> void:
	var v := effective_input()
	if v > 0 and _prev_in == 0:
		_fire()
	_prev_in = v
func _fire() -> void:
	Snd.sfx(&"launcher_fire")
	_grip_cd = 0.5
	var tw := create_tween()
	tw.tween_property(_paddle, "position:y", base_pos.y + 0.2, 0.05)
	tw.tween_property(_paddle, "position:y", base_pos.y + 0.03, 0.25)
	var m: Marble = level.marble
	if m and not m.held:
		var rel := m.global_position - base_pos
		if Vector2(rel.x, rel.z).length() < 0.55 and rel.y > -0.1 and rel.y < 0.6:
			m.linear_velocity = dir * power + Vector3(0, lift, 0)
			level.fx.burst("spark", base_pos + Vector3(0, 0.2, 0), Color(1, 0.85, 0.5), 1.0)
func reset_mech() -> void:
	super.reset_mech()
	_prev_in = 0
var _grip_cd := 0.0
func physics_tick(dt: float) -> void:
	## Optional "grip": a sticky pad that damps the marble's planar speed so it comes to rest on the pad (def "grip": true).
	if not def.get("grip", false):
		return
	_grip_cd = maxf(0.0, _grip_cd - dt)
	if _grip_cd > 0.0:
		return
	var m: Marble = level.marble
	if m == null or m.held:
		return
	var rel := m.global_position - base_pos
	if Vector2(rel.x, rel.z).length() < 0.5 and rel.y > -0.1 and rel.y < 0.45:
		var v := m.linear_velocity
		v.y = 0.0
		m.add_accel(-v * 9.0)
