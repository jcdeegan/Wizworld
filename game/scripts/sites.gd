class_name Sites extends Node3D
# Where the old structures stand, and everything you can do with them. The models are in relics.gd.
# A plan is worked out from the world's number, never saved. What you did there is in state, which is.
const NONE := Vector2i(-99999, -99999)
const SHORE := Vector2i(99999, 0) # one spare rowboat for the first worlds, whose island has no way off
const BOATS := ["rowboat", "sailboat", "trawler", "galleon"]
const LOW := {"rowboat": 0.35, "sailboat": 0.6, "trawler": 0.9, "galleon": 1.8, "boathouse": 0.45} # how deep each sits
const NEAR := 132.0
const FAR := 168.0
var main: Node
var land: Land
var plans := {} # cell -> plan, or {} if nothing stands there
var jobs := {} # cell -> [task, box]
var works := {} # cell -> [task, box]
var up := {} # cell -> what is standing now
var state := {} # cell -> trunk contents, taken bits, where a boat is
var riding := NONE
var steer := Vector2.ZERO
var speed := 0.0
var look_t := 0.0
var wait_t := 0.0
var worst := 0

func _exit_tree() -> void:
	for l in [jobs, works]:
		for c in l: WorkerThreadPool.wait_for_task_completion(l[c][0])
		l.clear()

# ---------- plans ----------
static func plan(c: Vector2i, sd: int, me: Array, near: Array, bio: Biomes) -> Dictionary: # safe on another thread
	if me[1] == Biomes.HELL: return {} if c != bio.hell else {"cell": c, "kind": "tyranny", "p": Vector3(bio.pit.x, 0, bio.pit.y), "yaw": bio.pit_yaw, "seed": hash([sd, c, 41]), "half": Vector2(35, 52), "on": "land"}
	if not Relics.WHERE.has(me[1]): return {}
	var r := RandomNumberGenerator.new()
	r.seed = hash([sd, c, 40])
	var kinds: Array = Relics.WHERE[me[1]]
	var kind: String = kinds[r.randi() % kinds.size()]
	var k: Array = Relics.KINDS[kind]
	if r.randf() > k[1]: return {}
	var best: float = k[4]
	var out := {}
	for t in 26:
		var p: Vector2 = me[0] + Vector2.from_angle(r.randf() * TAU) * 55.0 * sqrt(r.randf())
		var yaw := r.randf() * TAU
		var lo := 1e9
		var hi := -1e9
		for i in 25:
			var j := (i * 7 + 12) % 25 # the middle first, then all over, so bad spots fail early
			var q := p + Vector2((j % 5 - 2) * 0.5 * k[2], (j / 5 - 2) * 0.5 * k[3]).rotated(-yaw)
			var s := bio.sample(q.x, q.y, near)
			lo = minf(lo, s[0]); hi = maxf(hi, s[0])
			if s[3] != me[1] or lo < k[5] or hi > k[6] or hi - lo >= best or k[7] == "ice" and s[2].g < 0.6: lo = -1e9; break
		if lo < -1e8: continue
		best = hi - lo; out = {"cell": c, "kind": kind, "p": Vector3(p.x, 0, p.y), "yaw": yaw, "seed": hash([sd, c, 41]), "half": Vector2(k[2], k[3]), "on": k[7]}
	return out
func start_plan(c: Vector2i) -> void:
	if plans.has(c) or jobs.has(c): return
	var bio := land.bio
	var me: Array = bio.cell(c)
	var more := Oldtown.wants(bio, c) if absi(c.x) < Oldtown.STEP / 2 else ""
	if not Relics.WHERE.has(me[1]) and more == "": plans[c] = {}; return
	var near := bio.around(me[0].x, me[0].y)
	var box := [{}, {}]
	var sd := bio.sd
	jobs[c] = [WorkerThreadPool.add_task(func() -> void: 
		box[0] = Sites.plan(c, sd, me, near, bio)
		if more != "": box[1] = Oldtown.plan(c, more, sd, me, near, bio, box[0])), box]
func got_plan(c: Vector2i) -> void:
	WorkerThreadPool.wait_for_task_completion(jobs[c][0]); plans[c] = jobs[c][1][0]; var more: Dictionary = jobs[c][1][1]; jobs.erase(c)
	if plans[c]: clear_grass(plans[c])
	for k in more: plans[k] = more[k]; clear_grass(more[k])
