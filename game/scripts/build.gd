class_name Build extends Node3D
# Building with the staff. Everything is a slab: two matching outlines (a and b) joined at the edges.
# Any corner can be pulled, and slabs whose corners sit close together move as one.
const TOOLS := [["wall", "Draw Walls", "Hold and drag along the ground. Meet your start to close a room. Alt: keep it wobbly"], ["pull", "Pull Corners", "Hold a dot and look around to drag it. Wheel: nearer or farther. Shift: only one slab"],
	["roof", "Roof", "Aim at a closed room, hold, and look up or down to set how steep"], ["door", "Door", "Click a wall. Walk up and press E to open"], ["window", "Window", "Click a wall"],
	["hearth", "Fireplace", "Click a floor. The chimney finds its own way out"], ["cauldron", "Cauldron", "Click the ground. Right click: another kind of station"], ["remove", "Take Down", "Click something you made. You get the materials back"], ["check", "Material", "Switch between wood, stone, brick and steel"]]
const HIGH := 2.7
const THICK := 0.3
var main: Node
var land: Land
var pieces: Array[Dictionary] = []
var rooms: Array[Dictionary] = []
var things: Array[Dictionary] = []
var mats := ["wood", "stone", "brick", "steel"]
var pick := 0
var path := PackedVector3Array()
var ghosts: Array[Dictionary] = []
var drawing := false
var web := {} # corners and the walls between them, worked out when a wall is started
var knob := {}
var knobs: Array[Dictionary] = []
var hot := -1
var roofing := {}
var undo: Array[Dictionary] = []
var models := {}
var tick := 0.0

func piece(kind: String, mat: String, a: Array, b: Array, extra := {}) -> Dictionary:
	var p := {"kind": kind, "mat": mat, "a": PackedVector3Array(a), "b": PackedVector3Array(b), "tint": Color.WHITE, "open": false, "room": -1, "cost": 0, "node": null}
	p.merge(extra, true)
	return p

func texture(p: Dictionary) -> String:
	match p.kind:
		"roof": return "roof_" + p.mat
		"floor", "door": return "planks" if p.mat == "wood" or p.kind == "door" else "wall_" + p.mat
		"post": return "bark" if p.mat == "wood" else "wall_" + p.mat
		"window": return Yard.GLASS[p.glass] if p.has("glass") else "window"
	return "wall_" + p.mat

func draw_piece(p: Dictionary, ghost := false) -> void:
	var g := Geo.new()
	var o: Vector3 = p.a[0] if p.kind == "door" else Vector3.ZERO
	var n: int = p.a.size()
	var mid := Vector3.ZERO
	for i in n: mid += p.a[i] + p.b[i]
	mid = mid / (n * 2.0) - o
	var t := texture(p)
	var faces := PackedVector3Array()
	var put := func(x: Vector3, y: Vector3, z: Vector3, tt := t) -> void:
		var nn := (y - x).cross(z - x).normalized()
		var uv := []
		for q in [x, y, z]:
			if absf(nn.y) > 0.97: uv.append(Vector2(q.x, q.z) / 2.0)
			else:
				var s := Vector3.UP.cross(nn).normalized()
				uv.append(Vector2(q.dot(s), -q.dot(nn.cross(s))) / 2.0)
		g.tri(tt, x, y, z, uv[0], uv[1], uv[2], mid)
		faces.append(x); faces.append(y); faces.append(z)
	var order := []
	if n == 3: order = [0, 1, 2]
	elif n == 4 and p.kind != "floor": order = [0, 1, 2, 0, 2, 3]
	else:
		var flat := PackedVector2Array()
		for q in p.a: flat.append(Vector2(q.x, q.z))
		order = Array(Geometry2D.triangulate_polygon(flat))
	for s in [p.a, p.b]:
		var skin: String = Yard.PAPERS.get(p.get("skin", {}).get("a" if s == p.a else "b", ""), t)
		if p.kind == "window":
			var c := [s[0], s[1], s[2], s[3]]
			g.quad(t + ("*glow" if p.has("glass") else ""), c[0], c[1], c[2], c[3], mid)
			for k in [0, 1, 2, 0, 2, 3]: faces.append(c[k])
		else:
			for i in range(0, order.size(), 3): put.call(s[order[i]] - o, s[order[i + 1]] - o, s[order[i + 2]] - o, skin)
	for i in n:
		var j := (i + 1) % n
		if p.kind == "window":
			g.quad("planks", p.a[i], p.a[j], p.b[j], p.b[i], mid); continue
		put.call(p.a[i] - o, p.a[j] - o, p.b[j] - o); put.call(p.a[i] - o, p.b[j] - o, p.b[i] - o)
	if p.kind == "door":
		var k: Vector3 = p.a[1].lerp(p.a[2], 0.48).lerp(p.a[0].lerp(p.a[3], 0.48), 0.12) - o
		var out: Vector3 = (p.a[0] - p.b[0]).normalized()
		g.ball("teeth", k + out * 0.05, Vector3.ONE * 0.06, 3, 5); g.ball("teeth", k - out * (THICK * 0.5 + 0.05), Vector3.ONE * 0.06, 3, 5)
	if not p.node:
		var body := StaticBody3D.new()
		body.collision_layer = 0 if ghost else 4; body.collision_mask = 0
		body.set_meta("piece", p)
		var cs := CollisionShape3D.new()
		cs.shape = ConcavePolygonShape3D.new()
		cs.shape.backface_collision = true
		body.add_child(cs); add_child(body)
		p.node = body; p.mesh = Kit.show_mesh(null, body); p.shape = cs
		if p.kind == "door" and not ghost: # the doorway still counts as a wall when we ask "is this a house?"
			var seal := StaticBody3D.new()
			seal.collision_layer = 8; seal.collision_mask = 0
			var sc := CollisionShape3D.new()
			sc.shape = ConcavePolygonShape3D.new()
			sc.shape.backface_collision = true
			seal.add_child(sc); add_child(seal); p.seal = seal
	p.mesh.mesh = g.mesh({"plane": 1.0} if p.tint == Color.WHITE else {"tint": p.tint, "plane": 1.0})
	p.node.position = o
	if p.kind == "door": p.node.rotation.y = 1.75 if p.open else 0.0
	if not ghost: p.shape.shape.set_faces(faces)
	if not ghost: main.yard.vine(p)
	if p.has("seal"):
		p.seal.position = o; p.seal.get_child(0).shape.set_faces(faces)

func add_piece(p: Dictionary) -> void:
	pieces.append(p); draw_piece(p)
func drop_piece(p: Dictionary) -> void:
	pieces.erase(p)
	if p.node: p.node.queue_free()
	if p.has("seal"): p.seal.queue_free()

func toggle(p: Dictionary) -> void:
	p.open = not p.open
	create_tween().tween_property(p.node, "rotation:y", 1.75 if p.open else 0.0, 0.35)
	Kit.sfx("door")

# ---------- undo ----------
func remember(cost := {}) -> void:
	undo.append({"pieces": pack().pieces, "rooms": rooms.duplicate(true), "cost": cost})
	if undo.size() > 25: undo.pop_front()
func go_back() -> void:
	if undo.is_empty():
		main.say("Nothing to undo"); return
	var u: Dictionary = undo.pop_back()
	for p in pieces.duplicate(): drop_piece(p)
	for q in u.pieces: add_piece(q.duplicate(true))
	rooms.assign(u.rooms)
	for k in u.cost: main.give(k, u.cost[k], false)
	Kit.sfx("page")

# ---------- walls ----------
func simplify(pts: PackedVector3Array, tol: float) -> PackedVector3Array:
	if pts.size() < 3: return pts
	var far := 0
	var best := 0.0
	var a := Vector2(pts[0].x, pts[0].z)
	var b := Vector2(pts[-1].x, pts[-1].z)
	for i in range(1, pts.size() - 1):
		var q := Vector2(pts[i].x, pts[i].z)
		var d := q.distance_to(Geometry2D.get_closest_point_to_segment(q, a, b))
		if d > best: best = d; far = i
	if best <= tol: return PackedVector3Array([pts[0], pts[-1]])
	var l := simplify(pts.slice(0, far + 1), tol)
	l.remove_at(l.size() - 1)
	l.append_array(simplify(pts.slice(far), tol))
	return l

func tidy(raw: PackedVector3Array, loose: bool) -> Dictionary:
	var closed := raw.size() > 8 and Vector2(raw[0].x - raw[-1].x, raw[0].z - raw[-1].z).length() < 1.5
	var pts: PackedVector3Array
	if closed: # cut a loop at its far point so both halves simplify well
		var far := 0
		for i in raw.size():
			if raw[i].distance_to(raw[0]) > raw[far].distance_to(raw[0]): far = i
		pts = simplify(raw.slice(0, far + 1), 0.3 if loose else 0.6)
		pts.remove_at(pts.size() - 1)
		pts.append_array(simplify(raw.slice(far), 0.3 if loose else 0.6))
		pts.remove_at(pts.size() - 1)
		var i := 0
		while pts.size() > 3 and i < pts.size(): # drop corners that barely turn, and stubs
			var p := pts[posmod(i - 1, pts.size())]
			var n := pts[(i + 1) % pts.size()]
			var u := Vector2(pts[i].x - p.x, pts[i].z - p.z)
			var v := Vector2(n.x - pts[i].x, n.z - pts[i].z)
			if u.length() < 0.9 or absf(u.angle_to(v)) < 0.25: pts.remove_at(i)
			else: i += 1
		if pts.size() == 4 and not loose: pts = square(pts)
		if pts.size() < 3: closed = false
	else: pts = simplify(raw, 0.25 if loose else 0.4)
	return {"pts": pts, "closed": closed}

