class_name Ossify extends Node3D
# JC's first boss. He sits on his throne at the back of the Demon Castle until somebody walks in.
# How to beat him (SUGGESTED): he stands on his hands. Hit a hand while it is on the floor, best of all when it is stuck after a slam. When one gives out he
# drops onto his tiny legs, and then you can hit his eyes. Three times, each angrier than the last.
# With friends: one computer runs him (whoever was in the castle first), the others are told where he is and what he does, and everybody answers only for being hit themselves.
# Everything here is measured from the middle of the castle, the front towards +z.
var main: Node
const SEAT := Vector3(0, 0, -44.6)
const HP := 600.0
const POOL := preload("res://shaders/pool.gdshader") # held on to: throwing it away and building it again cost a stutter at the gate
const GRIP := 110.0
const REACH := 9.5
const BOWL := Vector3(0, 1.3, -36.6)
var on := false # the castle is standing round you, near enough to matter
var mode := "throne" # throne, wake, fight, down, rise, end, gone
var mode_t := 0.0
var hp := HP
var most := HP
var phase := 1
var grip := [GRIP, GRIP]
var boss: OssiBody
var parts := {} # hand0, hand1, body
var pos := SEAT
var yaw := PI
var lift := 5.45 # how high the middle of him is
var hand := [Vector3(-3.7, 4.5, -43.9), Vector3(3.7, 4.5, -43.9)]
var step_ := [-1.0, -1.0] # a hand in the air: how far along
var from_ := [Vector3.ZERO, Vector3.ZERO]
var goal_at := [Vector3.ZERO, Vector3.ZERO]
var stuck := [0.0, 0.0]
var act := {}
var rest := 2.0
var last := ""
var imps := {} # id -> Fiend
var pals := []
var pal_t := 0.0
var their_pals := {} # peer -> [Fiend], when heard
var posts := {} # guard room -> how many are left
var keeper := 0 # who runs him
var heard := 99.0
var tick := 0.0
var goal := {} # what the keeper last said
var marks := [] # red rings that fill up, and then something lands
var waves := []
var balls := []
var patches := []
var puffs := []
var sore := 0.0 # you were just burned
var count := 0
var been := 0.0 # seconds you have been in the hall
var alone := 0.0
var thrown := false
var wobble := 0.0
var cell := Vector2i.ZERO
var spots: Node3D
var hush := 0.0
func clear_view(n: Node3D) -> void: n.visible = n.global_position.distance_to(main.player.cam.global_position) > 2.4 # a flame in your eyes would hide everything else

func _ready() -> void:
	boss = OssiBody.new(); add_child(boss); spots = Node3D.new(); add_child(spots); visible = false
	for k in ["hand0", "hand1", "body"]: var f := Fiend.new(); f.main = main; f.os = self; f.part = k; f.id = k; f.fat = 1.5 if k != "body" else 2.3; f.visible = false; add_child(f); f.alive = false; parts[k] = f
# ---------- where everybody is ----------
func here(p: Vector3) -> Vector3: return global_transform.affine_inverse() * p
func in_castle(p: Vector3) -> bool: var v := here(p); return absf(v.x) < 34.0 and v.z > -49.0 and v.z < 51.0 and v.y > -3.0 and v.y < 30.0
func in_hall(p: Vector3) -> bool: var v := here(p); return absf(v.x) < 21.4 and v.z < -4.6 and v.z > -48.0 and v.y > -2.0 and v.y < 24.0
func inside() -> bool: return on and in_castle(main.player.position)
func people(hall := true) -> Array: # everybody he could be after: [peer, where, unseen]
	var l := []
	if main.mode != "dead" and (in_hall(main.player.position) if hall else in_castle(main.player.position)): l.append([main.net.me, here(main.player.position), main.feel("shade")])
	if main.net.on:
		for k in main.net.friends: var f: Friend = main.net.friends[k]; if f.alive and (in_hall(f.position) if hall else in_castle(f.position)): l.append([k, here(f.position), f.shade])
	return l
func mine() -> bool: return not main.net.on or keeper == main.net.me
func fighting() -> bool: return on and mode in ["wake", "fight", "down", "rise"]
func bar() -> bool: return on and (fighting() or mode == "end") and in_castle(main.player.position)
func beaten() -> bool: return main.sites.state.get(cell, {}).get("beaten", false)
func fact(k: String, v: Variant) -> void: # remembered by the world, and told to everybody in it
	if not main.sites.state.has(cell): main.sites.state[cell] = {}
	main.sites.state[cell][k] = v; main.net.tell(["ossfact", cell, k, v])
func targets() -> Array: # everything of his that can be hit
	var l := []
	if not on: return l
	for f in parts.values(): if f.alive: l.append(f)
	for f in imps.values(): if f.alive and f.dying <= 0: l.append(f)
	return l
func reset() -> void:
	mode = "gone" if beaten() else "throne"; mode_t = 0.0; hp = HP; most = HP; phase = 1; grip = [GRIP, GRIP]; pos = SEAT; yaw = PI; lift = 5.45; hand = [Vector3(-3.7, 4.5, -43.9), Vector3(3.7, 4.5, -43.9)]; step_ = [-1.0, -1.0]; stuck = [0.0, 0.0]; act = {}; rest = 2.0; alone = 0.0
	hand = [Vector3(3.7, 4.5, -43.9), Vector3(-3.7, 4.5, -43.9)] # he faces you, so his left is your right
	for k in imps.keys(): if imps[k].post < 0: lose(k)
	sweep()
func sweep() -> void: # put out every fire
	for l in [marks, waves, balls, patches]:
		for q in l: q.n.queue_free()
		l.clear()

# ---------- every frame ----------
var warmed := 0
func warm() -> void: # draw one speck of everything new while the game opens, so that nothing has to be prepared on the road
	warmed += 1
	if warmed == 1:
		var c: Camera3D = main.player.cam; var g := Geo.new(); var u := 0.0004
		g.quad("spiral", Vector3(-u, -u, 0), Vector3(u, -u, 0), Vector3(u, u, 0), Vector3(-u, u, 0), Vector3(0, 0, -1)); var a := Kit.show_mesh(g.mesh(), c, Vector3(0, 0, -0.5))
		var sm := ShaderMaterial.new(); sm.shader = POOL; sm.set_shader_parameter("hot", 1.0); var b := Kit.show_mesh(PlaneMesh.new(), c, Vector3(0.002, 0, -0.5)); b.scale = Vector3.ONE * u; b.rotation.x = 1.2; b.material_override = sm
		for n in [a, b]: n.extra_cull_margin = 5.0; n.create_tween().tween_callback(n.queue_free).set_delay(1.5)
