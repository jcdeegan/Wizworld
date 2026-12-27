class_name Looks
# What the beasts of the other lands look like. JC invented every one of them. Shapes are made once and shared, however many are about.
static var made := {}

static func piece(b: Beast, key: String, make: Callable, opts := {}, on: Node3D = null, at := Vector3.ZERO) -> Node3D:
	var id := "%s%d %s%s" % [b.kind, b.v, key, opts]
	if not made.has(id):
		var g := Geo.new()
		make.call(g); made[id] = g.mesh(opts)
	var n := Node3D.new()
	n.position = at; (on if on else b.body).add_child(n); Kit.show_mesh(made[id], n)
	return n
static func limb(b: Beast, key: String, make: Callable, at: Vector3, opts := {}, on: Node3D = null) -> Node3D:
	var n := piece(b, key, make, opts, on, at)
	b.limbs.append(n); return n
static func eye(g: Geo, at: Vector3, r: float, col := Color(0.05, 0.04, 0.06), shine := true) -> void:
	g.ball("white", at, Vector3(r, r * 1.1, r * 0.8), 4, 7, 0, 1, 1, col)
	if shine: g.ball("white", at + Vector3(-r * 0.25, r * 0.4, -r * 0.72), Vector3.ONE * r * 0.3, 2, 4)
static func tuft(g: Geo, m: String, at: Vector3, wide: Vector3, to: Vector3, col := Color.WHITE) -> void: # one lock of hair or fur
	g.tri(m, at - wide, at + wide, to, Vector2(0, 0), Vector2(0.5, 0), Vector2(0.25, 1), at - (to - at).cross(wide), col)
static func fin(g: Geo, a: Vector3, b_: Vector3, c: Vector3, col: Color, m := "scales") -> void:
	g.tri(m, a, b_, c, Vector2.ZERO, Vector2(1, 0), Vector2(0.5, 1), a + Vector3(9, 0, 0), col)
static func leaves(g: Geo, m: String, at: Vector3, r: float, n: int, sd: int, col := Color.WHITE) -> void: # a clump of foliage
	var q := RandomNumberGenerator.new()
	q.seed = sd
	for i in n:
		var a := q.randf() * TAU
		var u := Vector3(cos(a), q.randf_range(-0.3, 0.5), sin(a)) * r
		var w := Vector3(-sin(a), q.randf_range(0.2, 1.0), cos(a)) * r
		g.quad(m, at - u - w * 0.5, at + u - w * 0.5, at + u + w * 0.5, at - u + w * 0.5, at - Vector3(0, 5, 0), Vector2.ONE, col * q.randf_range(0.8, 1.1))

static func dress(b: Beast) -> void:
	match b.kind:
		"crab": crab(b)
		"elk": elk(b)
		"lion": lion(b)
		"gnome": gnome(b)
		"goblin": goblin(b)
		"troll": troll(b)
		"shroomie": shroomie(b)
		"porcubean": porcubean(b)
		"yeti": yeti(b)
		"angler": angler(b)
		"wiztrap": wiztrap(b)
		"snake": snake(b)
		"shark": shark(b)
		"squid": squid(b)
		"seahorse": seahorse(b)
		"blobfish": blobfish(b)
		_: fish(b)

# ---------- on land ----------
static func crab(b: Beast) -> void:
	var skin: Color = [Color(0.95, 0.42, 0.24), Color(0.85, 0.32, 0.36), Color(0.96, 0.62, 0.3)][b.v % 3]
	var sh: Color = [Color(1.0, 0.9, 0.76), Color(0.9, 0.72, 0.78), Color(0.72, 0.84, 0.86)][b.v % 3]
	b.head.position = Vector3(0, 0.13, -0.06) # everything soft hangs off the head node, so it can duck into the shell
	piece(b, "shell", func(g: Geo) -> void: # a spiral, fat at the door and small at the tip
		var pts := []
		var rs := []
		for i in 15:
			var a := i * 0.78
			var f := 1.0 - i / 15.0
			pts.append(Vector3(sin(a) * 0.115 * f + i * 0.011, 0.2 + cos(a) * 0.1 * f + i * 0.006, -0.03 + i * 0.024)); rs.append(0.165 * f + 0.012)
		g.tube("sand", pts, rs, 8, 5, sh)
		for i in 5: g.tube("sand", [pts[i * 2 + 1] + Vector3(0, rs[i * 2 + 1] * 0.8, 0), pts[i * 2 + 1] + Vector3(0.02, rs[i * 2 + 1] + 0.06, 0.02)], [0.028, 0.002], 4, 1, sh * 0.8))
	piece(b, "face", func(g: Geo) -> void:
		g.ball("skin", Vector3(0, 0, 0), Vector3(0.1, 0.07, 0.09), 4, 7, 0.03, 2, 1, skin)
		for s in [-1.0, 1.0]:
			g.tube("skin", [Vector3(s * 0.035, 0.04, -0.05), Vector3(s * 0.05, 0.14, -0.09)], [0.013, 0.01], 4, 1, skin * 1.1); eye(g, Vector3(s * 0.05, 0.155, -0.095), 0.026)
			g.tube("skin", [Vector3(s * 0.02, 0.0, -0.08), Vector3(s * 0.09, 0.05, -0.2), Vector3(s * 0.15, 0.03, -0.3)], [0.006, 0.004, 0.001], 3, 1, skin * 0.8), {}, b.head)
	for i in 6:
		var s := -1.0 if i % 2 else 1.0
		var z := (i / 2) * 0.055
		limb(b, "leg%d" % i, func(g: Geo) -> void: g.tube("skin", [Vector3.ZERO, Vector3(s * 0.12, 0.05, -0.02), Vector3(s * 0.2, -0.12, -0.03 + z * 0.6)], [0.022, 0.018, 0.004], 4, 1, skin * 0.92), Vector3(s * 0.06, -0.01, -0.03 + z), {}, b.head)
	for s in [-1.0, 1.0]:
		var big := 1.35 if s > 0 else 0.9 # one claw is always bigger
		limb(b, "claw%d" % int(s), func(g: Geo) -> void:
			g.tube("skin", [Vector3.ZERO, Vector3(s * 0.07, 0.0, -0.08)], [0.024, 0.028], 5, 1, skin)
			g.ball("skin", Vector3(s * 0.075, 0.01, -0.13), Vector3(0.045, 0.036, 0.062) * big, 4, 6, 0, 1, 1, skin * 1.08)
			for k in [-1.0, 1.0]: g.tube("skin", [Vector3(s * 0.075 + k * 0.022 * big, 0.01, -0.15), Vector3(s * 0.075 + k * 0.034 * big, 0.012, -0.15 - 0.055 * big), Vector3(s * 0.075 + k * 0.006, 0.012, -0.15 - 0.1 * big)], [0.022 * big, 0.018 * big, 0.002], 4, 1, skin * 1.15), Vector3(s * 0.07, 0.0, -0.05), {}, b.head)

