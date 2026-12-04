shader_type spatial;
render_mode unshaded, blend_add, depth_draw_never, cull_disabled, depth_test_disabled;
// Billboard glow ring used for interaction indicators / hints / goal halo.
uniform vec4 glow_color : source_color = vec4(1.0, 0.9, 0.55, 1.0);
uniform float intensity = 1.0;
uniform float speed = 2.4;
uniform float ring_radius = 0.72;
uniform float phase = 0.0;
uniform float fill : hint_range(0.0, 1.0) = 0.12;

void vertex() {
	MODELVIEW_MATRIX = VIEW_MATRIX * mat4(INV_VIEW_MATRIX[0], INV_VIEW_MATRIX[1], INV_VIEW_MATRIX[2], MODEL_MATRIX[3]);
	MODELVIEW_MATRIX = MODELVIEW_MATRIX * mat4(vec4(length(MODEL_MATRIX[0].xyz), 0.0, 0.0, 0.0), vec4(0.0, length(MODEL_MATRIX[1].xyz), 0.0, 0.0), vec4(0.0, 0.0, length(MODEL_MATRIX[2].xyz), 0.0), vec4(0.0, 0.0, 0.0, 1.0));
}

void fragment() {
	vec2 q = UV * 2.0 - 1.0;
	float d = length(q);
	float pulse = 0.5 + 0.5 * sin(TIME * speed + phase);
	float r = ring_radius + 0.04 * pulse;
	float ring = smoothstep(0.045, 0.0, abs(d - r)) * smoothstep(1.0, 0.85, d);
	float halo = smoothstep(1.0, 0.2, d) * fill * (0.6 + 0.4 * pulse);
	float a = (ring * (0.7 + 0.5 * pulse) + halo) * intensity;
	ALBEDO = glow_color.rgb * a;
	ALPHA = clamp(a, 0.0, 1.0);
}
