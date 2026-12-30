class_name Pages extends RefCounted
# The big screens: satchel, spells, building, storage, the cauldron, the title, your worlds and the menu. hud.gd has the pieces they are made of.
# Every word here is SUGGESTED, JC has not looked at them yet.
const TABS := [["b_bag", "s_bag", "Satchel", "Tab", "panel", "gold"], ["b_spells", "s_star", "Spells", "V", "spells", "violet"], ["b_plans", "s_hammer", "Build", "B", "plans", "orange"], ["b_notes", "s_book", "Notes", "N", "notes", "teal"], ["b_wizard", "s_c_hat", "Wizard", "C", "wizard", "blue"], ["b_album", "s_photo", "Album", "P", "album", "green"], ["b_menu", "s_menu", "Menu", "Esc", "menu", "dark"]]
const SEALS := ["s_ember", "s_wing", "s_hut", "s_sprout", "s_glow", "s_flashbulb", "s_backfire", "s_call"] # one for each kind of spell
const COLS := ["red", "blue", "orange", "green", "gold", "teal", "violet", "dark"]
const GLOW := {"red": Color(1.0, 0.45, 0.4), "blue": Color(0.45, 0.72, 1.0), "orange": Color(1.0, 0.68, 0.35), "green": Color(0.55, 0.95, 0.5), "gold": Color(1.0, 0.86, 0.45), "teal": Color(0.4, 0.95, 0.9), "violet": Color(0.8, 0.6, 1.0), "dark": Color(0.6, 0.7, 1.0)}
const TITLE := Color(1, 0.93, 0.68)
const SOFT := Color(0.8, 0.88, 1.0)
const GOOD := Color(0.62, 1.0, 0.58)
const BAD := Color(1.0, 0.62, 0.5)
var h: Hud
var main: Node
var school := 0
var spell := "" # the one you are looking at
var plan := "" # the station you are looking at

func ribbon(W: float) -> void: # one row of tabs, the same on every page
	var x := W / 2 - TABS.size() * 118 / 2.0
	h.pane(Rect2(x - 14, -40, TABS.size() * 118 + 28, 98), 0, 30)
	for i in TABS.size():
		var t: Array = TABS[i]
		var r := Rect2(x + i * 118 + 3, 7, 112, 42)
		var on: bool = main.mode == t[4]
		h.press_(t[0], r, on, "capsule_hot" if on else ("capsule_down" if r.has_point(h.mouse()) else "p_dark"))
		h.draw_texture_rect(Kit.ui(t[1]), Rect2(r.position + Vector2(9, 7), Vector2(28, 28)), false)
		h.text(t[2], r.position + Vector2(40, 20), 15, Color.WHITE if on else SOFT, false)
		h.keycap(t[3], Vector2(r.end.x - 10, r.end.y + 1), 9)
func money(cost: Dictionary, at: Vector2, step := 58.0, mid := false, px := 15) -> void: # pictures of what it takes. Green when you have it
	var s := px * 2.0
	if mid: at.x -= step * (cost.size() - 1) / 2.0 + px * 0.55
	for k in cost:
		var ok: bool = main.count(k) >= cost[k]
		h.draw_texture_rect(Kit.tex("i_" + k), Rect2(at + Vector2(-s / 2, -s / 2), Vector2(s, s)), false, Color.WHITE if ok else Color(0.62, 0.62, 0.72)); h.text(str(cost[k]), at + Vector2(s / 2 + h.wide(str(cost[k]), px) / 2 - 1, px * 0.4), px, GOOD if ok else BAD)
		if Rect2(at + Vector2(-16, -18), Vector2(step - 2, 36)).has_point(h.mouse()): h.hover_say = "%s: you have %d" % [Kit.ITEMS[k][0], main.count(k)]
		at.x += step
func stage(r: Rect2, t: Texture2D, c: Color) -> void: stage_(h, r, t, c)
static func stage_(h: Hud, r: Rect2, t: Texture2D, c: Color) -> void: # a lit window with something real in it
	h.hole(r, 20)
	h.fade(r.grow(-5), Color(c.r * 0.34, c.g * 0.34, c.b * 0.4, 0.9), Color(c.r * 0.1, c.g * 0.1, c.b * 0.16, 0.9)); var m := r.get_center() + Vector2(0, r.size.y * 0.1)
	for i in 5: h.draw_circle(m, r.size.y * (0.46 - i * 0.07), Color(c.r, c.g, c.b, 0.045))
	if t:
		var s := minf(r.size.x / t.get_width(), r.size.y / t.get_height())
		var z := Vector2(t.get_width(), t.get_height()) * s; h.draw_texture_rect(t, Rect2(r.get_center() - z / 2, z), false)