func square(p: PackedVector3Array) -> PackedVector3Array:
	for i in 4:
		var u := Vector2(p[(i + 1) % 4].x - p[i].x, p[(i + 1) % 4].z - p[i].z)
		var v := Vector2(p[(i + 2) % 4].x - p[(i + 1) % 4].x, p[(i + 2) % 4].z - p[(i + 1) % 4].z)
		if absf(absf(u.angle_to(v)) - PI / 2) > 0.45: return p
	var c := (p[0] + p[1] + p[2] + p[3]) / 4.0
	var x := ((p[1] - p[0]) + (p[2] - p[3])) / 2.0
	var z := ((p[3] - p[0]) + (p[2] - p[1])) / 2.0
	x.y = 0; z.y = 0
	z = Vector3(-x.z, 0, x.x).normalized() * z.length() * signf(Vector3(-x.z, 0, x.x).dot(z))
	return PackedVector3Array([c - x / 2 - z / 2, c + x / 2 - z / 2, c + x / 2 + z / 2, c - x / 2 + z / 2])

func length_of(pts: PackedVector3Array, closed: bool) -> float:
	var l := 0.0
	for i in pts.size() - (0 if closed else 1):
		var d := pts[(i + 1) % pts.size()] - pts[i]
		l += Vector2(d.x, d.z).length()
	return l

func wall_set(pts: PackedVector3Array, closed: bool, base: float) -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	var n := pts.size()
	var top := base + HIGH
	var side := []
	for i in n: # mitred offsets at each corner
		var p := pts[i]
		var a := pts[posmod(i - 1, n)] if closed or i > 0 else p
		var b := pts[(i + 1) % n] if closed or i < n - 1 else p
		var u := Vector2(p.x - a.x, p.z - a.z).normalized()
		var v := Vector2(b.x - p.x, b.z - p.z).normalized()
		if u == Vector2.ZERO: u = v
		if v == Vector2.ZERO: v = u
		var m := (u.orthogonal() + v.orthogonal()).normalized()
		var k := THICK * 0.5 / maxf(m.dot(u.orthogonal()), 0.4)
		side.append(Vector3(m.x, 0, m.y) * k)
	for i in n - (0 if closed else 1):
		var j := (i + 1) % n
		var f := []
		for s in [1.0, -1.0]:
			var p: Vector3 = pts[i] + side[i] * s
			var q: Vector3 = pts[j] + side[j] * s
			var low := func(w: Vector3) -> float: return minf(land.y(w.x, w.z), base) - 0.4
			f.append([Vector3(p.x, low.call(p), p.z), Vector3(q.x, low.call(q), q.z), Vector3(q.x, top, q.z), Vector3(p.x, top, p.z)])
		out.append(piece("wall", mats[pick], f[0], f[1], {"cost": maxi(1, roundi(pts[i].distance_to(pts[j])))}))
	for i in n:
		var ring := func(y: float) -> Array:
			var r := []
			for k in 4: r.append(Vector3(pts[i].x + [-1, 1, 1, -1][k] * 0.23, y, pts[i].z + [-1, -1, 1, 1][k] * 0.23))
			return r
		out.append(piece("post", mats[pick], ring.call(minf(land.y(pts[i].x, pts[i].z), base) - 0.45), ring.call(top + 0.04)))
	return out

func clear_ghosts() -> void:
	for g in ghosts:
		if g.node: g.node.queue_free()
	ghosts.clear()

func near_corner(p: Vector3) -> Vector3: # soft pull towards walls you already have, never a grid
	if Input.is_key_pressed(KEY_ALT): return p
	for q in loose(): # an unfinished end pulls from further away
		if Vector2(q.x - p.x, q.z - p.z).length() < 1.6: return Vector3(q.x, p.y, q.z)
	var best := 0.9
	var out := p
	for q in pieces:
		if q.kind == "post":
			var c: Vector3 = (q.a[0] + q.a[2]) / 2.0
			var d := Vector2(c.x - p.x, c.z - p.z).length()
			if d < best: best = d; out = Vector3(c.x, p.y, c.z)
	return out

func start_wall(p: Vector3) -> void:
	web = corners(); drawing = true; path = PackedVector3Array([near_corner(p)]); tick = 0
func more_wall(p: Vector3, dt: float) -> void:
	if p != Vector3.INF and Vector2(p.x - path[-1].x, p.z - path[-1].z).length() > 0.25:
		if length_of(path, false) < main.count(mats[pick]) + 0.5: path.append(p)
		else: main.say("Out of %s. Let go here, and carry on from this end when you have more" % mats[pick])
	tick -= dt
	if tick > 0 or path.size() < 2: return
	tick = 0.07
	clear_ghosts()
	var try := path.duplicate()
	try[-1] = near_corner(try[-1])
	var t := tidy(try, Input.is_key_pressed(KEY_ALT))
	if t.pts.size() < 2: return
	var shuts: bool = t.closed or not closes(t.pts).is_empty()
	ghosts = wall_set(t.pts, t.closed, base_for(t))
	for g in ghosts:
		g.tint = Color(1.25, 1.35, 1.5) if shuts else Color(1.1, 1.12, 1.2)
		draw_piece(g, true)
func level(pts: PackedVector3Array) -> float:
	var s := 0.0
	for p in pts: s += land.y(p.x, p.z)
	return s / pts.size()

func end_wall() -> void:
	drawing = false
	clear_ghosts()
	if path.size() < 3 and length_of(path, false) < 0.8: return
	web = corners(); path[-1] = near_corner(path[-1])
	finish_wall(tidy(path, Input.is_key_pressed(KEY_ALT)))

func finish_wall(t: Dictionary) -> void:
	var cost := ceili(length_of(t.pts, t.closed))
	var have: int = main.count(mats[pick])
	if have < cost:
		if have < cost - 3:
			main.say("That needs %d %s. You have %d" % [cost, mats[pick], have]); return
		cost = have
	remember({mats[pick]: cost})
	main.give(mats[pick], -cost, false)
	var base := base_for(t)
	var loop: PackedVector3Array = t.pts if t.closed else closes(t.pts)
	var fresh := wall_set(t.pts, t.closed, base)
	if not t.closed: # no second post where it meets a wall you already had
		fresh = fresh.filter(func(p): return p.kind != "post" or node_at((p.a[0] + p.a[2]) / 2.0) < 0)
	if loop.size() > 2: # flatten the ground under the room and lay a floor
		var flat := PackedVector2Array()
		for p in loop: flat.append(Vector2(p.x, p.z))
		var c := Vector3.ZERO
		for p in loop: c += p / loop.size()
		var r := 0.0
		for p in loop: r = maxf(r, Vector2(p.x - c.x, p.z - c.z).length())
		for d in main.nature.near(c, r + 1.0):
			if Geometry2D.is_point_in_polygon(Vector2(d.p.x, d.p.z), flat) and d.gone < 0: main.harvest(d)
		land.edit(c, r + 3.0, func(q: Vector2, was: float, _d: float) -> float:
			var o := 0.0 if Geometry2D.is_point_in_polygon(q, flat) else 99.0
			for i in flat.size(): o = minf(o, q.distance_to(Geometry2D.get_closest_point_to_segment(q, flat[i], flat[(i + 1) % flat.size()])))
			return lerpf(base, was, clampf((o - 2.2) / 1.5, 0, 1)), false)
		land.edit(c, r, func(q: Vector2, was: float, _d: float) -> float:
			if Geometry2D.is_point_in_polygon(q, flat): land.turn_soil(Land.corner(q.x, q.y).x, Land.corner(q.x, q.y).y)
			return was, false)
		main.nature.reseat(c, r + 5.0)
		land.flush()
		var up := []
		var dn := []
		for p in loop:
			up.append(Vector3(p.x, base + 0.07, p.z)); dn.append(Vector3(p.x, base - 0.25, p.z))
		add_piece(piece("floor", mats[pick], up, dn, {"room": rooms.size()}))
		var tops := []
		for p in loop: tops.append(Vector3(p.x, base + HIGH, p.z))
		rooms.append({"top": PackedVector3Array(tops), "mat": mats[pick], "roof": false})
		main.say("A room. Now give it a roof (3) and a door (4)")
	for p in fresh: add_piece(p)
	if loop.size() < 3:
		web = corners()
		main.say("Not a room yet. Draw again from a glowing end to finish it" if loose() else "Those walls cross over each other. Press Z and try a simpler shape", 6.0)
	Kit.sfx("wall")

# ---------- picking a wall back up ----------
func corners() -> Dictionary: # every wall end, and which ends are joined
	var at: Array[Vector3] = []
	var top := []
	var link := []
	var find := func(v: Vector3) -> int:
		for i in at.size():
			if Vector2(at[i].x - v.x, at[i].z - v.z).length() < 0.4: return i
		at.append(v); top.append(-999.0); link.append([]); return at.size() - 1
	for p in pieces:
		if not p.kind in ["wall", "door", "window"]: continue
		var i: int = find.call((p.a[0] + p.b[0]) / 2.0)
		var j: int = find.call((p.a[1] + p.b[1]) / 2.0)
		top[i] = maxf(top[i], p.a[3].y); top[j] = maxf(top[j], p.a[2].y)
		if i != j and not j in link[i]: link[i].append(j); link[j].append(i)
	return {"at": at, "top": top, "link": link}
