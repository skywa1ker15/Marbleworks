class_name HUD
extends Control
## In-game overlay. Talks to LevelRuntime through signals only; emits user intents.

signal pause_requested()
signal restart_requested()
signal release_requested()
signal hint_requested()
signal camera_requested()
signal insets_changed(top_px: float, bottom_px: float)

var rt: LevelRuntime
var _top: VBoxContainer
var _title: Label
var _obj: Label
var _gems_l: Label
var _moves_l: Label
var _par: int = 0
var _bottom: Control
var _release: UIButton
var _hint: UIButton
var _hint_badge: Label
var _cam: UIButton
var _toast_holder: Control
var _toast: UIToast
var _release_tween: Tween
var _pulse: Tween

func _init() -> void:
	set_anchors_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_IGNORE

func _ready() -> void:
	_build()
	resized.connect(_layout)
	_layout()

func _build() -> void:
	_top = VBoxContainer.new()
	_top.add_theme_constant_override("separation", 12)
	_top.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_top)
	var bar := HBoxContainer.new()
	bar.add_theme_constant_override("separation", 14)
	bar.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_top.add_child(bar)
	var pause := UIButton.round_icon("pause", "cream", 104.0)
	pause.pressed.connect(func(): pause_requested.emit())
	bar.add_child(pause)
	var info := UIPanel.new("glass", 14, 34)
	info.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	info.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var iv := VBoxContainer.new()
	iv.add_theme_constant_override("separation", 0)
	iv.mouse_filter = Control.MOUSE_FILTER_IGNORE
	info.add_child(iv)
	_title = UITheme.label("", 36, Palette.TURQUOISE_DEEP, true, HORIZONTAL_ALIGNMENT_CENTER)
	_title.clip_text = true
	iv.add_child(_title)
	_obj = UITheme.label("", 25, Palette.INK_SOFT, false, HORIZONTAL_ALIGNMENT_CENTER)
	_obj.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_obj.max_lines_visible = 2
	iv.add_child(_obj)
	bar.add_child(info)
	var rs := UIButton.round_icon("restart", "cream", 104.0)
	rs.pressed.connect(func(): restart_requested.emit())
	bar.add_child(rs)
	# counters
	var cr := HBoxContainer.new()
	cr.alignment = BoxContainer.ALIGNMENT_CENTER
	cr.add_theme_constant_override("separation", 16)
	cr.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_top.add_child(cr)
	var gp := _pill()
	var gh := HBoxContainer.new()
	gh.add_theme_constant_override("separation", 10)
	gh.mouse_filter = Control.MOUSE_FILTER_IGNORE
	gp.add_child(gh)
	var gi := UIIcon.new("gem", 40, Palette.ROSE)
	gh.add_child(gi)
	_gems_l = UITheme.label("0/0", 34, Palette.INK, true)
	gh.add_child(_gems_l)
	cr.add_child(gp)
	var mp := _pill()
	var mh := HBoxContainer.new()
	mh.add_theme_constant_override("separation", 10)
	mh.mouse_filter = Control.MOUSE_FILTER_IGNORE
	mp.add_child(mh)
	mh.add_child(UITheme.label("MOVES", 24, Palette.INK_SOFT, true))
	_moves_l = UITheme.label("0", 34, Palette.INK, true)
	mh.add_child(_moves_l)
	cr.add_child(mp)
	# toast holder
	_toast_holder = Control.new()
	_toast_holder.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_toast_holder)
	# bottom
	_bottom = Control.new()
	_bottom.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_bottom)
	_hint = UIButton.round_icon("hint", "gold", 116.0)
	_hint.pressed.connect(func(): hint_requested.emit())
	_bottom.add_child(_hint)
	_hint_badge = UITheme.label("", 24, Palette.IVORY, true, HORIZONTAL_ALIGNMENT_CENTER)
	_hint_badge.visible = false
	_hint_badge.size = Vector2(70, 36)
	_hint_badge.add_theme_stylebox_override("normal", _badge_style())
	_bottom.add_child(_hint_badge)
	_release = UIButton.new("RELEASE", "turq", 60, "play", Vector2(500, 156))
	_release.radius = 78
	_release.lip = 16
	_release._style()
	_release.click_sfx = &"release_click"
	_release.pressed.connect(func(): release_requested.emit())
	_bottom.add_child(_release)
	_cam = UIButton.round_icon("camera", "cream", 116.0)
	_cam.click_sfx = &"camera_reset"
	_cam.pressed.connect(func(): camera_requested.emit())
	_bottom.add_child(_cam)

func _badge_style() -> StyleBoxFlat:
	var sb := StyleBoxFlat.new()
	sb.bg_color = Palette.TURQUOISE_DEEP
	sb.set_corner_radius_all(18)
	sb.border_color = Palette.IVORY
	sb.set_border_width_all(3)
	sb.anti_aliasing = true
	return sb

func _pill() -> UIPanel:
	var p := UIPanel.new("glass", 12, 30)
	p.mouse_filter = Control.MOUSE_FILTER_IGNORE
	p.custom_minimum_size = Vector2(0, 68)
	return p