func _process(dt: float) -> void:
	if not main or not main.player or not main.world or main.stopped(): return
	if warmed == 0 and main.player.cam: warm()
	pals_live(dt)
	var h: Vector2i = main.land.bio.hell; var stands: bool = h != Biomes.NOWHERE and main.sites.up.has(h) and main.sites.up[h].has("xf")
	if stands != on:
		on = stands; visible = on
		if on: cell = h; global_transform = main.sites.up[h].xf; posts = {}; reset()
		else: for k in imps.keys(): lose(k)
		if on: for q in main.sites.up[h].w.guards.size(): posts[q] = main.sites.up[h].w.guards[q][1]
	if not on: sweep(); return
	heard += dt; sore -= dt; mode_t += dt; hush -= dt
	keep()
	var all := people(false)
	if all: guards(dt, all)
	if mine():
		run(dt); tick -= dt
		if main.net.on and tick <= 0 and all.any(func(q): return q[0] == main.net.me): tick = 0.1; say_state()
	else: follow_him(dt)
	pose(dt); hazards(dt); crowd(dt)
	if fighting() and in_hall(main.player.position): main.fighting = maxf(main.fighting, 8.0); been += dt
	if inside():
		main.demon.next = maxf(main.demon.next, 20.0)
		if main.demon.alive and not main.demon.far and main.demon.dying <= 0: main.demon.die(false) # there are enough of them in here
func keep() -> void: # whose is he?
	if not main.net.on: keeper = main.net.me; return
	var me: int = main.net.me; var l := people(false).map(func(q): return q[0])
	if keeper != me and main.net.friends.has(keeper) and heard < 2.5: return
	if keeper == me and me in l: return
	l.sort()
	keeper = l[0] if l else 0
	if keeper == me and not goal.is_empty(): goal = {}; act = {}; rest = 1.5

func run(dt: float) -> void: # only on one computer
	var l := people(); var seen_ := l.filter(func(q): return not q[2])
	match mode:
		"throne": if l and l.any(func(q): return q[1].z < -9.0): begin(l.size())
		"wake":
			var k := smoothstep(0.9, 1.7, mode_t); pos = SEAT.lerp(Vector3(0, 0, -31.0), k); lift = lerpf(5.45, 4.7, k) + sin(k * PI) * 4.0 # he jumps down
			for i in 2: hand[i] = Vector3(-3.7 if i else 3.7, 4.5, -43.9).lerp(foot(i), k) + Vector3(0, sin(k * PI) * 5.0, 0)
			if mode_t > 1.7 and mode_t - dt <= 1.7: thud(2.0); do_("wave", {"p": Vector3(0, 0, -31.0), "far": 13.0})
			if mode_t > 2.9: go("fight"); rest = 0.8
		"fight": fight(dt, seen_)
		"down":
			lift = lerpf(lift, 3.2, 1.0 - exp(-dt * 7.0))
			for i in 2: var f := foot(i); hand[i] = (hand[i] as Vector3).lerp(Vector3(f.x, 0, f.z) + Basis(Vector3.UP, yaw) * Vector3((-1.0 if i == 0 else 1.0) * 0.8, 0, -1.2), 1.0 - exp(-dt * 5.0))
			if mode_t > 9.0 or hp <= floor_(): rise_()
		"rise":
			lift = lerpf(lift, 4.7, 1.0 - exp(-dt * 5.0))
			if mode_t > 1.6: go("fight"); rest = 0.3; if act.is_empty(): do_("horde", {}); horde()
		"end": if mode_t > 4.6: go("gone")
	if fighting():
		alone = alone + dt if l.is_empty() else 0.0
		if alone > 6.0: reset(); go("throne") # nobody left. He goes back to being admired
func go(m: String) -> void: mode = m; mode_t = 0.0; tick = 0.0
func begin(n: int) -> void:
	most = HP + 250.0 * (n - 1); hp = most; phase = 1; grip = [GRIP, GRIP]; sweep(); go("wake"); do_("roar", {})
func floor_() -> float: return most * (3 - phase) / 3.0
func rise_() -> void:
	if hp <= floor_() + 0.01: phase = mini(phase + 1, 3)
	grip = [GRIP, GRIP]; stuck = [0.0, 0.0]; act = {}; go("rise"); do_("roar", {}); do_("wave", {"p": pos, "far": 9.0})
