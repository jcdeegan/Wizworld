class_name Oldtown
# Places where people used to live: towns, roadside pubs, mills, graveyards and lighthouses. Nobody is home, and nothing is ever explained.
# A town is a handful of separate buildings round a well, so that each one can stand on its own bit of hill. Names are SUGGESTED.
# These stand next to whatever relics.gd put in a patch, never instead of it, so older worlds keep everything they had.
const STEP := 200000 # a patch's extra buildings are kept under cell + (STEP * n, 0)
const TOWNLAND := [Biomes.FIELDS, Biomes.REDWOOD, Biomes.OVERGROWN, Biomes.SNOWPINE, Biomes.BEAN, Biomes.DESERT]
const LONE := {Biomes.FIELDS: [["mill", 24], ["pub", 9]], Biomes.REDWOOD: [["pub", 12], ["graveyard", 14]], Biomes.OVERGROWN: [["graveyard", 26], ["mill", 8]], Biomes.SNOWPINE: [["pub", 16], ["graveyard", 12]], Biomes.BEAN: [["mill", 16]], Biomes.DESERT: [["pub", 16], ["graveyard", 10]], Biomes.JUNGLE: [["graveyard", 10]], Biomes.FUNGI: [["graveyard", 12]]} # chance in a hundred
# walls, their colour, roof, its colour, beams
const LOOKS := {Biomes.FIELDS: ["pale", Color(1.0, 0.95, 0.84), "roof_wood", Color(0.95, 0.88, 0.76), true], Biomes.REDWOOD: ["wall_wood", Color(0.82, 0.74, 0.7), "roof_wood", Color(0.8, 0.75, 0.72), false], Biomes.OVERGROWN: ["oldbrick", Color(0.95, 1.0, 0.9), "roof_stone", Color(0.8, 0.95, 0.8), false],
	Biomes.SNOWPINE: ["wall_wood", Color(0.86, 0.86, 0.92), "roof_stone", Color(1.15, 1.2, 1.3), false], Biomes.BEAN: ["pale", Color(1.05, 0.86, 0.66), "roof_brick", Color(0.95, 0.85, 0.75), true], Biomes.DESERT: ["pale", Color(1.12, 0.92, 0.68), "planks", Color(0.9, 0.82, 0.7), false]}

# ---------- where ----------
static func first_town(bio: Biomes) -> Vector2i: # one is always within reach of where you fell
	if bio.first_town == Biomes.NOWHERE:
		var best := 1e9
		for i in range(-4, 5):
			for j in range(-4, 5):
				var c := Vector2i(i, j); var d := bio.middle(c).length()
				if d > 380.0 and d < best and bio.cell(c)[1] in TOWNLAND: best = d; bio.first_town = c
		if bio.first_town == Biomes.NOWHERE: bio.first_town = Vector2i(77777, 0)
	return bio.first_town
static func rank(bio: Biomes, c: Vector2i) -> int: return -1 if c == first_town(bio) else absi(hash([bio.sd, c, 88])) if bio.cell(c)[1] in TOWNLAND and bio.middle(c).length() > 300.0 else 1 << 62
static func wants(bio: Biomes, c: Vector2i) -> String: # asked on the main thread
	var k: int = bio.cell(c)[1]
	if k == Biomes.HELL or bio.middle(c).length() < 200.0: return ""
	if k in TOWNLAND: # never two towns close together: it stays mostly wilderness
		var mine := rank(bio, c); var first := mine < 1 << 62
		for i in range(-2, 3):
			for j in range(-2, 3): first = first and (i == 0 and j == 0 or rank(bio, c + Vector2i(i, j)) > mine)
			if not first: break
		if first: return "town"
	var h := absi(hash([bio.sd, c, 90])) % 100
	if (k == Biomes.BEACH or k in Biomes.MILD + Biomes.COLD + Biomes.HOT and k != Biomes.ICELAKE and Biomes.SIDES.any(func(o): return bio.climate(c + o) > 1)) and absi(hash([bio.sd, c, 91])) % 100 < 20: return "lighthouse"
	for q in LONE.get(k, []):
		if h < q[1]: return q[0]
		h -= q[1]
	return ""
static func plan(c: Vector2i, what: String, sd: int, me: Array, near: Array, bio: Biomes, old: Dictionary) -> Dictionary: # on another thread. key -> plan
	var out := {}; var r := RandomNumberGenerator.new(); r.seed = hash([sd, c, 92])
	var taken := [old] if old else []
	if what != "town":
		var q := spot(what, r, me[0], 62.0, 0.0, Vector2.INF, me[1], near, bio, taken)
		if q: put(out, c, 1, q, sd, me[1])
		return out
	var mid := Vector2.INF; var flat := 9.0 # the levelest open place
	for t in 30:
		var p: Vector2 = me[0] + Vector2.from_angle(r.randf() * TAU) * 46.0 * sqrt(r.randf()); var lo := 1e9; var hi := -1e9
		for o in [Vector2.ZERO, Vector2(24, 0), Vector2(-24, 0), Vector2(0, 24), Vector2(0, -24), Vector2(12, 12), Vector2(-12, -12)]:
			var s := bio.sample(p.x + o.x, p.y + o.y, near); lo = minf(lo, s[0]) if s[3] == me[1] else -99.0; hi = maxf(hi, s[0])
			if lo < 1.2: break
		if lo < 1.2 or hi - lo > flat or old and Vector2(old.p.x, old.p.z).distance_to(p) < old.half.length() + 16.0: continue
		flat = hi - lo; mid = p
	if mid == Vector2.INF: return out
	var sq := spot("square", r, mid, 5.0, 0.0, Vector2.INF, me[1], near, bio, taken)
	if not sq: return out
	mid = Vector2(sq.p.x, sq.p.z); taken.append(sq); var n := 2; var ways := []
	for k in ["pub", "cottage", "cottage", "mill", "cottage", "graveyard", "cottage", "cottage", "cottage"].slice(0, r.randi_range(7, 9)):
		var a: float = {"pub": 11.0, "mill": 24.0, "graveyard": 26.0}.get(k, 13.0); var q := spot(k, r, mid, 42.0 if k != "pub" else 24.0, a, mid, me[1], near, bio, taken)
		if not q: continue
		taken.append(q); put(out, c, n, q, sd, me[1]); q.town = c; n += 1
		ways.append(Vector2(q.p.x, q.p.z) + Vector2(0, q.half.y + 0.6).rotated(-q.yaw))
	if n < 5: return {} # too steep for a town
	put(out, c, 1, sq, sd, me[1]); sq.ways = ways; sq.town = c; sq.reach = 50.0
	return out
static func put(out: Dictionary, c: Vector2i, n: int, q: Dictionary, sd: int, land: int) -> void:
	q.cell = c + Vector2i(STEP * n, 0); q.seed = hash([sd, q.cell, 41]); q.land = land; out[q.cell] = q
static func spot(kind: String, r: RandomNumberGenerator, mid: Vector2, wide: float, least: float, face: Vector2, land: int, near: Array, bio: Biomes, taken: Array) -> Dictionary:
	var k: Array = Relics.KINDS[kind]; var half := Vector2(k[2], k[3]); var out := {}; var best: float = k[4]
	for t in 46:
		var p := mid + Vector2.from_angle(r.randf() * TAU) * lerpf(least, wide, sqrt(r.randf())); var yaw := r.randf() * TAU
		if face != Vector2.INF: var d := face - p; yaw = atan2(d.x, d.y) + r.randf_range(-0.22, 0.22)
		if taken.any(func(q): return Vector2(q.p.x, q.p.z).distance_to(p) < q.half.length() * 0.86 + half.length() * 0.86 + 1.6): continue
		var lo := 1e9; var hi := -1e9
		for i in 9:
			var o: Vector2 = p + (Vector2((i * 4 + 4) % 9 % 3 - 1, (i * 4 + 4) % 9 / 3 - 1) * half).rotated(-yaw); var s := bio.sample(o.x, o.y, near)
			lo = minf(lo, s[0]); hi = maxf(hi, s[0])
			if s[3] != land or lo < k[5] or hi > k[6] or hi - lo >= best: lo = -1e9; break
		if lo < -1e8: continue
		if kind == "lighthouse": # the sea has to be right there
			var wet := 0
			for i in 8: var o := p + Vector2.from_angle(i * TAU / 8) * 26.0; wet += int(bio.sample(o.x, o.y, near)[0] < -0.8)
			if wet < 2: continue
		best = hi - lo; out = {"kind": kind, "p": Vector3(p.x, 0, p.y), "yaw": yaw, "half": half, "on": "land"}
		if best < 0.9 or kind in ["cottage", "lighthouse"]: break
	return out

