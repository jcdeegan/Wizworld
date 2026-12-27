shader_type spatial;
render_mode unshaded, cull_disabled, blend_mix, depth_draw_never;
#include "res://shaders/ps1.gdshaderinc"
uniform sampler2D tex : source_color, filter_nearest_mipmap, repeat_enable;
void vertex() {
	vec4 wp = MODEL_MATRIX * vec4(VERTEX, 1.0); v_wp = wp.xyz; v_n = vec3(0.0, 1.0, 0.0);
	vec4 vp = VIEW_MATRIX * wp; v_far = length(vp.xyz); POSITION = snap(PROJECTION_MATRIX * vp, VIEWPORT_SIZE);
}
void fragment() {
	vec3 t = texture(tex, v_wp.xz / 7.0).rgb;
	float drift = texture(tex, v_wp.zx / 31.0).r + texture(tex, v_wp.xz / 13.0).r * 0.5; // snow blown across it
	t = mix(t, vec3(0.80, 0.86, 0.93), step(0.93, drift) * 0.8);
	ALBEDO = fogged(t * (sky_light.rgb + sun_color.rgb * 0.45 + lamps(v_wp, v_n)), v_far); ALPHA = 0.62 + t.r * 0.3;
}
