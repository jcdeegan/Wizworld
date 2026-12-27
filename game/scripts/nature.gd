class_name Nature extends Node3D
# Everything that grows or lies around: trees, boulders, bushes, mushrooms, the ruin and the crash.
const CELL := 12.0
const HP := {"pine": 5, "oak": 5, "amber": 5, "rock": 5, "blueapple": 5}
const GIVES := {"pine": ["wood", 6], "oak": ["wood", 7], "amber": ["wood", 6], "rock": ["stone", 6], "pebble": ["stone", 1], "bush": ["berry", 2],
	"mushroom": ["mushroom", 1], "glowcap": ["glowcap", 1], "reed": ["fiber", 2], "moonbell": ["moonbell", 1], "bone": ["bone", 1], "blueapple": ["wood", 5], "shadowbush": ["shadowberry", 2]}
const FINDS := {"feather": "Pick up feather", "shell": "Pick up shell", "antler": "Pick up antler", "crystal": "Break off crystal", "bell": "Take old bell", "oldkey": "Take old key", "skull": "Take bird skull", "ribbon": "Untie ribbon", "ring": "Pick up ring", "thorn": "Snap off thorn", "eyeball": "Take it, whatever it is", "star": "Pick up star"}
const NAMES := {"pebble": "Pick up stone", "bush": "Pick berries", "mushroom": "Pick mushroom", "glowcap": "Pick glowcap", "reed": "Cut reeds", "moonbell": "Pick moonbell", "bone": "Take old bone", "blueapple": "Pick blueapples", "shadowbush": "Pick shadowberries"}
const PERCH := Vector3(1.75, 1.95, 0) # the bare branch on a blueapple tree
var land: Land
var sites: Sites
var free := Callable() # (place, reach): have you built nothing here?
var all: Array[Dictionary] = []
var grid := {}
var models := {}
var tufts := {}
var fire_at := Vector3.ZERO
var ruin_door := Vector3.ZERO
var wreck: Node3D
var grown := {} # tiles whose plants are out right now
var lost := {} # plants past the first island that you cut or picked: id -> day
var bare := {} # trees you took the fruit from: id -> day
var loose := {} # things you carried somewhere else: id -> [place, turn, kind, size, look]
var day := 0
var told := Callable() # playing together: what was taken, picked or moved
func tell(d: Dictionary) -> void: if told.is_valid(): told.call(d)

static func tree(k: String) -> Array: return Flora.TREES.get(k, Sprouts.TREES.get(k, []))
static func pick_(k: String) -> Array: return Flora.PICK.get(k, Sprouts.PICK.get(k, []))
static func hits(k: String) -> int: return HP.get(k, tree(k)[0] if tree(k) else 0)
static func big(k: String) -> bool: return HP.has(k) or Flora.TREES.has(k) or Sprouts.TREES.has(k)
static func gives(k: String) -> Array:
	if GIVES.has(k): return GIVES[k]
	if tree(k): return [tree(k)[1], tree(k)[2]]
	return pick_(k) if pick_(k) else [k, 1]
static func label(k: String) -> String: return NAMES.get(k, FINDS.get(k, pick_(k)[2] if pick_(k) else ""))

