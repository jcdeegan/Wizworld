class_name Herd extends Node3D
# Owns every beast: where they start, who comes to help, their sparks and goo, footprints, and saving your Goohawks.
var main: Node
var all: Array[Beast] = []
var shots: Array[Dictionary] = []
var prints: Array[MeshInstance3D] = []
var strode := 0.0
var foot := 1.0
var foot_mesh: ArrayMesh
var today := -1
var now := 0.0
var nests := {} # tile -> who was born there
var gone := {} # birthplace -> the day it died
var tick := 0.0
# Who lives where: kind, chance on each 40 m tile, how few, how many. JC chose the lands
const LIVES := {
	Biomes.HOME: [["eagle", 0.05, 1, 1], ["goblin", 0.05, 1, 1], ["teenster", 0.03, 1, 1]], Biomes.BEACH: [["crab", 0.45, 1, 3], ["teenster", 0.06, 1, 1]], Biomes.MARSH: [["eagle", 0.045, 1, 1], ["elk", 0.1, 1, 2], ["goblin", 0.07, 1, 2], ["lili", 0.12, 1, 1], ["sporetail", 0.07, 1, 1]], Biomes.JUNGLE: [["eagle", 0.035, 1, 1], ["lion", 0.09, 1, 1]], Biomes.FIELDS: [["eagle", 0.11, 1, 1], ["gnome", 0.2, 1, 2], ["teenster", 0.14, 1, 2]],
	Biomes.REDWOOD: [["eagle", 0.055, 1, 1], ["fairy", 0.55, 1, 3], ["troll", 0.11, 1, 1], ["goblin", 0.06, 1, 2], ["sporetail", 0.04, 1, 1]], Biomes.FUNGI: [["shroomie", 0.24, 1, 2], ["goblin", 0.06, 1, 2], ["sporetail", 0.12, 1, 1]], Biomes.BEAN: [["eagle", 0.05, 1, 1], ["porcubean", 0.32, 1, 2]], Biomes.SNOWPINE: [["eagle", 0.07, 1, 1], ["yeti", 0.15, 1, 1]], Biomes.ICELAKE: [["angler", 0.2, 1, 1]],
	Biomes.LAKE: [["eagle", 0.08, 1, 1], ["sunfish", 0.45, 4, 6], ["lili", 0.12, 1, 2]], Biomes.OVERGROWN: [["eagle", 0.06, 1, 1], ["wiztrap", 0.28, 1, 1], ["fairy", 0.06, 1, 1], ["goblin", 0.13, 1, 3], ["sporetail", 0.1, 1, 1]], Biomes.POND: [["eagle", 0.08, 1, 1], ["snake", 0.4, 1, 2], ["lili", 0.3, 1, 2], ["teenster", 0.07, 1, 1]],
	Biomes.DESERT: [["goblin", 0.05, 1, 2]], Biomes.OCEAN: [["fish", 0.5, 4, 7], ["shark", 0.09, 1, 1], ["squid", -1, 1, 1]], Biomes.TROPIC: [["tropic", 0.75, 4, 8], ["seahorse", 0.35, 1, 3], ["blobfish", -1, 1, 1]]} # -1: at most one in every 240 m
const FIERCE := ["lili", "sporetail", "lion", "yeti", "wiztrap", "shark", "squid", "angler", "troll", "snake"]

func add(k: String, v: int, at: Vector3) -> Beast:
	var b: Beast = Wild.new() if Wild.NAMES.has(k) else Beast.new()
	add_child(b); b.setup(main, k, v, at); b.lv = main.pals.wild_lv(k, at); b.hp = main.pals.top(b); all.append(b)
	return b
func ok(q: Vector3) -> bool: return main.land.y(q.x, q.z) > 1.0 and main.build.room_at(q) < 0 and not main.sites.holds(q, 1.0)
func on_land(x: float, z: float) -> Vector3: return Vector3(x, main.land.y(x, z), z)
func fits(k: String, q: Vector3) -> bool: # could it live exactly here?
	var y: float = main.land.y(q.x, q.z)
	if main.sites.holds(q, 2.0) or main.build.room_at(q) >= 0: return false
	if k in Wild.WET:
		if y > {"lili": -1.5, "snake": -0.9, "sunfish": -1.7, "tropic": -2.2, "seahorse": -2.0, "angler": -2.6}.get(k, -4.0): return false
		return k != "angler" or main.land.frozen(q.x, q.z)
	if y < {"elk": 0.1, "crab": 0.3}.get(k, 1.2) or k == "crab" and y > 3.0 or main.land.slope(q.x, q.z) < 0.75: return false
	return not main.nature.near(q, 3.4 if k == "wiztrap" else 1.6).any(func(d): return d.gone < 0 and Nature.big(d.k))