func clear_grass(q: Dictionary) -> void: # only tiles that already had their grass
	var r: float = q.half.length() + 26.0
	for t in main.nature.tufts.keys():
		if Land.tile_mid(t).distance_to(Vector2(q.p.x, q.p.z)) < r + 4: main.nature.grass(t)
func cells_by(x: float, z: float, r: float) -> Array:
	var out := []
	for i in range(floori((x - r) / Biomes.CELL), floori((x + r) / Biomes.CELL) + 1):
		for j in range(floori((z - r) / Biomes.CELL), floori((z + r) / Biomes.CELL) + 1): out.append(Vector2i(i, j))
	return out
func ready_for(tile: Vector2i, now := false) -> bool: # plants wait until we know what stands here
	var m := Land.tile_mid(tile)
	var yes := true
	for c in cells_by(m.x, m.y, 36.0):
		if plans.has(c): continue
		start_plan(c)
		if now and jobs.has(c): got_plan(c)
		yes = yes and plans.has(c)
	return yes
func open_shore() -> void: # the first worlds: an oar's length off the nearest beach
	if land.bio.open: return
	for t in 40:
		var a := (hash([land.bio.sd, 9]) % 100) * 0.0628 + t * 2.4
		for r in range(110, 176, 2):
			var p := Vector2.from_angle(a) * r
			if land.y(p.x, p.y) > -2.2: continue
			if r == 110: break # that is a lake, not the sea
			plans[SHORE] = {"cell": SHORE, "kind": "rowboat", "p": Vector3(p.x, 0, p.y), "yaw": PI / 2 - a, "seed": 7, "half": Vector2(2, 3), "on": "water"}; return

static func local(q: Dictionary, x: float, z: float) -> Vector2: return Vector2(x - q.p.x, z - q.p.z).rotated(q.yaw)
static func covers(q: Dictionary, x: float, z: float, grow: float) -> bool:
	var v := local(q, x, z)
	return absf(v.x) < q.half.x + grow and v.y > -q.half.y - grow and v.y < q.half.y + grow + (5.0 if q.on == "land" else 0.0)
func over_tile(tile: Vector2i) -> Array: # plans that touch it
	var m := Land.tile_mid(tile)
	return plans.values().filter(func(q): return q and not q.kind in BOATS and not state.get(q.cell, {}).has("skip") and Vector2(q.p.x, q.p.z).distance_to(m) < q.half.length() + 36.0)
func holds(p: Vector3, grow: float) -> bool: # ground that Moldland may not touch
	return plans.values().any(func(q): return q and q.on in ["land", "deep"] and not state.get(q.cell, {}).has("skip") and Sites.covers(q, p.x, p.z, grow))
func inside(p: Vector3, grow := 0.6) -> bool: # beasts keep out
	for c in up:
		if not up[c].afloat and covers(up[c].q, p.x, p.z, grow): return true
	return false

# ---------- putting them up ----------
func built_on(q: Dictionary) -> bool: # you were here first
	var b: Build = main.build
	return b.things.any(func(t): return Sites.covers(q, t.p.x, t.p.z, 1.0)) or b.pieces.any(func(w): return Array(w.a).any(func(p): return Sites.covers(q, p.x, p.z, 1.0)))
func where(c: Vector2i) -> Vector3: return state[c].at[0] if state.has(c) and state[c].has("at") else plans[c].p
func start_works(c: Vector2i) -> void:
	if works.has(c) or up.has(c): return
	var q: Dictionary = plans[c]
	if not state.has(c) or state[c].keys() == ["seen_town"]:
		if not state.has(c): state[c] = {}
		if not q.kind in BOATS and built_on(q): state[c].skip = true
	if state[c].has("skip"): return
	var r: float = maxf(q.half.length() + 10.0, q.get("reach", 0.0))
	var known := {}
	var a := Land.tile_of(q.p.x - r, q.p.z - r)
	var b := Land.tile_of(q.p.x + r, q.p.z + r)
	for i in range(a.x, b.x + 1):
		for j in range(a.y, b.y + 1):
			var t := Vector2i(i, j)
			if land.tiles.has(t): known[t] = land.tiles[t].h.duplicate()
			elif land.mods.has(t): known[t] = land.mods[t].duplicate()
	var home := land.h.duplicate() if q.p.length() < 300 else PackedFloat32Array()
	var bio := land.bio
	var near := bio.around(q.p.x, q.p.z)
	var box := [null, {}, 0.0]
	works[c] = [WorkerThreadPool.add_task(func() -> void: Sites.make(q, known, home, bio, near, box)), box]