# ---------- the satchel ----------
const SORT_PICS := ["s_bag", "i_mushroom", "i_stew", "i_chair", "i_redpaint", "i_hammer", "i_firejar", "i_feather"]
func satchel(W: float, H: float) -> void:
	h.veil(Color(0.03, 0.02, 0.09, 0.6)); ribbon(W)
	var tall := H - 212
	var a := Rect2(W / 2 - 598, 82, 772, tall)
	var b := Rect2(W / 2 + 190, 82, 408, tall)
	h.pane(a, 0); h.pane(b, 1)
	h.hover_item = ""
	var o := a.position
	h.text("Satchel", o + Vector2(24, 34), 27, TITLE, false)
	h.search(Rect2(o + Vector2(330, 17), Vector2(230, 36))); h.btn("order", Rect2(o + Vector2(576, 15), Vector2(178, 40)), ["Newest first", "By name", "Most first"][h.order], 15)
	for i in 8:
		var r := Rect2(o + Vector2(16, 68 + i * 48), Vector2(166, 44))
		var on := h.shelf_ == i
		h.press_("sort_%d" % i, r, on, "capsule_hot" if on else ("capsule_down" if r.has_point(h.mouse()) else "p_dark"))
		h.draw_texture_rect(Kit.tex(SORT_PICS[i]) if SORT_PICS[i].begins_with("i_") else Kit.ui(SORT_PICS[i]), Rect2(r.position + Vector2(12, 7), Vector2(30, 30)), false); h.text(["Everything", "Ingredients", "Food", "Furniture", "Paint, dye", "Tools", "To throw", "Staff parts"][i], r.position + Vector2(47, 21), 14, Color.WHITE if on else SOFT, false)
	var ks := h.listed()
	var rows := int((tall - 78) / 70)
	h.grid(ks, main.bag, "item_", o + Vector2(194, 66), 8, rows, 70, 0)
	if ks.is_empty(): h.text("Nothing yet. Hit a tree with your staff" if main.bag.is_empty() else "Nothing like that in here", o + Vector2(474, 220), 18, SOFT)
	# what you are pointing at, as a real thing
	if not main.bag.has(h.shown): h.shown = ks[0] if ks else ""
	var k: String = h.shown
	var q := b.position
	var view := Rect2(q + Vector2(16, 16), Vector2(376, tall - 292))
	if k == "": stage(view, null, GLOW.violet); h.text("Point at something", b.get_center(), 18, SOFT); return
	stage(view, h.show_.big(k), GLOW.violet); h.text("x%d" % main.count(k), Vector2(view.end.x - 32, view.end.y - 22), 20)
	var use: String = Kit.ITEMS[k][1]
	var y := view.end.y + 28
	h.text(Kit.ITEMS[k][0], Vector2(b.get_center().x, y), 25, TITLE); y += 31
	var tell: String = {"eat": "Food. Heals %d" % Kit.FOOD[k][0] if Kit.FOOD.has(k) else "Food", "place": "Furniture. Set it down anywhere", "paint": "Paint what you built", "dye": "Dye your robe, or furniture", "throw": "Something to throw", "part": "Goes on your staff", "tool": "A tool for your hand", "carve": "For carving runes"}.get(use, "For building, and for the cauldron" if k in main.build.mats else "For the cauldron and your workbenches")
	h.text(tell, Vector2(b.get_center().x, y), 15, SOFT); y += 24
	var from := ""
	var into := []
	for i in main.found:
		var z: Array = Kit.RECIPES[i]
		if z[2] == k and from == "": from = z[0] + " " + z[1]
		if (z[0] == k or z[1] == k) and not z[2] in into: into.append(z[2])
	if from != "":
		h.text("Made from", Vector2(q.x + 24, y + 14), 14, SOFT, false)
		for i in 2: var f := from.get_slice(" ", i); h.draw_texture_rect(Kit.tex("i_" + f), Rect2(q.x + 118 + i * 46, y - 4, 36, 36), false)
		h.text("+", Vector2(q.x + 159, y + 13), 15)
	else: h.text("Found out in the world" if use == "part" or Kit.sorted_as(k, "raw") else "", Vector2(q.x + 24, y + 14), 14, SOFT, false)
	y += 44
	h.text("Makes" if into else "Nothing brewed with it yet", Vector2(q.x + 24, y + 14), 14, SOFT, false)
	for i in mini(into.size(), 7):
		var r := Rect2(q.x + 82 + i * 43, y - 5, 38, 38); h.draw_texture_rect(h.show_.pic(into[i]), r, false)
		if r.has_point(h.mouse()): h.hover_say = Kit.ITEMS[into[i]][0]
	y = b.end.y - 56
	if use != "":
		h.btn("use_" + k, Rect2(q.x + 20, y, 176, 44), "Put on staff" if use == "part" else "Hold it", 18, "p_green"); h.keycap("1", Vector2(q.x + 226, y + 14), 12); h.text("to", Vector2(q.x + 249, y + 14), 13, SOFT); h.keycap("9", Vector2(q.x + 272, y + 14), 12); h.text("or drag: on your bar", Vector2(q.x + 212, y + 37), 13, SOFT, false)
	else: h.text("Throw it in a cauldron and see" if not k in main.build.mats else "Press B to build with it", Vector2(b.get_center().x, y + 22), 15, SOFT)

# ---------- spells: a deck of cards, in six schools ----------
func card(id: String, r: Rect2, known: bool, hot := false, words := false) -> void:
	var g := 0
	for i in Kit.GROUPS.size(): if id in Kit.GROUPS[i][2]: g = i
	var k := r.size.x / 200.0
	if not known:
		h.draw_texture_rect(Kit.ui("card_back"), r, false, Color(1.25, 1.25, 1.35) if hot else Color(0.86, 0.86, 0.96)); h.draw_texture_rect(Kit.ui("s_unknown"), Rect2(r.get_center() - Vector2.ONE * 32 * k, Vector2.ONE * 64 * k), false)
		var part: float = float(main.magic.deeds.get(id, 0)) / Kit.SPELLS[id][5]
		if part > 0: h.draw_arc(r.get_center(), 88 * k, -PI / 2, -PI / 2 + TAU * minf(part, 1), 40, Color(1, 0.88, 0.45), 9 * k)
		return
	var c: Color = GLOW[COLS[g]]
	var win := Rect2(r.position + Vector2(14, 40) * k, Vector2(172, 132) * k)
	h.fade(win, Color(c.r * 0.75, c.g * 0.75, c.b * 0.85), Color(c.r * 0.22, c.g * 0.22, c.b * 0.35))
	var t: Texture2D = h.show_.card(id)
	if t: h.draw_texture_rect_region(t, win, Rect2(t.get_width() * 0.09, t.get_height() * 0.14, t.get_width() * 0.82, t.get_width() * 0.82 * 132.0 / 172.0))
	else: h.draw_texture_rect(Kit.ui("s_" + id), Rect2(win.get_center() - Vector2.ONE * 44 * k, Vector2.ONE * 88 * k), false)
	h.draw_texture_rect(Kit.ui("card_" + COLS[g]), r, false, Color(1.15, 1.15, 1.15) if hot else Color.WHITE)
	var name_: String = Kit.SPELLS[id][0]
	var px := clampi(int(20 * k), 11, 24)
	while px > 9 and h.wide(name_, px) > 172 * k: px -= 1
	h.text(name_, r.position + Vector2(100, 22) * k, px, TITLE)
	h.draw_texture_rect(Kit.ui("b_" + COLS[g]), Rect2(r.position + Vector2(76, 156) * k, Vector2(48, 48) * k), false); h.draw_texture_rect(Kit.ui("s_" + id), Rect2(r.position + Vector2(85, 165) * k, Vector2(30, 30) * k), false)
	if words: return
	for z in main.magic.rank(id): h.star(r.position + Vector2(100 + (z - (main.magic.rank(id) - 1) / 2.0) * 34, 238) * k, 15 * k)
