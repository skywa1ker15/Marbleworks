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
	var toy := _toy_color(style)
	var panel_mat := _glossy(Color("f3e6d4"), 0.35)
	var knob_mat := _glossy(toy, 0.22)
	var metal := Materials.get_mat("chrome")
	_visual_root.rotation.y = PartBuilder.yaw_from(def)
	# rounded pastel panel with tiny screws
	var bm := MeshInstance3D.new()
	bm.mesh = MeshFactory.rounded_box(Vector3(0.62, 0.12, 0.46), 0.05, 3).transformed(Transform3D(Basis.IDENTITY, Vector3(0, 0.06, 0))).to_mesh(panel_mat)
	_visual_root.add_child(bm)
	var scr := MeshData.new()
	for sx in [-1, 1]:
		for sz in [-1, 1]:
			scr.append(MeshFactory.dome_bolt(0.025, 0.02, 6), Transform3D(Basis.IDENTITY, Vector3(0.25 * sx, 0.12, 0.17 * sz)))
	var sm_i := MeshInstance3D.new()
	sm_i.mesh = scr.to_mesh(metal)
	_visual_root.add_child(sm_i)
	# metal base ring / collar
	var ring := MeshInstance3D.new()
	ring.mesh = MeshFactory.cylinder(0.2 if kind != "lever" else 0.15, 0.05, 24, 0.015).transformed(Transform3D(Basis.IDENTITY, Vector3(0, 0.12, 0))).to_mesh(metal)
	_visual_root.add_child(ring)
	_stick = Node3D.new()
	_stick.position = Vector3(0, 0.16, 0)
	_visual_root.add_child(_stick)
	var mi := MeshInstance3D.new()
	match kind:
		"button":
			var prof: Array = [Vector2(0, 0), Vector2(0.17, 0), Vector2(0.18, 0.04), Vector2(0.17, 0.09)]
			for k in range(1, 5):
				var an := PI * 0.5 * float(k) / 4.0
				prof.append(Vector2(0.17 * cos(an), 0.09 + 0.07 * sin(an)))
			mi.mesh = MeshFactory.lathe(prof, 24, 50.0).to_mesh(knob_mat)
			_stick.add_child(mi)
		"dial":
			mi.mesh = MeshFactory.gear(14, 0.2, 0.18, 0.13, 0.0, 0.015).to_mesh(knob_mat)
			_stick.add_child(mi)
			var nub := MeshInstance3D.new()
			nub.mesh = MeshFactory.rounded_box(Vector3(0.05, 0.03, 0.14), 0.012, 2).to_mesh(_glossy(Color("fff4e0"), 0.3))
			nub.position = Vector3(0, 0.14, -0.09)
			_stick.add_child(nub)
		_:
			# chunky toggle bat: tapered shaft + fat glossy tip
			mi.mesh = MeshFactory.cone_frustum(0.07, 0.045, 0.34, 14).to_mesh(metal)
			_stick.add_child(mi)
			var knob := MeshInstance3D.new()
			var sph := SphereMesh.new(); sph.radius = 0.1; sph.height = 0.2
			knob.mesh = sph
			knob.material_override = knob_mat
			knob.position = Vector3(0, 0.38, 0)
			_stick.add_child(knob)
	_apply_visual(0, true)

static func _toy_color(style: String) -> Color:
	match style:
		"turq", "mint": return Color("8a5cf0")
		"cream", "ivory": return Color("ff8a2a")
		"coral": return Color("ff6f5e")
		_: return Color("ff8a2a")

static func _glossy(c: Color, rough: float) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.albedo_color = c
	m.roughness = rough
	m.metallic_specular = 0.7
	m.clearcoat_enabled = true
	m.clearcoat = 0.8
	m.clearcoat_roughness = 0.1
	return m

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