func foot(i: int) -> Vector3: return pos + Basis(Vector3.UP, yaw) * Vector3(-5.0 if i == 0 else 5.0, 0, -0.5)
func rush_() -> float: return [1.0, 0.86, 0.74][phase - 1] # how long everything takes
func fight(dt: float, l: Array) -> void:
	var who: Array = []
	for q in l: if who.is_empty() or q[1].distance_to(pos) < who[1].distance_to(pos): who = q
	lift = lerpf(lift, 4.7, 1.0 - exp(-dt * 4.0))
	for i in 2: stuck[i] = maxf(stuck[i] - dt, 0.0)
	if who and (act.is_empty() or act.k in ["spit", "horde"]): # turn to look at you, and come nearer
		var to: Vector3 = (who[1] - pos) * Vector3(1, 0, 1); yaw = rotate_toward(yaw, atan2(-to.x, -to.z), dt * (0.9 + 0.25 * phase))
		if act.is_empty() and stuck[0] + stuck[1] <= 0:
			var way := to.normalized() * (to.length() - 7.5); pos += way.limit_length(1.0) * dt * (2.2 + 0.5 * phase)
			pos = Vector3(clampf(pos.x, -9.5, 9.5), 0, clampf(pos.z, -33.0, -12.0))
	for i in 2: # walking on his hands: one at a time, high and heavy
		if step_[i] >= 0:
			step_[i] += dt / 0.42
			if step_[i] >= 1.0: step_[i] = -1.0; hand[i] = goal_at[i]; do_("thud", {"p": hand[i]})
			else: hand[i] = (from_[i] as Vector3).lerp(goal_at[i], smoothstep(0, 1, step_[i])) + Vector3(0, sin(step_[i] * PI) * 1.5, 0)
		elif stuck[i] <= 0 and step_[1 - i] < 0 and (act.is_empty() or act.get("i", -1) != i and act.k != "slam") and hand[i].distance_to(foot(i)) > (1.5 if act.is_empty() else 3.0): from_[i] = hand[i]; goal_at[i] = foot(i) + ((foot(i) - hand[i]) * 0.35).limit_length(0.8); step_[i] = 0.0
	if act:
		act.t += dt
		if act.k == "slam": # up over the spot, then down
			var i: int = act.i; var a: float = act.t / act.tell; var over: Vector3 = act.p + Vector3(0, 6.5, 0)
			hand[i] = (act.from as Vector3).lerp(over, smoothstep(0.0, 0.7, a)) if a < 0.9 else over.lerp(act.p, clampf((a - 0.9) / 0.1, 0, 1))
			if a >= 1.0: hand[i] = act.p; stuck[i] = 2.6 - 0.3 * phase
		if act.t >= act.time: act = {}; rest = [1.5, 1.15, 0.8][phase - 1]
		return
	rest -= dt
	if rest <= 0 and who and step_[0] < 0 and step_[1] < 0 and stuck[0] + stuck[1] <= 0.0: pick(who, l)
func pick(who: Array, l: Array) -> void: # what next? Never the same twice
	var d: float = (who[1] - pos).length(); var bag := []
	if d < REACH + 2.0: bag += ["slam", "slam", "slam"]
	if d < 17.0: bag += ["breath", "breath"]
	bag += ["spit", "spit"]
	if phase > 1: bag += ["rain", "rain"]
	if imps.values().filter(func(f): return f.post < 0).size() < 2: bag += ["horde", "horde"] if phase > 1 else ["horde"]
	bag = bag.filter(func(k): return k != last)
	if bag.is_empty(): bag = ["spit"]
	last = bag[randi() % bag.size()]; attack(last, who, l)
func attack(k: String, who: Array, l: Array) -> void:
	var s := rush_(); var p: Vector3 = who[1] * Vector3(1, 0, 1)
	match k:
		"slam":
			var side: float = (Basis(Vector3.UP, -yaw) * (p - pos)).x; var i := 0 if side < 0 else 1
			do_("slam", {"i": i, "p": pos + (p - pos).limit_length(REACH), "from": hand[i], "tell": 1.15 * s, "time": 1.2 * s})
		"spit":
			var to := []
			for i in 2 + phase: var q: Vector3 = l[i % l.size()][1] * Vector3(1, 0, 1); to.append(q + Vector3(randf_range(-1, 1), 0, randf_range(-1, 1)) * (0.4 + i * 0.9))
			do_("spit", {"to": to, "tell": 0.6 * s, "gap": 0.42 * s, "time": 0.6 * s + 0.42 * s * to.size() + 0.4})
		"breath":
			var a := atan2(-(p - pos).x, -(p - pos).z); var side := 1.0 if randf() < 0.5 else -1.0
			do_("breath", {"a": a - side * 0.95, "b": a + side * 0.95, "tell": 1.1 * s, "time": 1.1 * s + 2.8})
		"rain":
			var at := []
			for i in 5 + phase * 3: var q: Vector3 = l[i % l.size()][1] if i < l.size() else Vector3(randf_range(-14, 14), 0, randf_range(-36, -8)); at.append(Vector3(clampf(q.x + randf_range(-2, 2) * float(i >= l.size()), -20, 20), 0, clampf(q.z + randf_range(-2, 2) * float(i >= l.size()), -46, -6)))
			do_("rain", {"at": at, "tell": 1.6 * s, "time": 1.6})
		"horde": do_("horde", {"time": 1.4}); horde()
func horde() -> void:
	var n: int = [2, 3, 5][phase - 1] + people().size(); n = mini(n, 9 - imps.values().filter(func(f): return f.post < 0).size())
	for i in n: count += 1; var a: float = TAU * i / n; var p := pos + Vector3(cos(a), 0, sin(a)) * 6.5; imp("h%d-%d" % [main.net.me, count], Vector3(clampf(p.x, -14, 14), 0.4, clampf(p.z, -38, -7)), 14.0, -1)
func do_(k: String, d: Dictionary) -> void: main.net.tell(["ossact", k, d]); began(k, d) # it happens here, and on every other screen

# ---------- on every screen ----------
func began(k: String, d: Dictionary) -> void:
	if not on: return
	if d.has("time"): act = d.duplicate(); act.k = k; act.t = 0.0
	match k:
		"roar": noise("tyrant", 6.0, 1.0); main.player.shake = maxf(main.player.shake, 0.5 if in_hall(main.player.position) else 0.0)
		"horde": noise("tyrant", 3.0, 1.35)
		"thud": thud(0.5, d.p)
		"wave": wave(d.p, d.far)
		"slam": mark(d.p, 3.1, d.tell, "slam")
		"spit": for i in d.to.size(): later(d.tell + d.gap * i, func() -> void: spit(d.to[i]))
		"breath": noise("breath", 6.0, 0.6)
		"rain": noise("tyrant", 0.0, 1.2); for p in d.at: mark(p, 2.1, d.tell + randf() * 0.0, "rain")
		"end": finish(d)
		"fall": act = {}; soon = []; for m in marks: m.n.queue_free(); marks = []; noise("tyrantpain", 4.0, 0.85); thud(1.5); main.tip("eyes", "He is down! Hit his eyes")
var soon := []
func later(s: float, f: Callable) -> void: soon.append([s, f])
func noise(n: String, db: float, pitch := 1.0, p := Vector3.INF) -> void:
	main.net.quiet = true; Kit.sfx(n, db, pitch, global_transform * (p if p != Vector3.INF else pos + Vector3(0, 4, 0)), main.player.position); main.net.quiet = false # everybody hears it from their own copy of him