func model(k: String, v: int) -> ArrayMesh:
	var key := k + str(v)
	if models.has(key): return models[key]
	var g := Geo.new()
	var r := RandomNumberGenerator.new()
	r.seed = hash(key)
	if not Flora.shape(k, v, g, r) and not Sprouts.shape(k, v, g, r): match k:
		"pine":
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
					g.tri("leaf_pine*sway", pa, pb, Vector3(0, y + t * 0.29, 0), Vector2(0, 1.5), Vector2(1.5, 1.5), Vector2(0.75, 0), Vector3(0, y, 0), Color(1, 1, 1) * (0.8 + i * 0.13))
		"oak", "amber":
			var t := 3.4 + v * 0.7
			g.tube("bark", [Vector3(0, -0.6, 0), Vector3(0.12 * (v - 1), t * 0.5, 0.1), Vector3(0.2, t, 0)], [0.42, 0.28, 0.18], 5, 2)
			for i in 3:
				var a := TAU * i / 3.0 + v
				var e := Vector3(cos(a) * 1.3, t + 0.9, sin(a) * 1.3)
				g.tube("bark", [Vector3(0.15, t * 0.8, 0), e], [0.14, 0.05], 4)
				g.ball("leaf_%s*sway" % k, e + Vector3(0, 0.6, 0), Vector3(1.7, 1.3, 1.7), 4, 6, 0.16, i + v * 5, 3.0, Color.WHITE * (0.8 + 0.12 * i))
			g.ball("leaf_%s*sway" % k, Vector3(0.1, t + 2.1, 0), Vector3(1.8, 1.5, 1.8), 4, 6, 0.16, v + 9, 3.0, Color.WHITE * 1.1)
		"blueapple":
			g.tube("bark", [Vector3(0, -0.6, 0), Vector3(-0.1, 1.2, 0.08), Vector3(0.05, 2.5, 0)], [0.36, 0.24, 0.16], 5, 2)
			g.tube("bark", [Vector3(-0.03, 1.5, 0.05), Vector3(0.9, 1.85, 0), Vector3(2.1, 1.92, 0)], [0.11, 0.075, 0.03], 4)
			for i in 4:
				var a := TAU * i / 4.0 + 0.8 + v * 0.2
				g.ball("leaf_oak*sway", Vector3(cos(a) * 1.05, 3.25 + 0.2 * (i % 2), sin(a) * 1.05), Vector3(1.25, 0.95, 1.25), 4, 6, 0.14, i + v * 5, 2.5, Color(0.66, 0.95, 1.0) * (0.85 + 0.1 * i))
			g.ball("leaf_oak*sway", Vector3(0, 4.0, 0), Vector3(1.4, 1.0, 1.4), 4, 6, 0.14, v + 9, 2.5, Color(0.75, 1.05, 1.1))
		"blueapples":
			for i in 15:
				var a := TAU * i / 15.0 + r.randf() * 0.3
				var p := Vector3(cos(a) * r.randf_range(0.9, 2.05), 0, sin(a) * r.randf_range(0.9, 2.05))
				p.y = 2.75 + 0.3 * (Vector2(p.x, p.z).length() - 0.9) + r.randf_range(-0.12, 0.2)
				g.ball("skin", p, Vector3(0.17, 0.16, 0.17), 4, 6, 0, 1, 1, Color(0.16, 0.34, 1.0)); g.tube("bark", [p + Vector3(0, 0.12, 0), p + Vector3(0.02, 0.32, 0)], [0.02, 0.015], 3)
		"shadowbush":
			g.ball("leaf_pine*sway", Vector3(0, 0.42, 0), Vector3(0.72, 0.55, 0.72), 4, 6, 0.18, v, 2.5, Color(1.5, 1.35, 1.7))
			for i in 14:
				var a := TAU * i / 14.0
				var y := r.randf_range(-0.35, 0.75) # sitting in the leaves, never above them
				var w := sqrt(1.0 - y * y) * 0.66
				g.ball("white*black", Vector3(cos(a) * w, 0.42 + y * 0.5, sin(a) * w), Vector3.ONE * r.randf_range(0.085, 0.12), 3, 6)
		"rock": g.ball("rock", Vector3(0, 0.45, 0), Vector3(1.0, 0.85, 0.9), 4, 6, 0.2, v + 3, 1.5)
		"pebble": g.ball("rock", Vector3(0, 0.08, 0), Vector3(0.22, 0.15, 0.18), 3, 5, 0.2, v + 1, 0.5, Color(1.25, 1.25, 1.25))
		"bush":
			g.ball("leaf_oak*sway", Vector3(0, 0.45, 0), Vector3(0.75, 0.6, 0.75), 4, 6, 0.15, v, 2.5)
			for i in 9:
				var a := r.randf() * TAU
				g.ball("demon", Vector3(cos(a) * 0.68, r.randf_range(0.3, 0.8), sin(a) * 0.68), Vector3.ONE * 0.075, 2, 4, 0, 1, 0.2, Color(1.6, 1.2, 1.6))
		"mushroom", "glowcap":
			var glow := k == "glowcap"
			for i in 3:
				var o := Vector3(r.randf_range(-0.16, 0.16), 0, r.randf_range(-0.16, 0.16))
				var s := r.randf_range(0.6, 1.2)
				g.tube("pale", [o, o + Vector3(0, 0.2 * s, 0)], [0.045 * s, 0.035 * s], 4)
				g.ball("white*glow" if glow else "wall_brick", o + Vector3(0, 0.2 * s, 0), Vector3(0.13, 0.09, 0.13) * s, 3, 6, 0, 1, 0.4)
		"reed": g.cards("reed*sway", 1.1, 1.3)
		"moonbell":
			g.tube("leaf_pine", [Vector3.ZERO, Vector3(0.03, 0.5, 0), Vector3(0.12, 0.62, 0)], [0.025, 0.02, 0.015], 3)
			g.tube("white*glow", [Vector3(0.12, 0.62, 0), Vector3(0.17, 0.56, 0), Vector3(0.2, 0.44, 0)], [0.03, 0.09, 0.14], 5)
		"bone":
			g.tube("pale", [Vector3(-0.25, 0.05, 0), Vector3(0.25, 0.08, 0.05)], [0.05, 0.05], 4)
			for x in [-0.27, 0.27]: g.ball("pale", Vector3(x, 0.07, 0), Vector3(0.08, 0.07, 0.1), 3, 5)
	var opts := {}
	if k == "glowcap": opts = {"tint": Color(0.35, 0.95, 0.82)}
	if k == "moonbell": opts = {"tint": Color(0.72, 0.76, 1.0)}
	models[key] = g.mesh(opts)
	return models[key]

func add(k: String, x: float, z: float, r: RandomNumberGenerator, s := 1.0) -> void:
	enter({"k": k, "p": Vector3(x, land.y(x, z), z), "rot": r.randf() * TAU, "s": s * r.randf_range(0.8, 1.2), "v": r.randi() % 3, "hp": maxi(hits(k), 1), "gone": -1.0, "i": all.size(), "node": null})
func enter(d: Dictionary) -> void:
	all.append(d)
	if d.gone < 0: show_prop(d)
	var x: float = d.p.x
	var z: float = d.p.z
	var c := Vector2i(floori(x / CELL), floori(z / CELL))
	if not grid.has(c): grid[c] = []
	grid[c].append(d)

func show_prop(d: Dictionary) -> void:
	var far: float = Flora.FAR.get(d.k, Sprouts.FAR.get(d.k, 95.0 if big(d.k) else 48.0))
	var n: Node3D
	if big(d.k):
		var b := StaticBody3D.new()
		b.collision_layer = 2; b.collision_mask = 0
		b.set_meta("prop", d)
		var cs := CollisionShape3D.new()
		if d.k == "rock" or tree(d.k) and tree(d.k)[3] == 0.0:
			cs.shape = SphereShape3D.new()
			cs.shape.radius = 0.92 * d.s; cs.position.y = 0.35 * d.s
		else:
			cs.shape = CylinderShape3D.new()
			cs.shape.radius = (tree(d.k)[3] if tree(d.k) else 0.38) * d.s; cs.shape.height = 6.0; cs.position.y = 2.5
		b.add_child(cs); n = b
	else: n = Node3D.new()
	add_child(n)
	n.position = d.p; n.rotation.y = d.rot
	d.node = n
	if Sprouts.POOLS.has(d.k): Sprouts.pool(d, land, n); return
	if FINDS.has(d.k):
		for x in Staffs.part(d.k): Kit.show_mesh(x, n, Vector3(0, 0.12, 0), far).scale = Vector3.ONE * 2.2
		var s := Kit.sprite("spark", 0.34, 1.0) # a glint, so you can spot it
		s.position = Vector3(0, 0.75, 0); n.add_child(s)
		var tw := s.create_tween().set_loops()
		tw.tween_property(s, "scale", Vector3.ONE * 0.05, 0.7).set_delay(0.3 + d.v * 0.4); tw.tween_property(s, "scale", Vector3.ONE, 0.35)
		return
	var m := Kit.show_mesh(model(d.k, d.v), n, Vector3.ZERO, far)
	m.scale = Vector3.ONE * d.s
	if d.k == "blueapple" and d.get("picked", -1.0) < 0.0: Kit.show_mesh(model("blueapples", d.v), m, Vector3.ZERO, far)
