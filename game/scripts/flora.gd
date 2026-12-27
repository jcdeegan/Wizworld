class_name Flora
# What grows in each biome, and what it looks like. Shapes are built in code like everything else.
# [kind, how many in a full 40 m tile, lowest ground, highest ground, room it needs, size]
const GROWS := {
	Biomes.BEACH: [["palm", 7, 1.0, 9, 4.5, 1.0], ["pebble", 3, 0.9, 9, 0, 1.0], ["shell", 0.12, 0.3, 2, 0, 1.0], ["seagrass", 14, 1.3, 9, 0, 1.0], ["rock", 0.7, 0.5, 9, 3, 0.8]],
	Biomes.MARSH: [["deadtree", 6, -0.6, 9, 4, 1.0], ["reed", 34, -0.7, 2.2, 0, 1.25], ["lily", 20, -4, -0.25, 1.2, 1.0], ["mushroom", 4, 0.9, 9, 0, 1.0], ["shadowbush", 1.6, 0.9, 9, 2, 1.0], ["bone", 0.7, 0.9, 9, 0, 1.0], ["moss", 6, 0.5, 9, 1.5, 1.0]],
	Biomes.JUNGLE: [["kapok", 5, 1.2, 60, 6.5, 1.0], ["palm", 4, 1.0, 60, 4, 1.15], ["bigleaf", 26, 0.9, 60, 1.6, 1.0], ["fern", 26, 0.9, 60, 0, 1.2], ["vinerock", 1.6, 1, 60, 4, 1.2], ["bush", 2, 1, 60, 2, 1.0]],
	Biomes.FIELDS: [["flowers", 60, 1, 60, 0, 1.0], ["oak", 0.7, 1.2, 60, 9, 1.15], ["blueapple", 0.35, 1.2, 60, 9, 1.0], ["bush", 1.2, 1, 60, 2, 1.0], ["pebble", 3, 0.9, 60, 0, 1.0], ["rock", 0.6, 1, 60, 4, 1.0], ["haygrass", 30, 1, 60, 0, 1.0]],
	Biomes.REDWOOD: [["redwood", 7, 1.3, 60, 8.5, 1.0], ["fern", 40, 1, 60, 0, 1.0], ["glowcap", 2.5, 1, 60, 0, 1.2], ["mushroom", 5, 1, 60, 0, 1.0], ["log", 1.2, 1.2, 60, 5, 1.0], ["moonbell", 1.6, 1, 60, 0, 1.0], ["rock", 1, 1, 60, 4, 1.0]],
	Biomes.FUNGI: [["bigcap", 9, 1.1, 60, 6, 1.0], ["midcap", 12, 1, 60, 2.5, 1.0], ["mushroom", 14, 0.9, 60, 0, 1.6], ["glowcap", 12, 0.9, 60, 0, 1.6], ["puffball", 7, 1, 60, 1.5, 1.0]],
	Biomes.BEAN: [["beanstalk", 3.5, 1.1, 60, 7, 1.0], ["cocoa", 5, 1.1, 60, 5, 1.0], ["coffee", 9, 1, 60, 2.2, 1.0], ["blackbean", 6, 1, 60, 1.6, 1.0], ["redbean", 6, 1, 60, 1.6, 1.0], ["greenbean", 6, 1, 60, 1.6, 1.0], ["beanrock", 4, 1, 60, 3.5, 1.0]],
	Biomes.SNOWPINE: [["snowpine", 15, 1, 60, 3.6, 1.1], ["snowrock", 2.4, 1, 60, 3.5, 1.1], ["drift", 5, 1, 60, 3, 1.0], ["bone", 0.4, 1, 60, 0, 1.0], ["bush", 1, 1, 60, 2, 0.9]],
	Biomes.ICELAKE: [["icespike", 2.2, -20, 0.1, 5, 1.0], ["snowpine", 9, 0.9, 60, 4, 1.0], ["snowrock", 3, 0.7, 60, 3.5, 1.0], ["drift", 4, 0.8, 60, 3, 1.0]],
	Biomes.LAKE: [["reed", 40, -0.6, 1.6, 0, 1.2], ["lily", 7, -2.2, -0.3, 1.2, 1.0], ["oak", 3, 1.3, 60, 6, 1.0], ["pine", 3, 1.6, 60, 4, 1.0], ["flowers", 12, 1, 60, 0, 1.0], ["pebble", 6, 0.2, 60, 0, 1.0], ["kelp", 8, -20, -3, 0, 0.6]],
	Biomes.OVERGROWN: [["oldoak", 5.5, 1.2, 60, 7, 1.0], ["oak", 5, 1.1, 60, 4.5, 1.0], ["fern", 34, 1, 60, 0, 1.0], ["bigleaf", 8, 1, 60, 1.6, 0.8], ["haygrass", 36, 1, 60, 0, 1.1], ["shadowbush", 1.5, 1, 60, 2, 1.0], ["bush", 4, 1, 60, 2, 1.1], ["log", 1, 1.2, 60, 5, 0.9], ["vinerock", 1.2, 1, 60, 4, 1.0], ["moss", 6, 0.9, 60, 1.5, 1.0]],
	Biomes.POND: [["reed", 30, -0.6, 1.4, 0, 1.1], ["lily", 30, -4, -0.25, 1.1, 1.0], ["willow", 2.2, 0.9, 60, 8, 1.0], ["flowers", 26, 1, 60, 0, 1.0], ["bush", 2, 1, 60, 2, 1.0], ["blueapple", 0.3, 1.2, 60, 8, 1.0], ["haygrass", 14, 0.9, 60, 0, 1.0]],
	Biomes.OCEAN: [["kelp", 14, -20, -5, 0, 1.0], ["rock", 1.6, -20, -4, 4, 1.7], ["pebble", 2, 0.3, 60, 0, 1.0]],
	Biomes.TROPIC: [["coral", 20, -20, -1.6, 1.8, 1.0], ["fancoral", 12, -20, -1.6, 1.5, 1.0], ["tubecoral", 8, -20, -1.6, 1.5, 1.0], ["anemone", 10, -20, -1.4, 1.5, 1.0], ["kelp", 4, -20, -3, 0, 0.7], ["palm", 5, 1.0, 60, 4, 1.0], ["seagrass", 8, 1.0, 60, 0, 1.0]]}
