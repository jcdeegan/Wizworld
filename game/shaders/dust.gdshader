shader_type spatial;
render_mode unshaded, cull_disabled;
// What a body turns into: grains let go one by one, drift apart, gather into a cloud, and the cloud thins out into the air
#include "res://shaders/ps1.gdshaderinc"
uniform float age = 0.0;
uniform vec3 centre;
uniform vec3 wind = vec3(0.6, 0.0, 0.2);
uniform float size = 1.0; // how big the body was
varying vec3 v_col;
varying float v_open;
varying float v_puff;
varying vec2 v_seed;
const float bayer[16] = float[](0.0, 8.0, 2.0, 10.0, 12.0, 4.0, 14.0, 6.0, 3.0, 11.0, 1.0, 9.0, 15.0, 7.0, 13.0, 5.0);
void vertex() {
	vec4 s = INSTANCE_CUSTOM; // two seeds, when it lets go, how big it gets
	float a = max(age - s.z * 1.7, 0.0);
	vec3 p = MODEL_MATRIX[3].xyz;
	float an = s.x * 6.283; float el = (s.y - 0.5) * 2.0;
	vec3 way = vec3(cos(an) * sqrt(1.0 - el * el), el, sin(an) * sqrt(1.0 - el * el));
	float off = smoothstep(0.0, 1.1, a);
	p += way * 0.16 * off * (0.6 + size) + vec3(sin(a * 3.0 + s.x * 40.0), 0.0, cos(a * 2.6 + s.y * 40.0)) * 0.06 * off;
	p.y += off * (0.10 + 0.30 * s.y);
	float in_ = smoothstep(0.7, 2.8, a);
	float turn = a * 0.55 * (0.6 + s.y);
	vec3 q = way * (0.34 + 0.55 * size) * pow(s.w, 0.4) * vec3(1.15, 0.62, 1.15);
	q.xz = mat2(vec2(cos(turn), sin(turn)), vec2(-sin(turn), cos(turn))) * q.xz;
	vec3 cloud = centre + vec3(0.0, 0.45 + 0.35 * size, 0.0) + q;
	p = mix(p, cloud, in_ * 0.86);
	float gone = max(a - 2.5, 0.0);
	p += wind * gone * gone * 0.16 + way * gone * 0.16 + vec3(0.0, gone * 0.24, 0.0);
	float grain = 0.018 + 0.016 * s.y;
	float big = mix(grain, (0.13 + 0.30 * s.w * s.w) * (0.7 + 0.45 * size), smoothstep(0.9, 3.0, a)) * (1.0 + gone * 0.22);
	if (age <= s.z * 1.7) big = 0.0;
	v_puff = smoothstep(0.9, 2.4, a); v_open = mix(1.0, 0.7, v_puff) * (1.0 - smoothstep(2.6, 6.2 - s.z, a));
	v_col = mix(COLOR.rgb, mix(COLOR.rgb, vec3(0.50, 0.49, 0.50), 0.72), v_puff); v_seed = s.xy;
	v_wp = p; v_n = vec3(0.0, 1.0, 0.0); v_light = corner_light(vec3(0.0, 1.0, 0.0)) * 0.94;
	vec4 vp = VIEW_MATRIX * vec4(p, 1.0); v_far = length(vp.xyz); vp.xy += VERTEX.xy * big;
	POSITION = snap(PROJECTION_MATRIX * vp, VIEWPORT_SIZE);
}
void fragment() {
	vec2 g = (floor(UV * 9.0) + 0.5) / 9.0 - 0.5; // a puff only nine texels wide
	float lump = 0.42 + 0.07 * sin(atan(g.y, g.x) * 4.0 + v_seed.x * 30.0);
	float soft = mix(1.0, 1.0 - smoothstep(0.12, lump, length(g)), v_puff);
	ivec2 px = ivec2(FRAGCOORD.xy) % 4;
	if (soft * v_open < (bayer[px.y * 4 + px.x] + 0.5) / 16.0) discard;
	ALBEDO = fogged(v_col * (v_light + lamps(v_wp, v_n)) * (1.0 - 0.16 * v_puff * (g.y + 0.3)), v_far);
}
