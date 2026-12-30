class_name Notes extends Control
# Your field notes: a leather notebook. Whatever you learn writes itself in, chapter by chapter, and you can draw and type on every page.
# "Mine" is all blank pages. Every word is SUGGESTED, JC has not looked at them yet.
const INK := [Color(0.16, 0.11, 0.12), Color(0.55, 0.12, 0.12), Color(0.14, 0.24, 0.5), Color(0.2, 0.38, 0.2)]
const PER := 8 # lines on a page
const CHAPTERS := [["contents", "Contents", ""], ["brew", "Brews", "What the cauldron gave me"], ["made", "Made by hand", "Things I have made"], ["spell", "Spells", "Spells I know"], ["beast", "Beasts", "Who else lives here"], ["land", "Places", "Where I have been"], ["water", "Water and sky", "Out of the water, up in the sky"], ["mine", "My own pages", ""]]
const DYE := [Color(0.42, 0.3, 0.22), Color(0.48, 0.2, 0.55), Color(0.72, 0.42, 0.16), Color(0.24, 0.36, 0.72), Color(0.28, 0.5, 0.24), Color(0.66, 0.2, 0.18), Color(0.14, 0.5, 0.56), Color(0.62, 0.5, 0.2)]
const LANDS := {0: "Soft hills, a lake, and one very odd fire", 1: "White sand and warm water", 2: "Wet feet from one end to the other", 3: "Green on top of green", 4: "Grass, and a long view", 5: "The oldest trees I have seen", 6: "Mushrooms the size of houses", 7: "Beans. Only beans", 8: "Pines up to their knees in snow", 9: "The ice holds. Mostly", 10: "Deep and quiet", 11: "The trees are winning", 12: "Small, still and full of reeds", 13: "It goes on and on", 14: "So clear you can count the shells", 15: "Hot sand, and spines", 16: "Everything here burns"}
const RISKY := {"lion": "Dangerous", "troll": "Dangerous", "yeti": "Dangerous", "wiztrap": "Dangerous", "shark": "Dangerous", "squid": "Dangerous", "angler": "Dangerous", "snake": "Dangerous", "sporetail": "Dangerous", "goblin": "Takes things", "eagle": "Do not get too close", "lili": "Not a lily pad"}
var main: Node
var pages := {} # page number, or chapter and page -> {"ink": [[colour, points]], "text": [[position, words]]}. "log" -> what you learned and when
var chapter := "contents"
var spread := 0
var tool := "pen"
var ink := 0
var line := PackedVector2Array()
var on := -1
var caret := {}
var hand := FontVariation.new()
var tick := 0.0
var hots := [] # what can be clicked on the paper itself
var kept := {} # chapter -> its lines, until something new is learned
var widths := {}

func _ready() -> void:
	set_anchors_and_offsets_preset(PRESET_FULL_RECT); mouse_filter = MOUSE_FILTER_IGNORE; visible = false
	hand.base_font = ThemeDB.fallback_font; hand.variation_embolden = -0.55; hand.variation_transform = Transform2D(Vector2(1, 0), Vector2(0.05, 1), Vector2.ZERO)
func book() -> Rect2: return Rect2((size - Vector2(980, 640)) / 2 + Vector2(0, 30), Vector2(980, 640))
func area(side: int) -> Rect2: return Rect2(book().position + Vector2(50 if side == 0 else 516, 48), Vector2(414, 544))
func searching() -> bool: return main.hud.hunt.strip_edges() != ""
func num(side: int) -> Variant: return spread * 2 + side if chapter == "mine" else "%s%d" % [chapter, spread * 2 + side]
func page(n: Variant) -> Dictionary:
	if not pages.has(n): pages[n] = {"ink": [], "text": []}
	return pages[n]

# ---------- learning ----------
func book_of() -> Dictionary: # what was learned -> [day, more about it]
	if not pages.has("log"): pages["log"] = {}
	return pages["log"]
func start(old: bool) -> void: # a new world, or one from before the book wrote itself: that day is not known
	spread = 0; chapter = "contents"; caret = {}; kept = {}
	if old and not pages.has("log"): look_round(-1)
func learn(k: String, more: Variant = "", day := -2) -> void:
	var l := book_of()
	if l.has(k): return
	l[k] = [main.days if day == -2 else day, more]; kept = {}
