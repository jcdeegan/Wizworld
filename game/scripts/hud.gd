class_name Hud extends Control
# The interface: navy metal along the edges, round glass buttons, the middle left empty.
var main: Node
var font := FontVariation.new()
var hots := []
var words := ""
var note := ""
var note_t := 0.0
var fans := []
var gains := []
var drag := ""
var pick_item := ""
var page := "" # title: "" or "worlds"
var panel := "pane" # draw_style_box(panel) became pane()
var show_ := Show.new()
var pages := Pages.new()
var goo := ColorRect.new() # draws every panel at once, behind everything else (panel.gdshader)
var boxes := []
var over_all := Color(0, 0, 0, 0)
var eased := {}
var step_ := 0.016
var sliding := -1
var drag_from := Vector2.ZERO
var hover_say := ""
var hover_spell := ""
var hover_item := ""
var shown := "" # the item the satchel is telling you about
var shelf_ := 0 # which kind of thing
var order := 0
var hunt := "" # what you typed in the search box
var typing := false
var shelf_list := [] # what the cauldron's tray shows, in order
var roll := [0, 0] # how far each list is scrolled
var wrong := ""
var last := 0
var mood := ""
var mood_t := 0.0
var talker: Beast
var speech := ""
var speech_t := 0.0

func _ready() -> void:
	set_anchors_and_offsets_preset(PRESET_FULL_RECT); mouse_filter = MOUSE_FILTER_IGNORE
	font.base_font = ThemeDB.fallback_font; font.variation_embolden = 0.55
	show_.main = main; add_child(show_); pages.h = self; pages.main = main
	goo.set_anchors_and_offsets_preset(PRESET_FULL_RECT); goo.mouse_filter = MOUSE_FILTER_IGNORE; goo.show_behind_parent = true
	var m := ShaderMaterial.new()
	m.shader = load("res://shaders/panel.gdshader"); goo.material = m; add_child(goo)
	m.set_shader_parameter("inks", PackedColorArray([Color(0.075, 0.125, 0.29), Color(0.155, 0.09, 0.31), Color(0.27, 0.15, 0.085), Color(0.04, 0.195, 0.16), Color(0.035, 0.18, 0.25), Color(0.27, 0.07, 0.085), Color(0.085, 0.10, 0.185), Color(0.30, 0.23, 0.06)]))
func say(t: String, s := 3.2) -> void:
	if note_t > 4.0 and s < 4.0: return
	note = t; note_t = s
func speak(b: Beast, t: String) -> void: talker = b; speech = t; speech_t = 2.8
func fanfare(icon: String, col: String, a: String, b: String) -> void: fans.append([icon, col, a, b, 5.0])
func gain(k: String, n: int) -> void:
	for g in gains:
		if g[0] == k: g[1] += n; g[2] = 2.4; return
	gains.append([k, n, 2.4])

func text(t: String, at: Vector2, size_px := 17, c := Color.WHITE, mid := true) -> void:
	var w := font.get_string_size(t, 0, -1, size_px).x
	var p := at - Vector2(w / 2 if mid else 0.0, -size_px * 0.36)
	draw_string_outline(font, p, t, HORIZONTAL_ALIGNMENT_LEFT, -1, size_px, 5, Color(0.03, 0.05, 0.12, c.a * 0.85)); draw_string(font, p, t, HORIZONTAL_ALIGNMENT_LEFT, -1, size_px, c)
func wide(t: String, px: int) -> float: return font.get_string_size(t, 0, -1, px).x
func mouse() -> Vector2: return get_local_mouse_position() if main.mode != "play" else Vector2(-999, -999)
func over(p: Vector2, r: float) -> bool: return mouse().distance_to(p) < r
func swell(k: String, to: float, from := 1.0) -> float: # everything you point at swells, and settles again
	eased[k] = lerpf(eased.get(k, from), to, 1.0 - exp(-step_ * 16.0)); return eased[k]
# ---------- the pieces every screen is made of ----------
func pane(r: Rect2, ink := 0, round_ := 26) -> void: boxes.append([r, round_, ink, 0]) # thick glass. Two that touch run together
func hole(r: Rect2, round_ := 14) -> void: boxes.append([r, round_, 0, 1])
func veil(c: Color) -> void: over_all = c
var flat_ := {}
func box_(r: Rect2, fill: Color, edge: Color, round_ := 14, w := 2) -> void:
	var k := [fill, edge, round_, w]
	if not flat_.has(k):
		if flat_.size() > 300: flat_.clear()
		var b := StyleBoxFlat.new()
		b.bg_color = fill; b.border_color = edge; b.set_corner_radius_all(round_); b.set_border_width_all(w); b.corner_detail = 8; b.draw_center = fill.a > 0; flat_[k] = b
	draw_style_box(flat_[k], r)
func fade(r: Rect2, a: Color, b: Color) -> void: draw_polygon(PackedVector2Array([r.position, Vector2(r.end.x, r.position.y), r.end, Vector2(r.position.x, r.end.y)]), PackedColorArray([a, a, b, b]))
func pill(r: Rect2, t: String, m := Color.WHITE) -> void: # the ends keep their shape, the middle stretches
	var k := r.size.y / 80.0
	var e := minf(40 * k, r.size.x / 2)
	var x := Kit.ui(t)
	draw_texture_rect_region(x, Rect2(r.position, Vector2(e, r.size.y)), Rect2(0, 0, 40, 80), m); draw_texture_rect_region(x, Rect2(r.end.x - e, r.position.y, e, r.size.y), Rect2(216, 0, 40, 80), m)
	if r.size.x > e * 2: draw_texture_rect_region(x, Rect2(r.position.x + e, r.position.y, r.size.x - e * 2, r.size.y), Rect2(40, 0, 176, 80), m)
func press_(id: String, r: Rect2, _on := false, look := "") -> void: # a place to click, with or without a shape of its own
	if look != "": pill(r, look)
	if id != "": hots.append([id, r, 0])
func btn(id: String, r: Rect2, t: String, px := 18, look := "capsule") -> void:
	var o := r.has_point(mouse())
	var s := swell("btn" + id, 1.05 if o else 1.0)
	var q := Rect2(r.get_center() - r.size * s / 2, r.size * s)
	pill(q, look, Color(1.22, 1.22, 1.22) if o else Color.WHITE); text(t, q.get_center() - Vector2(0, 1), px); hots.append([id, r, 0])
