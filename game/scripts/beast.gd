class_name Beast extends Node3D
# One of JC's first beasts: fairy, bigfoot, thig or goohawk. Those of the other lands are in wild.gd, which builds on this. JC invents them, so nothing here is made up beyond how they move.
# Looks are in shapes(). Each kind thinks in its own function. herd.gd owns them all.
const HP := {"lili": 55.0, "sporetail": 70.0, "teenster": 80.0, "fairy": 20.0, "bigfoot": 200.0, "thig": 40.0, "goohawk": 30.0, "eagle": 60.0,
	"crab": 14.0, "elk": 110.0, "lion": 90.0, "gnome": 30.0, "troll": 170.0, "shroomie": 30.0, "porcubean": 26.0, "yeti": 150.0, "angler": 60.0, "sunfish": 8.0, "wiztrap": 90.0, "snake": 26.0, "fish": 8.0, "shark": 80.0, "squid": 130.0, "tropic": 6.0, "seahorse": 8.0, "blobfish": 20.0, "goblin": 34.0}
const SIZE := {"lili": 0.75, "sporetail": 0.65, "teenster": 0.85, "fairy": 0.35, "bigfoot": 1.0, "thig": 0.65, "goohawk": 0.5, "eagle": 0.6,
	"crab": 0.3, "elk": 1.0, "lion": 0.75, "gnome": 0.45, "troll": 1.2, "shroomie": 0.45, "porcubean": 0.4, "yeti": 1.15, "angler": 0.6, "sunfish": 0.3, "wiztrap": 1.0, "snake": 0.45, "fish": 0.3, "shark": 0.8, "squid": 0.8, "tropic": 0.25, "seahorse": 0.3, "blobfish": 0.5, "goblin": 0.5}
const MID := {"lili": -0.35, "sporetail": 0.5, "teenster": 1.1, "fairy": 0.0, "bigfoot": 1.55, "thig": 0.5, "goohawk": 0.45, "eagle": 0.6,
	"crab": 0.2, "elk": 1.5, "lion": 0.85, "gnome": 0.45, "troll": 1.6, "shroomie": 0.4, "porcubean": 0.3, "yeti": 1.6, "angler": 0.1, "sunfish": 0.0, "wiztrap": 1.4, "snake": 0.0, "fish": 0.0, "shark": 0.0, "squid": 0.0, "tropic": 0.0, "seahorse": -0.05, "blobfish": 0.25, "goblin": 0.55}
const GOO := [Color(0.42, 0.95, 0.25), Color(0.25, 0.55, 1.0), Color(0.68, 0.32, 1.0), Color(1.0, 0.24, 0.22)]
const GOO_NAMES := ["Green", "Blue", "Purple", "Red"]
const FAY := [["b48cff", "6fd08a"], ["ff8a4c", "f0c850"], ["58dcc8", "d870b0"], ["f4f4ff", "6c8cf0"], ["e85a78", "8cc860"]] # hair and glow, leaves
const LINES := {"hello": "Hello!", "hello2": "Hello, wizard.", "apple": "Blueapple?", "yum": "Yum!", "more": "More blueapple.", "pretty": "Pretty bird.", "goo": "Pretty goo.", "drip": "I'm dripping.", "where": "Where did everybody go?", "whos": "Who's a good wizard?",
	"red": "Red thing! Red thing!", "dark": "Dark. Dark. Dark.", "tame": "You're my wizard now.", "gift": "Found it. Found it.", "stay": "Okay.", "come": "Wait for me!",
	"split": "Splitwood!", "lift": "Lift!", "mold": "Moldland!", "glow": "Glow!", "ember": "Emberbolt!", "home": "Homeward!", "gust": "Gust!", "regrow": "Regrow!", "toast": "Hearthhand!"}
var still := 0.0 # held where it is by a spell or a jar
var iced := false
var dread := 0.0 # it heard something it did not like
func be_afraid(_p: Player) -> void: mood = "flee"
const TRUST := 3 # blueapples until a Goohawk is yours
var main: Node
var kind := ""
var v := 0
var hp := 1.0
var alive := true
var gone_day := 0
var home := Vector3.ZERO
var goal := Vector3.ZERO
var mood := "calm" # calm, angry, flee
var mood_t := 0.0
var think := 0.0
var bite := 0.0
var talk := 20.0
var t := randf() * 50.0
var vel := Vector3.ZERO
var push := Vector3.ZERO
var pace := 0.0
var blocked := 0.0
var detour := 0.0
var flash := 0.0
var stare := 0.0
# Goohawks
var tame := false
var trust := 0
var stay := false
var called := ""
var flying := false
var perched := Vector3.INF
var chew := 0.0
var gift := 200.0
var grip := 0.0 # when to look again at what is under your feet
var aboard := [] # the boat you sit on, and where on it
var wall := false # something is in the way
var hidden := false # a wall between you and your wizard
var warned := false
var echo_id := ""
var echo_t := 0.0
# moving parts
var body := Node3D.new()
var head := Node3D.new()
var limbs: Array[Node3D] = []
# ---------- playing together: see net.gd ----------
var nid := "" # what every computer calls it
var owner_ := 0 # whose computer runs it
var ver := 0
var stall := Vector3.INF # its place in a stable
var steps := [] # on the way in or out
var leaving := false
var rested := 0.0
var lost := 0.0
var hurry := 1.0 # kin.gd makes it run
var far := false # run by somebody else: only a puppet here
# ---------- caught ones and fights: see pals.gd and moves.gd ----------
var uid := "" # one of somebody's own, out of its jar
var lv := 1
var down := 0.0 # knocked out, for this long
var act := {} # the move it is in the middle of
var cd := [0.0, 1.5, 3.0, 6.0]
var grudge: Variant = null # who hit it last
var grudge_t := 0.0
var jarred := false
var born := 0.0
var hard := 0.0
var calm_t := 9.0
var petted := 0.0
var sulk := 0.0
var who := "" # whose it is, when it is tame. "": the host's
func facts() -> Array:
	var a := [kind, v, home, alive, tame, called, stay, trust, roundi(hp), mood, who, gone_day, still > 0, iced]
	if self is Wild: var w: Wild = self; a.append_array([w.id, w.chore, w.sack.duplicate(), w.loot, w.much, w.owed > 0, w.able, w.kept, w.ring, w.off, w.depth, w.hide_ > 0])
	a.append([lv, down > 0, uid, jarred]); a.append(stall); return a
func learn_facts(a: Array) -> void:
	var was := alive
	stall = a[-1]; lv = a[-2][0]; uid = a[-2][2]; jarred = a[-2][3]
	if a[-2][1] != (down > 0): down = 9.0 if a[-2][1] else 0.0; main.pals.stars(self, down > 0)
	home = a[2]; tame = a[4]; called = a[5]; stay = a[6]; trust = a[7]
	if a[8] < hp - 0.6: flash = 0.25
	hp = a[8]; mood = a[9]; who = a[10]; gone_day = a[11]; iced = a[13]; still = maxf(still, 1.0) if a[12] else 0.0
	if mood != "calm": mood_t = maxf(mood_t, 6.0)
	if self is Wild and a.size() > 25:
		var w: Wild = self
		w.id = a[14]; w.chore = a[15]; w.sack = a[16]; w.much = a[18]; w.able = a[20]; w.kept = a[21]; w.ring = a[22]; w.off = a[23]; w.depth = a[24]
		if w.loot != a[17]: w.loot = a[17]; w.carry_look()
	if was and not a[3]:
		if not jarred: go_limp()
		alive = false; visible = false
	elif not was and a[3]: alive = true; visible = true