func loose() -> Array: # ends that nothing else meets
	var out := []
	for i in web.get("at", []).size():
		if web.link[i].size() == 1: out.append(web.at[i])
	return out
func node_at(p: Vector3) -> int:
	for i in web.get("at", []).size():
		if Vector2(web.at[i].x - p.x, web.at[i].z - p.z).length() < 0.4: return i
	return -1
func base_for(t: Dictionary) -> float: # line the tops up with the wall it joins
	var own := level(t.pts)
	if t.closed: return own
	for p in [t.pts[0], t.pts[-1]]:
		var i := node_at(p)
		if i >= 0 and (absf(web.top[i] - HIGH - own) < 1.6 or not closes(t.pts).is_empty()): return web.top[i] - HIGH
	return own
func closes(pts: PackedVector3Array) -> PackedVector3Array: # does this wall, plus walls you already have, go all the way round?
	var none := PackedVector3Array()
	if pts.size() < 2: return none
	var a := node_at(pts[0])
	var z := node_at(pts[-1])
	if a < 0 or z < 0 or a == z or (pts.size() == 2 and a in web.link[z]): return none
	var far := {z: 0.0}
	var from := {}
	var todo := [z]
	while todo:
		var k := 0
		for i in todo.size():
			if far[todo[i]] < far[todo[k]]: k = i
		var i: int = todo.pop_at(k)
		if i == a: break
		for j in web.link[i]:
			var d: float = far[i] + web.at[i].distance_to(web.at[j])
			if d < far.get(j, INF): far[j] = d; from[j] = i; if_new(todo, j)
	if not from.has(a): return none
	var out := pts.duplicate()
	var back := []
	var q: int = from[a]
	while q != z: back.append(web.at[q]); q = from[q]
	back.reverse(); out.append_array(PackedVector3Array(back))
	var i := 0
	while out.size() > 3 and i < out.size(): # a doorway in a straight wall is not a corner
		var p := out[posmod(i - 1, out.size())]
		var n := out[(i + 1) % out.size()]
		if absf(Vector2(out[i].x - p.x, out[i].z - p.z).angle_to(Vector2(n.x - out[i].x, n.z - out[i].z))) < 0.08: out.remove_at(i)
		else: i += 1
	var flat := PackedVector2Array()
	var area := 0.0
	for p in out: flat.append(Vector2(p.x, p.z))
	for k in flat.size(): area += flat[k].cross(flat[(k + 1) % flat.size()]) / 2.0
	if out.size() < 3 or absf(area) < 2.0 or Geometry2D.triangulate_polygon(flat).is_empty(): return none
	return out
func if_new(l: Array, j: int) -> void:
	if not j in l: l.append(j)

# ---------- roof ----------
func room_at(p: Vector3) -> int:
	var best := -1
	var gap := 2.0
	for i in rooms.size():
		var f := PackedVector2Array()
		for q in rooms[i].top: f.append(Vector2(q.x, q.z))
		var v := Vector2(p.x, p.z)
		if absf(p.y - rooms[i].top[0].y) > 5.0: continue
		if Geometry2D.is_point_in_polygon(v, f): return i
		for k in f.size():
			var d := v.distance_to(Geometry2D.get_closest_point_to_segment(v, f[k], f[(k + 1) % f.size()]))
			if d < gap: gap = d; best = i
	return best

func roof_set(room: Dictionary, id: int, pitch: float) -> Array[Dictionary]:
	var t: PackedVector3Array = room.top
	var n := t.size()
	var out: Array[Dictionary] = []
	var slab := func(q: Array) -> void:
		var dn := []
		for v in q: dn.append(v + Vector3(0, -0.02, 0))
		var up := []
		for v in q: up.append(v + Vector3(0, 0.2, 0))
		out.append(piece("roof", mats[pick], up, dn, {"room": id}))
	if n == 4:
		var k := 0 if t[0].distance_to(t[1]) + t[2].distance_to(t[3]) >= t[1].distance_to(t[2]) + t[3].distance_to(t[0]) else 1
		var a := t[k]
		var b := t[(k + 1) % 4]
		var c := t[(k + 2) % 4]
		var d := t[(k + 3) % 4]
		var r0 := (a + d) / 2.0 + Vector3(0, pitch, 0)
		var r1 := (b + c) / 2.0 + Vector3(0, pitch, 0)
		var along := (r1 - r0).normalized() * 0.5
		for s in [[a, b], [d, c]]:
			var e0: Vector3 = s[0] + (s[0] - r0) * 0.2
			var e1: Vector3 = s[1] + (s[1] - r1) * 0.2
			slab.call([e0 - along, e1 + along, r1 + along, r0 - along])
		for g in [[a, d, r0], [b, c, r1]]:
			var o := along.normalized() * THICK * 0.4
			out.append(piece("gable", room.mat, [g[0] + o, g[1] + o, g[2] + o], [g[0] - o, g[1] - o, g[2] - o], {"room": id}))
	else:
		var c := Vector3.ZERO
		for q in t: c += q / n
		c.y += pitch
		for i in n:
			var p := t[i] + (t[i] - c) * 0.16
			var q := t[(i + 1) % n] + (t[(i + 1) % n] - c) * 0.16
			slab.call([p, q, c])
	return out

func start_roof(p: Vector3) -> void:
	var i := room_at(p)
	if i < 0:
		main.say("Roofs need a closed room. Pick Draw Walls (1) and finish from a glowing end", 6.0); return
	roofing = {"i": i, "pitch": 1.7}
	show_roof()
func show_roof() -> void:
	clear_ghosts()
	ghosts = roof_set(rooms[roofing.i], roofing.i, roofing.pitch)
	for g in ghosts:
		g.tint = Color(1.2, 1.3, 1.45); draw_piece(g, true)
func end_roof() -> void:
	clear_ghosts()
	var i: int = roofing.i
	var area := 0.0
	var t: PackedVector3Array = rooms[i].top
	for k in t.size(): area += t[k].x * t[(k + 1) % t.size()].z - t[(k + 1) % t.size()].x * t[k].z
	var cost := maxi(2, roundi(absf(area) / 2.0 * 0.4))
	var pitch: float = roofing.pitch
	roofing = {}
	var again: bool = rooms[i].roof
	if again: cost = 0
	if main.count(mats[pick]) < cost:
		main.say("That roof needs %d %s. You have %d" % [cost, mats[pick], main.count(mats[pick])]); return
	remember({mats[pick]: cost})
	main.give(mats[pick], -cost, false)
	for p in pieces.duplicate():
		if p.room == i and p.kind in ["roof", "gable"]: drop_piece(p)
	var made := roof_set(rooms[i], i, pitch)
	for p in made: add_piece(p)
	made[0].cost = cost
	rooms[i].roof = true
	Kit.sfx("wall", 0, 0.8)

# ---------- doors and windows ----------
func open_wall(p: Dictionary, hit: Vector3, kind: String) -> void:
	if not p.has("kind") or p.kind != "wall":
		main.say("Aim at a wall"); return
	var wide: Vector3 = p.a[1] - p.a[0]
	var l := Vector2(wide.x, wide.z).length()
	if l < 1.5:
		main.say("That piece of wall is too short"); return
	var cost := 2 if kind == "door" else 1
	if main.count("wood") < cost:
		main.say("That needs %d wood" % cost); return
	remember({"wood": cost})
	main.give("wood", -cost, false)
	var at := func(s: PackedVector3Array, u: float, v: float) -> Vector3: return s[0].lerp(s[1], u).lerp(s[3].lerp(s[2], u), v)
	var half := 0.55 / l
	var mid := clampf(Vector2(hit.x - p.a[0].x, hit.z - p.a[0].z).dot(Vector2(wide.x, wide.z)) / (l * l), half + 0.12, 1.0 - half - 0.12)
	var c: Vector3 = at.call(p.a, mid, 0.0)
	var floor_y := land.y(c.x, c.z) + 0.07
	var tall: float = p.a[3].y - c.y
	var v0 := clampf((floor_y + (0.0 if kind == "door" else 0.95) - c.y) / tall, 0.02, 0.6)
	var v1 := clampf((floor_y + (2.1 if kind == "door" else 1.95) - c.y) / tall, v0 + 0.1, 0.96)
	var cut := func(k: String, u0: float, u1: float, w0: float, w1: float, m: String) -> void:
		var s := []
		for f in [p.a, p.b]: s.append([at.call(f, u0, w0), at.call(f, u1, w0), at.call(f, u1, w1), at.call(f, u0, w1)])
		if k != "wall": # leaf and glass are thinner than the wall
			for i in 4:
				var x: Vector3 = s[0][i]
				var y: Vector3 = s[1][i]
				s[0][i] = x.lerp(y, 0.3); s[1][i] = x.lerp(y, 0.7)
		add_piece(piece(k, m, s[0], s[1], {"tint": p.tint if k == "wall" else Color.WHITE, "cost": roundi(p.cost * (u1 - u0)) if k == "wall" and w0 == 0.0 and w1 == 1.0 else 0}))
	var kept := {}
	for q in Yard.KEEP: if p.has(q): kept[q] = p[q]
	drop_piece(p)
	var had := pieces.size()
	cut.call("wall", 0.0, mid - half, 0.0, 1.0, p.mat); cut.call("wall", mid + half, 1.0, 0.0, 1.0, p.mat)
	cut.call("wall", mid - half, mid + half, 0.0, v0, p.mat); cut.call("wall", mid - half, mid + half, v1, 1.0, p.mat)
	for q in pieces.slice(had): q.merge(kept.duplicate(true)); draw_piece(q)
	cut.call(kind, mid - half, mid + half, v0, v1, "wood")
	Kit.sfx("wall", 0, 1.3)

