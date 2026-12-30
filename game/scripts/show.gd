class_name Show extends Node
# What the screens have on show: any item as a real thing that turns, small pictures of furniture,
# and a little island where a little you acts out every spell. All of it stands far above the world (see ps1.gdshaderinc).
const UP := Vector3(0, 4200, 0)
const LOOP := 2.8
var main: Node
var live: SubViewport # one big thing, turning
var turn := Node3D.new()
var live_of := ""
var asked := 0 # the last moment somebody wanted to see it
var spin := 0.5
var small: SubViewport # small pictures, one at a time
var small_turn := Node3D.new()
var pics := {}
var queue: Array[String] = []
var doing := ""
var wait_ := 0
var isle: SubViewport # the little island
var set_ := Node3D.new()
var wiz: Wizard
var wiz_of := ""
var act: Callable
var isle_of := ""
var isle_t := 0.0
var isle_asked := 0
var shots := {} # a picture of every spell, for its card
var shot_queue: Array[String] = []
var shooting := ""
var shot_wait := 0
var meshes := {}

func room(w: int, h: int, at: Vector3, to: Vector3, fov: float) -> SubViewport:
	var v := SubViewport.new()
	v.size = Vector2i(w, h); v.own_world_3d = true; v.transparent_bg = true; v.msaa_3d = Viewport.MSAA_4X; v.render_target_update_mode = SubViewport.UPDATE_DISABLED
	add_child(v)
	var c := Camera3D.new()
	c.fov = fov; c.position = UP + at; v.add_child(c); c.look_at_from_position(UP + at, UP + to); c.current = true
	return v
func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	live = room(640, 560, Vector3(0, 0.62, 2.3), Vector3.ZERO, 32); turn.position = UP; live.add_child(turn)
	small = room(144, 144, Vector3(0, 0.75, 2.2), Vector3.ZERO, 29); small_turn.position = UP; small.add_child(small_turn)
	isle = room(640, 480, Vector3(0.25, 2.1, 6.9), Vector3(0.1, 1.08, 0), 38); set_.position = UP; isle.add_child(set_)
	var g := Geo.new()
	g.tube("dirt", [Vector3(0, -1.5, 0), Vector3(0.1, -0.9, 0), Vector3(0, -0.12, 0)], [0.3, 1.5, 2.5], 14, 1.5); g.tube("grass", [Vector3(0, -0.14, 0), Vector3(0, 0, 0)], [2.56, 2.5], 14, 0.2); g.cap("grass", Vector3.ZERO, 2.5, 14, Vector3(0, -1, 0))
	Kit.show_mesh(g.mesh(), isle, UP)

# ---------- things ----------
func solid(k: String) -> bool: return Kit.ITEMS.has(k) and Kit.ITEMS[k][1] == "place" or k in Craft.ORDER or k.begins_with("b_") or k in ["hearth", "shipbell"]
func mesh_of(k: String) -> Mesh:
	if meshes.has(k): return meshes[k]
	var m: Mesh = null
	if k.begins_with("b_"): m = part(k)
	elif k in Craft.ORDER or k == "hearth" or Kit.ITEMS.has(k) and Kit.ITEMS[k][1] == "place": m = main.build.model(k)
	elif Kit.ITEMS.has(k) and Kit.ITEMS[k][1] == "tool":
		var g: Geo = main.hobby.tool_model(k)[0]
		if g.parts: m = g.mesh()
	if m == null or m.get_surface_count() == 0: m = thick("i_" + k)
	meshes[k] = m
	return m
func thick(t: String) -> Mesh: # a picture cut out of wood, so to speak: every dot is a little block
	var im: Image = Kit.tex(t).get_image().duplicate()
	if im.is_compressed(): im.decompress()
	im.clear_mipmaps(); im.convert(Image.FORMAT_RGBA8)
	var n := im.get_width()
	var ink := [] # the drawn line round it would look like a black ribbon from the side
	for y in n: for x in n:
		var c := im.get_pixel(x, y)
		if c.a >= 0.5 and c.get_luminance() < 0.2 and [[1, 0], [-1, 0], [0, 1], [0, -1]].any(func(q): return x + q[0] < 0 or y + q[1] < 0 or x + q[0] >= n or y + q[1] >= n or im.get_pixel(x + q[0], y + q[1]).a < 0.5): ink.append(Vector2i(x, y))
	if ink.size() * 4 < n * n: for q in ink: im.set_pixel(q.x, q.y, Color(0, 0, 0, 0))
	t += "_cut"; Kit.texs[t] = ImageTexture.create_from_image(im)
	var g := Geo.new()
	var z := 0.055
	for s in [1.0, -1.0]: g.quad(t, Vector3(-0.5, 0.5, z * s), Vector3(0.5, 0.5, z * s), Vector3(0.5, -0.5, z * s), Vector3(-0.5, -0.5, z * s), Vector3.ZERO)
	var on := func(x: int, y: int) -> bool: return x >= 0 and y >= 0 and x < n and y < n and im.get_pixel(x, y).a >= 0.5
	for y in n:
		for x in n:
			if not on.call(x, y): continue
			var c := im.get_pixel(x, y).srgb_to_linear()
			var a := Vector3(float(x) / n - 0.5, 0.5 - float(y) / n, 0)
			var e := 1.0 / n
			var mid := a + Vector3(e / 2, -e / 2, 0)
			for q in [[-1, 0, a, a + Vector3(0, -e, 0)], [1, 0, a + Vector3(e, 0, 0), a + Vector3(e, -e, 0)], [0, -1, a, a + Vector3(e, 0, 0)], [0, 1, a + Vector3(0, -e, 0), a + Vector3(e, -e, 0)]]:
				if on.call(x + q[0], y + q[1]): continue
				g.quad("white", q[2] + Vector3(0, 0, z), q[3] + Vector3(0, 0, z), q[3] - Vector3(0, 0, z), q[2] - Vector3(0, 0, z), mid, Vector2.ONE, Color(c.r * 0.8, c.g * 0.8, c.b * 0.8))
	return g.mesh()
func part(k: String) -> Mesh: # pieces of a house, for the building screen
	var g := Geo.new()
	var mt: String = main.build.mats[main.build.pick]
	var wall := "wall_" + mt
	match k.get_slice(":", 0):
		"b_wall": g.box(wall, Vector3(-0.6, 0.6, -0.2), Vector3(0.18, 1.2, 1.4)); g.box(wall, Vector3(0.2, 0.6, -0.8), Vector3(1.5, 1.2, 0.18)); g.box("bark", Vector3(-0.6, 0.65, -0.8), Vector3(0.24, 1.34, 0.24))
		"b_pull":
			g.box(wall, Vector3(-0.35, 0.5, 0), Vector3(0.7, 1.0, 0.18))
			g.quad(wall, Vector3(0, 0, 0.09), Vector3(0.7, 0, 0.09), Vector3(0.95, 1.4, 0.09), Vector3(0, 1.0, 0.09), Vector3(0.3, 0.5, -1)); g.quad(wall, Vector3(0, 1.0, 0.09), Vector3(0.95, 1.4, 0.09), Vector3(0.95, 1.4, -0.09), Vector3(0, 1.0, -0.09), Vector3.ZERO); g.quad(wall, Vector3(0.7, 0, 0.09), Vector3(0.95, 1.4, 0.09), Vector3(0.95, 1.4, -0.09), Vector3(0.7, 0, -0.09), Vector3.ZERO)
			g.ball("white*glow", Vector3(0.95, 1.4, 0), Vector3.ONE * 0.13, 5, 9, 0, 1, 1, Color(1.0, 0.62, 0.08))
		"b_roof":
			var r := "roof_" + mt
			g.box(wall, Vector3(0, 0.3, 0), Vector3(1.3, 0.6, 1.1)); g.quad(r, Vector3(-0.85, 0.52, 0.75), Vector3(0.85, 0.52, 0.75), Vector3(0.85, 1.3, 0), Vector3(-0.85, 1.3, 0), Vector3.ZERO, Vector2(2, 1)); g.quad(r, Vector3(-0.85, 0.52, -0.75), Vector3(0.85, 0.52, -0.75), Vector3(0.85, 1.3, 0), Vector3(-0.85, 1.3, 0), Vector3.ZERO, Vector2(2, 1))
			for s in [-0.65, 0.65]: g.tri(wall, Vector3(s, 0.6, 0.55), Vector3(s, 0.6, -0.55), Vector3(s, 1.2, 0), Vector2(0, 0), Vector2(1, 0), Vector2(0.5, 1), Vector3.ZERO)
		"b_door": g.box(wall, Vector3(-0.62, 0.7, 0), Vector3(0.44, 1.4, 0.18)); g.box(wall, Vector3(0.62, 0.7, 0), Vector3(0.44, 1.4, 0.18)); g.box(wall, Vector3(0, 1.28, 0), Vector3(0.8, 0.24, 0.18)); g.box("planks", Vector3(-0.16, 0.57, 0.3), Vector3(0.07, 1.12, 0.74), Vector3(0, 0.6, 0)); g.ball("pale", Vector3(0.03, 0.55, 0.5), Vector3.ONE * 0.045, 4, 6, 0, 1, 1, Color(1.0, 0.7, 0.2))
		"b_window": g.box(wall, Vector3(-0.6, 0.65, 0), Vector3(0.4, 1.3, 0.18)); g.box(wall, Vector3(0.6, 0.65, 0), Vector3(0.4, 1.3, 0.18)); g.box(wall, Vector3(0, 0.2, 0), Vector3(0.8, 0.4, 0.18)); g.box(wall, Vector3(0, 1.17, 0), Vector3(0.8, 0.26, 0.18)); g.box("window", Vector3(0, 0.72, 0), Vector3(0.8, 0.64, 0.06))
		"b_mat":
			for q in [[-0.33, 0.16, 0.1], [0.36, 0.16, -0.12], [0.0, 0.47, 0.05]]: g.box("wall_" + k.get_slice(":", 1), Vector3(q[0], q[1], 0), Vector3(0.62, 0.29, 0.42), Vector3(0, q[2], 0))
	return g.mesh()