static func make(q: Dictionary, known: Dictionary, home: PackedFloat32Array, bio: Biomes, near: Array, box: Array) -> void: # on another thread
	var seen_ := {}
	var at := func(i: int, j: int) -> float:
		if home.size() > 0 and Land.inside(i, j): return home[j * Land.N + i]
		var k := Vector2i(i, j)
		if seen_.has(k): return seen_[k]
		var c := Land.chunk(i, j)
		var t = known.get(c)
		var y := 0.0
		if t is PackedFloat32Array: y = t[Land.spot(i, j, c)]
		elif t is Dictionary and t.has(k): y = t[k]
		else: y = bio.sample(i * Land.STEP - Land.HALF, j * Land.STEP - Land.HALF, near)[0]
		seen_[k] = y
		return y
	var high := func(x: float, z: float) -> float: # the same two triangles a square as the real land
		var u := (x + Land.HALF) / Land.STEP; var v := (z + Land.HALF) / Land.STEP
		var i := floori(u); var j := floori(v)
		var f := u - i; var g := v - j
		var a: float = at.call(i, j); var d: float = at.call(i + 1, j + 1)
		if f > g:
			var b: float = at.call(i + 1, j)
			return a + (b - a) * f + (d - b) * g
		var c: float = at.call(i, j + 1)
		return a + (c - a) * g + (d - c) * f
	var out := func(x: float, z: float) -> Vector2: return Vector2(q.p.x, q.p.z) + Vector2(x, z).rotated(-q.yaw)
	var base := 0.0
	if q.on == "ice": base = 0.1
	elif q.on != "water":
		base = -1e9
		var n := Vector2i(ceili(q.half.x), ceili(q.half.y))
		if q.kind == "tyranny": base = Biomes.FLOOR + 0.12; n = Vector2i(-1, -1) # level, whatever you dug
		for i in range(-n.x, n.x + 1):
			for j in range(-n.y, n.y + 1):
				var p: Vector2 = out.call(i, j)
				base = maxf(base, high.call(p.x, p.y) + 0.12)
		if q.on == "land": base = maxf(base, 0.5)
	var ground := func(x: float, z: float) -> float:
		var p: Vector2 = out.call(x, z)
		return high.call(p.x, p.y) - base
	var w := Relics.raise(q.kind, q.seed, ground, q)
	box[1] = w.g.arrays(); Geo.sort_flat(box[1]); box[2] = base; box[0] = w
