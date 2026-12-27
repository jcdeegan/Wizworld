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
var panel := StyleBoxTexture.new()
var caps := {}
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
	panel.texture = Kit.ui("panel"); panel.set_texture_margin_all(30)
	for n in ["capsule", "capsule_hot", "capsule_down"]:
		var s := StyleBoxTexture.new()
		s.texture = Kit.ui(n); s.texture_margin_left = 18; s.texture_margin_right = 18; s.texture_margin_top = 16; s.texture_margin_bottom = 16
		caps[n] = s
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
func over(p: Vector2, r: float) -> bool: return main.mode != "play" and get_local_mouse_position().distance_to(p) < r
func glass(id: String, p: Vector2, r: float, col: String, icon: String, tip := "", bright := false, dim := false) -> bool:
	var o := over(p, r)
	if o: hover_say = tip
	var k := r * (1.1 if o or bright else 1.0)
	if bright: draw_circle(p, k + 5, Color(1, 0.9, 0.5, 0.75))
	var m := Color(1, 1, 1) if not dim else Color(0.5, 0.52, 0.6)
	draw_texture_rect(Kit.ui("b_" + col), Rect2(p - Vector2(k, k), Vector2(k, k) * 2), false, m * (1.18 if o else 1.0))
	if icon != "":
		var i := k * 0.62
		draw_texture_rect(Kit.tex(icon) if icon.begins_with("i_") else Kit.ui(icon), Rect2(p - Vector2(i, i), Vector2(i, i) * 2), false, m)
	if id != "": hots.append([id, p, r])
	return o
func cap(id: String, r: Rect2, t: String, px := 19, hot := false) -> void:
	var o: bool = r.has_point(get_local_mouse_position()) and id != "" and main.mode != "play"
	draw_style_box(caps["capsule_down" if o else ("capsule_hot" if hot else "capsule")], r); text(t, r.get_center(), px)
	if id != "": hots.append([id, r, 0])

func _draw() -> void:
	hots = []; hover_say = ""; hover_spell = ""
	var now := Time.get_ticks_msec()
	var dt := minf((now - last) / 1000.0, 0.1)
	last = now; note_t -= dt; speech_t -= dt; mood_t -= dt
	var W := size.x
	var H := size.y
	if main.mode == "title": title(W, H); return
	if main.mode == "dead":
		main.passing.draw(self, W, H); return
	if main.mode == "notes": note_tools(W, H); return
	if main.mode == "wizard":
		main.salon.draw(self)
		if mood_t > 0: text(mood, Vector2((W - 540) / 2, H - 62), 17, Color(0.86, 0.8, 1, clampf(mood_t, 0, 1)))
		tooltip(W); return
	if main.photo.dream > 0 and main.mode == "play" and not main.photo.up: main.photo.draw_dream(self, W, H)
	if main.mode in Hobby.MODES: main.hobby.draw_mode(self, W, H)
	else: bar(W, H)
	if main.mode == "play": main.hobby.draw_play(self, W, H)
	if speech_t > 0 and is_instance_valid(talker): bubble(W, H)
	if main.mode == "play" and not main.photo.up: reticle(W, H)
	watching(W, H)
	if main.wheel_on and main.mode == "play": spell_wheel(W, H)
	if main.grab: caught(W, H)
	match main.mode:
		"panel": satchel(W, H)
		"cauldron": cauldron(W, H)
		"store": trunk(W, H)
		"menu": menu(W, H)
		"name": naming(W, H)
	main.passing.draw_lids(self, W, H)
	var y := H * 0.36
	for g in [] if main.mode in ["panel", "store"] or main.mode in Hobby.MODES else gains.duplicate(): # these wait until you can see them
		g[2] -= dt
		if g[2] <= 0: gains.erase(g); continue
		var a := clampf(g[2], 0, 1)
		draw_texture_rect(Kit.tex("i_" + g[0]), Rect2(W - 210, y - 18, 36, 36), false, Color(1, 1, 1, a)); text("+%d %s" % [g[1], Kit.ITEMS[g[0]][0]], Vector2(W - 168, y), 17, Color(1, 1, 1, a), false); y += 38
	if fans and not main.mode in ["panel", "store", "cauldron", "menu"]:
		var f: Array = fans[0]
		f[4] -= dt
		var s := smoothstep(0.0, 0.3, 5.0 - f[4]) * smoothstep(0.0, 0.3, f[4])
		var w := maxf(font.get_string_size(f[3], 0, -1, 16).x, font.get_string_size(f[2], 0, -1, 25).x) + 150
		var r := Rect2(W / 2 - w / 2, 76 - (1 - s) * 190, w, 92)
		draw_style_box(panel, r); glass("", r.position + Vector2(52, 46), 34, f[1], f[0]); text(f[2], r.position + Vector2(100, 32), 25, Color(1, 0.94, 0.7), false); text(f[3], r.position + Vector2(100, 63), 16, Color(0.85, 0.92, 1), false)
		if f[4] <= 0: fans.pop_front()
	if drag != "":
		var m := get_local_mouse_position()
		if drag.begins_with("i:"): glass("", m, 27, "blue", "i_" + drag.substr(2))
		else: glass("", m, 27, Kit.SPELLS[drag][1], "s_" + drag)
	if drag == "" and main.mode != "panel": tooltip(W)
func tooltip(W: float) -> void:
	if hover_say != "":
		var w := font.get_string_size(hover_say, 0, -1, 15).x + 36
		var m := get_local_mouse_position() + Vector2(0, -46)
		cap("", Rect2(clampf(m.x - w / 2, 4, W - w - 4), m.y - 15, w, 30), hover_say, 15)

func caught(W: float, H: float) -> void: # how far out you are
	var c := Vector2(W / 2, H * 0.68)
	var beat := 1.0 + absf(sin(Time.get_ticks_msec() * 0.012)) * 0.08
	text("Fight your way out!", c - Vector2(0, 34), int(30 * beat), Color(1, 0.86, 0.6)); text("Click, click, click", c + Vector2(0, 40), 17)
	draw_style_box(caps["capsule"], Rect2(c.x - 180, c.y - 11, 360, 24)); draw_rect(Rect2(c.x - 172, c.y - 5, 344 * clampf(main.grab.out, 0, 1), 12), Color(1.0, 0.55, 0.3).lerp(Color(0.5, 1.0, 0.45), main.grab.out))
