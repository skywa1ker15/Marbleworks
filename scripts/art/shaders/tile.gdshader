shader_type spatial;
// Glossy ceramic tiles (floors, factory walls). UV in metres.
uniform vec4 tile_color : source_color = vec4(0.97, 0.72, 0.80, 1.0);
uniform vec4 tile_color2 : source_color = vec4(0.99, 0.80, 0.86, 1.0);
uniform vec4 grout_color : source_color = vec4(0.96, 0.90, 0.88, 1.0);
uniform float tile_size = 0.8;
uniform float grout = 0.035;
uniform float checker : hint_range(0.0, 1.0) = 0.5;
uniform float ao_strength : hint_range(0.0, 1.0) = 1.0;
uniform float gloss : hint_range(0.0, 1.0) = 0.85;

float hash21(vec2 p) {
	p = fract(p * vec2(123.34, 456.21));
	p += dot(p, p + 45.32);
	return fract(p.x * p.y);
}

void fragment() {
	vec2 g = UV / tile_size;
	vec2 id = floor(g);
	vec2 f = fract(g);
	float edge = min(min(f.x, 1.0 - f.x), min(f.y, 1.0 - f.y)) * tile_size;
	float m = smoothstep(grout * 0.5, grout * 0.5 + 0.02, edge);
	float chk = mod(id.x + id.y, 2.0);
	vec3 tc = mix(tile_color.rgb, tile_color2.rgb, chk * checker);
	tc *= 0.97 + 0.05 * hash21(id);
	// soft bevel darkening near the grout
	float bev = smoothstep(grout * 0.5, grout * 0.5 + 0.09, edge);
	tc *= 0.9 + 0.1 * bev;
	vec3 col = mix(grout_color.rgb * 0.92, tc, m);
	float ao = mix(1.0, COLOR.r, ao_strength);
	ALBEDO = col * (0.6 + 0.4 * ao);
	AO = ao;
	AO_LIGHT_AFFECT = 0.3;
	ROUGHNESS = mix(0.85, mix(0.35, 0.1, gloss), m);
	CLEARCOAT = gloss * m;
	CLEARCOAT_ROUGHNESS = 0.08;
	SPECULAR = 0.6;
}
