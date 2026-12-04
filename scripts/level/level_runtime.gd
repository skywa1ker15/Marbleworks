class_name LevelRuntime
extends Node3D
## The 3D level: stage, machine, marble, camera, input, rules. Public API is consumed by the HUD / GameScreen.

enum State { INTRO, READY, RUNNING, WON, LOST, PAUSED }
signal state_changed(state: int)
signal moves_changed(moves: int)
signal gems_changed(collected: int, total: int)
signal hint_shown(index: int, total: int, text: String)
signal completed(result: Dictionary)
signal failed(reason: String)
signal toast(text: String)

var def: Dictionary = {}
var state: int = State.INTRO
var moves: int = 0
var elapsed: float = 0.0
var gems: int = 0
var gems_total: int = 0
var hints_used: int = 0

var marble: Marble
var cam: OrbitCamera
var fx: LevelFx
var built: LevelBuilder.Result
var stage: Node3D
var headless := false
var skip_intro := false
var ui_top := 0.0
var ui_bottom := 0.0

var _pre_pause_state := State.READY
var _pointers: Dictionary = {}
var _pinch_prev := 0.0
var _gesture_moved := false
var _stuck_t := 0.0
var _toasted_stuck := false
var _script: Array = []
var _script_i := 0
var _script_wait := 0.0
var _script_active := false
var _won_hold := 0.0
var _hint_i := 0
var _goal_t := 0.0
var _sim_time := 0.0

func get_mech(id: String) -> MechBase:
	if built and built.mechs.has(id):
		return built.mechs[id]
	return null

func load_level(level_def: Dictionary) -> void:
	def = level_def
	headless = DisplayServer.get_name() == "headless"
	var world := int(def.get("world", 1))
	var q := Quality.get_params()
	var sd := get_node_or_null("/root/SaveData")
	if sd:
		Materials.set_theme(sd.selected("theme"))
	Materials.set_detail(1.0 if q.get("decor_level", 1) >= 1 else 0.0)
	stage = EnvFactory.build(world, q)
	add_child(stage)
	fx = LevelFx.new()
	add_child(fx)
	fx.setup(q)
	built = LevelBuilder.build(def, self)
	marble = Marble.new()
	marble.enable_audio = not headless
	add_child(marble)
	if sd:
		marble.set_skin(sd.selected("skin"))
	marble.hold_at(built.start_pos)
	marble.impacted.connect(_on_impact)
	marble.fell_on_base.connect(func(): _lose("fell"))
	cam = OrbitCamera.new()
	add_child(cam)
	if sd:
		cam.sensitivity = float(sd.get_setting("camera_sensitivity"))
	cam.frame(built.bounds, ui_top, ui_bottom)
	var tr := MarbleTrail.new()
	tr.target = marble
	tr.fx = fx
	add_child(tr)
	marble.trail = tr
	if sd:
		tr.set_style(sd.selected("trail"))
	gems_total = built.gems.size()
	gems_changed.emit(0, gems_total)
	moves_changed.emit(0)
	for m in built.mech_list:
		m.set_indicator_visible(true)
	# start pad marker
	var pad := MeshInstance3D.new()
	pad.mesh = MeshFactory.cylinder(0.3, 0.03, 20, 0.01).to_mesh(Materials.get_mat("brass"))
	pad.position = built.start_pos + Vector3(0, -0.22, 0)
	add_child(pad)
	if skip_intro or headless:
		_set_state(State.READY)
	else:
		_set_state(State.INTRO)
		cam.intro_sweep(2.2)
		get_tree().create_timer(2.2).timeout.connect(func():
			if state == State.INTRO:
				_set_state(State.READY)
				toast.emit(def.get("objective", "")))

func _set_state(s: int) -> void:
	state = s
	state_changed.emit(s)

func set_ui_insets(top: float, bottom: float) -> void:
	ui_top = top
	ui_bottom = bottom
	if cam:
		var vh := maxf(get_viewport().get_visible_rect().size.y, 1.0)
		cam.v_offset = (bottom - top) * 0.5 / vh * 2.0 * 0.0
		cam.h_offset = 0.0

# ------------------------------------------------------------------ controls
func release_marble() -> void:
	if state != State.READY:
		return
	marble.release()
	var nudge: Variant = def["start"].get("nudge", null)
	if nudge != null:
		marble.linear_velocity = PartBuilder.v3(nudge)
	_stuck_t = 0.0
	_toasted_stuck = false
	_set_state(State.RUNNING)
	Snd.sfx(&"release_click")

