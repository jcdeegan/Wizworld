class_name Notes extends Control
# Your field notes: a leather notebook. Discoveries write themselves; every other page is yours to draw and type on.
const INK := [Color(0.16, 0.11, 0.12), Color(0.55, 0.12, 0.12), Color(0.14, 0.24, 0.5), Color(0.2, 0.38, 0.2)]
const PER := 9
var main: Node
var pages := {} # page number -> {"ink": [[colour, points]], "text": [[position, words]]}
var spread := 0
var tool := "pen"
var ink := 0
var line := PackedVector2Array()
var on := -1
var caret := {}
var hand := FontVariation.new()

func _ready() -> void:
	set_anchors_and_offsets_preset(PRESET_FULL_RECT); mouse_filter = MOUSE_FILTER_IGNORE; visible = false
	hand.base_font = ThemeDB.fallback_font; hand.variation_transform = Transform2D(Vector2(1, 0), Vector2(0.18, 1), Vector2.ZERO)
func auto_spreads() -> int: return maxi(1, ceili(maxi(main.found.size(), 1) / float(PER)))
func book() -> Rect2: return Rect2((size - Vector2(980, 640)) / 2 + Vector2(0, 30), Vector2(980, 640))
func area(side: int) -> Rect2: return Rect2(book().position + Vector2(50 if side == 0 else 516, 48), Vector2(414, 544))
func blank(side: int) -> bool: return side == 1 or spread >= auto_spreads()
func num(side: int) -> int: return spread * 2 + side
func make_room(at: int) -> void: # discoveries need one more spread, so your own pages move along
	var out := {}
	for n in pages: out[n if n < at * 2 else n + 2] = pages[n]
	pages = out; caret = {}
	if spread >= at: spread += 1
func page(n: int) -> Dictionary:
	if not pages.has(n): pages[n] = {"ink": [], "text": []}
	return pages[n]

func _draw() -> void:
	var b := book()
	draw_rect(Rect2(Vector2.ZERO, size), Color(0.02, 0.02, 0.05, 0.5))
	draw_texture(Kit.ui("notebook"), b.position)
	for s in 2:
		var a := area(s)
		if not blank(s): discoveries(a); continue
		var p := page(num(s))
		for k in p.ink:
			if k[1].size() > 1:
				var q := PackedVector2Array()
				for v in k[1]: q.append(v + a.position)
				draw_polyline(q, INK[k[0]], 3.0, true)
			elif k[1].size() == 1: draw_circle(k[1][0] + a.position, 2.2, INK[k[0]])
		for w in p.text: words(w[1], a.position + w[0], INK[w[2]], caret and is_same(caret.w, w))
		if s == 1 and spread == 0 and p.ink.is_empty() and p.text.is_empty() and line.is_empty(): words("This page is yours.\nDraw or type anything.", a.position + Vector2(90, 250), Color(0.16, 0.11, 0.12, 0.35), false)
		if on == s and line.size() > 1:
			var q := PackedVector2Array()
			for v in line: q.append(v + a.position)
			draw_polyline(q, INK[ink], 3.0, true)
	draw_string(hand, b.position + Vector2(440, 618), str(num(0) + 1), HORIZONTAL_ALIGNMENT_RIGHT, 40, 13, Color(0.3, 0.2, 0.15)); draw_string(hand, b.position + Vector2(504, 618), str(num(1) + 1), HORIZONTAL_ALIGNMENT_LEFT, 40, 13, Color(0.3, 0.2, 0.15))
func words(t: String, at: Vector2, c: Color, live: bool) -> void:
	var y := 0.0
	var ls := t.split("\n")
	for i in ls.size():
		var show := ls[i] + ("|" if live and i == ls.size() - 1 and Time.get_ticks_msec() % 900 < 500 else "")
		draw_string(hand, at + Vector2(0, y), show, HORIZONTAL_ALIGNMENT_LEFT, -1, 22, c); y += 27
