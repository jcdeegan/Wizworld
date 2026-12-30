class_name Yard extends Node3D
# Making a place your own: fences and gates, stone paths, lanterns, strings of lights, wallpaper, floor patterns, stained glass, ivy and chimney smoke.
# Fences, paths and lights are things (build.gd) with a "yard" part, which is saved and sent like the rest. Paper, glass and ivy belong to a wall or window.
# Every name and sentence is SUGGESTED, JC has not looked at them yet.
const LINES := {"fence": 2.0, "stonefence": 2.0, "pathstone": 1.0, "lightstring": 6.0} # drawn by dragging. How many steps one piece covers
const SETS := ["fencegate", "hanglamp", "stable"] # put down with a click, in their own way
const PAPERS := {"leafpaper": "paper_leaf", "starpaper": "paper_star", "stripepaper": "paper_stripe", "checkfloor": "tile_check", "swirlfloor": "tile_swirl", "herringfloor": "tile_herring"}
const FLOORS := ["checkfloor", "swirlfloor", "herringfloor"]
const GLASS := {"roseglass": "glass_rose", "moonglass": "glass_moon", "sunglass": "glass_sun"}
const KEEP := ["skin", "glass", "ivy", "age", "noivy"] # what a wall or window remembers
const REACH := 9.0
const HUES := [Color(1.0, 0.32, 0.26), Color(1.0, 0.78, 0.28), Color(0.35, 0.95, 0.45), Color(0.35, 0.65, 1.0), Color(0.95, 0.45, 0.95)]
const SMOKES := 6
var main: Node
var k := "" # what is being drawn right now
var pts := PackedVector3Array() # and through where
var ghost: MeshInstance3D
var beams := {} # window's node -> [mesh, last sun, what it lights]
var smoke := {} # hearth's node -> its puffs
var tick := 0.0
var slow := 0.0
var now := 0.0

static func mine(q: String) -> bool: return LINES.has(q) or q in SETS or PAPERS.has(q) or GLASS.has(q) or q == "ivycutting"
static func line(t: Dictionary) -> bool: return LINES.has(t.kind)
func ground(x: float, z: float) -> float: return main.land.y(x, z)

# ---------- what they look like in your hand ----------
static func model(g: Geo, q: String) -> bool:
	match q:
		"fence": rail_wood(g, [Vector3(-0.9, 0, 0), Vector3(0, 0, 0), Vector3(0.9, 0, 0)], 1)
		"stonefence": rail_stone(g, [Vector3(-0.8, 0, 0), Vector3(0.8, 0, 0)], 1)
		"fencegate": gate_posts(g); leaf(g, Vector3(-0.62, 0, 0))
		"pathstone": for i in 5: slab(g, [Vector3(-0.35, 0.03, -0.2), Vector3(0.3, 0.03, -0.3), Vector3(0.05, 0.03, 0.25), Vector3(-0.5, 0.03, 0.4), Vector3(0.6, 0.03, 0.3)][i], 0.27, i * 7 + 3, Callable())
		"hanglamp": lamp_model(g, Vector3.ZERO)
		"stable": Stable.model(g)
		"lightstring": bulbs(g, Vector3(-0.8, 0.9, 0), Vector3(0.8, 0.9, 0), 0.35)
		_: return false
	return true
static func rail_wood(g: Geo, l: Array, sd: int) -> void: # posts where the line bends and rails between
	var r := RandomNumberGenerator.new(); r.seed = sd
	for p in l:
		var tall := r.randf_range(1.02, 1.12); var lean := Vector3(r.randf_range(-0.03, 0.03), 0, r.randf_range(-0.03, 0.03))
		g.tube("bark", [p - Vector3(0, 0.35, 0), p + Vector3(0, tall, 0) + lean], [0.085, 0.07], 6, 2); g.tube("bark", [p + Vector3(0, tall, 0) + lean, p + Vector3(0, tall + 0.08, 0) + lean], [0.07, 0.005], 6, 0.3, Color(1.5, 1.35, 1.1))
	for i in l.size() - 1:
		var a: Vector3 = l[i]; var b: Vector3 = l[i + 1]
		for y in [0.38, 0.82]:
			var u := a + Vector3(0, y + r.randf_range(-0.04, 0.04), 0); var v := b + Vector3(0, y + r.randf_range(-0.04, 0.04), 0)
			g.box("planks", (u + v) / 2, Vector3(0.05, 0.13, u.distance_to(v) + 0.1), Basis.looking_at((v - u).normalized(), Vector3.UP).get_euler(), Color.WHITE * r.randf_range(0.88, 1.06), 2)
static func rail_stone(g: Geo, l: Array, sd: int) -> void: # dry stone: rows of rough blocks, flat ones on top
	var r := RandomNumberGenerator.new(); r.seed = sd
	for i in l.size() - 1:
		var a: Vector3 = l[i]; var b: Vector3 = l[i + 1]; var far := Vector2(b.x - a.x, b.z - a.z).length(); var yaw := atan2(-(b.z - a.z), b.x - a.x)
		for row in 3:
			var n := maxi(roundi(far / 0.55), 1)
			for j in n + (row % 2):
				var f := clampf((j + (0.0 if row % 2 else 0.5)) / n, 0.0, 1.0); var s := far / n
				g.box("rock", a.lerp(b, f) + Vector3(0, -0.05 + row * 0.27, 0), Vector3(s * r.randf_range(0.92, 1.12), 0.31, 0.46 - row * 0.05 + r.randf_range(-0.04, 0.04)), Vector3(0, yaw + r.randf_range(-0.07, 0.07), r.randf_range(-0.05, 0.05)), Color.WHITE * r.randf_range(0.82, 1.12), 1.3)
		var m := maxi(roundi(far / 0.8), 1)
		for j in m: g.box("rock", a.lerp(b, (j + 0.5) / m) + Vector3(0, 0.69, 0), Vector3(far / m * 1.02, 0.13, 0.52), Vector3(0, yaw + r.randf_range(-0.04, 0.04), atan2(b.y - a.y, far) + r.randf_range(-0.03, 0.03)), Color.WHITE * r.randf_range(1.0, 1.2), 1.3)