func finish_works(c: Vector2i) -> void:
	WorkerThreadPool.wait_for_task_completion(works[c][0])
	var box: Array = works[c][1]
	works.erase(c)
	var q: Dictionary = plans[c]
	var w: Works = box[0]
	var afloat: bool = q.on == "water"
	var n: PhysicsBody3D = AnimatableBody3D.new() if afloat else StaticBody3D.new()
	n.collision_layer = 4; n.collision_mask = 0; n.set_meta("site", c)
	if w.g.skin.size() < 40000:
		var cs := CollisionShape3D.new()
		cs.shape = ConcavePolygonShape3D.new(); cs.shape.backface_collision = true; cs.shape.set_faces(w.g.skin); n.add_child(cs)
		Kit.show_mesh(Geo.finish(box[1]), n)
	else: # a whole castle: a piece a frame, so that nobody notices it being put up
		for i in range(0, w.g.skin.size(), 9000): bit_by_bit.append([n, func() -> void:
			var sb := StaticBody3D.new(); sb.collision_layer = 4; sb.collision_mask = 0; sb.set_meta("site", c)
			var cs := CollisionShape3D.new(); cs.shape = ConcavePolygonShape3D.new(); cs.shape.backface_collision = true; cs.shape.set_faces(w.g.skin.slice(i, mini(i + 9000, w.g.skin.size()))); sb.add_child(cs); n.add_child(sb)])
		for k in box[1]: bit_by_bit.append([n, func() -> void: Kit.show_mesh(Geo.finish({k: box[1][k]}), n)])
	var u := {"cell": c, "q": q, "w": w, "node": n, "afloat": afloat, "boat": not w.boat.is_empty(), "base": box[2], "lids": {}, "bits": {}, "gates": [], "oars": [], "xf": Transform3D(), "r": q.half.length()}
	u.xf = Transform3D(Basis(Vector3.UP, q.yaw), Vector3(q.p.x, box[2], q.p.z))
	up[c] = u
	if afloat: u.xf = float_at(u)
	n.transform = u.xf
	add_child(n)
	for f in w.furn: Kit.show_mesh(main.build.model(f[0]), n, f[1]).rotation.y = f[2]
	for o in w.oars:
		var m := Kit.show_mesh(o[2].mesh(), n, o[0])
		u.oars.append([m, o[1]])
	for i in w.trunks.size():
		var t: Array = w.trunks[i]
		var b := StaticBody3D.new()
		b.collision_layer = 4; b.collision_mask = 0; b.set_meta("chest", [c, i]); b.set_meta("site", c)
		var bs := CollisionShape3D.new()
		bs.shape = BoxShape3D.new(); bs.shape.size = Build.SOLID.trunk; bs.position.y = Build.SOLID.trunk.y / 2; b.add_child(bs)
		b.position = t[0]; b.rotation.y = t[1]; n.add_child(b); u.lids[i] = main.build.dress_trunk(b)
	for i in w.bits.size():
		if state[c].get("bits", {}).has(i): continue
		var b := Node3D.new()
		b.position = w.bits[i][1]; n.add_child(b); u.bits[i] = b
		var k: String = w.bits[i][0]
		if Kit.ITEMS[k][1] == "part":
			for x in Staffs.part(k): Kit.show_mesh(x, b, Vector3(0, 0.1, 0), 60.0).scale = Vector3.ONE * 2.0
		else:
			var s := Kit.sprite("i_" + k, 0.34); s.position.y = 0.16; b.add_child(s)
	for i in w.gates.size():
		var o: Array = w.gates[i]
		var b := StaticBody3D.new()
		b.collision_layer = 4; b.collision_mask = 0; b.position = o[0]; b.rotation.y = o[1]; b.set_meta("gate", [c, i]); b.set_meta("site", c)
		var bs := CollisionShape3D.new()
		bs.shape = BoxShape3D.new(); bs.shape.size = Vector3(o[2], o[3], 0.12); bs.position = Vector3(o[2] / 2, o[3] / 2, 0); b.add_child(bs)
		var g := Geo.new()
		g.quad(o[4], Vector3(0, 0, 0.05), Vector3(o[2], 0, 0.05), Vector3(o[2], o[3], 0.05), Vector3(0, o[3], 0.05), Vector3(0, 0, -1)); g.quad(o[4], Vector3(o[2], 0, -0.05), Vector3(0, 0, -0.05), Vector3(0, o[3], -0.05), Vector3(o[2], o[3], -0.05), Vector3(0, 0, 1))
		g.box("bark" if o[4] != "iron" else "iron", Vector3(o[2] - 0.03, o[3] / 2, 0), Vector3(0.06, o[3], 0.11)); g.box("bark" if o[4] != "iron" else "iron", Vector3(0.03, o[3] / 2, 0), Vector3(0.06, o[3], 0.11))
		g.ball("iron", Vector3(o[2] - 0.16, 1.0, 0.09), Vector3.ONE * 0.045, 3, 5, 0, 1, 1, Color(2.4, 2.0, 1.2)); g.ball("iron", Vector3(o[2] - 0.16, 1.0, -0.09), Vector3.ONE * 0.045, 3, 5, 0, 1, 1, Color(2.4, 2.0, 1.2))
		Kit.show_mesh(g.mesh(), b); n.add_child(b); u.gates.append({"n": b, "open": false, "w": o[2]})
		var seal := StaticBody3D.new() # an open door still counts as a wall
		seal.collision_layer = 8; seal.collision_mask = 0; seal.position = o[0]; seal.rotation.y = o[1]
		var ss := CollisionShape3D.new()
		ss.shape = bs.shape; ss.position = bs.position; seal.add_child(ss); n.add_child(seal)
	u.spins = []
	for o in w.spins: var m := Kit.show_mesh(o[2].mesh(), n, o[0], 160.0); m.rotation.z = q.seed % 7; u.spins.append([m, o[1]])
	for f in w.fires: var s := Kit.sprite("flame", f[1], 1.0); s.position = f[0]; s.visibility_range_end = 90.0; n.add_child(s)
	for o in w.pools:
		var sm := ShaderMaterial.new(); sm.shader = Ossify.POOL; sm.set_shader_parameter("hot", 1.0)
		var pm := PlaneMesh.new(); pm.size = Vector2.ONE * o[1] * 2.0; pm.subdivide_width = 3; pm.subdivide_depth = 3; Kit.show_mesh(pm, n, o[0], 90.0).material_override = sm
	for s in w.statues: # somebody carved you, a very long time ago
		var who := Wizard.new()
		n.add_child(who); who.position = s[0]; who.rotation.y = s[1]; who.scale = Vector3.ONE * s[2]
		who.runes = main.hobby.sash; who.wear(main.look, ImageTexture.create_from_image(main.robe))
		var st := Staffs.build(main.look.staff)
		who.add_child(st); st.position = Vector3(0.42, 0.85, -0.18)
		var stone := Kit.mat("rock", {"tint": Color(1.0, 1.02, 0.94)})
		for m in who.find_children("*", "MeshInstance3D", true, false): m.material_override = stone