func thud(k: float, p := Vector3.INF) -> void:
	noise("slam", -9.0 + k * 6.0, 1.5 - k * 0.4, p); var d := here(main.player.position).distance_to(p if p != Vector3.INF else pos)
	main.player.shake = maxf(main.player.shake, 0.22 * k * clampf(1.6 - d / 16.0, 0, 1))
func mouth() -> Vector3: return pos + Vector3(0, lift - 0.6, 0) + Basis(Vector3.UP, yaw) * Vector3(0, 0, -2.0)
func sprite(size: float, tex := "flame") -> MeshInstance3D: var n: MeshInstance3D = Kit.sprite(tex, size, 1.0); spots.add_child(n); return n
static var ring_: Mesh
func mark(p: Vector3, r: float, s: float, k: String) -> void: # the floor glows where it will land
	if not ring_:
		var g := Geo.new(); g.neat = true
		for i in 28:
			var a := TAU * i / 28; var b := TAU * (i + 1) / 28; var u := Vector3(cos(a), 0, sin(a)); var v := Vector3(cos(b), 0, sin(b))
			g.quad("white", u * 0.9, v * 0.9, v, u, Vector3(0, -1, 0)); if i % 2 == 0: g.quad("white", u * 0.78, v * 0.78, v * 0.84, u * 0.84, Vector3(0, -1, 0))
		ring_ = g.mesh({"glow": 1.0, "tint": Color(1.0, 0.34, 0.08)})
	var n := Node3D.new(); spots.add_child(n); n.position = p + Vector3(0, 0.07, 0); Kit.show_mesh(ring_, n).scale = Vector3(r, 1, r); var f := Kit.show_mesh(ring_, n); marks.append({"n": n, "f": f, "p": p, "r": r, "t": 0.0, "s": s, "k": k})
	if k == "rain": var b := sprite(1.5); b.reparent(n, false); b.position = Vector3(0, 30, 0); marks[-1].b = b
func wave(p: Vector3, far: float) -> void: # a ring of fire that runs along the floor. Jump
	var n := Node3D.new(); spots.add_child(n); n.position = p; var l := []
	for i in 34: var s: MeshInstance3D = Kit.sprite("flame", 1.0, 1.0); n.add_child(s); l.append(s)
	waves.append({"n": n, "l": l, "p": p, "r": 1.6, "far": far, "hit": false})
func spit(to: Vector3) -> void:
	var n := sprite(1.5); n.position = mouth(); balls.append({"n": n, "a": mouth(), "b": to, "t": 0.0, "s": 0.95}); noise("ember", 2.0, 0.6); mark(to, 1.9, 0.95, "ball")
func patch(p: Vector3, r: float, s: float) -> void:
	var n := Node3D.new(); spots.add_child(n); n.position = p; patches.append({"n": n, "p": p, "r": r, "t": s})
	for i in 7: var a := i * 2.4; var f: MeshInstance3D = Kit.sprite("flame", randf_range(0.7, 1.2), 1.0); n.add_child(f); f.position = Vector3(cos(a), 0, sin(a)) * r * 0.75 * sqrt(i / 6.0) + Vector3(0, 0.4, 0)
	if patches.size() > 14: patches[0].t = 0.0
func puff(p: Vector3, v: Vector3, s: float, size: float) -> void: if puffs.size() < 90: var n := sprite(size); n.position = p; puffs.append([n, v, s, s])
func boom(p: Vector3, n := 14, v := 6.0) -> void: for i in n: puff(p + Vector3(0, 0.3, 0), Vector3(randf_range(-1, 1), randf_range(0.4, 1.5), randf_range(-1, 1)).normalized() * v * randf_range(0.5, 1), randf_range(0.35, 0.7), randf_range(0.5, 1.0))
func singe(n: float, by: String, every := 0.0) -> void: # only ever you
	if main.mode == "dead" or sore > 0: return
	sore = every if every > 0 else 0.5 # a moment to breathe after every hit
	main.damage(n); main.passing.by = by; main.passing.by_t = 6.0
	if main.mode == "dead": thrown = true