func look_round(day := -2) -> void:
	for i in main.found: learn("brew:%d" % i, "", day)
	for k in main.magic.known: if Kit.SPELLS.has(k): learn("spell:" + str(k), "", day)
	for k in main.seen: learn("land:%d" % k, "", int(main.seen[k]))
	learn("land:0", "", 0)
	for k in main.hobby.drawn: learn("beast:" + str(k), "", day)
	for k in main.hobby.caught: if Kit.ITEMS.has(k): learn("water:" + str(k), "", day)
	for k in main.hobby.sighted: learn("sky:" + str(k), "", day)
	for k in main.hobby.stars: learn("star:" + str(k), "", day)
	for c in main.sites.state:
		var s: Dictionary = main.sites.state[c]
		if not s.get("found", false) or not main.sites.plans.get(c): continue
		var p: Dictionary = main.sites.plans[c]
		if p.has("town"): learn("place:%s" % [p.town], [Relics.KINDS.square[0], main.sites.where(c)], day)
		elif Relics.KINDS.has(p.kind): learn("place:%s" % [c], [Relics.KINDS[p.kind][0], main.sites.where(c)], day)
	for b in main.herd.all: # you have to have had a good look at it
		if not b.alive or not b.visible or b.position.distance_to(main.player.position) > 15.0: continue
		if not book_of().has("beast:" + b.kind):
			var to: Vector3 = b.mid() - main.player.cam.global_position
			if to.normalized().dot(-main.player.cam.global_basis.z) > 0.8 and main.ray(main.player.cam.global_position, b.mid(), 1 | 4).is_empty(): learn("beast:" + b.kind, "", day)
		if b.tame: learn("tame:" + b.kind, "", day)
func _process(dt: float) -> void:
	if not main or not main.world or main.mode == "title" or main.stopped(): return
	tick -= dt
	if tick <= 0: tick = 1.0; look_round()

# ---------- what stands in it ----------
func about_beast(q: String, l: Dictionary) -> String: # only what you have found out yourself
	var t := []
	if l.has("tame:" + q): t.append("Can be tamed" + (". Loves " + str(Kit.ITEMS[Wild.LOVES[q]][0]).to_lower() if Wild.LOVES.has(q) else (". Loves blueapples" if q == "goohawk" else "")))
	if RISKY.has(q): t.append(RISKY[q])
	if q == "elk": t.append("Lets you ride")
	return ". ".join(t) if t else ("Drawn from life" if main.hobby.drawn.has(q) else "Seen, not drawn yet")
func lines(c: String) -> Array: # [pictures, title, more, day, key, chapter]
	if kept.has(c): return kept[c]
	var out := []; var l := book_of()
	for k in l:
		var a: String = k.get_slice(":", 0); var q: String = k.substr(a.length() + 1); var d: int = l[k][0]; var more: Variant = l[k][1]
		if a == "brew" and c == "brew":
			var r: Array = Kit.RECIPES[int(q)]; var at: String = Craft.home_of(r[2])
			out.append([[Kit.tex("i_" + r[0]), Kit.tex("i_" + r[1]), Kit.tex("i_" + r[2])], Kit.ITEMS[r[2]][0], "%s and %s%s" % [str(Kit.ITEMS[r[0]][0]).capitalize(), str(Kit.ITEMS[r[1]][0]).to_lower(), "" if at == "" else ", at the " + str(Craft.STATIONS[at][0]).to_lower()], d, k, c])
		elif a == "made" and c == "made" and Kit.ITEMS.has(q): out.append([[Kit.tex("i_" + q)], Kit.ITEMS[q][0], str(more), d, k, c])
		elif a == "spell" and c == "spell": out.append([[Kit.ui("s_" + q)], Kit.SPELLS[q][0], Kit.SPELLS[q][3], d, k, c])
		elif a == "beast" and c == "beast": out.append([[main.hobby.pic(q)] if main.hobby.drawn.has(q) else [], Hobby.name_of(q), about_beast(q, l), d, k, c])
		elif a == "land" and c == "land": out.append([[int(q)], Biomes.NAMES[int(q)], LANDS.get(int(q), ""), d, k, c])
		elif a == "place" and c == "land" and more is Array:
			var far := Vector2(more[1].x, more[1].z)
			out.append([[Color(0.36, 0.22, 0.14)], more[0], "%d steps %s of where I fell" % [roundi(far.length() / 10.0) * 10, Hoard.WAYS[int(fposmod(rad_to_deg(atan2(-far.x, -far.y)) + 22.5, 360.0) / 45.0)]], d, k, c])
		elif a == "water" and c == "water": out.append([[Kit.tex("i_" + q)], Kit.ITEMS[q][0], "Caught %d" % main.hobby.caught.get(q, 1), d, k, c])
		elif a in ["sky", "star"] and c == "water": out.append([[Kit.ui("s_star")], q.capitalize(), "Seen through the telescope" if a == "sky" else "I joined up its stars", d, k, c])
	kept[c] = out
	return out
