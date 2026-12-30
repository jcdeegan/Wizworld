class_name Broom extends Node3D
# A flying broom: craft it, make it look the way you like (right click while you hold it), and ride it.
# How it looks is part of how you look, so friends see it too. Names are SUGGESTED, JC has not looked at them yet.
const PARTS := [["stick", "Handle", ["Straight", "Crooked", "Curled", "Knotty"]], ["brush", "Bristles", ["Round", "Fan", "Long", "Bushy", "Twigs"]], ["charm", "Hanging from it", ["Nothing", "Bell", "Lantern", "Feather", "Star", "Key"]], ["bow", "Ribbon", ["Band", "Bow", "Streamers", "None"]]]
const DYES := [["wood", "Wood", [Color(0.82, 0.58, 0.36), Color(1.25, 1.02, 0.74), Color(0.42, 0.28, 0.22), Color(0.90, 0.36, 0.24), Color(0.34, 0.34, 0.42), Color(0.55, 0.42, 0.78), Color(0.40, 0.62, 0.42), Color(1.15, 1.12, 1.1)]],
	["straw", "Bristle colour", [Color(0.95, 0.74, 0.36), Color(0.62, 0.42, 0.24), Color(0.30, 0.22, 0.20), Color(0.85, 0.32, 0.22), Color(0.36, 0.62, 0.30), Color(0.34, 0.50, 0.90), Color(0.66, 0.38, 0.84), Color(0.98, 0.94, 0.88)]],
	["cloth", "Ribbon colour", [Color(0.82, 0.16, 0.16), Color(0.20, 0.36, 0.82), Color(0.96, 0.72, 0.16), Color(0.22, 0.60, 0.34), Color(0.54, 0.26, 0.76), Color(0.94, 0.46, 0.68), Color(0.16, 0.16, 0.22), Color(0.96, 0.95, 0.92)]]]
const HIGH := 60.0
var main: Node
var riding := false
var landing := false
var lean := 0.0
var burst := 0.0
var cool := 0.0
var t := 0.0
var gust := 0.0
var said := 0.0

static func plain() -> Dictionary: return {"stick": 0, "brush": 0, "charm": 0, "bow": 0, "wood": 0, "straw": 0, "cloth": 0}
static func of(look: Dictionary) -> Dictionary: var l := plain(); l.merge(look.get("broom", {}), true); return l
static func dye(l: Dictionary, k: String) -> Color:
	for q in DYES: if q[0] == k: return q[2][clampi(l[k], 0, 7)]
	return Color.WHITE
