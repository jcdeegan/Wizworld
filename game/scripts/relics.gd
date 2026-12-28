class_name Relics
# What people left behind, one kind or more for every biome. JC's list. Nobody is home, and nothing is ever explained.
# name, how often a patch has one, half width, half depth, how uneven the land may be, lowest and highest land, what it stands on
const KINDS := {
	"sandcastle": ["Old Sandcastles", 0.9, 8.0, 8.0, 2.2, 0.7, 9.0, "land"], "school": ["The Empty School", 0.85, 19.0, 11.0, 4.0, -1.2, 9.0, "land"], "church": ["The Jungle Church", 0.85, 7.0, 12.0, 6.5, 1.0, 60.0, "land"],
	"henge": ["The Standing Ring", 0.8, 11.0, 11.0, 4.5, 1.0, 60.0, "land"], "shack": ["A Creaky Shack", 0.9, 5.0, 5.5, 4.5, 1.0, 60.0, "land"], "mushhouse": ["The Mushroom House", 0.9, 4.6, 4.6, 4.5, 1.0, 60.0, "land"],
	"beanhouse": ["The Bean House", 0.9, 6.2, 4.4, 4.5, 1.0, 60.0, "land"], "igloo": ["An Old Igloo", 0.8, 4.2, 5.2, 5.0, 1.0, 60.0, "land"], "icework": ["Ice Sculptures", 0.95, 9.0, 9.0, 9.0, -20.0, -0.3, "ice"],
	"boathouse": ["The Drifting Boathouse", 0.95, 9.0, 9.0, 20.0, -20.0, -1.6, "water"], "treehouse": ["The Treehouse", 0.95, 4.0, 4.0, 4.5, 1.0, 60.0, "land"], "outhouse": ["The Outhouse", 0.95, 1.6, 1.8, 2.5, 0.9, 60.0, "land"],
	"rowboat": ["A Rowboat", 1.0, 2.0, 3.0, 30.0, -30.0, -1.5, "water"], "sailboat": ["A Sailing Boat", 1.0, 3.0, 5.0, 30.0, -30.0, -2.0, "water"], "trawler": ["A Dead Fishing Boat", 1.0, 4.0, 8.0, 30.0, -30.0, -2.5, "water"], "galleon": ["The Old Ship", 1.0, 7.0, 17.0, 30.0, -30.0, -4.0, "water"],
	"castle": ["The Drowned Castle", 1.0, 17.0, 17.0, 12.0, -30.0, -7.0, "deep"], "reef": ["The Great Anemone", 0.95, 8.0, 8.0, 9.0, -20.0, -2.2, "deep"],
	"tyranny": ["The Demon Castle", 1.0, 35.0, 52.0, 99.0, -99.0, 99.0, "land"],
	"cottage": ["An Empty House", 1.0, 4.5, 4.4, 2.6, 0.9, 60.0, "land"], "pub": ["The Empty Pub", 1.0, 6.4, 5.6, 2.8, 0.9, 60.0, "land"], "mill": ["The Old Mill", 1.0, 4.2, 4.4, 2.8, 0.9, 60.0, "land"], "graveyard": ["The Graveyard", 1.0, 8.6, 8.0, 3.4, 0.9, 60.0, "land"],
	"square": ["An Empty Town", 1.0, 5.0, 4.6, 2.2, 0.9, 60.0, "land"], "lighthouse": ["The Dark Lighthouse", 1.0, 4.2, 4.4, 3.4, 0.7, 30.0, "land"]} # placed by hand, in the middle of Hell
const WHERE := {Biomes.BEACH: ["sandcastle"], Biomes.MARSH: ["school"], Biomes.JUNGLE: ["church"], Biomes.FIELDS: ["henge"], Biomes.REDWOOD: ["shack"], Biomes.FUNGI: ["mushhouse"], Biomes.BEAN: ["beanhouse"], Biomes.SNOWPINE: ["igloo"], Biomes.ICELAKE: ["icework"], Biomes.LAKE: ["boathouse"], Biomes.OVERGROWN: ["treehouse"], Biomes.POND: ["outhouse"],
	Biomes.OCEAN: ["rowboat", "rowboat", "rowboat", "rowboat", "sailboat", "sailboat", "sailboat", "trawler", "trawler", "galleon", "castle", "castle"], Biomes.TROPIC: ["reef"], Biomes.HELL: ["tyranny"]} # the bigger the boat, the rarer

static func raise(kind: String, seed_: int, ground: Callable, q := {}) -> Works:
	var w := Works.new()
	w.land = q.get("land", 0)
	for v in q.get("ways", []): w.ways.append(Sites.local(q, v.x, v.y))
	w.r.seed = seed_; w.ground = ground; w.g.hard = true
	match kind:
		"sandcastle": sandcastle(w)
		"school": school(w)
		"church": church(w)
		"henge": henge(w)
		"shack": shack(w)
		"mushhouse": mushhouse(w)
		"beanhouse": beanhouse(w)
		"igloo": igloo(w)
		"icework": icework(w)
		"boathouse": boathouse(w)
		"treehouse": treehouse(w)
		"outhouse": outhouse(w)
		"rowboat": rowboat(w)
		"sailboat": sailboat(w)
		"trawler": trawler(w)
		"galleon": galleon(w)
		"castle": castle(w)
		"reef": reef(w)
		"tyranny": Tyranny.castle(w)
		"cottage": Oldtown.cottage(w)
		"pub": Oldtown.pub(w)
		"mill": Oldtown.mill(w)
		"graveyard": Oldtown.graveyard(w)
		"square": Oldtown.square(w)
		"lighthouse": Oldtown.lighthouse(w)
	return w

# ---------- beach ----------
static func turret(w: Works, p: Vector3, rad: float, tall: float, m: String, col: Color, teeth := 6, down := 1.5) -> void:
	w.g.tube(m, [p - Vector3(0, down, 0), p + Vector3(0, tall * 0.5, 0), p + Vector3(0, tall, 0)], [rad * 1.2, rad * 1.02, rad], 10, tall / 2, col)
	w.g.tube(m, [p + Vector3(0, tall - 0.05, 0), p + Vector3(0, tall + rad * 0.3, 0)], [rad * 1.15, rad * 1.18], 10, 0.4, col * 0.94); w.g.cap(m, p + Vector3(0, tall + rad * 0.12, 0), rad * 1.15, 10, p, col * 0.9)
	for i in teeth:
		var a := TAU * i / teeth
		w.box(m, p + Vector3(cos(a) * rad * 1.02, tall + rad * 0.46, sin(a) * rad * 1.02), Vector3(rad * 0.3, rad * 0.4, rad * 0.42), Vector3(0, -a, 0), col)
static func sandcastle(w: Works) -> void:
	var c := Color(1.02, 0.94, 0.78)
	w.pad("sand", 0, 0, 8.4, 8.4, 2.5, c * 0.95)
	w.steps(0, 4.2, 2.6, "sand", c * 0.92)
	for q in [[-3.6, -3.6, 3.6], [3.6, -3.6, 2.9], [-3.6, 3.6, 2.5], [3.6, 3.6, 1.2]]: turret(w, Vector3(q[0], 0, q[1]), 0.85, q[2], "sand", c, 6 if q[2] > 2 else 2)
	w.wall("sand", Vector3(-3.6, 0, -3.6), Vector3(3.6, 0, -3.6), 1.8, 0.7, [], c); w.wall("sand", Vector3(-3.6, 0, 3.6), Vector3(-3.6, 0, -3.6), 1.8, 0.7, [], c)
	w.wall("sand", Vector3(3.6, 0, -3.6), Vector3(3.6, 0, 3.6), 1.7, 0.7, [[4.2, 6.0, 0.5, 1.7]], c); w.wall("sand", Vector3(-3.6, 0, 3.6), Vector3(3.6, 0, 3.6), 1.9, 0.7, [[2.7, 4.5, 0.0, 1.5]], c)
	turret(w, Vector3(0, 0, -1.6), 1.5, 4.6, "sand", c * 1.03, 8); turret(w, Vector3(0, 4.7, -1.6), 0.8, 1.5, "sand", c * 1.05, 6, 0.3)
	w.g.tube("bark", [Vector3(0, 6.2, -1.6), Vector3(0.1, 7.8, -1.6)], [0.04, 0.03], 4); w.soft(func() -> void: w.g.quad("sail", Vector3(0.08, 7.0, -1.6), Vector3(1.1, 7.15, -1.5), Vector3(1.0, 7.6, -1.6), Vector3(0.1, 7.75, -1.6), Vector3(0, 7, -9), Vector2(0.5, 0.3), Color(1.1, 0.5, 0.42)))
	w.rubble(Vector3(3.4, 0, 3.4), 1.6, 7, "sand", 0.8)
	for i in 9: # small ones round about, half washed away
		var a := TAU * i / 9.0 + w.r.randf_range(-0.2, 0.2)
		var v := Vector2(cos(a), sin(a)) * w.r.randf_range(6.2, 8.4)
		if absf(v.x) < 1.8 and v.y > 0: continue
		turret(w, Vector3(v.x, w.ground.call(v.x, v.y) - 0.1, v.y), w.r.randf_range(0.28, 0.6), w.r.randf_range(0.5, 1.5), "sand", c * w.r.randf_range(0.9, 1.02), 5)
	w.trunk(Vector3(2.4, 0, -2.3), 0.2, [["sand", 4, 9], ["shell", 1, 3]])
	for q in [Vector3(-2.2, 0.1, 1.6), Vector3(1.4, 0.1, 2.2), Vector3(-2.4, 0.1, -2.3)]: w.bit("sand", q)
	w.bit("shell", Vector3(-1.0, 0.1, 0.9))

