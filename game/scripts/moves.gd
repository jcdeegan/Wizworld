class_name Moves extends Node3D
# How they fight. Four moves each: a plain one, two with a wait, and a signature. All of it SUGGESTED (JC asked Claude to come up with the signatures).
# start() begins one, step() plays it frame by frame on the beast's own body, head and limbs. Wild ones and yours use the same moves.
# fx() is everything that is not the beast itself, and is also sent to friends. A new move: a row in LIST and a function with its name.
const LIST := { # name, type, how hard, from how far, seconds until the next, what it does
	"thig": [["Tusk Toss", "Beast", 9.0, 2.0, 1.5, "Runs in low and throws it into the air"], ["Spike Shake", "Nature", 13.0, 9.0, 7.0, "Shakes its back until the thorns fly"], ["Mud Bath", "Stone", 0.0, 90.0, 17.0, "Rolls in the mud. Heals, and toughens its skin"], ["Thornroll", "Nature", 36.0, 11.0, 24.0, "Curls up and bowls through everything, three times over"]],
	"goohawk": [["Goo Spit", "Goo", 8.0, 14.0, 1.7, "A mouthful of itself"], ["Sticky Puddle", "Goo", 6.0, 12.0, 9.0, "Drops a pool that holds on to feet"], ["Say Again", "Fantasy", 15.0, 14.0, 12.0, "Repeats your last spell, more or less"], ["Big Beak", "Goo", 40.0, 12.0, 26.0, "Melts, slides underneath, and comes up as one enormous beak"]],
	"lion": [["Claw", "Beast", 12.0, 1.9, 1.4, "Three quick lines in the air"], ["Pounce", "Beast", 19.0, 9.0, 7.0, "Wiggles, leaps and holds it down"], ["Dark Roar", "Shadow", 9.0, 6.0, 15.0, "Everything near forgets it was brave"], ["Five Shadows", "Shadow", 46.0, 11.0, 28.0, "The light goes. Five pairs of eyes open. Then they jump"]]}
const DO := {"thig": ["tusk", "spike", "mud", "roll"], "goohawk": ["spit", "puddle", "again", "beak"], "lion": ["claw", "pounce", "roar", "shadows"]}
var main: Node
var pals: Pals
var dark := 0.0
var dark_t := 0.0
var shots: Array[Dictionary] = []
var shows: Array[Dictionary] = [] # things that are only there to be seen: {k, n, t, at, d}

static func mid_of(f: Node3D) -> Vector3: return f.position + Vector3(0, 1.0, 0) if f is Player else f.mid()
func start(b: Beast, i: int, foe: Node3D) -> void:
	b.act = {"i": i, "t": 0.0, "foe": foe, "at": mid_of(foe), "from": b.position, "hits": 0}
	b.cd[i] = LIST[b.kind][i][4] * (1.0 if b.uid != "" else 1.35); b.pace = 0.0; b.detour = 0.0
	if i == 3 and b.position.distance_to(main.player.position) < 30: pals.pop(b.mid() + Vector3(0, 1.1, 0), LIST[b.kind][3][0], Color("ffd84a"), 26)
func stop(b: Beast) -> void:
	if not b.act: return
	if b.act.has("n") and is_instance_valid(b.act.n): b.act.n.queue_free()
	b.act = {}; b.body.visible = true; b.body.scale = Vector3.ONE; b.body.rotation = Vector3.ZERO; b.body.position = Vector3.ZERO; b.bite = 0.55
	if b.kind == "goohawk": for l in b.limbs: l.visible = true
func step(b: Beast, dt: float) -> void:
	var a := b.act
	a.t += dt
	if Pals.ok(a.foe) and a.foe is Node3D and (a.foe == main.player or a.foe.alive): a.at = mid_of(a.foe)
	call(DO[b.kind][a.i], b, a, a.t, dt)
func near(b: Beast, a: Dictionary, r: float) -> bool: return Pals.ok(a.foe) and ((mid_of(a.foe) - b.position) * Vector3(1, 0, 1)).length() < r + (Beast.SIZE[a.foe.kind] if a.foe is Beast else 0.4) and absf(mid_of(a.foe).y - b.mid().y) < 2.6
func hit(b: Beast, f: Node3D, pw: float, t: String, push: Vector3) -> void:
	if not Pals.ok(f): return
	var n := pw * pals.fierce(b)
	if f == main.player:
		main.damage(n * 0.6); main.player.velocity += push * Vector3(1, 0.7, 1); return
	if f is Beast and f.uid != "": pals.harm(f, n * Pals.against(t, f.kind), b); f.push += push * 0.6; return
	if not f.alive: return
	pals.by = b; pals.ty = t; f.hurt(n)
	if Pals.ok(f) and f.alive and f.has_method("shove") and not (f is Beast and f.down > 0): f.shove(push)
	pals.by = null; pals.ty = ""
	b.calm_t = 0.0
	if b.uid != "": var r := pals.rec(b.uid); if r: pals.bond(r, 0.06)
