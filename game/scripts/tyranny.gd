class_name Tyranny
# The Demon Castle: bright red brick, and his face on everything. The throne hall at the back is always the same, so there is room to fight.
# The rooms in front of it are dealt out by the world's number: how they join, how big they are, what each is for. No two worlds share a castle.
const CELL := 13.0
const COLS := 5
const ROWS := 4
const FRONT := 48.0 # where the rooms begin. They end at -4, and the hall runs from there to -48
const BACK := -4.0
const REAR := -48.0
const WIDE := 22.0 # half the hall
const H := 6.4
const B := "hellbrick"
const S := "hellstone"
const GOLD := Color(1.5, 1.1, 0.4)
const THEMES := {"barracks": 3, "cells": 2, "gallery": 0, "treasury": 4, "office": 2, "rally": 3, "feast": 2, "furnace": 2, "yard": 2, "armoury": 3} # and how many demons stand guard

# ---------- the plan: which patches make one room, and which walls have a way through ----------
static func deal(r: RandomNumberGenerator) -> Dictionary: # {"room": patch -> number, "rooms": [{at, size, theme}], "ways": {[patch, patch]: true}}
	var room := {}; var rooms := []
	var add := func(at: Vector2i, size: Vector2i, theme: String) -> void:
		for i in size.x: for j in size.y: room[at + Vector2i(i, j)] = rooms.size()
		rooms.append({"at": at, "size": size, "theme": theme})
	add.call(Vector2i(2, 0), Vector2i.ONE, "gatehall"); add.call(Vector2i(2, ROWS - 1), Vector2i.ONE, "anteroom")
	var names := THEMES.keys(); var bag := []
	var cells := []
	for i in COLS: for j in ROWS: cells.append(Vector2i(i, j))
	for i in range(cells.size() - 1, 0, -1): var k := r.randi() % (i + 1); var t: Vector2i = cells[i]; cells[i] = cells[k]; cells[k] = t
	for c in cells:
		if room.has(c): continue
		var sizes := [Vector2i(2, 2), Vector2i(2, 1), Vector2i(1, 2), Vector2i(2, 1), Vector2i(1, 2), Vector2i.ONE, Vector2i.ONE]
		var size: Vector2i = sizes[r.randi() % sizes.size()]
		for i in size.x: for j in size.y: var q: Vector2i = c + Vector2i(i, j); if room.has(q) or q.x >= COLS or q.y >= ROWS: size = Vector2i.ONE
		if room.has(c): continue
		if bag.is_empty(): bag = names.duplicate() # every kind once before any comes again
		add.call(c, size, bag.pop_at(r.randi() % bag.size()))
	var edges := []
	for c in cells: for o in [Vector2i(1, 0), Vector2i(0, 1)]: if room.has(c + o) and room[c] != room[c + o]: edges.append([c, c + o])
	for i in range(edges.size() - 1, 0, -1): var k := r.randi() % (i + 1); var t: Array = edges[i]; edges[i] = edges[k]; edges[k] = t
	var set_ := range(rooms.size()); var ways := {}
	for pass_ in 2: # first a way to every room, then a few more so that it goes round in circles
		for e in edges:
			var a: int = set_[room[e[0]]]; var b: int = set_[room[e[1]]]
			if pass_ == 0 and a != b:
				ways[e] = true
				for i in set_.size(): if set_[i] == b: set_[i] = a
			elif pass_ == 1 and not ways.has(e) and r.randf() < 0.16: ways[e] = true
	return {"room": room, "rooms": rooms, "ways": ways}
static func mid(c: Vector2i) -> Vector3: return Vector3((c.x - 2) * CELL, 0, FRONT - (c.y + 0.5) * CELL)

# ---------- bits and pieces ----------
static func fire(w: Works, p: Vector3, size := 0.9, reach := 9.0) -> void: w.fires.append([p, size]); w.lamps.append([p + Vector3(0, 0.3, 0), Color(1.25, 0.52, 0.18), reach])
static func brazier(w: Works, p: Vector3, tall := 1.3, s := 1.0) -> void:
	w.g.tube(S, [p, p + Vector3(0, tall, 0)], [0.34 * s, 0.16 * s], 6, 1); w.g.tube("iron", [p + Vector3(0, tall, 0), p + Vector3(0, tall + 0.34 * s, 0)], [0.24 * s, 0.62 * s], 8, 1, Color(0.8, 0.6, 0.6)); w.g.cap("ember*glow", p + Vector3(0, tall + 0.3 * s, 0), 0.56 * s, 8, p, Color(1.2, 0.6, 0.3))
	fire(w, p + Vector3(0, tall + 0.85 * s, 0), 1.35 * s, 10.0 * s)