func restart() -> void:
	for m in built.mech_list:
		m.reset_mech()
	for g in built.gems:
		g["taken"] = false
		(g["node"] as Node3D).visible = true
	marble.hold_at(built.start_pos)
	marble.trail.clear()
	cam.reset(true)
	moves = 0
	gems = 0
	elapsed = 0.0
	_goal_t = 0.0
	_won_hold = 0.0
	hints_used = hints_used  # hints persist across retries
	moves_changed.emit(0)
	gems_changed.emit(0, gems_total)
	_set_state(State.READY)

func request_hint() -> void:
	var hints: Array = def.get("hints", [])
	if hints.is_empty():
		toast.emit(def.get("objective", ""))
		return
	var i := mini(_hint_i, hints.size() - 1)
	_hint_i = mini(_hint_i + 1, hints.size())
	hints_used += 1
	var hm: Array = def.get("hint_mechs", [])
	if i < hm.size():
		for id in hm[i]:
			var m := get_mech(str(id))
			if m:
				m.set_highlight(true)
				get_tree().create_timer(5.0).timeout.connect(func(): m.set_highlight(false))
	Snd.sfx(&"hint")
	hint_shown.emit(i, hints.size(), str(hints[i]))

func set_paused(p: bool) -> void:
	if p:
		if state != State.PAUSED:
			_pre_pause_state = state
			_set_state(State.PAUSED)
	elif state == State.PAUSED:
		_set_state(_pre_pause_state)

func reset_camera() -> void:
	cam.reset()
	Snd.sfx(&"camera_reset")

func zoom_step(dir: int) -> void:
	cam.zoom(0.85 if dir > 0 else 1.18)

# ------------------------------------------------------------------ interaction
func tap_mech(m: MechBase) -> bool:
	if state != State.READY and state != State.RUNNING:
		return false
	if not m.interactive:
		return false
	var counted := m.tap()
	if counted:
		m.press_feedback()
		moves += 1
		moves_changed.emit(moves)
	return counted

func pick_at(screen_pos: Vector2) -> MechBase:
	var best: MechBase = null
	var best_d := 1e9
	for m in built.mech_list:
		if not m.interactive:
			continue
		if cam.is_position_behind(m.pick_pos):
			continue
		var sp := cam.unproject_position(m.pick_pos)
		var r_px := absf(cam.unproject_position(m.pick_pos + cam.global_transform.basis.x * m.pick_radius).x - sp.x)
		r_px = maxf(r_px, 48.0)
		var d := sp.distance_to(screen_pos)
		if d < r_px and d / r_px < best_d:
			best_d = d / r_px
			best = m
	return best

func handle_gui_input(event: InputEvent) -> void:
	if state == State.PAUSED or cam == null:
		return
	if event is InputEventScreenTouch:
		if event.pressed:
			_pointers[event.index] = {"start": event.position, "pos": event.position, "moved": false}
			if _pointers.size() == 2:
				_pinch_prev = _pinch_dist()
				_gesture_moved = true
		else:
			if _pointers.has(event.index):
				var p: Dictionary = _pointers[event.index]
				if not p["moved"] and not _gesture_moved:
					var m := pick_at(event.position)
					if m:
						tap_mech(m)
				_pointers.erase(event.index)
				if _pointers.is_empty():
					_gesture_moved = false
	elif event is InputEventScreenDrag:
		if not _pointers.has(event.index):
			return
		var p: Dictionary = _pointers[event.index]
		p["pos"] = event.position
		if not p["moved"] and (event.position - p["start"]).length() > 14.0:
			p["moved"] = true
		if _pointers.size() == 1 and p["moved"]:
			cam.orbit(event.relative.x, event.relative.y)
		elif _pointers.size() == 2:
			var d := _pinch_dist()
			if _pinch_prev > 1.0 and d > 1.0:
				cam.zoom(clampf(_pinch_prev / d, 0.9, 1.1))
			_pinch_prev = d
			cam.pan(event.relative.x * 0.5, event.relative.y * 0.5)
	elif event is InputEventMouseButton and event.pressed:
		if event.button_index == MOUSE_BUTTON_WHEEL_UP:
			cam.zoom(0.92)
		elif event.button_index == MOUSE_BUTTON_WHEEL_DOWN:
			cam.zoom(1.08)

func _pinch_dist() -> float:
	var ps: Array = _pointers.values()
	if ps.size() < 2:
		return 0.0
	return (ps[0]["pos"] as Vector2).distance_to(ps[1]["pos"])

