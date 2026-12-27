shader_type spatial;
render_mode unshaded, cull_disabled;
// What is in the cauldron: two colours folding into each other, bubbles, foam, rings where things fell in, and a hole when it all rushes down
#include "res://shaders/ps1.gdshaderinc"
uniform vec4 one : source_color = vec4(0.3, 0.7, 0.35, 1.0);
uniform vec4 two : source_color = vec4(0.3, 0.7, 0.35, 1.0);
uniform float blend = 0.0; // how much of the second there is
uniform float spin = 0.0;
uniform float boil = 0.0;
uniform float suck = 0.0;
uniform float hot = 0.0; // how brightly it shines
uniform vec4 ring0 = vec4(0.0, 0.0, 9.0, 0.0); // where, how long ago, how hard
uniform vec4 ring1 = vec4(0.0, 0.0, 9.0, 0.0);
varying vec2 at;
float rnd(vec2 p) { return fract(sin(dot(p, vec2(12.9898, 78.233))) * 43758.5453); }
float cloud(vec2 p) {
	vec2 i = floor(p); vec2 f = fract(p); f = f * f * (3.0 - 2.0 * f);
	return mix(mix(rnd(i), rnd(i + vec2(1, 0)), f.x), mix(rnd(i + vec2(0, 1)), rnd(i + vec2(1, 1)), f.x), f.y);
}
float ring(vec4 q, vec2 p) { float r = length(p - q.xy) - q.z * 0.9; return sin(r * 26.0) * exp(-r * r * 40.0) * q.w * max(1.0 - q.z, 0.0); }
void vertex() {
	at = VERTEX.xz / 0.46;
	float r = length(at);
	VERTEX.y += (sin(at.x * 7.0 + TIME * 6.0) + cos(at.y * 8.0 - TIME * 5.0)) * 0.012 * boil * (1.0 - r * 0.6);
	VERTEX.y += (ring(ring0, at) + ring(ring1, at)) * 0.03 - suck * 0.34 * pow(max(1.0 - r, 0.0), 1.6) + suck * 0.05 * r;
	vec4 wp = MODEL_MATRIX * vec4(VERTEX, 1.0);
	v_wp = wp.xyz; v_n = vec3(0.0, 1.0, 0.0); vec4 vp = VIEW_MATRIX * wp; v_far = length(vp.xyz); v_light = corner_light(v_n);
	POSITION = snap(PROJECTION_MATRIX * vp, VIEWPORT_SIZE);
}
void fragment() {
	float r = length(at);
	float a = spin * (1.7 - r) + (1.0 - r) * (1.2 + suck * 7.0);
	vec2 p = mat2(vec2(cos(a), sin(a)), vec2(-sin(a), cos(a))) * at;
	float n = cloud(p * 3.2 + 7.0) * 0.6 + cloud(p * 7.0 - TIME * 0.15) * 0.4;
	float w = smoothstep(-0.12, 0.12, blend * 1.24 - 0.12 - n); // it comes in as streaks, not as a fade
	vec3 c = mix(one.rgb, two.rgb, w);
	c *= 0.62 + floor(n * 5.0) / 5.0 * 0.75; // a few flat steps of light
	float cream = smoothstep(0.80, 0.98, r + (cloud(p * 9.0) - 0.5) * 0.22);
	c = mix(c, c * 1.35 + 0.22, cream * 0.75);
	for (int k = 0; k < 2; k++) { // bubbles that swell and break
		float s = k == 0 ? 5.0 : 9.0; vec2 q = at * s + float(k) * 3.7 + vec2(sin(spin * 0.4), cos(spin * 0.4)) * 0.6; vec2 i = floor(q);
		float ph = fract(rnd(i) + TIME * (0.35 + boil * 1.3) * (0.6 + rnd(i + 5.0)));
		float on = step(rnd(i + floor(TIME * 0.35 + rnd(i))), 0.22 + boil * 0.6);
		float d = length(fract(q) - 0.5 - (vec2(rnd(i + 1.0), rnd(i + 2.0)) - 0.5) * 0.4); float big = 0.38 * ph;
		c += (smoothstep(0.09, 0.0, abs(d - big)) * 0.35 + step(length(fract(q) - 0.42), 0.07) * 0.4) * on * step(d, big + 0.09) * (1.0 - ph * 0.5);
	}
	c += (ring(ring0, at) + ring(ring1, at)) * 0.55;
	c = mix(c, c * 0.12, suck * smoothstep(0.62, 0.0, r)); // down it goes
	c += two.rgb * suck * smoothstep(0.35, 0.0, abs(r - 0.62)) * 0.5;
	c = min(c, vec3(0.92));
	vec3 lit = c * min(v_light + lamps(v_wp, v_n), vec3(1.05));
	ALBEDO = fogged(mix(lit, c * (0.85 + hot * 0.3), clamp(0.45 + hot * 0.5, 0.0, 1.0)), v_far * 0.5);
}