# ---------- marsh: looks only, no name on it anywhere ----------
static func school(w: Works) -> void:
	var g := w.g
	var X := 17.0; var Z0 := -7.5; var Z1 := 4.5; var F := 3.5; var TOP := 7.4
	var pale := Color(0.92, 0.9, 0.84)
	w.pad("pale", 0, (Z0 + Z1) / 2, X * 2 + 0.3, Z1 - Z0 + 0.3, 4.0, pale * 0.8)
	w.floor_("tiles", 0, 0.015, (Z0 + Z1) / 2, X * 2 - 0.3, Z1 - Z0 - 0.3)
	# the long walls: bands of windows, low arches under them
	for side in 2:
		var z := Z1 if side == 0 else Z0
		var a := Vector3(-X, 0, z); var b := Vector3(X, 0, z)
		var low := []; var high := []
		for i in 8:
			var x := 0.6 + i * 4.2
			if side == 0 and i == 6: low.append([x + 0.9, x + 2.9, 0.0, 2.6]) # the way in, through the tower
			else: low.append([x, x + 3.4, 1.0, 2.6])
			high.append([x, x + 3.4, 1.0, 2.5])
		w.wall("oldbrick", a, b, F, 0.35, low); w.wall("oldbrick", a + Vector3(0, F, 0), b + Vector3(0, F, 0), TOP - F, 0.35, high)
		var out := 0.22 if side == 0 else -0.22
		for i in 8:
			if not (side == 0 and i == 6):
				if w.r.randf() < 0.25: w.boards(a, b, low[i], 3)
				w.pane(a, b, low[i])
			w.pane(a + Vector3(0, F, 0), b + Vector3(0, F, 0), high[i])
			var x0: float = -X + high[i][0] - 0.15
			w.soft(func() -> void:
				for k in 7: # a low brick arch
					var t := (k - 3) / 3.0
					w.box("oldbrick", Vector3(x0 + 1.85 + t * 1.75, 3.1 - t * t * 0.42, z + out), Vector3(0.62, 0.28, 0.14), Vector3(0, 0, -t * 0.42), Color(0.72, 0.68, 0.7))
				w.box("pale", Vector3(x0 + 1.85, F + 0.95, z + out), Vector3(3.7, 0.12, 0.2), Vector3.ZERO, pale))
		w.soft(func() -> void: w.box("pale", Vector3(0, 0.35, z + out * 0.8), Vector3(X * 2 + 0.4, 0.7, 0.2), Vector3.ZERO, pale); w.box("pale", Vector3(0, TOP - 0.15, z + out * 0.8), Vector3(X * 2 + 0.5, 0.3, 0.25), Vector3.ZERO, pale * 0.95))
	for x in [-X, X]:
		w.wall("oldbrick", Vector3(x, 0, Z1), Vector3(x, 0, Z0), TOP, 0.35, [[1.0, 2.6, 1.0, 2.6]] if x < 0 else []); w.soft(func() -> void: w.box("pale", Vector3(x, TOP - 0.15, (Z0 + Z1) / 2), Vector3(0.6, 0.3, Z1 - Z0 + 0.5), Vector3.ZERO, pale * 0.95))
	w.pane(Vector3(-X, 0, Z1), Vector3(-X, 0, Z0), [1.0, 2.6, 1.0, 2.6])
	# upstairs: the floor has come down in the last room, and left a way up
	w.box("tiles", Vector3(-4.6, F, (Z0 + Z1) / 2), Vector3(24.4, 0.25, Z1 - Z0), Vector3.ZERO, Color.WHITE * 0.8); w.box("tiles", Vector3(12.3, F, 2.9), Vector3(9.4, 0.25, 3.2), Vector3.ZERO, Color.WHITE * 0.8)
	w.box("tiles", Vector3(11.4, F / 2 - 0.12, -5.0), Vector3(8.6, 0.25, 2.8), Vector3(0, 0, -0.41), Color.WHITE * 0.7)
	w.rubble(Vector3(13.6, 0, -1.6), 2.0, 12, "oldbrick", 0.9); w.rubble(Vector3(15.2, 0, -5), 1.0, 6, "oldbrick", 0.7)
	# the roof, what is left of it
	for i in 9:
		for j in 3:
			if i in [3, 4] and j == 1 or i == 7 and j < 2: continue
			w.box("rock", Vector3(-X + (i + 0.5) * X * 2 / 9.0, TOP - 0.3, Z0 + (j + 0.5) * 4.0), Vector3(X * 2 / 9.0, 0.2, 4.0), Vector3.ZERO, Color(0.5, 0.5, 0.52))
	# corridor and rooms
	var cz := 1.2
	var doors := []
	for i in 3: doors.append([2.2 + i * 8.0, 3.6 + i * 8.0, 0.0, 2.3])
	doors.append([26.6, 29.2, 0.0, 2.5])
	w.wall("pale", Vector3(-X, 0, cz), Vector3(X, 0, cz), F, 0.2, doors, Color(0.78, 0.82, 0.74))
	w.gate(Vector3(-X, 0, cz), Vector3(X, 0, cz), doors[1]); w.gate(Vector3(-X, 0, cz), Vector3(X, 0, cz), doors[2])
	for i in 3:
		var x := -X + 8.0 * (i + 1)
		w.wall("pale", Vector3(x, 0, cz), Vector3(x, 0, Z0), F, 0.2, [], Color(0.8, 0.8, 0.72))
		var mx := x - 4.0
		var bx := x - 0.13 # the board at the front of the room
		g.quad("chalk", Vector3(bx, 0.9, -0.8), Vector3(bx, 0.9, -5.2), Vector3(bx, 2.3, -5.2), Vector3(bx, 2.3, -0.8), Vector3(bx + 5, 1.5, -3))
		w.soft(func() -> void: w.box("oldplanks", Vector3(bx - 0.03, 0.86, -3), Vector3(0.12, 0.08, 4.5)))
		for q in 9: # desks, where they were left
			if w.r.randf() < 0.2: continue
			var p := Vector3(mx - 2.6 + (q % 3) * 1.7, 0, -5.8 + (q / 3) * 2.0)
			var tip := w.r.randf() < 0.25
			var turn := Vector3(0, w.r.randf_range(-0.4, 0.4), 1.5 if tip else 0.0)
			w.box("planks", p + Vector3(0, 0.62 if not tip else 0.35, 0), Vector3(0.6, 0.06, 0.8), turn, Color(0.8, 0.78, 0.74))
			if not tip:
				for e in [-0.32, 0.32]: w.box("iron", p + Vector3(0, 0.3, e), Vector3(0.4, 0.6, 0.05), Vector3(0, turn.y, 0), Color(1.4, 1.4, 1.5))
				w.box("planks", p + Vector3(-0.62, 0.38, 0), Vector3(0.36, 0.05, 0.4), Vector3(0, turn.y, 0), Color(0.75, 0.6, 0.5)); w.box("iron", p + Vector3(-0.62, 0.18, 0), Vector3(0.28, 0.36, 0.28), Vector3(0, turn.y, 0), Color(1.2, 1.2, 1.3))
		w.fern(Vector3(mx + w.r.randf_range(-2, 2), 0, -6.6), 1.0)
	for i in 14: # lockers, some of them open
		var x := -15.8 + i * 0.52 + (7.6 if i > 4 else 0.0) + (0.0 if i < 10 else 4.4)
		w.box("iron", Vector3(x, 0.95, cz + 0.3), Vector3(0.48, 1.9, 0.4), Vector3.ZERO, Color(1.3, 2.1, 2.3) * w.r.randf_range(0.8, 1.05))
		if w.r.randf() < 0.3: w.soft(func() -> void: w.box("iron", Vector3(x - 0.24, 0.95, cz + 0.7), Vector3(0.03, 1.84, 0.44), Vector3(0, 0.3, 0), Color(1.2, 1.9, 2.1)))
	w.soft(func() -> void: g.tube("white", [Vector3(-1.5, 2.9, cz + 0.11), Vector3(-1.5, 2.9, cz + 0.17)], [0.32, 0.32], 12, 1, Color(0.8, 0.78, 0.7)); w.box("iron", Vector3(-1.5, 2.99, cz + 0.2), Vector3(0.03, 0.2, 0.02)); w.box("iron", Vector3(-1.42, 2.87, cz + 0.2), Vector3(0.18, 0.03, 0.02), Vector3(0, 0, -0.4)))
	# the tower at the door: brick corners, tall glass, and a round glass roof
	var tx := 10.1; var tz := 7.0; var h := 4.4; var T := 2.5
	w.pad("pale", tx, tz, T * 2, T * 2, 4.0, pale * 0.8); w.floor_("tiles", tx, 0.016, tz, T * 2 - 0.2, T * 2 - 0.1, Color(0.9, 0.8, 0.8))
	for sx in [-1.0, 1.0]:
		for sz in [-1.0, 1.0]: w.box("oldbrick", Vector3(tx + sx * (T - 0.4), h / 2, tz + sz * (T - 0.4)), Vector3(0.8, h, 0.8))
	var fa := Vector3(tx - T, 0, tz + T - 0.15); var fb := Vector3(tx + T, 0, tz + T - 0.15)
	w.gate(fa, fb, [1.75, 3.25, 0.0, 2.4], "iron"); w.pane(fa, fb, [0.8, 1.75, 0.0, 3.6]); w.pane(fa, fb, [3.25, 4.2, 0.0, 3.6]); w.pane(fa, fb, [1.75, 3.25, 2.4, 3.6])
	for sx in [-1.0, 1.0]: w.pane(Vector3(tx + sx * (T - 0.15), 0, tz + T), Vector3(tx + sx * (T - 0.15), 0, tz - T), [0.8, 4.2, 0.0, 3.6])
	for e in [[Vector3(tx, h - 0.35, tz + T - 0.15), Vector3(T * 2, 0.9, 0.3)], [Vector3(tx, h - 0.35, tz - T + 0.15), Vector3(T * 2, 0.9, 0.3)], [Vector3(tx - T + 0.15, h - 0.35, tz), Vector3(0.3, 0.9, T * 2)], [Vector3(tx + T - 0.15, h - 0.35, tz), Vector3(0.3, 0.9, T * 2)]]: w.box("pale", e[0], e[1], Vector3.ZERO, pale)
	for sz in [-1.0, 1.0]: w.pane(Vector3(tx - T, h, tz + sz * (T - 0.1)), Vector3(tx + T, h, tz + sz * (T - 0.1)), [0.0, T * 2, 0.0, 2.0], "panesold")
	for i in 8: # the round roof
		var a0 := PI * i / 8.0; var a1 := PI * (i + 1) / 8.0
		var p0 := Vector3(tx - cos(a0) * T, h + 1.6 + sin(a0) * 1.5, 0); var p1 := Vector3(tx - cos(a1) * T, h + 1.6 + sin(a1) * 1.5, 0)
		if i != 5: g.quad("panesold", p0 + Vector3(0, 0, tz - T), p0 + Vector3(0, 0, tz + T), p1 + Vector3(0, 0, tz + T), p1 + Vector3(0, 0, tz - T), Vector3(tx, h, tz), Vector2(4, 1))
		w.soft(func() -> void:
			for z in [tz - T, tz + T]: g.tube("iron", [p0 + Vector3(0, 0, z), p1 + Vector3(0, 0, z)], [0.09, 0.09], 4, 1, Color(2.2, 2.3, 2.6)))
	for sx in [-1.0, 1.0]: w.pane(Vector3(tx + sx * T, h, tz - T), Vector3(tx + sx * T, h, tz + T), [0.0, T * 2, 0.0, 1.6], "panesold")
	w.steps(tx, tz + T, 3.0, "pale", pale * 0.85)
	# outside: a planter gone wild, a fence, a bare pole
	for i in 7:
		var a := 0.5 + i * 0.28
		var p := Vector3(3.2 + cos(a) * 3.4, 0, 6.4 + sin(a) * 2.6)
		p.y = w.ground.call(p.x, p.z)
		w.box("pale", p + Vector3(0, 0.15, 0), Vector3(1.0, 0.8, 0.35), Vector3(0, -a + PI / 2, 0), pale * 0.9)
	w.soft(func() -> void:
		for i in 6: g.ball("leaf_oak", Vector3(1.6 + i * 0.75, w.ground.call(1.6 + i * 0.75, 6.4) + 0.5, 6.2 + 0.5 * (i % 2)), Vector3(0.7, 0.6, 0.7), 4, 6, 0.2, i, 2, Color(1.5, 0.7, 1.3) if i % 2 else Color(0.8, 1, 0.7)))
	for i in 9:
		var p := Vector3(-16.0 + i * 2.0, 0, 9.4)
		p.y = w.ground.call(p.x, p.z)
		g.tube("iron", [p - Vector3(0, 0.5, 0), p + Vector3(w.r.randf_range(-0.15, 0.15), 1.4, 0)], [0.05, 0.05], 4, 1, Color(1.5, 1.3, 1.2))
		if i < 8 and i != 4: g.quad("chain", p, Vector3(p.x + 2, w.ground.call(p.x + 2, 9.4), 9.4), Vector3(p.x + 2, w.ground.call(p.x + 2, 9.4) + 1.3, 9.4), p + Vector3(0, 1.3, 0), Vector3(0, 0, 0), Vector2(2, 1.3))
	var fp := Vector3(-3, w.ground.call(-3, 8), 8)
	g.tube("iron", [fp - Vector3(0, 0.5, 0), fp + Vector3(0, 4, 0), fp + Vector3(0.5, 8.2, 0)], [0.09, 0.07, 0.05], 5, 1, Color(2.4, 2.4, 2.5))
	# decades of leaves
	w.ivy(Vector3(-X, 0, Z1), Vector3(X * 0.42, 0, Z1), TOP, 0.42, 0.28); w.ivy(Vector3(X, 0, Z0), Vector3(-X, 0, Z0), TOP, 0.35, 0.28); w.ivy(Vector3(-X, 0, Z0), Vector3(-X, 0, Z1), TOP, 0.5, 0.28); w.ivy(Vector3(X, 0, Z1), Vector3(X, 0, Z0), TOP, 0.5, 0.28)
	for i in 10: w.drape(Vector3(w.r.randf_range(-X, X), TOP, Z1 + 0.35), 1.2, w.r.randf_range(1.5, 3.5), 0.0, Color(0.9, 1.1, 0.8))
	for i in 7: w.fern(Vector3(w.r.randf_range(-15, 15), 0.02, w.r.randf_range(2.2, 3.6)), 0.7)
	w.sapling(Vector3(14.6, 0, -2.6), 5.2); w.sapling(Vector3(-2.0, F + 0.1, -1.6), 3.6)
	w.trunk(Vector3(-10.2, 0, -6.6), 0.0, [["mushroom", 1, 4]]); w.trunk(Vector3(5.2, 0, -6.6), 0.0, [["bluepaint", 1, 2], ["redpaint", 1, 2]]); w.trunk(Vector3(-14.8, F + 0.13, -5.6), PI / 2, [["glowjar", 1, 1], ["glowstone", 1, 3]], 3)
	w.bit("oldkey", Vector3(-6.2, 0.05, 3.2)); w.bit("ribbon", Vector3(1.6, 0.05, -2.4)); w.bit("feather", Vector3(-8, F + 0.2, 0.5)); w.bit("bell", Vector3(tx + 1.4, 0.05, tz))
	w.house = true