func pose() -> PackedFloat32Array: # how it holds itself right now
	var out := PackedFloat32Array()
	for n in [body, head]: for q in [n.position, n.rotation, n.scale]: out.append(q.x); out.append(q.y); out.append(q.z)
	for n in limbs: for q in [n.position, n.rotation]: out.append(q.x); out.append(q.y); out.append(q.z)
	return out
func put_pose(a: PackedFloat32Array, k: float) -> void:
	if a.size() != 18 + limbs.size() * 6: return
	var i := 0
	for n in [body, head]:
		n.position = n.position.lerp(Vector3(a[i], a[i + 1], a[i + 2]), k)
		n.rotation = Vector3(lerp_angle(n.rotation.x, a[i + 3], k), lerp_angle(n.rotation.y, a[i + 4], k), lerp_angle(n.rotation.z, a[i + 5], k)); n.scale = n.scale.lerp(Vector3(a[i + 6], a[i + 7], a[i + 8]), k); i += 9
	for n in limbs:
		n.position = n.position.lerp(Vector3(a[i], a[i + 1], a[i + 2]), k); n.rotation = Vector3(lerp_angle(n.rotation.x, a[i + 3], k), lerp_angle(n.rotation.y, a[i + 4], k), lerp_angle(n.rotation.z, a[i + 5], k)); i += 6

func lamp() -> Array: return []
func kept_() -> bool: return self is Wild and self.kept
func setup(m: Node, k: String, variant: int, at: Vector3) -> void:
	main = m; kind = k; v = variant; hp = HP[k]; home = at; goal = at; position = at; talk = randf_range(8, 40)
	add_child(body); body.add_child(head); shapes(); rotation.y = randf() * TAU
func mid() -> Vector3: return global_position + Vector3(0, MID[kind], 0)
func limb(at: Vector3, g: Geo, opts := {}, on: Node3D = body) -> Node3D:
	var n := Node3D.new()
	n.position = at; on.add_child(n); Kit.show_mesh(g.mesh(opts), n); limbs.append(n)
	return n

