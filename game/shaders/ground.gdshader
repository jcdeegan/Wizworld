shader_type spatial;
render_mode unshaded, cull_back;
#include "res://shaders/ps1.gdshaderinc"
uniform sampler2D grass : source_color, filter_nearest_mipmap, repeat_enable;
uniform sampler2D dirt : source_color, filter_nearest_mipmap, repeat_enable;
uniform sampler2D sand : source_color, filter_nearest_mipmap, repeat_enable;
uniform sampler2D rock : source_color, filter_nearest_mipmap, repeat_enable;
uniform sampler2D snow : source_color, filter_nearest_mipmap, repeat_enable;
uniform sampler2D cinder : source_color, filter_nearest_mipmap, repeat_enable;
varying float v_hell;
float hash(vec2 p) { return fract(sin(dot(p, vec2(12.99, 78.23))) * 43758.5); }
float vn(vec2 p) { vec2 i = floor(p); vec2 f = fract(p); f = f * f * (3.0 - 2.0 * f);
	return mix(mix(hash(i), hash(i + vec2(1.0, 0.0)), f.x), mix(hash(i + vec2(0.0, 1.0)), hash(i + 1.0), f.x), f.y); }
varying vec4 v_mix;
varying vec3 v_tone;
void vertex() {
	vec4 wp = MODEL_MATRIX * vec4(VERTEX, 1.0);
	v_light = corner_light(NORMAL); v_wp = wp.xyz; v_n = NORMAL; v_mix = COLOR; v_tone = vec3(UV, UV2.x); v_hell = UV2.y;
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
	float hot = 0.0; vec3 fire = vec3(0.0);
	if (v_hell > 0.02) {
		vec2 p = floor(v_wp.xz * 9.0) / 9.0; float low = v_wp.y - 7.0; // Biomes.LAVA
		c = mix(c, texture(cinder, uv * 0.8).rgb * (0.62 + broad * 1.3) * (v_mix.g > 0.5 ? 0.78 : 1.0), step(0.5, v_hell + (texture(grass, uv * 0.5).g - 0.3) * 0.9));
		if (v_hell > 0.97) {
			float crack = abs(vn(p * 0.34 + 4.0) - 0.5) + abs(vn(p * 1.3) - 0.5) * 0.10; // the ground is split, and it glows down there
			float w = 0.030 * smoothstep(0.35, 0.75, vn(p * 0.06 + 20.0)); hot = step(crack, w); fire = mix(vec3(0.85, 0.22, 0.04), vec3(1.0, 0.62, 0.18), step(crack, w * 0.45)) * (0.85 + 0.15 * sin(TIME * 1.7 + p.x * 0.4));
			c *= 1.0 - 0.45 * (1.0 - smoothstep(0.2, 1.1, low + vn(p * 2.0) * 0.4)); // scorched along the shore
			if (low < 0.16 + 0.10 * vn(p * 1.5)) {
				vec2 q = p * 0.42 + vec2(vn(p * 0.35 + TIME * 0.07), vn(p * 0.35 - TIME * 0.06)) * 2.0;
				float crust = vn(q * 1.3) * 0.6 + vn(q * 3.3) * 0.4; float k = floor(smoothstep(0.34, 0.70, crust) * 6.0) / 6.0; hot = 1.0;
				fire = mix(vec3(1.0, 0.84, 0.30), vec3(0.95, 0.32, 0.05), smoothstep(0.0, 0.5, k)); fire = mix(fire, vec3(0.20, 0.06, 0.05), smoothstep(0.55, 1.0, k));
				fire = mix(fire, vec3(1.0, 0.95, 0.6), step(0.988, hash(floor(p * 1.5) + floor(TIME * 1.3))) * step(k, 0.7)); fire *= 1.02 + 0.08 * sin(TIME * 2.0 + p.x * 0.5);
			}
		}
	}
	ALBEDO = hot > 0.5 ? fogged(fire, v_far * 0.62) : fogged(c * (min(v_light, vec3(1.12)) + lamps(v_wp, v_n)), v_far);
}
