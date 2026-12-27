class_name Critters extends Node3D
# Ordinary animals and insects. They want nothing from you, and you never get hold of them. Plus two that everybody has heard of.
# kind: [body colours, how far off it sees you, speed when it runs]
const KINDS := {"rabbit": 9.0, "squirrel": 7.0, "frog": 3.2, "songbird": 7.5, "crow": 9.0, "gull": 9.0, "duck": 8.0, "macaw": 9.0, "lizard": 4.5, "tortoise": 2.6, "scorpion": 0.0, "fox": 13.0, "deer": 17.0, "penguin": 3.0, "hedgehog": 3.0, "owl": 6.0, "bat": 0.0, "vulture": 0.0,
	"butterfly": 1.6, "moth": 0.0, "bee": 0.0, "dragonfly": 1.8, "beetle": 0.0, "snail": 0.0, "jumpbean": 0.0, "tumbleweed": 0.0}
const WHO := { # kind, how likely, by day (1), night (2) or both (0), most at once
	Biomes.HOME: [["rabbit", 6, 0, 5], ["squirrel", 5, 1, 4], ["songbird", 8, 1, 7], ["butterfly", 9, 1, 8], ["owl", 3, 2, 2], ["moth", 6, 2, 6], ["deer", 2.5, 0, 3], ["snail", 1.5, 0, 2], ["bat", 3, 2, 3], ["bee", 3, 1, 3], ["beetle", 2, 0, 2], ["fox", 0.8, 0, 1]],
	Biomes.BEACH: [["gull", 8, 1, 5], ["butterfly", 2, 1, 2], ["lizard", 3, 1, 2], ["tortoise", 1, 1, 1]], Biomes.MARSH: [["frog", 8, 0, 5], ["dragonfly", 7, 1, 5], ["duck", 3, 1, 3], ["bat", 4, 2, 4], ["moth", 4, 2, 4], ["snail", 2, 0, 2], ["crow", 2, 1, 2]],
	Biomes.JUNGLE: [["macaw", 7, 1, 4], ["butterfly", 9, 1, 7], ["lizard", 5, 1, 3], ["frog", 4, 0, 3], ["beetle", 4, 0, 3], ["bat", 4, 2, 4], ["moth", 5, 2, 5]], Biomes.FIELDS: [["rabbit", 9, 0, 6], ["butterfly", 10, 1, 9], ["bee", 7, 1, 6], ["songbird", 6, 1, 6], ["deer", 3, 0, 3], ["fox", 1.4, 0, 1], ["crow", 3, 1, 4], ["hedgehog", 2, 2, 1], ["moth", 4, 2, 4]],
	Biomes.REDWOOD: [["squirrel", 6, 1, 3], ["songbird", 6, 1, 4], ["deer", 4, 0, 3], ["owl", 5, 2, 2], ["butterfly", 3, 1, 3], ["beetle", 3, 0, 2], ["bat", 3, 2, 3], ["snail", 3, 0, 3], ["fox", 1.5, 0, 1]], Biomes.FUNGI: [["snail", 8, 0, 6], ["beetle", 6, 0, 4], ["moth", 9, 0, 7], ["frog", 3, 0, 2]],
	Biomes.BEAN: [["jumpbean", 14, 0, 12], ["bee", 4, 1, 4], ["butterfly", 4, 1, 4], ["beetle", 4, 0, 3], ["rabbit", 2, 0, 2]], Biomes.SNOWPINE: [["fox", 4, 0, 2], ["rabbit", 5, 0, 3], ["owl", 4, 2, 2], ["deer", 3, 0, 3], ["songbird", 3, 1, 3], ["crow", 2, 1, 2]], Biomes.ICELAKE: [["penguin", 10, 0, 7], ["gull", 3, 1, 3], ["fox", 2, 0, 1]],
	Biomes.LAKE: [["duck", 8, 1, 6], ["dragonfly", 7, 1, 5], ["frog", 6, 0, 4], ["butterfly", 4, 1, 4], ["songbird", 4, 1, 3], ["deer", 2, 0, 2], ["moth", 4, 2, 3]], Biomes.OVERGROWN: [["songbird", 6, 1, 4], ["squirrel", 5, 1, 3], ["rabbit", 4, 0, 3], ["beetle", 4, 0, 3], ["butterfly", 6, 1, 5], ["owl", 4, 2, 2], ["fox", 2, 0, 1], ["hedgehog", 3, 2, 2], ["snail", 3, 0, 3], ["bat", 3, 2, 3]],
	Biomes.POND: [["frog", 10, 0, 7], ["duck", 7, 1, 5], ["dragonfly", 8, 1, 6], ["butterfly", 6, 1, 5], ["bee", 3, 1, 3], ["rabbit", 2, 0, 2], ["moth", 4, 2, 4]], Biomes.OCEAN: [["gull", 5, 1, 4]], Biomes.TROPIC: [["gull", 5, 1, 4], ["macaw", 2, 1, 2], ["butterfly", 3, 1, 2]],
	Biomes.DESERT: [["lizard", 8, 1, 4], ["scorpion", 5, 0, 3], ["tortoise", 3, 1, 2], ["vulture", 4, 1, 2], ["tumbleweed", 7, 0, 4], ["hedgehog", 2, 2, 1], ["rabbit", 2, 0, 2], ["beetle", 4, 0, 3]]}
const AIRY := ["butterfly", "moth", "bee", "dragonfly", "bat", "vulture"]
const BIRDS := ["songbird", "crow", "gull", "macaw", "duck", "owl"]
const CALLS := {"songbird": ["tweet", 7.0], "crow": ["caw", 14.0], "gull": ["gullcry", 13.0], "frog": ["croak", 5.0], "owl": ["hoot", 11.0], "duck": ["quack", 12.0], "macaw": ["caw", 13.0], "bee": ["buzz", 3.0], "penguin": ["quack", 11.0]}
var main: Node
var fresh := true
var all: Array[Dictionary] = []
var meshes := {}
var wait := 0.0
var t := 0.0
var nessie: Node3D
var ness := {"on": false, "t": 60.0}
var moth: Node3D
var man := {"on": false, "t": 90.0}