static func sconce(w: Works, p: Vector3, out: Vector3) -> void: w.soft(func() -> void: w.g.tube("iron", [p, p + out * 0.35 + Vector3(0, 0.1, 0), p + out * 0.4 + Vector3(0, 0.4, 0)], [0.06, 0.06, 0.16], 5)); fire(w, p + out * 0.4 + Vector3(0, 0.75, 0), 0.62, 7.0)
static func sheet(w: Works, m: String, p: Vector3, out: Vector3, wide: float, tall: float, c := Color.WHITE) -> void: # hangs on a wall. p is its middle
	var s := Vector3.UP.cross(out) * wide / 2; var u := Vector3(0, tall / 2, 0); var q := p + out * 0.06
	w.soft(func() -> void: w.g.quad(m, q - s - u, q + s - u, q + s + u, q - s + u, q - out, Vector2.ONE, c))
static func portrait(w: Works, p: Vector3, out: Vector3, s := 1.0) -> void: w.soft(func() -> void: w.g.box("bark", p, Vector3(absf(out.z) * 2.2 * s + 0.08, 2.72 * s, absf(out.x) * 2.2 * s + 0.08), Vector3.ZERO, Color(0.8, 0.5, 0.25))); sheet(w, "ossiportrait", p, out, 2.1 * s, 2.62 * s)
static func pillar(w: Works, p: Vector3, tall: float, r: float) -> void:
	w.box(S, p + Vector3(0, 0.4, 0), Vector3(r * 2.7, 0.8, r * 2.7)); w.g.tube(S, [p, p + Vector3(0, tall, 0)], [r, r * 0.9], 8, tall / 2.0); w.box(S, p + Vector3(0, tall - 0.35, 0), Vector3(r * 2.6, 0.7, r * 2.6))
	for y in [1.5, tall - 1.5]: w.soft(func() -> void: w.g.tube("white", [p + Vector3(0, y, 0), p + Vector3(0, y + 0.25, 0)], [r * 1.06, r * 1.06], 8, 1, GOLD * 0.6))
static func crown(w: Works, a: Vector3, b: Vector3, m := B) -> void: # battlements, each with a point
	var n := maxi(int(a.distance_to(b) / 2.2), 1); var u := (b - a) / n
	for i in n:
		var p := a + u * (i + 0.5)
		w.box(m, p + Vector3(0, 0.55, 0), Vector3(1.15, 1.1, 1.15)); w.soft(func() -> void: w.g.tube(S, [p + Vector3(0, 1.1, 0), p + Vector3(0, 1.9, 0)], [0.5, 0.01], 4, 1))
static func tower(w: Works, p: Vector3, tall: float, r: float) -> void: # red, with a black hat and two horns
	w.g.tube(B, [p - Vector3(0, 5, 0), p + Vector3(0, tall * 0.5, 0), p + Vector3(0, tall, 0)], [r * 1.15, r, r * 0.95], 10, (tall + 5) / 2); w.g.tube(S, [p + Vector3(0, tall, 0), p + Vector3(0, tall + 1.4, 0)], [r * 1.0, r * 1.25], 10, 0.7)
	for i in 10: var a := TAU * i / 10; w.box(B, p + Vector3(cos(a) * r * 1.15, tall + 1.9, sin(a) * r * 1.15), Vector3(0.6, 1.0, 1.1), Vector3(0, -a, 0))
	w.soft(func() -> void:
		w.g.tube(S, [p + Vector3(0, tall + 1.3, 0), p + Vector3(0, tall + 3.6, 0), p + Vector3(0, tall + 9.0, 0)], [r * 1.02, r * 0.55, 0.02], 10, 4, Color(0.8, 0.6, 0.66))
		for k in 4: var a := TAU * (k + 0.5) / 4; var o := Vector3(cos(a), 0, sin(a)); w.g.quad("white*glow", p + o * (r + 0.05) + Vector3(-sin(a), 0, cos(a)) * 0.35 + Vector3(0, tall * 0.68, 0), p + o * (r + 0.05) - Vector3(-sin(a), 0, cos(a)) * 0.35 + Vector3(0, tall * 0.68, 0), p + o * (r + 0.05) - Vector3(-sin(a), 0, cos(a)) * 0.35 + Vector3(0, tall * 0.68 + 2.2, 0), p + o * (r + 0.05) + Vector3(-sin(a), 0, cos(a)) * 0.35 + Vector3(0, tall * 0.68 + 2.2, 0), p, Vector2.ONE, Color(1.0, 0.5, 0.14)))