# ---------- bits they share ----------
static func climb(w: Works, foot: Vector3, top: float, face: Vector3) -> void: # a ladder against nothing in particular. You step off the way you face
	var side := Vector3(-face.z, 0, face.x); var o := foot + face * 0.42
	w.soft(func() -> void:
		for s in [-0.3, 0.3]: w.g.tube("bark", [o + side * s, Vector3(o.x, top + 0.75, o.z) + side * s], [0.05, 0.045], 5, 6)
		for i in int((top - foot.y + 0.5) / 0.38): w.g.tube("bark", [o + side * 0.32 + Vector3(0, 0.25 + i * 0.38, 0), o - side * 0.32 + Vector3(0, 0.25 + i * 0.38 + w.r.randf_range(-0.03, 0.03), 0)], [0.035, 0.035], 4))
	w.ladders.append([foot, Vector3(foot.x, top + 0.08, foot.z), face])
static func storey(w: Works, m: String, y: float, R: float, hole: Vector2, col := Color.WHITE) -> void: # boards in a round room, with a way through
	var x := -R + 0.3
	while x < R - 0.2:
		var z := sqrt(maxf(R * R - x * x, 0.01)); var c := col * w.r.randf_range(0.85, 1.05)
		if absf(x - hole.x) < 0.85:
			for q in [[-z, hole.y - 0.8], [hole.y + 0.8, z]]: if q[1] - q[0] > 0.1: w.box(m, Vector3(x, y - 0.06, (q[0] + q[1]) / 2), Vector3(0.6, 0.12, q[1] - q[0]), Vector3.ZERO, c)
		else: w.box(m, Vector3(x, y - 0.06, 0), Vector3(0.6, 0.12, z * 2), Vector3.ZERO, c)
		x += 0.6
static func lamp_post(w: Works, x: float, z: float, lit: bool) -> void:
	var y: float = w.ground.call(x, z); var g := w.g
	g.tube("iron", [Vector3(x, y - 0.5, z), Vector3(x, y + 0.3, z), Vector3(x, y + 0.35, z), Vector3(x + w.r.randf_range(-0.12, 0.12), y + 2.7, z)], [0.13, 0.11, 0.06, 0.05], 6, 3, Color(1.5, 1.5, 1.6)); var o := Vector3(x, y + 2.95, z)
	w.soft(func() -> void:
		g.ball("white*glow" if lit else "panesold", o, Vector3(0.13, 0.17, 0.13), 3, 6, 0, 1, 1, Color(1.5, 1.0, 0.45) if lit else Color.WHITE); g.tube("iron", [o + Vector3(0, 0.18, 0), o + Vector3(0, 0.38, 0)], [0.24, 0.02], 6, 1, Color(1.5, 1.5, 1.6)); g.tube("iron", [o - Vector3(0, 0.26, 0), o - Vector3(0, 0.18, 0)], [0.05, 0.17], 6, 1, Color(1.5, 1.5, 1.6))
		for i in 4: var d := Vector3(cos(i * PI / 2 + 0.78), 0, sin(i * PI / 2 + 0.78)) * 0.19; g.tube("iron", [o + d - Vector3(0, 0.2, 0), o + d * 1.1 + Vector3(0, 0.2, 0)], [0.012, 0.012], 3, 1, Color(1.5, 1.5, 1.6)))
	if lit: w.lamps.append([o, Color(1.1, 0.68, 0.32), 9.0])
static func bottle(w: Works, p: Vector3, c: Color) -> void: w.soft(func() -> void: w.g.tube("pale", [p, p + Vector3(0, 0.17, 0), p + Vector3(0, 0.22, 0), p + Vector3(0, 0.3, 0)], [0.045, 0.045, 0.018, 0.018], 5, 1, c))
static func round_table(w: Works, p: Vector3) -> void:
	w.g.tube("oldplanks", [p + Vector3(0, 0.68, 0), p + Vector3(0, 0.76, 0)], [0.6, 0.6], 9, 0.2, Color(0.8, 0.62, 0.48)); w.g.cap("oldplanks", p + Vector3(0, 0.76, 0), 0.6, 9, p, Color(0.95, 0.75, 0.58)); w.g.tube("bark", [p, p + Vector3(0, 0.1, 0), p + Vector3(0, 0.7, 0)], [0.32, 0.08, 0.07], 6, 1)
static func stool(w: Works, p: Vector3, down := false) -> void: # some fell over
	var b := Basis(Vector3(cos(p.x * 5), 0, sin(p.x * 5)), PI / 2) if down else Basis.IDENTITY; var o := p + Vector3(0, 0.2 if down else 0.0, 0)
	w.soft(func() -> void:
		w.g.tube("bark", [o + b * Vector3(0, 0.46, 0), o + b * Vector3(0, 0.52, 0)], [0.2, 0.2], 7, 0.2, Color(1.5, 1.2, 0.95)); w.g.cap("oldplanks", o + b * Vector3(0, 0.525, 0), 0.2 if not down else 0.001, 7, o, Color(0.95, 0.75, 0.58))
		for i in 3: w.g.tube("bark", [o + b * Vector3(cos(i * 2.1) * 0.19, 0, sin(i * 2.1) * 0.19), o + b * Vector3(cos(i * 2.1) * 0.11, 0.48, sin(i * 2.1) * 0.11)], [0.025, 0.025], 4, 1))
static func webs(w: Works, X: float, Z: float, H: float) -> void: w.soft(func() -> void:
	for q in [[-X, -Z, 1, 1], [X, Z, -1, -1], [X, -Z, -1, 1]]: w.g.tri("tuft", Vector3(q[0], H, q[1]), Vector3(q[0] + q[2] * 0.9, H - 0.05, q[1]), Vector3(q[0], H - 0.2, q[1] + q[3] * 0.9), Vector2.ZERO, Vector2(1, 0), Vector2(0, 1), Vector3.ZERO, Color(1.6, 1.6, 1.7)))
static func beams(w: Works, a: Vector3, b: Vector3, H: float, out: float) -> void: # the timber you see in the plaster
	var u := (b - a).normalized(); var o := Vector3.UP.cross(u) * out; var yaw := atan2(-u.z, u.x); var far := a.distance_to(b); var c := Color(0.85, 0.72, 0.62)
	w.soft(func() -> void:
		for y in [0.1, H - 0.1]: w.box("bark", (a + b) / 2 + o + Vector3(0, y, 0), Vector3(far + 0.2, 0.2, 0.09), Vector3(0, yaw, 0), c)
		for s in [0.0, 1.0]: w.box("bark", a.lerp(b, s) + o + Vector3(0, H / 2, 0), Vector3(0.2, H, 0.09), Vector3(0, yaw, 0), c))
static func chimney(w: Works, x: float, z: float, top: float) -> void:
	w.box("wall_stone", Vector3(x, top / 2, z), Vector3(1.1, top, 0.7), Vector3.ZERO, Color(0.9, 0.88, 0.85)); w.box("wall_stone", Vector3(x, top + 0.08, z), Vector3(1.3, 0.2, 0.9), Vector3.ZERO, Color(0.75, 0.74, 0.72))

