class_name InkMap extends Node
# The ink map: a map you craft. It fills in as you walk, in coloured ink, with you on it and nothing else that is alive.
# Pin it anywhere on the screen at any size, and put your own marks on it. All of it belongs to one player, never to the world.
# Every word is SUGGESTED, JC has not looked at them yet.
const TILE := 40.0
const PX := 40 # dots a tile is wide
const SHEET := 8 # tiles on one sheet of paper
const WASH := [Color(0.60, 0.70, 0.40), Color(0.93, 0.83, 0.55), Color(0.50, 0.58, 0.42), Color(0.30, 0.60, 0.34), Color(0.78, 0.76, 0.42), Color(0.44, 0.56, 0.36), Color(0.68, 0.50, 0.72), Color(0.82, 0.55, 0.34), Color(0.86, 0.90, 0.92), Color(0.80, 0.90, 0.95), Color(0.52, 0.68, 0.48), Color(0.38, 0.56, 0.34), Color(0.62, 0.72, 0.46), Color(0.64, 0.76, 0.74), Color(0.72, 0.86, 0.72), Color(0.92, 0.72, 0.42), Color(0.72, 0.28, 0.20)]
const SIGN := ["tree", "palm", "reed", "palm", "grass", "pine", "cap", "bean", "pine", "ice", "wave", "tree", "reed", "wave", "wave", "dune", "flame"]
const SIGNS := { # # is ink, o is colour
	"tree": ["..###..", ".#ooo#.", "#ooooo#", "#ooooo#", ".#####.", "...#...", "...#..."], "pine": ["...#...", "..#o#..", "..#o#..", ".#ooo#.", ".#ooo#.", "#ooooo#", "#######", "...#..."],
	"palm": [".##.##.", "#.###.#", "#..#..#", "...#...", "..#....", "..#....", ".###..."], "reed": ["#..#..#", "#..#..#", ".#.#.#.", ".#.#.#.", "..###.."], "grass": ["#...#..", ".#.#..#", "..##.#."], "cap": ["..###..", ".#ooo#.", "#oo#oo#", "#######", "..#.#..", "..#.#..", "..###.."],
	"bean": ["..##...", ".#..#..", "....#..", "..##...", ".#.....", ".#..#..", "..##..."], "ice": ["#.....#", ".##.##.", "...#...", ".##.##.", "#.....#"], "wave": [".#...#.", "#.#.#.#", "...#..."], "dune": ["..###....", ".#...##..", "#......##"], "flame": ["...#...", "..##...", ".#o#.#.", "#oo#o#.", "#ooooo#", ".#ooo#.", "..###.."],
	"peak": ["....#....", "...#o#...", "..#o##...", "..#o#.#..", ".#oo##.#.", ".#o#.#..#", "#oo##.#.#"], "house": ["...#...", "..#o#..", ".#ooo#.", "#######", ".#ooo#.", ".#o#o#.", ".#o#o#."], "home": ["...#..#", "..#o#.#", ".#ooo##", "#######", ".#ooo#.", ".#o#o#.", ".#o#o#."]}
const MARKS := [["flag", "Flag"], ["star", "Star"], ["heart", "Heart"], ["cross", "Cross"], ["skull", "Danger"], ["fish", "Water"], ["gem", "Treasure"], ["leaf", "Plants"]]
const DYE := [Color(0.76, 0.14, 0.12), Color(0.88, 0.58, 0.08), Color(0.86, 0.26, 0.46), Color(0.70, 0.10, 0.10), Color(0.24, 0.18, 0.22), Color(0.14, 0.42, 0.72), Color(0.46, 0.22, 0.68), Color(0.18, 0.50, 0.22)]
const PEN := Color(0.30, 0.19, 0.13)
const PAPER := Color(0.88, 0.79, 0.58)
var main: Node
var seen := {} # tiles you have been near
var marks := [] # {"p", "k", "n"}
var lead := -1 # the mark that shows you the way
var pin := {"on": false, "r": Rect2(0.80, 0.04, 0.18, 0.28), "z": 0.55}
var sheets := {} # where -> [picture, texture]
var todo := {}
var job := -1
var batch := []
var paper: ImageTexture
var paper_: Image
var tick := 0.0
# the open map
var mid := Vector2.ZERO
var z := 1.4 # dots a step
var icon := 0
var pick := -1
var naming := false
var drag_ := "" # pan, move, size
var gone := 0.0
var placing := false