# ---------- what they look like ----------
func shapes() -> void:
	match kind:
		"thig":
			var g := Geo.new()
			g.ball("pighide", Vector3(0, 0.56, 0.05), Vector3(0.36, 0.33, 0.56), 6, 8, 0.04, v + 2, 2.0)
			var r := RandomNumberGenerator.new()
			r.seed = 5 + v
			for i in 5: # thorns, row by row along the back and down the sides
				for j in 6 - (i % 2):
					var a := (j - (5 - (i % 2)) / 2.0) * 0.46
					var z := -0.3 + i * 0.18
					var s := sqrt(maxf(1.0 - pow((z - 0.05) / 0.56, 2.0), 0.1))
					var o := Vector3(sin(a) * 0.35 * s, 0.56 + cos(a) * 0.32 * s, z)
					var out := (Vector3(sin(a), cos(a), 0.45) + Vector3(0, 0, 0.1 * i)).normalized()
					var l := r.randf_range(0.2, 0.34) * (1.15 - absf(a) * 0.3)
					g.tube("teeth", [o - out * 0.05, o + out * l * 0.5, o + out * l + Vector3(0, 0, 0.04)], [0.05, 0.034, 0.002], 4, 1, Color(0.52, 0.36, 0.36) if (i + j) % 2 else Color(0.4, 0.27, 0.3))
			g.tube("pighide", [Vector3(0, 0.66, 0.58), Vector3(0.05, 0.74, 0.66), Vector3(-0.03, 0.78, 0.7), Vector3(0.02, 0.86, 0.68)], [0.035, 0.03, 0.025, 0.01], 4)
			Kit.show_mesh(g.mesh(), body)
			var h := Geo.new()
			h.ball("pighide", Vector3(0, 0.02, -0.12), Vector3(0.25, 0.24, 0.27), 5, 7, 0.03, 3, 1.4)
			h.tube("pighide", [Vector3(0, -0.04, -0.3), Vector3(0, -0.05, -0.46)], [0.125, 0.115], 7, 0.4, Color(1.05, 0.9, 0.9)); h.ball("pighide", Vector3(0, -0.05, -0.455), Vector3(0.115, 0.105, 0.03), 4, 7, 0, 1, 1, Color(1.1, 0.8, 0.8))
			for s in [-1.0, 1.0]:
				h.ball("white", Vector3(s * 0.045, -0.05, -0.487), Vector3(0.022, 0.032, 0.012), 3, 5, 0, 1, 1, Color(0.12, 0.04, 0.05)); h.ball("white", Vector3(s * 0.15, 0.08, -0.315), Vector3(0.042, 0.048, 0.03), 3, 6, 0, 1, 1, Color(0.05, 0.03, 0.04)); h.ball("white", Vector3(s * 0.14, 0.095, -0.343), Vector3(0.012, 0.012, 0.01), 2, 4)
				h.tri("pighide", Vector3(s * 0.08, 0.2, -0.1), Vector3(s * 0.24, 0.13, -0.06), Vector3(s * 0.25, 0.32, -0.24), Vector2.ZERO, Vector2(1, 0), Vector2(0.5, 1), Vector3(0, 0, 9), Color(0.9, 0.75, 0.75))
				h.tube("teeth", [Vector3(s * 0.1, -0.12, -0.36), Vector3(s * 0.17, -0.1, -0.43), Vector3(s * 0.18, 0.0, -0.45)], [0.025, 0.018, 0.002], 4)
			for i in 3: h.tube("teeth", [Vector3((i - 1) * 0.09, 0.19, -0.08), Vector3((i - 1) * 0.13, 0.38, 0.03)], [0.035, 0.002], 4, 1, Color(0.45, 0.3, 0.32))
			head.position = Vector3(0, 0.62, -0.46); Kit.show_mesh(h.mesh(), head)
			for i in 4:
				var l := Geo.new()
				l.tube("pighide", [Vector3(0, 0.08, 0), Vector3(0, -0.2, 0)], [0.1, 0.065], 5, 0.6); l.tube("white", [Vector3(0, -0.2, 0), Vector3(0, -0.3, -0.01)], [0.07, 0.075], 5, 1, Color(0.2, 0.14, 0.14))
				limb(Vector3(-0.2 if i % 2 else 0.2, 0.3, -0.27 if i < 2 else 0.36), l)
		"bigfoot":
			var g := Geo.new()
			g.ball("fur", Vector3(0, 1.65, 0), Vector3(0.62, 0.68, 0.42), 6, 9, 0.07, 3, 2.5); g.ball("fur", Vector3(0, 1.12, 0.02), Vector3(0.5, 0.46, 0.38), 5, 8, 0.07, 5, 2.0, Color(0.88, 0.88, 0.88))
			for i in 22: # shaggy hems
				var a := TAU * i / 11.0 + (0.28 if i > 10 else 0.0)
				var y := 1.0 if i > 10 else 1.55
				var w := Vector3(cos(a) * (0.5 if i > 10 else 0.62), y, sin(a) * (0.36 if i > 10 else 0.42))
				var side := Vector3(-sin(a), 0, cos(a)) * 0.13
				g.tri("fur", w - side, w + side, w * Vector3(1.05, 1, 1.05) - Vector3(0, 0.34, 0), Vector2(0, 0), Vector2(0.5, 0), Vector2(0.25, 1), Vector3(0, y, 0), Color(0.8, 0.78, 0.76))
			g.ball("skin", Vector3(0, 1.74, -0.33), Vector3(0.36, 0.3, 0.12), 4, 7, 0.04, 2, 1, Color(0.34, 0.24, 0.2))
			Kit.show_mesh(g.mesh(), body)
			var h := Geo.new()
			h.ball("fur", Vector3(0, 0.12, 0.02), Vector3(0.29, 0.38, 0.31), 6, 8, 0.05, 7, 1.6); h.ball("fur", Vector3(0, 0.42, 0.08), Vector3(0.17, 0.17, 0.19), 4, 6, 0.08, 7, 1) # the pointed crown
			h.ball("skin", Vector3(0, 0.04, -0.2), Vector3(0.21, 0.24, 0.13), 5, 7, 0.02, 2, 1, Color(0.4, 0.29, 0.24)); h.ball("skin", Vector3(0, -0.08, -0.25), Vector3(0.17, 0.12, 0.12), 4, 7, 0, 2, 1, Color(0.45, 0.33, 0.27))
			h.tube("fur", [Vector3(-0.23, 0.17, -0.24), Vector3(0, 0.15, -0.35), Vector3(0.23, 0.17, -0.24)], [0.05, 0.062, 0.05], 5, 1, Color(0.7, 0.7, 0.7))
			h.ball("skin", Vector3(0, 0.02, -0.35), Vector3(0.062, 0.055, 0.05), 3, 6, 0, 1, 1, Color(0.3, 0.2, 0.17)); h.tube("white", [Vector3(-0.1, -0.12, -0.345), Vector3(0, -0.1, -0.372), Vector3(0.1, -0.12, -0.345)], [0.008, 0.012, 0.008], 4, 1, Color(0.1, 0.05, 0.05))
			for s in [-1.0, 1.0]:
				h.ball("white", Vector3(s * 0.095, 0.085, -0.312), Vector3(0.042, 0.034, 0.025), 3, 6, 0, 1, 1, Color(0.9, 0.86, 0.78)); h.ball("white", Vector3(s * 0.09, 0.083, -0.333), Vector3(0.021, 0.024, 0.014), 3, 5, 0, 1, 1, Color(0.12, 0.06, 0.03))
				for k in 3: h.tri("fur", Vector3(s * 0.2, -0.02 - k * 0.07, -0.16), Vector3(s * 0.25, 0.02 - k * 0.05, 0.0), Vector3(s * (0.2 - k * 0.05), -0.36 - k * 0.03, -0.2), Vector2.ZERO, Vector2(0.4, 0), Vector2(0.2, 1), Vector3(0, 0.1, 0), Color(0.9, 0.88, 0.86))
			for k in 5: h.tri("fur", Vector3(-0.15 + k * 0.06, -0.16, -0.27), Vector3(-0.09 + k * 0.06, -0.16, -0.27), Vector3(-0.12 + k * 0.06, -0.36 - 0.05 * (2 - absi(k - 2)), -0.26), Vector2.ZERO, Vector2(0.3, 0), Vector2(0.15, 1), Vector3(0, 0, 0.2))
			head.position = Vector3(0, 2.2, -0.14); Kit.show_mesh(h.mesh(), head)
			for s in [-1.0, 1.0]: # arms, nearly to the knees
				var a := Geo.new()
				a.tube("fur", [Vector3(0, 0.12, 0), Vector3(s * 0.1, -0.5, 0.02), Vector3(s * 0.08, -1.08, -0.1)], [0.22, 0.17, 0.12], 6, 2, Color(0.95, 0.95, 0.95)); a.ball("skin", Vector3(s * 0.08, -1.2, -0.12), Vector3(0.1, 0.15, 0.11), 4, 6, 0, 1, 1, Color(0.36, 0.26, 0.22))
				for k in 6: a.tri("fur", Vector3(s * 0.1 - 0.13, -0.3 - k * 0.13, 0.06), Vector3(s * 0.1 + 0.13, -0.3 - k * 0.13, 0.06), Vector3(s * 0.12, -0.62 - k * 0.12, 0.16), Vector2.ZERO, Vector2(0.4, 0), Vector2(0.2, 1), Vector3(0, -0.5, -1), Color(0.8, 0.8, 0.8))
				limb(Vector3(s * 0.62, 1.98, 0), a)
			for s in [-1.0, 1.0]:
				var l := Geo.new()
				l.tube("fur", [Vector3(0, 0.1, 0), Vector3(s * 0.03, -0.45, -0.05), Vector3(0, -0.86, 0.03)], [0.27, 0.2, 0.15], 6, 2, Color(0.85, 0.85, 0.85)); l.ball("skin", Vector3(0, -0.9, -0.14), Vector3(0.15, 0.09, 0.32), 4, 7, 0, 1, 1, Color(0.34, 0.25, 0.2)) # there they are
				for k in 5: l.ball("skin", Vector3(-0.11 + k * 0.055, -0.93, -0.45 + absf(k - 2) * 0.012), Vector3(0.032, 0.04, 0.045), 3, 5, 0, 1, 1, Color(0.42, 0.31, 0.26))
				limb(Vector3(s * 0.25, 0.98, 0), l)
		"fairy":
			var c: Array = FAY[v % FAY.size()]
			var g := Geo.new()
			var sk := Color("f2c9a4") if v % 2 else Color("a8724e")
			g.tube("skin", [Vector3(0, 0.06, 0), Vector3(0, -0.1, 0)], [0.035, 0.045], 5, 1, sk)
			for i in 7: # a skirt of petals
				var a := TAU * i / 7.0
				var b := TAU * (i + 1) / 7.0
				g.tri("cloth", Vector3(cos(a), 0, sin(a)) * 0.045 + Vector3(0, -0.02, 0), Vector3(cos(b), 0, sin(b)) * 0.045 + Vector3(0, -0.02, 0), Vector3(cos((a + b) / 2), 0, sin((a + b) / 2)) * 0.13 + Vector3(0, -0.2, 0), Vector2.ZERO, Vector2(1, 0), Vector2(0.5, 1), Vector3(0, 0, 0), Color(c[1]) * (1.0 if i % 2 else 0.82))
			g.tube("cloth", [Vector3(0, 0.05, 0), Vector3(0, -0.04, 0)], [0.043, 0.047], 6, 1, Color(c[1]))
			for s in [-1.0, 1.0]:
				g.tube("skin", [Vector3(s * 0.03, -0.12, 0), Vector3(s * 0.035, -0.24, 0.03), Vector3(s * 0.03, -0.36, 0.07)], [0.022, 0.017, 0.01], 4, 1, sk); g.tube("skin", [Vector3(s * 0.045, 0.045, 0), Vector3(s * 0.11, -0.04, -0.03), Vector3(s * 0.13, -0.12, -0.08)], [0.015, 0.012, 0.01], 4, 1, sk)
			Kit.show_mesh(g.mesh({"glow": 0.35}), body)
			var h := Geo.new()
			h.ball("skin", Vector3(0, 0.05, 0), Vector3(0.082, 0.085, 0.078), 5, 7, 0, 1, 1, sk)
			for s in [-1.0, 1.0]: h.ball("white", Vector3(s * 0.032, 0.05, -0.07), Vector3(0.016, 0.022, 0.012), 3, 5, 0, 1, 1, Color(0.06, 0.05, 0.12)); h.tube("skin", [Vector3(s * 0.07, 0.05, 0), Vector3(s * 0.14, 0.1, 0.03)], [0.02, 0.002], 4, 1, sk)
			h.ball("hair", Vector3(0, 0.085, 0.02), Vector3(0.094, 0.082, 0.09), 4, 7, 0.06, v, 1, Color(c[0]))
			for i in 5: h.tube("hair", [Vector3((i - 2) * 0.025, 0.14, 0.02), Vector3((i - 2) * 0.05, 0.24 - absf(i - 2) * 0.025, 0.05), Vector3((i - 2) * 0.09, 0.27 - absf(i - 2) * 0.05, 0.12)], [0.03, 0.022, 0.002], 4, 1, Color(c[0]) * 1.1) # hair blown straight up
			head.position = Vector3(0, 0.1, 0); Kit.show_mesh(h.mesh({"glow": 0.35}), head)
			for i in 4: # dragonfly wings
				var s := -1.0 if i % 2 else 1.0
				var up := i < 2
				var w := Geo.new()
				var tip := Vector3(s * 0.34, 0.2 if up else -0.12, 0.03)
				var side := Vector3(0.035 * s, 0.075, 0)
				w.quad("fwing", side * 0.2, tip * 0.55 + side, tip, tip * 0.6 - side, Vector3(0, 0, -9))
				limb(Vector3(s * 0.015, 0.02, 0.045), w, {"glow": 0.7, "tint": Color(c[0]).lerp(Color.WHITE, 0.6)})
			var sp := Kit.sprite("spark", 0.2, 1.0)
			sp.material_override = Kit.mat("spark", {"bill": 1.0, "glow": 1.0, "tint": Color(c[0]).lerp(Color.WHITE, 0.4)}); sp.position = Vector3(0, -0.05, 0.12); body.add_child(sp); body.scale = Vector3.ONE * 0.8
		"goohawk":
			var o := {"goo": 1.0, "glow": 0.22, "tint": GOO[v]}
			var deep := {"glow": 0.12, "tint": GOO[v].darkened(0.35)}
			var g := Geo.new()
			g.tube("goo", [Vector3(0, 0.14, 0.05), Vector3(0, 0.22, 0.05), Vector3(0, 0.42, 0.0), Vector3(0, 0.6, -0.04), Vector3(0, 0.7, -0.05)], [0.07, 0.17, 0.2, 0.15, 0.1], 8, 1.4)
			g.tube("goo", [Vector3(0, 0.26, 0.14), Vector3(0, 0.08, 0.34), Vector3(0, -0.12, 0.52)], [0.1, 0.075, 0.03], 5, 1.0, Color(0.85, 0.85, 0.85))
			for i in 4: g.ball("goo", Vector3(-0.12 + i * 0.08, 0.13 - 0.04 * (i % 2), 0.02 + 0.05 * (i % 3)), Vector3(0.035, 0.07 + 0.03 * (i % 2), 0.035), 4, 5) # drips
			Kit.show_mesh(g.mesh(o), body)
			var core := Geo.new() # something darker floats inside
			core.ball("goo", Vector3(0.02, 0.4, 0.01), Vector3(0.08, 0.1, 0.08), 4, 6)
			for s in [-1.0, 1.0]:
				core.tube("goo", [Vector3(s * 0.07, 0.17, 0.02), Vector3(s * 0.08, 0.05, 0.0), Vector3(s * 0.08, 0.02, -0.1)], [0.028, 0.02, 0.012], 4); core.tube("goo", [Vector3(s * 0.08, 0.03, 0.0), Vector3(s * 0.13, 0.02, -0.07)], [0.018, 0.01], 4)
			Kit.show_mesh(core.mesh(deep), body)
			var h := Geo.new()
			h.ball("goo", Vector3(0, 0.08, 0), Vector3(0.155, 0.15, 0.165), 5, 8, 0, 1, 1.2)
			for i in 4: h.tube("goo", [Vector3(0, 0.19 - i * 0.03, -0.02 + i * 0.045), Vector3(0, 0.33 - i * 0.05, 0.06 + i * 0.06), Vector3(0, 0.34 - i * 0.06, 0.14 + i * 0.05)], [0.045, 0.035, 0.012], 5) # crest
			Kit.show_mesh(h.mesh(o), head)
			var e := Geo.new()
			e.tube("goo", [Vector3(0, 0.09, -0.13), Vector3(0, 0.1, -0.24), Vector3(0, 0.03, -0.31), Vector3(0, -0.06, -0.29)], [0.08, 0.068, 0.04, 0.004], 6, 1); e.tube("goo", [Vector3(0, 0.0, -0.13), Vector3(0, -0.015, -0.22)], [0.05, 0.02], 5, 1, Color(0.8, 0.8, 0.8))
			Kit.show_mesh(e.mesh(deep), head)
			var y := Geo.new()
			for s in [-1.0, 1.0]: y.ball("white", Vector3(s * 0.115, 0.115, -0.075), Vector3(0.042, 0.052, 0.045), 4, 7); y.ball("white", Vector3(s * 0.142, 0.115, -0.092), Vector3(0.02, 0.028, 0.026), 3, 6, 0, 1, 1, Color(0.03, 0.03, 0.05))
			Kit.show_mesh(y.mesh({"glow": 0.3}), head); head.position = Vector3(0, 0.7, -0.05)
			for s in [-1.0, 1.0]:
				var w := Geo.new()
				for k in 4: # long flat feathers of slime
					var a := Vector3(s * (0.2 + k * 0.13), -0.03 - k * 0.01, 0.0)
					w.quad("goo", Vector3(s * k * 0.13, 0.02, -0.08), a + Vector3(s * 0.08, 0, -0.1 + k * 0.02), a + Vector3(s * 0.06, -0.02, 0.32 - k * 0.05), Vector3(s * k * 0.13, 0, 0.26), Vector3(0, -9, 0), Vector2.ONE, Color.WHITE * (1.0 - k * 0.07))
				w.ball("goo", Vector3(s * 0.1, 0, 0), Vector3(0.14, 0.045, 0.1), 3, 6)
				limb(Vector3(s * 0.15, 0.55, 0), w, o)