# ---------- what they look like ----------
func body(k: String, v: int) -> Array: # [body mesh, [[wing or leg mesh, where it joins, which way it moves]...]]
	var key := "%s%d" % [k, v % 3]
	if meshes.has(key): return meshes[key]
	var g := Geo.new(); g.neat = true
	var more := []
	var add := func(at: Vector3, how: String, f: Callable) -> void: var q := Geo.new(); q.neat = true; f.call(q); more.append([q.mesh(), at, how])
	var eyes := func(at: Vector3, r: float) -> void: for s in [-1.0, 1.0]: g.ball("white*black", at * Vector3(s, 1, 1), Vector3.ONE * r, 3, 5)
	var fur := func(at: Vector3, r: Vector3, c: Color) -> void: g.ball("skin", at, r, 5, 8, 0.02, v + 2, 1, c)
	match k:
		"rabbit":
			var c: Color = [Color(0.62, 0.48, 0.36), Color(0.75, 0.68, 0.6), Color(0.45, 0.38, 0.34)][v % 3]
			fur.call(Vector3(0, 0.15, 0.04), Vector3(0.1, 0.12, 0.16), c); fur.call(Vector3(0, 0.25, -0.13), Vector3(0.07, 0.075, 0.09), c * 1.05); fur.call(Vector3(0, 0.17, 0.2), Vector3.ONE * 0.05, Color(0.97, 0.95, 0.92)); eyes.call(Vector3(0.058, 0.27, -0.16), 0.014)
			for s in [-1.0, 1.0]: g.tube("skin", [Vector3(s * 0.03, 0.3, -0.1), Vector3(s * 0.045, 0.42, -0.07), Vector3(s * 0.05, 0.5, -0.05)], [0.018, 0.028, 0.006], 5, 1, c * 1.1); fur.call(Vector3(s * 0.07, 0.07, 0.1), Vector3(0.04, 0.07, 0.09), c * 0.92); fur.call(Vector3(s * 0.045, 0.05, -0.08), Vector3(0.025, 0.055, 0.03), c)
		"squirrel":
			var c: Color = [Color(0.72, 0.36, 0.18), Color(0.5, 0.46, 0.44), Color(0.38, 0.26, 0.2)][v % 3]
			fur.call(Vector3(0, 0.13, 0), Vector3(0.06, 0.09, 0.09), c); fur.call(Vector3(0, 0.22, -0.09), Vector3(0.045, 0.045, 0.06), c * 1.05); fur.call(Vector3(0, 0.11, -0.05), Vector3(0.04, 0.07, 0.04), Color(0.95, 0.88, 0.78)); eyes.call(Vector3(0.036, 0.235, -0.12), 0.011)
			g.tube("skin", [Vector3(0, 0.08, 0.09), Vector3(0, 0.16, 0.19), Vector3(0, 0.32, 0.17), Vector3(0, 0.38, 0.24)], [0.03, 0.065, 0.075, 0.015], 6, 1, c * 1.15)
			for s in [-1.0, 1.0]: g.ball("skin", Vector3(s * 0.03, 0.27, -0.07), Vector3(0.012, 0.025, 0.008), 3, 5, 0, 1, 1, c); fur.call(Vector3(s * 0.05, 0.04, 0.03), Vector3(0.025, 0.04, 0.05), c * 0.9)
		"frog":
			var c: Color = [Color(0.36, 0.62, 0.24), Color(0.5, 0.55, 0.28), Color(0.25, 0.55, 0.42)][v % 3]
			fur.call(Vector3(0, 0.07, 0), Vector3(0.075, 0.055, 0.09), c); fur.call(Vector3(0, 0.05, -0.02), Vector3(0.065, 0.045, 0.08), Color(0.88, 0.88, 0.68))
			for s in [-1.0, 1.0]: g.ball("skin", Vector3(s * 0.045, 0.125, -0.05), Vector3.ONE * 0.026, 4, 6, 0, 1, 1, c * 1.1); g.ball("white*black", Vector3(s * 0.056, 0.13, -0.066), Vector3.ONE * 0.014, 3, 5); g.tube("skin", [Vector3(s * 0.06, 0.05, 0.05), Vector3(s * 0.125, 0.07, 0.0), Vector3(s * 0.1, 0.01, 0.08)], [0.03, 0.022, 0.014], 5, 1, c * 0.9)
		"songbird", "crow", "gull", "macaw", "duck":
			var S: float = {"songbird": 0.62, "crow": 1.25, "gull": 1.35, "macaw": 1.4, "duck": 1.35}[k]
			var c: Color = {"songbird": [Color(0.3, 0.5, 0.85), Color(0.5, 0.4, 0.32), Color(0.85, 0.65, 0.2)][v % 3], "crow": Color(0.1, 0.1, 0.14), "gull": Color(0.95, 0.95, 0.96), "macaw": [Color(0.9, 0.16, 0.14), Color(0.15, 0.42, 0.9), Color(0.2, 0.75, 0.3)][v % 3], "duck": Color(0.5, 0.42, 0.36) if v % 3 else Color(0.72, 0.7, 0.68)}[k]
			var chest: Color = {"songbird": [Color(0.95, 0.55, 0.3), Color(0.85, 0.78, 0.66), Color(0.98, 0.85, 0.4)][v % 3], "macaw": [Color(0.95, 0.5, 0.12), Color(1.0, 0.8, 0.15), Color(0.95, 0.85, 0.2)][v % 3], "duck": Color(0.45, 0.26, 0.2)}.get(k, c)
			var head: Color = Color(0.1, 0.42, 0.26) if k == "duck" and v % 3 == 0 else c
			var beak: Color = {"crow": Color(0.18, 0.18, 0.2), "macaw": Color(0.16, 0.14, 0.15)}.get(k, Color(0.98, 0.7, 0.18))
			fur.call(Vector3(0, 0.12, 0) * S, Vector3(0.07, 0.075, 0.12) * S, c); fur.call(Vector3(0, 0.11, -0.05) * S, Vector3(0.06, 0.065, 0.08) * S, chest); fur.call(Vector3(0, 0.21, -0.1) * S, Vector3(0.05, 0.05, 0.055) * S, head); eyes.call(Vector3(0.044, 0.22, -0.125) * S, 0.011 * S)
			if k == "duck": g.box("skin", Vector3(0, 0.2, -0.18) * S, Vector3(0.045, 0.014, 0.07) * S, Vector3.ZERO, beak)
			else: g.tube("skin", [Vector3(0, 0.21, -0.14) * S, Vector3(0, 0.205, -0.17) * S, Vector3(0, 0.185 if k == "macaw" else 0.2, -0.21) * S], [0.026 * S, 0.018 * S, 0.003], 5, 1, beak)
			g.tri("skin", Vector3(-0.03, 0.12, 0.09) * S, Vector3(0.03, 0.12, 0.09) * S, Vector3(0, 0.09 if k != "duck" else 0.17, 0.42 if k == "macaw" else 0.24) * S, Vector2.ZERO, Vector2.RIGHT, Vector2.ONE, Vector3.ZERO, c * 0.8)
			if k != "duck": for s in [-1.0, 1.0]: g.tube("skin", [Vector3(s * 0.025, 0.06, 0.0) * S, Vector3(s * 0.025, 0, -0.01) * S], [0.007 * S, 0.006 * S], 3, 1, beak * 0.8)
			for s in [-1.0, 1.0]: add.call(Vector3(s * 0.055, 0.15, -0.02) * S, "wing%d" % int(s), func(q: Geo) -> void: q.quad("skin", Vector3(0, 0, -0.07) * S, Vector3(s * 0.2, 0.0, -0.03) * S, Vector3(s * 0.17, 0, 0.07) * S, Vector3(0, 0, 0.09) * S, Vector3(0, -3, 0), Vector2.ONE, c * 0.88); q.tri("skin", Vector3(s * 0.2, 0, -0.03) * S, Vector3(s * 0.35, 0, 0.05) * S, Vector3(s * 0.17, 0, 0.07) * S, Vector2.ZERO, Vector2.RIGHT, Vector2.ONE, Vector3(0, -3, 0), c * 0.6 if k != "macaw" else Color(0.2, 0.4, 0.9)))
		"owl":
			var c := Color(0.62, 0.48, 0.36)
			fur.call(Vector3(0, 0.2, 0), Vector3(0.13, 0.19, 0.12), c); fur.call(Vector3(0, 0.42, -0.01), Vector3(0.13, 0.11, 0.11), c * 1.1); fur.call(Vector3(0, 0.17, -0.05), Vector3(0.095, 0.14, 0.09), Color(0.88, 0.8, 0.66))
			for s in [-1.0, 1.0]: g.ball("white*glow", Vector3(s * 0.052, 0.43, -0.095), Vector3(0.036, 0.036, 0.02), 4, 8, 0, 1, 1, Color(1.0, 0.8, 0.2)); g.ball("white*black", Vector3(s * 0.052, 0.43, -0.112), Vector3.ONE * 0.017, 3, 6); g.tri("skin", Vector3(s * 0.05, 0.5, 0), Vector3(s * 0.12, 0.47, 0), Vector3(s * 0.12, 0.6, 0), Vector2.ZERO, Vector2.RIGHT, Vector2.ONE, Vector3(0, 0, 3), c); add.call(Vector3(s * 0.11, 0.28, 0), "wing%d" % int(s), func(q: Geo) -> void: q.quad("skin", Vector3(0, 0, -0.1), Vector3(s * 0.45, 0, -0.05), Vector3(s * 0.42, 0, 0.14), Vector3(0, 0, 0.14), Vector3(0, -3, 0), Vector2.ONE, c * 0.85))
			g.tri("skin", Vector3(-0.015, 0.41, -0.115), Vector3(0.015, 0.41, -0.115), Vector3(0, 0.37, -0.14), Vector2.ZERO, Vector2.RIGHT, Vector2.ONE, Vector3.ZERO, Color(0.95, 0.75, 0.3))
		"vulture":
			fur.call(Vector3.ZERO, Vector3(0.13, 0.1, 0.28), Color(0.22, 0.17, 0.16)); fur.call(Vector3(0, 0, -0.32), Vector3(0.05, 0.05, 0.08), Color(0.85, 0.42, 0.36))
			for s in [-1.0, 1.0]: add.call(Vector3(s * 0.1, 0.04, 0), "soar%d" % int(s), func(q: Geo) -> void: q.quad("skin", Vector3(0, 0, -0.14), Vector3(s * 0.7, 0, -0.14), Vector3(s * 0.7, 0, 0.16), Vector3(0, 0, 0.18), Vector3(0, -3, 0), Vector2.ONE, Color(0.2, 0.15, 0.15)); for i in 4: q.tri("skin", Vector3(s * 0.7, 0, -0.14 + i * 0.075), Vector3(s * 0.7, 0, -0.07 + i * 0.075), Vector3(s * 1.02, 0.03, -0.14 + i * 0.1), Vector2.ZERO, Vector2.RIGHT, Vector2.ONE, Vector3(0, -3, 0), Color(0.14, 0.11, 0.12)))
		"bat":
			fur.call(Vector3.ZERO, Vector3(0.045, 0.05, 0.065), Color(0.2, 0.16, 0.2))
			for s in [-1.0, 1.0]: g.tri("skin", Vector3(s * 0.01, 0.03, -0.04), Vector3(s * 0.04, 0.03, -0.04), Vector3(s * 0.035, 0.09, -0.04), Vector2.ZERO, Vector2.RIGHT, Vector2.ONE, Vector3(0, 0, 3), Color(0.24, 0.18, 0.22)); add.call(Vector3(s * 0.03, 0, 0), "wing%d" % int(s), func(q: Geo) -> void: q.tri("skin", Vector3(0, 0, -0.05), Vector3(s * 0.17, 0, -0.07), Vector3(0, 0, 0.07), Vector2.ZERO, Vector2.RIGHT, Vector2.ONE, Vector3(0, -3, 0), Color(0.26, 0.17, 0.22)); q.tri("skin", Vector3(s * 0.17, 0, -0.07), Vector3(s * 0.32, 0, 0.05), Vector3(0, 0, 0.07), Vector2.ZERO, Vector2.RIGHT, Vector2.ONE, Vector3(0, -3, 0), Color(0.2, 0.13, 0.18)))
		"butterfly", "moth":
			var c: Color = [Color(1.0, 0.55, 0.15), Color(0.35, 0.6, 1.0), Color(1.0, 0.95, 0.5)][v % 3] if k == "butterfly" else [Color(0.8, 0.74, 0.62), Color(0.7, 0.85, 0.7), Color(0.62, 0.55, 0.52)][v % 3]
			g.tube("skin", [Vector3(0, 0, -0.045), Vector3(0, 0, 0.05)], [0.009, 0.006], 4, 1, Color(0.16, 0.12, 0.12))
			for s in [-1.0, 1.0]: g.tube("skin", [Vector3(0, 0, -0.045), Vector3(s * 0.025, 0.03, -0.08)], [0.003, 0.002], 3, 1, Color(0.16, 0.12, 0.12)); add.call(Vector3.ZERO, "wing%d" % int(s), func(q: Geo) -> void: q.quad("white", Vector3(0, 0, -0.03), Vector3(s * 0.075, 0, -0.085), Vector3(s * 0.105, 0, -0.03), Vector3(0, 0, 0.005), Vector3(0, -3, 0), Vector2.ONE, c); q.quad("white", Vector3(0, 0, 0.0), Vector3(s * 0.085, 0, 0.0), Vector3(s * 0.06, 0, 0.07), Vector3(0, 0, 0.03), Vector3(0, -3, 0), Vector2.ONE, c * 0.82); q.quad("white", Vector3(s * 0.062, 0.002, -0.068), Vector3(s * 0.077, 0.002, -0.086), Vector3(s * 0.107, 0.002, -0.03), Vector3(s * 0.086, 0.002, -0.034), Vector3(0, -3, 0), Vector2.ONE, Color(0.14, 0.1, 0.12) if k == "butterfly" else c * 0.6))
		"bee":
			for i in 4: g.ball("skin", Vector3(0, 0, -0.022 + i * 0.015), Vector3(0.017, 0.017, 0.011), 3, 6, 0, 1, 1, Color(0.98, 0.76, 0.14) if i % 2 == 0 else Color(0.14, 0.1, 0.08))
			for s in [-1.0, 1.0]: add.call(Vector3(0, 0.014, -0.005), "buzz%d" % int(s), func(q: Geo) -> void: q.tri("white", Vector3.ZERO, Vector3(s * 0.045, 0.01, -0.01), Vector3(s * 0.04, 0.01, 0.022), Vector2.ZERO, Vector2.RIGHT, Vector2.ONE, Vector3(0, -3, 0), Color(0.9, 0.96, 1.0)))
		"dragonfly":
			var c: Color = [Color(0.15, 0.75, 0.85), Color(0.85, 0.25, 0.25), Color(0.3, 0.8, 0.35)][v % 3]
			g.tube("skin", [Vector3(0, 0, -0.03), Vector3(0, 0, 0.03), Vector3(0, 0, 0.17)], [0.014, 0.01, 0.005], 5, 1, c); g.ball("skin", Vector3(0, 0.004, -0.045), Vector3(0.022, 0.017, 0.016), 3, 6, 0, 1, 1, c * 0.6)
			for s in [-1.0, 1.0]: add.call(Vector3(0, 0.01, 0), "buzz%d" % int(s), func(q: Geo) -> void: for z in [-0.02, 0.02]: q.quad("white", Vector3(0, 0, z), Vector3(s * 0.12, 0, z - 0.012), Vector3(s * 0.12, 0, z + 0.012), Vector3(0, 0, z + 0.01), Vector3(0, -3, 0), Vector2.ONE, Color(0.8, 0.94, 1.0)))
		"beetle":
			var c: Color = [Color(0.88, 0.14, 0.1), Color(0.12, 0.42, 0.4), Color(0.35, 0.2, 0.42)][v % 3]
			g.ball("skin", Vector3(0, 0.022, 0), Vector3(0.03, 0.026, 0.038), 4, 8, 0, 1, 1, c); g.ball("skin", Vector3(0, 0.017, -0.038), Vector3(0.018, 0.015, 0.014), 3, 6, 0, 1, 1, Color(0.1, 0.08, 0.08))
			if v % 3 == 0: for i in 5: var a := i * 1.3; g.ball("white*black", Vector3(cos(a) * 0.017, 0.042, sin(a) * 0.021), Vector3(0.006, 0.004, 0.006), 2, 5)
		"snail":
			g.tube("skin", [Vector3(0, 0.014, 0.08), Vector3(0, 0.02, 0), Vector3(0, 0.03, -0.07), Vector3(0, 0.055, -0.09)], [0.008, 0.024, 0.02, 0.013], 6, 1, Color(0.8, 0.7, 0.55))
			for i in 9: var a := i * 0.75; var r := 0.042 - i * 0.004; g.ball("skin", Vector3(0, 0.062 + sin(a) * r, 0.012 + cos(a) * r), Vector3(0.026 - i * 0.0012, 0.027 - i * 0.001, 0.027 - i * 0.001), 3, 6, 0, 1, 1, [Color(0.75, 0.42, 0.25), Color(0.9, 0.72, 0.4), Color(0.6, 0.4, 0.62)][v % 3] * (0.75 + 0.06 * i))
			for s in [-1.0, 1.0]: g.tube("skin", [Vector3(s * 0.006, 0.06, -0.09), Vector3(s * 0.018, 0.095, -0.105)], [0.004, 0.003], 3, 1, Color(0.8, 0.7, 0.55)); g.ball("white*black", Vector3(s * 0.018, 0.097, -0.106), Vector3.ONE * 0.006, 2, 4)
		"lizard":
			var c: Color = [Color(0.75, 0.6, 0.35), Color(0.35, 0.62, 0.32), Color(0.62, 0.36, 0.25)][v % 3]
			g.tube("skin", [Vector3(0, 0.035, -0.12), Vector3(0, 0.035, -0.05), Vector3(0, 0.035, 0.05), Vector3(0.02, 0.02, 0.14), Vector3(-0.02, 0.012, 0.25)], [0.014, 0.024, 0.028, 0.014, 0.002], 6, 1, c); fur.call(Vector3(0, 0.042, -0.13), Vector3(0.024, 0.018, 0.034), c * 1.1); eyes.call(Vector3(0.02, 0.052, -0.14), 0.006)
			for s in [-1.0, 1.0]: for z in [-0.05, 0.05]: g.tube("skin", [Vector3(s * 0.02, 0.032, z), Vector3(s * 0.05, 0.03, z - 0.01), Vector3(s * 0.055, 0.0, z - 0.02)], [0.01, 0.008, 0.005], 4, 1, c * 0.9)
		"scorpion":
			var c := Color(0.42, 0.26, 0.16)
			for i in 4: g.ball("skin", Vector3(0, 0.03, -0.04 + i * 0.026), Vector3(0.028 - i * 0.002, 0.018, 0.02), 3, 6, 0, 1, 1, c * (0.9 + 0.08 * (i % 2)))
			g.tube("skin", [Vector3(0, 0.03, 0.05), Vector3(0, 0.07, 0.1), Vector3(0, 0.13, 0.09), Vector3(0, 0.15, 0.04), Vector3(0, 0.13, 0.015)], [0.014, 0.013, 0.012, 0.014, 0.002], 5, 1, c)
			for s in [-1.0, 1.0]: g.tube("skin", [Vector3(s * 0.02, 0.03, -0.05), Vector3(s * 0.06, 0.035, -0.08), Vector3(s * 0.04, 0.035, -0.12)], [0.008, 0.01, 0.008], 4, 1, c); g.ball("skin", Vector3(s * 0.036, 0.035, -0.13), Vector3(0.016, 0.01, 0.024), 3, 5, 0, 1, 1, c * 1.2); for z in 3: g.tube("skin", [Vector3(s * 0.02, 0.03, z * 0.03 - 0.02), Vector3(s * 0.05, 0.04, z * 0.034 - 0.02), Vector3(s * 0.065, 0.0, z * 0.04 - 0.02)], [0.005, 0.005, 0.003], 3, 1, c * 0.8)
		"tortoise":
			var c := Color(0.58, 0.55, 0.32)
			g.ball("skin", Vector3(0, 0.15, 0), Vector3(0.19, 0.15, 0.23), 5, 9, 0, 1, 1, Color(0.42, 0.32, 0.18)); for i in 7: var a := i * TAU / 6; var q := Vector3(cos(a) * 0.115, 0.255, sin(a) * 0.14) if i < 6 else Vector3(0, 0.3, 0); g.ball("skin", q, Vector3(0.05, 0.02, 0.055), 3, 6, 0, 1, 1, Color(0.68, 0.52, 0.26))
			fur.call(Vector3(0, 0.17, -0.28), Vector3(0.05, 0.05, 0.075), c); eyes.call(Vector3(0.04, 0.19, -0.31), 0.01)
			for s in [-1.0, 1.0]: for z in [-0.13, 0.13]: fur.call(Vector3(s * 0.15, 0.05, z), Vector3(0.05, 0.065, 0.055), c * 0.9)
		"hedgehog":
			g.ball("skin", Vector3(0, 0.1, 0.02), Vector3(0.095, 0.095, 0.13), 5, 8, 0, 1, 1, Color(0.4, 0.3, 0.25)); fur.call(Vector3(0, 0.075, -0.12), Vector3(0.05, 0.045, 0.07), Color(0.85, 0.7, 0.55)); g.ball("white*black", Vector3(0, 0.08, -0.19), Vector3.ONE * 0.014, 3, 5); eyes.call(Vector3(0.034, 0.1, -0.15), 0.009)
			for i in 46: var a := i * 2.4; var h := 1.0 - i / 46.0; var o := Vector3(cos(a) * sqrt(1 - h * h), h, sin(a) * sqrt(1 - h * h) * 1.2); if o.z > -0.85: g.tube("skin", [Vector3(0, 0.1, 0.02) + o * 0.085, Vector3(0, 0.1, 0.03) + o * 0.142], [0.009, 0.001], 3, 1, Color(0.62, 0.52, 0.42))
		"fox", "deer":
			var deer := k == "deer"
			var white: bool = v >= 10
			var c := Color(0.62, 0.42, 0.26) if deer else (Color(0.95, 0.96, 1.0) if white else Color(0.88, 0.42, 0.16))
			var leg := 0.62 if deer else 0.24
			var L := 0.42 if deer else 0.24
			var W := 0.15 if deer else 0.085
			fur.call(Vector3(0, leg + W, 0), Vector3(W, W * 1.12, L), c); g.tube("skin", [Vector3(0, leg + W * 1.4, -L * 0.8), Vector3(0, leg + W * (3.6 if deer else 2.0), -L * 1.25)], [W * 0.62, W * 0.42], 6, 1, c)
			var hd := Vector3(0, leg + W * (4.0 if deer else 2.2), -L * 1.42)
			fur.call(hd, Vector3(W * 0.52, W * 0.52, W * 0.82), c * 1.05); g.tube("skin", [hd + Vector3(0, -W * 0.1, -W * 0.5), hd + Vector3(0, -W * 0.25, -W * 1.45)], [W * 0.34, W * 0.14], 6, 1, c * 1.1 if deer else Color(0.97, 0.95, 0.92)); g.ball("white*black", hd + Vector3(0, -W * 0.22, -W * 1.5), Vector3.ONE * W * 0.13, 3, 5); eyes.call(hd + Vector3(W * 0.4, W * 0.15, -W * 0.45), W * 0.1)
			for s in [-1.0, 1.0]:
				g.tri("skin", hd + Vector3(s * W * 0.2, W * 0.35, 0), hd + Vector3(s * W * 0.55, W * 0.3, 0), hd + Vector3(s * W * (0.95 if deer else 0.5), W * (0.8 if deer else 1.15), W * 0.1), Vector2.ZERO, Vector2.RIGHT, Vector2.ONE, hd + Vector3(0, 0, 3), c * 0.8)
				if deer and v % 3 == 0: g.tube("pale", [hd + Vector3(s * 0.04, 0.07, 0.02), hd + Vector3(s * 0.17, 0.26, 0.07), hd + Vector3(s * 0.15, 0.45, 0.0)], [0.017, 0.014, 0.004], 5, 1, Color(0.95, 0.86, 0.68)); for q in [[0.5, 0.14], [0.8, 0.16]]: var b := hd + Vector3(s * lerpf(0.04, 0.17, q[0]), lerpf(0.07, 0.3, q[0]), 0.04); g.tube("pale", [b, b + Vector3(s * 0.03, q[1], -0.09)], [0.011, 0.003], 4, 1, Color(0.95, 0.86, 0.68))
				for z in [-L * 0.68, L * 0.68]: add.call(Vector3(s * W * 0.6, leg + W * 0.5, z), "leg%d" % (1 if (s > 0) == (z > 0) else -1), func(q: Geo) -> void: q.tube("skin", [Vector3.ZERO, Vector3(0, -leg * 0.55, 0.01), Vector3(0, -leg - W * 0.5, 0)], [W * 0.36, W * 0.2, W * 0.15], 5, 1, c * 0.9 if deer or white else Color(0.2, 0.14, 0.13)))
			if deer: fur.call(Vector3(0, leg + W * 1.4, L * 0.98), Vector3(0.05, 0.07, 0.04), Color(0.97, 0.95, 0.9))
			else: g.tube("skin", [Vector3(0, leg + W, L * 0.9), Vector3(0, leg + W * 0.8, L * 1.5), Vector3(0, leg + W, L * 2.0), Vector3(0, leg + W * 1.2, L * 2.35)], [0.03, 0.065, 0.055, 0.004], 6, 1, c); g.ball("skin", Vector3(0, leg + W * 1.1, L * 2.2), Vector3(0.042, 0.042, 0.055), 4, 6, 0, 1, 1, Color(0.98, 0.97, 0.95))
		"penguin":
			fur.call(Vector3(0, 0.3, 0), Vector3(0.16, 0.27, 0.15), Color(0.13, 0.14, 0.2)); fur.call(Vector3(0, 0.27, -0.045), Vector3(0.125, 0.22, 0.12), Color(0.97, 0.97, 0.94)); fur.call(Vector3(0, 0.6, -0.01), Vector3(0.095, 0.09, 0.1), Color(0.13, 0.14, 0.2)); fur.call(Vector3(0, 0.53, -0.045), Vector3(0.075, 0.04, 0.07), Color(1.0, 0.82, 0.35))
			g.tube("skin", [Vector3(0, 0.6, -0.09), Vector3(0, 0.585, -0.17)], [0.024, 0.004], 5, 1, Color(1.0, 0.6, 0.15)); eyes.call(Vector3(0.05, 0.63, -0.085), 0.012)
			for s in [-1.0, 1.0]: g.ball("skin", Vector3(s * 0.07, 0.02, -0.05), Vector3(0.055, 0.022, 0.085), 3, 6, 0, 1, 1, Color(1.0, 0.6, 0.15)); add.call(Vector3(s * 0.14, 0.42, 0), "fin%d" % int(s), func(q: Geo) -> void: q.ball("skin", Vector3(s * 0.025, -0.12, 0), Vector3(0.022, 0.14, 0.055), 4, 6, 0, 1, 1, Color(0.13, 0.14, 0.2)))
		"jumpbean": Flora.bean(g, Vector3(0, 0.05, 0), 0.055, [Color(0.62, 0.36, 0.2), Color(0.78, 0.55, 0.32), Color(0.45, 0.24, 0.2)][v % 3], 0.4)
		"tumbleweed":
			for i in 26: var a := Vector3(sin(i * 2.4) * cos(i * 1.1), sin(i * 1.7), cos(i * 2.4) * cos(i * 1.1)).normalized() * 0.34; var b := a.rotated(Vector3(sin(i), cos(i * 1.3), 0.4).normalized(), 1.3); g.tube("bark", [a, (a + b) * 0.62, b], [0.012, 0.016, 0.01], 3, 1, Color(1.35, 1.1, 0.75))
	meshes[key] = [g.mesh(), more]
	return meshes[key]