func spells(W: float, H: float) -> void:
	h.veil(Color(0.05, 0.01, 0.12, 0.66)); ribbon(W)
	h.hover_spell = ""
	var tall := H - 212
	var a := Rect2(W / 2 - 598, 82, 196, tall)
	var m := Rect2(W / 2 - 414, 82, 588, tall)
	var b := Rect2(W / 2 + 190, 82, 408, tall)
	h.pane(a, 1); h.pane(m, 1); h.pane(b, 1)
	h.text("Spells", a.position + Vector2(22, 34), 27, TITLE, false); h.text("%d of %d" % [main.magic.known.size(), Kit.SPELLS.size()], a.position + Vector2(158, 36), 14, SOFT)
	for i in Kit.GROUPS.size():
		var g: Array = Kit.GROUPS[i]
		var r := Rect2(a.position + Vector2(12, 60 + i * minf((tall - 68) / Kit.GROUPS.size(), 72)), Vector2(176, minf((tall - 68) / Kit.GROUPS.size(), 72) - 7))
		var on := school == i
		var kn: int = g[2].filter(func(k): return main.magic.known.has(k)).size()
		h.press_("school_%d" % i, r, on, "")
		h.box_(r, GLOW[COLS[i]] * (0.62 if on else (0.42 if r.has_point(h.mouse()) else 0.24)), GLOW[COLS[i]] if on else Color(0.5, 0.58, 0.85, 0.55), 20)
		h.draw_texture_rect(Kit.ui("b_" + COLS[i]), Rect2(r.position + Vector2(7, r.size.y / 2 - 24), Vector2(48, 48)), false); h.draw_texture_rect(Kit.ui(SEALS[i]), Rect2(r.position + Vector2(16, r.size.y / 2 - 15), Vector2(30, 30)), false)
		h.text(g[0], r.position + Vector2(62, 23), 12 if g[0].length() > 15 else (14 if g[0].length() > 12 else 15), Color.WHITE, false)
		h.meter(Rect2(r.position + Vector2(63, 40), Vector2(100, 9)), float(kn) / g[2].size(), GLOW[COLS[i]])
		if r.has_point(h.mouse()): h.hover_say = "%d of %d learned" % [kn, g[2].size()]
	var l: Array = Kit.GROUPS[school][2]
	if not spell in l:
		var kn: Array = l.filter(func(k): return main.magic.known.has(k)); spell = kn[0] if kn else l[0]
	var ch := minf((tall - 24) / 3.0 - 6, 158.0)
	var cw := ch / 1.4
	var cols := 5
	if l.size() <= 10: cols = 3 if l.size() <= 6 else (4 if l.size() <= 8 else 5); cw = minf((m.size.x - 36) / cols - 4, ((tall - 24) / 2.0 - 8) / 1.4); ch = cw * 1.4 # fewer cards, bigger cards
	var deep := ceili(l.size() / float(cols))
	for i in l.size():
		var id: String = l[i]
		var n := mini(cols, l.size() - (i / cols) * cols)
		var r := Rect2(m.position + Vector2(m.size.x / 2 + (i % cols - n / 2.0) * (cw + 4) + 2, (tall - deep * (ch + 6)) / 2 + 3 + (i / cols) * (ch + 6)), Vector2(cw, ch))
		var kn: bool = main.magic.known.has(id)
		var on := r.has_point(h.mouse())
		if on:
			if spell != id: spell = id; h.show_.again()
			if kn: h.hover_spell = id
		if kn: h.hots.append(["spell_" + id, r, 0])
		var s := h.swell("card" + id, 1.09 if on else 1.0)
		if spell == id: h.box_(r.grow(3), Color(0, 0, 0, 0), Color(1, 0.94, 0.6), 14, 3)
		h.draw_set_transform(r.get_center(), 0.02 * sin(Time.get_ticks_msec() * 0.002 + i) if on else 0.0, Vector2(s, s)); card(id, Rect2(-r.size / 2, r.size), kn, on); h.draw_set_transform(Vector2.ZERO)
		if kn and main.slots.has(id): h.keycap(str(main.slots.find(id) + 1), r.position + Vector2(r.size.x - 9, r.size.y - 9), 10)
	# the one you are looking at, acted out
	about(spell, b, main.magic.known.has(spell))
