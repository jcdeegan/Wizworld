shader_type spatial;
render_mode unshaded, cull_disabled;
#include "res://shaders/ps1.gdshaderinc"
uniform sampler2D tex : source_color, filter_nearest_mipmap, repeat_enable;
uniform vec4 tint : source_color = vec4(1.0);
uniform float glow = 0.0;
uniform float swim = 0.0;
uniform float sway = 0.0;
global uniform float wind_now;
uniform float bill = 0.0;
uniform float front = 0.0;
uniform float plane = 0.0; // flat things that lie against other flat things: their depth is exact
uniform float lift = 0.0; // and this one lies on top
uniform float frames = 1.0;
uniform float black = 0.0; // no light and no fog ever reaches it
uniform float goo = 0.0; // wobbles, and you can half see through it
uniform float gone = 0.0; // crumbling: 1 is all dust
uniform float painted = 0.0; // your own drawing, on top of the cloth
uniform sampler2D paint : source_color, filter_nearest, repeat_enable;
varying vec3 v_uvk;
varying vec3 v_col;
void vertex() {
	if (goo > 0.5) VERTEX.xz *= 1.0 + sin(TIME * 5.0 + VERTEX.y * 16.0) * 0.07;
	vec4 wp = MODEL_MATRIX * vec4(VERTEX, 1.0);
	wp.xz += sway * max(VERTEX.y, 0.0) * vec2(sin(TIME * 1.4 + wp.x * 0.35), cos(TIME * 1.1 + wp.z * 0.3)) * 0.03 * min(wind_now, 1.6) + sway * max(VERTEX.y, 0.0) * max(wind_now - 1.2, 0.0) * vec2(0.022, 0.008) * (1.0 + 0.5 * sin(TIME * 5.0 + wp.x * 0.5));
	vec3 n = normalize((MODEL_MATRIX * vec4(NORMAL, 0.0)).xyz);
	vec4 vp = VIEW_MATRIX * wp;
	if (bill > 0.5) {
		vec4 o = MODEL_MATRIX * vec4(0.0, 0.0, 0.0, 1.0); float s = length(MODEL_MATRIX[1].xyz);
		vp = VIEW_MATRIX * o; vp.xy += VERTEX.xy * s; wp = o; n = vec3(0.0, 1.0, 0.0);
	}
	v_wp = wp.xyz; v_n = n; v_light = wp.y > 4000.0 ? studio(n) : corner_light(n); v_col = COLOR.rgb; v_far = length(vp.xyz);
	vec4 clip = snap(PROJECTION_MATRIX * vp, VIEWPORT_SIZE);
	if (UV2.y + plane > 0.5 && clip.w > 0.05) { // snapping moved the corner sideways: slide it along its own surface, so that two surfaces never trade places
		vec3 nv = normalize((VIEW_MATRIX * vec4(n, 0.0)).xyz);
		vec3 ray = vec3((clip.xy / clip.w + vec2(PROJECTION_MATRIX[2][0], PROJECTION_MATRIX[2][1])) / vec2(PROJECTION_MATRIX[0][0], PROJECTION_MATRIX[1][1]), -1.0);
		float under = dot(nv, ray); float far = clip.w;
		if (abs(under) > 0.0005) far = clamp(dot(nv, vp.xyz) / under, clip.w * 0.8, clip.w * 1.25);
		float up = 1.0 + (UV2.x + lift) * min(0.003, 0.02 / far);
		clip.z = clip.w * (PROJECTION_MATRIX[3][2] * up / far - PROJECTION_MATRIX[2][2]);
	}
	float k = mix(1.0, max(clip.w, 0.1), swim * smoothstep(1.0, 3.0, clip.w));
	vec2 uv = UV; if (frames > 1.5) uv.x = (uv.x + floor(mod(TIME * 9.0, frames))) / frames;
	v_uvk = vec3(uv * k, k);
	clip.z = mix(clip.z, clip.w, front);
	POSITION = clip;
}
void fragment() {
	vec2 uv = v_uvk.xy / v_uvk.z;
	vec4 t = texture(tex, painted > 0.5 ? uv * vec2(6.0, 4.0) : uv);
	if (t.a < 0.5) discard;
	if (gone > 0.0 && fract(sin(dot(floor(uv * 34.0), vec2(12.99, 78.23))) * 43758.5) < gone) discard;
	if (goo > 0.5) { ivec2 px = ivec2(FRAGCOORD.xy); if (((px.x + px.y * 2) % 4) == 0) discard; }
	vec3 c = t.rgb * tint.rgb * v_col;
	if (painted > 0.5) { vec4 p = texture(paint, uv); c = mix(c, p.rgb * (0.35 + 0.65 * t.g), step(0.5, p.a)); }
	ALBEDO = v_wp.y > 4000.0 ? mix(c * v_light, c * 1.25, glow) : fogged(mix(c * (v_light + lamps(v_wp, v_n)), c * 1.25, glow), v_far * (1.0 - glow * 0.45));
	if (black > 0.5) ALBEDO = vec3(0.0);
}