# ---------- where they turn up ----------
func ground(p: Vector3) -> Vector3:
	var y: float = main.land.y(p.x, p.z)
	return Vector3(p.x, 0.1 if y < 0.1 and main.land.frozen(p.x, p.z) else y, p.z) # ice holds them up
func firm(p: Vector3, least: float) -> bool: return p.y > least or absf(p.y - 0.1) < 0.01 and main.land.frozen(p.x, p.z)
func free_at(p: Vector3) -> bool: return main.build.room_at(p) < 0 and not main.sites.holds(p, 1.0) and main.nature.pool_at(p, 0.4).is_empty()
func put(k: String, p: Vector3, v := -1) -> Dictionary:
	if v < 0: v = randi() % 3
	if k == "fox" and main.land.biome(p.x, p.z) in [Biomes.SNOWPINE, Biomes.ICELAKE]: v = 12
	var n := Node3D.new()
	add_child(n); n.position = p; n.rotation.y = randf() * TAU
	var b := body(k, v) if v < 10 else fox_white()
	var m := Kit.show_mesh(b[0], n, Vector3.ZERO, 60.0 if k != "vulture" else 150.0)
	var limbs := []
	for q in b[1]: limbs.append([Kit.show_mesh(q[0], m, q[1], 60.0 if k != "vulture" else 150.0), q[2]])
	var c := {"k": k, "n": n, "m": m, "limbs": limbs, "s": 0.02, "t": randf() * 9.0, "think": randf_range(0.5, 3), "goal": p, "home": p, "mode": "idle", "v": Vector3.ZERO, "call": randf_range(1, 12), "up": 0.0, "far": 0.0, "tree": {}}
	all.append(c); return c
