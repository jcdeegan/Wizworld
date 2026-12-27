class_name Wares
# Models of the furniture brewed from beasts and plants, and of what grows in garden beds. build.gd asks here for whatever it does not know itself.
const SHINE := {"lantern": Color(0.5, 1.0, 0.9), "moonbasin": Color(0.7, 0.75, 1.0), "glowpost": Color(0.5, 1.0, 0.9), "stonelamp": Color(0.55, 1.0, 0.92), "bonelamp": Color(0.45, 1.0, 0.8), "scarebeast": Color(1.0, 0.85, 0.3), "fairyjar": Color.WHITE, "brightjar": Color.WHITE}
const CROPS := { # how it grows, its colour, how many you get
	"berry": ["bush", Color(0.85, 0.2, 0.3), 5], "shadowberry": ["bush", Color(0.2, 0.12, 0.32), 4], "coffeebean": ["bush", Color(0.45, 0.24, 0.14), 4], "cocoabean": ["bush", Color(0.7, 0.36, 0.18), 4],
	"mushroom": ["cap", Color(0.95, 0.75, 0.6), 4], "glowcap": ["cap", Color(0.4, 1.5, 1.3), 3], "blackbean": ["vine", Color(0.16, 0.13, 0.2), 5], "redbean": ["vine", Color(0.85, 0.22, 0.2), 5], "greenbean": ["vine", Color(0.5, 0.95, 0.35), 5],
	"moonbell": ["bell", Color(0.75, 0.75, 1.5), 3], "fiber": ["reed", Color(0.95, 0.9, 0.55), 5]}

static func legs(g: Geo, x: float, z: float, h: float, m := "bark", w := 0.09) -> void:
	for a in [-x, x]:
		for b in [-z, z]: g.box(m, Vector3(a, h / 2, b), Vector3(w, h, w))
static func jar(g: Geo, r: float, h: float, lid: Color) -> void:
	g.tube("jarglass", [Vector3.ZERO, Vector3(0, h * 0.85, 0), Vector3(0, h, 0)], [r, r, r * 0.7], 9, 1); g.cap("jarglass", Vector3(0, 0.01, 0), r * 0.95, 9, Vector3(0, -1, 0))
	g.tube("planks", [Vector3(0, h * 0.98, 0), Vector3(0, h * 1.14, 0)], [r * 0.76, r * 0.8], 8, 0.2, lid); g.cap("planks", Vector3(0, h * 1.14, 0), r * 0.8, 8, Vector3.ZERO, lid)
static func cushion(g: Geo, m: String, at: Vector3, half: Vector3, turn := Vector3.ZERO, col := Color.WHITE, puff := 0.03) -> void: # soft corners, a full middle, and piping round the seam
	var b := Basis.from_euler(turn)
	var thin := 1 if half.y <= half.x and half.y <= half.z else (2 if half.z <= half.x else 0) # the way it is thinnest is the way it swells
	var at_ := func(q: Vector3) -> Vector3:
		var r := pow(pow(absf(q.x), 6.0) + pow(absf(q.y), 6.0) + pow(absf(q.z), 6.0), 1.0 / 6.0)
		var p: Vector3 = q / r * half
		var u := (thin + 1) % 3
		var v := (thin + 2) % 3
		p[thin] += signf(q[thin]) * puff * (1.0 - q[u] * q[u]) * (1.0 - q[v] * q[v])
		return at + b * p
	for ax in 3:
		var u := (ax + 1) % 3
		var v := (ax + 2) % 3
		var n := 2 if u == thin or v == thin else 6
		for s in [-1.0, 1.0]:
			for i in 6:
				for j in 6:
					if (u == thin and i >= n) or (v == thin and j >= n): continue
					var c := []
					for e in [[0, 0], [1, 0], [1, 1], [0, 1]]:
						var q := Vector3.ZERO
						q[ax] = s; q[u] = -1.0 + 2.0 * (i + e[0]) / (n if u == thin else 6); q[v] = -1.0 + 2.0 * (j + e[1]) / (n if v == thin else 6); c.append(at_.call(q))
					var fall := 1.0 if ax == thin else 0.88
					g.quad(m, c[0], c[1], c[2], c[3], at, Vector2(0.34, 0.34), Color(col.r * fall, col.g * fall, col.b * fall))
	for s in [-0.72, 0.72]:
		var loop := []
		for i in 17:
			var a := i * TAU / 16
			var q := Vector3.ZERO
			var k := maxf(absf(cos(a)), absf(sin(a)))
			q[(thin + 1) % 3] = cos(a) / k; q[(thin + 2) % 3] = sin(a) / k; q[thin] = s; loop.append(at_.call(q * 1.0))
		g.tube(m, loop, range(17).map(func(_i): return 0.011), 4, 4, col * 0.72)
