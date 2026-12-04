class_name ScreenTransition
extends ColorRect
## Iris wipe overlay: a circular aperture (with a turquoise rim) closes onto a point and re-opens.

const SHADER := """
shader_type canvas_item;
uniform vec2 rect_size = vec2(1080.0, 1920.0);
uniform vec2 center = vec2(540.0, 960.0);
uniform float radius = 2000.0;
uniform vec4 fill_color : source_color = vec4(0.965, 0.92, 0.827, 1.0);
uniform vec4 rim_color : source_color = vec4(0.18, 0.71, 0.66, 1.0);
void fragment() {
	float d = length(UV * rect_size - center);
	float a = smoothstep(radius - 1.5, radius + 1.5, d);
	float rim = 1.0 - smoothstep(radius + 14.0, radius + 20.0, d);
	vec3 c = mix(fill_color.rgb, rim_color.rgb, rim);
	COLOR = vec4(c, a);
}
"""

var busy: bool = false
var _mat: ShaderMaterial
var _r: float = 3000.0:
	set(v):
		_r = v
		if _mat:
			_mat.set_shader_parameter("radius", v)

func _init() -> void:
	set_anchors_preset(Control.PRESET_FULL_RECT)
	color = Color.WHITE
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	var sh := Shader.new()
	sh.code = SHADER
	_mat = ShaderMaterial.new()
	_mat.shader = sh
	material = _mat
	visible = false

func _sync(center: Vector2) -> void:
	_mat.set_shader_parameter("rect_size", size)
	_mat.set_shader_parameter("center", center)

func _max_radius(center: Vector2) -> float:
	return maxf(maxf(center.length(), (size - center).length()), maxf(Vector2(center.x, size.y - center.y).length(), Vector2(size.x - center.x, center.y).length())) + 40.0

## Close the iris onto `center`. Await the returned signal-like coroutine.
func close_iris(center: Vector2, dur: float = 0.34) -> void:
	busy = true
	visible = true
	mouse_filter = Control.MOUSE_FILTER_STOP
	center = center.clamp(Vector2.ZERO, size)
	_sync(center)
	_r = _max_radius(center)
	AudioMgr.sfx(&"whoosh")
	var tw := create_tween()
	tw.tween_property(self, "_r", -6.0, dur).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_IN)
	await tw.finished

func open_iris(center: Vector2, dur: float = 0.42) -> void:
	visible = true
	center = center.clamp(Vector2.ZERO, size)
	_sync(center)
	_r = -6.0
	var tw := create_tween()
	tw.tween_property(self, "_r", _max_radius(center), dur).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	await tw.finished
	visible = false
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	busy = false
