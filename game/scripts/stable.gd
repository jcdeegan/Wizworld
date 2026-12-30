class_name Stable extends Node3D
# A roof for the beasts that are yours: three stalls with straw, and a gate on each that shuts behind whoever is in it.
# Which beast stands where is the beast's own business (beast.stall), so it is saved and shared with the beast. Nothing can hurt it there.
# If the stable is taken down they simply walk out. Words are SUGGESTED, JC has not looked at them yet.
const WIDE := 1.9 # one stall
const DEEP := 1.7 # half of it
const NEAR := 14.0
var main: Node
var barns := []
var tick := 0.0
var ghost: MeshInstance3D

# ---------- what it looks like ----------
static func model(g: Geo) -> void: # the front looks along z
	var wood := Color(1.0, 0.9, 0.8); var dark := Color(0.8, 0.72, 0.68); var e := WIDE * 1.5
	g.box("rock", Vector3(0, -0.63, 0), Vector3(e * 2 + 0.3, 1.32, DEEP * 2 + 0.24), Vector3.ZERO, Color(0.95, 0.93, 0.95), 0.8)
	for i in 4: # posts, front and back
		var x := -e + i * WIDE
		g.tube("bark", [Vector3(x, 0.0, DEEP), Vector3(x, 3.42, DEEP)], [0.12, 0.10], 7, 3); g.tube("bark", [Vector3(x, 0.0, -DEEP), Vector3(x, 2.62, -DEEP)], [0.11, 0.10], 7, 3)
		if i in [1, 2]:
			for y in [0.42, 0.86, 1.30]: g.box("planks", Vector3(x, y, 0), Vector3(0.07, 0.24, DEEP * 2 - 0.2), Vector3.ZERO, wood * (0.9 + 0.05 * y), 1.5)
	for i in 6: # back wall, board by board
		g.box("planks", Vector3(0, 0.26 + i * 0.41, -DEEP - 0.02), Vector3(e * 2 + 0.16, 0.38, 0.07), Vector3.ZERO, dark * (0.95 + 0.05 * (i % 3)), 1.5)
	for s in [-1.0, 1.0]: # the sides step up with the roof
		for i in 8:
			var y := 0.26 + i * 0.41; var from := -DEEP + 0.06; var to := DEEP - 0.06
			if y > 2.45: from = lerpf(-DEEP, DEEP, (y - 2.42) / 0.86)
			if to - from > 0.3: g.box("planks", Vector3(s * e, y, (from + to) / 2), Vector3(0.07, 0.38, to - from), Vector3.ZERO, dark * (1.0 + 0.05 * (i % 2)), 1.5)
	g.tube("bark", [Vector3(-e - 0.35, 3.44, DEEP), Vector3(e + 0.35, 3.44, DEEP)], [0.10, 0.10], 7, 5, Color(0.9, 0.85, 0.8)); g.tube("bark", [Vector3(-e - 0.35, 2.64, -DEEP), Vector3(e + 0.35, 2.64, -DEEP)], [0.10, 0.10], 7, 5, Color(0.9, 0.85, 0.8))
	var tilt := atan2(0.8, DEEP * 2) # higher in front
	for i in 5: # rows of the roof, each over the one behind it
		var f := (i + 0.5) / 5.0; var z := lerpf(-DEEP - 0.55, DEEP + 0.75, f)
		g.box("roof_wood", Vector3(0, 3.24 + 0.235 * z + i * 0.012, z), Vector3(e * 2 + 0.9, 0.09, 1.02), Vector3(-tilt - 0.035, 0, 0), Color.WHITE * (0.92 + 0.05 * (i % 2)), 1.2)
	for i in 3: # straw, and a rack of hay
		var x := (i - 1) * WIDE
		g.ball("hair", Vector3(x, 0.02, -0.15), Vector3(0.80, 0.13, 1.25), 4, 9, 0.35, 4 + i, 3, Color(1.0, 0.82, 0.42)); g.box("oldplanks", Vector3(x, 1.12, -DEEP + 0.22), Vector3(1.1, 0.07, 0.28), Vector3.ZERO, wood, 2)
		g.ball("hair", Vector3(x, 1.24, -DEEP + 0.24), Vector3(0.5, 0.17, 0.17), 4, 8, 0.4, 9 + i, 2, Color(0.92, 0.86, 0.40))
		for k in 5: var a := k * 2.4 + i; g.tube("hair", [Vector3(x + cos(a) * 0.5, 0.05, DEEP - 0.35 + sin(a) * 0.2), Vector3(x + cos(a) * 0.72, 0.075, DEEP - 0.2 + sin(a) * 0.25)], [0.014, 0.008], 3, 1, Color(1.0, 0.85, 0.45))
	g.box("oldplanks", Vector3(e - 0.45, 0.24, DEEP + 0.42), Vector3(0.5, 0.36, 0.4), Vector3(0, 0.2, 0), wood, 2) # a crate to stand on, with apples
	for i in 5: g.ball("white", Vector3(e - 0.45 + cos(i * 1.3) * 0.13, 0.46, DEEP + 0.42 + sin(i * 1.3) * 0.1), Vector3.ONE * 0.065, 4, 6, 0, 1, 1, Color(0.80, 0.18, 0.14))