func tile(id: String, r: Rect2, col: String, pic: Texture2D, tip := "", on := false, dim := false, n := "") -> bool: # a square drop of glass with something in it
	var o := r.has_point(mouse()) and id != ""
	var s := swell("t" + id, 1.13 if o else 1.0) if id != "" else 1.0
	var q := Rect2(r.get_center() - r.size * s / 2, r.size * s)
	if on or o: draw_texture_rect(Kit.ui("glow_t"), q.grow(q.size.x * 0.17), false, Color(1, 0.86, 0.42) if on else Color(0.6, 0.85, 1.0, 0.9))
	draw_texture_rect(Kit.ui("t_" + ("blue" if o and col == "hole" else col)), q, false)
	if pic: draw_texture_rect(pic, q.grow(-q.size.x * 0.13), false, Color(0.45, 0.45, 0.55, 0.8) if dim else Color.WHITE)
	if n != "": text(n, q.end - Vector2(6 + wide(n, 14) / 2, 12), 14, Color(1, 0.6, 0.5) if n == "0" else Color.WHITE)
	if o and tip != "": hover_say = tip
	if id != "": hots.append([id, r, 0])
	return o
func meter(r: Rect2, v: float, c: Color) -> void:
	box_(r, Color(0.01, 0.02, 0.08, 0.8), Color(0.6, 0.7, 0.95, 0.5), int(r.size.y / 2), 1)
	if v > 0.01: var q := Rect2(r.position + Vector2(2, 2), Vector2(maxf((r.size.x - 4) * clampf(v, 0, 1), r.size.y - 4), r.size.y - 4)); box_(q, c.darkened(0.12), c.lightened(0.4), int(q.size.y / 2), 1)
func star(p: Vector2, r: float, on := true) -> void:
	var l := PackedVector2Array()
	for i in 10: l.append(p + Vector2.from_angle(-PI / 2 + i * PI / 5) * (r if i % 2 == 0 else r * 0.46))
	draw_colored_polygon(l, Color(1, 0.74, 0.16) if on else Color(0.1, 0.1, 0.25, 0.6)); l.append(l[0]); draw_polyline(l, Color(0.4, 0.22, 0.05) if on else Color(0.6, 0.65, 0.9, 0.5), maxf(r * 0.12, 1), true)
func rays(p: Vector2, r: float, c: Color) -> void:
	for i in 9: var a := i * TAU / 9 + Time.get_ticks_msec() * 0.0004; draw_colored_polygon(PackedVector2Array([p, p + Vector2.from_angle(a) * r * 1.3, p + Vector2.from_angle(a + 0.34) * r * 1.3]), c)
func keycap(t: String, p: Vector2, px := 12) -> float: # a key, the way it looks on the keyboard. Gives back how wide it is
	var hi := px * 1.9
	var w := maxf(hi, wide(t, px) + px * 1.1)
	var r := Rect2(p - Vector2(w, hi) / 2, Vector2(w, hi))
	box_(r, Color(0.44, 0.5, 0.7), Color(0.05, 0.06, 0.16), 6, 1); box_(Rect2(r.position + Vector2(1.5, 1), Vector2(w - 3, hi - 4.5)), Color(0.95, 0.97, 1), Color(1, 1, 1), 5, 1)
	draw_string(font, Vector2(p.x - wide(t, px) / 2, p.y + px * 0.36 - 1.5), t, HORIZONTAL_ALIGNMENT_LEFT, -1, px, Color(0.1, 0.12, 0.28)); return w
static func parts_of(t: String) -> Array: # "Left: this. Right: that" -> [["mouse_l", "this"], ["mouse_r", "that"]]
	var out := []
	for q in t.split(". ", false):
		var a: String = q.strip_edges()
		var k := a.get_slice(":", 0)
		if a.contains(": ") and k.length() < 16:
			var b: String = a.substr(k.length() + 2)
			out.append([{"Left": "mouse_l", "Right": "mouse_r", "Wheel": "mouse_w", "Right click": "mouse_r"}.get(k, "=" + k), b.left(1).to_upper() + b.substr(1)])
		else: out.append(["", a])
	return out
func hints(t: String, p: Vector2, room: float, px := 15) -> float: # one under the other, with a picture of the button
	for q in parts_of(t):
		var x := p.x
		if q[0].begins_with("mouse"): draw_texture_rect(Kit.ui(q[0]), Rect2(p + Vector2(0, -13), Vector2(22, 27)), false); x += 32
		elif q[0] != "": x += keycap(q[0].substr(1), p + Vector2(wide(q[0].substr(1), 11) / 2 + 8, 0), 11) + 10
		for w in wrap_text(q[1], room - (x - p.x), px): text(w, Vector2(x, p.y), px, Color(0.9, 0.95, 1), false); p.y += px + 6
		p.y += 8
	return p.y
func hints_mid(t: String, c: Vector2, px := 14, col := Color(0.92, 0.96, 1)) -> void: # all in one line
	var l := parts_of(t)
	var w := 0.0
	for q in l: w += wide(q[1], px) + 18 + (24.0 if q[0].begins_with("mouse") else (wide(q[0].substr(1), 11) + 20 if q[0] != "" else 0.0))
	var x := c.x - w / 2 + 9
	for q in l:
		if q[0].begins_with("mouse"): draw_texture_rect(Kit.ui(q[0]), Rect2(x, c.y - 12, 19, 23), false); x += 24
		elif q[0] != "": var kw := wide(q[0].substr(1), 11) + 16; keycap(q[0].substr(1), Vector2(x + kw / 2, c.y), 11); x += kw + 4
		text(q[1], Vector2(x, c.y), px, col, false); x += wide(q[1], px) + 18
func scroll(x: float, y: float, tall: float, at: int, all: int, seen: int) -> void: box_(Rect2(x, y, 8, tall), Color(0.01, 0.02, 0.08, 0.6), Color(0.5, 0.6, 0.9, 0.3), 4, 1); box_(Rect2(x, y + tall * at / all, 8, tall * seen / all), Color(0.6, 0.78, 1), Color(0.9, 0.95, 1), 4, 1)
func glass(id: String, p: Vector2, r: float, col: String, icon: String, tip := "", bright := false, dim := false) -> bool:
	var o := over(p, r) and (id != "" or tip != "")
	if o: hover_say = tip
	var k := r * (swell("g" + id, 1.14 if o else 1.0) if id != "" else 1.0) * (1.06 if bright else 1.0)
	if bright or o: draw_texture_rect(Kit.ui("glow_b"), Rect2(p - Vector2(k, k) * 1.35, Vector2(k, k) * 2.7), false, Color(1, 0.86, 0.42) if bright else Color(0.6, 0.85, 1, 0.9))
	var m := Color(1, 1, 1) if not dim else Color(0.5, 0.52, 0.6)
	draw_texture_rect(Kit.ui("b_" + col), Rect2(p - Vector2(k, k), Vector2(k, k) * 2), false, m * (1.15 if o else 1.0))
	if icon != "":
		var i := k * 0.62
		draw_texture_rect(Kit.tex(icon) if icon.begins_with("i_") else Kit.ui(icon), Rect2(p - Vector2(i, i), Vector2(i, i) * 2), false, m)
	if id != "": hots.append([id, p, r])
	return o