static func model(g: Geo, l: Dictionary, xf := Transform3D()) -> void: # lies along z, the front towards -z
	var wood := dye(l, "wood"); var straw := dye(l, "straw"); var cloth := dye(l, "cloth"); var pts := []; var radii := []
	for i in 9:
		var s := i / 8.0; var p := Vector3(0, 0, lerpf(-1.25, 0.55, s)); var f := 1.0 - s
		match int(l.stick):
			1: p += Vector3(sin(s * 9.0) * 0.035, cos(s * 7.0) * 0.04, 0)
			2: p += Vector3(0, pow(f, 3.0) * 0.34, pow(f, 5.0) * 0.26)
			3: p += Vector3(sin(s * 23.0) * 0.012, cos(s * 19.0) * 0.014, 0)
		pts.append(xf * p); radii.append(lerpf(0.022, 0.034, s) * (1.0 + (0.45 if l.stick == 3 and i % 3 == 1 else 0.0)))
	g.tube("oldplanks", pts, radii, 6, 3, wood); g.ball("oldplanks", pts[0], Vector3.ONE * 0.028, 3, 6, 0, 1, 1, wood * 1.1)
	if l.stick == 3: for i in [2, 5]: g.tube("bark", [pts[i], pts[i] + xf.basis * Vector3(0.05 if i == 2 else -0.05, 0.07, -0.05)], [0.016, 0.004], 4, 1, wood)
	var r := RandomNumberGenerator.new(); r.seed = 5; var many: int = [22, 22, 22, 34, 14][l.brush]
	for i in many:
		var a := i * 2.399; var q := sqrt((i + 0.5) / many); var wide := 0.17; var long := 0.72; var end := 0.55
		match int(l.brush):
			1: wide = 0.30; long = 0.62; end = 1.0
			2: wide = 0.12; long = 1.05; end = 0.2
			3: wide = 0.27; long = 0.66; end = 0.8
			4: wide = 0.25; long = 0.80; end = 1.0
		var o := Vector3(cos(a), sin(a) * (0.22 if l.brush == 1 else 1.0), 0) * q; var e := long * r.randf_range(0.88, 1.06); var w := (0.026 if l.brush != 4 else 0.012)
		g.tube("hair" if l.brush != 4 else "bark", [xf * (o * 0.045 + Vector3(0, 0, 0.46)), xf * (o * wide + Vector3(0, 0, 0.46 + e * 0.45)), xf * (o * wide * lerpf(0.55, 1.15, end) + Vector3(0, -0.02, 0.46 + e))], [w, w * 1.25, w * 0.25], 4, 2, straw * r.randf_range(0.82, 1.08))
	for z in [0.50, 0.57]: g.tube("cloth" if l.bow != 3 else "bark", [xf * Vector3(0, 0, z - 0.018), xf * Vector3(0, 0, z + 0.018)], [0.07 + (z - 0.5) * 0.4, 0.075 + (z - 0.5) * 0.4], 8, 0.3, cloth if l.bow != 3 else Color(1.6, 1.3, 0.9))
	if l.bow == 1: for s in [-1.0, 1.0]:
		g.tri("cloth", xf * Vector3(0, 0.08, 0.53), xf * Vector3(s * 0.15, 0.16, 0.47), xf * Vector3(s * 0.15, 0.09, 0.58), Vector2.ZERO, Vector2(1, 0), Vector2(1, 1), xf * Vector3(0, -2, 0), cloth * 1.05); g.tri("cloth", xf * Vector3(0, 0.08, 0.53), xf * Vector3(s * 0.05, 0.07, 0.72), xf * Vector3(s * 0.12, 0.07, 0.68), Vector2.ZERO, Vector2(1, 0), Vector2(1, 1), xf * Vector3(0, -2, 0), cloth * 0.9)
	if l.bow == 2: for i in 4: var x := (i - 1.5) * 0.05; g.quad("cloth", xf * Vector3(x - 0.014, 0.07, 0.54), xf * Vector3(x + 0.014, 0.07, 0.54), xf * Vector3(x * 3.4 + 0.02, 0.10 - 0.07 * (i % 2), 1.15 + 0.12 * (i % 3)), xf * Vector3(x * 3.4 - 0.02, 0.10 - 0.07 * (i % 2), 1.15 + 0.12 * (i % 3)), xf * Vector3(0, -3, 0), Vector2.ONE, cloth * (1.0 - 0.1 * (i % 2)))
	if l.charm > 0:
		var top: Vector3 = xf.affine_inverse() * pts[1]; var c := xf * (top + Vector3(0, -0.2, 0)); var b := xf.basis; g.tube("bark", [xf * top, c + b * Vector3(0, 0.06, 0)], [0.005, 0.005], 3, 2, Color(1, 0.9, 0.7))
		match int(l.charm):
			1: g.tube("pale", [c + b * Vector3(0, 0.06, 0), c + b * Vector3(0, 0.02, 0), c - b * Vector3(0, 0.05, 0)], [0.012, 0.038, 0.055], 8, 1, Color(1.0, 0.80, 0.36)); g.ball("pale", c - b * Vector3(0, 0.055, 0), Vector3.ONE * 0.017, 3, 5, 0, 1, 1, Color(0.6, 0.45, 0.25))
			2:
				g.ball("white*glow", c, Vector3(0.036, 0.046, 0.036), 4, 6, 0, 1, 1, Color(1.0, 0.82, 0.42))
				for y in [0.055, -0.055]: g.tube("iron", [c + b * Vector3(0, y - 0.009, 0), c + b * Vector3(0, y + 0.009, 0)], [0.05, 0.05], 6, 1, Color(1.3, 1.2, 1.1))
				for i in 4: var o := Vector3(cos(i * PI / 2), 0, sin(i * PI / 2)) * 0.045; g.tube("iron", [c + b * (o + Vector3(0, 0.05, 0)), c + b * (o - Vector3(0, 0.05, 0))], [0.005, 0.005], 3, 1)
			3: g.quad("cloth", c + b * Vector3(0, 0.07, 0), c + b * Vector3(0.035, 0, 0), c - b * Vector3(0, 0.13, 0), c - b * Vector3(0.035, 0, 0), c + b * Vector3(0, 0, 4), Vector2.ONE, Color(0.36, 0.60, 1.0)); g.tube("white", [c + b * Vector3(0, 0.08, 0.004), c - b * Vector3(0, 0.13, -0.004)], [0.005, 0.003], 3)
			4: for i in 5: var a := i * TAU / 5 + PI / 2; var d := Vector3(cos(a), sin(a), 0); var e := Vector3(-d.y, d.x, 0) * 0.026; g.tri("white*glow", c + b * (d * 0.075), c + b * (e + d * 0.012), c + b * (-e + d * 0.012), Vector2.ZERO, Vector2(1, 0), Vector2(0, 1), c + b * Vector3(0, 0, 4), Color(1.0, 0.86, 0.34)); g.tri("white*glow", c, c + b * (e + d * 0.013), c + b * (-e + d * 0.013), Vector2.ZERO, Vector2(1, 0), Vector2(0, 1), c + b * Vector3(0, 0, 4), Color(1.0, 0.80, 0.28))
			5: g.tube("pale", [c + b * Vector3(0, 0.03, 0), c - b * Vector3(0, 0.09, 0)], [0.009, 0.009], 5, 1, Color(0.95, 0.74, 0.34)); g.box("pale", c - b * Vector3(-0.02, 0.075, 0), Vector3(0.035, 0.03, 0.01), Vector3.ZERO, Color(0.95, 0.74, 0.34)); g.ball("pale", c + b * Vector3(0, 0.045, 0), Vector3(0.028, 0.028, 0.009), 4, 7, 0, 1, 1, Color(0.95, 0.74, 0.34))