func fox_white() -> Array:
	if not meshes.has("foxwhite"): var keep = meshes.get("fox0"); meshes.erase("fox0"); var b := body("fox", 12); meshes["foxwhite"] = b; meshes.erase("fox0"); if keep: meshes["fox0"] = keep
	return meshes["foxwhite"]
func try_one(near := false) -> void:
	var p: Vector3 = main.player.position
	var a := randf() * TAU
	var r := randf_range(5, 20) if near else randf_range(19, 36)
	var q := ground(p + Vector3(cos(a) * r, 0, sin(a) * r))
	var at: int = main.land.biome(q.x, q.z)
	var night: bool = main.is_night()
	var l: Array = WHO.get(at, []).filter(func(w): return (w[2] == 0 or (w[2] == 2) == night) and all.filter(func(c): return c.k == w[0]).size() < w[3])
	if main.living.now in ["rain", "storm", "hail", "sand"]: l = l.filter(func(w): return w[0] in ["frog", "snail", "duck", "tumbleweed", "jumpbean", "deer"])
	if l.is_empty(): return
	var n: float = randf() * l.reduce(func(s, w): return s + w[1], 0.0)
	var k := ""
	for w in l: n -= w[1]; if n <= 0: k = w[0]; break
	if k == "": return
	if k in ["duck"]:
		if q.y > -0.7 or main.land.frozen(q.x, q.z): return
		q.y = 0.0
	elif k == "gull" and q.y < 0.3: q.y = 7.0
	elif k == "vulture": q.y += 24.0
	elif k in AIRY: q.y = maxf(q.y, 0.0) + randf_range(0.7, 2.2) + (3.0 if k == "bat" else 0.0)
	elif not firm(q, 0.7): return
	if k == "frog" and at != Biomes.JUNGLE and q.y > 2.4: return
	if not k in AIRY and not free_at(q): return
	if k in ["squirrel", "owl"]:
		var trees: Array = main.nature.near(q, 9.0).filter(func(d): return d.gone < 0 and d.node != null and Nature.big(d.k) and not d.k in Flora.STONY and not d.k in ["cactus", "bigstump", "log", "bigcap", "curlcap", "shelfstump", "ribs"])
		if trees.is_empty(): return
		var d: Dictionary = trees.pick_random()
		var rad: float = (Nature.tree(d.k)[3] if Nature.tree(d.k) else 0.38) * d.s
		var c := put(k, d.p)
		c.tree = d; c.rad = rad; c.ang = randf() * TAU
		if k == "owl": c.n.position = d.p + Vector3(cos(c.ang) * (rad + 0.12), 3.4 + randf(), sin(c.ang) * (rad + 0.12))
		else: c.n.position = ground(d.p + Vector3(cos(c.ang), 0, sin(c.ang)) * (rad + 1.2)); c.home = c.n.position
		return
	var c := put(k, q)
	if k in ["songbird", "gull", "crow", "penguin", "duck", "rabbit"] and all.filter(func(w): return w.k == k).size() == 1: # they like company
		for i in randi_range(1, 3): var z := ground(q + Vector3(randf_range(-3, 3), 0, randf_range(-3, 3))); if k == "duck" and z.y < -0.7 or k != "duck" and firm(z, 0.7) and free_at(z): put(k, z if k != "duck" else Vector3(z.x, 0, z.z))