func about(id: String, b: Rect2, kn: bool) -> void:
	var view := Rect2(b.position + Vector2(16, 16), Vector2(b.size.x - 32, (b.size.x - 32) * 0.75))
	var c: Color = GLOW[COLS[school]]
	stage(view, h.show_.spell(id) if kn else null, c)
	var x := b.get_center().x
	var y := view.end.y + 28
	if not kn:
		card(id, Rect2(view.get_center() - Vector2(86, 120), Vector2(172, 240)), false); h.text("Not yet", Vector2(x, y), 24, TITLE); y += 32
		for w in h.wrap_text(Kit.SPELLS[id][4], b.size.x - 60, 16): h.text(w, Vector2(x, y), 16, SOFT); y += 22
		return
	h.text(Kit.SPELLS[id][0], Vector2(x, y), 26, TITLE); y += 30
	for z in 5: h.star(Vector2(x - 44 + z * 22, y), 9, z < main.magic.rank(id))
	y += 27
	y = h.hints(Kit.SPELLS[id][3], Vector2(b.position.x + 26, y), b.size.x - 50, 15)
	h.keycap("1", Vector2(b.position.x + 34, b.end.y - 25), 11); h.text("to", Vector2(b.position.x + 56, b.end.y - 24), 13, SOFT); h.keycap("9", Vector2(b.position.x + 78, b.end.y - 25), 11); h.text("or drag it to put it on your bar", Vector2(b.position.x + 98, b.end.y - 24), 14, SOFT, false)
func wheel(W: float, H: float) -> void: # hold F: pick a school, and its cards fan out
	var c := Vector2(W / 2, H / 2 - 14)
	h.draw_rect(Rect2(0, 0, W, H), Color(0.03, 0.01, 0.1, 0.5))
	var n := Kit.GROUPS.size()
	var at: Vector2 = main.wheel_at
	var far := at.length()
	if far > 34 and far < 132: school = posmod(roundi((at.angle() + PI / 2) / TAU * n), n)
	h.wheel_pick = ""
	var kn: Array = Kit.GROUPS[school][2].filter(func(k): return main.magic.known.has(k))
	var mid := -PI / 2 + school * TAU / n
	var spots := []
	for i in kn.size():
		var first := mini(kn.size(), 5)
		var out_ := i >= 5
		var m := kn.size() - 5 if out_ else first
		var j := i - 5 if out_ else i
		var a := mid + (j - (m - 1) / 2.0) * (0.262 if out_ else 0.385)
		spots.append([kn[i], Vector2.from_angle(a) * (292.0 if out_ else 186.0), a])
	var best := 80.0
	if far >= 132: for q in spots: if q[1].distance_to(at) < best: best = q[1].distance_to(at); h.wheel_pick = q[0]
	for q in spots:
		var on: bool = q[0] == h.wheel_pick
		var s := h.swell("w" + q[0], 1.28 if on else 1.0, 0.3)
		var lean: float = wrapf(q[2] + PI / 2, -PI, PI)
		if absf(lean) > PI / 2: lean = wrapf(lean + PI, -PI, PI) # never upside down
		h.draw_set_transform(c + q[1], lean * 0.55, Vector2(s, s)); var r := Rect2(-32, -45, 64, 90)
		card(q[0], r, true, on); var wt: float = main.magic.wait.get(q[0], 0.0)
		if wt > 0.05: h.draw_rect(r, Color(0.02, 0.02, 0.1, 0.6)); h.text(str(ceili(wt)), Vector2.ZERO, 22)
		h.draw_set_transform(Vector2.ZERO)
	for i in n:
		var p := c + Vector2.from_angle(-PI / 2 + i * TAU / n) * 88
		var some: bool = Kit.GROUPS[i][2].any(func(k): return main.magic.known.has(k))
		h.glass("", p, h.swell("sch%d" % i, 38.0 if i == school else 29.0, 20.0), COLS[i], SEALS[i], "", i == school, not some)
	var nm: Array = h.wrap_text(Kit.GROUPS[school][0], 90, 15)
	for i in nm.size(): h.text(nm[i], c + Vector2(0, (i - (nm.size() - 1) / 2.0) * 18), 15, TITLE)
	if kn.is_empty(): h.text("None yet", c + Vector2(0, 26), 13, SOFT)
	h.draw_circle(c + at, 7, Color(0.05, 0.05, 0.2, 0.7)); h.draw_circle(c + at, 5, Color.WHITE)
	# the card in your hand, on the side where there is room
	var left := cos(mid) > 0.1
	var b := Rect2(c.x - 560 if left else c.x + 250, c.y - 235, 310, 420)
	if absf(cos(mid)) < 0.1: b.position.x = c.x + 250
	if h.wheel_pick != "":
		h.pane(b, 1); var view := Rect2(b.position + Vector2(14, 14), Vector2(282, 212)); stage(view, h.show_.spell(h.wheel_pick), GLOW[COLS[school]])
		h.text(Kit.SPELLS[h.wheel_pick][0], Vector2(b.get_center().x, view.end.y + 28), 24, TITLE); h.hints(Kit.SPELLS[h.wheel_pick][3], Vector2(b.position.x + 20, view.end.y + 62), 272, 14)
	h.pill(Rect2(W / 2 - 230, H - 40, 460, 32), "capsule"); h.text("Let go of F to hold it. 1 to 9 puts it on that key", Vector2(W / 2, H - 24), 15)