static func cottage(w: Works) -> void:
	var L: Array = LOOKS.get(w.land, LOOKS[Biomes.FIELDS]); var X := w.r.randf_range(2.9, 3.7); var Z := w.r.randf_range(2.6, 3.3); var H := w.r.randf_range(2.5, 2.8); var m: String = L[0]; var gone := w.r.randf() < 0.34 # this one lost its roof
	w.pad("wall_stone", 0, 0, X * 2 + 0.35, Z * 2 + 0.35, 5.0, Color.WHITE * 0.85); w.floor_("oldplanks", 0, 0.015, 0, X * 2 - 0.2, Z * 2 - 0.2, Color(0.9, 0.78, 0.66))
	var a := Vector3(-X, 0, Z); var b := Vector3(X, 0, Z); var c := Vector3(X, 0, -Z); var d := Vector3(-X, 0, -Z); var side := 1.0 if w.r.randf() < 0.5 else -1.0; var dx := X + side * X * 0.3 # the door is a little to one side
	var door := [dx - 0.52, dx + 0.52, 0.0, 2.1]; var fw := [dx - side * X * 0.95 - 0.5, dx - side * X * 0.95 + 0.5, 0.95, 1.95]; var win := [Z - 0.55, Z + 0.55, 0.95, 1.95]
	w.wall(m, a, b, H, 0.22, [door, fw] if side < 0 else [fw, door], L[1]); w.wall(m, b, c, H, 0.22, [win], L[1]); w.wall(m, c, d, H if not gone else H * 0.72, 0.22, [], L[1]); w.wall(m, d, a, H, 0.22, [win], L[1])
	w.gate(a, b, door, "planks"); w.pane(a, b, fw, "panes" if w.r.randf() < 0.5 else "panesold"); w.pane(b, c, win); w.pane(d, a, win, "panesold")
	if w.r.randf() < 0.5: w.boards(d, a, win, 3)
	if w.r.randf() < 0.4: w.boards(a, b, fw, 2)
	if L[4]: for q in [[a, b], [b, c], [d, a]]: beams(w, q[0], q[1], H, -0.13)
	if w.land == Biomes.DESERT: # flat, with the beams sticking out
		for i in 5: w.g.tube("bark", [Vector3(-X - 0.4, H - 0.05, -Z + 0.4 + i * (Z * 2 - 0.8) / 4), Vector3(X + 0.4, H - 0.05, -Z + 0.4 + i * (Z * 2 - 0.8) / 4)], [0.09, 0.09], 5, 5)
		for i in 9: if not gone or i % 3: w.box("planks", Vector3(-X + (i + 0.5) * X * 2 / 9, H + 0.08, 0), Vector3(X * 2 / 9 - 0.02, 0.1, Z * 2 + 0.2), Vector3.ZERO, L[3] * w.r.randf_range(0.8, 1.0))
	else: w.gable(L[2], -X, X, -Z, Z, H, 1.9, 0.4, m, L[3], 0.62 if gone else 0.08)
	var hx := -side * X * 0.42; w.set_down("hearth", Vector3(hx, 0, -Z + 0.58)); chimney(w, hx, -Z - 0.3, H + (2.3 if not gone else 0.9))
	w.set_down("bed", Vector3(side * (X - 0.8), 0, -Z + 1.3)); w.set_down("table", Vector3(hx, 0, 0.7), 0.1 * side); w.set_down("chair", Vector3(hx + 0.95 * side, 0, 0.5), 1.4 * side)
	match w.r.randi() % 4:
		0: w.set_down("bookshelf", Vector3(side * 0.3, 0, -Z + 0.35)); w.bit("ribbon", Vector3(hx, 0.8, 0.7))
		1: w.set_down("barrel", Vector3(-side * (X - 0.55), 0, Z - 0.7)); w.bit("teapot", Vector3(hx, 0.8, 0.7))
		2: w.set_down("rug" if Kit.ITEMS.has("rug") else "bluerug", Vector3(side * 0.6, 0.02, 0.6)); w.bit("oldkey", Vector3(hx, 0.8, 0.7))
		3: w.set_down("crate", Vector3(-side * (X - 0.6), 0, Z - 0.7), 0.3); w.bit("oldboot", Vector3(side * 0.4, 0.05, 1.6))
	if gone: w.rubble(Vector3(side * 0.5, 0, -Z + 0.9), 1.0, 7, "roof_wood", 0.5); w.sapling(Vector3(side * 0.7, 0, -0.4), 3.2); w.fern(Vector3(hx * 0.3, 0.02, 1.8), 0.7)
	else: webs(w, X, Z, H)
	w.ivy(c, d, H, 0.4, 0.2, "leaf_oak" if w.land != Biomes.SNOWPINE else "leaf_pine", Color(0.75, 0.95, 0.6)) if w.land != Biomes.DESERT else null
	w.steps(dx - X, Z + 0.17, 1.5, "wall_stone", Color.WHITE * 0.9)
	w.trunk(Vector3(side * (X - 0.7), 0, Z - 1.3), -PI / 2 * side, [["torch", 0, 2], ["jam", 0, 1]]); w.house = not gone

