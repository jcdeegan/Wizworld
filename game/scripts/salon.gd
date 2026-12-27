class_name Salon extends Node3D
# The creator: a stage with your wizard on it, and the panel of choices beside it.
const PAGES := [["face", "s_c_face", "Face"], ["eyes", "s_c_eyes", "Eyes"], ["mouth", "s_c_mouth", "Nose and mouth"], ["hair", "s_c_hair", "Hair"], ["beard", "s_c_beard", "Beard and glasses"], ["hat", "s_c_hat", "Hat"],
	["body", "s_c_body", "Body and robe"], ["paint", "s_c_brush", "Draw on your robe"], ["staff", "s_c_staff", "Staff"], ["parts", "s_c_parts", "Staff parts"], ["energy", "s_c_energy", "Staff energy"]]
const ROWS := {
	"face": [["swatch", "skin", Wizard.SKIN], ["names", "jaw", "Shape"], ["slide", "headw", "Width"], ["slide", "headh", "Height"], ["names", "ears", "Ears"], ["pics", "mark", "mark", 5, true]],
	"eyes": [["pics", "eye", "eye", 8, false], ["swatch", "iris", Wizard.EYE], ["slide", "eyey", "Height"], ["slide", "eyex", "Apart"], ["slide", "eyes", "Size"], ["slide", "eyet", "Tilt"], ["pics", "brow", "brow", 6, false], ["slide", "browy", "Brow height"], ["slide", "browt", "Brow tilt"]],
	"mouth": [["names", "nose", "Nose"], ["slide", "noses", "Nose size"], ["slide", "nosey", "Nose height"], ["pics", "mouth", "mouth", 8, false], ["slide", "mouths", "Mouth size"], ["slide", "mouthy", "Mouth height"]],
	"hair": [["names", "hair", "Style"], ["swatch", "hairc", Wizard.HAIR]],
	"beard": [["names", "beard", "Beard"], ["swatch", "hairc", Wizard.HAIR], ["names", "glasses", "Glasses"]],
	"hat": [["names", "hat", "Hat"], ["swatch", "hatc", Wizard.CLOTH]],
	"body": [["slide", "tall", "Height"], ["slide", "build", "Build"], ["slide", "shape", "Shape"], ["names", "cut", "Robe"], ["swatch", "robe", Wizard.CLOTH], ["say", "Trim, belt and cuffs"], ["swatch", "trim", Wizard.CLOTH]],
	"staff": [["names", "shaft", "Wood"], ["swatch", "wood", Staffs.WOODS], ["names", "head", "Top"], ["swatch", "gem", Staffs.GEMS], ["slide", "thick", "Thickness"], ["slide", "bend", "Bend"], ["slide", "size", "Top size"]]}
const INKS := ["f4f0e4", "1c181c", "983038", "e87830", "f0cc50", "58a050", "3c9c9c", "4470c8", "7c50b8", "e07ca4", "7c5034", "9c9ca4"]
const VIEW := {"face": [0.95, 1.25], "eyes": [0.95, 1.1], "mouth": [0.95, 1.1], "hair": [0.98, 1.5], "beard": [0.8, 1.7], "hat": [1.03, 1.9], "body": [0.62, 3.6], "paint": [0.52, 2.7], "staff": [0, 2.7], "parts": [0, 2.35], "energy": [0, 2.7]}
var main: Node
var who := Wizard.new()
var bench: Node3D
var page := "face"
var first := false
var spin := 0.0
var zoom := 1.0
var lift := 0.0
var typing := ""
var held := "" # slider being dragged, "spin", "paint", "part"
var colour := 2
var brush := 2.0
var stamp := ""
var erase := false
var img: Image
var tex: ImageTexture
var past: Array[Image] = []
var last_uv := Vector2(-1, -1)
var part := -1
var adding := ""
var stale := false

func _ready() -> void:
	position = Vector3(0, 300, 0)
	var g := Geo.new()
	g.tube("wall_stone", [Vector3(0, -0.5, 0), Vector3(0, -0.06, 0)], [1.0, 0.92], 12, 0.4); g.cap("wall_stone", Vector3(0, -0.06, 0), 0.92, 12, Vector3(0, -1, 0)); g.tube("pale", [Vector3(0, -0.06, 0), Vector3(0, 0, 0)], [0.8, 0.76], 12, 0.1); g.cap("pale", Vector3.ZERO, 0.76, 12, Vector3(0, -1, 0))
	Kit.show_mesh(g.mesh(), self); add_child(who)