func cap(id: String, r: Rect2, t: String, px := 19, hot := false) -> void:
	if id != "": btn(id, r, t, px, "capsule_hot" if hot else "capsule")
	else: pill(r, "capsule"); text(t, r.get_center(), px)

func _draw() -> void:
	boxes = []; over_all = Color(0, 0, 0, 0)
	paint_all()
	var m: ShaderMaterial = goo.material
	var a := PackedVector4Array()
	var b := PackedVector4Array()
	for q in boxes.slice(0, 16): var r: Rect2 = q[0]; a.append(Vector4(r.get_center().x, r.get_center().y, r.size.x / 2, r.size.y / 2)); b.append(Vector4(minf(q[1], minf(r.size.x, r.size.y) / 2), q[2], 0, q[3]))
	goo.visible = a.size() > 0 or over_all.a > 0
	while a.size() < 16: a.append(Vector4.ZERO); b.append(Vector4.ZERO)
	m.set_shader_parameter("box", a); m.set_shader_parameter("look", b); m.set_shader_parameter("n", mini(boxes.size(), 16)); m.set_shader_parameter("veil", over_all); m.set_shader_parameter("mouse", mouse())
func paint_all() -> void:
	hots_before = hots; hots = []; hover_say = ""; hover_spell = ""
	var now := Time.get_ticks_msec()
	var dt := minf((now - last) / 1000.0, 0.1)
	last = now; step_ = dt; note_t -= dt; speech_t -= dt; mood_t -= dt
	var W := size.x
	var H := size.y
	if main.mode == "title": pages.title(W, H); return
	if main.mode == "dead":
		main.passing.draw(self, W, H); return
	if main.mode == "notes": note_tools(W, H); return
	if main.mode == "wizard":
		main.salon.draw(self)
		if mood_t > 0: text(mood, Vector2((W - 540) / 2, H - 62), 17, Color(0.86, 0.8, 1, clampf(mood_t, 0, 1)))
		tooltip(W); return
	main.net.page.over(self, W, H)
	if main.photo.dream > 0 and main.mode == "play" and not main.photo.up: main.photo.draw_dream(self, W, H)
	if main.mode in Hobby.MODES: main.hobby.draw_mode(self, W, H)
	elif not main.mode in ["store", "cauldron"] and page != "friends": bar(W, H)
	if main.mode == "play": main.hobby.draw_play(self, W, H)
	if main.mode == "play" and not main.photo.up: main.pals.draw(self, W, H)
	if speech_t > 0 and is_instance_valid(talker) and main.mode == "play": bubble(W, H)
	if main.mode == "play" and not main.photo.up: reticle(W, H)
	watching(W, H); idea(W, H)
	if main.wheel_on and main.mode == "play": pages.wheel(W, H)
	if main.pals.wheel and main.mode == "play": main.pals.draw_wheel(self, W, H)
	if sliding >= 0: slide()
	if main.grab: caught(W, H)
	match main.mode:
		"panel": pages.satchel(W, H)
		"spells": pages.spells(W, H)
		"plans": pages.plans(W, H)
		"cauldron": pages.cauldron(W, H)
		"store": pages.trunk(W, H)
		"menu":
			if page == "friends": main.net.page.friends(self, W, H)
			else: pages.menu(W, H)
		"name": naming(W, H)
		"talk": main.net.page.talking(self, W, H)
	main.passing.draw_lids(self, W, H)
	var y := H * 0.36
	for g in [] if main.mode in ["panel", "store", "spells", "plans"] or main.mode in Hobby.MODES else gains.duplicate(): # these wait until you can see them
		g[2] -= dt
		if g[2] <= 0: gains.erase(g); continue
		var a := clampf(g[2], 0, 1)
		var t_ := "+%d %s" % [g[1], Kit.ITEMS[g[0]][0]]
		var gw := wide(t_, 17) + 66
		var gx := W - gw - 12 + 60 * (1.0 - smoothstep(0.0, 0.2, 2.4 - g[2])) # slides in from the side
		pill(Rect2(gx, y - 20, gw, 40), "p_dark", Color(1, 1, 1, a)); draw_texture_rect(Kit.tex("i_" + g[0]), Rect2(gx + 12, y - 17, 34, 34), false, Color(1, 1, 1, a)); text(t_, Vector2(gx + 50, y), 17, Color(1, 1, 1, a), false); y += 44
	main.ossify.draw(self, W)
	if fans and not main.ossify.bar() and main.mode in ["play", "name"] and not main.wheel_on and not main.pals.wheel: # it waits until you can see it
		var f: Array = fans[0]
		f[4] -= dt
		var s := smoothstep(0.0, 0.3, 5.0 - f[4]) * smoothstep(0.0, 0.3, f[4])
		var w := maxf(font.get_string_size(f[3], 0, -1, 16).x, font.get_string_size(f[2], 0, -1, 25).x) + 150
		var r := Rect2(W / 2 - w / 2, 76 - (1 - s) * 190, w, 92)
		pane(r, 1); rays(r.position + Vector2(52, 46), 40, Color(1, 0.88, 0.5, 0.18 * s)); glass("", r.position + Vector2(52, 46), 36, f[1], f[0]); text(f[2], r.position + Vector2(100, 32), 25, Color(1, 0.94, 0.7), false); text(f[3], r.position + Vector2(100, 63), 16, Color(0.85, 0.92, 1), false)
		if f[4] <= 0: fans.pop_front()
	if drag != "":
		var m := get_local_mouse_position()
		if drag.begins_with("i:"): draw_texture_rect(show_.pic(drag.substr(2)), Rect2(m - Vector2(28, 28), Vector2(56, 56)), false)
		else: draw_set_transform(m, 0.1); pages.card(drag, Rect2(-45, -63, 90, 126), true, true); draw_set_transform(Vector2.ZERO)
	if drag == "": tooltip(W)
func tooltip(W: float) -> void:
	if hover_say != "":
		var w := font.get_string_size(hover_say, 0, -1, 15).x + 36
		var m := get_local_mouse_position() + Vector2(0, -46)
		cap("", Rect2(clampf(m.x - w / 2, 4, W - w - 4), maxf(m.y - 16, 2), w, 32), hover_say, 15)

func caught(W: float, H: float) -> void: # how far out you are
	var c := Vector2(W / 2, H * 0.68)
	var beat := 1.0 + absf(sin(Time.get_ticks_msec() * 0.012)) * 0.08
	text("Fight your way out!", c - Vector2(0, 34), int(30 * beat), Color(1, 0.86, 0.6)); text("Click, click, click", c + Vector2(0, 40), 17)
	pill(Rect2(c.x - 180, c.y - 11, 360, 24), "capsule"); draw_rect(Rect2(c.x - 172, c.y - 5, 344 * clampf(main.grab.out, 0, 1), 12), Color(1.0, 0.55, 0.3).lerp(Color(0.5, 1.0, 0.45), main.grab.out))