func _exit_tree() -> void: if job >= 0: WorkerThreadPool.wait_for_task_completion(job); job = -1
func pack() -> Dictionary: return {"seen": seen.keys(), "marks": marks, "lead": lead, "pin": pin}
func unpack(s: Dictionary) -> void:
	seen = {}; sheets = {}; todo = {}; marks = s.get("marks", []); lead = s.get("lead", -1); pin.merge(s.get("pin", {}), true); placing = false; pick = -1
	for c in s.get("seen", []): seen[c] = true; todo[c] = true
	if not s.has("seen"):
		see(Vector2.ZERO, 75.0); see(flat(main.player.position), 75.0)
		if main.home != Vector3.INF: see(flat(main.home), 75.0)
static func flat(p: Vector3) -> Vector2: return Vector2(p.x, p.z)
func have() -> bool: return main.count("inkmap") > 0
func see(p: Vector2, r: float) -> void:
	var me := Land.tile_of(p.x, p.y); var n := ceili(r / TILE)
	for j in range(-n, n + 1): for i in range(-n, n + 1):
		var c := me + Vector2i(i, j)
		if seen.has(c) or Land.tile_mid(c).distance_to(p) > r: continue
		seen[c] = true
		for b in 9: var q := c + Vector2i(b % 3 - 1, b / 3 - 1); if seen.has(q): todo[q] = true # their torn edges move out
func _process(dt: float) -> void:
	if not main or not main.world or main.mode == "title" or not main.land: return
	tick -= dt
	if tick <= 0 and not main.stopped() and main.mode != "dead": tick = 0.5; see(flat(main.player.position), 75.0 + clampf(main.player.position.y - main.land.y(main.player.position.x, main.player.position.z), 0.0, 45.0))
	if job >= 0:
		if not WorkerThreadPool.is_task_completed(job): return
		WorkerThreadPool.wait_for_task_completion(job); job = -1
		if paper == null: paper = ImageTexture.create_from_image(paper_)
		var fresh := {}
		for b in batch: # onto their sheets
			var s := Vector2i(floori(b.c.x / float(SHEET)), floori(b.c.y / float(SHEET))); var N := PX * SHEET
			if not sheets.has(s): sheets[s] = [Image.create_empty(N, N, false, Image.FORMAT_RGBA8), null]
			sheets[s][0].blit_rect(b.img, Rect2i(0, 0, PX, PX), (b.c - s * SHEET) * PX); fresh[s] = true
		for s in fresh:
			if sheets[s][1] == null: sheets[s][1] = ImageTexture.create_from_image(sheets[s][0])
			else: sheets[s][1].update(sheets[s][0])
		batch = []
	if todo.is_empty() or not have(): return
	var from: Vector2 = mid if main.mode == "map" and not placing else flat(main.player.position); var l := todo.keys()
	if l.size() > 8: l.sort_custom(func(a, b): return Land.tile_mid(a).distance_squared_to(from) < Land.tile_mid(b).distance_squared_to(from))
	batch = []
	for c in l.slice(0, 8):
		todo.erase(c); var m := Land.tile_mid(c); var side := []
		for b in 9: side.append(seen.has(c + Vector2i(b % 3 - 1, b / 3 - 1)))
		batch.append({"c": c, "near": main.land.bio.around(m.x, m.y), "side": side, "img": null})
	var bio: Biomes = main.land.bio; var work := batch; var first := paper == null
	job = WorkerThreadPool.add_task(func() -> void:
		if first: paper_ = old_paper()
		for b in work: b.img = draw_tile(bio, b.c, b.near, b.side))
static func old_paper() -> Image:
	var im := Image.create_empty(192, 192, false, Image.FORMAT_RGB8); var n := FastNoiseLite.new(); n.frequency = 0.035
	for y in 192: for x in 192: im.set_pixel(x, y, PAPER * (0.98 + n.get_noise_2d(x, y) * 0.09 + n.get_noise_2d(x * 9.0, y * 9.0) * 0.035))
	return im