func everything() -> Array:
	var out := []
	for c in CHAPTERS: out += lines(c[0])
	return out
func hits() -> Array: # what the search box finds, your own words included
	var q: String = main.hud.hunt.strip_edges().to_lower(); var out := everything().filter(func(e): return (str(e[1]) + " " + str(e[2])).to_lower().contains(q))
	for n in pages:
		if n is String and n == "log": continue
		for w in pages[n].text:
			if w[1].to_lower().contains(q): out.append([[], "My words, " + ("page %d" % (n + 1) if n is int else "in " + str(chapter_of(n)[1])), w[1].replace("\n", " ").left(90), -1, n, "own"])
	return out
func chapter_of(n: String) -> Array:
	for c in CHAPTERS: if n.begins_with(c[0]): return c
	return CHAPTERS[0]
func last_spread() -> int:
	if searching(): return maxi(0, ceili(hits().size() / float(PER * 2)) - 1)
	if chapter == "mine": return 30
	return 0 if chapter == "contents" else maxi(0, ceili(lines(chapter).size() / float(PER * 2)) - 1)
func go(c: String, s := 0) -> void: drop_caret(); chapter = c; spread = s; on = -1; line = PackedVector2Array(); main.hud.hunt = ""; main.hud.typing = false; Kit.sfx("page")
func find_line(e: Array) -> void:
	if e[5] == "own":
		if e[4] is int: go("mine", e[4] / 2)
		else: var c := chapter_of(e[4]); go(c[0], int(e[4].substr(c[0].length())) / 2)
		return
	var i := 0
	for q in lines(e[5]):
		if q[4] == e[4]: break
		i += 1
	go(e[5], i / (PER * 2))

# ---------- quill and ink ----------
func span(u: int, px: int) -> float:
	var k := u * 64 + px
	if not widths.has(k): widths[k] = hand.get_char_size(u, px).x
	return widths[k]
func wide(t: String, px: int) -> float:
	var w := 0.0
	for i in t.length(): w += span(t.unicode_at(i), px)
	return w
func pen(t: String, at: Vector2, px: int, c: Color, on_: CanvasItem = null) -> void: # a broad nib held at a slant: thick one way, thin the other, and never quite the same twice
	var o: CanvasItem = on_ if on_ else self; var x := at.x; var nib := Vector2(0.062, -0.046) * px; var sd := t.length() * 7
	for i in t.length():
		var u := t.unicode_at(i)
		if u != 32:
			var r := (u * 31 + i * 57 + sd) % 97 / 97.0
			var p := Vector2(x, at.y + (r - 0.5) * px * 0.07); var wet := Color(c, c.a * (0.8 + 0.2 * r))
			for j in 3: o.draw_char(hand, p + nib * (j / 2.0), t[i], px, wet)
		x += span(u, px)
func fold(t: String, room: float, px: int, most: int) -> Array:
	var out := [""]
	for w in t.split(" "):
		var next: String = (str(out[-1]) + " " + w).strip_edges()
		if wide(next, px) > room and out[-1] != "":
			if out.size() >= most: out[-1] += "..."; break
			out.append(w)
		else: out[-1] = next
	return out
func rule(a: Vector2, b: Vector2, c: Color, w := 2.0) -> void: # drawn without a ruler
	var l := PackedVector2Array()
	for i in 13: l.append(a.lerp(b, i / 12.0) + Vector2(0, sin(i * 1.9 + a.y) * 0.9))
	draw_polyline(l, c, w, true)
func wash(p: Vector2, r: float, c: Color, sd: int) -> void: # a little puddle of coloured ink
	var l := PackedVector2Array()
	for i in 14: l.append(p + Vector2.from_angle(i * TAU / 14) * r * (0.9 + 0.1 * sin(i * 1.35 + sd)))
	draw_colored_polygon(l, Color(c, 0.6)); l.append(l[0]); draw_polyline(l, Color(c.darkened(0.45), 0.9), 1.6, true)