static func in_hand() -> Transform3D: return Transform3D(Basis(Vector3.RIGHT, -PI / 2) * 0.62, Vector3(0, 0.0, 0)) # bristles up, the way you carry one

# ---------- riding ----------
func hop(alt := false) -> void: # with the broom in your hand
	if riding:
		if main.hand == "broom" and cool <= 0 and not alt: burst = 1.3; cool = 4.5; Kit.sfx("rush", 0, 1.1); main.player.shake = 0.2
		return
	if alt: main.open("broom"); return
	var p: Player = main.player
	if main.mount or main.grab or main.sites.riding != Sites.NONE or p.climb or p.under: main.say("Not from here"); return
	if main.building: main.set_build(false)
	riding = true; landing = false; burst = 0.0; lean = 0.0; p.velocity = Vector3(0, 3.0, 0); p.fall = 0.0; p.slam = -1.0; if p.duck: p.sit_low(false)
	build(); Kit.sfx("rush", -4, 1.3); main.tip("broom", "It goes where you look. Space: up. X: down. Shift: faster. E: land")
func off() -> void:
	if not riding: return
	riding = false; landing = false; visible = false; main.player.fall = 0.0; main.player.cam.rotation.z = 0.0
func land() -> void: landing = not landing
func build() -> void:
	for c in get_children(): c.queue_free()
	var g := Geo.new(); model(g, of(main.look)); Kit.show_mesh(g.mesh(), self); visible = riding
	var h := Geo.new(); var s := Geo.new() # your hands on it
	for q in [[-0.05, -0.62], [0.05, -0.36]]:
		h.ball("skin", Vector3(q[0] * 0.3, 0.012, q[1]), Vector3(0.055, 0.052, 0.06), 4, 7); s.tube("cloth", [Vector3(q[0] * 0.6, 0.0, q[1] + 0.07), Vector3(q[0] * 2.6, -0.01, q[1] + 0.22), Vector3(q[0] * 4.5, -0.02, q[1] + 0.40)], [0.055, 0.07, 0.085], 7, 2)
	Kit.show_mesh(h.mesh({"tint": Color(main.look.skin)}), self); Kit.show_mesh(s.mesh({"tint": Color(main.look.robe)}), self)