# ---------- jungle ----------
static func church(w: Works) -> void:
	var g := w.g
	var X := 5.4; var Z := 10.5; var H := 6.0; var m := "ashlar"
	w.pad(m, 0, 0, X * 2 + 0.6, Z * 2 + 0.6, 8.0, Color.WHITE * 0.85); w.floor_(m, 0, 0.015, 0, X * 2, Z * 2, Color(0.85, 0.85, 0.8))
	var L := []
	for i in 5: L.append([1.7 + i * 4.0, 2.9 + i * 4.0, 1.4, 4.4])
	for s in [-1.0, 1.0]:
		var a := Vector3(s * X, 0, Z); var b := Vector3(s * X, 0, -Z)
		w.wall(m, a, b, H if s < 0 else H - 0.8, 0.6, L)
		for i in 5: # pointed tops, and the glass that is left
			if (i + int(s)) % 3 != 0: w.pane(a, b, L[i], "panesold", Color(1.3, 0.95, 0.6) if i % 2 else Color(0.8, 0.9, 1.4))
			var c := Vector3(s * X, 4.4, Z - L[i][0] - 0.6)
			g.quad(m, c + Vector3(s * 0.31, -0.6, 0.62), c + Vector3(s * 0.31, 0.02, 0.62), c + Vector3(s * 0.31, 0.02, 0.0), c + Vector3(s * 0.31, 0.02, 0.0), c - Vector3(s, 0, 0)); g.quad(m, c + Vector3(s * 0.31, -0.6, -0.62), c + Vector3(s * 0.31, 0.02, -0.62), c + Vector3(s * 0.31, 0.02, 0.0), c + Vector3(s * 0.31, 0.02, 0.0), c - Vector3(s, 0, 0))
		for i in 6: w.box(m, Vector3(s * (X + 0.6), 1.9, Z - 0.6 - i * 3.86), Vector3(0.9, 3.8, 0.7), Vector3(0, 0, s * 0.1), Color.WHITE * 0.9)
		w.ivy(a, b, H, 0.4, 0.4 * -s, "leaf_jungle", Color(0.8, 1, 0.7))
	w.wall(m, Vector3(-X, 0, Z), Vector3(X, 0, Z), H, 0.7, [[4.4, 6.4, 0.0, 3.2]]); w.wall(m, Vector3(-X, 0, -Z), Vector3(X, 0, -Z), H + 2.5, 0.6)
	for s in [-1.0, 1.0]: g.tri(m, Vector3(s * X, H, Z), Vector3(0, H, Z), Vector3(0, H + 3.6 if s < 0 else H + 2.2, Z), Vector2(0, 1.5), Vector2(2, 1.5), Vector2(2, 0), Vector3(0, H, 0))
	g.quad("stain", Vector3(-1.4, 3.6, Z + 0.37), Vector3(1.4, 3.6, Z + 0.37), Vector3(1.4, 6.4, Z + 0.37), Vector3(-1.4, 6.4, Z + 0.37), Vector3.ZERO); g.quad("stain", Vector3(-1.4, 3.6, Z - 0.37), Vector3(1.4, 3.6, Z - 0.37), Vector3(1.4, 6.4, Z - 0.37), Vector3(-1.4, 6.4, Z - 0.37), Vector3(0, 5, 20))
	w.gate(Vector3(-X, 0, Z), Vector3(X, 0, Z), [4.4, 6.4, 0.0, 3.2])
	# roof: whole over the altar, ribs and sky over the rest
	var half := X + 0.5
	for s in [-1.0, 1.0]:
		for i in 11:
			var z := -Z + (i + 0.5) * Z * 2 / 11.0
			if i > 5 and w.r.randf() < 0.65 or i == 7: continue
			w.box("roof_stone", Vector3(s * half * 0.5, H + 1.95, z), Vector3(half / cos(0.62), 0.16, Z * 2 / 11.0), Vector3(0, 0, -s * 0.62), Color(0.75, 0.85, 0.7))
	for i in 5:
		var z := -Z + 2.2 + i * 4.0
		for s in [-1.0, 1.0]: w.box("bark", Vector3(s * half * 0.5, H + 1.78, z), Vector3(half / cos(0.62), 0.22, 0.22), Vector3(0, 0, -s * 0.62), Color.WHITE * 0.8)
		w.box("bark", Vector3(0, H + 0.1, z), Vector3(X * 2, 0.24, 0.24), Vector3.ZERO, Color.WHITE * 0.8)
	for i in 5: # pews
		for s in [-1.0, 1.0]:
			if w.r.randf() < 0.2: continue
			var z := 6.6 - i * 2.0
			var turn := Vector3(0, w.r.randf_range(-0.12, 0.12), 0)
			w.box("oldplanks", Vector3(s * 3.0, 0.46, z), Vector3(3.2, 0.08, 0.5), turn, Color(0.75, 0.62, 0.5)); w.box("oldplanks", Vector3(s * 3.0, 0.8, z + 0.26), Vector3(3.2, 0.62, 0.07), turn, Color(0.7, 0.58, 0.46))
			for e in [-1.4, 1.4]: w.box("oldplanks", Vector3(s * 3.0 + e, 0.23, z), Vector3(0.1, 0.46, 0.5), turn, Color(0.6, 0.5, 0.4))
	# who they came to see
	w.box(m, Vector3(0, 0.2, -7.6), Vector3(6.4, 0.4, 5.0)); w.box(m, Vector3(0, 0.1, -4.9), Vector3(6.4, 0.2, 0.6)); w.box(m, Vector3(0, 0.75, -8.6), Vector3(2.2, 0.8, 2.0), Vector3.ZERO, Color.WHITE * 1.1)
	w.statues.append([Vector3(0, 1.15, -8.6), PI, 2.35]); w.block(Vector3(0, 1.15, -8.6), Vector3(1.2, 4.0, 1.2))
	w.box("pale", Vector3(0, 0.85, -6.3), Vector3(2.0, 0.9, 0.8), Vector3.ZERO, Color(0.8, 0.85, 0.75))
	for x in [-3.4, 3.4]: g.quad("carving", Vector3(x - 1, 1.1, -Z + 0.32), Vector3(x + 1, 1.1, -Z + 0.32), Vector3(x + 1, 3.1, -Z + 0.32), Vector3(x - 1, 3.1, -Z + 0.32), Vector3(x, 2, -Z - 5))
	for x in [-1.6, 1.6]: # candles, long out
		for i in 4: g.tube("pale", [Vector3(x + 0.16 * (i % 2), 0.4, -6.0 - 0.17 * i), Vector3(x + 0.16 * (i % 2), 0.6 + 0.12 * ((i * 3) % 4), -6.0 - 0.17 * i)], [0.06, 0.05], 5, 1, Color(1.1, 1.05, 0.9))
	for i in 14: w.drape(Vector3(w.r.randf_range(-4.5, 4.5), H + 0.3, w.r.randf_range(-7, 9)), 1.0, w.r.randf_range(1.2, 3.0), w.r.randf() * TAU, Color(0.85, 1.1, 0.7))
	for i in 9: w.fern(Vector3(w.r.randf_range(-4.8, 4.8), 0.02, w.r.randf_range(-4, 9)), 0.8)
	w.rubble(Vector3(3.6, 0, 5.6), 1.6, 9, m, 0.8); w.rubble(Vector3(6.6, w.ground.call(6.6, 7), 7), 1.6, 6, m, 0.9)
	w.steps(0, Z + 0.3, 3.4, m, Color.WHITE * 0.9)
	w.trunk(Vector3(-3.6, 0.4, -9.2), 0.0, [["cocoabean", 2, 5], ["moonlamp", 0, 1]], 2)
	w.bit("ring", Vector3(0.3, 1.35, -6.3)); w.bit("moonbell", Vector3(-0.5, 1.35, -6.2)); w.bit("star", Vector3(2.6, 0.45, -8.4)); w.bit("skull", Vector3(4.4, 0.05, 2.0))
	w.house = true

# ---------- fields ----------
static func henge(w: Works) -> void:
	var stone := func(x: float, z: float, yaw: float, tall: float, tip := 0.0) -> void:
		var y: float = w.ground.call(x, z)
		w.box("rock", Vector3(x, y + tall / 2 - 0.5, z), Vector3(1.5, tall + 1.0, 0.85), Vector3(tip, yaw, w.r.randf_range(-0.05, 0.05)), Color(0.9, 0.92, 0.86) * w.r.randf_range(0.85, 1.05), 1.6)
	var n := 14
	for i in n:
		var a := TAU * i / n
		if i in [4, 9]: # down
			w.box("rock", Vector3(cos(a) * 10.5, w.ground.call(cos(a) * 10.5, sin(a) * 10.5) + 0.35, sin(a) * 10.5), Vector3(3.6, 0.85, 1.5), Vector3(0.06, -a + 0.4, 0.05), Color(0.85, 0.9, 0.8), 1.6); continue
		stone.call(cos(a) * 9.5, sin(a) * 9.5, PI / 2 - a, 3.6, 0.22 if i == 11 else 0.0)
		if i in [0, 1, 6, 7, 12]: # a lintel to the next one
			var b := TAU * (i + 1) / n
			var p := Vector2(cos(a) + cos(b), sin(a) + sin(b)) * 4.75
			var y := maxf(w.ground.call(cos(a) * 9.5, sin(a) * 9.5), w.ground.call(cos(b) * 9.5, sin(b) * 9.5))
			w.box("rock", Vector3(p.x, y + 3.9, p.y), Vector3(5.0, 0.7, 0.95), Vector3(0, PI / 2 - (a + b) / 2, 0), Color(0.88, 0.9, 0.84), 1.6)
	for i in 3: # three great arches inside
		var a := -PI / 2 + (i - 1) * 1.15
		var c := Vector2(cos(a), sin(a)) * 5.0
		var side := Vector2(-sin(a), cos(a)) * 1.25
		stone.call(c.x + side.x, c.y + side.y, PI / 2 - a, 4.9); stone.call(c.x - side.x, c.y - side.y, PI / 2 - a, 4.9)
		w.box("rock", Vector3(c.x, w.ground.call(c.x, c.y) + 5.2, c.y), Vector3(4.3, 0.8, 1.1), Vector3(0, PI / 2 - a, 0), Color(0.92, 0.94, 0.86), 1.6)
	var y0: float = w.ground.call(0, 0)
	w.box("rock", Vector3(0, y0 + 0.3, 0), Vector3(2.8, 1.2, 1.4), Vector3(0, 0.1, 0), Color(1.05, 1.05, 1.0), 1.6)
	w.soft(func() -> void:
		for i in 16: var v := Vector2.from_angle(w.r.randf() * TAU) * w.r.randf_range(2, 10); w.g.ball("grass", Vector3(v.x, w.ground.call(v.x, v.y) + 0.05, v.y), Vector3(0.7, 0.3, 0.7), 3, 6, 0.1, i, 1, Color(1.0, 1.3, 0.7)))
	w.bit("crystal", Vector3(0.6, y0 + 0.95, 0)); w.bit("star", Vector3(-0.6, y0 + 0.95, 0.1)); w.bit("moonbell", Vector3(0, y0 + 0.95, -0.2))
	for i in 5: var v := Vector2.from_angle(i * 1.3) * 7; w.bit(["bone", "feather", "antler", "stone", "moonbell"][i], Vector3(v.x, w.ground.call(v.x, v.y) + 0.05, v.y))

