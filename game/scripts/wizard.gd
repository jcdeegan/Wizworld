class_name Wizard extends Node3D
# Your wizard, built from a description. Any choice goes with any other.
const SKIN := ["f6d8c0", "e8bc98", "d09a72", "b47c54", "8c5a3c", "623c2a", "42281e", "a8c890", "90a8d8", "b898c8", "d87868", "c8c8c4"]
const HAIR := ["1c181c", "4a3022", "7c4c2c", "b8763c", "e4c074", "c8482c", "e8e4dc", "9c9ca4", "5078c0", "6cac74", "b46cb8", "f090a8"]
const CLOTH := ["4a3c86", "2c3c6c", "2e6a68", "3c6a3c", "7c8c40", "b88c34", "b8602c", "983038", "a04c78", "6c4a34", "2a2830", "d8d2c4"]
const EYE := ["4c8cd0", "3c9c74", "7c5434", "9c9ca8", "c89030", "8c5cc0", "d04c4c", "282028"]
const LISTS := {"jaw": ["Round", "Long", "Square", "Pointy"], "nose": ["Snub", "Button", "Long", "Hooked", "Wide", "Tiny"], "ears": ["Round", "Pointed", "Hidden"],
	"hair": ["None", "Short", "Bowl", "Long", "Curly", "Bun", "Spiky", "Braids", "Swoop", "Thinning"], "beard": ["None", "Moustache", "Goatee", "Short", "Long", "To the belt", "Forked"],
	"glasses": ["None", "Round", "Half moon", "Eyepatch"], "hat": ["None", "Pointy", "Bent", "Wide brim", "Hood", "Flowers", "Circlet"], "cut": ["Robe", "Wide robe", "Tunic", "Cape", "Layered"]}
var robe_tris := [] # [[a, b, c], [ua, ub, uc]] for drawing on the cloth
var robe_mat: ShaderMaterial
var hand_at := Vector3.ZERO
var neck := 1.4
var runes: Array = [] # what is on the sash
var staff: Node3D

static func blank() -> Dictionary:
	return {"name": "", "skin": SKIN[1], "jaw": 0, "headw": 0.5, "headh": 0.5, "ears": 0, "eye": 0, "iris": EYE[0], "eyey": 0.5, "eyex": 0.5, "eyes": 0.5, "eyet": 0.5, "brow": 0, "browy": 0.5, "browt": 0.5, "nose": 0, "noses": 0.5, "nosey": 0.5, "mouth": 0, "mouthy": 0.5, "mouths": 0.5, "mark": -1,
		"hair": 1, "hairc": HAIR[1], "beard": 0, "glasses": 0, "tall": 0.5, "build": 0.35, "shape": 0.3, "cut": 0, "robe": CLOTH[0], "trim": CLOTH[5], "hat": 1, "hatc": CLOTH[0], "staff": Staffs.blank()}
static func roll(keep: Dictionary) -> Dictionary:
	var l := blank()
	for k in LISTS: l[k] = randi() % LISTS[k].size()
	for k in ["headw", "headh", "eyey", "eyex", "eyes", "eyet", "browy", "browt", "noses", "nosey", "mouthy", "mouths", "tall", "build", "shape"]: l[k] = clampf(randfn(0.5, 0.2), 0, 1)
	l.eye = randi() % 8; l.brow = randi() % 6; l.mouth = randi() % 8; l.mark = randi_range(-6, 4); l.mark = maxi(l.mark, -1)
	if randf() < 0.55: l.beard = 0
	if randf() < 0.6: l.glasses = 0
	l.skin = SKIN[randi() % (7 if randf() < 0.8 else 12)]; l.hairc = HAIR.pick_random(); l.iris = EYE.pick_random(); l.robe = CLOTH.pick_random(); l.trim = CLOTH.pick_random(); l.hatc = l.robe if randf() < 0.6 else CLOTH.pick_random()
	l.name = keep.name; l.staff = keep.staff; if keep.has("broom"): l.broom = keep.broom
	return l

func put(g: Geo, tint: String, opts := {}) -> void:
	var o := opts.duplicate()
	o["tint"] = Color(tint)
	if g.parts: Kit.show_mesh(g.mesh(o), self)