static func elk(b: Beast) -> void: # a living tree that walks
	piece(b, "trunk", func(g: Geo) -> void:
		g.tube("bark", [Vector3(0, 1.5, 0.98), Vector3(0, 1.52, 0.62), Vector3(0, 1.42, 0.1), Vector3(0, 1.5, -0.45), Vector3(0, 1.62, -0.74)], [0.17, 0.33, 0.35, 0.4, 0.27], 9, 3)
		g.tube("bark", [Vector3(0.02, 1.62, -0.62), Vector3(0, 1.98, -0.92), Vector3(0, 2.2, -1.06)], [0.27, 0.19, 0.15], 8, 2)
		for s in [-1.0, 1.0]:
			g.ball("bark", Vector3(s * 0.24, 1.42, 0.62), Vector3(0.18, 0.32, 0.26), 5, 7, 0.06, 3); g.ball("bark", Vector3(s * 0.24, 1.4, -0.46), Vector3(0.19, 0.34, 0.24), 5, 7, 0.06, 5)
			for k in 3: g.tube("bark", [Vector3(s * 0.3, 1.36 + k * 0.1, 0.5 - k * 0.1), Vector3(s * 0.37, 1.34 + k * 0.11, 0.05), Vector3(s * 0.36, 1.44 + k * 0.06, -0.35)], [0.035, 0.045, 0.02], 4, 2, Color(0.72, 0.7, 0.68)) # roots for ribs
		for i in 7: # moss down the back, thickest where you would sit
			var z := -0.62 + i * 0.22
			g.ball("moss", Vector3(0, 1.8 + 0.05 * sin(i * 1.7) - (0.1 if i in [2, 3, 4] else 0.0), z), Vector3(0.24 + 0.03 * (i % 2), 0.11, 0.17), 4, 8, 0.1, i + 2, 1.5, Color(1.5, 1.6, 1.25))
			for s in [-1.0, 1.0]: tuft(g, "moss", Vector3(s * 0.24, 1.72, z), Vector3(0, 0, 0.1), Vector3(s * 0.36, 1.46 - 0.08 * (i % 3), z + 0.03), Color(1.25, 1.35, 1.05))
		for i in 3: tuft(g, "moss", Vector3(0, 1.8 + i * 0.13, -1.02 - i * 0.05), Vector3(0.1, 0, 0), Vector3(0, 1.5 + i * 0.13, -1.2 - i * 0.04))
		g.tube("bark", [Vector3(0, 1.58, 0.94), Vector3(0, 1.72, 1.14)], [0.05, 0.02], 4); leaves(g, "leaf_oak*sway", Vector3(0, 1.74, 1.2), 0.17, 4, 4)
		g.tube("skin", [Vector3(0.1, 1.76, 0.42), Vector3(0.12, 1.9, 0.44)], [0.018, 0.015], 4, 1, Color(0.9, 0.84, 0.72)); g.ball("skin", Vector3(0.12, 1.91, 0.44), Vector3(0.06, 0.035, 0.06), 3, 6, 0, 1, 1, Color(0.8, 0.36, 0.24))) # and a toadstool it has not noticed
	b.head.position = Vector3(0, 2.22, -1.08)
	piece(b, "head", func(g: Geo) -> void:
		g.tube("bark", [Vector3(0, 0.02, 0.1), Vector3(0, 0.05, -0.12), Vector3(0, -0.06, -0.38), Vector3(0, -0.1, -0.56)], [0.13, 0.17, 0.115, 0.09], 7, 1.6, Color(1.1, 1.08, 1.0)); g.ball("bark", Vector3(0, -0.1, -0.57), Vector3(0.095, 0.085, 0.05), 4, 6, 0, 1, 1, Color(0.45, 0.4, 0.4))
		tuft(g, "moss", Vector3(0, -0.16, -0.36), Vector3(0.07, 0, 0), Vector3(0, -0.46, -0.3)); tuft(g, "moss", Vector3(0.03, -0.14, -0.26), Vector3(0.07, 0, 0), Vector3(0.02, -0.4, -0.2), Color(0.85, 0.85, 0.8))
		for s in [-1.0, 1.0]:
			g.ball("bark", Vector3(s * 0.15, 0.06, -0.16), Vector3(0.035, 0.06, 0.07), 4, 6, 0, 1, 1, Color(0.4, 0.35, 0.34))
			g.quad("leaf_oak", Vector3(s * 0.13, 0.12, 0.0), Vector3(s * 0.4, 0.26, 0.02), Vector3(s * 0.46, 0.12, 0.05), Vector3(s * 0.15, 0.02, 0.03), Vector3(0, 0, 9)); g.tube("bark", [Vector3(s * 0.12, 0.08, 0.0), Vector3(s * 0.42, 0.17, 0.04)], [0.03, 0.006], 4)
			g.ball("bark", Vector3(s * 0.045, -0.08, -0.61), Vector3(0.018, 0.024, 0.02), 3, 5, 0, 1, 1, Color(0.2, 0.16, 0.16))
			# antlers are branches, and still in leaf
			var a := [Vector3(s * 0.08, 0.16, -0.04), Vector3(s * 0.28, 0.42, 0.08), Vector3(s * 0.52, 0.72, 0.2), Vector3(s * 0.56, 1.1, 0.16), Vector3(s * 0.44, 1.42, 0.02)]
			g.tube("bark", a, [0.06, 0.05, 0.042, 0.03, 0.008], 5, 4, Color(1.15, 1.08, 0.98))
			for q in [[1, Vector3(s * 0.2, 0.62, -0.32)], [2, Vector3(s * 0.86, 0.86, 0.34)], [2, Vector3(s * 0.44, 0.96, -0.28)], [3, Vector3(s * 0.9, 1.34, 0.26)]]:
				g.tube("bark", [a[q[0]], a[q[0]].lerp(q[1], 0.55) + Vector3(0, -0.03, 0), q[1]], [0.036, 0.024, 0.005], 4, 2, Color(1.1, 1.05, 0.95)); leaves(g, "leaf_oak*sway", q[1], 0.15, 3, int(q[1].y * 100))
			leaves(g, "leaf_oak*sway", a[4], 0.18, 4, 9), {}, b.head)
	piece(b, "eyes", func(g: Geo) -> void:
		for s in [-1.0, 1.0]: g.ball("white", Vector3(s * 0.168, 0.065, -0.17), Vector3(0.018, 0.028, 0.03), 3, 6), {"glow": 0.8, "tint": Color(1.0, 0.82, 0.4)}, b.head)
	for i in 4:
		var s := -1.0 if i % 2 else 1.0
		var back := i > 1
		limb(b, "leg%d" % i, func(g: Geo) -> void:
			var k := 0.09 if back else -0.02
			g.tube("bark", [Vector3(0, 0.1, 0), Vector3(s * 0.02, -0.45, -0.07 if back else 0.02), Vector3(0, -0.7, k), Vector3(0, -1.2, 0.0)], [0.15, 0.1, 0.085, 0.065], 6, 3)
			for r in 5: # it stands on its roots
				var a := TAU * r / 5 + 0.3
				g.tube("bark", [Vector3(0, -1.14, 0), Vector3(cos(a) * 0.1, -1.24, sin(a) * 0.1), Vector3(cos(a) * 0.19, -1.29, sin(a) * 0.19)], [0.05, 0.035, 0.006], 4, 1, Color(0.8, 0.78, 0.76))
			tuft(g, "moss", Vector3(0, -0.62, -0.08), Vector3(0.08, 0, 0), Vector3(0.02, -0.9, -0.12)), Vector3(s * 0.24, 1.29, 0.62 if back else -0.46))

static func lion(b: Beast) -> void:
	var c := Color(0.2, 0.2, 0.27)
	var d := Color(0.1, 0.1, 0.15)
	piece(b, "body", func(g: Geo) -> void:
		g.tube("whitefur", [Vector3(0, 0.92, 0.86), Vector3(0, 0.94, 0.6), Vector3(0, 0.86, 0.1), Vector3(0, 0.9, -0.42), Vector3(0, 0.96, -0.66)], [0.12, 0.24, 0.225, 0.29, 0.24], 9, 3, c)
		for s in [-1.0, 1.0]: g.ball("whitefur", Vector3(s * 0.14, 0.84, 0.58), Vector3(0.15, 0.27, 0.24), 5, 7, 0.02, 4, 2, c); g.ball("whitefur", Vector3(s * 0.16, 0.84, -0.44), Vector3(0.14, 0.28, 0.2), 5, 7, 0.02, 4, 2, c)
		for i in 9: tuft(g, "whitefur", Vector3(0, 1.12, -0.5 + i * 0.12), Vector3(0.05, 0, 0), Vector3(0, 1.2 - i * 0.012, -0.38 + i * 0.12), d)
		for i in 9: tuft(g, "whitefur", Vector3((i % 3 - 1) * 0.12, 0.68, -0.5 + i * 0.1), Vector3(0.07, 0, 0.03), Vector3((i % 3 - 1) * 0.12, 0.48, -0.46 + i * 0.1), d))
	b.head.position = Vector3(0, 1.06, -0.78)
	piece(b, "head", func(g: Geo) -> void:
		g.ball("whitefur", Vector3(0, 0.06, -0.06), Vector3(0.18, 0.18, 0.2), 6, 8, 0.02, 3, 1.5, c)
		g.tube("whitefur", [Vector3(0, 0.0, -0.18), Vector3(0, -0.025, -0.35)], [0.115, 0.08], 7, 0.6, c * 1.18); g.ball("whitefur", Vector3(0, -0.02, -0.35), Vector3(0.082, 0.07, 0.035), 4, 7, 0, 1, 1, c * 1.25); g.tri("skin", Vector3(-0.045, 0.02, -0.372), Vector3(0.045, 0.02, -0.372), Vector3(0, -0.03, -0.39), Vector2.ZERO, Vector2(1, 0), Vector2(0, 1), Vector3.ZERO, Color(0.1, 0.07, 0.09))
		for s in [-1.0, 1.0]:
			g.ball("whitefur", Vector3(s * 0.15, 0.24, 0.0), Vector3(0.06, 0.07, 0.03), 4, 6, 0, 1, 1, c * 1.2); g.tube("whitefur", [Vector3(s * 0.03, 0.1, -0.24), Vector3(s * 0.11, 0.14, -0.2)], [0.02, 0.026], 4, 1, d)
			g.tube("teeth", [Vector3(s * 0.045, -0.07, -0.35), Vector3(s * 0.045, -0.13, -0.355)], [0.013, 0.002], 4, 1, Color(1.1, 1.1, 1.2))
			for k in 3: g.tube("white", [Vector3(s * 0.06, -0.02 - k * 0.012, -0.36), Vector3(s * 0.2, 0.01 - k * 0.03, -0.33)], [0.003, 0.001], 3, 1, Color(0.5, 0.5, 0.6))
		for ring in 3: # the mane, three rows deep
			for i in 15:
				var a := TAU * (i + ring * 0.5) / 15
				var o := Vector3(cos(a) * (0.16 + ring * 0.035), 0.05 + sin(a) * (0.17 + ring * 0.035), -0.03 + ring * 0.1)
				var out := Vector3(cos(a), sin(a) - 0.25, 0.75).normalized()
				tuft(g, "whitefur", o, Vector3(-sin(a), cos(a), 0) * 0.075, o + out * (0.3 + 0.06 * ((i * 7 + ring) % 3) + (0.12 if sin(a) < -0.3 else 0.0)), d * (1.0 + 0.35 * ((i + ring) % 2))), {}, b.head)
	piece(b, "eyes", func(g: Geo) -> void:
		for s in [-1.0, 1.0]: g.ball("white", Vector3(s * 0.078, 0.08, -0.225), Vector3(0.026, 0.017, 0.02), 3, 6), {"glow": 1.0, "tint": Color(1.0, 0.8, 0.2)}, b.head)
	for i in 4:
		var s := -1.0 if i % 2 else 1.0
		var back := i > 1
		limb(b, "leg%d" % i, func(g: Geo) -> void:
			g.tube("whitefur", [Vector3(0, 0.1, 0), Vector3(0, -0.3, -0.08 if back else 0.03), Vector3(0, -0.5, 0.08 if back else 0.0), Vector3(0, -0.72, 0.0)], [0.13, 0.095, 0.065, 0.06], 6, 2, c); g.ball("whitefur", Vector3(0, -0.73, -0.06), Vector3(0.082, 0.055, 0.12), 4, 7, 0, 1, 1, c * 1.1)
			for k in 3: g.tube("teeth", [Vector3((k - 1) * 0.045, -0.74, -0.16), Vector3((k - 1) * 0.048, -0.765, -0.21)], [0.011, 0.001], 3), Vector3(s * 0.15, 0.78, 0.6 if back else -0.46))
	limb(b, "tail", func(g: Geo) -> void:
		g.tube("whitefur", [Vector3.ZERO, Vector3(0, -0.12, 0.3), Vector3(0, -0.36, 0.5), Vector3(0, -0.3, 0.74)], [0.045, 0.035, 0.028, 0.022], 5, 3, c)
		for i in 5: tuft(g, "whitefur", Vector3(0, -0.3, 0.7), Vector3(cos(i * 1.26), sin(i * 1.26), 0) * 0.05, Vector3(cos(i * 1.26 + 1) * 0.05, -0.26 + sin(i * 1.26 + 1) * 0.05, 0.98), d), Vector3(0, 0.98, 0.9))