func low(q: Vector3) -> float: # what is under you: earth, water or a roof
	var g := maxf(main.land.y(q.x, q.z), 0.0); var h: Dictionary = main.ray(q + Vector3(0, 0.6, 0), q - Vector3(0, 9.0, 0), 1 | 2 | 4)
	return maxf(g, h.position.y) if h else g
func fly(dt: float, go: Vector2, run: bool, space: bool) -> void: # in step with the player's own physics
	var p: Player = main.player
	if main.count("broom") < 1 or main.mode == "dead" or main.grab: off(); return
	t += dt; burst -= dt; cool -= dt; gust -= dt; said -= dt; p.wet = false; p.fall = 0.0; p.breath = minf(p.breath + dt / 3.0, 1.0)
	var fast := (15.0 if run else 9.0) * (1.15 if main.feel("swift") else 1.0); if burst > 0: fast = 21.0
	var sink: bool = main.mode == "play" and not main.robot and (Input.is_key_pressed(KEY_X) or Input.is_key_pressed(KEY_CTRL)) or main.robot and main.get_meta("sink", false)
	var ahead := Vector3(-sin(p.yaw) * cos(p.pitch), sin(p.pitch), -cos(p.yaw) * cos(p.pitch)); var side := Vector3(cos(p.yaw), 0, -sin(p.yaw)); var on := -go.y if burst <= 0 else 1.0
	var want := ahead * fast * (on if on >= 0 else on * 0.4) + side * go.x * fast * 0.5 + Vector3(0, (5.5 if space else 0.0) - (6.0 if sink else 0.0), 0)
	var g := low(p.position); var up := p.position.y - g
	if landing:
		want = want * Vector3(0.25, 0, 0.25) + Vector3(0, -clampf(up * 1.6, 2.0, 9.0), 0)
		if up < 0.35 or p.is_on_floor(): off(); Kit.sfx("step", -4, 0.8); return
		if space: landing = false
	elif up < 0.55 and want.y < 0.5: want.y = (0.6 - up) * 5.0 # it never quite touches
	if up > HIGH - 6.0 and want.y > 0: want.y *= clampf((HIGH - up) / 6.0, 0.0, 1.0); if up > HIGH - 1.0 and said <= 0: said = 25.0; main.say("The broom will not go any higher")
	var wind: float = main.living.gust; want += Vector3(sin(t * 0.7), sin(t * 1.9) * 0.5, cos(t * 0.5)) * maxf(wind - 0.8, 0.0) * 0.9 + Vector3(0, sin(t * 1.7) * 0.18, 0)
	p.velocity = p.velocity.lerp(want, 1.0 - exp(-dt * (3.2 if burst <= 0 else 6.0))); p.move_and_slide()
	if p.position.y < main.land.y(p.position.x, p.position.z) + 0.2: p.position.y = main.land.y(p.position.x, p.position.z) + 0.3
	var v := p.velocity.length(); var turning := clampf(-p.sway.x * 6.0 - go.x * 0.5, -1.0, 1.0); lean = lerpf(lean, turning * clampf(v / 9.0, 0.2, 1.2), 1.0 - exp(-dt * 4.0))
	p.cam.rotation.z = lean * 0.11
	if v > 8.0 and randf() < dt * v: main.magic.burst(p.position + Vector3(0, 0.9, 0) - p.velocity.normalized() * 1.2, dye(of(main.look), "straw").lerp(Color.WHITE, 0.4), 1, 0.6, "spark", 0.14)
	if v > 11.0 and gust <= 0: gust = 1.6; Kit.sfx("rush", -16, 0.6)
	global_transform = Transform3D(Basis.from_euler(Vector3(clampf(p.pitch * 0.75, -0.7, 0.6) * clampf(v / 6.0, 0.25, 1), p.yaw, lean * 0.35)), p.position + Vector3(0, 1.12 + sin(t * 2.3) * 0.015, 0) + Vector3(-sin(p.yaw), 0, -cos(p.yaw)) * 0.18)
