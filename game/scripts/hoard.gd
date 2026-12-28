class_name Hoard extends Node3D
# Torn map pieces, the map they make, and what is buried at the cross. Also the lighthouses you lit.
# A treasure is kept in sites.state under a key of its own, so it is saved and shared like any old trunk. Words are SUGGESTED.
const NEED := 3
const DIGS := 5
const WIDE := 230.0 # how much land the map shows
const DOTS := 72
const CURIOS := ["musicbox", "snowglobe", "chinacat", "shipbell", "oldclock", "woodduck", "teapot", "marblehead", "shipbottle"]
const FANCY := ["anglerlamp", "sunjar", "stormlamp", "moonlamp", "fairyjar", "starcandle", "goldpaint", "starlens", "ward"]
const WAYS := ["north", "northwest", "west", "southwest", "south", "southeast", "east", "northeast"]
var main: Node
var pic: ImageTexture # the map you are looking at
var pic_of := Sites.NONE
var job := -1
var img: Image
var marks := {} # key -> the cross or the chest that is standing there now
var beams := {} # lit lighthouse -> its light
var tick := 0.0
var t := 0.0

func _exit_tree() -> void: if job >= 0: WorkerThreadPool.wait_for_task_completion(job); job = -1
static func key(n: int) -> Vector2i: return Vector2i(-900000 - n, 0)
func state() -> Dictionary: return main.sites.state
func open_one() -> Vector2i: # the treasure still in the ground, if any
	var n := 0
	while state().has(key(n)):
		if state()[key(n)].get("dug", 0) < DIGS: return key(n)
		n += 1
	return Sites.NONE

# ---------- pieces and maps ----------
func use(k: String, alt: bool) -> bool:
	if alt or not k in ["mapscrap", "treasuremap"]: return false
	if k == "treasuremap":
		if open_one() == Sites.NONE: main.say("Somebody dug this one up already"); main.give(k, -1, false); return true
		look(); return true
	if main.count(k) < NEED: main.say("%d of %d pieces. The rest must be in some other old place" % [main.count(k), NEED]); Kit.sfx("page", -4); return true
	if open_one() != Sites.NONE and main.count("treasuremap") > 0: main.say("Follow the map you have first"); return true
	if open_one() == Sites.NONE and not bury(): main.say("The pieces do not fit here. Try somewhere else"); return true
	main.give("mapscrap", -NEED, false); main.give("treasuremap", 1); Kit.sfx("page"); Kit.sfx("twinkle", -4); look()
	return true
func bury() -> bool: # decides where it has been lying all this time
	var n := 0
	while state().has(key(n)): n += 1
	var r := RandomNumberGenerator.new(); r.seed = hash([main.sd, n, 77]); var bio: Biomes = main.land.bio; var me: Vector3 = main.player.position
	for go in 90:
		var v := Vector2(me.x, me.z) + Vector2.from_angle(r.randf() * TAU) * r.randf_range(150.0, 380.0); var near := bio.around(v.x, v.y); var s := bio.sample(v.x, v.y, near)
		if s[0] < 1.4 or s[0] > 40.0 or s[3] in [Biomes.HELL, Biomes.OCEAN]: continue
		if [Vector2(2, 0), Vector2(-2, 0), Vector2(0, 2), Vector2(0, -2)].any(func(o): return absf(bio.sample(v.x + o.x, v.y + o.y, near)[0] - s[0]) > 1.3): continue
		var p := Vector3(v.x, s[0], v.y); main.sites.ready_for(Land.tile_of(v.x, v.y), true)
		if main.sites.holds(p, 4.0) or main.build.room_at(p) >= 0 or main.build.things.any(func(q): return q.p.distance_to(p) < 5.0) or main.build.pieces.any(func(q): return q.a[0].distance_to(p) < 9.0): continue
		var box := {"gold": r.randi_range(8, 16), CURIOS[r.randi() % CURIOS.size()]: 1, FANCY[r.randi() % FANCY.size()]: 1}
		for i in 2: var f: String = Works.FINE[r.randi() % Works.FINE.size()]; box[f] = box.get(f, 0) + 1
		state()[key(n)] = {"p": p, "dug": 0, "trunks": {0: box}}; return true
	return false