static func pub(w: Works) -> void:
	var L: Array = LOOKS.get(w.land, LOOKS[Biomes.FIELDS]); var X := 5.4; var Z := 4.0; var H := 3.1; var m: String = L[0]; var g := w.g; var wood := Color(0.86, 0.62, 0.45)
	w.pad("wall_stone", 0, 0, X * 2 + 0.4, Z * 2 + 0.4, 6.0, Color.WHITE * 0.85); w.floor_("oldplanks", 0, 0.015, 0, X * 2 - 0.2, Z * 2 - 0.2, Color(0.85, 0.68, 0.54))
	var a := Vector3(-X, 0, Z); var b := Vector3(X, 0, Z); var c := Vector3(X, 0, -Z); var d := Vector3(-X, 0, -Z)
	var fl := [1.3, 3.3, 0.95, 2.2]; var fr := [7.5, 9.5, 0.95, 2.2]; var door := [4.7, 6.1, 0.0, 2.3]; var win := [3.2, 4.8, 1.0, 2.1]
	w.wall(m, a, b, H, 0.24, [fl, door, fr], L[1]); w.wall(m, b, c, H, 0.24, [win], L[1]); w.wall(m, c, d, H, 0.24, [], L[1]); w.wall(m, d, a, H, 0.24, [], L[1])
	w.gate(a, b, door, "planks"); w.pane(a, b, fl, "panesold", Color(1.3, 1.0, 0.6)); w.pane(a, b, fr, "panes", Color(1.3, 1.0, 0.6)); w.pane(b, c, win, "panesold"); w.boards(a, b, fr, 2)
	if L[4]: for q in [[a, b], [b, c], [d, a]]: beams(w, q[0], q[1], H, -0.14)
	w.gable(L[2], -X, X, -Z, Z, H, 3.1, 0.5, m, L[3], 0.05)
	# the loft: half a floor over the back, with a ladder
	for i in 12: w.box("oldplanks", Vector3(-X + 0.35 + i * 0.82, H + 0.02, -2.05), Vector3(0.8, 0.12, 3.7), Vector3.ZERO, wood * w.r.randf_range(0.85, 1.05))
	for x in [-3.4, 0.0, 3.4]: w.box("bark", Vector3(x, H - 0.12, 0), Vector3(0.22, 0.22, Z * 2), Vector3.ZERO, wood)
	g.tube("bark", [Vector3(-X + 0.3, H + 0.85, -0.2), Vector3(1.6, H + 0.85, -0.2)], [0.05, 0.05], 5, 6); for x in [-4.9, -2.8, -0.6, 1.6]: g.tube("bark", [Vector3(x, H, -0.2), Vector3(x, H + 0.9, -0.2)], [0.05, 0.045], 5)
	climb(w, Vector3(2.35, 0, 0.35), H + 0.08, Vector3(0, 0, -1))
	w.set_down("bed", Vector3(-3.2, H + 0.08, -1.9)); w.set_down("bed", Vector3(-1.0, H + 0.08, -1.9)); w.trunk(Vector3(1.0, H + 0.08, -2.8), 0.0, [["gold", 1, 4], ["snowglobe", 0, 1]], 2)
	# the bar
	w.box("planks", Vector3(-2.9, 0.52, -1.35), Vector3(4.4, 1.04, 0.45), Vector3.ZERO, wood * 0.8); w.box("planks", Vector3(-2.9, 1.09, -1.3), Vector3(4.7, 0.09, 0.72), Vector3.ZERO, wood * 1.25); g.tube("iron", [Vector3(-5.0, 0.2, -0.98), Vector3(-0.8, 0.2, -0.98)], [0.03, 0.03], 5, 6, Color(2.4, 1.9, 1.1))
	for y in [1.2, 1.75, 2.3]:
		w.box("planks", Vector3(-3.0, y, -Z + 0.3), Vector3(3.8, 0.06, 0.34), Vector3.ZERO, wood)
		for i in 11: if w.r.randf() < 0.72: bottle(w, Vector3(-4.75 + i * 0.35 + w.r.randf_range(-0.05, 0.05), y + 0.03, -Z + 0.32), [Color(0.35, 0.75, 0.4), Color(0.85, 0.5, 0.2), Color(0.45, 0.6, 0.9), Color(0.75, 0.25, 0.3), Color(0.8, 0.8, 0.7)][w.r.randi() % 5])
	for i in 3: # casks on their sides
		var o := Vector3(0.3 + i * 0.0, 0.45, -3.4 + i * 0.0) + Vector3(i * 0.95, 0, 0); g.tube("bark", [o + Vector3(0, 0, -0.45), o, o + Vector3(0, 0, 0.45)], [0.33, 0.42, 0.33], 9, 1, Color(1.5, 1.15, 0.9))
		w.soft(func() -> void: for e in [-0.3, 0.3]: g.tube("iron", [o + Vector3(0, 0, e - 0.03), o + Vector3(0, 0, e + 0.03)], [0.39, 0.39], 9, 1, Color(1.8, 1.7, 1.7)))
		g.ball("oldplanks", o + Vector3(0, 0, 0.45), Vector3(0.32, 0.32, 0.03), 3, 8, 0, 1, 1, wood); g.tube("iron", [o + Vector3(0, -0.15, 0.46), o + Vector3(0, -0.15, 0.6)], [0.03, 0.03], 4, 1, Color(2.4, 1.9, 1.1))
	for q in [[-4.4, -0.5, false], [-3.4, -0.45, false], [-2.3, -0.5, true], [-1.3, -0.5, false]]: stool(w, Vector3(q[0], 0, q[1]), q[2])
	for p in [Vector3(-3.6, 0, 2.1), Vector3(-0.2, 0, 1.5), Vector3(3.4, 0, 2.3)]:
		round_table(w, p)
		for i in 3: var t: float = i * 2.1 + p.x; stool(w, p + Vector3(cos(t), 0, sin(t)) * 0.95, w.r.randf() < 0.3)
		for i in 2: mug(w, p + Vector3(cos(i * 2.6 + p.x) * 0.3, 0.77, sin(i * 2.6 + p.x) * 0.3), 0.075, false)
	# a fire that never went out
	w.set_down("hearth", Vector3(X - 0.6, 0, -1.6), -PI / 2); chimney(w, X + 0.32, -1.6, H + 2.9); w.fires.append([Vector3(X - 0.75, 0.42, -1.6), 0.75]); w.lamps.append([Vector3(X - 1.3, 0.8, -1.6), Color(1.15, 0.58, 0.22), 11.0])
	w.set_down("chair", Vector3(3.3, 0, -1.2), PI / 2 + 0.3); w.set_down("chair", Vector3(3.4, 0, -2.6), PI / 2 - 0.3)
	# the sign: no words, everybody knew what it was
	var s := Vector3(-1.6, 3.35, Z + 0.15)
	w.soft(func() -> void:
		g.tube("iron", [s, s + Vector3(0, 0, 1.3)], [0.035, 0.03], 5, 2, Color(1.6, 1.5, 1.5)); g.tube("iron", [s - Vector3(0, 0.5, 0), s + Vector3(0, 0, 0.7)], [0.025, 0.025], 4, 1, Color(1.6, 1.5, 1.5))
		for z in [0.35, 1.1]: g.tube("iron", [s + Vector3(0, 0, z), s + Vector3(0, -0.2, z)], [0.012, 0.012], 3, 1)
		w.box("planks", s + Vector3(0.0, -0.68, 0.72), Vector3(0.08, 0.95, 1.05), Vector3(0, 0, 0.07), wood * 1.1)
		for e in [-1.0, 1.0]: mug(w, s + Vector3(e * 0.09, -0.98, 0.72), 0.2, true))
	w.set_down("bench", Vector3(3.2, w.ground.call(3.2, Z + 0.9), Z + 0.9)); w.set_down("barrel", Vector3(-4.6, w.ground.call(-4.6, Z + 0.75), Z + 0.75))
	webs(w, X, Z, H); w.steps(0, Z + 0.18, 2.0, "wall_stone", Color.WHITE * 0.9); w.ivy(d, a, H, 0.4, 0.2, "leaf_oak" if w.land != Biomes.SNOWPINE else "leaf_pine", Color(0.75, 0.95, 0.6)) if w.land != Biomes.DESERT else null
	w.trunk(Vector3(-4.7, 0, -2.6), PI / 2, [["cider", 2, 5], ["torch", 1, 3]], 1); w.bit("shipbottle", Vector3(-1.7, 1.14, -1.3)); w.bit("ring", Vector3(3.4, 0.79, 2.2)); w.bit("cider", Vector3(-3.7, 0.79, 2.3)); w.house = true
static func mug(w: Works, p: Vector3, s: float, full: bool) -> void: w.soft(func() -> void:
	w.g.tube("oldplanks", [p, p + Vector3(0, s * 2.1, 0)], [s, s * 1.05], 7, 0.5, Color(1.25, 0.8, 0.35) if full else Color(0.9, 0.7, 0.5)); w.g.tube("iron", [p + Vector3(0, s * 1.7, s), p + Vector3(0, s * 1.6, s * 1.75), p + Vector3(0, s * 0.7, s * 1.7), p + Vector3(0, s * 0.45, s)], [s * 0.16, s * 0.16, s * 0.16, s * 0.16], 4, 1, Color(2, 1.8, 1.5))
	if full: for i in 5: w.g.ball("pale", p + Vector3(cos(i * 1.3) * s * 0.6, s * 2.2, sin(i * 1.3) * s * 0.6), Vector3.ONE * s * 0.5, 3, 5, 0, 1, 1, Color(1.3, 1.28, 1.2)))

