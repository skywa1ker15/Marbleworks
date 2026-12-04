class_name OrbitCamera
extends Camera3D
## Smoothly interpolated orbit / zoom / pan camera around a target. Portrait friendly (fixed horizontal FOV).

var target := Vector3.ZERO
var yaw := 0.6
var pitch := 0.62
var dist := 12.0
var _t_target := Vector3.ZERO
var _t_yaw := 0.6
var _t_pitch := 0.62
var _t_dist := 12.0
var home := {}
var sensitivity := 1.0
var min_dist := 4.0
var max_dist := 40.0
var bounds_r := 5.0
var locked := false

func _ready() -> void:
	keep_aspect = Camera3D.KEEP_WIDTH
	fov = 52.0
	near = 0.1
	far = 200.0
	current = true

## Frame a machine bounds so it fits the portrait viewport.
func frame(b: AABB, top_inset := 0.0, bottom_inset := 0.0) -> void:
	var c := b.get_center()
	bounds_r = maxf(b.size.length() * 0.5, 2.5)
	var d := bounds_r / sin(deg_to_rad(fov * 0.5)) * 0.95
	d = maxf(d, 6.0)
	home = {"target": c + Vector3(0, 0.0, 0), "yaw": 0.62, "pitch": 0.66, "dist": d}
	min_dist = d * 0.35
	max_dist = d * 1.8
	reset(true)

func reset(immediate := false) -> void:
	if home.is_empty():
		return
	_t_target = home["target"]
	_t_yaw = home["yaw"]
	_t_pitch = home["pitch"]
	_t_dist = home["dist"]
	if immediate:
		target = _t_target; yaw = _t_yaw; pitch = _t_pitch; dist = _t_dist
		_apply()

func orbit(dx: float, dy: float) -> void:
	if locked: return
	_t_yaw -= dx * 0.0065 * sensitivity
	_t_pitch = clampf(_t_pitch + dy * 0.0055 * sensitivity, 0.12, 1.45)

func zoom(factor: float) -> void:
	if locked: return
	_t_dist = clampf(_t_dist * factor, min_dist, max_dist)

func pan(dx: float, dy: float) -> void:
	if locked: return
	var right := global_transform.basis.x
	var up_flat := Vector3(-sin(yaw), 0, -cos(yaw)).normalized() * -1.0
	var s := _t_dist * 0.0016
	_t_target -= right * dx * s
	_t_target += up_flat * dy * s * 0.0
	_t_target.y += dy * s * 0.9
	var c: Vector3 = home.get("target", Vector3.ZERO)
	_t_target = c + (_t_target - c).limit_length(bounds_r * 0.7)

func intro_sweep(duration: float) -> void:
	yaw = _t_yaw - 1.4
	pitch = _t_pitch + 0.35
	dist = _t_dist * 1.35
	locked = true
	get_tree().create_timer(duration).timeout.connect(func(): locked = false)

func _process(dt: float) -> void:
	var k := 1.0 - exp(-dt * 7.0)
	target = target.lerp(_t_target, k)
	yaw = lerp_angle(yaw, _t_yaw, k)
	pitch = lerpf(pitch, _t_pitch, k)
	dist = lerpf(dist, _t_dist, k)
	_apply()

func _apply() -> void:
	var off := Vector3(sin(yaw) * cos(pitch), sin(pitch), cos(yaw) * cos(pitch)) * dist
	global_position = target + off
	look_at(target, Vector3.UP)