func put_on(t: Node3D, k: String) -> void: # any size, always the same size here
	for c in t.get_children(): c.free()
	var m := mesh_of(k)
	var b := m.get_aabb()
	var flat := Vector2(b.size.x, b.size.z).length()
	var s := 1.12 / maxf(maxf(b.size.y, flat * 0.86), 0.01)
	var hold := Node3D.new()
	t.add_child(hold)
	var n := Kit.show_mesh(m, hold, -b.get_center() * s); n.scale = Vector3.ONE * s
	if b.size.y > flat * 2.2 and Kit.ITEMS.has(k) and Kit.ITEMS[k][1] == "tool": hold.rotation.z = -0.72; n.scale *= Vector3(1.7, 1.25, 1.7); n.position = -b.get_center() * n.scale # long thin tools lean, and are a little fatter than they are
func big(k: String) -> Texture2D: # the thing itself, turning. Ask every frame
	asked = Engine.get_process_frames()
	if live_of != k: live_of = k; spin = 0.5; put_on(turn, k)
	return live.get_texture()
func pic(k: String) -> Texture2D: # a small picture: painted for plain things, the real shape for furniture and tools
	if not solid(k): return Kit.tex("i_" + k)
	if pics.has(k): return pics[k]
	if not k in queue and doing != k: queue.append(k)
	return Kit.tex("i_" + k) if ResourceLoader.exists("res://textures/i_%s.png" % k) else null
var drawn_ := 0 # the same picture twice means nothing was drawn
var faces := {}
var tries := {}
func ahead() -> void: # ready before the building page is opened
	for k in ["b_wall", "b_pull", "b_roof", "b_door", "b_window", "hearth"] + Craft.ORDER: pic(k)
func face(id: String, l: Dictionary) -> Texture2D: # somebody's wizard, from the chest up
	if l.is_empty(): return null
	var k := "face" + id + str(l.hash())
	if pics.has(k): return pics[k]
	faces[k] = l
	if not k in queue and doing != k: queue.append(k)
	return null
func beast(kind: String, v: int) -> Texture2D: # one of your beasts, looking at you
	var k := "beast:%s:%d" % [kind, v]
	if pics.has(k): return pics[k]
	if not k in queue and doing != k: queue.append(k)
	return null
func pose(k: String) -> void:
	if k.begins_with("beast:"):
		for c in small_turn.get_children(): c.free()
		var q := k.split(":"); var b: Beast = main.pals.mini_(q[1], int(q[2]))
		small_turn.add_child(b); small_turn.rotation.y = PI + 0.5
		var s: float = {"thig": 0.82, "goohawk": 1.0, "lion": 0.6}.get(q[1], 0.6 / Beast.SIZE[q[1]])
		b.scale = Vector3.ONE * s; b.position.y = -(Beast.MID[q[1]] + {"thig": 0.06, "goohawk": 0.1, "lion": 0.1}.get(q[1], 0.0)) * s; return
	if not faces.has(k): put_on(small_turn, k); small_turn.rotation.y = 0.55; return
	for c in small_turn.get_children(): c.free()
	var w := Wizard.new()
	small_turn.add_child(w)
	var l := Wizard.blank(); l.merge(faces[k], true); w.wear(l, ImageTexture.create_from_image(Image.create_empty(160, 96, false, Image.FORMAT_RGBA8))); w.scale = Vector3.ONE * 0.8; w.position.y = -w.neck * 0.8 - 0.12; small_turn.rotation.y = PI + 0.35
func forget(k: String) -> void: pics.erase(k); meshes.erase(k)
func _process(dt: float) -> void:
	var f := Engine.get_process_frames()
	spin += dt * 0.7; turn.rotation = Vector3(0, spin, 0)
	live.render_target_update_mode = SubViewport.UPDATE_ALWAYS if f - asked < 3 else SubViewport.UPDATE_DISABLED
	if doing != "":
		wait_ += 1
		if wait_ >= 3: # a hidden window draws nothing, so an empty picture means: later
			var im := small.get_texture().get_image()
			var h := hash(im.get_data()) if im else 0
			if im and not im.is_invisible() and h != drawn_: drawn_ = h; pics[doing] = ImageTexture.create_from_image(im)
			elif tries.get(doing, 0) < 40: tries[doing] = tries.get(doing, 0) + 1; queue.append(doing)
			doing = ""
	if doing == "" and queue:
		doing = queue.pop_front(); wait_ = 0; pose(doing); small.render_target_update_mode = SubViewport.UPDATE_ONCE
	island(dt, f)

# ---------- the little island ----------
func spell(id: String) -> Texture2D: # ask every frame
	isle_asked = Engine.get_process_frames()
	if shooting == "" and isle_of != id: dress(id); isle_t = 0
	return isle.get_texture()
func card(id: String) -> Texture2D: # what is painted on the card. Null until it is ready
	if shots.has(id): return shots[id]
	if not id in shot_queue and shooting != id: shot_queue.append(id)
	return null
func island(dt: float, f: int) -> void:
	if shooting != "":
		shot_wait += 1
		if shot_wait >= 3:
			var im := isle.get_texture().get_image()
			if im and not im.is_invisible(): shots[shooting] = ImageTexture.create_from_image(half(im))
			shooting = ""; isle_of = "" # an empty one is asked for again by whoever shows it
		else: return
	if shot_queue and shooting == "":
		shooting = shot_queue.pop_front(); shot_wait = 0; dress(shooting); act.call(PEAK.get(shooting, 1.35)); isle.render_target_update_mode = SubViewport.UPDATE_ONCE; return
	var on := f - isle_asked < 3 and isle_of != ""
	isle.render_target_update_mode = SubViewport.UPDATE_ALWAYS if on else SubViewport.UPDATE_DISABLED
	if on: isle_t = fmod(isle_t + dt, LOOP); act.call(isle_t)
static func half(i: Image) -> Image: i.resize(i.get_width() / 2, i.get_height() / 2, Image.INTERPOLATE_BILINEAR); return i
func again() -> void: isle_t = 0
const PEAK := {"ember": 0.95, "quills": 0.95, "gust": 0.9, "rush": 0.9, "blink": 1.2, "comet": 1.0, "flashbulb": 0.8, "split": 1.1, "timber": 1.15, "regrow": 2.2, "hut": 2.4, "sow": 2.2, "sprout": 2.0, "mold": 2.0, "ridge": 2.0, "bridge": 2.0, "stalk": 2.0, "furrow": 2.2, "glass": 2.2, "twice": 2.1, "potcall": 2.0, "dome": 2.0, "fetch": 0.9, "brush": 1.4, "bounce": 1.15, "vine": 0.95, "home": 0.8, "seek": 1.6, "develop": 2.2}