static func mill(w: Works) -> void:
	var g := w.g; var stone := "ashlar" if w.land != Biomes.DESERT else "pale"; var D := 2.3; var TOP := 9.2; var wood := Color(0.86, 0.68, 0.52)
	w.mound("wall_stone", 0, 0, 7.6, 7.6, 5.0, Color.WHITE * 0.8); w.floor_("oldplanks", 0, 0.02, 0, 4.4, 4.4, wood)
	w.shell(stone, [[3.4, 0.0], [3.25, D], [3.05, 4.4], [2.75, 7.0], [2.5, TOP]], 12, D, Color(1.05, 1.02, 0.95), Vector3.ONE, Vector2(9, 5))
	w.gate(Vector3(-0.88, 0, 3.26), Vector3(0.88, 0, 3.26), [0.0, 1.76, 0.0, D], "planks"); w.box("bark", Vector3(0, D + 0.06, 3.2), Vector3(2.2, 0.24, 0.4), Vector3.ZERO, wood)
	for q in [[PI / 2, 2.9], [-PI / 2, 2.9], [PI * 0.8, 6.0], [-PI * 0.28, 6.2]]: # small windows, drawn on both sides
		var R := lerpf(3.42, 2.6, q[1] / TOP); var n := Vector3(sin(q[0]), 0, cos(q[0])); w.soft(func() -> void: for e in [-0.12, 0.06]: w.box("panesold", n * (R * 0.966 + e) + Vector3(0, q[1], 0), Vector3(0.75, 0.95, 0.05), Vector3(0, q[0], 0)))
	storey(w, "oldplanks", 4.4, 2.95, Vector2(1.3, -0.5), wood); climb(w, Vector3(1.3, 0, -0.1), 4.4, Vector3(0, 0, -1))
	# the works
	g.tube("bark", [Vector3(-0.7, 0.9, -0.5), Vector3(-0.7, TOP + 0.4, -0.5)], [0.16, 0.16], 8, 6, wood)
	for q in [[0.35, 0.85, 0.35], [0.72, 0.8, 0.28]]: g.tube("rock", [Vector3(-0.7, q[0], -0.5), Vector3(-0.7, q[0] + q[2], -0.5)], [q[1], q[1]], 12, 0.4, Color(1.2, 1.18, 1.12)); g.cap("rock", Vector3(-0.7, q[0] + q[2], -0.5), q[1], 12, Vector3(-0.7, 0, -0.5), Color(1.25, 1.2, 1.15))
	w.box("planks", Vector3(-0.7, 0.18, -0.5), Vector3(2.1, 0.36, 2.1), Vector3.ZERO, wood)
	for y in [5.6, 8.1]: # great wooden wheels with teeth
		var rad := 1.05 if y < 6 else 0.75; g.tube("oldplanks", [Vector3(-0.7, y, -0.5), Vector3(-0.7, y + 0.16, -0.5)], [rad, rad], 14, 0.3, wood); g.cap("oldplanks", Vector3(-0.7, y + 0.16, -0.5), rad, 14, Vector3(-0.7, 0, -0.5), wood); g.cap("oldplanks", Vector3(-0.7, y, -0.5), rad, 14, Vector3(-0.7, 20, -0.5), wood)
		w.soft(func() -> void: for i in 14: var t := TAU * i / 14; w.box("bark", Vector3(-0.7 + cos(t) * (rad + 0.06), y + 0.08, -0.5 + sin(t) * (rad + 0.06)), Vector3(0.14, 0.14, 0.09), Vector3(0, -t, 0), wood * 1.2))
	for i in 5: var p := Vector3([-2.3, -1.9, -2.4, 1.9, 2.2][i], 0.28 if i != 2 else 0.8, [0.8, 1.4, 1.15, 1.3, 0.7][i]); g.ball("sail", p, Vector3(0.36, 0.34, 0.3), 4, 7, 0.08, i, 1, Color(0.95, 0.88, 0.72)); g.tube("sail", [p + Vector3(0, 0.28, 0), p + Vector3(0.03, 0.44, 0)], [0.08, 0.12], 5, 0.2, Color(0.9, 0.82, 0.66))
	w.soft(func() -> void: g.ball("pale", Vector3(-0.7, 0.36, 0.75), Vector3(0.7, 0.1, 0.45), 3, 8, 0.1, 3, 1, Color(1.25, 1.22, 1.15))) # flour
	# the cap and the sails, which still go round when there is wind
	g.tube("roof_wood", [Vector3(0, TOP - 0.15, 0), Vector3(0, TOP + 0.9, 0), Vector3(0, TOP + 2.5, 0)], [2.85, 2.1, 0.06], 12, 4, Color(0.85, 0.78, 0.72)); g.tube("bark", [Vector3(0, TOP + 0.35, 0), Vector3(0, TOP + 0.35, 3.35)], [0.17, 0.15], 7, 2, wood)
	var s := Geo.new(); var torn := w.r.randi() % 4
	s.ball("bark", Vector3(0, 0, 0.1), Vector3(0.32, 0.32, 0.26), 4, 7, 0, 1, 1, wood)
	for i in 4:
		var u := Vector3(cos(i * PI / 2 + 0.4), sin(i * PI / 2 + 0.4), 0); var v := Vector3(-u.y, u.x, 0)
		s.tube("bark", [u * 0.2, u * 5.7], [0.11, 0.06], 5, 5, wood); s.tube("bark", [u * 1.2 + v * 1.15, u * 5.6 + v * 1.15], [0.035, 0.035], 4, 4, wood)
		for j in 9: if i != torn or j < 5: s.tube("bark", [u * (1.2 + j * 0.55), u * (1.2 + j * 0.55) + v * 1.17], [0.03, 0.03], 4, 1, wood)
		for j in 4: if w.r.randf() < (0.25 if i == torn else 0.8): var p := u * (1.2 + j * 1.1) + Vector3(0, 0, -0.05); s.quad("sail", p + v * 0.08, p + v * 1.13, p + v * 1.13 + u * 1.06, p + v * 0.08 + u * 1.06, Vector3(0, 0, -9), Vector2(0.6, 0.6), Color(1.0, 0.94, 0.82) * w.r.randf_range(0.85, 1.05))
	w.spins.append([Vector3(0, TOP + 0.35, 3.35), 0.55, s])
	w.steps(0, 3.83, 2.0, "wall_stone", Color.WHITE * 0.9); w.fern(Vector3(3.9, w.ground.call(3.9, 1.2), 1.2), 0.9); w.fern(Vector3(-3.8, w.ground.call(-3.8, -1.4), -1.4), 1.0); w.rubble(Vector3(-3.6, w.ground.call(-3.6, 2.4), 2.4), 0.8, 5, "wall_stone", 0.5)
	w.set_down("bed", Vector3(-0.5, 4.4, 1.75), PI / 2); w.set_down("chair", Vector3(1.8, 4.4, 1.3), 2.2)
	w.trunk(Vector3(-1.9, 4.4, 1.0), PI / 2, [["cake", 0, 1], ["fiber", 3, 8], ["rope", 1, 3]], 2); w.bit("chinacat", Vector3(1.6, 4.45, 1.9)); w.bit("feather", Vector3(1.9, 0.62, 1.2)); w.house = true

