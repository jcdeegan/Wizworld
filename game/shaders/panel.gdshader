shader_type canvas_item;
// Every panel on the screen, in one piece: thick navy glass that runs together where two meet, breathes a little, and has light moving in it
uniform vec4 box[16]; // middle, half size
uniform vec4 look[16]; // roundness, colour, how much it bulges when pointed at, 1 = a hollow pressed into the others
uniform vec4 inks[8] : source_color;
uniform int n = 0;
uniform vec4 veil : source_color = vec4(0.0);
uniform vec2 mouse = vec2(-999.0);
varying vec2 at;
void vertex() { at = VERTEX; }
float sd(vec2 p, vec2 h, float r) { vec2 q = abs(p) - h + r; return length(max(q, 0.0)) + min(max(q.x, q.y), 0.0) - r; }
float rnd(vec2 p) { return fract(sin(dot(p, vec2(12.9898, 78.233))) * 43758.5453); }
void fragment() {
	vec2 p = at + vec2(sin(at.y * 0.021 + TIME * 0.9), cos(at.x * 0.017 + TIME * 0.7)) * 1.7;
	float d = 999.0, hole = 999.0, w = 0.0; vec3 c = vec3(0.0); float up = 0.5;
	for (int i = 0; i < n; i++) {
		float e = sd(p - box[i].xy, box[i].zw + look[i].z, look[i].x);
		if (look[i].w > 0.5) { hole = min(hole, e); continue; }
		float k = exp(-max(e, -30.0) * 0.09); c += inks[int(look[i].y)].rgb * k; w += k;
		float m = exp(-max(e, 0.0) * 0.3); up = mix(up, clamp((p.y - box[i].y) / box[i].w * 0.5 + 0.5, 0.0, 1.0), m);
		float s = 20.0, h = max(s - abs(d - e), 0.0) / s; d = min(d, e) - h * h * s * 0.25;
	}
	vec4 o = veil; o.a *= 0.72 + 0.28 * smoothstep(0.3, 0.8, distance(SCREEN_UV, vec2(0.5)));
	if (n > 0 && d < 26.0) {
		c /= max(w, 0.0001);
		float sh = exp(-max(d - 1.0, 0.0) * 0.16) * 0.5; o = mix(o, vec4(0.01, 0.015, 0.06, 1.0), sh * step(0.0, d)); // shadow
		vec3 f = mix(c * 1.5 + 0.035, c * 0.62, smoothstep(0.0, 1.0, up));
		f += c * 1.3 * exp(d * 0.075); // light gathers along the edge
		f += c * 0.35 * (sin(p.x * 0.011 + TIME * 0.23 + sin(p.y * 0.016 - TIME * 0.17) * 2.0) * 0.5 + 0.5) * (1.0 - up * 0.5);
		vec2 g = floor(at / 26.0); float r = rnd(g); vec2 q = (fract(at / 26.0) - 0.5 - (vec2(rnd(g + 3.1), rnd(g + 7.7)) - 0.5) * 0.7) * 26.0;
		f += vec3(0.7, 0.8, 1.0) * step(0.86, r) * smoothstep(1.5, 0.2, length(q)) * (0.18 + 0.3 * pow(sin(TIME * (0.6 + r) + r * 40.0) * 0.5 + 0.5, 4.0)); // dust in the glass
		f += c * 0.5 * exp(-distance(at, mouse) * 0.011);
		if (hole < 0.0) { f = mix(f * 0.34, f * 0.46, up) ; f *= 0.72 + 0.28 * smoothstep(0.0, -12.0, hole); }
		f = mix(f, vec3(0.42, 0.55, 0.86), 0.34 * smoothstep(1.4, 0.4, abs(hole - 0.5)));
		float lit = 1.0 - up; // the metal round it
		vec3 metal = mix(vec3(0.17, 0.22, 0.42), vec3(0.88, 0.93, 1.0), pow(lit, 1.3)); metal = mix(metal, c * 1.8 + 0.12, 0.25);
		f = mix(f, vec3(0.03, 0.04, 0.12), smoothstep(-7.5, -5.5, d) * 0.75); f = mix(f, metal, smoothstep(-5.2, -4.2, d)); f = mix(f, metal * 0.45, smoothstep(-2.4, -1.4, d)); f = mix(f, vec3(0.02, 0.025, 0.08), smoothstep(-1.2, -0.3, d));
		float a = smoothstep(0.7, -0.3, d); o = mix(o, vec4(f, 0.955), a);
	}
	COLOR = o;
}
