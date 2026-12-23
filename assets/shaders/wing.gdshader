shader_type spatial;
render_mode blend_mix, depth_draw_opaque, cull_disabled, diffuse_burley, specular_schlick_ggx;

// Insect wing membrane. The imported wing mesh has no UVs, so the surface
// variation is procedural in object space: it stays locked to the wing when
// the character moves or turns, and never swims. Two low-contrast tones plus
// a light wrap at the edge, kept deliberately subtle.

uniform vec4 tint : source_color = vec4(0.90, 0.96, 1.0, 0.52);
uniform vec4 tint_alt : source_color = vec4(0.66, 0.82, 1.0, 1.0);
uniform float pattern_scale : hint_range(2.0, 60.0) = 14.0;
uniform float pattern_strength : hint_range(0.0, 1.0) = 0.45;
uniform float edge_glow : hint_range(0.0, 1.0) = 0.45;
uniform float sheen : hint_range(0.0, 0.3) = 0.08;
uniform float rim_power : hint_range(0.5, 6.0) = 2.2;

varying vec3 v_pos;

float hash(vec3 p) {
	return fract(sin(dot(p, vec3(12.9898, 78.233, 37.719))) * 43758.5453);
}

float vnoise(vec3 p) {
	vec3 i = floor(p);
	vec3 f = fract(p);
	f = f * f * (3.0 - 2.0 * f);
	float n000 = hash(i);
	float n100 = hash(i + vec3(1.0, 0.0, 0.0));
	float n010 = hash(i + vec3(0.0, 1.0, 0.0));
	float n110 = hash(i + vec3(1.0, 1.0, 0.0));
	float n001 = hash(i + vec3(0.0, 0.0, 1.0));
	float n101 = hash(i + vec3(1.0, 0.0, 1.0));
	float n011 = hash(i + vec3(0.0, 1.0, 1.0));
	float n111 = hash(i + vec3(1.0, 1.0, 1.0));
	return mix(
		mix(mix(n000, n100, f.x), mix(n010, n110, f.x), f.y),
		mix(mix(n001, n101, f.x), mix(n011, n111, f.x), f.y),
		f.z);
}

void vertex() {
	v_pos = VERTEX;
}

void fragment() {
	float n = vnoise(v_pos * pattern_scale) * 0.65 + vnoise(v_pos * pattern_scale * 2.7) * 0.35;
	float fres = pow(1.0 - clamp(dot(NORMAL, VIEW), 0.0, 1.0), rim_power);

	ALBEDO = mix(tint.rgb, tint_alt.rgb, n * pattern_strength);
	ALPHA = clamp(tint.a + n * 0.06 + fres * edge_glow, 0.0, 1.0);
	ROUGHNESS = 0.16;
	METALLIC = 0.0;
	SPECULAR = 0.75;
	EMISSION = tint.rgb * fres * sheen;
}
