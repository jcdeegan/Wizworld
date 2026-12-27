class_name Staffs
# Builds a staff from its description, for your hand and for the workshop.
const SHAFTS := ["Crooked", "Straight", "Twisted", "Thorny", "Bone", "Knotted"]
const HEADS := ["Claw", "Crook", "Ring", "Crescent", "Antlers", "Cage", "Bare"]
const WOODS := ["8a6246", "5a3c2c", "c09a68", "3a3238", "e4d8c4", "7a3a34", "5c7a54", "6a5a8c"]
const GEMS := ["66f2d8", "ff6a3c", "8cf06a", "b48cff", "ffd860", "78b4ff", "ff80b4", "f4f4ff"]
const PARTS := ["feather", "shell", "antler", "crystal", "bell", "oldkey", "skull", "ribbon", "ring", "thorn", "eyeball", "star", "bone", "moonbell", "glowcap", "mushroom", "fiber", "stone", "berry"]
const BASE := -1.0
const TOP := 0.42
static func blank() -> Dictionary:
	return {"name": "", "energy": "storm", "shaft": 0, "head": 0, "wood": WOODS[0], "gem": GEMS[0], "thick": 0.4, "bend": 0.4, "size": 0.4, "parts": []}
static func radius(s: Dictionary) -> float: return lerpf(0.022, 0.05, s.thick)
static func mid(s: Dictionary, y: float) -> Vector3:
	var k: float = s.bend * (0.09 if s.shaft != 1 else 0.05)
	return Vector3(sin(y * 4.3 + 0.6) * k, y, cos(y * 3.1) * k * 0.5)
const BUMPS := [0.8, 1.0, 1.05, 0.95, 1.0, 0.95, 1.05, 1.0, 1.1, 1.3]
static func girth(s: Dictionary, y: float, a := 0.0) -> float: # how far the wood really reaches at this height, in this direction
	var r := radius(s)
	var z: float = lerpf(0.75, 1.5, s.size)
	if y > TOP + 0.005: # the top. Flat ones are wide one way and thin the other
		if s.head == 6 or y > TOP + 0.36 * z: return 0.0
		var w: float = [0.085 * z + r, 0.30 * z, 0.15 * z + r, 0.15 * z + r, 0.2 * z + r, 0.1 * z + r * 0.5][s.head]
		var d: float = w if s.head in [0, 5] else maxf(0.055 * z, r)
		return lerpf(r * 1.3, w * d / sqrt(pow(d * cos(a), 2) + pow(w * sin(a), 2)), smoothstep(TOP, TOP + 0.08 * z, y))
	var i := clampf((y - BASE) / (TOP - BASE), 0, 1) * 9.0
	match int(s.shaft):
		2: return r * 1.48
		5: return r * lerpf(1.5 if int(i) % 3 == 1 else 0.85, 1.5 if (int(i) + 1) % 3 == 1 else 0.85, i - int(i))
		4:
			for k in [-0.98, -0.55, -0.1, 0.38]:
				if absf(y - k) < r * 1.3: return r * 1.7
	return r * lerpf(BUMPS[int(i)], BUMPS[mini(int(i) + 1, 9)], i - int(i))
static var clouds := {}
static func cloud(k: String) -> PackedVector3Array: # the corners of a part, once each
	if not clouds.has(k):
		var seen := {}
		for m in part(k):
			for i in m.get_surface_count():
				for v in m.surface_get_arrays(i)[Mesh.ARRAY_VERTEX]: seen[v.snappedf(0.004)] = true
		clouds[k] = PackedVector3Array(seen.keys())
	return clouds[k]
static func core(s: Dictionary, p: Dictionary) -> Array: # three balls that stand for a part, to keep parts out of each other
	var t := at(s, p)
	var tall := 0.0
	var fat := 0.0
	for v in cloud(p.k): tall = maxf(tall, v.y); fat = maxf(fat, maxf(absf(v.x), absf(v.z)))
	return [t * Vector3(0, tall * 0.15, 0), t * Vector3(0, tall * 0.5, 0), t * Vector3(0, tall * 0.85, 0), maxf(fat * 0.62, 0.018) * p.s]
static func clash(a: Array, b: Array) -> bool:
	for i in 3:
		for j in 3:
			if a[i].distance_to(b[j]) < a[3] + b[3]: return true
	return false