func pluck(d: Dictionary, when: float) -> void: # the fruit goes, the tree stays
	d.picked = when; tell(d)
	if d.node:
		for c in d.node.get_child(d.node.get_child_count() - 1).get_children(): c.queue_free()
func ripen(d: Dictionary) -> void:
	d.picked = -1.0; tell(d)
	if d.node: d.node.queue_free(); show_prop(d)
func perch(d: Dictionary) -> Vector3: return d.p + Basis(Vector3.UP, d.rot) * PERCH * d.s

func near(p: Vector3, r: float) -> Array:
	var out := []
	var q := int(ceil(r / CELL))
	var c := Vector2i(floori(p.x / CELL), floori(p.z / CELL))
	for i in range(-q, q + 1):
		for j in range(-q, q + 1):
			for d in grid.get(c + Vector2i(i, j), []):
				if Vector2(d.p.x - p.x, d.p.z - p.z).length() <= r: out.append(d)
	return out

func populate(sd: int) -> void:
	var r := RandomNumberGenerator.new()
	r.seed = sd
	var wood := FastNoiseLite.new()
	wood.seed = sd + 2; wood.frequency = 0.02
	var tries := func(k: String, count: int, ok: Callable, s := 1.0) -> void:
		var got := 0
		for t in count * 14:
			if got >= count: break
			var x := r.randf_range(-150, 150)
			var z := r.randf_range(-150, 150)
			var y := land.y(x, z)
			if y < 0.9 or Vector2(x, z).length() < 9.0 or land.biome(x, z) != 0: continue
			if ok.call(x, y, z):
				add(k, x, z, r, s); got += 1
	var clear := func(x: float, z: float, gap: float) -> bool:
		if Vector2(x, z).distance_to(Land.RUIN) < 17.0: return false
		for d in near(Vector3(x, 0, z), gap):
			if big(d.k): return false
		return true
	tries.call("pine", 330, func(x, y, z): return wood.get_noise_2d(x, z) > -0.05 and land.slope(x, z) > 0.75 and clear.call(x, z, 3.0))
	tries.call("oak", 150, func(x, y, z): return y < 11 and wood.get_noise_2d(x, z) < 0.2 and land.slope(x, z) > 0.85 and clear.call(x, z, 5.0))
	tries.call("amber", 60, func(x, y, z): return y < 14 and wood.get_noise_2d(z, x) > 0.12 and clear.call(x, z, 4.5))
	tries.call("rock", 120, func(x, _y, z): return clear.call(x, z, 3.5))
	tries.call("pebble", 260, func(_x, _y, _z): return true)
	tries.call("bush", 110, func(x, y, z): return y < 13 and clear.call(x, z, 1.8))
	tries.call("mushroom", 150, func(x, _y, z): return wood.get_noise_2d(x, z) > 0.0)
	tries.call("reed", 170, func(_x, y, _z): return y < 3.4)
	tries.call("moonbell", 60, func(_x, y, _z): return y > 5)
	tries.call("glowcap", 40, func(x, _y, z): return wood.get_noise_2d(x, z) > 0.22)
	for i in 5: add("pebble", cos(i * 1.7) * (9.5 + i), sin(i * 1.7) * (9.5 + i), r)
	for i in 16:
		var a := r.randf() * TAU
		var q := Land.RUIN + Vector2(cos(a), sin(a)) * r.randf_range(4, 17)
		add("glowcap" if i % 3 else "bone", q.x, q.y, r)
	ruin(); hide_parts(sd); plants(sd)
	for cj in 9:
		for ci in 9: grass(Vector2i(ci, cj))

func grass(c: Vector2i) -> void:
	if not tufts.has(c):
		var g := Geo.new()
		g.cards("tuft*sway", 0.9, 0.6)
		var mm := MultiMesh.new()
		mm.transform_format = MultiMesh.TRANSFORM_3D; mm.use_colors = true; mm.mesh = g.mesh(); mm.instance_count = 230
		var n := MultiMeshInstance3D.new()
		n.multimesh = mm; n.visibility_range_end = 75.0; n.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		n.position = Vector3(c.x * 40 - 160, 0, c.y * 40 - 160)
		add_child(n); tufts[c] = n
	var o: Vector3 = tufts[c].position
	var r := RandomNumberGenerator.new()
	r.seed = hash(c)
	var old := sites.over_tile(c) if sites else []
	for i in 230:
		var x := o.x + r.randf_range(-20, 20)
		var z := o.z + r.randf_range(-20, 20)
		var s := r.randf_range(0.6, 1.3)
		var y := land.y(x, z)
		var g := Land.corner(x, z)
		var l := land.look(g.x, g.y)
		if y < 1.0 or land.soiled(g.x, g.y) > 0.5 or land.slope(x, z) < 0.8 or l[0].a > 0.35 or l[1].r > 0.4 or l[1].a > 0.4 or l[2] == Biomes.FUNGI and i % 3 or l[2] == Biomes.REDWOOD and i % 2: s = 0.001
		if old and old.any(func(q): return Sites.covers(q, x, z, 0.3)): s = 0.001
		if l[2] in [Biomes.FIELDS, Biomes.OVERGROWN, Biomes.JUNGLE]: s *= 1.35
		tufts[c].multimesh.set_instance_color(i, Color(l[0].r, l[0].g, l[0].b))
		tufts[c].multimesh.set_instance_transform(i, Transform3D(Basis(Vector3.UP, r.randf() * TAU).scaled(Vector3(s, s, s)), Vector3(x - o.x, y - 0.04, z - o.z)))