static func gnome(b: Beast) -> void: # stone, two legs, round hands that float, and moss that has been growing a long time
	var c: Color = [Color(1.0, 1.0, 1.0), Color(1.12, 1.02, 0.9), Color(0.86, 0.92, 1.05)][b.v % 3]
	piece(b, "body", func(g: Geo) -> void:
		g.ball("rock", Vector3(0, 0.33, 0), Vector3(0.21, 0.2, 0.18), 5, 8, 0.05, 3 + b.v, 1.2, c)
		for i in 7: g.ball("moss", Vector3(cos(i * 0.9 + b.v) * 0.17, 0.36 + 0.05 * (i % 3), sin(i * 0.9 + b.v) * 0.14), Vector3(0.07, 0.045, 0.06), 3, 6, 0.1, i, 1)
		for i in 4: tuft(g, "moss", Vector3(-0.12 + i * 0.08, 0.42, 0.13), Vector3(0.05, 0, 0), Vector3(-0.14 + i * 0.09, 0.2, 0.2)))
	b.head.position = Vector3(0, 0.5, 0)
	piece(b, "head", func(g: Geo) -> void:
		g.ball("rock", Vector3(0, 0.1, 0), Vector3(0.21, 0.18, 0.185), 6, 9, 0.015, 8 + b.v, 0.5, c * 1.55)
		var lean := 0.1 if b.v % 2 else -0.08
		g.tube("rock", [Vector3(0, 0.18, 0.01), Vector3(0, 0.22, 0.01), Vector3(lean * 0.3, 0.36, 0.03), Vector3(lean, 0.5, 0.08), Vector3(lean * 1.9, 0.57, 0.13)], [0.225, 0.205, 0.13, 0.06, 0.012], 8, 1.6, c * Color(0.72, 0.74, 0.8)) # a hat, also stone
		for i in 9: g.ball("moss", Vector3(cos(i * 0.7) * 0.2, 0.2 + 0.015 * (i % 2), sin(i * 0.7) * 0.2), Vector3(0.065, 0.034, 0.055), 3, 6, 0.1, i + 4, 1)
		for i in 3: tuft(g, "moss", Vector3(0.14 - i * 0.05, 0.3, 0.08 - i * 0.09), Vector3(0.05, 0, 0.03), Vector3(0.19 - i * 0.05, 0.16, 0.1 - i * 0.1))
		g.ball("rock", Vector3(0, 0.075, -0.19), Vector3(0.05, 0.042, 0.045), 4, 7, 0, 1, 0.3, c * Color(1.9, 1.6, 1.5))
		g.tube("white", [Vector3(-0.075, 0.03, -0.172), Vector3(-0.03, 0.0, -0.184), Vector3(0.03, 0.0, -0.184), Vector3(0.075, 0.03, -0.172)], [0.006, 0.014, 0.014, 0.006], 4, 1, Color(0.1, 0.07, 0.1))
		for s in [-1.0, 1.0]: eye(g, Vector3(s * 0.08, 0.12, -0.17), 0.036); g.ball("skin", Vector3(s * 0.135, 0.06, -0.15), Vector3(0.032, 0.022, 0.012), 3, 5, 0, 1, 1, Color(0.95, 0.6, 0.55))
		g.ball("moss", Vector3(0, -0.075, -0.13), Vector3(0.09, 0.045, 0.06), 3, 6, 0.1, 9, 1, Color(1.5, 1.6, 1.3)), {}, b.head) # a beard, sort of
	for s in [-1.0, 1.0]: limb(b, "hand", func(g: Geo) -> void: g.ball("rock", Vector3.ZERO, Vector3(0.07, 0.07, 0.07), 5, 8, 0.03, 6, 0.8, c * 1.15), Vector3(s * 0.32, 0.34, -0.04))
	for s in [-1.0, 1.0]: limb(b, "leg", func(g: Geo) -> void: g.tube("rock", [Vector3(0, 0.04, 0), Vector3(0, -0.12, 0)], [0.06, 0.052], 6, 0.4, c * 0.9); g.ball("rock", Vector3(0, -0.145, -0.03), Vector3(0.07, 0.04, 0.1), 3, 7, 0, 1, 0.8, c), Vector3(s * 0.09, 0.185, 0))

static func goblin(b: Beast) -> void: # JC: scaly, and a pale dark sick sort of green
	var c: Color = [Color(1.5, 1.42, 1.3), Color(1.25, 1.3, 1.25), Color(1.7, 1.5, 1.25)][b.v % 3] # paler than the grass, or you never see it
	var m := "goblin"
	piece(b, "body", func(g: Geo) -> void:
		g.tube(m, [Vector3(0, 0.3, 0.03), Vector3(0, 0.4, 0.02), Vector3(0, 0.56, 0.04), Vector3(0, 0.7, 0.02), Vector3(0, 0.79, -0.05)], [0.1, 0.15, 0.17, 0.15, 0.08], 9, 1.6, c); g.ball(m, Vector3(0, 0.45, -0.07), Vector3(0.135, 0.135, 0.12), 5, 8, 0.02, 2, 1.2, c * Color(1.35, 1.25, 1.1)) # a pot belly
		for i in 6: g.tube(m, [Vector3(0, 0.42 + i * 0.066, 0.17 + 0.03 * sin(i * 0.7)), Vector3(0, 0.45 + i * 0.066, 0.25 + 0.03 * sin(i * 0.7))], [0.03, 0.002], 4, 1, c * 0.62) # down its back
		for i in 9: var a := TAU * i / 9; tuft(g, "cloth", Vector3(cos(a) * 0.145, 0.39, 0.01 + sin(a) * 0.14), Vector3(-sin(a), 0, cos(a)) * 0.06, Vector3(cos(a) * 0.17, 0.2 + 0.04 * (i % 3), 0.01 + sin(a) * 0.17), Color(0.4, 0.28, 0.2) * (1.0 + 0.25 * (i % 2)))
		g.tube("bark", [Vector3(-0.13, 0.4, -0.08), Vector3(0, 0.39, -0.17), Vector3(0.13, 0.4, -0.08)], [0.016, 0.016, 0.016], 4)
		g.ball("cloth", Vector3(0.02, 0.62, 0.29), Vector3(0.16, 0.19, 0.13), 5, 8, 0.08, 3 + b.v, 1, Color(0.52, 0.4, 0.27)); g.tube("cloth", [Vector3(0.02, 0.78, 0.27), Vector3(0.03, 0.88, 0.26)], [0.05, 0.075], 6, 1, Color(0.46, 0.35, 0.24)); g.quad("cloth", Vector3(-0.05, 0.6, 0.417), Vector3(0.05, 0.61, 0.417), Vector3(0.06, 0.7, 0.405), Vector3(-0.04, 0.7, 0.405), Vector3(0, 0.6, 0), Vector2.ONE, Color(0.55, 0.24, 0.2)) # the sack, patched
		g.tube("reed", [Vector3(0.03, 0.8, 0.26), Vector3(0.12, 0.78, 0.0), Vector3(0.1, 0.6, -0.12), Vector3(-0.09, 0.46, -0.13)], [0.014, 0.014, 0.014, 0.014], 4, 1, Color(0.7, 0.6, 0.4)))
	b.head.position = Vector3(0, 0.83, -0.1)
	piece(b, "head", func(g: Geo) -> void:
		g.ball(m, Vector3(0, 0.07, 0), Vector3(0.2, 0.155, 0.165), 6, 10, 0.02, 4, 1.4, c); g.ball(m, Vector3(0, -0.02, -0.06), Vector3(0.14, 0.09, 0.12), 5, 8, 0.02, 5, 1.0, c * 1.08) # a wide head and a jaw
		g.tube(m, [Vector3(-0.15, 0.13, -0.11), Vector3(0, 0.1, -0.19), Vector3(0.15, 0.13, -0.11)], [0.028, 0.036, 0.028], 5, 1, c * 0.8) # brow
		g.tube(m, [Vector3(0, 0.08, -0.14), Vector3(0, 0.045, -0.24), Vector3(0.01, -0.02, -0.32), Vector3(0.012, -0.07, -0.325)], [0.045, 0.036, 0.03, 0.008], 6, 1, c * Color(1.2, 1.0, 0.95)); g.ball(m, Vector3(-0.02, -0.0, -0.3), Vector3(0.02, 0.018, 0.018), 3, 5, 0, 1, 1, c * 0.7) # a nose, with a wart
		g.tube("white", [Vector3(-0.12, 0.0, -0.13), Vector3(-0.05, -0.045, -0.18), Vector3(0.05, -0.045, -0.18), Vector3(0.12, 0.0, -0.13)], [0.006, 0.014, 0.014, 0.006], 4, 1, Color(0.08, 0.05, 0.05))
		for i in 5: g.tube("teeth", [Vector3(-0.08 + i * 0.04, -0.045 - 0.012 * (2 - absi(i - 2)) * 0.5, -0.178), Vector3(-0.082 + i * 0.041, 0.0 + 0.012 * (i % 2), -0.196)], [0.012, 0.002], 4, 1, Color(0.95, 0.88, 0.55))
		for s in [-1.0, 1.0]:
			g.ball("white", Vector3(s * 0.082, 0.09, -0.142), Vector3(0.042, 0.034, 0.026), 4, 7, 0, 1, 1, Color(1.25, 1.05, 0.3)); g.ball("white", Vector3(s * 0.08, 0.09, -0.165), Vector3(0.008, 0.028, 0.01), 3, 5, 0, 1, 1, Color(0.04, 0.03, 0.03))
			var tip := Vector3(s * 0.47, 0.17, 0.09)
			for k in 2: # ears as long as the head is wide, notched
				var z := 0.012 * (1 if k else -1)
				g.tri(m, Vector3(s * 0.16, 0.14, z), Vector3(s * 0.17, 0.0, z), Vector3(s * 0.33, 0.045, 0.05 + z), Vector2(0, 0), Vector2(0, 0.4), Vector2(0.5, 0.3), Vector3(s * 0.2, 0.08, -z * 90), c * (1.0 if k else Color(1.35, 0.95, 0.85))); g.tri(m, Vector3(s * 0.16, 0.14, z), Vector3(s * 0.31, 0.075, 0.05 + z), tip, Vector2(0, 0), Vector2(0.5, 0.3), Vector2(1, 0), Vector3(s * 0.2, 0.08, -z * 90), c * (0.95 if k else Color(1.3, 0.92, 0.82)))
			for i in 2: g.tube(m, [Vector3(s * 0.08 * (i + 0.4), 0.2, 0.0), Vector3(s * 0.1 * (i + 0.4), 0.27, 0.05)], [0.02, 0.002], 4, 1, c * 0.62), {}, b.head)
	for s in [-1.0, 1.0]: limb(b, "arm%d" % s, func(g: Geo) -> void:
		g.tube(m, [Vector3(0, 0.03, 0), Vector3(s * 0.05, -0.2, 0.03), Vector3(s * 0.03, -0.42, -0.06)], [0.05, 0.036, 0.03], 6, 1.2, c * 0.95); g.ball(m, Vector3(s * 0.03, -0.46, -0.07), Vector3(0.042, 0.05, 0.042), 4, 7, 0, 1, 1, c)
		for i in 3: g.tube(m, [Vector3(s * 0.03 + (i - 1) * 0.026, -0.49, -0.08), Vector3(s * 0.03 + (i - 1) * 0.036, -0.56, -0.1)], [0.013, 0.011], 4, 1, c); g.tube("teeth", [Vector3(s * 0.03 + (i - 1) * 0.036, -0.555, -0.1), Vector3(s * 0.03 + (i - 1) * 0.036, -0.605, -0.13)], [0.011, 0.001], 4, 1, Color(0.4, 0.36, 0.28)), Vector3(s * 0.165, 0.71, 0.0))
	for s in [-1.0, 1.0]: limb(b, "leg%d" % s, func(g: Geo) -> void:
		g.tube(m, [Vector3(0, 0.05, 0), Vector3(s * 0.03, -0.12, -0.05), Vector3(s * 0.01, -0.29, 0.02)], [0.062, 0.045, 0.03], 6, 1, c * 0.92); g.ball(m, Vector3(s * 0.01, -0.315, -0.05), Vector3(0.048, 0.026, 0.1), 3, 7, 0, 1, 1, c)
		for i in 3: g.tube("teeth", [Vector3(s * 0.01 + (i - 1) * 0.03, -0.32, -0.13), Vector3(s * 0.01 + (i - 1) * 0.034, -0.335, -0.18)], [0.013, 0.001], 4, 1, Color(0.4, 0.36, 0.28)), Vector3(s * 0.09, 0.335, 0.02))