func spook(p: Vector3, r: float) -> void: # a noise. Everything small leaves
	for c in all: if c.n.position.distance_to(p) < r and not c.k in ["snail", "beetle", "jumpbean", "tumbleweed", "bee", "moth"]: c.mode = "flee"; c.far = 0.0
var still := 0.0
var cold := 0
var friend: Node3D # stand quietly for a while, and somebody small may sit on your staff
var friend_l := []
func guest(dt: float) -> void:
	var p: Player = main.player
	var ok: bool = main.mode == "play" and p.velocity.length() < 0.25 and not main.is_night() and not main.living.raining() and not p.under and main.fighting <= 0 and p.jab <= 0
	still = still + dt if ok else 0.0
	if ok and not is_instance_valid(friend) and still > 16.0 and randf() < dt * 0.16 and WHO.get(main.land.biome(p.position.x, p.position.z), []).any(func(w): return w[0] == "butterfly"):
		var b := body("butterfly", randi() % 3)
		friend = Kit.show_mesh(b[0], p.tip, Vector3(0, 0.2, 0)); friend.scale = Vector3.ONE * 0.9; friend.rotation.y = randf() * TAU
		friend_l = b[1].map(func(q): return [Kit.show_mesh(q[0], friend, q[1]), q[2]])
	if not is_instance_valid(friend): return
	flap({"limbs": friend_l, "k": "butterfly"}, 1.0 + sin(t * 1.7) * 0.4)
	if ok: return
	var at := friend.global_position; friend.queue_free(); friend = null
	var c := put("butterfly", at); c.mode = "flee"; c.s = 1.0
func gone(c: Dictionary) -> void: c.n.queue_free(); all.erase(c)

func _process(dt: float) -> void:
	if not main or not main.player or main.stopped(): return
	t += dt; wait -= dt; guest(dt)
	if cold < KINDS.size() * 3: body(KINDS.keys()[cold / 3], cold % 3); cold += 1 # so nobody costs a hitch the first time
	var p: Vector3 = main.player.position
	if fresh and main.made and main.mode == "play": # somebody is about when you first look round
		fresh = false; for i in 26: if all.size() < 14: try_one(true)
	if wait <= 0:
		wait = 0.35
		if not main.player.under: for i in 3: if all.size() < 34: try_one()
	for c in all.duplicate():
		var far: float = c.n.position.distance_to(p)
		if far > (52.0 if c.k != "vulture" else 95.0) or c.s <= 0.0: gone(c); continue
		c.t += dt; c.s = minf(c.s + dt * 2.0, 1.0) if c.mode != "vanish" else c.s - dt * 3.0
		c.n.scale = Vector3.ONE * maxf(c.s, 0.001)
		act(c, dt, p, far)
	call_out(dt, p); famous(dt, p)
func call_out(dt: float, p: Vector3) -> void:
	for c in all:
		if not CALLS.has(c.k): continue
		c.call -= dt
		if c.call <= 0:
			c.call = CALLS[c.k][1] * randf_range(0.6, 1.7)
			if c.k == "bee" and c.n.position.distance_to(p) > 5.0 or c.k in ["duck", "penguin"] and randf() < 0.4: continue
			Kit.sfx(CALLS[c.k][0], {"bee": -14.0, "owl": -3.0, "songbird": -9.0}.get(c.k, -8.0), {"macaw": 1.5, "penguin": 0.7}.get(c.k, 1.0) * randf_range(0.9, 1.15), c.n.position, p)