func bubble(W: float, H: float) -> void: # the Goohawk is talking
	var cam: Camera3D = main.player.cam
	var at: Vector3 = talker.global_position + Vector3(0, 1.45, 0)
	var p := Vector2(W / 2, 150)
	if not cam.is_position_behind(at): p = cam.unproject_position(at) * size / Vector2(main.view.size)
	var w := font.get_string_size(speech, 0, -1, 18).x + 40
	p = p.clamp(Vector2(w / 2 + 8, 205 if fans else 120), Vector2(W - w / 2 - 8, H - 230))
	var c: Color = Beast.GOO[talker.v]
	var a := clampf(speech_t * 2, 0, 1)
	draw_style_box(caps["capsule"], Rect2(p.x - w / 2, p.y - 17, w, 34)); text(speech, p, 18, Color(c.lerp(Color.WHITE, 0.55), a))
	if talker.called != "": text(talker.called, p - Vector2(0, 28), 14, Color(c.lerp(Color.WHITE, 0.3), a))
func naming(W: float, H: float) -> void:
	var r := Rect2(W / 2 - 230, H / 2 + 20, 460, 190)
	draw_style_box(panel, r); text("Name your " + ("Goohawk" if main.naming.kind == "goohawk" else Wild.NAMES[main.naming.kind]), r.position + Vector2(230, 36), 24, Color(1, 0.94, 0.7))
	draw_rect(Rect2(r.position + Vector2(60, 66), Vector2(340, 42)), Color(0.04, 0.06, 0.14)); text(main.typed + ("|" if Time.get_ticks_msec() % 900 < 500 else " "), r.position + Vector2(230, 87), 22)
	cap("named", Rect2(r.position + Vector2(130, 126), Vector2(200, 42)), "Done", 20, true)

func bar(W: float, H: float) -> void:
	draw_rect(Rect2(0, H - 15, W, 15), Color(0.11, 0.15, 0.28, 0.96)); draw_line(Vector2(0, H - 15), Vector2(W, H - 15), Color(0.62, 0.7, 0.86), 2.0)
	var c := Kit.ui("corner")
	draw_texture_rect(c, Rect2(0, H - 117, 230, 117), false)
	draw_set_transform(Vector2(W, 0), 0, Vector2(-1, 1)); draw_texture_rect(c, Rect2(0, H - 117, 230, 117), false); draw_set_transform(Vector2.ZERO)
	draw_texture(Kit.ui("dock"), Vector2(W / 2 - 390, H - 92))
	draw_texture(Kit.ui("top"), Vector2(W / 2 - 130, 0))
	# health globe
	var g := Vector2(58, H - 57)
	var r := 45.0
	draw_texture_rect(Kit.ui("b_dark"), Rect2(g - Vector2(r, r), Vector2(r, r) * 2), false)
	var k := clampf(main.hp / 100.0, 0, 1)
	draw_texture_rect_region(Kit.ui("b_red"), Rect2(g.x - r, g.y + r - 2 * r * k, 2 * r, 2 * r * k), Rect2(0, 88 * (1 - k), 88, 88 * k)); text(str(ceili(main.hp)), g, 21)
	glass("", Vector2(128, H - 72), 19, "blue" if main.safe else "dark", "s_home", "", false, not main.safe)
	feelings(H)
	text("Safe" if main.safe else "Outside", Vector2(128, H - 42), 13, Color(0.8, 0.88, 1))
	# the sun or moon crosses the little window at the top
	var n: bool = main.is_night()
	var f: float = fposmod(main.clock - 0.80, 1.0) / 0.41 if n else (main.clock - 0.21) / 0.59
	draw_line(Vector2(W / 2 - 62, 40), Vector2(W / 2 + 62, 40), Color(0.5, 0.6, 0.8, 0.5), 2)
	glass("", Vector2(W / 2 + lerpf(-58, 58, f), 40 - sin(f * PI) * 18), 15, "violet" if n else "gold", "s_moon" if n else "s_sun")
	# corner buttons
	glass("b_build", Vector2(W - 52, H - 72), 30, "orange", "s_hammer", "Build (B)", main.building); glass("b_bag", Vector2(W - 116, H - 78), 24, "blue", "s_bag", "Satchel (Tab)", main.mode == "panel")
	glass("b_notes", Vector2(W - 112, H - 30), 20, "teal", "s_book", "Field notes (N)"); glass("b_menu", Vector2(W - 158, H - 30), 16, "dark", "s_menu", "Menu (Esc)"); glass("b_wizard", Vector2(W - 166, H - 66), 17, "violet", "s_c_hat", "Your wizard and staff (C)")
	if mood_t > 0 and main.mode == "play":
		var mw := font.get_string_size(mood, 0, -1, 15).x
		text(mood, Vector2(W - mw - 20, H - 136), 15, Color(0.86, 0.8, 1, clampf(mood_t, 0, 1)), false)
	text("C", Vector2(W - 150, H - 54), 12); text("B", Vector2(W - 28, H - 48), 13); text("Tab", Vector2(W - 92, H - 60), 12); text("N", Vector2(W - 94, H - 16), 12)
	# nine on deck
	for i in 9:
		var p := Vector2(W / 2 + (i - 4) * 66, H - 42)
		if main.building:
			var t: Array = Build.TOOLS[i]
			if i == 8:
				var m: String = main.build.mats[main.build.pick]
				glass("slot8", p, 27, "gold", "i_" + m); text(str(main.count(m)), p + Vector2(0, 21), 14)
			else: glass("slot%d" % i, p, 27, "red" if i == 7 else "orange", "s_" + t[0] if i != 6 or main.station == 0 else "i_" + Craft.ORDER[main.station], "", main.tool == i and main.hand == "")
		else:
			var s: String = main.slots[i]
			if s == "": glass("slot%d" % i, p, 25, "dark", "", "", main.sel == i and main.hand == "", true)
			elif s.begins_with("i:"):
				var it := s.substr(2)
				var none: bool = main.count(it) < 1
				glass("slot%d" % i, p, 27, "blue", "i_" + it, Kit.ITEMS[it][0], main.sel == i and main.hand == it, none); text(str(main.count(it)), p + Vector2(12, 17), 14, Color(1, 0.6, 0.5) if none else Color.WHITE)
			else:
				var o := glass("slot%d" % i, p, 27, Kit.SPELLS[s][1], "s_" + s, Kit.SPELLS[s][0], main.sel == i and main.hand == "")
				if o: hover_spell = s
				var cd: float = main.magic.wait.get(s, 0.0) / Kit.SPELLS[s][2]
				if cd > 0.02:
					var pts := PackedVector2Array([p])
					for q in 25: pts.append(p + Vector2(0, -23).rotated(TAU * cd * q / 24.0))
					if cd < 0.999: draw_colored_polygon(pts, Color(0.02, 0.03, 0.1, 0.65))
		text(str(i + 1), p + Vector2(-20, -21), 13, Color(1, 0.95, 0.75))
	if main.player.breath < 0.995: # air
		var q := Vector2(W / 2 - 90, H * 0.62)
		for i in 9:
			if i < ceili(main.player.breath * 9): draw_circle(q + Vector2(i * 22.5, sin(Time.get_ticks_msec() * 0.004 + i) * 2.5), 8, Color(0.65, 0.9, 1, 0.85)); draw_circle(q + Vector2(i * 22.5 - 2.5, sin(Time.get_ticks_msec() * 0.004 + i) * 2.5 - 2.5), 2.5, Color.WHITE)
			else: draw_arc(q + Vector2(i * 22.5, 0), 7, 0, TAU, 12, Color(0.65, 0.9, 1, 0.3), 1.5)
	if main.mode != "play": return
	var name_ := ""
	var sub := ""
	if main.hand != "": name_ = Kit.ITEMS[main.hand][0] + ("" if Kit.ITEMS[main.hand][1] == "tool" else " x%d" % main.count(main.hand)); sub = {"eat": "Left: eat", "place": "Left: set down. " + ("Wheel: turn" if main.sel < 0 else "Shift and wheel: turn"), "paint": "Left: paint something you built", "throw": "Left: throw it", "tool": HOW.get(main.hand, ""), "dye": "Left: dye the furniture you aim at, or your robe", "carve": "Left: carve a rune into it (or press G)"}.get(Kit.ITEMS[main.hand][1], "") + ". Q: put away"
	elif main.building:
		name_ = Build.TOOLS[main.tool][1]; sub = Build.TOOLS[main.tool][2]
		if main.tool == 6 and main.station > 0: var st: String = Craft.ORDER[main.station]; name_ = Craft.STATIONS[st][0]; sub = "%s. Needs %s. Right click: another kind" % [Craft.STATIONS[st][2], main.craft.price(st)]
	elif main.slot_spell() != "": name_ = Kit.SPELLS[main.slot_spell()][0]; sub = Kit.SPELLS[main.slot_spell()][3]
	else: name_ = "Staff"; sub = "Left: whack"
	if main.building and main.tool == 0 and main.hand == "" and main.build.loose(): sub = "Start on a glowing end to carry on from there"
	if main.build.drawing:
		var mt: String = main.build.mats[main.build.pick]
		var have: int = main.count(mt)
		var uses := mini(ceili(main.build.length_of(main.build.path, false)), have)
		name_ = "%d of %d %s" % [uses, have, mt]; sub = "Meet your start, or another wall, to close a room"
		var at := Vector2(W / 2 - 70, H / 2 + 34)
		draw_rect(Rect2(at - Vector2(3, 3), Vector2(146, 14)), Color(0.05, 0.08, 0.18, 0.85)); draw_rect(Rect2(at, Vector2(140 * (1.0 - float(uses) / maxi(have, 1)), 8)), Color(0.55, 0.85, 0.5) if uses < have * 0.75 else Color(1, 0.5, 0.3)); text("%d %s left" % [have - uses, mt], at + Vector2(70, 24), 15, Color.WHITE if uses < have * 0.75 else Color(1, 0.75, 0.55))
	var w := font.get_string_size(name_, 0, -1, 17).x + 60
	cap("", Rect2(W / 2 - w / 2, H - 126, w, 32), name_, 17); text(sub, Vector2(W / 2, H - 142), 14, Color(0.9, 0.95, 1, 0.9))
	if main.hand != "": draw_texture_rect(Kit.tex("i_" + main.hand), Rect2(W / 2 + w / 2 + 4, H - 134, 48, 48), false)
	if note_t > 0: text(note, Vector2(W / 2, H - 176), 19, Color(1, 0.95, 0.78, clampf(note_t * 2, 0, 1)))

