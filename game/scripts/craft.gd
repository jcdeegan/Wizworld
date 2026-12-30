class_name Craft extends Node3D
# Stations for plain work: wood, stone, steel, hobbies and cameras. The cauldron keeps the magic.
# Also what steel is good for: swords, better tools and bridges. Every name and sentence is SUGGESTED, JC has not looked at them yet.
const STATIONS := { # name, what it costs to build, what it is for
	"woodbench": ["Woodbench", {"wood": 10}, "Furniture, rope and torches"],
	"stonecutter": ["Stonecutter", {"stone": 10, "wood": 3}, "Brick, seats and lamps of stone"],
	"hobbytable": ["Hobby Table", {"wood": 8, "fiber": 4}, "Hand tools, dyes, paints and curiosities"],
	"camerabench": ["Camera Bench", {"wood": 8, "brick": 4, "jar": 2}, "Cameras, lenses and film"],
	"forge": ["Forge", {"stone": 20, "brick": 14, "trolltooth": 2, "sunscale": 1}, "Steel, and what steel becomes"]}
const ORDER := ["cauldron", "woodbench", "stonecutter", "hobbytable", "camerabench", "forge"]
# Old recipes that are not magic. They keep their place in Kit.RECIPES, so what you wrote down stays written down
const MOVED := {
	"woodbench": ["torch", "rope", "chair", "table", "barrel", "bench", "bed", "trunk", "jarshelf", "perch", "rug", "bluerug", "furrug", "manerug", "crate", "desk", "potiontable", "quillpost", "toadstool", "fishrack", "scarebeast", "plot", "fursofa", "furbed", "banner", "bluebanner", "boneseat", "sharkjaw", "campfire"],
	"stonecutter": ["brick", "stone", "stoneseat", "statue", "pot", "potted", "firebowl", "blankrune", "toothpost", "stonelamp", "littletree", "beanpot", "eaglestatue"],
	"hobbytable": ["rod", "rake", "hammer", "wrench", "sketchbook", "telescope", "clearlens", "candle", "ribbon", "hourglass", "chime", "reddye", "bluedye", "yellowdye", "whitedye", "greendye", "purpledye", "orangedye", "blackdye",
		"redpaint", "bluepaint", "greenpaint", "blackpaint", "whitepaint", "purplepaint", "yellowpaint", "pinkpaint", "tealpaint", "brownpaint", "greypaint", "orangepaint"]}
const MORE := { # what comes out, how many, what goes in
	"forge": [["charcoal", 2, {"wood": 3}], ["steel", 2, {"ironstone": 3, "charcoal": 2}], ["steelsword", 1, {"steel": 6, "wood": 2, "rope": 1}], ["steelhammer", 1, {"steel": 5, "wood": 2}], ["steelrake", 1, {"steel": 4, "wood": 2}], ["steelspan", 2, {"steel": 2}], ["steellamp", 1, {"steel": 2, "jar": 1, "torch": 1}], ["steelgate", 1, {"steel": 3}], ["steelchair", 1, {"steel": 2, "wood": 1}], ["shipbell", 1, {"steel": 3}]],
	"camerabench": [["camera", 1, {"wood": 4, "jar": 1, "brick": 1}], ["film", 6, {"fiber": 2, "ash": 1}], ["lensglass", 2, {"jar": 1, "sand": 2}], ["frame", 2, {"wood": 2}],
		["tapelens", 1, {"lensglass": 1, "ink": 1, "ribbon": 1}], ["flashlens", 1, {"lensglass": 1, "glowstone": 1}], ["reellens", 1, {"lensglass": 1, "nectar": 1}], ["fliplens", 1, {"lensglass": 1, "shell": 1}], ["greenlens", 1, {"lensglass": 1, "greenbean": 2}], ["instantlens", 1, {"lensglass": 1, "whitepaint": 1}], ["tinlens", 1, {"lensglass": 1, "ash": 2}],
		["farglass", 1, {"lensglass": 2, "bone": 1}], ["softshutter", 1, {"lensglass": 1, "blackmane": 1}]],
	"stonecutter": [["pathstone", 8, {"stone": 2}], ["stonefence", 4, {"stone": 5}], ["checkfloor", 4, {"stone": 2, "ash": 1}], ["swirlfloor", 4, {"stone": 2, "clay": 1}]],
	"hobbytable": [["hanglamp", 1, {"torch": 1, "stone": 1, "rope": 1}], ["lightstring", 3, {"rope": 2, "glowcap": 2}], ["ivycutting", 2, {"fiber": 3, "berry": 1}], ["herringfloor", 4, {"wood": 3}],
		["leafpaper", 4, {"fiber": 3, "greendye": 1}], ["starpaper", 4, {"fiber": 3, "bluedye": 1}], ["stripepaper", 4, {"fiber": 3, "reddye": 1}],
		["roseglass", 1, {"jar": 1, "redflower": 1, "blueflower": 1}], ["moonglass", 1, {"jar": 1, "moonbell": 1}], ["sunglass", 1, {"jar": 1, "yellowflower": 2}], ["inkmap", 1, {"fiber": 4, "berry": 3}], ["broom", 1, {"wood": 4, "fiber": 6, "rope": 1, "crystal": 1}]]}
const SPANS := {"woodspan": 8.0, "steelspan": 40.0} # how far each can reach
const MODELS := ["woodbench", "stonecutter", "hobbytable", "camerabench", "forge", "swordrack", "steellamp", "steelgate", "steelchair", "bookshelf", "birdhouse", "wardrobe", "grandbed", "longtable", "throne"]
const SWORDS := {"steelsword": 26.0, "embersword": 32.0, "frostsword": 24.0, "stormsword": 26.0, "tyranthorn": 40.0}
var main: Node
var at_ := {} # the station you are standing at
var kind := "woodbench"
var pick := 0
var roll := 0
var last_bolt := -9.0
var lists := {}

static func about(k: String) -> Array: return STATIONS.get(k, ["Cauldron", {"stone": 5}, "Magic. Throw two things in and see"])
func has_for(k: String) -> bool: return about(k)[1].keys().all(func(q): return main.count(q) >= about(k)[1][q])
static func home_of(k: String) -> String: # where this is made. Nothing: in the cauldron
	for s in MOVED:
		if k in MOVED[s]: return s
	return ""
func list(s: String) -> Array: # [what, how many, what goes in, which recipe in the notes or -1]
	if lists.has(s): return lists[s]
	var out := []
	for k in MOVED.get(s, []):
		for i in Kit.RECIPES.size():
			var r: Array = Kit.RECIPES[i]
			if r[2] == k: out.append([k, r[3], {r[0]: 2} if r[0] == r[1] else {r[0]: 1, r[1]: 1}, i])
	for r in MORE.get(s, []): out.append([r[0], r[1], r[2], -1])
	lists[s] = out
	return out
# ---------- the woodbench: a grid that grows ----------
const LETTERS := {"w": "wood", "r": "rope", "f": "fiber", "s": "stone", "t": "steel", "u": "furrug", "q": "beanquill", "c": "crystal", "b": "bone"}
const PLANS := [ # what, how many, and how it lies in the grid
	["frame", 4, ["ww", "ww"]], ["arrow", 4, ["s", "w", "f"]], ["arrow", 8, ["s", "w", "q"]], ["bow", 1, ["wr ", "w r", "wr "]], ["spear", 1, ["  s", " w ", "w  "]], ["woodspan", 4, ["r r", "www", "r r"]], ["swordrack", 1, ["w w", "www", "w w"]],
	["bookshelf", 1, ["www", "fff", "www"]], ["birdhouse", 1, [" w ", "wfw", "www"]], ["wardrobe", 1, ["wwww", "w  w", "w  w", "wwww"]], ["grandbed", 1, ["wrrw", "wuuw", "wuuw", "wwww"]],
	["longtable", 1, ["wwwww", "w w w", "w   w"]], ["throne", 1, ["w c w", "ww ww", "wuuuw", "wwwww", "w   w"]], ["fence", 6, ["w w", "www"]], ["stable", 1, ["wwwww", "wrwrw", "wfffw"]], ["fencegate", 1, ["www", "www"]], ["glider", 1, ["  w  ", " www ", "wfwfw", "f r f", "  w  "]]]
const GROW := {3: {"wood": 12, "rope": 2}, 4: {"wood": 24, "rope": 4, "trolltooth": 1}, 5: {"wood": 30, "steel": 4}}
var side := 2 # how many squares across
var cells := []
var held := "" # what you are laying out
var brush := 0 # 1 laying, 2 taking up
var book := 0
var stock := 0
func pack() -> Dictionary: return {"side": side}
func unpack(s: Dictionary) -> void: side = s.get("side", 2)
func plan_size(p: Array) -> int: return maxi(p[2].size(), p[2].reduce(func(a, r): return maxi(a, r.length()), 0))
func wipe() -> void: cells = []; cells.resize(25); cells.fill("")
func laid(k: String) -> int: return cells.count(k)
func shape() -> Array: # what lies there, without the empty rows and columns round it
	var x0 := 9; var x1 := -1; var y0 := 9; var y1 := -1
	for i in 25:
		if cells[i] != "": x0 = mini(x0, i % 5); x1 = maxi(x1, i % 5); y0 = mini(y0, i / 5); y1 = maxi(y1, i / 5)
	var out := []
	for y in range(y0, y1 + 1): out.append(range(x0, x1 + 1).map(func(x): return cells[y * 5 + x]))
	return out
static func rows_of(p: Array) -> Array: return p[2].map(func(r): return Array(r.split("")).map(func(q): return LETTERS.get(q, "")))
func result() -> Array: # [what, how many, which recipe in the notes or -1]
	var n := cells.filter(func(q): return q != "")
	if n.size() == 2:
		var i := Kit.recipe(n[0], n[1])
		if i >= 0 and home_of(Kit.RECIPES[i][2]) == "woodbench": return [Kit.RECIPES[i][2], Kit.RECIPES[i][3], i]
	if n.is_empty(): return []
	var s := shape()
	var flip := s.map(func(r): var q: Array = r.duplicate(); q.reverse(); return q)
	for p in PLANS:
		var want := rows_of(p)
		if s == want or flip == want: return [p[0], p[1], -1]
	return []
func pages() -> Array: # the book: [what, how many, rows, recipe]
	var out := []
	for i in Kit.RECIPES.size():
		var r: Array = Kit.RECIPES[i]
		if home_of(r[2]) == "woodbench": out.append([r[2], r[3], [[r[0], r[1]]], i])
	for p in PLANS: out.append([p[0], p[1], rows_of(p), -1])
	out.sort_custom(func(a, b): return a[2].size() * 10 + (0 if a[3] >= 0 else 100) < b[2].size() * 10 + (0 if b[3] >= 0 else 100))
	return out
static func big(rows: Array) -> int: return maxi(rows.size(), rows[0].size())
static func needs(rows: Array) -> Dictionary:
	var d := {}
	for r in rows: for k in r: if k != "": d[k] = d.get(k, 0) + 1
	return d
func lay_out(rows: Array) -> bool:
	if big(rows) > side: main.say("Your grid is too small for that"); Kit.sfx("nope", -6); return false
	var d := needs(rows)
	if not d.keys().all(func(k): return main.count(k) >= d[k]): Kit.sfx("nope", -6); return false
	wipe()
	for y in rows.size(): for x in rows[y].size(): cells[y * 5 + x] = rows[y][x]
	Kit.sfx("pick", -6); return true
