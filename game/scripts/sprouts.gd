class_name Sprouts
# The second round of plants: more than one kind of tree in every land, the desert, and what is dangerous to step on.
# Grown after everything in Flora.GROWS with numbers of their own (from 100000), so older worlds keep theirs.
# what, how many on a tile, lowest and highest ground, room it needs, size
const NEAR := 95.0 # round the crash there is more of everything, so that the first day is a full one
const START := [["bush", 2.6, 1.1, 40, 2, 1.0], ["mushroom", 4, 1.0, 40, 0, 1.0], ["flowers", 16, 1.0, 40, 0, 1.0], ["pebble", 3, 0.9, 40, 0, 1.0], ["blueapple", 0.4, 1.3, 40, 8, 1.0], ["fern", 7, 1.0, 40, 0, 1.0], ["clover", 6, 1.0, 40, 0, 1.0], ["log", 0.45, 1.3, 40, 5, 1.0], ["glowcap", 1.4, 1.0, 40, 0, 1.0], ["moonbell", 1.2, 1.0, 40, 0, 1.0], ["shadowbush", 0.3, 1.0, 40, 2, 1.0], ["feather", 0.12, 1.0, 40, 0, 1.0]]
const GROWS := {
	Biomes.HOME: [["birch", 0.8, 1.4, 60, 7, 1.0], ["tallgrass", 9, 1.1, 60, 0, 1.0], ["dandelion", 6, 1.1, 60, 0, 1.0], ["burrow", 0.35, 1.4, 60, 5, 1.0]],
	Biomes.BEACH: [["seagrape", 2.6, 1.0, 9, 2.2, 1.0], ["driftwood", 1.0, 0.4, 3, 3, 1.0], ["bananatree", 1.2, 1.4, 9, 4, 0.9], ["tallgrass", 5, 1.2, 9, 0, 0.8]],
	Biomes.MARSH: [["cypress", 3.4, -1.6, 9, 6, 1.0], ["cattail", 22, -0.8, 1.6, 0, 1.0], ["quicksand", 0.45, 0.75, 6, 6, 1.0]],
	Biomes.JUNGLE: [["bananatree", 4.5, 1.1, 60, 3.4, 1.0], ["bamboo", 3.2, 1.1, 60, 3, 1.0], ["orchid", 7, 1, 60, 0, 1.0], ["lavapool", 0.16, 1.6, 60, 7, 1.0]],
	Biomes.FIELDS: [["birch", 0.8, 1.2, 60, 8, 1.1], ["maple", 0.5, 1.2, 60, 9, 1.1], ["sunflower", 9, 1, 60, 0, 1.0], ["lavender", 16, 1, 60, 0, 1.0], ["dandelion", 14, 1, 60, 0, 1.0], ["tallgrass", 22, 1, 60, 0, 1.2], ["burrow", 1.3, 1.2, 60, 4, 1.0]],
	Biomes.REDWOOD: [["spruce", 5, 1.2, 60, 4, 1.0], ["bigstump", 0.7, 1.2, 60, 5, 1.0], ["clover", 12, 1, 60, 0, 1.0], ["trillium", 7, 1, 60, 0, 1.0]],
	Biomes.FUNGI: [["curlcap", 4.5, 1.1, 60, 4.5, 1.0], ["shelfstump", 2.2, 1.1, 60, 3.5, 1.0], ["lanternvine", 5, 1, 60, 1.4, 1.0]],
	Biomes.BEAN: [["beantree", 2.2, 1.1, 60, 7, 1.0], ["clover", 14, 1, 60, 0, 1.2], ["tallgrass", 8, 1, 60, 0, 0.9]],
	Biomes.SNOWPINE: [["snowspruce", 5, 1, 60, 4, 1.0], ["snag", 1.4, 1, 60, 5, 1.0], ["winterberry", 2.4, 1, 60, 2, 1.0], ["birch", 1.6, 1, 60, 5, 1.0]],
	Biomes.ICELAKE: [["snowspruce", 3, 0.9, 60, 4, 0.9], ["winterberry", 2, 0.9, 60, 2, 1.0]],
	Biomes.LAKE: [["birch", 3, 1.2, 60, 5, 1.0], ["maple", 1.4, 1.4, 60, 7, 1.0], ["cattail", 16, -0.7, 1.2, 0, 1.0], ["tallgrass", 10, 1, 60, 0, 1.0]],
	Biomes.OVERGROWN: [["maple", 2.4, 1.2, 60, 6, 1.15], ["birch", 2, 1.2, 60, 5, 1.0], ["bigstump", 0.8, 1.2, 60, 4, 1.0], ["tallgrass", 30, 1, 60, 0, 1.5], ["burrow", 0.7, 1.2, 60, 4, 1.0], ["dandelion", 6, 1, 60, 0, 1.0]],
	Biomes.POND: [["birch", 1.6, 1.0, 60, 6, 0.9], ["cattail", 24, -0.7, 1.2, 0, 1.0], ["clover", 16, 1, 60, 0, 1.0], ["dandelion", 9, 1, 60, 0, 1.0], ["burrow", 0.5, 1.2, 60, 4, 1.0]],
	Biomes.TROPIC: [["bananatree", 2, 1.1, 60, 3.5, 0.9], ["seagrape", 3, 1, 60, 2.2, 1.0]],
	Biomes.DESERT: [["cactus", 3.4, 1.0, 60, 5, 1.0], ["joshua", 0.8, 1.2, 60, 8, 1.0], ["acacia", 0.5, 1.2, 60, 10, 1.0], ["pricklypear", 3, 1, 60, 1.8, 1.0], ["barrelcactus", 5, 1, 60, 1.2, 1.0], ["agave", 5, 1, 60, 0.8, 1.0], ["sandrock", 1.7, 1, 60, 5, 1.0], ["ribs", 0.22, 1, 60, 6, 1.0],
		["pebble", 4, 0.9, 60, 0, 1.0], ["drygrass", 16, 1, 60, 0, 1.0], ["bone", 0.7, 1, 60, 0, 1.0], ["burrow", 0.7, 1.2, 60, 4, 1.0], ["quicksand", 0.85, 1.2, 60, 6, 1.0], ["lavapool", 0.42, 1.4, 60, 7, 1.0]],
	Biomes.HELL: [["charred", 3.2, 7.8, 60, 4, 1.0], ["spire", 2.6, 7.4, 60, 5, 1.0], ["ribs", 0.5, 7.8, 60, 6, 1.2], ["bone", 1.2, 7.6, 60, 0, 1.0], ["pebble", 3, 7.6, 60, 0, 1.0]]}