# trees and boulders: hits to bring down, what you get, how wide the solid part is (0 means a ball, like a boulder)
const TREES := {"palm": [5, "wood", 5, 0.28], "deadtree": [4, "wood", 4, 0.34], "kapok": [9, "wood", 12, 0.95], "redwood": [14, "wood", 20, 1.5], "bigcap": [6, "mushroom", 7, 0.62], "beanstalk": [6, "greenbean", 9, 0.6], "cocoa": [5, "cocoabean", 5, 0.32],
	"snowpine": [5, "wood", 6, 0.38], "oldoak": [8, "wood", 11, 0.85], "willow": [6, "wood", 7, 0.5], "vinerock": [5, "stone", 6, 0.0], "snowrock": [5, "stone", 6, 0.0], "beanrock": [4, "beans", 4, 0.0], "icespike": [4, "", 0, 0.45]}
const STONY := ["rock", "vinerock", "snowrock", "beanrock", "icespike", "sandrock", "ribs", "spire"]
const PICK := {"flowers": ["redflower", 2, "Pick flowers"], "coffee": ["coffeebean", 3, "Pick coffee beans"], "blackbean": ["blackbean", 3, "Pick black beans"], "redbean": ["redbean", 3, "Pick red beans"], "greenbean": ["greenbean", 3, "Pick green beans"]}
const FAR := {"redwood": 135.0, "kapok": 130.0, "bigcap": 130.0, "beanstalk": 125.0, "oldoak": 115.0, "palm": 115.0, "willow": 110.0, "icespike": 120.0, "flowers": 42.0, "fern": 42.0, "haygrass": 40.0, "seagrass": 42.0, "bigleaf": 62.0, "midcap": 70.0, "lily": 60.0, "drift": 85.0, "coral": 60.0, "fancoral": 60.0, "anemone": 60.0, "tubecoral": 60.0, "coffee": 70.0}

static func round_(r: RandomNumberGenerator, i: int, n: int, wob := 0.3) -> float: return TAU * i / n + r.randf_range(-wob, wob)
static func frond(g: Geo, m: String, root: Vector3, a: float, long: float, up: float, drop: float, wide: float, col := Color.WHITE) -> void: # a leaf that arches out and hangs
	var out := Vector3(cos(a), 0, sin(a))
	var side := Vector3(-sin(a), 0, cos(a)) * wide
	var p := [root, root + out * long * 0.45 + Vector3(0, up, 0), root + out * long * 0.85 + Vector3(0, up - drop * 0.45, 0), root + out * long + Vector3(0, up - drop, 0)]
	var w := [0.35, 1.0, 0.8, 0.12]
	for i in 3:
		var u0 := i / 3.0
		var u1 := (i + 1) / 3.0
		var A: Vector3 = p[i] - side * w[i]
		var B: Vector3 = p[i] + side * w[i]
		var C: Vector3 = p[i + 1] + side * w[i + 1]
		var D: Vector3 = p[i + 1] - side * w[i + 1]
		var under: Vector3 = (A + C) * 0.5 - Vector3(0, 3, 0)
		g.tri(m, A, B, C, Vector2(0, u0), Vector2(1, u0), Vector2(1, u1), under, col); g.tri(m, A, C, D, Vector2(0, u0), Vector2(1, u1), Vector2(0, u1), under, col)