static func draw_tile(bio: Biomes, c: Vector2i, near: Array, side: Array) -> Image: # on another thread
	const D := 9
	var im := Image.create_empty(PX, PX, false, Image.FORMAT_RGBA8); var at := Land.tile_mid(c) - Vector2(TILE, TILE) / 2; var h := PackedFloat32Array(); var b := PackedInt32Array()
	for j in D: for i in D: var s := bio.sample(at.x + i * TILE / (D - 1), at.y + j * TILE / (D - 1), near); h.append(s[0]); b.append(s[3])
	var high := func(x: float, y: float) -> float:
		var u := x * (D - 1) / PX; var v := y * (D - 1) / PX; var i := mini(int(u), D - 2); var j := mini(int(v), D - 2)
		return lerpf(lerpf(h[j * D + i], h[j * D + i + 1], u - i), lerpf(h[(j + 1) * D + i], h[(j + 1) * D + i + 1], u - i), v - j)
	var n := FastNoiseLite.new(); n.frequency = 0.09; var o := c * PX
	for y in PX:
		for x in PX:
			var rag := n.get_noise_2d(o.x + x, o.y + y); var e := 99.0 # how far to where you have not been
			if not side[3]: e = minf(e, x)
			if not side[5]: e = minf(e, PX - 1 - x)
			if not side[1]: e = minf(e, y)
			if not side[7]: e = minf(e, PX - 1 - y)
			if not side[0]: e = minf(e, Vector2(x, y).length())
			if not side[2]: e = minf(e, Vector2(PX - 1 - x, y).length())
			if not side[6]: e = minf(e, Vector2(x, PX - 1 - y).length())
			if not side[8]: e = minf(e, Vector2(PX - 1 - x, PX - 1 - y).length())
			e = (e + rag * 12.0 - 5.0) / 9.0
			if e <= 0.0: continue
			var a: float = high.call(x, y); var right: float = high.call(x + 1.0, y); var down: float = high.call(x, y + 1.0)
			var u := clampf((x + rag * 9.0) * (D - 1) / PX, 0, D - 1.01); var v := clampf((y - rag * 9.0) * (D - 1) / PX, 0, D - 1.01); var i := int(u); var j := int(v); var k: int = b[j * D + i]
			var w: Color = WASH[k].lerp(WASH[b[j * D + i + 1]], u - i).lerp(WASH[b[(j + 1) * D + i]].lerp(WASH[b[(j + 1) * D + i + 1]], u - i), v - j)
			var t := PAPER.lerp(w, 0.78 + rag * 0.3)
			if a < 0.0 and k != Biomes.HELL:
				t = Color(0.70, 0.80, 0.74).lerp(Color(0.34, 0.56, 0.66), clampf(-a / 9.0 + rag * 0.12, 0.0, 1.0))
				if k == Biomes.ICELAKE: t = t.lerp(Color(0.90, 0.95, 0.97), 0.6)
				if a > -5.5 and (floori(a / 1.6) != floori(right / 1.6) or floori(a / 1.6) != floori(down / 1.6)): t = t.lerp(Color(0.18, 0.34, 0.46), 0.5) # lines that follow the shore
			else:
				t = t.lerp(Color(0.45, 0.33, 0.2), clampf((a - 10.0) / 60.0, 0.0, 0.4))
				if k == Biomes.HELL and a < Biomes.LAVA + 0.3: t = Color(0.95, 0.55, 0.16)
				if floori(a / 5.0) != floori(right / 5.0) or floori(a / 5.0) != floori(down / 5.0): t = t.lerp(PEN, 0.33)
			if k != Biomes.HELL and ((a < 0.0) != (right < 0.0) or (a < 0.0) != (down < 0.0)): t = PEN
			t.a = clampf(e, 0.0, 1.0); im.set_pixel(x, y, t)
	var r := RandomNumberGenerator.new(); r.seed = hash([c, bio.sd])
	for q in 3:
		var x := r.randi_range(6 + 11 * q, 10 + 11 * q); var y := r.randi_range(10, PX - 4); var i := x * D / PX; var j := y * D / PX; var a := h[j * D + i]; var k := b[j * D + i]; var s: String = SIGN[k]
		if a > 19.0: s = "peak"
		elif a < -0.5: s = "wave" if q == 1 and a < -2.0 and k != Biomes.ICELAKE else ("ice" if k == Biomes.ICELAKE and q == 1 else "")
		elif a < 1.0 or s in ["wave", "ice"] or k in [Biomes.FIELDS, Biomes.DESERT, Biomes.HOME] and q == 2: s = ""
		if s == "" or im.get_pixel(x, y).a < 0.9: continue
		var l: Array = SIGNS[s]; var ink := PEN if s != "wave" else Color(0.18, 0.34, 0.46); var fill: Color = WASH[k].darkened(0.16) if s != "peak" else Color(0.72, 0.62, 0.46)
		for yy in l.size(): for xx in l[yy].length():
			var p := Vector2i(x + xx - l[yy].length() / 2, y + yy - l.size()); if l[yy][xx] == "." or p.x < 0 or p.y < 0 or p.x >= PX or p.y >= PX or im.get_pixelv(p).a < 0.6: continue
			im.set_pixelv(p, ink if l[yy][xx] == "#" else fill)
	return im