func wear(l: Dictionary, paint: Texture2D) -> void:
	for c in get_children(): c.queue_free()
	robe_tris = []
	var H := lerpf(1.08, 1.48, l.tall)
	var b: float = l.build
	neck = H
	# ---- robe: a loft you can draw on. u goes round from the back, v from neck to hem
	var wide: float = [0.0, 0.13, -0.03, 0.02, 0.06][l.cut]
	var low: float = 0.03 if l.cut != 2 else H * 0.40
	var hip: float = 0.205 + 0.13 * b + 0.05 * l.shape
	var rings := [[H * 1.0, 0.075], [H * 0.965, 0.13 + 0.04 * b], [H * 0.90, 0.195 + 0.07 * b], [H * 0.76, 0.195 + 0.115 * b], [H * 0.62, 0.175 + 0.15 * b - 0.05 * l.shape], [H * 0.50, hip], [lerpf(H * 0.5, low, 0.55), hip + 0.03 + wide * 0.5], [low, hip + 0.07 + wide]]
	var g := Geo.new()
	var sides := 14
	var ring := []
	for q in rings:
		var row := []
		for k in sides + 1:
			var a := TAU * k / sides
			row.append(Vector3(sin(a) * q[1], q[0], cos(a) * q[1] * 0.8 - (0.05 * b if absf(q[0] - H * 0.62) < 0.2 and cos(a) < 0 else 0.0) * -cos(a)))
		ring.append(row)
	for i in rings.size() - 1:
		var v0: float = (H - rings[i][0]) / (H - low)
		var v1: float = (H - rings[i + 1][0]) / (H - low)
		for k in sides:
			var u0 := float(k) / sides
			var u1 := float(k + 1) / sides
			var m := Vector3(0, (rings[i][0] + rings[i + 1][0]) / 2, 0)
			for t in [[ring[i][k], ring[i][k + 1], ring[i + 1][k + 1], Vector2(u0, v0), Vector2(u1, v0), Vector2(u1, v1)], [ring[i][k], ring[i + 1][k + 1], ring[i + 1][k], Vector2(u0, v0), Vector2(u1, v1), Vector2(u0, v1)]]:
				g.tri("cloth", t[0], t[1], t[2], t[3], t[4], t[5], m); robe_tris.append(t)
	var mi := Kit.show_mesh(g.mesh(), self)
	robe_mat = ShaderMaterial.new()
	robe_mat.shader = Kit.solid; robe_mat.set_shader_parameter("tex", Kit.tex("cloth")); robe_mat.set_shader_parameter("tint", Color(l.robe)); robe_mat.set_shader_parameter("paint", paint); robe_mat.set_shader_parameter("painted", 1.0)
	mi.material_override = robe_mat
	# ---- trim, belt, sleeves, cape
	var t := Geo.new()
	var band := func(y: float, r: float, h: float, belly := 0.0) -> void:
		var o := []
		for e in 2:
			var row := []
			for k in sides + 1:
				var a := TAU * k / sides
				row.append(Vector3(sin(a) * r, y + h * e, cos(a) * r * 0.8 + minf(cos(a), 0.0) * belly))
			o.append(row)
		for k in sides: t.quad("cloth", o[0][k], o[0][k + 1], o[1][k + 1], o[1][k], Vector3(0, y, 0), Vector2(0.2, 0.2))
	band.call(low - 0.005, rings[7][1] + 0.008, 0.055); band.call(H * 0.955, 0.125 + 0.04 * b, 0.05); band.call(H * 0.60, 0.192 + 0.15 * b - 0.05 * l.shape + 0.02 * l.shape, 0.05, 0.05 * b + 0.006)
	if l.cut == 4: band.call(H * 0.27, hip + 0.06 + wide * 0.75, 0.03)
	var s := Geo.new()
	var girth := func(y: float) -> float: # how wide the robe is at a height
		for i in rings.size() - 1:
			if y >= rings[i + 1][0]: return lerpf(rings[i + 1][1], rings[i][1], clampf((y - rings[i + 1][0]) / (rings[i][0] - rings[i + 1][0]), 0, 1))
		return rings[-1][1]
	body = girth
	var arm: float = 0.175 + 0.06 * b
	var fat: float = 0.055 + 0.025 * b
	var flare: float = 0.15 if l.cut in [1, 4] else 0.095
	var R := Vector3(lerpf(0.165, 0.225, l.headw), lerpf(0.19, 0.26, l.headh), lerpf(0.175, 0.215, l.headw))
	var C := Vector3(0, H + R.y * (1.02 if l.jaw in [1, 3] else 0.92), -0.01)
	skull_at = C; skull_r = R
	# the staff stands clear of the hem, the belly and the brim, whatever their sizes
	var st: Dictionary = l.staff
	var big: float = lerpf(0.75, 1.5, st.size)
	var lean: float = st.bend * 0.09
	var reach: float = 0.92 * rings[7][1]
	for y in [H * 0.3, H * 0.5, H * 0.62]: reach = maxf(reach, 0.92 * girth.call(y))
	reach += Staffs.radius(st) * 1.5 + lean + 0.03
	var brim: float = hat_r(l, R) * [0.0, 1.75, 1.8, 2.0, 1.0, 1.0, 1.0][l.hat]
	var brim_y := C.y + R.y * 0.52
	if l.hat in [1, 2, 3] and brim_y < STAND + Staffs.TOP + 0.42 * big: reach = maxf(reach, brim + 0.04 + lean + ([0.1, 0.05, 0.17, 0.18, 0.28, 0.12, 0.05][st.head] * big if brim_y > STAND + Staffs.TOP - 0.05 else Staffs.radius(st) * 1.5))
	elif brim_y < STAND + Staffs.TOP + 0.42 * big: reach = maxf(reach, R.x * 1.3 + [0.1, 0.05, 0.17, 0.18, 0.28, 0.12, 0.05][st.head] * big + 0.04)
	hand_at = Vector3(reach * 0.80, H * 0.60, -reach * 0.60)
	var left := Vector3(-(girth.call(H * 0.53) + flare * 0.7 + 0.03), H * 0.53, -0.06)
	for q in [[1.0, hand_at], [-1.0, left]]:
		var a := Vector3(q[0] * arm, H * 0.91, 0)
		var e: Vector3 = a.lerp(q[1], 0.5) + Vector3(q[0] * 0.05, -0.02, 0.05)
		arms_[q[0]] = [a, e, q[1]]
		if q[0] < 0: # the free arm is in pieces of its own, so that it can wave
			var up_ := Geo.new(); var lo_ := Geo.new(); var hem := Geo.new(); var palm := Geo.new()
			up_.tube("cloth", [a, e], [fat + 0.025, fat + 0.012], 7, 1); up_.ball("cloth", e, Vector3.ONE * (fat + 0.012), 4, 7)
			lo_.tube("cloth", [e, q[1].lerp(e, 0.16)], [fat + 0.012, flare], 7, 1); hem.tube("cloth", [q[1].lerp(e, 0.2), q[1].lerp(e, 0.13)], [flare + 0.004, flare + 0.012], 7, 0.2)
			palm.ball("skin", q[1], Vector3(0.05, 0.05, 0.055), 4, 6)
			free_arm = [bit(up_, l.robe), bit(lo_, l.robe), bit(hem, l.trim), bit(palm, l.skin), bit(open_hand(q[1], (q[1] - e).normalized(), 1.0), l.skin)]; free_arm[4].visible = false
			continue
		s.tube("cloth", [a, e, q[1].lerp(e, 0.16)], [fat + 0.025, fat + 0.012, flare], 7, 1); t.tube("cloth", [q[1].lerp(e, 0.2), q[1].lerp(e, 0.13)], [flare + 0.004, flare + 0.012], 7, 0.2)
	if l.cut == 3:
		for k in 6:
			var a0 := lerpf(-1.3, 1.3, k / 6.0)
			var a1 := lerpf(-1.3, 1.3, (k + 1) / 6.0)
			var r0 := 0.2 + 0.08 * b
			t.quad("cloth", Vector3(sin(a0) * 0.42, 0.06, cos(a0) * 0.34 + 0.08), Vector3(sin(a1) * 0.42, 0.06, cos(a1) * 0.34 + 0.08), Vector3(sin(a1) * r0, H * 0.95, cos(a1) * r0 * 0.85), Vector3(sin(a0) * r0, H * 0.95, cos(a0) * r0 * 0.85), Vector3(0, 0.7, 0), Vector2(0.6, 2))
	put(t, l.trim); put(s, l.robe)
	if runes.any(func(q): return q != ""): # the sash: over one shoulder, down to the other hip, and round the back
		var sa := Geo.new()
		var at := func(f: float, up: float) -> Vector3: # f: 0 shoulder, 1 hip at the front, 2 shoulder again
			var an := lerpf(0.75, -1.35, f) if f <= 1.0 else lerpf(-1.35, 0.75 - TAU, f - 1.0)
			var y := H * lerpf(0.935, 0.545, f if f <= 1.0 else 2.0 - f) + up
			var r: float = girth.call(y) + 0.022 + (0.012 if f < 1.0 else 0.0)
			return Vector3(sin(an) * r, y, -cos(an) * r * 0.8 + (-0.05 * b * maxf(cos(an), 0.0) if absf(y - H * 0.62) < 0.2 else 0.0))
		for i in 28:
			var f0 := i / 14.0
			var f1 := (i + 1) / 14.0
			sa.quad("cloth", at.call(f0, -0.042), at.call(f1, -0.042), at.call(f1, 0.042), at.call(f0, 0.042), Vector3(0, H * 0.7, 0), Vector2(0.2, 0.2), Color(0.95, 0.95, 0.95) if i % 2 else Color.WHITE)
		put(sa, "6e4428")
		for i in 5:
			if runes[i] == "": continue
			var st_ := Geo.new()
			var p: Vector3 = at.call(0.12 + i * 0.19, 0.0)
			var out := Vector3(p.x, 0, p.z).normalized()
			st_.ball("rock", p + out * 0.006, Vector3(0.032, 0.036, 0.032), 4, 7, 0, 1, 1, Color(1.2, 1.2, 1.3)); st_.ball("white*glow", p + out * 0.03, Vector3(0.012, 0.02, 0.012), 3, 5, 0, 1, 1, Hobby.RUNES[runes[i]][2]); Kit.show_mesh(st_.mesh(), self)
	var k := Geo.new()
	for x in [-0.09, 0.09]:
		if l.cut == 2: k.tube("bark", [Vector3(x, H * 0.45, 0), Vector3(x, 0.05, 0)], [0.075, 0.05], 6)
		k.ball("bark", Vector3(x, 0.04, -0.05), Vector3(0.06, 0.05, 0.115), 3, 6)
	put(k, "a08878")
	# ---- head
	var f := Geo.new()
	f.tube("skin", [Vector3(0, H - 0.05, 0), Vector3(0, C.y - R.y * 0.7, 0)], [0.066 + 0.02 * b, 0.066 + 0.015 * b], 7)
	skull(f, C, R, l.jaw)
	var fist := maxf(0.05, Staffs.girth(st, hand_at.y - STAND) + 0.018)
	f.ball("skin", hand_at, Vector3(fist, 0.05, fist), 4, 7);
	var F := features(l, R)
	var ears: int = 2 if l.hat == 4 else int(l.ears) # a hood covers them
	for x in [-1.0, 1.0]:
		if ears == 0: f.ball("skin", C + Vector3(x * R.x * (1.02 if l.hair in [0, 9] else 1.1), -0.01, 0.02), Vector3(0.025, 0.05, 0.035), 3, 6)
		elif ears == 1: f.tube("skin", [C + Vector3(x * R.x * 0.92, -0.02, 0.0), C + Vector3(x * (R.x + 0.05), 0.04, 0.05), C + Vector3(x * (R.x + 0.09), 0.13, 0.09)], [0.04, 0.03, 0.002], 4)
	var ns: float = F.ns
	var N := C + Vector3(0, F.ny, -R.z * 0.97)
	match int(l.nose):
		0: f.tube("skin", [N + Vector3(0, 0.03, 0.02) * ns, N + Vector3(0, -0.005, -0.035) * ns, N + Vector3(0, -0.025, 0.01) * ns], [0.008 * ns, 0.022 * ns, 0.012 * ns], 5)
		1: f.ball("skin", N, Vector3.ONE * 0.032 * ns, 4, 6)
		2: f.tube("skin", [N + Vector3(0, 0.05, 0.02) * ns, N + Vector3(0, -0.01, -0.09) * ns, N + Vector3(0, -0.03, 0) * ns], [0.012 * ns, 0.02 * ns, 0.018 * ns], 5)
		3: f.tube("skin", [N + Vector3(0, 0.06, 0.02) * ns, N + Vector3(0, 0.035, -0.045) * ns, N + Vector3(0, -0.02, -0.06) * ns, N + Vector3(0, -0.05, -0.03) * ns], [0.013 * ns, 0.02 * ns, 0.02 * ns, 0.008 * ns], 5)
		4: f.ball("skin", N, Vector3(0.05, 0.027, 0.03) * ns, 4, 7)
		5: f.ball("skin", N, Vector3.ONE * 0.014 * ns, 3, 5)
	put(f, l.skin)
	# ---- the drawn-on face
	var es: float = F.es
	var ex: float = F.ex
	var ey: float = F.ey
	var w := Geo.new()
	var ir := Geo.new()
	var br := Geo.new()
	for x in [-1.0, 1.0]:
		if l.glasses == 3 and x < 0: continue
		decal(w, "eye%d" % l.eye, C, R, x * ex, ey, es, x * (l.eyet - 0.5) * 1.3, x < 0, 0.004); decal(ir, "iris%d" % l.eye, C, R, x * ex, ey, es, x * (l.eyet - 0.5) * 1.3, x < 0, 0.007); decal(br, "brow%d" % l.brow, C, R, x * ex * 1.05, F.by, es * 1.02, x * (l.browt - 0.5) * 1.6, x < 0, 0.009)
	decal(w, "mouth%d" % l.mouth, C, R, 0, F.my, F.ms, 0, false, 0.005)
	if l.mark >= 0: decal(w, "mark%d" % l.mark, C, R, 0, -0.005, R.x * 1.75, 0, false, 0.003)
	put(w, "ffffff"); put(ir, l.iris); put(br, l.hairc)
	hair(l, C, R, H); beard(l, C, R, H); hat(l, C, R)
	var o := Geo.new()
	if l.glasses in [1, 2]:
		for x in [-1.0, 1.0]:
			var q := []
			var qr := []
			var n := 11 if l.glasses == 1 else 7
			for i in n:
				var a := TAU * i / 10.0 if l.glasses == 1 else PI + PI * i / 6.0
				q.append(on(C, R, x * ex + cos(a) * es * 0.56, ey + sin(a) * es * 0.56 * (1.0 if l.glasses == 1 else 0.9), 0.025)); qr.append(0.006)
			if l.glasses == 2: q.append(q[0]); qr.append(0.006)
			o.tube("teeth", q, qr, 4); o.tube("teeth", [on(C, R, x * (ex + es * 0.56), ey, 0.025), C + Vector3(x * R.x * 1.04, 0.02, 0.03)], [0.006, 0.006], 4)
		o.tube("teeth", [on(C, R, -ex + es * 0.5, ey, 0.03), on(C, R, ex - es * 0.5, ey, 0.03)], [0.006, 0.006], 4)
	elif l.glasses == 3:
		var p := on(C, R, -ex, ey, 0.0)
		o.ball("iron", p, Vector3(es * 0.5, es * 0.5, 0.022), 4, 7)
		o.tube("iron", [on(C, R, -ex, ey, 0.012), on(C, R, 0.02, ey + 0.09, 0.012), C + Vector3(R.x * 1.03, 0.1, 0.02)], [0.008, 0.008, 0.008], 4)
	put(o, "ffffff")
	staff = Staffs.build(l.staff)
	var hold := Staffs.mid(l.staff, hand_at.y - STAND)
	staff.position = Vector3(hand_at.x - hold.x, STAND, hand_at.z - hold.z); add_child(staff)