func enter(new_one: bool) -> void:
	first = new_one; page = "face"; spin = 0.25; zoom = 1.0; lift = 0; typing = ""; part = -1; adding = ""; held = ""; past = []
	img = main.robe.duplicate(); tex = ImageTexture.create_from_image(img); refresh()
func staffy() -> bool: return page in ["staff", "parts", "energy"]
func refresh() -> void:
	stale = false; Staffs.tidy(main.look.staff, part)
	who.runes = main.hobby.sash; who.wear(main.look, tex)
	if bench: bench.queue_free()
	bench = Staffs.build(main.look.staff); add_child(bench); bench.position.y = 1.05
	who.visible = not staffy(); bench.visible = staffy()
func _process(dt: float) -> void:
	if not main or main.mode != "wizard": return
	if stale: refresh()
	var t := Time.get_ticks_msec() / 1000.0
	if part < 0 and staffy() and held == "" and page != "parts": spin += dt * 0.25
	who.rotation.y = spin; who.scale.y = 1.0 + sin(t * 1.7) * 0.004; bench.rotation.y = spin
	var v: Array = VIEW[page]
	var y: float = (who.neck + 0.2) * v[0] if not staffy() else (1.12 if page == "parts" else 1.0)
	if page in ["face", "eyes", "mouth"]: y = who.neck + 0.17
	var far: float = v[1] * zoom
	var want := global_position + Vector3(0, y + lift, -far)
	var c: Camera3D = main.cine
	c.global_position = c.global_position.lerp(want, 1.0 - exp(-dt * 9)) if c.global_position.distance_to(want) < 9 else want
	c.global_rotation = Vector3(0, PI, 0); c.fov = 45
	c.h_offset = far * 0.29 * minf(main.hud.size.x / main.hud.size.y / 1.7778, 1.2)

func val(k: String) -> Variant: return main.look.staff[k] if main.look.staff.has(k) and k != "name" and page in ["staff", "energy"] else main.look[k]
func set_val(k: String, v: Variant) -> void:
	if page in ["staff", "energy"] and main.look.staff.has(k): main.look.staff[k] = v
	else: main.look[k] = v
	stale = true
func names_of(k: String) -> Array: return Staffs.SHAFTS if k == "shaft" else (Staffs.HEADS if k == "head" else Wizard.LISTS[k])

# ---------- the panel ----------
func panel(h: Hud) -> Rect2: return Rect2(h.size.x - 540, 18, 522, h.size.y - 36)
func draw(h: Hud) -> void:
	var r := panel(h)
	h.pane(r, 1)
	for i in PAGES.size():
		var p: Array = PAGES[i]
		h.text(["Face", "Eyes", "Mouth", "Hair", "Beard", "Hat", "Body", "Draw", "Staff", "Parts", "Energy"][i], r.position + Vector2(50 + (i % 6) * 84, 62 + (i / 6) * 66), 12, Pages.TITLE if page == p[0] else Pages.SOFT); h.glass("z_page_" + p[0], r.position + Vector2(50 + (i % 6) * 84, 33 + (i / 6) * 66), 22, "violet" if i > 7 else ("teal" if i == 7 else "blue"), p[1], "", page == p[0])
	var title := ""
	for p in PAGES:
		if p[0] == page: title = p[2]
	var y := r.position.y + 152
	h.text(title, Vector2(r.position.x + 28, y), 23, Color(1, 0.94, 0.7), false); y += 32
	match page:
		"paint": paint_page(h, r, y)
		"parts": parts_page(h, r, y)
		"energy": energy_page(h, r, y)
		_:
			for q in ROWS[page]: y = row(h, r, y, q)
	# names, dice, done
	var by := r.end.y - 38
	var key := "staff" if staffy() else "who"
	var name_: String = main.look.staff.name if staffy() else main.look.name
	var shown := name_ if name_ != "" else ("Name your staff" if staffy() else "Name your wizard")
	h.cap("z_name_" + key, Rect2(r.position.x + 24, by - 20, 270, 40), shown + ("|" if typing == key and Time.get_ticks_msec() % 900 < 500 else ""), 18, typing == key)
	if not staffy(): h.glass("z_dice", Vector2(r.position.x + 334, by), 24, "orange", "s_c_dice", "Surprise me")
	h.cap("z_done", Rect2(r.end.x - 154, by - 20, 130, 40), "Begin" if first else "Done", 20, true)
	h.text("Drag to turn. Wheel to zoom", Vector2((h.size.x - 540) / 2, h.size.y - 28), 15, Color(1, 1, 1, 0.8))
	if first: h.text("Who are you?" if not staffy() else "What do you carry?", Vector2((h.size.x - 540) / 2, 46), 34)
