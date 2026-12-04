class_name MoverMech
extends MechBase
## Generic kinematic mover. Parts are authored in WORLD coordinates for pose 0; poses are deltas about `pivot`.
## Handles turntables (spin+steps), sliding bridges/platforms, drawbridges, diverter flaps, gates, tilt tables.
##   def: {t:"mover", id, pivot:[x,y,z], parts:[...part defs...],
##         poses:[{p:[dx,dy,dz], r:[rx,ry,rz deg]}, ...]   (explicit states)   OR   spin:[rx,ry,rz], steps:n (cycle)
##         tap:true | sources:[ids], dur:0.9, snap:true (small overshoot lock), sound:"turntable|slide|gate|none",
##         pick:[x,y,z] (indicator position), label}

var body: AnimatableBody3D
var pivot := Vector3.ZERO
var poses: Array = []
var spin := Vector3.ZERO
var steps := 0
var count := 0                 # unbounded step counter (spin mode)
var dur := 0.9
var snap := false
var sound := "slide"
var _from_pose := {"p": Vector3.ZERO, "r": Vector3.ZERO}
var _to_pose := {"p": Vector3.ZERO, "r": Vector3.ZERO}
var _cur_pose := {"p": Vector3.ZERO, "r": Vector3.ZERO}
var _t := 1.0
var moving := false
var _loop_key := ""
var hold := 0.0
var _hold_left := 0.0

func _build() -> void:
	pivot = PartBuilder.v3(def.get("pivot", def["parts"][0].get("pos", [0, 0, 0]) if def.has("parts") and def["parts"].size() > 0 and def["parts"][0].has("pos") else [0, 0, 0]))
	if def.has("pivot"):
		pivot = PartBuilder.v3(def["pivot"])
	dur = float(def.get("dur", 0.9))
	snap = def.get("snap", false)
	hold = float(def.get("hold", 0.0))
	sound = def.get("sound", "slide")
	steps = int(def.get("steps", 0))
	if def.has("spin"):
		spin = PartBuilder.v3(def["spin"])
	for p in def.get("poses", []):
		poses.append({"p": PartBuilder.v3(p.get("p", [0, 0, 0])), "r": PartBuilder.v3(p.get("r", [0, 0, 0]))})
	if poses.is_empty():
		poses.append({"p": Vector3.ZERO, "r": Vector3.ZERO})
	body = AnimatableBody3D.new()
	body.sync_to_physics = true
	body.collision_layer = 1
	body.collision_mask = 0
	var pm := PhysicsMaterial.new()
	pm.friction = 0.9
	pm.bounce = 0.2
	body.physics_material_override = pm
	body.set_meta("surface", StringName(def.get("surface", "wood")))
	add_child(body)
	body.global_position = pivot
	var bounds := AABB()
	var first := true
	for pd in def["parts"]:
		var g := PartBuilder.build(pd)
		add_geo_visuals(body, g, pivot)
		add_geo_collision(body, g, pivot)
		var bb := g.compute_bounds()
		bounds = bb if first else bounds.merge(bb)
		first = false
		if g.surface != &"wood":
			body.set_meta("surface", g.surface)
	interactive = def.get("tap", false) or def.get("drag", false)
	if def.has("pick"):
		pick_pos = PartBuilder.v3(def["pick"])
	else:
		pick_pos = bounds.get_center() + Vector3(0, 0.35, 0)
	pick_radius = float(def.get("pick_radius", 0.9))
	_cur_pose = _pose_for(0)
	_apply_pose(_cur_pose)

func _pose_for(idx_or_count: int) -> Dictionary:
	if steps > 0 and spin != Vector3.ZERO:
		return {"p": Vector3.ZERO, "r": spin * float(idx_or_count)}
	var i := clampi(idx_or_count, 0, poses.size() - 1)
	return poses[i]

func state_count() -> int:
	if steps > 0:
		return steps
	return maxi(poses.size(), 1)