func nest(c: Vector2i) -> void: # who lives on this piece of land
	nests[c] = []
	var m := Land.tile_mid(c)
	var here := {}
	for o in [Vector2.ZERO, Vector2(-14, -14), Vector2(14, -14), Vector2(-14, 14), Vector2(14, 14)]: here[main.land.biome(m.x + o.x, m.y + o.y)] = true
	for l in here:
		for q in LIVES.get(l, []):
			var r := RandomNumberGenerator.new()
			r.seed = hash([main.land.bio.sd, c, q[0], l])
			var cell := Vector2i(floori(c.x / 6.0), floori(c.y / 6.0))
			if q[1] < 0:
				if hash([main.land.bio.sd, cell, q[0]]) % 36 != posmod(c.x, 6) * 6 + posmod(c.y, 6): continue
			elif r.randf() > q[1]: continue
			var n := r.randi_range(q[2], q[3])
			var v := r.randi() % 12
			var at := Vector3.INF
			for go in 14:
				var x := m.x + r.randf_range(-18, 18)
				var z := m.y + r.randf_range(-18, 18)
				if main.land.biome(x, z) == l and fits(q[0], on_land(x, z)): at = on_land(x, z); break
			if at == Vector3.INF: continue
			var wide := 0.0
			if q[0] in Beast.SCHOOL: # how wide a circle this water has room for
				for w in [9.0, 7.0, 5.0, 3.5, 2.0]:
					if range(8).all(func(i): return main.land.y(at.x + cos(i * 0.785) * (w + 1.2), at.z + sin(i * 0.785) * (w + 1.2)) < -1.6): wide = w; break
				if wide == 0.0: continue
			for i in n:
				var id := "%d,%d,%s,%d,%d" % [c.x, c.y, q[0], l, i]
				var p := at
				if i > 0 and not q[0] in Beast.SCHOOL:
					p = on_land(at.x + r.randf_range(-6, 6), at.z + r.randf_range(-6, 6))
					if not fits(q[0], p): continue
				if gone.has(id) and main.days <= gone[id] or all.any(func(b): return b is Wild and b.id == id): continue
				if q[0] in ["goblin", "eagle"] and main.days == 0 and Vector2(p.x, p.z).length() < (70 if q[0] == "goblin" else 45): continue # let them settle in first
				if q[0] in FIERCE and p.distance_to(main.player.position) < 24: continue # never right on top of you
				gone.erase(id)
				var b := add(q[0], v if q[0] in Beast.SCHOOL else v + i, p + Vector3(0, 1.5 if q[0] == "fairy" else 0.0, 0))
				if b is Wild:
					b.id = id
					if q[0] in Wild.WET: b.position.y = minf(p.y * 0.55, -0.9); b.home.y = b.position.y
					if q[0] in Beast.SCHOOL: b.ring = wide; b.off = Vector3((i % 3 - 1) * 0.85 + 0.3 * (i / 3 % 2), (i % 2) * 0.55 - 0.25, (i / 3) * 0.95 + 0.25 * (i % 2)); b.depth = 0.7
				nests[c].append(b)
func sacks() -> Dictionary: # for saving: what is hidden, and what is on their backs right now
	var out: Dictionary = main.stolen.duplicate()
	for b in all:
		if b is Wild and b.kind == "goblin" and b.alive and b.loot != "": out[b.loot] = out.get(b.loot, 0) + b.much
	return out
func let_go(b: Beast) -> void: # whatever a goblin still has goes to the others
	if b is Wild and b.kind == "goblin" and b.loot != "": main.stolen[b.loot] = main.stolen.get(b.loot, 0) + b.much; b.loot = ""