# ---------- being hit ----------
func hit_by(cam: Camera3D, far: float) -> bool:
	if not alive or tame or jarred or stall != Vector3.INF: return false
	var to := mid() - cam.global_position
	var along := to.dot(-cam.global_basis.z)
	return along > 0 and along < far + SIZE[kind] and (to + cam.global_basis.z * along).length() < SIZE[kind] + 0.12 + along * 0.03
func go_limp() -> void: # it falls the way you hit it
	var away: Vector3 = (mid() - main.player.position) * Vector3(1, 0, 1)
	Limp.drop(main, self, away.normalized() * (3.2 if SIZE[kind] < 0.9 else 1.9) + push * 0.55 + Vector3(0, 2.6 if SIZE[kind] < 0.9 else 1.4, 0))
func shove(w: Vector3) -> void: main.net.take_over(self); push = w * (0.35 if kind == "bigfoot" else 1.0)
func hurt(n: float) -> void:
	if not alive or tame or jarred or stall != Vector3.INF or down > 0 and not main.pals.finish(self): return
	main.net.take_over(self)
	n = main.pals.land(self, n * main.pals.might() * (1.25 if main.hobby.drawn.has(kind) else 1.0)); hp -= n; flash = 0.25; mood = "angry"; mood_t = 12.0; think = 0.0
	if still > 0 and not iced: still = 0.0 # that woke it
	main.magic.burst(mid(), GOO[v] if kind == "goohawk" else (Color(FAY[v % 5][0]) if kind == "fairy" else Color(0.8, 0.6, 0.45)), 7, 2.5)
	match kind:
		"fairy": Kit.sfx("twinkle", -2, 0.8, mid(), main.player.position); main.herd.rally(self, 12.0)
		"thig": Kit.sfx("squeal", -2, 1.0, mid(), main.player.position); main.herd.rally(self, 9.0)
		"bigfoot":
			Kit.sfx("roar", 4, 1.0, mid(), main.player.position)
			if hp < 80: mood = "flee"; mood_t = 14.0; hp = maxf(hp, 20.0) # nobody ever catches Bigfoot
		"goohawk": Kit.sfx("squawk", 0, 1.0, mid(), main.player.position); mood = "angry" if main.pals.by or randf() < 0.6 else "flee"; mood_t = 10.0; trust = 0
	if hp <= 0 and main.pals.floor_(self): return
	if hp <= 0:
		go_limp(); alive = false; visible = false; gone_day = main.days; main.magic.burst(mid(), Color.WHITE if kind == "fairy" else (GOO[v] if kind == "goohawk" else Color(0.9, 0.7, 0.6)), 22, 4.0)
		if kind == "fairy": main.drop("fairydust", mid())
		if kind == "thig":
			for i in 2: main.drop("thorn", mid() + Vector3(i * 0.3, 0.2, 0))
		if kind == "goohawk": Kit.sfx("squelch", 2, 0.8, mid(), main.player.position)