func others(b: Beast, at: Vector3, r: float) -> Array: # everybody it would hit there
	var l: Array = []
	if b.uid != "": l = main.foes().filter(func(f): return pals.can_reach(f))
	else: l = main.herd.all.filter(func(o): return o.uid != "" and o.alive) + ([main.player] if main.mode != "dead" else [])
	return l.filter(func(f): return mid_of(f).distance_to(at) < r + (Beast.SIZE[f.kind] if f is Beast else 0.4))
func slide(b: Beast, v: Vector3, dt: float) -> bool: # over the ground. False when something is in the way
	var q := b.position + v * dt
	if b.bad(q) and not b.bad(b.position) or main.yard.fenced(b.position, q, 0.4) or main.ray(b.mid(), b.mid() + v.normalized() * 0.9, 2 | 4): b.settle(dt); return false
	b.position = q; b.settle(dt); return true
func dust(b: Beast, c := Color(0.5, 0.4, 0.28), n := 1) -> void: main.magic.burst(b.position + Vector3(randf_range(-0.3, 0.3), 0.12, randf_range(-0.3, 0.3)), c, n, 2.4, "drop", 0.2)
func flat(v: Vector3) -> Vector3: return (v * Vector3(1, 0, 1)).normalized()
func noise(s: String, b: Beast, db := 0.0, pitch := 1.0) -> void: Kit.sfx(s, db, pitch, b.position, main.player.position)
func once(a: Dictionary, k: String, when: bool) -> bool: # true a single time
	if not when or a.has(k): return false
	a[k] = true; return true

# ---------- Thig ----------
func tusk(b: Beast, a: Dictionary, t: float, dt: float) -> void:
	var w := flat(a.at - b.position)
	if t < 0.3:
		b.turn_to(w, dt, 16); slide(b, -w * 1.2, dt); b.head.rotation.x = lerpf(0.0, -0.85, t / 0.3); b.body.rotation.x = -0.14 * t / 0.3
		for i in 4: b.limbs[i].rotation.x = -0.35 if i < 2 else 0.35
	elif t < 0.56:
		if not near(b, a, 0.7): slide(b, w * 11.0, dt)
		var k := smoothstep(0.38, 0.52, t)
		b.head.rotation.x = lerpf(-0.85, 1.0, k); b.body.rotation.x = lerpf(-0.14, 0.32, k); b.body.position.y = 0.12 * k
		if once(a, "hit", t > 0.42) and near(b, a, 1.6): hit(b, a.foe, LIST.thig[0][2], "Beast", w * 4.0 + Vector3(0, 5.5, 0)); noise("whack", b, 0, 1.1); noise("oink", b, -2, 1.3)
	else:
		var k := 1.0 - exp(-dt * 10.0)
		b.head.rotation.x = lerpf(b.head.rotation.x, 0.0, k); b.body.rotation.x = lerpf(b.body.rotation.x, 0.0, k); b.body.position.y = lerpf(b.body.position.y, 0.0, k)
	if t > 0.85: stop(b)
func spike(b: Beast, a: Dictionary, t: float, dt: float) -> void:
	b.turn_to(a.at - b.position, dt, 10); b.settle(dt)
	var k := clampf(t / 0.6, 0, 1)
	b.body.position.x = sin(t * 95.0) * 0.045 * k if t < 0.72 else 0.0; b.body.rotation.z = sin(t * 71.0) * 0.07 * k if t < 0.72 else 0.0; b.body.scale = Vector3.ONE * (1.0 + 0.14 * k * float(t < 0.62)); b.head.rotation.x = -0.6 * k
	if fmod(t, 0.12) < dt and t < 0.6: noise("rattle", b, -8, 1.3)
	if once(a, "go", t > 0.62):
		noise("quill", b, 0, 0.9)
		var o := b.mid() + Vector3(0, 0.3, 0)
		for i in 9:
			var v := flat(a.at - o).rotated(Vector3.UP, (i - 4) * 0.13) * 15.0
			shot({"k": "thorn", "p": o, "v": v + Vector3(0, 2.6 + (i % 3) * 0.7 + (a.at.y - o.y), 0), "g": 9.0, "t": 1.4, "c": Color(0.75, 0.45, 0.4)}, b, LIST.thig[1][2] / 6.0, "Nature")
	if t > 1.05: stop(b)
func mud(b: Beast, a: Dictionary, t: float, dt: float) -> void: # happiest it will ever be
	b.settle(dt)
	var k := smoothstep(0.0, 0.3, t) * (1.0 - smoothstep(1.7, 2.0, t))
	b.body.rotation.z = (1.7 + sin(t * 9.0) * 0.75) * k; b.body.position = Vector3(0.38, 0.22, 0) * k; b.head.rotation.x = 0.5 * k
	for i in 4: b.limbs[i].rotation.x = sin(t * 19.0 + i * 1.7) * 0.9 * k
	if randf() < dt * 34: dust(b, Color(0.32, 0.22, 0.13))
	if once(a, "s", t > 0.25): noise("squelch", b, -2, 0.8)
	if once(a, "s2", t > 0.95): noise("oink", b, 0, 1.4); b.hp = minf(b.hp + pals.top(b) * 0.24, pals.top(b)); b.hard = 7.0; pals.pop(b.mid() + Vector3(0, 0.8, 0), "Muddy", Color("c89a6a"), 20)
	if t > 2.0: stop(b)