static func ovals(w: Works, p: Vector3, rx: float, ry: float, hand := 1.0) -> void: # one of his eyes, flat, looking down the road
	w.soft(func() -> void:
		var ring := []
		for i in 20:
			var a := TAU * i / 20; var b := TAU * (i + 1) / 20; ring.append(p + Vector3(cos(a) * rx * 1.08, sin(a) * ry * 1.08, 0))
			w.g.tri("spiral", p + Vector3(0, 0, 0.1), p + Vector3(cos(a) * rx, sin(a) * ry, 0.1), p + Vector3(cos(b) * rx, sin(b) * ry, 0.1), Vector2(0.5, 0.5), Vector2(0.5 + cos(a) * 0.5 * hand, 0.5 - sin(a) * 0.5), Vector2(0.5 + cos(b) * 0.5 * hand, 0.5 - sin(b) * 0.5), p - Vector3(0, 0, 5))
		ring.append(ring[0]); w.g.tube(S, ring, range(21).map(func(_i): return 0.34), 6, 8))
static func spines(w: Works, p: Vector3, dir: Vector3, long: float, r: float, c := Color.WHITE) -> void: w.g.tube("grosstooth", [p, p + dir * long * 0.5, p + dir * long], [r, r * 0.62, 0.01], 7, 1, c)