# ---------- every frame ----------
var spare := 0.0
func _process(dt: float) -> void:
	if far and main: main.net.puppet(self, dt); return
	if not main or not main.mode in ["play", "panel", "notes", "cauldron", "name", "store", "dead"] and not (main.net.on and not main.stopped()): return
	var p: Player = main.player
	if uid != "": main.pals.run(self, dt); return
	if not alive:
		if main.days > gone_day and home.distance_to(p.position) > 45: alive = true; jarred = false; visible = true; hp = main.pals.top(self); mood = "calm"; position = home
		return
	if jarred: return
	var d := global_position.distance_to(p.position)
	visible = d < 105
	if d > 85 and not tame and kind != "bigfoot": return
	spare += dt
	if d > 35 and not tame and mood == "calm" and push.length_squared() < 0.01 and (Engine.get_process_frames() + get_index()) % 3: return # far off and at peace: every third frame is plenty
	dt = spare; spare = 0.0
	t += dt; mood_t -= dt; think -= dt; bite -= dt; talk -= dt; flash -= dt; blocked -= dt; detour -= dt; chew -= dt
	if mood_t <= 0 and mood != "calm": mood = "calm"; think = 0
	if mood == "calm" and down <= 0: hp = minf(hp + dt * 2, main.pals.top(self))
	if mood == "angry" and (main.safe or main.feel("shade") or main.mode == "dead"): mood = "calm"
	push = push.lerp(Vector3.ZERO, 1.0 - exp(-dt * 3))
	if stall != Vector3.INF: main.stable.tend(self, dt, p, d); return
	if down > 0: main.pals.lie(self, dt); return
	if still > 0 and not tame:
		still -= dt; pace = 0.0
		if grounded(): settle(dt); body.rotation.z = lerpf(body.rotation.z, 0.0 if iced else sin(t * 1.5) * 0.06, 1.0 - exp(-dt * 6))
		apart(); return
	if dread > 0 and not tame: dread -= dt; be_afraid(p)
	if not tame and Moves.LIST.has(kind) and (act or grudge_t > 0 and mood != "flee" or mood == "angry" and kind != "lion"):
		main.pals.brawl(self, dt)
		if not act or act.get("solid", true): apart()
		if not act: body.scale = Vector3.ONE * (1.0 + maxf(flash, 0) * 0.5)
		return
	call(kind, dt, p, d)
	if d < 60: apart()
	if self is Wild and flash <= 0: return # some of them breathe with it
	body.scale = (Vector3.ONE * 0.8 if kind == "fairy" else Vector3.ONE) * (1.0 + maxf(flash, 0) * 0.5)

const ROOM := {"lili": 0.6, "sporetail": 0.7, "teenster": 0.75, "eagle": 0.5, "fairy": 0.2, "bigfoot": 0.8, "thig": 0.55, "goohawk": 0.52, "crab": 0.25, "elk": 0.85, "lion": 0.75, "gnome": 0.32, "troll": 0.95, "shroomie": 0.36, "porcubean": 0.4, "yeti": 0.9, "wiztrap": 1.0, "angler": 0.8, "snake": 0.5, "shark": 1.3, "squid": 1.2, "blobfish": 0.5, "sunfish": 0.2, "fish": 0.25, "tropic": 0.18, "seahorse": 0.2, "goblin": 0.38}
const SCHOOL := ["fish", "sunfish", "tropic"] # each has its own place in the school, so they never meet
func grounded() -> bool: return not kind in ["fairy", "goohawk"] and not (kind == "eagle" and flying) and not (self is Wild and kind in Wild.WET)
func apart() -> void: # nobody walks or flies through anybody
	if kind in SCHOOL or jarred: return
	var still: bool = kind == "goohawk" and not flying or kind == "wiztrap" or main.mount == self
	for o in main.herd.all:
		if o == self or absf(o.position.x - position.x) > 2.7 or o.kind in SCHOOL or not o.alive or not o.visible or o.jarred: continue
		var gap: float = ROOM[kind] + ROOM[o.kind]
		var way: Vector3 = mid() - o.mid()
		var d := way.length()
		if d >= gap: continue
		if still: # the one that moves makes way. If both sit, one of them leaves
			if kind == "goohawk" and o.kind == "goohawk" and not o.flying and get_index() > o.get_index() and d < gap * 0.8: scatter()
			continue
		if d < 0.02: way = Vector3(cos(get_index() * 2.4), 0.2, sin(get_index() * 2.4)); d = way.length()
		if grounded(): way.y = 0
		var step := way.normalized() * (gap - d) * (0.5 if (o.kind != "goohawk" or o.flying) and o.kind != "wiztrap" else 1.0)
		if not kind in ["fairy", "goohawk"] and bad(position + step): continue
		position += step
		if not grounded(): vel += step * 6.0
