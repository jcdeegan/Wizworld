shader_type spatial;
render_mode unshaded, cull_disabled;
#include "res://shaders/ps1.gdshaderinc"
uniform float hot = 1.0; // 1 lava, 0 quicksand
varying float v_f;
float hash(vec2 p) { return fract(sin(dot(p, vec2(12.99, 78.23))) * 43758.5); }
float vn(vec2 p) { vec2 i = floor(p); vec2 f = fract(p); f = f * f * (3.0 - 2.0 * f);
	return mix(mix(hash(i), hash(i + vec2(1.0, 0.0)), f.x), mix(hash(i + vec2(0.0, 1.0)), hash(i + 1.0), f.x), f.y); }
void vertex() {
	vec4 wp = MODEL_MATRIX * vec4(VERTEX, 1.0); v_f = UV.x; v_wp = wp.xyz; v_n = vec3(0.0, 1.0, 0.0); v_light = corner_light(v_n);
	vec4 vp = VIEW_MATRIX * wp; v_far = length(vp.xyz); POSITION = snap(PROJECTION_MATRIX * vp, VIEWPORT_SIZE);
}
void fragment() {
	vec2 p = floor(v_wp.xz * 11.0) / 11.0; vec3 c;
	if (hot > 0.5) {
		vec2 q = p * 1.4 + vec2(vn(p * 1.1 + TIME * 0.12), vn(p * 1.1 - TIME * 0.10)) * 1.6;
		float crust = vn(q * 1.6) * 0.6 + vn(q * 3.7) * 0.4; float k = floor(smoothstep(0.30, 0.66, crust + v_f * v_f * 0.22) * 5.0) / 5.0;
		c = mix(vec3(1.0, 0.86, 0.32), vec3(0.95, 0.30, 0.05), smoothstep(0.0, 0.5, k)); c = mix(c, vec3(0.17, 0.07, 0.07), smoothstep(0.55, 0.95, k));
		float pop = step(0.985, hash(floor(p * 2.4) + floor(TIME * 1.3))); c = mix(c, vec3(1.0, 0.95, 0.6), pop * step(k, 0.7));
		ALBEDO = fogged(c * (1.05 + 0.10 * sin(TIME * 2.0 + p.x)), v_far * 0.55);
	} else {
		float a = atan(v_wp.z - MODEL_MATRIX[3].z, v_wp.x - MODEL_MATRIX[3].x); float r = v_f;
		float rings = sin(r * 17.0 - TIME * 0.7 + a * 1.0 + vn(p * 2.0) * 2.5); c = vec3(0.70, 0.55, 0.34) * (0.82 + 0.07 * step(0.25, rings) + 0.10 * vn(p * 5.0));
		c = mix(c, vec3(0.52, 0.39, 0.23), 0.45 * (1.0 - r)); if (hash(p) < smoothstep(0.80, 1.0, r)) discard;
		ALBEDO = fogged(c * (v_light + lamps(v_wp, v_n)), v_far);
	}
}