func spikes(b: Beast) -> Node3D: # every thorn it has, standing straight up
	var g := Geo.new()
	for i in 30:
		var y := 1.0 - 2.0 * (i + 0.5) / 30.0
		var r := sqrt(1.0 - y * y)
		var o := Vector3(cos(i * 2.4) * r * 0.36, y * 0.34, sin(i * 2.4) * r * 0.55)
		g.tube("teeth", [o, o + o.normalized() * 0.52], [0.05, 0.002], 4, 1, Color(0.62, 0.34, 0.32) if i % 2 else Color(0.45, 0.26, 0.28))
	var n := Kit.show_mesh(g.mesh({"glow": 0.15}), b.body, Vector3(0, 0.56, 0.05)); n.scale = Vector3.ONE * 0.1; return n
func roll(b: Beast, a: Dictionary, t: float, dt: float) -> void:
	const DIG := 1.0
	const PASS := 0.72
	if t < DIG: # scratches at the ground, and gets bigger
		b.turn_to(a.at - b.position, dt, 14); b.settle(dt)
		if not a.has("n"): a.n = spikes(b); noise("squeal", b, 1, 0.7)
		var k := t / DIG
		a.n.scale = Vector3.ONE * smoothstep(0.15, 0.8, k) * (1.0 + sin(t * 60.0) * 0.05); b.head.rotation.x = -0.75 * k; b.body.rotation.x = -0.2 * k; b.body.position.x = sin(t * 80.0) * 0.03 * k
		b.limbs[0].rotation.x = sin(t * 26.0) * 0.9; b.limbs[1].rotation.x = -sin(t * 26.0) * 0.9
		if randf() < dt * 40: main.magic.burst(b.position + b.basis * Vector3(randf_range(-0.2, 0.2), 0.1, 0.5), Color(0.5, 0.4, 0.28), 1, 3.0, "drop", 0.22)
		return
	var u := t - DIG
	if u < PASS * 3:
		var i := int(u / PASS)
		if a.get("lap", -1) != i:
			a.lap = i; a.hit_ = []; a.w = flat(a.at - b.position + (Vector3(randf_range(-0.6, 0.6), 0, randf_range(-0.6, 0.6)) if i else Vector3.ZERO)); noise("rush", b, -2, 0.8)
			if a.w.length() < 0.5: a.w = -b.basis.z
		b.rotation.y = lerp_angle(b.rotation.y, atan2(-a.w.x, -a.w.z), 1.0 - exp(-dt * 16.0))
		var slow := smoothstep(0.62, 1.0, fmod(u, PASS) / PASS) # skids before it turns
		if not slide(b, a.w * lerpf(14.5, 4.0, slow), dt) and not a.has("bonk%d" % i): a["bonk%d" % i] = true; noise("fall", b, -4, 1.4); a.w = -a.w
		a.spin = a.get("spin", 0.0) - dt * 21.0 * (1.0 - slow * 0.5)
		var c := Vector3(0, 0.55, 0.05)
		b.body.rotation = Vector3(a.spin, 0, 0); b.body.position = c - Basis(Vector3.RIGHT, a.spin) * c + Vector3(0, 0.22 + absf(sin(u * 11.0)) * 0.12, 0); b.head.rotation.x = -1.2
		for l in b.limbs: l.rotation.x = 1.5
		dust(b, Color(0.55, 0.45, 0.3), 1)
		for f in others(b, b.position + Vector3(0, 0.5, 0), 0.85):
			if f in a.hit_: continue
			a.hit_.append(f); hit(b, f, LIST.thig[3][2] / 3.0, "Nature", a.w * 7.0 + Vector3(0, 3.5, 0)); noise("whack", b, 2, 0.8); main.magic.burst(mid_of(f), Color(1, 0.8, 0.5), 12, 4)
		if b.uid != "" and pals.company(b) > 1.0 and randf() < dt * 5: fx("pool", b.position, {"r": 0.7, "s": 2.5, "c": Color(0.5, 0.95, 0.3)})
		return
	var k := 1.0 - exp(-dt * 9.0) # unrolls, dizzy
	b.settle(dt); b.body.rotation.x = lerp_angle(b.body.rotation.x, 0.0, k); b.body.position = b.body.position.lerp(Vector3.ZERO, k); b.head.rotation = Vector3(lerpf(b.head.rotation.x, 0.0, k), 0, sin(t * 9.0) * 0.3)
	if a.has("n") and is_instance_valid(a.n): a.n.scale = a.n.scale.lerp(Vector3.ONE * 0.02, k)
	for l in b.limbs: l.rotation.x = lerpf(l.rotation.x, 0.0, k)
	if u > PASS * 3 + 0.75: stop(b)