const HOW := {"bow": "Hold left to draw, let go to shoot. Right: another arrow", "fairybow": "Hold left to draw, let go. Most arrows cost nothing", "spear": "Hold left, let go to throw. Walk over it to get it back", "homespear": "Hold left, let go to throw. It comes back to you", "sharkspear": "Hold left, let go to throw. Three teeth", "glider": "Hold it and jump from somewhere high", "greedhammer": "Left: breaks stone, and gets three times as much", "vinerake": "Left: gather. Half of it grows straight back", "camera": "Right: look through it. Left: take a picture. P: album", "frame": "Left: hang your photograph on a wall. P: pick another", "steelsword": "Left: swing. Hits everything in front of you", "embersword": "Left: swing. What you hit goes on burning", "frostsword": "Left: swing. What you hit freezes for a moment", "stormsword": "Left: swing. Lightning follows, now and then", "steelhammer": "Left: break a boulder in one hit", "steelrake": "Left: gather everything in a wide circle", "woodspan": "Stand where it starts and point at where it ends. Left: build", "steelspan": "Stand where it starts and point at where it ends. Left: build", "rod": "Left: cast at open water", "brightrod": "Left: cast at open water. Fish cannot leave it alone", "rake": "Left: gather everything around the spot. Garden beds too", "rainrake": "Left: gather, and water garden beds", "fairyrake": "Left: gather twice as much", "hammer": "Left: break stone fast, or hit something", "stormhammer": "Left: hit it, and the sky hits it too", "quakehammer": "Left: break every stone around the spot", "wrench": "Left: turn furniture a little", "moonwrench": "Left: furniture comes back to you from afar", "sketchbook": "Left: draw the beast in front of you, or open the book"}
const FEEL := {"runes": "s_runeflare", "eclipse": "s_eclipse", "swift": "s_gust", "float": "s_moonstep", "owl": "s_glow", "shade": "s_ink", "gills": "s_gills", "mend": "s_mend", "strong": "s_ember", "hard": "s_shell", "fin": "s_rush", "quick": "s_turnsun", "shine": "s_flare", "thorns": "s_thorns", "stride": "s_stride", "wing": "s_wing", "wind": "s_wind"}
func feelings(H: float) -> void: # what is on you, and for how long
	var l := []
	if main.boost != "": l.append([main.boost, main.boost_t])
	for k in main.arts.auras:
		if k != main.boost: l.append([k, main.arts.auras[k]])
	if main.arts.guard > 0: l.append(["shell", main.arts.guard])
	for i in l.size():
		var p := Vector2(26 + (i % 5) * 46, H - 146 - (i / 5) * 52)
		glass("", p, 17, "orange" if l[i][0] == "shell" else "green", FEEL.get(l[i][0], "s_shell"), "Shell" if l[i][0] == "shell" else Kit.BOOSTS[l[i][0]])
		if p.distance_to(get_local_mouse_position()) < 17 and main.mode != "play": hover_say = "Shell" if l[i][0] == "shell" else Kit.BOOSTS[l[i][0]]
		var s := int(l[i][1])
		text("%d:%02d" % [s / 60, s % 60] if s > 59 else str(s), p + Vector2(0, 24), 12)
