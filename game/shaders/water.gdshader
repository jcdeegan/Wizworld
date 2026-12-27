shader_type spatial;
render_mode unshaded, cull_disabled, blend_mix, depth_draw_never;
#include "res://shaders/ps1.gdshaderinc"
uniform sampler2D tex : source_color, filter_nearest_mipmap, repeat_enable;
uniform vec4 tone = vec4(1.0);
uniform float thick = 0.8;
void vertex() {
	vec4 wp = MODEL_MATRIX * vec4(VERTEX, 1.0); wp.y += (sin(wp.x * 0.21 + TIME * 0.9) + sin(wp.z * 0.23 + TIME * 0.7)) * 0.04;
	v_wp = wp.xyz; v_n = vec3(0.0, 1.0, 0.0); vec4 vp = VIEW_MATRIX * wp; v_far = length(vp.xyz);
	POSITION = snap(PROJECTION_MATRIX * vp, VIEWPORT_SIZE);
}
void fragment() {
	vec2 w = vec2(sin(v_wp.z * 0.5 + TIME * 0.8), cos(v_wp.x * 0.45 + TIME * 0.6)) * 0.05;
	vec3 c = max(texture(tex, v_wp.xz / 9.0 + w + TIME * 0.01).rgb, texture(tex, v_wp.zx / 14.0 - w - TIME * 0.008).rgb);
	c *= tone.rgb; c *= sky_light.rgb + sun_color.rgb * 0.5 + lamps(v_wp, v_n);
	ALBEDO = fogged(mix(c, fog_color.rgb, 0.2), v_far); ALPHA = thick;
}
