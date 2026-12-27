shader_type canvas_item;
// 15-bit colour with the PS1's dither pattern, plus a red edge when hurt, and what the cauldron does to your eyes
uniform float hurt = 0.0;
uniform float dark = 0.0;
uniform float brew = 0.0; // how far gone the brew is
uniform vec4 brew_tint : source_color = vec4(0.4, 1.0, 0.5, 1.0);
uniform vec2 brew_at = vec2(0.5);
uniform float wave = 2.0; // the ring that runs outwards when it is done: 0 now, 1 gone
uniform float flash = 0.0;
uniform vec3 memory = vec3(1.0); // the colour this land is remembered in
uniform float haze = 0.0; // daylight, soft and a little faded
uniform float gone = 0.0; // you are looking at yourself from outside
uniform float dread = 0.0; // night: 0 safe and warm, 1 something is there
float grain(vec2 p) { return fract(sin(dot(p, vec2(12.99, 78.23))) * 43758.5); }
const float bayer[16] = float[](0.0, 8.0, 2.0, 10.0, 12.0, 4.0, 14.0, 6.0, 3.0, 11.0, 1.0, 9.0, 15.0, 7.0, 13.0, 5.0);
void fragment() {
	vec2 uv = UV; ivec2 p = ivec2(UV / TEXTURE_PIXEL_SIZE) % 4; float e = length(UV - 0.5);
	vec2 d = (UV - brew_at) * vec2(1.6, 1.0); float r = length(d);
	if (brew > 0.001 || wave < 1.0) {
		uv.x += sin(UV.y * 70.0 - TIME * 7.0) * 0.0016 * brew * smoothstep(0.5, 0.1, abs(d.x));
		float k = r - wave * 1.1; uv -= d / max(r, 0.001) * exp(-k * k * 260.0) * 0.045 * clamp(1.0 - wave, 0.0, 1.0);
	}
	vec3 c = texture(TEXTURE, uv).rgb;
	float breath = dread * (0.85 + 0.15 * sin(TIME * 0.8));
	if (haze + dread > 0.01) { // cheap glass: the colours come apart towards the edges
		vec2 o = (UV - 0.5) * e * (0.006 * haze + 0.013 * breath);
		c.r = texture(TEXTURE, uv + o).r; c.b = texture(TEXTURE, uv - o).b;
	}
	if (haze > 0.01) {
		vec3 b = vec3(0.0);
		for (int i = 0; i < 6; i++) { float a = float(i) * 1.047; b += max(texture(TEXTURE, uv + vec2(cos(a), sin(a) * 1.7) * (i % 2 == 0 ? 0.007 : 0.017)).rgb - 0.52, 0.0); }
		c += b * 0.13 * haze; c = mix(vec3(dot(c, vec3(0.3, 0.59, 0.11))), c, 1.0 - 0.10 * haze);
		c = mix(c, c * memory, haze) * (1.0 - 0.07 * haze) + vec3(0.060, 0.045, 0.040) * haze;
		c += vec3(0.16, 0.085, 0.03) * haze * smoothstep(0.75, 0.0, length((UV - vec2(1.0, 0.0)) * vec2(1.0, 0.8)));
	}
	if (dread > 0.01) {
		float l = dot(c, vec3(0.3, 0.59, 0.11));
		c = mix(c, vec3(l) * vec3(0.80, 1.0, 0.98), 0.42 * breath * (1.0 - smoothstep(0.25, 0.6, l))); // only what is lit keeps its colour
		c *= 1.0 + 0.45 * dread; c *= 1.0 - 0.62 * breath * smoothstep(0.30, 0.76, e);
		c += (grain(floor(UV / TEXTURE_PIXEL_SIZE) + floor(TIME * 11.0) * 7.3) - 0.5) * 0.045 * breath;
	}
	if (brew > 0.001) { // bright things bleed light, and the corners close in
		vec3 b = vec3(0.0);
		for (int i = 0; i < 8; i++) { float a = float(i) * 0.7854; b += max(texture(TEXTURE, uv + vec2(cos(a), sin(a) * 1.6) * (i % 2 == 0 ? 0.012 : 0.026)).rgb - 0.72, 0.0); }
		c += b * 0.16 * brew + brew_tint.rgb * brew * 0.10 * exp(-r * r * 7.0);
		c *= mix(vec3(1.0), brew_tint.rgb * 0.5 + 0.35, brew * smoothstep(0.25, 0.8, r) * 0.75); c *= 1.0 - brew * smoothstep(0.3, 0.95, r) * 0.45;
	}
	if (gone > 0.001) { float l = dot(c, vec3(0.3, 0.59, 0.11)); c = mix(c, l * vec3(0.92, 0.94, 1.12) + vec3(0.015, 0.01, 0.04), 0.52 * gone); c *= 1.0 - 0.55 * gone * smoothstep(0.28, 0.78, e); }
	c = mix(c, mix(brew_tint.rgb, vec3(1.0), 0.6), flash);
	c = mix(c, vec3(0.5, 0.0, 0.02), hurt * smoothstep(0.25, 0.75, e)); c *= (1.0 - smoothstep(0.45, 0.85, e) * 0.35) * (1.0 - dark);
	c += (bayer[p.y * 4 + p.x] / 16.0 - 0.47) / 31.0;
	COLOR = vec4(floor(clamp(c, 0.0, 1.0) * 31.0 + 0.5) / 31.0, 1.0);
}
