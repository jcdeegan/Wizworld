shader_type spatial;
render_mode unshaded, cull_disabled;
#include "res://shaders/ps1.gdshaderinc"
// A flame drawn from scratch: tongues that climb, thin out and break off, in four flat colours.
uniform vec4 tint : source_color = vec4(1.0);
uniform float front = 0.0;
uniform float pale = 0.0; // coloured fire
varying float v_id;
float hash(vec2 p) { return fract(sin(dot(p, vec2(12.99, 78.23))) * 43758.5); }
float vn(vec2 p) { vec2 i = floor(p); vec2 f = fract(p); f = f * f * (3.0 - 2.0 * f);
	return mix(mix(hash(i), hash(i + vec2(1.0, 0.0)), f.x), mix(hash(i + vec2(0.0, 1.0)), hash(i + 1.0), f.x), f.y); }
void vertex() {
	vec4 o = MODEL_MATRIX * vec4(0.0, 0.0, 0.0, 1.0); float s = length(MODEL_MATRIX[1].xyz);
	vec4 vp = VIEW_MATRIX * o; vp.xy += VERTEX.xy * s; v_far = length(vp.xyz); v_wp = o.xyz + vec3(0.0, VERTEX.y * s, 0.0); v_id = dot(o.xz, vec2(3.7, 1.9));
	vec4 clip = snap(PROJECTION_MATRIX * vp, VIEWPORT_SIZE); clip.z = mix(clip.z, clip.w, front); POSITION = clip;
}
void fragment() {
	vec2 uv = floor(UV * vec2(18.0, 30.0)) / vec2(18.0, 30.0); float y = 1.0 - uv.y; float t = floor(TIME * 14.0) / 14.0;
	float x = (uv.x - 0.5) * 2.0 + (vn(vec2(y * 2.4 - t * 2.2, v_id)) - 0.5) * y * 1.1;
	float body = 1.0 - abs(x) / mix(0.78, 0.10, pow(y, 0.8)); body *= smoothstep(-0.05, 0.10, y);
	float n = vn(vec2(x * 3.2 + v_id, y * 4.2 - t * 4.2)) * 0.65 + vn(vec2(x * 7.0, y * 8.0 - t * 6.5 + v_id)) * 0.35;
	float f = body + (n - 0.62) * (0.5 + y * 1.5); if (f < 0.04) discard;
	vec3 c = f > 0.62 ? vec3(1.0, 0.97, 0.72) : (f > 0.40 ? vec3(1.0, 0.80, 0.28) : (f > 0.20 ? vec3(1.0, 0.48, 0.10) : vec3(0.78, 0.18, 0.06)));
	c = mix(c, vec3(dot(c, vec3(0.4, 0.45, 0.15)) * 1.25), pale);
	ALBEDO = fogged(c * tint.rgb * 1.1, v_far * 0.5);
}