func look() -> void:
	var c := open_one(); main.open("treasure")
	if pic_of == c and pic: return
	pic = null; pic_of = c; var o: Vector3 = state()[c].p; var bio: Biomes = main.land.bio; var mid := middle(c); var near := []
	for i in 3: for j in 3: near.append(bio.around(mid.x + (i - 1) * WIDE / 3, mid.y + (j - 1) * WIDE / 3))
	if job >= 0: WorkerThreadPool.wait_for_task_completion(job)
	job = WorkerThreadPool.add_task(func() -> void: img = draw_land(bio, mid, near, hash([o])))
func middle(c: Vector2i) -> Vector2: # the cross is never quite in the middle
	var h := absi(hash([c, main.sd])); return Vector2(state()[c].p.x, state()[c].p.z) + Vector2.from_angle(h % 628 / 100.0) * WIDE * 0.24
static func draw_land(bio: Biomes, mid: Vector2, near: Array, sd: int) -> Image: # ink on old paper
	var h := PackedFloat32Array(); var b := PackedInt32Array(); h.resize(DOTS * DOTS); b.resize(DOTS * DOTS); var r := RandomNumberGenerator.new(); r.seed = sd
	for j in DOTS:
		for i in DOTS:
			var p := mid + (Vector2(i, j) / (DOTS - 1.0) - Vector2(0.5, 0.5)) * WIDE; var s := bio.sample(p.x, p.y, near[mini(i * 3 / DOTS, 2) * 3 + mini(j * 3 / DOTS, 2)]); h[j * DOTS + i] = s[0]; b[j * DOTS + i] = s[3]
	var N := DOTS * 4; var im := Image.create(N, N, false, Image.FORMAT_RGBA8); var paper := Color(0.87, 0.77, 0.56); var ink := Color(0.36, 0.22, 0.14)
	var high := func(x: float, y: float) -> float:
		var u := clampf(x / 4.0, 0, DOTS - 1.01); var v := clampf(y / 4.0, 0, DOTS - 1.01); var i := int(u); var j := int(v); return lerpf(lerpf(h[j * DOTS + i], h[j * DOTS + i + 1], u - i), lerpf(h[(j + 1) * DOTS + i], h[(j + 1) * DOTS + i + 1], u - i), v - j)
	var edge := FastNoiseLite.new(); edge.seed = sd; edge.frequency = 0.06
	for y in N:
		for x in N:
			var e := mini(mini(x, y), mini(N - x, N - y)) + edge.get_noise_2d(x, y) * 7.0
			if e < 5.0: continue # torn
			var a: float = high.call(x, y); var c := paper * (0.95 + edge.get_noise_2d(x * 0.4, y * 0.4) * 0.12)
			if a < 0.0:
				c = c.lerp(Color(0.42, 0.55, 0.55), 0.42)
				if y % 9 == 0 and (x / 7 + y / 9 * 3) % 4 < 2: c = c.lerp(Color(0.2, 0.32, 0.38), 0.55)
			else: c = c.lerp(Color(0.62, 0.5, 0.3), clampf(a / 70.0, 0, 0.5))
			var right: float = high.call(x + 1.0, y); var down: float = high.call(x, y + 1.0)
			if (a < 0.0) != (right < 0.0) or (a < 0.0) != (down < 0.0): c = ink
			elif a > 0 and (floori(a / 4.0) != floori(right / 4.0) or floori(a / 4.0) != floori(down / 4.0)): c = c.lerp(ink, 0.38)
			if e < 8.0: c = c.darkened(0.35)
			c.a = 1.0; im.set_pixel(x, y, c)
	for i in 90: # little trees where there are woods, little hills of sand
		var x := r.randi_range(14, N - 14); var y := r.randi_range(16, N - 12); var w: int = b[(y / 4) * DOTS + x / 4]
		if h[(y / 4) * DOTS + x / 4] < 1.0: continue
		if w in [Biomes.REDWOOD, Biomes.SNOWPINE, Biomes.HOME, Biomes.OVERGROWN, Biomes.JUNGLE]: for k in 7: for q in k / 2 + 1: im.set_pixel(x - q, y - 7 + k, ink); im.set_pixel(x + q, y - 7 + k, ink)
		elif w in [Biomes.DESERT, Biomes.BEACH]: for k in 9: im.set_pixel(x - 4 + k, y - int(sin(k * PI / 8) * 3), ink)
		elif i % 2: for k in 3: im.set_pixel(x + k * 2 - 2, y - 1 - k % 2, ink); im.set_pixel(x + k * 2 - 2, y - k % 2, ink)
	return im