func take_away(c: Vector2i) -> void:
	up[c].node.queue_free(); up.erase(c)
func arrive(p: Vector3) -> void: # after a jump: everything close must already be standing
	riding = NONE; speed = 0.0
	for c in cells_by(p.x, p.z, 70.0):
		start_plan(c)
		if jobs.has(c): got_plan(c)
	for c in plans:
		if not plans[c] or where(c).distance_to(p) > 40.0 + plans[c].half.length(): continue
		var fresh := not state.has(c)
		start_works(c)
		if works.has(c): finish_works(c)
		if fresh and up.has(c) and not up[c].afloat and main.player and covers(up[c].q, p.x, p.z, 0.5): # it was not here when you last stood on this spot
			var o: Vector3 = up[c].xf * Vector3(0, 0, up[c].q.half.y + 7.0)
			main.player.position = Vector3(o.x, maxf(land.y(o.x, o.z), -0.9) + 0.2, o.z)
	while bit_by_bit: one_bit()

var bit_by_bit := [] # [whose, what to do]
func one_bit() -> void:
	var q: Array = bit_by_bit.pop_front()
	if is_instance_valid(q[0]): q[1].call()
func step(p: Vector3) -> void:
	var t0 := Time.get_ticks_usec()
	if bit_by_bit: one_bit()
	for u in up.values(): for s in u.get("spins", []): s[0].rotation.z += get_process_delta_time() * s[1] * clampf(main.living.gust - 0.35, 0.05, 1.6)
	for c in jobs.keys():
		if WorkerThreadPool.is_task_completed(jobs[c][0]): got_plan(c); break
	for c in works.keys():
		if WorkerThreadPool.is_task_completed(works[c][0]): finish_works(c); break # one a frame
	wait_t -= get_process_delta_time()
	if wait_t <= 0:
		wait_t = 0.3
		for c in plans:
			if not plans[c]: continue
			var d: float = Vector2(where(c).x - p.x, where(c).z - p.z).length() - plans[c].half.length()
			if d < NEAR and works.is_empty(): start_works(c)
			elif d > FAR and up.has(c) and c != riding: take_away(c)
			if d < 5.0 and up.has(c) and main.mode == "play" and not state[c].has("found"):
				state[c].found = true
				if plans[c].has("town"): # one town, however many houses
					var sq: Vector2i = plans[c].town + Vector2i(Oldtown.STEP, 0)
					if state.get(sq, {}).get("seen_town", false): continue
					if not state.has(sq): state[sq] = {}
					state[sq].seen_town = true; main.fanfare("s_star", "gold", Relics.KINDS.square[0], "Whoever left this is long gone"); continue
				main.fanfare("s_star", "gold", Relics.KINDS[plans[c].kind][0], "Whoever left this is long gone" if plans[c].kind != "tyranny" else "Somebody is home")
	worst = maxi(worst, Time.get_ticks_usec() - t0)

