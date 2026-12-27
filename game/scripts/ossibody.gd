class_name OssiBody extends Node3D
# Ossify, from JC's drawing (drawings/ossify.jpg): a round red scaly body that is all head, two tall spiral eyes, devil horns, a wide grin of gross yellow teeth,
# very long arms that go straight out and bend down at a right angle, big splayed hands to walk on, and tiny legs that do not reach the ground.
# Only the model and how it is posed. The fight is in ossify.gd. The front is -z.
const R := Vector3(2.35, 2.3, 2.1)
const SHOULDER := Vector3(2.0, 0.3, 0.05)
const RED := Color(1, 1, 1)
var body := Node3D.new()
var grin := Node3D.new() # the smile he always has
var roar := Node3D.new() # and the one for when it opens
var eyes := Node3D.new()
var legs := [Node3D.new(), Node3D.new()]
var uppers := []
var fores := []
var elbows := []
var hands := [Node3D.new(), Node3D.new()]
var hand_at := [Vector3(-5.0, 0, -0.5), Vector3(5.0, 0, -0.5)] # where each stands, in his own space
var high := 4.7 # the middle of him above the floor
var t := 0.0
var kick := 1.0
var eye_mat: ShaderMaterial
var tints: Array[ShaderMaterial] = []
var spun := 1.0

static func on(x: float, y: float, out := 1.0) -> Vector3: # the point on his face at x, y
	return Vector3(x, y, -sqrt(maxf(1.0 - pow(x / R.x, 2) - pow(y / R.y, 2), 0.0)) * R.z) * Vector3(1, 1, out) + Vector3(0, 0, -0.02)
static func trunk(g: Geo, skin: String, c: Color, horn: Color, tip: Color, m := Transform3D()) -> void: # the ball and the horns
	g.neat = true
	var s := m.basis.get_scale().x
	g.ball(skin, m.origin, R * s, 12, 18, 0.0, 3, 4.6, c)
	for k in [-1.0, 1.0]: # fat at the root, out and then up, like two crescents
		var p := [Vector3(k * 1.05, 1.62, -0.1), Vector3(k * 1.75, 2.1, -0.15), Vector3(k * 2.2, 2.75, -0.18), Vector3(k * 2.25, 3.4, -0.1), Vector3(k * 2.0, 4.05, 0.0)].map(func(q): return m * q)
		var r := [0.66, 0.6, 0.45, 0.24, 0.01].map(func(q): return q * s)
		g.tube("bark", p.slice(0, 4), r.slice(0, 4), 9, 3.0, horn); g.tube("bark", p.slice(3), r.slice(3), 9, 1.0, tip)
		for i in 3: var q := i + 0.5; g.tube("bark", [p[i].lerp(p[i + 1], 0.42), p[i].lerp(p[i + 1], 0.58)], [lerpf(r[i], r[i + 1], 0.42) * 1.08, lerpf(r[i], r[i + 1], 0.58) * 1.08], 9, 0.3, tip * (0.9 + 0.1 * q)) # rings, as horns have
static func eye(g: Geo, k: float, m := Transform3D(), mat := "spiral") -> void: # tall and oval, wrapped round the face
	var at := func(a: float, f: float) -> Vector3: return m * (on(k * 0.86 + cos(a) * 0.56 * f, 0.62 + sin(a) * 0.98 * f) * Vector3(1.03, 1.0, 1.045) + Vector3(0, 0, -0.10 * (1.0 - f * f)))
	var u := func(a: float, f: float) -> Vector2: return Vector2(0.5 + cos(a) * 0.5 * f * k, 0.5 - sin(a) * 0.5 * f)
	for j in 4:
		for i in 20:
			var a := TAU * i / 20; var b := TAU * (i + 1) / 20; var f0 := j / 4.0; var f1 := (j + 1) / 4.0
			g.tri(mat, at.call(a, f0), at.call(a, f1), at.call(b, f1), u.call(a, f0), u.call(a, f1), u.call(b, f1), m.origin)
			if j > 0: g.tri(mat, at.call(a, f0), at.call(b, f1), at.call(b, f0), u.call(a, f0), u.call(b, f1), u.call(b, f0), m.origin)
static func rim(g: Geo, k: float, skin: String, c: Color, m := Transform3D()) -> void: # a heavy lid all the way round
	var p := []; var r := []
	for i in 21: var a := TAU * i / 20; p.append(m * (on(k * 0.86 + cos(a) * 0.61, 0.62 + sin(a) * 1.03) * Vector3(1.02, 1.0, 1.03))); r.append((0.115 + 0.035 * maxf(sin(a), 0.0)) * m.basis.get_scale().x)
	g.tube(skin, p, r, 6, 6.0, c)