# ---------- redwoods ----------
static func shack(w: Works) -> void:
	var X := w.r.randf_range(2.6, 3.4); var Z := w.r.randf_range(2.6, 3.4); var H := 2.6; var m := "oldplanks"
	w.pad(m, 0, 0.7, X * 2 + 0.3, Z * 2 + 1.8, 5.0, Color.WHITE * 0.7)
	var a := Vector3(-X, 0, Z); var b := Vector3(X, 0, Z); var c := Vector3(X, 0, -Z); var d := Vector3(-X, 0, -Z)
	var win := [Z - 0.6, Z + 0.6, 1.0, 2.0]
	w.wall(m, a, b, H, 0.16, [[X - 0.55, X + 0.55, 0.0, 2.1]]); w.wall(m, b, c, H, 0.16, [win]); w.wall(m, c, d, H, 0.16); w.wall(m, d, a, H, 0.16, [win])
	w.pane(b, c, win); w.pane(d, a, win); w.boards(b, c, win); w.boards(d, a, win, 2)
	w.gate(a, b, [X - 0.55, X + 0.55, 0.0, 2.1])
	w.gable("roof_wood", -X, X, -Z, Z, H, 1.7, 0.45, m, Color(0.8, 0.75, 0.72), 0.12)
	for x in [-X + 0.1, X - 0.1]: w.g.tube("bark", [Vector3(x, -0.2, Z + 1.5), Vector3(x + 0.12, 2.3, Z + 1.45)], [0.09, 0.08], 5)
	w.box("roof_wood", Vector3(0, 2.45, Z + 0.95), Vector3(X * 2 + 0.6, 0.1, 1.7), Vector3(0.2, 0, 0.05), Color(0.7, 0.68, 0.66))
	w.steps(0, Z + 1.6, 1.8, m, Color.WHITE * 0.8)
	w.set_down("bed", Vector3(-X + 0.75, 0, -Z + 1.2)); w.set_down("table", Vector3(X - 0.9, 0, -Z + 0.6)); w.set_down("chair", Vector3(X - 0.8, 0, Z + 0.75), 0.4)
	w.set_down("barrel", Vector3(-X - 0.65, w.ground.call(-X - 0.65, 0.4), 0.4))
	w.soft(func() -> void:
		for q in [[-X, H, -Z, 1, 1], [X, H, Z, -1, -1], [X, H, -Z, -1, 1]]: # old webs in the corners
			w.g.tri("tuft", Vector3(q[0], q[1], q[2]), Vector3(q[0] + q[3] * 0.9, q[1] - 0.05, q[2]), Vector3(q[0], q[1] - 0.2, q[2] + q[4] * 0.9), Vector2.ZERO, Vector2(1, 0), Vector2(0, 1), Vector3.ZERO, Color(1.6, 1.6, 1.7)))
	w.ivy(c, d, H, 0.35, 0.12, "leaf_pine", Color(1.1, 1.2, 1.0)); w.fern(Vector3(X + 0.8, w.ground.call(X + 0.8, 1), 1), 1.0); w.fern(Vector3(-X - 0.8, w.ground.call(-X - 0.8, -1.6), -1.6), 1.1)
	w.trunk(Vector3(X - 0.7, 0, Z - 0.9), -PI / 2, [["toasted", 1, 3], ["syrup", 0, 1]]); w.bit("mushroom", Vector3(X - 0.9, 0.78, -Z + 0.6)); w.bit("antler", Vector3(0, 0.05, -Z + 0.6))
	w.house = true

# ---------- fungi haven ----------
static func mushhouse(w: Works) -> void:
	var g := w.g
	w.mound("pale", 0, 0, 7.2, 7.2, 5.0, Color(0.8, 0.72, 0.7)); w.disc("planks", 0, 0.04, 0, 6.3, 6.3)
	var stem := [[3.7, -0.5], [3.4, 0.0], [3.15, 1.0], [3.0, 2.1], [2.9, 3.0], [2.95, 3.5]]
	w.shell("pale", stem, 16, 2.1, Color(1.15, 1.08, 0.96)); w.shell("pale", [[3.0, 0.0], [2.85, 1.0], [2.75, 2.1], [2.65, 3.0], [2.7, 3.4]], 16, 2.1, Color(1.1, 0.96, 0.82))
	var cap := [[2.7, 3.3], [5.2, 2.9], [5.5, 3.5], [4.9, 4.7], [3.6, 5.9], [1.8, 6.7], [0.01, 6.95]]
	w.shell("pale", cap.slice(0, 2), 16, -1, Color(1.1, 0.95, 0.85)); w.shell("capred", cap.slice(1), 16, -1)
	var on_cap := func(a: float, t: float, off: float) -> Vector3: # a point on the cap itself, facets and all
		var i := clampi(int(t), 1, 5)
		var q := lerpf(cap[i][0], cap[i + 1][0], t - i)
		var y := lerpf(cap[i][1], cap[i + 1][1], t - i)
		var n := Vector2(cap[i + 1][1] - cap[i][1], cap[i][0] - cap[i + 1][0]).normalized()
		var rad: float = q * cos(PI / 16) / cos(fposmod(a + PI / 16, PI / 8) - PI / 16) + n.x * off
		return Vector3(sin(a) * rad, y + n.y * off, cos(a) * rad)
	for q in [[0.15, 3.4, 0.62], [0.75, 2.5, 0.42], [1.35, 3.2, 0.66], [2.0, 2.4, 0.4], [2.6, 3.5, 0.6], [3.2, 2.5, 0.5], [3.9, 3.3, 0.64], [4.5, 2.4, 0.42], [5.1, 3.4, 0.6], [5.75, 2.5, 0.5], [0.8, 4.5, 0.42], [3.0, 4.6, 0.45], [5.0, 4.5, 0.4]]: # white spots
		var i := clampi(int(q[1]), 1, 5)
		var step_ := Vector2(cap[i + 1][0] - cap[i][0], cap[i + 1][1] - cap[i][1]).length()
		var r0: float = lerpf(cap[i][0], cap[i + 1][0], q[1] - i)
		var top: Vector3 = on_cap.call(q[0], q[1], 0.17)
		for k in 9:
			var a := TAU * k / 9.0; var b := TAU * (k + 1) / 9.0
			var pa := Vector2(q[0] + cos(a) * q[2] / r0, q[1] + sin(a) * q[2] / step_); var pb := Vector2(q[0] + cos(b) * q[2] / r0, q[1] + sin(b) * q[2] / step_)
			var ea: Vector3 = on_cap.call(pa.x, pa.y, 0.1); var eb: Vector3 = on_cap.call(pb.x, pb.y, 0.1)
			g.tri("white", top, ea, eb, Vector2.ZERO, Vector2(1, 0), Vector2(0, 1), Vector3(0, 3, 0), Color(0.97, 0.95, 0.9))
			g.quad("white", on_cap.call(pa.x, pa.y, -0.04), on_cap.call(pb.x, pb.y, -0.04), eb, ea, top - top.normalized() * 0.1, Vector2.ONE, Color(0.86, 0.84, 0.8))
	# a round door frame and round windows
	var z := 3.16
	var hoop := []
	for i in 9: hoop.append(Vector3(cos(PI * i / 8.0) * 0.72, 1.55 + sin(PI * i / 8.0) * 0.8, z + 0.08))
	g.tube("planks", [Vector3(0.72, 0, z + 0.2)] + hoop + [Vector3(-0.72, 0, z + 0.2)], [0.13, 0.13, 0.13, 0.13, 0.13, 0.13, 0.13, 0.13, 0.13, 0.13, 0.13], 5, 4)
	var s := sin(PI / 16) * 3.2
	w.gates.append([Vector3(-s, 0, z - 0.06), 0.0, s * 2, 2.1, "planks"])
	for a in [1.35, -1.35, 2.7]:
		var o := Vector3(sin(a), 0, cos(a))
		var p := o * 3.08 + Vector3(0, 1.75, 0)
		var side := Vector3(o.z, 0, -o.x)
		var ring := []
		for i in 13: ring.append(p + o * 0.04 + side * cos(TAU * i / 12.0) * 0.5 + Vector3(0, sin(TAU * i / 12.0) * 0.5, 0))
		g.tube("planks", ring, [0.08, 0.08, 0.08, 0.08, 0.08, 0.08, 0.08, 0.08, 0.08, 0.08, 0.08, 0.08, 0.08], 4, 4)
		w.soft(func() -> void:
			for off in [0.06, -0.42]: g.quad("window", p + o * off - side * 0.42 - Vector3(0, 0.42, 0), p + o * off + side * 0.42 - Vector3(0, 0.42, 0), p + o * off + side * 0.42 + Vector3(0, 0.42, 0), p + o * off - side * 0.42 + Vector3(0, 0.42, 0), Vector3(0, 1.7, 0) if off > 0 else p * 3))
	g.tube("wall_stone", [Vector3(-2.6, 4.6, -1.6), Vector3(-2.7, 7.4, -1.7)], [0.42, 0.36], 7, 2); g.tube("wall_stone", [Vector3(-2.7, 7.4, -1.7), Vector3(-2.7, 7.65, -1.7)], [0.5, 0.5], 7, 0.3)
	w.steps(0, 3.53, 1.8, "pale", Color(1, 0.9, 0.85))
	w.set_down("bed", Vector3(-1.6, 0, -0.9), 0.35); w.set_down("table", Vector3(1.5, 0, -1.2), 0.6); w.set_down("rug", Vector3(0, 0.02, 0.6)); w.set_down("stoneseat", Vector3(0.6, 0, -2.0), 0.0)
	for i in 5: var a := 1.0 + i * 1.1; var p := Vector3(sin(a) * 4.7, 0, cos(a) * 4.7); p.y = w.ground.call(p.x, p.z); g.tube("pale", [p - Vector3(0, 0.3, 0), p + Vector3(0, 0.5 + 0.12 * i, 0)], [0.12, 0.09], 5); g.ball("capred", p + Vector3(0, 0.55 + 0.12 * i, 0), Vector3(0.38, 0.24, 0.38), 4, 7)
	w.lamps.append([Vector3(0, 2.7, 0), Color(1.0, 0.7, 0.4), 6.0]); w.soft(func() -> void: g.ball("white*glow", Vector3(0, 2.9, 0), Vector3(0.16, 0.2, 0.16), 4, 6, 0, 1, 1, Color(1, 0.8, 0.5)))
	w.trunk(Vector3(2.0, 0, 0.7), -PI / 2, [["mushroom", 3, 8], ["glowcap", 2, 5], ["stew", 1, 2]]); w.bit("glowcap", Vector3(1.5, 0.78, -1.2)); w.bit("eyeball", Vector3(-1.9, 0.05, 1.2))
	w.house = true

