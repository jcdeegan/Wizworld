class_name Land extends Node3D
# The ground: an endless sheet of heights you can reshape, one corner every 2 metres, in tiles of 40 m.
# The place where you fell (tiles 0 to 8) is always here, in flat arrays. Everything past it comes and goes with you, see roam.gd.
# Heights are asked for by corner number. Corner 0,0 is at -HALF,-HALF, and numbers run on for ever both ways.
const N := 181
const STEP := 2.0
const HALF := 180.0
const CH := 20
const RUIN := Vector2(62, 46)
const LAKE := Vector2(-48, 30)
const HILL := Vector2(30, -78)
var bio := Biomes.new()
var h := PackedFloat32Array()
var first := PackedFloat32Array()
var dirt := PackedFloat32Array()
var tone := PackedColorArray()
var more := PackedColorArray()
var ids := PackedByteArray()
var tiles := {} # tile -> {h, tone, more, ids}: only the ones near you
var mods := {} # tile -> {corner: height}: what you changed past the first island, kept for ever
var soil := {} # corners past the first island where you turned the earth
var chunks := {}
var mat := ShaderMaterial.new()
var ice := ShaderMaterial.new()
var water: MeshInstance3D
var dirty := {}

func build(sd: int, wide := true) -> void:
	bio.setup(sd, wide)
	h.resize(N * N); dirt.resize(N * N); dirt.fill(0.0); tone.resize(N * N); tone.fill(Color(1, 1, 1, 0)); more.resize(N * N); more.fill(Color(0, 0, 0, 0)); ids.resize(N * N)
	var near := {}
	for j in N:
		for i in N:
			var p := Vector2(i, j) * STEP - Vector2(HALF, HALF)
			var k := j * N + i
			if not wide or p.length() < 108.0: h[k] = bio.isle(p, not wide)
			else:
				var c := Vector2i(i / CH, j / CH)
				if not near.has(c): near[c] = bio.around(p.x, p.y)
				var s := bio.sample(p.x, p.y, near[c])
				h[k] = s[0]; tone[k] = s[1]; more[k] = s[2]; ids[k] = s[3]
			if p.length() < 8.0: dirt[k] = 1.0
	first = h.duplicate()
	mat.shader = load("res://shaders/ground.gdshader")
	for t in ["grass", "dirt", "sand", "rock", "snow", "cinder"]: mat.set_shader_parameter(t, Kit.tex(t))
	ice.shader = load("res://shaders/ice.gdshader"); ice.set_shader_parameter("tex", Kit.tex("ice")); ice.render_priority = 1 # on top of the water
	var w := PlaneMesh.new()
	w.size = Vector2(976, 976); w.subdivide_width = 60; w.subdivide_depth = 60 # squares of exactly 16 m, so it can follow you in steps
	var wm := ShaderMaterial.new()
	wm.shader = load("res://shaders/water.gdshader"); wm.set_shader_parameter("tex", Kit.tex("water")); w.material = wm
	water = Kit.show_mesh(w, self)

func finish() -> void:
	for cj in (N - 1) / CH:
		for ci in (N - 1) / CH: make(Vector2i(ci, cj))

static func home_tile(c: Vector2i) -> bool: return c.x >= 0 and c.y >= 0 and c.x < 9 and c.y < 9
static func tile_of(x: float, z: float) -> Vector2i: return Vector2i(floori((x + HALF) / (CH * STEP)), floori((z + HALF) / (CH * STEP)))
static func tile_mid(c: Vector2i) -> Vector2: return (Vector2(c) + Vector2(0.5, 0.5)) * CH * STEP - Vector2(HALF, HALF)
static func inside(i: int, j: int) -> bool: return i >= 0 and j >= 0 and i < N and j < N
static func chunk(i: int, j: int) -> Vector2i: return Vector2i(floori(i / float(CH)), floori(j / float(CH)))
static func spot(i: int, j: int, c: Vector2i) -> int: return (j - c.y * CH) * CH + i - c.x * CH

func at(i: int, j: int) -> float:
	if i >= 0 and j >= 0 and i < N and j < N: return h[j * N + i]
	var c := Vector2i(floori(i / float(CH)), floori(j / float(CH)))
	var t = tiles.get(c)
	if t != null: return t.h[(j - c.y * CH) * CH + i - c.x * CH]
	if mods.has(c) and mods[c].has(Vector2i(i, j)): return mods[c][Vector2i(i, j)]
	var x := i * STEP - HALF
	var z := j * STEP - HALF
	return bio.sample(x, z, bio.around(x, z))[0]
func look(i: int, j: int) -> Array: # [tone, more, biome]
	if inside(i, j): return [tone[j * N + i], more[j * N + i], ids[j * N + i]]
	var c := chunk(i, j)
	var t = tiles.get(c)
	if t != null:
		var k := spot(i, j, c)
		return [t.tone[k], t.more[k], t.ids[k]]
	var x := i * STEP - HALF
	var z := j * STEP - HALF
	return bio.sample(x, z, bio.around(x, z)).slice(1)