static func gate_posts(g: Geo) -> void:
	for x in [-0.7, 0.7]: g.tube("bark", [Vector3(x, -0.35, 0), Vector3(x, 1.32, 0)], [0.11, 0.09], 7, 2); g.ball("bark", Vector3(x, 1.38, 0), Vector3(0.1, 0.1, 0.1), 4, 6, 0, 1, 1, Color(1.5, 1.3, 1.05))
static func leaf(g: Geo, o: Vector3) -> void: # the part that swings. o is its hinge
	for y in [0.28, 0.86]: g.box("planks", o + Vector3(0.62, y, 0), Vector3(1.2, 0.12, 0.05), Vector3.ZERO, Color(0.92, 0.9, 0.88), 2)
	for i in 6: g.box("planks", o + Vector3(0.1 + i * 0.208, 0.58 + 0.07 * sin(i * PI / 5.0), 0.045), Vector3(0.13, 0.92 + 0.14 * sin(i * PI / 5.0), 0.04), Vector3.ZERO, Color.WHITE * (1.06 if i % 2 else 0.96), 2)
	g.box("planks", o + Vector3(0.62, 0.57, -0.04), Vector3(1.22, 0.1, 0.035), Vector3(0, 0, 0.46), Color(0.85, 0.82, 0.8), 2); g.ball("iron", o + Vector3(1.12, 0.72, 0.09), Vector3.ONE * 0.05, 3, 5, 0, 1, 1, Color(2.2, 1.9, 1.2))
	for y in [0.28, 0.86]: g.box("iron", o + Vector3(0.1, y, 0.03), Vector3(0.24, 0.05, 0.05), Vector3.ZERO, Color(1.4, 1.4, 1.5))
static func slab(g: Geo, p: Vector3, size: float, sd: int, y: Callable) -> void: # one flat stone that follows the ground
	var r := RandomNumberGenerator.new(); r.seed = sd
	var rim := []; var n := r.randi_range(5, 7); var c := Color.WHITE * r.randf_range(0.85, 1.25); var o := r.randf() * TAU
	for i in n:
		var q := p + Vector3(cos(o + TAU * i / n), 0, sin(o + TAU * i / n)) * size * r.randf_range(0.82, 1.1)
		if y.is_valid(): q.y = y.call(q.x, q.z) + 0.05
		rim.append(q)
	var top := p
	if y.is_valid(): top.y = maxf(y.call(p.x, p.z) + 0.07, rim.reduce(func(a, q): return a + q.y / n, 0.0) + 0.012)
	for i in n:
		var a: Vector3 = rim[i]; var b: Vector3 = rim[(i + 1) % n]
		g.tri("rock", top, a, b, Vector2(p.x, p.z), Vector2(a.x, a.z), Vector2(b.x, b.z), p - Vector3(0, 9, 0), c)
		g.quad("rock", a, b, b - Vector3(0, 0.16, 0), a - Vector3(0, 0.16, 0), p, Vector2(0.3, 0.1), c * 0.6)
static func lamp_model(g: Geo, o: Vector3) -> void: # hangs from o
	g.tube("iron", [o, o - Vector3(0, 0.22, 0)], [0.012, 0.012], 4, 1, Color(1.4, 1.3, 1.2)); g.tube("iron", [o - Vector3(0, 0.2, 0), o - Vector3(0, 0.32, 0)], [0.02, 0.17], 6, 0.4, Color(1.5, 1.3, 1.1)); g.tube("iron", [o - Vector3(0, 0.66, 0), o - Vector3(0, 0.71, 0)], [0.15, 0.13], 6, 0.3, Color(1.4, 1.2, 1.0))
	g.cap("iron", o - Vector3(0, 0.71, 0), 0.13, 6, o); g.ball("white*glow", o - Vector3(0, 0.49, 0), Vector3(0.125, 0.165, 0.125), 4, 6, 0, 1, 1, Color(1.5, 1.0, 0.45))
	for i in 4: var a := TAU * (i + 0.5) / 4; var d := Vector3(cos(a), 0, sin(a)); g.tube("iron", [o + d * 0.15 - Vector3(0, 0.32, 0), o + d * 0.14 - Vector3(0, 0.67, 0)], [0.014, 0.014], 3, 1, Color(1.5, 1.3, 1.1))
static func hang(a: Vector3, b: Vector3, sag: float, f: float) -> Vector3: return a.lerp(b, f) - Vector3(0, sin(f * PI) * sag, 0)
static func bulbs(g: Geo, a: Vector3, b: Vector3, sag: float) -> void:
	var far := a.distance_to(b); var n := maxi(ceili(far / 0.42), 3); var rope := []
	for i in n + 1: rope.append(hang(a, b, sag, float(i) / n))
	g.tube("bark", rope, rope.map(func(_q): return 0.012), 3, 6, Color(0.6, 0.6, 0.55))
	for i in range(1, n):
		var p: Vector3 = rope[i]
		g.tube("iron", [p, p - Vector3(0, 0.05, 0)], [0.018, 0.024], 4, 1); g.ball("bulb%d*glow" % (i % 5), p - Vector3(0, 0.1, 0), Vector3(0.045, 0.062, 0.045), 4, 5)

# ---------- drawing with the mouse ----------
func say_no(s: String) -> void: main.say(s); Kit.sfx("nope", -10)
func use(alt: bool) -> bool: # main asks before anything else. True: it was ours
	var q: String = main.hand
	if not mine(q): return false
	if PAPERS.has(q): paper(q, alt); return true
	if GLASS.has(q): glaze(q, alt); return true
	if alt: return false
	if q == "ivycutting": cutting(); return true
	if q == "fencegate": put_gate(); return true
	if q == "hanglamp": put_lamp(); return true
	if q == "stable": main.stable.put(); return true
	start(q); return true
func spot(q: String) -> Dictionary: # where a line may go
	var h: Dictionary = main.aim(REACH if q != "lightstring" else 14.0, 1 | 4 if q != "lightstring" else 1 | 2 | 4)
	if not h or h.collider.has_meta("temp"): return {}
	if main.sites.deck_of(h.collider) != Sites.NONE: return {}
	if q != "lightstring" and h.normal.y < 0.6: return {}
	if q == "pathstone" and h.position.y > ground(h.position.x, h.position.z) + 0.25: return {}
	if q != "lightstring" and h.position.y < 0.15: return {}
	return h