# ---------- what stands in a quarter of a room. The middle is always left clear, so every way through stays open ----------
static func corner(w: Works, theme: String, p: Vector3, x: float, z: float, k: int) -> void: # x, z: which quarter. k: 0 to 3
	var r := w.r
	match theme:
		"gatehall", "anteroom": brazier(w, p + Vector3(x * 1.0, 0, z * 1.0), 1.4, 1.1)
		"barracks": # bunks. Very small ones
			for i in 2:
				var q := p + Vector3(x * 0.3, 0, (i - 0.5) * 2.0)
				for y in [0.35, 1.45]: w.box("oldplanks", q + Vector3(0, y, 0), Vector3(2.6, 0.14, 1.05), Vector3.ZERO, Color(0.55, 0.4, 0.4)); w.soft(func() -> void: w.g.box("hellcarpet", q + Vector3(-0.15, y + 0.14, 0), Vector3(2.0, 0.14, 0.95)); w.g.ball("pale", q + Vector3(x * 1.0, y + 0.2, 0), Vector3(0.24, 0.12, 0.36), 4, 6))
				for e in [Vector2(-1.25, -0.5), Vector2(1.25, -0.5), Vector2(-1.25, 0.5), Vector2(1.25, 0.5)]: w.g.tube("bark", [q + Vector3(e.x, 0, e.y), q + Vector3(e.x, 2.1, e.y)], [0.07, 0.05], 4, 2, Color(0.4, 0.28, 0.3))
		"cells": # a cage with nobody left in it
			for i in 7:
				w.g.tube("iron", [p + Vector3(-x * 1.7, 0, z * 2.0 - z * i * 0.62), p + Vector3(-x * 1.7, 3.4, z * 2.0 - z * i * 0.62)], [0.07, 0.07], 5, 3, Color(0.6, 0.5, 0.55))
				w.g.tube("iron", [p + Vector3(x * 2.0 - x * i * 0.62, 0, -z * 1.7), p + Vector3(x * 2.0 - x * i * 0.62, 3.4, -z * 1.7)], [0.07, 0.07], 5, 3, Color(0.6, 0.5, 0.55))
			w.box("iron", p + Vector3(0.1 * x, 3.45, 0.1 * z), Vector3(3.9, 0.12, 3.9), Vector3.ZERO, Color(0.5, 0.42, 0.46)); w.soft(func() -> void: for i in 5: w.g.tube("pale", [p + Vector3(r.randf_range(-1, 1), 0.08, r.randf_range(-1, 1)), p + Vector3(r.randf_range(-1, 1), 0.1, r.randf_range(-1, 1))], [0.07, 0.05], 5))
			if k == 0: w.bit("skull", p + Vector3(-x * 2.2, 0.05, -z * 2.2))
		"gallery": w.box(S, p + Vector3(0, 0.45, 0), Vector3(1.9, 0.9, 1.9)); OssiBody.figure(w.g, Transform3D(Basis(Vector3.UP, atan2(p.x - (p.x - x), z)).scaled(Vector3.ONE * 0.26), p + Vector3(0, 0.9, 0)), "white", [GOLD * 0.62, Color(0.3, 0.24, 0.28)][k % 2], "spiral", "white")
		"treasury":
			w.soft(func() -> void: for i in 60: var a := r.randf() * TAU; var d := sqrt(r.randf()) * 1.9; w.g.box("white", p + Vector3(cos(a) * d, maxf(0.75 - d * 0.42, 0.03) * r.randf_range(0.6, 1.1), sin(a) * d), Vector3(0.26, 0.05, 0.26), Vector3(r.randf() * 0.7, r.randf() * 3, r.randf() * 0.7), GOLD * r.randf_range(0.55, 0.8)))
			if k < 2: w.trunk(p + Vector3(x * 0.4, 0, z * 1.6), 0.0 if z < 0 else PI, [["gold", 4, 9], ["ash", 1, 2], ["steel", 2, 4]] if k == 0 else [["gold", 3, 8], ["glowstone", 1, 4], ["crystal", 1, 2]], 3)
			elif k == 2: w.bit("ring", p + Vector3(-x * 1.9, 0.05, -z * 1.5)); w.bit("crystal", p + Vector3(-x * 1.4, 0.05, -z * 1.9))
		"office":
			if k == 0: # the desk is far too big for anybody
				w.box("bark", p + Vector3(0, 1.0, 0), Vector3(3.6, 0.2, 2.0), Vector3.ZERO, Color(0.6, 0.32, 0.3)); for e in [-1.45, 1.45]: w.box("bark", p + Vector3(e, 0.45, 0), Vector3(0.5, 0.9, 1.7), Vector3.ZERO, Color(0.5, 0.26, 0.26))
				w.soft(func() -> void: for i in 9: w.g.box("white", p + Vector3(-1.1 + 0.12 * (i % 3), 1.14 + i * 0.03, 0.2), Vector3(0.62, 0.02, 0.8), Vector3(0, i * 0.4, 0), Color(0.9, 0.84, 0.7)); w.g.tube("white", [p + Vector3(1.0, 1.1, 0.3), p + Vector3(1.0, 1.55, 0.3)], [0.16, 0.05], 6, 1, Color(0.8, 0.15, 0.12)))
				w.trunk(p + Vector3(0, 0, z * 1.9), PI if z > 0 else 0.0, [["ink", 1, 3], ["blankrune", 1, 2]], 2)
			else: w.box("oldplanks", p + Vector3(x * 1.2, 1.5, 0), Vector3(0.7, 3.0, 3.6), Vector3.ZERO, Color(0.5, 0.34, 0.34)); w.soft(func() -> void: for i in 26: w.g.box("white", p + Vector3(x * 0.95, 0.55 + (i / 9) * 0.95, -1.5 + (i % 9) * 0.36), Vector3(0.5, 0.62 + 0.1 * (i % 3), 0.26), Vector3.ZERO, [Color(0.62, 0.1, 0.1), Color(0.2, 0.14, 0.18), Color(0.7, 0.5, 0.16)][(i * 5 + k) % 3]))
		"rally": # benches, all facing the same way
			for i in 3: w.box("oldplanks", p + Vector3(0, 0.45, (i - 1) * 1.4), Vector3(3.4, 0.14, 0.5), Vector3.ZERO, Color(0.5, 0.32, 0.32)); w.soft(func() -> void: for e in [-1.4, 1.4]: w.g.box("bark", p + Vector3(e, 0.2, (i - 1) * 1.4), Vector3(0.16, 0.42, 0.44), Vector3.ZERO, Color(0.35, 0.22, 0.24)))
		"feast":
			w.box("oldplanks", p + Vector3(0, 0.95, 0), Vector3(3.4, 0.16, 1.7), Vector3.ZERO, Color(0.55, 0.36, 0.34)); for e in [-1.4, 1.4]: w.box("bark", p + Vector3(e, 0.45, 0), Vector3(0.24, 0.9, 1.3), Vector3.ZERO, Color(0.4, 0.26, 0.28))
			w.soft(func() -> void: for i in 4: w.g.tube("iron", [p + Vector3(-1.2 + i * 0.8, 1.04, 0.45 * (i % 2 * 2 - 1)), p + Vector3(-1.2 + i * 0.8, 1.1, 0.45 * (i % 2 * 2 - 1))], [0.2, 0.28], 8); w.g.tube("pale", [p + Vector3(-1.35 + i * 0.8, 1.16, 0.45 * (i % 2 * 2 - 1)), p + Vector3(-1.05 + i * 0.8, 1.18, 0.5 * (i % 2 * 2 - 1))], [0.06, 0.06], 5))
			if k == 1: w.bit("bone", p + Vector3(0.2, 1.05, 0))
		"furnace": # open fire, in a low trough
			for e in [[Vector3(0, 0.3, 1.6), Vector3(3.6, 0.6, 0.4)], [Vector3(0, 0.3, -1.6), Vector3(3.6, 0.6, 0.4)], [Vector3(1.6, 0.3, 0), Vector3(0.4, 0.6, 2.9)], [Vector3(-1.6, 0.3, 0), Vector3(0.4, 0.6, 2.9)]]: w.box(S, p + e[0], e[1])
			w.pools.append([p + Vector3(0, 0.46, 0), 1.45]); w.lamps.append([p + Vector3(0, 1.2, 0), Color(1.4, 0.5, 0.12), 9.0])
		"yard":
			for i in 3: var a := i * 2.1 + k; var o := Vector3(cos(a), 0, sin(a)) * 0.8; w.g.tube("rock", [p + o - Vector3(0, 0.3, 0), p + o * 1.3 + Vector3(0, 1.3, 0), p + o * 1.7 + Vector3(0, 2.4 + i * 0.7, 0)], [0.5, 0.32, 0.01], 5, 2, Color(0.36, 0.25, 0.33))
			if k % 2 == 0: brazier(w, p + Vector3(-x * 1.8, 0, -z * 1.8), 0.9, 0.8)
		"armoury":
			w.box("bark", p + Vector3(x * 1.5, 1.6, 0), Vector3(0.2, 0.16, 3.4), Vector3.ZERO, Color(0.4, 0.25, 0.26)); w.box("bark", p + Vector3(x * 1.5, 0.5, 0), Vector3(0.2, 0.16, 3.4), Vector3.ZERO, Color(0.4, 0.25, 0.26))
			for i in 6: var q := p + Vector3(x * 1.25, 0, -1.4 + i * 0.56); w.g.tube("bark", [q, q + Vector3(x * 0.15, 2.3, 0)], [0.045, 0.04], 4, 2, Color(0.45, 0.3, 0.3)); w.soft(func() -> void: w.g.tube("iron", [q + Vector3(x * 0.15, 2.3, 0), q + Vector3(x * 0.17, 2.5, 0), q + Vector3(x * 0.2, 3.0, 0)], [0.05, 0.13, 0.005], 4, 1, Color(1.3, 0.9, 0.9)))
			if k == 0: w.trunk(p + Vector3(-x * 1.2, 0, z * 1.4), PI if z > 0 else 0.0, [["steel", 3, 7], ["emberarrow", 6, 12]], 2)

