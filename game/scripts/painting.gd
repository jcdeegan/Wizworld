class_name Painting extends RefCounted
# Painting at an easel: a small canvas, a few brushes, and pictures that hang in the same frames as your photographs.
# Every name and sentence is SUGGESTED, JC has not looked at them yet.
const SIZE := Vector2i(96, 72)
const LINEN := Color(0.93, 0.9, 0.82)
const COLOURS := ["1c1a26", "4a4658", "8d8a99", "f5f1e6", "5b2a22", "96512c", "cf8c4e", "f0cfa0", "7a1626", "c8322f", "ee7a3a", "f6c945", "1f4a33", "3f8a3f", "9cc94e", "2f8f8a", "1d2f63", "2f62b8", "6fb7e8", "bfe6f2", "472a6e", "8a4bb0", "d77fc0", "f7c0cf"]
const GOLD := "e8b93c" # once you own gold paint
const BRUSHES := [1, 3, 6, 11]
const TOOLS := [["brush", "Brush"], ["dry", "Dry brush"], ["fill", "Fill"]]
var main: Node
var im: Image
var tex: ImageTexture
var easel := {}
var spare: Image # what was on an easel that you took down
var tool := "brush"
var size_ := 1
var col := Color("c8322f")
var down := false
var last := Vector2.ZERO
var undo: Array[Image] = []
var under := 0 # a photograph to paint over
var wipe := false
var dirty := false
var tick := 0

func blank() -> Image: var i := Image.create_empty(SIZE.x, SIZE.y, false, Image.FORMAT_RGB8); i.fill(LINEN); return i
func sit(t: Dictionary) -> void:
	easel = t; undo.clear(); wipe = false; under = 0; down = false; dirty = false
	im = opened(t.art) if t.has("art") else (spare.duplicate() if spare else blank())
	spare = null; tex = ImageTexture.create_from_image(big(im)); main.open("paint")
static func opened(b: PackedByteArray) -> Image: var i := Image.new(); i.load_webp_from_buffer(b); i.convert(Image.FORMAT_RGB8); return i
static func big(i: Image) -> Image: var o := i.duplicate() as Image; o.resize(SIZE.x * 6, SIZE.y * 6, Image.INTERPOLATE_NEAREST); return o # so the edges stay sharp
func keep() -> void: # the easel remembers
	if not im or easel.is_empty(): return
	easel.art = im.save_webp_to_buffer(false); dress(easel)
func leave() -> void: keep(); down = false; main.play()
func dress(t: Dictionary) -> void: # what you see on the easel from across the room
	if not is_instance_valid(t.node): return
	var old: Node = t.node.get_node_or_null("art")
	if old: old.name = "gone"; old.queue_free()
	if not t.has("art"): return
	var quad := QuadMesh.new(); quad.size = Vector2(0.88, 0.66)
	var n := MeshInstance3D.new(); n.name = "art"; n.mesh = quad; n.rotation.x = -0.15; n.position = Vector3(0, 1.08, 0.075) + Basis(Vector3.RIGHT, -0.15) * Vector3(0, 0, 0.024)
	var s := ShaderMaterial.new(); s.shader = Kit.solid; s.set_shader_parameter("tex", ImageTexture.create_from_image(opened(t.art))); s.set_shader_parameter("glow", 0.08); n.material_override = s
	t.node.add_child(n)
func dropped(t: Dictionary) -> void: if t.has("art"): spare = opened(t.art) # taken down. The next easel gets it

# ---------- paint ----------
func board(h: Hud) -> Rect2: var k := 6.6; var s := Vector2(SIZE) * k; return Rect2(Vector2(h.size.x / 2 - 455, h.size.y / 2 - s.y / 2), s)
func on(m: Vector2) -> Vector2: var b := board(main.hud); return (m - b.position) / b.size * Vector2(SIZE)
func dot(p: Vector2) -> void:
	var r: float = BRUSHES[size_] / 2.0
	for y in range(floori(p.y - r), ceili(p.y + r) + 1):
		for x in range(floori(p.x - r), ceili(p.x + r) + 1):
			if x < 0 or y < 0 or x >= SIZE.x or y >= SIZE.y: continue
			if BRUSHES[size_] == 1:
				if Vector2i(x, y) != Vector2i(p.floor()): continue
			elif Vector2(x + 0.5, y + 0.5).distance_to(p) > r: continue
			if tool == "dry" and (x + y * 3) % 4 > 1: continue # half the cloth shows through
			im.set_pixel(x, y, col)