# the mouth: flat along the top, and both corners torn upwards towards the eyes
static func lip(u: float) -> Vector2: var a := absf(u); return Vector2(u * 1.88, -0.62 + 0.10 * a + 1.25 * pow(maxf((a - 0.62) / 0.38, 0.0), 1.6))
static func under(u: float, open: float) -> Vector2: var a := absf(u); return Vector2(u * 1.88 * (1.0 - 0.02 * sin(a * PI)), lip(u).y - (0.80 + open * 0.55) * pow(maxf(1.0 - a * a, 0.0), 0.62))
static func mouth(g: Geo, open: float, dark: String, gum: Color, tooth: String, c: Color, m := Transform3D()) -> void:
	var s := m.basis.get_scale().x
	var put := func(v: Vector2, out: float) -> Vector3: return m * (on(v.x, v.y) * out)
	var top := []; var low := []; var n := 24
	for i in n + 1:
		var u := i / float(n) * 2.0 - 1.0
		top.append(put.call(lip(u), 1.015)); low.append(put.call(under(u, open), 1.015))
	for i in n:
		var ua := i / float(n) * 2.0 - 1.0; var ub := (i + 1) / float(n) * 2.0 - 1.0
		for j in 6: # hugging the face, so that nothing of it shows through
			var f := func(u: float, k: float) -> Vector3: return put.call(under(u, open).lerp(lip(u), k), 1.022)
			g.quad(dark, f.call(ua, j / 6.0), f.call(ub, j / 6.0), f.call(ub, (j + 1) / 6.0), f.call(ua, (j + 1) / 6.0), m.origin, Vector2.ONE, Color(0.13, 0.01, 0.025) * (0.4 + 0.25 * absf(j - 2.5)))
	g.tube("flesh", top, range(n + 1).map(func(i): return s * (0.05 + 0.055 * (1.0 - pow(absf(i / float(n) * 2.0 - 1.0), 3.0)))), 6, 6, gum); g.tube("flesh", low, range(n + 1).map(func(i): return s * (0.05 + 0.06 * (1.0 - pow(absf(i / float(n) * 2.0 - 1.0), 3.0)))), 6, 6, gum)
	# few, big, and no two alike: length, lean, width
	var T := [[-0.76, 0.62, 0.08, 0.15], [-0.52, 0.88, 0.03, 0.22], [-0.23, 0.72, -0.05, 0.24], [0.07, 1.0, 0.04, 0.26], [0.36, 0.74, -0.04, 0.23], [0.60, 0.92, 0.0, 0.19], [0.78, 0.55, -0.04, 0.13]]
	var B := [[-0.64, 0.52, 0.0, 0.13], [-0.38, 0.70, 0.03, 0.17], [-0.08, 0.48, 0.0, 0.16], [0.22, 0.66, 0.02, 0.18], [0.48, 0.56, 0.0, 0.15], [0.70, 0.45, 0.0, 0.10]]
	for up in [true, false]:
		for q in (T if up else B):
			var a: Vector2 = lip(q[0]) if up else under(q[0], open); var b: Vector2 = under(q[0], open) if up else lip(q[0])
			var e := a.lerp(b, q[1] * (0.86 if open < 0.5 else 0.62)) + Vector2(q[2], 0); var w: float = q[3] * s * 1.12
			var shade: Color = c * (0.88 + 0.16 * fposmod(q[0] * 7.3, 1.0)); var o := 1.075 if up else 1.05
			g.tube(tooth, [put.call(a, o - 0.03), put.call(a.lerp(e, 0.38), o + 0.01), put.call(a.lerp(e, 0.75) + Vector2(q[2] * 0.4, 0), o), put.call(e, o - 0.02)], [w, w * 0.70, w * 0.30, w * 0.01], 7, 0.8, shade)
			g.ball("flesh", put.call(a, o - 0.02), Vector3(w * 1.15, w * 0.55, w * 0.8), 4, 7, 0.0, 1, 1.0, gum * 0.85)