func way_to(p: Vector3) -> String:
	var d: Vector3 = p - main.player.position; var a := fposmod(rad_to_deg(atan2(-d.x, -d.z)) + 22.5, 360.0); return WAYS[int(a / 45.0)]
func draw(h: Hud, W: float, H: float) -> void:
	var c := open_one()
	if c == Sites.NONE: main.play(); return
	h.draw_rect(Rect2(-60, -60, W + 120, H + 120), Color(0.05, 0.03, 0.08, 0.55)); var S := minf(H - 118.0, 560.0); var o := Vector2(W / 2 - S / 2, 30); var p: Vector3 = state()[c].p
	if pic: h.draw_texture_rect(pic, Rect2(o, Vector2(S, S)), false)
	else: h.draw_rect(Rect2(o + Vector2(8, 8), Vector2(S - 16, S - 16)), Color(0.87, 0.77, 0.56))
	var mid := middle(c); var at := func(q: Vector3) -> Vector2: return o + (Vector2(q.x - mid.x, q.z - mid.y) / WIDE + Vector2(0.5, 0.5)) * S
	var x: Vector2 = at.call(p); var red := Color(0.72, 0.1, 0.08)
	for s in [1.0, -1.0]: h.draw_line(x + Vector2(-15, -15 * s), x + Vector2(15, 15 * s), red, 7.0); h.draw_line(x + Vector2(-13, -14 * s), x + Vector2(12, 13 * s), Color(0.88, 0.2, 0.14), 3.0)
	var me: Vector2 = at.call(main.player.position); var d: Vector3 = p - main.player.position; var far := Vector2(d.x, d.z).length(); var inside := Rect2(o, Vector2(S, S)).grow(-22).has_point(me)
	for i in 14: # dots from you to the cross
		var a := me if inside else x + (me - x).limit_length(S * 0.42); var q: Vector2 = a.lerp(x, (i + 0.5) / 14.0); if Rect2(o, Vector2(S, S)).grow(-20).has_point(q) and q.distance_to(x) > 20: h.draw_circle(q, 2.6, Color(0.36, 0.22, 0.14, 0.8))
	if inside:
		var f := Vector2(-sin(main.player.yaw), -cos(main.player.yaw)); var g := Vector2(-f.y, f.x); h.draw_colored_polygon(PackedVector2Array([me + f * 17, me - f * 11 + g * 11, me - f * 5, me - f * 11 - g * 11]), Color(0.3, 0.16, 0.5)); h.draw_circle(me, 3, Color(0.9, 0.8, 1.0)); main.hobby.page_text(h, "You", me + Vector2(0, 28), 15)
	var n := o + Vector2(S - 46, 52); h.draw_colored_polygon(PackedVector2Array([n + Vector2(0, -22), n + Vector2(7, 8), n, n + Vector2(-7, 8)]), Color(0.36, 0.22, 0.14)); main.hobby.page_text(h, "N", n + Vector2(0, 24), 15)
	h.text("You are standing on it. Dig!" if far < 4.0 else "The cross is about %d steps %s of you" % [maxi(roundi(far / 5.0) * 5, 5), way_to(p)], Vector2(W / 2, o.y + S + 26), 20, Color(1, 0.94, 0.75))
	h.cap("h_close", Rect2(W - 116, 18, 96, 34), "Done", 16)