const STAND := 1.02 # how high the staff's middle is when its foot is on the ground
var body: Callable
var free_arm := []
var hi := 0.0 # seconds of waving left
const HI := 2.3
func bit(g: Geo, tint: String) -> MeshInstance3D: return Kit.show_mesh(g.mesh({"tint": Color(tint)}), self)
static func open_hand(at: Vector3, d: Vector3, s: float) -> Geo: # palm to the front (-z), fingers along d
	var g := Geo.new()
	var x := d.cross(Vector3(0, 0, 1)).normalized() # the side the thumb is on
	var z := x.cross(d).normalized()
	g.tube("skin", [at - d * 0.03 * s, at + d * 0.02 * s, at + d * 0.075 * s], [0.026 * s, 0.043 * s, 0.04 * s], 7, 1)
	for i in 4:
		var k := (i - 1.5) / 1.5
		var b := at + d * (0.066 - absf(k) * 0.006) * s + x * k * -0.033 * s
		var way := (d - x * k * 0.24).normalized()
		var n: float = [0.066, 0.076, 0.072, 0.056][i] * s
		g.tube("skin", [b, b + way * n * 0.55 - z * 0.004 * s, b + way * n], [0.0125 * s, 0.0115 * s, 0.008 * s], 5, 1)
	g.tube("skin", [at + d * 0.01 * s + x * 0.03 * s, at + d * 0.045 * s + x * 0.066 * s, at + d * 0.082 * s + x * 0.078 * s], [0.016 * s, 0.013 * s, 0.009 * s], 5, 1)
	return g