static func leaf(g: Geo) -> void: # one gate, from its hinge
	for y in [0.35, 0.95]: g.box("planks", Vector3(0.83, y, 0), Vector3(1.6, 0.14, 0.06), Vector3.ZERO, Color(0.95, 0.88, 0.8), 2)
	for i in 7: g.box("planks", Vector3(0.12 + i * 0.237, 0.64, 0.045), Vector3(0.16, 0.94, 0.035), Vector3.ZERO, Color.WHITE * (1.0 if i % 2 else 0.9), 2)
	g.box("iron", Vector3(1.52, 0.72, 0.08), Vector3(0.10, 0.16, 0.04), Vector3.ZERO, Color(1.6, 1.5, 1.3))
	for y in [0.35, 0.95]: g.box("iron", Vector3(0.14, y, 0.07), Vector3(0.28, 0.05, 0.03), Vector3.ZERO, Color(1.4, 1.4, 1.5))
func dress(t: Dictionary) -> void:
	t.up = true; var g := Geo.new(); model(g); Kit.show_mesh(g.mesh(), t.node); var e := WIDE * 1.5; t.gates = []; t.bars = []
	main.yard.solid(t, Vector3(0, -0.64, 0), Vector3(e * 2 + 0.3, 1.36, DEEP * 2 + 0.24), Vector3.ZERO); main.yard.solid(t, Vector3(0, 1.3, -DEEP), Vector3(e * 2, 2.6, 0.16), Vector3.ZERO)
	for i in 4:
		var x := -e + i * WIDE
		if i in [0, 3]: main.yard.solid(t, Vector3(x, 1.6, 0), Vector3(0.16, 3.2, DEEP * 2), Vector3.ZERO)
		else: main.yard.solid(t, Vector3(x, 0.72, 0), Vector3(0.12, 1.44, DEEP * 2), Vector3.ZERO); main.yard.solid(t, Vector3(x, 1.7, DEEP), Vector3(0.24, 3.4, 0.24), Vector3.ZERO)
	main.yard.solid(t, Vector3(0, 3.26, 0.1), Vector3(e * 2 + 0.9, 0.12, 4.8), Vector3(-atan2(0.8, DEEP * 2), 0, 0))
	for i in 3:
		var q := Geo.new(); leaf(q); t.gates.append(Kit.show_mesh(q.mesh(), t.node, Vector3(-e + i * WIDE + 0.12, 0.05, DEEP))); t.bars.append(main.yard.solid(t, Vector3((i - 1) * WIDE, 0.62, DEEP), Vector3(WIDE - 0.2, 1.14, 0.14), Vector3.ZERO))
	tick = 0.0