# ---------- Goohawk ----------
func flap(b: Beast, a: Dictionary, dt: float, up := 1.6, off := 4.2) -> void: # stays in the air, facing it
	var w := flat(b.position - a.at)
	pals.fly(b, a.at + w * off + Vector3(0, up, 0), 6.0, dt, a.at)
	for i in 2: b.limbs[i].rotation = Vector3(0, 0, (1.0 if i else -1.0) * sin(b.t * 19.0) * 0.8)
	b.body.rotation.x = lerp_angle(b.body.rotation.x, -0.3, 1.0 - exp(-dt * 8.0))
func spit(b: Beast, a: Dictionary, t: float, dt: float) -> void:
	flap(b, a, dt)
	b.head.rotation.x = lerpf(0.0, 0.9, clampf(t / 0.24, 0, 1)) if t < 0.26 else lerpf(-0.7, 0.0, clampf((t - 0.26) / 0.25, 0, 1)); b.head.scale = Vector3.ONE * (1.0 + 0.45 * clampf(t / 0.24, 0, 1) if t < 0.26 else 1.0) # cheeks full
	if once(a, "go", t > 0.26): noise("squelch", b, 0, 1.4); shot({"k": "goo", "p": b.mid(), "v": (a.at - b.mid()).normalized() * 17.0, "g": 0.0, "t": 1.4, "c": Beast.GOO[b.v % 4]}, b, LIST.goohawk[0][2], "Goo")
	if t > 0.58: b.head.scale = Vector3.ONE; stop(b)
func puddle(b: Beast, a: Dictionary, t: float, dt: float) -> void:
	flap(b, a, dt, 3.4, 1.2)
	b.body.scale = Vector3(1.0 + 0.35 * sin(clampf(t / 0.7, 0, 1) * PI), 1.0 - 0.2 * sin(clampf(t / 0.7, 0, 1) * PI), 1.0 + 0.35 * sin(clampf(t / 0.7, 0, 1) * PI))
	if once(a, "go", t > 0.7): noise("squelch", b, 3, 0.7); shot({"k": "blob", "p": b.mid() - Vector3(0, 0.3, 0), "v": (a.at - b.mid()) * 1.6, "g": 9.0, "t": 2.0, "c": Beast.GOO[b.v % 4]}, b, LIST.goohawk[1][2], "Goo")
	if t > 1.15: stop(b)
func again(b: Beast, a: Dictionary, t: float, dt: float) -> void: # it has been listening
	flap(b, a, dt, 1.9)
	var id: String = pals.last_spell if pals.last_spell != "" and b.uid != "" else "ember"
	if once(a, "say", t > 0.1): b.say(id if b.uid != "" else "goo"); fx("ring", b.mid(), {"c": Color(1, 0.7, 1), "r": 1.4, "s": 0.5})
	b.head.rotation = Vector3(0.45 + sin(t * 40.0) * 0.12, 0, sin(t * 22.0) * 0.25)
	if once(a, "go", t > 0.62):
		var kind: String = Pals.SPELL.get(id, "Fantasy")
		noise("cast", b, 0, 1.3); shot({"k": "bolt", "p": b.mid(), "v": (a.at - b.mid()).normalized() * 20.0, "g": 0.0, "t": 1.3, "c": Color(Pals.TYPES[kind][0])}, b, LIST.goohawk[2][2], kind)
	if t > 1.1: stop(b)
func beak(b: Beast, a: Dictionary, t: float, dt: float) -> void:
	a.solid = t < 0.3 or t > 3.0
	var g := Vector3(b.position.x, maxf(main.land.y(b.position.x, b.position.z), 0.0) + 0.02, b.position.z)
	b.body.rotation.x = lerp_angle(b.body.rotation.x, 0.0, 1.0 - exp(-dt * 10.0)); b.head.rotation = Vector3.ZERO
	if t < 0.75: # melts
		var k := smoothstep(0.0, 0.75, t)
		b.position = b.position.lerp(g, 1.0 - exp(-dt * 7.0)); b.body.scale = Vector3(1.0 + k * 0.9, 1.0 - k * 0.94, 1.0 + k * 0.9); b.vel = Vector3.ZERO
		for l in b.limbs: l.rotation.z *= 0.9
		if once(a, "s", true): noise("squelch", b, 2, 0.5)
		if randf() < dt * 22: main.magic.burst(b.position + Vector3(0, 0.5 * (1.0 - k), 0), Beast.GOO[b.v % 4], 1, 1.6, "drop", 0.2)
	elif t < 1.5: # a puddle in a hurry
		var to := Vector3(a.at.x, 0, a.at.z)
		var w := to - b.position * Vector3(1, 0, 1)
		b.position += w.normalized() * minf(w.length(), maxf(w.length() / maxf(1.5 - t, 0.05), 3.0) * dt); b.position.y = maxf(main.land.y(b.position.x, b.position.z), 0.0) + 0.03
		b.body.scale = Vector3(1.9 + sin(t * 30.0) * 0.12, 0.06, 1.9 - sin(t * 30.0) * 0.12)
		if randf() < dt * 40: main.magic.burst(b.position, Beast.GOO[b.v % 4], 1, 0.8, "drop", 0.16)
	else:
		if once(a, "up", true): b.body.visible = false; fx("beak", b.position, {"c": Beast.GOO[b.v % 4], "y": b.rotation.y}); noise("squelch", b, 4, 0.55)
		if once(a, "snap", t > 1.92):
			noise("snap", b, 4, 0.6); noise("squawk", b, 0, 0.6)
			for f in others(b, b.position + Vector3(0, 1.2, 0), 1.9): hit(b, f, LIST.goohawk[3][2], "Goo", Vector3(0, 7.5, 0) + flat(mid_of(f) - b.position) * 2.0)
			main.magic.burst(b.position + Vector3(0, 1.6, 0), Beast.GOO[b.v % 4], 34, 6, "drop", 0.26)
		if t > 2.7: # and there it is again, as if nothing happened
			b.body.visible = true; var k := clampf((t - 2.7) / 0.5, 0, 1)
			b.body.scale = Vector3(lerpf(0.5, 1.0, k), lerpf(1.9, 1.0, k), lerpf(0.5, 1.0, k)) * minf(k * 4.0, 1.0); b.position.y = g.y + sin(k * PI * 0.5) * 1.6; b.flying = true
	if t > 3.2: stop(b)

