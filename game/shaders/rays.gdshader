shader_type spatial;
render_mode unshaded, cull_disabled, blend_add, depth_draw_never;
// Light behind something worth looking at. Always faces you
uniform vec4 tint : source_color = vec4(1.0, 0.85, 0.4, 1.0);
uniform float power = 0.0;
uniform float many = 9.0;
void vertex() { vec4 vp = VIEW_MATRIX * MODEL_MATRIX * vec4(0.0, 0.0, 0.0, 1.0); vp.xy += VERTEX.xy * length(MODEL_MATRIX[1].xyz); vp.z -= 0.1; POSITION = PROJECTION_MATRIX * vp; }
void fragment() {
	vec2 p = UV * 2.0 - 1.0; float r = length(p); float a = atan(p.y, p.x);
	float s = step(0.5, fract(a / 6.2832 * many + TIME * 0.09)) * 0.7 + step(0.62, fract(a / 6.2832 * (many + 4.0) - TIME * 0.06)) * 0.4;
	float k = s * smoothstep(1.0, 0.15, r) + smoothstep(0.55, 0.0, r) * 0.9;
	ALBEDO = tint.rgb * floor(k * power * 8.0 + 0.5) / 8.0;
}