func row(e: Array, a: Rect2, i: int) -> void:
	var y := a.position.y + 48.0 + i * 61.0; var x := a.position.x; var r := Rect2(x - 6, y - 4, a.size.x + 8, 57)
	if searching() or chapter == "contents":
		hots.append([r, e])
		if r.has_point(get_local_mouse_position()): draw_rect(r, Color(0.75, 0.55, 0.3, 0.2))
	var pics: Array = e[0]
	if pics.size() == 3:
		for k in 3:
			draw_texture_rect(pics[k], Rect2(x + k * 55, y + 3, 40, 40), false)
			if k < 2: pen("+" if k == 0 else "=", Vector2(x + k * 55 + 40, y + 30), 19, INK[0])
		x += 166
	else:
		var c := Vector2(x + 23, y + 24)
		if pics.is_empty(): wash(c, 17, Color(0.55, 0.42, 0.3), i); pen("?" if e[5] == "beast" else "~", c + Vector2(-5, 8), 22, INK[0])
		elif pics[0] is int: wash(c, 21, InkMap.WASH[pics[0]], i); InkMap.sign_on(self, c + Vector2(0, 8), InkMap.SIGN[pics[0]], 2.0)
		elif pics[0] is Color: InkMap.sign_on(self, c + Vector2(0, 14), "house", 2.4)
		elif pics[0]: draw_texture_rect(pics[0], Rect2(c - Vector2(22, 22), Vector2(44, 44)), false, Color(0.97, 0.93, 0.86) if e[4] is String and not e[4].get_slice(":", 0) in ["spell", "star", "sky"] else Color(0.24, 0.26, 0.52))
		x += 56
	var room: float = a.end.x - x
	pen(fold(e[1], room, 19, 1)[0], Vector2(x, y + 18), 19, INK[0])
	var ls := fold(("" if e[3] < 0 else "Day %d. " % (e[3] + 1)) + str(e[2]), room, 14, 2)
	for k in ls.size(): pen(ls[k], Vector2(x, y + 35 + k * 15), 14, Color(INK[0], 0.75))

func _draw() -> void:
	var b := book(); hots = []
	draw_rect(Rect2(Vector2.ZERO, size), Color(0.02, 0.02, 0.05, 0.5))
	for i in CHAPTERS.size(): # ribbons that stick out of the book
		var c: Array = CHAPTERS[i]; var live: bool = chapter == c[0] and not searching(); var r := Rect2(b.position.x - 116, b.position.y + 74 + i * 45, 136, 36)
		if live or r.has_point(get_local_mouse_position()): r.position.x -= 10; r.size.x += 10
		draw_colored_polygon(PackedVector2Array([r.position, r.position + Vector2(r.size.x, 0), r.end, Vector2(r.position.x, r.end.y), r.position + Vector2(11, 18)]), DYE[i].lightened(0.12 if live else 0.0))
		for y in [3.0, 31.0]: draw_rect(Rect2(r.position + Vector2(6, y), Vector2(r.size.x - 6, 1.5)), Color(1, 1, 1, 0.2))
		draw_string(ThemeDB.fallback_font, r.position + Vector2(18, 23), c[1], HORIZONTAL_ALIGNMENT_LEFT, 108, 14, Color(1, 0.96, 0.86)); hots.append([r, c[0]])
	draw_texture(Kit.ui("notebook"), b.position)
	if searching(): found_()
	elif chapter == "contents": contents()
	elif chapter != "mine": written()
	if searching(): return
	for s in 2: own(s); pen(str(spread * 2 + s + 1), b.position + Vector2(462 if s == 0 else 508, 618), 13, Color(0.3, 0.2, 0.15))
func own(s: int) -> void: # what you put there yourself
	var a := area(s); var n: Variant = num(s); var bare: bool = not pages.has(n) or pages[n].ink.is_empty() and pages[n].text.is_empty()
	if not bare:
		for k in pages[n].ink:
			if k[1].size() == 1: draw_circle(k[1][0] + a.position, 2.2, INK[k[0]])
			else: stroke(k[1], a.position, INK[k[0]])
		for w in pages[n].text: words(w[1], a.position + w[0], INK[w[2]], caret and is_same(caret.w, w))
	elif chapter == "mine" and s == 1 and spread == 0 and line.is_empty(): words("These pages are yours.\nDraw or type anything.", a.position + Vector2(90, 250), Color(0.16, 0.11, 0.12, 0.35), false)
	if on == s and line.size() > 1: stroke(line, a.position, INK[ink])
func stroke(l: PackedVector2Array, at: Vector2, c: Color) -> void:
	if l.size() < 2: return
	draw_polyline(Transform2D(0, at) * l, c, 2.4, true); draw_polyline(Transform2D(0, at + Vector2(0.9, -0.7)) * l, c, 1.8, true)