func snap_end(p: Vector3) -> Vector3: # fences meet
	for t in main.build.things:
		if t.kind in ["fence", "stonefence"]:
			for e in [t.yard.pts[0], t.yard.pts[-1]]: if (t.p + e).distance_to(p) < 0.9: return t.p + e
		elif t.kind == "fencegate":
			for x in [-0.7, 0.7]: var e: Vector3 = t.p + Basis(Vector3.UP, t.rot) * Vector3(x, 0, 0); if e.distance_to(p) < 0.8: return e
	return p
func start(q: String) -> void:
	var h := spot(q)
	if not h: say_no({"lightstring": "Aim at what the string should hang from", "pathstone": "Paths lie on the ground"}.get(q, "Aim at the ground")); return
	k = q; pts = PackedVector3Array([snap_end(h.position) if q in ["fence", "stonefence"] else (h.position + h.normal * 0.04 if q == "lightstring" else h.position)]); Kit.sfx("click")
	main.tip("yard_" + ("light" if q == "lightstring" else "line"), "Keep holding, and let go where the string should end" if q == "lightstring" else "Keep holding and look or walk along. Let go to finish. Right click: never mind")
func cancel() -> void: k = ""; pts = PackedVector3Array(); if ghost: ghost.queue_free(); ghost = null
func drawn() -> float:
	var far := 0.0
	for i in pts.size() - 1: far += Vector2(pts[i + 1].x - pts[i].x, pts[i + 1].z - pts[i].z).length() if k != "lightstring" else pts[i].distance_to(pts[i + 1])
	return far
func price() -> int: return maxi(ceili(drawn() / LINES[k] - 0.05), 1)
func drag() -> void: # every frame while the button is down
	if main.hand != k or main.mode != "play" or main.count(k) < 1: cancel(); return
	var h := spot(k)
	if h:
		var p: Vector3 = h.position
		if k == "lightstring":
			p += h.normal * 0.04
			if pts.size() < 2: pts.append(p)
			elif pts[0].distance_to(p) < 14.0: pts[1] = p
		elif pts[-1].distance_to(p) > 0.45 and pts[-1].distance_to(p) < 12.0:
			pts.append(p)
			if price() > main.count(k): pts.remove_at(pts.size() - 1); main.say("That is all you have", 1.0)
	show_ghost()
func show_ghost() -> void:
	if not ghost:
		ghost = Kit.show_mesh(null, self); var m := ShaderMaterial.new(); m.shader = load("res://shaders/ghost.gdshader"); ghost.material_override = m
	if pts.size() < 2: ghost.mesh = null; return
	var g := Geo.new(); shape(g, k, Array(tidy(k, pts)), 1)
	ghost.mesh = g.mesh(); var ok: bool = price() <= main.count(k) and drawn() > 0.7
	ghost.material_override.set_shader_parameter("tint", Color(0.4, 0.9, 1.0) if ok else Color(1.0, 0.25, 0.2))
func tidy(q: String, l: PackedVector3Array) -> PackedVector3Array:
	if q == "lightstring" or l.size() < 2: return l
	var s: PackedVector3Array = main.build.simplify(l, 0.35 if q != "pathstone" else 0.25)
	if q in ["fence", "stonefence"]:
		s[-1] = snap_end(s[-1])
		if s.size() > 3 and s[0].distance_to(s[-1]) < 1.3: s[-1] = s[0] # you came round
	return s
func finish() -> void: # you let go
	var q := k; var l := tidy(k, pts); var cost := price(); var far := drawn(); cancel()
	if far < 0.7 or l.size() < 2: main.say("Hold the button and drag"); return
	if main.count(q) < cost: say_no("That needs %d. You have %d" % [cost, main.count(q)]); return
	if q == "lightstring" and l[0].distance_to(l[1]) > 14.0: say_no("The string is not that long"); return
	main.give(q, -cost, false); lay(q, l, cost)
	Kit.sfx({"fence": "wall", "stonefence": "wall", "pathstone": "clack", "lightstring": "twinkle"}[q], -2, 1.1); main.herd.startle(l[0], 1.4)
	if q == "pathstone": main.tip("path", "You walk faster on a path")
func lay(q: String, l: Array, cost: int) -> Dictionary: # l is in the world
	var o: Vector3 = l[0]; var t: Dictionary = main.build.add_thing(q, o, 0.0)
	t.yard = {"pts": PackedVector3Array(l.map(func(p): return p - o)), "n": cost, "up": q != "lightstring" and l.any(func(p): return p.y > ground(p.x, p.z) + 0.25)}
	dress(t); return t

# ---------- putting them there ----------
func along(l: Array, step: float) -> Array: # evenly, but always through the corners
	var out := [l[0]]
	for i in l.size() - 1:
		var n := maxi(roundi(Vector2(l[i + 1].x - l[i].x, l[i + 1].z - l[i].z).length() / step), 1)
		for j in n: out.append((l[i] as Vector3).lerp(l[i + 1], float(j + 1) / n))
	return out
func rest(p: Vector3, up: bool) -> Vector3: return p if up and p.y > ground(p.x, p.z) + 0.25 else Vector3(p.x, ground(p.x, p.z), p.z)
func shape(g: Geo, q: String, l: Array, sd: int, up := false) -> Array: # draws it round the world's zero, and says where its posts stand
	if q == "lightstring": bulbs(g, l[0], l[1], (l[0] as Vector3).distance_to(l[1]) * 0.09); return l
	var a := along(l, 1.7 if q == "fence" else (1.2 if q == "stonefence" else 0.62)).map(func(p): return rest(p, up))
	match q:
		"fence": rail_wood(g, a, sd)
		"stonefence": rail_stone(g, a, sd)
		"pathstone":
			for i in a.size():
				var way: Vector3 = (a[mini(i + 1, a.size() - 1)] - a[maxi(i - 1, 0)]) * Vector3(1, 0, 1); way = way.normalized(); var side := Vector3(-way.z, 0, way.x)
				for j in 3: slab(g, a[i] + side * (j - 1) * 0.47 + way * (0.14 if j == 1 else -0.08) * (1 if i % 2 else -1), 0.27 + 0.04 * ((i * 5 + j * 3) % 3), sd + i * 3 + j, ground)
	return a