# ---------- beanland ----------
static func beanhouse(w: Works) -> void:
	var g := w.g
	w.mound("dirt", 0, -0.35, 8.6, 5.2, 5.0, Color(0.8, 0.62, 0.52)); w.pad("beanskin", 0, 2.2, 2.9, 1.6, 5.0, Color.WHITE * 0.6); w.disc("planks", 0, 0.04, -0.35, 8.4, 5.0)
	var bend := func(p: Vector3) -> Vector3: return p + Vector3(0, 0, -0.055 * p.x * p.x) # beans curve
	for skin in 2: # outside and in
		var R := Vector3(5.6, 2.9, 3.3) if skin == 0 else Vector3(5.35, 2.65, 3.05)
		var rings := 14; var sides := 18
		var pt := func(i: int, k: int) -> Vector3:
			var t := PI * i / rings; var a := TAU * (k - 0.5) / sides
			var fat := 1.0 - 0.12 * exp(-pow((t - PI / 2) * 2.4, 2.0)) # a waist
			return bend.call(Vector3(-cos(t) * R.x, 1.9 + sin(t) * cos(a) * R.y * fat, sin(t) * sin(a) * R.z * fat))
		for i in rings:
			for k in sides:
				var c: Vector3 = (pt.call(i, k) + pt.call(i + 1, k + 1)) * 0.5
				if absf(c.x) < 0.9 and c.z > 0 and c.y < 2.5 and c.y > -0.6: continue # the doorway
				if c.y < -0.7: continue
				var u := Vector2(i * 0.5, k * 0.5)
				g.tri("beanskin" if skin == 0 else "planks", pt.call(i, k), pt.call(i + 1, k), pt.call(i + 1, k + 1), u, u + Vector2(0.5, 0), u + Vector2(0.5, 0.5), Vector3(c.x * 0.6, 1.9, c.z * 0.2), Color(1.1, 1.0, 0.95) if skin == 0 else Color(0.95, 0.8, 0.66))
				g.tri("beanskin" if skin == 0 else "planks", pt.call(i, k), pt.call(i + 1, k + 1), pt.call(i, k + 1), u, u + Vector2(0.5, 0.5), u + Vector2(0, 0.5), Vector3(c.x * 0.6, 1.9, c.z * 0.2), Color(1.1, 1.0, 0.95) if skin == 0 else Color(0.95, 0.8, 0.66))
	# the front: a porch wall that fills the gap, with a silly round-topped door
	for s in [-1.0, 1.0]: w.box("beanskin", Vector3(s * 1.12, 1.2, 2.15), Vector3(0.5, 2.7, 1.1), Vector3.ZERO, Color(0.9, 0.82, 0.76))
	var a0 := Vector3(-1.35, 0, 2.75); var b0 := Vector3(1.35, 0, 2.75)
	w.wall("beanskin", a0, b0, 2.95, 0.5, [[0.7, 2.0, 0.0, 2.1]], Color(0.9, 0.82, 0.76)); w.gate(a0 + Vector3(0, 0, 0.1), b0 + Vector3(0, 0, 0.1), [0.7, 2.0, 0.0, 2.1], "planks")
	var hoop := []
	for i in 9: hoop.append(Vector3(cos(PI * i / 8.0) * 0.8, 1.7 + sin(PI * i / 8.0) * 0.72, 3.05))
	g.tube("bark", [Vector3(0.8, 0, 3.05)] + hoop + [Vector3(-0.8, 0, 3.05)], [0.14, 0.14, 0.14, 0.14, 0.14, 0.14, 0.14, 0.14, 0.14, 0.14, 0.14], 5, 4, Color(1.3, 1.1, 0.8))
	w.soft(func() -> void:
		var seam := []
		for i in 12: var t := 0.35 + i * 0.218; seam.append(bend.call(Vector3(-cos(t) * 5.65, 1.95 + sin(t) * 2.88 * (1.0 - 0.12 * exp(-pow((t - PI / 2) * 2.4, 2.0))), 0.15)))
		g.tube("beanskin", seam, [0.05, 0.12, 0.14, 0.14, 0.14, 0.14, 0.14, 0.14, 0.14, 0.14, 0.12, 0.05], 5, 6, Color(0.5, 0.42, 0.4)))
	for x in [-3.0, 3.0]: # round windows like eyes
		var p: Vector3 = bend.call(Vector3(x, 2.25, 2.83))
		var ring := []
		for i in 13: ring.append(p + Vector3(cos(TAU * i / 12.0) * 0.55, sin(TAU * i / 12.0) * 0.55, 0.1))
		g.tube("bark", ring, [0.1, 0.1, 0.1, 0.1, 0.1, 0.1, 0.1, 0.1, 0.1, 0.1, 0.1, 0.1, 0.1], 4, 4, Color(1.3, 1.1, 0.8))
		w.soft(func() -> void:
			g.quad("window", p + Vector3(-0.5, -0.5, 0.1), p + Vector3(0.5, -0.5, 0.1), p + Vector3(0.5, 0.5, 0.1), p + Vector3(-0.5, 0.5, 0.1), Vector3.ZERO); g.quad("window", p + Vector3(-0.5, -0.5, -0.6), p + Vector3(0.5, -0.5, -0.6), p + Vector3(0.5, 0.5, -0.6), p + Vector3(-0.5, 0.5, -0.6), p * 3))
	w.soft(func() -> void: # it has started to grow
		g.tube("leaf_pad", [Vector3(1.2, 4.3, -0.2), Vector3(1.5, 5.6, -0.2), Vector3(1.1, 6.8, 0)], [0.22, 0.14, 0.08], 6, 3)
		for i in 4: Flora.frond(g, "broadleaf", Vector3(1.1, 6.7, 0), i * 1.57 + 0.4, 2.0, 0.7, 0.9, 0.7))
	w.steps(0, 3.0, 1.8, "beanskin", Color.WHITE * 0.8)
	w.set_down("bed", bend.call(Vector3(-3.4, 0, 0.5)), 1.57); w.set_down("table", Vector3(2.4, 0, -1.4), 0.2); w.set_down("chair", Vector3(1.4, 0, -1.5), 1.2); w.set_down("rug", Vector3(0, 0.02, 0.4))
	w.trunk(Vector3(3.7, 0, 0.1), -PI / 2, [["coffeebean", 3, 8], ["redbean", 2, 6], ["blackbean", 2, 6]]); w.bit("coffeebean", Vector3(2.4, 0.78, -1.4)); w.bit("bell", Vector3(-1.6, 0.05, -1.6))
	w.house = true

# ---------- snow ----------
static func igloo(w: Works) -> void:
	w.mound("snow", 0, 0, 8.0, 8.0, 5.0, Color(0.97, 0.97, 1.0)); w.pad("snow", 0, 4.4, 2.5, 2.4, 5.0, Color(0.97, 0.97, 1.0)); w.disc("snow", 0, 0.03, 0, 6.8, 6.8, Color(0.95, 0.95, 1.0))
	for q in [[3.6, 1.0], [3.25, 0.86]]:
		var rows := []
		for i in 7: var t := PI / 2 * i / 6.0; rows.append([maxf(cos(t) * q[0], 0.01), sin(t) * q[0] * 0.98])
		w.shell("icebrick", rows, 14, 2.52, Color.WHITE * q[1], Vector3.ONE, Vector2(7, 4))
	for s in [-1.0, 1.0]: w.wall("icebrick", Vector3(s * 0.95, 0, 3.0), Vector3(s * 0.95, 0, 5.2), 1.5, 0.35)
	for i in 5: # the tunnel's round top
		var a0 := PI * i / 5.0; var a1 := PI * (i + 1) / 5.0
		w.g.quad("icebrick", Vector3(cos(a0) * 1.1, 1.45 + sin(a0) * 0.75, 2.9), Vector3(cos(a0) * 1.1, 1.45 + sin(a0) * 0.75, 5.25), Vector3(cos(a1) * 1.1, 1.45 + sin(a1) * 0.75, 5.25), Vector3(cos(a1) * 1.1, 1.45 + sin(a1) * 0.75, 2.9), Vector3(0, 1.2, 4), Vector2(1, 0.5))
	w.box("icebrick", Vector3(0, 2.29, 2.72), Vector3(1.75, 0.56, 0.95), Vector3.ZERO, Color.WHITE * 0.97) # over the way in
	var A := Vector3(-0.95, 0, 5.1); var B := Vector3(0.95, 0, 5.1)
	w.gate(A, B, [0.15, 1.75, 0.0, 1.95], "fur")
	w.steps(0, 5.6, 1.8, "snow")
	w.g.ball("fur", Vector3(-1.7, 0.2, -0.9), Vector3(1.0, 0.3, 1.5), 4, 8, 0.1, 3, 3, Color(1.2, 1.1, 1.0)); w.g.ball("fur", Vector3(-1.7, 0.45, -2.0), Vector3(0.5, 0.18, 0.3), 4, 7, 0.1, 4, 1, Color(1.6, 1.5, 1.4))
	for i in 7: var a := TAU * i / 7.0; w.g.ball("rock", Vector3(0.6 + cos(a) * 0.55, 0.08, 0.2 + sin(a) * 0.55), Vector3(0.18, 0.14, 0.18), 3, 5, 0.1, i)
	w.soft(func() -> void:
		for i in 3: w.g.tube("bark", [Vector3(0.6 + cos(i * 2.1) * 0.4, 0.05, 0.2 + sin(i * 2.1) * 0.4), Vector3(0.6, 0.25, 0.2)], [0.07, 0.05], 4, 1, Color(0.35, 0.3, 0.3)))
	w.trunk(Vector3(1.9, 0, -1.2), -0.9, [["skewer", 1, 3], ["broth", 1, 2]]); w.bit("bone", Vector3(0.2, 0.05, -2.2)); w.bit("skull", Vector3(-0.4, 0.05, -2.0))
	w.house = true

# ---------- icy lake: whoever carved these had time ----------
static func icework(w: Works) -> void:
	var g := w.g
	var c := Color(1.25, 1.3, 1.35)
	var stand := func(x: float, z: float) -> Vector3: w.box("icebrick", Vector3(x, 0.25, z), Vector3(1.7, 0.7, 1.7), Vector3(0, w.r.randf_range(-0.3, 0.3), 0), Color.WHITE); return Vector3(x, 0.6, z)
	var p: Vector3 = stand.call(0.0, 0.0) # a hat, taller than anyone
	g.tube("ice", [p + Vector3(0, 0.0, 0), p + Vector3(0, 0.12, 0)], [2.2, 2.1], 12, 1, c); g.cap("ice", p + Vector3(0, 0.12, 0), 2.1, 12, p, c)
	g.tube("ice", [p + Vector3(0, 0.1, 0), p + Vector3(0, 1.4, 0), p + Vector3(0.2, 2.7, 0), p + Vector3(0.7, 3.7, 0), p + Vector3(1.3, 3.9, 0)], [1.3, 1.0, 0.62, 0.28, 0.05], 10, 3, c); g.tube("ice", [p + Vector3(0, 0.25, 0), p + Vector3(0, 0.6, 0)], [1.33, 1.24], 10, 1, c * 0.8)
	p = stand.call(-6.0, -3.0) # an open hand
	g.tube("ice", [p, p + Vector3(0, 1.0, 0)], [0.42, 0.5], 8, 1, c); g.ball("ice", p + Vector3(0, 1.5, 0), Vector3(0.75, 0.8, 0.34), 5, 8, 0.03, 2, 2, c)
	for i in 4: g.tube("ice", [p + Vector3(-0.5 + i * 0.33, 2.0, 0), p + Vector3(-0.6 + i * 0.4, 2.7, 0.1), p + Vector3(-0.66 + i * 0.44, 3.15 - absf(i - 1.5) * 0.14, 0.32)], [0.17, 0.15, 0.1], 6, 1, c)
	g.tube("ice", [p + Vector3(0.6, 1.4, 0), p + Vector3(1.1, 1.8, 0.1), p + Vector3(1.25, 2.3, 0.25)], [0.2, 0.16, 0.1], 6, 1, c)
	p = stand.call(6.0, -3.5) # a crescent staff
	g.tube("ice", [p, p + Vector3(0.1, 2.0, 0), p + Vector3(0, 3.6, 0)], [0.2, 0.15, 0.14], 7, 3, c)
	var moon := []; var fat := []
	for i in 9: var a := -PI * 0.5 + (i - 4) * 0.5; moon.append(p + Vector3(cos(a) * 0.9, 4.5 + sin(a) * 0.9, 0)); fat.append(0.22 * sin(PI * (i + 0.6) / 9.2))
	g.tube("ice", moon, fat, 6, 3, c); g.ball("ice", p + Vector3(0, 4.55, 0), Vector3(0.3, 0.4, 0.3), 2, 5, 0, 1, 1, c * 1.1)
	p = stand.call(-4.5, 5.0) # a wave that never landed
	for i in 7: g.tube("ice", [p + Vector3(-0.8 + i * 0.27, -0.2, -0.4), p + Vector3(-0.8 + i * 0.27, 1.3, -0.6), p + Vector3(-0.8 + i * 0.27, 2.2 + 0.12 * (i % 2), 0.0), p + Vector3(-0.8 + i * 0.27, 1.8, 0.7), p + Vector3(-0.8 + i * 0.27, 1.35, 0.6)], [0.4, 0.3, 0.22, 0.14, 0.03], 5, 3, c * (0.9 + 0.04 * i))
	p = stand.call(5.0, 4.5) # a tower with a tiny door
	turret(w, p, 0.8, 2.6, "ice", c, 6, 0.0); turret(w, p + Vector3(0.9, 0, 0.3), 0.4, 1.7, "ice", c * 0.95, 5, 0.0); g.box("ice", p + Vector3(0, 0.4, 0.86), Vector3(0.4, 0.8, 0.1), Vector3.ZERO, c * 0.5)
	var arch := []
	for i in 11: var a := PI * i / 10.0; arch.append(Vector3(cos(a) * 2.2, -0.2 + sin(a) * 3.6, 8.0))
	g.tube("ice", arch, [0.5, 0.42, 0.36, 0.33, 0.32, 0.32, 0.32, 0.33, 0.36, 0.42, 0.5], 6, 5, c)
	w.rubble(Vector3(2.2, 0.1, -6.5), 1.6, 9, "ice", 0.9) # one did not make it
	w.trunk(Vector3(1.4, 0.1, -6.0), 0.4, [["crystal", 1, 1], ["glowstone", 1, 2]]); w.bit("crystal", Vector3(-6.0, 0.6, -2.0)); w.bit("star", Vector3(5.0, 0.6, 5.7))