func words(t: String, at: Vector2, c: Color, live: bool) -> void:
	var y := 0.0; var ls := t.split("\n")
	for i in ls.size():
		pen(ls[i] + ("|" if live and i == ls.size() - 1 and Time.get_ticks_msec() % 900 < 500 else ""), at + Vector2(0, y), 22, c); y += 27
func heading(a: Rect2, t: String) -> void: pen(t, a.position + Vector2(0, 22), 24, INK[0]); rule(a.position + Vector2(0, 32), a.position + Vector2(minf(wide(t, 24) + 24, 410), 32), INK[1])
func spread_out(l: Array) -> void:
	for s in 2: for i in PER:
		var j := (spread * 2 + s) * PER + i
		if j < l.size(): row(l[j], area(s), i)
func written() -> void:
	heading(area(0), chapter_of(chapter)[2]); spread_out(lines(chapter))
	if lines(chapter).is_empty(): words({"brew": "Nothing yet. Put two things\nin a cauldron and see.", "made": "Nothing yet. Benches make\nthings. B builds one.", "spell": "Not a single one yet.\nTry everything.", "beast": "Nobody yet. Go and look."}.get(chapter, "Nothing yet."), area(0).position + Vector2(4, 80), Color(INK[0], 0.6), false)
func contents() -> void:
	var a := area(0); heading(a, "Field notes")
	for i in range(1, CHAPTERS.size()):
		var c: Array = CHAPTERS[i]; var y := a.position.y + 46 + (i - 1) * 52; var r := Rect2(a.position.x - 4, y, 408, 46)
		if r.has_point(get_local_mouse_position()): draw_rect(r, Color(0.75, 0.55, 0.3, 0.2))
		hots.append([r, c[0]]); wash(Vector2(a.position.x + 16, y + 23), 11, DYE[i], i); pen(c[1], Vector2(a.position.x + 42, y + 30), 21, INK[0])
		var n: int = lines(c[0]).size() if c[0] != "mine" else pages.keys().filter(func(k): return k is int and (not pages[k].ink.is_empty() or not pages[k].text.is_empty())).size()
		var x := a.position.x + 52 + wide(c[1], 21)
		while x < a.end.x - 52: draw_circle(Vector2(x, y + 28), 1.0, Color(INK[0], 0.55)); x += 8.0
		pen(str(n), Vector2(a.end.x - 40, y + 30), 21, INK[1])
	var b := area(1); heading(b, "The latest")
	var l := everything(); var at := {}; var j := 0
	for k in book_of(): at[k] = j; j += 1
	l.sort_custom(func(x, y): return at[x[4]] > at[y[4]])
	for i in mini(PER, l.size()): row(l[i], b, i)
func found_() -> void:
	var l := hits(); spread = mini(spread, last_spread()); heading(area(0), "%d found" % l.size()); spread_out(l)
	if l.is_empty(): words("Not in here. Not yet, anyway.", area(0).position + Vector2(4, 80), Color(INK[0], 0.6), false)

# ---------- your hands ----------
func flip(d: int) -> void:
	drop_caret(); var i := CHAPTERS.find(chapter_of(chapter))
	if not searching() and spread + d > last_spread(): # on to the next chapter
		if i < CHAPTERS.size() - 1: go(CHAPTERS[i + 1][0])
	elif not searching() and spread + d < 0:
		if i > 0: go(CHAPTERS[i - 1][0]); spread = last_spread()
	else: spread = clampi(spread + d, 0, last_spread()); Kit.sfx("page")
func drop_caret() -> void:
	if caret and caret.w[1].strip_edges() == "": caret.p.text.erase(caret.w)
	caret = {}
func press(m: Vector2, down: bool) -> void:
	if not down:
		if on >= 0 and line.size() > 0: page(num(on)).ink.append([ink, line.duplicate()])
		on = -1; line = PackedVector2Array(); return
	for h in hots:
		if not h[0].has_point(m) or h[1] is String and h[1] == chapter and not searching(): continue
		if h[1] is String: go(h[1])
		else: find_line(h[1])
		return
	if searching(): return
	for s in 2:
		if area(s).grow(8).has_point(m):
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
	p.text = p.text.filter(func(w): return not Rect2(w[0] - Vector2(4, 20), Vector2(wide(w[1].split("\n")[0], 22) + 8, 28)).has_point(at))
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
		if wide(last, 22) > area(0).size.x - w[0].x: # wrap at the last space
			var cut: int = w[1].rfind(" ")
			w[1] = w[1].left(cut) + "\n" + w[1].substr(cut + 1) if cut > w[1].rfind("\n") else w[1] + "\n"
	return true
