shader_type spatial;
render_mode unshaded, cull_disabled;
#include "res://shaders/ps1.gdshaderinc"
// Ossify's eyes. The spiral is wound on a logarithm, so however long it turns inwards there is always more of it.
uniform float spin = 1.0;
uniform float dim = 0.0; // shut to you
uniform vec4 pale : source_color = vec4(1.0, 0.80, 0.24, 1.0);
uniform vec4 dark : source_color = vec4(0.10, 0.012, 0.03, 1.0);
void vertex() {
	vec4 wp = MODEL_MATRIX * vec4(VERTEX, 1.0); v_wp = wp.xyz; v_n = normalize((MODEL_MATRIX * vec4(NORMAL, 0.0)).xyz); vec4 vp = VIEW_MATRIX * wp; v_far = length(vp.xyz);
	POSITION = snap(PROJECTION_MATRIX * vp, VIEWPORT_SIZE);
}
void fragment() {
	vec2 p = (floor(UV * 44.0) + 0.5) / 44.0 * 2.0 - 1.0; float r = length(p);
	float turn = atan(p.y, p.x) / 6.2831853; float t = fract(log(max(r, 0.004)) * 1.15 + turn + TIME * 0.42 * spin);
	vec3 c = t < 0.44 ? dark.rgb : mix(pale.rgb, vec3(0.95, 0.34, 0.08), smoothstep(0.35, 1.0, r) * 0.75);
	c = mix(c, dark.rgb, step(0.93, r)); c *= 1.0 - dim * 0.5;
	ALBEDO = v_wp.y > 4000.0 ? c : fogged(c * 1.08, v_far * 0.6);
}