func mind_nests(all_now := false) -> void: # new land fills up, old land empties
	var p: Vector3 = main.player.position
	var me := Land.tile_of(p.x, p.z)
	for c in nests.keys():
		if Land.tile_mid(c).distance_to(Vector2(p.x, p.z)) < 190: continue
		if nests[c].any(func(b): return is_instance_valid(b) and not b.kept_() and b.position.distance_to(p) < 95): continue
		for b in nests[c]:
			if is_instance_valid(b) and not b.kept_() and not b.far and main.net.clear_of(b.position, 190): let_go(b); all.erase(b); b.queue_free()
		nests.erase(c)
	for b in all.duplicate(): # the dead are put away once you have moved on
		if b is Wild and not b.alive and not b.far and b.position.distance_to(p) > 95:
			for c in nests: nests[c].erase(b)
			let_go(b); all.erase(b); b.queue_free()
	for ring in 4:
		for j in range(-ring, ring + 1):
			for i in range(-ring, ring + 1):
				var c := me + Vector2i(i, j)
				if maxi(absi(i), absi(j)) != ring or nests.has(c) or not main.land.chunks.has(c) or not main.nature.grown.has(c) or not main.sites.ready_for(c): continue
				nest(c)
				if not all_now: return
func populate(sd: int, s := {}) -> void:
	gone = s.get("gone", {}).duplicate()
	for k in s.get("kept", []):
		var w: Wild = add(k.kind, k.v, k.home)
		w.position = k.p; w.id = k.id; w.called = k.name; w.tame = k.tame; w.trust = k.trust; w.stay = k.stay; w.chore = k.chore; w.sack = k.sack.duplicate(); w.kept = true; w.able = k.able; w.goal = k.p; w.owed = k.get("owed", 0.0); w.who = k.get("who", ""); w.stall = k.get("stall", Vector3.INF); w.carry_look()
	var r := RandomNumberGenerator.new()
	r.seed = sd + 2500
	today = main.days
	var pick := func(k: String, from: float, to: float, gap: float) -> Vector3: # next to something that grows, away from others
		for i in 80:
			var d: Dictionary = main.nature.all[r.randi() % main.nature.all.size()]
			var l := Vector2(d.p.x, d.p.z).length()
			if d.k == k and l > from and l < to and ok(d.p) and not all.any(func(b): return b.home.distance_to(d.p) < gap): return d.p
		for d in main.nature.all:
			if d.k == k and Vector2(d.p.x, d.p.z).length() > from and ok(d.p): return d.p
		return on_land(40, 40)
	for i in 11:
		var h: Vector3 = pick.call("glowcap" if i % 2 else "bush", 14.0, 60.0 if i < 4 else 150.0, 16.0 if i % 3 else 0.0)
		if i < 5: add("fairy", i, h + Vector3(0, 1.4, 0)) # most of them live among the redwoods
	for i in 4: # herds
		var h: Vector3 = pick.call("oak" if i % 2 else "mushroom", 28.0, 60.0 if i == 0 else 140.0, 30.0)
		for k in 3 + i % 2:
			var q := h + Vector3(r.randf_range(-4, 4), 0, r.randf_range(-4, 4))
			if ok(q): add("thig", k, on_land(q.x, q.z))
	add("bigfoot", 0, pick.call("pine", 60.0, 120.0, 20.0))
	if s.has("hawks"):
		for h in s.hawks:
			var b := add("goohawk", h.v, h.home)
			b.tame = h.tame; b.trust = h.trust; b.called = h.name; b.stay = h.stay; b.who = h.get("who", ""); b.stall = h.get("stall", Vector3.INF); b.position = h.p; b.perched = h.p
	else:
		for i in 8:
			var h: Vector3 = pick.call("blueapple", 12.0, 60.0 if i < 3 else 150.0, 14.0)
			var b := add("goohawk", (i + sd) % 4, h)
			b.position = b.spot(); b.perched = b.position
	var at := func(from: float, to: float) -> Vector3: # an open spot, this far from the crash
		for i in 60:
			var a := r.randf() * TAU; var l := r.randf_range(from, to); var q := on_land(cos(a) * l, sin(a) * l)
			if ok(q) and main.land.biome(q.x, q.z) == Biomes.HOME and main.land.slope(q.x, q.z) > 0.85 and not main.nature.near(q, 1.8).any(func(d): return d.gone < 0 and Nature.big(d.k)): return q
		return Vector3.INF
	for h in [at.call(19.0, 32.0), at.call(38.0, 62.0)]: # Thigs you can see from the crash, and more over the hill
		if h != Vector3.INF: for k in 3: var q := on_land(h.x + cos(k * 2.1) * 2.2, h.z + sin(k * 2.1) * 2.2); if ok(q): add("thig", k, q)
	for i in 3: var h: Vector3 = at.call(16.0, 42.0); if h != Vector3.INF: add("fairy", i + 1, h + Vector3(0, 1.4, 0))
	if main.days < 3 and not gone.has("first,teen") and not all.any(func(b): return b.kind == "teenster"): # one curious neighbour
		var h: Vector3 = at.call(44.0, 72.0)
		if h != Vector3.INF: var w: Wild = add("teenster", 0, h); w.id = "first,teen"