# ---------- Black Lion ----------
func claw(b: Beast, a: Dictionary, t: float, dt: float) -> void:
	var w := flat(a.at - b.position)
	b.turn_to(w, dt, 16)
	if t < 0.24:
		if not near(b, a, 0.9): slide(b, w * 6.0, dt)
		var k := t / 0.24
		b.body.rotation.x = 0.34 * k; b.body.position.y = 0.1 * k; b.limbs[0].rotation.x = 1.9 * k; b.limbs[1].rotation.x = 0.5 * k; b.head.rotation.x = 0.1
	else:
		var k := smoothstep(0.24, 0.38, t)
		b.body.rotation.x = lerpf(0.34, -0.1, k); b.body.position.y = 0.1 * (1.0 - k); b.limbs[0].rotation.x = lerpf(1.9, -0.7, k); b.limbs[1].rotation.x = lerpf(0.5, 0.0, k); b.body.rotation.y = -0.35 * sin(k * PI)
		if once(a, "hit", t > 0.3):
			fx("slash", b.position + w * 1.4 + Vector3(0, 0.95, 0), {"y": b.rotation.y, "c": Color(0.95, 0.9, 1.0)}); noise("whack", b, -2, 1.5)
			if near(b, a, 1.7): hit(b, a.foe, LIST.lion[0][2], "Beast", w * 5.0 + Vector3(0, 1.5, 0))
	if t > 0.62: stop(b)
func pounce(b: Beast, a: Dictionary, t: float, dt: float) -> void:
	var w := flat(a.at - b.position)
	if t < 0.55: # you can see it thinking
		b.turn_to(w, dt, 14); b.settle(dt); a.from = b.position; b.body.position.y = -0.24 * minf(t * 5.0, 1.0); b.body.rotation.y = sin(t * 24.0) * 0.13; b.head.rotation.x = 0.12; b.limbs[4].rotation.y = sin(t * 20.0) * 0.8
		for i in 4: b.limbs[i].rotation.x = 0.4 if i < 2 else -0.4
		return
	var k := clampf((t - 0.55) / 0.42, 0, 1)
	if k < 1.0:
		if once(a, "go", true): noise("growl", b, 2, 1.3); a.end = a.at - w * 0.7
		var q := (a.from as Vector3).lerp(a.end, k)
		var y0: float = main.land.y(q.x, q.z)
		if not b.bad(q): b.position = Vector3(q.x, y0 + sin(k * PI) * 1.9, q.z)
		b.body.position.y = 0; b.body.rotation = Vector3(lerpf(0.55, -0.5, k), 0, 0)
		for i in 4: b.limbs[i].rotation.x = (1.5 if i < 2 else -1.2) * sin(k * PI * 0.8 + 0.4)
	else:
		if once(a, "hit", true):
			noise("fall", b, 0, 1.3); dust(b, Color(0.5, 0.42, 0.3), 10)
			if near(b, a, 1.6):
				hit(b, a.foe, LIST.lion[1][2], "Beast", w * 3.0)
				if a.foe is Beast and a.foe.uid == "" and a.foe.alive and a.foe.down <= 0: main.arts.hold(a.foe, 1.1)
		b.settle(dt); var e := 1.0 - exp(-dt * 10.0); b.body.rotation.x = lerpf(b.body.rotation.x, 0.0, e)
		for i in 4: b.limbs[i].rotation.x = lerpf(b.limbs[i].rotation.x, 0.0, e)
	if t > 1.35: stop(b)
