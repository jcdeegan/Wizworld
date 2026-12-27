class_name Together extends RefCounted
# The screens for playing with friends, and what you see of them while you play. Every word is SUGGESTED.
var net: Net
var lent := {}
func box(h: Hud, r: Rect2, live: bool) -> void:
	h.box_(r, Color(0.01, 0.02, 0.09, 0.75), Color(1, 0.92, 0.55) if live else Color(0.5, 0.6, 0.9, 0.5), 14, 2)
func caret() -> String: return "|" if Time.get_ticks_msec() % 900 < 500 else " "
func friends(h: Hud, W: float, H: float) -> void:
	h.veil(Color(0.02, 0.02, 0.1, 0.6))
	h.text("Play together", Vector2(W / 2, 62), 44, Pages.TITLE)
	if net.state in ["calling", "loading"]:
		var r := Rect2(W / 2 - 270, H / 2 - 100, 540, 200)
		h.pane(r, 1, 34); h.rays(r.position + Vector2(270, 66), 46, Color(1, 0.88, 0.5, 0.2)); h.glass("", r.position + Vector2(270, 66), 36, "violet", "s_teleport" if ResourceLoader.exists("res://textures/s_teleport.png") else "s_home")
		h.text(net.note + ".".repeat(1 + Time.get_ticks_msec() / 400 % 3), r.position + Vector2(270, 126), 21); h.btn("n_hang", Rect2(r.position + Vector2(190, 146), Vector2(160, 40)), "Stop", 17, "p_dark"); return
	if net.on: inside(h, W, H); return
	var a := Rect2(W / 2 - 540, 110, 520, H - 220)
	var b := Rect2(W / 2 + 20, 110, 520, H - 220)
	h.pane(a, 0, 34); h.pane(b, 1, 34)
	h.glass("", a.position + Vector2(260, 78), 44, "green", "s_door"); h.text("Let friends in", a.position + Vector2(260, 152), 30, Pages.TITLE)
	h.text("They come into the world you are in.", a.position + Vector2(260, 188), 17, Pages.SOFT); h.text("You get a code to give them. Up to three can come.", a.position + Vector2(260, 212), 17, Pages.SOFT)
	h.text("It stays your world, and saves on your computer.", a.position + Vector2(260, 236), 17, Pages.SOFT)
	if net.main.mode != "title" or net.main.has_save(): h.btn("n_host", Rect2(a.position + Vector2(90, a.size.y - 104), Vector2(340, 66)), "Open my world", 25, "p_green")
	else: h.text("Make a world first", a.position + Vector2(260, a.size.y - 74), 20, Pages.BAD)
	h.glass("", b.position + Vector2(260, 78), 44, "blue", "s_stepin"); h.text("Visit a friend", b.position + Vector2(260, 152), 30, Pages.TITLE)
	var c := Rect2(b.position + Vector2(90, 180), Vector2(340, 58))
	box(h, c, true)
	var t := net.typed.left(5) + ("-" + net.typed.substr(5) if net.typed.length() > 5 else "")
	if t == "": h.text("Type their code", c.get_center(), 19, Color(0.6, 0.68, 0.9, 0.75))
	h.text(t + caret(), c.get_center(), 28)
	h.btn("n_paste", Rect2(b.position + Vector2(90, 250), Vector2(120, 46)), "Paste", 18); h.btn("n_join", Rect2(b.position + Vector2(220, 250), Vector2(210, 46)), "Go there", 20, "p_green" if net.typed.length() == 10 else "p_dark")
	var y := b.position.y + 330
	h.text("Open in this house" if net.lan else "Worlds open in this house show up here", Vector2(b.position.x + 260, y), 16, Pages.SOFT if net.lan else Color(0.6, 0.68, 0.9, 0.8)); y += 18
	var i := 0
	for k in net.lan:
		if i > 1: break
		h.btn("n_lan_%d" % i, Rect2(b.position.x + 90, y + i * 48, 340, 42), "%s's world" % net.lan[k][0], 18, "capsule_hot"); i += 1
	if net.note != "":
		var w := h.wide(net.note, 18) + 60
		h.pill(Rect2(W / 2 - w / 2, H - 100, w, 38), "p_dark"); h.text(net.note, Vector2(W / 2, H - 81), 18, Color(1, 0.86, 0.6))
	h.btn("n_back", Rect2(W / 2 - 90, H - 52, 180, 42), "Back", 18, "p_dark")