static func leg(g: Geo, k: float, skin: String, c: Color, m := Transform3D()) -> void: # tiny. From the hip, straight down
	var s := m.basis.get_scale().x
	g.tube(skin, [m * Vector3(0, 0.25, 0), m * Vector3(k * 0.03, -0.45, -0.05), m * Vector3(k * 0.06, -1.0, 0.02)], [0.21 * s, 0.17 * s, 0.13 * s], 7, 3, c)
	g.ball(skin, m * Vector3(k * 0.08, -1.08, -0.12), Vector3(0.19, 0.13, 0.3) * s, 4, 8, 0, 1, 2, c)
	for i in 3: g.tube("bark", [m * Vector3(k * 0.08 + (i - 1) * 0.11, -1.1, -0.34), m * Vector3(k * 0.08 + (i - 1) * 0.13, -1.19, -0.52)], [0.055 * s, 0.004], 4, 1, Color(0.22, 0.12, 0.13))
static func limb(g: Geo, skin: String, c: Color, a: float, b: float) -> void: g.tube(skin, [Vector3.ZERO, Vector3(0, 0.25, 0), Vector3(0, 0.5, 0), Vector3(0, 0.75, 0), Vector3(0, 1, 0)], [a, lerpf(a, b, 0.25), lerpf(a, b, 0.5), lerpf(a, b, 0.75), b], 11, 2.4, c) # one long, pulled to length
static func hand(g: Geo, k: float, skin: String, c: Color, m := Transform3D()) -> void: # flat on the floor, fingers spread as wide as they go
	var s := m.basis.get_scale().x
	g.neat = true
	g.ball(skin, m * Vector3(0, 0.42, 0.0), Vector3(0.92, 0.46, 0.86) * s, 7, 12, 0.02, 2, 4, c)
	for q in [[-1.25, 1.75, 0.34], [-0.42, 2.05, 0.38], [0.42, 1.95, 0.36], [1.25, 1.6, 0.33], [2.75, 1.25, 0.32]]: # fat fingers, and a thumb behind
		var a: float = q[0] * k; var d := Vector3(sin(a), 0, -cos(a)); var l: float = q[1]
		g.tube(skin, [m * (d * 0.35 + Vector3(0, 0.42, 0)), m * (d * l * 0.52 + Vector3(0, 0.62, 0)), m * (d * l * 0.82 + Vector3(0, 0.34, 0)), m * (d * l + Vector3(0, 0.2, 0))], [q[2] * s, q[2] * 1.05 * s, q[2] * 0.86 * s, q[2] * 0.62 * s], 8, 2, c)
		g.tube("bark", [m * (d * (l - 0.06) + Vector3(0, 0.24, 0)), m * (d * (l + 0.3) + Vector3(0, 0.2, 0)), m * (d * (l + 0.62) + Vector3(0, 0.02, 0))], [q[2] * 0.6 * s, q[2] * 0.4 * s, 0.01], 6, 1, Color(0.24, 0.13, 0.14))

# the whole of him in one piece, for statues. Safe on another thread
static func figure(g: Geo, at: Transform3D, skin: String, c: Color, eye_ := "spiral", tooth := "grosstooth") -> void:
	var up := at * Transform3D(Basis(), Vector3(0, 4.7, 0)); var s := at.basis.get_scale().x
	trunk(g, skin, c, c * 0.8, c * 0.6, up)
	for k in [-1.0, 1.0]:
		eye(g, k, up, eye_); rim(g, k, skin, c * 0.7, up); leg(g, k, skin, c, up * Transform3D(Basis(), Vector3(k * 0.75, -2.0, 0)))
		var p := [Vector3(k * 1.9, 5.0, 0), Vector3(k * 3.6, 5.1, -0.1), Vector3(k * 4.65, 4.95, -0.3), Vector3(k * 5.0, 4.0, -0.4), Vector3(k * 5.0, 2.2, -0.5), Vector3(k * 5.0, 0.4, -0.5)].map(func(q): return at * q)
		g.tube(skin, p, [0.74 * s, 0.7 * s, 0.74 * s, 0.7 * s, 0.6 * s, 0.56 * s], 9, 8, c); hand(g, k, skin, c, at * Transform3D(Basis(), Vector3(k * 5.0, 0, -0.5)))
	mouth(g, 0.0, "white", c * 0.6, tooth, Color.WHITE if tooth == "grosstooth" else c * 1.2, up)

