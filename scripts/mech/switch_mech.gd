class_name SwitchMech
extends MechBase
## Player-operated lever / button / dial that drives other mechanisms.
## def: {t:"switch", id, pos:[x,y,z] floor point, kind:"lever|button|dial", targets:[ids], states:2, values:[..] (value sent per state),
##       timer:sec (auto-reset to state 0), style:"turq", dir/rot (lever swing plane)}

var nstates := 2
var values: Array = []
var targets: Array = []
var timer := 0.0
var _t_left := 0.0
var kind := "lever"
var _stick: Node3D

func _build() -> void:
	kind = def.get("kind", "lever")
	nstates = int(def.get("states", 2))
	targets = def.get("targets", [])
	timer = float(def.get("timer", 0.0))
	values = def.get("values", [])
	var p := PartBuilder.v3(def["pos"])
	var style: String = def.get("style", "coral")
	interactive = true
	pick_pos = p + Vector3(0, 0.45, 0)
	pick_radius = 0.7
	position = p
	_visual_root.position = Vector3.ZERO
	var base_mat := Materials.get_mat("wood_dark" if style in ["coral", "turq", "mint", "cream", "wood"] else "chrome")
	var yaw := PartBuilder.yaw_from(def)
	_visual_root.rotation.y = yaw
	var bm := MeshInstance3D.new()
	bm.mesh = MeshFactory.rounded_box(Vector3(0.55, 0.16, 0.38), 0.05, 3).transformed(Transform3D(Basis.IDENTITY, Vector3(0, 0.08, 0))).to_mesh(base_mat)
	_visual_root.add_child(bm)
	_stick = Node3D.new()
	_stick.position = Vector3(0, 0.16, 0)
	_visual_root.add_child(_stick)
	var st_mat := Materials.get_mat("steel" if kind != "button" else style)
	var mi := MeshInstance3D.new()
	match kind:
		"button":
			mi.mesh = MeshFactory.cylinder(0.17, 0.12, 20, 0.03).to_mesh(Materials.get_mat(style))
			_stick.add_child(mi)
		"dial":
			mi.mesh = MeshFactory.cylinder(0.2, 0.1, 24, 0.03).to_mesh(Materials.get_mat(style))
			_stick.add_child(mi)
			var nub := MeshInstance3D.new()
			nub.mesh = MeshFactory.rounded_box(Vector3(0.05, 0.05, 0.18), 0.015, 2).to_mesh(Materials.get_mat("cream"))
			nub.position = Vector3(0, 0.07, -0.09)
			_stick.add_child(nub)
		_:
			mi.mesh = MeshFactory.cylinder(0.035, 0.42, 10, 0.01).to_mesh(st_mat)
			_stick.add_child(mi)
			var knob := MeshInstance3D.new()
			var sm := SphereMesh.new(); sm.radius = 0.09; sm.height = 0.18
			knob.mesh = sm
			knob.material_override = Materials.get_mat(style)
			knob.position = Vector3(0, 0.44, 0)
			_stick.add_child(knob)
	_apply_visual(0, true)

func _apply_visual(s: int, immediate := false) -> void:
	var tgt_rot := Vector3.ZERO
	var tgt_pos := Vector3(0, 0.16, 0)
	match kind:
		"lever":
			var f := float(s) / maxf(nstates - 1, 1)
			tgt_rot = Vector3(0, 0, deg_to_rad(lerpf(38.0, -38.0, f)))
		"button":
			tgt_pos.y = 0.16 - (0.05 if s > 0 else 0.0)
		"dial":
			tgt_rot = Vector3(0, -TAU * float(s) / float(nstates), 0)
	if immediate:
		_stick.rotation = tgt_rot
		_stick.position = tgt_pos
	else:
		var tw := create_tween().set_parallel(true).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
		tw.tween_property(_stick, "rotation", tgt_rot, 0.22)
		tw.tween_property(_stick, "position", tgt_pos, 0.12)

func _value_of(s: int) -> int:
	return int(values[s]) if s < values.size() else s

func tap() -> bool:
	state = (state + 1) % nstates
	_apply_visual(state)
	_t_left = timer
	Snd.sfx(&"lever_clunk" if kind == "lever" else (&"button_press" if kind == "button" else &"switch_flip"))
	Snd.haptic("tap")
	emit_to(targets, _value_of(state))
	state_changed.emit(mech_id, state)
	return true

func physics_tick(dt: float) -> void:
	if timer > 0.0 and state != 0:
		_t_left -= dt
		if _t_left <= 0.0:
			state = 0
			_apply_visual(0)
			emit_to(targets, _value_of(0))

func reset_mech() -> void:
	super.reset_mech()
	_apply_visual(0, true)
	emit_to(targets, _value_of(0))
