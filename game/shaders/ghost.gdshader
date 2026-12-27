shader_type spatial;
render_mode unshaded, cull_disabled, blend_add, depth_draw_never;
uniform vec4 tint : source_color = vec4(0.4, 0.9, 1.0, 1.0);
void fragment() { ALBEDO = tint.rgb * (0.35 + 0.2 * step(0.5, fract(UV.y * 3.0 - TIME * 1.5))) * tint.a; }