static func make(g: Geo, k: String) -> void:
	match k:
		"lantern":
			g.box("iron", Vector3(0, 0.04, 0), Vector3(0.34, 0.08, 0.34), Vector3.ZERO, Color(1.5, 1.4, 1.5)); g.tube("iron", [Vector3(0, 0.5, 0), Vector3(0, 0.62, 0)], [0.24, 0.05], 4, 1, Color(1.5, 1.4, 1.5)); g.tube("iron", [Vector3(-0.07, 0.62, 0), Vector3(-0.05, 0.74, 0), Vector3(0.05, 0.74, 0), Vector3(0.07, 0.62, 0)], [0.014, 0.014, 0.014, 0.014], 4)
			for x in [-0.14, 0.14]:
				for z in [-0.14, 0.14]: g.box("iron", Vector3(x, 0.28, z), Vector3(0.03, 0.44, 0.03))
			g.tube("jarglass", [Vector3(0, 0.08, 0), Vector3(0, 0.5, 0)], [0.13, 0.13], 8, 1); g.tube("pale", [Vector3(0, 0.08, 0), Vector3(0.01, 0.26, 0)], [0.03, 0.025], 5); g.ball("white*glow", Vector3(0.01, 0.28, 0), Vector3(0.1, 0.075, 0.1), 4, 7)
		"candle":
			g.tube("wall_brick", [Vector3.ZERO, Vector3(0, 0.03, 0)], [0.1, 0.14], 9, 0.4, Color(1.2, 1.1, 0.9)); g.cap("wall_brick", Vector3(0, 0.025, 0), 0.13, 9, Vector3.ZERO, Color(1.2, 1.1, 0.9))
			g.tube("white", [Vector3(0, 0.02, 0), Vector3(0, 0.3, 0)], [0.062, 0.055], 8, 1, Color(1.0, 0.68, 0.72)); g.cap("white", Vector3(0, 0.3, 0), 0.055, 8, Vector3.ZERO, Color(1.0, 0.82, 0.8)); g.tube("white", [Vector3(0, 0.3, 0), Vector3(0.004, 0.345, 0)], [0.007, 0.005], 3, 1, Color(0.15, 0.1, 0.1))
			for i in 4: g.ball("white", Vector3(cos(i * 1.9) * 0.058, 0.2 - 0.04 * i, sin(i * 1.9) * 0.058), Vector3(0.014, 0.05, 0.014), 3, 5, 0, 1, 1, Color(1.0, 0.78, 0.78))
		"fursofa":
			var wood := Color(1.15, 0.8, 0.6)
			var fur := Color(0.96, 0.96, 1.0)
			g.box("planks", Vector3(0, 0.2, 0), Vector3(1.72, 0.14, 0.76), Vector3.ZERO, wood, 2); g.box("planks", Vector3(0, 0.655, -0.383), Vector3(1.66, 0.92, 0.06), Vector3(-0.1, 0, 0), wood, 2)
			for s in [-1.0, 1.0]: # turned feet, and arms that roll over at the front
				for z in [-0.3, 0.32]: g.tube("oldplanks", [Vector3(s * 0.78, 0.14, z), Vector3(s * 0.79, 0.09, z), Vector3(s * 0.8, 0.0, z)], [0.035, 0.06, 0.03], 6, 1, wood)
				cushion(g, "whitefur", Vector3(s * 0.84, 0.42, 0.0), Vector3(0.1, 0.24, 0.39), Vector3.ZERO, fur * 0.92, 0.0)
				g.tube("whitefur", [Vector3(s * 0.86, 0.66, -0.36), Vector3(s * 0.86, 0.66, 0.4)], [0.115, 0.125], 9, 2, fur * 0.95); g.tube("oldplanks", [Vector3(s * 0.86, 0.66, 0.4), Vector3(s * 0.86, 0.66, 0.425)], [0.1, 0.06], 9, 0.3, wood); g.ball("oldplanks", Vector3(s * 0.86, 0.66, 0.418), Vector3(0.075, 0.075, 0.022), 4, 9, 0, 1, 1, wood * 1.25)
			cushion(g, "whitefur", Vector3(0, 0.72, -0.29), Vector3(0.76, 0.35, 0.085), Vector3(-0.1, 0, 0), fur * 0.9, 0.02) # the back itself
			var crest := []
			for q in 9: var x := -0.8 + q * 0.2; crest.append(Vector3(x, 1.05 + 0.09 * cos(x * 1.9), -0.40))
			g.tube("oldplanks", crest, [0.03, 0.045, 0.05, 0.055, 0.058, 0.055, 0.05, 0.045, 0.03], 7, 2, wood * 1.1)
			for q in 7: # buttons in two rows, set into the padding
				var p := Vector3(-0.54 + q * 0.18, 0.96 if q % 2 else 0.84, -0.225 if q % 2 else -0.212); g.ball("bark", p, Vector3(0.018, 0.018, 0.012), 3, 6, 0, 1, 1, wood * 1.3)
			for s in [-1.0, 1.0]: cushion(g, "whitefur", Vector3(s * 0.372, 0.375, 0.05), Vector3(0.362, 0.095, 0.345), Vector3.ZERO, fur, 0.045)
			cushion(g, "cloth", Vector3(-0.56, 0.62, -0.06), Vector3(0.17, 0.17, 0.05), Vector3(-0.32, 0.35, 0.12), Color(0.55, 0.4, 0.95), 0.05); cushion(g, "cloth", Vector3(0.57, 0.61, -0.07), Vector3(0.16, 0.16, 0.05), Vector3(-0.3, -0.4, -0.2), Color(0.9, 0.68, 0.32), 0.05)
		"moonbasin":
			g.tube("rock", [Vector3.ZERO, Vector3(0, 0.12, 0), Vector3(0, 0.55, 0), Vector3(0, 0.66, 0), Vector3(0, 0.86, 0)], [0.32, 0.24, 0.14, 0.26, 0.5], 9, 0.8, Color(1.2, 1.2, 1.3)); g.tube("rock", [Vector3(0, 0.86, 0), Vector3(0, 0.8, 0)], [0.5, 0.42], 9, 0.3, Color(1.4, 1.4, 1.5)); g.cap("white*glow", Vector3(0, 0.81, 0), 0.43, 9, Vector3.ZERO, Color(0.55, 0.6, 1.0))
			g.ball("white*glow", Vector3(0.1, 0.815, 0.06), Vector3(0.13, 0.006, 0.13), 3, 8, 0, 1, 1, Color(1.0, 1.0, 1.1))
		"toadstool":
			g.tube("pale", [Vector3.ZERO, Vector3(0, 0.14, 0), Vector3(0, 0.42, 0)], [0.24, 0.17, 0.15], 8, 1); g.ball("white", Vector3(0, 0.48, 0), Vector3(0.44, 0.17, 0.44), 6, 11, 0, 1, 1, Color(0.8, 0.2, 0.16)); g.tube("pale", [Vector3(0, 0.44, 0), Vector3(0, 0.39, 0)], [0.42, 0.16], 11, 0.4, Color(1.1, 1, 0.9))
			for i in 8: var a := i * 2.4; var r := 0.1 + 0.035 * i; g.ball("white", Vector3(cos(a) * r, 0.48 + 0.165 * sqrt(1.0 - pow(r / 0.44, 2.0)), sin(a) * r), Vector3(0.05, 0.018, 0.05), 3, 7, 0, 1, 1, Color(1.0, 0.95, 0.88))
		"quillpost":
			g.tube("bark", [Vector3(0, -0.2, 0), Vector3(0, 1.3, 0)], [0.09, 0.07], 6, 2)
			for i in 26: var a := i * 2.4; var o := Vector3(cos(a), 0.45, sin(a)); g.tube("teeth", [Vector3(0, 0.3 + i * 0.036, 0), Vector3(0, 0.3 + i * 0.036, 0) + o * 0.2, Vector3(0, 0.3 + i * 0.036, 0) + o * 0.4], [0.026, 0.022, 0.002], 4, 1, Color(0.75, 0.25, 0.22) if i % 2 else Color(0.95, 0.75, 0.6))
		"sharkjaw":
			g.box("oldplanks", Vector3(0, 0.62, -0.06), Vector3(1.0, 0.86, 0.06), Vector3.ZERO, Color(1.1, 0.95, 0.8), 2); g.box("bark", Vector3(0, 0.08, -0.04), Vector3(0.7, 0.16, 0.22))
			for i in 16:
				var a := TAU * i / 16
				var b := TAU * (i + 1) / 16
				var u := Vector3(cos(a) * 0.38, 0.62 + sin(a) * 0.32, 0.02)
				var v := Vector3(cos(b) * 0.38, 0.62 + sin(b) * 0.32, 0.02)
				g.tube("pale", [u, v], [0.045, 0.045], 5, 0.4, Color(1.1, 1.05, 0.9)); g.tube("teeth", [u.lerp(v, 0.5) + Vector3(0, 0, 0.02), (u.lerp(v, 0.5) - Vector3(0, 0.62, 0)) * 0.68 + Vector3(0, 0.62, 0.08)], [0.05, 0.003], 4, 1, Color(1.2, 1.2, 1.2))
		"fishrack":
			for x in [-0.7, 0.7]:
				for z in [-0.28, 0.28]: g.tube("bark", [Vector3(x, 0, z), Vector3(x, 1.5, -z * 0.12)], [0.045, 0.035], 5, 2)
			g.tube("bark", [Vector3(-0.85, 1.42, 0), Vector3(0.85, 1.42, 0)], [0.035, 0.035], 5, 2)
			for i in 5:
				var x := -0.52 + i * 0.26
				var c: Color = [Color(0.75, 0.85, 0.95), Color(0.95, 0.75, 0.6), Color(0.7, 0.8, 0.85)][i % 3]
				g.tube("reed", [Vector3(x, 1.42, 0), Vector3(x, 1.2, 0)], [0.008, 0.008], 3); g.ball("scales", Vector3(x, 0.98, 0), Vector3(0.045, 0.21, 0.09), 5, 7, 0, 1, 1, c); g.tri("scales", Vector3(x, 0.8, 0), Vector3(x, 0.64, -0.09), Vector3(x, 0.64, 0.09), Vector2.ZERO, Vector2(1, 0), Vector2(0.5, 1), Vector3(x + 9, 0.7, 0), c * 0.8)
				g.ball("white", Vector3(x + 0.036, 1.12, 0.03), Vector3(0.012, 0.016, 0.016), 3, 5, 0, 1, 1, Color(0.08, 0.06, 0.08))
		"fishbowl":
			g.ball("water", Vector3(0, 0.22, 0), Vector3(0.23, 0.2, 0.23), 6, 10, 0, 1, 1, Color(0.8, 1.1, 1.3)); g.tube("jarglass", [Vector3(0, 0.02, 0), Vector3(0, 0.2, 0), Vector3(0, 0.38, 0), Vector3(0, 0.44, 0)], [0.14, 0.27, 0.19, 0.21], 10, 1)
			g.ball("scales", Vector3(0.05, 0.3, 0.2), Vector3(0.075, 0.045, 0.02), 4, 7, 0, 1, 1, Color(1.5, 0.75, 0.25)); g.tri("scales", Vector3(-0.02, 0.3, 0.2), Vector3(-0.09, 0.35, 0.2), Vector3(-0.09, 0.25, 0.2), Vector2.ZERO, Vector2(1, 0), Vector2(0.5, 1), Vector3(0, 0.3, 0), Color(1.4, 0.65, 0.2))
		"brightjar":
			jar(g, 0.15, 0.36, Color(1.3, 0.5, 0.9))
			for i in 9: g.ball("white*glow", Vector3(cos(i * 1.9) * 0.08, 0.05 + i * 0.03, sin(i * 1.9) * 0.08), Vector3(0.05, 0.02, 0.045), 3, 6, 0, 1, 1, Color.from_hsv(fposmod(0.45 + i * 0.13, 1.0), 0.6, 1.0))
		"fairyjar":
			jar(g, 0.15, 0.4, Color(1.1, 0.8, 1.4))
			for i in 12: g.ball("white*glow", Vector3(cos(i * 2.4) * 0.09, 0.05 + i * 0.026, sin(i * 2.4) * 0.09), Vector3.ONE * 0.022, 3, 5, 0, 1, 1, [Color(1, 0.95, 0.7), Color(1, 0.7, 0.92), Color(0.7, 1, 0.92)][i % 3])
		"desk":
			g.box("planks", Vector3(0, 0.74, 0), Vector3(1.5, 0.07, 0.75), Vector3.ZERO, Color(0.85, 0.72, 0.6), 2); legs(g, 0.66, 0.3, 0.72); g.box("oldplanks", Vector3(0.44, 0.58, 0.02), Vector3(0.5, 0.24, 0.66), Vector3.ZERO, Color(1.0, 0.85, 0.7), 2); g.ball("iron", Vector3(0.44, 0.58, 0.37), Vector3(0.03, 0.03, 0.02), 3, 6, 0, 1, 1, Color(2.4, 2, 1.1))
			g.box("white", Vector3(-0.15, 0.782, 0.08), Vector3(0.44, 0.012, 0.32), Vector3(0, 0.14, 0), Color(0.95, 0.88, 0.72))
			for i in 4: g.box("white", Vector3(-0.15, 0.79, -0.01 + i * 0.05), Vector3(0.3 - 0.05 * (i % 2), 0.002, 0.012), Vector3(0, 0.14, 0), Color(0.2, 0.16, 0.24))
			g.tube("jarglass", [Vector3(0.36, 0.775, -0.18), Vector3(0.36, 0.87, -0.18)], [0.055, 0.045], 7, 1, Color(0.3, 0.26, 0.4)); g.tube("white", [Vector3(0.36, 0.82, -0.18), Vector3(0.42, 1.06, -0.24)], [0.006, 0.006], 3, 1, Color(0.9, 0.9, 0.8)); g.quad("white", Vector3(0.375, 0.9, -0.2), Vector3(0.4, 0.92, -0.18), Vector3(0.47, 1.16, -0.25), Vector3(0.42, 1.1, -0.27), Vector3(0, 0, 0), Vector2.ONE, Color(0.35, 0.6, 0.95))
		"campfire":
			for i in 9: var a := i * TAU / 9; g.ball("rock", Vector3(cos(a) * 0.52, 0.07, sin(a) * 0.52), Vector3(0.15, 0.12, 0.13), 3, 6, 0.12, i, 1)
			for i in 5: var a := i * TAU / 5 + 0.3; g.tube("bark", [Vector3(cos(a) * 0.38, 0.05, sin(a) * 0.38), Vector3(-cos(a) * 0.05, 0.38, -sin(a) * 0.05)], [0.065, 0.05], 5, 1, Color(0.8, 0.7, 0.65))
			g.cap("dirt", Vector3(0, 0.03, 0), 0.45, 9, Vector3(0, -1, 0), Color(0.35, 0.3, 0.3))
		"hourglass":
			for y in [0.03, 0.75]: g.tube("planks", [Vector3(0, y - 0.03, 0), Vector3(0, y + 0.03, 0)], [0.23, 0.23], 8, 0.3); g.cap("planks", Vector3(0, y + 0.03, 0), 0.23, 8, Vector3.ZERO)
			for i in 3: var a := i * TAU / 3; g.tube("bark", [Vector3(cos(a) * 0.19, 0.04, sin(a) * 0.19), Vector3(cos(a) * 0.19, 0.74, sin(a) * 0.19)], [0.02, 0.02], 4)
			g.tube("sand", [Vector3(0, 0.07, 0), Vector3(0, 0.12, 0), Vector3(0, 0.25, 0)], [0.13, 0.12, 0.01], 8, 0.5, Color(1.3, 1.15, 0.8)); g.tube("sand", [Vector3(0, 0.41, 0), Vector3(0, 0.55, 0)], [0.01, 0.11], 8, 0.5, Color(1.3, 1.15, 0.8)); g.cap("sand", Vector3(0, 0.55, 0), 0.11, 8, Vector3.ZERO, Color(1.4, 1.2, 0.85))
			g.tube("jarglass", [Vector3(0, 0.06, 0), Vector3(0, 0.2, 0), Vector3(0, 0.39, 0), Vector3(0, 0.58, 0), Vector3(0, 0.72, 0)], [0.15, 0.14, 0.025, 0.14, 0.15], 9, 1)
		"littletree", "beanpot":
			g.tube("wall_brick", [Vector3.ZERO, Vector3(0, 0.36, 0), Vector3(0, 0.38, 0), Vector3(0, 0.44, 0)], [0.16, 0.23, 0.26, 0.26], 8, 0.4); g.cap("dirt", Vector3(0, 0.4, 0), 0.23, 8, Vector3.ZERO)
			if k == "littletree":
				g.tube("bark", [Vector3(0, 0.38, 0), Vector3(0.05, 0.7, 0), Vector3(-0.03, 1.0, 0.02)], [0.05, 0.035, 0.02], 5, 1); g.tube("bark", [Vector3(0.04, 0.68, 0), Vector3(0.2, 0.86, 0.03)], [0.022, 0.012], 4)
				for q in [[Vector3(-0.03, 1.12, 0), 0.24], [Vector3(0.22, 0.95, 0.03), 0.16], [Vector3(-0.18, 0.95, 0.04), 0.15]]: Looks.leaves(g, "leaf_oak", q[0], q[1], 7, 3); g.ball("moss", q[0], Vector3.ONE * q[1] * 0.7, 4, 7, 0.1, 2, 1)
			else: vine(g, Vector3(0, 0.4, 0), 1.0, 0.95, Color(0.55, 1.0, 0.4), true)
		"crate":
			g.box("planks", Vector3(0, 0.4, 0), Vector3(0.74, 0.74, 0.74), Vector3.ZERO, Color(0.9, 0.85, 0.8), 1.4)
			for a in [-0.36, 0.36]:
				for b in [-0.36, 0.36]: g.box("oldplanks", Vector3(a, 0.4, b), Vector3(0.11, 0.8, 0.11), Vector3.ZERO, Color(1.2, 1, 0.85)); g.box("oldplanks", Vector3(0, 0.4 + a, b), Vector3(0.8, 0.1, 0.1), Vector3.ZERO, Color(1.15, 1, 0.85)); g.box("oldplanks", Vector3(a, 0.4 + b, 0), Vector3(0.1, 0.1, 0.8), Vector3.ZERO, Color(1.15, 1, 0.85))
		"potiontable":
			g.box("planks", Vector3(0, 0.74, 0), Vector3(1.4, 0.07, 0.7), Vector3.ZERO, Color.WHITE, 2); legs(g, 0.6, 0.27, 0.72)
			for i in 5:
				var o := Vector3(-0.5 + i * 0.24, 0.775, 0.1 * ((i % 3) - 1))
				var c: Color = [Color(0.95, 0.35, 0.5), Color(0.4, 0.95, 0.65), Color(0.5, 0.55, 1.1), Color(1.0, 0.8, 0.3), Color(0.7, 0.35, 1.0)][i]
				var h := 0.12 + 0.05 * (i % 2)
				g.tube("white", [o, o + Vector3(0, h * 0.8, 0)], [0.066, 0.05], 7, 1, c); g.tube("jarglass", [o, o + Vector3(0, h, 0), o + Vector3(0, h + 0.04, 0), o + Vector3(0, h + 0.1, 0)], [0.072, 0.066, 0.026, 0.026], 7, 1); g.tube("bark", [o + Vector3(0, h + 0.09, 0), o + Vector3(0, h + 0.13, 0)], [0.022, 0.026], 5, 0.2, Color(1.4, 1.1, 0.9))
			g.box("robe", Vector3(0.56, 0.8, 0.0), Vector3(0.2, 0.05, 0.28), Vector3(0, 0.3, 0), Color(2.2, 1.2, 1.0))
		"banner", "bluebanner":
			var c := Color(0.75, 0.16, 0.2) if k == "banner" else Color(0.2, 0.38, 0.8)
			g.tube("bark", [Vector3(0, -0.2, 0), Vector3(0, 2.1, 0)], [0.05, 0.04], 6, 2); g.tube("bark", [Vector3(-0.5, 2.0, 0.05), Vector3(0.5, 2.0, 0.05)], [0.03, 0.03], 5, 2); g.ball("iron", Vector3(0, 2.14, 0), Vector3.ONE * 0.06, 4, 6, 0, 1, 1, Color(2.6, 2.1, 1.1))
			for z in [0.075, 0.069]:
				var back := Vector3(0, 1.4, -9 if z > 0.07 else 9)
				for i in 4: g.quad("cloth", Vector3(-0.44 + i * 0.22, 1.99, z), Vector3(-0.22 + i * 0.22, 1.99, z), Vector3(-0.22 + i * 0.22, 0.95 - 0.2 * absf(i - 1.0), z + 0.02 * (i % 2)), Vector3(-0.44 + i * 0.22, 0.95 - 0.2 * absf(i - 2.0), z + 0.02 * ((i + 1) % 2)), back, Vector2.ONE, c * (0.92 if i % 2 else 1.05))
			g.quad("white", Vector3(0, 1.72, 0.1), Vector3(0.15, 1.45, 0.1), Vector3(0, 1.18, 0.1), Vector3(-0.15, 1.45, 0.1), Vector3(0, 1.4, -9), Vector2.ONE, Color(0.98, 0.82, 0.4) if k == "banner" else Color(0.88, 0.94, 1.0))
		"furbed":
			g.box("planks", Vector3(0, 0.2, 0), Vector3(1.3, 0.18, 2.1), Vector3.ZERO, Color(0.9, 0.8, 0.7), 2); g.box("oldplanks", Vector3(0, 0.56, -1.03), Vector3(1.38, 0.95, 0.1), Vector3.ZERO, Color(1.1, 0.95, 0.8), 2); g.box("oldplanks", Vector3(0, 0.36, 1.03), Vector3(1.38, 0.5, 0.1), Vector3.ZERO, Color(1.1, 0.95, 0.8), 2)
			g.ball("whitefur", Vector3(0, 0.38, 0.16), Vector3(0.64, 0.17, 0.86), 6, 10, 0.03, 4, 2.4)
			for i in 14: var a := i * TAU / 14; Looks.tuft(g, "whitefur", Vector3(cos(a) * 0.6, 0.38, 0.16 + sin(a) * 0.8), Vector3(-sin(a), 0, cos(a)) * 0.13, Vector3(cos(a) * 0.72, 0.18, 0.16 + sin(a) * 0.9), Color(0.88, 0.92, 1.0))
			g.ball("cloth", Vector3(0, 0.46, -0.74), Vector3(0.44, 0.13, 0.2), 4, 8, 0, 1, 1, Color(0.95, 0.9, 0.8))
		"boneseat":
			g.box("pale", Vector3(0, 0.44, 0), Vector3(0.62, 0.08, 0.58), Vector3.ZERO, Color(1.1, 1.05, 0.95), 1)
			for x in [-0.27, 0.27]:
				for z in [-0.24, 0.24]: g.tube("pale", [Vector3(x, 0, z), Vector3(x, 0.42, z)], [0.035, 0.03], 5); g.ball("pale", Vector3(x, 0.02, z), Vector3(0.055, 0.04, 0.055), 3, 6)
				g.tube("pale", [Vector3(x, 0.44, -0.26), Vector3(x * 1.1, 0.9, -0.32), Vector3(x * 0.9, 1.25, -0.3)], [0.035, 0.03, 0.025], 5)
			for i in 4: g.tube("pale", [Vector3(-0.3, 0.6 + i * 0.13, -0.29), Vector3(0, 0.63 + i * 0.13, -0.36), Vector3(0.3, 0.6 + i * 0.13, -0.29)], [0.018, 0.026, 0.018], 4)
			g.ball("pale", Vector3(0, 1.3, -0.31), Vector3(0.14, 0.13, 0.13), 5, 8, 0, 1, 1, Color(1.15, 1.1, 1.0)); g.box("pale", Vector3(0, 1.17, -0.27), Vector3(0.14, 0.08, 0.12))
			for s in [-1.0, 1.0]: g.ball("white", Vector3(s * 0.05, 1.3, -0.2), Vector3(0.034, 0.04, 0.02), 3, 6, 0, 1, 1, Color(0.1, 0.07, 0.08))
		"sunthrone":
			g.box("planks", Vector3(0, 0.44, 0), Vector3(0.86, 0.12, 0.74), Vector3.ZERO, Color(1.5, 1.05, 0.45), 1.5); g.box("planks", Vector3(0, 0.95, -0.34), Vector3(0.86, 1.0, 0.1), Vector3.ZERO, Color(1.4, 0.95, 0.4), 1.5); legs(g, 0.36, 0.3, 0.42, "bark", 0.11); g.ball("cloth", Vector3(0, 0.52, 0.03), Vector3(0.36, 0.08, 0.3), 4, 8, 0, 1, 1, Color(0.85, 0.3, 0.2))
			for s in [-1.0, 1.0]: g.box("planks", Vector3(s * 0.42, 0.68, 0.02), Vector3(0.1, 0.08, 0.66), Vector3.ZERO, Color(1.5, 1.1, 0.5)); g.box("bark", Vector3(s * 0.42, 0.56, 0.28), Vector3(0.08, 0.2, 0.08))
			g.ball("scales", Vector3(0, 1.2, -0.28), Vector3(0.22, 0.22, 0.05), 5, 12, 0, 1, 1, Color(1.7, 1.35, 0.5))
			for i in 11: var a := PI * i / 10.0; var o := Vector3(cos(a), sin(a), 0); g.tube("scales", [Vector3(0, 1.3, -0.33) + o * 0.28, Vector3(0, 1.3, -0.33) + o * (0.62 if i % 2 else 0.5)], [0.055, 0.005], 4, 1, Color(1.7, 1.25, 0.4))
		"scarebeast":
			g.tube("bark", [Vector3(0, -0.2, 0), Vector3(0, 1.9, 0)], [0.06, 0.05], 5, 2); g.tube("bark", [Vector3(-0.75, 1.3, 0), Vector3(0.75, 1.36, 0)], [0.04, 0.035], 5, 2)
			for i in 34: # an old mane that still looks at things
				var a := i * 2.4
				var y := 1.85 - (i / 34.0) * 0.75
				var r := 0.14 + (i / 34.0) * 0.3
				Looks.tuft(g, "whitefur", Vector3(cos(a) * r, y, sin(a) * r * 0.7), Vector3(-sin(a), 0, cos(a)) * 0.14, Vector3(cos(a) * (r + 0.12), y - 0.55, sin(a) * (r + 0.1) * 0.8), Color(0.17, 0.17, 0.23) * (1.0 + 0.25 * (i % 3)))
			g.ball("whitefur", Vector3(0, 1.78, 0), Vector3(0.24, 0.24, 0.2), 5, 8, 0.06, 2, 1, Color(0.16, 0.16, 0.22))
			for s in [-1.0, 1.0]:
				g.ball("white*glow", Vector3(s * 0.09, 1.8, 0.19), Vector3(0.04, 0.028, 0.02), 3, 6)
				for i in 3: g.tube("bark", [Vector3(s * 0.73, 1.33, 0), Vector3(s * 0.9, 1.24 + i * 0.1, 0.05 * (i - 1))], [0.018, 0.004], 3)
		"toothpost":
			g.tube("rock", [Vector3(0, 0, 0), Vector3(0, 0.22, 0)], [0.34, 0.24], 7, 0.6); g.cap("rock", Vector3(0, 0.22, 0), 0.24, 7, Vector3.ZERO); g.tube("teeth", [Vector3(0, 0.18, 0), Vector3(0.02, 0.7, 0), Vector3(0.12, 1.2, 0), Vector3(0.28, 1.5, 0)], [0.19, 0.16, 0.09, 0.005], 7, 1, Color(1.15, 1.08, 0.9))
			for i in 3: g.tube("cloth", [Vector3(0.0, 0.4 + i * 0.05, 0), Vector3(0.0, 0.43 + i * 0.05, 0)], [0.19, 0.187], 7, 0.3, Color(0.6, 0.2, 0.18))
		"glowpost":
			g.tube("bark", [Vector3(0, -0.2, 0), Vector3(0, 1.15, 0)], [0.07, 0.05], 5, 2); g.tube("white*glow", [Vector3(0, 1.1, 0), Vector3(0, 1.24, 0), Vector3(0.02, 1.5, 0)], [0.05, 0.13, 0.004], 5, 1)
			for i in 3: var a := i * TAU / 3; g.tube("bark", [Vector3(0, 1.05, 0), Vector3(cos(a) * 0.15, 1.2, sin(a) * 0.15)], [0.03, 0.012], 4)
		"stonelamp":
			g.box("rock", Vector3(0, 0.08, 0), Vector3(0.66, 0.16, 0.66), Vector3.ZERO, Color.WHITE, 1); g.tube("rock", [Vector3(0, 0.15, 0), Vector3(0, 0.62, 0)], [0.15, 0.13], 6, 0.6, Color(1.1, 1.1, 1.1)); g.box("rock", Vector3(0, 0.67, 0), Vector3(0.52, 0.1, 0.52), Vector3.ZERO, Color(0.95, 0.95, 1.0), 1); g.box("white*glow", Vector3(0, 0.87, 0), Vector3(0.24, 0.28, 0.24))
			for x in [-0.18, 0.18]:
				for z in [-0.18, 0.18]: g.box("rock", Vector3(x, 0.87, z), Vector3(0.07, 0.32, 0.07))
			g.tube("rock", [Vector3(0, 1.02, 0), Vector3(0, 1.1, 0), Vector3(0, 1.32, 0)], [0.52, 0.44, 0.06], 4, 0.6, Color(1.1, 1.1, 1.15)); g.ball("rock", Vector3(0, 1.36, 0), Vector3.ONE * 0.07, 3, 6)
		"bonelamp":
			g.tube("pale", [Vector3.ZERO, Vector3(0, 0.05, 0), Vector3(0, 0.1, 0), Vector3(0, 0.55, 0)], [0.18, 0.15, 0.045, 0.04], 7, 1); g.ball("pale", Vector3(0, 0.72, 0), Vector3(0.18, 0.18, 0.19), 6, 9, 0, 1, 1, Color(1.15, 1.1, 1.0)); g.box("pale", Vector3(0, 0.56, 0.06), Vector3(0.19, 0.1, 0.16), Vector3.ZERO, Color(1.1, 1.05, 0.95))
			for s in [-1.0, 1.0]: g.ball("white*glow", Vector3(s * 0.07, 0.72, 0.165), Vector3(0.05, 0.055, 0.03), 4, 7)
			for i in 5: g.box("white", Vector3(-0.07 + i * 0.035, 0.52, 0.145), Vector3(0.02, 0.04, 0.012), Vector3.ZERO, Color(0.95, 0.9, 0.8))
		"plot":
			for s in [-1.0, 1.0]: g.box("oldplanks", Vector3(0, 0.11, s * 0.58), Vector3(1.8, 0.26, 0.08), Vector3.ZERO, Color(1.25, 1.0, 0.8), 2); g.box("oldplanks", Vector3(s * 0.88, 0.11, 0), Vector3(0.08, 0.26, 1.2), Vector3.ZERO, Color(1.2, 0.95, 0.78), 2)

		# old things and hobbies. SUGGESTED looks
		"goblincandle", "growcandle", "starcandle":
			var c: Color = {"goblincandle": Color(0.6, 0.85, 0.35), "growcandle": Color(1.25, 0.75, 1.0), "starcandle": Color(0.45, 0.5, 1.15)}[k]
			g.tube("wall_brick", [Vector3.ZERO, Vector3(0, 0.03, 0), Vector3(0, 0.06, 0)], [0.1, 0.13, 0.14], 8, 0.3); g.cap("wall_brick", Vector3(0, 0.05, 0), 0.13, 8, Vector3.ZERO)
			g.tube("white", [Vector3(0, 0.04, 0), Vector3(0, 0.3, 0)], [0.072, 0.066], 7, 1, c); g.cap("white", Vector3(0, 0.3, 0), 0.066, 7, Vector3.ZERO, c * 1.15); g.tube("bark", [Vector3(0, 0.3, 0), Vector3(0, 0.345, 0)], [0.008, 0.006], 4)
			for i in 3: var a := i * 2.3; g.tube("white", [Vector3(cos(a) * 0.066, 0.3, sin(a) * 0.066), Vector3(cos(a) * 0.075, 0.2 - i * 0.03, sin(a) * 0.075)], [0.014, 0.02], 4, 1, c * 1.1)
		"telescope":
			for i in 3: var a := i * TAU / 3 + 0.5; g.tube("oldplanks", [Vector3(cos(a) * 0.36, 0, sin(a) * 0.36), Vector3(cos(a) * 0.05, 1.0, sin(a) * 0.05)], [0.03, 0.024], 5, 2, Color(1.2, 0.85, 0.6))
			g.tube("pale", [Vector3(0, 0.95, 0), Vector3(0, 1.12, 0)], [0.07, 0.05], 7, 0.3, Color(0.92, 0.71, 0.34))
			var u := Vector3(0, 0.62, -0.78).normalized()
			var o := Vector3(0, 1.17, 0)
			g.tube("pale", [o - u * 0.46, o - u * 0.4, o - u * 0.18], [0.034, 0.045, 0.045], 8, 0.4, Color(0.55, 0.42, 0.25)); g.tube("pale", [o - u * 0.2, o + u * 0.2], [0.062, 0.062], 8, 0.5, Color(1.05, 0.80, 0.38)); g.tube("pale", [o + u * 0.18, o + u * 0.56], [0.084, 0.09], 8, 0.6, Color(0.97, 0.71, 0.34)); g.tube("pale", [o + u * 0.52, o + u * 0.6], [0.102, 0.102], 8, 0.2, Color(0.55, 0.42, 0.25))
			g.ball("white", o + u * 0.56, Vector3(0.085, 0.085, 0.085), 4, 8, 0, 1, 1, Color(0.5, 0.75, 1.0)); g.ball("white", o - u * 0.45, Vector3(0.03, 0.03, 0.03), 3, 6, 0, 1, 1, Color(0.2, 0.25, 0.4))
		"musicbox":
			g.box("oldplanks", Vector3(0, 0.08, 0), Vector3(0.34, 0.16, 0.24), Vector3.ZERO, Color(1.5, 0.75, 0.6), 2); g.box("oldplanks", Vector3(0, 0.215, -0.155), Vector3(0.34, 0.02, 0.24), Vector3(1.15, 0, 0), Color(1.6, 0.8, 0.65), 2); g.tube("pale", [Vector3(-0.1, 0.165, 0), Vector3(0.1, 0.165, 0)], [0.035, 0.035], 7, 0.3, Color(1.09, 0.88, 0.42))
			g.tube("pale", [Vector3(0.17, 0.09, 0), Vector3(0.23, 0.09, 0), Vector3(0.23, 0.15, 0), Vector3(0.26, 0.15, 0)], [0.01, 0.01, 0.01, 0.014], 4, 1, Color(1.09, 0.88, 0.42))
		"snowglobe":
			g.tube("oldplanks", [Vector3.ZERO, Vector3(0, 0.05, 0), Vector3(0, 0.1, 0)], [0.13, 0.13, 0.1], 8, 0.4, Color(1.3, 0.8, 0.65)); g.cap("white", Vector3(0, 0.11, 0), 0.1, 8, Vector3.ZERO); g.box("wall_brick", Vector3(0, 0.15, 0), Vector3(0.07, 0.06, 0.06)); g.tube("cloth", [Vector3(0, 0.18, 0), Vector3(0, 0.23, 0)], [0.06, 0.003], 4, 0.3, Color(0.8, 0.3, 0.3)); g.ball("jarglass", Vector3(0, 0.215, 0), Vector3(0.13, 0.13, 0.13), 6, 9)
		"lilytable":
			for i in 14: var a0 := lerpf(0.2, TAU - 0.2, i / 14.0); var a1 := lerpf(0.2, TAU - 0.2, (i + 1) / 14.0); var p0 := Vector3(sin(a0), 0, cos(a0)) * 0.66; var p1 := Vector3(sin(a1), 0, cos(a1)) * 0.66; var up := Vector3(0, 0.62, 0); g.tri("leaf_pad", up, p0 + up, p1 + up, Vector2(0.5, 0.5), Vector2(p0.x, p0.z) * 0.7 + Vector2(0.5, 0.5), Vector2(p1.x, p1.z) * 0.7 + Vector2(0.5, 0.5), Vector3(0, -9, 0)); g.tri("leaf_pad", up * 0.93, p0 + up * 0.93, p1 + up * 0.93, Vector2.ZERO, Vector2.RIGHT, Vector2.ONE, Vector3(0, 9, 0), Color(0.6, 0.6, 0.6)); g.quad("leaf_pad", p0 + up, p1 + up, p1 + up * 0.93, p0 + up * 0.93, Vector3.ZERO, Vector2(0.3, 0.1), Color(0.75, 0.85, 0.6))
			for i in 3: var a := i * TAU / 3 + 0.5; g.tube("bark", [Vector3(cos(a) * 0.42, 0, sin(a) * 0.42), Vector3(cos(a + 0.8) * 0.1, 0.3, sin(a + 0.8) * 0.1), Vector3(cos(a + 1.6) * 0.3, 0.58, sin(a + 1.6) * 0.3)], [0.045, 0.05, 0.03], 5, 2, Looks.VINE)
		"eaglestatue":
			g.box("rock", Vector3(0, 0.13, 0), Vector3(0.78, 0.26, 0.78), Vector3.ZERO, Color(0.8, 0.8, 0.85), 1.5); g.box("rock", Vector3(0, 0.33, 0), Vector3(0.6, 0.16, 0.6), Vector3.ZERO, Color(0.92, 0.92, 0.96), 1.5)
			Looks.eagle_body(g, Vector3(0, 0.46, 0), 0, true); Looks.eagle_head(g, Vector3(0, 1.27, -0.09), true); Looks.eagle_mullet(g, Vector3(0, 1.36, 0.03), 0, true)
			for s in [-1.0, 1.0]: Looks.eagle_foot(g, Vector3(s * 0.11, 0.62, 0.0), true); Looks.eagle_folded(g, s)
		"goldpot": Lucky.pot_model(g)
		"easel":
			for s in [-1.0, 1.0]: g.tube("oldplanks", [Vector3(s * 0.42, 0, 0.2), Vector3(s * 0.1, 1.72, -0.06)], [0.03, 0.024], 5, 2, Color(1.3, 0.95, 0.75))
			g.tube("oldplanks", [Vector3(0, 0, -0.5), Vector3(0, 1.62, -0.08)], [0.03, 0.022], 5, 2, Color(1.1, 0.8, 0.62)); g.box("oldplanks", Vector3(0, 0.72, 0.13), Vector3(0.98, 0.05, 0.12), Vector3.ZERO, Color(1.4, 1.0, 0.8), 2); g.box("oldplanks", Vector3(0, 1.5, 0.0), Vector3(0.36, 0.05, 0.05), Vector3.ZERO, Color(1.4, 1.0, 0.8), 2)
			g.box("cloth", Vector3(0, 1.08, 0.075), Vector3(0.92, 0.7, 0.035), Vector3(-0.15, 0, 0), Color(1.25, 1.22, 1.12)); for i in 5: g.ball("white", Vector3(-0.36 + i * 0.075, 0.76, 0.16), Vector3(0.025, 0.018, 0.025), 3, 6, 0, 1, 1, [Color(0.85, 0.2, 0.18), Color(0.95, 0.75, 0.2), Color(0.25, 0.6, 0.3), Color(0.2, 0.4, 0.85), Color(0.95, 0.95, 0.92)][i])
		"chinacat":
			var c := Color(1.0, 0.98, 0.94)
			g.ball("white", Vector3(0, 0.12, 0), Vector3(0.11, 0.13, 0.1), 5, 8, 0, 1, 1, c); g.ball("white", Vector3(0, 0.29, 0.02), Vector3(0.085, 0.078, 0.078), 5, 8, 0, 1, 1, c); g.tube("white", [Vector3(0.1, 0.03, -0.04), Vector3(0.14, 0.06, 0.05), Vector3(0.08, 0.04, 0.11)], [0.026, 0.024, 0.016], 5, 1, Color(0.4, 0.5, 0.9))
			for s in [-1.0, 1.0]: g.tube("white", [Vector3(s * 0.05, 0.34, 0.01), Vector3(s * 0.062, 0.41, 0.01)], [0.03, 0.003], 4, 1, Color(0.4, 0.5, 0.9)); g.ball("white", Vector3(s * 0.032, 0.3, 0.092), Vector3(0.012, 0.016, 0.008), 3, 5, 0, 1, 1, Color(0.15, 0.2, 0.45)); g.ball("white", Vector3(s * 0.045, 0.02, 0.09), Vector3(0.035, 0.025, 0.04), 3, 6, 0, 1, 1, c)
			g.tube("white", [Vector3(0, 0.215, 0.01), Vector3(0, 0.24, 0.012)], [0.075, 0.072], 8, 0.2, Color(0.35, 0.45, 0.9))
		"shipbell":
			for s in [-1.0, 1.0]: g.tube("oldplanks", [Vector3(s * 0.19, 0, 0), Vector3(s * 0.19, 0.47, 0)], [0.025, 0.02], 5, 1); g.box("oldplanks", Vector3(s * 0.19, 0.015, 0), Vector3(0.06, 0.03, 0.26))
			g.box("oldplanks", Vector3(0, 0.46, 0), Vector3(0.42, 0.035, 0.04)); g.tube("pale", [Vector3(0, 0.44, 0), Vector3(0, 0.38, 0), Vector3(0, 0.26, 0), Vector3(0, 0.18, 0)], [0.03, 0.08, 0.1, 0.145], 9, 0.5, Color(1.13, 0.84, 0.34)); g.ball("pale", Vector3(0, 0.17, 0), Vector3(0.03, 0.035, 0.03), 3, 6, 0, 1, 1, Color(0.67, 0.50, 0.25))
		"oldclock":
			g.box("oldplanks", Vector3(0, 0.18, 0), Vector3(0.32, 0.36, 0.18), Vector3.ZERO, Color(1.2, 0.8, 0.62), 2)
			for s in [-1.0, 1.0]: g.box("oldplanks", Vector3(s * 0.085, 0.42, 0), Vector3(0.23, 0.03, 0.21), Vector3(0, 0, s * -0.72), Color(1.35, 0.9, 0.7), 2)
			g.box("oldplanks", Vector3(0, 0.38, -0.01), Vector3(0.16, 0.1, 0.13), Vector3.ZERO, Color(1.2, 0.8, 0.62)); g.tube("white", [Vector3(0, 0.25, 0.08), Vector3(0, 0.25, 0.1)], [0.115, 0.11], 12, 0.1, Color(0.9, 0.72, 0.36)); g.ball("white", Vector3(0, 0.25, 0.09), Vector3(0.1, 0.1, 0.014), 4, 12, 0, 1, 1, Color(0.96, 0.9, 0.76))
			g.box("white", Vector3(0.012, 0.27, 0.108), Vector3(0.012, 0.06, 0.006), Vector3(0, 0, -1.0), Color(0.15, 0.1, 0.1)); g.box("white", Vector3(0.035, 0.248, 0.108), Vector3(0.075, 0.009, 0.006), Vector3.ZERO, Color(0.15, 0.1, 0.1)); g.box("pale", Vector3(0, 0.08, 0.092), Vector3(0.1, 0.08, 0.01), Vector3.ZERO, Color(1.09, 0.84, 0.38))
		"woodduck":
			g.ball("oldplanks", Vector3(0, 0.1, -0.02), Vector3(0.1, 0.095, 0.17), 5, 8, 0, 1, 1, Color(1.4, 1.0, 0.65)); g.tube("oldplanks", [Vector3(0, 0.12, -0.16), Vector3(0, 0.17, -0.22)], [0.05, 0.015], 5, 1, Color(1.2, 0.85, 0.55)); g.tube("white", [Vector3(0, 0.14, 0.1), Vector3(0, 0.22, 0.12)], [0.045, 0.04], 6, 1, Color(0.95, 0.92, 0.85)); g.ball("white", Vector3(0, 0.25, 0.13), Vector3(0.062, 0.058, 0.066), 4, 7, 0, 1, 1, Color(0.2, 0.45, 0.28)); g.box("white", Vector3(0, 0.24, 0.2), Vector3(0.05, 0.02, 0.07), Vector3.ZERO, Color(0.9, 0.62, 0.2))
			for s in [-1.0, 1.0]: g.ball("white", Vector3(s * 0.056, 0.265, 0.15), Vector3(0.01, 0.012, 0.012), 3, 5, 0, 1, 1, Color(0.08, 0.06, 0.06))
		"teapot":
			var c := Color(0.35, 0.5, 0.95)
			g.ball("white", Vector3(0, 0.12, 0), Vector3(0.13, 0.115, 0.13), 6, 9, 0, 1, 1, c); g.tube("white", [Vector3(0, 0.0, 0), Vector3(0, 0.03, 0)], [0.08, 0.09], 8, 1, c * 0.8); g.tube("white", [Vector3(0, 0.215, 0), Vector3(0, 0.245, 0)], [0.075, 0.03], 8, 1, Color(0.9, 0.93, 1.0)); g.ball("white", Vector3(0, 0.262, 0), Vector3(0.02, 0.02, 0.02), 3, 6, 0, 1, 1, c)
			g.tube("white", [Vector3(0.1, 0.1, 0), Vector3(0.17, 0.14, 0), Vector3(0.21, 0.22, 0)], [0.035, 0.024, 0.017], 6, 1, c); g.tube("white", [Vector3(-0.11, 0.18, 0), Vector3(-0.19, 0.17, 0), Vector3(-0.19, 0.09, 0), Vector3(-0.115, 0.07, 0)], [0.014, 0.015, 0.015, 0.014], 5, 1, Color(0.9, 0.93, 1.0)); g.ball("white", Vector3(0, 0.12, 0.118), Vector3(0.045, 0.04, 0.02), 3, 7, 0, 1, 1, Color(0.95, 0.96, 1.0))
		"oldboot":
			var c := Color(1.5, 1.05, 0.8)
			g.tube("bark", [Vector3(0, 0.02, -0.08), Vector3(0, 0.16, -0.085), Vector3(0.01, 0.34, -0.1)], [0.085, 0.074, 0.088], 7, 1, c); g.ball("bark", Vector3(0, 0.05, 0.05), Vector3(0.078, 0.07, 0.14), 4, 8, 0.04, 3, 1, c); g.box("bark", Vector3(0, 0.012, 0.01), Vector3(0.16, 0.025, 0.34), Vector3.ZERO, Color(0.5, 0.42, 0.42)); g.cap("bark", Vector3(0.01, 0.3, -0.1), 0.078, 7, Vector3.ZERO, Color(0.3, 0.25, 0.25))
			for i in 3: g.box("white", Vector3(0, 0.15 + i * 0.06, -0.01 - i * 0.006), Vector3(0.075, 0.012, 0.014), Vector3(0, 0, 0.12 * (i % 2 * 2 - 1)), Color(0.85, 0.78, 0.6))
		"marblehead":
			var c := Color(1.0, 1.0, 1.04)
			g.box("white", Vector3(0, 0.03, 0), Vector3(0.28, 0.06, 0.28), Vector3.ZERO, Color(0.62, 0.62, 0.68)); g.tube("white", [Vector3(0, 0.06, 0), Vector3(0, 0.12, 0), Vector3(0, 0.24, 0)], [0.125, 0.09, 0.055], 8, 1, c * 0.92); g.ball("white", Vector3(0, 0.38, 0.0), Vector3(0.105, 0.145, 0.12), 7, 10, 0, 1, 1, c); g.tube("white", [Vector3(0, 0.41, 0.115), Vector3(0, 0.35, 0.145)], [0.012, 0.024], 4, 1, c); g.box("white", Vector3(0, 0.305, 0.108), Vector3(0.05, 0.012, 0.014), Vector3.ZERO, c * 0.7)
			for s in [-1.0, 1.0]: g.ball("white", Vector3(s * 0.042, 0.4, 0.1), Vector3(0.024, 0.014, 0.014), 3, 6, 0, 1, 1, c * 0.75); g.ball("white", Vector3(s * 0.105, 0.38, 0), Vector3(0.018, 0.035, 0.028), 3, 5, 0, 1, 1, c * 0.95)
			for i in 9: var a := i * 0.72 - 2.9; g.ball("white", Vector3(cos(a) * 0.085, 0.47, sin(a) * 0.095 - 0.01), Vector3(0.042, 0.04, 0.042), 3, 5, 0, 1, 1, c * 0.88)
		"shipbottle":
			for s in [-1.0, 1.0]: g.box("oldplanks", Vector3(s * 0.12, 0.035, 0), Vector3(0.03, 0.07, 0.2), Vector3.ZERO, Color(1.2, 0.85, 0.65))
			g.tube("white", [Vector3(-0.14, 0.13, 0), Vector3(-0.02, 0.105, 0), Vector3(0.1, 0.135, 0)], [0.014, 0.04, 0.008], 6, 1, Color(0.62, 0.3, 0.2)); g.box("white", Vector3(-0.02, 0.075, 0), Vector3(0.24, 0.012, 0.1), Vector3.ZERO, Color(0.25, 0.5, 0.75))
			for x in [-0.075, 0.015]: g.tube("bark", [Vector3(x, 0.12, 0), Vector3(x, 0.25, 0)], [0.006, 0.005], 4); g.box("white", Vector3(x + 0.022, 0.21, 0), Vector3(0.012, 0.055, 0.085), Vector3(0, 0.5, 0), Color(1.0, 0.97, 0.88)); g.box("white", Vector3(x + 0.02, 0.16, 0), Vector3(0.012, 0.035, 0.1), Vector3(0, 0.5, 0), Color(1.0, 0.97, 0.88))
			for q in [[-0.2, 0.108], [0.1, 0.108], [0.17, 0.047]]: g.tube("white", [Vector3(q[0], 0.17, 0), Vector3(q[0] + 0.008, 0.17, 0)], [q[1], q[1]], 9, 0.1, Color(0.7, 0.92, 0.9))
			g.tube("jarglass", [Vector3(-0.23, 0.17, 0), Vector3(-0.2, 0.17, 0), Vector3(0.1, 0.17, 0), Vector3(0.17, 0.17, 0), Vector3(0.25, 0.17, 0)], [0.05, 0.105, 0.105, 0.045, 0.04], 9, 1); g.tube("oldplanks", [Vector3(0.24, 0.17, 0), Vector3(0.28, 0.17, 0)], [0.034, 0.038], 7, 0.2, Color(1.4, 1.1, 0.8))