# ---------- drawing it ----------
static func sign_on(o: CanvasItem, at: Vector2, s: String, big: float, fill := Color(0.85, 0.66, 0.42)) -> void: # stands on the spot
	var l: Array = SIGNS[s]
	for y in l.size(): for x in l[y].length():
		if l[y][x] != ".": o.draw_rect(Rect2(at + Vector2(x - l[y].length() / 2.0, y - l.size()) * big, Vector2(big, big) * 1.05), PEN if l[y][x] == "#" else fill)
static func mark_on(o: CanvasItem, p: Vector2, k: int, s: float) -> void:
	var c: Color = DYE[k]; var d := c.darkened(0.55); var f := func(l: Array) -> void:
		var q := PackedVector2Array()
		for v in l: q.append(p + v * s)
		o.draw_colored_polygon(q, c); q.append(q[0]); o.draw_polyline(q, d, maxf(s * 1.5, 1.4), true)
	match MARKS[k][0]:
		"flag": o.draw_line(p, p + Vector2(0, -17) * s, d, 2.2 * s); f.call([Vector2(1, -17), Vector2(12, -13), Vector2(1, -8)])
		"star":
			var l := []
			for i in 10: l.append(Vector2(0, -8) + Vector2.from_angle(-PI / 2 + i * PI / 5) * (9.0 if i % 2 == 0 else 4.0))
			f.call(l)
		"heart": f.call([Vector2(0, 0), Vector2(-8, -8), Vector2(-7, -13), Vector2(-3, -14), Vector2(0, -11), Vector2(3, -14), Vector2(7, -13), Vector2(8, -8)])
		"cross": for q in [-1.0, 1.0]: o.draw_line(p + Vector2(-7, -8 - 7 * q) * s, p + Vector2(7, -8 + 7 * q) * s, d, 5.5 * s); o.draw_line(p + Vector2(-6, -8 - 6 * q) * s, p + Vector2(6, -8 + 6 * q) * s, c, 3.0 * s)
		"skull":
			o.draw_circle(p + Vector2(0, -10) * s, 7 * s, d); o.draw_rect(Rect2(p + Vector2(-4, -6) * s, Vector2(8, 6) * s), d); o.draw_circle(p + Vector2(0, -10) * s, 5.8 * s, PAPER.lightened(0.4)); o.draw_rect(Rect2(p + Vector2(-3, -6) * s, Vector2(6, 5) * s), PAPER.lightened(0.4))
			for q in [-1.0, 1.0]: o.draw_circle(p + Vector2(2.4 * q, -9.5) * s, 1.8 * s, d)
		"fish": f.call([Vector2(-9, -8), Vector2(-3, -13), Vector2(4, -11), Vector2(10, -14), Vector2(9, -8), Vector2(10, -2), Vector2(4, -5), Vector2(-3, -3)]); o.draw_circle(p + Vector2(-5, -9) * s, 1.3 * s, PAPER)
		"gem": f.call([Vector2(0, 0), Vector2(-9, -9), Vector2(-5, -14), Vector2(5, -14), Vector2(9, -9)]); o.draw_line(p + Vector2(-9, -9) * s, p + Vector2(9, -9) * s, d, 1.4 * s)
		"leaf": f.call([Vector2(0, 0), Vector2(-7, -6), Vector2(-6, -13), Vector2(0, -18), Vector2(6, -13), Vector2(7, -6)]); o.draw_line(p + Vector2(0, 2) * s, p + Vector2(0, -13) * s, d, 1.4 * s)