func build_it(times := 1) -> bool:
	var n := 0
	while n < times:
		var r := result()
		if r.is_empty(): break
		var d := needs([cells])
		if not d.keys().all(func(k): return main.count(k) >= d[k]): break
		for k in d: main.give(k, -d[k], false)
		main.give(r[0], r[1], false); n += 1; wrote(r[0], d)
		if r[2] >= 0 and not main.found.has(r[2]):
			main.found.append(r[2])
	for i in 25: # you cannot lay out what you no longer have
		if cells[i] != "" and laid(cells[i]) > main.count(cells[i]): cells[i] = ""
	if n == 0: Kit.sfx("nope", -6); return false
	Kit.sfx("saw", -2)
	if is_instance_valid(at_.get("node")): main.magic.burst(at_.node.global_position + Vector3(0, 1.1, 0), Color(0.9, 0.75, 0.5), 14, 3)
	return true
func wrote(k: String, d: Dictionary) -> void: main.notes.learn("made:" + k, "%s, at the %s" % [", ".join(d.keys().map(func(q): return "%d %s" % [d[q], str(Kit.ITEMS[q][0]).to_lower()])), str(STATIONS[kind][0]).to_lower()]) # into the field notes
func grow_grid() -> void:
	var d: Dictionary = GROW[side + 1]
	if not d.keys().all(func(k): return main.count(k) >= d[k]): Kit.sfx("nope", -6); return
	for k in d: main.give(k, -d[k], false)
	side += 1; Kit.sfx("learn")
func cell_at(m: Vector2) -> int:
	var q := (m - grid_from) / grid_step
	return int(q.y) * 5 + int(q.x) if q.x >= 0 and q.y >= 0 and q.x < side and q.y < side else -1
func touch(i: int) -> void: # lay one, or take one up
	if i < 0: return
	if brush == 2: if cells[i] != "": cells[i] = ""; Kit.sfx("pick", -12, 0.8)
	if brush == 1 and held != "" and cells[i] != held:
		if laid(held) >= main.count(held): return
		cells[i] = held; Kit.sfx("pick", -10, 1.2)
var grid_from := Vector2.ZERO
var grid_step := 60.0
func draw_grid(h: Hud, W: float, H: float) -> void:
	if not is_instance_valid(at_.get("node")): main.play(); return
	if cells.is_empty(): wipe()
	h.veil(Color(0.08, 0.04, 0.01, 0.5))
	var tall := H - 60
	var a := Rect2(W / 2 - 606, 30, 306, tall)
	var m := Rect2(W / 2 - 312, 30, 500, tall)
	var b := Rect2(W / 2 + 176, 30, 430, tall)
	h.pane(a, 0); h.pane(m, 2); h.pane(b, 0)
	var ok_ := func(d: Dictionary) -> bool: return d.keys().all(func(k): return main.count(k) >= d[k])
	# what you have
	h.text("Your things", a.position + Vector2(22, 32), 21, Pages.TITLE, false)
	var mine: Array = main.bag.keys().filter(func(k): return Kit.ITEMS[k][1] in ["", "place"] or k in ["rope"])
	mine.sort_custom(func(x, y): return (100 if x in LETTERS.values() else 0) + mini(main.count(x), 99) * 0.01 > (100 if y in LETTERS.values() else 0) + mini(main.count(y), 99) * 0.01)
	var rows := int((tall - 72) / 66)
	stock = clampi(stock, 0, maxi(ceili(mine.size() / 4.0) - rows, 0))
	for i in rows * 4:
		var r := Rect2(a.position + Vector2(14 + (i % 4) * 67, 58 + (i / 4) * 66), Vector2(63, 62))
		var j: int = i + stock * 4
		if j >= mine.size(): h.draw_texture_rect(Kit.ui("t_hole"), r, false, Color(1, 1, 1, 0.42)); continue
		var k: String = mine[j]
		h.tile("h_take_" + k, r, "hole", h.show_.pic(k), Kit.ITEMS[k][0], held == k, main.count(k) <= laid(k), str(main.count(k) - laid(k)))
	if ceili(mine.size() / 4.0) > rows: h.scroll(a.position.x + 284, a.position.y + 62, rows * 66 - 8, stock, ceili(mine.size() / 4.0), rows)
	# the grid
	var c := m.get_center().x
	h.text("Woodbench", Vector2(c, m.position.y + 32), 26, Pages.TITLE)
	h.text("Pick a thing, then click the squares. Or pick a pattern", Vector2(c, m.position.y + 62), 14, Pages.SOFT)
	var room := minf(350.0, tall - 290)
	grid_step = minf(room / side, 104.0); grid_from = Vector2(c, m.position.y + 92 + room / 2) - Vector2.ONE * grid_step * side / 2
	var plank := Rect2(grid_from - Vector2(16, 16), Vector2.ONE * (grid_step * side + 32))
	h.box_(plank.grow(5), Color(0.16, 0.09, 0.05), Color(0.75, 0.5, 0.28), 14, 4); h.draw_texture_rect(Kit.tex("planks"), plank, true, Color(1.0, 0.88, 0.8))
	var ghost := [] # the pattern you point at, shown on the bench
	var l := pages()
	for q in h.hots_before: if q[0].begins_with("h_page_") and q[1] is Rect2 and q[1].has_point(h.mouse()): ghost = l[int(q[0].trim_prefix("h_page_"))]
	var hot := cell_at(h.mouse())
	for y in side:
		for x in side:
			var r := Rect2(grid_from + Vector2(x, y) * grid_step + Vector2(3, 3), Vector2.ONE * (grid_step - 6))
			var i := y * 5 + x
			h.box_(r, Color(0.09, 0.05, 0.04, 0.78), Color(1, 0.86, 0.5) if i == hot else Color(0.62, 0.43, 0.28, 0.85), 10, 3 if i == hot else 2)
			var g: String = ghost[2][y][x] if ghost and y < ghost[2].size() and x < ghost[2][y].size() else ""
			if ghost: if g != "": h.draw_texture_rect(Kit.tex("i_" + g), r.grow(-5), false, Color(1, 1, 1, 0.75 if main.count(g) > 0 else 0.35))
			if ghost: pass
			elif cells[i] != "": h.draw_texture_rect(Kit.tex("i_" + cells[i]), r.grow(-5), false)
			elif i == hot and held != "": h.draw_texture_rect(Kit.tex("i_" + held), r.grow(-5), false, Color(1, 1, 1, 0.45))
			h.hots.append(["h_cell_%d" % i, r, 0])
	var res := result() if not ghost else [ghost[0], ghost[1], -1]
	var y0 := m.end.y - 176
	if res:
		var have: bool = ok_.call(needs([cells])) and not ghost
		var v := Rect2(m.position.x + 26, y0, 150, 150); Pages.stage_(h, v, h.show_.big(res[0]), Pages.GLOW.orange); var name_: String = Kit.ITEMS[res[0]][0] + (" x%d" % res[1] if res[1] > 1 else "")
		h.text(name_, Vector2(v.end.x + 18, y0 + 22), 23 if h.wide(name_, 23) < 280 else 17, Pages.TITLE, false)
		if ghost: h.pages.money(needs(ghost[2]), Vector2(v.end.x + 34, y0 + 66), 58); h.text("Click to lay it out" if big(ghost[2]) <= side else "Needs a grid of %d by %d" % [big(ghost[2]), big(ghost[2])], Vector2(v.end.x + 18, y0 + 112), 15, Pages.SOFT if big(ghost[2]) <= side else Pages.BAD, false)
		else: h.btn("h_grid_1", Rect2(v.end.x + 16, y0 + 48, 138, 50), "Make", 21, "p_green" if have else "p_dark"); h.btn("h_grid_5", Rect2(v.end.x + 162, y0 + 48, 128, 50), "Make five", 17); h.btn("h_wipe", Rect2(v.end.x + 16, y0 + 106, 138, 40), "Clear", 16, "p_dark")
	else:
		h.text("Nothing yet. Keep trying shapes" if cells.any(func(q): return q != "") else "What will it be?", Vector2(c, y0 + 48), 19, Pages.SOFT)
		if cells.any(func(q): return q != ""): h.btn("h_wipe", Rect2(c - 70, y0 + 82, 140, 42), "Clear", 16, "p_dark")
		else: h.hints_mid("Left: put it down. Right: take it back", Vector2(c, y0 + 88), 15)
	# the book
	h.text("Patterns", b.position + Vector2(24, 32), 21, Pages.TITLE, false)
	var deep := ceili(l.size() / 5.0)
	var br := int((tall - 72 - (112 if side < 5 else 0)) / 77)
	book = clampi(book, 0, maxi(deep - br, 0))
	for i in range(book * 5, mini(l.size(), (book + br) * 5)):
		var q: Array = l[i]
		var r := Rect2(b.position + Vector2(24 + (i % 5) * 76, 58 + (i / 5 - book) * 77), Vector2(72, 73))
		var fits: bool = big(q[2]) <= side
		var can_: bool = fits and ok_.call(needs(q[2]))
		h.tile("h_page_%d" % i, r, "hole", h.show_.pic(q[0]), Kit.ITEMS[q[0]][0], false, not can_, "x%d" % q[1] if q[1] > 1 else "")
		if can_: h.star(r.position + Vector2(11, 11), 8)
		elif not fits: h.text("%dx%d" % [big(q[2]), big(q[2])], r.position + Vector2(20, 12), 12, Pages.BAD)
	if deep > br: h.scroll(b.position.x + 409, b.position.y + 62, br * 77 - 8, book, deep, br)
	if side < 5:
		var d: Dictionary = GROW[side + 1]
		h.btn("h_grow", Rect2(b.position + Vector2(24, tall - 62), Vector2(382, 46)), "Grow the bench to %d by %d" % [side + 1, side + 1], 18, "p_green" if ok_.call(d) else "p_dark"); h.pages.money(d, Vector2(b.get_center().x, b.end.y - 84), 70, true)
	h.glass("h_close", b.position + Vector2(412, 16), 21, "red", "s_remove", "Done (E)")
	if held != "" and hot < 0: h.draw_texture_rect(Kit.tex("i_" + held), Rect2(h.mouse() + Vector2(8, 8), Vector2(40, 40)), false)
func grid_press(id: String, m: Vector2) -> void:
	if id.begins_with("h_take_"): var k := id.trim_prefix("h_take_"); held = "" if held == k else k; Kit.sfx("click")
	elif id.begins_with("h_cell_"): var i := cell_at(m); brush = 1 if held != "" and i >= 0 and cells[i] != held else 2; touch(i)
	elif id.begins_with("h_page_"): lay_out(pages()[int(id.trim_prefix("h_page_"))][2])
	elif id == "h_grid_1": build_it()
	elif id == "h_grid_5": build_it(5)
	elif id == "h_wipe": wipe(); Kit.sfx("click")
	elif id == "h_grow": grow_grid()

func can(r: Array, times := 1) -> bool: return r[2].keys().all(func(k): return main.count(k) >= r[2][k] * times)
func afford(s: String) -> bool: return STATIONS[s][1].keys().all(func(k): return main.count(k) >= STATIONS[s][1][k])
func price(s: String) -> String:
	var l := []
	for k in STATIONS[s][1]: l.append("%d %s" % [STATIONS[s][1][k], Kit.ITEMS[k][0].to_lower()])
	return ", ".join(l)
func open_at(t: Dictionary) -> void:
	at_ = t; kind = t.kind; pick = 0; roll = 0; held = ""; brush = 0; wipe()
	main.open("craft"); Kit.sfx("click")
