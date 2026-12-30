// The PS1 look: corners jump to whole pixels, textures swim a little, light is per corner. Lamps are per pixel so big walls catch them.
global uniform vec4 fog_color : source_color;
global uniform vec2 fog_range;
global uniform vec4 mist; // how high it reaches, how thick, how soft its top is, and time
global uniform vec3 sun_dir;
global uniform vec4 sun_color : source_color;
global uniform vec4 sky_light : source_color;
global uniform vec4 ground_light : source_color;
global uniform vec4 lamp0; global uniform vec4 lamp1; global uniform vec4 lamp2; global uniform vec4 lamp3; global uniform vec4 lamp4; global uniform vec4 lamp5;
global uniform vec3 lampc0; global uniform vec3 lampc1; global uniform vec3 lampc2; global uniform vec3 lampc3; global uniform vec3 lampc4; global uniform vec3 lampc5;
varying vec3 v_light;
varying float v_far;
varying vec3 v_wp;
varying vec3 v_n;
vec4 snap(vec4 clip, vec2 screen) {
	if (clip.w > 0.05) { vec2 g = screen * 0.5; clip.xy = floor(clip.xy / clip.w * g + 0.5) / g * clip.w; }
	return clip;
}
// Things on show in the interface stand very high up, in a room of their own where it is always bright and never foggy
vec3 studio(vec3 n) { return mix(vec3(0.34, 0.32, 0.5), vec3(0.74, 0.82, 0.96), n.y * 0.5 + 0.5) + vec3(0.95, 0.84, 0.62) * max(dot(n, vec3(0.42, 0.62, 0.66)), 0.0); }
vec3 corner_light(vec3 n) {
	return mix(ground_light.rgb, sky_light.rgb, n.y * 0.5 + 0.5) + sun_color.rgb * max(dot(n, normalize(sun_dir)), 0.0) * 0.75;
}
vec3 lamp(vec4 l, vec3 c, vec3 wp, vec3 n) {
	vec3 d = l.xyz - wp; float r = length(d); float k = max(1.0 - r / l.w, 0.0);
	return c * k * k * (0.55 + 0.45 * max(dot(n, d / max(r, 0.01)), 0.0));
}
vec3 lamps(vec3 wp, vec3 n) {
	return lamp(lamp0, lampc0, wp, n) + lamp(lamp1, lampc1, wp, n) + lamp(lamp2, lampc2, wp, n) + lamp(lamp3, lampc3, wp, n) + lamp(lamp4, lampc4, wp, n) + lamp(lamp5, lampc5, wp, n);
}
vec3 fogged(vec3 c, float d) {
	if (mist.y > 0.001) { // morning fog lies low, and its top rolls like slow water
		float top = mist.x + sin(v_wp.x * 0.061 + mist.w * 0.13) * 1.1 + sin(v_wp.z * 0.083 - mist.w * 0.17 + v_wp.x * 0.02) * 0.9;
		float m = clamp((top - v_wp.y) / mist.z, 0.0, 1.0) * smoothstep(1.5, 34.0, d) * mist.y;
		c = mix(c, mix(fog_color.rgb, vec3(0.93, 0.95, 0.98) * clamp(dot(sky_light.rgb, vec3(0.5)) + 0.25, 0.25, 1.0), 0.55), m * 0.94);
	}
	return mix(c, fog_color.rgb, smoothstep(fog_range.x, fog_range.y, d));
}