static func troll(b: Beast) -> void:
	var c := Color(0.62, 0.72, 0.52) if b.v % 2 else Color(0.6, 0.66, 0.62)
	piece(b, "body", func(g: Geo) -> void:
		g.ball("pale", Vector3(0, 1.62, 0.05), Vector3(0.78, 0.74, 0.62), 7, 10, 0.05, 3, 2, c); g.ball("pale", Vector3(0, 1.3, -0.16), Vector3(0.66, 0.6, 0.6), 6, 9, 0.03, 4, 2, c * 1.12) # mostly belly
		g.ball("pale", Vector3(0, 1.26, -0.755), Vector3(0.05, 0.05, 0.02), 3, 6, 0, 1, 1, c * 0.55)
		for i in 12: # something it has worn since before it can remember
			var a := TAU * i / 12
			tuft(g, "hair", Vector3(cos(a) * 0.58, 1.0, -0.06 + sin(a) * 0.54), Vector3(-sin(a), 0, cos(a)) * 0.17, Vector3(cos(a) * 0.62, 0.52 + 0.1 * (i % 3), -0.06 + sin(a) * 0.58), Color(0.42, 0.3, 0.2) * (1.0 + 0.2 * (i % 2)))
		g.tube("cloth", [Vector3(0, 1.04, -0.06), Vector3(0, 0.95, -0.06)], [0.63, 0.62], 10, 1, Color(0.36, 0.26, 0.18))
		for i in 6: g.ball("moss", Vector3(-0.45 + i * 0.18, 2.2 + 0.05 * (i % 2) - absf(i - 2.5) * 0.06, 0.28), Vector3(0.17, 0.09, 0.17), 4, 7, 0.1, i, 1.4)
		for i in 5: tuft(g, "moss", Vector3(-0.4 + i * 0.2, 2.16, 0.42), Vector3(0.1, 0, 0), Vector3(-0.42 + i * 0.21, 1.7, 0.66)))
	b.head.position = Vector3(0, 2.2, -0.46)
	piece(b, "head", func(g: Geo) -> void:
		g.ball("pale", Vector3(0, 0.12, 0), Vector3(0.36, 0.36, 0.34), 6, 9, 0.03, 5, 1.4, c * 1.08); g.ball("pale", Vector3(0, -0.1, -0.12), Vector3(0.36, 0.2, 0.32), 5, 9, 0.02, 6, 1.4, c * 1.12)
		g.tube("pale", [Vector3(0, 0.14, -0.26), Vector3(0, 0.03, -0.46), Vector3(0, -0.06, -0.52)], [0.07, 0.115, 0.09], 7, 1, c * Color(1.25, 1.02, 0.95)) # what a nose
		g.tube("pale", [Vector3(-0.27, 0.23, -0.2), Vector3(0, 0.25, -0.33), Vector3(0.27, 0.23, -0.2)], [0.05, 0.075, 0.05], 6, 1, c * 0.85)
		g.tube("white", [Vector3(-0.25, -0.12, -0.33), Vector3(0, -0.15, -0.44), Vector3(0.25, -0.12, -0.33)], [0.01, 0.018, 0.01], 4, 1, Color(0.13, 0.08, 0.08))
		for s in [-1.0, 1.0]:
			g.ball("white", Vector3(s * 0.145, 0.15, -0.3), Vector3(0.056, 0.05, 0.04), 4, 7, 0, 1, 1, Color(0.95, 0.9, 0.7)); g.ball("white", Vector3(s * (0.13 + 0.012 * s), 0.145, -0.334), Vector3(0.02, 0.024, 0.014), 3, 5, 0, 1, 1, Color(0.08, 0.05, 0.04))
			g.tube("teeth", [Vector3(s * 0.15, -0.15, -0.38), Vector3(s * 0.17, -0.02, -0.42), Vector3(s * 0.16, 0.05, -0.41)], [0.035, 0.026, 0.004], 5)
			g.tri("pale", Vector3(s * 0.32, 0.16, -0.05), Vector3(s * 0.33, -0.04, 0.0), Vector3(s * 0.68, 0.2, 0.12), Vector2.ZERO, Vector2(1, 0), Vector2(0.5, 1), Vector3(0, 0, -9), c * 1.05); g.tri("pale", Vector3(s * 0.34, 0.11, -0.055), Vector3(s * 0.345, 0.01, -0.03), Vector3(s * 0.56, 0.16, 0.07), Vector2.ZERO, Vector2(1, 0), Vector2(0.5, 1), Vector3(0, 0, 9), c * Color(1.1, 0.7, 0.66))
		for i in 7: tuft(g, "hair", Vector3((i - 3) * 0.05, 0.45, 0.02), Vector3(0.05, 0, 0.02), Vector3((i - 3) * 0.13, 0.72 - absf(i - 3) * 0.05, 0.12), Color(0.3, 0.24, 0.16)), {}, b.head)
	for s in [-1.0, 1.0]:
		limb(b, "arm%d" % int(s), func(g: Geo) -> void:
			g.tube("pale", [Vector3(0, 0.1, 0), Vector3(s * 0.16, -0.5, 0.02), Vector3(s * 0.1, -1.15, -0.14)], [0.25, 0.2, 0.17], 7, 2, c); g.ball("pale", Vector3(s * 0.08, -1.32, -0.18), Vector3(0.2, 0.22, 0.18), 5, 7, 0.03, 3, 1, c * 1.05)
			for k in 4: g.tube("pale", [Vector3(s * 0.08 + (k - 1.5) * 0.09, -1.42, -0.26), Vector3(s * 0.08 + (k - 1.5) * 0.1, -1.6, -0.26)], [0.052, 0.042], 5, 0.6, c * 1.1)
			for k in 4: tuft(g, "hair", Vector3(s * 0.2, -0.5 - k * 0.14, 0.12), Vector3(0.07, 0, 0), Vector3(s * 0.24, -0.76 - k * 0.14, 0.24), Color(0.36, 0.28, 0.2)), Vector3(s * 0.72, 1.98, 0))
	for s in [-1.0, 1.0]:
		limb(b, "leg", func(g: Geo) -> void:
			g.tube("pale", [Vector3(0, 0.1, 0), Vector3(0, -0.4, -0.05), Vector3(0, -0.8, 0.02)], [0.3, 0.24, 0.22], 7, 1.5, c * 0.92); g.ball("pale", Vector3(0, -0.84, -0.12), Vector3(0.24, 0.12, 0.36), 4, 8, 0, 1, 1, c)
			for k in 4: g.ball("teeth", Vector3((k - 1.5) * 0.105, -0.85, -0.47 + absf(k - 1.5) * 0.03), Vector3(0.04, 0.035, 0.03), 3, 5, 0, 1, 1, Color(0.8, 0.8, 0.7)), Vector3(s * 0.34, 0.95, 0.02))

static func shroomie(b: Beast) -> void:
	var c: Color = [Color(0.72, 0.36, 1.0), Color(1.0, 0.46, 0.68), Color(0.36, 0.72, 0.98)][b.v % 3]
	var st := Color(1.0, 0.95, 0.86)
	piece(b, "body", func(g: Geo) -> void:
		g.tube("pale", [Vector3(0, 0.08, 0), Vector3(0, 0.14, 0), Vector3(0, 0.34, 0), Vector3(0, 0.58, 0)], [0.13, 0.21, 0.2, 0.15], 10, 1.4, st)
		for s in [-1.0, 1.0]: eye(g, Vector3(s * 0.082, 0.35, -0.175), 0.042); g.ball("skin", Vector3(s * 0.145, 0.275, -0.145), Vector3(0.033, 0.022, 0.014), 3, 6, 0, 1, 1, Color(1.0, 0.6, 0.62))
		g.ball("white", Vector3(0, 0.272, -0.198), Vector3(0.026, 0.021, 0.02), 3, 7, 0, 1, 1, Color(0.32, 0.1, 0.36))) # a small round mouth, for spitting
	b.head.position = Vector3(0, 0.55, 0.035)
	piece(b, "cap", func(g: Geo) -> void:
		var r := RandomNumberGenerator.new()
		r.seed = 4 + b.v
		Flora.cap_(g, Vector3.ZERO, 0.33, 0.27, c, 0, r)
		for q in [[0.3, 0.55, 0.075], [1.7, 0.5, 0.06], [2.9, 0.6, 0.08], [4.2, 0.5, 0.065], [5.3, 0.58, 0.07], [0.0, 0.0, 0.085], [1.0, 0.9, 0.04], [3.6, 0.92, 0.045], [4.9, 0.94, 0.04]]:
			var w: float = q[1] * 0.33
			g.ball("skin", Vector3(cos(q[0]) * w, 0.27 * sqrt(1.0 - q[1] * q[1] * 0.94), sin(q[0]) * w), Vector3(q[2], 0.028, q[2]), 3, 7, 0, 1, 1, Color(1.0, 0.96, 0.8)), {"glow": 0.12}, b.head)
	for s in [-1.0, 1.0]: limb(b, "foot", func(g: Geo) -> void: g.ball("pale", Vector3(0, -0.035, -0.025), Vector3(0.075, 0.05, 0.1), 4, 7, 0, 1, 1, st * 0.92), Vector3(s * 0.09, 0.085, 0))
	for s in [-1.0, 1.0]: limb(b, "arm%d" % int(s), func(g: Geo) -> void: g.tube("pale", [Vector3.ZERO, Vector3(s * 0.08, -0.05, -0.02)], [0.034, 0.03], 5, 0.5, st), Vector3(s * 0.185, 0.26, -0.02))