# ---------- pulling corners ----------
func find_knobs(eye: Vector3) -> void:
	knobs.clear()
	for p in pieces:
		if p.kind in ["window", "door"]: continue
		for s in ["a", "b"]:
			for i in p[s].size():
				var v: Vector3 = p[s][i]
				if v.distance_to(eye) > 16.0: continue
				var found := false
				for k in knobs:
					if k.at.distance_to(v) < 0.62:
						k.pts.append([p, s, i]); found = true; break
				if not found: knobs.append({"at": v, "pts": [[p, s, i]]})
	for k in knobs: # sit in the middle of what it holds
		var c := Vector3.ZERO
		for q in k.pts: c += q[0][q[1]][q[2]] / k.pts.size()
		k.at = c
	for p in pieces: # doors and windows ride along with the wall around them
		if not p.kind in ["window", "door"]: continue
		for s in ["a", "b"]:
			for i in 4:
				for k in knobs:
					if k.at.distance_to(p[s][i]) < 0.62:
						k.pts.append([p, s, i]); break

func aim_knob(cam: Camera3D) -> void:
	hot = -1
	var best := 60.0
	var mid := cam.get_viewport().get_visible_rect().size / 2.0
	for i in knobs.size():
		if cam.is_position_behind(knobs[i].at): continue
		var d := cam.unproject_position(knobs[i].at).distance_to(mid) * 3.0 + cam.global_position.distance_to(knobs[i].at)
		if d < best: best = d; hot = i

func grab(cam: Camera3D) -> void:
	if hot < 0: return
	remember()
	var k := knobs[hot]
	var pts: Array = k.pts
	if Input.is_key_pressed(KEY_SHIFT): pts = pts.filter(func(q): return is_same(q[0], pts[0][0]))
	knob = {"pts": pts, "at": k.at, "from": k.at, "off": k.at - (cam.global_position - cam.global_basis.z * cam.global_position.distance_to(k.at)), "far": cam.global_position.distance_to(k.at), "was": pts.map(func(q): return q[0][q[1]][q[2]])}
	Kit.sfx("click")
func drag(cam: Camera3D) -> void:
	var to: Vector3 = cam.global_position - cam.global_basis.z * knob.far + knob.off
	to = knob.from + (to - knob.from).limit_length(7.0)
	to.y = maxf(to.y, land.y(to.x, to.z) - 0.4)
	if to.distance_to(knob.at) < 0.02: return
	move_knob(to)
func move_knob(to: Vector3) -> void:
	var step: Vector3 = to - knob.at
	var seen := []
	for i in knob.pts.size():
		var q: Array = knob.pts[i]
		var arr: PackedVector3Array = q[0][q[1]]
		arr[q[2]] = knob.was[i] + to - knob.from
		q[0][q[1]] = arr
		if not seen.any(func(s): return is_same(s, q[0])): seen.append(q[0])
	for r in rooms:
		for i in r.top.size():
			if r.top[i].distance_to(knob.at) < 0.45:
				var arr: PackedVector3Array = r.top
				arr[i] += step; r.top = arr
	knob.at = to
	for p in seen: draw_piece(p)
func let_go(back := false) -> void:
	if back: move_knob(knob.from)
	knob = {}
	Kit.sfx("wall", -4, 1.2)

# ---------- things you set down ----------
const BACK := {"grandbed": [Vector3(0, 1.0, -1.12), Vector3(1.7, 0.8, 0.1)], "throne": [Vector3(0, 1.35, -0.44), Vector3(1.1, 1.4, 0.16)], "steelchair": [Vector3(0, 0.78, -0.27), Vector3(0.54, 0.54, 0.08)], "forge": [Vector3(-0.35, 1.8, -0.4), Vector3(1.4, 1.6, 0.6)], "stonecutter": [Vector3(0.36, 1.2, -0.1), Vector3(0.5, 0.5, 0.3)], "fursofa": [Vector3(0, 0.85, -0.33), Vector3(1.72, 0.52, 0.2)]} # a back you cannot walk through, above the seat
const SOLID := {"lilytable": Vector3(1.3, 0.62, 1.3), "eaglestatue": Vector3(0.8, 1.75, 0.8), "goldpot": Vector3(0.6, 0.6, 0.6), "easel": Vector3(1.0, 1.72, 0.7), "bookshelf": Vector3(1.4, 1.9, 0.38), "birdhouse": Vector3(0.34, 2.0, 0.34), "wardrobe": Vector3(1.4, 2.1, 0.7), "grandbed": Vector3(1.75, 0.66, 2.35), "longtable": Vector3(3.2, 0.8, 0.95), "throne": Vector3(1.3, 0.68, 1.15), "woodbench": Vector3(1.9, 0.92, 0.8), "stonecutter": Vector3(1.36, 1.0, 0.94), "forge": Vector3(2.4, 1.0, 1.3), "hobbytable": Vector3(1.6, 0.82, 0.8), "camerabench": Vector3(1.5, 0.86, 0.76), "swordrack": Vector3(1.1, 1.12, 0.45), "steellamp": Vector3(0.36, 2.4, 0.36), "steelgate": Vector3(1.8, 1.4, 0.12), "steelchair": Vector3(0.56, 0.52, 0.56), "frame": Vector3(0.92, 0.72, 0.05), "telescope": Vector3(0.8, 1.5, 0.8), "goblincandle": Vector3(0.26, 0.36, 0.26), "growcandle": Vector3(0.26, 0.36, 0.26), "starcandle": Vector3(0.26, 0.36, 0.26), "musicbox": Vector3(0.36, 0.26, 0.28), "snowglobe": Vector3(0.28, 0.36, 0.28), "chinacat": Vector3(0.26, 0.42, 0.24), "shipbell": Vector3(0.44, 0.5, 0.3), "oldclock": Vector3(0.36, 0.52, 0.22), "woodduck": Vector3(0.24, 0.3, 0.42), "teapot": Vector3(0.4, 0.32, 0.26), "oldboot": Vector3(0.2, 0.36, 0.36), "marblehead": Vector3(0.32, 0.56, 0.32), "shipbottle": Vector3(0.56, 0.32, 0.26),
	"lantern": Vector3(0.36, 0.7, 0.36), "candle": Vector3(0.26, 0.36, 0.26), "fursofa": Vector3(1.9, 0.6, 0.85), "moonbasin": Vector3(0.9, 0.86, 0.9), "toadstool": Vector3(0.8, 0.6, 0.8), "quillpost": Vector3(0.4, 1.3, 0.4), "sharkjaw": Vector3(1.0, 1.05, 0.26), "fishrack": Vector3(1.6, 1.5, 0.5), "fishbowl": Vector3(0.5, 0.44, 0.5),
	"brightjar": Vector3(0.32, 0.42, 0.32), "fairyjar": Vector3(0.32, 0.46, 0.32), "desk": Vector3(1.5, 0.78, 0.75), "campfire": Vector3(1.2, 0.3, 1.2), "hourglass": Vector3(0.46, 0.8, 0.46), "littletree": Vector3(0.5, 1.2, 0.5), "beanpot": Vector3(0.5, 1.2, 0.5), "crate": Vector3(0.84, 0.82, 0.84), "potiontable": Vector3(1.4, 0.78, 0.7), "banner": Vector3(0.3, 2.1, 0.2), "bluebanner": Vector3(0.3, 2.1, 0.2),
	"furbed": Vector3(1.38, 0.5, 2.15), "boneseat": Vector3(0.66, 0.5, 0.66), "sunthrone": Vector3(0.95, 0.56, 0.8), "scarebeast": Vector3(0.5, 1.95, 0.4), "toothpost": Vector3(0.6, 1.4, 0.6), "glowpost": Vector3(0.24, 1.4, 0.24), "stonelamp": Vector3(0.7, 1.35, 0.7), "bonelamp": Vector3(0.38, 0.9, 0.38), "plot": Vector3(1.84, 0.24, 1.24),
	"hearth": Vector3(1.9, 1.5, 0.9), "cauldron": Vector3(1.0, 0.9, 1.0), "table": Vector3(1.3, 0.75, 0.8), "chair": Vector3(0.7, 0.9, 0.8), "pot": Vector3(0.4, 0.45, 0.4), "potted": Vector3(0.4, 0.45, 0.4), "ward": Vector3(0.4, 0.8, 0.4), "glowstone": Vector3(0.5, 0.45, 0.5),
	"bench": Vector3(1.7, 0.6, 0.45), "stoneseat": Vector3(0.95, 0.5, 0.85), "statue": Vector3(0.8, 1.9, 0.5), "bed": Vector3(1.1, 0.5, 2.1), "barrel": Vector3(0.8, 1.0, 0.8), "perch": Vector3(0.3, 1.2, 0.3), "glowjar": Vector3(0.44, 0.4, 0.44), "firebowl": Vector3(0.8, 0.5, 0.8), "moonlamp": Vector3(0.3, 1.5, 0.3), "bluerug": Vector3(2, 0.05, 1.4), "furrug": Vector3(2.1, 0.05, 1.6), "manerug": Vector3(2.1, 0.05, 1.6), "anglerlamp": Vector3(0.5, 1.3, 0.5), "sunjar": Vector3(0.34, 0.45, 0.34), "stormlamp": Vector3(0.5, 0.85, 0.5), "trunk": Vector3(1.1, 0.78, 0.66), "jarshelf": Vector3(1.6, 1.5, 0.4)}