func bubble(W: float, H: float) -> void: # the Goohawk is talking
	var cam: Camera3D = main.player.cam
	var at: Vector3 = talker.global_position + Vector3(0, 1.45, 0)
	var p := Vector2(W / 2, 150)
	if not cam.is_position_behind(at): p = cam.unproject_position(at) * size / Vector2(main.view.size)
	var w := font.get_string_size(speech, 0, -1, 18).x + 40
	p = p.clamp(Vector2(w / 2 + 8, 205 if fans else 120), Vector2(W - w / 2 - 8, H - 230))
	var c: Color = Beast.GOO[talker.v]
	var a := clampf(speech_t * 2, 0, 1)
	pill(Rect2(p.x - w / 2, p.y - 18, w, 36), "capsule"); text(speech, p, 18, Color(c.lerp(Color.WHITE, 0.55), a))
	if talker.called != "": text(talker.called, p - Vector2(0, 28), 14, Color(c.lerp(Color.WHITE, 0.3), a))
func naming(W: float, H: float) -> void:
	var r := Rect2(W / 2 - 230, H / 2 + 20, 460, 190)
	pane(r, 1); text("Name your " + ("Goohawk" if main.naming.kind == "goohawk" else Wild.NAMES[main.naming.kind]), r.position + Vector2(230, 36), 24, Color(1, 0.94, 0.7))
	draw_rect(Rect2(r.position + Vector2(60, 66), Vector2(340, 42)), Color(0.04, 0.06, 0.14)); text(main.typed + ("|" if Time.get_ticks_msec() % 900 < 500 else " "), r.position + Vector2(230, 87), 22)
	cap("named", Rect2(r.position + Vector2(130, 126), Vector2(200, 42)), "Done", 20, true)

func bar(W: float, H: float) -> void:
	# how you are: a globe of red that goes down
	pane(Rect2(-30, H - 104, 202, 140), 0, 44); pane(Rect2(W / 2 - 316, H - 76, 632, 110), 0, 30); pane(Rect2(W - 236, H - 92, 270, 130), 0, 40)
	var g := Vector2(60, H - 52)
	var r := 43.0
	draw_texture_rect(Kit.ui("b_dark"), Rect2(g - Vector2(r, r), Vector2(r, r) * 2), false, Color(0.6, 0.6, 0.7))
	var k := clampf(swell("hp", main.hp / 100.0), 0, 1)
	draw_texture_rect_region(Kit.ui("b_red"), Rect2(g.x - r, g.y + r - 2 * r * k, 2 * r, 2 * r * k), Rect2(0, 160 * (1 - k), 160, 160 * k))
	var y_ := g.y + r - 2 * r * k
	var half_ := sqrt(maxf(r * r * 0.72 - (y_ - g.y) * (y_ - g.y), 0.0))
	if k < 0.97 and half_ > 4: # the top of it moves
		var l := PackedVector2Array()
		for i in 13: l.append(Vector2(g.x - half_ + half_ * i / 6.0, y_ + sin(Time.get_ticks_msec() * 0.005 + i * 0.9) * 1.6))
		draw_polyline(l, Color(1, 0.72, 0.66), 2.5, true)
	text(str(ceili(main.hp)), g, 23)
	glass("", Vector2(136, H - 66), 21, "blue" if main.safe else "dark", "s_home", "Safe at home" if main.safe else "Outside", false, not main.safe); text("Safe" if main.safe else "Outside", Vector2(136, H - 32), 13, Color(0.8, 0.9, 1))
	feelings(H)
	# the sun or moon crosses the little window at the top
	if main.mode in ["play", "name"]:
		var n: bool = main.is_night()
		var f: float = fposmod(main.clock - 0.80, 1.0) / 0.41 if n else (main.clock - 0.21) / 0.59
		pane(Rect2(W / 2 - 104, -40, 208, 86), 1 if n else 0, 30)
		var arc := PackedVector2Array()
		for i in 21: arc.append(Vector2(W / 2 + lerpf(-74, 74, i / 20.0), 34 - sin(i / 20.0 * PI) * 17))
		draw_polyline(arc, Color(0.7, 0.8, 1, 0.45), 2, true); glass("", Vector2(W / 2 + lerpf(-74, 74, f), 34 - sin(f * PI) * 17), 16, "violet" if n else "gold", "s_moon" if n else "s_sun")
	# everything else is one click or one key away
	for q in [["b_bag", 196, 44, 31, "gold", "s_bag", "Satchel", "Tab", main.mode == "panel"], ["b_spells", 126, 44, 31, "violet", "s_star", "Spells", "V", main.mode == "spells"], ["b_plans", 56, 44, 31, "orange", "s_hammer", "Build", "B", main.building or main.mode == "plans"]]:
		var p := Vector2(W - q[1], H - q[2]); glass(q[0], p, q[3], q[4], q[5], q[6], q[8]); keycap(q[7], p + Vector2(18, 25), 11)
	if mood_t > 0 and main.mode == "play":
		var mw := font.get_string_size(mood, 0, -1, 15).x
		text(mood, Vector2(W - mw - 20, H - 112), 15, Color(0.86, 0.8, 1, clampf(mood_t, 0, 1)), false)
	# nine on deck
	for i in 9:
		var p := Rect2(W / 2 + (i - 4) * 67 - 30, H - 68, 60, 60)
		if main.building:
			var t: Array = Build.TOOLS[i]
			var on: bool = main.tool == i and main.hand == ""
			var pics_ := ["b_wall", "b_pull", "b_roof", "b_door", "b_window", "hearth", Craft.ORDER[main.station], "", "b_mat:" + main.build.mats[main.build.pick]]
			if i == 7: tile("slot7", p, "red", Kit.ui("s_remove"), t[1], on)
			else: tile("slot%d" % i, p, "gold" if i == 8 else "orange", show_.pic(pics_[i]), t[1], on, false, str(main.count(main.build.mats[main.build.pick])) if i == 8 else "")
		else:
			var s: String = main.slots[i]
			var on: bool = main.sel == i
			if s == "": tile("slot%d" % i, p, "hole", null, "", on and main.hand == "")
			elif s.begins_with("i:"): var it := s.substr(2); tile("slot%d" % i, p, "hole", show_.pic(it), Kit.ITEMS[it][0], on and main.hand == it, main.count(it) < 1, str(main.count(it)))
			else:
				if tile("slot%d" % i, p, Kit.SPELLS[s][1], Kit.ui("s_" + s), Kit.SPELLS[s][0], on and main.hand == ""): hover_spell = s
				var cd: float = main.magic.wait.get(s, 0.0) / Kit.SPELLS[s][2]
				if cd > 0.02: var q := p.grow(-6); box_(Rect2(q.position, Vector2(q.size.x, q.size.y * minf(cd, 1.0))), Color(0.02, 0.03, 0.12, 0.72), Color(0, 0, 0, 0), 12, 0) # it drains away
		keycap(str(i + 1), p.position + Vector2(8, 5), 10)
	if main.building and main.mode == "play": building_now(W, H)
	if main.player.breath < 0.995: # air
		var q := Vector2(W / 2 - 90, H * 0.62)
		for i in 9:
			if i < ceili(main.player.breath * 9): draw_circle(q + Vector2(i * 22.5, sin(Time.get_ticks_msec() * 0.004 + i) * 2.5), 8, Color(0.65, 0.9, 1, 0.85)); draw_circle(q + Vector2(i * 22.5 - 2.5, sin(Time.get_ticks_msec() * 0.004 + i) * 2.5 - 2.5), 2.5, Color.WHITE)
			else: draw_arc(q + Vector2(i * 22.5, 0), 7, 0, TAU, 12, Color(0.65, 0.9, 1, 0.3), 1.5)
	if main.mode != "play": return
	var name_ := ""
	var sub := ""
	if main.hand != "": name_ = Kit.ITEMS[main.hand][0] + ("" if Kit.ITEMS[main.hand][1] == "tool" else " x%d" % main.count(main.hand)); sub = {"eat": "Left: eat", "place": "Left: set down. " + ("Wheel: turn" if main.sel < 0 else "Shift and wheel: turn"), "paint": "Left: paint something you built", "throw": "Left: throw it", "tool": HOW.get(main.hand, ""), "dye": "Left: dye the furniture you aim at, or your robe", "carve": "Left: carve a rune into it (or press G)"}.get(Kit.ITEMS[main.hand][1] if not Yard.mine(main.hand) else "tool", "") + ". Q: put away"
	elif main.building:
		name_ = Build.TOOLS[main.tool][1]; sub = Build.TOOLS[main.tool][2]
		if main.tool == 6 and main.station > 0: var st: String = Craft.ORDER[main.station]; name_ = Craft.STATIONS[st][0]; sub = "Left: set it down. Right: another kind. Wheel: turn"
	elif main.slot_spell() != "": name_ = Kit.SPELLS[main.slot_spell()][0]; sub = Kit.SPELLS[main.slot_spell()][3] if main.slot_spell() != "beside" else main.net.where_to()
	else: name_ = "Staff"; sub = "Left: whack"
	if main.broom.riding and main.hand == "broom": sub = "Left: burst of speed. Right: change how it looks"
	if main.building and main.tool == 0 and main.hand == "" and main.build.loose(): sub = "Start on a glowing end to carry on from there"
	if main.build.drawing:
		var mt: String = main.build.mats[main.build.pick]
		var have: int = main.count(mt)
		var uses := mini(ceili(main.build.length_of(main.build.path, false)), have)
		name_ = "%d of %d %s" % [uses, have, mt]; sub = "Meet your start, or another wall, to close a room"
		var at := Vector2(W / 2 - 70, H / 2 + 34)
		draw_rect(Rect2(at - Vector2(3, 3), Vector2(146, 14)), Color(0.05, 0.08, 0.18, 0.85)); draw_rect(Rect2(at, Vector2(140 * (1.0 - float(uses) / maxi(have, 1)), 8)), Color(0.55, 0.85, 0.5) if uses < have * 0.75 else Color(1, 0.5, 0.3)); text("%d %s left" % [have - uses, mt], at + Vector2(70, 24), 15, Color.WHITE if uses < have * 0.75 else Color(1, 0.75, 0.55))
	var w := font.get_string_size(name_, 0, -1, 18).x + 56
	cap("", Rect2(W / 2 - w / 2, H - 120, w, 34), name_, 18); hints_mid(sub, Vector2(W / 2, H - 138), 14)
	if note_t > 0: var a_ := clampf(note_t * 2, 0, 1); var nw := wide(note, 19) + 50; pill(Rect2(W / 2 - nw / 2, H - 200, nw, 40), "p_dark", Color(1, 1, 1, a_ * 0.92)); text(note, Vector2(W / 2, H - 181), 19, Color(1, 0.95, 0.78, a_))
