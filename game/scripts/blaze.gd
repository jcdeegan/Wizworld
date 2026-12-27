class_name Blaze extends Node3D
# Trees that catch fire, how it spreads, and what is left. It never crosses to anything you built.
const MOST := 12
const DAMP := [Biomes.MARSH, Biomes.SNOWPINE, Biomes.ICELAKE, Biomes.POND, Biomes.LAKE] # it goes out sooner here, and does not spread
const COLD := ["mushroom", "glowcap", "icespike", "cactus", "bone", "pebble", "ribs"]
var main: Node
var all: Array[Dictionary] = []
var stumps: Array[Dictionary] = []
func can(d: Dictionary) -> bool:
	return d.gone < 0 and d.node != null and is_instance_valid(d.node) and Nature.big(d.k) and not d.k in Flora.STONY and not d.k in COLD and not d.get("busy", false) and not d.has("lit") and d.p.y > 0.2 and all.size() < MOST
func light(d: Dictionary, spread := 2) -> bool: # spread: how many more times it may jump
	if not can(d) or main.living.raining(): return false
	d.lit = true; main.net.fire(d)
	var f := {"d": d, "t": 0.0, "n": Node3D.new(), "spread": spread, "next": randf_range(3.5, 7.0), "hot": 0.0, "fl": []}
	add_child(f.n); f.n.position = d.p; all.append(f)
	var tall: float = clampf(d.node.get_child(d.node.get_child_count() - 1).get_aabb().size.y * d.s, 1.4, 9.0)
	var wide: float = maxf(Nature.tree(d.k)[3] if Nature.tree(d.k) else 0.38, 0.3) * d.s
	f.tall = tall; f.wide = wide
	var trunk := wide > 0.75 # a giant burns up its bark. A small tree burns all through its leaves
	for i in 9:
		var s := Kit.sprite("flame", randf_range(0.8, 1.5), 1.0)
		var h := i / 8.0
		var a := i * 2.4
		var out := wide * (1.12 - h * 0.22) + 0.1 if trunk else wide * (1.0 + h * 1.6)
		s.position = Vector3(cos(a) * out, 0.35 + h * tall * 0.85, sin(a) * out); s.scale = Vector3.ONE * 0.01; f.n.add_child(s); f.fl.append([s, h * 4.5, randf_range(0.8, 1.35) * (1.0 + 0.7 * sin(h * PI)) * (1.7 if trunk else 1.0)])
	Kit.sfx("ember", 0, 0.7, d.p, main.player.position); main.critters.spook(d.p, 14.0); main.herd.startle(d.p, 14.0)
	return true
func stop(f: Dictionary) -> void: f.d.erase("lit"); f.n.queue_free(); all.erase(f)
func _process(dt: float) -> void:
	if not main or main.stopped(): return
	for f in all.duplicate():
		var d: Dictionary = f.d
		if d.gone >= 0 or d.node == null or not is_instance_valid(d.node): stop(f); continue # felled, or left behind
		f.t += dt
		var wet: bool = main.living.raining()
		if wet: f.t = maxf(f.t, 14.0)
		var end := smoothstep(13.0, 17.0, f.t)
		for q in f.fl: q[0].scale = Vector3.ONE * maxf(smoothstep(q[1], q[1] + 1.8, f.t) * q[2] * (1.0 - end) * (1.0 + 0.12 * sin(f.t * 9.0 + q[1] * 5.0)), 0.001)
		if randf() < dt * 7: main.magic.burst(d.p + Vector3(randf_range(-0.7, 0.7), randf_range(0.5, f.tall), randf_range(-0.7, 0.7)), Color(1.0, 0.6, 0.2), 1, 1.8, "spark", 0.09)
		if randf() < dt * 2.5: main.magic.burst(d.p + Vector3(0, f.tall, 0), Color(0.24, 0.22, 0.24), 1, 1.4, "smoke", 0.9)
		if fmod(f.t, 0.8) < dt: Kit.sfx("crackle", -7, randf_range(0.8, 1.2), d.p, main.player.position)
		f.hot -= dt
		if f.hot <= 0 and f.t > 1.5 and end < 0.5:
			f.hot = 0.7
			var to: Vector3 = (main.player.position - d.p) * Vector3(1, 0, 1)
			if to.length() < 1.7 and absf(main.player.position.y - d.p.y) < 3.0 and main.mode == "play": main.damage(6.0)
			for b in main.arts.foes(d.p + Vector3(0, 0.8, 0), 1.6): b.hurt(5.0)
		f.next -= dt
		if f.next <= 0 and f.spread > 0 and not wet and end <= 0 and f.t > 3.0:
			f.next = randf_range(3.0, 6.0)
			if not main.land.biome(d.p.x, d.p.z) in DAMP:
				var near: Array = main.nature.near(d.p, 5.5 * main.living.gust).filter(func(q): return can(q) and main.nature.clear_of(q.p, 5.0))
				if near and randf() < 0.62: light(near.pick_random(), f.spread - 1)
		if f.t >= 17.0:
			stop(f)
			if not wet and not f.has("far"): char_(d, f.wide)
func char_(d: Dictionary, wide := 0.38) -> void: # a black stump, for a while, and something worth having
	main.nature.take(d, main.days)
	for i in 2: main.drop("charcoal", d.p + Vector3(randf_range(-0.7, 0.7), 0.7, randf_range(-0.7, 0.7)))
	var g := Geo.new()
	g.tube("bark", [Vector3(0, -0.4, 0), Vector3(0, 0.5, 0), Vector3(0.06, 1.0, 0)], [0.42, 0.3, 0.2], 6, 1, Color(0.2, 0.17, 0.18))
	for i in 4: var a := i * 1.6; g.tube("bark", [Vector3(cos(a) * 0.14, 0.9, sin(a) * 0.14), Vector3(cos(a) * 0.17, 1.2 + 0.2 * (i % 3), sin(a) * 0.17)], [0.08, 0.01], 3, 1, Color(0.16, 0.13, 0.14))
	var n := Kit.show_mesh(g.mesh(), self, d.p, 70.0); n.scale = Vector3(1, 0.6, 1) * clampf(wide / 0.4, 1.0, 5.0) + Vector3(0, 0.4, 0)
	stumps.append({"n": n, "t": 240.0, "p": d.p})
	main.magic.burst(d.p + Vector3(0, 1.2, 0), Color(0.3, 0.28, 0.3), 8, 1.6, "smoke", 0.8)
	while stumps.size() > 24: stumps[0].n.queue_free(); stumps.pop_front()
func lamps() -> Array: return all.map(func(f): return [f.d.p + Vector3(0, 1.0 + f.tall * 0.4, 0), Color(1.35, 0.6, 0.2) * (0.9 + 0.12 * sin(f.t * 13.0)) * minf(f.t * 0.4, 1.0), 13.0])