const LIGHT := {"forge": [Vector3(-0.35, 1.25, 0.25), Color(1.25, 0.5, 0.16), 11.0], "steellamp": [Vector3(0, 2.18, 0), Color(1.2, 0.85, 0.45), 14.0], "goblincandle": [Vector3(0, 0.45, 0), Color(0.6, 0.95, 0.3), 7.0], "growcandle": [Vector3(0, 0.45, 0), Color(1.0, 0.6, 0.75), 7.0], "starcandle": [Vector3(0, 0.45, 0), Color(0.5, 0.55, 1.1), 7.0], "lantern": [Vector3(0, 0.45, 0), Color(0.3, 0.9, 0.75), 11.0], "candle": [Vector3(0, 0.45, 0), Color(1.0, 0.62, 0.28), 7.0], "moonbasin": [Vector3(0, 1.1, 0), Color(0.42, 0.46, 1.0), 8.0], "campfire": [Vector3(0, 0.6, 0), Color(1.25, 0.62, 0.22), 14.0], "fairyjar": [Vector3(0, 0.45, 0), Color(0.95, 0.7, 0.9), 8.0], "brightjar": [Vector3(0, 0.4, 0), Color(0.5, 0.75, 0.8), 6.0],
	"glowpost": [Vector3(0, 1.35, 0), Color(0.3, 0.95, 0.8), 11.0], "stonelamp": [Vector3(0, 0.95, 0), Color(0.35, 1.0, 0.85), 12.0], "bonelamp": [Vector3(0, 0.8, 0.3), Color(0.25, 0.9, 0.65), 8.0],
	"torch": [Vector3(0, 1.25, 0), Color(1.0, 0.55, 0.2), 10.0], "glowstone": [Vector3(0, 0.4, 0), Color(0.25, 0.85, 0.7), 10.0], "ward": [Vector3(0, 0.6, 0), Color(0.35, 0.8, 1.0), 13.0], "hearth": [Vector3(0, 0.6, 0.7), Color(1.1, 0.55, 0.2), 11.0], "potted": [Vector3(0, 0.8, 0), Color(0.3, 0.32, 0.6), 5.0], "cauldron": [Vector3(0, 0.9, 0), Color(0.2, 0.5, 0.25), 4.0],
	"redtorch": [Vector3(0, 1.25, 0), Color(1.1, 0.12, 0.08), 10.0], "bluetorch": [Vector3(0, 1.25, 0), Color(0.25, 0.5, 1.2), 10.0], "firebowl": [Vector3(0, 0.8, 0), Color(1.2, 0.6, 0.22), 13.0], "glowjar": [Vector3(0, 0.6, 0), Color(0.2, 0.75, 0.6), 7.0], "moonlamp": [Vector3(0.42, 1.2, 0), Color(0.5, 0.52, 1.0), 10.0],
	"anglerlamp": [Vector3(0.36, 1.1, 0), Color(1.2, 0.72, 0.28), 12.0], "sunjar": [Vector3(0, 0.45, 0), Color(1.1, 0.85, 0.35), 9.0], "stormlamp": [Vector3(0, 0.8, 0), Color(0.75, 0.9, 1.3), 12.0]}