func make(i: int, times := 1) -> bool:
	var r: Array = list(kind)[i]
	if not can(r): Kit.sfx("nope", -6); return false
	var n := 0
	while n < times and can(r):
		for k in r[2]: main.give(k, -r[2][k], false)
		main.give(r[0], r[1], false); n += 1
	wrote(r[0], r[2])
	Kit.sfx({"woodbench": "saw", "stonecutter": "carve", "forge": "clang", "hobbytable": "scribble", "camerabench": "shutter"}[kind], -2)
	if is_instance_valid(at_.get("node")): main.magic.burst(at_.node.global_position + Vector3(0, 1.1, 0), Color(1, 0.7, 0.3) if kind == "forge" else Color(0.9, 0.8, 0.6), 14, 3)
	if r[3] >= 0 and not main.found.has(r[3]):
		main.found.append(r[3])
	if r[0] == "steel": main.tip("steel", "Steel. Walls and roofs can be made of it too")
	if r[0] == "camera": main.tip("camera", "Hold it. Right click looks through it, left click takes the picture. P opens the album")
	return true

# ---------- the screen ----------
var cols_ := 5
func draw(h: Hud, W: float, H: float) -> void:
	if kind == "woodbench": draw_grid(h, W, H); return
	if not is_instance_valid(at_.get("node")): main.play(); return
	var ink: int = {"forge": 5, "stonecutter": 6, "camerabench": 4}.get(kind, 0)
	var glow: Color = {"forge": Pages.GLOW.orange, "camerabench": Pages.GLOW.teal}.get(kind, Pages.GLOW.blue)
	h.veil(Color(0.02, 0.02, 0.06, 0.5))
	var a := Rect2(W / 2 - 590, 40, 700, H - 80)
	var b := Rect2(W / 2 + 98, 40, 492, H - 80)
	h.pane(a, ink); h.pane(b, ink)
	var l := list(kind)
	var pic: Texture2D = h.show_.pic(kind)
	if pic: h.draw_texture_rect(pic, Rect2(a.position + Vector2(18, 10), Vector2(74, 74)), false)
	h.text(STATIONS[kind][0], a.position + Vector2(104, 34), 27, Pages.TITLE, false); h.text(STATIONS[kind][2], a.position + Vector2(104, 64), 15, Pages.SOFT, false)
	if kind == "camerabench":
		h.btn("h_tune", Rect2(a.position + Vector2(376, 22), Vector2(146, 44)), "Your camera", 16, "capsule_hot" if main.count("camera") > 0 else "p_dark")
		var raw: int = main.photo.waiting()
		h.btn("h_develop", Rect2(a.position + Vector2(530, 22), Vector2(148, 44)), "Develop %d" % raw if raw else "Album", 16, "p_green" if raw else "capsule")
	var rows := int((a.size.y - 104) / 128)
	var deep := ceili(l.size() / 5.0)
	roll = clampi(roll, 0, maxi(deep - rows, 0)); pick = clampi(pick, 0, l.size() - 1)
	for i in range(roll * 5, mini(l.size(), (roll + rows) * 5)):
		var r := Rect2(a.position + Vector2(18 + (i % 5) * 132, 92 + (i / 5 - roll) * 128), Vector2(127, 123))
		var ok := can(l[i])
		h.pages.pic_card("h_make_%d" % i, r, h.show_.pic(l[i][0]), "", i == pick, "", 0, ok)
		var name_: String = Kit.ITEMS[l[i][0]][0] + (" x%d" % l[i][1] if l[i][1] > 1 else "")
		h.text(name_, Vector2(r.get_center().x, r.end.y - 15), 14 if h.wide(name_, 14) < 120 else 11, Color.WHITE if ok else Pages.SOFT)
		if ok: h.star(r.position + Vector2(16, 16), 9)
	if deep > rows: h.scroll(a.position.x + 678, a.position.y + 96, rows * 128 - 10, roll, deep, rows)
	var r: Array = l[pick]
	var x := b.position.x + 22
	var tall := b.size.y - 366 + (0 if r[2].size() > 2 else 48)
	var view := Rect2(x - 4, b.position.y + 18, 456, clampf(tall, 180, 330)); Pages.stage_(h, view, h.show_.big(r[0]), glow)
	var y := view.end.y + 26
	h.text(Kit.ITEMS[r[0]][0], Vector2(x, y), 24, Pages.TITLE, false); var hv := "You have %d" % main.count(r[0]); h.text(hv, Vector2(b.end.x - 24 - h.wide(hv, 15), y), 15, Pages.SOFT, false); y += 27
	var words: String = ABOUT.get(r[0], "")
	for w in h.wrap_text(words, 440, 14) if words else []: h.text(w, Vector2(x, y), 14, Pages.SOFT, false); y += 19
	y += 16
	for k in r[2]: # what it takes, and how much of it you have
		var ok: bool = main.count(k) >= r[2][k]
		h.draw_texture_rect(Kit.tex("i_" + k), Rect2(x, y - 19, 38, 38), false, Color.WHITE if ok else Color(0.6, 0.6, 0.7)); h.text(Kit.ITEMS[k][0], Vector2(x + 48, y), 17, Color.WHITE, false)
		h.meter(Rect2(x + 214, y - 7, 140, 14), float(main.count(k)) / r[2][k], Pages.GOOD if ok else Pages.BAD); h.text("%d of %d" % [mini(main.count(k), 999), r[2][k]], Vector2(x + 366, y), 16, Pages.GOOD if ok else Pages.BAD, false); y += 44
	h.btn("h_do_1", Rect2(x - 2, b.end.y - 72, 254, 54), "Make" + (" %d" % r[1] if r[1] > 1 else ""), 23, "p_green" if can(r) else "p_dark"); h.btn("h_do_5", Rect2(x + 262, b.end.y - 72, 186, 54), "Make five" if r[1] == 1 else "Five times", 18, "capsule_hot" if can(r, 2) else "p_dark")
	h.glass("h_close", b.position + Vector2(474, 14), 21, "red", "s_remove", "Done (E)")
const ABOUT := {"stable": "Three stalls. Nothing can hurt a beast in there", "broom": "It flies. Right click makes it look the way you like", "inkmap": "Draws itself as you walk. Press M", "mapscrap": "Somebody tore it up. Three pieces make a map", "treasuremap": "There is a cross on it. Go there and dig", "fence": "Hold and drag. It follows the ground, up and down", "stonefence": "Hold and drag. Low, heavy and there for good", "fencegate": "Click a fence and it opens up to make room", "pathstone": "Hold and drag along the ground. You walk faster on it", "hanglamp": "Hangs from a ceiling, a wall or a branch. On the ground it gets a post", "lightstring": "Hold where it begins, let go where it ends", "ivycutting": "Plant it against the outside of a wall. It climbs by itself",
	"checkfloor": "Goes on any floor you built. Right click peels it off", "swirlfloor": "Goes on any floor you built. Right click peels it off", "herringfloor": "Goes on any floor you built. Right click peels it off", "leafpaper": "One side of one wall. Right click peels it off", "starpaper": "One side of one wall. Right click peels it off", "stripepaper": "One side of one wall. Right click peels it off",
	"roseglass": "Goes in a window. Watch the floor when the sun comes round", "moonglass": "Goes in a window. Watch the floor when the sun comes round", "sunglass": "Goes in a window. Watch the floor when the sun comes round", "woodspan": "A bridge, a piece at a time. Stand on one side and point at the other. Up to 8 steps across", "steelspan": "Steel bridge. It reaches up to 40 steps across", "steel": "Break boulders with a hammer to find ironstone. Cold places have the most",
	"steelsword": "Hits everything in front of you. The cauldron can put more into it", "steelhammer": "Breaks a boulder in one hit, and finds more ironstone", "steelrake": "Twice as wide as a wooden one", "charcoal": "Burns hot enough for steel",
	"camera": "Takes film. Every lens sees the world its own way", "film": "One picture each", "lensglass": "Ground by hand. Most lenses begin here", "tapelens": "Like an old video tape: lines, wobble and bleeding colour", "flashlens": "Hard white flash and a date in the corner. Beasts do not enjoy it", "reellens": "Like a small film reel: warm, scratched and never quite still",
	"fliplens": "Tiny, blocky and too bright, like the phone in an old drawer", "greenlens": "Four greens and nothing else", "instantlens": "Soft and a little faded, with a white edge", "tinlens": "Silver and shadow, like very old portraits", "farglass": "Goes over any lens. See much farther", "softshutter": "Goes on any camera. Beasts do not hear it",
	"frame": "Hang one of your photographs on a wall", "swordrack": "For swords that are resting"}
func press(id: String, m := Vector2.ZERO) -> void:
	if kind == "woodbench": grid_press(id, m); return
	if id.begins_with("h_make_"):
		var i := int(id.trim_prefix("h_make_"))
		if i == pick: make(i)
		else: pick = i; Kit.sfx("click")
	elif id == "h_do_1": make(pick)
	elif id == "h_do_5": make(pick, 5)
	elif id == "h_tune":
		if main.count("camera") > 0: main.open("camera"); Kit.sfx("click")
		else: main.say("Make a camera first"); Kit.sfx("nope", -6)
	elif id == "h_develop": main.photo.develop(); main.open("album")