static func graveyard(w: Works) -> void:
	var g := w.g; var X := 8.2; var Z := 7.6; var gr := w.ground; var iron := Color(1.5, 1.5, 1.7)
	var up := func(x: float, z: float) -> Vector3: return Vector3(x, gr.call(x, z), z)
	for q in [[Vector2(-X, Z), Vector2(-1.3, Z)], [Vector2(1.3, Z), Vector2(X, Z)], [Vector2(X, Z), Vector2(X, -Z)], [Vector2(X, -Z), Vector2(-X, -Z)], [Vector2(-X, -Z), Vector2(-X, Z)]]: # an iron fence over the bumps
		var n := ceili(q[0].distance_to(q[1]) / 1.55)
		for i in n:
			var p: Vector2 = q[0].lerp(q[1], float(i) / n); var e: Vector2 = q[0].lerp(q[1], float(i + 1) / n); var a: Vector3 = up.call(p.x, p.y); var b: Vector3 = up.call(e.x, e.y)
			w.box("wall_stone", a + Vector3(0, 0.45, 0), Vector3(0.36, 1.5, 0.36), Vector3.ZERO, Color.WHITE * w.r.randf_range(0.8, 1.0)) if i % 3 == 0 else null
			if w.r.randf() < 0.12: continue # a panel is missing
			w.block((a + b) / 2, Vector3(maxf(absf(b.x - a.x), 0.12), 1.25, maxf(absf(b.z - a.z), 0.12)))
			w.soft(func() -> void:
				for y in [0.3, 1.0]: g.tube("iron", [a + Vector3(0, y, 0), b + Vector3(0, y, 0)], [0.03, 0.03], 4, 1, iron)
				for j in 5: var v := a.lerp(b, (j + 0.5) / 5) + Vector3(w.r.randf_range(-0.03, 0.03), 0, 0); g.tube("iron", [v - Vector3(0, 0.1, 0), v + Vector3(0, 1.12, 0), v + Vector3(0, 1.3, 0)], [0.018, 0.018, 0.002], 3, 1, iron))
	for x in [-1.3, 1.3]: var p: Vector3 = up.call(x, Z); w.box("wall_stone", p + Vector3(0, 1.0, 0), Vector3(0.5, 2.8, 0.5)); w.box("wall_stone", p + Vector3(0, 2.5, 0), Vector3(0.66, 0.2, 0.66), Vector3.ZERO, Color.WHITE * 0.85)
	var gy: float = maxf(gr.call(-1.3, Z), gr.call(1.3, Z)); w.soft(func() -> void: g.tube("iron", range(9).map(func(i): return Vector3(-1.3 * cos(i * PI / 8), gy + 2.5 + 0.8 * sin(i * PI / 8), Z)), range(9).map(func(_i): return 0.05), 5, 3, iron); g.ball("iron", Vector3(0, gy + 3.45, Z), Vector3(0.13, 0.2, 0.13), 3, 6, 0, 1, 1, iron))
	# the stones
	for i in 5:
		for j in 4:
			var x := -6.4 + i * 3.2 + w.r.randf_range(-0.35, 0.35); var z := 5.2 - j * 2.7 + w.r.randf_range(-0.3, 0.3)
			if absf(x) < 1.1 or absf(x) < 2.6 and z < -1.4 or w.r.randf() < 0.14: continue
			stone(w, up.call(x, z), w.r.randi() % 6, i * 7 + j)
	# where the rich ones went
	w.pad("wall_stone", 0, -4.9, 4.0, 4.2, 5.0, Color.WHITE * 0.85); var a := Vector3(-1.7, 0, -3.1); var b := Vector3(1.7, 0, -3.1); var c := Vector3(1.7, 0, -6.7); var d := Vector3(-1.7, 0, -6.7)
	w.wall("ashlar", a, b, 2.6, 0.3, [[1.05, 2.35, 0.0, 2.15]]); w.wall("ashlar", b, c, 2.6, 0.3); w.wall("ashlar", c, d, 2.6, 0.3); w.wall("ashlar", d, a, 2.6, 0.3); w.gate(a, b, [1.05, 2.35, 0.0, 2.15], "iron")
	w.gable("roof_stone", -1.7, 1.7, -6.7, -3.1, 2.6, 1.1, 0.3, "ashlar", Color(0.85, 0.9, 0.85)); for x in [-1.35, 1.35]: g.tube("pale", [Vector3(x, 0, -2.75), Vector3(x, 2.5, -2.75)], [0.17, 0.15], 8, 2, Color(0.95, 0.96, 0.9))
	w.box("pale", Vector3(0.2, 0.4, -5.8), Vector3(2.0, 0.8, 0.9), Vector3.ZERO, Color(0.8, 0.83, 0.78)); w.box("pale", Vector3(0.32, 0.86, -5.76), Vector3(2.15, 0.14, 1.0), Vector3(0, 0.12, 0), Color(0.92, 0.94, 0.88)); w.steps(0, -2.8, 1.8, "wall_stone", Color.WHITE * 0.85)
	w.trunk(Vector3(-1.15, 0, -4.3), PI / 2, [["gold", 1, 3], ["bone", 2, 4], ["moonbell", 0, 2]], 2)
	# a tree that died standing
	var t: Vector3 = up.call(5.6, -5.0); g.tube("bark", [t - Vector3(0, 0.5, 0), t + Vector3(0.1, 1.6, 0), t + Vector3(-0.2, 3.2, 0.1), t + Vector3(0.3, 4.8, 0)], [0.5, 0.34, 0.26, 0.1], 7, 4, Color(0.7, 0.68, 0.7))
	w.soft(func() -> void: for i in 7: var o := t + Vector3(0, 2.0 + i * 0.38, 0); var e := Vector3(cos(i * 2.2), 0.55, sin(i * 2.2)) * (1.9 - i * 0.16); g.tube("bark", [o, o + e * 0.6 + Vector3(0, 0.1, 0), o + e + Vector3(0, 0.5, 0)], [0.14, 0.08, 0.015], 4, 2, Color(0.7, 0.68, 0.7)))
	for q in [[-1.0, 6.4], [-5.0, 3.6], [1.0, -2.2], [3.6, 0.9]]: # somebody keeps lighting the candles
		var p: Vector3 = up.call(q[0], q[1]); w.soft(func() -> void: for i in 3: g.tube("pale", [p + Vector3(cos(i * 2.1) * 0.12, -0.05, sin(i * 2.1) * 0.12), p + Vector3(cos(i * 2.1) * 0.12, 0.12 + i * 0.06, sin(i * 2.1) * 0.12)], [0.045, 0.04], 5, 1, Color(1.1, 1.05, 0.88)))
		w.fires.append([p + Vector3(cos(4.2) * 0.12, 0.33, sin(4.2) * 0.12), 0.16]); w.lamps.append([p + Vector3(0, 0.5, 0), Color(0.85, 0.5, 0.2), 4.5])
	for i in 7: w.fern(up.call(w.r.randf_range(-7.4, 7.4), w.r.randf_range(-6.8, 6.8)), w.r.randf_range(0.4, 0.8), Color(0.85, 0.95, 0.7))
	w.bit("skull", up.call(-3.1, 1.6) + Vector3(0, 0.05, 0)); w.bit(["ring", "bell", "eyeball"][w.r.randi() % 3], Vector3(0.6, 0.95, -5.7)); w.bit("whiteflower", up.call(-6.2, 4.4) + Vector3(0, 0.05, 0.3))