func dress(t: Dictionary) -> void: # after placing, loading or a change in the ground
	stale = -1
	if not t.has("yard"): return
	var y: Dictionary = t.yard; var g := Geo.new()
	if t.kind == "lightstring" or t.kind == "hanglamp" and y.on != "post" or y.get("up", false): t.up = true # it does not go up and down with the land
	if t.kind == "hearth":
		for f in t.node.get_children(): if f is MeshInstance3D and f.mesh is QuadMesh: f.visible = not y.get("out", false)
		return
	for q in t.node.get_children(): q.queue_free()
	if t.kind == "stable": main.stable.dress(t); return
	if t.kind == "fencegate":
		gate_posts(g); Kit.show_mesh(g.mesh(), t.node); var l := Geo.new(); leaf(l, Vector3.ZERO); t.leaf = Kit.show_mesh(l.mesh(), t.node, Vector3(-0.62, 0, 0))
		for x in [-0.7, 0.7]: solid(t, Vector3(x, 0.6, 0), Vector3(0.18, 1.3, 0.18), Vector3.ZERO)
		t.bar = solid(t, Vector3(0, 0.6, 0), Vector3(1.24, 1.2, 0.14), Vector3.ZERO); swing(t, true); return
	if t.kind == "hanglamp":
		match y.on:
			"post":
				g.tube("bark", [Vector3(0, -0.3, 0), Vector3(0, 2.35, 0)], [0.1, 0.07], 6, 3); g.box("rock", Vector3(0, 0.05, 0), Vector3(0.42, 0.22, 0.42), Vector3(0, 0.3, 0), Color.WHITE, 1.3); g.tube("bark", [Vector3(0, 2.2, 0), Vector3(0, 2.32, 0.28), Vector3(0, 2.26, 0.56)], [0.05, 0.045, 0.035], 5, 1); g.tube("bark", [Vector3(0, 1.85, 0), Vector3(0, 2.28, 0.3)], [0.03, 0.03], 4, 1)
				solid(t, Vector3(0, 1.1, 0), Vector3(0.24, 2.4, 0.24), Vector3.ZERO)
			"wall": g.box("iron", Vector3(0, 0, 0.02), Vector3(0.12, 0.3, 0.04), Vector3.ZERO, Color(1.4, 1.3, 1.2)); g.tube("iron", [Vector3(0, 0.05, 0), Vector3(0, 0.16, 0.2), Vector3(0, 0.12, 0.36)], [0.025, 0.022, 0.018], 4, 1, Color(1.5, 1.4, 1.3))
		var o := lamp_at(y.on); lamp_model(g, o + Vector3(0, 0.71, 0) - Vector3(0, 0.22, 0)); Kit.show_mesh(g.mesh(), t.node); solid(t, o, Vector3(0.36, 0.56, 0.36), Vector3.ZERO); return
	var l := Array(y.pts).map(func(p): return t.node.position + p); var posts := shape(g, t.kind, l, absi(hash(y.pts)) % 9999, y.get("up", false))
	t.posts = posts; y.erase("sum"); t.sum = sum(posts)
	var m := Kit.show_mesh(g.mesh({"plane": 1.0, "lift": 1.0} if t.kind == "pathstone" else {}), t.node); m.top_level = true; m.global_transform = Transform3D()
	if t.kind in ["fence", "stonefence"]:
		var tall := 1.18 if t.kind == "fence" else 0.86
		for i in posts.size() - 1:
			var a: Vector3 = posts[i] - t.node.position; var b: Vector3 = posts[i + 1] - t.node.position
			solid(t, (a + b) / 2 + Vector3(0, tall / 2, 0), Vector3(0.14 if t.kind == "fence" else 0.46, tall, a.distance_to(b)), Basis.looking_at((b - a).normalized(), Vector3.UP).get_euler())
	elif t.kind == "lightstring": # something for the take-down tool to find
		for i in 4:
			var a: Vector3 = hang(l[0], l[1], l[0].distance_to(l[1]) * 0.09, i / 4.0) - t.node.position; var b: Vector3 = hang(l[0], l[1], l[0].distance_to(l[1]) * 0.09, (i + 1) / 4.0) - t.node.position
			if a.distance_to(b) > 0.05: solid(t, (a + b) / 2 - Vector3(0, 0.06, 0), Vector3(0.12, 0.16, a.distance_to(b)), Basis.looking_at((b - a).normalized(), Vector3.UP if absf((b - a).normalized().y) < 0.99 else Vector3.RIGHT).get_euler())
		t.node.collision_layer = 32 # you walk through it
func solid(t: Dictionary, p: Vector3, s: Vector3, turn: Vector3) -> CollisionShape3D:
	var cs := CollisionShape3D.new(); cs.shape = BoxShape3D.new(); cs.shape.size = s; cs.position = p; cs.rotation = turn; t.node.add_child(cs); return cs
func sum(posts: Array) -> float: return posts.reduce(func(a, p): return a + ground(p.x, p.z), 0.0)