func wave() -> void: hi = HI
static func lift(left: float) -> float: return smoothstep(0.0, 0.32, HI - left) * smoothstep(0.0, 0.38, left) # up, and down again
func _process(dt: float) -> void:
	if free_arm.is_empty() or not is_instance_valid(free_arm[0]): return
	var was := hi
	hi = maxf(hi - dt, 0.0)
	if was <= 0.0: return
	var u := lift(hi); var a: Vector3 = arms_[-1.0][0]; var e: Vector3 = arms_[-1.0][1]
	var sw := sin((HI - hi) * 11.5) * 0.42 * u
	var top := Transform3D(Basis(Vector3(0, 0, 1), -1.75 * u - sw * 0.12) * Basis(Vector3.RIGHT, 0.25 * u), Vector3.ZERO)
	top.origin = a - top.basis * a
	var low := Transform3D(Basis(Vector3(0, 0, 1), -1.2 * u + sw), Vector3.ZERO)
	low.origin = e - low.basis * e
	free_arm[0].transform = top
	for i in 4: free_arm[1 + i].transform = top * low
	free_arm[3].visible = u < 0.35; free_arm[4].visible = u >= 0.35
var arms_ := {} # shoulder, elbow and hand on each side
var skull_at := Vector3.ZERO
var skull_r := Vector3.ONE
static func hat_r(l: Dictionary, R: Vector3) -> float: return maxf(R.x, R.z) * (1.13 if l.hair in [0, 9] else 1.2)
static func features(l: Dictionary, R: Vector3) -> Dictionary: # where the face goes, so that nothing covers anything else on any head
	var k := R.y / 0.225
	var es := minf(lerpf(0.075, 0.15, l.eyes), R.x * 0.84)
	var ex := clampf(lerpf(0.045, 0.105, l.eyex), es * 0.47, maxf(R.x * 0.87 - es * 0.42, es * 0.47))
	var roof: float = R.y * 0.47 if l.hat in [1, 2, 3, 5, 6] else R.y * 0.62 # the brim, or the hair
	var ey := minf(lerpf(-0.03, 0.085, l.eyey) * k, roof - es * 0.5)
	var by := clampf(ey + es * 0.36 + lerpf(0.0, 0.06, l.browy), ey + es * 0.34, maxf(roof - 0.012, ey + es * 0.34))
	var ns := lerpf(0.65, 1.5, l.noses) * minf(k, 1.1)
	var ms := minf(lerpf(0.08, 0.2, l.mouths), R.x * 1.1)
	var ny := clampf(lerpf(-0.075, 0.03, l.nosey) * k, -R.y * 0.42 + 0.03 * ns, ey + 0.01)
	var my := clampf(lerpf(-0.155, -0.075, l.mouthy) * k, -R.y * 0.74, ny - 0.03 * ns - ms * 0.13)
	return {"es": es, "ex": ex, "ey": ey, "by": by, "ns": ns, "ny": ny, "my": my, "ms": ms}