func row(h: Hud, r: Rect2, y: float, q: Array) -> float:
	var x := r.position.x + 28
	match q[0]:
		"say": h.text(q[1], Vector2(x, y), 15, Color(0.85, 0.92, 1), false); return y + 22
		"slide":
			h.text(q[2], Vector2(x, y), 16, Color.WHITE, false)
			var b := Rect2(x + 130, y - 7, 320, 14)
			var v: float = val(q[1])
			h.draw_line(b.position + Vector2(0, 7), b.position + Vector2(320, 7), Color(0.55, 0.64, 0.85), 9); h.draw_line(b.position + Vector2(1, 7), b.position + Vector2(319, 7), Color(0.05, 0.07, 0.16), 6); h.draw_line(b.position + Vector2(1, 7), b.position + Vector2(320 * v, 7), Color(0.4, 0.72, 1), 6)
			h.glass("z_slide_" + q[1], b.position + Vector2(b.size.x * v, 7), 14, "blue", "", "", held == q[1]); h.hots.append(["z_slide_" + q[1], b.grow(8), 0])
			return y + 36
		"swatch":
			for i in q[2].size():
				var p := Vector2(x + 14 + (i % 12) * 39, y + 8)
				if str(val(q[1])) == q[2][i]: h.draw_circle(p, 18, Color(1, 0.92, 0.55))
				h.draw_circle(p, 15, Color(0.05, 0.07, 0.15)); h.draw_circle(p, 13.5, Color(q[2][i])); h.draw_circle(p + Vector2(0, -5), 6.5, Color(1, 1, 1, 0.22)); h.hots.append(["z_set_%s_%s" % [q[1], q[2][i]], p, 17])
			return y + 46
		"names":
			var l := names_of(q[1])
			h.text(q[2], Vector2(x, y), 16, Color.WHITE, false)
			var px := x + 78
			for i in l.size():
				var w := h.font.get_string_size(l[i], 0, -1, 15).x + 30
				if px + w > r.end.x - 16: px = x + 78; y += 38
				h.cap("z_pick_%s_%d" % [q[1], i], Rect2(px, y - 16, w, 32), l[i], 15, int(val(q[1])) == i); px += w + 5
			return y + 42
		"pics":
			var n: int = q[3]
			var o := 1 if q[4] else 0
			for i in n + o:
				var p := Vector2(x + 24 + i * 58, y + 14)
				var on: bool = int(val(q[1])) == i - o
				if on: h.draw_circle(p, 29, Color(1, 0.92, 0.55))
				h.draw_circle(p, 26, Color(0.08, 0.11, 0.22)); h.draw_circle(p, 24, Color(main.look.skin))
				if i >= o:
					h.draw_texture_rect(Kit.tex("%s%d" % [q[2], i - o]), Rect2(p - Vector2(20, 20), Vector2(40, 40)), false, Color(main.look.hairc) if q[2] == "brow" else Color.WHITE)
					if q[2] == "eye": h.draw_texture_rect(Kit.tex("iris%d" % i), Rect2(p - Vector2(20, 20), Vector2(40, 40)), false, Color(main.look.iris))
				h.hots.append(["z_pick_%s_%d" % [q[1], i - o], p, 26])
			return y + 62
	return y

