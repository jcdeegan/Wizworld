shader_type spatial;
render_mode unshaded, cull_disabled, depth_draw_never;
global uniform vec4 fog_color : source_color;
global uniform vec3 sun_dir;
uniform vec4 top : source_color = vec4(0.3, 0.45, 0.6, 1.0);
uniform float night = 0.0;
uniform float clouds = 0.0;
uniform float bow = 0.0;
uniform vec3 bow_at = vec3(1.0, 0.0, 0.0);
uniform float dawn = 0.0;
uniform float hell = 0.0; // you are standing in it
uniform float burn = 0.0; // it burns over there
uniform vec3 burn_at = vec3(1.0, 0.0, 0.0);
uniform float burn_wide = 0.2;
uniform float star_t = 9.0;
uniform float star_a = 0.0;
varying vec3 v_d;
float hash(vec3 p) { return fract(sin(dot(p, vec3(12.99, 78.23, 37.72))) * 43758.5); }
float vn(vec2 p) { vec2 i = floor(p); vec2 f = fract(p); f = f * f * (3.0 - 2.0 * f);
	return mix(mix(hash(vec3(i, 0.0)), hash(vec3(i + vec2(1.0, 0.0), 0.0)), f.x), mix(hash(vec3(i + vec2(0.0, 1.0), 0.0)), hash(vec3(i + 1.0, 0.0)), f.x), f.y); }