static func porcubean(b: Beast) -> void:
	var skin := Color(0.72, 0.42, 0.28)
	piece(b, "body", func(g: Geo) -> void:
		g.tube("beanskin", [Vector3(0, 0.26, 0.42), Vector3(0, 0.29, 0.32), Vector3(0, 0.33, 0.08), Vector3(0, 0.29, -0.2), Vector3(0, 0.27, -0.32)], [0.03, 0.18, 0.24, 0.19, 0.08], 9, 1, skin)
		var cols := [Color(0.52, 0.12, 0.12), Color(0.2, 0.16, 0.2), Color(0.42, 0.62, 0.24), Color(0.5, 0.3, 0.18), Color(0.86, 0.74, 0.5)]
		for i in 7: # every quill is a long bean
			for j in 8 - i % 2:
				var a := (j - (7 - i % 2) / 2.0) * 0.38
				var z := -0.2 + i * 0.09
				var s := sqrt(maxf(1.0 - pow((z - 0.06) / 0.4, 2.0), 0.1))
				var o := Vector3(sin(a) * 0.2 * s, 0.32 + cos(a) * 0.2 * s, z)
				var out := (Vector3(sin(a), cos(a), 0.55 + 0.12 * i)).normalized()
				var l := 0.2 + 0.025 * i - absf(a) * 0.05
				var bend := Vector3(0, 0, 0.03)
				g.tube("beanskin", [o, o + out * l * 0.3, o + out * l * 0.65 + bend, o + out * l + bend * 2.2], [0.014, 0.036, 0.034, 0.008], 5, 0.4, cols[(i * 3 + j) % 5]))
	b.head.position = Vector3(0, 0.27, -0.3)
	piece(b, "head", func(g: Geo) -> void:
		g.ball("beanskin", Vector3(0, 0.02, -0.03), Vector3(0.12, 0.115, 0.13), 5, 8, 0, 1, 0.6, skin * 1.15); g.tube("beanskin", [Vector3(0, 0.0, -0.12), Vector3(0, -0.01, -0.23)], [0.068, 0.036], 6, 0.3, skin * 1.25); g.ball("skin", Vector3(0, 0.0, -0.235), Vector3(0.036, 0.03, 0.026), 4, 6, 0, 1, 1, Color(0.14, 0.09, 0.1))
		for s in [-1.0, 1.0]: eye(g, Vector3(s * 0.068, 0.05, -0.122), 0.026); g.ball("beanskin", Vector3(s * 0.095, 0.11, 0.0), Vector3(0.04, 0.044, 0.02), 3, 6, 0, 1, 0.4, skin), {}, b.head)
	for i in 4:
		var s := -1.0 if i % 2 else 1.0
		limb(b, "foot", func(g: Geo) -> void: g.tube("beanskin", [Vector3(0, 0.05, 0), Vector3(0, -0.08, -0.01)], [0.05, 0.04], 5, 0.3, skin * 0.9); g.ball("beanskin", Vector3(0, -0.095, -0.025), Vector3(0.045, 0.022, 0.06), 3, 6, 0, 1, 0.4, skin * 0.75), Vector3(s * 0.12, 0.115, 0.2 if i > 1 else -0.16))

static func yeti(b: Beast) -> void:
	var ice := Color(0.55, 0.68, 0.86)
	piece(b, "body", func(g: Geo) -> void:
		g.ball("whitefur", Vector3(0, 1.85, 0.02), Vector3(0.82, 0.72, 0.52), 7, 10, 0.07, 3, 2.5); g.ball("whitefur", Vector3(0, 1.22, 0.0), Vector3(0.6, 0.55, 0.45), 6, 9, 0.07, 4, 2, Color(0.9, 0.92, 0.96))
		for row in 4:
			for i in 14:
				var a := TAU * (i + 0.5 * (row % 2)) / 14
				var w: float = [0.62, 0.8, 0.7, 0.56][row]
				var y: float = [2.35, 1.95, 1.5, 1.1][row]
				var o := Vector3(cos(a) * w, y, sin(a) * w * 0.66)
				tuft(g, "whitefur", o, Vector3(-sin(a), 0, cos(a)) * 0.17, o * Vector3(1.12, 1, 1.12) - Vector3(0, 0.42 + 0.06 * (i % 3), 0), Color(0.84, 0.88, 0.95) * (1.0 + 0.1 * (i % 2)))
		g.ball("skin", Vector3(0, 1.94, -0.42), Vector3(0.42, 0.3, 0.13), 4, 8, 0.03, 2, 1, ice * 0.9))
	b.head.position = Vector3(0, 2.42, -0.3)
	piece(b, "head", func(g: Geo) -> void:
		g.ball("whitefur", Vector3(0, 0.1, 0.04), Vector3(0.36, 0.38, 0.34), 6, 9, 0.06, 7, 1.6); g.ball("skin", Vector3(0, 0.04, -0.2), Vector3(0.27, 0.27, 0.16), 5, 8, 0.02, 2, 1, ice); g.ball("skin", Vector3(0, -0.1, -0.26), Vector3(0.24, 0.13, 0.14), 4, 8, 0, 2, 1, ice * 1.1)
		g.quad("white", Vector3(-0.17, -0.07, -0.385), Vector3(0.17, -0.07, -0.385), Vector3(0.14, -0.2, -0.37), Vector3(-0.14, -0.2, -0.37), Vector3.ZERO, Vector2.ONE, Color(0.12, 0.05, 0.1))
		for i in 6: g.tube("teeth", [Vector3(-0.13 + i * 0.052, -0.07, -0.39), Vector3(-0.13 + i * 0.052, -0.12 - 0.05 * float(i in [0, 5]), -0.395)], [0.02, 0.002], 4, 1, Color(1.15, 1.2, 1.4))
		for s in [-1.0, 1.0]:
			g.tube("teeth", [Vector3(s * 0.12, -0.2, -0.385), Vector3(s * 0.125, -0.06, -0.41)], [0.024, 0.002], 4, 1, Color(1.15, 1.2, 1.4)); g.tube("whitefur", [Vector3(s * 0.24, 0.24, -0.27), Vector3(s * 0.03, 0.13, -0.38)], [0.06, 0.05], 5, 1, Color(0.85, 0.88, 0.95))
			g.ball("skin", Vector3(s * 0.025, 0.02, -0.365), Vector3(0.03, 0.025, 0.03), 3, 5, 0, 1, 1, ice * 0.5)
			for k in 4: tuft(g, "whitefur", Vector3(s * 0.27, 0.16 - k * 0.09, -0.17), Vector3(0, 0.06, 0.05), Vector3(s * (0.4 - k * 0.05), -0.16 - k * 0.07, -0.18))
		for k in 6: tuft(g, "whitefur", Vector3(-0.18 + k * 0.072, -0.19, -0.33), Vector3(0.05, 0, 0), Vector3(-0.18 + k * 0.072, -0.42 - 0.05 * (2 - absi(k - 2)), -0.33))
		for k in 5: tuft(g, "whitefur", Vector3(-0.14 + k * 0.07, 0.42, -0.02), Vector3(0.05, 0, 0.03), Vector3(-0.2 + k * 0.1, 0.62 - absf(k - 2) * 0.05, 0.08)), {}, b.head)
	piece(b, "eyes", func(g: Geo) -> void:
		for s in [-1.0, 1.0]: g.ball("white", Vector3(s * 0.11, 0.1, -0.345), Vector3(0.034, 0.024, 0.02), 3, 6), {"glow": 1.0, "tint": Color(0.7, 0.95, 1.0)}, b.head)
	for s in [-1.0, 1.0]:
		limb(b, "arm%d" % int(s), func(g: Geo) -> void:
			g.tube("whitefur", [Vector3(0, 0.14, 0), Vector3(s * 0.14, -0.55, 0.0), Vector3(s * 0.08, -1.2, -0.14)], [0.29, 0.23, 0.18], 7, 2, Color(0.95, 0.96, 1.0)); g.ball("skin", Vector3(s * 0.08, -1.36, -0.18), Vector3(0.16, 0.18, 0.14), 4, 7, 0, 1, 1, ice * 0.85)
			for k in 18: # shaggy all round
				var a := k * 2.4
				var y := -0.1 - k * 0.055
				var o := Vector3(s * 0.12 * minf(-y * 1.6, 1.0) + cos(a) * 0.21, y, sin(a) * 0.21)
				tuft(g, "whitefur", o, Vector3(-sin(a), 0, cos(a)) * 0.1, o + Vector3(cos(a) * 0.06, -0.3, sin(a) * 0.06), Color(0.86, 0.9, 0.97) * (1.0 + 0.1 * (k % 2)))
			for k in 4: g.tube("ice", [Vector3(s * 0.08 + (k - 1.5) * 0.08, -1.0 - 0.02 * k, 0.02), Vector3(s * 0.08 + (k - 1.5) * 0.08, -1.3 - 0.06 * (k % 2), 0.04)], [0.028, 0.002], 4, 1, Color(1.1, 1.15, 1.25)) # icicles
			for k in 4: g.tube("iron", [Vector3(s * 0.08 + (k - 1.5) * 0.08, -1.48, -0.24), Vector3(s * 0.08 + (k - 1.5) * 0.09, -1.62, -0.3)], [0.026, 0.002], 4), Vector3(s * 0.78, 2.2, 0))
	for s in [-1.0, 1.0]:
		limb(b, "leg", func(g: Geo) -> void:
			g.tube("whitefur", [Vector3(0, 0.12, 0), Vector3(0, -0.4, -0.04), Vector3(0, -0.82, 0.03)], [0.32, 0.26, 0.22], 7, 2, Color(0.9, 0.92, 0.97)); g.ball("skin", Vector3(0, -0.92, -0.14), Vector3(0.21, 0.11, 0.36), 4, 8, 0, 1, 1, ice * 0.8)
			for k in 7: tuft(g, "whitefur", Vector3(cos(k * 0.9) * 0.2, -0.62, sin(k * 0.9) * 0.2), Vector3(-sin(k * 0.9), 0, cos(k * 0.9)) * 0.1, Vector3(cos(k * 0.9) * 0.28, -0.92, sin(k * 0.9) * 0.28), Color(0.86, 0.9, 0.96)), Vector3(s * 0.3, 1.02, 0))