# ---------- what grows in a garden bed ----------
static func vine(g: Geo, o: Vector3, f: float, h: float, col: Color, ripe: bool) -> void:
	var p := []
	for i in 5: p.append(o + Vector3(cos(i * 1.6) * 0.05, h * f * i / 4.0, sin(i * 1.6) * 0.05))
	g.tube("bark", [o, o + Vector3(0, h * maxf(f, 0.4), 0)], [0.014, 0.01], 4, 1); g.tube("moss", p, [0.022, 0.02, 0.018, 0.014, 0.006], 4, 1)
	for i in int(2 + f * 6): var a := i * 2.4; var q := o + Vector3(0, h * f * (i + 0.6) / 8.6, 0); Looks.tuft(g, "leaf_oak", q, Vector3(-sin(a), 0, cos(a)) * 0.07, q + Vector3(cos(a), 0.35, sin(a)) * 0.17, Color(1.1, 1.2, 0.9))
	if ripe:
		for i in 5: var a := i * 2.0 + 1.0; var q := o + Vector3(cos(a) * 0.09, h * (0.35 + 0.13 * i), sin(a) * 0.09); g.tube("beanskin", [q, q - Vector3(0, 0.1, 0) + Vector3(cos(a), 0, sin(a)) * 0.02, q - Vector3(0, 0.2, 0)], [0.012, 0.028, 0.006], 5, 1, col * 1.3)