func skull(g: Geo, C: Vector3, R: Vector3, jaw: int) -> void:
	var rows := 9
	var n := 12
	var grid := []
	for i in rows + 1:
		var ph := PI * i / rows
		var row := []
		for k in n + 1:
			var a := TAU * k / n
			var p := Vector3(sin(ph) * sin(a), cos(ph), sin(ph) * cos(a))
			var d := clampf(-p.y, 0, 1)
			var x: float = 1.0 + [0.04, 0.0, 0.2, -0.32][jaw] * d
			row.append(C + Vector3(p.x * R.x * x, p.y * R.y * (1.0 + (0.14 if jaw in [1, 3] and p.y < 0 else 0.0)), p.z * R.z))
		grid.append(row)
	for i in rows:
		for k in n: g.quad("skin", grid[i][k], grid[i][k + 1], grid[i + 1][k + 1], grid[i + 1][k], C, Vector2(0.3, 0.3))
func on(C: Vector3, R: Vector3, x: float, y: float, off: float) -> Vector3: # a spot on the front of the head
	var k := clampf(1.0 - pow(x / R.x, 2) - pow(y / R.y, 2), 0.02, 1)
	return C + Vector3(x, y, -R.z * sqrt(k) - off)
func decal(g: Geo, t: String, C: Vector3, R: Vector3, x: float, y: float, size: float, rot: float, flip: bool, off: float) -> void:
	var n := 5
	var p := []
	for j in n + 1:
		for i in n + 1:
			var q := (Vector2(i, j) / n - Vector2(0.5, 0.5)) * size
			q = Vector2(q.x, -q.y).rotated(rot)
			p.append(on(C, R, x + q.x, y + q.y, off))
	var s := g.st(t)
	for j in n:
		for i in n:
			for e in [[0, 0], [1, 0], [1, 1], [0, 0], [1, 1], [0, 1]]:
				var a: int = i + e[0]
				var b: int = j + e[1]
				# seen from the front, +x is on the viewer's left
				s.set_normal(Vector3(0, 0.35, -0.94)); s.set_color(Color.WHITE); s.set_uv(Vector2(float(a) / n if not flip else 1.0 - float(a) / n, float(b) / n)); s.add_vertex(p[b * (n + 1) + a])