func turn_to(way: Vector3, dt: float, quick := 6.0) -> void:
	if Vector2(way.x, way.z).length() > 0.02: rotation.y = lerp_angle(rotation.y, atan2(-way.x, -way.z), 1.0 - exp(-dt * quick))
func bad(q: Vector3) -> bool: return main.land.y(q.x, q.z) < 0.75 or main.arts.in_dome(q) or main.build.room_at(q) >= 0 or main.sites.inside(q) or not main.nature.pool_at(q, 0.5).is_empty()
func walk(to: Vector3, speed: float, dt: float) -> bool: # true when it got there
	var way := (to - position) * Vector3(1, 0, 1)
	if way.length() < 0.5: pace = lerpf(pace, 0.0, 1.0 - exp(-dt * 8)); settle(dt); return true
	way = way.normalized()
	if detour > 0: way = way.rotated(Vector3.UP, 1.25 if int(home.x) % 2 else -1.25)
	if blocked <= 0:
		blocked = 0.2
		var r: float = SIZE[kind]
		if main.ray(mid(), mid() + way * (1.0 + r), 2 | 4) or bad(position + way * (0.8 + r)):
			if detour > 0: think = 0; pace = 0.0; detour = 0; settle(dt); return true # boxed in: choose somewhere else
			detour = 0.7
	var step := way * speed * hurry + push * Vector3(1, 0, 1)
	var next := position + step * dt
	if main.yard.fenced(position, next, minf(SIZE[kind] * 0.6, 0.7)):
		if blocked > 0.15 or detour <= 0: think = 0.0
		pace = lerpf(pace, 0.0, 1.0 - exp(-dt * 8)); settle(dt); return true
	if not bad(next) or bad(position): position = next
	pace = lerpf(pace, speed * hurry, 1.0 - exp(-dt * 6)); settle(dt); turn_to(way, dt)
	return false
func settle(dt: float) -> void: position.y = lerpf(position.y, main.land.y(position.x, position.z), 1.0 - exp(-dt * 14))
func stroll(r: float) -> void: # somewhere new near home
	for i in 8:
		var q := home + Vector3(randf_range(-r, r), 0, randf_range(-r, r))
		if not bad(q): goal = Vector3(q.x, main.land.y(q.x, q.z), q.z); return
	goal = position

func thig(dt: float, p: Player, d: float) -> void:
	var arrived := true
	if mood == "angry":
		walk(p.position, 6.0, dt)
		if d < 1.5 and bite <= 0:
			bite = 1.6; main.damage(9); p.velocity += (p.position - position).normalized() * 7 + Vector3(0, 2.5, 0); push = (position - p.position).normalized() * 6; Kit.sfx("oink", 0, 1.2)
	else:
		if think <= 0: think = randf_range(4, 11); stroll(9.0)
		arrived = walk(goal, 1.3, dt)
		if d < 1.0 and bite <= 0 and p.velocity.length() > 0.8: # thorns
			bite = 1.4; main.damage(4); p.velocity += (p.position - position).normalized() * 5; main.say("Thorns"); Kit.sfx("oink", 0, 1.3)
	if talk <= 0: talk = randf_range(7, 20); Kit.sfx("oink", -4, randf_range(0.85, 1.15), position, p.position)
	head.rotation.x = lerpf(head.rotation.x, (-0.55 + sin(t * 5) * 0.12) if arrived and mood == "calm" and fmod(t, 9.0) < 6 else (-0.25 if mood == "angry" else 0.0), 1.0 - exp(-dt * 5))
	var sw := sin(t * (9 if pace < 3 else 17)) * clampf(pace / 2.0, 0, 1) * 0.6
	for i in 4: limbs[i].rotation.x = sw * (1 if i in [0, 3] else -1)
	body.position.y = absf(sw) * 0.05

func bigfoot(dt: float, p: Player, d: float) -> void:
	var speed := 1.7
	var watching := false
	if not main.feel("shade") and mood == "calm" and d < 17: # too close. Off he goes
		mood = "flee"; mood_t = 9.0; think = 0
		if talk <= 0: talk = 25; Kit.sfx("howl", 6, 0.8, position, p.position)
	match mood:
		"angry":
			speed = 5.4; walk(p.position, speed, dt)
			if d < 2.4 and bite <= 0: bite = 1.9; main.damage(20); p.velocity += (p.position - position).normalized() * 12 + Vector3(0, 5, 0); Kit.sfx("roar", 0, 1.2)
		"flee":
			if think <= 0:
				think = 1.5; var away := ((position - p.position) * Vector3(1, 0, 1)).normalized()
				for i in 9:
					goal = position + away.rotated(Vector3.UP, [0, 0.5, -0.5, 1.0, -1.0, 1.6, -1.6, 2.3, -2.3][i]) * 18
					if not bad(goal) and not bad(position.lerp(goal, 0.5)): break
			walk(goal, 7.4, dt)
			if mood_t < 0.5: home = position
		_:
			if d < 48 and not main.feel("shade"): # stands very still and looks at you
				stare += dt
				if stare > 14: think = 0; stare = -20
			if stare > 0 and d < 48: watching = true; pace = lerpf(pace, 0, 1.0 - exp(-dt * 6)); settle(dt); turn_to(p.position - position, dt, 3)
			else:
				if think <= 0: think = randf_range(9, 20); stroll(26.0)
				walk(goal, speed, dt); stare += dt * 0.5
	if talk <= 0: talk = randf_range(45, 90); Kit.sfx("howl", 8, 0.75, position, p.position)
	var look := p.position + Vector3(0, 1.5, 0) - (position + Vector3(0, 2.3, 0))
	var a := clampf(wrapf(atan2(-look.x, -look.z) - rotation.y, -PI, PI), -1.1, 1.1) if d < 48 else 0.0
	head.rotation.y = lerpf(head.rotation.y, a, 1.0 - exp(-dt * 4))
	var sw := sin(t * (3.6 + pace * 0.9)) * clampf(pace / 1.6, 0, 1) * (0.55 + pace * 0.04)
	limbs[0].rotation = Vector3(-sw, 0, -0.05); limbs[1].rotation = Vector3(sw, 0, 0.05); limbs[2].rotation.x = sw; limbs[3].rotation.x = -sw
	if mood == "angry" and d < 3.5: limbs[0].rotation.x = 2.2 + sin(t * 9) * 0.6; limbs[1].rotation.x = 2.2 - sin(t * 9) * 0.6
	body.rotation.x = -0.12 - pace * 0.02; body.position.y = absf(sw) * 0.06 + sin(t * 1.4) * 0.012
	if pace > 0.8: main.herd.footprint(self, dt * pace)