static func stone(w: Works, p: Vector3, kind: int, i: int) -> void:
	var g := w.g; var m: String = ["pale", "rock", "ashlar"][i % 3]; var col := Color(0.82, 0.86, 0.8) * w.r.randf_range(0.85, 1.1); var lean := Vector3(w.r.randf_range(-0.16, 0.1), w.r.randf_range(-0.15, 0.15), w.r.randf_range(-0.13, 0.13)); var b := Basis.from_euler(lean)
	match kind:
		0, 1, 2: # a slab with a round top
			var tall := w.r.randf_range(0.75, 1.1); w.box(m, p + b * Vector3(0, tall / 2 - 0.15, 0), Vector3(0.78, tall + 0.3, 0.16), lean, col)
			w.soft(func() -> void:
				for e in [0.08, -0.08]: for k in 6: var u := Vector3(cos(k * PI / 6) * 0.39, sin(k * PI / 6) * 0.3, 0); var v := Vector3(cos((k + 1) * PI / 6) * 0.39, sin((k + 1) * PI / 6) * 0.3, 0); var o := Vector3(0, tall, e); g.tri(m, p + b * o, p + b * (o + u), p + b * (o + v), Vector2(0.5, 0.5), Vector2(0.9, 0.5), Vector2(0.5, 0.9), p + b * Vector3(0, tall, 0), col)
				for k in 6: var u := Vector3(cos(k * PI / 6) * 0.39, tall + sin(k * PI / 6) * 0.3, 0); var v := Vector3(cos((k + 1) * PI / 6) * 0.39, tall + sin((k + 1) * PI / 6) * 0.3, 0); var o := Vector3(0, 0, 0.08); g.quad(m, p + b * (u - o), p + b * (v - o), p + b * (v + o), p + b * (u + o), p + b * Vector3(0, tall, 0), Vector2(0.2, 0.2), col * 0.9)
				var f := Vector3(0, tall * 0.72, 0.087); g.quad("mark%d" % (i % 5), p + b * (f + Vector3(-0.2, -0.2, 0)), p + b * (f + Vector3(0.2, -0.2, 0)), p + b * (f + Vector3(0.2, 0.2, 0)), p + b * (f + Vector3(-0.2, 0.2, 0)), p + b * Vector3(0, tall * 0.7, -1), Vector2.ONE, Color(0.35, 0.36, 0.34)))
		3: # one that ends in a point
			w.box(m, p + Vector3(0, 0.1, 0), Vector3(0.7, 0.5, 0.7), Vector3.ZERO, col * 0.9); g.tube(m, [p + b * Vector3(0, 0.3, 0), p + b * Vector3(0, 1.7, 0), p + b * Vector3(0, 1.95, 0)], [0.3, 0.2, 0.01], 4, 1, col)
		4: # a wizard's hat, in stone
			w.box(m, p + Vector3(0, 0.12, 0), Vector3(0.8, 0.5, 0.8), Vector3.ZERO, col * 0.9); g.tube(m, [p + Vector3(0, 0.4, 0), p + Vector3(0, 0.46, 0)], [0.42, 0.4], 9, 0.3, col); g.cap(m, p + Vector3(0, 0.46, 0), 0.4, 9, p, col); g.tube(m, [p + Vector3(0, 0.46, 0), p + b * Vector3(0.02, 0.85, 0), p + b * Vector3(0.14, 1.2, 0)], [0.25, 0.14, 0.01], 8, 1, col)
		5: # broken off, the rest lies in front of it
			w.box(m, p + b * Vector3(0, 0.1, 0), Vector3(0.78, 0.5, 0.16), lean, col); w.box(m, p + Vector3(0.1, 0.05, 0.6), Vector3(0.76, 0.14, 0.62), Vector3(0.1, lean.y * 2, 0.06), col * 0.95)
	w.soft(func() -> void: g.ball("dirt", p + Vector3(0, -0.12, 1.0), Vector3(0.5, 0.26, 0.95), 4, 8, 0.05, i, 1, Color(0.85, 0.82, 0.75)) if kind != 5 else null)

static func square(w: Works) -> void: # the middle of a town: a well, lamps, a cart, and what is left of the streets
	var g := w.g; var gr := w.ground; var at := func(x: float, z: float) -> Vector3: return Vector3(x, gr.call(x, z), z)
	w.mound("wall_stone", 0, 0, 3.6, 3.6, 3.0, Color.WHITE * 0.85)
	for i in 10: var t := TAU * i / 10; for y in 3: w.box("wall_stone", Vector3(cos(t + y * 0.31) * 0.95, 0.15 + y * 0.29, sin(t + y * 0.31) * 0.95), Vector3(0.32, 0.29, 0.62), Vector3(0, -t - y * 0.31, 0), Color.WHITE * w.r.randf_range(0.8, 1.1), 1.0)
	w.disc("water", 0, 0.42, 0, 1.6, 1.6, Color(0.25, 0.4, 0.45)); w.block(Vector3(0, 0, 0), Vector3(1.4, 0.9, 1.4))
	for x in [-1.05, 1.05]: g.tube("bark", [Vector3(x, 0, 0), Vector3(x, 2.3, 0)], [0.09, 0.08], 6, 2)
	g.tube("bark", [Vector3(-1.15, 1.75, 0), Vector3(1.3, 1.75, 0)], [0.08, 0.08], 7, 2); g.tube("iron", [Vector3(1.3, 1.75, 0), Vector3(1.3, 1.45, 0), Vector3(1.55, 1.45, 0)], [0.03, 0.03, 0.03], 4, 1, Color(1.6, 1.5, 1.5))
	for s in [-1.0, 1.0]: w.box("roof_wood", Vector3(0, 2.5, s * 0.5), Vector3(2.9, 0.08, 1.25), Vector3(s * 0.6, 0, 0.03), Color(0.8, 0.76, 0.7))
	w.soft(func() -> void: g.tube("pale", [Vector3(0.1, 1.7, 0), Vector3(0.12, 1.12, 0)], [0.018, 0.018], 4, 2, Color(0.8, 0.7, 0.5)); g.tube("bark", [Vector3(0.12, 0.8, 0), Vector3(0.12, 1.12, 0)], [0.14, 0.18], 8, 0.5, Color(1.4, 1.1, 0.85)))
	# streets: from the well to every door
	var sd := 5
	for q in w.ways:
		var far: float = q.length(); var way: Vector2 = q / far; var side := Vector2(-way.y, way.x); var d := 2.3; var bend := w.r.randf_range(-1.6, 1.6)
		while d < far:
			var m: Vector2 = way * d + side * sin(d / far * PI) * bend
			for j in 3:
				sd += 1
				if w.r.randf() < 0.24: continue # weeds got the rest
				var p := m + side * (j - 1) * 0.62 + way * w.r.randf_range(-0.12, 0.12); w.soft(func() -> void: Yard.slab(g, at.call(p.x, p.y), w.r.randf_range(0.28, 0.4), sd, gr))
			d += 0.74
		if far > 9.0: var p: Vector2 = way * far * 0.5 + side * (1.7 + absf(bend)) * signf(bend); if not w.ways.any(func(e): return e.distance_to(p) < 5.0): lamp_post(w, p.x, p.y, w.r.randf() < 0.6)
	# a cart nobody came back for
	var o: Vector3 = at.call(3.6, 2.6) + Vector3(0, 0.62, 0); var b := Basis.from_euler(Vector3(0.0, 0.5, -0.16)); var e := Vector3(0.0, 0.5, -0.16); var wood := Color(0.92, 0.72, 0.54)
	w.box("planks", o, Vector3(2.2, 0.1, 1.15), e, wood); for s in [-1.0, 1.0]: w.box("planks", o + b * Vector3(0, 0.22, s * 0.56), Vector3(2.2, 0.36, 0.06), e, wood * 0.9); g.tube("bark", [o + b * Vector3(1.0, -0.05, s * 0.42), o + b * Vector3(2.5, -0.1, s * 0.36)], [0.05, 0.04], 5, 2, wood)
	for s in [-1.0, 1.0]:
		var h: Vector3 = o + b * Vector3(-0.35, -0.12, s * 0.68); w.soft(func() -> void:
			var rim := range(13).map(func(i): return h + b * Vector3(cos(i * TAU / 12), sin(i * TAU / 12), 0) * 0.52); g.tube("bark", rim, rim.map(func(_q): return 0.05), 4, 6, wood)
			for i in 6: g.tube("bark", [h, h + b * Vector3(cos(i * TAU / 6), sin(i * TAU / 6), 0) * 0.52], [0.03, 0.025], 4, 1, wood))
	w.g.ball("sail", o + b * Vector3(-0.5, 0.3, 0.1), Vector3(0.36, 0.28, 0.32), 4, 7, 0.08, 4, 1, Color(0.95, 0.88, 0.72)); w.g.ball("sail", o + b * Vector3(0.25, 0.28, -0.15), Vector3(0.34, 0.26, 0.3), 4, 7, 0.08, 6, 1, Color(0.9, 0.82, 0.68))
	w.set_down("bench", at.call(-3.4, 1.8), 1.0); w.set_down("bench", at.call(-1.4, -3.7), 0.2)
	# a board full of notices in letters nobody can read
	var n: Vector3 = at.call(-3.9, -2.4); for x in [-0.8, 0.8]: g.tube("bark", [n + Vector3(x, -0.4, 0), n + Vector3(x, 2.1, 0)], [0.07, 0.06], 5, 2)
	w.box("planks", n + Vector3(0, 1.45, 0), Vector3(1.9, 1.05, 0.08), Vector3.ZERO, wood); w.box("roof_wood", n + Vector3(0, 2.1, 0.08), Vector3(2.2, 0.07, 0.5), Vector3(0.25, 0, 0), Color(0.8, 0.76, 0.7))
	w.soft(func() -> void: for i in 6:
		var p := n + Vector3(-0.62 + (i % 3) * 0.6 + w.r.randf_range(-0.06, 0.06), 1.68 - (i / 3) * 0.47, 0.055 + i * 0.002); var u := Vector3(0.19, w.r.randf_range(-0.04, 0.04), 0); var v := Vector3(0, 0.2, 0); g.quad("pale", p - u - v, p + u - v, p + u + v, p - u + v, p - Vector3(0, 0, 1), Vector2.ONE, Color(1.15, 1.05, 0.82)); p.z += 0.02; g.quad("mark%d" % (i % 5), p - u * 0.7 - v * 0.7, p + u * 0.7 - v * 0.7, p + u * 0.7 + v * 0.7, p - u * 0.7 + v * 0.7, p - Vector3(0, 0, 1), Vector2.ONE, Color(0.3, 0.22, 0.2)))
	w.bit("mapscrap", n + Vector3(0.4, 0.05, 0.6)); w.bit("woodduck", at.call(-3.4, 1.8) + Vector3(0, 0.62, 0))