func discoveries(a: Rect2) -> void:
	draw_string(hand, a.position + Vector2(0, 22), "What the cauldron gave me", HORIZONTAL_ALIGNMENT_LEFT, -1, 24, INK[0])
	draw_line(a.position + Vector2(0, 32), a.position + Vector2(300, 34), INK[1], 2.0, true)
	var ls: Array = main.found.slice(spread * PER, spread * PER + PER)
	if ls.is_empty(): words("Nothing yet. Put two things\nin a cauldron and see.", a.position + Vector2(4, 74), Color(INK[0], 0.6), false)
	for i in ls.size():
		var r: Array = Kit.RECIPES[ls[i]]
		var y := 46.0 + i * 54
		for k in 3:
			draw_texture_rect(Kit.tex("i_" + r[k]), Rect2(a.position + Vector2(k * 68, y), Vector2(44, 44)), false)
			if k < 2: draw_string(hand, a.position + Vector2(k * 68 + 47, y + 32), "+" if k == 0 else "=", HORIZONTAL_ALIGNMENT_LEFT, -1, 24, INK[0])
		draw_string(hand, a.position + Vector2(190, y + 30), Kit.ITEMS[r[2]][0], HORIZONTAL_ALIGNMENT_LEFT, 224, 20, INK[0])

func flip(d: int) -> void:
	drop_caret(); spread = clampi(spread + d, 0, 30); Kit.sfx("page")
func drop_caret() -> void:
	if caret and caret.w[1].strip_edges() == "": caret.p.text.erase(caret.w)
	caret = {}
func press(m: Vector2, down: bool) -> void:
	if not down:
		if on >= 0 and line.size() > 0: page(num(on)).ink.append([ink, line.duplicate()])
		on = -1; line = PackedVector2Array(); return
	for s in 2:
		if blank(s) and area(s).grow(8).has_point(m):
			var at := m - area(s).position
			if tool == "pen": drop_caret(); on = s; line = PackedVector2Array([at])
			elif tool == "eraser": drop_caret(); on = s; rub(s, at)
			else:
				drop_caret()
				var p := page(num(s))
				for w in p.text:
					if Rect2(w[0] - Vector2(6, 24), Vector2(300, 32 + 27 * w[1].count("\n"))).has_point(at): caret = {"p": p, "w": w}; return
				var w := [at, "", ink]
				p.text.append(w); caret = {"p": p, "w": w}
			return
func rub(s: int, at: Vector2) -> void:
	var p := page(num(s))
	p.ink = p.ink.filter(func(k): return not Array(k[1]).any(func(v): return v.distance_to(at) < 13))
	p.text = p.text.filter(func(w): return not Rect2(w[0] - Vector2(4, 20), Vector2(hand.get_string_size(w[1].split("\n")[0], 0, -1, 22).x + 8, 28)).has_point(at))
func motion(m: Vector2) -> void:
	if on < 0: return
	var a := area(on)
	var at := (m - a.position).clamp(Vector2(-8, -8), a.size + Vector2(8, 8))
	if tool == "eraser": rub(on, at)
	elif line.is_empty() or line[-1].distance_to(at) > 2.0: line.append(at)
func key(e: InputEventKey) -> bool: # true when typing used the key
	if not caret: return false
	var w: Array = caret.w
	if e.keycode == KEY_ESCAPE: drop_caret()
	elif e.keycode == KEY_BACKSPACE: w[1] = w[1].left(-1)
	elif e.keycode in [KEY_ENTER, KEY_KP_ENTER]: w[1] += "\n"
	elif e.unicode >= 32:
		w[1] += char(e.unicode)
		var last: String = w[1].split("\n")[-1]
		if hand.get_string_size(last, 0, -1, 22).x > area(0).size.x - w[0].x: # wrap at the last space
			var cut: int = w[1].rfind(" ")
			w[1] = w[1].left(cut) + "\n" + w[1].substr(cut + 1) if cut > w[1].rfind("\n") else w[1] + "\n"
	return true