func roar(b: Beast, a: Dictionary, t: float, dt: float) -> void:
	b.turn_to(a.at - b.position, dt, 8); b.settle(dt)
	if t < 0.5: b.head.rotation.x = -0.5 * t / 0.5; b.body.scale = Vector3(1.0 + 0.1 * t / 0.5, 1.0 + 0.1 * t / 0.5, 1.0)
	elif t < 1.15:
		b.head.rotation = Vector3(0.65, sin(t * 60.0) * 0.05, 0); b.body.rotation.x = 0.12
		if once(a, "go", true):
			noise("roar", b, 4, 0.75); fx("ring", b.position + Vector3(0, 0.5, 0), {"c": Color(0.55, 0.35, 0.95), "r": 8.5, "s": 0.7})
			if b.position.distance_to(main.player.position) < 14: main.player.shake = maxf(main.player.shake, 0.4)
			for f in others(b, b.position + Vector3(0, 0.7, 0), 7.5):
				hit(b, f, LIST.lion[2][2], "Shadow", flat(mid_of(f) - b.position) * 8.0 + Vector3(0, 2, 0))
				if f is Beast and f.uid == "" and f.alive and f.down <= 0: f.dread = 2.6
	if t > 1.45: stop(b)
func shadows(b: Beast, a: Dictionary, t: float, dt: float) -> void:
	a.solid = t < 0.4 or t > 3.6
	if t < 0.7: # sinks into its own shadow
		b.turn_to(a.at - b.position, dt, 8); b.settle(dt); var k := smoothstep(0.1, 0.7, t)
		b.body.scale = Vector3(1.0 + 0.4 * k, 1.0 - 0.96 * k, 1.0 + 0.4 * k)
		if once(a, "go", true): noise("growl", b, 2, 0.5); fx("shadows", a.at, {"v": b.v})
		return
	b.body.visible = t > 3.25
	for i in 5:
		if once(a, "h%d" % i, t > 1.62 + i * 0.3):
			noise("whack", b, 0, 1.2 + i * 0.08)
			if Pals.ok(a.foe): fx("slash", a.at, {"y": i * 1.26, "c": Color(0.7, 0.5, 1.0)}); hit(b, a.foe, LIST.lion[3][2] * 0.13, "Shadow", Vector3.ZERO)
	if t < 3.25: # the real one is above
		var q: Vector3 = a.at + flat(b.position - a.at) * 1.5
		if not b.bad(q): b.position = Vector3(q.x, main.land.y(q.x, q.z), q.z)
		return
	var k := clampf((t - 3.25) / 0.28, 0, 1)
	b.body.scale = Vector3.ONE; b.turn_to(a.at - b.position, dt, 20); b.body.position.y = (1.0 - k) * 4.5; b.body.rotation.x = -0.7 * (1.0 - k)
	for i in 4: b.limbs[i].rotation.x = (1.3 if i < 2 else -0.8) * (1.0 - k)
	if once(a, "end", k >= 1.0):
		noise("slam", b, 0, 1.2); noise("roar", b, 0, 1.1); dust(b, Color(0.35, 0.25, 0.5), 16)
		for f in others(b, b.position + Vector3(0, 0.6, 0), 2.4): hit(b, f, LIST.lion[3][2] * 0.35, "Shadow", flat(mid_of(f) - b.position) * 6.0 + Vector3(0, 4, 0))
	if t > 4.0: stop(b)

# ---------- things that fly ----------
func shot(d: Dictionary, b: Beast, dmg: float, t: String) -> void:
	launch(d); shots[-1].merge({"by": b, "dmg": dmg, "ty": t}, true)
	if main.net.on: main.net.tell(["palfx", "shot", d.p, d], false)
func launch(d: Dictionary) -> void:
	var n: Node3D
	if d.k == "thorn":
		var g := Geo.new()
		g.tube("teeth", [Vector3(0, 0, 0.3), Vector3(0, 0, -0.4)], [0.065, 0.002], 4, 1, Color(0.6, 0.36, 0.34)); n = Kit.show_mesh(g.mesh({"glow": 0.25}), self)
	else:
		n = Kit.sprite("drop" if d.k != "bolt" else "spark", {"goo": 0.42, "blob": 0.95, "bolt": 0.8}[d.k], 1.0); (n as MeshInstance3D).material_override = Kit.mat("drop" if d.k != "bolt" else "spark", {"bill": 1.0, "glow": 1.0, "tint": d.c}); add_child(n)
	n.global_position = d.p; var s := d.duplicate(); s.n = n; s.dmg = 0.0; s.ty = ""; s.by = null; shots.append(s)
func fly_shots(dt: float) -> void:
	for s in shots.duplicate():
		s.t -= dt; s.v.y -= s.g * dt
		var from: Vector3 = s.n.global_position
		var to: Vector3 = from + s.v * dt
		var done: bool = s.t <= 0
		if s.k == "thorn" and s.v.length() > 0.1 and absf(s.v.normalized().y) < 0.98: (s.n as Node3D).look_at_from_position(from, from + s.v)
		if s.dmg > 0 and not done and Pals.ok(s.by):
			for f in others(s.by, to, 0.3):
				var w := flat(s.v)
				hit(s.by, f, s.dmg, s.ty, w * (2.0 if s.k != "bolt" else 4.0)); done = true; to = mid_of(f)
				if s.k == "goo" and f is Wild: f.slow = 2.5
				break
		if not done: var h: Dictionary = main.ray(from, to, 1 | 2 | 4); if h: done = true; to = h.position
		s.n.global_position = to
		if s.k != "thorn" and randf() < dt * 45: main.magic.burst(from, s.c, 1, 0.5, "drop" if s.k != "bolt" else "spark", 0.14)
		if not done: continue
		main.magic.burst(to, s.c, 4 if s.k == "thorn" else 14, 3.0, "spark" if s.k in ["bolt", "thorn"] else "drop", 0.18)
		if s.k == "blob" and s.dmg > 0 and Pals.ok(s.by): fx("pool", main.herd.on_land(to.x, to.z), {"r": 1.9, "s": 5.0, "c": s.c, "by": s.by}); Kit.sfx("squelch", 2, 0.8, to, main.player.position)
		s.n.queue_free(); shots.erase(s)