static func rooms(w: Works) -> void:
	var d := deal(w.r)
	w.plan = d
	for c in d.room:
		var o := mid(c); var q: Dictionary = d.rooms[d.room[c]]; var theme: String = q.theme
		if theme != "yard": w.box(B, o + Vector3(0, H + 0.3, 0), Vector3(CELL, 0.6, CELL), Vector3.ZERO, Color(0.8, 0.8, 0.8))
		else: w.floor_("cinder", o.x, 0.02, o.z, CELL, CELL, Color(0.9, 0.8, 0.8))
		var k := 0
		for x in [-1.0, 1.0]: for z in [-1.0, 1.0]: corner(w, theme, o + Vector3(x * 3.7, 0, z * 3.7), x, z, k); k += 1
	for i in d.rooms.size(): # one thing in the middle of the big ones, and who guards it
		var q: Dictionary = d.rooms[i]; var a := mid(q.at); var b := mid(q.at + q.size - Vector2i.ONE); var m := (a + b) / 2
		var big: bool = q.size.x * q.size.y > 1
		if q.size == Vector2i(2, 2):
			if q.theme in ["rally", "gallery", "yard", "feast"]: w.box(S, m + Vector3(0, 0.5, 0), Vector3(3.4, 1.0, 3.4)); OssiBody.figure(w.g, Transform3D(Basis(Vector3.UP, PI).scaled(Vector3.ONE * 0.5), m + Vector3(0, 1.0, 0)), "rock", Color(0.42, 0.32, 0.38), "spiral", "white")
			else: pillar(w, m, H, 0.9)
		var n: int = THEMES.get(q.theme, 0)
		if n > 0: w.guards.append([a.lerp(b, 0.5) + Vector3(0, 0, 0), n + int(big), Vector2(q.size) * CELL / 2])
	# walls. Each stretch is one patch long, with a way through in the middle or something of his hung on it
	var A := Vector2(CELL / 2 - 1.7, CELL / 2 + 1.7)
	for c in d.room:
		for o in [Vector2i(1, 0), Vector2i(0, 1), Vector2i(-1, 0), Vector2i(0, -1)]:
			var n: Vector2i = c + o; var inside: bool = d.room.has(n)
			if inside and (d.room[n] == d.room[c] or o.x + o.y < 0): continue
			var out := Vector3(o.x, 0, -o.y); var side := Vector3(-out.z, 0, out.x); var p := mid(c) + out * CELL / 2
			var gate: bool = c == Vector2i(2, 0) and o.y < 0; var last: bool = c == Vector2i(2, ROWS - 1) and o.y > 0
			if last: continue # the hall's own wall stands here
			var way: bool = inside and d.ways.has([c, n]); var tall := H if inside else 9.0
			var holes := [[A.x, A.y, 0.0, 4.3]] if way else ([[CELL / 2 - 3.0, CELL / 2 + 3.0, 0.0, 5.6]] if gate else [])
			w.wall(B, p - side * CELL / 2, p + side * CELL / 2, tall, 1.0, holes)
			if way: for e in [-1.0, 1.0]: w.box(S, p + side * e * 1.95 + Vector3(0, 2.15, 0), Vector3(0.5, 4.3, 0.5) + Vector3(absf(out.x), 0, absf(out.z)) * 0.8); sconce(w, p + side * e * 2.9 - out * 0.5 + Vector3(0, 2.2, 0), -out)
			if way: w.box(S, p + Vector3(0, 4.5, 0), Vector3(absf(side.x) * 4.4 + 0.5 + absf(out.x) * 0.8, 0.5, absf(side.z) * 4.4 + 0.5 + absf(out.z) * 0.8))
			for face in ([-1.0, 1.0] if inside else [-1.0]): # both sides of it
				if way or gate: continue
				var t: String = d.rooms[d.room[c if face < 0 else n]].theme; var f: Vector3 = out * face
				if t in ["gallery", "office", "gatehall"] or w.r.randf() < 0.22: portrait(w, p + f * 0.55 + Vector3(0, 3.1, 0), f, 1.35)
				elif t != "yard": sheet(w, "hellbanner", p + f * 0.52 + Vector3(0, 3.6, 0), f, 1.9, 4.7)
				if w.r.randf() < 0.55 or t in ["cells", "barracks"]: sconce(w, p + f * 0.5 + side * 2.6 + Vector3(0, 2.4, 0), f)
			if not inside:
				crown(w, p - side * CELL / 2 + Vector3(0, 9.0, 0), p + side * CELL / 2 + Vector3(0, 9.0, 0))
				if not gate: sheet(w, "hellbanner", p + out * 0.52 + Vector3(0, 5.0, 0), out, 2.6, 6.5)