static func shell_(g: Geo, m: String, wide: float, long: float, deep: float, mid: Vector3, col: Color, off := 0.0) -> void: # half a clam, its hinge along x, open towards -z. Deep is down
	var at := func(i: int, k: int) -> Vector3:
		var s := i / 5.0
		var u := PI * k / 10.0
		return Vector3(cos(u) * wide * s * (0.55 + 0.45 * sin(u)) , -deep * (1.0 - s * s) + off, -sin(u) * long * s - long * 0.03)
	for i in 5:
		for k in 10: g.quad(m, at.call(i, k), at.call(i, k + 1), at.call(i + 1, k + 1), at.call(i + 1, k), mid, Vector2(1, 1), col * (0.8 + 0.05 * i))
static func wiztrap(b: Beast) -> void: # the Venus Wiztrap
	var green := Color(0.62, 0.95, 0.5)
	piece(b, "leaves", func(g: Geo) -> void:
		for i in 8:
			var a := TAU * i / 8 + 0.2
			Flora.frond(g, "broadleaf", Vector3(cos(a) * 0.15, 0.05, sin(a) * 0.15), a, 1.5 + 0.25 * (i % 2), 0.5, 0.62, 0.36, green * (0.85 + 0.12 * (i % 2)))
		for i in 5: g.ball("moss", Vector3(cos(i * 1.25) * 0.25, 0.04, sin(i * 1.25) * 0.25), Vector3(0.2, 0.09, 0.2), 3, 7, 0.1, i, 1.4))
	piece(b, "bones", func(g: Geo) -> void: # the ones who stopped to look
		g.ball("teeth", Vector3(0.8, 0.09, -0.7), Vector3(0.11, 0.1, 0.13), 4, 7, 0.03, 2, 1, Color(1.1, 1.15, 1.3)); g.tube("teeth", [Vector3(-0.7, 0.05, -0.9), Vector3(-0.4, 0.07, -1.05)], [0.03, 0.03], 5, 1, Color(1.1, 1.15, 1.3)))
	limb(b, "stalk", func(g: Geo) -> void:
		g.tube("frond", [Vector3(0, 0, 0), Vector3(0, 0.5, 0.26), Vector3(0, 1.05, 0.3), Vector3(0, 1.5, 0.05)], [0.2, 0.16, 0.14, 0.17], 8, 3, green)
		for i in 7: g.tube("teeth", [Vector3(0.12 * (1 if i % 2 else -1), 0.2 + i * 0.17, 0.2), Vector3(0.24 * (1 if i % 2 else -1), 0.26 + i * 0.17, 0.26)], [0.025, 0.002], 4, 1, Color(0.6, 0.75, 0.4)), Vector3.ZERO)
	b.head.position = Vector3(0, 1.5, 0.05); b.head.reparent(b.limbs[0], false)
	for up in [false, true]:
		var n := limb(b, "jaw", func(g: Geo) -> void:
			shell_(g, "skin", 0.82, 1.35, 0.42, Vector3(0, 6, -0.6), green * Color(0.72, 0.85, 0.6)); shell_(g, "flesh", 0.8, 1.32, 0.38, Vector3(0, -6, -0.6), Color.WHITE, 0.03)
			for k in 17: # lashes like fingers, all the way round
				var u := PI * k / 16.0
				var o := Vector3(cos(u) * 0.82 * (0.55 + 0.45 * sin(u)), 0.0, -sin(u) * 1.35 - 0.04)
				var out := Vector3(cos(u), 0, -sin(u))
				g.tube("teeth", [o - Vector3(0, 0.03, 0), o + out * 0.12 + Vector3(0, 0.16, 0), o + out * 0.1 + Vector3(0, 0.36, 0)], [0.036, 0.026, 0.003], 4, 1, Color(0.95, 1.05, 0.7))
			for k in 6: g.tube("flesh", [Vector3(-0.3 + (k % 3) * 0.3, -0.33, -0.4 - (k / 3) * 0.4), Vector3(-0.28 + (k % 3) * 0.3, -0.18, -0.42 - (k / 3) * 0.4)], [0.02, 0.006], 4, 1, Color(1.5, 1.1, 1.0)), Vector3.ZERO, {}, b.head)
		if up: n.rotation.z = PI
	b.scale = Vector3.ONE * 1.35 # huge

# ---------- in the water ----------
static func side_fish(g: Geo, long: float, tall: float, thick: float, col: Color, belly: Color, bands := [], m := "scales") -> void: # nose at -z
	var pts := []
	for i in 7:
		var f := i / 6.0
		pts.append([lerpf(-0.5, 0.36, f) * long, maxf(sin(pow(f, 0.72) * PI) * tall * 0.5, tall * 0.05), maxf(sin(pow(f, 0.62) * PI) * thick * 0.5, thick * 0.05)])
	for i in 6:
		var A: Array = pts[i]
		var B: Array = pts[i + 1]
		for k in 8:
			var a := TAU * k / 8
			var c := TAU * (k + 1) / 8
			var up := sin((a + c) / 2)
			var co: Color = bands[i] if i < bands.size() and bands[i] != null else belly.lerp(col, clampf(up * 1.4 + 0.75, 0, 1))
			g.quad(m, Vector3(cos(a) * A[2], sin(a) * A[1], A[0]), Vector3(cos(c) * A[2], sin(c) * A[1], A[0]), Vector3(cos(c) * B[2], sin(c) * B[1], B[0]), Vector3(cos(a) * B[2], sin(a) * B[1], B[0]), Vector3(0, 0, (A[0] + B[0]) / 2), Vector2(0.25, 0.25), co)
const FISH := { # long, tall, thick, back, belly, bands, fins, eye
	"sunfish": [[0.44, 0.34, 0.12, Color(0.35, 0.62, 0.6), Color(1.0, 0.62, 0.2), [null, Color(0.95, 0.7, 0.3), null, Color(0.5, 0.7, 0.55), null, null], Color(1.0, 0.68, 0.25)], [0.4, 0.32, 0.11, Color(0.5, 0.56, 0.32), Color(1.0, 0.78, 0.26), [], Color(0.9, 0.5, 0.2)]],
	"fish": [[0.5, 0.17, 0.11, Color(0.42, 0.56, 0.72), Color(0.92, 0.95, 1.0), [], Color(0.5, 0.6, 0.74)], [0.72, 0.24, 0.16, Color(0.3, 0.44, 0.36), Color(0.86, 0.86, 0.7), [], Color(0.36, 0.46, 0.34)], [0.34, 0.12, 0.08, Color(0.75, 0.82, 0.9), Color(1, 1, 1), [], Color(0.8, 0.86, 0.92)], [0.62, 0.3, 0.14, Color(0.82, 0.36, 0.3), Color(1.0, 0.8, 0.72), [], Color(0.86, 0.34, 0.28)]],
	"tropic": [[0.3, 0.17, 0.09, Color(1.0, 0.5, 0.12), Color(1.0, 0.56, 0.16), [null, Color(1, 1, 1), null, Color(1, 1, 1), null, Color(1, 1, 1)], Color(1.0, 0.45, 0.1)], [0.36, 0.34, 0.07, Color(1.0, 0.86, 0.2), Color(1.0, 0.92, 0.5), [null, Color(0.12, 0.12, 0.2), null, null, Color(0.12, 0.12, 0.2), null], Color(1.0, 0.8, 0.15)], [0.36, 0.22, 0.08, Color(0.14, 0.36, 1.0), Color(0.2, 0.46, 1.0), [null, null, null, null, Color(0.08, 0.1, 0.24), Color(1.0, 0.86, 0.16)], Color(1.0, 0.84, 0.15)], [0.46, 0.2, 0.12, Color(0.12, 0.82, 0.72), Color(1.0, 0.5, 0.66), [Color(1.0, 0.5, 0.6), null, null, null, null, Color(0.6, 0.4, 1.0)], Color(0.62, 0.42, 1.0)]]}
static func fish(b: Beast) -> void:
	var q: Array = FISH[b.kind][b.v % FISH[b.kind].size()]
	var l: float = q[0]
	var h: float = q[1]
	piece(b, "body", func(g: Geo) -> void:
		side_fish(g, l, h, q[2], q[3], q[4], q[5])
		for s in [-1.0, 1.0]: g.ball("white", Vector3(s * q[2] * 0.33, h * 0.1, -l * 0.34), Vector3(0.4, 1, 1) * h * 0.11, 3, 7, 0, 1, 1, Color(1, 0.95, 0.75)); g.ball("white", Vector3(s * q[2] * 0.38, h * 0.1, -l * 0.35), Vector3(0.4, 1, 1) * h * 0.065, 3, 6, 0, 1, 1, Color(0.04, 0.04, 0.06))
		var hi := 0.95 if h > 0.3 and b.kind == "tropic" else 0.42
		for i in 4: fin(g, Vector3(0, h * 0.36, -l * 0.12 + i * l * 0.1), Vector3(0, h * (0.46 - i * 0.05), i * l * 0.1), Vector3(0, h * (0.5 + hi * (0.6 - i * 0.1)), l * 0.1 + i * l * 0.1), q[6]) # back fin
		for i in 2: fin(g, Vector3(0, -h * 0.38, i * l * 0.1), Vector3(0, -h * 0.34, l * 0.1 + i * l * 0.1), Vector3(0, -h * (0.5 + hi * 0.5), l * 0.16 + i * l * 0.1), q[6])
		if b.kind == "sunfish": # the dark ear, with its spot
			for s in [-1.0, 1.0]: g.ball("white", Vector3(s * q[2] * 0.47, h * 0.06, -l * 0.17), Vector3(0.012, 0.035, 0.045), 3, 6, 0, 1, 1, Color(0.06, 0.08, 0.12)); g.ball("white", Vector3(s * q[2] * 0.48, h * 0.06, -l * 0.115), Vector3(0.012, 0.018, 0.014), 3, 5, 0, 1, 1, Color(1.0, 0.25, 0.12)))
	limb(b, "tail", func(g: Geo) -> void: fin(g, Vector3.ZERO, Vector3(0, h * 0.1, l * 0.06), Vector3(0, h * 0.5, l * 0.26), q[6]); fin(g, Vector3.ZERO, Vector3(0, -h * 0.1, l * 0.06), Vector3(0, -h * 0.5, l * 0.26), q[6]); fin(g, Vector3.ZERO, Vector3(0, h * 0.42, l * 0.22), Vector3(0, -h * 0.42, l * 0.22), q[6] * 0.9), Vector3(0, 0, l * 0.34))
	for s in [-1.0, 1.0]: limb(b, "fin%d" % int(s), func(g: Geo) -> void: g.tri("scales", Vector3.ZERO, Vector3(s * 0.02, -h * 0.12, 0.01), Vector3(s * h * 0.34, -h * 0.05, l * 0.14), Vector2.ZERO, Vector2(1, 0), Vector2(0, 1), Vector3(0, 9, 0), q[6]), Vector3(s * q[2] * 0.42, -h * 0.05, -l * 0.14))