func inside(h: Hud, W: float, H: float) -> void:
	var a := Rect2(W / 2 - 430, 110, 860, 158)
	var b := Rect2(W / 2 - 430, 280, 860, H - 390)
	h.pane(a, 1, 34); h.pane(b, 0, 34)
	if net.host:
		h.text("Your code", a.position + Vector2(40, 34), 19, Pages.SOFT, false)
		var x := a.position.x + 36
		for ch in net.code: # one tile for every letter, easy to read out
			if ch == "-": x += 18; continue
			h.box_(Rect2(x, a.position.y + 54, 50, 60), Color(0.02, 0.03, 0.12, 0.75), Color(1, 0.92, 0.55), 12, 2); h.text(ch, Vector2(x + 25, a.position.y + 84), 33, Pages.TITLE); x += 55
		h.btn("n_copy", Rect2(a.end.x - 206, a.position.y + 60, 176, 48), "Copy", 20, "p_green")
		var c := {"open": Pages.GOOD, "asking": Color(1, 0.9, 0.55), "shut": Color(1, 0.8, 0.6)}.get(net.router, Pages.SOFT) as Color
		h.text(net.note + (". Asking your router about friends elsewhere" + ".".repeat(Time.get_ticks_msec() / 400 % 4) if net.router == "asking" else ""), a.position + Vector2(40, 136), 16, c, false)
	else:
		h.text("You are visiting %s" % net.called(1), a.position + Vector2(430, 60), 28, Pages.TITLE); h.text("What you carry and know here is kept for next time", a.position + Vector2(430, 100), 17, Pages.SOFT)
	var all := [[net.main.look, "You", net.main.hp, net.fight, "me"]]
	for f in net.friends.values(): all.append([f.look, f.called, f.hp, f.fight, str(f.id)])
	var cw := 200.0
	var x := W / 2 - all.size() * cw / 2
	for q in all:
		var r := Rect2(x + 8, b.position.y + 20, cw - 16, b.size.y - 40); x += cw
		h.box_(r, Color(0.02, 0.03, 0.12, 0.5), Color(1, 0.5, 0.4) if q[3] else Color(0.55, 0.66, 0.95, 0.6), 20, 2)
		var room := minf(r.size.y - 84, 170)
		var t: Texture2D = h.show_.face("net" + q[4], q[0])
		if t: h.draw_texture_rect(t, Rect2(r.get_center().x - room / 2, r.position.y + 6, room, room), false)
		h.text(q[1], Vector2(r.get_center().x, r.end.y - 62), 18, Pages.TITLE); h.meter(Rect2(r.position.x + 22, r.end.y - 46, r.size.x - 44, 12), q[2] / 100.0, Pages.GLOW.red)
		h.text("Ready to duel" if q[3] else "At peace", Vector2(r.get_center().x, r.end.y - 18), 14, Pages.BAD if q[3] else Pages.SOFT)
	if all.size() == 1: h.text("Nobody else yet. Give a friend the code", Vector2(W / 2 + 270, b.get_center().y), 16, Pages.SOFT)
	h.btn("n_fight", Rect2(W / 2 - 430, H - 98, 270, 48), "Stop dueling" if net.fight else "Ready to duel", 19, "capsule_hot" if net.fight else "capsule")
	h.btn("n_back", Rect2(W / 2 - 150, H - 98, 300, 48), "Back to it", 21, "p_green")
	h.btn("n_shut", Rect2(W / 2 + 160, H - 98, 270, 48), "Send everyone home" if net.host else "Go home", 19, "p_dark")
	h.hints_mid("T: Talk. H: Wave. E: Give or help up. J: Duel", Vector2(W / 2, H - 26), 14)
func talking(h: Hud, W: float, H: float) -> void:
	var r := Rect2(24, H - 176, 560, 46)
	h.pane(r.grow(8), 1, 20); box(h, r, true)
	h.text(net.talk + caret() if net.talk != "" else "Say something, then Enter", r.position + Vector2(16, 23), 18, Color.WHITE if net.talk != "" else Color(0.6, 0.68, 0.9, 0.8), false)