# ---------- steel in your hands ----------
func tool(g: Geo, k: String) -> Vector3: # the thing itself. Returns where its far end is
	var steel := Color(0.72, 0.78, 0.9)
	match k:
		"tyranthorn": # one of his own horns, on a grip far too good for it
			var H := Color(0.62, 0.2, 0.2)
			g.tube("bark", [Vector3(0, -0.02, 0), Vector3(0.0, 0.24, 0), Vector3(0.05, 0.5, 0), Vector3(0.17, 0.76, 0)], [0.085, 0.082, 0.064, 0.034], 8, 2, H); g.tube("bark", [Vector3(0.17, 0.76, 0), Vector3(0.36, 0.98, 0)], [0.034, 0.002], 8, 1, Color(0.2, 0.1, 0.12))
			for i in 4: g.tube("ember*glow", [Vector3(0.0 + i * i * 0.006, 0.1 + i * 0.13, 0), Vector3(0.002 + i * i * 0.006, 0.125 + i * 0.13, 0)], [0.09 - i * 0.008, 0.088 - i * 0.008], 8, 1, Color(1.3, 0.6, 0.25))
			g.box("pale", Vector3(0, -0.045, 0), Vector3(0.28, 0.05, 0.07), Vector3.ZERO, Color(0.95, 0.68, 0.3)); for s in [-1.0, 1.0]: g.tube("grosstooth", [Vector3(s * 0.13, -0.03, 0), Vector3(s * 0.17, 0.09, 0)], [0.028, 0.002], 5)
			g.tube("bark", [Vector3(0, -0.06, 0), Vector3(0, -0.35, 0)], [0.028, 0.024], 6, 2, Color(0.4, 0.22, 0.24)); g.ball("pale", Vector3(0, -0.39, 0), Vector3(0.05, 0.05, 0.05), 4, 7, 0, 1, 1, Color(1.0, 0.8, 0.3))
			return Vector3(0.36, 0.98, 0)
		"steelsword", "embersword", "frostsword", "stormsword":
			var c: Color = {"steelsword": steel, "embersword": Color(1.0, 0.5, 0.3), "frostsword": Color(0.55, 0.88, 1.0), "stormsword": Color(0.7, 0.62, 1.0)}[k]
			var m := "pale" if k == "steelsword" else "pale*glow"
			for s in [-1.0, 1.0]: # a flat blade with a ridge down the middle
				for z in [-1.0, 1.0]:
					var e := [Vector3(s * 0.045, -0.02, 0), Vector3(s * 0.038, 0.72, 0), Vector3(0, 0.92, 0), Vector3(0, -0.02, z * 0.014), Vector3(0, 0.74, z * 0.011)]
					g.quad("pale", e[0], e[1], e[4], e[3], Vector3(0, 0.3, 0), Vector2(0.2, 1), steel * (1.05 if s > 0 else 0.85)); g.tri("pale", e[1], e[2], e[4], Vector2.ZERO, Vector2(0.2, 0), Vector2(0.1, 0.2), Vector3(0, 0.3, 0), steel * (1.1 if s > 0 else 0.9))
			if k != "steelsword": g.box(m, Vector3(0, 0.34, 0), Vector3(0.012, 0.68, 0.036), Vector3.ZERO, c)
			g.box("pale", Vector3(0, -0.045, 0), Vector3(0.24, 0.035, 0.05), Vector3.ZERO, Color(0.95, 0.74, 0.38))
			for s in [-1.0, 1.0]: g.ball("pale", Vector3(s * 0.125, -0.04, 0), Vector3(0.026, 0.026, 0.026), 3, 6, 0, 1, 1, Color(1.0, 0.8, 0.42))
			g.tube("bark", [Vector3(0, -0.06, 0), Vector3(0, -0.33, 0)], [0.024, 0.021], 6, 2, Color(1.1, 0.7, 0.55)); g.ball(m, Vector3(0, -0.36, 0), Vector3(0.036, 0.036, 0.036), 3, 6, 0, 1, 1, c)
			return Vector3(0, 0.9, 0)
		"bow", "fairybow":
			var c := Color(1.15, 0.8, 0.55) if k == "bow" else Color(0.95, 0.85, 1.3)
			g.tube("oldplanks", [Vector3(0, -0.78, 0.1), Vector3(0, -0.6, -0.03), Vector3(0, -0.24, -0.1), Vector3(0, 0.12, -0.03), Vector3(0, 0.3, 0.1)], [0.008, 0.018, 0.026, 0.018, 0.008], 6, 3, c); g.tube("bark", [Vector3(0, -0.32, -0.1), Vector3(0, -0.16, -0.1)], [0.033, 0.033], 6, 1, Color(1.1, 0.65, 0.5))
			if k == "fairybow": for y in [-0.6, 0.12]: g.ball("white*glow", Vector3(0, y, -0.05), Vector3(0.02, 0.02, 0.02), 3, 6, 0, 1, 1, Color(1.0, 0.8, 1.0))
			return Vector3(0, -0.24, 0.1)
		"spear", "homespear", "sharkspear":
			var q := Geo.new()
			dart(q, k); spear_ = q; return Vector3(0, 0.6, 0)
		"glider":
			g.tube("oldplanks", [Vector3(-0.3, -0.1, 0), Vector3(0.3, -0.1, 0)], [0.02, 0.02], 6, 2, Color(1.15, 0.85, 0.6))
			for s in [-1.0, 1.0]: g.tri("cloth", Vector3(0, 0.75, -0.5), Vector3(s * 1.5, 0.62, 0.5), Vector3(0, 0.7, 0.35), Vector2.ZERO, Vector2(1, 1), Vector2(0, 1), Vector3(0, 9, 0), Color(0.9, 0.55, 0.38)); g.tri("cloth", Vector3(0, 0.75, -0.5), Vector3(0, 0.7, 0.35), Vector3(s * 1.5, 0.62, 0.5), Vector2.ZERO, Vector2(0, 1), Vector2(1, 1), Vector3(0, -9, 0), Color(0.72, 0.42, 0.3)); g.tube("oldplanks", [Vector3(0, 0.76, -0.5), Vector3(s * 1.5, 0.63, 0.5)], [0.018, 0.012], 5, 2, Color(1.15, 0.85, 0.6)); g.tube("cloth", [Vector3(s * 0.28, -0.1, 0), Vector3(s * 0.7, 0.68, 0.0)], [0.006, 0.006], 4, 1, Color(0.8, 0.7, 0.5))
			return Vector3(0, 0.6, 0)
		"steelhammer":
			g.tube("oldplanks", [Vector3(0, -0.5, 0), Vector3(0, 0.5, 0)], [0.032, 0.028], 6, 3, Color(0.85, 0.62, 0.5)); g.box("pale", Vector3(0, 0.52, 0), Vector3(0.16, 0.17, 0.3), Vector3.ZERO, steel * 0.8); g.box("pale", Vector3(0, 0.52, -0.18), Vector3(0.2, 0.21, 0.07), Vector3.ZERO, steel * 1.1); g.box("pale", Vector3(0, 0.52, 0.18), Vector3(0.2, 0.21, 0.07), Vector3.ZERO, steel * 1.1)
			for y in [0.38, 0.65]: g.tube("pale", [Vector3(0, y - 0.02, 0), Vector3(0, y + 0.02, 0)], [0.05, 0.05], 6, 1, Color(0.95, 0.74, 0.38))
			return Vector3(0, 0.6, 0)
		"steelrake":
			g.tube("oldplanks", [Vector3(0, -0.6, 0), Vector3(0, 0.7, 0)], [0.026, 0.024], 6, 3, Color(0.85, 0.62, 0.5)); g.box("pale", Vector3(0, 0.7, 0), Vector3(0.72, 0.05, 0.045), Vector3.ZERO, steel)
			for i in 9: g.tube("pale", [Vector3(-0.34 + i * 0.085, 0.7, 0), Vector3(-0.34 + i * 0.085, 0.68, -0.1), Vector3(-0.34 + i * 0.085, 0.6, -0.17)], [0.013, 0.012, 0.003], 4, 1, steel)
	return Vector3(0, 0.75, 0)
# ---------- bow and spear ----------
const FLY := {"arrow": 20.0, "emberarrow": 20.0, "frostarrow": 16.0, "stormarrow": 18.0, "spear": 34.0, "homespear": 34.0, "sharkspear": 50.0}
const BOWS := ["bow", "fairybow"]
const SPEARS := ["spear", "homespear", "sharkspear"]
var shots := [] # everything in the air, or stuck where it landed
var pull := 0.0 # how far the string is drawn
var pulling := false
var loose_ := false # tests let go with this
var ammo_ := "arrow"
func ammo() -> String:
	if main.count(ammo_) > 0: return ammo_
	for k in ["arrow", "emberarrow", "frostarrow", "stormarrow"]:
		if main.count(k) > 0: ammo_ = k; return k
	return ""
func next_ammo() -> void:
	var l := ["arrow", "emberarrow", "frostarrow", "stormarrow"].filter(func(k): return main.count(k) > 0)
	if l.size() < 2: main.say("You have only one kind of arrow" if l else "You have no arrows. The Woodbench makes them"); return
	ammo_ = l[(l.find(ammo_) + 1) % l.size()]; main.say(Kit.ITEMS[ammo_][0]); Kit.sfx("click")
static func dart(g: Geo, k: String) -> void: # points along -z, the tip at the origin
	var hot: Color = {"emberarrow": Color(1.0, 0.5, 0.2), "frostarrow": Color(0.6, 0.9, 1.0), "stormarrow": Color(0.8, 0.7, 1.0), "homespear": Color(0.72, 0.62, 1.0)}.get(k, Color(0.72, 0.74, 0.8))
	var m := "pale*glow" if k in ["emberarrow", "frostarrow", "stormarrow", "homespear"] else "pale"
	if k in SPEARS:
		g.tube("oldplanks", [Vector3(0, 0, 0.2), Vector3(0, 0, 1.7)], [0.022, 0.018], 6, 3, Color(1.2, 0.92, 0.7)); g.tube("cloth", [Vector3(0, 0, 0.2), Vector3(0, 0, 0.32)], [0.03, 0.028], 6, 1, Color(0.72, 0.55, 0.35))
		if k == "sharkspear":
			for s in [-1.0, 0.0, 1.0]: g.tube("white", [Vector3(s * 0.07, 0, 0.22), Vector3(s * 0.085, 0, 0.02 + absf(s) * 0.06)], [0.026, 0.002], 4, 1, Color(0.95, 0.95, 0.9))
		else: g.tube(m, [Vector3(0, 0, 0.26), Vector3(0, 0, 0.18), Vector3(0, 0, 0)], [0.012, 0.05, 0.001], 4, 1, hot)
		if k == "homespear": for i in 3: g.box("cloth", Vector3(0.02, -0.05 - i * 0.045, 0.36 + i * 0.02), Vector3(0.035, 0.05, 0.006), Vector3(0.3, 0, 0.2 * i), Color(0.6, 0.45, 0.95))
		return
	g.tube("oldplanks", [Vector3(0, 0, 0.05), Vector3(0, 0, 0.72)], [0.011, 0.011], 4, 2, Color(1.2, 0.95, 0.7)); g.tube(m, [Vector3(0, 0, 0.08), Vector3(0, 0, 0.055), Vector3.ZERO], [0.006, 0.022, 0.001], 4, 1, hot)
	for i in 3:
		var a := i * TAU / 3
		var u := Vector3(cos(a), sin(a), 0) * 0.04
		g.tri("white", Vector3(0, 0, 0.58), Vector3(0, 0, 0.72), u + Vector3(0, 0, 0.73), Vector2.ZERO, Vector2.ONE, Vector2(1, 0), Vector3(1, 1, 0.6), Color(0.9, 0.86, 0.75) if i else Color(0.85, 0.3, 0.28)); g.tri("white", Vector3(0, 0, 0.72), Vector3(0, 0, 0.58), u + Vector3(0, 0, 0.73), Vector2.ZERO, Vector2.ONE, Vector2(1, 0), -Vector3(1, 1, -0.6), Color(0.8, 0.76, 0.65) if i else Color(0.75, 0.25, 0.24))
func throw(k: String, f: float) -> void: # f: how hard, 0 to 1
	var c: Camera3D = main.player.cam
	var g := Geo.new()
	dart(g, k)
	var n := Node3D.new()
	add_child(n); Kit.show_mesh(g.mesh(), n)
	var d := -c.global_basis.z
	n.global_position = c.global_position + d * 0.7 + c.global_basis.x * 0.12 - c.global_basis.y * 0.1; n.global_basis = Basis.looking_at(d, Vector3.UP if absf(d.y) < 0.98 else Vector3.RIGHT)
	var speed := lerpf(16.0, 46.0, f) if not k in SPEARS else lerpf(14.0, 30.0, f)
	shots.append({"n": n, "k": k, "v": (d * 40.0 - (n.global_position - c.global_position)).normalized() * speed, "f": f, "t": 0.0, "state": "fly", "hit": []})
	main.player.jab = 1.0; Kit.sfx("quill" if not k in SPEARS else "flap", -4 if not k in SPEARS else -7, 0.8 if not k in SPEARS else 1.5)
func strike_with(s: Dictionary, w: Node3D) -> void:
	w.hurt(FLY[s.k] * (0.35 + 0.65 * s.f) * main.might()); s.hit.append(w)
	var at: Vector3 = s.n.global_position
	match s.k:
		"emberarrow": burn(w)
		"frostarrow": if is_instance_valid(w) and w.alive: main.arts.hold(w, 3.0, true)
		"stormarrow": main.arts.strike(at, 16, 2.2)
	main.magic.burst(at, Color(1, 0.9, 0.7), 6, 3); Kit.sfx("whack", -2, 1.4)
func burn(w: Node3D) -> void: # it goes on for a while
	var it: WeakRef = weakref(w)
	main.magic.burst(w.mid(), Color(1, 0.55, 0.2), 14, 4)
	for i in 3: get_tree().create_timer(0.6 + i * 0.6).timeout.connect(func() -> void:
		var q: Node3D = it.get_ref()
		if q and q.alive: q.hurt(5); main.magic.burst(q.mid(), Color(1, 0.5, 0.2), 5, 2))
func _process(dt: float) -> void:
	if not main or not main.player or main.stopped() or main.mode == "menu" and not main.net.on: return
	drawing(dt)
	for s in shots.duplicate(): fly(s, dt)