func flap(c: Dictionary, a: float) -> void:
	for l in c.limbs: if not l[1].begins_with("leg"): l[0].rotation.z = a * (1.0 if l[1].ends_with("1") and not l[1].ends_with("-1") else -1.0)
func run_legs(c: Dictionary, rate: float, big: float) -> void:
	for l in c.limbs: if l[1].begins_with("leg"): l[0].rotation.x = sin(c.t * rate) * big * (1.0 if not l[1].ends_with("-1") else -1.0)
func face(c: Dictionary, way: Vector3, dt: float, quick := 8.0) -> void: if Vector2(way.x, way.z).length() > 0.01: c.n.rotation.y = lerp_angle(c.n.rotation.y, atan2(-way.x, -way.z), 1.0 - exp(-dt * quick))
func go(c: Dictionary, to: Vector3, speed: float, dt: float) -> bool: # over the ground, round what is in the way. True when it is there or stuck
	var way: Vector3 = (to - c.n.position) * Vector3(1, 0, 1)
	if way.length() < 0.15: return true
	var d := way.normalized()
	for q in main.nature.near(c.n.position + d * 0.5, 1.5):
		if q.gone >= 0 or not Nature.big(q.k): continue
		var o: Vector3 = (c.n.position - q.p) * Vector3(1, 0, 1)
		var r: float = (Nature.tree(q.k)[3] if Nature.tree(q.k) else 0.4) * q.s + 0.35
		if q.k in Flora.STONY: r = 1.15 * q.s
		if o.length() < r: d = (d + o.normalized() * 1.6).normalized()
	var next: Vector3 = ground(c.n.position + d * speed * dt)
	if not firm(next, 0.3) and c.k != "duck" and c.k != "frog" or not free_at(next): return true
	c.n.position = next if c.k != "duck" else Vector3(next.x, 0, next.z); face(c, d, dt); return false
func act(c: Dictionary, dt: float, p: Vector3, far: float) -> void:
	var n: Node3D = c.n
	var sees: float = KINDS[c.k] * (0.5 if main.player.duck else 1.0)
	c.think -= dt
	match c.k:
		"butterfly", "moth", "bee", "dragonfly", "bat":
			if c.think <= 0:
				c.think = randf_range(0.5, 1.6) if c.k != "dragonfly" else randf_range(0.7, 2.6)
				var home: Vector3 = c.home
				if c.k == "moth": # to the nearest light
					for l in main.build.things: if Build.LIGHT.has(l.kind) and l.node.global_position.distance_to(n.position) < 16.0: home = l.node.global_position + Vector3(0, 0.6, 0); break
				var r := 1.0 if home != c.home else (7.0 if c.k == "bat" else 4.0)
				var q := home + Vector3(randf_range(-r, r), 0, randf_range(-r, r))
				c.goal = Vector3(q.x, (maxf(main.land.y(q.x, q.z), 0.0) + randf_range(0.5, 2.0) + (3.0 if c.k == "bat" else 0.0)) if home == c.home else home.y + randf_range(-0.3, 0.5), q.z)
				if c.k in ["butterfly", "bee"] and randf() < 0.45: # onto a flower
					var f: Array = main.nature.near(n.position, 6.0).filter(func(d): return d.gone < 0 and d.k in ["flowers", "sunflower", "lavender", "dandelion", "clover", "orchid", "trillium"])
					if f: var d: Dictionary = f.pick_random(); c.goal = d.p + Vector3(0, 0.45 if d.k != "sunflower" else 1.4 * d.s, 0); c.think = randf_range(3, 6)
				if far < sees + 1.0: c.goal = n.position + (n.position - p).normalized() * 3.0 + Vector3(0, 1.2, 0)
				if far > 22: c.home = c.home.lerp(p, 0.3); c.home.y = c.goal.y
			var way: Vector3 = c.goal - n.position
			var sat: bool = way.length() < 0.12
			n.position += way.limit_length({"dragonfly": 7.0, "bat": 6.0, "bee": 2.2}.get(c.k, 1.3)) * dt * (1.6 if c.k != "dragonfly" else 3.0) + (Vector3(sin(c.t * 3.1), sin(c.t * 7.0) * 1.3, cos(c.t * 2.7)) * 0.35 * dt if not sat else Vector3.ZERO)
			n.position.y = maxf(n.position.y, maxf(main.land.y(n.position.x, n.position.z), 0.0) + 0.12); face(c, way, dt)
			flap(c, sin(c.t * (55.0 if c.k in ["bee", "dragonfly"] else (18.0 if c.k == "bat" else 13.0))) * (0.5 if c.k in ["bee", "dragonfly"] else 1.0) + 0.2 if not sat or c.k == "bee" else 1.1 + sin(c.t * 1.6) * 0.3)
		"vulture":
			c.home = c.home.lerp(p, dt * 0.02); var a: float = c.t * 0.22; n.position = Vector3(c.home.x + cos(a) * 17.0, main.land.y(c.home.x, c.home.z) + 23.0 + sin(a * 3.0), c.home.z + sin(a) * 17.0); n.rotation = Vector3(0, -a + PI, 0.3); flap(c, 0.14 + 0.05 * sin(c.t))
		"songbird", "crow", "gull", "macaw", "duck": bird(c, dt, p, far, sees)
		"owl":
			if c.tree.gone >= 0 or c.tree.node == null or c.mode == "flee" or far < sees and main.player.velocity.length() > 2.0: c.mode = "flee"
			if c.mode == "flee":
				c.far += dt; n.position += (Vector3((n.position - p).x, 0, (n.position - p).z).normalized() * 5.5 + Vector3(0, 1.4, 0)) * dt; face(c, n.position - p, dt); flap(c, sin(c.t * 9.0) * 0.8)
				if c.far > 5.0: c.mode = "vanish"
			else: face(c, p - n.position, dt, 2.0); flap(c, 0.0); for l in c.limbs: l[0].rotation.z = 1.45 * (-1.0 if l[1].ends_with("-1") else 1.0) * -1.0
		"squirrel": squirrel(c, dt, p, far, sees)
		"frog":
			if c.up > 0: # in the air
				c.up -= dt; n.position += c.v * dt; c.v.y -= 9.0 * dt; var g: float = main.land.y(n.position.x, n.position.z)
				if n.position.y <= maxf(g, -0.1) and c.v.y < 0:
					c.up = 0.0
					if g < -0.15: main.magic.burst(Vector3(n.position.x, 0.08, n.position.z), Color(0.8, 0.95, 1), 5, 1.8, "drop", 0.12); Kit.sfx("plop", -10, 1.5, n.position, p); c.mode = "vanish"
					else: n.position.y = g
			elif c.think <= 0 or far < sees or c.mode == "flee":
				var d := Vector3(randf_range(-1, 1), 0, randf_range(-1, 1)).normalized()
				if far < sees or c.mode == "flee": # to the water, if there is any
					d = ((n.position - p) * Vector3(1, 0, 1)).normalized()
					for i in 8: var q := Vector3(cos(i * 0.785), 0, sin(i * 0.785)); if main.land.y(n.position.x + q.x * 2.4, n.position.z + q.z * 2.4) < -0.15: d = q; break
				c.mode = "idle"; var to := n.position + d * 1.1
				if free_at(to): c.v = d * 2.3 + Vector3(0, 2.7, 0); c.up = 2.0; n.rotation.y = atan2(-d.x, -d.z)
				c.think = randf_range(2, 7)
			c.m.scale = Vector3.ONE * 1.5 * Vector3(1, 1.0 + 0.05 * sin(c.t * 7.0), 1)
		"jumpbean":
			if c.up > 0:
				c.up -= dt; n.position += c.v * dt; c.v.y -= 9.0 * dt; n.rotation.x += dt * 9.0; var g: float = main.land.y(n.position.x, n.position.z)
				if n.position.y <= g and c.v.y < 0: n.position.y = g; c.up = 0.0; n.rotation.x = 0.0; if far < 7: Kit.sfx("clack", -20, 1.7, n.position, p)
			elif c.think <= 0: c.think = randf_range(0.25, 1.9); c.v = Vector3(randf_range(-0.7, 0.7), randf_range(1.0, 2.7), randf_range(-0.7, 0.7)); c.up = 2.0; n.rotation.y = randf() * TAU
			else: n.rotation.z = sin(c.t * 40.0) * 0.12 * float(c.think < 0.25)
		"tumbleweed":
			var w: Vector3 = Vector3(0.94, 0, 0.33) * (0.6 + 1.5 * main.living.gust); var q := ground(n.position + w * dt)
			if q.y < 0.4 or not free_at(q): c.mode = "vanish"
			else: c.up = absf(sin(c.t * 1.7)) * 0.35 * main.living.gust * 0.5; n.position = Vector3(q.x, q.y + 0.34 + c.up, q.z); c.m.position = Vector3.ZERO; c.m.rotation.x -= w.length() * dt * 2.6; n.rotation.y = atan2(-w.x, -w.z)
		"beetle", "snail", "scorpion":
			if c.think <= 0: c.think = randf_range(2, 7); c.goal = n.position + Vector3(randf_range(-2, 2), 0, randf_range(-2, 2)) * (0.3 if c.k == "snail" else 1.0)
			go(c, c.goal, {"snail": 0.02, "beetle": 0.13, "scorpion": 0.4}[c.k], dt); n.position.y = main.land.y(n.position.x, n.position.z); c.m.scale = Vector3.ONE * (1.6 if c.k != "scorpion" else 1.5) * Vector3(1, 1, 1.0 + (0.1 * sin(c.t * 2.0) if c.k == "snail" else 0.0))
			if c.k == "scorpion" and far < 0.75 and main.mode == "play" and c.up <= 0 and main.player.is_on_floor(): c.up = 3.0; main.damage(5); main.say("A scorpion. Watch your feet")
			c.up -= dt
		_: animal(c, dt, p, far, sees)
