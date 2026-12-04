shader_type spatial;
// Procedural wood / painted wood / glossy paint. UV = (around profile, along path) in metres, COLOR.r = baked AO, COLOR.g = edge wear.
uniform vec4 wood_light : source_color = vec4(0.86, 0.65, 0.42, 1.0);
uniform vec4 wood_dark : source_color = vec4(0.58, 0.35, 0.19, 1.0);
uniform vec4 paint_color : source_color = vec4(0.18, 0.71, 0.66, 1.0);
uniform float paint_amount : hint_range(0.0, 1.0) = 0.0;
uniform float grain_scale = 6.0;
uniform float grain_stretch = 0.14;
uniform float grain_visibility : hint_range(0.0, 1.0) = 1.0;
uniform float seed = 0.0;
uniform float roughness_base : hint_range(0.0, 1.0) = 0.55;
uniform float paint_roughness : hint_range(0.0, 1.0) = 0.38;
uniform float clearcoat_amount : hint_range(0.0, 1.0) = 0.3;
uniform float wear_strength : hint_range(0.0, 1.5) = 0.9;
uniform float ao_strength : hint_range(0.0, 1.0) = 1.0;
uniform float emission_amount : hint_range(0.0, 4.0) = 0.0;
uniform vec4 emission_color : source_color = vec4(1.0, 0.9, 0.6, 1.0);
uniform float detail : hint_range(0.0, 1.0) = 1.0;

float hash21(vec2 p) {
	p = fract(p * vec2(123.34, 456.21));
	p += dot(p, p + 45.32);
	return fract(p.x * p.y);
}
float vnoise(vec2 p) {
	vec2 i = floor(p);
	vec2 f = fract(p);
	f = f * f * (3.0 - 2.0 * f);
	float a = hash21(i);
	float b = hash21(i + vec2(1.0, 0.0));
	float c = hash21(i + vec2(0.0, 1.0));
	float d = hash21(i + vec2(1.0, 1.0));
	return mix(mix(a, b, f.x), mix(c, d, f.x), f.y);
}

void fragment() {
	vec2 uv = UV + vec2(seed * 13.7, seed * 7.3);
	float warp = vnoise(vec2(uv.x * grain_scale * 0.5, uv.y * grain_scale * grain_stretch) + 3.1);
	float warp2 = 0.0;
	float fiber = 0.5;
	if (detail > 0.5) {
		warp2 = vnoise(vec2(uv.x * grain_scale * 1.7, uv.y * grain_scale * grain_stretch * 2.3) + 9.7);
		fiber = vnoise(vec2(uv.x * grain_scale * 10.0, uv.y * grain_scale * 0.45));
	}
	float rings = fract(uv.x * grain_scale * 0.28 + warp * 2.2 + warp2 * 0.7);
	float line = smoothstep(0.0, 0.14, rings) * smoothstep(1.0, 0.78, rings);
	float tone = clamp(line * 0.85 + fiber * 0.22, 0.0, 1.0);
	vec3 wood = mix(wood_dark.rgb, wood_light.rgb, tone);
	wood *= 0.93 + 0.12 * vnoise(uv * 1.6 + 9.0);
	// edge wear: irregular chips showing bare wood through the paint
	float chip = vnoise(uv * 16.0 + seed * 5.0);
	float wear = clamp(COLOR.g * wear_strength * (0.55 + 0.9 * chip) - 0.18, 0.0, 1.0);
	float paint_mask = paint_amount * (1.0 - smoothstep(0.25, 0.55, wear));
	vec3 painted = paint_color.rgb * (1.0 - 0.10 * grain_visibility * (1.0 - tone));
	vec3 base = mix(wood, painted, paint_mask);
	float ao = mix(1.0, COLOR.r, ao_strength);
	ALBEDO = base * (0.55 + 0.45 * ao);
	AO = ao;
	AO_LIGHT_AFFECT = 0.35;
	ROUGHNESS = clamp(mix(roughness_base + (fiber - 0.5) * 0.14 * grain_visibility, paint_roughness, paint_mask), 0.05, 1.0);
	SPECULAR = 0.5;
	CLEARCOAT = clearcoat_amount * paint_mask;
	CLEARCOAT_ROUGHNESS = 0.22;
	EMISSION = emission_color.rgb * emission_amount;
}