func shell(g: Geo, C: Vector3, R: Vector3, front: float, side: float, back: float, puff := 1.07, rough := 0.0, from := 0.0) -> void:
	var rn := RandomNumberGenerator.new()
	rn.seed = 5
	var grid := []
	for i in 7:
		var row := []
		for k in 13:
			var a := TAU * k / 12.0 # 0 is the back
			var c := cos(a)
			var end := lerpf(side, back, c) if c > 0 else lerpf(side, front, -c)
			var ph := lerpf(from, end, i / 6.0)
			row.append(C + Vector3(sin(ph) * sin(a), cos(ph), sin(ph) * cos(a)) * R * (puff + rn.randf_range(-rough, rough)))
		row[12] = row[0]; grid.append(row)
	for i in 6:
		for k in 12: g.quad("hair", grid[i][k], grid[i][k + 1], grid[i + 1][k + 1], grid[i + 1][k], C, Vector2(0.4, 0.5), Color.WHITE * (0.9 + 0.1 * (k % 2)))
func hair(l: Dictionary, C: Vector3, R: Vector3, H: float) -> void:
	var clear := func(p: Vector3, fat: float) -> Vector3: # long hair falls outside the shoulders and the cape
		if p.y > H: return p
		var w: float = body.call(p.y) + fat + 0.012 + (0.07 if l.cut == 3 and p.z > 0 else 0.0)
		var d := Vector2(p.x, p.z / 0.8)
		if d.length() < w: d = d.normalized() * w
		return Vector3(d.x, p.y, d.y * 0.8)
	var g := Geo.new()
	var bare: bool = l.hat in [0, 5, 6]
	match int(l.hair):
		1: shell(g, C, R, 0.85, 1.4, 2.0)
		2: shell(g, C, R, 1.12, 1.72, 1.95, 1.13)
		3:
			shell(g, C, R, 0.82, 1.6, 2.1, 1.1)
			for i in 9:
				var a := lerpf(-1.75, 1.75, i / 8.0)
				var p := C + Vector3(sin(a) * R.x * 1.08, -0.02, cos(a) * R.z * 1.08)
				g.tube("hair", [p, clear.call(p + Vector3(sin(a) * 0.05, -0.22, cos(a) * 0.06 + 0.02), 0.055), clear.call(p + Vector3(sin(a) * 0.05, -0.47 + 0.05 * (i % 2), cos(a) * 0.07 + 0.03), 0.03)], [0.058, 0.055, 0.012], 5, 2, Color.WHITE * (0.9 + 0.1 * (i % 2)))
		4:
			shell(g, C, R, 0.85, 1.5, 2.0, 1.06)
			for i in 34:
				var a := i * 2.4
				var ph := 0.2 + 1.75 * i / 34.0
				if ph > 0.95 and cos(a) < -0.35 or (not bare and ph < 1.15) or l.hat == 4: continue # tucked in under a hat or hood
				g.ball("hair", C + Vector3(sin(ph) * sin(a), cos(ph), sin(ph) * cos(a)) * R * 1.12, Vector3.ONE * 0.068, 3, 5, 0.1, i, 0.3, Color.WHITE * (0.85 + 0.15 * (i % 2)))
		5:
			shell(g, C, R, 0.8, 1.4, 2.0)
			if bare: g.ball("hair", C + Vector3(0, R.y * 1.18, 0.03), Vector3(0.09, 0.08, 0.09), 4, 7, 0.05, 2, 1)
			elif l.hat != 4: g.ball("hair", C + Vector3(0, -0.08, R.z * 1.25), Vector3(0.08, 0.08, 0.07), 4, 7, 0.05, 2, 1)
		6:
			shell(g, C, R, 0.8, 1.35, 1.9)
			if bare:
				for i in 17:
					var a := i * 2.4
					var ph := 0.15 + 1.2 * i / 17.0
					if cos(a) < -0.5 and ph > 0.8: continue
					var d := Vector3(sin(ph) * sin(a), cos(ph), sin(ph) * cos(a))
					g.tube("hair", [C + d * R, C + d * R * 1.12 + (d + Vector3(0, 0.5, 0)) * 0.13], [0.055, 0.002], 4, 1, Color.WHITE * (0.85 + 0.15 * (i % 2)))
		7:
			shell(g, C, R, 0.82, 1.5, 2.0)
			for x in [-1.0, 1.0]:
				for i in 6: g.ball("hair", clear.call(C + Vector3(x * (R.x * 1.05 + 0.04 + 0.012 * i), -0.07 - i * 0.075, -0.03 - i * 0.018), 0.045), Vector3(0.048, 0.05, 0.048) * (1.0 - i * 0.07), 3, 5, 0, 1, 0.5, Color.WHITE * (0.82 + 0.18 * (i % 2)))
		8:
			shell(g, C, R, 0.8, 1.3, 1.9)
			for i in 5 if bare else 0: g.tube("hair", [C + Vector3(-R.x * 0.5 + i * 0.02, R.y * (0.98 - i * 0.02), -R.z * (0.25 + i * 0.12)), C + Vector3(R.x * 0.35, R.y * (1.12 - i * 0.05), -R.z * (0.5 + i * 0.13)), C + Vector3(R.x * 1.05, R.y * (0.62 - i * 0.09), -R.z * (0.35 + i * 0.1))], [0.045, 0.055, 0.008], 5, 2, Color.WHITE * (0.88 + 0.12 * (i % 2)))
		9: shell(g, C, R, 1.0, 1.65, 2.0, 1.07, 0, 1.0)
	put(g, l.hairc)