func reseat(p: Vector3, r: float) -> void:
	for d in near(p, r + 3.0):
		d.p.y = land.y(d.p.x, d.p.z)
		if d.node: d.node.position = d.p
	for c in land.dirty:
		if tufts.has(c): grass(c)
	seat_crash()

func take(d: Dictionary, when: float) -> void:
	d.gone = when
	if d.node: d.node.queue_free()
	d.node = null; tell(d)
func bring(d: Dictionary) -> void:
	d.gone = -1.0; d.hp = maxi(hits(d.k), 1); d.picked = -1.0; tell(d)
	if not d.node: show_prop(d)

func solid(at: Vector3, size: Vector3, turn := 0.0) -> void:
	var b := StaticBody3D.new()
	b.collision_layer = 2
	var cs := CollisionShape3D.new()
	cs.shape = BoxShape3D.new()
	cs.shape.size = size; b.add_child(cs); b.position = at; b.rotation.y = turn
	add_child(b)

func hide_parts(sd: int) -> void: # always added last, so older saves keep their numbering
	var r := RandomNumberGenerator.new()
	r.seed = sd + 900
	for q in [["feather", 12, -9], ["ribbon", -15, -9], ["shell", -18, 5]]: add(q[0], q[1], q[2], r)
	for q in [["shell", 5, Land.LAKE, 14, 34], ["feather", 4, Vector2.ZERO, 25, 120], ["antler", 4, Vector2.ZERO, 30, 120], ["crystal", 4, Land.HILL, 4, 30], ["star", 2, Land.HILL, 0, 14], ["bell", 2, Vector2.ZERO, 50, 120], ["oldkey", 2, Land.RUIN, 5, 16], ["ring", 2, Land.RUIN, 8, 26], ["eyeball", 2, Land.RUIN, 6, 22], ["skull", 3, Vector2.ZERO, 30, 120], ["thorn", 4, Vector2.ZERO, 25, 110], ["ribbon", 2, Vector2.ZERO, 40, 110]]:
		var got := 0
		for t in 90:
			if got >= q[1]: break
			var v: Vector2 = q[2] + Vector2.from_angle(r.randf() * TAU) * r.randf_range(q[3], q[4])
			if v.length() < 20 or v.length() > 150 or land.y(v.x, v.y) < 0.9 or land.slope(v.x, v.y) < 0.7 or land.biome(v.x, v.y) != 0: continue
			var free := true
			for d in near(Vector3(v.x, 0, v.y), 1.8): free = free and not big(d.k)
			if free: add(q[0], v.x, v.y, r); got += 1

func plants(sd: int) -> void: # JC's plants. After the hidden parts, for the same reason
	var r := RandomNumberGenerator.new()
	r.seed = sd + 1700
	var wood := FastNoiseLite.new()
	wood.seed = sd + 2; wood.frequency = 0.02
	for q in [["blueapple", 34, 5.0, 11.0], ["shadowbush", 46, 1.8, 15.0]]:
		var got := 0
		for t in q[1] * 30:
			if got >= q[1]: break
			var far := 34.0 if got < 3 else 150.0 # a few close to where you wake
			var x := r.randf_range(-far, far)
			var z := r.randf_range(-far, far)
			var y := land.y(x, z)
			if y < 1.0 or y > q[3] or Vector2(x, z).length() < 15 or land.slope(x, z) < 0.82 or Vector2(x, z).distance_to(Land.RUIN) < 17 or land.biome(x, z) != 0: continue
			if q[0] == "shadowbush" and got >= 3 and wood.get_noise_2d(x, z) < 0.05: continue
			var free := true
			for d in near(Vector3(x, 0, z), q[2]): free = free and not big(d.k)
			if free: add(q[0], x, z, r); got += 1