static func tidy(s: Dictionary, last := -1) -> void: # nudge parts apart. The one you are dragging makes way for the others
	var order := range(s.parts.size())
	if last >= 0 and last < s.parts.size(): order.erase(last); order.append(last)
	var done := []
	for i in order:
		var p: Dictionary = s.parts[i]
		var h: float = p.h
		var a: float = p.a
		for q in 90: # look in a widening ring round where you put it
			var ring := (q + 5) / 6
			var turn := q * 1.047 + ring * 0.5
			p.h = clampf(h + (sin(turn) * ring * 0.03 if q else 0.0), BASE + 0.05, maxf(h, TOP - 0.02)); p.a = a + (cos(turn) * ring * 0.28 if q else 0.0)
			var c := core(s, p)
			if not done.any(func(o): return clash(o, c)): break
			if q == 89: p.h = h; p.a = a
		done.append(core(s, p))
const FLAT := ["feather", "shell", "oldkey", "ribbon", "ring", "star", "skull", "bell", "bone"] # these lie along the staff, face out
static func fresh(k: String, h: float, a: float) -> Dictionary:
	var f := k in FLAT
	return {"k": k, "h": h, "a": a, "t": -1.35 if k == "bell" else 1.35 if f else (0.15 if k in ["eyeball", "stone"] else 0.6), "r": PI if f else 0.0, "s": 1.0}
static func at(s: Dictionary, p: Dictionary) -> Transform3D: # where a part sits
	var out := Vector3(cos(p.a), 0, sin(p.a))
	var grow := (out * cos(p.t) + Vector3.UP * sin(p.t)).normalized()
	var side := out.cross(Vector3.UP).normalized()
	var b := Basis(side, grow, side.cross(grow)).rotated(grow, p.r)
	b = b.scaled(Vector3.ONE * p.s)
	var pts := cloud(p.k)
	var h: float = p.h
	if h <= TOP or s.head == 6: # keep the whole thing below the top
		var up := 0.0
		for v in pts: up = maxf(up, (b * v).y)
		h = minf(h, TOP - up) if up < 0.6 else h
	var root := mid(s, h)
	var off := 0.0
	for v in pts: # push it out until no corner is inside the wood
		var q := b * v
		var m := root + q - mid(s, h + q.y)
		var g := girth(s, h + q.y, p.a) - 0.003
		var across := m.x * side.x + m.z * side.z
		if absf(across) < g: off = maxf(off, sqrt(g * g - across * across) - (m.x * out.x + m.z * out.z))
	return Transform3D(b, root + out * off)