func watching(W: float, H: float) -> void: # you are getting the hang of something
	var s: Array = main.arts.study
	if s[2] <= 0 or main.mode != "play": return
	var p := Vector2(W - 60, H * 0.62)
	var a := clampf(s[2], 0, 1)
	draw_circle(p, 27, Color(0.06, 0.08, 0.2, 0.75 * a)); draw_arc(p, 24, -PI / 2, -PI / 2 + TAU * clampf(s[1], 0, 1), 32, Color(1, 0.86, 0.45, a), 5.0)
	var i := 15.0 + sin(Time.get_ticks_msec() * 0.006) * 1.5
	draw_texture_rect(Kit.ui("s_" + s[0]), Rect2(p - Vector2(i, i), Vector2(i, i) * 2), false, Color(1, 1, 1, a * (0.25 + 0.6 * s[1]))); text("You are picking something up", p + Vector2(-20 - font.get_string_size("You are picking something up", 0, -1, 14).x / 2 - 16, 0), 14, Color(1, 0.94, 0.75, a))
var wheel_pick := ""
func spell_wheel(W: float, H: float) -> void: # hold F. A slice, one for each kind of spell
	var c := Vector2(W / 2, H / 2 - 30)
	var m: Vector2 = c + main.wheel_at
	draw_rect(Rect2(0, 0, W, H), Color(0.02, 0.03, 0.1, 0.35)); draw_circle(c, 300, Color(0.05, 0.08, 0.2, 0.72)); draw_arc(c, 300, 0, TAU, 64, Color(0.6, 0.7, 0.95, 0.8), 2.5)
	wheel_pick = ""
	var best := 40.0
	var spots := []
	for g in Kit.GROUPS.size():
		var mid := -PI / 2 + g * TAU / Kit.GROUPS.size()
		var edge := Vector2.from_angle(mid - PI / Kit.GROUPS.size())
		draw_line(c + edge * 62, c + edge * 298, Color(0.6, 0.7, 0.95, 0.3), 2); text(Kit.GROUPS[g][0], c + Vector2.from_angle(mid) * (Vector2(336, 318) if g % 3 else Vector2(0, 284 if g == 0 else 243)), 15, Color(1, 0.94, 0.75))
		var i := 0
		for row in [[96, 2], [150, 3], [204, 4], [258, 5]]:
			for j in row[1]:
				if i >= Kit.GROUPS[g][2].size(): break
				spots.append([Kit.GROUPS[g][2][i], c + Vector2.from_angle(mid + (j - (row[1] - 1) / 2.0) * 52.0 / row[0]) * row[0]]); i += 1
	for q in spots:
		if main.magic.known.has(q[0]) and main.wheel_at.length() > 40 and q[1].distance_to(m) < best: best = q[1].distance_to(m); wheel_pick = q[0]
	for q in spots:
		if not main.magic.known.has(q[0]): draw_circle(q[1], 5, Color(0.5, 0.58, 0.8, 0.35)); continue
		var wait_: float = main.magic.wait.get(q[0], 0.0)
		glass("", q[1], 27 if q[0] == wheel_pick else 21, Kit.SPELLS[q[0]][1], "s_" + q[0], "", q[0] == wheel_pick, wait_ > 0.05)
		if wait_ > 0.9: text(str(ceili(wait_)), q[1], 15)
	if wheel_pick != "": text(Kit.SPELLS[wheel_pick][0], c + Vector2(0, -8), 18, Color(1, 0.94, 0.7)); text("Rank %d" % main.magic.rank(wheel_pick), c + Vector2(0, 14), 13)
	else: text("Point", c, 15, Color(0.75, 0.84, 1))
	draw_circle(m, 5, Color.WHITE)
	var w := 700.0
	cap("", Rect2(c.x - w / 2, c.y + 332 if H > 740 else H - 122, w, 32), Kit.SPELLS[wheel_pick][3] if wheel_pick != "" else "Let go of F to hold it. 1 to 9 puts it on that key", 15)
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
		var w := font.get_string_size(t, 0, -1, 16).x + 74
		var r := Rect2(c.x - w / 2, c.y + 44, w, 32)
		draw_style_box(caps["capsule"], r); glass("", r.position + Vector2(18, 16), 15, "green", ""); text("E", r.position + Vector2(18, 15), 15); text(t, r.position + Vector2(44, 15), 16, Color.WHITE, false)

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
	for i in cols * rows: draw_rect(Rect2(at + Vector2((i % cols) * gap + 3, (i / cols) * gap + 3), Vector2(gap - 6, gap - 6)), Color(0.04, 0.06, 0.15, 0.55))
	for i in range(roll[side] * cols, mini((roll[side] + rows) * cols, ks.size())):
		var k: String = ks[i]
		var j: int = i - roll[side] * cols
		var p := at + Vector2((j % cols) * gap, (j / cols) * gap) + Vector2(gap, gap) / 2
		var use: String = Kit.ITEMS[k][1]
		if glass(id + k, p, gap * 0.43, {"eat": "green", "place": "orange", "paint": "violet", "part": "gold", "throw": "red"}.get(use, "blue"), "i_" + k, "", main.hand == k and id == "item_", dim.is_valid() and dim.call(k)): hover_item = k; shown = k; main.fresh.erase(k)
		text(str(amounts[k]), p + Vector2(gap * 0.26, gap * 0.29), 15)
		if main.fresh.has(k) and id == "item_": draw_circle(p + Vector2(-gap * 0.3, -gap * 0.3), 6, Color(0.1, 0.1, 0.2)); draw_circle(p + Vector2(-gap * 0.3, -gap * 0.3), 4.5, Color(1, 0.85, 0.3))
	if deep > rows: # how far down you are
		var h := rows * gap
		var x := at.x + cols * gap + 6
		draw_rect(Rect2(x, at.y, 6, h), Color(0.04, 0.06, 0.15, 0.7)); draw_rect(Rect2(x, at.y + h * roll[side] / deep, 6, h * rows / deep), Color(0.55, 0.7, 1))