# ---------- building: a picture of everything ----------
const PARTS := [["b_wall", 0], ["b_roof", 2], ["b_door", 3], ["b_window", 4], ["hearth", 5], ["b_pull", 1]]
func plans(W: float, H: float) -> void:
	h.veil(Color(0.08, 0.04, 0.02, 0.6)); ribbon(W)
	var tall := H - 212
	var a := Rect2(W / 2 - 598, 82, 516, tall)
	var b := Rect2(W / 2 - 66, 82, 664, tall)
	h.pane(a, 2); h.pane(b, 0)
	var o := a.position
	h.text("Your house", o + Vector2(22, 32), 25, TITLE, false); h.text("Click one to start", o + Vector2(492 - h.wide("Click one to start", 14), 34), 14, SOFT, false)
	var ch := (tall - 206) / 2.0
	for i in PARTS.size():
		var t: Array = Build.TOOLS[PARTS[i][1]]
		var r := Rect2(o + Vector2(14 + (i % 3) * 164, 58 + (i / 3) * (ch + 8)), Vector2(158, ch))
		pic_card("plan_%d" % PARTS[i][1], r, h.show_.pic(PARTS[i][0]), t[1], main.tool == PARTS[i][1], str(PARTS[i][1] + 1))
		if r.has_point(h.mouse()): h.hover_say = t[2]
	var y := a.end.y - 130
	h.text("Built from", Vector2(o.x + 22, y + 6), 16, SOFT, false)
	for i in 4:
		var m: String = main.build.mats[i]
		var r := Rect2(o.x + 14 + i * 92, y + 22, 86, 94)
		var on: bool = main.build.pick == i
		h.press_("mat_%d" % i, r, on, ""); h.box_(r, Color(1, 0.7, 0.3, 0.5) if on else Color(0.02, 0.02, 0.08, 0.5 if not r.has_point(h.mouse()) else 0.25), Color(1, 0.88, 0.5) if on else Color(0.6, 0.5, 0.45, 0.6), 16, 3 if on else 2)
		var t: Texture2D = h.show_.pic("b_mat:" + m); if t: h.draw_texture_rect(t, Rect2(r.position + Vector2(13, 2), Vector2(60, 60)), false)
		h.text(m.capitalize(), r.position + Vector2(43, 66), 14); h.text(str(main.count(m)), r.position + Vector2(43, 83), 13, GOOD if main.count(m) else BAD)
	var d := Rect2(o.x + 14 + 4 * 92 + 4, y + 22, 112, 94)
	h.press_("plan_7", d, main.tool == 7, ""); h.box_(d, Color(0.6, 0.1, 0.1, 0.75 if d.has_point(h.mouse()) else 0.5), Color(1, 0.55, 0.45, 0.8), 16); h.draw_texture_rect(Kit.ui("s_remove"), Rect2(d.position + Vector2(37, 12), Vector2(38, 38)), false); h.text("Take down", d.position + Vector2(56, 72), 14)
	# stations
	o = b.position
	h.text("Stations", o + Vector2(22, 32), 25, TITLE, false); h.text("Each one makes different things", o + Vector2(642 - h.wide("Each one makes different things", 14), 34), 14, SOFT, false)
	ch = (tall - 170) / 2.0
	for i in Craft.ORDER.size():
		var k: String = Craft.ORDER[i]
		var r := Rect2(o + Vector2(14 + (i % 3) * 213, 58 + (i / 3) * (ch + 8)), Vector2(207, ch))
		var can_: bool = main.craft.has_for(k)
		pic_card("stat_%d" % i, r, h.show_.pic(k), Craft.about(k)[0], false, "", 44, can_)
		money(Craft.about(k)[1], Vector2(r.get_center().x, r.end.y - 22), 50, true)
		if h.hover_say == "" and r.has_point(h.mouse()): h.hover_say = Craft.about(k)[2] + ("" if can_ else ". You need a little more")
	# what you already carry
	var mine: Array = main.bag.keys().filter(func(k): return Kit.ITEMS[k][1] == "place")
	y = b.end.y - 92
	h.text("Furniture you carry", Vector2(o.x + 22, y + 4), 16, SOFT, false)
	if mine.is_empty(): h.text("None yet. A Woodbench makes chairs, beds and shelves", Vector2(b.get_center().x, y + 48), 16, Color(0.75, 0.84, 1))
	for i in mini(mine.size(), 10): h.tile("item_" + mine[i], Rect2(o.x + 16 + i * 64, y + 20, 60, 60), "hole", h.show_.pic(mine[i]), Kit.ITEMS[mine[i]][0], false, false, str(main.count(mine[i])))
func pic_card(id: String, r: Rect2, t: Texture2D, name_: String, on := false, key := "", under := 0, ok := true) -> void:
	var hot := r.has_point(h.mouse())
	h.press_(id, r, on, ""); h.box_(r, Color(0.45, 0.62, 1.0, 0.42) if hot else Color(0.02, 0.03, 0.12, 0.5), Color(1, 0.92, 0.55) if hot or on else (Color(0.5, 0.85, 0.55, 0.8) if under and ok else Color(0.55, 0.64, 0.9, 0.5)), 18, 3 if hot or on else 2)
	var room := r.size.y - (26 if under == 0 else 36) - under
	var s := room * h.swell(id, 1.12 if hot else 1.0)
	if t: h.draw_texture_rect(t, Rect2(Vector2(r.get_center().x, r.position.y + room / 2 + 2) - Vector2(s, s) / 2, Vector2(s, s)), false, Color.WHITE if ok or hot else Color(0.72, 0.72, 0.8))
	h.text(name_, Vector2(r.get_center().x, r.end.y - 16 - under), 16)
	if key != "": h.keycap(key, r.position + Vector2(19, 19), 11)

