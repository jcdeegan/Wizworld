shader_type spatial;
render_mode unshaded, cull_disabled, blend_add, depth_draw_never;
// Where the rainbow meets the ground, seen from close by.
uniform float on = 0.0;
uniform vec3 mid = vec3(1.0, 0.0, 0.0); // which way the rest of the bow is
varying float v_d;
varying float v_u;
vec3 band(float t) { return mix(clamp(abs(fract(vec3(0.0, 0.667, 0.333) + t * 0.76) * 6.0 - 3.0) - 1.0, 0.0, 1.0), vec3(0.9), 0.12); }
void vertex() {
	vec3 o = MODEL_MATRIX[3].xyz; vec3 to = CAMERA_POSITION_WORLD - o; to.y = 0.0; v_d = length(to); vec3 side = normalize(cross(vec3(0.0, 1.0, 0.0), to + vec3(0.001)));
	side *= sign(dot(side, mid) + 0.0001); float y = VERTEX.y; v_u = VERTEX.x / 1.8 + 0.5; // 0 is the outside: red
	POSITION = PROJECTION_MATRIX * VIEW_MATRIX * vec4(o + side * (VERTEX.x + y * 0.24 + y * y * 0.012) + vec3(0.0, y, 0.0), 1.0);
}
void fragment() {
	float e = smoothstep(0.0, 0.22, v_u) * (1.0 - smoothstep(0.78, 1.0, v_u)); float up = 1.0 - UV.y;
	ALBEDO = band(v_u) * e * (1.0 - smoothstep(0.1, 1.0, up)) * on * 0.42 * smoothstep(1.5, 7.0, v_d) * (1.0 - smoothstep(38.0, 60.0, v_d));
}