func pack() -> Dictionary:
	return {"hawks": all.filter(func(b): return b.kind == "goohawk" and b.uid == "").map(func(b): return {"v": b.v, "home": b.home, "tame": b.tame, "trust": b.trust, "name": b.called, "stay": b.stay, "who": b.who, "stall": b.stall, "p": b.position if not b.flying else b.floor_at(b.position)}), "gone": gone,
		"kept": all.filter(func(b): return b.kept_() and b.alive).map(func(b): return {"kind": b.kind, "v": b.v, "home": b.home, "p": b.position, "id": b.id, "name": b.called, "tame": b.tame, "trust": b.trust, "stay": b.stay, "chore": b.chore, "sack": b.sack.duplicate(), "able": b.able, "owed": b.owed, "who": b.who, "stall": b.stall})}

func startle(p: Vector3, r: float) -> void: # whatever they sat on broke, moved or shook
	for b in all:
		if b.kind == "goohawk" and b.alive and not b.far and not b.flying and b.position.distance_to(p + Vector3(0, clampf(b.position.y - p.y, 0, 3.5), 0)) < r: b.scatter()
func taken(q: Vector3, me: Beast, gap := 1.1) -> bool: # is another Goohawk there, or on its way there?
	return all.any(func(b): return b != me and b.kind == "goohawk" and b.alive and (b.goal if b.flying else b.position).distance_to(q) < gap)
func rally(who: Beast, far: float) -> void: # friends of whoever you hit
	for b in all:
		if b != who and b.alive and not b.far and b.kind == who.kind and b.position.distance_to(who.position) < far: b.mood = "angry"; b.mood_t = 10.0; b.think = 0.0
func shot(at: Vector3, to: Vector3, speed: float, tint: Color, tex: String, size: float, goo: bool) -> void:
	var n := Kit.sprite(tex, size, 1.0)
	n.material_override = Kit.mat(tex, {"bill": 1.0, "glow": 1.0, "tint": tint}); add_child(n); n.global_position = at
	shots.append({"n": n, "v": (to - at).normalized() * speed, "t": 2.2, "goo": goo, "tint": tint})
func zap(b: Beast, at: Vector3) -> void: # a fairy defending itself
	shot(b.position, at, 10.0, Color(Beast.FAY[b.v % 5][0]).lerp(Color.WHITE, 0.3), "spark", 0.3, false); Kit.sfx("zap", -2, 1.0, b.position, main.player.position)
func goo(b: Beast, at: Vector3, yours: bool) -> void: # a Shroomie, at whatever is after you. Or at you
	shot(b.mid() + Vector3(0, 0.1, 0), at, 15.0 if yours else 10.0, Color(0.72, 0.3, 1.0), "drop", 0.4, yours); shots[-1].acid = true; Kit.sfx("spew", -3, 1.6, b.position, main.player.position)
func spore(b: Beast, from: Vector3, at: Vector3) -> void: # out of the tail. The middle one hangs in the air afterwards
	for i in 3:
		var side := (at - from).cross(Vector3.UP).normalized() * (i - 1) * 1.3
		shot(from, at + side, 11.0 - absf(i - 1) * 1.5, Color(0.62, 0.22, 0.9) if i == 1 else Color(0.85, 0.15, 0.35), "smoke", 0.65 if i == 1 else 0.3, false)
		if i == 1: shots[-1].spore = true; shots[-1].t = maxf(from.distance_to(at), 2.0) / 11.0
	Kit.sfx("puff", 2, 0.8, b.position, main.player.position)