func bird(c: Dictionary, dt: float, p: Vector3, far: float, sees: float) -> void:
	var n: Node3D = c.n
	if c.mode == "idle" and c.k == "gull" and c.t < 9.5 and n.position.y > main.land.y(n.position.x, n.position.z) + 3.0: c.mode = "circle"
	if c.mode in ["idle", "land"] and far < sees: c.mode = "flee"; c.far = 0.0; Kit.sfx("flap", -12, 1.5 if c.k == "songbird" else 1.0, n.position, p); for o in all: if o.k == c.k and o.mode == "idle" and o.n.position.distance_to(n.position) < 7: o.mode = "flee"; o.far = -randf() * 0.3
	match c.mode:
		"flee":
			c.far += dt
			if c.far < 0: return
			var way := ((n.position - p) * Vector3(1, 0, 1)).normalized().rotated(Vector3.UP, sin(c.home.x) * 0.8)
			n.position += (way * (6.5 if c.k != "duck" else 5.0) + Vector3(0, 3.6 if c.far < 3.0 else 0.8, 0)) * dt; face(c, way, dt); flap(c, sin(c.t * (26.0 if c.k == "songbird" else 15.0)) * 0.95)
			if c.far > 7.0: c.mode = "vanish"
		"circle":
			var a: float = c.t * 0.45
			n.position = Vector3(c.home.x + cos(a) * 8.0, 7.5 + sin(a * 2.0) + maxf(main.land.y(c.home.x, c.home.z), 0), c.home.z + sin(a) * 8.0); n.rotation = Vector3(0, -a + PI, 0.25); flap(c, 0.15 + maxf(sin(c.t * 0.9) - 0.5, 0) * sin(c.t * 12.0))
		_:
			for l in c.limbs: l[0].rotation.z = 1.35 if l[1].ends_with("-1") else -1.35 # folded
			if c.k == "duck":
				if c.think <= 0: c.think = randf_range(3, 9); c.goal = n.position + Vector3(randf_range(-5, 5), 0, randf_range(-5, 5)); if main.land.y(c.goal.x, c.goal.z) > -0.6: c.goal = n.position
				go(c, c.goal, 0.6, dt); n.position.y = -0.06 + sin(c.t * 1.7) * 0.02; return
			if c.think <= 0: c.think = randf_range(0.8, 3.0); c.goal = n.position + Vector3(randf_range(-1.4, 1.4), 0, randf_range(-1.4, 1.4)); c.up = 0.35 if randf() < 0.6 else 0.0
			if not go(c, c.goal, 0.9, dt): c.m.position.y = absf(sin(c.t * 11.0)) * 0.05; c.m.rotation.x = 0.0
			else: c.m.position.y = 0.0; c.m.rotation.x = -0.75 * absf(sin(c.t * 5.0)) * float(c.up > 0) # pecking
func squirrel(c: Dictionary, dt: float, p: Vector3, far: float, sees: float) -> void:
	var n: Node3D = c.n
	var d: Dictionary = c.tree
	if d.gone >= 0 or d.node == null: c.mode = "vanish"; return
	if c.mode in ["idle"] and far < sees: c.mode = "flee"
	match c.mode:
		"flee": # to its tree
			var foot: Vector3 = d.p + ((n.position - d.p) * Vector3(1, 0, 1)).normalized() * (c.rad + 0.1)
			n.position = ground(n.position.move_toward(Vector3(foot.x, n.position.y, foot.z), dt * 5.0)); face(c, d.p - n.position, dt, 14.0); c.m.position.y = absf(sin(c.t * 14.0)) * 0.08
			if Vector2(n.position.x - foot.x, n.position.z - foot.z).length() < 0.1: c.mode = "climb"; c.up = 0.0; c.ang = atan2(n.position.z - d.p.z, n.position.x - d.p.x)
		"climb": # and up, always on the other side from you
			var away := atan2(d.p.z - p.z, d.p.x - p.x)
			c.ang = lerp_angle(c.ang, away, 1.0 - exp(-dt * 3.0)); c.up += dt * (3.2 if c.up < 2.6 or far < 9 else 0.0)
			n.position = Vector3(d.p.x + cos(c.ang) * (c.rad * 0.85 + 0.06), d.p.y + c.up, d.p.z + sin(c.ang) * (c.rad * 0.85 + 0.06)); n.rotation = Vector3(PI / 2, -c.ang + PI / 2, 0); c.m.position.y = 0.0
			if c.up > 5.0: c.mode = "vanish"
		"idle":
			if c.think <= 0: c.think = randf_range(1, 4); c.goal = c.home + Vector3(randf_range(-2.5, 2.5), 0, randf_range(-2.5, 2.5))
			if not go(c, c.goal, 2.0, dt): c.m.position.y = absf(sin(c.t * 12.0)) * 0.07
			else: c.m.position.y = 0.0
func animal(c: Dictionary, dt: float, p: Vector3, far: float, sees: float) -> void: # rabbit, deer, fox, lizard, tortoise, hedgehog, penguin
	var n: Node3D = c.n
	var shy: bool = c.k in ["tortoise", "hedgehog"]
	if c.mode == "idle" and far < sees: c.mode = "flee"; c.far = 0.0; c.goal = Vector3.INF
	if shy:
		var in_ := 1.0 if far < sees else 0.0
		c.up = lerpf(c.up, in_, 1.0 - exp(-dt * 6)); c.m.scale = Vector3(1.0 + 0.05 * c.up, 1.0 - 0.18 * c.up, 1.0 - 0.22 * c.up); c.mode = "idle"
		if in_ > 0: return
	if c.k == "penguin" and c.mode == "flee" and far > sees + 5: c.mode = "idle"
	if c.mode == "flee":
		var fast: float = {"rabbit": 7.6, "deer": 9.5, "fox": 7.5, "lizard": 5.5, "penguin": 2.6}[c.k]
		c.far += dt
		if c.goal == Vector3.INF or c.think <= 0:
			c.think = randf_range(0.4, 0.9) if c.k in ["rabbit", "lizard"] else 1.2
			c.goal = n.position + ((n.position - p) * Vector3(1, 0, 1)).normalized().rotated(Vector3.UP, randf_range(-0.7, 0.7)) * 8.0
			if c.k == "rabbit": # down a hole, if there is one the other way from you
				for d in main.nature.near(n.position, 18.0): if d.k == "burrow" and d.gone < 0 and d.p.distance_to(p) > n.position.distance_to(d.p): c.goal = d.p; c.think = 3.0; c.hole = true; break
		var stop := go(c, c.goal, fast, dt)
		c.m.position.y = absf(sin(c.t * (11.0 if c.k == "rabbit" else 8.0))) * {"rabbit": 0.22, "deer": 0.4, "fox": 0.1}.get(c.k, 0.0); c.m.rotation.x = sin(c.t * (22.0 if c.k == "rabbit" else 8.0)) * (0.16 if c.k in ["rabbit", "deer", "fox"] else 0.0); run_legs(c, 15.0, 0.8)
		if c.k == "penguin": c.m.rotation.x = lerpf(c.m.rotation.x, -1.45, 0.9); c.m.position.y = 0.17 # on its belly
		if stop and c.has("hole") and n.position.distance_to(c.goal) < 0.6: c.mode = "vanish"
		elif stop: c.goal = n.position + Vector3(randf_range(-6, 6), 0, randf_range(-6, 6)); c.think = 0.6
		if c.far > 6.0 and far > 20 and c.k != "penguin": c.mode = "vanish"
		return
	if c.think <= 0: c.think = randf_range(2, 7); c.goal = c.home + Vector3(randf_range(-6, 6), 0, randf_range(-6, 6)) if randf() < 0.65 else n.position
	var still := go(c, c.goal, {"rabbit": 1.6, "deer": 0.9, "fox": 1.3, "lizard": 1.4, "tortoise": 0.14, "hedgehog": 0.4, "penguin": 0.55}[c.k], dt)
	c.m.rotation.x = 0.0; c.m.position.y = 0.0
	if still: run_legs(c, 0.0, 0.0); c.m.rotation.x = -0.10 * maxf(sin(c.t * 0.9), 0.0) if c.k in ["deer", "rabbit", "fox"] else 0.0
	else:
		run_legs(c, 7.0, 0.45)
		if c.k == "rabbit": c.m.position.y = absf(sin(c.t * 6.0)) * 0.12
		if c.k == "penguin": c.m.rotation.z = sin(c.t * 7.0) * 0.16
	if c.k == "penguin": flap(c, 0.15 + 0.12 * sin(c.t * 7.0))