func drawing(dt: float) -> void: # hold to draw, let go to loose
	var k: String = main.hand
	if not pulling: return
	if main.mode != "play" or main.building or main.grab or not (k in BOWS or k in SPEARS): pulling = false; pull = 0.0; return
	pull = minf(pull + dt / (0.75 if k in SPEARS else 0.9), 1.0)
	if not (loose_ or not main.robot and not Input.is_mouse_button_pressed(MOUSE_BUTTON_LEFT)): return
	loose_ = false; pulling = false
	var f := pull
	pull = 0.0
	if f < 0.12: return
	if k in SPEARS:
		main.give(k, -1, false); throw(k, f)
		main.hand = k # your hand stays ready for it
		return
	var a := ammo()
	if a == "": return
	throw(a, f); shots[-1].free = k == "fairybow" and randf() < 0.6
	if not shots[-1].free: main.give(a, -1, false)
func fly(s: Dictionary, dt: float) -> void:
	s.t += dt
	var n: Node3D = s.n
	var me: Vector3 = main.player.position + Vector3(0, 1.0, 0)
	match s.state:
		"fly":
			var p := n.global_position
			var under: bool = p.y < 0.0 and main.land.y(p.x, p.z) < 0.0
			s.v.y -= (9.0 if s.k in SPEARS else 6.5) * dt; if under: s.v *= exp(-2.2 * dt)
			var to: Vector3 = p + s.v * dt
			for w in main.foes(): # beasts have no walls of their own, so measure how close it passes
				if w in s.hit: continue
				var q := Geometry3D.get_closest_point_to_segment(w.mid(), p, to)
				if q.distance_to(w.mid()) < (w.SIZE[w.kind] * 0.75 if w is Beast else (w.fat if w is Fiend else 0.8)) + 0.15:
					n.global_position = q; strike_with(s, w)
					if s.k == "homespear": s.state = "back"; return
					if s.get("free", false): drop_shot(s); return
					s.v = s.v * -0.08 + Vector3(0, 1.6, 0); s.f = 0.1
					return
			var h: Dictionary = main.ray(p, to, 1 | 2 | 4)
			if h:
				n.global_position = h.position + s.v.normalized() * 0.12; Kit.sfx("whack", -9, 1.7, h.position, main.player.position)
				if s.k == "emberarrow" and h.collider.has_meta("prop") and main.has_method("kindle"): main.kindle(h.collider.get_meta("prop"))
				if s.get("free", false): drop_shot(s); return
				s.state = "back" if s.k == "homespear" else "stuck"; s.t = 0.0; return
			n.global_position = to
			if s.v.length() > 1.0: n.global_basis = Basis.looking_at(s.v.normalized(), Vector3.UP if absf(s.v.normalized().y) < 0.98 else Vector3.RIGHT)
			if s.t > 2.6 and s.k == "homespear": s.state = "back"
			if to.y < -80 or s.t > 12.0: land_home(s)
		"stuck":
			if s.t > 0.25 and n.global_position.distance_to(me) < 2.0: main.give(s.k, 1); drop_shot(s); return
			if s.k in SPEARS and s.t > 90.0 or s.t > 240.0: land_home(s) # nothing of yours is ever lost for good
		"back": # it knows where it belongs
			var d := me - n.global_position
			s.v = s.v.lerp(d.normalized() * 24.0, 1.0 - exp(-5.0 * dt)); n.global_position += s.v * dt; n.rotate_object_local(Vector3.RIGHT, dt * 22.0)
			if int(s.t * 20) != int((s.t - dt) * 20): main.magic.burst(n.global_position, Color(0.7, 0.6, 1), 1, 0.6)
			for w in main.foes(): if not w in s.hit and w.mid().distance_to(n.global_position) < 1.3: strike_with(s, w)
			if d.length() < 1.3 or s.t > 14.0: land_home(s)
func land_home(s: Dictionary) -> void:
	main.give(s.k, 1, false); drop_shot(s); Kit.sfx("pick", -4, 0.8)
func drop_shot(s: Dictionary) -> void: s.n.queue_free(); shots.erase(s)
func call_home() -> void: # before saving: whatever still lies about comes with you
	for s in shots.duplicate(): if not s.get("free", false): main.bag[s.k] = main.bag.get(s.k, 0) + 1
func draw_play(h: Hud, W: float, H: float) -> void:
	var k: String = main.hand
	if k in BOWS:
		var a := ammo()
		if a != "": h.draw_texture_rect(Kit.tex("i_" + a), Rect2(W / 2 + 120, H - 134, 34, 34), false); h.text(str(main.count(a)), Vector2(W / 2 + 160, H - 118), 16)
	if pulling:
		var c := Vector2(W, H) / 2
		var r := lerpf(30, 11, pull)
		h.draw_arc(c, r, 0, TAU, 32, Color(0.05, 0.08, 0.2, 0.5), 4); h.draw_arc(c, r, 0, TAU, 32, Color(1, 0.9, 0.6) if pull >= 1.0 else Color(1, 1, 1, 0.8), 2)

var spear_: Geo
func swing(k: String) -> void: # everything in front of you, not only what you point at
	var c: Camera3D = main.player.cam
	var f := -c.global_basis.z
	var n: float = SWORDS[k] * main.might()
	var hits := []
	for w in main.foes():
		var to: Vector3 = w.mid() - c.global_position
		var fat: float = w.SIZE[w.kind] if w is Beast else (w.fat if w is Fiend else 1.0)
		if to.length() - fat > 2.7 or to.normalized().dot(f) < 0.55 and to.length() > fat + 0.6 or main.ray(c.global_position, w.mid(), 1 | 4): continue
		hits.append(w)
	Kit.sfx("gust" if hits.is_empty() else "whack", -8 if hits.is_empty() else 0, 1.7 if hits.is_empty() else 1.3)
	for w in hits:
		w.hurt(n)
		if k == "embersword" or k == "tyranthorn":
			burn(w)
		if k == "frostsword" and is_instance_valid(w) and w.alive: main.arts.hold(w, 1.4, true); main.magic.burst(w.mid(), Color(0.7, 0.92, 1), 10, 3)
	if k == "tyranthorn" and not main.player.is_on_floor() and not main.player.wet and main.hobby.now - last_bolt > 1.6: # down it comes, with a ring of his fire
		last_bolt = main.hobby.now; var p: Vector3 = main.player.position - main.player.basis.z * 1.6; Kit.sfx("ember", 3, 0.5); main.player.shake = 0.3
		for i in 22: main.magic.burst(p + Vector3(cos(i * 0.2856), 0.12, sin(i * 0.2856)) * 3.2, Color(1, 0.55, 0.2), 1, 2.5, "flame", 0.6)
		for w in main.arts.foes(p, 4.2): w.hurt(18 * main.might()); if is_instance_valid(w) and w.alive: burn(w)
	if k == "stormsword" and hits and main.hobby.now - last_bolt > 3.0 and is_instance_valid(hits[0]): last_bolt = main.hobby.now; main.arts.strike(hits[0].mid(), 22, 2.6)
	if hits.is_empty(): # it cuts plants down as you would expect
		var h: Dictionary = main.aim(3.2, 2 | 4)
		if h and h.collider.has_meta("prop") and not h.collider.get_meta("prop").k in Flora.STONY and Nature.hits(h.collider.get_meta("prop").k) > 0: main.chop(h.collider.get_meta("prop"), 2, h.position)

# ---------- bridges ----------
func lay(k: String) -> void:
	var p: Vector3 = main.player.position
	var a: Dictionary = main.ray(p + Vector3(0, 0.6, 0), p - Vector3(0, 0.8, 0), 1 | 4)
	var h: Dictionary = main.aim(SPANS[k] + 4.0, 1 | 4)
	if not a: main.say("Stand where the bridge should begin"); return
	if h and h.normal.y < 0.6: # pointing at the side of a bank or a ledge means its top
		var in_ := Vector3(-h.normal.x, 0, -h.normal.z).normalized()
		for q in [0.4, 0.9, 1.5]:
			var top: Dictionary = main.ray(h.position + in_ * q + Vector3(0, 3.2, 0), h.position + in_ * q - Vector3(0, 0.3, 0), 1 | 4)
			if top and top.normal.y >= 0.6: h = top; break
	if not h or h.normal.y < 0.6: main.say("Point at the ground where it should land"); return
	for q in [a, h]:
		if q.collider.has_meta("temp"): main.say("That will be gone soon. Build on something that stays"); return
		if main.sites.deck_of(q.collider) != Sites.NONE: main.say("A bridge to something that floats would not last"); return
	var d: Vector3 = h.position - a.position
	var far := Vector2(d.x, d.z).length()
	if far < 2.0: main.say("You could step over that"); return
	if far > SPANS[k]: main.say("Too far for wood. Steel would reach" if k == "woodspan" else "Too far, even for steel"); return
	if absf(d.y) > far * 0.7: main.say("Too steep to walk on"); return
	var need := ceili(far / 2.0)
	if main.count(k) < need: main.say("That needs %d pieces. You have %d" % [need, main.count(k)]); return
	var from: Vector3 = a.position
	for i in range(1, 8): # nothing in between, a little above the deck
		var q0: Vector3 = arc(d, (i - 0.5) / 8.0)
		var q1: Vector3 = arc(d, (i + 0.5) / 8.0)
		var hit: Dictionary = main.ray(from + q0 + Vector3(0, 0.9, 0), from + q1 + Vector3(0, 0.9, 0), 1 | 2 | 4)
		if hit: main.say("Something is in the way"); return
	main.give(k, -need, false)
	var t: Dictionary = main.build.add_thing(k, from, 0.0)
	t.up = true; t.span = d; t.n = need; span(t)
	Kit.sfx("clang" if k == "steelspan" else "saw"); main.magic.burst(from + d * 0.5 + Vector3(0, 1, 0), Color(0.9, 0.85, 0.7), 24, 4); main.herd.startle(from + d * 0.5, far / 2)
