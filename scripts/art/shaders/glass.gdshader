shader_type spatial;
render_mode blend_mix, depth_draw_never, cull_back, diffuse_lambert;
// Transparent acrylic / glass / frosted glass tubes.
uniform vec4 tint : source_color = vec4(0.82, 0.95, 0.98, 1.0);
uniform float alpha_base : hint_range(0.0, 1.0) = 0.10;
uniform float fresnel_power = 3.0;
uniform float fresnel_alpha : hint_range(0.0, 1.0) = 0.55;
uniform float frost : hint_range(0.0, 1.0) = 0.0;
uniform float emission_amount : hint_range(0.0, 2.0) = 0.15;

float hash21(vec2 p) {
	p = fract(p * vec2(123.34, 456.21));
	p += dot(p, p + 45.32);
	return fract(p.x * p.y);
}

void fragment() {
	float f = pow(1.0 - clamp(dot(normalize(NORMAL), normalize(VIEW)), 0.0, 1.0), fresnel_power);
	float speck = hash21(floor(UV * vec2(40.0, 40.0)));
	ALBEDO = tint.rgb;
	ALPHA = clamp(alpha_base + f * fresnel_alpha + frost * 0.25 + frost * 0.05 * speck, 0.0, 0.92);
	ROUGHNESS = mix(0.04, 0.55, frost);
	SPECULAR = 0.9;
	METALLIC = 0.0;
	EMISSION = tint.rgb * f * emission_amount;
}