static func crop(g: Geo, k: String, f: float) -> void: # f: 0 just planted, 1 ripe
	var c: Color = CROPS[k][1]
	var ripe := f >= 1.0
	for i in 8:
		var o := Vector3(-0.63 + (i % 4) * 0.42 + 0.05 * sin(i * 3.1), 0.2, -0.26 + (i / 4) * 0.52 + 0.04 * cos(i * 2.3))
		var s := lerpf(0.22, 1.0, f) * (0.88 + 0.12 * sin(i * 5.0))
		if f < 0.12: g.ball("dirt", o, Vector3(0.07, 0.035, 0.07), 3, 6, 0.1, i, 1, Color(0.8, 0.7, 0.6)); g.tube("moss", [o, o + Vector3(0.01, 0.08, 0)], [0.01, 0.004], 3); continue
		match CROPS[k][0]:
			"bush":
				g.ball("moss", o + Vector3(0, 0.15 * s, 0), Vector3(0.15, 0.15, 0.15) * s, 4, 7, 0.12, i, 1, Color(0.85, 1.0, 0.75)); Looks.leaves(g, "leaf_oak", o + Vector3(0, 0.18 * s, 0), 0.17 * s, 4, i)
				if ripe:
					for j in 6: var a := j * 2.4 + i; g.ball("white", o + Vector3(cos(a) * 0.15, 0.1 + 0.04 * j, sin(a) * 0.15), Vector3.ONE * 0.032, 3, 6, 0, 1, 1, c)
			"cap":
				for j in 1 + int(ripe): var q := o + Vector3(j * 0.12, 0, j * 0.08); var z := s * (1.0 - j * 0.4); g.tube("pale", [q, q + Vector3(0, 0.2 * z, 0)], [0.035 * z, 0.026 * z], 5); g.ball("white" if k != "glowcap" else "white*glow", q + Vector3(0, 0.21 * z, 0), Vector3(0.1, 0.07, 0.1) * z, 4, 8, 0, 1, 1, c)
			"vine": vine(g, o, f, 0.8, c, ripe)
			"bell":
				g.tube("leaf_oak", [o, o + Vector3(0.02, 0.36 * s, 0), o + Vector3(0.08, 0.42 * s, 0)], [0.014, 0.012, 0.008], 3); Looks.tuft(g, "leaf_oak", o, Vector3(0.05, 0, 0.02), o + Vector3(-0.12, 0.2 * s, 0.05))
				if f > 0.6: g.tube("white" if not ripe else "white*glow", [o + Vector3(0.08, 0.43 * s, 0), o + Vector3(0.1, 0.38 * s, 0), o + Vector3(0.11, 0.3 * s, 0)], [0.012, 0.045, 0.065], 6, 1, c)
			"reed":
				for j in 5: var a := j * 1.3 + i; Looks.tuft(g, "reed", o + Vector3(cos(a), 0, sin(a)) * 0.05, Vector3(-sin(a), 0, cos(a)) * 0.025, o + Vector3(cos(a) * 0.12, 0.62 * s, sin(a) * 0.12), Color(1.1, 1.1, 0.8) if not ripe else c * 1.3)