func satchel(W: float, H: float) -> void:
	var r := Rect2(W / 2 - 560, 62, 1120, 546)
	var o := r.position
	hover_item = ""
	draw_style_box(panel, r); text("Satchel", o + Vector2(148, 37), 24, Color(1, 0.94, 0.7))
	for i in 7: # what kind of thing
		glass("sort_%d" % i, o + Vector2(44, 96 + i * 46), 19, "teal" if shelf_ == i else "dark", ["s_bag", "i_mushroom", "i_stew", "i_chair", "i_redpaint", "i_firejar", "i_feather"][i], Kit.SORT_NAMES[i], shelf_ == i)
	var b := Rect2(o + Vector2(232, 20), Vector2(210, 34))
	search(b)
	cap("order", Rect2(o + Vector2(456, 20), Vector2(166, 34)), ["Newest first", "By name", "Most first"][order], 15)
	var ks := listed()
	grid(ks, main.bag, "item_", o + Vector2(80, 70), 9, 5, 60, 0)
	if ks.is_empty(): text("Nothing yet" if main.bag.is_empty() else "Nothing like that in here", o + Vector2(350, 210), 17, Color(0.7, 0.78, 0.95))
	# what you are pointing at
	var d := Rect2(o + Vector2(80, 380), Vector2(542, 142))
	draw_rect(d, Color(0.04, 0.06, 0.15, 0.7)); draw_rect(d, Color(0.45, 0.55, 0.8, 0.5), false, 1.5)
	if shown != "" and main.bag.has(shown): about_item(shown, d)
	else: text("Point at something to see what it is for", d.get_center(), 16, Color(0.7, 0.78, 0.95))
	draw_line(o + Vector2(652, 28), o + Vector2(652, 518), Color(0.5, 0.6, 0.8, 0.5), 2)
	text("Spells", o + Vector2(882, 30), 24, Color(1, 0.94, 0.7)); text("%d of %d" % [main.magic.known.size(), Kit.SPELLS.size()], o + Vector2(1060, 32), 14, Color(0.75, 0.84, 1))
	var about := "Drag a spell onto a slot, or point at it and press 1 to 9. Hold F outside for all of them"
	var rows := [] # a heading, or six spells
	for g in Kit.GROUPS:
		rows.append([g[0], g[2].filter(func(k): return main.magic.known.has(k)).size(), g[2].size()])
		for k in range(0, g[2].size(), 6): rows.append(g[2].slice(k, k + 6))
	roll[1] = clampi(roll[1], 0, rows.size() - 6)
	var ry := 54.0
	for k in range(roll[1], rows.size()):
		var row: Array = rows[k]
		var head: bool = row.size() == 3 and row[1] is int
		if ry + (24 if head else 66) > 400: break
		if head: text(row[0], o + Vector2(682, ry + 13), 15, Color(1, 0.9, 0.6), false); text("%d of %d" % [row[1], row[2]], o + Vector2(1030, ry + 13), 13, Color(0.7, 0.78, 0.95), false); ry += 24; continue
		for q in row.size():
			var id: String = row[q]
			var p := o + Vector2(712 + q * 66, ry + 27)
			if main.magic.known.has(id):
				var s: Array = Kit.SPELLS[id]
				if glass("spell_" + id, p, 25, s[1], "s_" + id): about = s[0] + ". " + s[3]; hover_spell = id
				for z in main.magic.rank(id): draw_circle(p + Vector2(-10 + z * 5, 31), 2.2, Color(1, 0.85, 0.4))
			else:
				if glass("", p, 25, "dark", "s_unknown", "", false, true): about = Kit.SPELLS[id][4]
				var part: float = float(main.magic.deeds.get(id, 0)) / Kit.SPELLS[id][5]
				if part > 0: draw_arc(p, 27, -PI / 2, -PI / 2 + TAU * minf(part, 1), 24, Color(1, 0.86, 0.45, 0.8), 2.5)
		ry += 66
	draw_rect(Rect2(o + Vector2(1102, 56), Vector2(6, 344)), Color(0.04, 0.06, 0.15, 0.7)); draw_rect(Rect2(o + Vector2(1102, 56 + 264.0 * roll[1] / maxi(rows.size() - 6, 1)), Vector2(6, 80)), Color(0.55, 0.7, 1))
	var m := ""
	for q in main.magic.mixes: m += ("   " if m else "Mixed: ") + q
	if m:
		var ml: Array = wrap_text(m, 420, 13)
		for z in mini(ml.size(), 1): text(ml[z] + ("..." if ml.size() > 1 else ""), o + Vector2(882, 418), 13, Color(1, 0.9, 0.6))
	var e := Rect2(o + Vector2(672, 436), Vector2(424, 86))
	draw_rect(e, Color(0.04, 0.06, 0.15, 0.7)); draw_rect(e, Color(0.45, 0.55, 0.8, 0.5), false, 1.5)
	var y := e.get_center().y
	var parts: Array = wrap_text(about, 400, 15)
	for i in parts.size(): text(parts[i], Vector2(e.get_center().x, y + (i - (parts.size() - 1) / 2.0) * 22), 15)
	glass("close", r.position + Vector2(1112, 10), 19, "red", "s_remove")
func wrap_text(t: String, wide: float, px: int) -> Array:
	var out := [""]
	for w in t.split(" "):
		var next: String = (out[-1] + " " + w).strip_edges()
		if font.get_string_size(next, 0, -1, px).x > wide and out[-1] != "": out.append(w)
		else: out[-1] = next
	return out
func about_item(k: String, d: Rect2) -> void:
	var use: String = Kit.ITEMS[k][1]
	draw_texture_rect(Kit.tex("i_" + k), Rect2(d.position + Vector2(14, 22), Vector2(92, 92)), false)
	var x := d.position.x + 122
	var y := d.position.y + 22
	text(Kit.ITEMS[k][0], Vector2(x, y), 20, Color(1, 0.94, 0.7), false); text("x%d" % main.count(k), Vector2(d.end.x - 56, y), 18, Color.WHITE, false)
	var say_: String = {"eat": "Click to hold it, then eat", "place": "Click to hold it, then set it down", "paint": "Click to hold it, then paint what you built", "throw": "Click to hold it, then throw it", "part": "Click to put it on your staff"}.get(use, "For the cauldron, or for building" if k in main.build.mats else "For the cauldron")
	if use == "eat": say_ += ". " + ("Heals %d" % Kit.FOOD[k][0])
	if use in ["eat", "place", "paint", "throw"]: say_ += ". 1 to 9 puts it on your bar"
	text(say_, Vector2(x, y + 27), 14, Color(0.85, 0.92, 1), false)
	var from := ""
	var into := []
	for i in main.found:
		var q: Array = Kit.RECIPES[i]
		if q[2] == k and from == "": from = "Made from %s and %s" % [Kit.ITEMS[q[0]][0].to_lower(), Kit.ITEMS[q[1]][0].to_lower()]
		if (q[0] == k or q[1] == k) and not q[2] in into: into.append(q[2])
	text(from if from != "" else ("Found out in the world" if Kit.sorted_as(k, "raw") or use == "part" else ""), Vector2(x, y + 51), 14, Color(0.75, 0.84, 0.98), false)
	if into.is_empty(): text("You have not brewed anything with it yet", Vector2(x, y + 84), 14, Color(0.62, 0.7, 0.88), false)
	else:
		text("Makes", Vector2(x, y + 84), 14, Color(0.75, 0.84, 0.98), false)
		for i in mini(into.size(), 9): draw_texture_rect(Kit.tex("i_" + into[i]), Rect2(x + 52 + i * 38, y + 66, 34, 34), false)