# Never explained. A ring of columns too big for anybody, stairs to nowhere, and one shut door.
func ruin() -> void:
	var g := Geo.new()
	var c := Vector3(Land.RUIN.x, land.y(Land.RUIN.x, Land.RUIN.y), Land.RUIN.y)
	for i in 9:
		var a := TAU * i / 9.0
		var tall: float = [9.0, 3.2, 9.0, 6.4, 9.0, 1.4, 9.0, 4.0, 9.0][i]
		var p := c + Vector3(cos(a) * 13, -0.5, sin(a) * 13)
		g.box("pale", p + Vector3(0, 0.5, 0), Vector3(2.0, 1.0, 2.0), Vector3(0, -a, 0), Color.WHITE, 2)
		g.tube("pale", [p + Vector3(0, 0.9, 0), p + Vector3(0, tall, 0)], [0.72, 0.6], 8, tall / 2)
		g.cap("pale", p + Vector3(0, tall, 0), 0.6, 8, p)
		solid(p + Vector3(0, tall * 0.5, 0), Vector3(1.4, tall, 1.4), -a)
	for i in 7:
		for j in 7:
			if (i * 3 + j * 5) % 7 == 0: continue
			g.box("pale", c + Vector3((i - 3) * 2.05, 0.02, (j - 3) * 2.05), Vector3(2, 0.14, 2), Vector3.ZERO, Color.WHITE * (0.78 if (i + j) % 2 else 1.0), 2)
	for i in 14: # up, and then nothing
		var p := c + Vector3(-5.5, 0.18 + i * 0.36, -5 + i * 0.6)
		g.box("pale", p + Vector3(0, -i * 0.18, 0), Vector3(2.6, 0.36 * (i + 1), 0.62), Vector3.ZERO, Color.WHITE * 0.92, 2)
	var ramp := StaticBody3D.new()
	ramp.collision_layer = 2
	var rs := CollisionShape3D.new()
	var hull := ConvexPolygonShape3D.new()
	hull.points = PackedVector3Array([Vector3(-1.3, 0, -0.9), Vector3(1.3, 0, -0.9), Vector3(-1.3, 0, 8.1), Vector3(1.3, 0, 8.1), Vector3(-1.3, 5.04, 7.5), Vector3(1.3, 5.04, 7.5), Vector3(-1.3, 5.04, 8.1), Vector3(1.3, 5.04, 8.1)])
	rs.shape = hull; ramp.add_child(rs); ramp.position = c + Vector3(-5.5, 0, -5); add_child(ramp)
	ruin_door = c + Vector3(3.5, 0, 0)
	for z in [-0.95, 0.95]: g.box("pale", ruin_door + Vector3(0, 1.6, z), Vector3(0.5, 3.2, 0.4), Vector3.ZERO, Color.WHITE, 2)
	g.box("pale", ruin_door + Vector3(0, 3.35, 0), Vector3(0.6, 0.4, 2.6), Vector3.ZERO, Color.WHITE, 2)
	g.box("planks", ruin_door + Vector3(0, 1.55, 0), Vector3(0.12, 3.1, 1.6), Vector3.ZERO, Color(0.9, 0.45, 0.42), 2)
	g.ball("teeth", ruin_door + Vector3(-0.14, 1.4, 0.55), Vector3.ONE * 0.08, 3, 5)
	solid(ruin_door + Vector3(0, 1.7, 0), Vector3(0.5, 3.4, 2.6))
	Kit.show_mesh(g.mesh(), self, Vector3.ZERO)

# The hole you made. You came in low from one side, so the ground is thrown up on the other, and the spell has not quite stopped.
func clear_of(p: Vector3, r: float) -> bool: return not free.is_valid() or free.call(p, r)
func lie(x: float, z: float, up := 0.0) -> Vector3: return Vector3(x, land.y(x, z) + up, z)
func strip(g: Geo, m: String, a: float, from: float, to: float, wide: float, col: Color) -> void: # painted on the ground, following it
	var d := Vector2.from_angle(a)
	var s := d.orthogonal() * wide * 0.5
	var n := ceili((to - from) / 0.9)
	for i in n:
		var p := d * lerpf(from, to, float(i) / n)
		var q := d * lerpf(from, to, (i + 1.0) / n)
		if not clear_of(lie(p.x, p.y), 0.7): continue
		var w0 := lerpf(0.7, 1.0, float(i) / n)
		var w1 := lerpf(0.7, 1.0, (i + 1.0) / n)
		var c := [lie(p.x - s.x * w0, p.y - s.y * w0, 0.07), lie(p.x + s.x * w0, p.y + s.y * w0, 0.07), lie(q.x + s.x * w1, q.y + s.y * w1, 0.07), lie(q.x - s.x * w1, q.y - s.y * w1, 0.07)]
		var v0 := 1.0 - float(i) / n
		var v1 := 1.0 - (i + 1.0) / n
		g.tri(m, c[0], c[1], c[2], Vector2(0, v0), Vector2(1, v0), Vector2(1, v1), c[0] - Vector3(0, 5, 0), col); g.tri(m, c[0], c[2], c[3], Vector2(0, v0), Vector2(1, v1), Vector2(0, v1), c[0] - Vector3(0, 5, 0), col)
var crash_sum := 0.0
func ground_sum() -> float:
	var s := 0.0
	for i in 18: s = s * 1.01 + land.y(cos(i * 2.4) * (1.5 + i * 0.45), sin(i * 2.4) * (1.5 + i * 0.45))
	return s