# ---------- storage ----------
func trunk(W: float, H: float) -> void: # yours on the left, the trunk or the jars on the right
	h.veil(Color(0.06, 0.03, 0.02, 0.55))
	var a := Rect2(W / 2 - 590, 44, 572, H - 176)
	var b := Rect2(W / 2 + 18, 44, 572, H - 176)
	var rows := int((a.size.y - 136) / 68)
	h.hover_item = ""
	h.pane(a, 0); h.pane(b, 2); h.text("Your satchel", a.position + Vector2(24, 36), 24, TITLE, false); h.text(main.store.name, b.position + Vector2(24, 36), 24, TITLE, false)
	var ks: Array = main.bag.keys(); ks.reverse()
	h.grid(ks, main.bag, "put_", a.position + Vector2(14, 64), 8, rows, 68, 0, func(k): return not main.fits_store(k))
	var in_: Dictionary = main.store.box
	if main.store.shelf:
		for i in 8:
			var p := b.position + Vector2(84 + (i % 4) * 134, 150 + (i / 4) * 170)
			h.draw_rect(Rect2(p + Vector2(-34, -58), Vector2(68, 14)), Color(0.55, 0.38, 0.24)); h.box_(Rect2(p + Vector2(-44, -44), Vector2(88, 98)), Color(0.7, 0.88, 0.95, 0.2), Color(0.86, 0.96, 1, 0.85), 16, 3); h.draw_line(p + Vector2(-32, -28), p + Vector2(-32, 34), Color(1, 1, 1, 0.55), 5)
			h.draw_rect(Rect2(p + Vector2(-62, 56), Vector2(124, 10)), Color(0.5, 0.34, 0.22))
			if i >= in_.size(): continue
			var k: String = in_.keys()[i]
			for j in mini(in_[k], 3): h.draw_texture_rect(Kit.tex("i_" + k), Rect2(p + [Vector2(-34, 2), Vector2(-6, 6), Vector2(-20, -26)][j], Vector2(42, 42)), false)
			var hot := Rect2(p + Vector2(-44, -58), Vector2(88, 112))
			h.hots.append(["take_" + k, hot, 0]); h.text(str(in_[k]), p + Vector2(28, 40), 17)
			if hot.has_point(h.mouse()): h.hover_item = k; h.text(Kit.ITEMS[k][0], p + Vector2(0, 82), 14)
	else:
		h.grid(in_.keys(), in_, "take_", b.position + Vector2(14, 64), 8, rows, 68, 1)
		if in_.is_empty(): h.text("Empty. Click your things to put them in", b.position + Vector2(286, 220), 17, SOFT)
	h.btn("match", Rect2(a.position + Vector2(166, a.size.y - 58), Vector2(240, 42)), "Put away what matches", 16); h.btn("empty", Rect2(b.position + Vector2(166, a.size.y - 58), Vector2(240, 42)), "Take everything", 16, "p_green" if in_ else "p_dark")
	var t: String = h.wrong if h.wrong != "" else ((Kit.ITEMS[h.hover_item][0] + ". ") if h.hover_item != "" else "") + "Left: move all. Right: move one"
	h.hints_mid(t, Vector2(W / 2, a.end.y + 22), 16)
	h.glass("close", b.position + Vector2(552, 16), 22, "red", "s_remove", "Done (E)")

# ---------- the cauldron ----------
func cauldron(W: float, H: float) -> void: # your things on the left, what you know on the right, and nothing over the pot
	var busy: bool = main.brew > 0
	h.hover_item = ""
	var rows := int((H - 262) / 66)
	var r := Rect2(12, 12, 366, 114 + rows * 66)
	h.pane(r, 3)
	if h.shelf_ > 4: h.shelf_ = 0
	for i in 5: h.glass("sort_%d" % i, r.position + Vector2(36 + i * 39, 32), 18, "green" if h.shelf_ == i else "dark", SORT_PICS[i], Kit.SORT_NAMES[i], h.shelf_ == i)
	h.search(Rect2(r.position + Vector2(222, 15), Vector2(130, 34)))
	h.shelf_list = main.bag.keys().filter(func(k): return Kit.ITEMS[k][1] != "part" and Kit.sorted_as(k, Kit.SORTS[h.shelf_]) and h.boxed(k)); h.shelf_list.reverse()
	var one: String = main.pot[0] if main.pot.size() == 1 else ""
	h.grid(h.shelf_list, main.bag, "toss_", r.position + Vector2(12, 60), 5, rows, 66, 0, func(k): return busy or one != "" and main.tried.has(main.pair(one, k)))
	if h.shelf_list.is_empty(): h.text("Nothing here", r.position + Vector2(183, 180), 16, SOFT)
	var tell := "Click two things to throw them in"
	if h.hover_item != "": tell = Kit.ITEMS[h.hover_item][0] + (". You tried that" if one != "" and main.tried.has(main.pair(one, h.hover_item)) else "")
	h.text(tell, Vector2(r.get_center().x, r.end.y - 25), 15, SOFT if h.hover_item == "" else Color.WHITE)
	# what you already know how to make from what you carry
	var ways := []
	for i in main.found:
		var q: Array = Kit.RECIPES[i]
		if Craft.home_of(q[2]) != "": continue
		if one != "":
			if one == q[0] and main.count(q[1]) > 0 or one == q[1] and main.count(q[0]) > 0: ways.append(i)
		elif main.count(q[0]) >= (2 if q[0] == q[1] else 1) and main.count(q[1]) > 0: ways.append(i)
	ways.reverse()
	var deep := int((H - 230) / 62)
	var b := Rect2(W - 296, 12, 284, 66 + mini(maxi(ways.size(), 1), deep) * 62)
	h.pane(b, 3); h.text("You could make" if one == "" else "You know it makes", b.position + Vector2(20, 30), 19, TITLE, false)
	h.roll[1] = clampi(h.roll[1], 0, maxi(ways.size() - deep, 0))
	if ways.is_empty(): h.text("Nothing you know of yet" if one == "" else "Nothing yet. Try something", b.position + Vector2(142, 80), 15, SOFT)
	for j in mini(ways.size(), deep):
		var i: int = ways[j + h.roll[1]]
		var q: Array = Kit.RECIPES[i]
		var c := Rect2(b.position + Vector2(12, 54 + j * 62), Vector2(254, 57))
		var hot := c.has_point(h.mouse())
		h.box_(c, Color(0.35, 0.85, 0.5, 0.45) if hot else Color(0.01, 0.05, 0.06, 0.5), Color(0.75, 1, 0.7) if hot else Color(0.4, 0.7, 0.6, 0.45), 16); h.hots.append(["make_%d" % i, c, 0])
		var dim := Color.WHITE if not busy else Color(0.6, 0.6, 0.7)
		h.draw_texture_rect(h.show_.pic(q[2]), Rect2(c.position + Vector2(6, 4), Vector2(48, 48)), false, dim); h.text(Kit.ITEMS[q[2]][0] + (" x%d" % q[3] if q[3] > 1 else ""), c.position + Vector2(62, 17), 15, Color.WHITE, false)
		for z in 2: h.draw_texture_rect(Kit.tex("i_" + q[z]), Rect2(c.position + Vector2(62 + z * 44, 27), Vector2(27, 27)), false, dim)
		h.text("+", c.position + Vector2(98, 40), 14)
	if ways.size() > deep: h.scroll(b.end.x - 14, b.position.y + 54, deep * 62.0, h.roll[1], ways.size(), deep)
	# this and this make...
	var mid := (r.end.x + b.position.x) / 2
	var got: Dictionary = main.brewer.card if is_instance_valid(main.brewer) else {}
	if got and got.first:
		var s := smoothstep(0.0, 0.35, 3.4 - main.brewer.show_t)
		var name_: String = Kit.ITEMS[got.k][0] + (" x%d" % got.n if got.n > 1 else "")
		h.pane(Rect2(mid - 200, 14 - (1 - s) * 260, 400, 226), 2); h.rays(Vector2(mid, 100), 86 * s, Color(1, 0.85, 0.4, 0.22 * s)); var z := 150.0 * s; h.draw_texture_rect(h.show_.big(got.k), Rect2(mid - z * 0.57, 100 - z / 2, z * 1.14, z), false)
		h.text("Something new!", Vector2(mid, 38), 17, Color(1, 0.86, 0.45, s)); h.text(name_, Vector2(mid, 186), int(lerpf(16, 28, s)), Color(1, 1, 1, s)); h.text("Written in your field notes", Vector2(mid, 214), 14, Color(0.85, 0.92, 1, s))
	else:
		h.pane(Rect2(mid - 166, 12, 332, 106), 3); var known := -1
		if main.pot.size() == 2: known = Kit.recipe(main.pot[0], main.pot[1])
		for i in 3:
			var p := Rect2(mid - 146 + i * 107, 24, 78, 78)
			var hop: float = sin(Time.get_ticks_msec() * 0.03 + i * 2) * 3.0 * (main.brewer.done if is_instance_valid(main.brewer) else 0.0); p.position.y += hop
			var k: String = main.pot[i] if i < 2 and i < main.pot.size() else (Kit.RECIPES[known][2] if i == 2 and main.found.has(known) else "")
			h.tile("", p, "hole", h.show_.pic(k) if k else null, "", i == main.pot.size() and i < 2 and not busy)
			if k == "": h.text("?", p.get_center(), 32 if i == 2 else 26, Color(1, 0.9, 0.5, 0.9) if i == 2 else Color(1, 1, 1, 0.35))
		h.text("+", Vector2(mid - 53, 63), 24); h.text("=", Vector2(mid + 54, 63), 24)
		if main.brew_note != "" and not busy: h.text(main.brew_note, Vector2(mid, 136), 18, TITLE)
	if not main.last_pair.is_empty() and not busy and main.pot.is_empty(): h.btn("again", Rect2(mid - 100, H - 148, 200, 40), "The same again", 16); h.keycap("Space", Vector2(mid, H - 164), 11)
	h.btn("close", Rect2(b.position.x + 62, H - 152, 160, 42), "Done", 18, "p_green"); h.keycap("E", Vector2(b.position.x + 68, H - 148), 11)