# ---------- the stalls ----------
func base(t: Dictionary, i: int) -> Vector3: return t.node.global_transform * Vector3((i - 1) * WIDE, 0.05, -0.1)
func front(t: Dictionary, i: int) -> Vector3: var q: Vector3 = t.node.global_transform * Vector3((i - 1) * WIDE, 0, DEEP + 1.9); return Vector3(q.x, main.land.y(q.x, q.z), q.z)
func feet(z: Beast, t: Dictionary, i: int) -> Vector3: # the ones with wings sit on their gate
	return t.node.global_transform * Vector3((i - 1) * WIDE, 1.17, DEEP) if z.kind in ["goohawk", "eagle"] else base(t, i)
func home_of(z: Beast) -> Array: # [stable, stall], or nothing
	for t in barns:
		if not is_instance_valid(t.node): continue
		for i in 3: var q := base(t, i); if Vector2(q.x - z.stall.x, q.z - z.stall.z).length() < 0.5 and absf(q.y - z.stall.y) < 3.5: return [t, i]
	return []
func who(t: Dictionary, i: int) -> Beast:
	var q := base(t, i)
	for z in main.herd.all: if z.alive and z.stall != Vector3.INF and Vector2(q.x - z.stall.x, q.z - z.stall.z).length() < 0.5 and absf(q.y - z.stall.y) < 3.5: return z
	return null
static func called(z: Beast) -> String: return z.called if z.called != "" else {"elk": "the elk", "goohawk": "the Goohawk"}.get(z.kind, "the " + z.kind)
func waiting(t: Dictionary) -> Beast: # the nearest of yours that could go in
	var best: Beast = null; var far := NEAR
	for z in main.herd.all:
		if not z.alive or z.uid != "" or not (z.tame or z.kept_()) or z.stall != Vector3.INF or z == main.mount or z.far and z.tame or main.grab.get("by") == z: continue
		if main.net.friends.values().any(func(f): return f.mount == z.nid and z.nid != ""): continue
		var d: float = z.position.distance_to(t.node.global_position)
		if d < far: far = d; best = z
	return best
func free_stall(t: Dictionary, first: int) -> int:
	for i in [first, 0, 1, 2]: if who(t, i) == null: return i
	return -1
func seek(t: Dictionary, at: Vector3) -> Dictionary:
	var c: Vector3 = main.player.cam.global_position; var f: Vector3 = -main.player.cam.global_basis.z
	for z in main.herd.all: # you mean the beast in front of it
		if z.alive and z.stall == Vector3.INF and z.position.distance_to(main.player.position) < 4.6 and (z.mid() - c).dot(f) > 0 and (z.mid() - c).dot(f) < c.distance_to(at) and (z.mid() - c).cross(f).length() < Beast.SIZE[z.kind]: return {}
	var i := clampi(roundi((t.node.global_transform.affine_inverse() * at).x / WIDE) + 1, 0, 2); var z := who(t, i)
	if z: return {"what": "yard", "d": t, "z": z, "say": "Let %s out" % called(z)}
	var w := waiting(t)
	if w: return {"what": "yard", "d": t, "z": w, "i": i, "say": "Lead %s in" % called(w)}
	return {"what": "yard", "d": t, "say": "Look at the empty stall"}
func touch(t: Dictionary, on: Dictionary) -> void:
	var z: Beast = on.get("z")
	if not is_instance_valid(z): main.say("Bring a beast that is yours over here first"); return
	if z.stall != Vector3.INF: out(z)
	else: lead(z, t, on.get("i", 1))