func building_now(W: float, H: float) -> void: # stations to choose from, and how to stop
	var p := Vector2(W - 124, 40)
	pane(Rect2(p.x - 104, -40, 270, 168), 2, 30); keycap("B", p + Vector2(-78, -14), 12); text("Done building", p + Vector2(-56, -14), 15, Color.WHITE, false); keycap("Tab", p + Vector2(-74, 18), 12); text("See everything", p + Vector2(-46, 18), 15, Color.WHITE, false); keycap("Z", p + Vector2(-78, 50), 12); text("Undo", p + Vector2(-56, 50), 15, Color.WHITE, false)
	if main.tool != 6 or main.hand != "": return
	var n := Craft.ORDER.size()
	pane(Rect2(W / 2 - n * 62, H - 330, n * 124, 122), 2, 26)
	for i in n:
		var k: String = Craft.ORDER[i]
		var r := Rect2(W / 2 - n * 62 + i * 124 + 6, H - 324, 112, 110)
		var on: bool = main.station == i
		if on: box_(r, Color(1, 0.75, 0.35, 0.35), Color(1, 0.9, 0.55), 16, 3)
		var t := show_.pic(k)
		if t: draw_texture_rect(t, Rect2(r.position + Vector2(23, 0), Vector2(66, 66)), false, Color.WHITE if main.craft.has_for(k) else Color(0.6, 0.6, 0.7))
		text(Craft.about(k)[0], r.position + Vector2(56, 72), 13); pages.money(Craft.about(k)[1], r.position + Vector2(56, 94), 28 if Craft.about(k)[1].size() > 3 else 36, true, 10)