func fairy(dt: float, p: Player, d: float) -> void:
	var eye := p.cam.global_position
	if mood == "angry":
		if think <= 0: think = randf_range(0.5, 1.1); goal = eye + Vector3(randf_range(-1, 1), randf_range(0.1, 0.5), randf_range(-1, 1)).normalized() * randf_range(4, 6)
		if bite <= 0 and d < 13: bite = randf_range(1.3, 2.2); main.herd.zap(self, eye - Vector3(0, 0.35, 0))
	elif think <= 0:
		think = randf_range(0.4, 1.7)
		if d < 9 and not main.safe and not main.feel("shade") and fmod(t, 24.0) < 13: goal = eye + Vector3(randf_range(-1, 1), randf_range(-0.1, 0.4), randf_range(-1, 1)).normalized() * randf_range(2.2, 3.6) # curious about you
		else: goal = home + Vector3(randf_range(-4, 4), randf_range(0.8, 2.8), randf_range(-4, 4))
	var ground: float = maxf(main.land.y(position.x, position.z), 0)
	goal.y = maxf(goal.y, maxf(main.land.y(goal.x, goal.z), 0) + 0.7)
	if main.build.room_at(goal) >= 0: goal = home + Vector3(0, 1.5, 0)
	vel += ((goal - position) * 5.0 - vel * 2.6) * dt # quick little darts that overshoot
	vel = vel.limit_length(7.0); position += (vel + push) * dt
	if position.y < ground + 0.45: position.y = ground + 0.45; vel.y = absf(vel.y)
	turn_to(eye - position if d < 9 else vel, dt, 8)
	body.rotation = Vector3(clampf(-vel.length() * 0.1, -0.7, 0), 0, sin(t * 3) * 0.12); body.position.y = sin(t * 4.3) * 0.05
	for i in 4: limbs[i].rotation.y = (sin(t * 62 + i) * 0.75 + 0.2) * (1 if i % 2 else -1)
	if d < 34 and randf() < dt * 7: main.magic.burst(position - Vector3(0, 0.15, 0), Color(FAY[v % 5][0]).lerp(Color.WHITE, 0.35), 1, 0.35, "spark", 0.1)
	if talk <= 0: talk = randf_range(9, 24); Kit.sfx("twinkle", -8, randf_range(0.9, 1.25), position, p.position)

# ---------- Goohawk ----------
func say(id: String) -> void:
	talk = randf_range(30, 80) if tame else randf_range(24, 55)
	if kind != "goohawk": Kit.sfx("oink" if kind == "thig" else "twinkle", 0, 1.2, position, main.player.position); return
	Kit.sfx("gv_" + id if LINES.has(id) else "squawk", 3 if LINES.has(id) else -4, 1.0 if LINES.has(id) else 1.25, position, main.player.position)
	if position.distance_to(main.player.position) < 26: main.hud.speak(self, LINES.get(id, Kit.SPELLS[id][0] + "!" if Kit.SPELLS.has(id) else "?"))
	head.rotation.z = randf_range(-0.35, 0.35)
func title() -> String: return called if called != "" else kind.capitalize()
func hop_to(q: Vector3) -> void: goal = q; flying = true; perched = Vector3.INF; grip = 0.4; Kit.sfx("flap", -6, 1.0, position, main.player.position)
func spot() -> Vector3: # a branch, a boulder or the ground, not far from home, and nobody else's
	var near: Array = main.nature.near(home, 26.0).filter(func(x): return x.gone < 0 and x.k in ["blueapple", "rock"] and not x.get("busy", false))
	near.shuffle()
	if randf() < 0.72:
		for x in near:
			var q := seat_on(x)
			if q.distance_to(position) > 1.5 and not main.herd.taken(q, self): return q
	for i in 6:
		stroll(12.0)
		if not main.herd.taken(goal, self) and not main.nature.near(goal, 1.3).any(func(x): return x.gone < 0 and Nature.big(x.k)): break
	return goal
func seat_on(x: Dictionary) -> Vector3: return main.nature.perch(x) if x.k == "blueapple" else x.p + Vector3(0, 1.22 * x.s, 0)
func held_up() -> bool: # is there still anything under those feet?
	for x in main.nature.near(position, 3.0):
		if x.k == "blueapple" and x.gone < 0 and not x.get("busy", false) and seat_on(x).distance_to(position) < 0.35: return true
	for q in main.build.things:
		if q.kind == "perch" and (q.p + Vector3(0, 1.26, 0)).distance_to(position) < 0.35 and not (main.magic.held and is_same(main.magic.held.d, q)):
			aboard = [q.on[0], main.sites.up[q.on[0]].xf.affine_inverse() * position] if q.get("on") is Array and main.sites.up.has(q.on[0]) else []; return true
	var under: Dictionary = main.ray(position + Vector3(0, 0.35, 0), position - Vector3(0, 0.45, 0), 1 | 2 | 4)
	var deck: Vector2i = main.sites.deck_of(under.collider) if under else Sites.NONE
	aboard = [deck, main.sites.up[deck].xf.affine_inverse() * position] if deck != Sites.NONE else []
	return not under.is_empty()
func scatter() -> void: # up and away
	if kind != "goohawk" or not alive or uid != "" or down > 0 or jarred: return
	vel = Vector3(randf_range(-1, 1), 3.2, randf_range(-1, 1))
	if not tame: mood = "flee"; mood_t = 2.5; think = randf_range(7, 14); hop_to(spot()); return
	for i in 10: # yours only moves over
		var q := floor_at(position + Vector3(randf_range(-1, 1), 0, randf_range(-1, 1)).normalized() * randf_range(1.8, 3.6))
		if not main.herd.taken(q, self) and q.y > -0.05: hop_to(q); return
	hop_to(spot())
func beside(n: int) -> Vector3: # each of your own has its own place next to you
	return Vector3([1.5, -1.5, 2.5, -2.5, 0.8, -0.8, 3.3, -3.3][n % 8], 0.0, [-1.7, -1.7, -0.5, -0.5, 2.3, 2.3, 1.0, 1.0][n % 8])
func place_in_line() -> int: return main.herd.all.filter(func(b): return b.kind == "goohawk" and b.tame and b.uid == "" and not b.stay).find(self)
func floor_at(q: Vector3) -> Vector3: # land or floorboards
	var h: Dictionary = main.ray(q + Vector3(0, 1.4, 0), q - Vector3(0, 30, 0), 1 | 4)
	return h.position if h else Vector3(q.x, main.land.y(q.x, q.z), q.z)
func feed() -> void:
	if chew > 0: return
	chew = 1.4; main.give("blueapple", -1); trust += 1; Kit.sfx("squelch", 0); main.magic.burst(mid() + Vector3(0, 0.2, 0), GOO[v], 10, 2.2)
	if trust < TRUST: say("yum" if trust == 1 else "more"); return
	tame = true; stay = false; gift = randf_range(150, 260); say("tame"); main.fanfare("i_blueapple", ["green", "blue", "violet", "red"][v], "A %s Goohawk trusts you" % GOO_NAMES[v].to_lower(), "It will follow you. Press E to tell it to stay")
	Kit.sfx("learn", -3, 1.3); main.save_t = 4
	await get_tree().create_timer(2.0).timeout
	if is_inside_tree() and main.mode == "play": main.name_beast(self)
