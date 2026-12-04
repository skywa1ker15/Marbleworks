class_name Marble
extends RigidBody3D
## The marble: a real rigid body (Jolt). Mechanisms influence it only through physics and `add_accel`.

signal impacted(strength: float, surface: StringName)
signal fell_on_base()

const RADIUS := 0.2
const MAX_SPEED := 13.0

var surface: StringName = &"wood"
var on_ground := false
var planar_speed := 0.0
var _accel := Vector3.ZERO
var _prev_vel := Vector3.ZERO
var _impact_cd := 0.0
var _audio_tick := 0
var distance := 0.0
var skin_mesh: MeshInstance3D
var trail: MarbleTrail
var held := false
var enable_audio := true
var _base_hit := false
var _last_pos := Vector3.ZERO
var _settle := 0
var _hold_pos := Vector3.ZERO
var _snap_pending := false

func _init() -> void:
	collision_layer = 2
	collision_mask = 1
	mass = 1.0
	continuous_cd = true
	contact_monitor = true
	max_contacts_reported = 8
	can_sleep = false
	linear_damp = 0.04
	angular_damp = 0.25
	var pm := PhysicsMaterial.new()
	pm.friction = 0.7
	pm.bounce = 0.32
	physics_material_override = pm
	var cs := CollisionShape3D.new()
	var sh := SphereShape3D.new()
	sh.radius = RADIUS
	cs.shape = sh
	add_child(cs)
	var sm := SphereMesh.new()
	sm.radius = RADIUS
	sm.height = RADIUS * 2.0
	sm.radial_segments = 32
	sm.rings = 16
	skin_mesh = MeshInstance3D.new()
	skin_mesh.mesh = sm
	add_child(skin_mesh)
	body_entered.connect(_on_body_entered)

func set_skin(id: String) -> void:
	skin_mesh.material_override = MarbleSkin.make_material(id)

func hold_at(p: Vector3) -> void:
	held = true
	freeze_mode = RigidBody3D.FREEZE_MODE_KINEMATIC
	freeze = true
	global_position = p
	_hold_pos = p
	_snap_pending = false
	linear_damp = 0.04
	linear_velocity = Vector3.ZERO
	angular_velocity = Vector3.ZERO
	_prev_vel = Vector3.ZERO
	_last_pos = p
	_base_hit = false

func release() -> void:
	held = false
	_snap_pending = true
	freeze = false
	global_position = _hold_pos
	linear_velocity = Vector3.ZERO
	angular_velocity = Vector3.ZERO
	_settle = 8
	_prev_vel = Vector3.ZERO

func add_accel(a: Vector3) -> void:
	_accel += a

func _on_body_entered(b: Node) -> void:
	if b.has_meta("is_base") and not _base_hit:
		_base_hit = true
		fell_on_base.emit()

func _integrate_forces(state: PhysicsDirectBodyState3D) -> void:
	var dt := state.step
	if _snap_pending:
		_snap_pending = false
		var tr := state.transform
		tr.origin = _hold_pos
		state.transform = tr
		state.angular_velocity = Vector3.ZERO
		state.linear_velocity = Vector3.ZERO
	var v := state.linear_velocity
	if _accel != Vector3.ZERO:
		v += _accel * dt
		_accel = Vector3.ZERO
	if _settle > 0:
		_settle -= 1
		if v.length() > 3.0:
			v = v.normalized() * 3.0
	if v.length() > MAX_SPEED:
		v = v.normalized() * MAX_SPEED
	state.linear_velocity = v
	var cc := state.get_contact_count()
	var ground := false
	var surf: StringName = surface
	var bestn := 0.0
	for i in cc:
		var n := state.get_contact_local_normal(i)
		if absf(n.y) > 0.3:
			ground = true
		var o := state.get_contact_collider_object(i)
		if o and o.has_meta("surface") and absf(n.y) >= bestn:
			bestn = absf(n.y)
			surf = o.get_meta("surface")
	on_ground = ground
	if cc > 0:
		surface = surf
	# impact detection from velocity change (gravity compensated)
	_impact_cd = maxf(0.0, _impact_cd - dt)
	var expected := _prev_vel + state.total_gravity * dt
	var dv := (v - expected).length()
	if cc > 0 and dv > 0.85 and _impact_cd <= 0.0:
		_impact_cd = 0.07
		impacted.emit(clampf(dv / 4.5, 0.05, 1.6), surface)
	_prev_vel = v

func _physics_process(dt: float) -> void:
	if held:
		return
	var v := linear_velocity
	planar_speed = v.length()
	distance += global_position.distance_to(_last_pos)
	_last_pos = global_position
	if enable_audio:
		_audio_tick += 1
		if _audio_tick % 2 == 0:
			Snd.set_rolling(planar_speed if on_ground else 0.0, surface, on_ground)