static func build(s: Dictionary, opts := {}) -> Node3D:
	var n := Node3D.new()
	var w := opts.duplicate()
	w["tint"] = Color(s.wood)
	var g := Geo.new()
	var r := radius(s)
	var m := "pale" if s.shaft == 4 else "hair" # a pale grain, so any wood colour works
	if s.shaft == 4: w["tint"] = Color(s.wood).lerp(Color.WHITE, 0.5)
	var pts := []
	var rad := []
	for i in 10:
		var y := lerpf(BASE, TOP, i / 9.0)
		pts.append(mid(s, y))
		rad.append(r * ([0.8, 1.0, 1.05, 0.95, 1.0, 0.95, 1.05, 1.0, 1.1, 1.3][i] if s.shaft != 5 else (1.5 if i % 3 == 1 else 0.85)))
	if s.shaft == 2:
		for k in 2:
			var q := []
			for i in 22:
				var y := lerpf(BASE, TOP, i / 21.0)
				q.append(mid(s, y) + Vector3(cos(i * 0.9 + k * PI), 0, sin(i * 0.9 + k * PI)) * r * 0.75)
			var qr := []
			qr.resize(22); qr.fill(r * 0.72); g.tube(m, q, qr, 4, 5)
	else: g.tube(m, pts, rad, 6, 3)
	if s.shaft == 3:
		for i in 11:
			var y := lerpf(BASE + 0.25, TOP - 0.05, i / 10.0)
			var o := Vector3(cos(i * 2.4), 0.5, sin(i * 2.4))
			if s.parts.any(func(p): return absf(p.h + 0.06 * p.s - y) < 0.05 + 0.1 * p.s and absf(wrapf(p.a - i * 2.4, -PI, PI)) < 1.0): continue # room for what you attached
			g.tube(m, [mid(s, y), mid(s, y) + o * (r + 0.055)], [r * 0.5, 0.002], 3)
	if s.shaft == 4:
		for y in [-0.98, -0.55, -0.1, 0.38]: g.ball(m, mid(s, y), Vector3(1.7, 1.2, 1.7) * r, 3, 6)
	var z: float = lerpf(0.75, 1.5, s.size)
	var t := mid(s, TOP)
	var c := t + Vector3(0, 0.15 * z, 0)
	var claw := maxf(0.085 * z, 0.05 * z + r * 0.75 + 0.006) # fingers never touch the gem
	match int(s.head):
		0:
			for i in 4:
				var d := Vector3(cos(TAU * i / 4 + 0.4), 0, sin(TAU * i / 4 + 0.4))
				g.tube(m, [t, t + d * claw + Vector3(0, 0.08 * z, 0), t + d * claw + Vector3(0, 0.21 * z, 0), t + d * 0.025 * z + Vector3(0, 0.3 * z, 0)], [r * 0.75, r * 0.65, r * 0.5, 0.005], 4)
		1:
			var q := [t]
			var qr := [r * 1.2]
			for i in 15:
				var a := -PI / 2 + i * 0.52
				var ro := lerpf(0.15 * z, maxf(0.055 * z + r * 0.4, 0.07 * z), i / 14.0)
				q.append(t + Vector3(0.15 * z, 0.13 * z, 0) + Vector3(-cos(a + PI / 2) * ro, sin(a + PI / 2) * ro, 0)); qr.append(r * lerpf(1.0, 0.35, i / 14.0))
			g.tube(m, q, qr, 5, 3); c = t + Vector3(0.15 * z, 0.13 * z, 0)
		2:
			var q := []
			var qr := []
			for i in 15:
				q.append(c + Vector3(sin(TAU * i / 14.0), -cos(TAU * i / 14.0), 0) * 0.15 * z); qr.append(r * 0.6)
			g.tube(m, q, qr, 5, 3)
		3:
			var q := []
			var qr := []
			for i in 13:
				var a := lerpf(-2.3, 2.3, i / 12.0)
				q.append(c + Vector3(sin(a), -cos(a), 0) * 0.15 * z); qr.append(r * (0.12 + 0.95 * cos(a / 2.35 * PI / 2)))
			g.tube(m, q, qr, 5, 2)
		4:
			for k in [-1.0, 1.0]:
				g.tube(m, [t, t + Vector3(k * 0.12, 0.09, 0) * z, t + Vector3(k * 0.17, 0.23, 0.03) * z, t + Vector3(k * 0.12, 0.38, 0.05) * z], [r * 0.8, r * 0.65, r * 0.5, 0.004], 4)
				g.tube(m, [t + Vector3(k * 0.13, 0.11, 0) * z, t + Vector3(k * 0.25, 0.19, -0.05) * z], [r * 0.45, 0.004], 4); g.tube(m, [t + Vector3(k * 0.17, 0.23, 0.03) * z, t + Vector3(k * 0.28, 0.32, 0.0) * z], [r * 0.4, 0.004], 4)
		5:
			for i in 5:
				var d := Vector3(cos(TAU * i / 5), 0, sin(TAU * i / 5))
				g.tube(m, [t, c + d * 0.1 * z + Vector3(0, -0.06 * z, 0), c + d * 0.1 * z + Vector3(0, 0.07 * z, 0), c + Vector3(0, 0.17 * z, 0)], [r * 0.6, r * 0.32, r * 0.32, r * 0.5], 4)
	Kit.show_mesh(g.mesh(w), n)
	if s.head != 6:
		var j := Geo.new()
		j.ball("white", c, Vector3(0.05, 0.08, 0.05) * z, 2, 5)
		var go := opts.duplicate()
		go["glow"] = 1.0; go["tint"] = Color(s.gem)
		Kit.show_mesh(j.mesh(go), n)
	for p in s.parts:
		for x in part(p.k, opts):
			var q := Kit.show_mesh(x, n)
			q.transform = at(s, p)
	var tip := Node3D.new()
	tip.name = "tip"; tip.position = c; n.add_child(tip)
	return n