func lead(z: Beast, t: Dictionary, i: int) -> void:
	i = free_stall(t, i)
	if i < 0: main.say("Every stall is taken"); return
	main.net.take_over(z); z.stall = base(t, i); z.steps = [front(t, i)]; z.stay = true; z.mood = "calm"; z.dread = 0.0; z.still = 0.0; z.push = Vector3.ZERO; z.rested = 0.0
	if z is Wild: var w: Wild = z; w.chore = "stay"; w.route.clear(); w.spot_ = {}; w.aloft = false
	main.say("Nothing can hurt %s in there" % called(z)); Kit.sfx("door", -4, 1.1, z.stall, main.player.position); main.save_t = minf(main.save_t, 5)
func out(z: Beast) -> void:
	main.net.take_over(z); var s := home_of(z)
	if s: z.steps = [front(s[0], s[1])]; z.leaving = true; Kit.sfx("door", -4, 1.3, z.position, main.player.position)
	else: free_(z)
	if z.rested > 90.0 and z.kind == "elk": (z as Wild).fresh = 300.0; main.say("Well rested. It runs faster for a while")
	main.save_t = minf(main.save_t, 5)
func free_(z: Beast) -> void: # back on its own feet
	z.stall = Vector3.INF; z.steps = []; z.leaving = false; z.stay = false; z.home = z.position; z.goal = z.position; z.think = 2.0; z.vel = Vector3.ZERO
	if z is Wild: (z as Wild).chore = "follow"
	if z.kind == "elk": (z as Wild).rest = 12.0; z.stay = false
	if z.kind == "goohawk": z.flying = true; z.goal = z.position + Vector3(0, 1.5, 0)
func tend(z: Beast, dt: float, p: Player, d: float) -> void: # every frame, instead of thinking for itself
	var s := home_of(z); z.mood = "calm"; z.push = Vector3.ZERO; z.still = 0.0; z.rested += dt
	if s.is_empty():
		z.lost += dt; z.pace = 0.0
		if z.lost > 3.0: z.lost = 0.0; free_(z)
		return
	z.lost = 0.0; var t: Dictionary = s[0]; z.stall = base(t, s[1]); var spot := feet(z, t, s[1]); var winged: bool = z.kind in ["goohawk", "eagle"]
	if not z.leaving and z.steps.is_empty() and z.position.distance_to(spot) < 0.25:
		z.position = spot; z.home = spot; z.goal = spot; z.think = 5.0; z.bite = 1.0; z.vel = Vector3.ZERO; z.flying = false; z.pace = 0.0; z.stay = true
		if z.kind == "goohawk": z.perched = spot
		if z is Wild: var w: Wild = z; w.rest = 1.0; w.prank = 60.0; if z.kind == "eagle": w.phase = "roam"
		z.call(z.kind, dt, p, d); z.position = spot; z.flying = false; z.mood = "calm"
		z.rotation.y = lerp_angle(z.rotation.y, t.node.global_rotation.y + PI, 1.0 - exp(-dt * 5.0)); return
	var to: Vector3 = z.steps[0] if z.steps else spot; var way := to - z.position; var flat := Vector2(way.x, way.z).length()
	if flat < 0.15 and (not winged or absf(way.y) < 0.3) or z.position.distance_to(to) > 40.0:
		z.position = to
		if z.steps: z.steps.remove_at(0)
		if z.leaving and z.steps.is_empty(): free_(z)
		return
	var step := minf(2.8 * dt, flat); var f := step / maxf(flat, 0.001); z.position.x += way.x * f; z.position.z += way.z * f; z.pace = 2.8
	z.position.y = move_toward(z.position.y, to.y + (minf(flat, 0.6) if winged else 0.0), dt * 3.0) if winged or flat < 1.6 else lerpf(z.position.y, maxf(main.land.y(z.position.x, z.position.z), z.position.y - dt * 3.0), 1.0 - exp(-dt * 14)); z.turn_to(way, dt, 5.0)
	if z.kind == "elk": (z as Wild).gait(dt)
	else: z.body.position.y = absf(sin(z.t * 9.0)) * 0.09