func stroke(a: Vector2, b: Vector2) -> void:
	var n := maxi(1, ceili(a.distance_to(b) * 1.5))
	for i in n + 1: dot(a.lerp(b, float(i) / n))
	dirty = true
	tick += 1; if tick % 9 == 1: Kit.sfx("scribble", -20, randf_range(0.5, 0.65))
func fill(p: Vector2i) -> void:
	if not Rect2i(Vector2i.ZERO, SIZE).has_point(p): return
	var was := im.get_pixelv(p)
	var to := im.duplicate() as Image; to.set_pixelv(p, col); if to.get_pixelv(p) == was: return
	im.set_pixelv(p, col)
	var l: Array[Vector2i] = [p]
	while l:
		var q: Vector2i = l.pop_back()
		for d in [Vector2i.LEFT, Vector2i.RIGHT, Vector2i.UP, Vector2i.DOWN]:
			var z: Vector2i = q + d
			if z.x < 0 or z.y < 0 or z.x >= SIZE.x or z.y >= SIZE.y or im.get_pixelv(z) != was: continue
			im.set_pixelv(z, col); l.append(z)
	dirty = true; Kit.sfx("plop", -8, 0.8)
func note() -> void: undo.append(im.duplicate()); if undo.size() > 24: undo.pop_front()
func back() -> void: if undo: im = undo.pop_back(); dirty = true; down = false; Kit.sfx("page", -8, 1.3)
func suck(m: Vector2) -> void: # right click takes a colour off the canvas
	if board(main.hud).has_point(m): col = im.get_pixelv(Vector2i(on(m))); Kit.sfx("click", -4, 1.4)

func press(id: String, m: Vector2) -> void:
	if id == "" and board(main.hud).has_point(m):
		note(); wipe = false
		if tool == "fill": fill(Vector2i(on(m)))
		else: down = true; last = on(m); stroke(last, last)
		return
	if id == "p_wipe":
		if not wipe: wipe = true; return
		note(); im.fill(LINEN); dirty = true; Kit.sfx("page", 0, 0.7)
	wipe = false
	if id.begins_with("p_col_"): col = Color(id.trim_prefix("p_col_")); Kit.sfx("click", -6, 1.2)
	elif id.begins_with("p_size_"): size_ = int(id.right(1)); Kit.sfx("click")
	elif id.begins_with("p_tool_"): tool = id.trim_prefix("p_tool_"); Kit.sfx("click")
	elif id == "p_undo": back()
	elif id == "p_under": under = next_under(); Kit.sfx("page")
	elif id == "p_done": done()
func next_under() -> int: # through your photographs, and then nothing again
	var l: Array = main.photo.shown().filter(func(q): return not q.raw and not q.get("art", false))
	for i in l.size(): if l[i].i == under: return l[i + 1].i if i + 1 < l.size() else 0
	return l[0].i if l else 0
func move(m: Vector2) -> void: if down: var p := on(m); stroke(last, p); last = p
func up() -> void: down = false
func wheel(up_: bool) -> void: size_ = clampi(size_ + (1 if up_ else -1), 0, BRUSHES.size() - 1)
func done() -> void:
	var p: Photo = main.photo
	if p.shown().size() >= Photo.MOST: main.say("The album is full. Throw a few away (P)"); Kit.sfx("nope", -8); return
	var at: Vector3 = main.player.position
	p.album.append({"i": p.next_id, "img": im.save_webp_to_buffer(false), "raw": false, "lens": "easel", "at": at, "day": main.days, "clock": main.clock, "land": main.land.biome(at.x, at.z), "spot": "", "who": [], "art": true})
	p.chosen = p.next_id; p.next_id += 1
	easel.erase("art"); dress(easel); im = null
	Kit.sfx("twinkle", -4); p.open_album(p.chosen)