# ---------- lake ----------
static func boathouse(w: Works) -> void:
	w.board = Vector3(0, 0.7, 4.0)
	var g := w.g; var m := "oldplanks"
	for x in [-3.6, -1.2, 1.2, 3.6]: g.tube("bark", [Vector3(x, 0.05, -4.6), Vector3(x, 0.05, 4.8)], [0.5, 0.5], 7, 4)
	w.box(m, Vector3(0, 0.55, 0), Vector3(9.0, 0.16, 9.8))
	var X := 3.0; var Z0 := -4.0; var Z1 := 1.8; var y := 0.63; var H := 2.6
	var a := Vector3(-X, y, Z1); var b := Vector3(X, y, Z1); var c := Vector3(X, y, Z0); var d := Vector3(-X, y, Z0)
	var win := [2.1, 3.7, 0.9, 2.0]
	w.wall("wall_wood", a, b, H, 0.2, [[1.0, 2.1, 0.0, 2.1], [3.4, 4.8, 0.9, 2.0]], Color(0.75, 0.95, 1.1)); w.wall("wall_wood", b, c, H, 0.2, [win], Color(0.75, 0.95, 1.1)); w.wall("wall_wood", c, d, H, 0.2, [], Color(0.75, 0.95, 1.1)); w.wall("wall_wood", d, a, H, 0.2, [win], Color(0.75, 0.95, 1.1))
	w.gate(a, b, [1.0, 2.1, 0.0, 2.1]); w.pane(a, b, [3.4, 4.8, 0.9, 2.0], "panesold"); w.pane(b, c, win, "panesold"); w.pane(d, a, win)
	w.gable("roof_wood", -X, X, Z0, Z1, y + H, 1.8, 0.5, "wall_wood", Color(0.85, 0.8, 0.8))
	for x in [-4.2, 4.2]:
		for i in 5: g.tube("bark", [Vector3(x, 0.6, -4.5 + i * 2.2), Vector3(x, 1.5, -4.5 + i * 2.2)], [0.07, 0.06], 5)
		g.tube("bark", [Vector3(x, 1.4, -4.5), Vector3(x, 1.4, 4.3)], [0.05, 0.05], 4, 5)
	g.tube("bark", [Vector3(3.6, 0.6, 4.2), Vector3(3.6, 2.5, 4.2), Vector3(3.2, 2.7, 4.2)], [0.07, 0.06, 0.05], 5); w.lamps.append([Vector3(3.15, 2.4, 4.2), Color(1.0, 0.65, 0.3), 8.0]); w.soft(func() -> void: g.ball("white*glow", Vector3(3.15, 2.45, 4.2), Vector3(0.13, 0.17, 0.13), 4, 6, 0, 1, 1, Color(1, 0.8, 0.5)))
	w.set_down("chair", Vector3(-2.2, y, 3.2), 0.4); w.set_down("barrel", Vector3(2.2, y, 3.3)); w.set_down("bed", Vector3(-2.1, y, -2.7)); w.set_down("table", Vector3(1.9, y, -3.3)); w.set_down("rug", Vector3(0, y + 0.02, -1.2))
	w.trunk(Vector3(2.3, y, -0.6), -PI / 2, [["fiber", 3, 8], ["rope", 1, 3], ["jam", 1, 2]]); w.bit("shell", Vector3(1.9, y + 0.78, -3.3)); w.bit("ribbon", Vector3(-3.4, y + 0.05, 4.2))
	w.house = true

# ---------- overgrown forest ----------
static func treehouse(w: Works) -> void:
	var g := w.g; var y := 6.4; var m := "oldplanks"; var lo: float = w.ground.call(0, 0)
	g.tube("bark", [Vector3(0, lo - 1, 0), Vector3(0, lo + 1.0, 0), Vector3(0.1, 3.5, 0), Vector3(0, y, 0), Vector3(0.2, y + 5.0, -0.3)], [2.1, 1.35, 1.1, 1.0, 0.6], 9, 5, Color(0.9, 0.92, 0.78))
	for i in 5: var a := i * 1.26 + 0.3; g.tube("bark", [Vector3(cos(a) * 0.8, lo + 1.2, sin(a) * 0.8), Vector3(cos(a) * 2.4, lo + 0.1, sin(a) * 2.4), Vector3(cos(a) * 3.4, lo - 0.6, sin(a) * 3.4)], [0.5, 0.32, 0.1], 5, 2, Color(0.9, 0.92, 0.78))
	w.box(m, Vector3(0, y, 0.6), Vector3(7.2, 0.16, 7.6)) # the platform goes round the trunk
	for q in [[-2.6, -2.2], [2.6, -2.2], [-2.6, 3.2], [2.6, 3.2]]: g.tube("bark", [Vector3(q[0] * 0.25, y - 2.8, q[1] * 0.25), Vector3(q[0], y - 0.1, q[1])], [0.16, 0.12], 5, 2)
	var X := 3.0; var Z0 := -2.7; var Z1 := 2.6; var H := 2.5
	var a := Vector3(-X, y + 0.08, Z1); var b := Vector3(X, y + 0.08, Z1); var c := Vector3(X, y + 0.08, Z0); var d := Vector3(-X, y + 0.08, Z0)
	var win := [2.0, 3.3, 0.9, 1.9]
	w.wall(m, a, b, H, 0.16, [[3.9, 5.0, 0.0, 2.1]]); w.wall(m, b, c, H, 0.16, [win]); w.wall(m, c, d, H, 0.16, [win]); w.wall(m, d, a, H, 0.16, [win])
	w.pane(b, c, win); w.pane(c, d, win, "panesold"); w.pane(d, a, win); w.boards(d, a, win, 2)
	w.gate(a, b, [3.9, 5.0, 0.0, 2.1]); w.gable("roof_wood", -X, X, Z0, Z1, y + H + 0.08, 1.6, 0.4, m, Color(0.8, 0.9, 0.7))
	for x in [-3.5, 3.5]: g.tube("bark", [Vector3(x, y, 4.3), Vector3(x, y + 0.95, 4.3)], [0.07, 0.06], 5); g.tube("bark", [Vector3(x, y + 0.9, 4.3), Vector3(x, y + 0.9, 2.8)], [0.05, 0.05], 4)
	g.tube("bark", [Vector3(-3.5, y + 0.9, 4.3), Vector3(0.9, y + 0.86, 4.3)], [0.05, 0.05], 4)
	# the ladder, up to the open corner of the porch
	var lx := 2.2; var lz := 4.62; var foot: float = w.ground.call(lx, lz + 0.2)
	w.soft(func() -> void:
		for s in [-0.3, 0.3]: g.tube("bark", [Vector3(lx + s, foot - 0.4, lz + 0.12), Vector3(lx + s, y + 0.9, lz)], [0.06, 0.05], 5, 6)
		for i in int((y - foot + 0.6) / 0.38): g.tube("bark", [Vector3(lx - 0.34, foot + 0.25 + i * 0.38, lz + 0.08), Vector3(lx + 0.34, foot + 0.25 + i * 0.38 + w.r.randf_range(-0.04, 0.04), lz + 0.08)], [0.04, 0.04], 4))
	w.ladders.append([Vector3(lx, foot, lz + 0.45), Vector3(lx, y + 0.1, lz + 0.45), Vector3(0, 0, -1)])
	w.soft(func() -> void: # its crown
		for i in 7: var t := i * 0.9; g.ball("leaf_oak", Vector3(cos(t) * 3.4, y + 5.2 + 0.5 * (i % 3), sin(t) * 3.4 - 0.3), Vector3(2.6, 1.6, 2.6), 4, 6, 0.17, i, 3.0, Color(0.75, 0.95, 0.65) * (0.82 + 0.05 * i))
		g.ball("leaf_oak", Vector3(0, y + 7.2, -0.3), Vector3(3.2, 1.8, 3.2), 4, 7, 0.17, 9, 3.0, Color(0.85, 1.1, 0.7)))
	for i in 8: var t := i * 0.8; w.drape(Vector3(cos(t) * 3.6, y - 0.05 if i % 2 else y + 4.6, 0.6 + sin(t) * 3.7), 1.1, w.r.randf_range(1.4, 3.0), t, Color(0.85, 1.1, 0.7))
	w.set_down("bed", Vector3(-2.2, y + 0.08, -1.3)); w.set_down("bench", Vector3(1.9, y + 0.08, -2.2)); w.set_down("rug", Vector3(-1.4, y + 0.1, 1.6), 1.57)
	w.trunk(Vector3(2.3, y + 0.08, -0.6), -PI / 2, [["blueapple", 2, 6], ["pie", 0, 1], ["feather", 1, 2]], 2); w.bit("feather", Vector3(1.8, y + 0.7, -2.2)); w.bit("oldkey", Vector3(-2.8, y + 0.13, 3.8)); w.bit("thorn", Vector3(-1.8, lo + 0.3, 2.6))
	w.house = true