# ---------- putting one down ----------
func place(h: Dictionary) -> Dictionary: # where it would stand, and whether it can
	var yaw: float = main.player.yaw + main.turn; var b := Basis(Vector3.UP, yaw); var at: Vector3 = h.position - b.z * 1.9; var top := -INF; var low := INF
	for x in 5: for z in 3: var q: Vector3 = at + b * Vector3((x - 2) * 1.5, 0, (z - 1) * 1.8); var y: float = main.land.y(q.x, q.z); top = maxf(top, y); low = minf(low, y)
	at.y = top + 0.03; var no := ""
	if low < 0.25: no = "It needs dry ground"
	elif top - low > 1.25: no = "The ground is too steep here"
	elif main.build.room_at(at) >= 0 or main.sites.inside(at, 3.0): no = "There is no room for it here"
	else:
		var s := PhysicsShapeQueryParameters3D.new(); s.shape = BoxShape3D.new(); s.shape.size = Vector3(5.9, 2.6, 3.7); s.transform = Transform3D(b, at + Vector3(0, 1.75, 0)); s.collision_mask = 2 | 4
		if not main.world.get_world_3d().direct_space_state.intersect_shape(s, 1).is_empty(): no = "Something is in the way"
	return {"p": at, "rot": yaw, "no": no}
func put() -> void:
	var h: Dictionary = main.aim(Yard.REACH, 1)
	if not h: main.yard.say_no("Aim at the ground"); return
	var s := place(h)
	if s.no != "": main.yard.say_no(s.no); return
	main.give("stable", -1); var t: Dictionary = main.build.add_thing("stable", s.p, s.rot); t.yard = {"n": 1}; main.yard.dress(t); Kit.sfx("wall", 0, 0.9); main.herd.startle(s.p, 5.0); main.tip("stable", "Lead a beast of yours here and press E at a stall")
func _process(dt: float) -> void:
	if not main or main.stopped(): return
	tick -= dt
	if tick <= 0: tick = 0.5; barns = main.build.things.filter(func(t): return t.kind == "stable" and t.has("gates"))
	for t in barns:
		if not is_instance_valid(t.node) or t.node.global_position.distance_to(main.player.position) > 70.0: continue
		for i in 3:
			var z := who(t, i); var shut: bool = z != null and not z.leaving and z.steps.is_empty() and (z.position - base(t, i)).length() < 2.4
			t.gates[i].rotation.y = lerp_angle(t.gates[i].rotation.y, 0.0 if shut else -1.9, 1.0 - exp(-dt * 6.0)); if t.bars[i].disabled == shut: t.bars[i].set_deferred("disabled", not shut)
	var on: bool = main.mode == "play" and main.hand == "stable" and not main.building; var h: Dictionary = main.aim(Yard.REACH, 1) if on else {}
	if not h:
		if ghost: ghost.queue_free(); ghost = null
		return
	if not ghost: var g := Geo.new(); model(g); ghost = Kit.show_mesh(g.mesh(), self); var m := ShaderMaterial.new(); m.shader = load("res://shaders/ghost.gdshader"); ghost.material_override = m
	var s := place(h); ghost.position = s.p; ghost.rotation.y = s.rot; ghost.material_override.set_shader_parameter("tint", Color(0.10, 0.26, 0.30) if s.no == "" else Color(0.34, 0.06, 0.05))
func keep_level(t: Dictionary) -> void: # the ground under it was dug or raised
	var b := Basis(Vector3.UP, t.rot); var top := -INF
	for x in 5: for z in 3: var q: Vector3 = t.p + b * Vector3((x - 2) * 1.5, 0, (z - 1) * 1.8); top = maxf(top, main.land.y(q.x, q.z))
	if absf(top + 0.03 - t.p.y) > 0.05 and absf(top - t.p.y) < 3.0: t.p.y = top + 0.03; t.node.position.y = t.p.y