func over(h: Hud, W: float, H: float) -> void: # names over heads, and which way to look
	if not net.on: return
	var m: Node = net.main
	var y := H - 200.0
	if m.mode in ["play", "talk", "dead"]:
		for i in range(net.lines.size() - 1, -1, -1):
			var l: Array = net.lines[i]
			var a := clampf(l[2], 0, 1)
			var s := "%s: %s" % [l[0], l[1]]
			h.pill(Rect2(20, y - 15, minf(h.wide(s, 16) + 32, 640), 30), "p_dark", Color(1, 1, 1, a * 0.85)); h.text(s, Vector2(36, y), 16, Color(1, 1, 1, a), false); y -= 34
	if net.rest: h.text("Waiting for %s to lie down too" % " and ".join(net.friends.values().filter(func(f): return not f.rest).map(func(f): return f.called)), Vector2(W / 2, H * 0.3), 20, Color(0.8, 0.86, 1))
	if net.fumble > 0: h.text("No spells: %d" % ceili(net.fumble), Vector2(W / 2, H * 0.62), 19, Color(1, 0.72, 0.45))
	if net.root > 0: h.text("Held fast", Vector2(W / 2, H * 0.66), 19, Color(0.7, 1, 0.7))
	if m.mode != "play" or m.photo.up: return
	var cam: Camera3D = m.view.get_camera_3d()
	if not cam: return
	for f in net.friends.values():
		if f.shade: continue
		var at: Vector3 = f.head_at() + Vector3(0, 0.75, 0) if f.alive else f.mid() + Vector3(0, 0.6, 0)
		var far: float = at.distance_to(cam.global_position)
		var p := cam.unproject_position(at) * h.size / Vector2(m.view.size)
		var foe: bool = net.dueling(f)
		var c := Color(1.0, 0.55, 0.45) if foe else Color(0.75, 0.95, 1.0)
		if cam.is_position_behind(at) or p.x < 30 or p.x > W - 30 or p.y < 20 or p.y > H - 130: # out of sight: an arrow at the edge
			var to: Vector3 = cam.global_transform.affine_inverse() * at
			var d := Vector2(to.x, -to.y if to.z < 0 else absf(to.y) + 1.0).normalized()
			var e := Vector2(W / 2, H / 2 - 30) + Vector2(d.x * (W / 2 - 60), d.y * (H / 2 - 160))
			var n := d.orthogonal()
			h.draw_colored_polygon(PackedVector2Array([e + d * 16, e - d * 6 + n * 10, e - d * 6 - n * 10]), c)
			var q := e - d * 34
			q.x = clampf(q.x, 70, W - 70); h.text(f.called, q, 13, c); h.text("%d m" % far, q + Vector2(0, 15), 11, Color(c, 0.8)); continue
		if far > 25 and not foe and f.alive: h.text("%s, %d m" % [f.called, far], p, 14, Color(c, 0.85)); continue
		var px := int(clampf(24 - far * 0.5, 14, 20))
		h.text(f.called if f.alive else f.called + " has fallen", p, px, c)
		if f.hp < 99 or foe: h.meter(Rect2(p.x - 42, p.y + 12, 84, 9), f.hp / 100.0, Pages.GLOW.red)
		if f.says_t > 0:
			var w := minf(h.wide(f.says, 17) + 36, 700)
			h.pill(Rect2(p.x - w / 2, p.y - 54, w, 34), "capsule", Color(1, 1, 1, clampf(f.says_t, 0, 1))); h.text(f.says, p - Vector2(0, 37), 17, Color(1, 1, 1, clampf(f.says_t, 0, 1)))
func press(id: String) -> bool:
	if not id.begins_with("n_"): return false
	var m: Node = net.main
	match id:
		"n_open": m.hud.page = "friends"; net.note = net.note if net.on else ""; if not net.on: net.look_round()
		"n_back":
			net.stop_looking(); m.hud.page = ""
			if m.mode == "menu" and net.on: m.play()
		"n_host":
			net.stop_looking()
			if m.mode == "title": m.start(-1); if not m.made: m.hud.page = ""; m.open_wizard(true); net.open_door(); return true
			net.open_door(); m.mode = "menu"; m.hud.page = "friends"; Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
		"n_paste": put(DisplayServer.clipboard_get())
		"n_join": net.join(net.typed)
		"n_hang": net.hang_up(); net.note = ""
		"n_copy": DisplayServer.clipboard_set(net.code); m.say("Copied")
		"n_fight": net.toggle_fight(); if net.fight: m.hud.page = ""; m.play()
		"n_shut":
			if net.host: m.save(); net.leave(); m.hud.page = ""; m.play(); m.say("The door is shut. It is only you again")
			else: m.to_title(); Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
		_: if id.begins_with("n_lan_"): var q: Array = net.lan.values()[int(id.right(1))]; net.call_up(net.lan.keys()[int(id.right(1))], q[1], q[2])
	return true
func put(s: String) -> void:
	for ch in s.to_upper(): if ch in Net.ABC and net.typed.length() < 10: net.typed += ch
func key(e: InputEventKey) -> bool:
	var m: Node = net.main
	if m.mode == "talk":
		if e.keycode in [KEY_ENTER, KEY_KP_ENTER]: net.speak(net.talk); m.play()
		elif e.keycode == KEY_ESCAPE: m.play()
		elif e.keycode == KEY_BACKSPACE: net.talk = net.talk.left(-1)
		elif e.unicode >= 32 and net.talk.length() < 80: net.talk += char(e.unicode)
		return true
	if m.hud.page != "friends" or not m.mode in ["title", "menu"]: return false
	if e.keycode == KEY_ESCAPE: net.hang_up() if net.state == "calling" else press("n_back")
	elif net.on or net.state != "": return true
	elif e.keycode == KEY_V and (e.meta_pressed or e.ctrl_pressed): net.typed = ""; put(DisplayServer.clipboard_get())
	elif e.keycode in [KEY_ENTER, KEY_KP_ENTER]: net.join(net.typed)
	elif e.keycode == KEY_BACKSPACE: net.typed = net.typed.left(-1)
	elif e.unicode >= 32: put(char(e.unicode))
	return true