# ---------- at the cross ----------
func seek() -> Dictionary:
	for c in marks:
		var s: Dictionary = state().get(c, {})
		if not s or Vector2(s.p.x - main.player.position.x, s.p.z - main.player.position.z).length() > 2.6 or absf(main.player.position.y - main.land.y(s.p.x, s.p.z)) > 2.5: continue
		var to: Vector3 = Vector3(s.p.x, main.land.y(s.p.x, s.p.z) + 0.3, s.p.z) - main.player.cam.global_position
		if to.dot(-main.player.cam.global_basis.z) < 0.2 and to.length() > 1.8: continue
		if s.dug < DIGS: return {"what": "dig", "d": c, "say": "Dig" if s.dug == 0 else "Keep digging"}
		if not s.get("gone", false): return {"what": "hoard", "d": c, "say": "Open the treasure"}
	return {}
func use_it(g: Dictionary) -> void:
	var s: Dictionary = state()[g.d]
	if g.what == "hoard": main.open_store({"name": "Buried treasure", "cell": "%s %d" % [g.d, 0], "box": s.trunks[0], "lid": marks[g.d].get("lid"), "shelf": false}); return
	var y: float = main.land.y(s.p.x, s.p.z)
	if main.build.room_at(Vector3(s.p.x, y + 0.5, s.p.z)) >= 0: main.say("Something was built right on top of it"); return
	s.dug += 1; main.magic.burst(Vector3(s.p.x, y + 0.3, s.p.z), Color(0.5, 0.36, 0.24), 16, 4.0); Kit.sfx("crunch", 0, 0.7 + 0.06 * s.dug); main.player.position += Vector3.ZERO
	if s.dug >= DIGS:
		Kit.sfx("clang", -4, 0.8); Kit.sfx("twinkle"); main.fanfare("s_star", "gold", "Buried treasure", "It was here all along")
		if main.count("treasuremap") > 0: main.give("treasuremap", -1, false)
	mark(g.d)
func mark(c: Vector2i) -> void: # draws the cross, the hole or the chest
	if marks.has(c): marks[c].n.queue_free(); marks.erase(c)
	var s: Dictionary = state()[c]; var g := Geo.new(); var y: float = main.land.y(s.p.x, s.p.z); var n := Node3D.new(); add_child(n); n.position = Vector3(s.p.x, y, s.p.z); var m := {"n": n, "dug": s.dug, "y": y}; marks[c] = m
	var on := func(x: float, z: float, up: float) -> Vector3: return Vector3(x, main.land.y(s.p.x + x, s.p.z + z) - y + up, z)
	if s.dug == 0: # two strokes of red earth
		for e in [1.0, -1.0]:
			for i in 8:
				var a := lerpf(-1.25, 1.25, i / 8.0); var b := lerpf(-1.25, 1.25, (i + 1) / 8.0); var w := 0.17 + 0.05 * sin(i * 2.3)
				g.quad("dirt", on.call(a - w * e, a * e + w, 0.05), on.call(a + w * e, a * e - w, 0.05), on.call(b + w * e, b * e - w, 0.05), on.call(b - w * e, b * e + w, 0.05), Vector3(0, -9, 0), Vector2(0.4, 0.4), Color(1.5, 0.42, 0.3))
		var o: Vector3 = on.call(0.0, 0.0, 0.0); g.tube("bark", [o - Vector3(0, 0.3, 0), o + Vector3(0.05, 0.9, 0), o + Vector3(-0.04, 1.75, 0.03)], [0.045, 0.035, 0.025], 5, 3) # a stick with a rag, or the grass would hide it
		for e in 2: g.quad("sail*sway", o + Vector3(-0.03, 1.32, 0.03 + e * 0.01), o + Vector3(0.55, 1.22, 0.1), o + Vector3(0.5, 1.6, 0.0), o + Vector3(-0.04, 1.72, 0.03), Vector3(0, 1.4, 9.0 if e else -9.0), Vector2(0.5, 0.4), Color(1.05, 0.2, 0.16))
	else: # earth thrown up round a hole
		var R: float = 0.55 + 0.11 * s.dug
		for i in 12:
			var a := TAU * i / 12; var b := TAU * (i + 1) / 12; var p := func(q: float, k_: float, up: float) -> Vector3: return on.call(cos(q) * k_, sin(q) * k_, up)
			g.quad("dirt", p.call(a, R * 1.7, -0.04), p.call(b, R * 1.7, -0.04), p.call(b, R * 1.15, 0.1 + 0.05 * s.dug), p.call(a, R * 1.15, 0.1 + 0.05 * s.dug), Vector3(0, -3, 0), Vector2(0.5, 0.5), Color(0.95, 0.85, 0.75))
			g.quad("dirt", p.call(a, R * 1.15, 0.1 + 0.05 * s.dug), p.call(b, R * 1.15, 0.1 + 0.05 * s.dug), p.call(b, R * 0.8, 0.03), p.call(a, R * 0.8, 0.03), Vector3(0, 9, 0), Vector2(0.5, 0.4), Color(0.6, 0.52, 0.46)); g.tri("dirt", on.call(0, 0, 0.04), p.call(a, R * 0.82, 0.035), p.call(b, R * 0.82, 0.035), Vector2.ZERO, Vector2(0.4, 0), Vector2(0, 0.4), Vector3(0, -9, 0), Color(0.3, 0.25, 0.22))
	Kit.show_mesh(g.mesh(), n)
	if s.dug >= DIGS and not s.get("gone", false):
		var b := StaticBody3D.new(); b.collision_layer = 4; b.collision_mask = 0; var bs := CollisionShape3D.new(); bs.shape = BoxShape3D.new(); bs.shape.size = Build.SOLID.trunk; bs.position.y = Build.SOLID.trunk.y / 2; b.add_child(bs); n.add_child(b); b.rotation.y = s.p.x; m.lid = main.build.dress_trunk(b); b.position.y = -0.5; create_tween().tween_property(b, "position:y", 0.05, 0.6).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)

