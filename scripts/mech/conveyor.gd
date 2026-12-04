class_name ConveyorMech
extends MechBase
## Powered belt. def: {t:"conveyor", id, pos:[x,y,z] top centre, size:[len,wid], dir:[dx,dz]|rot, speed:1.8, sources:[ids] (optional, on when input>0), style:"icing", rails:"ns"}
var body: StaticBody3D
var dir := Vector3.RIGHT
var speed := 1.8
var half := Vector2(1, 0.4)
var top := Vector3.ZERO
var active := true
var _ribs: Array = []
var _rib_phase := 0.0
var _len := 2.0

func _build() -> void:
	var d := def.duplicate()
	d["t"] = "plate"
	var g := PartBuilder.build_plate(d)
	body = make_static_body(&"rubber")
	add_child(body)
	add_geo_visuals(body, g)
	add_geo_collision(body, g)
	top = PartBuilder.v3(def["pos"])
	var sz = def.get("size", [2.0, 0.8])
	_len = float(sz[0])
	half = Vector2(float(sz[0]) * 0.5, float(sz[1]) * 0.5)
	var yaw := PartBuilder.yaw_from(def)
	dir = Vector3(cos(yaw), 0, -sin(yaw))
	speed = float(def.get("speed", 1.8))
	active = not def.has("sources")
	var rib_mat := Materials.get_mat("rubber")
	var n := int(_len / 0.32)
	for i in n:
		var r := MeshInstance3D.new()
		r.mesh = MeshFactory.rounded_box(Vector3(0.09, 0.025, float(sz[1]) - 0.3), 0.01, 2).to_mesh(rib_mat)
		r.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		add_child(r)
		_ribs.append(r)
	_place_ribs()

func _place_ribs() -> void:
	var n := _ribs.size()
	for i in n:
		var u := fposmod(float(i) / n + _rib_phase, 1.0)
		var along := (u - 0.5) * (_len - 0.2)
		(_ribs[i] as Node3D).global_position = top + dir * along + Vector3(0, 0.012, 0)
		(_ribs[i] as Node3D).rotation.y = PartBuilder.yaw_from(def)

func _on_inputs_changed() -> void:
	active = effective_input() > 0

func reset_mech() -> void:
	super.reset_mech()
	active = not def.has("sources")
	_rib_phase = 0.0
	_place_ribs()

func physics_tick(dt: float) -> void:
	if not active:
		return
	_rib_phase = fposmod(_rib_phase + speed * dt / _len, 1.0)
	_place_ribs()
	var m: Marble = level.marble
	if m == null or m.held:
		return
	var rel := m.global_position - top
	var along := rel.dot(dir)
	var side := rel.dot(Vector3.UP.cross(dir))
	if absf(along) < half.x and absf(side) < half.y and rel.y > -0.1 and rel.y < 0.5:
		var vp := m.linear_velocity
		vp.y = 0
		var want := dir * speed
		m.add_accel((want - vp) * 6.0)