var rails := [] # every fence and shut gate as a flat line, for anything on legs
var stale := -1
func fenced(from: Vector3, to: Vector3, r: float) -> bool: # would this step go through a fence?
	if stale != main.build.things.size():
		stale = main.build.things.size(); rails.clear()
		for t in main.build.things:
			if t.has("posts") and t.kind in ["fence", "stonefence"]: for i in t.posts.size() - 1: rails.append([Vector2(t.posts[i].x, t.posts[i].z), Vector2(t.posts[i + 1].x, t.posts[i + 1].z), t.posts[i].y])
			elif t.kind == "fencegate" and t.has("yard") and not t.yard.open: var w: Vector3 = Basis(Vector3.UP, t.rot) * Vector3(0.8, 0, 0); rails.append([Vector2(t.p.x - w.x, t.p.z - w.z), Vector2(t.p.x + w.x, t.p.z + w.z), t.p.y])
	if rails.is_empty(): return false
	var a := Vector2(from.x, from.z); var b := Vector2(to.x, to.z)
	for l in rails:
		if absf(l[0].x - a.x) > 6.0 or absf(l[0].y - a.y) > 6.0 or absf(l[2] - from.y) > 1.6: continue
		var d := Geometry2D.get_closest_point_to_segment(b, l[0], l[1]).distance_to(b)
		if d < r and d < Geometry2D.get_closest_point_to_segment(a, l[0], l[1]).distance_to(a) or Geometry2D.segment_intersects_segment(a, b, l[0], l[1]) != null: return true
	return false

# ---------- gates ----------
func on_fence(h: Dictionary) -> Dictionary: return h.collider.get_meta("thing") if h and h.collider.has_meta("thing") and h.collider.get_meta("thing").kind in ["fence", "stonefence"] else {}
func put_gate() -> void:
	var h: Dictionary = main.aim(REACH, 1 | 4); var f := on_fence(h)
	if not f:
		h = spot("fence")
		if not h: say_no("Aim at a fence, or at the ground"); return
		main.give("fencegate", -1); var t: Dictionary = main.build.add_thing("fencegate", h.position, main.player.yaw + main.turn); t.yard = {"open": false}; dress(t); Kit.sfx("wall", -3, 1.2); return
	var l: Array = Array(f.yard.pts).map(func(p): return f.p + p) # cut the fence open there
	var best := 1e9; var at_ := 0.0; var run := 0.0; var way := Vector3.RIGHT; var mid := Vector3.ZERO; var all := 0.0
	for i in l.size() - 1:
		var a := Vector2(l[i].x, l[i].z); var b := Vector2(l[i + 1].x, l[i + 1].z); var c := Geometry2D.get_closest_point_to_segment(Vector2(h.position.x, h.position.z), a, b); var d := c.distance_to(Vector2(h.position.x, h.position.z)); var seg := a.distance_to(b)
		if d < best and seg > 1.5:
			var s := clampf(a.distance_to(c), 0.72, seg - 0.72); best = d; at_ = run + s; way = Vector3(b.x - a.x, 0, b.y - a.y).normalized(); mid = (l[i] as Vector3).lerp(l[i + 1], s / seg)
		run += seg
	all = run
	if best > 2.0: say_no("That piece of fence is too short for a gate"); return
	var one := part(l, 0.0, at_ - 0.7); var two := part(l, at_ + 0.7, all); var n: int = f.yard.n; var kind_: String = f.kind
	main.build.drop_thing(f); main.give("fencegate", -1)
	if one.size() > 1: lay(kind_, one, roundi(n * at_ / all))
	if two.size() > 1: lay(kind_, two, n - roundi(n * at_ / all))
	var t: Dictionary = main.build.add_thing("fencegate", rest(mid, f.yard.get("up", false)), atan2(-way.z, way.x)); t.yard = {"open": false}; dress(t); Kit.sfx("wall", -3, 1.2)
func part(l: Array, from: float, to: float) -> Array: # the stretch of a line between two distances
	var out := []; var run := 0.0
	if to - from < 0.35: return out
	for i in l.size() - 1:
		var seg := Vector2(l[i + 1].x - l[i].x, l[i + 1].z - l[i].z).length()
		if seg < 0.01: continue
		var a := maxf(from, run); var b := minf(to, run + seg)
		if b - a > 0.02:
			if out.is_empty(): out.append((l[i] as Vector3).lerp(l[i + 1], (a - run) / seg))
			out.append((l[i] as Vector3).lerp(l[i + 1], (b - run) / seg))
		run += seg
	return out
func swing(t: Dictionary, at_once := false) -> void:
	var to := -1.7 if t.yard.open else 0.0; t.bar.disabled = t.yard.open
	if at_once: t.leaf.rotation.y = to
	else: create_tween().tween_property(t.leaf, "rotation:y", to, 0.35)
func turn_gate(t: Dictionary) -> void: t.yard.open = not t.yard.open; stale = -1; swing(t); Kit.sfx("door", -2, 1.25, t.p, main.player.position)
func turn_hearth(t: Dictionary) -> void:
	if not t.has("yard"): t.yard = {"out": false}
	t.yard.out = not t.yard.out; dress(t); Kit.sfx("hiss" if t.yard.out else "fire", -6, 1.0, t.p, main.player.position)
static func lit(t: Dictionary) -> bool: return not t.get("yard", {}).get("out", false)

# ---------- lanterns ----------
static func lamp_at(on: String) -> Vector3: return Vector3(0, 1.77, 0.56) if on == "post" else (Vector3(0, -0.37, 0.36) if on == "wall" else Vector3(0, -0.49, 0))
func put_lamp() -> void:
	var h: Dictionary = main.aim(REACH, 1 | 2 | 4)
	if not h or h.collider.has_meta("temp") or main.sites.deck_of(h.collider) != Sites.NONE: say_no("Aim at a ceiling, a wall, a branch or the ground"); return
	var on := "roof" if h.normal.y < -0.3 else ("post" if h.normal.y > 0.6 else "wall"); var turn_: float = atan2(h.normal.x, h.normal.z) if on == "wall" else main.player.yaw + main.turn + PI * 0.5
	if on == "wall" and h.position.y < ground(h.position.x, h.position.z) + 0.8: say_no("A little higher"); return
	main.give("hanglamp", -1); var t: Dictionary = main.build.add_thing("hanglamp", h.position + (h.normal * 0.02 if on != "post" else Vector3.ZERO), turn_); t.yard = {"on": on}; dress(t); Kit.sfx("clang", -14, 1.6)