func hazards(dt: float) -> void:
	var me := here(main.player.position); var flat := me * Vector3(1, 0, 1); var tall := me.y
	for q in soon.duplicate(): q[0] -= dt; if q[0] <= 0: soon.erase(q); if mode in ["fight", "wake", "rise"]: q[1].call()
	for m in marks.duplicate():
		m.t += dt; var k: float = clampf(m.t / m.s, 0, 1); m.f.scale = Vector3(m.r * k, 1, m.r * k); m.n.visible = k < 0.75 or fmod(m.t, 0.12) < 0.08
		if m.has("b"): m.b.position.y = lerpf(30.0, 0.8, clampf((m.t - m.s + 0.55) / 0.55, 0, 1)); m.b.visible = m.t > m.s - 0.55
		if k < 1.0: continue
		marks.erase(m); m.n.queue_free()
		var in_: bool = flat.distance_to(m.p) < m.r + 0.2 and tall < 2.6
		match m.k:
			"slam": boom(m.p, 12, 7); thud(1.6, m.p); wave(m.p, 12.0 + phase * 1.5); if in_: singe(26, "It was Ossify's hand"); main.player.velocity += (flat - m.p).normalized() * 9.0 + Vector3(0, 5, 0)
			"rain": boom(m.p, 9, 5); noise("ember", 1.0, 0.8, m.p); patch(m.p, 1.5, 2.6); if in_: singe(18, "It rained fire on you")
	for w in waves.duplicate():
		var was: float = w.r; w.r += dt * (8.0 + phase); var n: int = w.l.size()
		for i in n: var a: float = TAU * i / n + w.r * 0.1; w.l[i].position = Vector3(cos(a) * w.r, 0.42 + 0.1 * sin(w.r * 5.0 + i * 2.0), sin(a) * w.r); w.l[i].scale = Vector3.ONE * (0.9 + 0.35 * sin(i * 1.7 + w.r * 3.0)) * clampf((w.far - w.r) / 2.0 + 0.25, 0.2, 1.0); clear_view(w.l[i])
		var d := flat.distance_to(w.p)
		if not w.hit and d > was - 0.5 and d < w.r + 0.35 and tall < 0.62 and in_hall(main.player.position): w.hit = true; singe(13, "It was a ring of Ossify's fire. You can jump over it"); main.tip("ring", "Jump over the ring of fire")
		if w.r > w.far: waves.erase(w); w.n.queue_free()
	for b in balls.duplicate():
		b.t += dt / b.s; var k: float = b.t; b.n.position = (b.a as Vector3).lerp(b.b, k) + Vector3(0, sin(minf(k, 1.0) * PI) * 4.0, 0); if randf() < dt * 40: puff(b.n.position, Vector3(0, 1, 0), 0.35, 0.6)
		if k >= 1.0: balls.erase(b); b.n.queue_free(); boom(b.b, 10, 5); noise("ember", 2.0, 0.8, b.b); patch(b.b, 1.7, 5.5); if flat.distance_to(b.b) < 2.1 and tall < 2.6: singe(16, "It was one of Ossify's fireballs")
	for p in patches.duplicate():
		p.t -= dt; p.n.scale = Vector3.ONE * clampf(p.t * 1.5, 0.05, 1.0)
		for c in p.n.get_children(): clear_view(c); c.position.y = 0.4 + 0.08 * sin(p.t * 11.0 + c.position.x * 5.0)
		if p.t <= 0: patches.erase(p); p.n.queue_free()
		elif flat.distance_to(p.p) < p.r and tall < 0.8: singe(6, "The floor was on fire", 0.6)
	for p in puffs.duplicate():
		clear_view(p[0]); p[2] -= dt; p[0].position += p[1] * dt; p[1] = p[1] * exp(-dt * 1.2) + Vector3(0, dt * 2.0, 0); p[0].scale = Vector3.ONE * (0.4 + 1.2 * sin(clampf(p[2] / p[3], 0, 1) * PI))
		if p[2] <= 0: p[0].queue_free(); puffs.erase(p)
	if act and act.k == "breath" and mode == "fight":
		if not mine(): act.t += dt
		var k: float = clampf((act.t - act.tell) / 2.6, 0, 1); var a: float = lerp_angle(act.a, act.b, k)
		if k <= 0 and randf() < dt * 30: var o := Vector3(randf_range(-1, 1), randf_range(-1, 1), randf_range(-1, 1)).normalized() * 3.0; puff(mouth() + o, -o * 1.8, 0.5, 0.5) # drawing it in
		elif k > 0 and k < 1.0:
			var dir := Vector3(-sin(a), -0.23, -cos(a)); if hush <= 0: hush = 0.5; noise("flamebreath", 4.0)
			for i in 3: if randf() < dt * 55: puff(mouth() + dir * 0.6, (dir + Vector3(randf_range(-0.12, 0.12), randf_range(-0.1, 0.14), randf_range(-0.12, 0.12))) * randf_range(15, 22), randf_range(0.7, 1.0), randf_range(0.9, 1.7))
			var to := flat - pos; var off := absf(angle_difference(atan2(-to.x, -to.z), a))
			if to.length() < 17.0 and off < 0.24 + 0.5 / maxf(to.length(), 1.0) and tall < 5.0 and in_hall(main.player.position) and main.ray(global_transform * mouth(), main.player.position + Vector3(0, 1.0, 0), 4).is_empty(): singe(9, "It was Ossify's breath. Pillars stop it", 0.38); main.tip("pillar", "Get behind a pillar")
	elif act and not mine(): act.t += dt
	if act and act.has("time") and act.t > act.time + 1.0: act = {}
func pose(dt: float) -> void:
	boss.visible = mode != "gone"; boss.t += dt; boss.position = pos; boss.rotation.y = yaw; boss.high = lift; boss.kick = 1.0 if mode != "down" else 2.6
	var open_: bool = mode in ["wake", "rise"] and mode_t < 1.5 or mode == "end" or act.get("k", "") in ["breath", "spit"] or act.get("k", "") == "horde" and act.t < 1.0
	boss.roar.visible = open_; boss.grin.visible = not open_
	boss.spin(0.25 if mode == "down" else (7.0 if mode == "end" else (0.6 if mode == "throne" else 1.0 + phase * 0.35)))
	for i in 2: boss.hand_at[i] = Basis(Vector3.UP, -yaw) * (hand[i] - pos)
	wobble = lerpf(wobble, 1.0 if mode == "down" else 0.0, 1.0 - exp(-dt * 6.0))
	boss.body.rotation = Vector3(sin(boss.t * 3.0) * 0.09 * wobble - (0.18 if open_ and mode != "end" else 0.0), sin(boss.t * 1.1) * 0.05, sin(boss.t * 4.1) * 0.13 * wobble + sin(boss.t * 1.7) * 0.025)
	boss.scale = Vector3.ONE
	if mode == "end": # wound up into his own eyes
		var k := clampf((mode_t - 1.6) / 2.6, 0, 1); boss.rotation.y = yaw + k * k * 26.0; boss.scale = Vector3.ONE * maxf(1.0 - k * k, 0.01); boss.position.y = k * 3.0
		if randf() < dt * 50: puff(pos + Vector3(randf_range(-4, 4), randf_range(1, 7), randf_range(-4, 4)), Vector3(0, 2, 0), 0.6, 1.2)
	boss.pose()
	for k in parts:
		var f: Fiend = parts[k]; f.flash = move_toward(f.flash, 0.0, dt * 3.0)
		if k == "body": f.alive = mode in ["fight", "down"]; f.position = pos + Vector3(0, lift, 0) + Basis(Vector3.UP, yaw) * Vector3(0, 0, -0.6)
		else: var i := int(k == "hand1"); f.alive = mode == "fight" and hand[i].y < 1.4 and grip[i] > 0; f.position = hand[i] + Vector3(0, 0.7, 0)
	boss.flash(maxf(parts.body.flash, maxf(parts.hand0.flash, parts.hand1.flash)))
	if fighting() and main.mode != "dead": # you cannot stand inside him
		var me := here(main.player.position)
		for q in [[hand[0], 1.7], [hand[1], 1.7], [pos, 2.4 if mode == "down" else 0.0]]:
			var o: Vector3 = (me - q[0]) * Vector3(1, 0, 1)
			if q[0].y < 1.0 and me.y < 2.4 and o.length() < q[1] and o.length() > 0.01: main.player.position += global_basis * o.normalized() * (q[1] - o.length()) * minf(dt * 12.0, 1.0)