static func face(w: Works) -> void: # the front of the castle is him, and you walk in through his teeth
	var z := FRONT + 1.0
	for s in [-1.0, 1.0]: w.box(B, Vector3(s * 6.0, 8.5, z), Vector3(6.0, 17.0, 3.0))
	w.box(B, Vector3(0, 11.3, z), Vector3(6.2, 11.4, 3.0)); w.box(S, Vector3(0, 17.3, z), Vector3(19.0, 0.8, 4.0)); crown(w, Vector3(-9, 17.7, z), Vector3(9, 17.7, z), S)
	for s in [-1.0, 1.0]:
		ovals(w, Vector3(s * 4.1, 11.9, z + 1.52), 2.15, 3.3, s); tower(w, Vector3(s * 11.5, 0, z - 0.5), 19.0, 3.0)
		w.soft(func() -> void: w.g.tube(S, [Vector3(s * 5.0, 17.0, z), Vector3(s * 8.0, 19.4, z), Vector3(s * 9.8, 22.6, z), Vector3(s * 9.4, 26.5, z), Vector3(s * 8.4, 28.6, z)], [2.0, 1.8, 1.3, 0.6, 0.02], 9, 6, Color(0.9, 0.5, 0.52)))
		w.box(S, Vector3(s * 3.2, 2.8, z + 0.3), Vector3(0.6, 5.6, 3.0)); spines(w, Vector3(s * 2.7, 0.0, z + 1.5), Vector3(-s * 0.12, 1, 0), 1.5, 0.42); brazier(w, Vector3(s * 5.6, 0, z + 4.0), 1.8, 1.5)
		w.soft(func() -> void: w.g.tube("flesh", [Vector3(s * 2.6, 5.9, z + 1.6), Vector3(s * 5.2, 6.5, z + 1.6), Vector3(s * 7.4, 8.6, z + 1.6)], [0.42, 0.34, 0.03], 6, 3)) # the corners of the smile
	w.soft(func() -> void: w.g.tube("flesh", [Vector3(-2.7, 5.9, z + 1.6), Vector3(2.7, 5.9, z + 1.6)], [0.44, 0.44], 6, 3))
	for i in 6: spines(w, Vector3(-2.5 + i, 5.7, z + 1.3 - 0.3 * (i % 2)), Vector3(0, -1, 0), [1.0, 1.7, 1.2, 1.8, 1.3, 1.0][i], 0.44, Color.WHITE * (0.9 + 0.05 * (i % 3)))
	w.g.box("hellcarpet", Vector3(0, 0.0, 50.0), Vector3(3.2, 0.06, 8.0), Vector3.ZERO, Color.WHITE, 3.2)