func lamps() -> Array:
	var out := []; var eye: Vector3 = main.view.get_camera_3d().global_position if main.view.get_camera_3d() else Vector3.ZERO; var flick := 1.0 + sin(now * 7.0) * 0.04 + sin(now * 17.0) * 0.03
	var dim: float = 1.0 if main.is_night() else 0.45
	for t in main.build.things:
		if not t.has("yard") or t.node.position.distance_to(eye) > 60.0: continue
		if t.kind == "hanglamp": out.append([t.node.global_transform * lamp_at(t.yard.on), Color(1.15, 0.7, 0.32) * flick * dim, 11.0])
		elif t.kind == "lightstring": out.append([hang(t.node.position, t.node.position + t.yard.pts[1], t.yard.pts[1].length() * 0.09 + 0.15, 0.5), Color(0.95, 0.68, 0.5) * dim * 0.9, 6.0 + t.yard.pts[1].length() * 0.4])
	return out

# ---------- paper, floors and glass ----------
func faced(h: Dictionary) -> String: # which side of the slab you are looking at
	var p: Dictionary = h.collider.get_meta("piece"); var a := Vector3.ZERO; var b := Vector3.ZERO
	for v in p.a: a += v / p.a.size()
	for v in p.b: b += v / p.b.size()
	return "a" if (a - b).dot(h.normal) > 0 else "b"
func paper(q: String, alt: bool) -> void:
	var h: Dictionary = main.aim(12, 4); var p: Dictionary = h.collider.get_meta("piece") if h and h.collider.has_meta("piece") else {}
	if not p or not p.kind in ["wall", "gable", "floor", "roof"]: say_no("Aim at a floor you built" if q in FLOORS else "Aim at a wall you built"); return
	if (p.kind == "floor") != (q in FLOORS): say_no("That one is for floors" if q in FLOORS else "That one is for walls"); return
	var s := faced(h); var skin: Dictionary = p.get("skin", {}).duplicate()
	if alt:
		if not skin.has(s): main.say("Nothing to peel off here"); return
		main.build.remember({skin[s]: -1}); main.give(skin[s], 1, false); skin.erase(s)
	else:
		if skin.get(s, "") == q: return
		var due := {q: 1}
		if skin.has(s): due[skin[s]] = -1; main.give(skin[s], 1, false)
		main.build.remember(due)
		main.give(q, -1, false); skin[s] = q; main.tip("peel", "Right click peels it off again")
	p.skin = skin; main.build.draw_piece(p); Kit.sfx("page", -2, 0.8)
func glaze(q: String, alt: bool) -> void:
	var h: Dictionary = main.aim(12, 4); var p: Dictionary = h.collider.get_meta("piece") if h and h.collider.has_meta("piece") else {}
	if not p or p.kind != "window": say_no("Aim at a window you built"); return
	var was: String = p.get("glass", "")
	if alt and was == "" or not alt and was == q: return
	var due := {} if alt else {q: 1}
	if was != "": due[was] = -1; main.give(was, 1, false)
	main.build.remember(due)
	if alt: p.erase("glass")
	else: main.give(q, -1, false); p.glass = q; main.tip("glass", "When the sun shines through it, the colors land on your floor")
	main.build.draw_piece(p); Kit.sfx("chime", -6, 1.2)
func beam(p: Dictionary) -> void: # where the light of a window lands
	var b: Array = beams.get(p.node, [null, Vector3.ZERO, ""]); var sun: Vector3 = main.sun_at
	var strong: float = 0.0 if main.is_night() else clampf(sin((main.clock - 0.21) / 0.59 * PI) * 2.2, 0.0, 1.0) * clampf(main.living.look[2], 0.15, 1.0)
	if b[1].distance_to(sun) < 0.004 and b[2] == p.glass and b[0]: b[0].material_override.set_shader_parameter("power", strong); return
	if b[0]: b[0].queue_free(); b[0] = null
	b[1] = sun; b[2] = p.glass; beams[p.node] = b
	if strong <= 0.02: return
	var c := []; var mid := Vector3.ZERO
	for i in 4: c.append((p.a[i] + p.b[i]) / 2.0); mid += c[i] / 4.0
	var n: Vector3 = (c[1] - c[0]).cross(c[3] - c[0]).normalized()
	if absf(n.dot(sun)) < 0.08 or main.ray(mid + sun * 0.35, mid + sun * 40.0, 1 | 4): return # it does not reach this window
	var h: Dictionary = main.ray(mid - sun * 0.35, mid - sun * 16.0, 1 | 4)
	if not h: return
	var flat := Plane(h.normal, h.position + h.normal * 0.03); var land_ := []
	for q in c:
		var x = flat.intersects_ray(q, -sun)
		if x == null or x.distance_to(q) > 20.0: return
		land_.append(x)
	var g := SurfaceTool.new(); g.begin(Mesh.PRIMITIVE_TRIANGLES); var uv := [Vector2(0, 1), Vector2(1, 1), Vector2(1, 0), Vector2(0, 0)]
	for i in [0, 1, 2, 0, 2, 3]: g.set_uv(uv[i]); g.set_color(Color(1, 1, 1, 1)); g.add_vertex(land_[i])
	for i in 4: # the light in the air
		var j := (i + 1) % 4
		for q in [[c[i], uv[i], 0.16], [c[j], uv[j], 0.16], [land_[j], uv[j], 0.03], [c[i], uv[i], 0.16], [land_[j], uv[j], 0.03], [land_[i], uv[i], 0.03]]: g.set_uv(q[1]); g.set_color(Color(1, 1, 1, q[2])); g.add_vertex(q[0])
	var m := ShaderMaterial.new(); m.shader = load("res://shaders/beam.gdshader"); m.set_shader_parameter("tex", Kit.tex(GLASS[p.glass])); m.set_shader_parameter("power", strong)
	b[0] = Kit.show_mesh(g.commit(), self, Vector3.ZERO); b[0].material_override = m; b[0].visibility_range_end = 60.0

# ---------- ivy ----------
func wall_out(p: Dictionary) -> String: # the side that looks outdoors, or nothing
	if p.kind != "wall": return ""
	var a: Vector3 = (p.a[0] + p.a[1]) / 2; var b: Vector3 = (p.b[0] + p.b[1]) / 2; var o := (a - b).normalized() * 0.5; var low := minf(p.a[0].y, p.a[1].y)
	if low > ground(a.x, a.z) + 0.8: return "" # it climbs from the ground
	var ina := within(a + o); var inb := within(b - o)
	return "" if ina and inb else ("b" if ina else "a")