# ---------- afloat ----------
func beat() -> float: return (main.days + main.clock) * main.DAY # stops when the game does, and is the same after loading
func float_at(u: Dictionary) -> Transform3D:
	var t := beat()
	var q: Dictionary = u.q
	var p: Vector3 = where(u.cell)
	var yaw: float = state[u.cell].at[1] if state[u.cell].has("at") else q.yaw
	if q.kind == "boathouse": # goes slowly round and round, and nobody minds
		p += Vector3(sin(t * 0.021 + q.seed % 7), 0, cos(t * 0.016)) * 3.4; yaw += sin(t * 0.012) * 0.5
	var heavy: float = {"rowboat": 1.0, "sailboat": 0.8, "trawler": 0.45, "galleon": 0.3, "boathouse": 0.3}[q.kind]
	p.y = maxf(sin(t * 1.1 + q.seed % 9) * 0.06 * heavy, land.y(p.x, p.z) + LOW[q.kind])
	return Transform3D(Basis(Vector3.UP, yaw) * Basis.from_euler(Vector3(sin(t * 0.9 + 1.0), 0, sin(t * 0.7)) * 0.035 * heavy), p)
func shallow(u: Dictionary, p: Vector3, yaw: float) -> float: # how far any part of it would dig into something. 0 is clear
	var worst_ := 0.0
	var b := Basis(Vector3.UP, yaw)
	for o in [Vector2(0, -1), Vector2(0, 1), Vector2(-1, 0), Vector2(1, 0), Vector2(-0.6, -0.6), Vector2(0.6, -0.6)]:
		var q: Vector3 = p + b * Vector3(o.x * u.q.half.x * 0.6, 0, o.y * u.q.half.y * 0.95)
		worst_ = maxf(worst_, land.y(q.x, q.z) + LOW[u.q.kind] + 0.25)
		if land.frozen(q.x, q.z): worst_ = maxf(worst_, 1.0)
	return worst_
func burns(p: Vector3) -> bool: # in one of the troughs
	for u in up.values():
		if u.w.pools.is_empty(): continue
		var v: Vector3 = u.xf.affine_inverse() * p
		for o in u.w.pools: if absf(v.x - o[0].x) < o[1] and absf(v.z - o[0].z) < o[1] and absf(v.y - o[0].y) < 0.5: return true
	return false
func bumps(u: Dictionary, way: Vector3) -> bool: # another boat, a tower, your own wall
	var s := get_world_3d().direct_space_state
	for x in [-0.8, 0.0, 0.8]:
		var a: Vector3 = u.xf * Vector3(x * u.q.half.x * 0.5, 0.45, 0)
		var e := PhysicsRayQueryParameters3D.create(a, a + way * (u.q.half.y * 0.8 + 0.6), 2 | 4, [u.node.get_rid()])
		var h := s.intersect_ray(e)
		if h and (not h.collider.has_meta("site") or h.collider.get_meta("site") != u.cell) and not (h.collider.has_meta("thing") and h.collider.get_meta("thing").get("on") is Array and h.collider.get_meta("thing").on[0] == u.cell): return true
	return false
func _physics_process(dt: float) -> void:
	if not main or not main.player or main.stopped(): return
	if riding != NONE and not up.has(riding): riding = NONE
	for c in up:
		var u: Dictionary = up[c]
		if not u.afloat: continue
		if u.boat:
			if not state[c].has("at"): state[c].at = [u.q.p, u.q.yaw]
			var at: Array = state[c].at
			var want := 0.0
			if c == riding: want = -steer.y * u.w.boat.speed * (1.8 if main.feel("wind") else 1.0) * (1.0 if steer.y < 0 else 0.35)
			var v: float = lerpf(u.get("v", 0.0), want, 1.0 - exp(-dt * 0.8))
			if c != riding and absf(v) < 0.05: v = 0.0
			var fwd := Basis(Vector3.UP, at[1]) * Vector3.FORWARD
			if absf(v) > 0.02:
				var next: Vector3 = at[0] + fwd * v * dt
				if shallow(u, next, at[1]) > maxf(shallow(u, at[0], at[1]) - 0.0001, 0.0) or bumps(u, fwd * signf(v)): # going back to deeper water is always allowed
					if absf(v) > 2.0: Kit.sfx("whack", -4, 0.6)
					v = 0.0
				else: at[0] = next
			if c == riding and absf(steer.x) > 0.05:
				var by: float = -steer.x * u.w.boat.turn * dt * clampf(0.35 + absf(v) / u.w.boat.speed, 0.35, 1.0)
				if shallow(u, at[0], at[1] + by) <= shallow(u, at[0], at[1]): at[1] = wrapf(at[1] + by, -PI, PI); main.player.yaw += by
			u.v = v
			for o in u.oars: # out, back, lift, forward
				var ph := beat() * 3.2
				var row := clampf(absf(v) / 2.0, 0, 1) if c == riding else 0.0
				o[0].rotation = Vector3(0, sin(ph) * 0.5 * row, -o[1] * (cos(ph) * 0.16 * row - 0.1 * (1.0 - row)))
			if c == riding and absf(v) > 1.5 and randf() < dt * 8: main.magic.burst(at[0] - fwd * signf(v) * u.q.half.y * 0.6 + Vector3(randf_range(-0.6, 0.6), 0.1, 0), Color(0.75, 0.9, 1), 1, 1.0, "drop", 0.16)
		u.xf = float_at(u); u.node.transform = u.xf
		for t in main.build.things: # what you put aboard comes along
			var on = t.get("on")
			if on is Array and on[0] == c and not (main.magic.held and is_same(main.magic.held.d, t)): t.p = u.xf * on[1]; t.rot = u.xf.basis.get_euler().y + on[2]; t.node.transform = Transform3D(u.xf.basis * Basis(Vector3.UP, on[2]), t.p)