func _layout() -> void:
	if _top == null:
		return
	var m := UITheme.safe_margins(self)
	var avail := size.x - m.x - m.z - 40.0
	var w := minf(avail, 1040.0)
	var x0 := m.x + 20.0 + (avail - w) / 2.0
	_top.position = Vector2(x0, m.y + 16.0)
	_top.size = Vector2(w, 10)
	_toast_holder.position = Vector2(x0, m.y + 300.0)
	_toast_holder.size = Vector2(w, 10)
	_bottom.position = Vector2(x0, size.y - m.w - 34.0 - 160.0)
	_bottom.size = Vector2(w, 160)
	_hint.position = Vector2(0, 160.0 - _hint.size.y - 8.0)
	_cam.position = Vector2(w - _cam.size.x, 160.0 - _cam.size.y - 8.0)
	_release.position = Vector2((w - _release.size.x) / 2.0, 160.0 - _release.size.y)
	_hint_badge.position = _hint.position + Vector2(_hint.size.x - 52.0, -10.0)
	insets_changed.emit(_top.position.y + _top.get_combined_minimum_size().y, size.y - _bottom.position.y)

# ------------------------------------------------------------------ binding
func bind(runtime: LevelRuntime) -> void:
	rt = runtime
	var d := rt.def
	_title.text = "LEVEL %d  ·  %s" % [int(d.get("id", 0)), String(d.get("name", ""))]
	_obj.text = String(d.get("objective", ""))
	_par = int(d.get("par_moves", 0))
	rt.moves_changed.connect(_on_moves)
	rt.gems_changed.connect(_on_gems)
	rt.state_changed.connect(_on_state)
	rt.hint_shown.connect(_on_hint)
	_on_moves(rt.moves)
	_on_gems(rt.gems, rt.gems_total)
	_on_state(rt.state)

func _on_moves(m: int) -> void:
	_moves_l.text = str(m) if _par <= 0 else "%d / %d" % [m, _par]
	_moves_l.add_theme_color_override("font_color", Palette.ROSE_DEEP if (_par > 0 and m > _par) else Palette.INK)
	_bump(_moves_l)

func _on_gems(c: int, t: int) -> void:
	_gems_l.text = "%d/%d" % [c, t]
	_bump(_gems_l)

func _bump(l: Control) -> void:
	if not is_inside_tree():
		return
	l.pivot_offset = l.size / 2.0
	var tw := create_tween()
	tw.tween_property(l, "scale", Vector2(1.25, 1.25), 0.08)
	tw.tween_property(l, "scale", Vector2.ONE, 0.2).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)

func _on_state(s: int) -> void:
	match s:
		LevelRuntime.State.READY:
			_show_release(true)
		LevelRuntime.State.INTRO:
			_show_release(false)
		LevelRuntime.State.WON, LevelRuntime.State.LOST:
			_show_release(false)
			var tw := create_tween()
			tw.tween_property(_top, "modulate:a", 0.0, 0.25)
			_bottom.visible = false
		LevelRuntime.State.RUNNING:
			_show_release(false)
			_top.modulate.a = 1.0
			_bottom.visible = true
	if s == LevelRuntime.State.READY:
		_top.modulate.a = 1.0
		_bottom.visible = true

func _show_release(on: bool) -> void:
	if _release_tween and _release_tween.is_valid():
		_release_tween.kill()
	if _pulse and _pulse.is_valid():
		_pulse.kill()
	if on:
		_release.visible = true
		_release.disabled = false
		_release.pivot_offset = _release.size / 2.0
		_release.scale = Vector2(0.4, 0.4)
		_release_tween = create_tween()
		_release_tween.tween_property(_release, "scale", Vector2.ONE, 0.45).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
		_release_tween.tween_callback(func():
			_pulse = create_tween().set_loops()
			_pulse.tween_property(_release, "scale", Vector2(1.035, 1.035), 0.7).set_trans(Tween.TRANS_SINE)
			_pulse.tween_property(_release, "scale", Vector2.ONE, 0.7).set_trans(Tween.TRANS_SINE))
	elif _release.visible:
		_release.disabled = true
		_release_tween = create_tween()
		_release_tween.tween_property(_release, "scale", Vector2(0.01, 0.01), 0.2).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_IN)
		_release_tween.tween_callback(func(): _release.visible = false)

func _on_hint(index: int, total: int, text: String) -> void:
	_hint_badge.visible = true
	_hint_badge.text = "%d/%d" % [index + 1, total]
	toast("HINT %d/%d" % [index + 1, total], text, 5.5)

func toast(title: String, body: String, hold: float = 4.0) -> void:
	if _toast and is_instance_valid(_toast):
		_toast.queue_free()
	_toast = UIToast.make(title, body, Palette.TURQUOISE_DEEP, minf(_toast_holder.size.x, 900.0))
	_toast.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	_toast_holder.add_child(_toast)
	await get_tree().process_frame
	if is_instance_valid(_toast):
		_toast.position.x = (_toast_holder.size.x - _toast.size.x) / 2.0
		_toast.play(hold)