func trunk(W: float, H: float) -> void: # yours on the left, the trunk or the jars on the right
	var a := Rect2(W / 2 - 548, 84, 530, 470)
	var b := Rect2(W / 2 + 18, 84, 530, 470)
	hover_item = ""
	draw_style_box(panel, a); draw_style_box(panel, b); text("Your satchel", a.position + Vector2(265, 34), 22, Color(1, 0.94, 0.7)); text(main.store.name, b.position + Vector2(265, 34), 22, Color(1, 0.94, 0.7))
	var ks: Array = main.bag.keys()
	ks.reverse()
	grid(ks, main.bag, "put_", a.position + Vector2(30, 60), 8, 6, 58, 0, func(k): return not main.fits_store(k))
	var in_: Dictionary = main.store.box
	if main.store.shelf:
		for i in 8:
			var p := b.position + Vector2(80 + (i % 4) * 123, 150 + (i / 4) * 160)
			draw_rect(Rect2(p + Vector2(-34, -58), Vector2(68, 14)), Color(0.55, 0.38, 0.24)); draw_rect(Rect2(p + Vector2(-42, -44), Vector2(84, 98)), Color(0.7, 0.88, 0.95, 0.22)); draw_rect(Rect2(p + Vector2(-42, -44), Vector2(84, 98)), Color(0.82, 0.94, 1, 0.8), false, 2.5); draw_line(p + Vector2(-33, -34), p + Vector2(-33, 40), Color(1, 1, 1, 0.55), 4)
			draw_rect(Rect2(p + Vector2(-60, 56), Vector2(120, 9)), Color(0.5, 0.34, 0.22))
			if i >= in_.size(): continue
			var k: String = in_.keys()[i]
			for j in mini(in_[k], 3): draw_texture_rect(Kit.tex("i_" + k), Rect2(p + [Vector2(-34, 2), Vector2(-6, 6), Vector2(-20, -26)][j], Vector2(42, 42)), false)
			var hot := Rect2(p + Vector2(-42, -58), Vector2(84, 112))
			hots.append(["take_" + k, hot, 0]); text(str(in_[k]), p + Vector2(28, 40), 17)
			if hot.has_point(get_local_mouse_position()): hover_item = k; text(Kit.ITEMS[k][0], p + Vector2(0, 80), 14)
	else:
		grid(in_.keys(), in_, "take_", b.position + Vector2(30, 60), 8, 6, 58, 1)
		if in_.is_empty(): text("Empty", b.position + Vector2(265, 220), 18, Color(0.7, 0.78, 0.95))
	cap("match", Rect2(a.position + Vector2(145, 418), Vector2(240, 38)), "Put away what matches", 16); cap("empty", Rect2(b.position + Vector2(145, 418), Vector2(240, 38)), "Take everything", 16, not in_.is_empty())
	cap("", Rect2(W / 2 - 330, 566, 660, 34), wrong if wrong != "" else ((Kit.ITEMS[hover_item][0] + ". ") if hover_item != "" else "") + "Left click: move all. Right click: move one", 16)
	glass("close", b.position + Vector2(522, 10), 19, "red", "s_remove")
func wheel(m: Vector2, by: int) -> void: roll[1 if main.mode in ["store", "cauldron", "panel"] and m.x > size.x / 2 else 0] += by