static func angler(b: Beast) -> void:
	var c := Color(0.34, 0.27, 0.3)
	piece(b, "body", func(g: Geo) -> void:
		g.ball("skin", Vector3(0, 0.1, 0.02), Vector3(0.42, 0.44, 0.56), 7, 10, 0.05, 3, 2, c); g.tube("skin", [Vector3(0, 0.08, 0.4), Vector3(0, 0.08, 0.78)], [0.25, 0.09], 8, 1, c)
		for i in 6: tuft(g, "scales", Vector3(0, 0.46 - i * 0.05, 0.02 + i * 0.13), Vector3(0, 0, 0.08), Vector3(0, 0.76 - i * 0.07, 0.18 + i * 0.13), c * 1.5)
		for i in 9: g.ball("skin", Vector3(sin(i * 2.1) * 0.38, 0.1 + cos(i * 2.1) * 0.36, -0.1 + i * 0.05), Vector3.ONE * 0.035, 3, 5, 0, 1, 1, c * 1.35)
		g.ball("white", Vector3(0, -0.02, -0.33), Vector3(0.33, 0.24, 0.2), 5, 9, 0, 1, 1, Color(0.12, 0.03, 0.05))
		for s in [-1.0, 1.0]: g.ball("white", Vector3(s * 0.24, 0.32, -0.34), Vector3(0.06, 0.06, 0.05), 4, 7, 0, 1, 1, Color(0.85, 0.95, 0.9)); g.ball("white", Vector3(s * 0.245, 0.32, -0.385), Vector3(0.022, 0.022, 0.016), 3, 6, 0, 1, 1, Color(0.03, 0.03, 0.05))
		for k in 9:
			var a := (k - 4) * 0.27
			g.tube("teeth", [Vector3(sin(a) * 0.38, 0.17 - absf(a) * 0.09, -cos(a) * 0.5), Vector3(sin(a) * 0.36, -0.02 - 0.04 * (k % 2) - absf(a) * 0.06, -cos(a) * 0.55)], [0.022, 0.001], 4, 1, Color(1.2, 1.3, 1.4))
		g.tube("skin", [Vector3(0, 0.5, -0.12), Vector3(0, 0.82, -0.3), Vector3(0, 0.9, -0.62), Vector3(0, 0.78, -0.86)], [0.035, 0.022, 0.016, 0.014], 5, 2, c * 1.3))
	b.head.position = Vector3(0, -0.12, -0.1) # the lower jaw
	piece(b, "jaw", func(g: Geo) -> void:
		g.tube("skin", [Vector3(-0.36, 0.02, 0.0), Vector3(-0.3, -0.05, -0.32), Vector3(0, -0.08, -0.52), Vector3(0.3, -0.05, -0.32), Vector3(0.36, 0.02, 0.0)], [0.08, 0.09, 0.1, 0.09, 0.08], 6, 2, c * 1.12)
		for k in 9:
			var a := (k - 4) * 0.27
			g.tube("teeth", [Vector3(sin(a) * 0.36, -0.02, -cos(a) * 0.5), Vector3(sin(a) * 0.35, 0.18 + 0.06 * (k % 2), -cos(a) * 0.5)], [0.024, 0.001], 4, 1, Color(1.2, 1.3, 1.4)), {}, b.head)
	limb(b, "tail", func(g: Geo) -> void:
		for s in [-1.0, 0.0, 1.0]: fin(g, Vector3.ZERO, Vector3(0, s * 0.2 + 0.1, 0.24), Vector3(0, s * 0.26 - 0.08, 0.34), c * 1.5), Vector3(0, 0.08, 0.72))
	for s in [-1.0, 1.0]: limb(b, "fin%d" % int(s), func(g: Geo) -> void: g.tri("scales", Vector3(0, 0.06, 0), Vector3(0, -0.08, 0.04), Vector3(s * 0.26, -0.02, 0.24), Vector2.ZERO, Vector2(1, 0), Vector2(0, 1), Vector3(0, 9, 0), c * 1.6), Vector3(s * 0.38, 0.0, 0.1))
	var lamp := limb(b, "lure", func(g: Geo) -> void: g.ball("white", Vector3.ZERO, Vector3(0.085, 0.1, 0.085), 5, 8); for i in 4: g.tube("white", [Vector3(0, -0.07, 0), Vector3(cos(i * 1.6) * 0.07, -0.2, sin(i * 1.6) * 0.07)], [0.012, 0.002], 3), Vector3(0, 0.72, -0.88), {"glow": 1.0, "tint": Color(1.0, 0.8, 0.42)})
	var s2 := Kit.sprite("spark", 0.6, 1.0)
	s2.material_override = Kit.mat("spark", {"bill": 1.0, "glow": 1.0, "tint": Color(1.0, 0.86, 0.5)}); lamp.add_child(s2)
static func snake(b: Beast) -> void:
	var c: Color = Color(0.16, 0.3, 0.42) if b.v % 2 else Color(0.14, 0.36, 0.32)
	for i in 11: # a chain that waves. limbs[0] is the neck
		var r := 0.085 * (1.0 - pow(absf(i - 3.5) / 9.0, 1.6)) + 0.004
		limb(b, "bit%d" % i, func(g: Geo) -> void: g.tube("scales", [Vector3(0, 0, -0.13), Vector3(0, 0, -0.02), Vector3(0, 0, 0.13)], [r * 0.92, r, r * 0.84], 7, 0.8, Color(1.0, 0.9, 0.3) if i % 3 == 1 else c), Vector3(0, 0, i * 0.2 - 0.6))
	b.head.position = Vector3(0, 0.02, -0.82)
	piece(b, "head", func(g: Geo) -> void:
		g.ball("scales", Vector3(0, 0, -0.03), Vector3(0.09, 0.062, 0.14), 5, 8, 0, 1, 1, c * 1.2); g.tube("white", [Vector3(0, -0.02, -0.16), Vector3(0, -0.03, -0.27)], [0.006, 0.004], 3, 1, Color(0.9, 0.16, 0.2))
		for s in [-1.0, 1.0]: g.tube("white", [Vector3(0, -0.03, -0.27), Vector3(s * 0.025, -0.03, -0.32)], [0.004, 0.001], 3, 1, Color(0.9, 0.16, 0.2)), {}, b.head)
	piece(b, "eyes", func(g: Geo) -> void:
		for s in [-1.0, 1.0]: g.ball("white", Vector3(s * 0.06, 0.035, -0.09), Vector3(0.018, 0.018, 0.022), 3, 6), {"glow": 1.0, "tint": Color(1.0, 0.95, 0.35)}, b.head)
static func shark(b: Beast) -> void:
	var c := Color(0.42, 0.5, 0.6)
	var w := Color(0.9, 0.93, 0.96)
	piece(b, "body", func(g: Geo) -> void:
		var pts := [[-1.5, 0.03, 0.05, 0.06], [-1.25, 0.18, 0.2, 0.04], [-0.8, 0.34, 0.32, 0.0], [-0.2, 0.42, 0.38, 0.0], [0.5, 0.32, 0.28, 0.02], [1.0, 0.17, 0.15, 0.05], [1.3, 0.09, 0.07, 0.08]] # z, tall, wide, lift
		for i in 6:
			for k in 10:
				var a := TAU * k / 10
				var e := TAU * (k + 1) / 10
				var A: Array = pts[i]
				var B: Array = pts[i + 1]
				g.quad("skin", Vector3(cos(a) * A[2], sin(a) * A[1] + A[3], A[0]), Vector3(cos(e) * A[2], sin(e) * A[1] + A[3], A[0]), Vector3(cos(e) * B[2], sin(e) * B[1] + B[3], B[0]), Vector3(cos(a) * B[2], sin(a) * B[1] + B[3], B[0]), Vector3(0, A[3], (A[0] + B[0]) / 2), Vector2.ONE, w if sin((a + e) / 2) < -0.2 else c * (1.0 + 0.12 * sin((a + e) / 2)))
		fin(g, Vector3(0, 0.36, -0.32), Vector3(0, 0.32, 0.34), Vector3(0, 0.98, 0.36), c * 0.9, "skin"); fin(g, Vector3(0, 0.2, 0.82), Vector3(0, 0.18, 1.02), Vector3(0, 0.38, 1.08), c * 0.9, "skin")
		for s in [-1.0, 1.0]:
			g.ball("white", Vector3(s * 0.235, 0.12, -1.06), Vector3(0.025, 0.04, 0.045), 4, 7, 0, 1, 1, Color(0.02, 0.02, 0.03))
			for k in 4: g.quad("white", Vector3(s * (0.345 + k * 0.006), 0.14, -0.72 + k * 0.08), Vector3(s * (0.35 + k * 0.006), 0.14, -0.7 + k * 0.08), Vector3(s * (0.345 + k * 0.006), -0.12, -0.68 + k * 0.08), Vector3(s * (0.34 + k * 0.006), -0.12, -0.7 + k * 0.08), Vector3.ZERO, Vector2.ONE, Color(0.16, 0.18, 0.24))
			g.tri("skin", Vector3(s * 0.3, -0.12, -0.5), Vector3(s * 0.3, -0.14, -0.08), Vector3(s * 0.95, -0.4, 0.12), Vector2.ZERO, Vector2(1, 0), Vector2(0, 1), Vector3(0, -9, 0), c * 0.95)
		g.ball("white", Vector3(0, -0.1, -1.08), Vector3(0.17, 0.05, 0.2), 4, 9, 0, 1, 1, Color(0.3, 0.05, 0.07))
		for k in 11:
			var a := (k - 5) * 0.26
			g.tube("teeth", [Vector3(sin(a) * 0.18, -0.07, -1.08 - cos(a) * 0.2), Vector3(sin(a) * 0.17, -0.15, -1.08 - cos(a) * 0.2)], [0.022, 0.001], 3, 1, Color(1.3, 1.4, 1.6)))
	b.head.position = Vector3(0, -0.12, -0.92)
	piece(b, "jaw", func(g: Geo) -> void:
		g.ball("skin", Vector3(0, -0.06, -0.12), Vector3(0.17, 0.05, 0.22), 4, 8, 0, 1, 1, w)
		for k in 9:
			var a := (k - 4) * 0.3
			g.tube("teeth", [Vector3(sin(a) * 0.15, -0.04, -0.12 - cos(a) * 0.19), Vector3(sin(a) * 0.145, 0.03, -0.12 - cos(a) * 0.19)], [0.018, 0.001], 3, 1, Color(1.3, 1.4, 1.6)), {}, b.head)
	limb(b, "tail", func(g: Geo) -> void: fin(g, Vector3(0, 0.06, -0.06), Vector3(0, -0.02, 0.1), Vector3(0, 0.62, 0.5), c, "skin"); fin(g, Vector3(0, -0.06, -0.06), Vector3(0, 0.04, 0.12), Vector3(0, -0.4, 0.32), c, "skin"), Vector3(0, 0.08, 1.26))