# ---------- the title, your worlds, the menu ----------
func title(W: float, H: float) -> void:
	if h.page == "friends": main.net.page.friends(h, W, H); return
	var t := "Wizworld"
	var px := 124
	var up := h.page == "worlds"
	var y0 := H * (0.17 if up else 0.31)
	if up: px = 72; h.veil(Color(0.02, 0.02, 0.1, 0.45))
	var x := W / 2 - h.wide(t, px) / 2
	for i in t.length():
		var a := Time.get_ticks_msec() * 0.0014 + i * 0.7
		var w := h.wide(t[i], px)
		h.draw_set_transform(Vector2(x + w / 2, y0 + sin(a) * 6), sin(a * 0.8 + 1) * 0.045)
		for q in [[30, Color(0.05, 0.05, 0.2)], [20, Color(0.93, 0.72, 0.26)], [12, Color(0.32, 0.17, 0.52)]]: h.draw_string_outline(h.font, Vector2(-w / 2, px * 0.02), t[i], HORIZONTAL_ALIGNMENT_LEFT, -1, px, int(q[0] * px / 124.0), q[1])
		h.draw_string(h.font, Vector2(-w / 2, 0), t[i], HORIZONTAL_ALIGNMENT_LEFT, -1, px, Color(1.0, 0.97, 0.88)); x += w
	h.draw_set_transform(Vector2.ZERO)
	if up: worlds(W, H); return
	var b := Rect2(W / 2 - 176, H * 0.43, 352, 348 if main.has_save() else 216)
	h.pane(b, 1, 40)
	var y := b.position.y + 22
	if main.has_save():
		h.btn("continue", Rect2(W / 2 - 150, y, 300, 66), "Continue", 27, "p_green"); y += 78
		h.btn("worlds", Rect2(W / 2 - 150, y, 300, 48), "Your worlds", 20); y += 56
	h.btn("new", Rect2(W / 2 - 150, y, 300, 48 if main.has_save() else 60), "New world", 20 if main.has_save() else 26, "capsule_hot" if main.has_save() else "p_green"); y += 56 if main.has_save() else 68
	h.btn("n_open", Rect2(W / 2 - 150, y, 300, 48), "Play together", 20); y += 56
	h.btn("quit", Rect2(W / 2 - 150, y, 300, 48), "Quit", 20, "p_dark")