func moor(t: Dictionary, o: Object) -> void: # something was set down on a boat, or back on land
	t.erase("on")
	if o and o.has_meta("site") and up.has(o.get_meta("site")) and up[o.get_meta("site")].afloat:
		var u: Dictionary = up[o.get_meta("site")]
		t.on = [u.cell, u.xf.affine_inverse() * t.p, wrapf(t.rot - u.xf.basis.get_euler().y, -PI, PI)]
	elif o and o.has_meta("thing") and o.get_meta("thing").get("on") is Array:
		var u: Dictionary = up.get(o.get_meta("thing").on[0], {})
		if u: t.on = [u.cell, u.xf.affine_inverse() * t.p, wrapf(t.rot - u.xf.basis.get_euler().y, -PI, PI)]
func afloat(o: Object) -> bool: return o != null and o.has_meta("site") and up.has(o.get_meta("site")) and up[o.get_meta("site")].afloat
func deck_of(o: Object) -> Vector2i: # the boat this belongs to, or stands on
	if afloat(o): return o.get_meta("site")
	if o != null and o.has_meta("thing") and o.get_meta("thing").get("on") is Array and up.has(o.get_meta("thing").on[0]): return o.get_meta("thing").on[0]
	return NONE
func deck_under(p: Vector3) -> Vector2i: # the boat you are standing on
	var h: Dictionary = main.ray(p + Vector3(0, 0.5, 0), p - Vector3(0, 0.6, 0), 4)
	return h.collider.get_meta("site") if h and afloat(h.collider) else NONE
func seat() -> Vector3: return up[riding].xf * (up[riding].w.boat.seat + Vector3(0, 0.1, 0))

# ---------- what E does ----------
func seek(c: Vector3, f: Vector3, h: Dictionary) -> Dictionary:
	var pl: Player = main.player
	if riding != NONE: return {"what": "leave", "say": "Let go"}
	if h and h.collider.has_meta("gate"):
		var g: Array = h.collider.get_meta("gate")
		return {"what": "gate", "d": g, "say": "Close" if up[g[0]].gates[g[1]].open else "Open"}
	if h and h.collider.has_meta("chest"): return {"what": "chest", "d": h.collider.get_meta("chest"), "say": "Open trunk"}
	var out := {}
	var best := 0.5
	for s in up:
		var u: Dictionary = up[s]
		if u.xf.origin.distance_to(pl.position) > u.r + 12: continue
		for i in u.bits:
			var to: Vector3 = u.xf * (u.w.bits[i][1] + Vector3(0, 0.12, 0)) - c
			if to.length() > 3.4 or to.dot(f) <= 0: continue
			var off := to.cross(f).length()
			if off < best and not main.ray(c, c + to * 0.9, 4): best = off; out = {"what": "bit", "d": [s, i], "say": "Take " + Kit.ITEMS[u.w.bits[i][0]][0].to_lower()}
	if out: return out
	for s in up:
		var u: Dictionary = up[s]
		if u.xf.origin.distance_to(pl.position) > u.r + 12: continue
		for l in u.w.ladders:
			var foot: Vector3 = u.xf * l[0]
			var top: Vector3 = u.xf * (l[1] + l[2] * 1.15)
			if Vector2(foot.x - pl.position.x, foot.z - pl.position.z).length() < 1.3 and absf(foot.y - pl.position.y) < 1.3: return {"what": "ladder", "d": [s, l, 0.0], "say": "Climb up"}
			if top.distance_to(pl.position) < 1.2: return {"what": "ladder", "d": [s, l, l[1].y - l[0].y], "say": "Climb down"}
		if u.boat and pl.position.distance_to(u.xf * u.w.boat.seat) < 1.7: return {"what": "helm", "d": s, "say": u.w.boat.say}
		if u.w.board != Vector3.INF and pl.wet:
			var v: Vector3 = u.xf.affine_inverse() * pl.position
			var hull: Vector2 = u.q.half * (0.6 if u.q.kind != "boathouse" else 0.52)
			if absf(v.x) < hull.x + 2.2 and absf(v.z) < hull.y + 2.2: return {"what": "board", "d": s, "say": "Climb aboard"}
	return {}