static func arc(d: Vector3, f: float) -> Vector3: return d * f + Vector3(0, sin(f * PI) * minf(Vector2(d.x, d.z).length() * 0.045, 0.9) + 0.06, 0)
func span(t: Dictionary) -> void: # boards or plates, rails, and something under it to hold it up
	for c in t.node.get_children(): c.queue_free()
	var d: Vector3 = t.span
	var steel_: bool = t.kind == "steelspan"
	var far := Vector2(d.x, d.z).length()
	var n := maxi(ceili(far / 1.0), 3)
	var side := Vector3(-d.z, 0, d.x).normalized() * (0.85 if steel_ else 0.7)
	var g := Geo.new()
	var steel := Color(0.62, 0.68, 0.8)
	var m := "wall_steel" if steel_ else "planks"
	var rail := [[], []]
	for i in n:
		var a := arc(d, float(i) / n)
		var b := arc(d, float(i + 1) / n)
		var mid := (a + b) / 2
		var bs := Basis.looking_at((b - a).normalized(), Vector3.UP)
		if steel_: g.box(m, mid - Vector3(0, 0.03, 0), Vector3(1.7, 0.07, a.distance_to(b) + 0.03), bs.get_euler(), Color.WHITE, 1)
		else:
			for q in 3: g.box("planks", a.lerp(b, (q + 0.5) / 3.0) - Vector3(0, 0.03 + 0.012 * ((i * 3 + q) % 2), 0), Vector3(1.4 + 0.08 * ((i * 5 + q * 3) % 3), 0.06, a.distance_to(b) / 3.0 - 0.035), bs.get_euler() + Vector3(0, 0.03 * ((i + q * 2) % 3 - 1), 0), Color.WHITE * (0.9 + 0.06 * ((i + q) % 3)), 1)
		var cs := CollisionShape3D.new()
		cs.shape = BoxShape3D.new(); cs.shape.size = Vector3(1.7 if steel_ else 1.4, 0.12, a.distance_to(b) + 0.06); cs.transform = Transform3D(bs, mid - Vector3(0, 0.06, 0)); t.node.add_child(cs)
	var posts := maxi(roundi(far / (2.5 if steel_ else 2.0)), 1)
	for i in posts + 1:
		var a := arc(d, float(i) / posts)
		for s in 2:
			var e := a + side * (s * 2 - 1)
			var top := e + Vector3(0, 0.95, 0)
			if steel_: g.box("pale", e + Vector3(0, 0.42, 0), Vector3(0.06, 1.05, 0.06), Vector3(0, atan2(-d.x, -d.z), 0), steel); g.ball("pale", top + Vector3(0, 0.03, 0), Vector3(0.05, 0.05, 0.05), 3, 6, 0, 1, 1, steel * 1.15)
			else: g.tube("bark", [e - Vector3(0, 0.15, 0), top], [0.05, 0.04], 5)
			rail[s].append(top)
	for s in 2:
		for i in posts:
			var a: Vector3 = rail[s][i]
			var b: Vector3 = rail[s][i + 1]
			if steel_:
				g.tube("pale", [a, b], [0.035, 0.035], 6, 2, steel * 1.1); g.tube("pale", [a - Vector3(0, 0.45, 0), b - Vector3(0, 0.45, 0)], [0.02, 0.02], 5, 2, steel); g.tube("pale", [a - Vector3(0, 0.95, 0), b], [0.016, 0.016], 4, 2, steel * 0.9)
			else: g.tube("cloth", [a, (a + b) / 2 - Vector3(0, 0.12, 0), b], [0.02, 0.02, 0.02], 4, 2, Color(0.72, 0.58, 0.38))
	if steel_: # an arch under it
		for s in [-1.0, 1.0]:
			var low := []
			for i in 13: low.append(arc(d, i / 12.0) + side * s * 0.9 - Vector3(0, 0.12 + (1.0 - sin(i / 12.0 * PI)) * minf(far * 0.07, 1.6), 0))
			g.tube("pale", low, range(13).map(func(_i): return 0.05), 5, 4, steel * 0.75)
			for i in range(1, 12): g.tube("pale", [low[i], arc(d, i / 12.0) + side * s * 0.9 - Vector3(0, 0.05, 0)], [0.022, 0.022], 4, 1, steel * 0.8)
	Kit.show_mesh(g.mesh(), t.node)
func settle(p: Vector3) -> void: # after something was taken away: whatever stood on it comes down
	await get_tree().physics_frame
	await get_tree().physics_frame
	for t in main.build.things.duplicate():
		if not is_instance_valid(t.node) or t.has("on") or t.has("span") or Yard.line(t) or t.kind in ["hanglamp", "stable"] or t.node.global_position.distance_to(p) > 24.0: continue
		var q: Vector3 = t.node.global_position
		if t.kind == "frame": continue # photo.gd looks after those
		if main.ray(q + Vector3(0, 0.12, 0), q - Vector3(0, 0.3, 0), 1 | 4): continue
		var h: Dictionary = main.ray(q + Vector3(0, 0.05, 0), q - Vector3(0, 40, 0), 1 | 4)
		if not h: continue
		t.p = h.position; t.up = h.position.y > main.land.y(q.x, q.z) + 0.04
		create_tween().tween_property(t.node, "position", t.p, clampf(sqrt(q.distance_to(t.p)) * 0.4, 0.12, 1.2)).set_ease(Tween.EASE_IN).set_trans(Tween.TRANS_QUAD)