func mk(m: Mesh, at := Vector3.ZERO, s := 1.0, ry := 0.0) -> MeshInstance3D:
	var n := Kit.show_mesh(m, set_, at)
	n.scale = Vector3.ONE * s; n.rotation.y = ry
	return n
func thing(k: String, at := Vector3.ZERO, s := 1.0, ry := 0.0) -> MeshInstance3D: return mk(main.build.model(k), at, s, ry)
func wild(k: String, at := Vector3.ZERO, s := 1.0, v := 0) -> MeshInstance3D: return mk(main.nature.model(k, v), at, s)
func orb(c: Color, r := 0.15, at := Vector3.ZERO) -> MeshInstance3D:
	var g := Geo.new()
	g.ball("white*glow", Vector3.ZERO, Vector3.ONE * r, 6, 10, 0, 1, 1, c); return mk(g.mesh(), at)
func lump(m: String, r: Vector3, at := Vector3.ZERO, c := Color.WHITE, rough := 0.0) -> MeshInstance3D:
	var g := Geo.new()
	g.ball(m, Vector3.ZERO, r, 6, 11, rough, 2, 2, c); return mk(g.mesh(), at)
func block(m: String, size: Vector3, at := Vector3.ZERO, c := Color.WHITE) -> MeshInstance3D:
	var g := Geo.new()
	g.box(m, Vector3.ZERO, size, Vector3.ZERO, c); return mk(g.mesh(), at)
func hoop(c: Color) -> MeshInstance3D: # a ring of light on the ground, one step wide
	var g := Geo.new()
	for i in 28:
		var a := Vector3(cos(TAU * i / 28), 0, sin(TAU * i / 28))
		var b := Vector3(cos(TAU * (i + 1) / 28), 0, sin(TAU * (i + 1) / 28))
		g.quad("white*glow", a * 0.86, b * 0.86, b, a, Vector3(0, -1, 0), Vector2.ONE, c)
	return mk(g.mesh())
func dots(n: int, c: Color, size := 0.2, t := "spark") -> Array:
	var l := []
	for i in n:
		var s := Kit.sprite(t, size, 1.0)
		s.material_override = Kit.mat(t, {"bill": 1.0, "glow": 1.0, "tint": c}); set_.add_child(s); l.append(s)
	return l
func icon(k: String, size := 0.5) -> MeshInstance3D:
	var s := Kit.sprite(k, size, 0.7)
	set_.add_child(s); return s
static func go(t: float, a: float, b: float) -> float: return smoothstep(a, b, t)
static func r_(i: int, k := 1) -> float: return fposmod(sin(i * 12.9898 + k * 78.233) * 43758.5453, 1.0)
static func ball_(i: int, k := 0) -> Vector3: return Vector3(r_(i, k) - 0.5, r_(i, k + 1), r_(i, k + 2) - 0.5) * 2.0
func burst_(l: Array, at: Vector3, t: float, from: float, far := 1.0) -> void: # sparks fly out from there, once
	var u := (t - from) / 0.7
	for i in l.size():
		l[i].visible = u > 0 and u < 1
		if l[i].visible: l[i].position = at + ball_(i, 3) * far * u + Vector3(0, -0.6 * u * u, 0); l[i].scale = Vector3.ONE * maxf(1.0 - u, 0.05)
static func big_(n: Node3D, s: float) -> void: n.visible = s > 0.01; n.scale = Vector3.ONE * maxf(s, 0.01)
func cast(t: float, at := 0.35) -> void: wiz.rotation.x = -0.22 * go(t, at - 0.3, at) * (1.0 - go(t, at + 0.15, at + 0.6)) # leans into it
func dress(id: String) -> void:
	isle_of = id
	for c in set_.get_children():
		if c != wiz: c.queue_free(); set_.remove_child(c)
	var key := str(main.look) + str(main.hobby.sash)
	if not wiz: wiz = Wizard.new(); set_.add_child(wiz)
	if wiz_of != key: wiz_of = key; wiz.runes = main.hobby.sash; wiz.wear(main.look, ImageTexture.create_from_image(main.robe))
	wiz.visible = true; wiz.scale = Vector3.ONE; wiz.rotation = Vector3(0, -PI / 2 + 0.35, 0); wiz.position = Vector3(-1.35, 0, 0.2)
	act = play(id)