const HOW := {"stable": "Left: build it here. Wheel: turn", "broom": "Left: get on. Right: change how it looks", "inkmap": "Left: open it, or press M", "mapscrap": "Left: lay three of them together", "treasuremap": "Left: look at it", "fence": "Hold left and drag. Let go to finish", "stonefence": "Hold left and drag. Let go to finish", "pathstone": "Hold left and drag. Let go to finish", "lightstring": "Hold left at one end, let go at the other", "fencegate": "Left: on a fence, or on the ground", "hanglamp": "Left: on a ceiling, wall, branch or the ground", "ivycutting": "Left: plant it against a wall outside", "leafpaper": "Left: put it up. Right: peel it off", "starpaper": "Left: put it up. Right: peel it off", "stripepaper": "Left: put it up. Right: peel it off", "checkfloor": "Left: lay it. Right: peel it off", "swirlfloor": "Left: lay it. Right: peel it off", "herringfloor": "Left: lay it. Right: peel it off", "roseglass": "Left: on a window. Right: take it out", "moonglass": "Left: on a window. Right: take it out", "sunglass": "Left: on a window. Right: take it out", "tyranthorn": "Left: swing. Jump and swing for a ring of fire", "bow": "Hold left to draw, let go to shoot. Right: another arrow", "fairybow": "Hold left to draw, let go. Most arrows cost nothing", "spear": "Hold left, let go to throw. Walk over it to get it back", "homespear": "Hold left, let go to throw. It comes back to you", "sharkspear": "Hold left, let go to throw. Three teeth", "glider": "Hold it and jump from somewhere high", "greedhammer": "Left: breaks stone, and gets three times as much", "vinerake": "Left: gather. Half of it grows straight back", "camera": "Right: look through it. Left: take a picture. P: album", "frame": "Left: hang your photograph on a wall. P: pick another", "steelsword": "Left: swing. Hits everything in front of you", "embersword": "Left: swing. What you hit goes on burning", "frostsword": "Left: swing. What you hit freezes for a moment", "stormsword": "Left: swing. Lightning follows, now and then", "steelhammer": "Left: break a boulder in one hit", "steelrake": "Left: gather everything in a wide circle", "woodspan": "Stand where it starts and point at where it ends. Left: build", "steelspan": "Stand where it starts and point at where it ends. Left: build", "rod": "Left: cast at open water", "brightrod": "Left: cast at open water. Fish cannot leave it alone", "rake": "Left: gather everything around the spot. Garden beds too", "rainrake": "Left: gather, and water garden beds", "fairyrake": "Left: gather twice as much", "hammer": "Left: break stone fast, or hit something", "stormhammer": "Left: hit it, and the sky hits it too", "quakehammer": "Left: break every stone around the spot", "wrench": "Left: turn furniture a little", "moonwrench": "Left: furniture comes back to you from afar", "sketchbook": "Left: draw the beast in front of you, or open the book"}
const FEEL := {"poison": "s_sporecloud", "clean": "s_clean", "party": "s_party", "backfire": "s_backfire", "decoy": "s_decoy", "runes": "s_runeflare", "eclipse": "s_eclipse", "swift": "s_gust", "float": "s_moonstep", "owl": "s_glow", "shade": "s_ink", "gills": "s_gills", "mend": "s_mend", "strong": "s_ember", "hard": "s_shell", "fin": "s_rush", "quick": "s_turnsun", "shine": "s_flare", "thorns": "s_thorns", "stride": "s_stride", "wing": "s_wing", "wind": "s_wind"}
func feelings(H: float) -> void: # what is on you, and for how long
	var l := []
	if main.boost != "": l.append([main.boost, main.boost_t])
	for k in main.arts.auras:
		if k != main.boost: l.append([k, main.arts.auras[k]])
	if main.arts.guard > 0: l.append(["shell", main.arts.guard])
	for i in l.size():
		var p := Vector2(30 + (i % 5) * 46, H - 146 - (i / 5) * 52)
		glass("", p, 17, "orange" if l[i][0] == "shell" else "green", FEEL.get(l[i][0], "s_shell"), "Shell" if l[i][0] == "shell" else Kit.BOOSTS[l[i][0]])
		if p.distance_to(get_local_mouse_position()) < 17 and main.mode != "play": hover_say = "Shell" if l[i][0] == "shell" else Kit.BOOSTS[l[i][0]]
		var s := int(l[i][1])
		text("%d:%02d" % [s / 60, s % 60] if s > 59 else str(s), p + Vector2(0, 24), 12)
func idea(W: float, H: float) -> void: # something you could make now, with what is in your satchel
	if main.ideas.is_empty() or main.mode != "play" or main.building or main.fighting > 0: return
	main.idea_t += get_process_delta_time()
	var t: float = main.idea_t; var q: Array = main.ideas[0]
	if t > 7.0: main.ideas.pop_front(); main.idea_t = 0.0; return
	if t < 0.05 and not idea_rang: idea_rang = true; Kit.sfx("twinkle", -8, 1.15)
	if t > 1.0: idea_rang = false
	var u := 1.0 - pow(1.0 - clampf(t / 0.35, 0, 1), 3.0); u *= smoothstep(7.0, 6.6, t)
	var w := maxf(maxf(wide(q[1], 19), wide(q[2], 14)), wide("You could make", 14)) + 122
	var r := Rect2(W - (w + 18) * u, H * 0.40, w, 92)
	pane(r, 0, 24); var c := r.position + Vector2(48, 46); draw_circle(c, 35, Color(0.03, 0.05, 0.2, 0.55)); draw_arc(c, 35, 0, TAU, 32, Color(1, 0.86, 0.45, 0.9), 2.5, true)
	var pic := show_.pic(q[0]); var s := 29.0 + sin(t * 4.0) * 1.5
	if pic: draw_texture_rect(pic, Rect2(c - Vector2(s, s), Vector2(s, s) * 2), false)
	text("You could make", r.position + Vector2(96, 21), 14, Color(0.8, 0.86, 1), false); text(q[1], r.position + Vector2(96, 45), 19, Color(1, 0.93, 0.6), false); text(q[2], r.position + Vector2(96, 69), 14, Color.WHITE, false)
var idea_rang := false
func watching(W: float, H: float) -> void: # you are getting the hang of something
	var s: Array = main.arts.study
	if s[2] <= 0 or main.mode != "play": return
	var p := Vector2(W - 60, H * 0.62)
	var a := clampf(s[2], 0, 1)
	draw_circle(p, 27, Color(0.06, 0.08, 0.2, 0.75 * a)); draw_arc(p, 24, -PI / 2, -PI / 2 + TAU * clampf(s[1], 0, 1), 32, Color(1, 0.86, 0.45, a), 5.0)
	var i := 15.0 + sin(Time.get_ticks_msec() * 0.006) * 1.5
	draw_texture_rect(Kit.ui("s_" + s[0]), Rect2(p - Vector2(i, i), Vector2(i, i) * 2), false, Color(1, 1, 1, a * (0.25 + 0.6 * s[1]))); text("You are picking something up", p + Vector2(-20 - font.get_string_size("You are picking something up", 0, -1, 14).x / 2 - 16, 0), 14, Color(1, 0.94, 0.75, a))