func land_(o: CanvasItem, r: Rect2, m: Vector2, k: float) -> void: # paper and ink, cut off at the edges
	if paper: o.draw_texture_rect_region(paper, r, Rect2(Vector2.ZERO, Vector2(192, 192 * r.size.y / r.size.x).min(Vector2(192, 192))))
	else: o.draw_rect(r, PAPER)
	var wide := TILE * SHEET; var a := m - r.size / 2 / k; var b := m + r.size / 2 / k; var from := Land.tile_mid(Vector2i.ZERO) - Vector2(TILE, TILE) / 2
	var s0 := ((a - from) / wide).floor(); var s1 := ((b - from) / wide).floor()
	for j in range(int(s0.y), int(s1.y) + 1): for i in range(int(s0.x), int(s1.x) + 1):
		var s := Vector2i(i, j)
		if not sheets.has(s) or sheets[s][1] == null: continue
		var full := Rect2((from + Vector2(s) * wide - m) * k + r.get_center(), Vector2(wide, wide) * k); var cut := full.intersection(r)
		if cut.has_area(): o.draw_texture_rect_region(sheets[s][1], cut, Rect2((cut.position - full.position) / k * PX / TILE, cut.size / k * PX / TILE))
func things_(h: Hud, r: Rect2, m: Vector2, k: float, big: float, names: bool) -> void:
	var to := func(p: Vector2) -> Vector2: return (p - m) * k + r.get_center()
	var safe := r.grow(-8.0 * big); var l: Dictionary = main.notes.book_of()
	for q in l: # places you have found
		if not q.begins_with("place:") or not l[q][1] is Array: continue
		var p: Vector2 = to.call(flat(l[q][1][1])); if not safe.has_point(p): continue
		sign_on(h, p, "house", 1.6 * big)
		if names and k > 0.9: ink_text(h, str(l[q][1][0]), p + Vector2(0, 15), 14)
	if main.home != Vector3.INF:
		var p: Vector2 = to.call(flat(main.home)); if safe.has_point(p): sign_on(h, p, "home", 2.0 * big, Color(0.9, 0.42, 0.26)); if names: ink_text(h, "Home", p + Vector2(0, 16), 16)
	for i in marks.size():
		var p: Vector2 = to.call(marks[i].p); if not safe.has_point(p): continue
		if names and i == pick: h.draw_arc(p + Vector2(0, -8), 17, 0, TAU, 30, Color(0.72, 0.1, 0.08), 2.0, true)
		mark_on(h, p, marks[i].k, big)
		if names and marks[i].n != "" and i != pick: ink_text(h, marks[i].n, p + Vector2(0, 16), 15)
	var me: Vector2 = to.call(flat(main.player.position))
	if lead >= 0 and lead < marks.size(): # a line of dots to where you are going
		var p: Vector2 = to.call(marks[lead].p)
		for i in range(1, mini(int(me.distance_to(p) / 9.0), 120)): var q := me.move_toward(p, i * 9.0); if safe.has_point(q) and q.distance_to(p) > 8: h.draw_circle(q, 1.7 * big, Color(DYE[marks[lead].k].darkened(0.2), 0.9))
		if not safe.has_point(p):
			var way := (p - r.get_center()).normalized(); var half := safe.size / 2; var e := safe.get_center() + way * minf(half.x / maxf(absf(way.x), 0.001), half.y / maxf(absf(way.y), 0.001)); var g := way.orthogonal()
			h.draw_colored_polygon(PackedVector2Array([e + way * 8, e - way * 6 + g * 8, e - way * 6 - g * 8]), DYE[marks[lead].k])
	if safe.has_point(me):
		var f := Vector2(-sin(main.player.yaw), -cos(main.player.yaw)); var g := Vector2(-f.y, f.x); var s := big * 1.0
		h.draw_colored_polygon(PackedVector2Array([me + f * 17 * s, me - f * 12 * s + g * 12 * s, me - f * 6 * s, me - f * 12 * s - g * 12 * s]), Color(0.97, 0.93, 0.8)); h.draw_colored_polygon(PackedVector2Array([me + f * 13 * s, me - f * 9 * s + g * 9 * s, me - f * 5 * s, me - f * 9 * s - g * 9 * s]), Color(0.42, 0.16, 0.6))