# ---------- the ones everybody has heard of ----------
func famous(dt: float, p: Vector3) -> void:
	var at: int = main.land.biome(p.x, p.z)
	# something long, in a lake, when the light is low
	if not ness.on:
		ness.t -= dt
		if ness.t <= 0:
			ness.t = 25.0
			if at == Biomes.LAKE and (main.clock > 0.66 or main.clock < 0.34 or main.living.look[3] > 0.4):
				for i in 24:
					var a := randf() * TAU; var r := randf_range(34, 58); var q := p + Vector3(cos(a) * r, 0, sin(a) * r)
					if main.land.y(q.x, q.z) < -4.0 and range(6).all(func(k): return main.land.y(q.x + cos(k) * 6.0, q.z + sin(k) * 6.0) < -2.2): surface(q, a); break
	else:
		ness.age += dt
		if nessie.position.distance_to(p) < 26.0 or ness.age > 26.0: ness.down = true
		ness.h = move_toward(ness.h, 0.0 if ness.get("down", false) else 1.0, dt * 0.35)
		nessie.position += nessie.basis.x * dt * 0.5; nessie.position.y = lerpf(-3.4, 0.0, smoothstep(0, 1, ness.h)) + sin(t * 0.8) * 0.08
		if ness.h <= 0 and ness.get("down", false): nessie.queue_free(); ness = {"on": false, "t": randf_range(240, 500)}
	# something tall, at night, standing where it was not before. It is there before the ground moves
	if not man.on:
		man.t -= dt
		if man.t <= 0:
			man.t = 20.0
			if main.is_night() and at in [Biomes.REDWOOD, Biomes.OVERGROWN, Biomes.MARSH, Biomes.HOME] and main.build.room_at(p) < 0 and not main.demon.alive and randf() < 0.3:
				var f: Vector3 = -main.player.global_basis.z
				var q := ground(p + f.rotated(Vector3.UP, randf_range(-0.5, 0.5)) * randf_range(27, 38))
				if q.y > 0.8 and free_at(q): stand(q)
	else:
		man.age += dt
		var to := p - moth.position
		if man.get("up", 0.0) <= 0:
			moth.rotation.y = lerp_angle(moth.rotation.y, atan2(-to.x, -to.z), 1.0 - exp(-dt * 2))
			if to.length() < 17.0 or man.age > 30.0 or not main.is_night(): man.up = 0.01; Kit.sfx("flap", 0, 0.5, moth.position, p); Kit.sfx("shriek", -13, 0.5, moth.position, p)
		else: man.up += dt; moth.position += Vector3(0, 2.0 + man.up * 6.0, 0) * dt; for i in 2: man.wings[i].rotation.z = (1 if i else -1) * (0.25 + sin(man.up * 7.0) * 0.75); man.wings[i].scale.x = 1.0
		if man.get("up", 0.0) > 4.5: moth.queue_free(); man = {"on": false, "t": randf_range(260, 600)}; if randf() < 0.35: main.living.quake()
func surface(q: Vector3, a: float) -> void:
	var g := Geo.new()
	var c := Color(0.25, 0.34, 0.31)
	g.tube("skin", [Vector3(2.0, -1.4, 0), Vector3(2.5, 0.4, 0), Vector3(2.75, 1.7, 0), Vector3(3.2, 2.35, 0)], [0.52, 0.34, 0.24, 0.2], 9, 2, c); g.ball("skin", Vector3(3.5, 2.4, 0), Vector3(0.48, 0.23, 0.24), 5, 8, 0, 1, 1, c * 1.1); g.ball("white*black", Vector3(3.62, 2.52, 0.19), Vector3.ONE * 0.05, 3, 5); g.ball("white*black", Vector3(3.62, 2.52, -0.19), Vector3.ONE * 0.05, 3, 5)
	for s in [-1.0, 1.0]: g.tube("skin", [Vector3(3.3, 2.56, s * 0.1), Vector3(3.24, 2.8, s * 0.13)], [0.035, 0.02], 4, 1, c)
	for i in 3: g.ball("skin", Vector3(0.4 - i * 1.7, -0.25 - 0.12 * i, 0), Vector3(0.85 - i * 0.1, 0.95 - i * 0.16, 0.5 - i * 0.06), 6, 10, 0, 1, 1, c * (1.0 - 0.05 * i))
	nessie = Kit.show_mesh(g.mesh(), self, Vector3(q.x, -3.4, q.z), 90.0); nessie.rotation.y = -a + PI / 2; ness = {"on": true, "age": 0.0, "h": 0.0, "t": 0.0}
	Kit.sfx("bubble", -6, 0.5, q, main.player.position)
func stand(q: Vector3) -> void:
	var g := Geo.new()
	var c := Color(0.17, 0.15, 0.18)
	g.tube("skin", [Vector3(0, 0.5, 0), Vector3(0, 1.2, 0), Vector3(0, 1.8, 0), Vector3(0, 2.2, 0)], [0.24, 0.34, 0.42, 0.24], 8, 2, c); g.ball("skin", Vector3(0, 2.32, -0.02), Vector3(0.27, 0.23, 0.24), 5, 8, 0.05, 3, 1, c * 1.1)
	for s in [-1.0, 1.0]: g.ball("white*glow", Vector3(s * 0.115, 2.36, -0.2), Vector3(0.075, 0.085, 0.05), 4, 8, 0, 1, 1, Color(1.0, 0.1, 0.05)); g.tube("skin", [Vector3(s * 0.13, 0.6, 0), Vector3(s * 0.15, 0.0, 0)], [0.1, 0.06], 5, 1, c); g.tube("skin", [Vector3(s * 0.08, 2.5, -0.05), Vector3(s * 0.2, 2.75, -0.1), Vector3(s * 0.34, 2.82, -0.12)], [0.02, 0.035, 0.008], 4, 1, c * 1.3)
	moth = Kit.show_mesh(g.mesh(), self, q, 80.0); man = {"on": true, "age": 0.0, "t": 0.0, "wings": []}
	for s in [-1.0, 1.0]:
		var w := Geo.new()
		w.quad("skin", Vector3(0, 0.3, 0), Vector3(s * 1.5, 0.65, 0.1), Vector3(s * 1.7, -0.5, 0.1), Vector3(0, -1.2, 0), Vector3(0, 0, -5), Vector2.ONE, c * 0.95); w.tri("skin", Vector3(s * 1.5, 0.65, 0.1), Vector3(s * 2.3, 0.1, 0.15), Vector3(s * 1.7, -0.5, 0.1), Vector2.ZERO, Vector2.RIGHT, Vector2.ONE, Vector3(0, 0, -5), c * 0.8); w.ball("skin", Vector3(s * 1.15, 0.05, 0.06), Vector3(0.17, 0.2, 0.02), 3, 8, 0, 1, 1, Color(0.42, 0.3, 0.26))
		var n := Kit.show_mesh(w.mesh(), moth, Vector3(s * 0.22, 1.75, 0.16), 80.0)
		n.scale.x = 0.3; man.wings.append(n)
func lamps() -> Array: return [[moth.global_position + Vector3(0, 2.3, 0) + moth.global_basis.z * -0.5, Color(0.6, 0.05, 0.03), 4.0]] if man.on and is_instance_valid(moth) else []