func paint_page(h: Hud, r: Rect2, y: float) -> void:
	var x := r.position.x + 28
	h.text("Draw straight onto the robe. Turn it by dragging beside it", Vector2(x, y), 15, Color(0.85, 0.92, 1), false); y += 40
	for i in INKS.size():
		var p := Vector2(x + 18 + (i % 6) * 48, y + (i / 6) * 48)
		if colour == i and not erase: h.draw_circle(p, 22, Color(1, 0.92, 0.55))
		h.draw_circle(p, 19, Color(0.05, 0.07, 0.15)); h.draw_circle(p, 17, Color(INKS[i])); h.hots.append(["z_ink_%d" % i, p, 21])
	y += 112
	h.text("Brush", Vector2(x, y), 16, Color.WHITE, false)
	for i in 4: h.glass("z_brush_%d" % i, Vector2(x + 96 + i * 54, y), 12 + i * 4, "blue", "", "", brush == [1.0, 2.0, 4.0, 7.0][i] and stamp == "")
	y += 62; h.text("Stamp", Vector2(x, y), 16, Color.WHITE, false)
	var st := ["s_star", "s_moon", "s_sun", "s_c_eyes", "s_ember", "s_c_energy"]
	for i in 6: h.glass("z_stamp_" + st[i], Vector2(x + 96 + i * 58, y), 23, "teal", st[i], "", stamp == st[i])
	y += 70
	h.glass("z_erase", Vector2(x + 28, y), 25, "blue", "s_eraser", "Rub out", erase); h.glass("z_undo", Vector2(x + 98, y), 25, "orange", "s_left", "Undo"); h.glass("z_fill", Vector2(x + 168, y), 25, "blue", "s_c_brush", "Cover it all in this colour"); h.glass("z_wipe", Vector2(x + 238, y), 25, "red", "s_remove", "Clean robe")
func parts_page(h: Hud, r: Rect2, y: float) -> void:
	var x := r.position.x + 28
	h.text("Pick something, then click your staff to attach it", Vector2(x, y), 15, Color(0.85, 0.92, 1), false); y += 42
	var i := 0
	for k in Staffs.PARTS:
		if main.count(k) < 1: continue
		var p := Vector2(x + 26 + (i % 7) * 67, y + (i / 7) * 62)
		h.glass("z_add_" + k, p, 28, "violet", "i_" + k, Kit.ITEMS[k][0], adding == k); h.text(str(main.count(k)), p + Vector2(18, 19), 14); i += 1
	if i == 0:
		h.text("You have nothing to attach yet.", Vector2(x, y), 17, Color.WHITE, false); h.text("Look for glints around the island.", Vector2(x, y + 28), 17, Color.WHITE, false)
	y = r.end.y - 190
	if part >= 0:
		h.text(Kit.ITEMS[main.look.staff.parts[part].k][0], Vector2(x, y), 19, Color(1, 0.94, 0.7), false); y += 38
		var b := [["less", "s_left", "Smaller"], ["more", "s_right", "Bigger"], ["tiltd", "s_left", "Tilt down"], ["tiltu", "s_right", "Tilt up"], ["rolla", "s_left", "Roll"], ["rollb", "s_right", "Roll"]]
		for q in 6: h.glass("z_part_" + b[q][0], Vector2(x + 22 + q * 48 + (q / 2) * 34, y), 20, "blue", b[q][1], b[q][2])
		h.glass("z_part_off", Vector2(r.end.x - 48, y), 23, "red", "s_remove", "Take it off")
		for q in 3: h.text(["Size", "Tilt", "Roll"][q], Vector2(x + 46 + q * 130, y + 34), 14)
	else: h.text("Drag a part along the staff to move it", Vector2(x, y + 38), 15, Color(0.75, 0.82, 0.95), false)
func energy_page(h: Hud, r: Rect2, y: float) -> void:
	var x := r.position.x + 24
	for k in Kit.ENERGY:
		var e: Array = Kit.ENERGY[k]
		var on: bool = main.look.staff.energy == k
		var b := Rect2(x, y - 10, 474, 66)
		h.box_(b, Color(0.4, 0.55, 1.0, 0.4) if on else Color(0.02, 0.02, 0.1, 0.45 if not b.has_point(h.mouse()) else 0.2), Color(1, 0.92, 0.55) if on else Color(0.55, 0.62, 0.95, 0.5), 18, 3 if on else 2); h.hots.append(["z_energy_" + k, b, 0])
		h.glass("", b.position + Vector2(36, 33), 25, e[1], "s_c_energy"); h.text(e[0], b.position + Vector2(74, 22), 19, Pages.TITLE, false); h.text(e[2], b.position + Vector2(74, 46), 13, Pages.SOFT, false)
		for i in e[3].size(): h.glass("", b.end - Vector2(18 + (e[3].size() - 1 - i) * 27, 48), 12, "green", "s_" + e[3][i], Kit.SPELLS[e[3][i]][0] if main.magic.known.has(e[3][i]) else "")
		for i in e[4].size(): h.glass("", b.end - Vector2(18 + (e[4].size() - 1 - i) * 27, 19), 12, "red", "s_" + e[4][i], Kit.SPELLS[e[4][i]][0] if main.magic.known.has(e[4][i]) else "")
		y += 70
	h.text("Green: better and quicker.  Red: weaker and slower", Vector2(x, y + 2), 13, Pages.SOFT, false)