# ---------- lighthouses ----------
func lens(q: Dictionary, u: Dictionary) -> Vector3: return u.xf * Oldtown.LENS
func seek_light() -> Dictionary:
	for c in main.sites.up:
		var u: Dictionary = main.sites.up[c]
		if u.q.kind != "lighthouse" or lens(u.q, u).distance_to(main.player.cam.global_position) > 3.0: continue
		var to: Vector3 = lens(u.q, u) - main.player.cam.global_position
		if to.normalized().dot(-main.player.cam.global_basis.z) < 0.7: continue
		return {"what": "beacon", "d": c, "say": "Put the light out" if state()[c].get("lit") else "Light the lamp  (1 torch, 1 crystal)"}
	return {}
func light(c: Vector2i) -> void:
	var s: Dictionary = state()[c]
	if s.get("lit"): s.lit = false; Kit.sfx("hiss"); return
	if main.count("torch") < 1 or main.count("crystal") < 1: main.say("It needs a torch to burn and a crystal to throw the light. You have %d and %d" % [main.count("torch"), main.count("crystal")]); Kit.sfx("nope", -8); return
	main.give("torch", -1, false); main.give("crystal", -1, false); s.lit = lens({}, main.sites.up[c]); Kit.sfx("ember"); Kit.sfx("chime"); main.fanfare("s_sun", "gold", "The light is on", "You can see it from very far away at night")
func lamps() -> Array:
	var out := []
	for c in beams: if state().get(c, {}).get("lit"): out.append([state()[c].lit, Color(1.3, 1.0, 0.6), 16.0])
	return out