func within(q: Vector3) -> bool:
	for r in main.build.rooms:
		var f := PackedVector2Array()
		for v in r.top: f.append(Vector2(v.x, v.z))
		if absf(q.y - r.top[0].y) < 5.0 and Geometry2D.is_point_in_polygon(Vector2(q.x, q.z), f): return true
	return false
func vine(p: Dictionary) -> void: # draws what has grown
	if p.has("leaves") and is_instance_valid(p.leaves): p.leaves.queue_free()
	p.erase("leaves"); var much: float = snappedf(p.get("ivy", 0.0), 0.1); p.drew = much
	if much < 0.05 or not p.node: return
	var s := wall_out(p)
	if s == "": return
	var f: PackedVector3Array = p[s]; var o: Vector3 = ((f[0] + f[1]) - (p["b" if s == "a" else "a"][0] + p["b" if s == "a" else "a"][1])).normalized(); var u: Vector3 = f[1] - f[0]; var far := u.length(); u /= far; var tall: float = (f[3].y - f[0].y + f[2].y - f[1].y) / 2
	if far < 0.3 or tall < 0.3: return
	var r := RandomNumberGenerator.new(); r.seed = hash([f[0].snapped(Vector3.ONE * 0.1), 5]); var g := Geo.new(); var n := int(far * tall * 5.0)
	for i in n:
		var x := r.randf(); var y := pow(r.randf(), 1.3); var size := r.randf_range(0.42, 0.85); var hue := r.randf_range(0.72, 1.08); var lift := r.randf_range(0.03, 0.12); var need := y * 0.85 + 0.25 * absf(sin(x * far * 1.7 + r.seed % 7)) * y
		if need > much: continue
		size *= clampf((much - need) * 5.0 + 0.4, 0.4, 1.0)
		var c := f[0].lerp(f[1], x).lerp(f[3].lerp(f[2], x), minf(y, 0.94)) + o * lift; var w := u * size * 0.5; var v := Vector3(0, size * 0.5, 0)
		g.quad("leaf_oak", c - w - v, c + w - v + o * 0.08, c + w + v, c - w + v + o * 0.08, c - o, Vector2.ONE, Color(0.62, 0.95, 0.55) * hue)
	for i in maxi(int(far * 0.9), 1): # stems
		var x := (i + r.randf_range(0.2, 0.8)) / maxi(int(far * 0.9), 1); var top := much * r.randf_range(0.6, 0.95); var l := []
		for j in 4: l.append(f[0].lerp(f[1], clampf(x + r.randf_range(-0.03, 0.03) * j, 0.02, 0.98)).lerp(f[3].lerp(f[2], x), top * j / 3.0) + o * 0.02)
		g.tube("bark", l, [0.035, 0.026, 0.018, 0.008], 4, 3)
	if g.parts: p.leaves = Kit.show_mesh(g.mesh(), p.node, Vector3.ZERO, 95.0)
func grow(part_: float) -> void: # part of a day. Walls older than three days get ivy, unless you ever pulled it off
	for p in main.build.pieces:
		if p.kind != "wall" or p.get("noivy", false): continue
		p.age = p.get("age", 0.0) + part_
		if p.get("ivy", 0.0) >= 1.0: continue
		if p.get("ivy", 0.0) <= 0.0:
			if p.age < 3.0 or p.a[0].distance_squared_to(main.player.position) < 9.0 or int(absf(p.a[0].x * 7 + p.a[0].z * 13)) % 3 or main.land.biome(p.a[0].x, p.a[0].z) in [Biomes.HELL] or wall_out(p) == "": continue # a wall here and there
			p.ivy = 0.05
		p.ivy = minf(p.ivy + part_ * (0.35 if p.age < 0.0 else 0.12), 1.0)
		if absf(snappedf(p.ivy, 0.1) - p.get("drew", 0.0)) > 0.05: vine(p)
func cutting() -> void:
	var h: Dictionary = main.aim(6, 4); var p: Dictionary = h.collider.get_meta("piece") if h and h.collider.has_meta("piece") else {}
	if not p or wall_out(p) == "": say_no("Aim at the outside of a wall that stands on the ground"); return
	if p.get("ivy", 0.0) > 0.0: main.say("Ivy already grows there"); return
	main.give("ivycutting", -1); p.erase("noivy"); p.ivy = 0.25; p.age = -30.0; vine(p); Kit.sfx("grow", -6, 1.2); main.tip("ivy", "It climbs a little every day. Hit it with your staff to clear it")
func trim(p: Dictionary) -> bool: # a whack takes it off for good
	if p.get("ivy", 0.0) < 0.05: return false
	var c: Vector3 = (p.a[0] + p.a[2]) / 2; main.magic.burst(c, Color(0.45, 0.75, 0.35), 18, 3.0); main.give("ivycutting" if p.ivy > 0.4 else "fiber", 1); p.ivy = 0.0; p.noivy = true; vine(p); Kit.sfx("crunch", -6, 1.3); main.tip("noivy", "It will not come back unless you plant a cutting"); return true

# ---------- paths ----------
func path_at(p: Vector3, wide := 0.85) -> Dictionary:
	for t in main.build.things:
		if t.kind != "pathstone" or t.p.distance_to(p) > 70.0: continue
		for i in t.yard.pts.size() - 1:
			var a: Vector3 = t.node.position + t.yard.pts[i]; var b: Vector3 = t.node.position + t.yard.pts[i + 1]
			if Geometry2D.get_closest_point_to_segment(Vector2(p.x, p.z), Vector2(a.x, a.z), Vector2(b.x, b.z)).distance_to(Vector2(p.x, p.z)) < wide and absf(p.y - ground(p.x, p.z)) < 0.7: return t
	return {}
var on_path := false # looked up a few times a second

