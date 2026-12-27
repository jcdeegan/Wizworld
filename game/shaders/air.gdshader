shader_type spatial;
render_mode unshaded, cull_disabled, depth_draw_opaque;
#include "res://shaders/ps1.gdshaderinc"
// Everything small that hangs in the air or falls through it. One box of it follows you, but each speck stays where it is in the world.
uniform sampler2D tex : source_color, filter_nearest;
uniform sampler2D cover : filter_nearest, repeat_enable; // how high the nearest roof is, 24 squares of 1.5 m that repeat
uniform vec3 eye;
uniform vec3 box = vec3(34.0, 20.0, 34.0);
uniform vec3 drift; // how far it has all moved so far
uniform vec3 way = vec3(0.0, -1.0, 0.0);
uniform vec2 size = vec2(0.05, 0.05);
uniform vec4 tint : source_color = vec4(1.0);
uniform vec4 tint2 : source_color = vec4(1.0);
uniform float amount = 0.0;
uniform float streak = 0.0; // 1: drawn out along the way it falls
uniform float wander = 0.0;
uniform float glow = 0.0;
uniform float blink = 0.0;
uniform float spin = 0.0;
uniform float low = -99.0; // never below the sea
varying vec3 v_c;
varying float v_on;
void vertex() {
	vec4 r = INSTANCE_CUSTOM;
	float k = float(INSTANCE_ID);
	vec3 p = r.xyz * box + drift * (0.8 + 0.4 * r.w);
	p += wander * vec3(sin(TIME * (0.5 + r.x) + k), 0.6 * sin(TIME * (0.4 + r.y) + k * 1.7), cos(TIME * (0.45 + r.z) + k * 2.3));
	p = mod(p - eye + box * 0.5, box) - box * 0.5 + eye;
	v_on = step(fract(k * 0.6180339), amount) * step(low, p.y);
	float roof = textureLod(cover, p.xz / 36.0, 0.0).r;
	v_on *= step(roof, p.y);
	if (blink > 0.0) v_on *= step(blink, 0.5 + 0.5 * sin(TIME * (1.2 + r.x * 1.4) + k * 3.1));
	vec3 to = normalize(CAMERA_POSITION_WORLD - p + vec3(0.001));
	vec3 up = normalize(mix(vec3(0.0, 1.0, 0.0), way, streak)); vec3 side = normalize(cross(up, to)); up = mix(cross(to, side), up, streak);
	float a = spin * (TIME * (1.0 + r.y * 2.0) + k); vec2 q = mat2(vec2(cos(a), sin(a)), vec2(-sin(a), cos(a))) * VERTEX.xy;
	float s = (0.6 + 0.8 * r.y) * v_on;
	vec3 w = p + (side * q.x * size.x + up * q.y * size.y) * s;
	vec4 vp = VIEW_MATRIX * vec4(w, 1.0); v_far = length(vp.xyz); v_wp = w; v_n = vec3(0.0, 1.0, 0.0); v_light = corner_light(v_n);
	v_c = mix(tint.rgb, tint2.rgb, step(0.5, fract(k * 0.377)));
	POSITION = v_on > 0.5 ? PROJECTION_MATRIX * vp : vec4(0.0, 0.0, 5.0, 1.0);
}
void fragment() {
	vec4 t = texture(tex, UV); if (t.a < 0.5) discard;
	vec3 c = t.rgb * v_c;
	ALBEDO = fogged(mix(c * (v_light + lamps(v_wp, v_n)), c, glow), v_far * (1.0 - 0.4 * glow));
}