static func hall(w: Works) -> void:
	var tall := 15.0; var z0 := BACK; var z1 := REAR
	w.wall(B, Vector3(-WIDE, 0, z0), Vector3(WIDE, 0, z0), tall, 1.4, [[WIDE - 2.6, WIDE + 2.6, 0.0, 5.6]])
	w.wall(B, Vector3(WIDE, 0, z0), Vector3(WIDE, 0, z1), tall, 1.4); w.wall(B, Vector3(-WIDE, 0, z1), Vector3(-WIDE, 0, z0), tall, 1.4); w.wall(B, Vector3(WIDE, 0, z1), Vector3(-WIDE, 0, z1), tall + 5.0, 1.4)
	for e in [[Vector3(-WIDE, tall, z0), Vector3(WIDE, tall, z0)], [Vector3(WIDE, tall, z0), Vector3(WIDE, tall, z1)], [Vector3(-WIDE, tall, z1), Vector3(-WIDE, tall, z0)], [Vector3(-WIDE, tall + 5, z1), Vector3(WIDE, tall + 5, z1)]]: crown(w, e[0], e[1])
	for s in [-1.0, 1.0]:
		tower(w, Vector3(s * WIDE, 0, z1), 26.0, 3.4); tower(w, Vector3(s * WIDE, 0, z0), 20.0, 2.8); tower(w, Vector3(s * CELL * 2.5, 0, FRONT), 15.0, 2.8); tower(w, Vector3(s * CELL * 2.5, 0, BACK), 13.0, 2.6)
		for i in 4: # pillars you can put between you and him
			var p := Vector3(s * 16.0, 0, -10.0 - i * 9.4)
			pillar(w, p, 12.0, 1.15); sheet(w, "hellbanner", Vector3(s * (WIDE - 0.72), 7.2, p.z), Vector3(-s, 0, 0), 4.0, 10.0); sheet(w, "hellbanner", p + Vector3(-s * 1.2, 7.6, 0), Vector3(-s, 0, 0), 1.7, 4.4)
			w.soft(func() -> void: w.g.tube(S, [p + Vector3(0, 11.8, 0), p + Vector3(-s * 1.6, 15.4, 0), p + Vector3(-s * 6.0, 18.2, 0), Vector3(-s * 0.2, 19.4, p.z)], [0.9, 0.75, 0.6, 0.5], 6, 6); w.g.tube(S, [p + Vector3(0, 11.0, 0), Vector3(s * WIDE, 13.4, p.z)], [0.7, 0.6], 6, 3)) # ribs, and no roof between them
			if i < 3: brazier(w, Vector3(s * 19.3, 0, p.z - 4.7), 1.5, 1.2)
		portrait(w, Vector3(s * 9.0, 6.6, z0 - 0.8), Vector3(0, 0, -1), 2.4)
	w.g.box("hellcarpet", Vector3(0, 0.0, -22.0), Vector3(5.0, 0.06, 36.0), Vector3.ZERO, Color.WHITE, 5.0)
	# the throne: cut for something six metres wide
	for i in 3: w.box(S, Vector3(0, 0.25 + i * 0.5, -43.6 - i * 0.9), Vector3(17.0 - i * 2.6, 0.5, 7.4 - i * 1.0)); w.soft(func() -> void: w.g.box("white", Vector3(0, 0.44 + i * 0.5, -39.88 - i * 0.4), Vector3(17.02 - i * 2.6, 0.12, 0.1), Vector3.ZERO, GOLD * 0.7))
	w.box(B, Vector3(0, 2.2, -45.6), Vector3(6.6, 1.5, 3.2)); w.box("hellcarpet", Vector3(0, 3.0, -45.5), Vector3(5.8, 0.3, 3.0), Vector3.ZERO, Color.WHITE, 5.8); w.box(S, Vector3(0, 7.4, -47.0), Vector3(7.6, 11.0, 0.9))
	sheet(w, "hellbanner", Vector3(0, 8.8, -46.52), Vector3(0, 0, 1), 4.4, 8.0)
	for s in [-1.0, 1.0]:
		w.box(S, Vector3(s * 3.7, 3.0, -45.4), Vector3(0.9, 3.0, 3.4)); w.soft(func() -> void: w.g.ball("white", Vector3(s * 3.7, 4.9, -43.9), Vector3.ONE * 0.62, 6, 9, 0, 1, 1, GOLD * 0.7))
		w.soft(func() -> void: w.g.tube(S, [Vector3(s * 2.6, 12.6, -47.0), Vector3(s * 4.6, 14.4, -47.0), Vector3(s * 5.4, 17.2, -47.0), Vector3(s * 4.6, 19.6, -47.0)], [1.0, 0.9, 0.55, 0.02], 8, 4, Color(0.9, 0.5, 0.52)))
		ovals(w, Vector3(s * 12.5, 11.5, z1 + 0.75), 3.0, 4.6, s); brazier(w, Vector3(s * 7.4, 0.5, -40.9), 1.6, 1.5)
	w.lamps.append([Vector3(0, 9.0, -26.0), Color(0.75, 0.24, 0.12), 26.0])
	# the bowl where you can ask for him again
	w.box(S, Vector3(0, 0.5, -36.6), Vector3(1.0, 1.0, 1.0)); w.g.tube("iron", [Vector3(0, 1.0, -36.6), Vector3(0, 1.3, -36.6)], [0.3, 0.7], 8, 1, Color(0.9, 0.6, 0.5))