func ink_text(h: Hud, t: String, at: Vector2, px: int) -> void: # dark ink with a little light paper round it
	var x: float = at.x - main.notes.wide(t, px) / 2; h.draw_string_outline(main.notes.hand, Vector2(x, at.y), t, HORIZONTAL_ALIGNMENT_LEFT, -1, px, 5, Color(PAPER.lightened(0.25), 0.75)); main.notes.pen(t, Vector2(x, at.y), px, PEN, h)
func frame(h: Hud, r: Rect2, w: float) -> void: # a border like a ruler, dark and light by turns
	h.draw_rect(r.grow(w + 3), PEN); h.draw_rect(r.grow(w + 1.5), PAPER)
	var n := maxi(int(r.size.x / 34.0), 4); var m := maxi(int(r.size.y / 34.0), 4)
	for i in n: for y in [r.position.y - w, r.end.y + 1]: h.draw_rect(Rect2(r.position.x + r.size.x * i / n, y, r.size.x / n, w - 1), PEN if i % 2 else Color(0.80, 0.62, 0.36))
	for i in m: for x in [r.position.x - w, r.end.x + 1]: h.draw_rect(Rect2(x, r.position.y + r.size.y * i / m, w - 1, r.size.y / m), PEN if i % 2 else Color(0.80, 0.62, 0.36))
func rose(h: Hud, c: Vector2, s: float) -> void:
	h.draw_circle(c, s * 0.62, Color(PAPER, 0.8)); h.draw_arc(c, s * 0.62, 0, TAU, 40, PEN, 1.5, true); h.draw_arc(c, s * 0.52, 0, TAU, 40, Color(PEN, 0.5), 1.0, true)
	for i in 8:
		var a := -PI / 2 + i * PI / 4; var l := s if i % 2 == 0 else s * 0.55; var d := Vector2.from_angle(a); var g := d.orthogonal() * s * 0.13
		h.draw_colored_polygon(PackedVector2Array([c, c + d * s * 0.2 + g, c + d * l]), Color(0.70, 0.16, 0.12) if i % 2 == 0 else Color(0.2, 0.4, 0.5)); h.draw_colored_polygon(PackedVector2Array([c, c + d * s * 0.2 - g, c + d * l]), Color(0.95, 0.86, 0.66)); h.draw_polyline(PackedVector2Array([c, c + d * s * 0.2 + g, c + d * l, c + d * s * 0.2 - g, c]), PEN, 1.0, true)
	ink_text(h, "N", c + Vector2(0, -s - 4), 17)
func whole(W: float, H: float) -> Rect2: return Rect2(34, 34, W - 312, H - 68)
func pinned(W: float, H: float) -> Rect2:
	var s := Vector2(clampf(pin.r.size.x * W, 120, W * 0.8), clampf(pin.r.size.y * H, 90, H * 0.8)); return Rect2(Vector2(pin.r.position.x * W, pin.r.position.y * H).clamp(Vector2(12, 12), Vector2(W, H) - s - Vector2(12, 12)), s)
func draw_pin(h: Hud, W: float, H: float) -> void: # over the game
	if not pin.on or not have() and not placing: return
	var r := pinned(W, H); var me := flat(main.player.position); frame(h, r, 6); land_(h, r, me, pin.z); things_(h, r, me, pin.z, clampf(r.size.x / 260.0, 0.6, 1.1), false); ink_text(h, "N", Vector2(r.end.x - 13, r.position.y + 18), 14)