var wheel_pick := ""
func reticle(W: float, H: float) -> void:
	var c := Vector2(W, H) / 2
	draw_circle(c, 3.6, Color(0.05, 0.08, 0.2, 0.6)); draw_circle(c, 2.2, Color.WHITE)
	if main.building and main.tool == 0 and main.hand == "":
		var cam0: Camera3D = main.player.cam
		for q in main.build.loose():
			var at := Vector3(q.x, main.land.y(q.x, q.z) + 1.0, q.z)
			if cam0.is_position_behind(at): continue
			glass("", cam0.unproject_position(at) * size / Vector2(main.view.size), clampf(130.0 / cam0.global_position.distance_to(at), 8, 18) * (1.0 + sin(Time.get_ticks_msec() * 0.006) * 0.15), "gold", "", "", true)
	if main.building and main.tool == 1:
		var cam: Camera3D = main.player.cam
		var b: Build = main.build
		var k := size / Vector2(main.view.size)
		for i in b.knobs.size():
			var at: Vector3 = b.knobs[i].at
			if cam.is_position_behind(at) or b.knob: continue
			glass("", cam.unproject_position(at) * k, clampf(90.0 / cam.global_position.distance_to(at), 6, 15), "gold" if i == b.hot else "blue", "")
		if b.knob: glass("", cam.unproject_position(b.knob.at) * k, 16, "green", "")
	if main.target and not main.building:
		var t: String = main.target.say
		var w := font.get_string_size(t, 0, -1, 17).x + 66
		var r := Rect2(c.x - w / 2, c.y + 44, w, 36)
		pill(r, "capsule"); keycap("E", r.position + Vector2(22, 17), 15); text(t, r.position + Vector2(44, 17), 17, Color.WHITE, false)

func boxed(k: String) -> bool: return hunt == "" or Kit.ITEMS[k][0].to_lower().contains(hunt.to_lower())
func listed() -> Array: # what the satchel shows, in the order you chose
	var ks: Array = main.bag.keys().filter(func(k): return Kit.sorted_as(k, Kit.SORTS[shelf_]) and boxed(k))
	if order == 1: ks.sort_custom(func(a, b): return Kit.ITEMS[a][0] < Kit.ITEMS[b][0])
	elif order == 2: ks.sort_custom(func(a, b): return main.count(a) > main.count(b))
	else: ks.reverse() # newest first
	return ks
func grid(ks: Array, amounts: Dictionary, id: String, at: Vector2, cols: int, rows: int, gap: float, side: int, dim := Callable()) -> void:
	var deep := ceili(ks.size() / float(cols))
	roll[side] = clampi(roll[side], 0, maxi(deep - rows, 0))
	var on := -1
	for i in cols * rows:
		var j: int = i + roll[side] * cols
		var r := Rect2(at + Vector2((i % cols) * gap + 2, (i / cols) * gap + 2), Vector2(gap - 4, gap - 4))
		if j >= ks.size(): draw_texture_rect(Kit.ui("t_hole"), r, false, Color(1, 1, 1, 0.42)); continue
		if r.has_point(mouse()): on = i; continue # last, so that it lies on top
		grid_one(ks[j], amounts, id, r, dim)
	if on >= 0: grid_one(ks[on + roll[side] * cols], amounts, id, Rect2(at + Vector2((on % cols) * gap + 2, (on / cols) * gap + 2), Vector2(gap - 4, gap - 4)), dim)
	if deep > rows: scroll(at.x + cols * gap + 3, at.y + 4, rows * gap - 8, roll[side], deep, rows)
func grid_one(k: String, amounts: Dictionary, id: String, r: Rect2, dim: Callable) -> void:
	if tile(id + k, r, "hole", show_.pic(k), "", main.hand == k and id == "item_", dim.is_valid() and dim.call(k), str(amounts[k])):
		if hover_item == "" or drag == "": hover_item = k
		shown = k; main.fresh.erase(k); hover_say = Kit.ITEMS[k][0]
	if main.fresh.has(k) and id == "item_": star(r.position + Vector2(10, 10), 9)
func wrap_text(t: String, wide: float, px: int) -> Array:
	var out := [""]
	for w in t.split(" "):
		var next: String = (out[-1] + " " + w).strip_edges()
		if font.get_string_size(next, 0, -1, px).x > wide and out[-1] != "": out.append(w)
		else: out[-1] = next
	return out
func wheel(m: Vector2, by: int) -> void:
	if main.mode == "notes": main.notes.flip(by); return
	roll[1 if main.mode in ["store", "cauldron"] and m.x > size.x / 2 else 0] += by

func search(b: Rect2) -> void:
	box_(b, Color(0.01, 0.02, 0.08, 0.75), Color(1, 0.92, 0.55) if typing else Color(0.5, 0.62, 0.95, 0.6), int(b.size.y / 2)); hots.append(["hunt", b, 0])
	text(hunt + ("|" if typing and Time.get_ticks_msec() % 900 < 500 else "") if hunt != "" or typing else "Search", b.position + Vector2(16, b.size.y / 2), 16, Color.WHITE if hunt != "" or typing else Color(0.6, 0.68, 0.85), false)

func note_tools(W: float, H: float) -> void:
	var b: Rect2 = main.notes.book()
	pages.ribbon(W); search(Rect2(b.position.x - 128, b.position.y + 24, 140, 36))
	var x := minf(b.end.x + 48, W - 46)
	pane(Rect2(x - 44, b.position.y + 14, 90, 392), 1, 26)
	var y := b.position.y + 52
	for t in [["pen", "s_pen", "Draw"], ["text", "s_text", "Type"], ["eraser", "s_eraser", "Erase"]]:
		glass("tool_" + t[0], Vector2(x, y), 25, "blue", t[1], "Click the page, then type" if t[0] == "text" else "", main.notes.tool == t[0]); text(t[2], Vector2(x, y + 34), 13, Color(1, 0.94, 0.7) if main.notes.tool == t[0] else Color(0.8, 0.85, 1)); y += 76
	y += 2
	for i in 4:
		glass("ink_%d" % i, Vector2(x, y), 14, ["dark", "red", "blue", "green"][i], "", "", main.notes.ink == i); y += 33
	glass("prev", Vector2(b.position.x - 34, b.end.y - 60), 25, "teal", "s_left"); glass("next", Vector2(b.end.x + 34 if b.end.x + 34 < W - 26 else W - 30, b.end.y - 150), 25, "teal", "s_right")
	press_("close", Rect2(x - 40, b.end.y - 76, 80, 40), true, "p_green"); text("Done", Vector2(x, b.end.y - 56), 16)
	if hover_say != "":
		var w := font.get_string_size(hover_say, 0, -1, 15).x + 36
		var m := get_local_mouse_position()
		cap("", Rect2(clampf(m.x - w - 30, 4, W - w - 4), m.y - 15, w, 30), hover_say, 15)

func slide() -> void:
	if not Input.is_mouse_button_pressed(MOUSE_BUTTON_LEFT): sliding = -1; main.keep_options(); return
	slide_to(mouse())
func slide_to(m: Vector2) -> void:
	for q in hots_before: if q[0] == "slide_%d" % sliding:
		var r: Rect2 = q[1].grow(-8)
		var v := clampf((m.x - r.position.x) / r.size.x, 0, 1)
		if sliding == 0: Kit.volume = v
		else: main.sense = maxf(v * 2.0, 0.2)