func model(k: String) -> ArrayMesh:
	if models.has(k): return models[k]
	var g := Geo.new()
	if k in Craft.MODELS: Craft.model(g, k)
	elif Yard.model(g, k): pass
	elif k == "frame": Photo.frame_model(g)
	match k:
		"torch", "redtorch", "bluetorch":
			g.tube("bark", [Vector3(0, -0.2, 0), Vector3(0, 1.0, 0)], [0.05, 0.07], 5); g.tube("iron", [Vector3(0, 0.92, 0), Vector3(0, 1.06, 0)], [0.09, 0.12], 6)
		"glowstone":
			g.ball("rock", Vector3(0, 0.2, 0), Vector3(0.3, 0.26, 0.28), 3, 6, 0.15, 4, 1); g.ball("white*glow", Vector3(0, 0.36, 0), Vector3(0.16, 0.2, 0.16), 2, 5, 0, 1, 1, Color.WHITE)
		"ward":
			g.box("iron", Vector3(0, 0.05, 0), Vector3(0.44, 0.1, 0.44)); g.box("iron", Vector3(0, 0.85, 0), Vector3(0.44, 0.08, 0.44)); g.box("white*glow", Vector3(0, 0.45, 0), Vector3(0.22, 0.5, 0.22))
			for x in [-0.18, 0.18]:
				for z in [-0.18, 0.18]: g.box("iron", Vector3(x, 0.45, z), Vector3(0.05, 0.75, 0.05))
			g.tube("iron", [Vector3(0, 0.88, 0), Vector3(0, 1.15, 0)], [0.3, 0.02], 4)
		"hearth":
			for x in [-0.75, 0.75]: g.box("wall_stone", Vector3(x, 0.55, 0), Vector3(0.4, 1.1, 0.9), Vector3.ZERO, Color.WHITE, 2)
			g.box("wall_stone", Vector3(0, 0.55, -0.35), Vector3(1.2, 1.1, 0.2), Vector3.ZERO, Color(0.45, 0.42, 0.42), 2); g.box("wall_stone", Vector3(0, 1.28, 0), Vector3(1.9, 0.36, 0.9), Vector3.ZERO, Color.WHITE, 2)
			g.box("planks", Vector3(0, 1.5, 0.05), Vector3(2.1, 0.1, 1.05), Vector3.ZERO, Color.WHITE, 2); g.box("rock", Vector3(0, 0.03, 0.2), Vector3(1.9, 0.1, 1.4), Vector3.ZERO, Color(0.7, 0.7, 0.7), 2)
			for i in 3: g.tube("bark", [Vector3(-0.35, 0.12 + i * 0.07, 0.1 - i * 0.12), Vector3(0.35, 0.14 + i * 0.06, -0.08 + i * 0.1)], [0.08, 0.07], 5)
		"cauldron":
			var r := []
			for i in 6: r.append(Vector3(0, 0.12 + i * 0.13, 0))
			g.tube("iron", r, [0.26, 0.44, 0.52, 0.53, 0.47, 0.44], 8, 2, Color(1.5, 1.5, 1.6)); g.tube("iron", [Vector3(0, 0.76, 0), Vector3(0, 0.84, 0)], [0.52, 0.52], 8, 1, Color(1.9, 1.9, 2.1))
			g.cap("water", Vector3(0, 0.72, 0), 0.46, 8, Vector3.ZERO, Color(0.9, 1.7, 0.8))
			for i in 3: g.tube("iron", [Vector3(cos(i * 2.1) * 0.36, 0.25, sin(i * 2.1) * 0.36), Vector3(cos(i * 2.1) * 0.5, -0.05, sin(i * 2.1) * 0.5)], [0.06, 0.05], 4)
		"table":
			g.box("planks", Vector3(0, 0.72, 0), Vector3(1.3, 0.08, 0.8), Vector3.ZERO, Color.WHITE, 2)
			for x in [-0.55, 0.55]:
				for z in [-0.3, 0.3]: g.box("bark", Vector3(x, 0.35, z), Vector3(0.09, 0.7, 0.09))
		"chair":
			g.box("planks", Vector3(0, 0.45, 0), Vector3(0.62, 0.07, 0.6), Vector3.ZERO, Color.WHITE, 2)
			for i in 4: g.box("planks", Vector3(-0.24 + i * 0.16, 0.92, -0.32), Vector3(0.1, 0.9, 0.05), Vector3(-0.18, 0, 0), Color.WHITE, 2)
			g.box("bark", Vector3(0, 1.36, -0.4), Vector3(0.66, 0.09, 0.07))
			for x in [-0.28, 0.28]:
				g.tube("bark", [Vector3(x, 0.16, -0.62), Vector3(x, 0.05, -0.25), Vector3(x, 0.05, 0.2), Vector3(x, 0.16, 0.56)], [0.04, 0.045, 0.045, 0.04], 4)
				for z in [-0.26, 0.24]: g.box("bark", Vector3(x, 0.25, z), Vector3(0.06, 0.42, 0.06))
				g.box("bark", Vector3(x, 0.7, -0.02), Vector3(0.07, 0.05, 0.56))
		"pot", "potted":
			g.tube("wall_brick", [Vector3.ZERO, Vector3(0, 0.36, 0), Vector3(0, 0.38, 0), Vector3(0, 0.44, 0)], [0.14, 0.21, 0.24, 0.24], 7, 0.4); g.cap("dirt", Vector3(0, 0.4, 0), 0.21, 7, Vector3.ZERO)
			if k == "potted":
				g.tube("leaf_oak", [Vector3(0, 0.4, 0), Vector3(0.03, 0.85, 0), Vector3(0.12, 0.95, 0)], [0.03, 0.02, 0.02], 3); g.tube("robe*glow", [Vector3(0.12, 0.95, 0), Vector3(0.18, 0.88, 0), Vector3(0.21, 0.74, 0)], [0.03, 0.1, 0.16], 5, 1, Color.WHITE * 3)
		"chime":
			g.tube("bark", [Vector3(0, -0.2, 0), Vector3(0, 1.9, 0), Vector3(0.25, 2.1, 0), Vector3(0.6, 2.05, 0)], [0.06, 0.05, 0.04, 0.03], 4)
			for i in 5: g.tube("pale", [Vector3(0.2 + i * 0.09, 1.9, 0.05 * (i % 2)), Vector3(0.2 + i * 0.09, 1.45 + 0.08 * (i % 3), 0.05 * (i % 2))], [0.022, 0.03], 4)
		"rug", "bluerug":
			for i in 5: g.box(("demon" if k == "rug" else "robe") if i % 2 == 0 else "teeth", Vector3(0, 0.02 + i * 0.012, 0), Vector3(2.0 - i * 0.36, 0.03, 1.4 - i * 0.26), Vector3.ZERO, (Color(0.8, 0.9, 1.2) if k == "rug" else Color(1.1, 1.5, 2.0)) if i % 2 == 0 else Color.WHITE, 2)
		"bench":
			g.tube("bark", [Vector3(-0.85, 0.42, 0), Vector3(0.85, 0.42, 0)], [0.2, 0.2], 7, 2); g.box("planks", Vector3(0, 0.57, 0), Vector3(1.7, 0.06, 0.36), Vector3.ZERO, Color(1.15, 1.1, 1), 2)
			for x in [-0.55, 0.55]: g.tube("bark", [Vector3(x, 0, -0.25), Vector3(x, 0.4, 0), Vector3(x, 0, 0.25)], [0.07, 0.09, 0.07], 4)
		"stoneseat":
			g.box("rock", Vector3(0, 0.22, 0), Vector3(0.9, 0.44, 0.8), Vector3(0, 0.05, 0), Color.WHITE, 1.5); g.box("rock", Vector3(0, 0.75, -0.34), Vector3(0.94, 1.1, 0.2), Vector3(-0.1, 0, 0.03), Color(0.9, 0.9, 0.95), 1.5)
			for x in [-0.42, 0.42]: g.box("rock", Vector3(x, 0.55, 0.03), Vector3(0.16, 0.26, 0.66), Vector3.ZERO, Color(1.05, 1.05, 1.05), 1.5)
		"statue":
			g.box("rock", Vector3(0, 0.1, 0), Vector3(0.8, 0.2, 0.7), Vector3.ZERO, Color(0.8, 0.8, 0.85), 1.5)
			for x in [-0.24, 0.24]: g.box("rock", Vector3(x, 0.95, 0), Vector3(0.2, 1.6, 0.3), Vector3(0, 0, -x * 0.2), Color.WHITE, 1.5)
			g.box("rock", Vector3(0, 1.8, 0), Vector3(0.66, 0.26, 0.32), Vector3(0, 0, 0.04), Color.WHITE, 1.5); g.box("rock", Vector3(0, 0.55, 0), Vector3(0.4, 0.8, 0.26), Vector3.ZERO, Color(0.9, 0.9, 0.9), 1.5); g.ball("pale", Vector3(0, 1.3, 0), Vector3(0.12, 0.12, 0.12), 4, 6)
		"bed":
			g.box("planks", Vector3(0, 0.2, 0), Vector3(1.1, 0.16, 2.1), Vector3.ZERO, Color.WHITE, 2); g.box("white", Vector3(0, 0.36, 0.1), Vector3(1.0, 0.2, 1.8), Vector3.ZERO, Color(0.78, 0.7, 0.42)); g.box("demon", Vector3(0, 0.41, 0.42), Vector3(1.08, 0.18, 1.2), Vector3.ZERO, Color(0.8, 0.9, 1.2), 2)
			g.ball("cloth", Vector3(0, 0.52, -0.72), Vector3(0.38, 0.12, 0.2), 4, 7); g.box("bark", Vector3(0, 0.5, -1.02), Vector3(1.16, 0.8, 0.1))
			for x in [-0.5, 0.5]: g.box("bark", Vector3(x, 0.2, 1.0), Vector3(0.12, 0.44, 0.12))
		"barrel":
			g.tube("planks", [Vector3.ZERO, Vector3(0, 0.25, 0), Vector3(0, 0.5, 0), Vector3(0, 0.75, 0), Vector3(0, 1.0, 0)], [0.32, 0.4, 0.43, 0.4, 0.32], 9, 2)
			for y in [0.2, 0.8]: g.tube("iron", [Vector3(0, y - 0.04, 0), Vector3(0, y + 0.04, 0)], [0.405, 0.405], 9, 0.2, Color(1.5, 1.5, 1.6))
			g.cap("planks", Vector3(0, 0.95, 0), 0.33, 9, Vector3.ZERO, Color(0.8, 0.8, 0.8))
		"trunk": trunk_base(g); trunk_lid(g, Vector3(0, 0.46, -0.31))
		"jarshelf":
			for x in [-0.77, 0.77]: g.box("oldplanks", Vector3(x, 0.74, 0), Vector3(0.07, 1.48, 0.36), Vector3.ZERO, Color(1.1, 0.95, 0.8), 2)
			for y in [0.18, 0.8, 1.42]: g.box("planks", Vector3(0, y, 0), Vector3(1.5, 0.06, 0.38), Vector3.ZERO, Color.WHITE, 2)
			g.box("oldplanks", Vector3(0, 0.8, -0.17), Vector3(1.5, 1.3, 0.03), Vector3.ZERO, Color(0.7, 0.62, 0.55), 2)
			for i in 8: jar(g, jar_at(i))
		"perch":
			g.tube("bark", [Vector3(0, -0.2, 0), Vector3(0.03, 0.7, 0), Vector3(0, 1.2, 0)], [0.07, 0.05, 0.05], 5, 2); g.tube("bark", [Vector3(-0.5, 1.2, 0), Vector3(0.5, 1.24, 0)], [0.04, 0.05], 5, 2); g.tube("pale", [Vector3(0, 1.1, 0.05), Vector3(0, 1.32, 0.05)], [0.05, 0.03], 4)
			for i in 3: g.tube("bark", [Vector3(0, 0.12, 0), Vector3(cos(i * 2.1) * 0.35, -0.03, sin(i * 2.1) * 0.35)], [0.05, 0.03], 4)
		"furrug", "manerug": # a pelt, legs and all
			var fur := "whitefur"
			var col := Color.WHITE if k == "furrug" else Color(0.17, 0.17, 0.23)
			var rim := []
			for i in 24:
				var a := TAU * i / 24
				var r := 1.0 + 0.34 * maxf(sin(a * 4 - PI / 2 + PI), 0.0) + 0.05 * (i % 2)
				rim.append(Vector3(cos(a) * 0.72 * r, 0.02, sin(a) * 0.55 * r))
			for i in 24: g.tri(fur, Vector3(0, 0.07, 0), rim[i], rim[(i + 1) % 24], Vector2(0.5, 0.5), Vector2(cos(i * 0.26), sin(i * 0.26)) + Vector2.ONE, Vector2(cos(i * 0.26 + 0.26), sin(i * 0.26 + 0.26)) + Vector2.ONE, Vector3(0, -2, 0), col * (0.92 if i % 2 else 1.0))
			for i in 24:
				var o: Vector3 = rim[i]
				Looks.tuft(g, fur, o + Vector3(0, 0.03, 0), Vector3(-o.z, 0, o.x).normalized() * 0.1, o * 1.2 + Vector3(0, 0.0, 0), col * 0.85)
			if k == "manerug":
				for i in 26: var a := i * 2.4; Looks.tuft(g, fur, Vector3(cos(a) * 0.02 * i, 0.06, sin(a) * 0.016 * i), Vector3(-sin(a), 0, cos(a)) * 0.08, Vector3(cos(a) * (0.02 * i + 0.2), 0.12, sin(a) * (0.016 * i + 0.2)), col * 1.3)
		"anglerlamp":
			g.tube("oldplanks", [Vector3(0, 0, 0), Vector3(0, 0.06, 0)], [0.2, 0.17], 8, 0.4); g.tube("skin", [Vector3(0, 0.05, 0), Vector3(-0.04, 0.6, 0), Vector3(0.05, 1.25, 0), Vector3(0.26, 1.42, 0), Vector3(0.36, 1.24, 0)], [0.05, 0.035, 0.026, 0.02, 0.014], 6, 3, Color(0.42, 0.33, 0.36))
			g.tube("jarglass", [Vector3(0.36, 1.24, 0), Vector3(0.36, 1.18, 0), Vector3(0.36, 0.96, 0)], [0.05, 0.13, 0.13], 8, 1); g.ball("white*glow", Vector3(0.36, 1.07, 0), Vector3(0.075, 0.09, 0.075), 5, 7)
		"sunjar":
			g.tube("jarglass", [Vector3(0, 0.0, 0), Vector3(0, 0.34, 0), Vector3(0, 0.4, 0)], [0.16, 0.16, 0.11], 9, 1); g.cap("jarglass", Vector3(0, 0.01, 0), 0.15, 9, Vector3(0, -1, 0)); g.tube("planks", [Vector3(0, 0.39, 0), Vector3(0, 0.46, 0)], [0.12, 0.125], 8, 0.2); g.cap("planks", Vector3(0, 0.46, 0), 0.125, 8, Vector3.ZERO)
			for i in 6: g.ball("white*glow", Vector3(cos(i * 1.9) * 0.07, 0.07 + i * 0.045, sin(i * 1.9) * 0.07), Vector3(0.055, 0.014, 0.045), 3, 6)
		"stormlamp":
			g.tube("rock", [Vector3(0, 0, 0), Vector3(0, 0.12, 0), Vector3(0, 0.3, 0)], [0.24, 0.2, 0.09], 7, 0.6)
			for i in 3: var a := i * TAU / 3; g.tube("iron", [Vector3(cos(a) * 0.08, 0.28, sin(a) * 0.08), Vector3(cos(a) * 0.24, 0.55, sin(a) * 0.24), Vector3(cos(a) * 0.1, 0.84, sin(a) * 0.1)], [0.03, 0.022, 0.006], 4, 1, Color(1.4, 1.4, 1.6))
			g.ball("white*glow", Vector3(0, 0.58, 0), Vector3(0.12, 0.15, 0.12), 4, 5, 0.18, 4)
		"glowjar":
			g.tube("wall_brick", [Vector3.ZERO, Vector3(0, 0.3, 0), Vector3(0, 0.36, 0)], [0.15, 0.22, 0.22], 7, 0.4); g.cap("dirt", Vector3(0, 0.33, 0), 0.2, 7, Vector3.ZERO)
			for i in 4:
				var o := Vector3(cos(i * 1.7) * 0.11, 0.33, sin(i * 1.7) * 0.11)
				g.tube("pale", [o, o * Vector3(1.4, 1, 1.4) + Vector3(0, 0.12 + 0.05 * i, 0)], [0.03, 0.025], 4); g.ball("white*glow", o * Vector3(1.4, 1, 1.4) + Vector3(0, 0.13 + 0.05 * i, 0), Vector3(0.1, 0.07, 0.1), 3, 6)
		"firebowl":
			g.tube("wall_brick", [Vector3(0, 0, 0), Vector3(0, 0.12, 0), Vector3(0, 0.35, 0), Vector3(0, 0.5, 0)], [0.22, 0.12, 0.34, 0.42], 8, 0.6); g.cap("bark", Vector3(0, 0.42, 0), 0.38, 8, Vector3.ZERO, Color(0.4, 0.3, 0.3))
		"moonlamp":
			g.tube("iron", [Vector3.ZERO, Vector3(0, 0.05, 0), Vector3(0, 0.1, 0), Vector3(0, 1.3, 0), Vector3(0.2, 1.55, 0), Vector3(0.42, 1.45, 0)], [0.24, 0.24, 0.05, 0.035, 0.03, 0.02], 6, 2, Color(1.4, 1.4, 1.6)); g.tube("white*glow", [Vector3(0.42, 1.47, 0), Vector3(0.42, 1.36, 0), Vector3(0.42, 1.14, 0)], [0.04, 0.15, 0.22], 6)
		_: if not Yard.mine(k): Wares.make(g, k)
	var tints := {"glowstone": Color(0.5, 1.0, 0.9), "ward": Color(0.75, 0.95, 1.0), "glowjar": Color(0.5, 1.0, 0.9), "moonlamp": Color(0.75, 0.75, 1.0), "anglerlamp": Color(1.0, 0.82, 0.45), "sunjar": Color(1.0, 0.86, 0.4), "stormlamp": Color(0.8, 0.93, 1.0)}
	tints.merge(Wares.SHINE)
	if k in ["glowjar", "moonlamp", "anglerlamp", "sunjar", "stormlamp"] or Wares.SHINE.has(k): # only the shining part takes the tint
		var am := g.mesh()
		for i in am.get_surface_count():
			if am.surface_get_material(i) == Kit.mat("white*glow"): am.surface_set_material(i, Kit.mat("white*glow", {"tint": tints[k]}))
		models[k] = am; return am
	models[k] = g.mesh({"tint": tints[k]} if tints.has(k) else {})
	return models[k]