# ---------- pond ----------
static func outhouse(w: Works) -> void:
	var m := "oldplanks"; var X := 0.95; var Z := 1.05; var H := 2.4
	w.pad(m, 0, 0, X * 2 + 0.3, Z * 2 + 0.3, 3.0, Color.WHITE * 0.7)
	var a := Vector3(-X, 0, Z); var b := Vector3(X, 0, Z); var c := Vector3(X, 0, -Z); var d := Vector3(-X, 0, -Z)
	w.wall(m, a, b, H, 0.12, [[0.45, 1.45, 0.0, 2.0]]); w.wall(m, b, c, H, 0.12); w.wall(m, c, d, H, 0.12); w.wall(m, d, a, H, 0.12)
	w.gate(a, b, [0.45, 1.45, 0.0, 2.0], "moondoor")
	w.box("roof_wood", Vector3(0, H + 0.12, 0), Vector3(X * 2 + 0.6, 0.1, Z * 2 + 0.7), Vector3(0.16, 0, 0.03), Color(0.8, 0.85, 0.75))
	w.box(m, Vector3(0, 0.25, -0.65), Vector3(X * 2 - 0.12, 0.5, 0.75), Vector3.ZERO, Color.WHITE * 1.05); w.soft(func() -> void: w.g.tube("bark", [Vector3(0, 0.5, -0.62), Vector3(0, 0.55, -0.62)], [0.3, 0.27], 10, 1, Color(1.4, 1.2, 1.0)); w.g.cap("demon", Vector3(0, 0.535, -0.62), 0.22, 10, Vector3.ZERO, Color.BLACK))
	w.steps(0, Z + 0.15, 1.2, m, Color.WHITE * 0.8)
	w.ivy(d, a, H, 1.0, 0.1); w.fern(Vector3(X + 0.5, w.ground.call(X + 0.5, 0.2), 0.2), 0.8); w.fern(Vector3(-X - 0.5, w.ground.call(-X - 0.5, -0.8), -0.8), 0.9)
	w.bit(["ring", "oldkey", "eyeball", "bell"][w.r.randi() % 4], Vector3(0.6, 0.55, -0.55)); w.bit("fiber", Vector3(-0.62, 0.55, -0.5)); w.bit("shadowberry", Vector3(-0.6, 0.05, 0.4))

# ---------- the ocean's boats ----------
static func hull(w: Works, m: String, L: float, W: float, top: float, keel: float, rise: float, col := Color.WHITE, blunt := 0.7) -> void: # the bow is at -z, so you steer the way you look
	var n := 9
	var at := func(i: int, row: int, s: float) -> Vector3:
		var t := float(i) / n
		var half := W * 0.5 * (lerpf(blunt, 1.0, sin(minf(t * 2.2, 1.0) * PI / 2)) if t < 0.5 else sqrt(maxf(1.0 - pow((t - 0.5) * 2.0, 2.4), 0.0)))
		var up := rise * pow(absf(t - 0.4) / 0.6, 2.0)
		return Vector3(s * half * [1.0, 0.86, 0.3][row], [top + up, lerpf(top, -keel, 0.55) + up * 0.4, -keel + up * 0.3][row], L * (0.5 - t))
	for i in n:
		for s in [-1.0, 1.0]:
			for row in 2: w.g.quad(m, at.call(i, row, s), at.call(i + 1, row, s), at.call(i + 1, row + 1, s), at.call(i, row + 1, s), Vector3(0, 0, L * (0.5 - (i + 0.5) / n)), Vector2(L / n / 2, 0.5), col * (0.95 if row else 1.0))
		w.g.quad(m, at.call(i, 2, -1.0), at.call(i, 2, 1.0), at.call(i + 1, 2, 1.0), at.call(i + 1, 2, -1.0), Vector3(0, 9, 0), Vector2.ONE, col * 0.7)
		w.soft(func() -> void:
			for s in [-1.0, 1.0]: w.g.tube("bark", [at.call(i, 0, s), at.call(i + 1, 0, s)], [0.07 + W * 0.008, 0.07 + W * 0.008], 4, 1, Color(1.2, 1.1, 1.0)))
	for row in 2: w.g.quad(m, at.call(0, row, -1.0), at.call(0, row, 1.0), at.call(0, row + 1, 1.0), at.call(0, row + 1, -1.0), Vector3.ZERO, Vector2(W / 2, 0.5), col)
static func deck(w: Works, m: String, L: float, W: float, y: float, col := Color.WHITE, blunt := 0.7) -> void:
	var n := 9
	for i in n:
		var h := []
		for q in [i, i + 1]: var t := float(q) / n; h.append(W * 0.5 * 0.97 * (lerpf(blunt, 1.0, sin(minf(t * 2.2, 1.0) * PI / 2)) if t < 0.5 else sqrt(maxf(1.0 - pow((t - 0.5) * 2.0, 2.4), 0.0))))
		var z0 := L * (0.5 - float(i) / n); var z1 := L * (0.5 - float(i + 1) / n)
		w.g.quad(m, Vector3(-h[0], y, z0), Vector3(h[0], y, z0), Vector3(h[1], y, z1), Vector3(-h[1], y, z1), Vector3(0, y - 5, 0), Vector2(W / 2, L / n / 2), col)
static func rowboat(w: Works) -> void:
	hull(w, "oldplanks", 4.4, 1.7, 0.55, 0.35, 0.35, Color(0.8, 0.95, 1.05)); deck(w, "oldplanks", 4.2, 1.45, 0.14, Color.WHITE * 0.8)
	for z in [-0.9, 0.5, 1.6]: w.box("planks", Vector3(0, 0.42, z), Vector3(1.5 if z < 1 else 1.2, 0.07, 0.34))
	for s in [-1.0, 1.0]: # the oars really row
		var o := Geo.new()
		o.tube("bark", [Vector3(-s * 0.6, 0.16, 0), Vector3(0, 0, 0), Vector3(s * 1.35, -0.42, 0)], [0.04, 0.045, 0.04], 5, 2, Color(1.4, 1.2, 1.0)); o.box("planks", Vector3(s * 1.6, -0.5, 0), Vector3(0.62, 0.05, 0.2), Vector3(0, 0, -s * 0.31))
		w.oars.append([Vector3(s * 0.84, 0.62, 0.0), s, o])
	w.bit("rope", Vector3(0.1, 0.2, -1.4)); w.bit(["shell", "ring", "bone", "ribbon"][w.r.randi() % 4], Vector3(-0.2, 0.2, 1.1))
	w.boat = {"speed": 4.6, "turn": 1.0, "seat": Vector3(0, 0.0, 0.55), "say": "Take the oars"}
	w.board = Vector3(0, 0.2, 0.0)
static func sailboat(w: Works) -> void:
	hull(w, "planks", 8.4, 2.9, 1.0, 0.6, 0.6, Color(1.1, 1.05, 1.0)); deck(w, "oldplanks", 8.1, 2.65, 0.42)
	w.g.tube("bark", [Vector3(0, 0.3, -0.8), Vector3(0, 8.4, -0.8)], [0.13, 0.07], 6, 5); w.g.tube("bark", [Vector3(0, 1.9, -0.7), Vector3(0.7, 2.1, 3.0)], [0.08, 0.06], 5, 3)
	w.soft(func() -> void:
		w.g.tri("sail", Vector3(0, 2.0, -0.7), Vector3(0.7, 2.2, 2.9), Vector3(0, 8.1, -0.75), Vector2(0, 2), Vector2(1.4, 2), Vector2(0, 0), Vector3(-9, 4, 0)); w.g.tri("sail", Vector3(0, 1.4, -4.2), Vector3(0.35, 1.7, -1.0), Vector3(0, 7.2, -0.85), Vector2(0, 2), Vector2(1.2, 2), Vector2(1.2, 0), Vector3(-9, 4, 0)))
	w.g.tube("bark", [Vector3(0, 0.9, 4.1), Vector3(0, 1.05, 2.9)], [0.05, 0.04], 5); w.box("planks", Vector3(0, 0.8, 3.0), Vector3(2.0, 0.08, 0.5))
	w.trunk(Vector3(0.6, 0.42, -2.1), PI, [["rope", 1, 4], ["cider", 0, 2]]); w.bit("shell", Vector3(-0.7, 0.47, 0.8))
	w.boat = {"speed": 8.5, "turn": 0.6, "seat": Vector3(0.0, 0.42, 2.2), "say": "Take the tiller"}
	w.board = Vector3(0.5, 0.5, 0.6)
static func trawler(w: Works) -> void:
	w.board = Vector3(0, 1.0, 1.4)
	hull(w, "iron", 14.0, 4.8, 1.7, 0.9, 1.3, Color(1.5, 2.0, 2.4)); deck(w, "oldplanks", 13.6, 4.5, 0.9)
	var y := 0.9; var a := Vector3(-1.4, y, -0.4); var b := Vector3(1.4, y, -0.4); var c := Vector3(1.4, y, -3.4); var d := Vector3(-1.4, y, -3.4)
	w.wall("white", a, b, 2.4, 0.14, [[0.3, 1.35, 0.0, 2.0]], Color(0.75, 0.74, 0.7)); w.gate(a, b, [0.3, 1.35, 0.0, 2.0], "iron")
	for q in [[b, c, [0.5, 2.5, 1.1, 1.9]], [c, d, [0.3, 2.5, 1.1, 1.9]], [d, a, [0.5, 2.5, 1.1, 1.9]]]: w.wall("white", q[0], q[1], 2.4, 0.14, [q[2]], Color(0.75, 0.74, 0.7)); w.pane(q[0], q[1], q[2])
	w.box("iron", Vector3(0, y + 2.46, -1.9), Vector3(3.3, 0.14, 3.6), Vector3.ZERO, Color(1.8, 1.2, 1.0)); w.g.tube("iron", [Vector3(0.7, y + 2.5, -1.2), Vector3(0.7, y + 4.0, -1.2)], [0.3, 0.26], 7, 1, Color(1.9, 1.1, 0.9))
	w.box("iron", Vector3(0, y + 0.55, -3.0), Vector3(1.8, 1.1, 0.4), Vector3.ZERO, Color(1.4, 1.5, 1.6)) # the panel is dead
	w.soft(func() -> void:
		var wheel := []
		for i in 11: wheel.append(Vector3(cos(TAU * i / 10.0) * 0.32, y + 1.25 + sin(TAU * i / 10.0) * 0.32, -2.68))
		w.g.tube("bark", wheel, [0.03, 0.03, 0.03, 0.03, 0.03, 0.03, 0.03, 0.03, 0.03, 0.03, 0.03], 4)
		w.g.quad("chain", Vector3(-2.0, y + 0.3, 5.6), Vector3(1.6, y + 0.1, 5.2), Vector3(1.2, y + 2.6, 3.4), Vector3(-1.4, y + 2.7, 3.5), Vector3(0, 0, 0), Vector2(3, 2), Color(0.7, 1.1, 0.9)))
	for x in [-1.8, 1.8]: w.g.tube("iron", [Vector3(x, y, 4.6), Vector3(x, y + 3.2, 4.6)], [0.09, 0.08], 5, 2, Color(1.9, 1.2, 1.0))
	w.g.tube("iron", [Vector3(-1.8, y + 3.2, 4.6), Vector3(1.8, y + 3.2, 4.6)], [0.09, 0.09], 5, 2, Color(1.9, 1.2, 1.0))
	w.set_down("barrel", Vector3(-1.4, y, 1.6)); w.set_down("barrel", Vector3(1.5, y, 2.4))
	w.trunk(Vector3(-0.8, y, -2.2), PI / 2, [["glowstone", 1, 3], ["rope", 2, 4]], 2); w.trunk(Vector3(1.4, y, 3.6), -PI / 2, [["shell", 1, 3], ["bone", 2, 5]]); w.bit("oldkey", Vector3(0.6, y + 1.15, -3.0))