static func castle(w: Works) -> void:
	w.pad(S, 0, 22.0, CELL * COLS, 52.0, 6.0); w.pad(S, 0, -26.0, WIDE * 2, 44.0, 6.0); w.pad(S, 0, 50.5, 22.0, 7.0, 6.0) # the parts of the floor
	w.floor_("helltile", 0, 0.012, 22.0, CELL * COLS, 52.0); w.floor_("helltile", 0, 0.012, -26.0, WIDE * 2, 44.0); w.floor_("helltile", 0, 0.012, 51.0, 22.0, 6.0)
	w.steps(0, 54.0, 8.0, S)
	rooms(w); face(w); hall(w)
	for i in 5: # along the road in
		for s in [-1.0, 1.0]:
			var p := Vector3(s * 4.6, 0, 66.0 + i * 15.0); p.y = w.ground.call(p.x, p.z) - 0.1; brazier(w, p, 2.2, 1.0)
			if i == 0: var q := Vector3(s * 11.0, w.ground.call(s * 11.0, 60.0) - 0.05, 60.0); w.box(S, q + Vector3(0, 0.6, 0), Vector3(6.0, 1.6, 4.0)); OssiBody.figure(w.g, Transform3D(Basis(Vector3.UP, PI).scaled(Vector3.ONE * 0.85), q + Vector3(0, 1.4, 0)), "rock", Color(0.42, 0.3, 0.36), "spiral", "grosstooth")