func cauldron(W: float, H: float) -> void: # your things on the left, what you know on the right, and nothing over the pot
	var busy: bool = main.brew > 0
	hover_item = ""
	var rows := int((H - 292) / 58)
	var r := Rect2(12, 62, 322, 106 + rows * 58)
	draw_style_box(panel, r)
	for i in 5: glass("sort_%d" % i, r.position + Vector2(38 + i * 34, 28), 15, "teal" if shelf_ == i else "dark", ["s_bag", "i_mushroom", "i_stew", "i_chair", "i_redpaint"][i], Kit.SORT_NAMES[i], shelf_ == i)
	if shelf_ > 4: shelf_ = 0
	search(Rect2(r.position + Vector2(206, 13), Vector2(100, 30)))
	shelf_list = main.bag.keys().filter(func(k): return Kit.ITEMS[k][1] != "part" and Kit.sorted_as(k, Kit.SORTS[shelf_]) and boxed(k))
	shelf_list.reverse()
	var one: String = main.pot[0] if main.pot.size() == 1 else ""
	grid(shelf_list, main.bag, "toss_", r.position + Vector2(14, 52), 5, rows, 58, 0, func(k): return busy or one != "" and main.tried.has(main.pair(one, k)))
	if shelf_list.is_empty(): text("Nothing here", r.position + Vector2(160, 180), 16, Color(0.7, 0.78, 0.95))
	var under := Rect2(r.position + Vector2(12, 60 + rows * 58), Vector2(298, 34))
	if hover_item != "": text(Kit.ITEMS[hover_item][0] + (". You tried that" if one != "" and main.tried.has(main.pair(one, hover_item)) else ""), under.get_center(), 15)
	else: text("Click two things to throw them in", under.get_center(), 14, Color(0.7, 0.78, 0.95))
	# what you already know how to make from what you carry
	var ways := []
	for i in main.found:
		var q: Array = Kit.RECIPES[i]
		if Craft.home_of(q[2]) != "": continue
		if one != "":
			if one == q[0] and main.count(q[1]) > 0 or one == q[1] and main.count(q[0]) > 0: ways.append(i)
		elif main.count(q[0]) >= (2 if q[0] == q[1] else 1) and main.count(q[1]) > 0: ways.append(i)
	ways.reverse()
	var deep := int((H - 262) / 46)
	var b := Rect2(W - 262, 62, 250, 58 + mini(maxi(ways.size(), 1), deep) * 46)
	draw_style_box(panel, b); text("You could make" if one == "" else "You know it makes", b.position + Vector2(125, 27), 17, Color(1, 0.94, 0.7))
	roll[1] = clampi(roll[1], 0, maxi(ways.size() - deep, 0))
	if ways.is_empty(): text("Nothing you know of yet" if one == "" else "Nothing yet. Try something", b.position + Vector2(125, 68), 14, Color(0.7, 0.78, 0.95))
	for j in mini(ways.size(), deep):
		var i: int = ways[j + roll[1]]
		var q: Array = Kit.RECIPES[i]
		var c := Rect2(b.position + Vector2(12, 48 + j * 46), Vector2(222, 42))
		var hot := c.has_point(get_local_mouse_position())
		draw_rect(c, Color(0.3, 0.42, 0.75, 0.6) if hot else Color(0.05, 0.08, 0.18, 0.6)); hots.append(["make_%d" % i, c, 0])
		for z in 3:
			var x: float = c.position.x + [24.0, 78.0, 146.0][z]
			draw_texture_rect(Kit.tex("i_" + q[z]), Rect2(x - 16, c.position.y + 5, 32, 32), false, Color.WHITE if not busy else Color(0.6, 0.6, 0.7))
		text("+", c.position + Vector2(51, 20), 16); text("=", c.position + Vector2(110, 20), 16)
		if q[3] > 1: text("x%d" % q[3], c.position + Vector2(174, 22), 14)
		if hot: hover_say = Kit.ITEMS[q[2]][0]
	if ways.size() > deep: draw_rect(Rect2(b.end.x - 14, b.position.y + 48 + (deep * 46 - 20) * roll[1] / float(ways.size() - deep), 5, 20), Color(0.55, 0.7, 1))
	# the two in the pot, or what came out
	var mid := (r.end.x + b.position.x) / 2
	var got: Dictionary = main.brewer.card if is_instance_valid(main.brewer) else {}
	if got and got.first:
		var s := smoothstep(0.0, 0.35, 3.4 - main.brewer.show_t)
		var name_: String = Kit.ITEMS[got.k][0] + (" x%d" % got.n if got.n > 1 else "")
		text("Something new", Vector2(mid, 74 + (1 - s) * 20), 19, Color(1, 0.86, 0.45, s)); text(name_, Vector2(mid, 107), int(lerpf(16, 34, s)), Color(1, 1, 1, s)); text("Written in your field notes", Vector2(mid, 136), 14, Color(0.85, 0.92, 1, s))
	else:
		var say_: String = main.brew_note if not busy else ""
		if say_ != "":
			var w := font.get_string_size(say_, 0, -1, 19).x + 56
			cap("", Rect2(mid - w / 2, 84, w, 38), say_, 19)
	for i in main.pot.size():
		var hop: float = sin(Time.get_ticks_msec() * 0.03 + i * 2) * 3.0 * (main.brewer.done if is_instance_valid(main.brewer) else 0.0)
		glass("", Vector2(mid + (i * 2 - 1) * 34 * (1.0 if main.pot.size() == 2 else 0.0), 156 + hop), 26, "teal", "i_" + main.pot[i])
	if not main.last_pair.is_empty() and not busy and main.pot.is_empty(): cap("again", Rect2(mid - 105, H - 152, 210, 34), "Space: the same again", 16, true)
	glass("close", Vector2(b.position.x - 28, 84), 21, "green", "s_check", "Done (E)")
func search(b: Rect2) -> void:
	draw_rect(b, Color(0.04, 0.06, 0.14)); draw_rect(b, Color(1, 0.92, 0.55) if typing else Color(0.45, 0.55, 0.8, 0.6), false, 1.5); hots.append(["hunt", b, 0])
	text(hunt + ("|" if typing and Time.get_ticks_msec() % 900 < 500 else "") if hunt != "" or typing else "Search", b.position + Vector2(12, b.size.y / 2 - 1), 16, Color.WHITE if hunt != "" or typing else Color(0.6, 0.68, 0.85), false)

func note_tools(W: float, H: float) -> void:
	var b: Rect2 = main.notes.book()
	var x := b.end.x + 34
	if x > W - 26: x = W - 30
	var y := b.position.y + 60
	for t in [["pen", "s_pen", "Draw"], ["text", "s_text", "Type: click the page"], ["eraser", "s_eraser", "Erase"]]:
		glass("tool_" + t[0], Vector2(x, y), 25, "blue", t[1], t[2], main.notes.tool == t[0]); y += 60
	y += 12
	for i in 4:
		glass("ink_%d" % i, Vector2(x, y), 15, ["dark", "red", "blue", "green"][i], "", "", main.notes.ink == i); y += 38
	glass("close", Vector2(x, b.position.y + 8), 20, "green", "s_check", "Close (N)"); glass("prev", Vector2(b.position.x - 34, b.get_center().y), 25, "teal", "s_left"); glass("next", Vector2(x, b.end.y - 60), 25, "teal", "s_right")
	if hover_say != "":
		var w := font.get_string_size(hover_say, 0, -1, 15).x + 36
		var m := get_local_mouse_position()
		cap("", Rect2(clampf(m.x - w - 30, 4, W - w - 4), m.y - 15, w, 30), hover_say, 15)

func title(W: float, H: float) -> void:
	draw_rect(Rect2(0, H - 15, W, 15), Color(0.11, 0.15, 0.28, 0.96)); draw_line(Vector2(0, H - 15), Vector2(W, H - 15), Color(0.62, 0.7, 0.86), 2.0)
	draw_texture_rect(Kit.ui("dock"), Rect2(W / 2 - 390, H - 100, 780, 100), false)
	var t := "Wizworld"
	var px := 104
	var x := W / 2 - font.get_string_size(t, 0, -1, px).x / 2
	for i in t.length():
		var y := H * 0.33 + sin(Time.get_ticks_msec() * 0.0014 + i * 0.7) * 5
		draw_string_outline(font, Vector2(x, y), t[i], HORIZONTAL_ALIGNMENT_LEFT, -1, px, 26, Color(0.08, 0.12, 0.26)); draw_string_outline(font, Vector2(x, y), t[i], HORIZONTAL_ALIGNMENT_LEFT, -1, px, 12, Color(0.45, 0.62, 0.9)); draw_string(font, Vector2(x, y), t[i], HORIZONTAL_ALIGNMENT_LEFT, -1, px, Color(0.97, 0.99, 1))
		x += font.get_string_size(t[i], 0, -1, px).x
	var y := H * 0.52
	if page == "worlds": worlds(W, H); return
	if main.has_save():
		cap("continue", Rect2(W / 2 - 130, y, 260, 46), "Continue", 22, true); y += 56
		cap("worlds", Rect2(W / 2 - 130, y, 260, 46), "Your worlds", 22); y += 56
	cap("new", Rect2(W / 2 - 130, y, 260, 46), "New world", 22, not main.has_save()); y += 56
	cap("quit", Rect2(W / 2 - 130, y, 260, 46), "Quit", 22)