func crash() -> void:
	if wreck: wreck.free()
	crash_sum = ground_sum()
	wreck = Node3D.new(); add_child(wreck)
	var g := Geo.new()
	var r := RandomNumberGenerator.new()
	r.seed = 77
	fire_at = lie(1.6, -2.2)
	const IN := 2.5 # the way you came, as an angle
	var lump := func(p: Vector3, size: Vector3, turn: Vector3) -> void:
		var b := StaticBody3D.new()
		b.collision_layer = 2; b.collision_mask = 0; b.position = p; b.rotation = turn
		var cs := CollisionShape3D.new()
		cs.shape = BoxShape3D.new(); cs.shape.size = size; b.add_child(cs); wreck.add_child(b)
	for i in 15: strip(g, "scorch", TAU * i / 15.0 + r.randf_range(-0.2, 0.2), r.randf_range(1.4, 2.2), r.randf_range(4.0, 9.8), r.randf_range(0.9, 2.8), Color.WHITE * r.randf_range(0.7, 1.1))
	for i in 3: strip(g, "scorch", IN + (i - 1) * 0.13, 3.0, 14.0 - absf(i - 1) * 3.0, 1.5, Color.WHITE * 0.8) # the skid
	for i in 9: # ground that melted
		var a := TAU * i / 9.0
		var b := TAU * (i + 1) / 9.0
		var o := lie(0.5, -0.7, 0.09)
		var p := lie(0.5 + cos(a) * (2.0 + 0.5 * sin(i * 5.0)), -0.7 + sin(a) * (2.0 + 0.5 * sin(i * 5.0)), 0.09)
		var q := lie(0.5 + cos(b) * (2.0 + 0.5 * sin((i + 1) % 9 * 5.0)), -0.7 + sin(b) * (2.0 + 0.5 * sin((i + 1) % 9 * 5.0)), 0.09)
		if clear_of(o, 2.5): g.tri("ember*glow", o, p, q, Vector2(0.5, 0.5), Vector2(0.5 + cos(a) * 0.5, 0.5 + sin(a) * 0.5), Vector2(0.5 + cos(b) * 0.5, 0.5 + sin(b) * 0.5), o - Vector3(0, 9, 0))
	for i in 30: # slabs thrown up and leaning outwards, tallest straight ahead of the skid
		var a := TAU * i / 30.0 + r.randf_range(-0.09, 0.09)
		var away := absf(wrapf(a - IN - PI, -PI, PI)) / PI # 0 at the far end
		var size := lerpf(1.0, 0.36, away) * r.randf_range(0.7, 1.2)
		var far := r.randf_range(5.1, 5.7) + (1.0 if i % 3 == 0 else 0.0)
		if i % 5 == 3 or away > 0.86 or absf(wrapf(a + 0.82, -PI, PI)) < 0.2: continue # gaps to walk out of
		var s := Vector3(r.randf_range(0.9, 1.5), 2.6, 0.45) * Vector3(size, size, maxf(size, 0.6))
		var p := lie(cos(a) * far, sin(a) * far, s.y * 0.24)
		if not clear_of(p, 1.2): continue
		var turn := Vector3(0.35 + r.randf_range(0.0, 0.4), PI / 2 - a, r.randf_range(-0.25, 0.25))
		g.box("rock", p, s, turn, Color(0.62, 0.56, 0.68) * r.randf_range(0.8, 1.1), 1.4)
		g.box("ember*glow", p - Basis.from_euler(turn) * Vector3(0, s.y * 0.3, s.z * 0.5), Vector3(s.x * 0.8, s.y * 0.3, 0.03), turn) # still hot at the root
		if s.y > 1.3: lump.call(p, s, turn)
		for k in 2: # crumbs
			var c := lie(cos(a + 0.12 * k) * (far + r.randf_range(0.6, 2.4)), sin(a + 0.12 * k) * (far + r.randf_range(0.6, 2.4)), 0.05)
			var e := r.randf_range(0.12, 0.34)
			g.box("rock", c, Vector3(e * 1.3, e, e), Vector3(r.randf(), r.randf() * 6, r.randf()), Color(0.6, 0.55, 0.66), 1.0)
	for q in [[IN + PI - 0.75, 7.6, 3.4], [IN + PI + 0.95, 8.0, 2.8], [IN + 1.5, 7.4, 2.4]]: # trees that were standing here
		var d := Vector3(cos(q[0]), 0, sin(q[0]))
		var p: Vector3 = lie(d.x * q[1], d.z * q[1])
		if not clear_of(p, 2.0) or near(p, 2.2).any(func(x): return x.gone < 0 and big(x.k)): continue
		var c := Color(0.34, 0.3, 0.32)
		g.tube("bark", [p - Vector3(0, 0.4, 0), p + Vector3(0, 0.5, 0), p + d * 0.12 + Vector3(0, 0.85, 0)], [0.44, 0.32, 0.3], 6, 1, c)
		for k in 5: var t := k * 1.26; g.tube("bark", [p + d * 0.12 + Vector3(cos(t) * 0.2, 0.8, sin(t) * 0.2), p + d * 0.12 + Vector3(cos(t) * 0.24, 1.05 + 0.14 * (k % 3), sin(t) * 0.24)], [0.09, 0.01], 3, 1, Color(0.9, 0.7, 0.5)) # splinters
		var e: Vector3 = d * q[2]
		var tail := lie(p.x + d.x * 0.7 + e.x, p.z + d.z * 0.7 + e.z, 0.25)
		var head := lie(p.x + d.x * 0.7, p.z + d.z * 0.7, 0.3)
		g.tube("bark", [head, head.lerp(tail, 0.5) + Vector3(0, 0.05, 0), tail], [0.29, 0.23, 0.13], 6, 3, c)
		for k in 3: var j := head.lerp(tail, 0.4 + k * 0.22); g.tube("bark", [j, j + Vector3(d.z * (1 if k % 2 else -1) * 0.6, 0.55, -d.x * (1 if k % 2 else -1) * 0.6)], [0.07, 0.015], 4, 1, c)
		lump.call((head + tail) / 2, Vector3(0.45, 0.5, head.distance_to(tail)), Vector3(0, atan2(d.x, d.z), 0)); lump.call(p + Vector3(0, 0.4, 0), Vector3(0.6, 1.0, 0.6), Vector3.ZERO)
	for i in 3: g.tube("bark", [fire_at + Vector3(cos(i * 2.1), 0.0, sin(i * 2.1)) * 0.5, fire_at + Vector3(0, 0.35, 0)], [0.09, 0.06], 4, 1, Color(0.4, 0.35, 0.4))
	Kit.show_mesh(g.mesh(), wreck)
	var f := Kit.sprite("flame", 0.9, 1.0)
	f.position = fire_at + Vector3(0, 0.5, 0)
	wreck.add_child(f)
	for q in [[-1.7, -2.9, 0.42], [2.7, 0.9, 0.34], [-2.6, 0.8, 0.28], [0.7, 3.0, 0.3]]:
		var p := lie(q[0], q[1], q[2] * 0.5)
		if not clear_of(p, 1.2): continue
		var s := Kit.sprite("flame", q[2], 1.0)
		s.position = p; wreck.add_child(s)
	for i in 8: # pieces that never came down
		var a := i * 2.4 + 0.5
		var d := 2.9 + 0.35 * (i % 4)
		var p := lie(cos(a) * d, sin(a) * d, 1.5 + 0.42 * (i * 3 % 5))
		if not clear_of(p, 1.0): continue
		var k := Geo.new()
		k.ball("rock", Vector3.ZERO, Vector3(0.2, 0.15, 0.17) * r.randf_range(0.7, 1.6), 3, 5, 0.25, i, 0.6, Color(0.78, 0.68, 0.9))
		var n := Kit.show_mesh(k.mesh(), wreck, p)
		var tw := n.create_tween().set_loops()
		tw.tween_property(n, "position:y", p.y + 0.28, 1.7 + 0.13 * i).set_trans(Tween.TRANS_SINE); tw.tween_property(n, "position:y", p.y, 1.7 + 0.13 * i).set_trans(Tween.TRANS_SINE)
		var tr := n.create_tween().set_loops()
		tr.tween_property(n, "rotation:y", TAU * (1 if i % 2 else -1), 9.0 + i).from(0.0)
	for i in 6: # smoke, to find your way back by
		var s := Kit.sprite("smoke", 1.0, 0.15)
		wreck.add_child(s); s.scale = Vector3.ONE * 0.01
		var tw := s.create_tween().set_loops()
		tw.tween_method(func(t: float) -> void:
			var u := fposmod(t + i / 6.0, 1.0)
			s.position = fire_at + Vector3(sin(u * 5.0 + i) * 0.4 + u * 2.6, 0.9 + u * 11.0, cos(u * 4.0 + i) * 0.4)
			s.scale = Vector3.ONE * (0.5 + u * 2.2) * smoothstep(0.0, 0.08, u) * (1.0 - smoothstep(0.8, 1.0, u)) + Vector3.ONE * 0.001, 0.0, 1.0, 14.0)