var hots_before := []
func find(m: Vector2) -> String:
	for i in range(hots.size() - 1, -1, -1):
		var h: Array = hots[i]
		if h[1] is Rect2:
			if h[1].has_point(m): return h[0]
		elif h[1].distance_to(m) < h[2]: return h[0]
	return ""
func assign(i: int) -> void:
	var what := hover_spell
	if what == "" and hover_item != "":
		if not Kit.ITEMS[hover_item][1] in ["eat", "place", "paint", "throw", "tool", "dye", "carve"]: Kit.sfx("nope"); return
		what = "i:" + hover_item
	if what == "": return
	var old: int = main.slots.find(what)
	if old >= 0: main.slots[old] = main.slots[i]
	main.slots[i] = what; Kit.sfx("click")
func right(m: Vector2) -> void:
	if main.mode == "paint": main.painting.suck(m); return
	if main.mode == "map": main.inkmap.right(m); return
	var id := find(m)
	if id.begins_with("slot") and main.mode in ["panel", "spells"]: main.slots[int(id.right(1))] = ""; Kit.sfx("click")
	elif id.begins_with("put_"): main.stow(id.trim_prefix("put_"), 1, true)
	elif id.begins_with("take_"): main.stow(id.trim_prefix("take_"), 1, false)
func release(m: Vector2) -> void:
	if main.mode in Hobby.MODES: main.hobby.release(m); return
	if drag == "": return
	var id := find(m)
	if drag.begins_with("i:"): hover_spell = ""; hover_item = drag.substr(2)
	else: hover_spell = drag
	var was := drag
	drag = ""
	if was.begins_with("i:") and id == "item_" + was.substr(2) and m.distance_to(drag_from) < 14: use_it(was.substr(2)) # a click, not a drag
	elif id.begins_with("slot"): assign(int(id.right(1)))
func use_it(k: String) -> void:
	Kit.sfx("click")
	if Kit.ITEMS[k][1] == "part": main.play(); main.open_wizard(false, "parts"); main.salon.adding = k
	elif Kit.ITEMS[k][1] != "": main.building = false; main.sel = -1; main.hand = k; main.play()
func press_id(id: String) -> void: # tests
	for h in hots:
		if h[0] == id: press(h[1] if h[1] is Vector2 else h[1].get_center()); return
	if id == "empty":
		for k in main.store.box.keys(): main.stow(k, 1 << 30, false)
func start_with(t: int) -> void: # from the building page straight to work
	main.play(); main.hand = ""; main.tool = t
	if not main.building: main.set_build(true)
func press(m: Vector2) -> bool:
	var id := find(m)
	typing = id == "hunt"
	if main.mode in Hobby.MODES and not (main.mode == "album" and id.begins_with("b_")): return main.hobby.press(id, m)
	if id == "":
		pick_item = ""; return false
	drag_from = m
	if id.begins_with("spell_"): drag = id.trim_prefix("spell_"); return true
	if id.begins_with("item_"): drag = "i:" + id.trim_prefix("item_"); return true
	if id.begins_with("slide_"): sliding = int(id.right(1)); slide_to(m); return true
	if id.begins_with("slot"):
		var i := int(id.right(1))
		if main.mode in ["panel", "spells"] and not main.building and main.slots[i] != "": drag = main.slots[i]
		return true
	Kit.sfx("click")
	if id.begins_with("w_open_"): page = ""; main.enter_world(main.shelf[int(id.trim_prefix("w_open_"))].file); return true
	if id.begins_with("w_bin_"):
		var f: String = main.shelf[int(id.trim_prefix("w_bin_"))].file
		if pick_item == f: pick_item = ""; main.bin_world(f)
		else: pick_item = f
		return true
	if id.begins_with("z_"): main.salon.click(id, m); return true
	if id.begins_with("use_"): use_it(id.trim_prefix("use_"))
	elif id.begins_with("school_"): pages.school = int(id.right(1))
	elif id.begins_with("plan_"): start_with(int(id.right(1)))
	elif id.begins_with("stat_"): main.station = int(id.right(1)); start_with(6)
	elif id.begins_with("mat_"):
		main.build.pick = int(id.right(1))
		for z in Pages.PARTS: show_.forget(z[0])
	elif id.begins_with("put_"): main.stow(id.trim_prefix("put_"), 1 << 30, true)
	elif id.begins_with("take_"): main.stow(id.trim_prefix("take_"), 1 << 30, false)
	elif id.begins_with("sort_"): shelf_ = int(id.right(1)); roll[0] = 0
	elif id.begins_with("toss_"): main.toss(id.trim_prefix("toss_"))
	elif id.begins_with("make_"):
		var q: Array = Kit.RECIPES[int(id.trim_prefix("make_"))]
		if main.pot.size() == 1: main.toss(q[1] if main.pot[0] == q[0] else q[0])
		elif main.pot.is_empty() and main.brew <= 0: main.toss(q[0]); main.toss(q[1])
	elif id.begins_with("tool_"): main.notes.drop_caret(); main.notes.tool = id.trim_prefix("tool_")
	elif id.begins_with("ink_"): main.notes.ink = int(id.right(1))
	if main.net.page.press(id): return true
	match id:
		"order": order = (order + 1) % 3
		"match":
			for k in main.store.box.keys(): main.stow(k, 1 << 30, true)
		"empty":
			for k in main.store.box.keys(): main.stow(k, 1 << 30, false)
		"close", "resume":
			if main.mode == "cauldron": main.leave_pot()
			else:
				page = ""; main.notes.drop_caret(); main.keep_options(); main.play()
		"again": main.again()
		"named": main.done_naming()
		"prev": main.notes.flip(-1)
		"next": main.notes.flip(1)
		"b_spells": main.open("spells")
		"b_plans": main.open("plans")
		"b_album": main.photo.open_album()
		"fullscreen": DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_WINDOWED if DisplayServer.window_get_mode() in [DisplayServer.WINDOW_MODE_FULLSCREEN, DisplayServer.WINDOW_MODE_EXCLUSIVE_FULLSCREEN] else DisplayServer.WINDOW_MODE_FULLSCREEN)
		"b_bag": main.open("panel")
		"b_notes": main.open("notes")
		"b_menu": main.open("menu")
		"b_wizard": main.play(); main.open_wizard()
		"leave": main.keep_options(); main.save(); main.net.leave(); get_tree().quit()
		"continue":
			main.play()
			if not main.made: main.open_wizard(true)
		"new":
			pick_item = ""
			if main.new_world(): page = ""
			else: main.read_shelf(); page = "worlds" # full: throw one away first
		"worlds": main.read_shelf(); pick_item = ""; page = "worlds"
		"w_back": page = ""; pick_item = ""
		"to_title": main.keep_options(); main.to_title()
		"quit": get_tree().quit()
	return true