func beard(l: Dictionary, C: Vector3, R: Vector3, H: float) -> void:
	var g := Geo.new()
	var my: float = features(l, R).my
	var front := func(y: float) -> float: # how far forward the robe and belt reach
		return -(body.call(y) * 0.8 + 0.05 * l.build + 0.045) if y < H * 0.98 else -0.1
	var chin := on(C, R, 0, -R.y * 0.78, 0.0)
	if l.beard in [1, 4, 5, 6]:
		for x in [-1.0, 1.0]: g.tube("hair", [on(C, R, x * 0.008, my + 0.042, 0.012), on(C, R, x * 0.055, my + 0.032, 0.018), on(C, R, x * 0.1, my - 0.005, 0.014) + Vector3(x * 0.02, 0.0, 0)], [0.018, 0.02, 0.003], 5)
	if l.beard == 2: g.tube("hair", [on(C, R, 0, my - 0.045, 0.0), chin + Vector3(0, 0, -0.02), chin + Vector3(0, -0.1, -0.02)], [0.03, 0.04, 0.003], 6)
	if l.beard in [3, 4, 5, 6]:
		for i in 9: # along the jaw
			var a := lerpf(-1.35, 1.35, i / 8.0)
			var p := C + Vector3(sin(a) * R.x * 1.0, -R.y * (0.28 + 0.5 * cos(a)), -cos(a) * R.z * 0.80)
			g.ball("hair", p, Vector3(0.06, 0.062, 0.05), 3, 6, 0.08, i, 0.4, Color.WHITE * (0.9 + 0.1 * (i % 2)))
	if l.beard in [4, 5]:
		var end := C.y - (0.48 if l.beard == 4 else H * 0.48)
		for i in 5:
			var x := (i - 2) * 0.042
			g.tube("hair", [chin + Vector3(x, 0.02, 0.02), Vector3(x * 1.3, lerpf(chin.y, end, 0.3), minf(front.call(lerpf(chin.y, end, 0.3)) - 0.02, chin.z)), Vector3(x * 1.0, lerpf(chin.y, end, 0.65), front.call(lerpf(chin.y, end, 0.65)) - 0.015), Vector3(x * 0.35, end + absf(x) * 0.9, front.call(end) - 0.01)], [0.045, 0.045, 0.034, 0.006], 5, 3, Color.WHITE * (0.88 + 0.12 * (i % 2)))
	if l.beard == 6:
		for x in [-1.0, 1.0]: g.tube("hair", [chin + Vector3(x * 0.03, 0, 0.01), Vector3(x * 0.055, chin.y - 0.13, minf(chin.z - 0.05, front.call(chin.y - 0.13) - 0.03)), Vector3(x * 0.11, chin.y - 0.26, minf(chin.z - 0.05, front.call(chin.y - 0.26) - 0.02))], [0.05, 0.04, 0.004], 6, 2)
	put(g, l.hairc)