func seat_crash() -> void: # laid out again if the land under it changes
	if wreck and absf(ground_sum() - crash_sum) > 0.001: crash()

# ---------- everything past the first island ----------
func sprout(c: Vector2i, slowly := false) -> bool: # true when the tile is finished
	if not grown.has(c):
		grown[c] = true; grow(c)
		if slowly: return false
	if growing.has(c):
		if not more_grows(c, 1600 if slowly else 0) or slowly: return false
	if not tufts.has(c): grass(c)
	return true
func grow(c: Vector2i) -> void:
	for id in loose: # things you left here
		var q: Array = loose[id]
		if Land.tile_of(q[0].x, q[0].z) == c and id is Vector3i: enter({"k": q[2], "p": q[0], "rot": q[1], "s": q[3], "v": q[4], "hp": maxi(hits(q[2]), 1), "gone": lost.get(id, -1.0), "i": id, "node": null, "moved": true})
	if Land.home_tile(c) and not land.bio.open: return
	var r := RandomNumberGenerator.new()
	r.seed = hash([land.bio.sd, c, 7])
	var m := Land.tile_mid(c)
	var here := {}
	for o in [Vector2.ZERO, Vector2(-18, -18), Vector2(18, -18), Vector2(-18, 18), Vector2(18, 18), Vector2(-18, 0), Vector2(18, 0), Vector2(0, 18), Vector2(0, -18)]: here[land.biome(m.x + o.x, m.y + o.y)] = true
	var kinds := here.keys()
	kinds.sort()
	var n := 0
	var old := sites.over_tile(c)
	for b in kinds:
		for q in Flora.GROWS.get(b, []):
			var count := int(q[1]) + int(r.randf() < q[1] - int(q[1]))
			for t in count:
				var x := m.x; var z := m.y; var y := 0.0; var fits := false
				for go in 3:
					x = m.x + r.randf_range(-20, 20); z = m.y + r.randf_range(-20, 20)
					if land.biome(x, z) != b: continue
					y = land.y(x, z)
					if y < q[2] or y > q[3] or y > 0.5 and land.slope(x, z) < 0.72: continue
					fits = true
					if q[4] > 0:
						for d in near(Vector3(x, 0, z), q[4]): fits = fits and not big(d.k)
					if fits: break
				n += 1
				var rot := r.randf() * TAU
				var size: float = q[5] * r.randf_range(0.78, 1.25)
				var look := r.randi() % 3
				if not fits or old and old.any(func(o): return Sites.covers(o, x, z, 1.2 if not big(q[0]) else 2.6)): continue
				var id := Vector3i(c.x, c.y, n) # numbered by try, so a changed hill never renumbers the rest
				if loose.has(id): continue
				if q[0] == "lily": y = 0.03
				if q[0] == "icespike": y = 0.1
				if lost.has(id) and day - lost[id] >= 3 and not FINDS.has(q[0]): lost.erase(id)
				if bare.has(id) and day - bare[id] >= 2: bare.erase(id)
				var d := {"k": q[0], "p": Vector3(x, y, z), "rot": rot, "s": size, "v": look, "hp": maxi(hits(q[0]), 1), "gone": lost.get(id, -1.0), "i": id, "node": null}
				if bare.has(id): d.picked = bare[id]
				enter(d)
	var r2 := RandomNumberGenerator.new() # Sprouts, with dice and numbers of their own
	r2.seed = hash([land.bio.sd, c, 11])
	var rest := []
	for b in kinds:
		var list: Array = Sprouts.GROWS.get(b, []).duplicate()
		list.sort_custom(func(x, y): return int(Sprouts.POOLS.has(x[0])) > int(Sprouts.POOLS.has(y[0]))) # pools first, so that nothing grows in them
		for q in list: for t in int(q[1]) + int(r2.randf() < q[1] - int(q[1])): rest.append([b, q])
	if Biomes.HOME in kinds and Land.tile_mid(c).length() < Sprouts.NEAR: # last of all, and with other dice, so that nothing above moves
		var r3 := RandomNumberGenerator.new(); r3.seed = hash([land.bio.sd, c, 12])
		for q in Sprouts.START: for t in int(q[1]) + int(r3.randf() < q[1] - int(q[1])): rest.append([Biomes.HOME, q])
	growing[c] = {"r": r2, "rest": rest, "at": 0, "old": old}