func worlds(W: float, H: float) -> void:
	var n: int = main.shelf.size()
	var r := Rect2(W / 2 - 350, H * 0.40, 700, 74 + 54 * maxi(ceili(n / 2.0), 1) + 58)
	r.position.y = minf(r.position.y, H - 30 - r.size.y)
	draw_style_box(panel, r); text("Your worlds", r.position + Vector2(350, 30), 22, Color(1, 0.94, 0.7))
	for i in n:
		var w: Dictionary = main.shelf[i]
		var b := Rect2(r.position + Vector2(22 + (i % 2) * 332, 56 + (i / 2) * 54), Vector2(324, 48))
		var over_ := b.has_point(get_local_mouse_position())
		draw_rect(b, Color(0.3, 0.42, 0.75, 0.6) if over_ else Color(0.05, 0.08, 0.18, 0.7)); draw_rect(b, Color(1, 0.92, 0.55) if over_ else Color(0.45, 0.55, 0.8, 0.6), false, 1.5)
		if not w.bad: hots.append(["w_open_%d" % i, b, 0])
		glass("", b.position + Vector2(25, 24), 18, "dark", "s_c_hat")
		if not w.bad: draw_circle(b.position + Vector2(39, 37), 5, w.hat)
		text(w.name, b.position + Vector2(52, 15), 17, Color.WHITE, false); text(w.about if pick_item != w.file else "Click the red button again to throw it away", b.position + Vector2(52, 35), 12, Color(0.8, 0.88, 1) if pick_item != w.file else Color(1, 0.7, 0.6), false)
		glass("w_bin_%d" % i, b.position + Vector2(302, 15), 12, "red", "s_remove", "", pick_item == w.file)
	cap("w_back", Rect2(r.position.x + 22, r.end.y - 52, 160, 38), "Back", 18)
	if main.free_slot() >= 0: cap("new", Rect2(r.end.x - 202, r.end.y - 52, 180, 38), "New world", 18, true)
	else: text("All eight are in use", Vector2(r.end.x - 110, r.end.y - 33), 15, Color(1, 0.8, 0.6))
func menu(W: float, H: float) -> void:
	var r := Rect2(W / 2 - 190, H / 2 - 220, 380, 384)
	draw_style_box(panel, r); text("Paused", r.position + Vector2(190, 32), 24)
	for i in 2:
		var y := r.position.y + 90 + i * 56
		var v: float = Kit.volume if i == 0 else main.sense / 2.0
		text(["Volume", "Look speed"][i], Vector2(r.position.x + 26, y), 17, Color.WHITE, false); glass("less%d" % i, Vector2(r.position.x + 166, y), 16, "blue", "s_left"); glass("more%d" % i, Vector2(r.position.x + 346, y), 16, "blue", "s_right")
		draw_rect(Rect2(r.position.x + 192, y - 6, 128, 12), Color(0.04, 0.06, 0.14)); draw_rect(Rect2(r.position.x + 194, y - 4, 124 * v, 8), Color(0.4, 0.75, 1))
	cap("resume", Rect2(r.position + Vector2(60, 196), Vector2(260, 44)), "Back to it", 20, true); cap("to_title", Rect2(r.position + Vector2(60, 252), Vector2(260, 44)), "Save and change world", 18); cap("leave", Rect2(r.position + Vector2(60, 308), Vector2(260, 44)), "Save and quit", 20)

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
	var id := find(m)
	if id.begins_with("slot") and main.mode == "panel": main.slots[int(id.right(1))] = ""; Kit.sfx("click")
	elif id.begins_with("put_"): main.stow(id.trim_prefix("put_"), 1, true)
	elif id.begins_with("take_"): main.stow(id.trim_prefix("take_"), 1, false)
func release(m: Vector2) -> void:
	if main.mode in Hobby.MODES: main.hobby.release(m); return
	if drag == "": return
	var id := find(m)
	if drag.begins_with("i:"): hover_spell = ""; hover_item = drag.substr(2)
	else: hover_spell = drag
	drag = ""
	if id.begins_with("slot"): assign(int(id.right(1)))
func press_id(id: String) -> void: # tests
	for h in hots:
		if h[0] == id: press(h[1] if h[1] is Vector2 else h[1].get_center()); return
	if id == "empty":
		for k in main.store.box.keys(): main.stow(k, 1 << 30, false)
func press(m: Vector2) -> bool:
	var id := find(m)
	typing = id == "hunt"
	if main.mode in Hobby.MODES: return main.hobby.press(id, m)
	if id == "":
		pick_item = ""; return false
	if id.begins_with("spell_"): drag = id.trim_prefix("spell_"); return true
	if id.begins_with("slot"):
		var i := int(id.right(1))
		if main.mode == "panel" and not main.building and main.slots[i] != "": drag = main.slots[i]
		return true
	Kit.sfx("click")
	if id.begins_with("w_open_"): page = ""; main.enter_world(main.shelf[int(id.trim_prefix("w_open_"))].file); return true
	if id.begins_with("w_bin_"):
		var f: String = main.shelf[int(id.trim_prefix("w_bin_"))].file
		if pick_item == f: pick_item = ""; main.bin_world(f)
		else: pick_item = f
		return true
	if id.begins_with("z_"): main.salon.click(id, m); return true
	if id.begins_with("item_"):
		var k := id.trim_prefix("item_")
		if Kit.ITEMS[k][1] == "part": main.play(); main.open_wizard(false, "parts"); main.salon.adding = k
		elif Kit.ITEMS[k][1] != "": main.building = false; main.sel = -1; main.hand = k; main.play()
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
	match id:
		"order": order = (order + 1) % 3
		"match":
			for k in main.store.box.keys(): main.stow(k, 1 << 30, true)
		"empty":
			for k in main.store.box.keys(): main.stow(k, 1 << 30, false)
		"close", "resume":
			if main.mode == "cauldron": main.leave_pot()
			else:
				main.notes.drop_caret(); main.keep_options(); main.play()
		"again": main.again()
		"named": main.done_naming()
		"prev": main.notes.flip(-1)
		"next": main.notes.flip(1)
		"b_build": main.play(); main.set_build(not main.building)
		"b_bag": main.open("panel")
		"b_notes": main.open("notes")
		"b_menu": main.open("menu")
		"b_wizard": main.play(); main.open_wizard()
		"less0": Kit.volume = maxf(Kit.volume - 0.1, 0)
		"more0": Kit.volume = minf(Kit.volume + 0.1, 1)
		"less1": main.sense = maxf(main.sense - 0.1, 0.2)
		"more1": main.sense = minf(main.sense + 0.1, 2.0)
		"leave": main.keep_options(); main.save(); get_tree().quit()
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