static func bean(g: Geo, at: Vector3, r: float, col: Color, turn := 0.0) -> void: # the shape every bean has: fat, bent, with a seam
	var d := Vector3(cos(turn), 0, sin(turn))
	var s := Vector3(-d.z, 0, d.x)
	g.tube("skin", [at - d * r * 1.25, at - d * r * 0.95 + s * r * 0.12, at + s * r * 0.3, at + d * r * 0.95 + s * r * 0.12, at + d * r * 1.25], [r * 0.12, r * 0.55, r * 0.68, r * 0.55, r * 0.12], 7, 1, col)
static func cap_(g: Geo, at: Vector3, w: float, tall: float, col: Color, spots: int, r: RandomNumberGenerator) -> void: # a mushroom top: dome above, gills under
	var rows := [[1.0, 0.0], [0.93, 0.38], [0.66, 0.76], [0.3, 0.96], [0.0, 1.0]]
	for i in 4:
		for k in 9:
			var a := TAU * k / 9
			var b := TAU * (k + 1) / 9
			var q := func(row: Array, an: float) -> Vector3: return at + Vector3(cos(an) * row[0] * w, row[1] * tall, sin(an) * row[0] * w)
			var A: Vector3 = q.call(rows[i], a)
			var B: Vector3 = q.call(rows[i], b)
			var C: Vector3 = q.call(rows[i + 1], b)
			var D: Vector3 = q.call(rows[i + 1], a)
			g.quad("skin", A, B, C, D, at, Vector2(1, 1), col * (0.82 + 0.07 * i))
	for k in 18: # gills, dark and light in turn
		var a := TAU * k / 18
		var b := TAU * (k + 1) / 18
		g.tri("pale", at + Vector3(0, tall * 0.12, 0), at + Vector3(cos(a) * w, 0, sin(a) * w), at + Vector3(cos(b) * w, 0, sin(b) * w), Vector2.ZERO, Vector2(1, 0), Vector2(1, 1), at + Vector3(0, 9, 0), Color(0.95, 0.85, 0.8) * (0.62 if k % 2 else 0.9))
	for i in spots:
		var a := round_(r, i, spots)
		var e := r.randf_range(0.25, 1.15)
		var n := Vector3(cos(a) * cos(e), sin(e), sin(a) * cos(e))
		g.ball("white", at + n * Vector3(w, tall, w) * 0.93, Vector3.ONE * w * r.randf_range(0.09, 0.16), 3, 6, 0, 1, 1, Color(0.95, 0.93, 0.88))