# ---------- clicks, drags, keys ----------
func click(id: String, m: Vector2) -> void:
	var b := id.split("_", true, 2)
	typing = ""
	match b[1]:
		"page": page = b[2]; zoom = 1.0; lift = 0; part = -1; adding = ""; stale = true; spin = 0.25 if not staffy() else 0.0
		"set": set_val(b[2].get_slice("_", 0), b[2].get_slice("_", 1))
		"pick": set_val(b[2].get_slice("_", 0), int(b[2].get_slice("_", 1)))
		"slide": held = b[2]; slide(m)
		"name": typing = b[2]
		"dice": main.look = Wizard.roll(main.look); stale = true
		"done": leave()
		"ink": colour = int(b[2]); erase = false
		"brush": brush = [1.0, 2.0, 4.0, 7.0][int(b[2])]; stamp = ""
		"stamp": stamp = id.trim_prefix("z_stamp_"); erase = false
		"erase": erase = not erase; stamp = ""
		"undo": undo()
		"fill": keep(); img.fill(Color(INKS[colour])); tex.update(img)
		"wipe": keep(); img.fill(Color(0, 0, 0, 0)); tex.update(img)
		"add": adding = "" if adding == b[2] else b[2]; part = -1
		"energy": main.look.staff.energy = b[2]; main.look.staff.gem = Kit.ENERGY[b[2]][5]; stale = true; main.staff_talk("hello", true)
		"part":
			var p: Dictionary = main.look.staff.parts[part]
			match b[2]:
				"less": p.s = maxf(p.s - 0.15, 0.4)
				"more": p.s = minf(p.s + 0.15, 2.6)
				"tiltd": p.t = maxf(p.t - 0.25, -1.5)
				"tiltu": p.t = minf(p.t + 0.25, 1.55)
				"rolla": p.r -= 0.4
				"rollb": p.r += 0.4
				"off": main.give(p.k, 1, false); main.look.staff.parts.remove_at(part); part = -1
			stale = true
func leave() -> void:
	main.robe = img; main.finish_wizard(first); first = false
func slide(m: Vector2) -> void:
	var x0 := panel(main.hud).position.x + 158
	set_val(held, clampf((m.x - x0) / 320.0, 0, 1))
func ray(m: Vector2) -> Array:
	var c: Camera3D = main.cine
	var q: Vector2 = m / main.hud.size * Vector2(main.view.size)
	return [c.project_ray_origin(q), c.project_ray_normal(q)]
func spot(m: Vector2) -> Dictionary: # where on the staff the mouse is
	var r := ray(m)
	var o := bench.to_local(r[0])
	var d := (bench.to_local(r[0] + r[1]) - o).normalized()
	var s: Dictionary = main.look.staff
	var q := Geometry3D.get_closest_points_between_segments(Vector3(0, Staffs.BASE, 0), Vector3(0, Staffs.TOP + 0.3, 0), o, o + d * 9.0)
	var h := clampf(q[0].y, Staffs.BASE + 0.05, Staffs.TOP + 0.28)
	var v: Vector3 = q[1] - Staffs.mid(s, h)
	v.y = 0
	var k := v / (Staffs.radius(s) + 0.07)
	var out := k.limit_length(1.0) + Vector3(-d.x, 0, -d.z).normalized() * sqrt(maxf(1.0 - minf(k.length_squared(), 1.0), 0.0))
	return {"h": h, "a": atan2(out.z, out.x), "off": v.length()}