func lamps() -> Array:
	if not on: return []
	var l := []
	if mode != "gone" and mode != "throne": l.append([global_transform * mouth(), Color(1.5, 0.5, 0.15) * (1.3 if act.get("k", "") == "breath" else 0.7), 11.0])
	for b in balls: l.append([b.n.global_position, Color(1.3, 0.5, 0.15), 7.0])
	for p in patches: l.append([p.n.global_position + Vector3(0, 0.8, 0), Color(1.0, 0.4, 0.12) * minf(p.t, 1.0), 5.0])
	return l

# ---------- being hit ----------
func hit(f: Fiend, n: float) -> void: # from any weapon or spell of yours
	f.flash = 0.35
	if f.part == "body" and mode == "fight":
		noise("whack", -4.0, 0.6, f.position); f.flash = 0.0; main.magic.burst(f.global_position, Color(1, 0.5, 0.2), 5, 3); main.tip("hands", "He does not feel it. Hit the hands he stands on"); return
	Kit.sfx("whack", -2, 0.7 if f.part != "" else 1.3, f.global_position, main.player.position); main.magic.burst(f.global_position, Color(1, 0.35, 0.12), 9, 3.5)
	if f.part == "" : noise("shriek", -10.0, 2.1, f.position)
	main.fighting = maxf(main.fighting, 6.0)
	if mine(): took(f.id, n)
	else: main.net.tell(["osshurt", f.id, n], true, keeper)
func took(id: String, n: float) -> void: # whoever runs him decides
	if not mine(): return
	if imps.has(id):
		var f: Fiend = imps[id]
		if f.dying > 0: return
		f.hp -= n
		if f.hp <= 0: fell(id)
		return
	if id == "body":
		if mode != "down": return
		hp = maxf(hp - n, floor_()); if fmod(mode_t, 0.8) < 0.3: noise("tyrantpain", -2.0, randf_range(0.9, 1.15))
		if hp <= 0.01: mode = "end"; mode_t = 0.0; tick = 0.0; do_("end", {"who": people(false).map(func(q): return q[0])})
		return
	var i := int(id == "hand1")
	if mode != "fight" or grip[i] <= 0: return
	grip[i] -= n * (2.0 if stuck[i] > 0 else 1.0)
	if grip[i] <= 0: grip[i] = 0.0; act = {}; step_ = [-1.0, -1.0]; go("down"); do_("roar", {"hurt": true}); do_("fall", {})
func fell(id: String) -> void:
	var f: Fiend = imps[id]; f.dying = 0.5; noise("shriek", -4.0, 1.7, f.position); boom(f.position, 5, 4)
	if f.post >= 0:
		posts[f.post] -= 1
		if posts[f.post] <= 0: var g: Dictionary = main.sites.state.get(cell, {}).get("cleared", {}).duplicate(); g[f.post] = main.days; fact("cleared", g)
	if randf() < 0.25: main.drop("ash", f.global_position)
func finish(d: Dictionary) -> void: # he is beaten
	mode = "end"; mode_t = 0.0; act = {}; sweep(); noise("tyrantpain", 6.0, 0.6); main.player.shake = 0.7
	for k in imps: if imps[k].post < 0: imps[k].dying = 0.5
	if mine(): fact("beaten", true)
	if not main.net.me in d.who: return
	get_tree().create_timer(4.2).timeout.connect(func() -> void:
		if not is_instance_valid(main.player) or not is_inside_tree(): return
		Kit.sfx("thunder", 0, 0.6); main.fighting = 0.0; main.fanfare("s_ossify", "red", "Ossify is gone", "His own eyes swallowed him"); main.magic.burst(global_transform * (pos + Vector3(0, 4, 0)), Color(1, 0.7, 0.3), 24, 8)
		if main.count("tyranthorn") == 0: main.give("tyranthorn", 1); main.fanfare("i_tyranthorn", "gold", "You have the Tyrant's Horn", "Swing it while you jump for a ring of fire")
		else: main.give("ash", 5)
		main.magic.learn("horde"))

# ---------- little demons ----------
func imp(id: String, p: Vector3, life: float, post: int) -> Fiend:
	var f := Fiend.new(); f.main = main; f.os = self; f.id = id; f.hp = life; f.post = post; add_child(f); f.position = p; f.spot = p; f.aim_ = p; f.scale = Vector3.ONE * 0.01; imps[id] = f; f.rotation.y = randf() * TAU; return f
func lose(id: String) -> void: imps[id].alive = false; imps[id].queue_free(); imps.erase(id)
func guards(_dt: float, l: Array) -> void: # each room wakes when somebody comes near, and only then
	if not mine(): return
	var w: Works = main.sites.up[cell].w; var done: Dictionary = main.sites.state.get(cell, {}).get("cleared", {})
	for i in w.guards.size():
		var g: Array = w.guards[i]; var d := 99.0
		for q in l: d = minf(d, (q[1] as Vector3).distance_to(g[0]))
		var some := imps.values().filter(func(f): return f.post == i)
		if some.is_empty() and posts.get(i, 0) > 0 and d < 17.0 and imps.size() < 11 and not (done.has(i) and main.days - done[i] < 3):
			for k in posts[i]: imp("g%d-%d" % [i, k], g[0] + Vector3(randf_range(-0.5, 0.5) * g[2].x, 1.2, randf_range(-0.5, 0.5) * g[2].y), 26.0, i)
		elif some and d > 36.0: for f in some: lose(f.id)
		if done.has(i) and main.days - done[i] >= 3 and posts.get(i, 0) <= 0: posts[i] = g[1]