# ---------- what they look like ----------
static func model(g: Geo, k: String) -> void:
	var wood := Color(1.2, 0.95, 0.75)
	var steel := Color(0.62, 0.68, 0.8)
	var brass := Color(1.0, 0.78, 0.4)
	match k:
		"woodbench":
			for i in 3: g.box("planks", Vector3(0, 0.84 - i % 2 * 0.008, -0.24 + i * 0.24), Vector3(1.8, 0.09, 0.235), Vector3.ZERO, wood * (0.95 + 0.05 * i), 2)
			for x in [-0.72, 0.72]:
				for z in [-0.26, 0.26]: g.box("oldplanks", Vector3(x, 0.4, z), Vector3(0.12, 0.8, 0.12), Vector3.ZERO, wood)
				g.box("oldplanks", Vector3(x, 0.2, 0), Vector3(0.08, 0.09, 0.5), Vector3.ZERO, wood)
			g.box("planks", Vector3(0, 0.22, 0), Vector3(1.4, 0.05, 0.5), Vector3.ZERO, wood * 0.8, 2)
			g.box("oldplanks", Vector3(-0.96, 0.76, 0.12), Vector3(0.1, 0.24, 0.34), Vector3.ZERO, wood * 1.1); g.tube("pale", [Vector3(-0.9, 0.72, 0.12), Vector3(-1.12, 0.72, 0.12)], [0.025, 0.025], 6, 1, steel); g.tube("oldplanks", [Vector3(-1.1, 0.72, -0.02), Vector3(-1.1, 0.72, 0.26)], [0.016, 0.016], 5, 1, wood) # a vice
			g.tri("pale", Vector3(-0.1, 0.9, 0.12), Vector3(0.52, 0.9, 0.2), Vector3(0.5, 0.9, 0.02), Vector2.ZERO, Vector2(1, 0), Vector2(1, 0.3), Vector3(0.2, 0, 0.1), steel * 1.2); g.box("bark", Vector3(0.6, 0.915, 0.11), Vector3(0.18, 0.04, 0.16), Vector3(0, 0.1, 0), Color(1.5, 0.9, 0.6)) # a saw
			g.box("oldplanks", Vector3(-0.42, 0.935, -0.1), Vector3(0.34, 0.09, 0.1), Vector3(0, 0.3, 0), wood * 1.2); g.box("pale", Vector3(-0.4, 0.99, -0.105), Vector3(0.03, 0.09, 0.07), Vector3(0.5, 0.3, 0), steel) # a plane
			for i in 3: g.box("planks", Vector3(0.1 + i * 0.05, 0.275 + i * 0.05, 0.02 * i), Vector3(0.9, 0.045, 0.16), Vector3(0, 0.05 * i, 0), wood * (1.0 + i * 0.08))
			for i in 5: g.tube("white", [Vector3(-0.3 + i * 0.1, 0.895, 0.27 - i % 2 * 0.06), Vector3(-0.27 + i * 0.1, 0.92, 0.25 - i % 2 * 0.06), Vector3(-0.24 + i * 0.1, 0.895, 0.27 - i % 2 * 0.06)], [0.008, 0.012, 0.004], 4, 1, Color(0.93, 0.78, 0.55))
		"stonecutter":
			g.box("wall_stone", Vector3(0, 0.38, 0), Vector3(1.2, 0.76, 0.8), Vector3.ZERO, Color.WHITE, 1); g.box("rock", Vector3(0, 0.8, 0), Vector3(1.36, 0.1, 0.94), Vector3.ZERO, Color(1.15, 1.15, 1.2), 2)
			g.box("rock", Vector3(-0.32, 1.0, -0.06), Vector3(0.42, 0.3, 0.36), Vector3(0, 0.2, 0), Color(1.3, 1.28, 1.25)); g.box("rock", Vector3(-0.3, 1.18, -0.05), Vector3(0.26, 0.1, 0.24), Vector3(0, 0.45, 0), Color(1.4, 1.38, 1.35))
			for s in [-1.0, 1.0]: g.box("oldplanks", Vector3(0.36, 1.02, s * 0.12 - 0.1), Vector3(0.1, 0.36, 0.05), Vector3.ZERO, wood) # a round grinding stone in its cradle
			g.tube("rock", [Vector3(0.36, 1.2, -0.17), Vector3(0.36, 1.2, -0.03)], [0.24, 0.24], 12, 1, Color(1.2, 1.15, 1.1))
			for z in [-0.17, -0.03]: g.cap("rock", Vector3(0.36, 1.2, z), 0.24, 12, Vector3(PI / 2 * signf(z + 0.1), 0, 0), Color(1.25, 1.2, 1.15))
			g.tube("pale", [Vector3(0.36, 1.2, -0.03), Vector3(0.36, 1.2, 0.1), Vector3(0.36, 1.06, 0.12), Vector3(0.36, 1.06, 0.22)], [0.018, 0.018, 0.018, 0.024], 5, 1, steel)
			g.tube("pale", [Vector3(-0.02, 0.87, 0.3), Vector3(0.24, 0.87, 0.26)], [0.02, 0.012], 5, 1, steel); g.tube("oldplanks", [Vector3(-0.4, 0.88, 0.33), Vector3(-0.1, 0.88, 0.38)], [0.018, 0.018], 5, 1, wood); g.box("oldplanks", Vector3(-0.44, 0.9, 0.325), Vector3(0.11, 0.1, 0.18), Vector3(0, 0.16, 0), wood * 0.9)
			for i in 5: g.ball("rock", Vector3(0.5 - i * 0.24, 0.03, 0.52 + 0.05 * (i % 2)), Vector3(0.05, 0.04, 0.05), 2, 5, 0.2, i + 1, 1, Color(1.2, 1.2, 1.2))
		"forge":
			g.box("wall_brick", Vector3(-0.35, 0.42, -0.1), Vector3(1.3, 0.84, 1.1), Vector3.ZERO, Color.WHITE, 1); g.box("wall_stone", Vector3(-0.35, 0.87, -0.1), Vector3(1.42, 0.1, 1.2), Vector3.ZERO, Color.WHITE, 1)
			g.box("rock", Vector3(-0.35, 0.93, -0.02), Vector3(0.9, 0.04, 0.7), Vector3.ZERO, Color(0.2, 0.18, 0.2))
			for i in 14: g.ball("white*glow" if i % 3 != 0 else "rock", Vector3(-0.35 + sin(i * 2.4) * 0.3 * sqrt(i / 14.0), 0.97, -0.02 + cos(i * 2.4) * 0.24 * sqrt(i / 14.0)), Vector3(0.07, 0.05, 0.07), 2, 5, 0.25, i + 1, 1, Color(1.0, 0.42 + 0.08 * (i % 4), 0.12) if i % 3 != 0 else Color(0.3, 0.27, 0.3))
			for x in [-0.95, 0.25]: g.box("wall_brick", Vector3(x, 1.2, -0.52), Vector3(0.2, 0.6, 0.24), Vector3.ZERO, Color.WHITE, 1)
			var ho := [Vector3(-1.08, 1.5, 0.3), Vector3(0.38, 1.5, 0.3), Vector3(0.38, 1.5, -0.68), Vector3(-1.08, 1.5, -0.68)]
			var hi := [Vector3(-0.6, 2.0, -0.2), Vector3(-0.1, 2.0, -0.2), Vector3(-0.1, 2.0, -0.62), Vector3(-0.6, 2.0, -0.62)]
			for i in 4: g.quad("pale", ho[i], ho[(i + 1) % 4], hi[(i + 1) % 4], hi[i], Vector3(-0.35, 1.6, -0.2), Vector2(1, 0.6), Color(0.4, 0.34, 0.33) * (1.0 + 0.12 * (i % 2)))
			g.box("wall_brick", Vector3(-0.35, 2.3, -0.41), Vector3(0.5, 0.64, 0.42), Vector3.ZERO, Color.WHITE, 1)
			for s in [-1.0, 1.0]: g.tube("oldplanks", [Vector3(-1.02, 1.05, 0.05 + s * 0.1), Vector3(-1.24, 1.06, 0.05 + s * 0.17)], [0.02, 0.03], 5, 1, wood) # bellows
			g.box("bark", Vector3(-1.16, 1.0, 0.05), Vector3(0.24, 0.12, 0.34), Vector3.ZERO, Color(1.3, 0.75, 0.55))
			g.tube("bark", [Vector3(0.82, 0, 0.28), Vector3(0.82, 0.46, 0.28)], [0.26, 0.24], 8, 1, Color(1.2, 1.0, 0.85)); g.cap("oldplanks", Vector3(0.82, 0.46, 0.28), 0.24, 8, Vector3.ZERO, wood)
			g.box("pale", Vector3(0.82, 0.5, 0.28), Vector3(0.36, 0.08, 0.24), Vector3.ZERO, steel * 0.55); g.box("pale", Vector3(0.82, 0.58, 0.28), Vector3(0.2, 0.1, 0.16), Vector3.ZERO, steel * 0.6); g.box("pale", Vector3(0.8, 0.68, 0.28), Vector3(0.44, 0.11, 0.22), Vector3.ZERO, steel * 0.75); g.tube("pale", [Vector3(1.0, 0.68, 0.28), Vector3(1.3, 0.72, 0.28)], [0.09, 0.012], 6, 1, steel * 0.75) # an anvil
			g.tube("oldplanks", [Vector3(0.66, 0.75, 0.22), Vector3(0.92, 0.76, 0.4)], [0.014, 0.016], 5, 1, wood); g.box("pale", Vector3(0.67, 0.77, 0.23), Vector3(0.09, 0.07, 0.15), Vector3(0, -0.6, 0), steel)
		"hobbytable":
			g.box("planks", Vector3(0, 0.76, 0), Vector3(1.6, 0.07, 0.8), Vector3.ZERO, wood * 1.05, 2)
			for x in [-0.7, 0.7]:
				for z in [-0.32, 0.32]: g.tube("oldplanks", [Vector3(x, 0, z), Vector3(x, 0.35, z), Vector3(x, 0.73, z)], [0.035, 0.05, 0.045], 6, 1, wood)
			g.box("planks", Vector3(0, 1.12, -0.35), Vector3(1.5, 0.05, 0.2), Vector3.ZERO, wood, 2)
			for x in [-0.72, 0.72]: g.box("oldplanks", Vector3(x, 0.96, -0.35), Vector3(0.05, 0.34, 0.2), Vector3.ZERO, wood)
			for i in 6: # little pots of colour
				var c: Color = [Color(0.85, 0.2, 0.22), Color(0.25, 0.42, 0.9), Color(0.95, 0.76, 0.2), Color(0.3, 0.68, 0.36), Color(0.56, 0.3, 0.8), Color(0.95, 0.94, 0.9)][i]
				g.tube("white", [Vector3(-0.58 + i * 0.22, 1.145, -0.35), Vector3(-0.58 + i * 0.22, 1.27, -0.35)], [0.055, 0.06], 7, 1, c); g.cap("white", Vector3(-0.58 + i * 0.22, 1.27, -0.35), 0.06, 7, Vector3.ZERO, c * 1.2); g.tube("bark", [Vector3(-0.58 + i * 0.22, 1.27, -0.35), Vector3(-0.58 + i * 0.22, 1.3, -0.35)], [0.035, 0.035], 6)
			g.box("cloth", Vector3(0.1, 0.8, 0.08), Vector3(0.7, 0.012, 0.46), Vector3(0, 0.06, 0), Color(0.36, 0.58, 0.42))
			g.box("white", Vector3(0.02, 0.812, 0.1), Vector3(0.26, 0.012, 0.32), Vector3(0, -0.2, 0), Color(0.95, 0.9, 0.78)); g.tube("white", [Vector3(0.2, 0.82, 0.22), Vector3(0.38, 0.82, 0.0)], [0.004, 0.012], 5, 1, Color(0.9, 0.35, 0.25))
			g.tube("pale", [Vector3(-0.55, 0.8, 0.16), Vector3(-0.55, 0.93, 0.16)], [0.06, 0.066], 7, 1, brass)
			for i in 4: g.tube("oldplanks", [Vector3(-0.56 + 0.02 * i, 0.86, 0.15 + 0.01 * i), Vector3(-0.63 + 0.05 * i, 1.12 + 0.03 * (i % 2), 0.1 + 0.04 * i)], [0.008, 0.007], 4, 1, wood); g.ball("bark", Vector3(-0.63 + 0.05 * i, 1.13 + 0.03 * (i % 2), 0.1 + 0.04 * i), Vector3(0.014, 0.03, 0.014), 3, 5)
			g.tube("cloth", [Vector3(0.6, 0.8, 0.1), Vector3(0.6, 0.93, 0.1)], [0.06, 0.06], 8, 1, Color(0.8, 0.35, 0.4)); g.cap("oldplanks", Vector3(0.6, 0.935, 0.1), 0.075, 8, Vector3.ZERO, wood)
		"camerabench":
			g.box("planks", Vector3(0, 0.78, 0), Vector3(1.5, 0.08, 0.76), Vector3.ZERO, Color(0.85, 0.62, 0.52), 2); g.box("planks", Vector3(-0.42, 0.38, 0), Vector3(0.6, 0.72, 0.66), Vector3.ZERO, Color(0.75, 0.55, 0.48), 1)
			for i in 3: g.box("oldplanks", Vector3(-0.42, 0.17 + i * 0.23, 0.335), Vector3(0.5, 0.19, 0.02), Vector3.ZERO, wood * 0.9); g.ball("pale", Vector3(-0.42, 0.17 + i * 0.23, 0.36), Vector3(0.022, 0.022, 0.022), 3, 6, 0, 1, 1, brass)
			for z in [-0.3, 0.3]: g.box("oldplanks", Vector3(0.66, 0.38, z), Vector3(0.08, 0.76, 0.08), Vector3.ZERO, wood * 0.8)
			for x in [-0.7, 0.7]: g.tube("oldplanks", [Vector3(x, 0.8, -0.32), Vector3(x, 1.52, -0.32)], [0.025, 0.02], 5, 2, wood) # pictures drying on a line
			g.tube("cloth", [Vector3(-0.7, 1.5, -0.32), Vector3(0, 1.42, -0.32), Vector3(0.7, 1.5, -0.32)], [0.008, 0.008, 0.008], 4, 2, Color(0.8, 0.75, 0.65))
			for i in 4:
				var x := -0.48 + i * 0.32
				var y := 1.33 + absf(x) * 0.09
				g.box("white", Vector3(x, y, -0.32), Vector3(0.2, 0.17, 0.008), Vector3(0, 0, 0.06 * (i % 3 - 1)), Color(0.95, 0.93, 0.88)); g.box("white", Vector3(x, y + 0.006, -0.314), Vector3(0.165, 0.125, 0.006), Vector3(0, 0, 0.06 * (i % 3 - 1)), [Color(0.4, 0.6, 0.75), Color(0.45, 0.6, 0.35), Color(0.75, 0.55, 0.38), Color(0.5, 0.42, 0.62)][i]); g.box("oldplanks", Vector3(x, y + 0.095, -0.312), Vector3(0.02, 0.05, 0.02), Vector3.ZERO, wood)
			for i in 2: g.box("pale", Vector3(0.12 + i * 0.36, 0.84, 0.08), Vector3(0.32, 0.05, 0.26), Vector3.ZERO, Color(0.75, 0.75, 0.78)); g.box("white", Vector3(0.12 + i * 0.36, 0.862, 0.08), Vector3(0.27, 0.012, 0.21), Vector3.ZERO, [Color(0.62, 0.25, 0.2), Color(0.3, 0.45, 0.5)][i])
			g.box("bark", Vector3(-0.42, 0.93, 0.02), Vector3(0.24, 0.2, 0.18), Vector3(0, 0.3, 0), Color(1.0, 0.65, 0.5)); g.tube("pale", [Vector3(-0.39, 0.93, 0.1), Vector3(-0.35, 0.93, 0.22)], [0.07, 0.06], 9, 1, brass); g.cap("white", Vector3(-0.35, 0.93, 0.22), 0.05, 9, Vector3(PI / 2, 0.3, 0), Color(0.35, 0.5, 0.7))
		"swordrack":
			for x in [-0.45, 0.45]: g.box("oldplanks", Vector3(x, 0.55, 0), Vector3(0.09, 1.1, 0.1), Vector3.ZERO, wood); g.box("oldplanks", Vector3(x, 0.04, 0), Vector3(0.12, 0.08, 0.5), Vector3.ZERO, wood)
			for i in 3:
				var y := 0.38 + i * 0.28
				for x in [-0.45, 0.45]: g.tube("oldplanks", [Vector3(x, y - 0.04, 0.03), Vector3(x, y - 0.05, 0.14), Vector3(x, y + 0.01, 0.17)], [0.022, 0.02, 0.015], 5, 1, wood * 1.1)
				g.box("pale", Vector3(0.08, y, 0.12), Vector3(0.92, 0.055, 0.014), Vector3.ZERO, steel * 1.15); g.box("pale", Vector3(-0.4, y, 0.12), Vector3(0.03, 0.18, 0.035), Vector3.ZERO, brass); g.tube("bark", [Vector3(-0.42, y, 0.12), Vector3(-0.64, y, 0.12)], [0.02, 0.018], 5, 1, Color(1.2, 0.7, 0.5))
			g.box("oldplanks", Vector3(0, 1.08, 0), Vector3(1.05, 0.08, 0.1), Vector3.ZERO, wood)
		"steellamp":
			g.tube("pale", [Vector3(0, 0, 0), Vector3(0, 0.1, 0), Vector3(0, 0.16, 0), Vector3(0, 2.0, 0)], [0.2, 0.18, 0.06, 0.04], 8, 2, steel * 0.7); g.tube("pale", [Vector3(0, 0.9, 0), Vector3(0, 0.98, 0)], [0.06, 0.06], 8, 1, steel)
			g.box("pale", Vector3(0, 2.02, 0), Vector3(0.24, 0.04, 0.24), Vector3.ZERO, steel * 0.7); g.box("white*glow", Vector3(0, 2.18, 0), Vector3(0.16, 0.26, 0.16), Vector3.ZERO, Color(1.0, 0.82, 0.5))
			for x in [-0.1, 0.1]:
				for z in [-0.1, 0.1]: g.box("pale", Vector3(x, 2.18, z), Vector3(0.022, 0.3, 0.022), Vector3.ZERO, steel * 0.7)
			g.tube("pale", [Vector3(0, 2.33, 0), Vector3(0, 2.46, 0), Vector3(0, 2.54, 0)], [0.19, 0.04, 0.01], 4, 1, steel * 0.7)
		"steelgate":
			for i in 9: var x := -0.8 + i * 0.2; var y := 1.1 + 0.18 * cos(x * 1.8); g.box("pale", Vector3(x, y / 2 + 0.05, 0), Vector3(0.03, y, 0.03), Vector3.ZERO, steel * 0.75); g.tube("pale", [Vector3(x, y + 0.04, 0), Vector3(x, y + 0.16, 0)], [0.032, 0.002], 4, 1, steel)
			for y in [0.22, 0.95]: g.box("pale", Vector3(0, y, 0), Vector3(1.7, 0.045, 0.045), Vector3.ZERO, steel * 0.7)
			for s in [-1.0, 1.0]:
				var curl := []
				for i in 11: var a := i * 0.62; curl.append(Vector3(s * (0.4 + cos(a) * (0.24 - i * 0.018)), 0.58 + sin(a) * (0.24 - i * 0.018), 0.02))
				g.tube("pale", curl, range(11).map(func(_i): return 0.014), 4, 2, steel)
		"bookshelf":
			for x in [-0.66, 0.66]: g.box("planks", Vector3(x, 0.95, 0), Vector3(0.07, 1.9, 0.36), Vector3.ZERO, wood, 1)
			g.box("planks", Vector3(0, 0.95, -0.165), Vector3(1.3, 1.86, 0.03), Vector3.ZERO, wood * 0.7, 2)
			for i in 5: g.box("planks", Vector3(0, 0.06 + i * 0.455, 0), Vector3(1.3, 0.05, 0.35), Vector3.ZERO, wood, 1)
			var r := RandomNumberGenerator.new()
			r.seed = 5
			for i in 4:
				var x := -0.6
				while x < 0.5:
					var w := r.randf_range(0.045, 0.09); var h := r.randf_range(0.24, 0.37)
					if r.randf() < 0.86: g.box("white", Vector3(x + w / 2, 0.09 + i * 0.455 + h / 2, 0.01 + r.randf_range(-0.02, 0.03)), Vector3(w - 0.006, h, 0.22), Vector3(0, 0, r.randf_range(-0.04, 0.04)), [Color(0.55, 0.2, 0.2), Color(0.22, 0.3, 0.52), Color(0.25, 0.42, 0.28), Color(0.62, 0.46, 0.2), Color(0.42, 0.26, 0.5), Color(0.75, 0.68, 0.54)][r.randi() % 6])
					x += w
			g.ball("bone", Vector3(0.5, 1.56, 0.06), Vector3(0.07, 0.08, 0.08), 4, 7) if false else g.tube("pale", [Vector3(0.5, 1.45, 0.06), Vector3(0.5, 1.6, 0.06)], [0.05, 0.03], 7, 1, brass)
		"birdhouse":
			g.tube("bark", [Vector3(0, 0, 0), Vector3(0, 1.5, 0)], [0.05, 0.04], 6, 3); g.box("planks", Vector3(0, 1.72, 0), Vector3(0.34, 0.4, 0.32), Vector3.ZERO, Color(1.5, 0.75, 0.6), 1)
			for s in [-1.0, 1.0]: g.box("roof_wood", Vector3(s * 0.13, 2.0, 0), Vector3(0.36, 0.035, 0.44), Vector3(0, 0, s * -0.75), Color(0.7, 0.85, 1.1), 1)
			g.tri("planks", Vector3(-0.17, 1.92, 0.16), Vector3(0.17, 1.92, 0.16), Vector3(0, 2.07, 0.16), Vector2.ZERO, Vector2(1, 0), Vector2(0.5, 0.5), Vector3(0, 1.9, 0), Color(1.5, 0.75, 0.6)); g.cap("white", Vector3(0, 1.76, 0.163), 0.06, 9, Vector3(PI / 2, 0, 0), Color(0.08, 0.06, 0.07)); g.tube("oldplanks", [Vector3(0, 1.64, 0.15), Vector3(0, 1.64, 0.26)], [0.012, 0.012], 5, 1, wood)
		"wardrobe":
			g.box("planks", Vector3(0, 1.05, 0), Vector3(1.3, 1.9, 0.62), Vector3.ZERO, wood * 0.9, 2); g.box("planks", Vector3(0, 2.04, 0), Vector3(1.44, 0.1, 0.74), Vector3.ZERO, wood * 1.1, 2); g.box("planks", Vector3(0, 0.08, 0), Vector3(1.4, 0.16, 0.7), Vector3.ZERO, wood, 2)
			for s in [-1.0, 1.0]: g.box("planks", Vector3(s * 0.32, 1.1, 0.32), Vector3(0.6, 1.66, 0.03), Vector3.ZERO, wood * 1.15, 1); g.box("oldplanks", Vector3(s * 0.32, 1.45, 0.34), Vector3(0.42, 0.7, 0.02), Vector3.ZERO, wood * 0.9); g.box("oldplanks", Vector3(s * 0.32, 0.65, 0.34), Vector3(0.42, 0.5, 0.02), Vector3.ZERO, wood * 0.9); g.ball("pale", Vector3(s * 0.07, 1.06, 0.36), Vector3(0.03, 0.03, 0.03), 3, 6, 0, 1, 1, brass)
			var top := []
			for i in 9: top.append(Vector3(-0.6 + i * 0.15, 2.1 + 0.14 * cos((i - 4) * 0.36), 0.3))
			g.tube("oldplanks", top, range(9).map(func(_i): return 0.035), 6, 2, wood * 1.1)
		"grandbed":
			g.box("planks", Vector3(0, 0.3, 0), Vector3(1.7, 0.2, 2.3), Vector3.ZERO, wood, 2); g.box("planks", Vector3(0, 0.85, -1.12), Vector3(1.7, 1.1, 0.08), Vector3.ZERO, wood * 0.9, 2)
			for x in [-0.82, 0.82]:
				for z in [-1.1, 1.1]: g.tube("oldplanks", [Vector3(x, 0, z), Vector3(x, 0.5, z), Vector3(x, 0.6, z), Vector3(x, 2.25, z)], [0.07, 0.06, 0.045, 0.04], 7, 3, wood); g.ball("oldplanks", Vector3(x, 2.33, z), Vector3(0.06, 0.09, 0.06), 4, 7, 0, 1, 1, wood * 1.2)
				g.box("oldplanks", Vector3(x, 2.2, 0), Vector3(0.06, 0.08, 2.2), Vector3.ZERO, wood)
				for z in [-0.96, 0.96]: g.tube("cloth", [Vector3(x, 2.16, z), Vector3(x * 0.99, 1.2, z * 0.93), Vector3(x, 1.05, z), Vector3(x, 0.36, z * 0.96)], [0.14, 0.07, 0.05, 0.12], 6, 2, Color(0.42, 0.3, 0.7))
			for z in [-1.1, 1.1]: g.box("oldplanks", Vector3(0, 2.2, z), Vector3(1.64, 0.08, 0.06), Vector3.ZERO, wood)
			g.box("cloth", Vector3(0, 2.25, 0), Vector3(1.62, 0.03, 2.2), Vector3.ZERO, Color(0.36, 0.26, 0.62), 2)
			Wares.cushion(g, "cloth", Vector3(0, 0.5, 0.02), Vector3(0.78, 0.12, 1.06), Vector3.ZERO, Color(0.95, 0.93, 0.88)); Wares.cushion(g, "whitefur", Vector3(0, 0.6, 0.3), Vector3(0.82, 0.07, 0.76), Vector3.ZERO, Color(0.8, 0.82, 1.0))
			for s in [-1.0, 1.0]: Wares.cushion(g, "cloth", Vector3(s * 0.36, 0.7, -0.76), Vector3(0.3, 0.08, 0.2), Vector3(0.35, 0, 0), Color(1, 0.98, 0.94))
		"longtable":
			for i in 3: g.box("planks", Vector3(0, 0.76, -0.3 + i * 0.3), Vector3(3.2, 0.08, 0.295), Vector3.ZERO, wood * (0.95 + 0.05 * (i % 2)), 2)
			for x in [-1.3, 0.0, 1.3]: g.box("oldplanks", Vector3(x, 0.38, 0), Vector3(0.12, 0.7, 0.5), Vector3.ZERO, wood); g.box("oldplanks", Vector3(x, 0.05, 0), Vector3(0.16, 0.1, 0.8), Vector3.ZERO, wood)
			g.box("cloth", Vector3(0, 0.803, 0), Vector3(2.7, 0.012, 0.36), Vector3.ZERO, Color(0.7, 0.24, 0.26), 2)
			for s in [-1.0, 1.0]: g.box("cloth", Vector3(s * 1.0, 0.808, 0), Vector3(0.05, 0.012, 0.37), Vector3.ZERO, Color(0.95, 0.75, 0.35)); g.tube("pale", [Vector3(s * 0.45, 0.8, 0), Vector3(s * 0.45, 0.83, 0), Vector3(s * 0.45, 0.86, 0), Vector3(s * 0.45, 1.0, 0)], [0.07, 0.06, 0.02, 0.025], 7, 1, brass); g.tube("white", [Vector3(s * 0.45, 1.0, 0), Vector3(s * 0.45, 1.18, 0)], [0.022, 0.02], 6, 1, Color(0.95, 0.92, 0.82))
		"throne":
			g.box("planks", Vector3(0, 0.08, 0), Vector3(1.3, 0.16, 1.15), Vector3.ZERO, wood * 0.8, 2); g.box("planks", Vector3(0, 0.36, 0.0), Vector3(0.96, 0.42, 0.84), Vector3.ZERO, wood, 2); g.box("planks", Vector3(0, 1.2, -0.42), Vector3(1.0, 1.5, 0.1), Vector3(-0.06, 0, 0), wood, 2)
			for s in [-1.0, 1.0]:
				g.tube("oldplanks", [Vector3(s * 0.52, 0.16, -0.42), Vector3(s * 0.52, 1.9, -0.5), Vector3(s * 0.52, 2.3, -0.52)], [0.07, 0.06, 0.005], 6, 3, wood * 1.1); g.box("oldplanks", Vector3(s * 0.5, 0.82, 0.02), Vector3(0.13, 0.08, 0.84), Vector3.ZERO, wood * 1.1); g.box("oldplanks", Vector3(s * 0.5, 0.5, 0.38), Vector3(0.1, 0.6, 0.1), Vector3.ZERO, wood); g.ball("pale", Vector3(s * 0.5, 0.87, 0.44), Vector3(0.075, 0.07, 0.075), 4, 7, 0, 1, 1, brass)
			var up := []
			for i in 7: up.append(Vector3(-0.5 + i / 6.0, 1.95 + 0.26 * sin(i / 6.0 * PI), -0.48))
			g.tube("oldplanks", up, range(7).map(func(_i): return 0.05), 6, 2, wood * 1.1); g.ball("white*glow", Vector3(0, 2.02, -0.42), Vector3(0.09, 0.15, 0.06), 3, 6, 0, 1, 1, Color(0.6, 0.95, 1.0))
			Wares.cushion(g, "cloth", Vector3(0, 0.62, 0.02), Vector3(0.42, 0.08, 0.38), Vector3.ZERO, Color(0.7, 0.2, 0.28)); Wares.cushion(g, "cloth", Vector3(0, 1.25, -0.345), Vector3(0.36, 0.48, 0.05), Vector3(-0.06, 0, 0), Color(0.7, 0.2, 0.28))
		"steelchair":
			for x in [-0.24, 0.24]: g.tube("pale", [Vector3(x, 0, 0.26), Vector3(x, 0.46, 0.22)], [0.018, 0.018], 5, 1, steel); g.tube("pale", [Vector3(x, 0, -0.28), Vector3(x, 0.46, -0.22), Vector3(x, 0.98, -0.32)], [0.018, 0.018, 0.018], 5, 1, steel)
			for i in 4: g.box("planks", Vector3(0, 0.48, 0.18 - i * 0.12), Vector3(0.54, 0.03, 0.105), Vector3.ZERO, wood * 1.1)
			g.tube("pale", [Vector3(-0.24, 0.98, -0.32), Vector3(0, 1.08, -0.335), Vector3(0.24, 0.98, -0.32)], [0.018, 0.018, 0.018], 5, 1, steel)
			for i in 5: g.tube("pale", [Vector3(-0.16 + i * 0.08, 0.48, -0.225), Vector3(-0.16 + i * 0.08, 1.05 - absf(i - 2) * 0.03, -0.33)], [0.01, 0.01], 4, 1, steel * 1.1)