func gel(b: Beast, from: Vector3, at: Vector3) -> void: shot(from, at, 13.0, Color(0.7, 0.95, 1.1), "drop", 0.3, false); Kit.sfx("squirt", 1, 1.0, b.position, main.player.position)
func jaws(b: Beast) -> void: Kit.sfx("growl", 0, 0.5, b.position, main.player.position)
func spit(b: Beast) -> void: # your Goohawk, at the demon
	shot(b.mid(), main.demon.global_position, 17.0, Beast.GOO[b.v], "drop", 0.42, true); Kit.sfx("squelch", 0, 1.3, b.position, main.player.position)
func footprint(b: Beast, far: float) -> void:
	strode += far
	if strode < 1.25: return
	strode = 0; foot = -foot
	if not foot_mesh:
		var g := Geo.new()
		g.quad("white", Vector3(-0.15, 0, 0.3), Vector3(0.15, 0, 0.3), Vector3(0.19, 0, -0.2), Vector3(-0.19, 0, -0.2), Vector3(0, -9, 0), Vector2.ONE, Color(0.14, 0.1, 0.08))
		for k in 5: g.quad("white", Vector3(-0.19 + k * 0.08, 0, -0.23), Vector3(-0.13 + k * 0.08, 0, -0.23), Vector3(-0.13 + k * 0.08, 0, -0.34), Vector3(-0.19 + k * 0.08, 0, -0.34), Vector3(0, -9, 0), Vector2.ONE, Color(0.14, 0.1, 0.08))
		foot_mesh = g.mesh()
	var n: MeshInstance3D = prints.pop_front() if prints.size() >= 40 else Kit.show_mesh(foot_mesh, self, Vector3.ZERO, 40.0)
	prints.append(n)
	var q := b.position + Basis(Vector3.UP, b.rotation.y) * Vector3(foot * 0.24, 0, 0)
	var e := 0.4
	var up := Vector3(main.land.y(q.x - e, q.z) - main.land.y(q.x + e, q.z), e * 2, main.land.y(q.x, q.z - e) - main.land.y(q.x, q.z + e)).normalized()
	var f := (Basis(Vector3.UP, b.rotation.y) * Vector3.FORWARD).slide(up).normalized()
	n.transform = Transform3D(Basis(f.cross(up), up, -f), on_land(q.x, q.z) + up * 0.035)

func _process(dt: float) -> void:
	if not main or main.stopped(): return
	now += dt; tick -= dt
	if tick <= 0: tick = 0.2; mind_nests()
	if main.days != today: # nobody finds Bigfoot in the same place twice
		today = main.days
		for b in all:
			if b.kind == "bigfoot" and not b.far and b.position.distance_to(main.player.position) > 60:
				for i in 60:
					var d: Dictionary = main.nature.all[randi() % main.nature.all.size()]
					var far: float = d.p.distance_to(main.player.position)
					if d.k == "pine" and far > 55 and far < 110 and ok(d.p): b.home = d.p; b.position = d.p; b.goal = d.p; b.hp = main.pals.top(b); break
	for s in shots.duplicate():
		s.t -= dt
		var from: Vector3 = s.n.global_position
		var to: Vector3 = from + s.v * dt
		var done: bool = s.t <= 0
		var eye: Vector3 = main.player.position + Vector3(0, 1.0, 0)
		if s.goo:
			if main.demon.alive and main.demon.global_position.distance_to(to) < 1.4: main.demon.hurt(7); main.demon.slow = 4.0; done = true
			if s.has("acid") and not done:
				for f in main.foes():
					if f is Beast and f.mid().distance_to(to) < f.SIZE[f.kind] + 0.35:
						f.hurt(9); done = true
						if f is Wild: f.slow = 3.0
						break
		elif Vector2(to.x - eye.x, to.z - eye.z).length() < 0.5 and absf(to.y - eye.y) < 1.0: main.damage(7 if s.has("acid") else 5); done = true
		if not done and main.ray(from, to, 1 | 2 | 4): done = true
		s.n.global_position = to
		if randf() < dt * 30: main.magic.burst(from, s.tint, 1, 0.4, "drop" if s.goo else "spark", 0.12)
		if done and s.has("spore"): main.arts.spores(from + Vector3(0, 0.3, 0), -1); Kit.sfx("puff", 0, 1.0, to, main.player.position)
		if done: main.magic.burst(to, s.tint, 9, 2.5, "drop" if s.goo else "spark"); s.n.queue_free(); shots.erase(s)