func draw(h: Hud, W: float, H: float) -> void:
	if not have(): main.play(); return
	if placing: draw_place(h, W, H); return
	h.veil(Color(0.05, 0.03, 0.08, 0.6)); var r := whole(W, H); frame(h, r, 10); land_(h, r, mid, z); things_(h, r, mid, z, 1.0, true)
	rose(h, r.position + Vector2(70, r.size.y - 82), 44)
	var t: String = "The world so far"; var tw: float = main.notes.wide(t, 23) + 44; var c := Rect2(r.get_center().x - tw / 2, r.position.y + 12, tw, 40); h.draw_rect(c, Color(PAPER, 0.9)); h.draw_rect(c, PEN, false, 1.6); h.draw_rect(c.grow(-4), Color(PEN, 0.6), false, 1.0); main.notes.pen(t, c.position + Vector2(22, 28), 23, PEN, h)
	var steps := 25.0 # how long a hundred steps is
	while steps * z < 80.0: steps *= 2.0
	var b := Vector2(r.end.x - 24 - steps * z, r.end.y - 18)
	for i in 4: h.draw_rect(Rect2(b + Vector2(i * steps * z / 4, 0), Vector2(steps * z / 4, 6)), PEN if i % 2 == 0 else PAPER)
	h.draw_rect(Rect2(b, Vector2(steps * z, 6)), PEN, false, 1.2); ink_text(h, "%d steps" % int(steps), b + Vector2(steps * z / 2, -6), 14)
	var x := W - 256.0; h.pane(Rect2(x, 24, 236, H - 48), 1, 26); h.text("Your marks", Vector2(x + 118, 52), 21, Color(1, 0.94, 0.7))
	for i in MARKS.size():
		var q := Rect2(x + 16 + (i % 4) * 52, 72 + (i / 4) * 56, 48, 50); var live: bool = icon == i if pick < 0 else marks[pick].k == i
		h.box_(q, Color(0.90, 0.83, 0.64) if live or q.has_point(h.mouse()) else Color(0.72, 0.65, 0.5), Color(1, 0.86, 0.42) if live else Color(0.3, 0.25, 0.3), 12, 3 if live else 1); mark_on(h, q.get_center() + Vector2(0, 11), i, 1.25); h.hots.append(["h_mark_%d" % i, q, 0])
		if q.has_point(h.mouse()): h.hover_say = MARKS[i][1]
	if pick >= 0:
		var q := Rect2(x + 16, 206, 204, 36); h.box_(q, Color(0.01, 0.02, 0.08, 0.75), Color(1, 0.92, 0.55) if naming else Color(0.5, 0.62, 0.95, 0.6), 18); h.hots.append(["h_name", q, 0])
		h.text(marks[pick].n + ("|" if naming and Time.get_ticks_msec() % 900 < 500 else "") if marks[pick].n != "" or naming else "Give it a name", q.position + Vector2(16, 18), 16, Color.WHITE, false)
		h.cap("h_lead", Rect2(x + 16, 254, 204, 40), "Leading you there" if lead == pick else "Show me the way", 16, lead == pick); h.btn("h_rub", Rect2(x + 16, 302, 204, 36), "Rub it out", 16, "p_red")
		var d: Vector2 = marks[pick].p - flat(main.player.position); h.text("%d steps %s of you" % [roundi(d.length()), Hoard.WAYS[int(fposmod(rad_to_deg(atan2(-d.x, -d.y)) + 22.5, 360.0) / 45.0)]], Vector2(x + 118, 358), 14, Pages.SOFT)
	else: h.hints("Left: click the map to put a mark there. Right: rub one out. Wheel: closer and further away. Drag: move the map", Vector2(x + 20, 218), 200, 15)
	h.cap("h_pin", Rect2(x + 16, H - 230, 204, 44), "Pin it to the screen" if not pin.on else "Move the pinned map", 16); h.cap("h_me", Rect2(x + 16, H - 178, 204, 40), "Where am I?", 16); h.btn("h_close", Rect2(x + 16, H - 82, 204, 44), "Done", 19, "p_green")
	if pin.on: h.btn("h_unpin", Rect2(x + 16, H - 130, 204, 38), "Take it off the screen", 15, "p_dark")
func corner(W: float, H: float) -> Vector2: return pinned(W, H).end + Vector2(3, 3)
func draw_place(h: Hud, W: float, H: float) -> void: # where should it hang?
	h.draw_rect(Rect2(0, 0, W, H), Color(0.02, 0.02, 0.06, 0.35)); draw_pin(h, W, H); var c := corner(W, H)
	h.glass("", c, 14, "gold", "", "Drag to make it bigger or smaller", true); h.draw_line(c + Vector2(-5, 5), c + Vector2(5, -5), Color.WHITE, 2.0)
	h.pane(Rect2(W / 2 - 330, H - 142, 660, 118), 1, 26); h.hints_mid("Left: drag the map anywhere. =Corner: pull to resize. Wheel: closer and further away".replace("=", ""), Vector2(W / 2, H - 116), 15); h.btn("h_here", Rect2(W / 2 - 200, H - 90, 190, 46), "Hang it here", 18, "p_green"); h.btn("h_unpin", Rect2(W / 2 + 10, H - 90, 190, 46), "Take it down", 18, "p_dark")