static func squid(b: Beast) -> void: # pink, one eye
	var c := Color(1.0, 0.5, 0.68)
	piece(b, "mantle", func(g: Geo) -> void:
		g.tube("skin", [Vector3(0, 0, -0.1), Vector3(0, 0, 0.2), Vector3(0, 0, 0.7), Vector3(0, 0, 1.4), Vector3(0, 0, 1.95)], [0.42, 0.56, 0.6, 0.36, 0.02], 11, 2, c)
		for s in [-1.0, 1.0]: g.quad("skin", Vector3(s * 0.3, 0, 1.0), Vector3(s * 0.95, 0, 1.35), Vector3(s * 0.6, 0, 1.72), Vector3(0, 0, 1.9), Vector3(0, -9, 0), Vector2.ONE, c * 0.86)
		for i in 14: g.ball("skin", Vector3(cos(i * 2.4) * (0.55 - i * 0.02), sin(i * 2.4) * (0.55 - i * 0.02), 0.25 + i * 0.07), Vector3.ONE * (0.05 + 0.02 * (i % 3)), 3, 6, 0, 1, 1, c * 0.76)
		g.ball("skin", Vector3(0, 0, -0.12), Vector3(0.46, 0.46, 0.34), 6, 10, 0, 1, 1, c * 1.06))
	b.head.position = Vector3(0, 0.36, -0.34) # the eye. It never looks anywhere but at you
	piece(b, "eye", func(g: Geo) -> void:
		g.ball("white", Vector3.ZERO, Vector3(0.33, 0.33, 0.28), 6, 10, 0, 1, 1, Color(1.0, 0.97, 0.88)); g.ball("white", Vector3(0, 0, -0.16), Vector3(0.2, 0.2, 0.15), 5, 9, 0, 1, 1, Color(0.95, 0.7, 0.16)); g.ball("white", Vector3(0, 0, -0.25), Vector3(0.14, 0.07, 0.08), 4, 8, 0, 1, 1, Color(0.04, 0.02, 0.05)), {"glow": 0.3}, b.head)
	piece(b, "lid", func(g: Geo) -> void: g.tube("skin", [Vector3(-0.34, 0.42, -0.34), Vector3(-0.2, 0.68, -0.4), Vector3(0.2, 0.68, -0.4), Vector3(0.34, 0.42, -0.34)], [0.04, 0.09, 0.09, 0.04], 6, 1, c * 0.84))
	for i in 8: # each arm is five short bits, so it can curl
		var a := TAU * i / 8
		var on: Node3D = b.body
		for k in 5:
			var r := 0.125 - k * 0.023
			on = limb(b, "arm%d" % k, func(g: Geo) -> void:
				g.tube("skin", [Vector3(0, 0, 0.03), Vector3(0, 0, -0.44)], [r, r - 0.023 if k < 4 else 0.01], 6, 1, c * (1.0 - k * 0.03))
				for s in 3: g.ball("skin", Vector3(0, -r * 0.92, -0.06 - s * 0.13), Vector3(0.036, 0.016, 0.036) * (1.0 - k * 0.12), 3, 6, 0, 1, 1, Color(1.0, 0.84, 0.86)), Vector3(cos(a) * 0.29, sin(a) * 0.2 - 0.2, -0.3) if k == 0 else Vector3(0, 0, -0.42), {}, on)
			if k == 0: on.rotation.z = a + PI / 2
static func seahorse(b: Beast) -> void:
	var c: Color = [Color(1.0, 0.76, 0.24), Color(0.94, 0.44, 0.5), Color(0.5, 0.82, 0.62), Color(0.72, 0.56, 1.0)][b.v % 4]
	piece(b, "body", func(g: Geo) -> void:
		g.tube("scales", [Vector3(0, 0.2, 0.0), Vector3(0, 0.1, 0.03), Vector3(0, -0.02, -0.02), Vector3(0, -0.14, 0.0), Vector3(0, -0.26, 0.03), Vector3(0, -0.36, 0.0), Vector3(0, -0.41, -0.06), Vector3(0, -0.38, -0.11), Vector3(0, -0.33, -0.09), Vector3(0, -0.34, -0.055)], [0.04, 0.055, 0.082, 0.062, 0.036, 0.026, 0.022, 0.018, 0.014, 0.006], 7, 5, c)
		for i in 6: g.tube("scales", [Vector3(0, 0.16 - i * 0.075, 0.05 - 0.005 * i), Vector3(0, 0.17 - i * 0.075, 0.1 - 0.008 * i)], [0.02, 0.002], 4, 1, c * 0.8))
	b.head.position = Vector3(0, 0.24, -0.01)
	piece(b, "head", func(g: Geo) -> void:
		g.ball("scales", Vector3(0, 0.02, -0.02), Vector3(0.052, 0.058, 0.07), 5, 7, 0, 1, 1, c * 1.08); g.tube("scales", [Vector3(0, 0.0, -0.07), Vector3(0, -0.03, -0.17), Vector3(0, -0.035, -0.19)], [0.026, 0.016, 0.022], 6, 1, c * 1.1)
		for i in 5: g.tube("scales", [Vector3((i - 2) * 0.014, 0.06, 0.0), Vector3((i - 2) * 0.028, 0.12, 0.02)], [0.012, 0.002], 4, 1, c * 0.8)
		for s in [-1.0, 1.0]: eye(g, Vector3(s * 0.045, 0.03, -0.045), 0.016), {}, b.head)
	limb(b, "fin", func(g: Geo) -> void: for i in 3: fin(g, Vector3(0, 0.05 - i * 0.03, 0), Vector3(0, 0.02 - i * 0.03, 0), Vector3(0, 0.07 - i * 0.045, 0.1), c.lerp(Color.WHITE, 0.4)), Vector3(0, -0.02, 0.05))
static func blobfish(b: Beast) -> void: # it has had enough
	var c := Color(0.98, 0.7, 0.68)
	piece(b, "body", func(g: Geo) -> void:
		g.ball("skin", Vector3(0, 0.24, 0.05), Vector3(0.44, 0.34, 0.42), 7, 11, 0.03, 4, 1.5, c); g.ball("skin", Vector3(0, 0.12, -0.04), Vector3(0.5, 0.17, 0.42), 5, 11, 0.03, 5, 1.5, c * 0.94); g.tube("skin", [Vector3(0, 0.18, 0.4), Vector3(0, 0.12, 0.8)], [0.22, 0.05], 7, 1, c * 0.92)
		g.tube("skin", [Vector3(0, 0.4, -0.32), Vector3(0, 0.27, -0.46), Vector3(0, 0.16, -0.47)], [0.05, 0.1, 0.085], 7, 1, c * Color(1.05, 0.92, 0.92)) # the nose hangs down over
		g.tube("skin", [Vector3(-0.32, 0.03, -0.3), Vector3(-0.18, 0.13, -0.42), Vector3(0, 0.15, -0.44), Vector3(0.18, 0.13, -0.42), Vector3(0.32, 0.03, -0.3)], [0.035, 0.04, 0.042, 0.04, 0.035], 6, 1, c * Color(0.86, 0.66, 0.7)) # a very long frown
		for s in [-1.0, 1.0]:
			g.ball("white", Vector3(s * 0.17, 0.37, -0.29), Vector3(0.052, 0.058, 0.04), 4, 7); g.ball("white", Vector3(s * 0.165, 0.355, -0.322), Vector3(0.028, 0.034, 0.018), 3, 6, 0, 1, 1, Color(0.05, 0.04, 0.08)); g.tube("skin", [Vector3(s * 0.1, 0.44, -0.29), Vector3(s * 0.24, 0.39, -0.27)], [0.024, 0.026], 5, 1, c * 0.88))
	for s in [-1.0, 1.0]: limb(b, "fin%d" % int(s), func(g: Geo) -> void: g.quad("skin", Vector3.ZERO, Vector3(s * 0.2, 0.0, -0.05), Vector3(s * 0.24, -0.05, 0.16), Vector3(0, -0.02, 0.16), Vector3(0, -9, 0), Vector2.ONE, c * 0.86), Vector3(s * 0.42, 0.14, 0.02))
	limb(b, "tail", func(g: Geo) -> void: fin(g, Vector3.ZERO, Vector3(0, 0.16, 0.2), Vector3(0, -0.08, 0.22), c * 0.88, "skin"), Vector3(0, 0.12, 0.76))