static func galleon(w: Works) -> void:
	w.board = Vector3(0, 2.8, 4.6)
	hull(w, "oldplanks", 30.0, 8.6, 3.6, 1.8, 2.4, Color(0.85, 0.7, 0.6), 0.8); deck(w, "oldplanks", 29.4, 8.3, 2.7, Color.WHITE, 0.8)
	var y := 2.7
	for q in [[-7.0, 15.0], [0.5, 18.0], [8.0, 7.0]]: # three masts, one of them gone
		w.g.tube("bark", [Vector3(0, 1, q[0]), Vector3(0, q[1], q[0])], [0.42, 0.2], 7, 6)
		if q[1] < 9: continue
		for h in [0.45, 0.75]:
			var yy: float = q[1] * h + 1.0; var wd: float = 5.2 - h * 3.0
			w.g.tube("bark", [Vector3(-wd, yy + 0.2, q[0] - 0.4), Vector3(wd, yy - 0.2, q[0] - 0.4)], [0.12, 0.12], 5, 4)
			w.soft(func() -> void: w.g.quad("sail", Vector3(-wd * 0.95, yy - q[1] * 0.26, q[0] - 1.3), Vector3(wd * 0.95, yy - q[1] * 0.28, q[0] - 1.3), Vector3(wd * 0.95, yy - 0.2, q[0] - 0.4), Vector3(-wd * 0.95, yy + 0.2, q[0] - 0.4), Vector3(0, yy, 99), Vector2(3, 2)))
	w.g.tube("bark", [Vector3(0, 5.0, -13.4), Vector3(0, 7.6, -20.0)], [0.26, 0.1], 6, 4); w.g.tube("bark", [Vector3(-3.5, y + 0.4, 9.2), Vector3(3.8, y + 0.4, 5.6)], [0.22, 0.2], 6, 5)
	# the cabin at the back
	var a := Vector3(-3.1, y, 9.4); var b := Vector3(3.1, y, 9.4); var c := Vector3(3.1, y, 14.2); var d := Vector3(-3.1, y, 14.2); var H := 2.9
	w.wall("oldplanks", a, b, H, 0.24, [[2.5, 3.7, 0.0, 2.2]], Color(0.95, 0.8, 0.7)); w.gate(a, b, [2.5, 3.7, 0.0, 2.2]); w.wall("oldplanks", b, c, H, 0.24, [[1.4, 3.2, 0.9, 2.0]], Color(0.95, 0.8, 0.7)); w.wall("oldplanks", c, d, H, 0.24, [[0.8, 5.4, 0.9, 2.1]], Color(0.95, 0.8, 0.7)); w.wall("oldplanks", d, a, H, 0.24, [[1.6, 3.4, 0.9, 2.0]], Color(0.95, 0.8, 0.7))
	w.pane(b, c, [1.4, 3.2, 0.9, 2.0], "panesold"); w.pane(c, d, [0.8, 5.4, 0.9, 2.1], "panesold", Color(1.4, 1.1, 0.7)); w.pane(d, a, [1.6, 3.4, 0.9, 2.0], "panesold")
	w.box("oldplanks", Vector3(0, y + H + 0.08, 11.8), Vector3(6.9, 0.18, 5.4)); w.box("oldplanks", Vector3(0, y + H + 0.6, 14.3), Vector3(6.6, 0.9, 0.14))
	w.soft(func() -> void: w.box("oldplanks", Vector3(3.62, y + H / 2, 8.2), Vector3(0.7, 0.1, 0.1)))
	w.ladders.append([Vector3(-1.9, y, 9.0), Vector3(-1.9, y + H + 0.2, 9.0), Vector3(0, 0, 1)])
	w.soft(func() -> void:
		for i in 9: w.g.tube("bark", [Vector3(-2.25, y + 0.3 + i * 0.34, 9.22), Vector3(-1.55, y + 0.3 + i * 0.34, 9.22)], [0.04, 0.04], 4))
	w.set_down("bed", Vector3(-2.2, y, 12.8), PI); w.set_down("table", Vector3(1.2, y, 12.6)); w.set_down("rug", Vector3(0, y + 0.02, 11.2)); w.set_down("barrel", Vector3(3.0, y, 4.0)); w.set_down("barrel", Vector3(-3.0, y, 2.2)); w.set_down("barrel", Vector3(-3.1, y, 3.2))
	w.trunk(Vector3(2.4, y, 11.0), -PI / 2, [["ring", 1, 2], ["crystal", 1, 2], ["star", 1, 1], ["punch", 1, 1]], 4); w.trunk(Vector3(-2.6, y, -4.0), PI / 2, [["rope", 2, 6], ["torch", 2, 6]], 2); w.trunk(Vector3(2.4, y, -8.4), -PI / 2, [["cider", 1, 3]], 2)
	w.bit("skull", Vector3(1.2, y + 0.8, 12.6)); w.bit("bell", Vector3(0.6, y + 0.05, -11.0)); w.bit("feather", Vector3(0, y + H + 0.2, 11.8))
	w.house = true

# ---------- under the sea ----------
static func castle(w: Works) -> void:
	var m := "ashlar"; var c := Color(0.8, 0.95, 0.9); var R := 13.0
	w.pad(m, 0, 0, R * 2, R * 2, 6.0, c * 0.7)
	for i in 4:
		var a := PI / 4 + i * PI / 2
		var p := Vector3(cos(a), 0, sin(a)) * R * 1.35
		turret(w, p, 2.4, [19.5, 9.0, 13.0, 6.0][i], m, c, 8, 6.0)
	var ring := [Vector3(-R, 0, R), Vector3(R, 0, R), Vector3(R, 0, -R), Vector3(-R, 0, -R)]
	for i in 4:
		var a: Vector3 = ring[i]; var b: Vector3 = ring[(i + 1) % 4]
		w.wall(m, a, b, 6.0 if i != 1 else 3.4, 1.0, [[R - 1.8, R + 1.8, 0.0, 4.2]] if i == 0 else ([[6, 11, 1.4, 3.4]] if i == 1 else [[4, 5.4, 2, 4.4], [12, 13.4, 2, 4.4], [20, 21.4, 2, 4.4]]), c)
		var u := (b - a).normalized()
		for k in 9: if k % 2 == 0 and i != 1: w.box(m, a + u * (3.0 + k * 2.5) + Vector3(0, 6.4, 0), Vector3(1.3, 0.9, 1.0), Vector3(0, atan2(-u.z, u.x), 0), c)
	# the hall in the middle
	var H := 7.0
	var q := [Vector3(-5, 0, 3), Vector3(5, 0, 3), Vector3(5, 0, -7), Vector3(-5, 0, -7)]
	w.wall(m, q[0], q[1], H, 0.8, [[3.8, 6.2, 0.0, 3.6]], c); w.wall(m, q[1], q[2], H - 2, 0.8, [[2, 3.4, 1.6, 4.4], [6, 7.4, 1.6, 4.4]], c); w.wall(m, q[2], q[3], H, 0.8, [], c); w.wall(m, q[3], q[0], H - 1, 0.8, [[2, 3.4, 1.6, 4.4], [6, 7.4, 1.6, 4.4]], c)
	for x in [-2.8, 2.8]:
		for z in [0.5, -2.5, -5.0]: w.g.tube(m, [Vector3(x, 0, z), Vector3(x, 5.6 if z < 0 else 2.6, z)], [0.5, 0.42], 8, 3, c)
	w.box(m, Vector3(0, 0.25, -5.4), Vector3(3.4, 0.5, 2.2), Vector3.ZERO, c); w.set_down("stoneseat", Vector3(0, 0.5, -5.8)) # a throne
	w.g.quad("carving", Vector3(-1.6, 2.0, -6.58), Vector3(1.6, 2.0, -6.58), Vector3(1.6, 5.2, -6.58), Vector3(-1.6, 5.2, -6.58), Vector3(0, 3, -20), Vector2.ONE, c)
	w.rubble(Vector3(8, 0, 6), 3.5, 14, m, 1.5); w.rubble(Vector3(-8, 0, -9), 2.6, 9, m, 1.3); w.rubble(Vector3(9.5, 0, 0), 2.6, 10, m, 1.2)
	w.soft(func() -> void:
		for i in 40: # weed on everything
			var p := Vector3(w.r.randf_range(-R, R), 0, w.r.randf_range(-R, R)); var h := w.r.randf_range(1.5, 5.0); var t := w.r.randf() * TAU; var s := Vector3(cos(t), 0, sin(t)) * 0.4
			w.g.quad("kelp*sway", p - s, p + s, p + s + Vector3(0, h, 0), p - s + Vector3(0, h, 0), p + Vector3(0, 0, 9), Vector2(1, h / 2), Color(0.8, 1, 0.9)))
	w.lamps.append([Vector3(0, 2.5, -4.4), Color(0.25, 0.8, 0.75), 12.0]); w.soft(func() -> void: for i in 5: w.g.ball("white*glow", Vector3(-2 + i, 0.4 + 0.3 * (i % 2), -6.2), Vector3.ONE * 0.12, 3, 5, 0, 1, 1, Color(0.4, 1, 0.9)))
	w.trunk(Vector3(-1.7, 0, -3.9), 0.0, [["star", 1, 2], ["crystal", 1, 3], ["ring", 1, 2], ["glowstone", 2, 5]], 4); w.trunk(Vector3(4.0, 0, 1.6), -PI / 2, [["shell", 2, 5]], 2); w.trunk(Vector3(-10.5, 0, 8.5), PI / 2, [["brick", 5, 12], ["skull", 1, 1]], 2)
	var tp := Vector3(cos(PI / 4), 0, sin(PI / 4)) * R * 1.35
	w.bit("bell", tp + Vector3(0.6, 19.9, 0)); w.bit("star", tp + Vector3(-0.8, 19.9, 0.5)); w.bit("crystal", Vector3(0, 1.1, -5.5)); w.bit("bone", Vector3(2, 0.05, 6)); w.bit("shell", Vector3(-3, 0.05, 8))
static func reef(w: Works) -> void:
	var g := w.g; var y0: float = w.ground.call(0, 0)
	g.ball("rock", Vector3(0, y0 + 0.2, 0), Vector3(3.6, 1.5, 3.2), 5, 9, 0.12, 5, 3, Color(1.0, 0.85, 0.8))
	w.soft(func() -> void: # a home for something small
		for i in 70:
			var a := i * 2.4; var d := sqrt(i / 70.0) * 2.7; var p := Vector3(cos(a) * d, y0 + 1.6 - d * d * 0.11, sin(a) * d * 0.9); var o := Vector3(cos(a), 0, sin(a)) * (0.25 + d * 0.22)
			var tall := w.r.randf_range(0.9, 1.5); var col := Color(1.5, 0.75, 1.0) if i % 5 else Color(1.7, 1.2, 0.8)
			g.tube("goo", [p, p + o * 0.5 + Vector3(0, tall * 0.6, 0), p + o + Vector3(0, tall, 0)], [0.13, 0.11, 0.1], 5, 1, col); g.ball("goo", p + o + Vector3(0, tall + 0.05, 0), Vector3.ONE * 0.16, 3, 5, 0, 1, 1, Color(1.9, 1.5, 1.7)))
	for i in 9: # corals crowding round, and an arch to swim through
		var a := TAU * i / 9.0 + 0.2; var p := Vector3(cos(a) * 5.8, 0, sin(a) * 5.8); p.y = w.ground.call(p.x, p.z)
		var col: Color = [Color(1.9, 0.7, 0.6), Color(1.8, 1.3, 0.5), Color(1.2, 0.7, 1.8), Color(0.6, 1.5, 1.6)][i % 4]
		for k in 5: var t := k * 1.26 + i; g.tube("pale", [p - Vector3(0, 0.3, 0), p + Vector3(cos(t) * 0.5, 0.9, sin(t) * 0.5), p + Vector3(cos(t) * 0.8, 1.5 + 0.25 * (k % 3), sin(t) * 0.8)], [0.24, 0.16, 0.08], 5, 1, col)
	var arch := []
	for i in 9: var a := PI * i / 8.0; arch.append(Vector3(cos(a) * 3.0, w.ground.call(0, 7.4) - 0.3 + sin(a) * 3.4, 7.4))
	g.tube("rock", arch, [0.9, 0.7, 0.6, 0.55, 0.55, 0.55, 0.6, 0.7, 0.9], 7, 6, Color(1.2, 0.9, 0.85))
	w.trunk(Vector3(-4.4, w.ground.call(-4.4, -4.0) - 0.12, -4.0), 0.7, [["shell", 2, 5], ["ring", 0, 1], ["sand", 2, 6]], 2)
	for i in 5: var a := i * 1.3; var p := Vector3(cos(a) * 4.2, 0, sin(a) * 4.2); w.bit("shell" if i % 2 else "sand", Vector3(p.x, w.ground.call(p.x, p.z) + 0.1, p.z))
