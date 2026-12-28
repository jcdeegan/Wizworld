shader_type spatial;
render_mode unshaded, cull_disabled, blend_add, depth_draw_never;
// The light of a lighthouse. Fog does not touch it: that is the whole point of one
uniform float power = 1.0;
uniform float ball = 0.0;
varying float v_a;
void vertex() {
	v_a = COLOR.a;
	if (ball > 0.5) {
		float s = length(MODEL_MATRIX[0].xyz);
		MODELVIEW_MATRIX = VIEW_MATRIX * mat4(INV_VIEW_MATRIX[0] * s, INV_VIEW_MATRIX[1] * s, INV_VIEW_MATRIX[2] * s, MODEL_MATRIX[3]);
	}
}
void fragment() {
	float a = v_a;
	if (ball > 0.5) { vec2 p = UV * 2.0 - 1.0; float r = length(p); a = pow(max(1.0 - r, 0.0), 2.2) + 0.35 * max(1.0 - abs(p.x) * 9.0, 0.0) * max(1.0 - abs(p.y), 0.0) + 0.35 * max(1.0 - abs(p.y) * 9.0, 0.0) * max(1.0 - abs(p.x), 0.0); }
	ALBEDO = floor(vec3(1.0, 0.86, 0.55) * a * power * 20.0 + 0.5) / 20.0;
}