var W0 := Vector3(-1.35, 0, 0.2)
func play(id: String) -> Callable: # sets the scene, and gives back what happens in it
	var at := Vector3(1.35, 0, 0)
	var tip := Vector3(-0.75, 1.35, 0.1) # about where the staff points
	match id:
		"ember", "echo", "quills":
			var d := thing("scarebeast", at, 0.8, -1.2)
			var c := Color(1.0, 0.42, 0.1) if id != "quills" else Color(1.0, 0.86, 0.6)
			var l := []
			for i in {"ember": 1, "echo": 2, "quills": 5}[id]: l.append(orb(c, 0.2 if id != "quills" else 0.07))
			var tail := dots(12, c, 0.3); var b := dots(16, c, 0.34)
			return func(t: float) -> void:
				cast(t)
				var u := (t - 0.4) / 0.75
				for i in l.size():
					var q := u - (i * 0.45 if id == "echo" else 0.0)
					l[i].visible = q > 0 and q < 1; l[i].position = tip.lerp(at + Vector3(0, 1.0 + ((i - 2) * 0.22 if id == "quills" else 0.0), 0), clampf(q, 0, 1))
				for i in 12: tail[i].visible = u > 0.05 and u < 1; tail[i].position = tip.lerp(at + Vector3(0, 1, 0), clampf(u - i * 0.035, 0, 1)) + ball_(i) * 0.09; tail[i].scale = Vector3.ONE * (1.0 - i * 0.07)
				burst_(b, at + Vector3(0, 1, 0), t, 1.15, 1.1); d.rotation.z = -0.35 * go(t, 1.1, 1.2) * (1 - go(t, 1.5, 2.2))
		"storm", "starfall":
			var d := thing("scarebeast", at, 0.8, -1.2); var b := dots(18, Color(1.0, 0.95, 0.5), 0.36)
			var g := Geo.new()
			var p := Vector3(0, 3.4, 0)
			for i in 6: var q := Vector3((r_(i) - 0.5) * 0.8 if i < 5 else 0.0, 3.4 - (i + 1) * 0.42, 0); g.tube("white*glow", [p, q], [0.05, 0.05], 4, 1, Color(0.95, 0.95, 1.0)); p = q
			var bolt := mk(g.mesh(), at); var cloud := lump("white", Vector3(0.9, 0.3, 0.5), at + Vector3(0, 3.2, 0), Color(0.3, 0.32, 0.42), 0.2); var l := []
			for i in 4: l.append(icon("glim", 0.5))
			return func(t: float) -> void:
				cast(t); bolt.visible = id == "storm" and (t > 1.0 and t < 1.12 or t > 1.2 and t < 1.45); cloud.visible = id == "storm"; big_(cloud, go(t, 0.3, 0.9) * (1 - go(t, 2.2, 2.7)))
				for i in 4: var u := (t - 0.6 - i * 0.16) / 0.55; l[i].visible = id == "starfall" and u > 0 and u < 1; l[i].position = (at + Vector3(-1.6 + i * 0.3, 3.4, 0)).lerp(at + Vector3(i * 0.3 - 0.45, 0.4, 0.3), clampf(u, 0, 1))
				burst_(b, at + Vector3(0, 0.7, 0), t, 1.05, 1.3); d.rotation.z = -0.4 * go(t, 1.05, 1.15) * (1 - go(t, 1.6, 2.2))
		"horde": # three of them come up out of the ground and fall on it
			var d := thing("scarebeast", at, 0.8, -1.2); var l := []; var b := dots(16, Color(1, 0.45, 0.15), 0.34); var h := hoop(Color(1.0, 0.3, 0.1))
			for i in 3:
				var f := Fiend.new(); f.main = main; f.os = main.ossify; f.pal = true; set_.add_child(f); l.append(f)
			return func(t: float) -> void:
				cast(t); h.visible = t > 0.3 and t < 1.0; h.position = Vector3(-0.2, 0.03, 0.2); big_(h, go(t, 0.3, 0.6) * (1 - go(t, 0.8, 1.0)) * 0.8)
				for i in 3:
					var u := go(t, 0.4 + i * 0.12, 0.8 + i * 0.12) * (1 - go(t, 2.4, 2.7)); var w := go(t, 1.0 + i * 0.3, 1.25 + i * 0.3) * (1 - go(t, 1.3 + i * 0.3, 1.6 + i * 0.3))
					l[i].t = t * 1.5 + i; l[i].flap(0.0, w); l[i].position = Vector3(-0.5 + i * 0.35, 0.4 + 0.8 * u, 0.75 - i * 0.6).lerp(at + Vector3(-0.3, 0.9, 0), w * 0.85); l[i].rotation.y = -PI / 2; big_(l[i], u * 0.34)
				burst_(b, at + Vector3(0, 0.7, 0), t, 1.25, 1.0); d.rotation.z = -0.35 * go(t, 1.2, 1.35) * (1 - go(t, 2.0, 2.5))
		"beside": # the other one stands far off, and then you do too
			var d := Wizard.new(); set_.add_child(d)
			var k := Wizard.blank(); k.robe = Wizard.CLOTH[5]; k.hatc = k.robe; k.beard = 3
			d.wear(k, ImageTexture.create_from_image(Image.create_empty(160, 96, false, Image.FORMAT_RGBA8))); d.position = Vector3(1.75, 0, -0.35); d.rotation.y = PI / 2 + 0.3
			var b := dots(20, Color(0.45, 1, 0.9), 0.3); var b2 := dots(20, Color(0.45, 1, 0.9), 0.3); var h := hoop(Color(0.45, 1, 0.9))
			return func(t: float) -> void:
				var u := go(t, 0.7, 0.95); var there := t > 0.95; var q := maxf(absf(1.0 - 2.0 * go(t, 0.7, 1.2)), 0.03)
				cast(t); wiz.position = Vector3(0.75, 0, 0.1) if there else W0; wiz.scale = Vector3(q, 2.0 - q, q); d.position.y = absf(sin(go(t, 1.2, 1.7) * PI)) * 0.25
				h.visible = t > 0.2 and t < 1.5; h.position = wiz.position + Vector3(0, 0.04, 0); big_(h, go(t, 0.2, 0.6) * (1 - go(t, 1.1, 1.5)) * 0.8); burst_(b, W0 + Vector3(0, 1, 0), t, 0.95, 0.9); burst_(b2, Vector3(0.75, 1, 0.1), t, 0.98, 0.9)
		"lilypad":
			var pad := wild("lily", Vector3(0.6, 0.05, 0.1), 1.7); var b := dots(20, Color(0.5, 1, 0.5), 0.26); var h := hoop(Color(0.4, 0.75, 1.0)); h.position = Vector3(0.6, 0.04, 0.1)
			return func(t: float) -> void:
				var u := go(t, 0.4, 0.8); var j := go(t, 1.0, 1.7); cast(t, 0.4); big_(pad, u * 1.7); big_(h, 0.9 + sin(t * 5.0) * 0.08); wiz.position = W0.lerp(Vector3(0.6, 0.12, 0.1), j) + Vector3(0, sin(j * PI) * 0.7 + (sin(t * 3.0) * 0.03 if j >= 1 else 0.0), 0); burst_(b, Vector3(0.6, 0.2, 0.1), t, 0.5, 0.9)
		"sporecloud":
			var d := thing("scarebeast", Vector3(1.3, 0, 0), 0.7, -PI / 2); var l := dots(11, Color(0.6, 0.25, 0.85), 1.25, "smoke"); var b := dots(14, Color(1, 0.5, 0.95), 0.12)
			return func(t: float) -> void:
				var u := go(t, 0.6, 1.0) * (1.0 - go(t, 2.4, 2.8)); cast(t, 0.5); d.rotation.z = sin(t * 24.0) * 0.08 * u
				for i in l.size(): var o := ball_(i); l[i].visible = u > 0.03; l[i].position = Vector3(1.3, 0.45, 0) + o * Vector3(0.7, 0.5, 0.6) * u + Vector3(sin(t * 2 + i), cos(t * 1.7 + i), 0) * 0.08; l[i].scale = Vector3.ONE * maxf(u, 0.05)
				burst_(b, Vector3(1.3, 0.8, 0), t, 0.65, 1.2)
		"clean":
			var d := thing("scarebeast", Vector3(1.3, 0, 0), 0.7, -PI / 2); var l := dots(26, Color(0.75, 0.97, 1.0), 0.2, "drop")
			return func(t: float) -> void:
				cast(t, 0.5); var f := go(t, 1.0, 1.4); d.rotation.z = -1.5 * f; d.position = Vector3(1.3 + 0.35 * f, sin(f * PI) * 0.4, 0)
				for i in l.size(): var u := fposmod(t * 1.5 + r_(i), 1.0); l[i].visible = t > 0.45 and t < 1.7; l[i].position = Vector3(-0.6 + u * 2.1, 0.95 + sin(u * PI) * 0.35 - u * 0.4, (r_(i, 3) - 0.5) * 0.6 * u)
		"party": # it creeps up behind you. It should not have
			var d := thing("scarebeast", at, 0.7, PI / 2); var b := dots(20, Color(1, 0.75, 0.3), 0.32); var l := []
			for i in 2: l.append(hoop(Color(1, 0.7, 0.3)))
			return func(t: float) -> void:
				cast(t); wiz.position = Vector3(0.4, 0, 0.1); var back := go(t, 1.35, 2.0); d.position = Vector3(-2.2, 0, 0).lerp(Vector3(-0.45, 0, 0.05), go(t, 0.3, 1.3)) + Vector3(-2.0 * back, sin(back * PI) * 0.9, 0); d.rotation.z = 2.6 * back
				for i in 2: var u := (t - 1.3 - i * 0.18) / 0.7; l[i].visible = u > 0 and u < 1; l[i].position = Vector3(0.2, 0.8, 0.1); l[i].scale = Vector3.ONE * maxf(u * 2.4, 0.05)
				burst_(b, Vector3(-0.3, 0.9, 0.05), t, 1.3, 1.1)
		"backfire", "fumble", "snare", "decoy", "switch":
			var c: Color = {"backfire": Color(0.8, 0.6, 1.0), "fumble": Color(1.0, 0.68, 0.3), "snare": Color(0.5, 1.0, 0.5), "decoy": Color(0.5, 0.75, 1.0), "switch": Color(0.4, 1.0, 0.9)}[id]
			var d := Wizard.new(); set_.add_child(d)
			var k := Wizard.blank(); k.robe = Wizard.CLOTH[3]; k.hatc = k.robe; k.beard = 1
			if id == "decoy": k = main.look
			d.wear(k, ImageTexture.create_from_image(main.robe if id == "decoy" else Image.create_empty(160, 96, false, Image.FORMAT_RGBA8)))
			var o := orb(c, 0.17); var h := hoop(c); var b := dots(18, c, 0.32); var b2 := dots(14, c, 0.28)
			return func(t: float) -> void:
				d.position = at; d.rotation = Vector3(0, PI / 2 + 0.2, 0); d.visible = true; d.scale = Vector3.ONE; o.visible = false; h.visible = false; wiz.visible = true; wiz.position = W0; burst_(b2, at, -1.0, 0.0, 1.0)
				match id:
					"backfire":
						var u := (t - 0.35) / 1.5; var s := u * 2.0 if u < 0.5 else 2.0 - u * 2.0
						o.visible = u > 0 and u < 1; o.position = (at + Vector3(-0.4, 1.2, 0)).lerp(W0 + Vector3(0.6, 1.1, 0.1), s); burst_(b, W0 + Vector3(0.6, 1.1, 0.1), t, 1.1, 0.7); burst_(b2, at + Vector3(0, 1, 0), t, 1.85, 0.9); d.rotation.z = -0.4 * go(t, 1.85, 2.0) * (1 - go(t, 2.3, 2.7)); d.rotation.x = -0.3 * sin(go(t, 0.1, 0.5) * PI)
					"fumble":
						cast(t); burst_(b, at + Vector3(-0.4, 1.0, 0.2), t, 0.8, 0.9)
						if is_instance_valid(d.staff): d.staff.rotation.x = 1.5 * go(t, 0.85, 1.25) * (1 - go(t, 2.4, 2.7))
						d.rotation.z = 0.12 * sin(t * 22) * go(t, 0.85, 0.95) * (1 - go(t, 1.6, 2.2))
					"snare":
						var u := go(t, 0.6, 1.3); d.position = Vector3(2.6, 0, 0).lerp(at, u); h.visible = t > 0.25; h.position = at + Vector3(0, 0.05, 0); h.scale = Vector3.ONE * (1.0 - 0.35 * go(t, 1.3, 1.5)); burst_(b, at + Vector3(0, 0.3, 0), t, 1.3, 1.1); d.rotation.z = 0.1 * sin(t * 24) * float(t > 1.35 and t < 2.6)
					"decoy":
						var u := go(t, 0.5, 2.6); d.visible = t > 0.5; d.rotation.y = -PI / 2; d.position = W0.lerp(Vector3(1.7, 0, 0), u) + Vector3(0, absf(sin(t * 8)) * 0.05, 0); wiz.visible = t < 0.5 or t > 2.6; burst_(b, W0 + Vector3(0, 1, 0), t, 0.5, 0.9)
					"switch":
						var s := t > 1.0 and t < 2.4; var q := maxf(absf(1.0 - 2.0 * go(t, 0.8, 1.2)), 0.03) * maxf(absf(1.0 - 2.0 * go(t, 2.2, 2.6)), 0.03)
						wiz.position = at if s else W0; d.position = W0 if s else at; wiz.scale = Vector3(q, 2.0 - q, q); d.scale = wiz.scale; burst_(b, at + Vector3(0, 1, 0), t, 1.0, 0.9); burst_(b2, W0 + Vector3(0, 1, 0), t, 1.0, 0.9)
		"quake", "roar", "sigh":
			var d := thing("scarebeast", at, 0.8, -1.2); var l := []
			for i in 3: l.append(hoop({"quake": Color(1.0, 0.6, 0.25), "roar": Color(0.95, 0.75, 0.3), "sigh": Color(0.45, 0.7, 1.0)}[id]))
			var rocks := []
			for i in 7 if id == "quake" else 0: rocks.append(wild("pebble", Vector3.ZERO, 1.4))
			return func(t: float) -> void:
				wiz.position.y = absf(sin(go(t, 0.1, 0.5) * PI)) * 0.4 if id == "quake" else 0.0
				for i in 3: var u := (t - 0.5 - i * 0.22) / 1.0; l[i].visible = u > 0 and u < 1; l[i].position = W0 + Vector3(0, 0.06 if id == "quake" else 0.9, 0); l[i].scale = Vector3(1, 1, 0.85) * maxf(u * 3.6, 0.05)
				for i in rocks.size(): var u := clampf((t - 0.8 - i * 0.05) / 0.7, 0, 1); rocks[i].position = Vector3(-0.4 + i * 0.36, sin(u * PI) * 0.7, 0.4 * sin(i * 2.0))
				d.position = at + (Vector3(1.6 * go(t, 0.9, 1.9), 0, 0) if id == "roar" else Vector3.ZERO); d.rotation.z = (0.12 * sin(t * 30) * go(t, 0.9, 1.0) * (1 - go(t, 1.4, 1.8))) if id == "quake" else (0.25 * go(t, 1.0, 1.6) if id == "sigh" else 0.0)
		"freeze":
			var d := thing("scarebeast", at, 0.8, -1.2); var ice := block("ice", Vector3(1.0, 1.7, 0.8), at + Vector3(0, 0.85, 0), Color(0.7, 0.9, 1.2)); var l := dots(22, Color(0.7, 0.92, 1.0), 0.24, "flake")
			return func(t: float) -> void:
				cast(t); big_(ice, go(t, 1.0, 1.25)); d.visible = t < 1.1
				for i in 22: var u := fposmod(t * 1.3 + r_(i), 1.0); l[i].visible = t > 0.4 and t < 1.5; l[i].position = tip.lerp(at + Vector3(0, 0.9, 0), u) + ball_(i) * 0.5 * u
		"flush", "fetch":
			var c := Color(0.35, 0.95, 0.95) if id == "flush" else Color(1.0, 0.86, 0.4); var l := dots(26, c, 0.26); var it := []
			if id == "flush": it = [thing("barrel", at, 0.6), thing("crate", at, 0.6)]
			else: for k in ["i_mushroom", "i_berry", "i_wood", "i_stone", "i_redflower"]: it.append(icon(k, 0.6))
			return func(t: float) -> void:
				cast(t)
				for i in 26: var a := i * 0.7 + t * 5.0; var r := 0.15 + 1.25 * fposmod(r_(i) - t * 0.6, 1.0); l[i].visible = t > 0.4; l[i].position = (at if id == "flush" else W0) + Vector3(cos(a) * r, 0.15 + r * 0.45, sin(a) * r * 0.7)
				for i in it.size():
					var u := go(t, 0.5, 1.9)
					if id == "flush": var r := lerpf(1.2, 0.35, u); it[i].position = at + Vector3(cos(t * 4 + i * PI) * r, 0.2 * u, sin(t * 4 + i * PI) * r * 0.6); it[i].rotation.y = t * 3
					else: u = go(t, 0.45 + i * 0.12, 1.1 + i * 0.18); it[i].position = Vector3(1.9 - i * 0.55, 0.3, 0.5 - (i % 3) * 0.6).lerp(W0 + Vector3(0.2, 0.9, 0.2), u) + Vector3(0, sin(u * PI) * 0.9, 0); it[i].visible = u < 0.98
		"thorns", "shell", "mend", "stride", "gills", "runeflare", "helping":
			var c: Color = {"thorns": Color(1.0, 0.4, 0.4), "shell": Color(1.0, 0.65, 0.3), "mend": Color(1.0, 0.45, 0.55), "stride": Color(1.0, 0.7, 0.3), "gills": Color(0.5, 0.95, 1.0), "runeflare": Color(0.8, 0.5, 1.0), "helping": Color(1.0, 0.75, 0.4)}[id]
			var l := dots(18, c, 0.28); var x: Array = []; var P0 := Vector3(0, 0, 0.2)
			match id:
				"thorns": for i in 16: var g := Geo.new(); g.tube("white*glow", [Vector3.ZERO, Vector3(0, 0.34, 0)], [0.05, 0.004], 5, 1, c); var q := mk(g.mesh()); q.rotation = Vector3(0, i * 2.4, -1.2); x.append(q)
				"shell": x = [thing("jarshelf", at, 0.01), lump("jarglass", Vector3(1.0, 1.35, 1.0), Vector3(0, 0.8, 0.2), Color(1.5, 1.05, 0.6))]
				"gills": x = [block("water", Vector3(4.4, 0.05, 3.2), Vector3(0, 1.9, 0), Color(0.6, 1.0, 1.4)), icon("i_fish", 0.6)]
				"runeflare": for i in 5: x.append(orb(c, 0.13))
				"helping": x = [mk(main.hobby.tool_model("rake")[0].mesh()), wild("bush", at, 0.7)]
			return func(t: float) -> void:
				wiz.position = P0 if id != "helping" else W0; var u := go(t, 0.4, 0.9) * (1 - go(t, 2.4, 2.75))
				for i in 18: var q := fposmod(t * 0.7 + r_(i), 1.0); l[i].visible = u > 0.2; l[i].position = wiz.position + Vector3(cos(i * 2.1) * 0.55, q * 1.9, sin(i * 2.1) * 0.55); l[i].scale = Vector3.ONE * (1.0 - q * 0.7)
				match id:
					"thorns": for i in 16: big_(x[i], u); x[i].position = P0 + Vector3(cos(i * 2.4) * 0.3, 0.35 + (i % 4) * 0.27, -sin(i * 2.4) * 0.3)
					"shell": big_(x[1], u)
					"stride": wiz.scale = Vector3(1, 1 + 0.45 * u, 1); wiz.position.x = lerpf(-1.3, 1.3, go(t, 0.7, 2.4))
					"gills": x[1].position = Vector3(sin(t * 2.2) * 1.5, 1.2 + sin(t * 4) * 0.1, 0.9); wiz.position.y = 0.15 + sin(t * 3) * 0.06
					"runeflare": for i in 5: x[i].position = P0 + Vector3(cos(t * 2 + i * TAU / 5) * 0.95, 0.95, sin(t * 2 + i * TAU / 5) * 0.95); big_(x[i], 0.6 + u)
					"helping": x[0].position = at + Vector3(-0.1, 0.9 + absf(sin(t * 5)) * 0.25, 0.7); x[0].rotation = Vector3(0, 1.0, 0.5 + sin(t * 5) * 0.5); big_(x[1], 0.7 - 0.35 * go(t, 0.8, 2.2))
		"ink", "eclipse":
			var l := []
			for i in 13: l.append(lump("white", Vector3.ONE * (0.4 + 0.25 * r_(i)), Vector3.ZERO, Color(0.13, 0.08, 0.24), 0.12))
			var d := wild("oak", at + Vector3(0.4, 0, -0.7), 0.42); var s := orb(Color(1.0, 0.8, 0.3), 0.42, Vector3(1.0, 2.75, -1.0)); var m := orb(Color(0.03, 0.02, 0.08), 0.43)
			return func(t: float) -> void:
				cast(t); s.visible = id == "eclipse"; m.visible = s.visible; m.position = Vector3(lerpf(2.6, 1.0, go(t, 0.4, 1.3)) - 0.9 * go(t, 2.2, 2.8), 2.72, -0.9); d.visible = s.visible
				for i in 13: big_(l[i], (go(t, 0.35 + i * 0.03, 1.0) if id == "ink" else 0.0) * (1 - go(t, 2.3, 2.8))); l[i].position = W0 + Vector3(0.25, 0.5, 0.1) + ball_(i) * Vector3(0.95, 0.7, 0.5) + Vector3(0, sin(t * 2 + i) * 0.06, 0)
		"gust", "rush", "blink", "comet", "wing", "moonstep", "vine", "bounce", "stalk", "home", "stepin":
			var c: Color = {"gust": Color(0.7, 1.0, 0.95), "rush": Color(0.4, 0.7, 1.0), "blink": Color(0.7, 0.4, 1.0), "comet": Color(0.6, 0.85, 1.0), "wing": Color(1.0, 0.4, 0.3), "moonstep": Color(0.85, 0.75, 1.0), "vine": Color(0.5, 0.95, 0.4), "home": Color(0.5, 0.75, 1.0), "stepin": Color(0.85, 0.6, 1.0)}.get(id, Color(0.8, 1.0, 0.7))
			var l := dots(20, c, 0.3); var x: Array = []
			match id:
				"wing": for s in [-1, 1]: var g := Geo.new(); g.quad("wing", Vector3(0, 0.1, 0), Vector3(0.95 * s, 0.75, 0), Vector3(0.95 * s, -0.2, 0), Vector3(0, -0.5, 0), Vector3(0, 0, 5)); x.append(mk(g.mesh()))
				"bounce": x = [wild("mushroom", Vector3(0, 0, 0.2), 1.0)]; var g := Geo.new(); g.tube("pale", [Vector3.ZERO, Vector3(0, 0.45, 0)], [0.24, 0.18], 9); g.ball("capred", Vector3(0, 0.45, 0), Vector3(0.75, 0.36, 0.75), 6, 12); x.append(mk(g.mesh(), Vector3(0, 0, 0.2)))
				"stalk": var g := Geo.new(); g.tube("beanskin", [Vector3(0, -3.0, 0), Vector3(0.12, -1.5, 0), Vector3(0, 0, 0)], [0.2, 0.17, 0.3], 8, 4, Color(0.7, 1.2, 0.6)); g.cap("beanskin", Vector3.ZERO, 0.5, 9, Vector3(0, -1, 0), Color(0.8, 1.3, 0.6)); x = [mk(g.mesh())]
				"vine": x = [wild("oak", Vector3(1.9, 0, -0.3), 0.42), null]; var g := Geo.new(); g.tube("bark", [Vector3.ZERO, Vector3(0, 0, -1)], [0.05, 0.03], 5, 3, Color(0.6, 1.5, 0.5)); x[1] = mk(g.mesh())
				"home": x = [mk(part("b_roof"), Vector3(1.3, 0, -0.2), 1.0, 0.4)]
				"stepin": x = [block("oldplanks", Vector3(1.3, 1.7, 0.1), Vector3(1.4, 0.95, -0.2)), block("leaf_oak", Vector3(1.08, 1.45, 0.12), Vector3(1.4, 0.95, -0.18), Color(1.2, 1.3, 1.5))]
			return func(t: float) -> void:
				var u := go(t, 0.45, 1.5); var p := W0; wiz.visible = true; wiz.scale = Vector3.ONE
				match id:
					"gust": p = W0.lerp(at, u) + Vector3(0, sin(u * PI) * 1.5, 0)
					"rush": u = go(t, 0.6, 1.15); p = W0.lerp(at + Vector3(0.2, 0, 0.2), u); wiz.rotation.x = -0.5 * sin(u * PI)
					"blink", "home", "stepin": u = go(t, 0.5, 1.0); p = W0 if t < 0.8 else Vector3(1.35, 0, 0.6 if id != "blink" else 0.0); var s := absf(1 - 2 * go(t, 0.5, 1.1)); wiz.scale = Vector3(maxf(s, 0.02), 2.0 - s, maxf(s, 0.02))
					"comet": u = go(t, 0.5, 2.0); p = W0.lerp(Vector3(1.9, 2.3, 0), u); wiz.rotation.x = -0.7 * go(t, 0.5, 0.8)
					"wing": p = Vector3(-0.5 + t * 0.35, 0.55 + sin(t * 2.2) * 0.4 + 0.3, 0.1)
					"moonstep": p = Vector3(lerpf(-1.4, 1.3, t / LOOP), absf(sin(t * PI / 1.4)) * 1.35, 0.1)
					"bounce": p = Vector3(0, 0.75 + absf(sin(t * PI / 0.93)) * 1.05, 0.2); x[0].visible = false; x[1].scale = Vector3(1, 1.0 - 0.3 * maxf(1 - (p.y - 0.75) * 4, 0), 1)
					"stalk": u = go(t, 0.5, 1.7) * (1 - go(t, 2.35, 2.75)); p = Vector3(0, u * 1.35, 0.2); x[0].position = p; x[0].visible = u > 0.02
					"vine": u = go(t, 0.9, 1.6); p = W0.lerp(Vector3(1.2, 0.35, 0), u) + Vector3(0, sin(u * PI) * 0.35, 0); var a := p + Vector3(0.3, 1.1, 0); var e := a.lerp(Vector3(1.9, 1.35, -0.3), go(t, 0.35, 0.8)); x[1].visible = t > 0.35 and t < 1.7; if a.distance_to(e) > 0.05: x[1].position = a; x[1].look_at(set_.to_global(e)); x[1].scale = Vector3(1, 1, a.distance_to(e))
				wiz.position = p
				for i in 2 if id == "wing" else 0: x[i].position = p + Vector3(0.0, 1.05, -0.2); x[i].rotation.y = (0.5 if i else -0.5) * (1 + sin(t * 9)); x[i].scale = Vector3.ONE * 1.1
				for i in 20:
					var q := fposmod(t * 1.6 + r_(i), 1.0)
					l[i].visible = t > 0.45 and t < 2.3 and not id in ["bounce", "stalk"]
					l[i].position = (p + Vector3(-q * 1.2 * float(t < 1.8 and not id in ["blink", "home", "stepin", "moonstep", "wing"]), 0.2 + r_(i, 5) * 1.3 - (q * 0.9 if id in ["wing", "moonstep", "comet"] else 0.0), 0)) + ball_(i) * Vector3(0.45, 0.1, 0.4); l[i].scale = Vector3.ONE * (1.05 - q)
		"wind":
			var g := Geo.new()
			g.box("planks", Vector3(0, 0.12, 0), Vector3(1.6, 0.24, 0.8)); g.tube("bark", [Vector3(0.1, 0.2, 0), Vector3(0.1, 2.0, 0)], [0.05, 0.04], 5); g.quad("sail", Vector3(0.1, 0.6, 0), Vector3(0.1, 1.9, 0), Vector3(0.75, 1.5, 0.12), Vector3(0.75, 0.7, 0.12), Vector3(0, 1, -4))
			var boat := mk(g.mesh()); block("water", Vector3(4.6, 0.1, 3.4), Vector3(0, 0.04, 0), Color(0.9, 1.2, 1.5)); var l := dots(16, Color(0.85, 1, 1), 0.24)
			return func(t: float) -> void:
				boat.position = Vector3(lerpf(-1.8, 1.8, t / LOOP), 0.06 + sin(t * 4) * 0.04, 0); wiz.position = boat.position + Vector3(-0.45, 0.2, 0)
				for i in 16: l[i].position = Vector3(fposmod(r_(i) * 4 + t * 4, 4.4) - 2.2, 0.4 + r_(i, 7) * 1.7, r_(i, 9) - 0.5)
		"split", "timber":
			var tr := [wild("oak", at + Vector3(0.2, 0, -0.3), 0.42)]; if id == "timber": tr.append(wild("pine", Vector3(0.3, 0, -1.2), 0.3)); tr.append(wild("oak", Vector3(-0.4, 0, -1.5), 0.36, 1))
			var b := dots(16, Color(1.0, 0.75, 0.4), 0.3); var logs := [icon("i_wood", 0.6), icon("i_wood", 0.6), icon("i_wood", 0.6)]; var sl := hoop(Color(1, 0.8, 0.5))
			return func(t: float) -> void:
				cast(t); burst_(b, at + Vector3(0, 0.7, 0), t, 0.75, 1.2)
				for i in tr.size(): tr[i].rotation.z = -1.5 * pow(go(t, 0.8 + i * 0.12, 1.6 + i * 0.12), 2); tr[i].visible = t < 1.75 + i * 0.1
				for i in 3: logs[i].visible = t > 1.7; logs[i].position = Vector3(0.6 + i * 0.6, 0.35 + absf(sin(minf(t - 1.7, 0.5) * TAU)) * 0.3, 0.4)
				sl.visible = t > 0.4 and t < 0.8 if id == "split" else t > 0.4 and t < 1.1; sl.position = tip.lerp(at + Vector3(0, 0.8, 0), go(t, 0.4, 0.8)) if id == "split" else W0 + Vector3(0, 0.5, 0); sl.rotation.x = 1.57 if id == "split" else 0.0; sl.scale = Vector3.ONE * (0.4 if id == "split" else maxf((t - 0.4) * 5, 0.05))
		"lift":
			var d := wild("rock", at, 0.5); var h := hoop(Color(0.75, 0.5, 1.0)); var l := dots(12, Color(0.8, 0.6, 1.0), 0.24)
			return func(t: float) -> void:
				var u := go(t, 0.4, 1.0) * (1 - go(t, 2.0, 2.5)); d.position = at + Vector3(sin(t * 2) * 0.25 * u, u * 1.15, 0); d.rotation.y = t * u; h.position = at + Vector3(0, 0.05, 0); big_(h, 0.8 * u + 0.05)
				for i in 12: l[i].visible = u > 0.1; l[i].position = at + Vector3(cos(i * 2 + t * 2) * 0.7, fposmod(r_(i) + t * 0.6, 1.0) * 1.2, sin(i * 2 + t * 2) * 0.5)
		"mold", "flat", "ridge":
			var l := []; for i in 1 if id == "mold" else 6: l.append(lump("grass", Vector3(1.0, 1.0, 0.9) if id != "ridge" else Vector3(0.42, 1.1, 0.4), Vector3.ZERO, Color.WHITE, 0.06))
			var b := dots(14, Color(0.75, 0.6, 0.4), 0.3, "smoke")
			return func(t: float) -> void:
				cast(t); burst_(b, at, t, 0.6, 1.3)
				for i in l.size():
					var u := go(t, 0.5 + i * 0.13 * float(id == "ridge"), 1.6 + i * 0.1); var h := u if id != "flat" else 1.0 - u
					l[i].position = Vector3(1.0 if id == "mold" else -0.45 + i * 0.48, -0.25 if id == "mold" else -0.15, 0 if id != "flat" else sin(i * 2.3) * 0.7); l[i].scale = Vector3(1, maxf(h * (1.0 if id != "flat" else 0.35 + 0.4 * r_(i)), 0.02), 1) * (1.0 if id != "flat" else 0.62); l[i].visible = h > 0.02
		"bridge", "furrow", "sow":
			var l := []; var x: Array = []
			for i in 6: if id == "bridge": l.append(block("white*glow", Vector3(0.42, 0.07, 0.85), Vector3.ZERO, Color(0.45, 0.75, 1.0)))
			if id != "bridge": x = [thing("plot", Vector3(0.9, 0, 0.1), 1.0)]
			if id == "sow": for i in 6: l.append(wild("redbean" if i % 2 else "coffee", Vector3(0.5 + (i % 3) * 0.42, 0.18, -0.15 + (i / 3) * 0.5), 0.45))
			var b := dots(14, Color(0.7, 0.9, 0.4) if id != "bridge" else Color(0.7, 0.9, 1), 0.26)
			return func(t: float) -> void:
				cast(t); burst_(b, Vector3(0.9, 0.3, 0.1), t, 0.6, 1.0)
				for i in l.size():
					var u := go(t, 0.5 + i * 0.16, 0.8 + i * 0.16); big_(l[i], u * (1.0 if id == "bridge" else 0.45))
					if id == "bridge": l[i].position = Vector3(-0.85 + i * 0.45, 0.22 + sin(i / 5.0 * PI) * 0.75, 0.2)
				if id == "furrow": big_(x[0], go(t, 0.5, 1.2))
				if id == "bridge": var u := go(t, 1.6, 2.7); wiz.position = Vector3(lerpf(-1.35, 1.4, u), (0.3 + sin(clampf((u * 2.75 - 0.5) / 2.25, 0, 1) * PI) * 0.75) * float(u > 0.08), 0.2)
		"hut", "dome":
			var g := Geo.new()
			if id == "dome": g.ball("icebrick", Vector3(0, 0, 0), Vector3(1.15, 1.95, 1.05), 8, 14, 0, 1, 4, Color(0.9, 1.05, 1.3))
			var h := mk(g.mesh(), Vector3(-1.1, 0, 0)) if id == "dome" else mk(part("b_roof"), Vector3(1.1, 0, -0.1), 1.25, -0.5); var b := dots(20, Color(1.0, 0.8, 0.5) if id == "hut" else Color(0.7, 0.9, 1.0), 0.32)
			return func(t: float) -> void:
				cast(t); burst_(b, h.position + Vector3(0, 0.4, 0), t, 0.6, 1.6); var u := go(t, 0.5, 1.3); h.visible = u > 0.02; h.scale = Vector3(1, maxf(u + sin(u * PI) * 0.18, 0.02), 1) * (1.25 if id == "hut" else 1.0); if id == "dome": wiz.visible = u < 0.7
		"brush":
			var l := []; var cs := [Color(1.0, 0.35, 0.35), Color(0.35, 0.6, 1.3), Color(1.3, 1.0, 0.3), Color(0.5, 1.1, 0.45)]
			for c in cs: l.append(block("planks", Vector3(1.6, 1.5, 0.2), Vector3(1.0, 0.75, -0.2), c * 1.25))
			var b := dots(14, Color.WHITE, 0.3)
			return func(t: float) -> void:
				cast(fposmod(t, 0.7), 0.3); var k := int(t / 0.7) % 4; burst_(b, Vector3(1.0, 0.8, 0), fposmod(t, 0.7), 0.0, 1.0)
				for i in 4: l[i].visible = i == k
		"regrow", "sprout":
			var l := []; for q in ([["oak", 0.42, at + Vector3(0.1, 0, -0.3)], ["bush", 0.6, Vector3(0.2, 0, 0.6)]] if id == "regrow" else [["mushroom", 1.2, Vector3(0.4, 0, 0.5)], ["mushroom", 1.6, Vector3(1.1, 0, -0.1)], ["glowcap", 1.3, Vector3(1.7, 0, 0.4)], ["mushroom", 1.0, Vector3(1.0, 0, 0.8)]]): l.append([wild(q[0], q[2], q[1]), q[1]])
			var b := dots(20, Color(0.65, 1.0, 0.45), 0.3)
			return func(t: float) -> void:
				cast(t); burst_(b, at + Vector3(-0.3, 0.3, 0), t, 0.55, 1.5)
				for i in l.size(): var u := go(t, 0.6 + i * 0.2, 1.5 + i * 0.2); big_(l[i][0], l[i][1] * (u + sin(u * PI) * 0.12))
		"rain":
			var cl := lump("white", Vector3(1.1, 0.32, 0.6), Vector3(0.9, 2.5, 0), Color(0.6, 0.68, 0.85), 0.18); var l := []; for i in 26: l.append(block("white*glow", Vector3(0.025, 0.22, 0.025), Vector3.ZERO, Color(0.55, 0.8, 1.0)))
			var f := wild("flowers", Vector3(0.9, 0, 0.1), 1.0)
			return func(t: float) -> void:
				cast(t); big_(cl, go(t, 0.3, 0.8)); big_(f, 0.4 + 0.8 * go(t, 1.0, 2.6))
				for i in 26: l[i].visible = t > 0.8; l[i].position = Vector3(0.9 + (r_(i) - 0.5) * 1.7, 2.3 - fposmod(t * 1.7 + r_(i, 4), 1.0) * 2.2, (r_(i, 8) - 0.5) * 1.0)
		"fishcall":
			var w := block("water", Vector3(2.2, 0.06, 2.6), Vector3(1.1, 0.02, 0), Color(0.8, 1.2, 1.6)); var l := []; for i in 4: l.append(icon("i_fish", 0.6))
			return func(t: float) -> void:
				cast(t); w.visible = true
				for i in 4: var u := (t - 0.5 - i * 0.3) / 0.95; l[i].visible = u > 0 and u < 1; l[i].position = Vector3(0.9 + i * 0.25, 0, 0.6 - i * 0.35).lerp(W0 + Vector3(0.4, 0.3, 0.2), clampf(u, 0, 1)) + Vector3(0, sin(clampf(u, 0, 1) * PI) * 1.5, 0)
		"glow", "flare", "seek", "turnsun":
			var c: Color = {"seek": Color(0.4, 1.0, 0.95), "turnsun": Color(1.0, 0.75, 0.25)}.get(id, Color(1.0, 0.86, 0.45)); var o := orb(c, {"flare": 0.42, "turnsun": 0.36, "seek": 0.1}.get(id, 0.17)); var l := dots(18, c, 0.28); var m := orb(Color(0.75, 0.8, 1.0), 0.28)
			var x: Array = [wild("mushroom", Vector3(1.7, 0, 0.2), 1.5)] if id == "seek" else [wild("oak", at + Vector3(0.3, 0, -0.9), 0.36)]
			return func(t: float) -> void:
				cast(t); m.visible = id == "turnsun"; x[0].visible = true
				match id:
					"seek": var u := go(t, 0.4, 1.7); o.position = tip.lerp(Vector3(1.7, 0.8, 0.2), u) + Vector3(0, sin(u * 12) * 0.16, 0)
					"turnsun": var a := t / LOOP * TAU; o.position = Vector3(cos(a) * 2.0, sin(a) * 2.0 + 0.7, -1.4); m.position = Vector3(-cos(a) * 2.0, -sin(a) * 2.0 + 0.7, -1.4)
					_: o.position = W0 + Vector3(0.75 + cos(t * 2) * 0.12, (1.6 if id == "glow" else 2.35) + sin(t * 2.2) * 0.08, 0.2); big_(o, go(t, 0.3, 0.8))
				for i in 18: var q := fposmod(t * 0.9 + r_(i), 1.0); l[i].visible = t > 0.35; l[i].position = o.position + ball_(i, 2) * (0.25 + q * (1.3 if id == "flare" else 0.7)) - Vector3(0, 0.3, 0); l[i].scale = Vector3.ONE * (1 - q)
		"toast", "glass", "twice", "pocket", "potcall", "develop", "call":
			var a_: Array = []; var b_: Array = []; var c := {"toast": Color(1, 0.6, 0.25), "twice": Color(1, 0.9, 0.4), "pocket": Color(0.75, 0.5, 1), "call": Color(0.6, 1, 0.5)}.get(id, Color(0.9, 0.9, 1.0)) as Color
			match id:
				"toast": a_ = [icon("i_mushroom", 0.9)]; b_ = [icon("i_toasted", 0.9)]
				"glass": a_ = [icon("i_sand", 0.9)]; b_ = [icon("i_jar", 0.9)]
				"twice": a_ = [icon("i_stone", 0.9)]; b_ = [icon("i_stone", 0.9), icon("i_stone", 0.9)]
				"pocket": b_ = [thing("trunk", Vector3.ZERO, 1.1, 0.4)]
				"potcall": b_ = [thing("cauldron", Vector3.ZERO, 1.0)]
				"call": b_ = [wild("bush", Vector3.ZERO, 0.01)]
				"develop": b_ = [block("white", Vector3(0.8, 0.95, 0.03), Vector3.ZERO, Color(0.95, 0.92, 0.85)), block("leaf_oak", Vector3(0.66, 0.66, 0.05), Vector3.ZERO, Color(1.2, 1.4, 1.5))]
			var paw: Array = []; if id == "call": for i in 5: paw.append(icon("print", 0.4))
			var b := dots(18, c, 0.32)
			return func(t: float) -> void:
				cast(t); burst_(b, Vector3(1.0, 0.9, 0.2), t, 0.9, 1.2)
				for i in a_.size(): a_[i].visible = t < 1.05; a_[i].position = Vector3(1.0, 0.9 + sin(t * 3) * 0.05, 0.2)
				for i in b_.size():
					var u := go(t, 0.95, 1.25); var up_ := 0.9 if id in ["toast", "glass", "twice", "develop"] else 0.0
					big_(b_[i], u * (1.0 + sin(u * PI) * 0.25)); b_[i].position = Vector3(1.0 + (i - 0.5) * 0.95 * float(id == "twice"), up_ + (0.1 if id == "develop" and i == 1 else 0.0) + sin(t * 3) * 0.05 * float(up_ > 0), 0.2 + 0.02 * i)
				for i in paw.size(): paw[i].visible = t > 0.6 + i * 0.25; paw[i].position = Vector3(2.0 - i * 0.55, 0.3 + absf(sin(t * 5 + i)) * 0.12, 0.3 + (i % 2) * 0.35)
		"flashbulb", "thirdeye", "daydream":
			var cam := mk(main.hobby.tool_model("camera")[0].mesh(), Vector3.ZERO, 2.4); var f := orb(Color(1, 1, 0.92), 1.0); var d := thing("scarebeast", at, 0.8, -1.2); var l := dots(18, Color(1.0, 0.7, 0.9), 0.3)
			return func(t: float) -> void:
				d.visible = id == "flashbulb"; var u := go(t, 0.6, 0.72) * (1 - go(t, 0.85, 1.2)) if id != "thirdeye" else go(t, 1.6, 1.7) * (1 - go(t, 1.8, 2.1)); f.visible = u > 0.02 and id != "daydream"; f.scale = Vector3.ONE * maxf(u * 0.6, 0.02)
				cam.position = tip + Vector3(0.15, 0, 0.1) if id != "thirdeye" else tip.lerp(Vector3(0.9, 1.2, 0.2), go(t, 0.4, 1.3)) + Vector3(0, sin(t * 3) * 0.05, 0); cam.rotation.y = -PI / 2 if id != "thirdeye" else PI / 2; f.position = cam.position + Vector3(0.3 if id != "thirdeye" else -0.3, 0.1, 0)
				d.rotation.z = -0.3 * go(t, 0.7, 0.9) * (1 - go(t, 1.6, 2.2))
				for i in 18: l[i].visible = id == "daydream"; l[i].position = Vector3(cos(i * 1.3 + t) * (0.6 + r_(i) * 1.5), 0.3 + r_(i, 4) * 2.2, sin(i * 1.3 + t) * 0.8)
	return func(t: float) -> void: cast(t)