func draw(h: Hud, W: float, H: float) -> void:
	if not im: return
	if dirty: tex.update(big(im)); dirty = false
	h.veil(Color(0.06, 0.03, 0.02, 0.55))
	var b := board(h)
	h.draw_rect(b.grow(26), Color(0.33, 0.2, 0.12)); h.draw_rect(b.grow(26), Color(0.55, 0.36, 0.22), false, 3); h.draw_rect(b.grow(6), Color(0.16, 0.1, 0.07))
	h.draw_texture_rect(tex, b, false)
	if under and main.photo.by_id(under): h.draw_texture_rect(main.photo.tex_of(under), b, false, Color(1, 1, 1, 0.33))
	var m := h.get_local_mouse_position()
	if b.has_point(m):
		var k := b.size.x / SIZE.x
		if tool == "fill": h.draw_circle(m, 5, col); h.draw_arc(m, 6, 0, TAU, 12, Color.WHITE, 1.5)
		else: h.draw_arc(m, maxf(BRUSHES[size_] * k / 2, 4), 0, TAU, 20, Color.BLACK, 3); h.draw_arc(m, maxf(BRUSHES[size_] * k / 2, 4), 0, TAU, 20, Color.WHITE, 1.5)
	var x := b.end.x + 60
	var y := b.position.y - 6
	var pal := Rect2(x - 18, y - 20, 300, 270) # the wooden palette
	h.pane(Rect2(pal.position.x - 14, b.position.y - 26, pal.size.x + 28, b.size.y + 52), 1, 28); h.box_(pal, Color(0.62, 0.42, 0.26), Color(0.42, 0.26, 0.15), 30, 4)
	var l := COLOURS.duplicate(); if main.count("goldpaint") > 0: l.append(GOLD)
	for i in l.size():
		var c := Color(l[i]); var p := Vector2(x + 14 + (i % 6) * 47, y + 10 + i / 6 * 46)
		var o := h.over(p, 19); var r := 18.0 + (3 if o else 0)
		h.draw_circle(p + Vector2(1.5, 2.5), r, Color(0.25, 0.15, 0.08, 0.5)); h.draw_circle(p, r, c); h.draw_circle(p - Vector2(r, r) * 0.3, r * 0.22, c.lerp(Color.WHITE, 0.55))
		if c.is_equal_approx(Color(col.r, col.g, col.b)): h.draw_arc(p, r + 3, 0, TAU, 20, Color.WHITE, 3)
		h.hots.append(["p_col_" + l[i], p, 20.0])
	h.draw_rect(Rect2(pal.end.x - 74, pal.end.y - 48, 58, 34), col); h.draw_rect(Rect2(pal.end.x - 74, pal.end.y - 48, 58, 34), Color.WHITE, false, 2) # what is on the brush
	y = pal.end.y + 34
	for i in 4:
		var p := Vector2(x + 14 + i * 66, y); var o := h.over(p, 26)
		h.draw_circle(p, 27, Color(1, 0.9, 0.55) if size_ == i else (Color(0.5, 0.55, 0.75) if o else Color(0.2, 0.24, 0.4))); h.draw_circle(p, 24, Color(0.1, 0.12, 0.22)); h.draw_circle(p, [2.5, 6.0, 11.0, 17.0][i], col); h.hots.append(["p_size_%d" % i, p, 26.0])
	y += 42
	for i in 3: h.cap("p_tool_" + TOOLS[i][0], Rect2(x - 18 + i * 101, y, 98, 38), TOOLS[i][1], 15, tool == TOOLS[i][0])
	y += 52
	h.cap("p_undo", Rect2(x - 18, y, 98, 38), "Undo", 15, false); h.cap("p_wipe", Rect2(x + 83, y, 199, 38), "Paint over it all?" if wipe else "Start again", 15)
	y += 46
	if next_under() or under: h.cap("p_under", Rect2(x - 18, y, 300, 38), "Trace: " + main.photo.title(main.photo.by_id(under)).left(22) if under else "Trace a photograph", 15, under > 0)
	h.cap("p_done", Rect2(x - 18, b.end.y - 24, 300, 46), "Finish it", 19, true)
	h.glass("h_close", b.position + Vector2(-24, -24), 19, "red", "s_remove")
	h.text("Right click takes a color from the canvas. Wheel changes the brush. Z undoes", Vector2(b.get_center().x, b.end.y + 50), 15, Color(0.92, 0.88, 0.78))