func _apply_pose(pz: Dictionary) -> void:
	var r: Vector3 = pz["r"]
	var b := Basis.from_euler(Vector3(deg_to_rad(r.x), deg_to_rad(r.y), deg_to_rad(r.z)), EULER_ORDER_YXZ)
	body.global_transform = Transform3D(b, pivot + pz["p"])

func go_state(s: int, immediate := false) -> void:
	var n := state_count()
	var tgt: int
	if steps > 0 and spin != Vector3.ZERO:
		# choose the forward direction around the cycle
		var cur := count
		var want := ((s % n) + n) % n
		var cur_mod := ((cur % n) + n) % n
		var fwd := (want - cur_mod + n) % n
		tgt = cur + fwd
		if fwd == 0 and s != cur_mod:
			tgt = cur
		count = tgt
		state = want
	else:
		tgt = clampi(s, 0, n - 1)
		state = tgt
	if immediate:
		_cur_pose = _pose_for(tgt)
		_apply_pose(_cur_pose)
		_t = 1.0
		moving = false
		return
	_from_pose = _cur_pose.duplicate()
	_to_pose = _pose_for(tgt)
	if (_from_pose["p"] as Vector3).is_equal_approx(_to_pose["p"]) and (_from_pose["r"] as Vector3).is_equal_approx(_to_pose["r"]):
		return
	_t = 0.0
	if not moving:
		_start_sound()
	moving = true
	state_changed.emit(mech_id, state)

func _start_sound() -> void:
	match sound:
		"turntable": Snd.sfx(&"clack_wood", 0.7, 0.9)
		"gate":
			Snd.sfx(&"gate_open" if state > 0 else &"gate_close")
		"slide":
			_loop_key = "mv_" + mech_id
			Snd.loop_start(StringName(_loop_key), &"slide_motor", 0.5)
		"lift":
			_loop_key = "mv_" + mech_id
			Snd.loop_start(StringName(_loop_key), &"lift_motor", 0.55)

func _end_sound() -> void:
	match sound:
		"turntable": Snd.sfx(&"turntable_click", 0.9)
		"slide":
			Snd.loop_stop(StringName(_loop_key))
			Snd.sfx(&"clack_wood", 0.8)
		"lift":
			Snd.loop_stop(StringName(_loop_key))
			Snd.sfx(&"lift_arrive", 0.9)
		"gate":
			pass

func tap() -> bool:
	if not interactive or not def.get("tap", false):
		return false
	go_state(state + 1)
	_hold_left = hold
	return true

func _on_inputs_changed() -> void:
	if def.has("sources"):
		go_state(effective_input())

func reset_mech() -> void:
	super.reset_mech()
	count = 0
	if _loop_key != "":
		Snd.loop_stop(StringName(_loop_key))
	go_state(0, true)

func physics_tick(dt: float) -> void:
	if hold > 0.0 and not moving and state != 0 and def.has("sources") == false:
		_hold_left -= dt
		if _hold_left <= 0.0:
			go_state(0)
	if not moving:
		return
	_t = minf(1.0, _t + dt / maxf(dur, 0.05))
	var e := _t * _t * (3.0 - 2.0 * _t)
	if snap:
		# ease out with a tiny overshoot to feel like it locks into place
		var c1 := 1.2
		var x := _t - 1.0
		e = 1.0 + (c1 + 1.0) * x * x * x + c1 * x * x
		e = clampf(e, 0.0, 1.06)
	var p: Vector3 = (_from_pose["p"] as Vector3).lerp(_to_pose["p"], e)
	var r: Vector3 = (_from_pose["r"] as Vector3).lerp(_to_pose["r"], e)
	_apply_pose({"p": p, "r": r})
	move_indicator(pick_pos + p + Vector3(0, 0.1, 0))
	if _t >= 1.0:
		_cur_pose = _to_pose.duplicate()
		_apply_pose(_cur_pose)
		moving = false
		_end_sound()