func _ready() -> void:
	var own := func(g: Geo, n: Node3D, opts := {}) -> void: # his own copies, so that he alone turns white when hit
		var a := g.mesh()
		for i in a.get_surface_count():
			var s: ShaderMaterial = a.surface_get_material(i).duplicate()
			for o in opts: s.set_shader_parameter(o, opts[o])
			a.surface_set_material(i, s)
			if s.shader == Kit.solid: tints.append(s)
			else: eye_mat = s
			if s.shader == Kit.solid and not opts: s.set_shader_parameter("glow", 0.22)
		Kit.show_mesh(a, n)
	var g := Geo.new()
	trunk(g, "redscale", RED, Color(0.62, 0.30, 0.30), Color(0.26, 0.15, 0.18))
	for k in [-1.0, 1.0]: rim(g, k, "redscale", Color(0.55, 0.5, 0.5))
	for i in 9: var a := -0.62 + i * 0.155; g.tube("redscale", [on(a * 2.2, 2.0 - absf(a) * 0.35) * Vector3(0.9, 0.97, 0.2 + 0.1 * i), on(a * 2.2, 2.0 - absf(a) * 0.35) * Vector3(0.96, 1.12, 0.2 + 0.1 * i)], [0.13, 0.01], 4, 1, Color(0.6, 0.5, 0.5)) # a crest of loose scales
	own.call(g, body); g = Geo.new()
	for k in [-1.0, 1.0]: eye(g, k)
	own.call(g, eyes); body.add_child(eyes)
	g = Geo.new(); mouth(g, 0.0, "white", Color(0.75, 0.42, 0.42), "grosstooth", Color.WHITE); own.call(g, grin, {"glow": 0.42}); body.add_child(grin)
	g = Geo.new(); mouth(g, 1.0, "white", Color(0.75, 0.42, 0.42), "grosstooth", Color.WHITE); own.call(g, roar, {"glow": 0.42}); body.add_child(roar); roar.visible = false
	add_child(body)
	for i in 2:
		var k := -1.0 if i == 0 else 1.0
		g = Geo.new(); leg(g, k, "redscale", RED); own.call(g, legs[i]); legs[i].position = Vector3(k * 0.75, -2.0, 0); body.add_child(legs[i])
		g = Geo.new(); limb(g, "redscale", RED, 0.74, 0.70); var u := Node3D.new(); own.call(g, u); add_child(u); uppers.append(u)
		g = Geo.new(); limb(g, "redscale", RED, 0.70, 0.56); var f := Node3D.new(); own.call(g, f); add_child(f); fores.append(f)
		g = Geo.new(); g.neat = true; g.ball("redscale", Vector3.ZERO, Vector3.ONE * 0.76, 8, 11, 0, 1, 2.4, RED); g.tube("bark", [Vector3(k * 0.45, 0.45, 0), Vector3(k * 0.85, 0.9, 0.1)], [0.26, 0.01], 6, 1, Color(0.3, 0.17, 0.18)); var e := Node3D.new(); own.call(g, e); add_child(e); elbows.append(e)
		g = Geo.new(); hand(g, k, "redscale", RED); own.call(g, hands[i]); add_child(hands[i])
	pose()
func flash(v: float) -> void: for s in tints: s.set_shader_parameter("tint", Color.WHITE.lerp(Color(2.6, 2.2, 1.8), v))
func spin(v: float) -> void:
	if v != spun: spun = v; eye_mat.set_shader_parameter("spin", v)
static func between(n: Node3D, a: Vector3, b: Vector3) -> void: # stretch one from a to b
	var y := b - a; var x := y.cross(Vector3.FORWARD if absf(y.normalized().z) < 0.9 else Vector3.UP).normalized()
	n.transform = Transform3D(Basis(x, y, x.cross(y).normalized()), a)
func pose() -> void: # the arms follow wherever the hands and the body are
	body.position = Vector3(body.position.x, high, body.position.z)
	for i in 2:
		var k := -1.0 if i == 0 else 1.0
		var s: Vector3 = body.transform * (SHOULDER * Vector3(k, 1, 1)); var h: Vector3 = hand_at[i]; var w := h + Vector3(0, 0.5, 0)
		var e := Vector3(lerpf(h.x, s.x + k * 3.0, 0.15), maxf(s.y + 0.25, w.y + 1.4), lerpf(h.z, s.z, 0.15)) # straight out, then straight down
		between(uppers[i], s, e); between(fores[i], e, w); elbows[i].position = e; hands[i].position = h
		legs[i].rotation = Vector3(sin(t * 9.0 + i * PI) * 0.45 * kick, 0, k * 0.10 + sin(t * 5.3 + i) * 0.06)