func crowd(dt: float) -> void:
	var l := people(false)
	for id in imps.keys():
		var f: Fiend = imps[id]
		var near: Array = []
		for q in l: if not q[2] and (near.is_empty() or q[1].distance_to(f.position) < near[1].distance_to(f.position)): near = q
		var d: float = (near[1] + Vector3(0, 1.2, 0)).distance_to(f.position) if near else 99.0
		f.flap(dt, clampf(1.0 - d / 5.0, 0, 1))
		if f.dying <= 0 and f.up >= 1.0 and f.hp <= 0: lose(id); continue
		if f.dying > 0 or not mine():
			if f.dying > 0 and f.dying < 0.03: lose(id)
			elif not mine(): f.position = f.position.lerp(f.aim_, 1.0 - exp(-dt * 8.0)); f.rotation.y = lerp_angle(f.rotation.y, f.turn_, 1.0 - exp(-dt * 8.0))
			continue
		f.cool -= dt; f.slow = maxf(f.slow - dt, 0.0)
		var want := f.spot + Vector3(0, 1.2, 0); var speed := 2.0
		var sees: bool = near and d < (40.0 if f.post < 0 else 15.0) and (d < 3.0 or main.ray(f.global_position, global_transform * (near[1] + Vector3(0, 1.3, 0)), 4).is_empty())
		if sees: f.stuck = 3.0
		f.stuck -= dt
		if f.stuck > 0 and near: # round you in a ring, and in turn at your throat
			var a := hash(f.id) % 628 / 100.0 + f.t * 0.5; want = near[1] + Vector3(0, 1.3, 0) + (Vector3(cos(a), 0.12, sin(a)) * 2.9 if f.cool > 0.7 else (f.position - near[1]) .normalized() * Vector3(1.15, 0, 1.15)); speed = 3.9 if f.cool > 0.7 else 5.4
		if f.slow > 0: speed *= 0.2
		fly(f, want, speed, dt)
		if near: var to: Vector3 = near[1] - f.position; f.rotation.y = lerp_angle(f.rotation.y, atan2(-to.x, -to.z), 1.0 - exp(-dt * 5.0))
		if sees and d < 1.6 and f.cool <= 0 and f.slow <= 0:
			f.cool = randf_range(1.8, 2.8); f.push = -((near[1] - f.position) * Vector3(1, 0, 1)).normalized() * 6.0; noise("laugh", -6.0, 1.7, f.position)
			if near[0] == main.net.me: nip(6.0)
			else: main.net.tell(["ossnip", 6.0], true, near[0])
func nip(n: float) -> void: if in_castle(main.player.position): singe(n, "It was one of Ossify's demons")
func fly(f: Fiend, want: Vector3, speed: float, dt: float) -> void: # round corners, never through them
	var v := (want - f.global_position if f.pal else want - f.position).limit_length(1.0) * speed + f.push; f.push = f.push.lerp(Vector3.ZERO, 1.0 - exp(-dt * 3.0))
	for o in ([] if f.pal else imps.values()): if o != f and o.position.distance_to(f.position) < 0.9: v += (f.position - o.position).normalized() * 1.5
	var b := global_basis if not f.pal else Basis(); var w := b * v
	for i in 2:
		if w.length() < 0.05: break
		var h: Dictionary = main.ray(f.global_position, f.global_position + w.normalized() * (0.5 + w.length() * dt), 1 | 4)
		if h: w = w.slide(h.normal) + h.normal * 0.2
	f.global_position += w * dt
	var eye: Vector3 = main.player.cam.global_position; var off := f.global_position - eye # never so near that you see nothing else
	if off.length() < 1.15: f.global_position = eye + (off if off.length() > 0.05 else -main.player.basis.z).normalized() * 1.15

# ---------- the ones that fight for you ----------
func call_pals(pw: int) -> bool:
	for f in pals: f.queue_free()
	pals = []
	for i in 3:
		var f := Fiend.new(); f.main = main; f.os = self; f.pal = true; main.world.add_child(f); var a: float = main.player.yaw + PI / 2 + PI * i / 2; f.global_position = main.player.position + Vector3(sin(a), 0.1, cos(a)) * 1.6; f.scale = Vector3.ONE * 0.01; pals.append(f); f.hp = 1
		main.magic.burst(f.global_position, Color(1, 0.4, 0.12), 8, 3, "flame", 0.3)
	pal_t = 20.0 + pw * 4.0; Kit.sfx("laugh", 0, 1.8); return true
func pals_live(dt: float) -> void:
	for k in their_pals.keys():
		their_pals[k][1] += dt
		if their_pals[k][1] > 1.2: for f in their_pals[k][0]: f.queue_free()
		if their_pals[k][1] > 1.2: their_pals.erase(k); continue
		for f in their_pals[k][0]: f.flap(dt); f.global_position = f.global_position.lerp(f.aim_, 1.0 - exp(-dt * 8.0)); f.rotation.y = lerp_angle(f.rotation.y, f.turn_, 1.0 - exp(-dt * 8.0))
	if pals.is_empty(): return
	pal_t -= dt
	var p: Vector3 = main.player.position; var foes: Array = main.arts.foes(p, 15.0).filter(func(f): return not (f is Fiend and f.part == "body" and mode != "down"))
	for i in pals.size():
		var f: Fiend = pals[i]; f.cool -= dt
		if pal_t <= 0 and f.dying <= 0: f.dying = 0.5; main.magic.burst(f.global_position, Color(1, 0.4, 0.12), 8, 3)
		var best: Node3D = null
		for q in foes: if is_instance_valid(q) and q.alive and (best == null or q.mid().distance_to(f.global_position) < best.mid().distance_to(f.global_position)): best = q
		var side := Vector3(-0.9 + i * 0.9, 1.9 + 0.15 * sin(f.t * 2.0), 1.3 if i != 1 else 1.9); var want: Vector3 = p + main.player.basis * side
		if best: want = best.mid() if f.cool < 0.5 else best.mid() + (f.global_position - best.mid()).normalized() * 2.6
		if f.global_position.distance_to(p) > 24.0: f.global_position = want
		fly(f, want, 7.0 if best or f.global_position.distance_to(want) > 4.0 else 3.5, dt); f.flap(dt, 1.0 if best else 0.0)
		var to: Vector3 = (best.mid() if best else f.global_position - main.player.basis.z) - f.global_position; f.rotation.y = lerp_angle(f.rotation.y, atan2(-to.x, -to.z), 1.0 - exp(-dt * 6.0))
		if best and f.cool <= 0 and to.length() < 1.0 + (best.SIZE[best.kind] if best is Beast else (best.fat if best is Fiend else 1.0)): f.cool = randf_range(1.1, 1.6); f.push = -to.normalized() * 5.0; best.hurt(6.0 + main.magic.power("horde"))
	for f in pals.duplicate(): if f.dying > 0 and f.dying < 0.03: pals.erase(f); f.queue_free()
	if main.net.on and Engine.get_process_frames() % 8 == 0: main.net.tell(["pals", pals.map(func(f): return [f.global_position, f.rotation.y])], false)