const LENS := Vector3(0, 15.5, 0) # the light itself
static func lighthouse(w: Works) -> void:
	var g := w.g; var D := 2.3; var R := [[3.3, 0.0], [3.15, D], [2.95, 5.0], [2.75, 7.5], [2.55, 10.0], [2.4, 12.0], [2.3, 14.0]]; var white := Color(1.18, 1.16, 1.1); var red := Color(1.05, 0.36, 0.3)
	w.mound("wall_stone", 0, 0, 7.6, 7.6, 6.0, Color.WHITE * 0.85); w.floor_("tiles", 0, 0.02, 0, 4.4, 4.4)
	for i in 6: # white and red all the way up
		var y0: float = R[i][1]; var y1: float = R[i + 1][1]; var col := white if i % 2 == 0 else red
		for k in 12:
			if k == 0 and i == 0: continue
			var a := TAU * (k - 0.5) / 12; var b := TAU * (k + 0.5) / 12; var p := func(t: float, r_: float, y: float) -> Vector3: return Vector3(sin(t) * r_, y, cos(t) * r_)
			g.quad("pale", p.call(a, R[i][0], y0), p.call(b, R[i][0], y0), p.call(b, R[i + 1][0], y1), p.call(a, R[i + 1][0], y1), Vector3(0, (y0 + y1) / 2, 0), Vector2(0.8, 1.2), col * (0.94 + 0.06 * ((k * 5) % 3)))
	w.gate(Vector3(-0.85, 0, 3.16), Vector3(0.85, 0, 3.16), [0.0, 1.7, 0.0, D], "planks"); w.box("wall_stone", Vector3(0, D + 0.08, 3.12), Vector3(2.2, 0.26, 0.42))
	for q in [[1.4, 3.4], [-1.9, 6.2], [2.6, 8.8], [0.3, 11.2]]: var r_ := lerpf(3.3, 2.3, q[1] / 14.0); var n := Vector3(sin(q[0]), 0, cos(q[0])); w.soft(func() -> void: for e in [-0.13, 0.06]: w.box("panesold", n * (r_ * 0.966 + e) + Vector3(0, q[1], 0), Vector3(0.6, 0.9, 0.05), Vector3(0, q[0], 0)))
	# three ladders, one floor at a time
	storey(w, "oldplanks", 5.0, 2.85, Vector2(1.3, -0.6)); climb(w, Vector3(1.3, 0, -0.2), 5.0, Vector3(0, 0, -1))
	storey(w, "oldplanks", 10.0, 2.45, Vector2(-1.1, 0.6)); climb(w, Vector3(-1.1, 5.0, 0.2), 10.0, Vector3(0, 0, 1))
	storey(w, "oldplanks", 14.0, 3.2, Vector2(1.0, -0.6)); climb(w, Vector3(1.0, 10.0, -0.2), 14.0, Vector3(0, 0, -1))
	# the gallery
	g.tube("iron", [Vector3(0, 13.6, 0), Vector3(0, 13.95, 0)], [2.35, 3.2], 16, 1, Color(1.5, 1.5, 1.6))
	for i in 16: var t := TAU * i / 16; var u := TAU * (i + 1) / 16; var a := Vector3(sin(t) * 3.1, 14, cos(t) * 3.1); var b := Vector3(sin(u) * 3.1, 14, cos(u) * 3.1); w.block((a + b) / 2, Vector3(0.1, 1.05, 1.22), (t + u) / 2 + PI / 2 + PI / 2 - PI / 2); w.soft(func() -> void: g.tube("iron", [a, a + Vector3(0, 1.05, 0)], [0.03, 0.03], 4, 1, Color(1.6, 1.6, 1.7)); for y in [0.55, 1.05]: g.tube("iron", [a + Vector3(0, y, 0), b + Vector3(0, y, 0)], [0.03, 0.03], 4, 1, Color(1.6, 1.6, 1.7)))
	for i in 6: var t := TAU * i / 6; var o := Vector3(sin(t) * 1.75, 14, cos(t) * 1.75); g.tube("iron", [o, o + Vector3(0, 2.5, 0)], [0.06, 0.06], 5, 2, Color(1.6, 1.6, 1.7))
	g.tube("roof_brick", [Vector3(0, 16.45, 0), Vector3(0, 17.2, 0), Vector3(0, 18.1, 0)], [2.2, 1.3, 0.08], 12, 2, Color(1.0, 0.8, 0.75)); g.cap("oldplanks", Vector3(0, 16.46, 0), 2.18, 12, Vector3(0, 20, 0), Color.WHITE * 0.7); g.ball("iron", Vector3(0, 18.3, 0), Vector3.ONE * 0.2, 4, 7, 0, 1, 1, Color(2.4, 1.9, 1.1))
	g.tube("iron", [Vector3(0, 14, 0), Vector3(0, 14.15, 0), Vector3(0, 14.95, 0)], [0.5, 0.28, 0.3], 9, 1, Color(1.8, 1.6, 1.4)) # what the lamp stands on
	w.soft(func() -> void: for i in 5: g.tube("panesold", [LENS + Vector3(0, -0.46 + i * 0.19, 0), LENS + Vector3(0, -0.36 + i * 0.19, 0)], [0.36 + 0.1 * sin(i * 0.785), 0.36 + 0.1 * sin(i * 0.785 + 0.4)], 10, 0.3, Color(1.5, 1.7, 1.75)))
	w.set_down("bed", Vector3(-1.6, 0, -1.3)); w.set_down("table", Vector3(-1.9, 0, 1.0), PI / 2); w.set_down("chair", Vector3(-0.9, 0, 1.3), -PI / 2); w.set_down("barrel", Vector3(-1.7, 5.0, -1.4)); w.set_down("crate", Vector3(-0.6, 5.0, -2.1), 0.3); w.set_down("chair", Vector3(1.2, 10.0, 1.2), 2.4)
	w.trunk(Vector3(2.2, 0, 0.9), -PI / 2, [["torch", 1, 2], ["crystal", 1, 1], ["rope", 1, 3]], 1); w.trunk(Vector3(0.6, 5.0, 2.0), PI, [["crystal", 0, 1], ["grilledfish", 1, 3], ["mapscrap", 1, 1]], 2)
	w.bit("mapscrap", Vector3(-1.9, 0.8, 1.0)); w.bit("shipbell", Vector3(1.4, 10.05, 1.8)); w.bit("shell", Vector3(1.9, 14.05, 1.9)); w.steps(0, 3.83, 1.9, "wall_stone", Color.WHITE * 0.9); w.rubble(Vector3(-3.9, w.ground.call(-3.9, 1.4), 1.4), 0.9, 6, "rock", 0.7); w.house = true