vec3 band(float t) { return mix(clamp(abs(fract(vec3(0.0, 0.667, 0.333) + t * 0.76) * 6.0 - 3.0) - 1.0, 0.0, 1.0), vec3(0.9), 0.12); } // 0 red, 1 violet
void vertex() { v_d = VERTEX; }
void fragment() {
	vec3 d = normalize(v_d); float h = max(d.y, 0.0);
	vec3 c = mix(fog_color.rgb, top.rgb, smoothstep(0.03, 0.55, h));
	if (hash(floor(d * 80.0)) > 0.996) c += vec3(0.7, 0.75, 0.9) * night * smoothstep(0.12, 0.4, h) * (0.6 + 0.4 * sin(TIME * 2.0 + d.x * 90.0));
	vec2 q = d.xz / (h + 0.22) * 1.6 + TIME * 0.008; float b = vn(q) * 0.55 + vn(q * 2.3) * 0.3 + vn(q * 5.1) * 0.15;
	c = mix(c, mix(mix(vec3(0.95, 0.90, 0.84), vec3(0.50, 0.55, 0.63), clouds * 0.9), vec3(0.10, 0.10, 0.18), night), (step(0.56 - clouds * 0.42, b) * (0.28 + clouds * 0.3) + step(0.66 - clouds * 0.3, b) * 0.22) * smoothstep(0.05, 0.22, h));
	if (dawn > 0.01) { // curtains of light over the snow
		float x = atan(d.z, d.x) * 3.0; float w = vn(vec2(x + TIME * 0.05, 3.0)) * 0.5 + vn(vec2(x * 2.7 - TIME * 0.08, 9.0)) * 0.2; float base = 0.24 + w * 0.42;
		float k = smoothstep(base - 0.02, base + 0.03, h) * (1.0 - smoothstep(base + 0.05, base + 0.42, h)) * (0.55 + 0.45 * vn(vec2(x * 16.0, TIME * 0.5))); k = floor(k * 6.0) / 6.0;
		c += mix(vec3(0.10, 0.85, 0.48), vec3(0.55, 0.25, 0.85), smoothstep(base, base + 0.35, h)) * k * dawn * 0.62;
	}
	if (star_t < 0.9) { // one falls now and then
		vec3 a = normalize(vec3(cos(star_a), 0.75, sin(star_a))); vec3 m = normalize(vec3(-sin(star_a), -0.55, cos(star_a))); vec3 q2 = d - a - m * star_t * 0.75; float along = dot(q2, m);
		if (along < 0.0 && along > -0.22 && length(q2 - m * along) < 0.0035 * (1.0 + along * 4.0)) c += vec3(0.9, 0.95, 1.0) * (1.0 + along * 4.4) * (1.0 - star_t);
	}
	if (burn > 0.01) { // a red glow over the edge of the land, and one crooked column of smoke
		vec2 f = normalize(d.xz + vec2(0.0001)); float side = f.x * burn_at.z - f.y * burn_at.x; float on = step(0.0, dot(f, burn_at.xz));
		float glow = on * exp(-side * side / (burn_wide * burn_wide) * 2.2) * exp(-h / (0.05 + burn_wide * 0.38)); glow *= 0.82 + 0.18 * vn(vec2(side * 9.0, TIME * 0.8)); glow = floor(glow * 9.0 + 0.5) / 9.0;
		c = mix(c, mix(vec3(0.62, 0.09, 0.04), vec3(1.0, 0.45, 0.12), glow), glow * burn * 0.95);
		float bend = side + (vn(vec2(h * 7.0 - TIME * 0.05, 2.0)) - 0.5) * (0.03 + h * 0.18); float smoke = on * (1.0 - smoothstep(0.5, 1.0, abs(bend) / (0.012 + burn_wide * 0.10 + h * 0.16))) * (1.0 - smoothstep(0.18, 0.62, h));
		c = mix(c, vec3(0.07, 0.03, 0.035), floor(smoke * 4.0 + 0.5) / 4.0 * min(burn * 1.4, 0.9) * (0.7 + 0.3 * vn(vec2(side * 30.0, h * 22.0 - TIME * 0.5))));
	}
	if (hell > 0.01) { // a lid of black smoke, lit from underneath
		vec2 z = d.xz / (h + 0.16) * 0.9; float v = vn(z * 1.3 + TIME * 0.03) * 0.55 + vn(z * 3.1 - TIME * 0.05) * 0.3 + vn(z * 6.7) * 0.15; v = floor(v * 8.0) / 8.0;
		vec3 lid = mix(vec3(0.62, 0.13, 0.045), vec3(0.05, 0.012, 0.018), smoothstep(0.28, 0.62, v)); lid = mix(fog_color.rgb, lid, smoothstep(0.02, 0.3, h)); c = mix(c, lid, hell);
	}
	float s = dot(d, normalize(sun_dir));
	if (bow > 0.01) { // the real shape: 42 degrees round the point across from the sun, a fainter one outside it the other way about, dark between, light within
		float g = acos(clamp(dot(d, bow_at), -1.0, 1.0)); float thin = smoothstep(0.004, 0.05, d.y) * bow * (0.8 + 0.2 * vn(vec2(g * 3.0 + d.x * 5.0, d.y * 7.0 + TIME * 0.04)));
		float x = (g - 0.733) / 0.032; float y = (g - 0.905) / 0.05;
		c *= 1.0 + thin * (0.07 * (1.0 - smoothstep(0.66, 0.72, g)) - 0.07 * smoothstep(0.75, 0.78, g) * (1.0 - smoothstep(0.85, 0.88, g)));
		float w1 = 1.0 - smoothstep(0.55, 1.35, abs(x)); float w2 = 1.0 - smoothstep(0.4, 1.4, abs(y)); vec3 one = band(clamp(0.5 - x * 0.46, 0.0, 1.0)); vec3 two = band(clamp(0.5 + y * 0.46, 0.0, 1.0));
		c = mix(c, c * 0.45 + one * 0.66, w1 * 0.62 * thin); c = mix(c, c * 0.6 + two * 0.5, w2 * 0.24 * thin);
	}
	if (hell > 0.5) { }
	else if (night < 0.5) c = mix(c, vec3(1.0, 0.93, 0.72), step(0.9975, s) + smoothstep(0.96, 1.0, s) * 0.35);
	else { // the moon is a little too big, and so are the marks on it
		vec3 f = normalize(sun_dir); vec3 r = normalize(cross(f, vec3(0.0, 1.0, 0.0))); vec2 p = vec2(dot(d, r), dot(d, cross(r, f))) / 0.16;
		if (s > 0.0 && length(p) < 1.0) { c = vec3(0.86, 0.84, 0.74); if (length(p - vec2(-0.3, 0.25)) < 0.24 || length(p - vec2(0.35, 0.2)) < 0.2 || length(p - vec2(0.05, -0.4)) < 0.3) c *= 0.8; }
		c += vec3(0.10, 0.11, 0.16) * smoothstep(0.86, 1.0, s);
	}
	ALBEDO = c;
}