const TREES := {"birch": [4, "wood", 5, 0.24], "maple": [6, "wood", 8, 0.4], "cypress": [7, "wood", 8, 0.75], "bananatree": [3, "fiber", 5, 0.24], "bamboo": [3, "wood", 4, 0.5], "spruce": [5, "wood", 6, 0.32], "snowspruce": [5, "wood", 6, 0.32], "snag": [3, "wood", 3, 0.3], "bigstump": [6, "wood", 7, 0.95],
	"curlcap": [4, "mushroom", 5, 0.3], "shelfstump": [4, "mushroom", 4, 0.6], "beantree": [5, "greenbean", 7, 0.4], "cactus": [4, "fiber", 4, 0.36], "joshua": [5, "wood", 5, 0.32], "acacia": [6, "wood", 7, 0.32], "sandrock": [6, "stone", 6, 0.0], "ribs": [4, "bone", 5, 0.5], "charred": [3, "charcoal", 3, 0.3], "spire": [6, "stone", 7, 0.0]}
const PICK := {"pricklypear": ["cactusfruit", 2, "Pick cactus fruit"], "winterberry": ["berry", 3, "Pick winterberries"], "seagrape": ["berry", 2, "Pick sea grapes"], "sunflower": ["yellowflower", 1, "Pick sunflower"], "lavender": ["blueflower", 1, "Pick lavender"], "cattail": ["fiber", 1, "Cut cattails"], "orchid": ["redflower", 1, "Pick orchid"], "trillium": ["whiteflower", 1, "Pick trillium"], "driftwood": ["wood", 2, "Take driftwood"]}
const FAR := {"cypress": 115.0, "maple": 110.0, "birch": 105.0, "acacia": 125.0, "cactus": 115.0, "joshua": 115.0, "ribs": 110.0, "charred": 105.0, "spire": 115.0, "bamboo": 100.0, "tallgrass": 46.0, "lavender": 44.0, "sunflower": 60.0, "dandelion": 26.0, "clover": 26.0, "drygrass": 44.0, "lavapool": 110.0, "quicksand": 60.0, "agave": 60.0, "barrelcactus": 60.0}
const POOLS := {"lavapool": 2.1, "quicksand": 2.3} # flat on the ground, laid out along it
const SPINY := {"cactus": 0.62, "pricklypear": 0.75, "barrelcactus": 0.5, "agave": 0.55}
static func round_(r: RandomNumberGenerator, i: int, n: int, wob := 0.3) -> float: return TAU * i / n + r.randf_range(-wob, wob)
static func arm(g: Geo, pts: Array, r: float, c: Color) -> void: g.tube("cactus", pts, range(pts.size()).map(func(i): return r * (0.92 if i == 0 else (0.45 if i == pts.size() - 1 else 1.0))), 9, 1.4, c)
static func boughs(g: Geo, m: String, t: float, rows: int, low: float, wide: float, c: Color, snow := false) -> void: # a fir: skirts of branches, each smaller than the one below
	for i in rows:
		var y := lerpf(low, t, float(i) / rows)
		var w := wide * (1.0 - float(i) / rows * 0.86)
		for s in 7:
			var a := TAU * s / 7 + i * 0.5
			var o := Vector3(cos(a), 0, sin(a))
			var q := Vector3(-o.z, 0, o.x) * w * 0.44
			g.tri(m, o * 0.05 + Vector3(0, y + 0.95 * t / rows, 0), o * w + q + Vector3(0, y - 0.25, 0), o * w - q + Vector3(0, y - 0.25, 0), Vector2(1, 0), Vector2(2, 2), Vector2(0, 2), Vector3(0, y - 6, 0), c * (0.8 + 0.07 * (s % 3)))
			if snow: g.tri("white*sway", o * 0.05 + Vector3(0, y + 0.97 * t / rows, 0), o * w * 0.72 + q * 0.5 + Vector3(0, y + 0.02 * t, 0), o * w * 0.72 - q * 0.5 + Vector3(0, y + 0.02 * t, 0), Vector2(0, 0), Vector2(1, 1), Vector2(0, 1), Vector3(0, y - 6, 0), Color(0.93, 0.96, 1.0) * (0.92 + 0.04 * (s % 3)))