func biome(x: float, z: float) -> int: return look(roundi((x + HALF) / STEP), roundi((z + HALF) / STEP))[2]
func lava(x: float, z: float) -> bool: # in Hell the low ground is all on fire, even what you dig yourself
	return look(roundi((x + HALF) / STEP), roundi((z + HALF) / STEP))[1].a > 0.97 and y(x, z) < Biomes.LAVA + 0.2
func soiled(i: int, j: int) -> float: return dirt[j * N + i] if inside(i, j) else (1.0 if soil.has(Vector2i(i, j)) else 0.0)
func turn_soil(i: int, j: int) -> void:
	if inside(i, j): dirt[j * N + i] = 1.0
	else: soil[Vector2i(i, j)] = true
static func corner(x: float, z: float) -> Vector2i: return Vector2i(roundi((x + HALF) / STEP), roundi((z + HALF) / STEP))
func norm(i: int, j: int) -> Vector3: return Vector3(at(i - 1, j) - at(i + 1, j), STEP * 2.0, at(i, j - 1) - at(i, j + 1)).normalized()

func y(x: float, z: float) -> float:
	var u := (x + HALF) / STEP
	var v := (z + HALF) / STEP
	var i := floori(u)
	var j := floori(v)
	var f := u - i
	var g := v - j
	var a := at(i, j)
	var d := at(i + 1, j + 1)
	if f > g:
		var b := at(i + 1, j)
		return a + (b - a) * f + (d - b) * g
	var c := at(i, j + 1)
	return a + (c - a) * g + (d - c) * f

func slope(x: float, z: float) -> float: return norm(floori((x + HALF) / STEP), floori((z + HALF) / STEP)).y
func frozen(x: float, z: float) -> bool: return chunks.has(tile_of(x, z)) and chunks[tile_of(x, z)].size() > 2 and look(roundi((x + HALF) / STEP), roundi((z + HALF) / STEP))[1].g > 0.45

# ---------- tiles past the first island ----------
func sheet(c: Vector2i, near: Array) -> Dictionary: # safe on another thread
	var t := {"h": PackedFloat32Array(), "tone": PackedColorArray(), "more": PackedColorArray(), "ids": PackedByteArray()}
	for j in CH:
		for i in CH:
			var s := bio.sample((c.x * CH + i) * STEP - HALF, (c.y * CH + j) * STEP - HALF, near)
			t.h.append(s[0]); t.tone.append(s[1]); t.more.append(s[2]); t.ids.append(s[3])
	return t
func near_tile(c: Vector2i) -> Array:
	var m := tile_mid(c)
	return bio.around(m.x, m.y)
func keep(c: Vector2i, t: Dictionary) -> void:
	for q in mods.get(c, {}): t.h[spot(q.x, q.y, c)] = mods[c][q]
	tiles[c] = t
func forget(c: Vector2i) -> void:
	tiles.erase(c)
	if chunks.has(c) and not home_tile(c): chunks[c][0].get_parent().queue_free(); chunks.erase(c)