func trunk_base(g: Geo) -> void:
	g.box("oldplanks", Vector3(0, 0.24, 0), Vector3(1.06, 0.44, 0.6), Vector3.ZERO, Color(1.25, 0.95, 0.72), 1.4); g.box("bark", Vector3(0, 0.445, 0), Vector3(0.96, 0.05, 0.5), Vector3.ZERO, Color(0.3, 0.26, 0.26))
	for x in [-0.36, 0.36]: g.box("iron", Vector3(x, 0.24, 0), Vector3(0.08, 0.46, 0.64), Vector3.ZERO, Color(1.7, 1.6, 1.6))
	for x in [-0.53, 0.53]:
		g.box("iron", Vector3(x, 0.24, 0), Vector3(0.05, 0.47, 0.63), Vector3.ZERO, Color(1.5, 1.4, 1.4)); g.tube("bark", [Vector3(x * 1.06, 0.34, -0.1), Vector3(x * 1.13, 0.27, 0), Vector3(x * 1.06, 0.34, 0.1)], [0.025, 0.025, 0.025], 4)
func trunk_lid(g: Geo, o: Vector3) -> void: # rounded, hinged at the back edge
	var n := 7
	for i in n:
		var a := PI * i / n
		var b := PI * (i + 1) / n
		var p := func(t: float, x: float, r: float) -> Vector3: return o + Vector3(x, 0.02 + sin(t) * 0.27 * r, 0.31 - cos(t) * 0.31 * r)
		g.quad("oldplanks", p.call(a, -0.54, 1), p.call(a, 0.54, 1), p.call(b, 0.54, 1), p.call(b, -0.54, 1), o + Vector3(0, 0, 0.31), Vector2(0.8, 0.12), Color(1.3, 1.0, 0.75) * (0.92 if i % 2 else 1.05))
		for x in [-0.54, 0.54]: g.tri("oldplanks", o + Vector3(x, 0.02, 0.31), p.call(a, x, 1), p.call(b, x, 1), Vector2(0.2, 0.3), Vector2(0, 0.3), Vector2(0.2, 0), o + Vector3(0, 0.1, 0.31), Color(1.1, 0.85, 0.65))
		for x in [-0.36, 0.36]: g.quad("iron", p.call(a, x - 0.04, 1.06), p.call(a, x + 0.04, 1.06), p.call(b, x + 0.04, 1.06), p.call(b, x - 0.04, 1.06), o + Vector3(0, 0, 0.31), Vector2(0.1, 0.1), Color(1.7, 1.6, 1.6))
	g.box("bark", o + Vector3(0, 0.02, 0.31), Vector3(1.04, 0.03, 0.58), Vector3.ZERO, Color(0.5, 0.42, 0.4)); g.box("iron", o + Vector3(0, 0.0, 0.63), Vector3(0.14, 0.18, 0.04), Vector3.ZERO, Color(2.6, 2.1, 1.1))
func dress_trunk(b: Node3D) -> Node3D: # returns the lid
	var g := Geo.new()
	trunk_base(g); Kit.show_mesh(g.mesh(), b)
	var l := Geo.new()
	trunk_lid(l, Vector3.ZERO)
	var lid := Node3D.new()
	lid.position = Vector3(0, 0.46, -0.31); b.add_child(lid); Kit.show_mesh(l.mesh(), lid)
	return lid
static func jar_at(i: int) -> Vector3: return Vector3(-0.54 + (i % 4) * 0.36, 0.83 if i < 4 else 0.21, 0.0)
func jar(g: Geo, o: Vector3) -> void:
	g.tube("jarglass", [o + Vector3(0, 0.0, 0), o + Vector3(0, 0.3, 0)], [0.125, 0.125], 8, 1); g.cap("jarglass", o + Vector3(0, 0.01, 0), 0.12, 8, o - Vector3(0, 1, 0)); g.tube("jarglass", [o + Vector3(0, 0.3, 0), o + Vector3(0, 0.35, 0)], [0.125, 0.09], 8, 0.2)
	g.tube("planks", [o + Vector3(0, 0.34, 0), o + Vector3(0, 0.4, 0)], [0.095, 0.1], 8, 0.2, Color(1.2, 1, 0.8)); g.cap("planks", o + Vector3(0, 0.4, 0), 0.1, 8, o, Color(1.25, 1.05, 0.85))
func fill_jars(t: Dictionary) -> void: # you can see what is in each one
	if t.has("inside"): t.inside.queue_free()
	t.inside = Node3D.new(); t.node.add_child(t.inside)
	var i := 0
	for k in t.box:
		var o := Build.jar_at(i)
		for j in mini(t.box[k], 3):
			var s := Kit.sprite("i_" + k, 0.17)
			s.position = o + [Vector3(-0.03, 0.1, 0.03), Vector3(0.035, 0.13, -0.02), Vector3(0, 0.22, 0.01)][j]; t.inside.add_child(s)
		i += 1
func fill_plot(t: Dictionary) -> void: # earth, dark when wet, and what grows in it
	var stage := 0.0 if t.g < 0.12 else (1.0 if t.g >= 1.0 else ceilf(t.g * 5.0) / 6.0)
	var key := "%s %.2f %s" % [t.crop, stage, t.wet > 0]
	if t.look == key: return
	t.look = key
	if t.has("inside"): t.inside.queue_free()
	if not models.has(key):
		var g := Geo.new()
		var c := Color(0.62, 0.55, 0.52) if t.wet > 0 else Color(1.25, 1.1, 1.0)
		for i in 4: # four rows
			var z := -0.4 + i * 0.27
			g.quad("dirt", Vector3(-0.85, 0.12, z - 0.135), Vector3(0.85, 0.12, z - 0.135), Vector3(0.85, 0.2, z), Vector3(-0.85, 0.2, z), Vector3(0, -9, 0), Vector2(1.6, 0.3), c); g.quad("dirt", Vector3(-0.85, 0.2, z), Vector3(0.85, 0.2, z), Vector3(0.85, 0.12, z + 0.135), Vector3(-0.85, 0.12, z + 0.135), Vector3(0, -9, 0), Vector2(1.6, 0.3), c * 0.9)
		if t.crop != "": Wares.crop(g, t.crop, stage)
		models[key] = g.mesh()
	t.inside = Kit.show_mesh(models[key], t.node)