var growing := {} # tiles that are still being planted
func more_grows(c: Vector2i, budget := 0) -> bool: # a few at a time, so that running never stutters. True when it is done. No budget: all at once
	var w: Dictionary = growing.get(c, {})
	if w.is_empty(): return true
	var r: RandomNumberGenerator = w.r; var old: Array = w.old; var m := Land.tile_mid(c); var t0 := Time.get_ticks_usec()
	while w.at < w.rest.size():
		if budget and Time.get_ticks_usec() - t0 > budget: return false
		var b: int = w.rest[w.at][0]; var q: Array = w.rest[w.at][1]
		w.at += 1
		var x := 0.0; var z := 0.0; var y := 0.0; var fits := false
		var wide := big(q[0]) or Sprouts.POOLS.has(q[0])
		for go in 3:
			x = m.x + r.randf_range(-20, 20); z = m.y + r.randf_range(-20, 20)
			if land.biome(x, z) != b: continue
			y = land.y(x, z)
			if y < q[2] or y > q[3] or y > 0.5 and land.slope(x, z) < (0.95 if Sprouts.POOLS.has(q[0]) else 0.72): continue
			if b == Biomes.HOME and (Vector2(x, z).length() < 15 or Vector2(x, z).distance_to(Land.RUIN) < 19) or b == Biomes.HELL and land.bio.road(Vector2(x, z)): continue
			fits = pool_at(Vector3(x, y, z), 0.5).is_empty() and (not Sprouts.POOLS.has(q[0]) or not near(Vector3(x, 0, z), 2.7).any(func(d): return d.gone < 0))
			if q[4] > 0:
				for d in near(Vector3(x, 0, z), q[4]): fits = fits and not big(d.k) and not Sprouts.POOLS.has(d.k)
			if fits: break
		var rot := r.randf() * TAU
		var size: float = q[5] * r.randf_range(0.8, 1.2)
		var look := r.randi() % 3
		var id := Vector3i(c.x, c.y, 100000 + w.at)
		if not fits or loose.has(id) or old and old.any(func(o): return Sites.covers(o, x, z, 3.4 if wide else 1.2)): continue
		if not clear_of(Vector3(x, y, z), 5.0 if wide else 1.6): continue # never up through something you built
		if lost.has(id) and day - lost[id] >= 3: lost.erase(id)
		enter({"k": q[0], "p": Vector3(x, y, z), "rot": rot, "s": size, "v": look, "hp": maxi(hits(q[0]), 1), "gone": lost.get(id, -1.0), "i": id, "node": null})
	growing.erase(c)
	return true
var cold := [] # models nobody has seen yet
func warm() -> void: # one a frame, so that no new tree ever costs you a hitch
	if cold.is_empty():
		cold.append("")
		for k in HP.keys() + GIVES.keys() + Flora.TREES.keys() + Flora.PICK.keys() + Sprouts.TREES.keys() + Sprouts.PICK.keys() + ["tallgrass", "drygrass", "dandelion", "clover", "burrow", "lanternvine", "agave", "barrelcactus"]: for v in 3: cold.append([k, v])
	elif cold.size() > 1: var q: Array = cold.pop_back(); model(q[0], q[1])
func pool_at(p: Vector3, room := 0.0) -> Dictionary: # lava or quicksand under this place
	for d in near(p, 4.0):
		if d.gone < 0 and d.has("edge") and Vector2(d.p.x - p.x, d.p.z - p.z).length() < d.edge * 0.93 + room: return d
	return {}
func note(d: Dictionary) -> void: # remember what you did to it
	if not d.i is Vector3i: return
	if d.gone >= 0: lost[d.i] = d.gone
	else: lost.erase(d.i)
	if d.get("picked", -1.0) >= 0: bare[d.i] = d.picked
	else: bare.erase(d.i)
	if d.has("moved"): loose[d.i] = [d.p, d.rot, d.k, d.s, d.v]
func wither(c: Vector2i) -> void:
	grown.erase(c); growing.erase(c)
	var m := Land.tile_mid(c)
	var q := Vector2i(floori((m.x - 20) / CELL), floori((m.y - 20) / CELL))
	var off := {}
	for i in range(0, 5):
		for j in range(0, 5):
			var left := []
			for d in grid.get(q + Vector2i(i, j), []):
				if d.i is Vector3i and Land.tile_of(d.p.x, d.p.z) == c and not d.get("busy", false):
					note(d); off[d.i] = true
					if d.node: d.node.queue_free(); d.node = null
				else: left.append(d)
			if left.is_empty(): grid.erase(q + Vector2i(i, j))
			else: grid[q + Vector2i(i, j)] = left
	if not off.is_empty(): all.assign(all.filter(func(d): return not off.has(d.i)))
	if tufts.has(c) and not Land.home_tile(c): tufts[c].queue_free(); tufts.erase(c)

func pack(day_: float) -> Dictionary:
	var g := {}
	var moved := {}
	var picked := {}
	for d in all:
		if d.i is Vector3i: note(d); continue
		if d.get("picked", -1.0) >= 0.0: picked[d.i] = d.picked
		if d.gone >= 0.0: g[d.i] = d.gone
		elif d.has("moved"): moved[d.i] = [d.p, d.rot]
	return {"gone": g, "moved": moved, "picked": picked, "day": day_, "lost": lost, "bare": bare, "loose": loose}
func unpack(s: Dictionary) -> void:
	lost = s.get("lost", {}); bare = s.get("bare", {}); loose = s.get("loose", {})
	for d in all: d.p.y = land.y(d.p.x, d.p.z)
	for i in s.gone: take(all[i], s.gone[i])
	for i in s.get("picked", {}): pluck(all[i], s.picked[i])
	for i in s.moved: place(all[i], s.moved[i][0])
	for d in all:
		if d.node: d.node.position = d.p
func place(d: Dictionary, p: Vector3) -> void:
	var c := Vector2i(floori(d.p.x / CELL), floori(d.p.z / CELL))
	if grid.has(c): grid[c].erase(d)
	d.p = p; d.moved = true; tell(d)
	c = Vector2i(floori(p.x / CELL), floori(p.z / CELL))
	if not grid.has(c): grid[c] = []
	grid[c].append(d)
	if d.node: d.node.position = p
