shader_type spatial;
// Marble skins. Pattern evaluated in OBJECT space so it rolls with the ball.
uniform int pattern = 1;                 // 0 plain, 1 swirl (cat's-eye glass), 2 bands, 3 galaxy, 4 wood, 5 marbled stone
uniform vec4 base_color : source_color = vec4(0.55, 0.85, 0.95, 1.0);
uniform vec4 accent_color : source_color = vec4(1.0, 1.0, 1.0, 1.0);
uniform vec4 accent2_color : source_color = vec4(0.2, 0.6, 0.8, 1.0);
uniform float swirl_scale = 3.0;
uniform float metallic_amount : hint_range(0.0, 1.0) = 0.0;
uniform float roughness_base : hint_range(0.0, 1.0) = 0.08;
uniform float clearcoat_amount : hint_range(0.0, 1.0) = 1.0;
uniform float glow_amount : hint_range(0.0, 3.0) = 0.0;
uniform float rim_amount : hint_range(0.0, 2.0) = 0.35;
varying vec3 opos;

float hash31(vec3 p) {
	p = fract(p * vec3(0.1031, 0.1030, 0.0973));
	p += dot(p, p.yxz + 33.33);
	return fract((p.x + p.y) * p.z);
}
float vnoise3(vec3 p) {
	vec3 i = floor(p);
	vec3 f = fract(p);
	f = f * f * (3.0 - 2.0 * f);
	float n000 = hash31(i);
	float n100 = hash31(i + vec3(1, 0, 0));
	float n010 = hash31(i + vec3(0, 1, 0));
	float n110 = hash31(i + vec3(1, 1, 0));
	float n001 = hash31(i + vec3(0, 0, 1));
	float n101 = hash31(i + vec3(1, 0, 1));
	float n011 = hash31(i + vec3(0, 1, 1));
	float n111 = hash31(i + vec3(1, 1, 1));
	return mix(mix(mix(n000, n100, f.x), mix(n010, n110, f.x), f.y), mix(mix(n001, n101, f.x), mix(n011, n111, f.x), f.y), f.z);
}

void vertex() {
	opos = VERTEX;
}

void fragment() {
	vec3 p = normalize(opos) * swirl_scale;
	vec3 col = base_color.rgb;
	float glow = 0.0;
	if (pattern == 1) {
		float w = vnoise3(p * 1.3 + vec3(0.0, 4.0, 1.0));
		float s = sin((p.y + w * 2.4) * 3.2 + p.x * 1.5);
		float m1 = smoothstep(0.35, 0.75, s);
		float m2 = smoothstep(-0.35, -0.8, s);
		col = mix(col, accent_color.rgb, m1);
		col = mix(col, accent2_color.rgb, m2 * 0.8);
	} else if (pattern == 2) {
		float s = sin((p.y) * 7.0 + vnoise3(p) * 0.8);
		col = mix(base_color.rgb, accent_color.rgb, smoothstep(0.1, 0.35, s));
		col = mix(col, accent2_color.rgb, smoothstep(0.7, 0.9, sin(p.x * 4.0 + 1.0) * s));
	} else if (pattern == 3) {
		float n = vnoise3(p * 1.6) * 0.65 + vnoise3(p * 3.4 + 7.0) * 0.35;
		col = mix(base_color.rgb, accent2_color.rgb, smoothstep(0.35, 0.8, n));
		float star = step(0.985, hash31(floor(p * 9.0)));
		col += accent_color.rgb * star;
		glow = star * 0.8;
	} else if (pattern == 4) {
		float r = length(p.xz) * 3.0 + vnoise3(p * 1.2) * 1.7;
		float ring = smoothstep(0.2, 0.8, abs(sin(r * 3.14)));
		col = mix(accent_color.rgb, base_color.rgb, ring);
	} else if (pattern == 5) {
		float v = abs(sin((p.x + vnoise3(p * 1.5) * 1.8) * 4.0));
		col = mix(base_color.rgb, accent_color.rgb, smoothstep(0.0, 0.25, 1.0 - v) * 0.8);
	}
	float f = pow(1.0 - clamp(dot(normalize(NORMAL), normalize(VIEW)), 0.0, 1.0), 3.0);
	ALBEDO = col;
	METALLIC = metallic_amount;
	ROUGHNESS = roughness_base;
	SPECULAR = 0.7;
	CLEARCOAT = clearcoat_amount;
	CLEARCOAT_ROUGHNESS = 0.05;
	EMISSION = col * glow_amount * 0.25 + accent_color.rgb * (glow * glow_amount) + base_color.rgb * f * rim_amount * 0.25;
}