static func shape(k: String, v: int, g: Geo, r: RandomNumberGenerator) -> bool:
	match k:
		"birch":
			var t := 5.4 + v * 0.8
			g.tube("birchbark", [Vector3(0, -0.5, 0), Vector3(0.08, t * 0.4, 0.05), Vector3(-0.08, t * 0.75, 0), Vector3(0.05, t, 0.05)], [0.2, 0.155, 0.11, 0.05], 6, 4)
			for i in 5:
				var a := round_(r, i, 5)
				var e := Vector3(cos(a) * 1.0, t * (0.62 + 0.07 * i), sin(a) * 1.0)
				g.tube("birchbark", [Vector3(0, e.y - 0.6, 0), e], [0.06, 0.02], 4); g.ball("leaf_oak*sway", e + Vector3(0, 0.25, 0), Vector3(0.95, 0.72, 0.95), 4, 6, 0.18, i + v * 4, 2.6, Color(1.35, 1.4, 0.62) * (0.82 + 0.07 * i))
			g.ball("leaf_oak*sway", Vector3(0.05, t + 0.35, 0.05), Vector3(0.85, 0.9, 0.85), 4, 6, 0.18, v, 2.6, Color(1.4, 1.45, 0.65))
		"maple":
			var t := 4.6 + v * 0.6
			var c: Color = [Color(1.75, 0.62, 0.28), Color(1.7, 0.95, 0.3), Color(1.5, 0.42, 0.3)][v]
			g.tube("bark", [Vector3(0, -0.6, 0), Vector3(0.05, 0.9, 0), Vector3(0, t * 0.6, 0.1)], [0.5, 0.34, 0.26], 7, 2)
			for i in 6:
				var a := round_(r, i, 6)
				var e := Vector3(cos(a) * 1.7, t + r.randf_range(-0.5, 0.5), sin(a) * 1.7)
				g.tube("bark", [Vector3(0, t * 0.52, 0.08), e * Vector3(0.5, 0.82, 0.5), e], [0.18, 0.12, 0.05], 5); g.ball("leaf_oak*sway", e + Vector3(0, 0.35, 0), Vector3(1.35, 1.05, 1.35), 4, 7, 0.17, i + v * 7, 3.2, c * (0.78 + 0.06 * i))
			g.ball("leaf_oak*sway", Vector3(0, t + 1.1, 0), Vector3(1.6, 1.15, 1.6), 5, 7, 0.17, v + 20, 3.2, c * 1.08)
			for i in 9: var a := r.randf() * TAU; var d := r.randf_range(0.6, 2.6); g.cap("leaf_oak", Vector3(cos(a) * d, 0.03, sin(a) * d), 0.13, 5, Vector3(0, -3, 0), c * 0.8) # some have come down already
		"cypress":
			var t := 9.5 + v * 1.4
			g.tube("bark", [Vector3(0, -2.4, 0), Vector3(0, 0.2, 0), Vector3(0, 1.6, 0), Vector3(0.1, t * 0.6, 0), Vector3(0, t, 0)], [1.35, 0.95, 0.46, 0.28, 0.08], 9, 4, Color(0.85, 0.82, 0.76))
			for i in 6: var a := round_(r, i, 6); var d := r.randf_range(1.2, 2.1); g.tube("bark", [Vector3(cos(a) * d, -1.8, sin(a) * d), Vector3(cos(a) * d, r.randf_range(0.2, 0.7), sin(a) * d)], [0.22, 0.05], 5, 1, Color(0.8, 0.76, 0.7)) # its knees
			for i in 7:
				var a := i * 2.4
				var y := t * (0.55 + i * 0.065)
				var e := Vector3(cos(a) * (2.6 - i * 0.24), y + 0.2, sin(a) * (2.6 - i * 0.24))
				var s := Vector3(-sin(a), 0, cos(a)) * 0.45
				g.tube("bark", [Vector3(0, y - 0.4, 0), e], [0.1, 0.03], 4, 1, Color(0.85, 0.82, 0.76)); g.ball("leaf_pine*sway", e * Vector3(0.75, 1, 0.75), Vector3(1.25, 0.4, 1.25), 3, 7, 0.2, i + v, 3, Color(0.92, 1.12, 0.78) * (0.8 + 0.05 * i))
				g.quad("moss*sway", e * Vector3(0.8, 1, 0.8) - s + Vector3(0, -2.0, 0), e * Vector3(0.8, 1, 0.8) + s + Vector3(0, -2.0, 0), e * Vector3(0.8, 1, 0.8) + s, e * Vector3(0.8, 1, 0.8) - s, Vector3.ZERO)
		"bananatree":
			var t := 2.5 + v * 0.5
			g.tube("skin", [Vector3(0, -0.4, 0), Vector3(0.08, t * 0.5, 0), Vector3(0, t, 0.05)], [0.24, 0.18, 0.12], 7, 2, Color(0.62, 0.72, 0.36))
			for i in 8: Flora.frond(g, "broadleaf*sway", Vector3(0, t, 0.05), round_(r, i, 8, 0.15), 2.3 + 0.3 * (i % 2), 1.05 - 0.3 * (i % 3), 1.5, 0.42, Color(1.15, 1.25, 0.72) * (0.8 + 0.08 * (i % 3)))
			g.tube("skin", [Vector3(0.1, t - 0.05, 0), Vector3(0.5, t + 0.05, 0), Vector3(0.62, t - 0.75, 0)], [0.05, 0.05, 0.03], 5, 1, Color(0.62, 0.72, 0.36)); g.ball("skin", Vector3(0.62, t - 0.88, 0), Vector3(0.09, 0.15, 0.09), 4, 6, 0, 1, 1, Color(0.55, 0.18, 0.35))
			for row in 3: for i in 6: var a := TAU * i / 6 + row * 0.4; var o := Vector3(0.58, t - 0.15 - row * 0.19, 0); g.tube("skin", [o, o + Vector3(cos(a) * 0.13, 0.0, sin(a) * 0.13), o + Vector3(cos(a) * 0.19, 0.14, sin(a) * 0.19)], [0.02, 0.036, 0.012], 4, 1, Color(1.0, 0.85, 0.25) if v else Color(0.65, 0.8, 0.3))
		"bamboo":
			for i in 9:
				var a := round_(r, i, 9)
				var d := r.randf_range(0.15, 0.62)
				var t := r.randf_range(4.2, 6.6)
				var b := Vector3(cos(a) * d, -0.3, sin(a) * d)
				var e := b * 1.9 + Vector3(0, t, 0)
				for j in 6: var p := b.lerp(e, j / 6.0); var q := b.lerp(e, (j + 1) / 6.0); g.tube("skin", [p, p.lerp(q, 0.92), q], [0.062, 0.055, 0.066], 5, 1, Color(0.72, 0.85, 0.34) * (0.85 + 0.12 * (i % 3)))
				for j in 4: Flora.frond(g, "leaf_pine*sway", b.lerp(e, 0.55 + j * 0.14), a + j * 1.9, 0.9, 0.12, 0.5, 0.12, Color(1.3, 1.45, 0.75))
		"spruce", "snowspruce":
			var t := 5.6 + v * 1.1
			g.tube("bark", [Vector3(0, -0.5, 0), Vector3(0, t * 0.9, 0)], [0.24, 0.05], 6, 3, Color(0.85, 0.75, 0.7)); boughs(g, "leaf_pine*sway", t, 7, 0.7, 1.75, Color(0.8, 1.05, 0.95) if k == "spruce" else Color(0.72, 0.95, 0.95), k == "snowspruce")
		"snag":
			var t := 4.6 + v
			g.tube("bark", [Vector3(0, -0.5, 0), Vector3(0.1, t * 0.5, 0.1), Vector3(0.3, t, 0)], [0.34, 0.22, 0.1], 6, 2, Color(0.75, 0.72, 0.72))
			for i in 8: var a := i * 2.1; var y := t * (0.3 + 0.08 * i); g.tube("bark", [Vector3(0.1, y, 0.05), Vector3(cos(a) * 0.9, y - 0.15, sin(a) * 0.9)], [0.05, 0.012], 4, 1, Color(0.75, 0.72, 0.72)); g.ball("white", Vector3(cos(a) * 0.5, y - 0.02, sin(a) * 0.5), Vector3(0.3, 0.06, 0.12), 3, 5, 0, 1, 1, Color(0.94, 0.96, 1.0))
		"bigstump":
			g.tube("redbark", [Vector3(0, -0.5, 0), Vector3(0, 0.25, 0), Vector3(0, 1.0, 0)], [1.35, 0.98, 0.9], 10, 3); g.cap("planks", Vector3(0, 1.0, 0), 0.9, 10, Vector3(0, -3, 0), Color(1.2, 0.95, 0.75)); g.ball("grass", Vector3(0.35, 0.98, 0.2), Vector3(0.55, 0.12, 0.45), 3, 7, 0.15, v, 1.5, Color(1.1, 1.4, 0.6))
			for i in 5: var a := round_(r, i, 5); g.tube("redbark", [Vector3(cos(a) * 0.8, 0.3, sin(a) * 0.8), Vector3(cos(a) * 1.8, -0.25, sin(a) * 1.8)], [0.26, 0.06], 5)
			for i in 3: Flora.cap_(g, Vector3(-0.3 + i * 0.2, 1.06 + i * 0.05, -0.35), 0.13, 0.1, Color(0.85, 0.45, 0.3), 2, r)
		"clover":
			for i in 9:
				var p := Vector3(r.randf_range(-0.6, 0.6), r.randf_range(0.07, 0.15), r.randf_range(-0.6, 0.6))
				for q in 4 if i == 0 and v == 0 else 3: var a := TAU * q / (4 if i == 0 and v == 0 else 3) + i; g.cap("leaf_pad*sway", p + Vector3(cos(a) * 0.055, 0, sin(a) * 0.055), 0.06, 6, p - Vector3(0, 3, 0), Color(0.75, 1.2, 0.6)) # one in three patches has a lucky one
				if i % 4 == 1: g.ball("white*sway", p + Vector3(0.1, 0.1, 0), Vector3(0.045, 0.05, 0.045), 3, 5, 0, 1, 1, Color(1.0, 0.86, 0.95))
		"trillium", "orchid":
			for i in 3:
				var p := Vector3(r.randf_range(-0.4, 0.4), 0, r.randf_range(-0.4, 0.4))
				var t := r.randf_range(0.22, 0.4)
				var c: Color = [Color(0.98, 0.97, 0.95), Color(1.0, 0.86, 0.9), Color(0.95, 0.95, 1.0)][v] if k == "trillium" else [Color(1.0, 0.4, 0.72), Color(0.75, 0.42, 1.0), Color(1.0, 0.62, 0.3)][v]
				g.tube("leaf_pine*sway", [p, p + Vector3(0, t, 0)], [0.014, 0.01], 3)
				for q in 3: Flora.frond(g, "broadleaf*sway", p + Vector3(0, t * 0.55, 0), TAU * q / 3 + i, 0.24, 0.03, 0.06, 0.09); Flora.frond(g, "white*sway", p + Vector3(0, t, 0), TAU * q / 3 + 1.05 + i, 0.16, 0.05, 0.03, 0.06, c)
				g.ball("teeth*sway", p + Vector3(0, t + 0.015, 0), Vector3.ONE * 0.025, 3, 4)
		"curlcap":
			var t := 3.4 + v * 0.9
			var pts := []
			var rad := []
			for i in 13: var f := i / 12.0; var a := maxf(f - 0.55, 0) * 11.0; pts.append(Vector3(sin(a) * 0.75 * (1.25 - f) + f * 0.35, -0.4 + minf(f, 0.6) / 0.6 * t + (1.0 - cos(a)) * 0.45 * (1.3 - f), 0.05 * sin(f * 9))); rad.append(lerpf(0.26, 0.05, f))
			g.tube("pale", pts, rad, 7, 3, [Color(0.9, 0.75, 1.2), Color(0.75, 1.1, 1.1), Color(1.2, 0.85, 0.8)][v]); g.ball("white*glow", pts[-1], Vector3.ONE * 0.13, 4, 7, 0, 1, 1, [Color(0.85, 0.5, 1.0), Color(0.4, 1.0, 0.95), Color(1.0, 0.7, 0.35)][v])
			for i in 3: var a := round_(r, i, 3); Flora.cap_(g, Vector3(cos(a) * 0.5, 0.18, sin(a) * 0.5), 0.17, 0.13, Color(0.8, 0.5, 1.0), 2, r)
		"shelfstump":
			g.tube("bark", [Vector3(0, -0.5, 0), Vector3(0, 0.3, 0), Vector3(0.1, 1.7 + v * 0.5, 0)], [0.8, 0.56, 0.46], 8, 2, Color(0.8, 0.7, 0.85)); g.ball("bark", Vector3(0.1, 1.7 + v * 0.5, 0), Vector3(0.46, 0.14, 0.46), 3, 8, 0.05)
			for i in 9: var a := i * 0.9; var y := 0.25 + i * 0.16; g.ball("pale", Vector3(cos(a) * 0.55, y, sin(a) * 0.55), Vector3(0.32, 0.055, 0.32), 3, 8, 0, 1, 1, [Color(1.25, 0.75, 0.4), Color(0.6, 1.1, 1.1), Color(1.2, 0.7, 1.0)][v] * (0.8 + 0.05 * i))
		"lanternvine":
			var c: Color = [Color(1.0, 0.75, 0.35), Color(0.45, 1.0, 0.8), Color(0.85, 0.55, 1.0)][v]
			g.tube("leaf_pad", [Vector3(0, -0.1, 0), Vector3(0.1, 0.7, 0), Vector3(0.45, 1.25, 0.1), Vector3(0.95, 1.2, 0.1)], [0.05, 0.04, 0.03, 0.015], 5, 2, Color(0.9, 0.8, 1.0))
			for i in 3: var p := Vector3(0.4 + i * 0.26, 1.2 - 0.02 * i, 0.1); g.tube("leaf_pad", [p, p - Vector3(0, 0.22 + 0.08 * i, 0)], [0.008, 0.008], 3); g.ball("white*glow", p - Vector3(0, 0.3 + 0.08 * i, 0), Vector3(0.075, 0.1, 0.075), 4, 6, 0, 1, 1, c)
			for i in 4: Flora.frond(g, "broadleaf*sway", Vector3(0.03, 0.12 + i * 0.2, 0), i * 1.9, 0.5, 0.1, 0.2, 0.12, Color(0.9, 0.85, 1.1))
		"beantree":
			var t := 4.2 + v * 0.6
			g.tube("bark", [Vector3(0, -0.5, 0), Vector3(0.2, t * 0.5, 0), Vector3(0, t, 0)], [0.44, 0.28, 0.2], 7, 2, Color(1.0, 0.85, 0.62))
			for i in 7:
				var a := round_(r, i, 7)
				var e := Vector3(cos(a) * 2.3, t + 0.5, sin(a) * 2.3)
				g.tube("bark", [Vector3(0, t * 0.85, 0), e], [0.13, 0.04], 4, 1, Color(1.0, 0.85, 0.62)); g.ball("leaf_jungle*sway", e * Vector3(0.8, 1, 0.8) + Vector3(0, 0.35, 0), Vector3(1.35, 0.5, 1.35), 3, 7, 0.15, i + v, 2.5, Color(1.15, 1.15, 0.75) * (0.82 + 0.05 * i))
				for j in 2: var p := e * Vector3(0.6 + j * 0.3, 1, 0.6 + j * 0.3); g.tube("leaf_pad", [p, p + Vector3(0.02, -0.35, 0), p + Vector3(0.06, -0.8 - 0.1 * j, 0)], [0.02, 0.07, 0.02], 4, 1, Color(1.5, 0.8, 0.5) if (i + j) % 3 else Color(1.2, 1.4, 0.7))
		"winterberry":
			for i in 7: var a := round_(r, i, 7); var e := Vector3(cos(a) * 0.6, r.randf_range(0.7, 1.15), sin(a) * 0.6); g.tube("bark", [Vector3.ZERO, e], [0.035, 0.012], 4, 1, Color(0.8, 0.7, 0.72)); for j in 4: g.ball("skin", e * (0.55 + 0.14 * j) + Vector3(0.05 * (j % 2), 0.03, 0.04), Vector3.ONE * 0.05, 3, 5, 0, 1, 1, Color(0.92, 0.12, 0.14))
			g.ball("white", Vector3(0, 0.05, 0), Vector3(0.6, 0.12, 0.55), 3, 7, 0.1, v, 1, Color(0.94, 0.96, 1.0))
		"seagrape":
			for i in 5: var a := round_(r, i, 5); g.ball("leaf_pad*sway", Vector3(cos(a) * 0.55, 0.5 + 0.12 * (i % 3), sin(a) * 0.55), Vector3(0.6, 0.45, 0.6), 4, 6, 0.2, i + v, 2.0, Color(0.95, 1.2, 0.75) * (0.82 + 0.08 * i))
			for i in 5: var a := i * 1.3; for j in 5: g.ball("skin", Vector3(cos(a) * 0.92 + 0.03 * (j % 2), 0.55 - j * 0.07, sin(a) * 0.92 + 0.03 * (j % 3)), Vector3.ONE * 0.045, 3, 5, 0, 1, 1, Color(0.42, 0.2, 0.5) if (i + j) % 3 else Color(0.62, 0.72, 0.4))
		"driftwood":
			g.tube("bark", [Vector3(-1.3, 0.1, 0), Vector3(-0.3, 0.2, 0.15), Vector3(0.7, 0.16, 0), Vector3(1.4, 0.42, -0.2)], [0.12, 0.17, 0.13, 0.03], 6, 3, Color(1.45, 1.4, 1.35)); g.tube("bark", [Vector3(0.2, 0.2, 0.1), Vector3(0.6, 0.65, 0.5)], [0.08, 0.02], 5, 1, Color(1.45, 1.4, 1.35))
		"cattail":
			for i in 5: var p := Vector3(r.randf_range(-0.4, 0.4), 0, r.randf_range(-0.4, 0.4)); var t := r.randf_range(1.2, 1.8); g.tube("leaf_pine*sway", [p, p + Vector3(0.04, t, 0)], [0.016, 0.01], 3, 1, Color(1.1, 1.2, 0.7)); g.tube("skin*sway", [p + Vector3(0.03, t * 0.78, 0), p + Vector3(0.035, t * 0.96, 0)], [0.042, 0.042], 6, 1, Color(0.42, 0.25, 0.14)); g.ball("skin*sway", p + Vector3(0.035, t * 0.96, 0), Vector3(0.042, 0.03, 0.042), 3, 6, 0, 1, 1, Color(0.42, 0.25, 0.14))
			g.cards("reed*sway", 0.7, 1.0)
		"sunflower":
			var t := 1.35 + v * 0.3
			g.tube("leaf_pine*sway", [Vector3.ZERO, Vector3(0.02, t * 0.7, 0), Vector3(0, t, -0.05)], [0.035, 0.028, 0.022], 4, 2, Color(1.1, 1.25, 0.7))
			for i in 4: Flora.frond(g, "broadleaf*sway", Vector3(0, 0.3 + i * 0.22, 0), i * 2.4, 0.42, 0.14, 0.12, 0.13)
			var c := Vector3(0, t, -0.1)
			for q in 12: var a := TAU * q / 12; var o := Vector3(cos(a), sin(a) * 0.95, -0.12 * absf(sin(a))); var s := Vector3(-sin(a), cos(a), 0) * 0.05; g.tri("white*sway", c + o * 0.12 - s, c + o * 0.12 + s, c + o * 0.31, Vector2.ZERO, Vector2.RIGHT, Vector2.ONE, c + Vector3(0, 0, 3), Color(1.0, 0.78, 0.14)); g.tri("white*sway", c + o * 0.12 + s, c + o * 0.12 - s, c + o * 0.31, Vector2.ZERO, Vector2.RIGHT, Vector2.ONE, c - Vector3(0, 0, 3), Color(0.9, 0.62, 0.1))
			g.ball("bark*sway", c, Vector3(0.15, 0.15, 0.06), 4, 9, 0, 1, 1, Color(0.6, 0.4, 0.25))
		"lavender":
			for i in 7: var p := Vector3(r.randf_range(-0.4, 0.4), 0, r.randf_range(-0.4, 0.4)); var t := r.randf_range(0.4, 0.62); g.tube("leaf_pine*sway", [p, p + Vector3(0.02, t, 0)], [0.011, 0.008], 3, 1, Color(1.0, 1.15, 0.9)); for j in 4: g.ball("white*sway", p + Vector3(0.02, t * 0.68 + j * 0.055, 0), Vector3(0.036, 0.03, 0.036) * (1.1 - j * 0.16), 3, 5, 0, 1, 1, Color(0.62, 0.46, 0.95) * (0.88 + 0.08 * j))
		"dandelion":
			for i in 4:
				var p := Vector3(r.randf_range(-0.5, 0.5), 0, r.randf_range(-0.5, 0.5))
				var t := r.randf_range(0.16, 0.3)
				g.tube("leaf_pine*sway", [p, p + Vector3(0, t, 0)], [0.009, 0.007], 3)
				if (i + v) % 3 == 0: g.ball("white*sway", p + Vector3(0, t + 0.04, 0), Vector3.ONE * 0.058, 4, 6, 0.05, i, 1, Color(0.97, 0.97, 0.95)) # gone to seed
				else: g.ball("white*sway", p + Vector3(0, t + 0.01, 0), Vector3(0.05, 0.025, 0.05), 3, 7, 0, 1, 1, Color(1.0, 0.85, 0.15))
				for q in 4: Flora.frond(g, "broadleaf", p, TAU * q / 4 + i, 0.16, 0.03, 0.02, 0.035)
		"tallgrass": g.cards("tuft*sway", 1.5, 1.7); g.cards("reed*sway", 0.9, 1.25)
		"drygrass": g.cards("reed*sway", 0.6, 0.5)
		"burrow":
			g.ball("dirt", Vector3(0, -0.02, 0), Vector3(0.62, 0.24, 0.58), 5, 10, 0.06, v, 1.2, Color(1.05, 0.9, 0.75)); g.ball("white*black", Vector3(0, 0.12, -0.18), Vector3(0.24, 0.13, 0.22), 4, 9, 0, 1, 1, Color.BLACK)
			for i in 7: var a := round_(r, i, 7); g.ball("dirt", Vector3(cos(a) * 0.72, 0.02, sin(a) * 0.7), Vector3.ONE * r.randf_range(0.04, 0.09), 3, 5, 0.1, i, 1, Color(1.0, 0.85, 0.7))
		"cactus":
			var t := 2.7 + v * 0.8
			var c := Color(0.92, 1.0, 0.85)
			arm(g, [Vector3(0, -0.9, 0), Vector3(0, t * 0.5, 0), Vector3(0, t - 0.12, 0), Vector3(0, t, 0)], 0.33, c)
			var up: float = [1.0, 1.35, 0.85][v]
			arm(g, [Vector3(0.22, up, 0), Vector3(0.72, up + 0.05, 0), Vector3(0.84, up + 0.35, 0), Vector3(0.84, up + 1.05, 0), Vector3(0.84, up + 1.12, 0)], 0.2, c * 0.95)
			if v != 2: arm(g, [Vector3(-0.22, up + 0.5, 0.05), Vector3(-0.64, up + 0.55, 0.1), Vector3(-0.74, up + 0.8, 0.1), Vector3(-0.74, up + 1.3, 0.1), Vector3(-0.74, up + 1.36, 0.1)], 0.18, c * 0.9)
			for i in 4: var a := i * 1.57; Flora.frond(g, "white", Vector3(cos(a) * 0.1, t, sin(a) * 0.1), a, 0.16, 0.1, 0.02, 0.05, Color(1.0, 0.5, 0.7))
		"barrelcactus":
			g.ball("cactus", Vector3(0, 0.26, 0), Vector3(0.34, 0.34, 0.34), 6, 10, 0, 1, 2, Color(1.0, 1.0, 0.8))
			for i in 5: var a := i * 1.257; g.ball("white", Vector3(cos(a) * 0.12, 0.6, sin(a) * 0.12), Vector3(0.05, 0.06, 0.05), 3, 5, 0, 1, 1, [Color(1.0, 0.8, 0.25), Color(1.0, 0.45, 0.55), Color(1.0, 0.6, 0.25)][v])
		"pricklypear":
			var pads := [[Vector3(0, 0.34, 0), 0.0], [Vector3(0.28, 0.82, 0.06), -0.55], [Vector3(-0.26, 0.86, -0.05), 0.5], [Vector3(0.5, 1.22, 0.1), -0.3], [Vector3(-0.3, 1.36, -0.05), 0.1], [Vector3(0.42, 0.36, 0.3), -0.9]]
			for q in pads: g.ball("cactus", q[0], Vector3(0.25, 0.34, 0.075), 6, 9, 0, 1, 2, Color(1.05, 1.1, 0.9))
			for i in 7: var q: Array = pads[1 + i % 5]; g.ball("skin", q[0] + Vector3((i % 3 - 1) * 0.13, 0.31, 0), Vector3(0.055, 0.08, 0.055), 4, 6, 0, 1, 1, Color(0.85, 0.15, 0.4))
		"agave":
			for i in 13: var a := i * 2.4; var l := 0.72 - i * 0.02; var u := 0.25 + i * 0.035; var o := Vector3(cos(a), 0, sin(a)); g.tube("skin", [o * 0.05, o * l * 0.5 + Vector3(0, u * 0.7, 0), o * l * (1.0 - i * 0.03) + Vector3(0, u * 1.8, 0)], [0.07, 0.075, 0.004], 4, 1, Color(0.5, 0.68, 0.6) * (0.85 + 0.02 * i))
		"joshua":
			g.tube("bark", [Vector3(0, -0.5, 0), Vector3(0, 1.8, 0)], [0.36, 0.27], 7, 2, Color(1.1, 0.95, 0.75))
			for i in 4 + v:
				var a := round_(r, i, 4 + v)
				var e := Vector3(cos(a) * r.randf_range(0.9, 1.6), r.randf_range(2.8, 4.1), sin(a) * r.randf_range(0.9, 1.6))
				g.tube("bark", [Vector3(0, 1.6, 0), e * Vector3(0.7, 0.72, 0.7), e], [0.2, 0.15, 0.13], 6, 1, Color(1.1, 0.95, 0.75))
				for j in 16: var b := j * 2.4; var h := 1.0 - j / 9.0; var o := Vector3(cos(b) * sqrt(maxf(1.0 - h * h, 0.1)), h, sin(b) * sqrt(maxf(1.0 - h * h, 0.1))); g.tube("leaf_pine", [e, e + o * 0.52], [0.05, 0.004], 3, 1, Color(1.25, 1.35, 0.8) * (0.8 + 0.02 * j))
		"acacia":
			var t := 4.6 + v * 0.6
			g.tube("bark", [Vector3(0, -0.5, 0), Vector3(0.35, t * 0.45, 0), Vector3(0.1, t * 0.75, 0.1)], [0.36, 0.24, 0.18], 6, 2, Color(1.05, 0.9, 0.75))
			for i in 6: var a := round_(r, i, 6); var e := Vector3(cos(a) * 2.2, t + 0.1 * (i % 3), sin(a) * 2.2); g.tube("bark", [Vector3(0.12, t * 0.72, 0.1), e * Vector3(0.5, 0.92, 0.5), e], [0.11, 0.08, 0.03], 4, 1, Color(1.05, 0.9, 0.75)); g.ball("leaf_oak*sway", e * Vector3(0.85, 1, 0.85) + Vector3(0, 0.22, 0), Vector3(1.5, 0.34, 1.5), 3, 7, 0.15, i + v, 3.0, Color(1.2, 1.15, 0.65) * (0.82 + 0.05 * i))
			g.ball("leaf_oak*sway", Vector3(0, t + 0.5, 0), Vector3(1.7, 0.34, 1.7), 3, 7, 0.15, v, 3.0, Color(1.25, 1.2, 0.7))
		"sandrock":
			for i in 3: g.ball("rock", Vector3((i - 1) * 0.5, 0.2 + 0.28 * i, 0.1 * i), Vector3(1.05 - 0.2 * i, 0.34, 0.85 - 0.12 * i), 4, 8, 0.12, v * 3 + i, 1.5, [Color(1.5, 1.0, 0.66), Color(1.35, 0.82, 0.52), Color(1.6, 1.12, 0.76)][i])
		"ribs":
			g.tube("pale", [Vector3(0, 0.1, -1.7), Vector3(0, 0.25, 0), Vector3(0, 0.08, 1.8)], [0.12, 0.15, 0.07], 6, 3, Color(0.96, 0.9, 0.76))
			for i in 6: for s in [-1.0, 1.0]: var z := -1.2 + i * 0.44; var h := 1.5 - 0.12 * absf(i - 2) * 1.5; g.tube("pale", [Vector3(0, 0.2, z), Vector3(s * 0.75, h * 0.55, z), Vector3(s * 0.7, h, z + 0.05), Vector3(s * 0.25, h * 1.12, z + 0.1)], [0.075, 0.065, 0.05, 0.01], 5, 2, Color(0.96, 0.9, 0.76))
			g.ball("pale", Vector3(0.1, 0.3, -2.25), Vector3(0.36, 0.3, 0.5), 5, 8, 0.05, v, 2.0, Color(0.96, 0.9, 0.76)); g.ball("white*black", Vector3(-0.14, 0.42, -2.48), Vector3(0.09, 0.1, 0.09), 3, 6, 0, 1, 1, Color.BLACK); g.ball("white*black", Vector3(0.33, 0.42, -2.45), Vector3(0.09, 0.1, 0.09), 3, 6, 0, 1, 1, Color.BLACK)
		"charred": # it burned down to this, and is still at it
			var t := 3.0 + v * 0.9
			g.tube("bark", [Vector3(0, -0.5, 0), Vector3(0.15, t * 0.4, 0.05), Vector3(-0.1, t * 0.75, 0), Vector3(0.12, t, 0.08)], [0.36, 0.24, 0.15, 0.02], 6, 2, Color(0.24, 0.20, 0.22))
			for i in 5: var a := round_(r, i, 5); var y := t * (0.4 + 0.1 * i); var l := 1.35 - i * 0.18; g.tube("bark", [Vector3(0, y, 0), Vector3(cos(a) * l * 0.6, y + 0.35, sin(a) * l * 0.6), Vector3(cos(a + 0.4) * l, y + 0.25 + 0.3 * (i % 2), sin(a + 0.4) * l), Vector3(cos(a + 0.2) * l * 1.2, y + 0.9, sin(a + 0.2) * l * 1.2)], [0.12, 0.08, 0.045, 0.004], 4, 1, Color(0.22, 0.18, 0.2))
			for i in 8: var a := round_(r, i, 8); var y := t * r.randf_range(0.05, 0.7); g.ball("white*glow", Vector3(cos(a) * (0.33 - y * 0.05), y, sin(a) * (0.33 - y * 0.05)), Vector3(0.05, 0.09, 0.05), 3, 4, 0, 1, 1, [Color(1.0, 0.42, 0.1), Color(1.0, 0.7, 0.2)][i % 2])
		"spire": # black glass, pushed up from below
			for i in 4 + v:
				var a := round_(r, i, 4 + v); var o := Vector3(cos(a), 0, sin(a)) * (0.0 if i == 0 else r.randf_range(0.45, 0.8)); var h: float = 2.9 + v * 0.7 if i == 0 else r.randf_range(0.9, 1.9)
				g.tube("rock", [o - Vector3(0, 0.4, 0), o * 1.2 + Vector3(0, h * 0.45, 0), o * 1.7 + Vector3(0.1, h, 0)], [0.42 if i == 0 else 0.28, 0.3 if i == 0 else 0.18, 0.005], 5, 2, Color(0.34, 0.25, 0.33) * r.randf_range(0.85, 1.25))
			for i in 5: var a := round_(r, i, 5); g.ball("white*glow", Vector3(cos(a) * 0.52, 0.03, sin(a) * 0.52), Vector3(0.12, 0.05, 0.12), 3, 5, 0, 1, 1, Color(1.0, 0.4, 0.08))
		_: return false
	return true