func grow(part: float) -> void: # how much of a day went by. Wet earth grows three times as fast
	for t in things:
		if t.kind != "plot": continue
		var damp := minf(part, t.wet * 0.12)
		if t.crop != "": t.g = minf(t.g + (part * 2.0 + damp * 4.0) * (1.6 if things.any(func(q): return q.kind == "growcandle" and q.node.global_position.distance_to(t.node.global_position) < 7.0) else 1.0), 1.0)
		t.wet = maxf(t.wet - part / 0.12, 0.0); fill_plot(t)
func add_thing(k: String, p: Vector3, rot: float) -> Dictionary:
	var t := {"kind": k, "p": p, "rot": rot, "node": null}
	var b := StaticBody3D.new()
	b.collision_layer = 4; b.collision_mask = 0
	var cs := CollisionShape3D.new()
	cs.shape = BoxShape3D.new()
	var s: Vector3 = SOLID.get(k, Vector3(0.4, 0.06, 0.4) if k != "rug" else Vector3(2, 0.05, 1.4))
	if k in ["torch", "redtorch", "bluetorch", "chime"]: s = Vector3(0.2, 1.3, 0.2)
	cs.shape.size = s; cs.position.y = s.y / 2
	b.add_child(cs); b.set_meta("thing", t)
	if BACK.has(k):
		var bc := CollisionShape3D.new()
		bc.shape = BoxShape3D.new(); bc.shape.size = BACK[k][1]; bc.position = BACK[k][0]; b.add_child(bc)
	if k == "trunk": t.box = {}; t.lid = dress_trunk(b)
	elif not Craft.SPANS.has(k) and not Yard.LINES.has(k) and not k in Yard.SETS: 
		if k == "wardrobe": t.box = {}
		Kit.show_mesh(model(k), b)
	if k == "jarshelf": t.box = {}
	if k == "plot": t.node = b; t.merge({"crop": "", "g": 0.0, "wet": 0.0, "look": ""}); fill_plot(t)
	var fl := {"forge": [0.55, Vector3(-0.35, 1.2, -0.05)], "torch": [0.42, Vector3(0, 1.22, 0)], "redtorch": [0.42, Vector3(0, 1.22, 0), Color(1, 0.2, 0.14)], "bluetorch": [0.42, Vector3(0, 1.22, 0), Color(0.35, 0.6, 1)], "hearth": [0.85, Vector3(0, 0.55, 0.12)], "firebowl": [0.75, Vector3(0, 0.8, 0)], "candle": [0.16, Vector3(0, 0.41, 0)], "goblincandle": [0.16, Vector3(0, 0.41, 0), Color(0.6, 1, 0.35)], "growcandle": [0.16, Vector3(0, 0.41, 0), Color(1, 0.6, 0.8)], "starcandle": [0.16, Vector3(0, 0.41, 0), Color(0.6, 0.7, 1)], "campfire": [0.95, Vector3(0, 0.5, 0)]}
	if fl.has(k):
		var f := Kit.sprite("flame", fl[k][0], 1.0)
		if fl[k].size() > 2: f.material_override = Kit.mat("flame_pale", {"bill": 1.0, "glow": 1.0, "tint": fl[k][2]})
		f.position = fl[k][1]
		b.add_child(f)
	b.position = p; b.rotation.y = rot
	add_child(b); t.node = b; things.append(t)
	return t
func drop_thing(t: Dictionary) -> void:
	main.painting.dropped(t)
	things.erase(t)
	if t.node: t.node.queue_free()

func chimney(t: Dictionary) -> void:
	var up: Vector3 = t.p + Vector3(0, 1.55, 0) + Basis(Vector3.UP, t.rot) * Vector3(0, 0, -0.1)
	var hit: Dictionary = main.ray(up + Vector3(0, 0.3, 0), up + Vector3(0, 14, 0), 4)
	if hit.is_empty(): return
	var top: float = hit.position.y + 1.3
	var ring := func(y: float, r: float) -> Array:
		var o := []
		for i in 4: o.append(Vector3(up.x, y, up.z) + Basis(Vector3.UP, t.rot) * (Vector3([-1, 1, 1, -1][i], 0, [-1, -1, 1, 1][i]) * r))
		return o
	add_piece(piece("chimney", "stone", ring.call(up.y, 0.42), ring.call(top, 0.32)))

func take_down(hit: Dictionary) -> void:
	if hit.is_empty(): return
	var o: Object = hit.collider
	var road: Dictionary = main.yard.path_at(hit.position) if not o.has_meta("thing") and not o.has_meta("piece") else {}
	if o.has_meta("thing") or road:
		var t: Dictionary = road if road else o.get_meta("thing")
		for i in t.get("box", {}): main.give(i, t.box[i], false) # whatever was inside
		if t.get("crop", "") != "": main.give(t.crop, Wares.CROPS[t.crop][2] if t.g >= 1.0 else 1, false)
		if t.has("temp"): main.arts.fade_pot(main.arts.temps.filter(func(q): return q.kind == "pot")[0]); return
		drop_thing(t); main.herd.startle(t.p, 2.2); main.craft.settle(t.p)
		if t.kind == "hearth": main.give("stone", 8, false)
		elif t.kind == "cauldron": main.give("stone", 5, false)
		elif Craft.STATIONS.has(t.kind):
			for i in Craft.STATIONS[t.kind][1]: main.give(i, Craft.STATIONS[t.kind][1][i], false)
		elif t.has("span"): main.give(t.kind, t.n, false)
		elif t.has("yard"): main.give(t.kind, main.yard.worth(t), false)
		else: main.give(t.kind, 1, false)
	elif o.has_meta("piece"):
		var p: Dictionary = o.get_meta("piece")
		remember(); main.craft.settle(p.a[0])
		main.give(p.mat, p.cost, false)
		undo[-1].cost = {p.mat: -p.cost}
		if p.kind in ["roof", "gable"]:
			for q in pieces.duplicate():
				if q.room == p.room and q.kind in ["roof", "gable"]:
					if not is_same(q, p) and q.cost > 0: main.give(q.mat, q.cost, false); undo[-1].cost[q.mat] = undo[-1].cost.get(q.mat, 0) - q.cost
					drop_piece(q)
			if p.room >= 0: rooms[p.room].roof = false
		else: drop_piece(p)
	else:
		main.say("You didn't make that"); return
	Kit.sfx("whack")

func refresh_windows() -> void:
	for p in pieces:
		if p.kind == "window": draw_piece(p)

func pack_piece(p: Dictionary) -> Dictionary:
	var q := {"kind": p.kind, "mat": p.mat, "a": p.a.duplicate(), "b": p.b.duplicate(), "tint": p.tint, "open": p.open, "room": p.room, "cost": p.cost, "node": null}
	if main.net.on and p.has("nid"): q.nid = p.nid
	for k in Yard.KEEP: if p.has(k): q[k] = p[k].duplicate() if p[k] is Dictionary else p[k]
	return q
func pack_thing(t: Dictionary) -> Array: return [t.kind, t.p, t.rot, t.get("box", {}).duplicate(), t.get("on", []), [t.crop, t.g, t.wet] if t.kind == "plot" else [], t.get("dye", ""), {"span": t.span, "n": t.n} if t.has("span") else ({"pic": t.pic} if t.has("pic") else ({"art": t.art} if t.has("art") else ({"yard": t.yard.duplicate(true)} if t.has("yard") else {})))]
func pack() -> Dictionary:
	if main.mode == "paint": main.painting.keep()
	return {"pieces": pieces.map(pack_piece), "rooms": rooms.duplicate(true), "things": things.filter(func(t): return not t.has("temp")).map(pack_thing)}
func unpack(s: Dictionary) -> void:
	for p in s.pieces: add_piece(p)
	rooms.assign(s.rooms)
	for t in s.things: unpack_thing(t)
func unpack_thing(t: Array) -> Dictionary:
	var n := add_thing(t[0], t[1], t[2])
	if t.size() > 3 and n.has("box"):
		n.box = t[3].duplicate()
		if t[0] == "jarshelf": fill_jars(n)
	if t.size() > 4 and t[4]: n.on = t[4]
	if t.size() > 6 and t[6] != "": n.dye = t[6]; main.hobby.colour(n)
	if t.size() > 7 and t[7].has("span"): n.span = t[7].span; n.n = t[7].n; n.up = true; main.craft.span(n)
	if t.size() > 7 and t[7].has("yard"): n.yard = t[7].yard.duplicate(true); main.yard.dress(n)
	if t.size() > 7 and t[7].has("art"): n.art = t[7].art; main.painting.dress(n)
	if t.size() > 7 and t[7].has("pic"): n.pic = t[7].pic; n.up = true; main.photo.dress(n)
	if t.size() > 5 and t[5]: n.crop = t[5][0]; n.g = t[5][1]; n.wet = t[5][2]; fill_plot(n)
	return n