func cone(g: Geo, m: String, pts: Array, radii: Array) -> void: g.tube(m, pts, radii, 10, 2)
func hat(l: Dictionary, C: Vector3, R: Vector3) -> void:
	var g := Geo.new()
	var t := Geo.new()
	var y := C.y + R.y * 0.52
	var r := hat_r(l, R)
	var up := R.y / 0.225 # taller heads need taller hats
	var brim := func(ro: float, dip: float) -> void:
		for k in 14:
			var a := TAU * k / 14
			var e := TAU * (k + 1) / 14
			g.quad("cloth", Vector3(sin(a) * r * 0.9, y + 0.01, cos(a) * r * 0.9), Vector3(sin(e) * r * 0.9, y + 0.01, cos(e) * r * 0.9), Vector3(sin(e) * ro, y - dip * absf(sin(e)), cos(e) * ro), Vector3(sin(a) * ro, y - dip * absf(sin(a)), cos(a) * ro), Vector3(0, y - 5, 0), Vector2(0.4, 0.4))
	match int(l.hat):
		1: brim.call(r * 1.75, 0.03); cone(g, "cloth", [Vector3(0, y, 0), Vector3(0, y + 0.18, 0.01), Vector3(0, y + 0.6, 0.06)], [r, r * 0.66, 0.004]); cone(t, "cloth", [Vector3(0, y + 0.01, 0), Vector3(0, y + 0.06, 0.003)], [r * 1.02, r * 0.93])
		2: brim.call(r * 1.8, 0.05); cone(g, "cloth", [Vector3(0, y, 0), Vector3(0, y + 0.17, 0), Vector3(0.05, y + 0.32, 0.05), Vector3(0.17, y + 0.38, 0.09), Vector3(0.27, y + 0.29, 0.1)], [r, r * 0.7, r * 0.45, r * 0.25, 0.004]); cone(t, "cloth", [Vector3(0, y + 0.01, 0), Vector3(0, y + 0.06, 0)], [r * 1.02, r * 0.93]); t.ball("cloth", Vector3(0.28, y + 0.27, 0.1), Vector3.ONE * 0.035, 3, 6)
		3: brim.call(r * 2.0, 0.07); cone(g, "cloth", [Vector3(0, y, 0), Vector3(0, y + 0.145 * up, 0), Vector3(0, y + 0.19 * up, 0)], [r, r * 0.88, r * 0.5]); g.cap("cloth", Vector3(0, y + 0.19 * up, 0), r * 0.5, 10, Vector3(0, y, 0)); cone(t, "cloth", [Vector3(0, y + 0.01, 0), Vector3(0, y + 0.055, 0)], [r * 1.02, r * 0.98])
		4:
			var h := Geo.new()
			shell(h, C + Vector3(0, 0, 0.02), R, 0.72, 2.0, 2.5, 1.27)
			for q in h.parts: g.parts["cloth"] = h.parts[q]
		5:
			for i in 11:
				var a := TAU * i / 11
				var p := Vector3(sin(a) * r * 0.97, y + 0.02, cos(a) * r * 0.97)
				t.ball("white", p, Vector3(0.036, 0.03, 0.036), 3, 5, 0, 1, 1, [Color(1, 0.6, 0.7), Color(1, 0.9, 0.5), Color(0.8, 0.8, 1), Color(1, 1, 1)][i % 4]); g.ball("leaf_oak", p + Vector3(0, -0.02, 0), Vector3(0.05, 0.02, 0.05), 2, 5, 0, 1, 1, Color(2, 2, 2))
		6: cone(t, "teeth", [Vector3(0, y - 0.01, 0), Vector3(0, y + 0.02, 0)], [r * 1.01, r * 1.01]); t.ball("white", Vector3(0, y + 0.01, -r * 1.02), Vector3(0.022, 0.032, 0.015), 2, 5, 0, 1, 1, Color(0.4, 1.0, 0.9))
	put(g, l.hatc if l.hat != 5 else "ffffff"); put(t, l.trim if l.hat in [1, 2, 3] else "ffffff")

# where a ray crosses the robe, in drawing coordinates (x < 0 when it misses)
func touch(from: Vector3, dir: Vector3) -> Vector2:
	var o := to_local(from)
	var d := (to_local(from + dir) - o).normalized()
	var best := 1e9
	var uv := Vector2(-1, -1)
	for t in robe_tris:
		var h = Geometry3D.ray_intersects_triangle(o, d, t[0], t[1], t[2])
		if h != null and o.distance_to(h) < best:
			best = o.distance_to(h)
			var w := Geometry3D.get_triangle_barycentric_coords(h, t[0], t[1], t[2])
			uv = t[3] * w.x + t[4] * w.y + t[5] * w.z
	return uv