func worlds(W: float, H: float) -> void: # eight places on a shelf, with whoever lives there
	var r := Rect2(W / 2 - 440, H * 0.235, 880, H * 0.72)
	h.pane(r, 0, 34); h.text("Who are you today?", r.position + Vector2(440, 32), 24, TITLE)
	var ch := (r.size.y - 134) / 2
	for i in 8:
		var b := Rect2(r.position + Vector2(18 + (i % 4) * 212, 58 + (i / 4) * (ch + 8)), Vector2(206, ch))
		var hot := b.has_point(h.mouse())
		if i >= main.shelf.size():
			h.box_(b, Color(0.02, 0.03, 0.12, 0.35 if not hot else 0.15), Color(0.5, 0.6, 0.9, 0.35), 20)
			if i == main.shelf.size(): h.hots.append(["new", b, 0]); h.glass("", b.get_center() - Vector2(0, 14), 27, "green", ""); h.text("+", b.get_center() - Vector2(0, 15), 34); h.text("New world", b.get_center() + Vector2(0, 34), 16, SOFT)
			continue
		var w: Dictionary = main.shelf[i]
		h.box_(b, Color(0.4, 0.6, 1.0, 0.45) if hot else Color(0.02, 0.03, 0.12, 0.5), Color(1, 0.92, 0.55) if hot else Color(0.55, 0.66, 0.95, 0.6), 20, 3 if hot else 2)
		if not w.bad: h.hots.append(["w_open_%d" % i, b, 0])
		var room := ch - 52
		var t: Texture2D = h.show_.face(w.file, w.get("look", {}))
		if t: h.draw_texture_rect(t, Rect2(b.get_center().x - room / 2, b.position.y + 6, room, room), false)
		var ask: bool = h.pick_item == w.file
		h.text(w.name, Vector2(b.get_center().x, b.end.y - 34), 18, TITLE)
		var tell: String = "Red again: throw it away" if ask else w.about
		h.text(tell, Vector2(b.get_center().x, b.end.y - 14), 12 if h.wide(tell, 12) < 200 else 10, SOFT if not ask else BAD)
		h.glass("w_bin_%d" % i, b.position + Vector2(186, 20), 13, "red", "s_remove", "", ask)
	h.btn("w_back", Rect2(r.position.x + 24, r.end.y - 56, 170, 42), "Back", 18, "p_dark")
	if main.free_slot() >= 0: h.btn("new", Rect2(r.end.x - 214, r.end.y - 56, 190, 42), "New world", 18, "p_green")
	else: h.text("All eight are in use. Throw one away first", Vector2(r.end.x - 200, r.end.y - 34), 15, Color(1, 0.8, 0.6))
const KEYS := [["W A S D", "Walk"], ["Shift", "Run"], ["Space", "Jump, swim up"], ["X", "Sit low"], ["E", "Use what you look at"], ["1 to 9", "Your bar"], ["F", "Hold: pick a spell"], ["Tab", "Satchel"], ["V", "Spells"], ["B", "Build"], ["N", "Field notes"], ["M", "Your map"], ["C", "Wizard and staff"], ["G", "Carve runes"], ["P", "Photo album"], ["Q", "Empty your hands"], ["T", "Hold: your beasts"], ["Z", "Beasts, get it! Undo"]]
func menu(W: float, H: float) -> void:
	h.veil(Color(0.02, 0.02, 0.09, 0.6)); ribbon(W)
	var a := Rect2(W / 2 - 540, 92, 480, H - 240)
	var b := Rect2(W / 2 - 40, 92, 580, H - 240)
	h.pane(a, 0); h.pane(b, 1)
	h.text("Paused" if not main.net.on else "The world goes on without you", a.position + Vector2(26, 36), 27, TITLE, false)
	h.btn("resume", Rect2(a.position + Vector2(30, 66), Vector2(420, 58)), "Back to it", 24, "p_green")
	for i in 2:
		var y := a.position.y + 158 + i * 50
		h.text(["Sound", "Look speed"][i], Vector2(a.position.x + 34, y), 17, Color.WHITE, false)
		var r := Rect2(a.position.x + 160, y - 10, 280, 20)
		var v: float = Kit.volume if i == 0 else main.sense / 2.0
		h.hots.append(["slide_%d" % i, r.grow(8), 0]); h.meter(r, v, GLOW.blue); h.glass("", Vector2(r.position.x + 4 + (r.size.x - 8) * v, y), 17, "gold", "")
	var full: bool = DisplayServer.window_get_mode() in [DisplayServer.WINDOW_MODE_FULLSCREEN, DisplayServer.WINDOW_MODE_EXCLUSIVE_FULLSCREEN]
	h.text("Whole screen", Vector2(a.position.x + 34, a.position.y + 258), 17, Color.WHITE, false); h.btn("fullscreen", Rect2(a.position + Vector2(160, 238), Vector2(130, 40)), "On" if full else "Off", 17, "p_green" if full else "p_dark")
	h.btn("n_open", Rect2(a.position + Vector2(30, a.size.y - 184), Vector2(420, 48)), "Play together" if not main.net.on else "Friends", 19, "capsule_hot"); h.btn("to_title", Rect2(a.position + Vector2(30, a.size.y - 126), Vector2(420, 48)), "Save and change world", 19); h.btn("leave", Rect2(a.position + Vector2(30, a.size.y - 68), Vector2(420, 48)), "Save and quit", 19, "p_red")
	h.text("Keys", b.position + Vector2(26, 36), 27, TITLE, false)
	for i in KEYS.size():
		var p := b.position + Vector2(24 + (i / 9) * 280, 80 + (i % 9) * (b.size.y - 100) / 9.0)
		var w := h.keycap(KEYS[i][0], p + Vector2(38, 0), 13); h.text(KEYS[i][1], p + Vector2(maxf(88, 48 + w / 2), 0), 15, SOFT, false)