# ------------------------------------------------------------------ simulation
func _physics_process(dt: float) -> void:
	if state == State.PAUSED or built == null:
		return
	_sim_time += dt
	if _script_active:
		_run_script(dt)
	for m in built.mech_list:
		m.physics_tick(dt)
	if state != State.RUNNING:
		return
	elapsed += dt
	if built.goal_glow:
		var k := 1.0 + 0.06 * sin(elapsed * 3.0)
		built.goal_glow.scale = Vector3(k, k, k)
	var mp := marble.global_position
	for g in built.gems:
		if not g["taken"] and mp.distance_to(g["pos"]) < 0.42:
			g["taken"] = true
			(g["node"] as Node3D).visible = false
			gems += 1
			gems_changed.emit(gems, gems_total)
			fx.burst("gem", g["pos"], Color(1, 0.9, 0.4), 1.0)
			fx.burst("iris", g["pos"], Color(0, 0, 0, 0), 0.4)
			Snd.sfx(&"gem_collect")
			Snd.haptic("tap")
	# goal
	var gp := built.goal_pos
	var hd := Vector2(mp.x - gp.x, mp.z - gp.z).length()
	# damp inside the cup so the marble settles instead of bouncing out
	marble.linear_damp = 1.6 if (hd < built.goal_r * 1.05 and mp.y < gp.y + 0.15 and mp.y > gp.y - 0.7) else 0.04
	if hd < built.goal_r * 0.85 and mp.y < gp.y + 0.1 and mp.y > gp.y - 0.7:
		_goal_t += dt
		if _goal_t > 0.35:
			_win()
			return
	else:
		_goal_t = 0.0
	if mp.y < built.kill_y or marble.global_position.length() > 200.0:
		_lose("fell")
		return
	# stuck hint
	if marble.linear_velocity.length() < 0.06:
		_stuck_t += dt
		if _stuck_t > 4.0 and not _toasted_stuck:
			_toasted_stuck = true
			toast.emit("The marble is stuck. Change a mechanism, or restart.")
	else:
		_stuck_t = 0.0

func _on_impact(strength: float, surface: StringName) -> void:
	if state != State.RUNNING:
		return
	Snd.impact(surface, strength)
	if strength > 0.6:
		fx.burst("dust", marble.global_position - Vector3(0, 0.15, 0), Color(0, 0, 0, 0), 0.6 + strength * 0.4)

func _lose(reason: String) -> void:
	if state != State.RUNNING:
		return
	_set_state(State.LOST)
	Snd.sfx(&"level_fail")
	failed.emit(reason)

func _win() -> void:
	_set_state(State.WON)
	var par := int(def.get("par_moves", 1))
	var result := {"moves": moves, "time": elapsed, "gems": gems, "gems_total": gems_total,
		"star_flags": [true, moves <= par, gems >= gems_total],
		"hints_used": hints_used, "par_moves": par}
	var st := 1
	if moves <= par: st += 1
	if gems >= gems_total: st += 1
	result["stars"] = st
	# celebration
	fx.burst("confetti", built.goal_pos + Vector3(0, 0.6, 0), Color(0, 0, 0, 0), 0.8)
	fx.burst("iris", built.goal_pos + Vector3(0, 0.5, 0), Color(0, 0, 0, 0), 1.0)
	fx.burst("plume", built.goal_pos + Vector3(0, 0.1, 0), Color(0, 0, 0, 0), 1.0)
	fx.burst("glow", built.goal_pos + Vector3(0, 0.2, 0), Palette.GOAL_GLOW, 1.5)
	Snd.sfx(&"goal_reach")
	Snd.haptic("success")
	cam._t_target = cam._t_target.lerp(built.goal_pos, 0.25)
	cam._t_dist = maxf(cam.min_dist, cam._t_dist * 0.9)
	completed.emit(result)

# ------------------------------------------------------------------ scripted solution (validator + auto-play)
## steps: [{"a":"tap","id":"x"}, {"a":"wait","t":1.0}, {"a":"release"}]
func run_script(steps: Array) -> void:
	_script = steps
	_script_i = 0
	_script_wait = 0.0
	_script_active = true

func script_done() -> bool:
	return not _script_active

func _run_script(dt: float) -> void:
	if state == State.INTRO or state == State.PAUSED:
		return
	if _script_wait > 0.0:
		_script_wait -= dt
		return
	while _script_i < _script.size():
		var s: Dictionary = _script[_script_i]
		_script_i += 1
		match str(s.get("a", "")):
			"tap":
				var m := get_mech(str(s["id"]))
				if m:
					if state == State.READY or state == State.RUNNING:
						tap_mech(m)
				else:
					push_warning("script: unknown mech " + str(s["id"]))
			"wait":
				_script_wait = float(s.get("t", 0.5))
				return
			"release":
				release_marble()
	_script_active = false