func make(c: Vector2i) -> void:
	var v := PackedVector3Array()
	var n := PackedVector3Array()
	var col := PackedColorArray()
	var ua := PackedVector2Array()
	var ub := PackedVector2Array()
	var idx := PackedInt32Array()
	var side := CH + 3 # one extra corner all round, for the slopes
	var hs := PackedFloat32Array()
	for j in side:
		for i in side: hs.append(at(c.x * CH + i - 1, c.y * CH + j - 1))
	var cold := PackedByteArray()
	var any_ice := false
	for j in CH + 1:
		for i in CH + 1:
			var gi := c.x * CH + i
			var gj := c.y * CH + j
			var k := (j + 1) * side + i + 1
			var q := Vector3(gi * STEP - HALF, hs[k], gj * STEP - HALF)
			var m := Vector3(hs[k - 1] - hs[k + 1], STEP * 2.0, hs[k - side] - hs[k + side]).normalized()
			var l := look(gi, gj)
			v.append(q); n.append(m)
			var snow: float = l[0].a
			var sand: float = 1.0 if q.y < 0.9 and l[1].b < 0.3 else l[1].r
			col.append(Color(sand if snow < 0.4 or q.y < -0.2 else 0.0, clampf((0.80 - m.y) * 6.0, 0, 1), maxf(soiled(gi, gj), l[1].b), snow))
			ua.append(Vector2(l[0].r, l[0].g)); ub.append(Vector2(l[0].b, l[1].a))
			var fr: bool = l[1].g > 0.45
			cold.append(1 if fr else 0)
			if fr and q.y < 0.2: any_ice = true
	var faces := PackedVector3Array()
	var slab := Geo.new() if any_ice else null
	var slab_faces := PackedVector3Array()
	for j in CH:
		for i in CH:
			var a := j * (CH + 1) + i
			for k in [a, a + 1, a + CH + 2, a, a + CH + 2, a + CH + 1]:
				idx.append(k); faces.append(v[k])
			if any_ice and cold[a] + cold[a + 1] + cold[a + CH + 1] + cold[a + CH + 2] >= 2 and minf(minf(v[a].y, v[a + 1].y), minf(v[a + CH + 1].y, v[a + CH + 2].y)) < 0.2:
				for k in [a, a + 1, a + CH + 2, a, a + CH + 2, a + CH + 1]: slab_faces.append(Vector3(v[k].x, 0.1, v[k].z))
	var arr := []
	arr.resize(Mesh.ARRAY_MAX)
	arr[Mesh.ARRAY_VERTEX] = v; arr[Mesh.ARRAY_NORMAL] = n; arr[Mesh.ARRAY_COLOR] = col; arr[Mesh.ARRAY_INDEX] = idx; arr[Mesh.ARRAY_TEX_UV] = ua; arr[Mesh.ARRAY_TEX_UV2] = ub
	var am := ArrayMesh.new()
	am.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arr)
	am.surface_set_material(0, mat)
	if not chunks.has(c):
		var body := StaticBody3D.new()
		body.collision_layer = 1
		var cs := CollisionShape3D.new()
		cs.shape = ConcavePolygonShape3D.new()
		body.add_child(cs); add_child(body)
		chunks[c] = [Kit.show_mesh(am, body), cs]
		chunks[c][0].extra_cull_margin = 1.0
	chunks[c][0].mesh = am
	chunks[c][1].shape.set_faces(faces)
	if chunks[c].size() > 2: chunks[c].pop_back().queue_free()
	if not slab_faces.is_empty(): # ice you can walk on
		var b2 := StaticBody3D.new()
		b2.collision_layer = 2
		var c2 := CollisionShape3D.new()
		c2.shape = ConcavePolygonShape3D.new(); c2.shape.backface_collision = true; c2.shape.set_faces(slab_faces); b2.add_child(c2)
		var ups := PackedVector3Array()
		ups.resize(slab_faces.size()); ups.fill(Vector3.UP)
		var ia := []
		ia.resize(Mesh.ARRAY_MAX); ia[Mesh.ARRAY_VERTEX] = slab_faces; ia[Mesh.ARRAY_NORMAL] = ups
		var im := ArrayMesh.new()
		im.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, ia); im.surface_set_material(0, ice)
		Kit.show_mesh(im, b2); chunks[c][0].get_parent().add_child(b2); chunks[c].append(b2)

# change(point, old height, distance) -> new height
func edit(p: Vector3, r: float, change: Callable, mark := true) -> void:
	var lo := Vector2i(floori((p.x - r + HALF) / STEP), floori((p.z - r + HALF) / STEP))
	var hi := Vector2i(floori((p.x + r + HALF) / STEP) + 1, floori((p.z + r + HALF) / STEP) + 1)
	for j in range(lo.y, hi.y + 1):
		for i in range(lo.x, hi.x + 1):
			var q := Vector2(i * STEP - HALF, j * STEP - HALF)
			var was := at(i, j)
			var now := clampf(change.call(q, was, q.distance_to(Vector2(p.x, p.z))), -22.0, 60.0)
			if now == was: continue
			if inside(i, j): h[j * N + i] = now
			var c := chunk(i, j)
			if tiles.has(c): tiles[c].h[spot(i, j, c)] = now
			if not inside(i, j):
				if not mods.has(c): mods[c] = {}
				mods[c][Vector2i(i, j)] = now
			if mark: turn_soil(i, j)
			if told.is_valid(): told.call(i, j, now)
			for a in [i - 1, i, i + 1]:
				for b in [j - 1, j, j + 1]: dirty[chunk(a, b)] = true
var told := Callable() # playing together: every corner that moves
func set_corner(i: int, j: int, y: float) -> void: # somebody else moved it
	if inside(i, j): h[j * N + i] = y
	var c := chunk(i, j)
	if tiles.has(c): tiles[c].h[spot(i, j, c)] = y
	if not inside(i, j):
		if not mods.has(c): mods[c] = {}
		mods[c][Vector2i(i, j)] = y
	turn_soil(i, j)
	for a in [i - 1, i, i + 1]:
		for b in [j - 1, j, j + 1]: dirty[chunk(a, b)] = true
func flush() -> void:
	for c in dirty:
		if chunks.has(c): make(c)
	dirty.clear()

func pack() -> Dictionary:
	var d := {}
	for k in h.size():
		if absf(h[k] - first[k]) > 0.001: d[k] = h[k]
	for c in mods: d.merge(mods[c])
	return d
func unpack(d: Dictionary) -> void:
	for k in d:
		if k is Vector2i:
			var c := chunk(k.x, k.y)
			if not mods.has(c): mods[c] = {}
			mods[c][k] = d[k]; soil[k] = true
		else: h[k] = d[k]; dirt[k] = 1.0