func grab(m: Vector2) -> void: # pressed on the stage, not on a button
	typing = ""
	if page == "paint":
		var r := ray(m)
		var uv := who.touch(r[0], r[1])
		if uv.x >= 0:
			keep(); held = "paint"; last_uv = Vector2(-1, -1); dab(uv); return
	elif page == "parts":
		if adding != "":
			var s := spot(m)
			if s.off < 0.3 and main.look.staff.parts.size() < 16:
				main.look.staff.parts.append(Staffs.fresh(adding, s.h, s.a)); main.give(adding, -1, false); part = main.look.staff.parts.size() - 1; held = "part"; stale = true
				if main.count(adding) < 1: adding = ""
				Kit.sfx("wall", -8, 1.6); return
		var best := 42.0
		part = -1
		for i in main.look.staff.parts.size():
			var p: Dictionary = main.look.staff.parts[i]
			var at := bench.to_global(Staffs.at(main.look.staff, p) * Vector3(0, 0.07, 0))
			var d: float = (main.cine.unproject_position(at) / Vector2(main.view.size) * main.hud.size).distance_to(m)
			if d < best: best = d; part = i
		if part >= 0: held = "part"; return
	held = "spin"
func motion(m: Vector2, rel: Vector2) -> void:
	match held:
		"": return
		"spin":
			spin += rel.x * 0.011
			if zoom < 0.99 or page in ["staff", "parts", "energy"]: lift = clampf(lift + rel.y * 0.0025 * zoom, -1.0, 0.6)
		"paint":
			var r := ray(m)
			var uv := who.touch(r[0], r[1])
			if uv.x >= 0: dab(uv)
			else: last_uv = Vector2(-1, -1)
		"part":
			var s := spot(m)
			main.look.staff.parts[part].h = s.h; main.look.staff.parts[part].a = s.a; stale = true
		_: slide(m)
func let_go() -> void: held = ""
func wheel(up: bool) -> void:
	if part >= 0 and page == "parts": click("z_part_" + ("tiltu" if up else "tiltd"), Vector2.ZERO)
	else: zoom = clampf(zoom * (0.9 if up else 1.1), 0.45, 1.6)
func key(e: InputEventKey) -> void:
	if typing != "":
		var d: Dictionary = main.look if typing == "who" else main.look.staff
		if e.keycode in [KEY_ENTER, KEY_KP_ENTER, KEY_ESCAPE]: typing = ""
		elif e.keycode == KEY_BACKSPACE: d.name = d.name.left(-1)
		elif e.unicode >= 32 and d.name.length() < 22: d.name += char(e.unicode)
		return
	if e.echo: return
	if e.keycode == KEY_Z: undo()
	elif e.keycode in [KEY_ESCAPE, KEY_C] and not first: leave()

# ---------- drawing on the robe ----------
func keep() -> void:
	past.append(img.duplicate())
	if past.size() > 20: past.pop_front()
func undo() -> void:
	if past: img = past.pop_back(); tex.update(img)
func dab(uv: Vector2) -> void:
	var size_ := Vector2(img.get_size())
	var to := uv * size_
	if stamp != "":
		if last_uv.x < 0: press_stamp(to); last_uv = uv; tex.update(img)
		return
	var from := last_uv * size_ if last_uv.x >= 0 else to
	if absf(from.x - to.x) > size_.x * 0.5: from = to # crossed the seam at the back
	var n := maxi(1, int(from.distance_to(to)))
	for i in n + 1: dot(from.lerp(to, float(i) / n))
	last_uv = uv; tex.update(img)
func dot(p: Vector2) -> void:
	var c := Color(INKS[colour]) if not erase else Color(0, 0, 0, 0)
	var r := int(ceil(brush))
	for y in range(-r, r + 1):
		for x in range(-r, r + 1):
			if Vector2(x, y).length() <= brush - 0.3: dot_one(int(p.x) + x, int(p.y) + y, c)
func dot_one(x: int, y: int, c: Color) -> void:
	if y >= 0 and y < img.get_height(): img.set_pixel(posmod(x, img.get_width()), y, c)
func press_stamp(p: Vector2) -> void:
	var s := Kit.ui(stamp).get_image()
	s.decompress()
	var n := 21
	for y in n:
		for x in n:
			var q := s.get_pixel(x * 64 / n, y * 64 / n)
			if q.a > 0.6 and q.get_luminance() > 0.5: dot_one(int(p.x) + n / 2 - x, int(p.y) + y - n / 2, Color(INKS[colour]))