func shine(dt: float) -> void: # the beam is drawn close by, but looks as far away as it is
	var cam: Camera3D = main.view.get_camera_3d()
	if not cam: return
	var dark := 1.0 if main.is_night() else 0.16
	for c in state():
		if not c.x > Oldtown.STEP / 2 or not state()[c].get("lit"):
			if beams.has(c): beams[c].queue_free(); beams.erase(c)
			continue
		var p: Vector3 = state()[c].lit; var far := cam.global_position.distance_to(p)
		if far > 1500.0:
			if beams.has(c): beams[c].queue_free(); beams.erase(c)
			continue
		if not beams.has(c): beams[c] = beacon()
		var b: Node3D = beams[c]; var k := minf(1.0, 100.0 / maxf(far, 1.0)); b.position = cam.global_position + (p - cam.global_position) * k; b.scale = Vector3.ONE * k; b.get_child(0).rotation.y = t * 0.55
		var toward: Vector3 = (cam.global_position - p) * Vector3(1, 0, 1); var hit := pow(absf((b.get_child(0).basis * Vector3.RIGHT).dot(toward.normalized())), 24.0) # it sweeps over you
		var fade := dark * clampf(1.6 - far / 1100.0, 0.25, 1.0); b.get_child(0).material_override.set_shader_parameter("power", fade * 0.5); b.get_child(1).scale = Vector3.ONE * (1.0 + 2.2 * hit) * (1.0 + far / 55.0); b.get_child(1).material_override.set_shader_parameter("power", fade * (1.1 + hit))
func beacon() -> Node3D:
	var n := Node3D.new(); add_child(n); var st := SurfaceTool.new(); st.begin(Mesh.PRIMITIVE_TRIANGLES)
	for s in [-1.0, 1.0]:
		for i in 8:
			var a := Vector3(0, cos(i * TAU / 8), sin(i * TAU / 8)); var b := Vector3(0, cos((i + 1) * TAU / 8), sin((i + 1) * TAU / 8)); var f := Vector3(s * 0.4, 0, 0); var g := Vector3(s * 62.0, 0, 0)
			for q in [[f + a * 0.35, 0.5], [f + b * 0.35, 0.5], [g + b * 5.0, 0.0], [f + a * 0.35, 0.5], [g + b * 5.0, 0.0], [g + a * 5.0, 0.0]]: st.set_color(Color(1.0, 0.9, 0.62, q[1])); st.set_uv(Vector2(0.5, 0.5)); st.add_vertex(q[0])
	var m := Kit.show_mesh(st.commit(), n); var mt := ShaderMaterial.new(); mt.shader = load("res://shaders/beacon.gdshader"); m.material_override = mt; m.extra_cull_margin = 80.0
	var o := MeshInstance3D.new(); var qm := QuadMesh.new(); qm.size = Vector2.ONE * 2.2; o.mesh = qm; var mo := ShaderMaterial.new(); mo.shader = mt.shader; mo.set_shader_parameter("ball", 1.0); o.material_override = mo; o.extra_cull_margin = 20.0; n.add_child(o); return n

# ---------- every frame ----------
func step(dt: float) -> void:
	t += dt; tick -= dt; shine(dt)
	if job >= 0 and WorkerThreadPool.is_task_completed(job): WorkerThreadPool.wait_for_task_completion(job); job = -1; pic = ImageTexture.create_from_image(img)
	if tick > 0: return
	tick = 0.4; var me: Vector3 = main.player.position
	if main.mode == "play":
		if main.count("mapscrap") >= NEED: main.tip("mapscraps", "Three torn map pieces! Hold them and left click to lay them together")
		elif main.count("mapscrap") > 0: main.tip("mapscrap", "A piece of an old map. Three of them fit together")
	var n := 0
	while state().has(key(n)):
		var c := key(n); var s: Dictionary = state()[c]; n += 1
		if s.dug >= DIGS and s.trunks[0].is_empty() and not s.get("gone", false) and s.p.distance_to(me) > 14.0: s.gone = true
		var near: bool = Vector2(s.p.x - me.x, s.p.z - me.z).length() < 80.0 and main.land.tiles.has(Land.tile_of(s.p.x, s.p.z)) or Vector2(s.p.x, s.p.z).length() < 150.0 and s.p.distance_to(me) < 80.0
		if s.get("gone", false) or not near:
			if marks.has(c): marks[c].n.queue_free(); marks.erase(c)
		elif not marks.has(c) or marks[c].dug != s.dug or absf(marks[c].y - main.land.y(s.p.x, s.p.z)) > 0.05: mark(c)