static func shape(k: String, v: int, g: Geo, r: RandomNumberGenerator) -> bool:
	match k:
		"palm":
			var t := 6.0 + v * 1.3
			var lean := 0.9 + v * 0.5
			g.tube("bark", [Vector3(0, -0.6, 0), Vector3(lean * 0.15, t * 0.33, 0), Vector3(lean * 0.5, t * 0.7, 0), Vector3(lean, t, 0)], [0.32, 0.22, 0.18, 0.15], 6, 4, Color(1.35, 1.2, 1.0))
			for i in 9: frond(g, "frond*sway", Vector3(lean, t, 0), round_(r, i, 9, 0.12), 3.3 + 0.4 * (i % 2), 0.75 - 0.35 * (i % 3), 2.0, 0.62, Color.WHITE * (0.85 + 0.12 * (i % 3)))
			for i in 4: g.ball("bark", Vector3(lean + cos(i * 1.7) * 0.28, t - 0.22, sin(i * 1.7) * 0.28), Vector3.ONE * 0.17, 4, 6)
		"deadtree":
			var t := 4.2 + v
			g.tube("bark", [Vector3(0, -0.8, 0), Vector3(0.2, t * 0.45, 0.1), Vector3(-0.1, t, 0.2)], [0.42, 0.25, 0.06], 5, 2, Color(0.72, 0.72, 0.68))
			for i in 5:
				var a := round_(r, i, 5)
				var y := t * r.randf_range(0.42, 0.85)
				var e := Vector3(cos(a) * r.randf_range(1.2, 2.0), y + r.randf_range(0.5, 1.2), sin(a) * r.randf_range(1.2, 2.0))
				g.tube("bark", [Vector3(0.05, y, 0.1), Vector3(e.x * 0.5, y + 0.2, e.z * 0.5), e], [0.13, 0.08, 0.02], 4, 1, Color(0.72, 0.72, 0.68))
				var m := Vector3(e.x * 0.7, (y + e.y) * 0.5 + 0.05, e.z * 0.7)
				var s := Vector3(-sin(a), 0, cos(a)) * 0.4
				g.quad("moss*sway", m - s + Vector3(0, -1.5, 0), m + s + Vector3(0, -1.5, 0), m + s, m - s, Vector3.ZERO)
		"kapok":
			var t := 13.0 + v * 2.0
			g.tube("bark", [Vector3(0, -1, 0), Vector3(0, 1.6, 0), Vector3(0.2, t * 0.6, 0), Vector3(0, t, 0)], [1.25, 0.85, 0.62, 0.4], 7, 5, Color(1.1, 1.08, 0.95))
			for i in 5: # roots like walls
				var a := round_(r, i, 5, 0.15)
				var d := Vector3(cos(a), 0, sin(a))
				var s := Vector3(-d.z, 0, d.x) * 0.16
				for q in [s, -s]: g.tri("bark", d * 0.5 + Vector3(0, 3.0, 0), d * 2.5 - Vector3(0, 0.5, 0) + q, d * 0.4 - Vector3(0, 0.5, 0) + q, Vector2(0, 0), Vector2(1, 2), Vector2(0, 2), Vector3(0, 1, 0) - q * 9, Color(1.0, 1.0, 0.9))
			for i in 5:
				var a := round_(r, i, 5)
				var e := Vector3(cos(a) * 3.2, t + r.randf_range(-0.8, 0.9), sin(a) * 3.2)
				g.tube("bark", [Vector3(0, t * 0.82, 0), e], [0.3, 0.1], 4)
				g.ball("leaf_jungle*sway", e + Vector3(0, 0.5, 0), Vector3(2.9, 1.15, 2.9), 4, 7, 0.14, i + v * 5, 4.0, Color.WHITE * (0.85 + 0.08 * i))
				g.tube("leaf_pine", [e, e + Vector3(0.1, -r.randf_range(3, 7), 0.1)], [0.045, 0.03], 3, 4) # vines
			g.ball("leaf_jungle*sway", Vector3(0, t + 1.4, 0), Vector3(3.0, 1.3, 3.0), 4, 7, 0.14, v + 9, 4.0, Color.WHITE * 1.15)
		"bigleaf":
			for i in 7: frond(g, "broadleaf*sway", Vector3(0, 0.05, 0), round_(r, i, 7), r.randf_range(1.1, 1.8), r.randf_range(0.7, 1.4), 0.7, 0.34, Color.WHITE * r.randf_range(0.75, 1.15))
		"fern":
			for i in 7: frond(g, "frond*sway", Vector3(0, 0.03, 0), round_(r, i, 7), r.randf_range(0.7, 1.1), r.randf_range(0.35, 0.6), 0.45, 0.2, Color(0.8, 1.05, 0.7) * r.randf_range(0.8, 1.1))
		"vinerock":
			g.ball("rock", Vector3(0, 0.45, 0), Vector3(1.0, 0.85, 0.9), 4, 6, 0.2, v + 3, 1.5, Color(0.75, 0.85, 0.7))
			g.ball("leaf_oak", Vector3(0.05, 0.75, 0), Vector3(0.95, 0.68, 0.9), 4, 6, 0.2, v + 5, 2.0, Color(0.8, 1.1, 0.7))
		"moss": g.ball("grass", Vector3(0, 0.0, 0), Vector3(0.9, 0.32, 0.8), 4, 7, 0.15, v, 1.5, Color(1.1, 1.35, 0.6))
		"redwood":
			var t := 25.0 + v * 3.0
			g.tube("redbark", [Vector3(0, -1, 0), Vector3(0, 1.4, 0), Vector3(0.1, t * 0.5, 0), Vector3(0, t, 0)], [2.1, 1.45, 0.95, 0.15], 9, 9)
			for i in 9:
				var y := t * (0.42 + i * 0.066)
				var w := 3.6 - i * 0.33
				for s in 6:
					var a := TAU * s / 6 + i * 0.7
					var o := Vector3(cos(a), 0, sin(a))
					var q := Vector3(-o.z, 0, o.x) * w * 0.42
					g.tri("leaf_pine*sway", o * 0.4 + Vector3(0, y + 1.0, 0), o * w + q + Vector3(0, y - 0.6, 0), o * w - q + Vector3(0, y - 0.6, 0), Vector2(1, 0), Vector2(2, 2), Vector2(0, 2), Vector3(0, y - 6, 0), Color(1.1, 1.15, 0.9) * (0.75 + 0.05 * i))
		"log":
			g.tube("redbark", [Vector3(-3.2, 0.35, 0), Vector3(0, 0.42, 0.15), Vector3(3.0, 0.38, 0)], [0.62, 0.55, 0.42], 8, 4)
			for x in [-3.2, 3.0]: g.ball("planks", Vector3(x, 0.36, 0), Vector3(0.06, 0.5, 0.5), 3, 8)
			g.ball("grass", Vector3(-0.6, 0.72, 0.1), Vector3(1.5, 0.3, 0.45), 3, 7, 0.15, v, 1.5, Color(1.1, 1.4, 0.6))
		"flowers":
			for i in 5:
				var p := Vector3(r.randf_range(-0.6, 0.6), 0, r.randf_range(-0.6, 0.6))
				var t := r.randf_range(0.3, 0.6)
				var c: Color = [[Color(0.95, 0.95, 0.9), Color(1.0, 0.85, 0.3)], [Color(0.9, 0.25, 0.2), Color(1.0, 0.55, 0.2)], [Color(0.55, 0.5, 1.0), Color(0.95, 0.6, 0.9)]][v][i % 2]
				g.tube("leaf_pine*sway", [p, p + Vector3(0.02, t, 0)], [0.018, 0.012], 3)
				for q in 5:
					var a := TAU * q / 5
					g.tri("white*sway", p + Vector3(0.02, t, 0), p + Vector3(cos(a) * 0.12, t + 0.05, sin(a) * 0.12), p + Vector3(cos(a + 0.9) * 0.12, t + 0.05, sin(a + 0.9) * 0.12), Vector2.ZERO, Vector2.ONE, Vector2.RIGHT, p, c)
				g.ball("teeth*sway", p + Vector3(0.02, t + 0.02, 0), Vector3.ONE * 0.035, 2, 4)
		"haygrass": g.cards("tuft*sway", 1.3, 1.15)
		"seagrass": g.cards("reed*sway", 0.8, 0.7)
		"lily":
			for i in 3:
				var p := Vector3(cos(i * 2.1) * 0.55, 0.0, sin(i * 2.1) * 0.55) * float(i > 0)
				g.cap("leaf_pad", p + Vector3(0, 0.02 + i * 0.01, 0), 0.5 - i * 0.08, 7, p - Vector3(0, 3, 0))
			if v == 0:
				for q in 6: frond(g, "white", Vector3(0, 0.04, 0), TAU * q / 6, 0.22, 0.12, -0.04, 0.07, Color(1.0, 0.75, 0.85))
				g.ball("teeth", Vector3(0, 0.1, 0), Vector3.ONE * 0.05, 3, 5)
		"bigcap":
			var t := 6.5 + v * 2.4
			var c: Color = [Color(0.72, 0.4, 1.0), Color(0.25, 0.85, 0.85), Color(1.0, 0.55, 0.3)][v]
			g.tube("pale", [Vector3(0, -0.8, 0), Vector3(0.15, t * 0.35, 0.1), Vector3(-0.1, t * 0.75, 0), Vector3(0, t, 0)], [0.85, 0.52, 0.46, 0.6], 8, 3, Color(1.05, 0.98, 1.0))
			g.tube("pale", [Vector3(-0.08, t * 0.72, 0), Vector3(-0.08, t * 0.66, 0)], [0.5, 0.95], 9, 0.5, Color(0.9, 0.82, 0.86)) # the skirt
			cap_(g, Vector3(0, t - 0.25, 0), 3.4 + v * 0.7, 2.0 + v * 0.3, c, 11, r)
		"midcap":
			var c: Color = [Color(1.0, 0.45, 0.6), Color(0.6, 0.45, 1.0), Color(0.3, 0.8, 0.7)][v]
			for i in 2:
				var p := Vector3(i * 0.7, 0, i * 0.3)
				var t := 1.5 - i * 0.7
				g.tube("pale", [p, p + Vector3(0.05, t, 0)], [0.17, 0.12], 6); cap_(g, p + Vector3(0.05, t - 0.05, 0), 0.75 - i * 0.25, 0.5 - i * 0.12, c, 5, r)
		"puffball":
			g.ball("pale", Vector3(0, 0.35, 0), Vector3(0.5, 0.45, 0.5), 5, 8, 0.03, v, 1); g.ball("pale", Vector3(0.6, 0.18, 0.2), Vector3(0.26, 0.24, 0.26), 4, 7, 0.03, v, 1)
		"beanstalk":
			var t := 11.0 + v * 2.0
			for s in 2: # two stalks wound round each other
				var pts := []
				var rad := []
				for i in 13:
					var a := i * 0.95 + s * PI
					pts.append(Vector3(cos(a) * 0.42, -0.6 + t * i / 12.0, sin(a) * 0.42)); rad.append(0.3 - 0.018 * i)
				g.tube("leaf_pad", pts, rad, 5, 6, Color(0.95, 1.1, 0.7))
			for i in 9:
				var a := i * 2.4
				var y := t * (0.22 + i * 0.085)
				var o := Vector3(cos(a), 0, sin(a))
				frond(g, "broadleaf*sway", Vector3(0, y, 0) + o * 0.4, a, 2.3, 0.6, 1.1, 0.75, Color(1.15, 1.2, 0.8))
				var c := Vector3(0, y + 0.4, 0) + o.rotated(Vector3.UP, 1.2) * 1.0 # a pod you can count the beans in
				g.tube("leaf_pad", [c, c + Vector3(0.1, -0.7, 0), c + Vector3(0, -1.6, 0.1)], [0.05, 0.2, 0.05], 5, 1, Color(1.2, 1.35, 0.7))
				for q in 3: g.ball("leaf_pad", c + Vector3(0.07, -0.45 - q * 0.32, 0.03), Vector3(0.24, 0.19, 0.24), 3, 6, 0, 1, 1, Color(1.25, 1.45, 0.75))
		"cocoa":
			var t := 3.6 + v * 0.5
			g.tube("bark", [Vector3(0, -0.6, 0), Vector3(0.1, t * 0.5, 0), Vector3(0, t, 0.1)], [0.3, 0.2, 0.13], 6, 2, Color(0.9, 0.75, 0.65))
			for i in 5: g.ball("leaf_jungle*sway", Vector3(cos(i * 1.257) * 1.1, t + 0.4 + 0.2 * (i % 2), sin(i * 1.257) * 1.1), Vector3(1.25, 0.75, 1.25), 4, 6, 0.14, i + v, 2.5, Color(1.1, 1.0, 0.8) * (0.85 + 0.07 * i))
			for i in 7:
				var a := i * 2.4
				var p := Vector3(cos(a) * 0.3, 0.9 + i * 0.33, sin(a) * 0.3)
				g.ball("skin", p + Vector3(cos(a), 0, sin(a)) * 0.06, Vector3(0.14, 0.27, 0.14), 6, 7, 0, 1, 1, [Color(0.95, 0.5, 0.15), Color(0.75, 0.25, 0.14), Color(0.95, 0.72, 0.2)][i % 3])
		"coffee":
			g.tube("bark", [Vector3(0, -0.3, 0), Vector3(0, 1.4, 0)], [0.08, 0.04], 4)
			for i in 4: g.ball("leaf_jungle*sway", Vector3(0, 0.4 + i * 0.36, 0), Vector3(0.85 - i * 0.15, 0.28, 0.85 - i * 0.15), 3, 7, 0.15, i + v, 2, Color.WHITE * (0.85 + i * 0.1))
			for i in 16:
				var a := i * 2.4
				var y := 0.36 + (i % 4) * 0.36
				var w := 0.8 - (i % 4) * 0.15
				g.ball("skin", Vector3(cos(a) * w, y - 0.04, sin(a) * w), Vector3.ONE * 0.075, 3, 5, 0, 1, 1, Color(0.85, 0.12, 0.1) if i % 5 else Color(0.9, 0.7, 0.2))
		"blackbean", "redbean", "greenbean":
			var c: Color = {"blackbean": Color(0.1, 0.09, 0.13), "redbean": Color(0.62, 0.12, 0.12), "greenbean": Color(0.5, 0.85, 0.3)}[k]
			for i in 3: g.tube("bark", [Vector3(cos(i * 2.1) * 0.45, 0, sin(i * 2.1) * 0.45), Vector3(0, 1.5, 0)], [0.03, 0.025], 3) # somebody's old bean poles
			g.ball("leaf_oak*sway", Vector3(0, 0.62, 0), Vector3(0.5, 0.6, 0.5), 4, 6, 0.2, v, 2, Color(0.9, 1.15, 0.75))
			for i in 8:
				var a := i * 2.4
				bean(g, Vector3(cos(a) * 0.46, 0.3 + 0.1 * i, sin(a) * 0.46), 0.12, c, a + 1.3)
		"beanrock":
			var c: Color = [Color(0.45, 0.24, 0.12), Color(0.72, 0.16, 0.14), Color(0.92, 0.86, 0.68)][v]
			bean(g, Vector3(0, 0.5, 0), 0.95, c, 0.4)
		"snowpine":
			var t := 7.5 + v * 1.6
			g.tube("bark", [Vector3(0, -0.6, 0), Vector3(0.05, t * 0.5, 0.04), Vector3(0, t, 0)], [0.36, 0.22, 0.04], 5, t / 2)
			for i in 4:
				var y := t * (0.26 + i * 0.2)
				var w := (2.3 - i * 0.47) * (1 + v * 0.08)
				for s in 7:
					var a := TAU * s / 7 + i
					var b := TAU * (s + 1) / 7 + i
					var pa := Vector3(cos(a) * w, y + r.randf_range(-0.25, 0.1), sin(a) * w)
					var pb := Vector3(cos(b) * w, y + r.randf_range(-0.25, 0.1), sin(b) * w)
					var top := Vector3(0, y + t * 0.29, 0)
					g.tri("leaf_pine*sway", pa, pb, top, Vector2(0, 1.5), Vector2(1.5, 1.5), Vector2(0.75, 0), Vector3(0, y, 0), Color(0.9, 1.0, 1.05) * (0.8 + i * 0.13))
					var up := Vector3(0, 0.05, 0) # snow lies on the upper part of each bough
					g.tri("snow*sway", pa.lerp(top, 0.3 + 0.12 * (s % 2)) + up, pb.lerp(top, 0.42 - 0.12 * (s % 2)) + up, top + up, Vector2(0, 1), Vector2(1, 1), Vector2(0.5, 0), Vector3(0, y, 0))
		"snowrock":
			g.ball("rock", Vector3(0, 0.45, 0), Vector3(1.0, 0.85, 0.9), 4, 6, 0.2, v + 3, 1.5, Color(0.9, 0.97, 1.1)); g.ball("snow", Vector3(0, 0.85, 0), Vector3(0.86, 0.5, 0.78), 4, 6, 0.12, v + 3, 1.5)
		"drift": g.ball("snow", Vector3(0, -0.1, 0), Vector3(2.0, 0.55, 1.4), 4, 8, 0.1, v, 1.5)
		"icespike":
			for i in 4:
				var a := i * 1.9
				var t: float = [4.2, 2.6, 1.9, 1.3][i] + v * 0.5
				var p := Vector3(cos(a), 0, sin(a)) * (0.0 if i == 0 else 0.75)
				g.tube("ice", [p - Vector3(0, 0.4, 0), p * 1.15 + Vector3(0, t * 0.45, 0), p * 1.4 + Vector3(0.1, t, 0)], [0.5 - i * 0.07, 0.34 - i * 0.05, 0.02], 5, 1, Color(1.15, 1.2, 1.25))
		"oldoak":
			var t := 5.6 + v * 0.8
			g.tube("bark", [Vector3(0, -0.8, 0), Vector3(0.1, 1.0, 0), Vector3(-0.35, t * 0.6, 0.25), Vector3(0.1, t, 0)], [1.35, 0.85, 0.68, 0.5], 7, 3, Color(0.85, 0.9, 0.75))
			g.ball("grass", Vector3(0.1, 0.35, 0.2), Vector3(1.2, 0.8, 1.2), 4, 7, 0.12, v, 2, Color(0.95, 1.3, 0.6))
			for i in 6:
				var a := round_(r, i, 6, 0.2)
				var e := Vector3(cos(a) * 3.3, t + r.randf_range(0.0, 1.6), sin(a) * 3.3)
				g.tube("bark", [Vector3(0, t * 0.75, 0), Vector3(e.x * 0.5, t * 0.9 + 0.7, e.z * 0.5), e], [0.36, 0.24, 0.1], 5, 2, Color(0.85, 0.9, 0.75))
				g.ball("leaf_oak*sway", e + Vector3(0, 0.6, 0), Vector3(2.2, 1.35, 2.2), 4, 6, 0.17, i + v * 5, 3.0, Color(0.75, 0.95, 0.65) * (0.82 + 0.08 * i))
				var s := Vector3(-sin(a), 0, cos(a)) * 0.6
				var m := Vector3(e.x * 0.85, e.y - 0.1, e.z * 0.85)
				g.quad("moss*sway", m - s + Vector3(0, -2.4, 0), m + s + Vector3(0, -2.4, 0), m + s, m - s, Vector3.ZERO, Vector2.ONE, Color(0.85, 1.1, 0.7))
			g.ball("leaf_oak*sway", Vector3(0, t + 2.2, 0), Vector3(2.6, 1.6, 2.6), 4, 6, 0.17, v + 9, 3.0, Color(0.85, 1.1, 0.7))
		"willow":
			var t := 4.6 + v * 0.6
			g.tube("bark", [Vector3(0, -0.6, 0), Vector3(0.25, t * 0.5, 0), Vector3(0, t, 0)], [0.62, 0.4, 0.3], 6, 2)
			g.ball("leaf_oak*sway", Vector3(0, t + 0.7, 0), Vector3(2.7, 1.3, 2.7), 4, 8, 0.1, v, 3, Color(1.05, 1.25, 0.8))
			for i in 14: # curtains
				var a := TAU * i / 14
				var o := Vector3(cos(a), 0, sin(a))
				var s := Vector3(-o.z, 0, o.x) * 0.62
				var m := o * 2.45 + Vector3(0, t + 0.6, 0)
				g.quad("moss*sway", m - s + o * 0.35 + Vector3(0, -3.6 - 0.5 * (i % 3), 0), m + s + o * 0.35 + Vector3(0, -3.6 - 0.5 * (i % 3), 0), m + s, m - s, Vector3.ZERO, Vector2(1, 1.4), Color(1.25, 1.45, 0.85))
		"kelp":
			for i in 3:
				var p := Vector3(cos(i * 2.1) * 0.5, 0, sin(i * 2.1) * 0.5)
				for q in 2:
					var s := Vector3(cos(q * 1.57 + i), 0, sin(q * 1.57 + i)) * 0.3
					var t := 2.6 + i * 0.8 + v * 0.5
					g.quad("kelp*sway", p - s, p + s, p + s + Vector3(0, t, 0), p - s + Vector3(0, t, 0), Vector3(0, 0, 9), Vector2(1, 2))
		"coral":
			var c: Color = [Color(1.0, 0.42, 0.55), Color(1.0, 0.62, 0.2), Color(0.75, 0.4, 0.95)][v]
			for i in 7:
				var a := round_(r, i, 7)
				var e := Vector3(cos(a) * r.randf_range(0.4, 0.9), r.randf_range(0.7, 1.4), sin(a) * r.randf_range(0.4, 0.9))
				g.tube("skin", [Vector3.ZERO, e * Vector3(0.6, 0.55, 0.6), e], [0.14, 0.1, 0.06], 5, 1, c); g.tube("skin", [e * Vector3(0.6, 0.55, 0.6), e + Vector3(sin(a) * 0.35, -0.05, cos(a) * 0.35)], [0.08, 0.05], 4, 1, c * 1.1)
				g.ball("skin", e, Vector3.ONE * 0.1, 3, 5, 0, 1, 1, c * 1.35)
		"fancoral":
			var c: Color = [Color(0.85, 0.3, 0.7), Color(0.95, 0.8, 0.25), Color(0.3, 0.6, 1.0)][v]
			for i in 7:
				var a := PI * (0.12 + 0.76 * i / 6.0)
				g.tube("skin", [Vector3.ZERO, Vector3(cos(a) * 0.55, sin(a) * 0.6, 0.05), Vector3(cos(a) * 1.05, sin(a) * 1.25, 0.12 * (i % 2))], [0.07, 0.06, 0.025], 4, 1, c)
			for q in [0.45, 0.8]:
				for i in 6: g.tube("skin", [Vector3(cos(PI * (0.12 + 0.76 * i / 6.0)) * 1.05, sin(PI * (0.12 + 0.76 * i / 6.0)) * 1.2, 0.04) * q, Vector3(cos(PI * (0.12 + 0.76 * (i + 1) / 6.0)) * 1.05, sin(PI * (0.12 + 0.76 * (i + 1) / 6.0)) * 1.2, 0.04) * q], [0.03, 0.03], 3, 1, c * 0.85)
		"tubecoral":
			var c: Color = [Color(1.0, 0.8, 0.25), Color(0.4, 0.75, 1.0), Color(1.0, 0.45, 0.35)][v]
			for i in 6:
				var p := Vector3(cos(i * 1.4) * 0.35, 0, sin(i * 1.4) * 0.35) * float(i > 0)
				var t := r.randf_range(0.5, 1.2)
				g.tube("skin", [p, p * 1.25 + Vector3(0, t, 0)], [0.13, 0.19], 7, 1, c); g.cap("skin", p * 1.25 + Vector3(0, t - 0.02, 0), 0.15, 7, p, c * 0.3)
		"anemone":
			var c: Color = [Color(1.0, 0.55, 0.75), Color(0.6, 0.95, 0.7), Color(0.85, 0.7, 1.0)][v]
			g.tube("skin", [Vector3(0, -0.2, 0), Vector3(0, 0.35, 0)], [0.5, 0.42], 8, 1, c * 0.7)
			for i in 22:
				var a := i * 2.4
				var w := 0.08 + 0.34 * sqrt(i / 22.0)
				var p := Vector3(cos(a) * w, 0.33, sin(a) * w)
				g.tube("skin*sway", [p, p * Vector3(1.4, 1, 1.4) + Vector3(0, 0.32, 0), p * Vector3(1.9, 1, 1.9) + Vector3(0, 0.55, 0)], [0.05, 0.045, 0.03], 4, 1, c); g.ball("skin*sway", p * Vector3(1.9, 1, 1.9) + Vector3(0, 0.57, 0), Vector3.ONE * 0.05, 2, 4, 0, 1, 1, c * 1.4)
		_: return false
	return true