func lamps() -> Array: return [[global_transform * Vector3(0, -0.2, -1.0), Color(1.15, 0.78, 0.36), 12.0]] if riding and of(main.look).charm == 2 else []

# ---------- making it yours ----------
func draw(h: Hud, W: float, H: float) -> void:
	h.veil(Color(0.03, 0.03, 0.1, 0.6)); var l := of(main.look); var a := Rect2(40, 40, W * 0.46, H - 80); var b := Rect2(a.end.x + 20, 40, W - a.end.x - 60, H - 80); h.pane(a, 0); h.pane(b, 1)
	h.text("Your broom", a.position + Vector2(28, 36), 27, Pages.TITLE, false); Pages.stage_(h, Rect2(a.position + Vector2(24, 64), a.size - Vector2(48, 148)), h.show_.big("broom"), Pages.GLOW.gold); h.btn("h_any", Rect2(a.position.x + 24, a.end.y - 68, 200, 46), "Surprise me", 17, "p_dark"); h.btn("h_close", Rect2(a.end.x - 224, a.end.y - 68, 200, 46), "Done", 19, "p_green")
	var y := b.position.y + 24; var gap := (b.size.y - 40) / 7.0
	for q in PARTS:
		h.text(q[1], Vector2(b.position.x + 24, y + 12), 17, Color(1, 0.94, 0.7), false); var w: float = (b.size.x - 48) / q[2].size()
		for i in q[2].size(): var r := Rect2(b.position.x + 22 + i * w, y + 26, w - 5, 36); h.press_("h_" + q[0] + "_%d" % i, r, l[q[0]] == i, "capsule_hot" if l[q[0]] == i else ("capsule" if r.has_point(h.mouse()) else "p_dark")); h.text(q[2][i], r.get_center(), 14 if q[2].size() < 6 else 13)
		y += gap
	for q in DYES:
		h.text(q[1], Vector2(b.position.x + 24, y + 12), 17, Color(1, 0.94, 0.7), false)
		for i in 8:
			var c := Vector2(b.position.x + 48 + i * (b.size.x - 90) / 7.4, y + 44); var o: bool = h.over(c, 19); if l[q[0]] == i or o: h.draw_circle(c, 21, Color(1, 0.86, 0.42) if l[q[0]] == i else Color(0.6, 0.85, 1.0))
			h.draw_circle(c, 17, Color(0.05, 0.06, 0.16)); h.draw_circle(c, 15, Color(q[2][i], 1).clamp()); h.draw_circle(c - Vector2(4, 5), 5, Color(1, 1, 1, 0.3)); h.hots.append(["h_%s_%d" % [q[0], i], c, 19])
		y += gap
func press(id: String) -> void:
	var l := of(main.look)
	if id == "h_any": for q in PARTS: l[q[0]] = randi() % q[2].size()
	if id == "h_any": for q in DYES: l[q[0]] = randi() % 8
	elif id.count("_") == 2 and l.has(id.get_slice("_", 1)): l[id.get_slice("_", 1)] = int(id.get_slice("_", 2))
	else: return
	main.look.broom = l; Kit.sfx("click"); main.hud.show_.forget("broom"); main.hud.show_.live_of = ""; main.hobby.gear_kind = "?"; main.save_t = minf(main.save_t, 6)
	if riding: build()