# ---------- your hands ----------
func open() -> void:
	mid = flat(main.player.position); pick = -1; naming = false; placing = false; drag_ = ""; main.open("map")
func world_at(m: Vector2) -> Vector2: return (m - whole(main.hud.size.x, main.hud.size.y).get_center()) / z + mid
func near_mark(m: Vector2) -> int:
	var best := -1; var far := 20.0
	for i in marks.size():
		var p: Vector2 = (marks[i].p - mid) * z + whole(main.hud.size.x, main.hud.size.y).get_center() + Vector2(0, -8); if p.distance_to(m) < far: far = p.distance_to(m); best = i
	return best
func put(p: Vector2, k: int, n := "") -> int:
	if marks.size() >= 300: main.say("There is no room for more marks"); return -1
	marks.append({"p": p, "k": k, "n": n}); Kit.sfx("scribble", -4); main.save_t = minf(main.save_t, 8); return marks.size() - 1
func rub(i: int) -> void:
	if i < 0 or i >= marks.size(): return
	marks.remove_at(i); pick = -1; naming = false; lead = -1 if lead == i else (lead - 1 if lead > i else lead); Kit.sfx("page", -4); main.save_t = minf(main.save_t, 8)
func press(id: String, m: Vector2) -> void:
	var W: float = main.hud.size.x; var H: float = main.hud.size.y; gone = 0.0
	if id != "h_name": naming = false
	if id.begins_with("h_mark_"):
		icon = int(id.right(1)); Kit.sfx("click")
		if pick >= 0: marks[pick].k = icon
		return
	match id:
		"h_name": naming = true
		"h_lead": lead = -1 if lead == pick else pick; Kit.sfx("click")
		"h_rub": rub(pick)
		"h_me": mid = flat(main.player.position); Kit.sfx("click")
		"h_pin": pin.on = true; placing = true; pick = -1; Kit.sfx("click")
		"h_unpin": pin.on = false; placing = false; Kit.sfx("click")
		"h_here": placing = false; main.save_t = minf(main.save_t, 6); Kit.sfx("click"); main.play()
		"":
			if not placing: drag_ = "pan" if whole(W, H).has_point(m) else ""
			elif m.distance_to(corner(W, H)) < 22: drag_ = "size"
			elif pinned(W, H).has_point(m): drag_ = "move"
func motion(d: Vector2) -> void:
	var s: Vector2 = main.hud.size; gone += d.length()
	match drag_:
		"pan": if gone > 6.0: mid -= d / z
		"move": var r := pinned(s.x, s.y); r.position += d; pin.r = Rect2(r.position / s, r.size / s)
		"size": var r := pinned(s.x, s.y); r.size = (r.size + d).clamp(Vector2(120, 90), s * 0.8); pin.r = Rect2(r.position / s, r.size / s)
func release(m: Vector2) -> void:
	if drag_ == "pan" and gone <= 6.0:
		pick = near_mark(m)
		if pick < 0: pick = put(world_at(m), icon); naming = pick >= 0
		else: Kit.sfx("click")
	drag_ = ""
func right(m: Vector2) -> void: if not placing: rub(near_mark(m))
func wheel(up: bool) -> void:
	if placing: pin.z = clampf(pin.z * (1.18 if up else 0.85), 0.12, 4.0); return
	var m: Vector2 = main.hud.get_local_mouse_position(); var was := world_at(m); z = clampf(z * (1.18 if up else 0.85), 0.16, 5.0)
	if whole(main.hud.size.x, main.hud.size.y).has_point(m): mid += was - world_at(m)
func key(e: InputEventKey) -> bool:
	if naming and pick >= 0:
		if e.keycode in [KEY_ENTER, KEY_KP_ENTER, KEY_ESCAPE, KEY_TAB]: naming = false
		elif e.keycode == KEY_BACKSPACE: marks[pick].n = marks[pick].n.left(-1)
		elif e.unicode >= 32 and marks[pick].n.length() < 22: marks[pick].n += char(e.unicode)
		return true
	if e.keycode == KEY_ESCAPE and placing: placing = false; return true
	return false