func order() -> void: # E on your own Goohawk
	if stall != Vector3.INF: main.stable.out(self); return
	stay = not stay
	if stay:
		say("stay"); home = position
		for q in main.build.things:
			if q.kind == "perch" and q.p.distance_to(position) < 9 and not main.herd.taken(q.p + Vector3(0, 1.26, 0), self, 0.6): hop_to(q.p + Vector3(0, 1.26, 0)); break
	else: say("hello")
func hear(id: String) -> void: # it repeats things, like a parrot
	if tame and kind == "goohawk" and uid == "" and position.distance_to(main.player.position) < 16 and randf() < 0.3 and echo_t <= 0: echo_id = id; echo_t = 0.9

func goohawk(dt: float, p: Player, d: float) -> void:
	var offered: bool = main.hand == "blueapple" and d < 18 and not tame and mood == "calm"
	if tame: friend(dt, p, d)
	elif flying: pass
	elif mood == "flee" and think <= 0 or (d < 3.2 and p.velocity.length() > 5.5 and not offered): think = randf_range(2, 4) if mood == "flee" else think; hop_to(spot())
	elif offered: # it has seen the blueapple in your hand
		if think <= 0 and d > 3.0:
			think = 1.6; var q := p.position + (position - p.position).normalized() * 1.9
			q = floor_at(q)
			if main.herd.taken(q, self): q = floor_at(p.position + (position - p.position).normalized().rotated(Vector3.UP, 1.0 if get_index() % 2 else -1.0) * 2.2) # two of them: one each side
			if not main.herd.taken(q, self): hop_to(q)
			if talk < 16: say("apple")
	elif think <= 0:
		think = randf_range(7, 18); hop_to(spot())
	if flying: aboard = []
	elif aboard and main.sites.up.has(aboard[0]): position = main.sites.up[aboard[0]].xf * aboard[1]; perched = position; goal = position
	grip -= dt
	if grip <= 0:
		grip = 0.25
		if flying: wall = not main.ray(mid(), mid() + (goal - position).normalized() * 1.7, 2 | 4).is_empty() and position.distance_to(goal) > 2.0
		elif perched != Vector3.INF and d < 70 and not held_up(): scatter()
	if flying:
		var to := goal - position
		var flat := Vector2(to.x, to.z).length()
		var aim := goal + Vector3(0, clampf(flat * 0.28, 0, 3.0), 0)
		vel = vel.lerp((aim - position).normalized() * (11.0 if tame and d > 12 or mood == "flee" else 6.5) * clampf(to.length() * 0.7, 0.25, 1), 1.0 - exp(-dt * 4)); position += (vel + push) * dt
		if wall: position += Vector3(0, 4.5, 0) * dt # over it, not through it
		position.y = maxf(position.y, maxf(main.land.y(position.x, position.z), 0.05)); turn_to(vel, dt)
		if to.length() < 0.35 and main.herd.taken(goal, self, 0.8): # somebody got there first
			if tame: goal = floor_at(goal + Vector3(randf_range(-1, 1), 0, randf_range(-1, 1)).normalized() * 1.5)
			else: goal = spot()
		elif to.length() < 0.35: flying = false; position = goal; perched = goal; vel = Vector3.ZERO
	elif not tame and perched == Vector3.INF: settle(dt)
	if not flying and d < 14: turn_to(p.position - position, dt, 3)
	var fl := sin(t * 17)
	for i in 2: # wings: flapping, or folded down the sides
		var s := 1.0 if i else -1.0
		limbs[i].rotation = limbs[i].rotation.lerp(Vector3(0, 0, s * fl * 0.8) if flying else Vector3(-0.42, 0, s * -1.36), 1.0 - exp(-dt * (30 if flying else 9)))
		limbs[i].scale = limbs[i].scale.lerp(Vector3.ONE * (1.0 if flying else 0.72), 1.0 - exp(-dt * 9)); limbs[i].position.x = s * (0.15 if flying else 0.2)
	body.rotation.x = lerpf(body.rotation.x, -0.75 if flying else 0.0, 1.0 - exp(-dt * 7)); body.position.y = 0.0 if flying else absf(sin(t * 2.2)) * 0.02
	head.rotation = head.rotation.lerp(Vector3(0.6 if flying else sin(chew * 16) * 0.5 * float(chew > 0), sin(t * 0.9) * 0.4 if not flying and d > 6 else 0.0, sin(t * 0.37) * 0.25), 1.0 - exp(-dt * 6))
	if d < 24 and randf() < dt * 1.6: main.magic.burst(position + Vector3(randf_range(-0.12, 0.12), 0.1, 0.1), GOO[v], 1, 0.2, "drop", 0.12)
	if echo_t > 0:
		echo_t -= dt
		if echo_t <= 0: say(echo_id)
	if talk <= 0 and d < 40:
		if randf() < 0.4: talk = randf_range(8, 20); Kit.sfx("squawk", -4, randf_range(0.9, 1.2), position, p.position)
		else: say(["dark", "where", "drip"].pick_random() if main.is_night() else ["hello", "hello2", "pretty", "goo", "drip", "where", "whos", "apple"].pick_random())
func friend(dt: float, p: Player, d: float) -> void:
	var dm: Demon = main.demon
	if dm.alive and dm.dying <= 0 and dm.global_position.distance_to(p.position) < 44:
		if not warned: warned = true; say("red")
		if not stay and not main.safe and bite <= 0 and dm.global_position.distance_to(position) < 16: bite = 3.4; main.herd.spit(self)
	elif not dm.alive: warned = false
	if stay: return
	gift -= dt
	var side := beside(place_in_line())
	if grip <= 0: hidden = d < 14 and not main.ray(mid() + Vector3(0, 0.2, 0), p.position + Vector3(0, 1.5, 0), 4).is_empty()
	if d > 40: position = p.position + p.basis * (side + Vector3(0, 2.5, 3)); flying = true; goal = position; if talk < 20: say("come")
	if hidden: # you went indoors and shut the door: it waits outside
		if flying and goal.y > floor_at(position).y + 0.6: goal = floor_at(position)
	elif d > 4.6 or p.velocity.length() > 2.0 and d > 3.0: # flies along beside you
		flying = true; perched = Vector3.INF; goal = p.position + p.basis * side + Vector3(0, 1.7, 0); goal.y = maxf(goal.y, 0.7)
	elif flying and p.velocity.length() < 0.5 and goal.y > p.position.y + 1.0:
		var q := floor_at(p.position + p.basis * side)
		if q.y > -0.05: goal = q # never into the water
	if gift <= 0 and not flying and d < 6 and main.mode == "play" and main.fighting <= 0:
		gift = randf_range(200, 340); say("gift"); main.drop(["berry", "berry", "fiber", "mushroom", "glowcap", "bone", "moonbell", "clay", "feather"].pick_random(), position + Vector3(0, 0.6, 0))
