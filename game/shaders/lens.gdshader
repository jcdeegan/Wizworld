shader_type canvas_item;
// What the camera sees. Each lens is one look. The picture you keep is exactly what this draws
uniform sampler2D src : filter_nearest, repeat_disable;
uniform float wide = 1.777; // shape of the game picture
uniform float shape = 1.333; // shape of this one
uniform int look = 0;
uniform float lift = 1.0; // Moon Film lets the dark in
uniform float night = 0.0;
uniform float seed = 0.0;
uniform float still = 0.0; // 1 while the shutter is open
const float bayer[16] = float[](0.0, 8.0, 2.0, 10.0, 12.0, 4.0, 14.0, 6.0, 3.0, 11.0, 1.0, 9.0, 15.0, 7.0, 13.0, 5.0);
float rnd(vec2 p) { return fract(sin(dot(p, vec2(12.99, 78.23))) * 43758.5); }
float luma(vec3 c) { return dot(c, vec3(0.3, 0.59, 0.11)); }
vec3 see(vec2 uv) { vec3 c = texture(src, vec2((uv.x - 0.5) * shape / wide + 0.5, uv.y)).rgb; return lift > 1.0 ? 1.0 - exp(-c * lift * 1.5) : c; }
void fragment() {
	vec2 uv = UV; float e = length((UV - 0.5) * vec2(1.0, 0.85)); float t = floor(TIME * 12.0) + seed;
	vec2 px = vec2(320.0, 240.0); vec3 c;
	float g = rnd(floor(UV * px) + t * 3.1) - 0.5;
	if (look == 1) { // an old video tape
		float line = floor(uv.y * 240.0); float roll_ = fract(TIME * 0.13 + seed);
		uv.x += (rnd(vec2(line, t)) - 0.5) * 0.005 + 0.012 * smoothstep(0.05, 0.0, abs(uv.y - roll_)) * (rnd(vec2(line, t + 1.0)) + 0.3);
		if (uv.y > 0.955) uv.x += (rnd(vec2(line, t)) - 0.3) * 0.13;
		vec3 a = see(uv); float y = luma(a) * 0.55 + luma(see(uv + vec2(0.004, 0.0))) * 0.45; vec3 s = vec3(0.0);
		for (int i = 0; i < 6; i++) s += see(uv - vec2(float(i) * 0.0055 - 0.004, 0.0)) / 6.0; // colour lags behind the light
		c = vec3(y) + (s - luma(s)) * 1.35; c.r += 0.03; c.b += 0.035;
		c = c * 1.08 + 0.045; c *= 0.90 + 0.10 * step(0.5, fract(uv.y * 120.0)); c += g * 0.07;
		if (rnd(vec2(line, t * 1.7)) > 0.994) c += 0.35 * step(rnd(vec2(line, t)), uv.x) * step(uv.x, rnd(vec2(line, t)) + 0.14);
	} else if (look == 2) { // a cheap pocket camera and its flash
		c = see(uv); float f = exp(-dot((uv - vec2(0.5, 0.52)) * vec2(1.7, 1.5), (uv - vec2(0.5, 0.52)) * vec2(1.7, 1.5)) * 2.4);
		c = c * (0.66 + 0.52 * f) + vec3(0.03, 0.035, 0.045) * f; c = (c - 0.45) * 1.28 + 0.45; c = mix(vec3(luma(c)), c, 1.22) * vec3(0.97, 1.0, 1.07);
		c += smoothstep(0.8, 1.0, luma(c)) * 0.12; c += g * 0.05 * (1.0 - f);
	} else if (look == 3) { // a small film reel
		uv += vec2(sin(t * 2.3), cos(t * 1.7)) * 0.0022; vec3 b = vec3(0.0);
		for (int i = 0; i < 5; i++) { float a = float(i) * 1.257; b += see(uv + vec2(cos(a), sin(a)) * 0.0042) / 5.0; }
		c = mix(see(uv), b, 0.7); float y = luma(c); c = mix(vec3(y), c, 0.8) * vec3(1.20, 1.0, 0.72) + vec3(0.075, 0.04, 0.0); c = c * 0.94 + 0.03;
		c += vec3(0.55, 0.2, 0.03) * smoothstep(0.42, 0.0, length((UV - vec2(1.02, 0.25 + 0.1 * sin(TIME * 0.7))) * vec2(1.5, 0.8))) * 0.7; c += g * 0.13;
		float sx = rnd(vec2(floor(t / 3.0), 4.0)); c += 0.16 * step(abs(UV.x - sx), 0.0016) * step(0.45, rnd(vec2(t, 1.0))); c -= 0.4 * step(rnd(floor(UV * vec2(190.0, 142.0)) + t), 0.0004);
		c *= 1.0 - smoothstep(0.34, 0.68, e) * 0.75; vec2 q = abs(UV - 0.5) - vec2(0.452, 0.44); c *= 1.0 - smoothstep(0.0, 0.006, length(max(q, 0.0)) - 0.03);
	} else if (look == 4) { // the phone in the drawer
		vec2 cell = vec2(120.0, 90.0); uv = (floor(uv * cell) + 0.5) / cell; vec2 bl = floor(uv * cell / 8.0);
		c = see(uv); vec3 m = see((bl * 8.0 + 4.0) / cell); c = vec3(luma(c)) + mix(c - luma(c), m - luma(m), 0.8); // colour only once per block
		c = pow(max(c, 0.0), vec3(0.78)) * vec3(1.0, 1.02, 1.12) * 1.12 + 0.02; c += smoothstep(0.72, 1.0, luma(c)) * 0.3; c += (rnd(uv * 91.0 + t) - 0.5) * 0.09; c = floor(c * 13.0 + 0.5) / 13.0;
	} else if (look == 5) { // four greens
		vec2 cell = vec2(128.0, 96.0); ivec2 p = ivec2(uv * cell); uv = (vec2(p) + 0.5) / cell; float y = luma(see(uv));
		float edge = luma(see(uv + vec2(1.0) / cell)) - luma(see(uv - vec2(1.0) / cell)); y = clamp((pow(max(y, 0.0), 0.75) - 0.52) * 2.1 + 0.52 + edge * 0.6, 0.0, 1.0);
		p %= 4; int k = int(clamp(floor(y * 3.0 + bayer[p.y * 4 + p.x] / 16.0), 0.0, 3.0));
		c = k == 0 ? vec3(0.09, 0.17, 0.10) : (k == 1 ? vec3(0.24, 0.38, 0.19) : (k == 2 ? vec3(0.50, 0.62, 0.25) : vec3(0.74, 0.80, 0.42)));
	} else if (look == 6) { // comes out by itself, with a white edge
		vec2 q = (UV - vec2(0.5, 0.455)) / vec2(0.86, 0.79) + 0.5; vec3 b = vec3(0.0);
		for (int i = 0; i < 5; i++) { float a = float(i) * 1.257; b += see(q + vec2(cos(a), sin(a)) * 0.004) / 5.0; }
		c = mix(see(q), b, 0.5); c = mix(vec3(luma(c)), c, 0.82); c = c * vec3(0.90, 0.90, 0.80) + vec3(0.10, 0.095, 0.115); c += vec3(0.05, 0.02, -0.02) * (1.0 - q.y); c *= 1.0 - 0.32 * smoothstep(0.3, 0.75, length(q - 0.5)); c += g * 0.04;
		if (q.x < 0.0 || q.x > 1.0 || q.y < 0.0 || q.y > 1.0) c = vec3(0.93, 0.91, 0.86) + g * 0.02;
	} else if (look == 7) { // silver on a metal plate
		vec2 o = (UV - 0.5) * smoothstep(0.2, 0.75, e) * 0.03; float y = (luma(see(uv + o)) + luma(see(uv - o)) + luma(see(uv + o.yx)) + luma(see(uv))) * 0.25; vec3 d = see(uv);
		y = mix(y, d.b * 0.8 + d.g * 0.2, 0.45); y = smoothstep(0.02, 0.78, y); c = vec3(y) * vec3(0.93, 0.87, 0.77) + vec3(0.05, 0.04, 0.035); c += g * 0.08;
		c -= 0.12 * step(rnd(floor(UV * 46.0) + 3.0), 0.012); float edge = smoothstep(0.30, 0.66, e + 0.05 * sin(atan(UV.y - 0.5, UV.x - 0.5) * 7.0 + 1.3)); c = mix(c, vec3(0.06, 0.05, 0.045), edge * 0.9);
	} else if (look == 8) { // leaves turn pink, skies turn deep
		c = see(uv); float leaf = clamp((c.g - max(c.r, c.b)) * 5.0, 0.0, 1.0); vec3 p = vec3(luma(c)) * vec3(1.75, 0.55, 0.92) + vec3(0.12, 0.0, 0.05); float sky_ = clamp((c.b - c.r) * 2.5, 0.0, 1.0);
		c = mix(c, p, leaf); c = mix(c, c * vec3(0.55, 0.82, 1.0), sky_ * (1.0 - leaf)); c = (c - 0.5) * 1.12 + 0.52; c += g * 0.06; c *= 1.0 - 0.3 * smoothstep(0.35, 0.75, e);
	} else if (look == 9) { // sees in the dark
		vec3 b = vec3(0.0); for (int i = 0; i < 5; i++) { float a = float(i) * 1.257; b += see(uv + vec2(cos(a), sin(a)) * 0.006) / 5.0; }
		float y = 1.0 - exp(-(luma(see(uv)) * 0.75 + luma(b) * 0.4) * mix(1.25, 5.2, night)); c = mix(vec3(0.01, 0.07, 0.05), vec3(0.72, 1.0, 0.80), y) + g * 0.15; c *= 1.0 - smoothstep(0.40, 0.56, e) * 0.85;
	} else if (look == 10) { // two pictures on one piece of film
		vec3 a = see(uv); vec3 b = see(vec2(1.0 - uv.x, uv.y) * 0.86 + vec2(0.07, 0.02)); c = 1.0 - (1.0 - a * vec3(0.95, 0.62, 0.72)) * (1.0 - b * vec3(0.35, 0.58, 0.88)); c = (c - 0.5) * 1.1 + 0.48; c += g * 0.07; c *= 1.0 - 0.35 * smoothstep(0.3, 0.75, e);
	} else { // plain glass and honest film
		c = see(uv); c = mix(vec3(luma(c)), c, 0.94) * vec3(1.04, 1.0, 0.95) + vec3(0.022, 0.018, 0.022); c += g * 0.075; c *= 1.0 - 0.38 * smoothstep(0.32, 0.78, e);
	}
	COLOR = vec4(clamp(c, 0.0, 1.0), 1.0);
}
