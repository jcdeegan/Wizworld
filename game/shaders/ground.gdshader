shader_type spatial;
render_mode unshaded, cull_back;
#include "res://shaders/ps1.gdshaderinc"
uniform sampler2D grass : source_color, filter_nearest_mipmap, repeat_enable;
uniform sampler2D dirt : source_color, filter_nearest_mipmap, repeat_enable;
uniform sampler2D sand : source_color, filter_nearest_mipmap, repeat_enable;
uniform sampler2D rock : source_color, filter_nearest_mipmap, repeat_enable;
uniform sampler2D snow : source_color, filter_nearest_mipmap, repeat_enable;
varying vec4 v_mix;
varying vec3 v_tone;
void vertex() {
	vec4 wp = MODEL_MATRIX * vec4(VERTEX, 1.0);
	v_light = corner_light(NORMAL); v_wp = wp.xyz; v_n = NORMAL; v_mix = COLOR; v_tone = vec3(UV, UV2.x);
	vec4 vp = VIEW_MATRIX * wp; v_far = length(vp.xyz);
	POSITION = snap(PROJECTION_MATRIX * vp, VIEWPORT_SIZE);
}
void fragment() {
	vec2 uv = v_wp.xz / 4.0;
	float broad = texture(grass, v_wp.xz / 71.0).g + texture(grass, v_wp.zx / 23.0).g * 0.6;
	vec3 c = texture(grass, uv).rgb * (0.50 + broad * 1.75) * v_tone;
	c = mix(c, texture(dirt, uv).rgb * mix(vec3(1.0), v_tone, 0.45), step(0.5, v_mix.b + (texture(grass, uv * 0.5).g - 0.1) * 1.4));
	c = mix(c, texture(snow, uv).rgb, step(0.5, v_mix.a + (texture(grass, uv * 0.6).g - 0.32) * 0.7));
	c = mix(c, texture(rock, uv * 0.7).rgb, step(0.5, v_mix.g));
	c = mix(c, texture(sand, uv).rgb, step(0.5, v_mix.r));
	ALBEDO = fogged(c * (min(v_light, vec3(1.12)) + lamps(v_wp, v_n)), v_far);
}
