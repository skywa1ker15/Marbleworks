shader_type spatial;
// Brushed metal / brass / polished connectors.
uniform vec4 metal_color : source_color = vec4(0.80, 0.82, 0.86, 1.0);
uniform float roughness_base : hint_range(0.0, 1.0) = 0.32;
uniform float brush : hint_range(0.0, 1.0) = 0.6;
uniform float metallic_amount : hint_range(0.0, 1.0) = 1.0;
uniform float ao_strength : hint_range(0.0, 1.0) = 1.0;
uniform float emission_amount : hint_range(0.0, 4.0) = 0.0;
uniform vec4 emission_color : source_color = vec4(1.0, 0.8, 0.4, 1.0);

float hash21(vec2 p) {
	p = fract(p * vec2(123.34, 456.21));
	p += dot(p, p + 45.32);
	return fract(p.x * p.y);
}
float vnoise(vec2 p) {
	vec2 i = floor(p);
	vec2 f = fract(p);
	f = f * f * (3.0 - 2.0 * f);
	return mix(mix(hash21(i), hash21(i + vec2(1.0, 0.0)), f.x), mix(hash21(i + vec2(0.0, 1.0)), hash21(i + vec2(1.0, 1.0)), f.x), f.y);
}

void fragment() {
	float streak = vnoise(vec2(UV.x * 70.0, UV.y * 1.3));
	float fine = vnoise(vec2(UV.x * 220.0, UV.y * 2.5));
	float ao = mix(1.0, COLOR.r, ao_strength);
	ALBEDO = metal_color.rgb * (0.9 + 0.12 * streak * brush) * (0.65 + 0.35 * ao);
	METALLIC = metallic_amount;
	ROUGHNESS = clamp(roughness_base + (streak - 0.5) * 0.22 * brush + (fine - 0.5) * 0.08 * brush, 0.05, 1.0);
	AO = ao;
	AO_LIGHT_AFFECT = 0.3;
	EMISSION = emission_color.rgb * emission_amount;
}