# ---------- lava and quicksand ----------
static func pool(d: Dictionary, land: Land, n: Node3D) -> void: # a ragged round patch that follows the ground, in its own place and shape
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var R: float = POOLS[d.k] * d.s
	var edge := func(a: float) -> float: return R * (0.86 + 0.10 * sin(a * 3.0 + d.rot * 5.0) + 0.07 * sin(a * 5.0 + d.rot * 11.0))
	var at := func(a: float, f: float) -> Vector3:
		var o: Vector3 = Vector3(cos(a), 0, sin(a)) * edge.call(a) * f
		return Vector3(o.x, land.y(d.p.x + o.x, d.p.z + o.z) - d.p.y + 0.035 + 0.05 * (1.0 - f), o.z)
	for i in 18:
		var a := TAU * i / 18
		var b := TAU * (i + 1) / 18
		for q in [[0.0, 0.5], [0.5, 1.0]]:
			for v in [[a, q[0]], [b, q[1]], [a, q[1]], [a, q[0]], [b, q[0]], [b, q[1]]]: st.set_uv(Vector2(v[1], 0)); st.add_vertex(at.call(v[0], v[1]))
	st.generate_normals()
	var m := ShaderMaterial.new()
	m.shader = load("res://shaders/pool.gdshader"); m.set_shader_parameter("hot", 1.0 if d.k == "lavapool" else 0.0)
	var mi := Kit.show_mesh(st.commit(), n, Vector3.ZERO, FAR[d.k])
	mi.material_override = m; n.rotation = Vector3.ZERO
	if d.k == "lavapool": # burnt stones all round it: you can see it coming
		var g := Geo.new()
		for i in 15: var a := TAU * i / 15 + 0.1 * (i % 3); g.ball("rock", at.call(a, 1.04 + 0.09 * (i % 3)), Vector3(0.24, 0.17, 0.22) * (0.8 + 0.25 * (i * 7 % 4)), 3, 6, 0.2, i, 1, Color(0.42, 0.34, 0.36) * (0.8 + 0.1 * (i % 3)))
		Kit.show_mesh(g.mesh(), n, Vector3.ZERO, FAR[d.k])
	d.edge = R