# every part grows up from its own origin, about 15 cm tall
static func part(k: String, opts := {}) -> Array:
	var g := Geo.new() # tinted by corner colour
	var f := Geo.new() # glowing bits
	match k:
		"feather":
			g.tube("white", [Vector3.ZERO, Vector3(0.01, 0.2, 0)], [0.005, 0.002], 3)
			for s in [-1.0, 1.0]: g.quad("hair", Vector3(0, 0.03, 0), Vector3(s * 0.035, 0.07, 0.006), Vector3(s * 0.03, 0.17, 0.006), Vector3(0.012, 0.22, 0), Vector3(0, 0.1, -1), Vector2.ONE, Color(0.35, 0.55, 0.9) if s < 0 else Color(0.55, 0.75, 1.0))
		"shell":
			for i in 7:
				var a := lerpf(-1.1, 1.1, i / 6.0)
				g.tube("pale", [Vector3.ZERO, Vector3(sin(a) * 0.06, cos(a) * 0.06, 0.025), Vector3(sin(a) * 0.1, cos(a) * 0.1, 0.0)], [0.012, 0.02, 0.014], 4, 1, Color(1.15, 0.85, 0.75) if i % 2 else Color(1.0, 0.66, 0.58))
		"antler":
			g.tube("pale", [Vector3.ZERO, Vector3(0.03, 0.09, 0), Vector3(0.02, 0.2, 0.02), Vector3(-0.02, 0.28, 0.02)], [0.018, 0.016, 0.011, 0.003], 4, 1, Color(0.9, 0.75, 0.52)); g.tube("pale", [Vector3(0.03, 0.09, 0), Vector3(0.1, 0.16, 0)], [0.012, 0.002], 4, 1, Color(0.9, 0.75, 0.52)); g.tube("pale", [Vector3(0.025, 0.17, 0.01), Vector3(0.08, 0.25, 0.03)], [0.01, 0.002], 4, 1, Color(0.9, 0.75, 0.52))
		"crystal":
			for i in 4:
				var d := Vector3(cos(i * 1.9) * 0.05, 0.1 + 0.04 * (i % 2), sin(i * 1.9) * 0.05) * (1.0 if i else 1.4)
				f.tube("white", [Vector3.ZERO, d * 0.75, d], [0.012, 0.02, 0.002], 5, 1, Color(0.72, 0.42, 1.0) * (0.7 + 0.12 * i))
		"bell":
			g.tube("teeth", [Vector3(0, 0, 0), Vector3(0, 0.02, 0)], [0.012, 0.012], 5); g.tube("teeth", [Vector3(0, 0.02, 0), Vector3(0, 0.05, 0), Vector3(0, 0.1, 0), Vector3(0, 0.13, 0)], [0.012, 0.04, 0.05, 0.072], 7); g.ball("iron", Vector3(0, 0.13, 0), Vector3.ONE * 0.022, 3, 5, 0, 1, 1, Color(2, 1.6, 1))
		"oldkey":
			var q := []
			for i in 9: q.append(Vector3(sin(TAU * i / 8), cos(TAU * i / 8), 0) * 0.035 + Vector3(0, 0.035, 0))
			g.tube("iron", q, [0.009, 0.009, 0.009, 0.009, 0.009, 0.009, 0.009, 0.009, 0.009], 4, 1, Color(3, 3, 3.2)); g.tube("iron", [Vector3(0, 0.07, 0), Vector3(0, 0.2, 0)], [0.009, 0.009], 4, 1, Color(3, 3, 3.2)); g.box("iron", Vector3(0.025, 0.19, 0), Vector3(0.045, 0.014, 0.012), Vector3.ZERO, Color(3, 3, 3.2)); g.box("iron", Vector3(0.02, 0.16, 0), Vector3(0.035, 0.014, 0.012), Vector3.ZERO, Color(3, 3, 3.2))
		"skull":
			g.ball("pale", Vector3(0, 0.06, 0), Vector3(0.045, 0.05, 0.05), 4, 6); g.tube("pale", [Vector3(0, 0.05, 0.03), Vector3(0, 0.03, 0.15)], [0.028, 0.002], 4)
			for s in [-1.0, 1.0]: g.ball("white", Vector3(s * 0.034, 0.068, 0.025), Vector3(0.016, 0.018, 0.016), 3, 5, 0, 1, 1, Color(0.06, 0.03, 0.05))
		"ribbon":
			for s in [-1.0, 1.0]:
				g.tri("white", Vector3(0, 0.02, 0), Vector3(s * 0.09, 0.075, 0.01), Vector3(s * 0.09, -0.02, 0.01), Vector2.ZERO, Vector2.ONE, Vector2.ONE, Vector3(0, 0, -1), Color(0.85, 0.2, 0.3) * (1.0 if s > 0 else 0.8)); g.quad("white", Vector3(0, 0.02, 0.0), Vector3(s * 0.02, 0.02, 0), Vector3(s * 0.07, -0.16, 0.02), Vector3(s * 0.035, -0.14, 0.02), Vector3(0, 0, -1), Vector2.ONE, Color(0.72, 0.16, 0.26))
			g.ball("white", Vector3(0, 0.02, 0.005), Vector3.ONE * 0.02, 3, 5, 0, 1, 1, Color(1, 0.4, 0.5))
		"ring":
			var q := []
			var qr := []
			for i in 13:
				q.append(Vector3(sin(TAU * i / 12), 1.0 + cos(TAU * i / 12), 0) * 0.055); qr.append(0.011)
			g.tube("teeth", q, qr, 4); f.ball("white", Vector3(0, 0.125, 0), Vector3(0.02, 0.026, 0.02), 2, 5, 0, 1, 1, Color(0.35, 0.95, 0.8))
		"thorn": g.tube("bark", [Vector3.ZERO, Vector3(0.0, 0.07, 0.01), Vector3(0.045, 0.16, 0.0)], [0.03, 0.02, 0.001], 5, 1, Color(1.2, 0.8, 1.0))
		"eyeball":
			g.ball("pale", Vector3(0, 0.05, 0), Vector3.ONE * 0.05, 5, 8, 0, 1, 1, Color(1.1, 1.05, 1.0)); g.ball("white", Vector3(0, 0.078, 0.0), Vector3(0.03, 0.025, 0.03), 4, 7, 0, 1, 1, Color(0.3, 0.65, 0.38)); g.ball("white", Vector3(0, 0.094, 0.0), Vector3(0.015, 0.012, 0.015), 3, 6, 0, 1, 1, Color(0.04, 0.02, 0.04))
		"star":
			for i in 5:
				var a := TAU * i / 5
				for zz in [-1.0, 1.0]:
					var o := Vector3(0, 0.08, 0)
					f.quad("white", o + Vector3(0, 0, zz * 0.025), o + Vector3(sin(a - 0.63), cos(a - 0.63), 0) * 0.034, o + Vector3(sin(a), cos(a), 0) * 0.085, o + Vector3(sin(a + 0.63), cos(a + 0.63), 0) * 0.034, o, Vector2.ONE, Color(1, 0.86, 0.4) * (1.0 if i % 2 else 0.85))
		"bone": g.tube("pale", [Vector3.ZERO, Vector3(0, 0.16, 0)], [0.014, 0.014], 4); g.ball("pale", Vector3(0.012, 0.17, 0), Vector3.ONE * 0.02, 3, 5); g.ball("pale", Vector3(-0.012, 0.17, 0), Vector3.ONE * 0.02, 3, 5)
		"moonbell": g.tube("leaf_oak", [Vector3.ZERO, Vector3(0.01, 0.1, 0), Vector3(0.04, 0.13, 0)], [0.007, 0.006, 0.006], 3); f.tube("white", [Vector3(0.04, 0.13, 0), Vector3(0.06, 0.11, 0), Vector3(0.07, 0.07, 0)], [0.01, 0.03, 0.045], 5, 1, Color(0.72, 0.76, 1.0))
		"glowcap", "mushroom":
			for i in 3:
				var o := Vector3(cos(i * 2.1) * 0.02, 0, sin(i * 2.1) * 0.02) * float(i > 0)
				var h := 0.08 - i * 0.02
				g.tube("pale", [o, o * 1.8 + Vector3(0, h, 0)], [0.009, 0.008], 4); (f if k == "glowcap" else g).ball("white", o * 1.8 + Vector3(0, h, 0), Vector3(0.036, 0.026, 0.036) * (1.0 - i * 0.2), 3, 6, 0, 1, 1, Color(0.35, 0.95, 0.82) if k == "glowcap" else Color(0.68, 0.36, 0.22))
		"fiber":
			for i in 6: g.tube("white", [Vector3.ZERO, Vector3(cos(i * 1.05) * 0.03, 0.12, sin(i * 1.05) * 0.03), Vector3(cos(i * 1.05) * 0.07, 0.17 + 0.02 * (i % 2), sin(i * 1.05) * 0.07)], [0.006, 0.005, 0.001], 3, 1, Color(0.72, 0.66, 0.36))
		"stone": g.ball("rock", Vector3(0, 0.03, 0), Vector3(0.05, 0.04, 0.045), 3, 6, 0.2, 3, 1)
		"berry":
			for i in 5: g.ball("white", Vector3(cos(i * 1.3) * 0.028, 0.02 + 0.017 * i, sin(i * 1.3) * 0.028), Vector3.ONE * 0.021, 3, 5, 0, 1, 1, Color(0.72, 0.14, 0.3))
	var out := []
	if g.parts: out.append(g.mesh(opts))
	if f.parts:
		var o := opts.duplicate()
		o["glow"] = 0.85; out.append(f.mesh(o))
	return out