# ---------- every frame ----------
func _process(dt: float) -> void:
	if not main or main.stopped() and not main.mode == "title": return
	now += dt; tick -= dt; slow -= dt
	if k != "": drag()
	puffs(dt)
	if tick <= 0:
		tick = 0.25; on_path = not path_at(main.player.position).is_empty() and main.player.is_on_floor(); var eye: Vector3 = main.player.position
		for n in beams.keys(): if not is_instance_valid(n): if beams[n][0]: beams[n][0].queue_free(); beams.erase(n)
		for p in main.build.pieces:
			if p.kind == "window" and p.node:
				if p.has("glass") and p.a[0].distance_to(eye) < 45.0: beam(p)
				elif beams.has(p.node): if beams[p.node][0]: beams[p.node][0].queue_free(); beams.erase(p.node)
	if slow <= 0 and main.mode == "play": slow = 1.0; look_after()
func look_after() -> void: # the ground moved, or what it hung from is gone
	for t in main.build.things.duplicate():
		if not t.has("yard") or t.node.position.distance_to(main.player.position) > 38.0 or main.magic.held and is_same(main.magic.held.d, t): continue
		if t.kind in ["fence", "stonefence", "pathstone"]:
			if absf(sum(t.posts) - t.sum) > 0.04: dress(t)
		elif t.kind == "stable": main.stable.keep_level(t)
		elif t.kind == "fencegate" and not t.get("up", false):
			var y := ground(t.p.x, t.p.z); if absf(y - t.p.y) > 0.04 and absf(y - t.p.y) < 3.0: t.p.y = y; t.node.position.y = y
		elif t.kind in ["hanglamp", "lightstring"]:
			if t.kind == "hanglamp" and t.yard.on == "post" and t.p.y < ground(t.p.x, t.p.z) + 1.5: # it stands on the land and goes up and down with it
				if absf(ground(t.p.x, t.p.z) - t.p.y) > 0.04 and t.p.y < ground(t.p.x, t.p.z) + 0.3 or t.p.y < ground(t.p.x, t.p.z): t.p.y = ground(t.p.x, t.p.z); t.node.position.y = t.p.y
				if t.p.y <= ground(t.p.x, t.p.z) + 0.04: continue
			var at_ := [t.node.position] if t.kind == "hanglamp" else [t.node.position, t.node.position + t.yard.pts[1]]
			if at_.all(func(q): return held(q, t)): t.loose = 0
			else: t.loose = t.get("loose", 0) + 1
			if t.get("loose", 0) >= 3: main.give(t.kind, t.yard.get("n", 1), false); main.say("%s came down. You have it back" % Kit.ITEMS[t.kind][0]); Kit.sfx("rattle", -4); main.build.drop_thing(t)
func held(q: Vector3, t: Dictionary) -> bool:
	var s := PhysicsShapeQueryParameters3D.new(); s.shape = SphereShape3D.new(); s.shape.radius = 0.35; s.transform.origin = q; s.collision_mask = 1 | 2 | 4; s.exclude = [t.node.get_rid()]
	return not main.world.get_world_3d().direct_space_state.intersect_shape(s, 1).is_empty()
func puffs(dt: float) -> void:
	for n in smoke.keys(): if not is_instance_valid(n): for s in smoke[n].l: s.queue_free(); smoke.erase(n)
	var wind: float = main.living.gust
	for t in main.build.things:
		if t.kind != "hearth": continue
		var on: bool = lit(t) and t.node.position.distance_to(main.player.position) < 130.0
		if not smoke.has(t.node):
			if not on: continue
			var l := []
			for i in SMOKES: var s := Kit.sprite("smoke", 1.0); s.visible = false; add_child(s); l.append(s)
			smoke[t.node] = {"l": l, "t": 0.0, "top": Vector3.INF, "look": 0.0}
		var q: Dictionary = smoke[t.node]; q.t += dt; q.look -= dt
		if q.look <= 0: # which chimney is it?
			q.look = 2.0; q.top = Vector3.INF
			for p in main.build.pieces: if p.kind == "chimney" and Vector2(p.a[0].x + p.a[2].x, p.a[0].z + p.a[2].z).distance_to(Vector2(t.node.position.x, t.node.position.z) * 2) < 1.6: q.top = (p.b[0] + p.b[2]) / 2
			if q.top == Vector3.INF and main.build.room_at(t.node.position) < 0: q.top = t.node.position + Vector3(0, 1.6, 0)
		for i in SMOKES:
			var s: MeshInstance3D = q.l[i]; var f := fposmod(q.t / 5.4 + float(i) / SMOKES, 1.0); s.visible = on and q.top != Vector3.INF and q.t > f * 5.4
			if not s.visible: continue
			s.position = q.top + Vector3(sin(f * 5.0 + i) * 0.12 + f * f * 2.6 * wind, 0.1 + f * 3.6, cos(f * 4.0 + i * 2) * 0.12 + f * f * 0.9 * wind); s.scale = Vector3.ONE * (0.62 + f * 1.7)
			s.material_override = Kit.mat("smoke", {"bill": 1.0, "tint": Color(0.92, 0.9, 0.92), "gone": [0.0, 0.1, 0.28, 0.5, 0.74][mini(int(f * 5), 4)]})

# ---------- E, taking down ----------
func seek(h: Dictionary) -> Dictionary:
	if not h and main.stable.barns.any(func(t): return is_instance_valid(t.node) and t.node.global_position.distance_to(main.player.position) < 8.0): h = main.aim(6.4, 1 | 2 | 4); if h and not (h.collider.has_meta("thing") and h.collider.get_meta("thing").kind == "stable"): h = {}
	if not h or not h.collider.has_meta("thing"): return {}
	var t: Dictionary = h.collider.get_meta("thing")
	if t.kind == "stable": return main.stable.seek(t, h.position)
	if t.kind == "fencegate": return {"what": "yard", "d": t, "say": "Close" if t.yard.open else "Open"}
	if t.kind == "hearth": return {"what": "yard", "d": t, "say": "Put out the fire" if lit(t) else "Light the fire"}
	return {}
func touch(t: Dictionary, on := {}) -> void:
	if t.kind == "stable": main.stable.touch(t, on)
	elif t.kind == "fencegate": turn_gate(t)
	elif t.kind == "hearth": turn_hearth(t)
func worth(t: Dictionary) -> int: return t.yard.get("n", 1)
