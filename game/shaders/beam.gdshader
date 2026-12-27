shader_type spatial;
render_mode unshaded, cull_disabled, blend_add, depth_draw_never;
// Colored light on the floor, and a little of it in the air on the way there
#include "res://shaders/ps1.gdshaderinc"
uniform sampler2D tex : source_color, filter_nearest;
uniform float power = 1.0;
varying float v_air;
void vertex() {
	v_air = COLOR.a; vec4 vp = MODELVIEW_MATRIX * vec4(VERTEX, 1.0); v_far = length(vp.xyz);
	vec4 near = vp; near.xyz *= 0.996; vec4 clip = PROJECTION_MATRIX * near; POSITION = snap(clip, VIEWPORT_SIZE);
}
void fragment() {
	vec3 c = texture(tex, UV).rgb; c *= c * 1.5;
	ALBEDO = floor(c * v_air * power * 0.85 * (1.0 - smoothstep(fog_range.x, fog_range.y, v_far)) * 24.0 + 0.5) / 24.0;
}