func put_pals(from: int, l: Array) -> void:
	if not their_pals.has(from): their_pals[from] = [[], 0.0]
	var m: Array = their_pals[from]; m[1] = 0.0
	while m[0].size() < mini(l.size(), 3): var f := Fiend.new(); f.main = main; f.os = self; f.pal = true; main.world.add_child(f); f.global_position = l[m[0].size()][0]; m[0].append(f)
	while m[0].size() > l.size(): m[0].pop_back().queue_free()
	for i in m[0].size(): m[0][i].aim_ = l[i][0]; m[0][i].turn_ = l[i][1]

# ---------- between computers ----------
func say_state() -> void:
	main.net.tell(["oss", mode, mode_t, hp, most, phase, grip, pos, yaw, lift, hand, stuck, imps.values().filter(func(f): return f.dying <= 0).map(func(f): return [f.id, f.position, f.rotation.y, f.post, f.hp]), posts], false)
func heard_state(from: int, m: Array) -> void:
	if not on: return
	if keeper == main.net.me and from > main.net.me and people(false).any(func(q): return q[0] == main.net.me): return # two of us thought so. The lower number has him
	keeper = from; heard = 0.0
	if mode != "end" or m[1] != "fight" and m[1] != "down": if mode != m[1]: mode = m[1]; mode_t = m[2]
	hp = m[3]; most = m[4]; phase = m[5]; grip = m[6]; stuck = m[11]; posts = m[13]; goal = {"pos": m[7], "yaw": m[8], "lift": m[9], "hand": m[10]}
	var there := {}
	for q in m[12]:
		there[q[0]] = true
		if not imps.has(q[0]): imp(q[0], q[1], q[4], q[3])
		var f: Fiend = imps[q[0]]; f.aim_ = q[1]; f.turn_ = q[2]; f.hp = q[4]
	for k in imps: if not there.has(k) and imps[k].dying <= 0: imps[k].dying = 0.5; boom(imps[k].position, 4, 4)
func follow_him(dt: float) -> void:
	if goal.is_empty(): return
	var k := 1.0 - exp(-dt * 12.0); pos = pos.lerp(goal.pos, k); yaw = lerp_angle(yaw, goal.yaw, k); lift = lerpf(lift, goal.lift, k)
	for i in 2: hand[i] = (hand[i] as Vector3).lerp(goal.hand[i], 1.0 - exp(-dt * 18.0))
func got(from: int, m: Array) -> void:
	match m[0]:
		"oss": heard_state(from, m)
		"ossact": if from == keeper: began(m[1], m[2])
		"osshurt": took(m[1], clampf(m[2], 0, 400)); if parts.has(m[1]): parts[m[1]].flash = 0.35
		"ossnip": nip(clampf(m[1], 0, 20))
		"ossfact":
			if not main.sites.state.has(m[1]): main.sites.state[m[1]] = {}
			main.sites.state[m[1]][m[2]] = m[3]
			if m[2] == "beaten" and not m[3] and on and mode == "gone": reset()
		"pals": put_pals(from, m[1])

# ---------- asking for him again ----------
func seek(c: Vector3, f: Vector3) -> Dictionary:
	if not on or mode != "gone" or not beaten(): return {}
	var to := global_transform * BOWL - c
	return {"what": "bowl", "say": "Burn 3 Demon Ash to call Ossify back"} if to.length() < 3.6 and to.normalized().dot(f) > 0.8 else {}
func call_back() -> void:
	if main.count("ash") < 3: main.say("You need 3 Demon Ash"); Kit.sfx("nope", -6); return
	main.give("ash", -3, false); fact("beaten", false); reset(); boom(BOWL, 16, 5); noise("tyrant", 6.0, 0.8); main.say("The eyes on the wall begin to turn")
	if not main.net.on: return
	keeper = main.net.me; tick = 0.0

# ---------- his bar ----------
func draw(h: Hud, W: float) -> void:
	if not bar() or main.mode == "dead": return
	var w := 560.0; var r := Rect2(W / 2 - w / 2, 58, w, 60)
	h.pane(Rect2(r.position - Vector2(34, 6), r.size + Vector2(68, 14)), 1, 30); h.glass("", Vector2(r.position.x + 6, 92), 34, "red", "s_ossify")
	h.text("Ossify", Vector2(r.position.x + 54, 74), 22, Color(1, 0.86, 0.55), false)
	var x0 := r.position.x + 54; var full := w - 62.0; var k := clampf(h.swell("oss", hp / most), 0, 1)
	h.draw_rect(Rect2(x0 - 2, 90, full + 4, 18), Color(0.05, 0.02, 0.04, 0.9)); h.draw_rect(Rect2(x0, 92, full * k, 14), Color(0.95, 0.16, 0.08) if mode != "down" else Color(1.0, 0.72, 0.2)); h.draw_rect(Rect2(x0, 92, full * k, 5), Color(1, 0.6, 0.45, 0.5))
	for i in [1, 2]: h.draw_rect(Rect2(x0 + full * i / 3.0 - 2, 88, 4, 22), Color(0.05, 0.02, 0.04))
	if mode == "down": h.text("Hit his eyes!", Vector2(W / 2 + 60, 74), 18, Color(1, 0.95, 0.6) if fmod(mode_t, 0.4) < 0.25 else Color(1, 0.6, 0.3))
	else:
		for i in 2: # what each hand can still take
			var q := Vector2(r.end.x - 214 + i * 108, 68); var j := 1 - i # his right is on your left
			h.draw_rect(Rect2(q, Vector2(96, 11)), Color(0.05, 0.02, 0.04, 0.9)); h.draw_rect(Rect2(q + Vector2(1.5, 1.5), Vector2(93 * grip[j] / GRIP, 8)), Color(1.0, 0.72, 0.25) if stuck[j] <= 0 else Color(1, 1, 0.75))
		h.text("Hands", Vector2(r.end.x - 250, 74), 14, Color(1, 0.86, 0.7))