func use(t: Dictionary) -> void:
	var pl: Player = main.player
	match t.what:
		"gate":
			var g: Dictionary = up[t.d[0]].gates[t.d[1]]
			if g.open and not t.has("far") and (g.n.global_transform * Vector3(g.w / 2, 0, 0)).distance_to(pl.position) < 0.75: main.say("You are standing in the way"); return
			g.open = not g.open; main.net.gate(t.d[0], t.d[1], g.open); g.n.collision_layer = 0 if g.open else 4
			var o: Array = up[t.d[0]].w.gates[t.d[1]]
			create_tween().tween_property(g.n, "rotation:y", o[1] + (1.75 if g.open else 0.0), 0.45); Kit.sfx("door", 0, 0.8)
			if g.open: g.n.collision_layer = 32 # still there for E, never in your way
		"chest": main.open_store({"name": "Old trunk", "cell": "%s %d" % [t.d[0], t.d[1]], "box": loot(t.d[0], t.d[1]), "lid": up[t.d[0]].lids[t.d[1]], "shelf": false})
		"bit":
			var k: String = up[t.d[0]].w.bits[t.d[1]][0]
			if not state[t.d[0]].has("bits"): state[t.d[0]].bits = {}
			state[t.d[0]].bits[t.d[1]] = true; up[t.d[0]].bits[t.d[1]].queue_free(); up[t.d[0]].bits.erase(t.d[1]); main.give(k, 1)
		"ladder": pl.climb = {"cell": t.d[0], "l": t.d[1], "t": t.d[2]}; pl.velocity = Vector3.ZERO; face_way(up[t.d[0]].xf.basis * t.d[1][2])
		"board": pl.position = up[t.d].xf * up[t.d].w.board; pl.velocity = Vector3.ZERO; Kit.sfx("splash", -6)
		"helm":
			for f in main.net.friends.values(): if f.boat and f.boat[0] == t.d: main.say("%s is steering" % f.called); return
			riding = t.d; pl.velocity = Vector3.ZERO; face_way(up[t.d].xf.basis * Vector3.FORWARD); main.tip("boat", "W and S to go, A and D to turn, E to let go")
		"leave":
			var s := riding
			riding = NONE; pl.position = up[s].xf * (up[s].w.boat.seat + Vector3(0, 0.2, 0)); pl.velocity = Vector3.ZERO
func face_way(d: Vector3) -> void: main.player.yaw = atan2(-d.x, -d.z)
func loot(c: Vector2i, i: int) -> Dictionary: # copied into the save the first time you look
	if not state[c].has("trunks"): state[c].trunks = {}
	if not state[c].trunks.has(i):
		state[c].trunks[i] = up[c].w.trunks[i][2].duplicate()
		if plans[c].kind != "tyranny" and absi(hash([land.bio.sd, c, i, 12])) % 100 < 42: state[c].trunks[i].mapscrap = state[c].trunks[i].get("mapscrap", 0) + 1 # a torn piece of a map
	return state[c].trunks[i]
func pack() -> Dictionary: return state
func unpack(s: Dictionary) -> void:
	state = s
	open_shore()
	for c in state: # a boat may be far from where it was made
		if state[c].has("at") and c != SHORE: start_plan(c)
	for c in jobs.keys(): got_plan(c)