# ---------- things to see ----------
func fx(k: String, at: Vector3, d: Dictionary, here := true) -> void:
	if here and main.net.on: var e := d.duplicate(); e.erase("by"); main.net.tell(["palfx", k, at, e])
	if k == "shot": launch(d); return
	var n := Node3D.new()
	add_child(n); n.global_position = at
	var s := {"k": k, "n": n, "t": 0.0, "d": d, "at": at, "for": d.get("s", 1.0)}
	var g := Geo.new()
	match k:
		"ring":
			for i in 28: var a := TAU * i / 28.0; var z := TAU * (i + 1) / 28.0; g.quad("white*glow", Vector3(cos(a), 0, sin(a)), Vector3(cos(z), 0, sin(z)), Vector3(cos(z) * 0.86, 0.05, sin(z) * 0.86), Vector3(cos(a) * 0.86, 0.05, sin(a) * 0.86), Vector3(0, -9, 0), Vector2.ONE, d.c)
			Kit.show_mesh(g.mesh(), n)
		"slash":
			n.rotation.y = d.y; s.for = 0.26
			for j in 3:
				for i in 7: # three thin moons
					var p := func(u: float, w: float) -> Vector3: return Vector3(lerpf(0.75, -0.75, u) + j * 0.05, 0.55 - u * 1.0 + (j - 1) * 0.24 + w, -sin(u * PI) * 0.45)
					var w0 := sin(i / 7.0 * PI) * 0.06; var w1 := sin((i + 1) / 7.0 * PI) * 0.06
					g.quad("white*glow", p.call(i / 7.0, w0), p.call((i + 1) / 7.0, w1), p.call((i + 1) / 7.0, -w1), p.call(i / 7.0, -w0), Vector3(0, 0, 9), Vector2.ONE, d.c); g.quad("white*glow", p.call(i / 7.0, w0), p.call((i + 1) / 7.0, w1), p.call((i + 1) / 7.0, -w1), p.call(i / 7.0, -w0), Vector3(0, 0, -9), Vector2.ONE, d.c)
			Kit.show_mesh(g.mesh(), n)
		"pool":
			var r: float = d.r
			for i in 18: # lies on the land, whatever its shape
				var q := func(a: float, m: float) -> Vector3: var x := cos(a) * r * m * (1.0 + 0.13 * sin(a * 5.0)); var z := sin(a) * r * m * (1.0 + 0.13 * sin(a * 5.0)); return Vector3(x, main.land.y(at.x + x, at.z + z) - at.y + 0.06, z)
				var a0 := TAU * i / 18.0; var a1 := TAU * (i + 1) / 18.0
				g.tri("goo", q.call(a0, 0.5), q.call(a1, 0.5), Vector3(0, 0.07, 0), Vector2(0, 0), Vector2(1, 0), Vector2(0.5, 1), Vector3(0, -9, 0)); g.quad("goo", q.call(a0, 1.0), q.call(a1, 1.0), q.call(a1, 0.5), q.call(a0, 0.5), Vector3(0, -9, 0))
			Kit.show_mesh(g.mesh({"goo": 0.4, "glow": 0.3, "tint": d.c, "plane": 1.0, "lift": 1.0}), n)
		"beak":
			n.rotation.y = d.y; s.for = 1.25
			for j in 2: # the top half and the bottom half, each on its own hinge
				var h := Geo.new()
				var c: Color = Color.WHITE if j == 0 else Color(0.8, 0.8, 0.8)
				h.tube("goo", [Vector3(0, 0, 0.35), Vector3(0, 1.0, 0.28), Vector3(0, 2.1, 0.12), Vector3(0, 2.95, -0.25), Vector3(0, 3.2, -0.75), Vector3(0, 2.85, -1.05)] if j == 0 else [Vector3(0, 0, -0.35), Vector3(0, 0.9, -0.3), Vector3(0, 1.8, -0.18), Vector3(0, 2.45, -0.2)], [1.0, 1.02, 0.78, 0.46, 0.22, 0.01] if j == 0 else [0.8, 0.8, 0.5, 0.03], 10, 1.5, c)
				if j == 0: for e in [-1.0, 1.0]: h.ball("white", Vector3(e * 0.3, 2.35, 0.38), Vector3(0.07, 0.12, 0.05), 3, 6, 0, 1, 1, Color(0.05, 0.1, 0.05)) # nostrils
				if j == 0: for e in [-1.0, 1.0]: h.ball("white*glow", Vector3(e * 0.82, 1.45, 0.2), Vector3(0.24, 0.29, 0.24), 5, 8); h.ball("white", Vector3(e * 0.97, 1.47, 0.08), Vector3(0.12, 0.16, 0.14), 3, 6, 0, 1, 1, Color(0.03, 0.03, 0.05))
				var m := Node3D.new(); n.add_child(m); m.name = "half%d" % j; Kit.show_mesh(h.mesh({"glow": 0.3, "tint": (d.c as Color).darkened(0.12 * j)}), m)
		"shadows":
			s.for = 3.5; s.l = []; dark = 1.0 if at.distance_to(main.player.position) < 34 else 0.0; dark_t = 3.3
			for i in 5:
				var b := pals.mini_("lion", d.v); n.add_child(b); b.visible = false
				for m in b.find_children("*", "MeshInstance3D", true, false): (m as MeshInstance3D).material_override = Kit.mat("white", {"tint": Color(0.05, 0.02, 0.1), "glow": 0.0, "black": 1.0})
				var y := Node3D.new(); n.add_child(y); y.visible = false
				for e in [-1.0, 1.0]: var q := Geo.new(); q.ball("white*glow", Vector3(e * 0.1, 0, 0), Vector3(0.05, 0.03, 0.03), 3, 6, 0, 1, 1, Color(1.0, 0.82, 0.25)); Kit.show_mesh(q.mesh({"glow": 1.0, "tint": Color(1, 0.85, 0.3)}), y)
				s.l.append([b, y])
	shows.append(s)
