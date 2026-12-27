shader_type spatial;
render_mode unshaded, cull_disabled, depth_draw_never;
global uniform vec4 fog_color : source_color;
uniform float dark = 0.55;
void vertex() { VERTEX.y += abs(VERTEX.x) * sin(TIME * 5.0 + MODEL_MATRIX[3].x * 0.7) * 0.55; }
void fragment() { ALBEDO = fog_color.rgb * (1.0 - dark); }