func play(s: Dictionary, dt: float) -> void:
	var n: Node3D = s.n
	var t: float = s.t
	var u: float = t / s.for
	match s.k:
		"ring": var r: float = lerpf(0.2, s.d.r, 1.0 - pow(1.0 - u, 2.5)); n.scale = Vector3(r, 1.0 + u * 5.0 * (1.0 - u), r)
		"slash": n.scale = Vector3(lerpf(0.5, 1.25, minf(u * 2.2, 1.0)), lerpf(0.5, 1.15, minf(u * 2.2, 1.0)) * (1.0 - smoothstep(0.65, 1.0, u)) + 0.01, 1.0)
		"pool":
			n.scale = Vector3(1, 1, 1) * maxf(minf(t * 5.0, 1.0) * (1.0 - smoothstep(0.85, 1.0, u)), 0.02)
			var by: Variant = s.d.get("by") # held by the feet
			if by != null and Pals.ok(by):
				for f in others(by, s.at + Vector3(0, 0.6, 0), s.d.r):
					if f == main.player: main.player.velocity *= Vector3(1.0 - minf(dt * 9.0, 0.9), 1.0, 1.0 - minf(dt * 9.0, 0.9))
					elif f is Beast and f.uid == "" and f.grounded() and not s.has(f.get_instance_id()): s[f.get_instance_id()] = true; main.arts.hold(f, 2.0)
		"beak":
			var up := smoothstep(0.0, 0.24, t) * (1.0 - smoothstep(0.92, 1.22, t))
			n.position.y = s.at.y - 3.5 * (1.0 - up); var gape := 0.72 * smoothstep(0.05, 0.25, t) * (1.0 - smoothstep(0.34, 0.42, t)) + 0.06 * sin(t * 50.0) * float(t > 0.42 and t < 0.7)
			n.get_node("half0").rotation.x = gape; n.get_node("half1").rotation.x = -gape
		"shadows":
			for i in 5:
				var a := i * TAU / 5.0 + 0.3
				var o := Vector3(cos(a), 0, sin(a)) * 4.4
				var ln := func(q: Vector3) -> Vector3: return Vector3(q.x, main.land.y(s.at.x + q.x, s.at.z + q.z) - s.at.y, q.z)
				var b: Beast = s.l[i][0]
				var y: Node3D = s.l[i][1]
				var go := t - (1.35 + i * 0.3)
				y.visible = t > 0.55 + i * 0.13 and go < 0.0; y.position = ln.call(o) + Vector3(0, 1.0 + sin(t * 2.0 + i) * 0.04, 0); y.rotation.y = atan2(o.x, o.z); y.scale = Vector3(1, 0.1 if fmod(t + i * 0.37, 1.1) < 0.08 else 1.0, 1)
				b.visible = go >= 0.0 and go < 0.52
				if b.visible:
					var k := go / 0.52
					b.position = ln.call(o.lerp(-o, k)) + Vector3(0, sin(k * PI) * 1.5, 0); b.rotation.y = atan2(o.x, o.z); b.body.rotation.x = lerpf(0.5, -0.5, k); b.body.scale = Vector3.ONE * (1.0 - smoothstep(0.75, 1.0, k) * 0.95)
					for j in 4: b.limbs[j].rotation.x = (1.4 if j < 2 else -1.1) * sin(k * PI)
func _process(dt: float) -> void:
	if not main or main.stopped(): return
	dark_t -= dt
	if dark_t <= 0: dark = 0.0
	fly_shots(dt)
	for s in shows.duplicate():
		s.t += dt
		if s.t >= s.for: s.n.queue_free(); shows.erase(s)
		else: play(s, dt)
