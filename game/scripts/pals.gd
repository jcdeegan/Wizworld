class_name Pals extends Node3D
# Beasts you catch in jars. The rest of the world only knows a beast that is out as one more tame Beast with a uid.
# What is kept is a record in `all`: a beast in a jar, or one that is too far away, has no node at all. moves.gd is how they fight.
# JC (December 29, 2026): two out, about four more on the belt, never dead, hard to catch, a small bonus from behind. Numbers, type charts and words are SUGGESTED.
const TYPES := { # colour, and what it is strong against. Every type beats two and loses to two
	"Flame": ["ff7a3c", ["Frost", "Nature"]], "Frost": ["9fe4ff", ["Water", "Beast"]], "Water": ["4a9cff", ["Flame", "Stone"]], "Storm": ["ffe04a", ["Water", "Tech"]],
	"Nature": ["6fd05a", ["Storm", "Stone"]], "Goo": ["b86cff", ["Tech", "Beast"]], "Stone": ["b0a48c", ["Flame", "Storm"]], "Shadow": ["6a5a9c", ["Fantasy", "Food"]],
	"Fantasy": ["ff9ce0", ["Shadow", "Goo"]], "Tech": ["7ce0d0", ["Fantasy", "Frost"]], "Beast": ["d0885a", ["Food", "Shadow"]], "Food": ["ffc07a", ["Goo", "Nature"]]}
const OF := {"fairy": ["Fantasy"], "bigfoot": ["Beast", "Nature"], "thig": ["Beast", "Nature"], "goohawk": ["Goo", "Fantasy"], "eagle": ["Beast", "Storm"], "elk": ["Nature"], "lion": ["Shadow", "Beast"], "gnome": ["Stone", "Fantasy"],
	"goblin": ["Shadow"], "troll": ["Stone"], "shroomie": ["Goo", "Nature"], "porcubean": ["Food", "Nature"], "yeti": ["Frost", "Beast"], "wiztrap": ["Nature", "Beast"], "teenster": ["Tech", "Goo"], "sporetail": ["Shadow", "Goo"],
	"crab": ["Stone", "Water"], "lili": ["Nature", "Water"], "angler": ["Shadow", "Water"], "snake": ["Storm", "Water"], "shark": ["Beast", "Water"], "squid": ["Water", "Shadow"], "blobfish": ["Water", "Food"], "seahorse": ["Water", "Fantasy"], "sunfish": ["Flame", "Water"], "fish": ["Water"], "tropic": ["Water"]}
const SPELL := {"split": "Nature", "ember": "Flame", "quills": "Food", "thorns": "Nature", "freeze": "Frost", "storm": "Storm", "quake": "Stone", "flush": "Water", "starfall": "Fantasy", "comet": "Fantasy", "vine": "Nature", "timber": "Nature", "ink": "Shadow", "roar": "Beast", "gust": "Storm", "lift": "Stone"}
const EASE := {"thig": 0.75, "goohawk": 0.7, "lion": 0.5} # the chance once it is knocked out. Only these fit in a jar so far
const PLUCK := {"thig": 95.0, "goohawk": 70.0, "lion": 115.0} # how much yours can take
const PACE := {"thig": 6.6, "goohawk": 9.0, "lion": 8.6}
const TEACHES := {"thig": "thorns", "goohawk": "echo", "lion": "roar"}
const PAIRS := [["goohawk", "thig"]] # good together
const RIVALS := [["lion", "thig"]] # until they have spent ten minutes side by side
const BELT := 6
const OUT := 2
const ORDERS := [["attack", "Attack", "s_ember", "red", "Go for what you point at"], ["come", "Come here", "s_call", "green", "Stop fighting and come back"], ["stay", "Stay", "s_home", "gold", "Hold this spot"], ["defend", "Defend me", "s_shell", "blue", "Fight whatever is after you"]]
const HOW := {"sneak": "Caught without a scratch. It trusts you", "beaten": "Beaten in a fight. It may not listen at first", "friend": "It came along by itself"}
var main: Node
var moves := Moves.new()
var all: Array = []
var nodes := {} # uid -> its Beast, while it is out
var by: Beast = null # who is hitting right now. Nobody: you are
var ty := "" # and what kind of hit it is
var order := "defend"
var order_t := 0.0
var post := Vector3.ZERO
var prey: Node3D = null # what you hit last
var prey_t := 0.0
var quarry: Node3D = null # what you sent them after
var seen: Node3D = null # what you are pointing at
var jars: Array[Dictionary] = []
var ghosts := {} # jars somebody else threw
var pops: Array[Dictionary] = []
var gloom := 0.0
var tick := 0.0
var last_spell := ""
var wheel := false
var pick := -1 # 0 to 5 is a beast, 10 to 13 an order
var slowed := false
var gave := false
var cosy := false
var jar_mesh: ArrayMesh

func _ready() -> void: moves.main = main; moves.pals = self; add_child(moves)
func _exit_tree() -> void: if slowed: slowed = false; Engine.time_scale = 1.0
static func ok(n: Variant) -> bool: return is_instance_valid(n) and not (n as Node).is_queued_for_deletion()

# ---------- numbers ----------
func wild_lv(k: String, at: Vector3) -> int: # farther from where you fell, stronger
	return clampi(1 + int(maxf(Vector2(at.x, at.z).length() - 60.0, 0.0) / 85.0) + absi(hash([k, snappedi(int(at.x), 4), snappedi(int(at.z), 4)])) % 2, 1, 30)
func top(b: Beast) -> float: return (PLUCK.get(b.kind, Beast.HP[b.kind]) if b.uid != "" else Beast.HP[b.kind]) * (1.0 + 0.09 * (b.lv - 1))
func fierce(b: Beast) -> float: # how hard it hits
	var n := 1.0 + 0.06 * (b.lv - 1)
	if b.uid == "": return n
	var r := rec(b.uid)
	return n * (1.0 + r.get("bond", 0.0) * 0.002) * company(b)
func company(b: Beast) -> float: # who it is out with
	for o in nodes.values():
		if not ok(o) or o == b or o.far: continue
		if paired(PAIRS, b.kind, o.kind): return 1.15
		if paired(RIVALS, b.kind, o.kind) and rec(b.uid).get("know", {}).get(o.uid, 0.0) < 600.0: return 0.85
	return 1.0
func paired(l: Array, a: String, z: String) -> bool: return l.any(func(q): return a != z and a in q and z in q)
static func against(t: String, k: String) -> float: # 1.5 and up is a lot, under 1 is a little
	if not TYPES.has(t): return 1.0
	var n := 1.0
	for o in OF.get(k, []):
		if o in TYPES[t][1]: n *= 1.5
		elif t in TYPES[o][1]: n *= 0.67
	return n
func might() -> float: return main.might() if by == null else 1.0
func rec(uid: String) -> Dictionary:
	for r in all: if r.uid == uid: return r
	return {}
func belt() -> Array: return all.filter(func(r): return r.at == Vector3.INF)
func out_now() -> Array: return belt().filter(func(r): return r.out)
func title(r: Dictionary) -> String: return r.name if r.name != "" else ("Goohawk" if r.kind == "goohawk" else ("Thig" if r.kind == "thig" else str(Wild.NAMES.get(r.kind, r.kind.capitalize()))))
func label(b: Beast) -> String: return b.called if b.called != "" else title({"name": "", "kind": b.kind})

# ---------- being hit ----------
func land(b: Beast, n: float) -> float: # every hit on a wild beast goes through here
	var k := against(ty, b.kind); n *= k
	b.grudge = by if by else main.player; b.grudge_t = 11.0
	if not by: prey = b; prey_t = 9.0
	pop(b.mid() + Vector3(0, Beast.SIZE[b.kind], 0), str(maxi(roundi(n), 1)) + ("!" if k > 1.2 else ""), Color("ffd84a") if k > 1.2 else (Color(0.7, 0.75, 0.85) if k < 0.9 else Color.WHITE), 26 if k > 1.2 else 20)
	return n
func finish(b: Beast) -> bool: # it is lying there. Only you can end it, and not with the same blow that knocked it over
	return by == null and b.down < 9.0
func floor_(b: Beast) -> bool: # nothing left in it. True: it is only knocked out
	if b.down > 0: b.down = 0.0; stars(b, false); return false
	reward(b)
	if not EASE.has(b.kind): return false
	moves.stop(b); b.hp = 1.0; b.down = 10.0; b.mood = "calm"; b.mood_t = 0.0; b.grudge_t = 0.0; b.flying = false; b.pace = 0.0; b.still = 0.0; b.dread = 0.0
	if b is Wild: b.phase = "roam"; b.wind = 0.0
	stars(b, true); pop(b.mid() + Vector3(0, 0.9, 0), "Knocked out", Color("ffe88a"), 24); Kit.sfx("fall", 0, 1.2, b.position, main.player.position)
	main.tip("downed", "It is knocked out for a moment. Throw a Beast Jar now. Hitting it again finishes it")
	return true
func stars(b: Beast, on: bool) -> void:
	if b.has_node("stars"): b.get_node("stars").queue_free(); b.get_node("stars").name = "gone"
	if not on: return
	var n := Node3D.new()
	n.name = "stars"; b.add_child(n); n.position.y = Beast.SIZE[b.kind] * 1.1 + 0.35
	for i in 4:
		var s := Kit.sprite("spark", 0.24, 1.0)
		s.material_override = Kit.mat("spark", {"bill": 1.0, "glow": 1.0, "tint": Color(1, 0.9, 0.4)}); n.add_child(s); s.position = Vector3(cos(i * PI / 2), 0, sin(i * PI / 2)) * 0.42
func lie(b: Beast, dt: float) -> void: # on its side, seeing stars
	b.down -= dt
	var k := 1.0 - exp(-dt * 9.0)
	var m: float = Beast.MID[b.kind]
	b.position.y = lerpf(b.position.y, main.land.y(b.position.x, b.position.z), k)
	b.body.rotation = b.body.rotation.lerp(Vector3(0, 0, 1.45), k); b.body.position = b.body.position.lerp(Vector3(m * 0.8, Beast.SIZE[b.kind] * 0.42, 0), k)
	b.head.rotation = b.head.rotation.lerp(Vector3(-0.35, sin(b.t * 2.0) * 0.1, 0.2), k); b.body.scale = Vector3.ONE * (1.0 + sin(b.t * 3.0) * 0.015)
	for i in b.limbs.size(): b.limbs[i].rotation.x = lerpf(b.limbs[i].rotation.x, 0.3 * (1 if i % 2 else -1) + (sin(b.t * 14.0 + i) * 0.12 if b.down < 2.5 else 0.0), k)
	if b.has_node("stars"): b.get_node("stars").rotation.y += dt * 4.0
	if b.down <= 0: wake(b, 0.35)
func wake(b: Beast, part: float) -> void:
	b.down = 0.0; stars(b, false); b.hp = maxf(b.hp, top(b) * part); b.body.rotation = Vector3.ZERO; b.body.position = Vector3.ZERO; b.body.scale = Vector3.ONE; b.vel = Vector3(0, 2, 0); b.bite = 0.8; b.think = 0.0
	b.mood = "angry" if b.kind != "goohawk" or randf() < 0.5 else "flee"; b.mood_t = 9.0; b.grudge = main.player; b.grudge_t = 9.0 if b.mood == "angry" else 0.0
	main.magic.burst(b.mid(), Color(1, 0.9, 0.7), 14, 3.5); Kit.sfx({"thig": "squeal", "goohawk": "squawk", "lion": "growl"}.get(b.kind, "grunt"), 2, 1.1, b.position, main.player.position)
	if b.kind == "goohawk": b.hop_to(b.spot())
func harm(b: Beast, n: float, from: Node3D) -> void: # one of yours is hit
	if b.far: main.net.tell(["palhit", b.nid, n], true, b.owner_); return
	if not b.alive or b.born > 0: return
	if b.hard > 0: n *= 0.55
	b.hp -= n; b.flash = 0.25; b.calm_t = 0.0
	if ok(from): b.grudge = from; b.grudge_t = 8.0
	pop(b.mid() + Vector3(0, Beast.SIZE[b.kind], 0), str(maxi(roundi(n), 1)), Color("ff8a7a"), 18); main.magic.burst(b.mid(), Color(1, 0.7, 0.6), 6, 2.5)
	if b.hp > 0: return
	var r := rec(b.uid)
	if not r: return
	r.ko = true; r.hp = 0.0; Kit.sfx("fall", 0, 1.3, b.position, main.player.position)
	main.say("%s is knocked out and back in its jar. It rests fastest at home or by a fire" % title(r), 5.0); put_away(b)
func bump(b: Wild) -> void: # the ones without moves of their own hit back at whoever is in reach
	if b.bite > 0 or b.grudge_t <= 0 or not ok(b.grudge) or not b.grudge is Beast or b.grudge.uid == "" or b.still > 0: return
	if b.position.distance_to(b.grudge.position) > Beast.SIZE[b.kind] + Beast.SIZE[b.grudge.kind] + 1.0: return
	b.bite = 1.7; b.push = (b.grudge.position - b.position).normalized() * 5.0; b.cry(1.0, 0); moves.hit(b, b.grudge, 9.0, OF[b.kind][0], (b.grudge.position - b.position).normalized() * 5.0)
func reward(b: Beast) -> void: # beaten together
	for u in nodes:
		var o: Beast = nodes[u]
		if not ok(o) or o.far or o.position.distance_to(b.position) > 32: continue
		var r := rec(u)
		if not r or r.at != Vector3.INF: continue
		r.xp += 8 + b.lv * 5; bond(r, 1.5)
		while r.lv < 30 and r.xp >= need(r.lv):
			r.xp -= need(r.lv); r.lv += 1; o.lv = r.lv; o.hp = top(o)
			pop(o.mid() + Vector3(0, 0.8, 0), "Level %d" % r.lv, Color("9cff8a"), 26); main.magic.burst(o.mid(), Color(0.6, 1, 0.5), 26, 4); Kit.sfx("learn", -4, 1.4)
static func need(lv: int) -> int: return 16 + lv * 12
func bond(r: Dictionary, n: float) -> void:
	var was: float = r.bond
	r.bond = clampf(was + n, 0.0, 100.0)
	if was < 30.0 and r.bond >= 30.0 and TEACHES.has(r.kind) and not main.magic.known.has(TEACHES[r.kind]): main.magic.learn(TEACHES[r.kind])
func pop(at: Vector3, t: String, c: Color, px := 20) -> void:
	pops.append({"at": at + Vector3(randf_range(-0.2, 0.2), 0, 0), "t": 0.0, "s": t, "c": c, "px": px})
	if pops.size() > 24: pops.pop_front()

# ---------- the jar ----------
func asleep(b: Beast) -> bool: return b.still > 0 or b is Wild and (b.stun > 0)
func back_turned(b: Beast) -> bool: return ((main.player.position - b.position) * Vector3(1, 0, 1)).normalized().dot(-b.global_basis.z) < -0.25
func chance(b: Beast) -> float: # never told as a number, only as a colour
	if not EASE.has(b.kind): return 0.0
	if b.tame: return 1.0
	var e: float = EASE[b.kind]
	var c := e
	if b.down <= 0:
		c = e * 0.32 * pow(1.0 - clampf(b.hp / top(b), 0, 1), 1.4)
		if asleep(b): c = c * 1.5 + 0.08
		if back_turned(b) and b.mood == "calm": c += 0.05
		else: c += 0.004
	c *= clampf(1.0 - 0.018 * (b.lv - 1), 0.45, 1.0)
	if main.foggy > 0.35 or main.living.now == "rain": c *= 1.15 # it cannot tell where you are
	if b.kind == "goohawk": c += 0.08 * b.trust
	if b.kind == "lion" and main.is_night(): c *= 0.85
	return clampf(c, 0.002, 0.95)
static func odds(c: float) -> Color: return Color("ff4a3c") if c < 0.09 else (Color("ff9a3c") if c < 0.27 else (Color("ffe04a") if c < 0.5 else Color("6cff6a")))
static func odds_word(c: float) -> String: return "Hardly a chance" if c < 0.09 else ("Risky" if c < 0.27 else ("Maybe" if c < 0.5 else "Now!"))
func jar_node() -> Node3D:
	if not jar_mesh:
		var g := Geo.new()
		Wares.jar(g, 0.19, 0.44, Color(1.25, 0.75, 0.4)); g.tube("bark", [Vector3(0, 0.36, 0), Vector3(0, 0.4, 0)], [0.19, 0.18], 9, 1, Color(1.6, 1.1, 0.5))
		jar_mesh = g.mesh({"glow": 0.25})
	var n := Node3D.new()
	add_child(n); Kit.show_mesh(jar_mesh, n, Vector3(0, -0.22, 0))
	var g2 := Geo.new()
	g2.ball("white*glow", Vector3(0, -0.04, 0), Vector3(0.13, 0.15, 0.13), 5, 8)
	var l := Kit.show_mesh(g2.mesh(), n); l.name = "glow" # what is inside
	var s := Kit.sprite("spark", 0.95, 1.0)
	s.name = "light"; n.add_child(s); shine(n, Color(0.8, 0.95, 1)); return n
func shine(n: Node3D, c: Color) -> void: (n.get_node("light") as MeshInstance3D).material_override = Kit.mat("spark", {"bill": 1.0, "glow": 1.0, "tint": c}); (n.get_node("glow") as MeshInstance3D).material_override = Kit.mat("white", {"glow": 1.0, "tint": c})
func fling() -> void:
	var c: Camera3D = main.player.cam
	var n := jar_node()
	n.global_position = c.global_position - c.global_basis.z * 0.6 + c.global_basis.x * 0.2
	jars.append({"n": n, "v": -c.global_basis.z * 18.0 + Vector3(0, 2.8, 0), "t": 0.0, "phase": "fly", "id": "%x" % randi(), "c": Color(0.8, 0.95, 1)}); main.player.jab = 1.0; Kit.sfx("cast", -8, 1.3)
func smash(j: Dictionary) -> void:
	main.magic.burst(j.n.global_position, Color(0.85, 0.95, 1), 14, 4, "spark", 0.14); Kit.sfx("shatter", 0, 1.0, j.n.global_position, main.player.position); drop_jar(j)
func drop_jar(j: Dictionary) -> void: jars.erase(j); j.n.queue_free(); main.net.tell(["jar", j.id, Vector3.INF, Color.WHITE]) if main.net.on else null
func fly_jar(j: Dictionary, dt: float) -> void:
	j.v.y -= 11.0 * dt; j.n.rotation.x += dt * 9.0
	var a: Vector3 = j.n.global_position
	var z: Vector3 = a + j.v * dt
	for b in main.herd.all:
		if not b.alive or not b.visible or b.uid != "" or b.jarred or b == main.mount or b.stall != Vector3.INF: continue
		if Geometry3D.get_closest_point_to_segment(b.mid(), a, z).distance_to(b.mid()) < Beast.SIZE[b.kind] + 0.35: j.n.global_position = b.mid(); struck(j, b); return
	var h: Dictionary = main.ray(a, z, 1 | 2 | 4)
	j.n.global_position = h.position if h else z
	if h: main.drop("beastjar", h.position + h.normal * 0.3); Kit.sfx("clack", -6, 1.4, h.position, main.player.position); drop_jar(j) # a miss costs nothing but time
	elif j.t > 5.0 or z.y < -0.3: main.drop("beastjar", Vector3(z.x, maxf(z.y, 0.1), z.z)); drop_jar(j)
func struck(j: Dictionary, b: Beast) -> void:
	if not EASE.has(b.kind): main.say("A jar cannot hold a %s yet" % label(b)); smash(j); return
	if not main.net.yours(b): main.say("It belongs to %s" % main.net.called(b.owner_)); smash(j); return
	main.net.take_over(b)
	var c := chance(b)
	var got := randf() < c
	if not got and b.down <= 0 and not asleep(b) and not back_turned(b) and b.hp > top(b) * 0.8: # it saw that coming
		b.turn_to(main.player.position - b.position, 1.0, 20); pop(b.mid() + Vector3(0, 0.8, 0), "Smacked it away", Color("ff9a7a"), 22); Kit.sfx("whack", 2, 1.2, b.position, main.player.position)
		smash(j); wake(b, 0.0); return
	moves.stop(b); b.jarred = true; b.vel = Vector3.ZERO; b.push = Vector3.ZERO
	j.b = b; j.got = got; j.c = odds(c); j.was = b.position; j.hurt = b.hp < top(b) * 0.95 or b.down > 0; j.phase = "in"; j.t = 0.0; j.shakes = 3 if got else (2 if randf() < c + 0.3 else randi() % 2); j.done = 0; j.v = Vector3.ZERO; j.n.rotation = Vector3.ZERO
	shine(j.n, j.c); Kit.sfx("flush", -4, 1.7, b.position, main.player.position)
func hold_jar(j: Dictionary, dt: float) -> void:
	var n: Node3D = j.n
	if not ok(j.b): smash(j); return
	var b: Beast = j.b
	match j.phase:
		"in":
			var k := smoothstep(0.0, 0.6, j.t)
			b.body.scale = Vector3(lerpf(1.0, 0.04, k), lerpf(1.0, 0.04, k * k), lerpf(1.0, 0.04, k)); b.rotation.y += dt * 22.0 * k; b.position = (j.was as Vector3).lerp(n.global_position, k)
			if randf() < dt * 60: main.magic.burst(b.position.lerp(n.global_position, randf()), j.c, 1, 0.8, "spark", 0.2)
			if j.t > 0.6: b.visible = false; b.body.visible = false; j.phase = "fall"; j.t = 0.0; Kit.sfx("clack", 0, 0.9, n.global_position, main.player.position)
		"fall":
			j.v.y -= 12.0 * dt; n.position += j.v * dt
			var g: float = maxf(main.land.y(n.position.x, n.position.z), 0.0) + 0.23
			if n.position.y <= g: n.position.y = g; j.phase = "shake"; j.t = 0.0; j.v = Vector3.ZERO; Kit.sfx("clack", -4, 0.8, n.position, main.player.position)
		"shake":
			var s: float = j.t - 0.35
			n.rotation.z = sin(s * 30.0) * 0.42 * maxf(1.0 - s / 0.4, 0.0) if s > 0 else 0.0; n.get_node("light").scale = Vector3.ONE * (1.0 + 0.6 * maxf(sin(s * 9.0), 0))
			if s > 0 and not j.get("rang", false): j.rang = true; Kit.sfx("clack", -2, 1.0 + 0.15 * j.done, n.position, main.player.position); main.magic.burst(n.position + Vector3(0, 0.2, 0), j.c, 5, 1.6, "spark", 0.14)
			if j.t > 1.0:
				j.t = 0.0; j.rang = false; j.done += 1
				if j.done < j.shakes: return
				if j.got: caught(j, b)
				else: broke(j, b)
func broke(j: Dictionary, b: Beast) -> void:
	b.jarred = false; b.visible = true; b.body.visible = true; b.position = main.herd.on_land(j.n.position.x, j.n.position.z)
	var was: bool = b.down > 0
	smash(j); main.say("It broke out"); wake(b, 0.3 if was else 0.0)
	if b.kind == "thig" and b.mood == "angry": main.herd.rally(b, 14.0)
func caught(j: Dictionary, b: Beast) -> void:
	var at: Vector3 = j.n.position
	var r := {"uid": "%08x%04x" % [randi(), randi() % 65536], "kind": b.kind, "v": b.v, "name": b.called, "lv": mini(b.lv + (2 if j.hurt and not b.tame else 0), 30), "xp": 0, "bond": 40.0 if b.tame else (30.0 if not j.hurt else 0.0), "how": "friend" if b.tame else ("beaten" if j.hurt else "sneak"), "hp": 0.45 if j.hurt and not b.tame else 1.0, "ko": false, "out": false, "at": Vector3.INF, "day": main.days, "know": {}}
	stars(b, false); b.down = 0.0; b.jarred = false; b.body.visible = true; b.body.scale = Vector3.ONE; b.body.rotation = Vector3.ZERO; b.body.position = Vector3.ZERO
	if b.tame: main.herd.all.erase(b); b.queue_free()
	else:
		b.alive = false; b.visible = false; b.gone_day = main.days
		if b is Wild and b.id != "": main.herd.gone[b.id] = main.days; main.net.dead(b.id, main.days)
	main.magic.burst(at + Vector3(0, 0.2, 0), Color(1, 0.9, 0.4), 40, 5); main.magic.burst(at + Vector3(0, 0.2, 0), j.c, 20, 3); Kit.sfx("learn", 0, 1.25); drop_jar(j)
	var room := belt().size() < BELT
	all.append(r)
	main.fanfare("i_beastjar", "gold", "You caught a %s" % title({"name": "", "kind": r.kind}), HOW[r.how] + ("" if room else ". Your belt is full, so it waits at home"))
	main.magic.deeds["caught"] = main.magic.deeds.get("caught", 0) + 1; main.save_t = minf(main.save_t, 5.0); main.tip("palwheel", "Hold T to see your beasts and tell them what to do")
	if not room: r.at = main.home_at() if main.home != Vector3.INF else at; return
	if out_now().size() < OUT: r.out = true
	if r.name != "": return
	await get_tree().create_timer(2.4).timeout
	if is_inside_tree() and main.mode == "play" and nodes.has(r.uid) and ok(nodes[r.uid]) and main.fighting <= 0 and not main.robot: main.name_beast(nodes[r.uid])

# ---------- out and in ----------
func clear_at(q: Vector3) -> bool: return main.land.y(q.x, q.z) > 0.8 and absf(main.land.y(q.x, q.z) - main.player.position.y) < 4.5 and main.build.room_at(q) < 0 and not main.sites.inside(q) and not main.arts.in_dome(q) and main.nature.pool_at(q, 0.5).is_empty() and not main.nature.near(q, 1.2).any(func(d): return d.gone < 0 and Nature.big(d.k))
func by_you() -> Vector3:
	for q in [Vector2(1.6, -2.2), Vector2(-1.6, -2.2), Vector2(2.2, 0.6), Vector2(-2.2, 0.6), Vector2(1.4, 2.6), Vector2(-1.4, 2.6), Vector2(0, 3.4), Vector2(3.6, -1), Vector2(-3.6, -1), Vector2(0, -4)]:
		var p: Vector3 = main.player.position + main.player.basis * Vector3(q.x, 0, q.y)
		if clear_at(p) and not nodes.values().any(func(o): return ok(o) and o.position.distance_to(p) < 1.3): return main.herd.on_land(p.x, p.z)
	return Vector3.INF
func send(r: Dictionary, at: Vector3) -> void:
	var b: Beast = main.herd.add(r.kind, r.v, at)
	b.uid = r.uid; b.lv = r.lv; b.tame = true; b.trust = 3; b.called = r.name; b.position = at; b.home = at; b.goal = at; b.hp = top(b) * clampf(r.hp, 0.05, 1.0); b.born = 0.55; b.flying = false; b.perched = at; b.cd = [0.0, 2.0, 4.0, 7.0]; b.rotation.y = main.player.yaw
	nodes[r.uid] = b; main.magic.burst(at + Vector3(0, 0.6, 0), Color(1, 0.95, 0.7), 18, 3.5); Kit.sfx("puff", 0, 1.3, at, main.player.position)
func put_away(b: Beast) -> void:
	note(b); moves.stop(b); nodes.erase(b.uid); main.magic.burst(b.mid(), Color(0.8, 0.95, 1), 16, 3); main.herd.all.erase(b); b.queue_free()
func note(b: Beast) -> void: # from the beast to its record
	var r := rec(b.uid)
	if r and not r.ko: r.hp = clampf(b.hp / top(b), 0.02, 1.0); r.name = b.called
func swap(i: int) -> void: # what the wheel does with the one you let go on
	var l := belt()
	if i >= l.size(): return
	var r: Dictionary = l[i]
	if r.ko: main.say("%s needs to rest first" % title(r)); Kit.sfx("nope", -6); return
	if r.out:
		r.out = false
		if nodes.has(r.uid) and ok(nodes[r.uid]): put_away(nodes[r.uid])
		Kit.sfx("clack", -4, 1.2); return
	var o := out_now()
	if o.size() >= OUT: # the more tired one goes in
		o.sort_custom(func(a, z): return a.hp < z.hp); o[0].out = false
		if nodes.has(o[0].uid) and ok(nodes[o[0].uid]): put_away(nodes[o[0].uid])
	r.out = true; tick = 0.0
func settle_here(i: int) -> void: # it lives here from now on
	var l := belt()
	if i >= l.size(): return
	var r: Dictionary = l[i]
	var at := by_you()
	if at == Vector3.INF: main.say("There is no room for it here"); return
	if nodes.has(r.uid) and ok(nodes[r.uid]): put_away(nodes[r.uid])
	r.out = false; r.at = at; main.say("%s lives here now. Press E to take it along again" % title(r)); tick = 0.0
func mind(dt: float) -> void: # twice a second: who should be here, and who should not
	cosy = main.safe or main.build.things.any(func(q): return q.kind in ["hearth", "campfire", "firebowl"] and Yard.lit(q) and q.node.global_position.distance_to(main.player.position) < 5.0)
	var high: bool = main.player.position.y - main.land.y(main.player.position.x, main.player.position.z) > 5.0 or main.player.under or main.broom.riding
	for u in nodes.keys():
		if not ok(nodes[u]): nodes.erase(u)
		elif not rec(u): put_away(nodes[u])
	for r in all:
		var b: Beast = nodes.get(r.uid)
		var home: bool = r.at != Vector3.INF
		if b:
			note(b)
			var d: float = b.position.distance_to(main.player.position)
			if d > (95.0 if home else 42.0) or not home and not r.out: put_away(b)
		else:
			r.hp = minf(r.hp + dt * (0.025 if cosy or home else 0.004), 1.0)
			if r.ko and r.hp >= 0.4: r.ko = false; main.say("%s is awake again" % title(r)); Kit.sfx("twinkle", -8, 1.2)
			if home and not r.ko and Vector2(r.at.x - main.player.position.x, r.at.z - main.player.position.z).length() < 75.0: send(r, main.herd.on_land(r.at.x, r.at.z))
			elif r.out and not r.ko and not high and main.mode != "dead":
				var at := by_you()
				if at != Vector3.INF: send(r, at)
	var l: Array = nodes.values().filter(func(o): return ok(o) and not o.far and rec(o.uid).get("at", Vector3.ZERO) == Vector3.INF)
	if l.size() == 2: # time together
		for i in 2: var r := rec(l[i].uid); r.know[l[1 - i].uid] = r.know.get(l[1 - i].uid, 0.0) + dt
	seen = main.struck(24.0) if main.mode == "play" and not main.building else null

# ---------- what you tell them ----------
func tell_all(o: String) -> void:
	if out_now().is_empty(): main.say("You have no beasts out. Hold T and pick one"); return
	order = o; order_t = 6.0; post = main.player.position; quarry = null
	for q in nodes.values():
		if ok(q) and not q.far: q.think = 0.0; if o in ["come", "stay"]: moves.stop(q); q.grudge_t = 0.0
	match o:
		"attack":
			var f: Node3D = main.struck(34.0)
			quarry = f if f and can_reach(f) else null
			if quarry: main.magic.burst(quarry.mid() + Vector3(0, 0.9, 0), Color(1, 0.4, 0.3), 10, 2.0); main.say("Get it!")
			else: main.say("They look for a fight")
		"come": prey_t = 0.0; main.say("Come here")
		"stay": main.say("Stay")
		"defend": main.say("Stay close")
	Kit.sfx("cast", -8, 1.5)
	for r in out_now(): # one you beat has a mind of its own
		if r.how == "beaten" and r.bond < 20 and randf() < 0.3 and nodes.has(r.uid) and ok(nodes[r.uid]): nodes[r.uid].sulk = 4.0; pop(nodes[r.uid].mid() + Vector3(0, 0.8, 0), "Not listening", Color("d0b0ff"), 20)
func quick() -> void: # Z: get that one. Or, with nothing there: come back
	if out_now().is_empty(): main.say("You have no beasts out. Hold T and pick one"); return
	var f: Node3D = main.struck(34.0)
	tell_all("attack" if f and can_reach(f) else ("come" if order in ["attack", "stay"] else "defend"))
func can_reach(f: Node3D) -> bool: return ok(f) and f.alive and not (f is Beast and (f.down > 0 or f.jarred or f.uid != ""))
func threat(f: Node3D, b: Beast) -> bool:
	var d: float = f.mid().distance_to(main.player.position)
	if f == prey and prey_t > 0 or b.grudge_t > 0 and f == b.grudge: return true
	if not f is Beast: return d < 18.0 and not main.safe
	if f is Wild and f.kind == "lion" and f.phase in ["stalk", "run"] and d < 13: return true
	return f.mood == "angry" and d < 20.0 or f.grudge_t > 0 and ok(f.grudge) and f.grudge is Beast and f.grudge.uid != ""
func choose(b: Beast) -> Node3D:
	if b.sulk > 0 or order == "come" and order_t > 0 or main.mode == "dead": return null
	var l: Array = main.foes().filter(func(f): return can_reach(f) and (b.kind == "goohawk" or absf(f.mid().y - b.mid().y) < 3.6 and not (f is Beast and f.kind in Wild.WET)) and f.mid().distance_to(b.position) < 26.0)
	if order == "attack":
		if quarry and can_reach(quarry) and quarry in l: return quarry
		var w := l.filter(func(f): return threat(f, b) or order_t > 0 and f is Beast and f.kind in Wild.FIERCE)
		if w.is_empty() and order_t <= 0: order = "defend"
		return nearest(w, b)
	if order == "stay": return nearest(l.filter(func(f): return threat(f, b) and f.mid().distance_to(post) < 9.0), b)
	return nearest(l.filter(func(f): return threat(f, b)), b)
func nearest(l: Array, b: Beast) -> Node3D:
	var best: Node3D = null
	var d := 1e9
	for f in l:
		var z: float = f.mid().distance_to(b.position) - (6.0 if f == b.act.get("foe") else 0.0)
		if z < d: d = z; best = f
	return best

# ---------- every frame, for each of yours ----------
func clocks(b: Beast, dt: float) -> void:
	b.t += dt; b.think -= dt; b.bite -= dt; b.flash -= dt; b.blocked -= dt; b.detour -= dt; b.talk -= dt; b.chew -= dt; b.sulk -= dt; b.calm_t += dt
	for i in 4: b.cd[i] -= dt
	b.grudge_t -= dt; b.hard -= dt; b.push = b.push.lerp(Vector3.ZERO, 1.0 - exp(-dt * 4.0))
func run(b: Beast, dt: float) -> void:
	if not main.mode in ["play", "panel", "notes", "cauldron", "name", "store", "dead", "spells", "plans"] and not (main.net.on and not main.stopped()): return
	var r := rec(b.uid)
	if not r: b.visible = false; return
	clocks(b, dt)
	var p: Player = main.player
	b.visible = true
	if b.born > 0: # out of the jar
		b.born -= dt; var k := 1.0 - clampf(b.born / 0.55, 0, 1)
		b.body.scale = Vector3.ONE * maxf(k * (1.0 + sin(k * PI) * 0.35), 0.03); b.body.rotation.y = (1.0 - k) * 9.0; return
	b.body.rotation.y = 0.0 if not b.act else b.body.rotation.y
	if b.calm_t > 5.0: b.hp = minf(b.hp + dt * top(b) * 0.02, top(b))
	var foe: Node3D = null
	if b.act: moves.step(b, dt)
	else:
		foe = choose(b) if r.at == Vector3.INF else null
		if foe: fight(b, foe, dt)
		elif r.at != Vector3.INF: loiter(b, r.at, dt)
		elif order == "stay": loiter(b, post, dt, 3.0)
		else: follow(b, p, dt)
	if not b.act: gait(b, dt, foe, p); b.body.scale = Vector3.ONE * (1.0 + maxf(b.flash, 0) * 0.5)
	if not b.act or b.act.get("solid", true): b.apart()
	if b.talk <= 0: b.talk = randf_range(18, 45); chat(b)
func chat(b: Beast) -> void:
	if b.kind == "goohawk": b.say(["hello", "pretty", "goo", "whos", "drip"].pick_random())
	else: Kit.sfx({"thig": "oink", "lion": "growl"}.get(b.kind, "squeak"), -7, randf_range(0.9, 1.15), b.position, main.player.position)
func brawl(b: Beast, dt: float) -> void: # a wild one, with the same moves
	var p: Player = main.player
	for i in 4: b.cd[i] -= dt
	b.grudge_t -= dt; b.hard -= dt
	if b.act: moves.step(b, dt); return
	var foe: Node3D = b.grudge if b.grudge_t > 0 and ok(b.grudge) and b.grudge.position.distance_to(b.position) < 26 else null
	if foe is Beast and (foe.uid == "" or not foe.alive): foe = null
	if foe == p and (main.safe or main.feel("shade") or main.mode == "dead"): foe = null
	if not foe:
		var d := 20.0
		if not main.safe and not main.feel("shade") and main.mode != "dead" and p.position.distance_to(b.position) < d: foe = p; d = p.position.distance_to(b.position)
		for o in main.herd.all: if o.uid != "" and o.alive and o.position.distance_to(b.position) < d: foe = o; d = o.position.distance_to(b.position)
	if foe: fight(b, foe, dt)
	else:
		b.mood = "calm"; b.think = 0.0; b.grudge_t = 0.0
		if b is Wild: b.phase = "leave"; b.rest = 4.0
		elif b.kind == "goohawk": b.hop_to(b.spot())
	if not b.act: gait(b, dt, foe, p)
func fight(b: Beast, foe: Node3D, dt: float) -> void:
	var at := Moves.mid_of(foe)
	var flat := ((at - b.position) * Vector3(1, 0, 1)).length()
	var big: float = Beast.SIZE[foe.kind] if foe is Beast else 0.5
	if b.bite <= 0:
		for i in [3, 2, 1, 0]:
			var m: Array = Moves.LIST[b.kind][i]
			if b.cd[i] > 0 or flat > m[3] + big: continue
			if i == 3 and foe is Beast and foe.uid == "" and foe.hp < 14.0 and b.uid != "": continue # not worth it
			if i == 2 and b.kind == "thig" and b.hp > top(b) * 0.65: continue
			if i == 1 and flat < 2.2 and b.cd[0] <= 0: continue
			moves.start(b, i, foe); return
	if b.kind == "goohawk": # round and round, just out of reach
		var a := b.t * 0.7 + (3.0 if b.uid == "" else 0.0)
		fly(b, at + Vector3(cos(a), 0, sin(a)) * 4.6 + Vector3(0, 1.7 + sin(b.t * 2.1) * 0.4, 0), PACE[b.kind], dt, at)
	elif flat > 1.3 + big: b.walk(at, PACE[b.kind] * (1.0 if b.uid != "" else 0.92), dt)
	else: # circles while it gets its breath back
		var side := (at - b.position).cross(Vector3.UP).normalized() * (1 if b.get_index() % 2 else -1)
		b.walk(b.position + side * 2.0, 2.0, dt); b.turn_to(at - b.position, dt, 12.0)
func side_of(b: Beast) -> Vector3:
	var i := nodes.values().find(b) % 2
	return Vector3(1.9 if i == 0 else -1.9, 0, 1.3)
func follow(b: Beast, p: Player, dt: float) -> void:
	var to: Vector3 = p.position + p.basis * side_of(b)
	var d := ((to - b.position) * Vector3(1, 0, 1)).length()
	if b.kind == "goohawk":
		if d > 2.6 or p.velocity.length() > 2.0: b.flying = true; fly(b, to + Vector3(0, 1.8, 0), clampf(d * 1.6, 3.0, 12.0), dt)
		elif b.flying: # comes down next to you
			var f := b.floor_at(to)
			fly(b, f, 4.0, dt)
			if b.position.distance_to(f) < 0.4: b.flying = false; b.position = f; b.vel = Vector3.ZERO
		else: b.turn_to(p.position - b.position, dt, 3.0)
		return
	if d > 2.4 or d > 1.0 and b.pace > 1.0: b.walk(to, clampf(d * 1.5, 2.0, 9.5), dt); b.calm_t = maxf(b.calm_t, 0.0)
	else:
		b.pace = lerpf(b.pace, 0.0, 1.0 - exp(-dt * 8.0)); b.settle(dt)
		var o := other(b)
		if o and paired(RIVALS, b.kind, o.kind) and rec(b.uid).get("know", {}).get(o.uid, 0.0) < 600.0: # they do not like each other
			b.turn_to(o.position - b.position, dt, 4.0)
			if fmod(b.t, 11.0) < dt: Kit.sfx("growl" if b.kind == "lion" else "oink", -4, 0.8, b.position, p.position); b.push = (o.position - b.position).normalized() * 3.0
			if b.push.length() > 0.4: b.position += b.push * dt
		else: b.turn_to(p.position - b.position, dt, 2.5)
func other(b: Beast) -> Beast:
	for o in nodes.values(): if ok(o) and o != b and not o.far and rec(o.uid).get("at", Vector3.ZERO) == Vector3.INF: return o
	return null
func loiter(b: Beast, at: Vector3, dt: float, r := 7.0) -> void:
	if b.think <= 0: b.think = randf_range(5, 13); b.home = at; b.stroll(r)
	if b.kind != "goohawk": b.walk(b.goal, 1.4, dt); return
	if b.position.distance_to(b.goal) > 0.4: b.flying = true; fly(b, b.goal, 4.0, dt)
	else: b.flying = false; b.vel = Vector3.ZERO
func fly(b: Beast, to: Vector3, speed: float, dt: float, look := Vector3.INF) -> void:
	b.flying = true; b.perched = Vector3.INF
	var w := to - b.position
	b.vel = b.vel.lerp(w.normalized() * minf(speed, w.length() * 3.0), 1.0 - exp(-dt * 4.0)); b.position += (b.vel + b.push) * dt
	b.position.y = maxf(b.position.y, maxf(main.land.y(b.position.x, b.position.z), 0.05)); b.turn_to(look - b.position if look != Vector3.INF else b.vel, dt)
func gait(b: Beast, dt: float, foe: Node3D, p: Player) -> void: # how it holds itself when it is not doing a move
	var k := 1.0 - exp(-dt * 8.0)
	b.body.rotation.z = lerp_angle(b.body.rotation.z, 0.0, k); b.body.position.x = lerpf(b.body.position.x, 0.0, k); b.body.position.z = lerpf(b.body.position.z, 0.0, k)
	match b.kind:
		"thig":
			var sw := sin(b.t * (9.0 if b.pace < 3 else 17.0)) * clampf(b.pace / 2.0, 0, 1) * 0.6
			for i in 4: b.limbs[i].rotation.x = sw * (1 if i in [0, 3] else -1)
			b.head.rotation = b.head.rotation.lerp(Vector3(-0.25 if foe else (sin(b.chew * 16.0) * 0.3 if b.chew > 0 else 0.0), sin(b.t * 0.8) * 0.25 if not foe else 0.0, 0.5 if b.sulk > 0 else 0.0), k); b.body.rotation.x = lerp_angle(b.body.rotation.x, 0.0, k); b.body.position.y = absf(sw) * 0.05
		"lion":
			var w: Wild = b
			var sw := w.legs(4 + w.pace * 1.5, 0.35 + minf(w.pace * 0.05, 0.4), true)
			if w.pace > 6:
				for i in 4: w.limbs[i].rotation.x = sin(w.t * 15 + (0.0 if i < 2 else 2.4)) * 0.85
				w.body.rotation.x = sin(w.t * 15) * 0.09
			else: w.body.rotation.x = lerp_angle(w.body.rotation.x, 0.0, k)
			w.body.position.y = lerpf(w.body.position.y, (-0.1 if foe else 0.0) + absf(sw) * 0.03, k); w.head.rotation = w.head.rotation.lerp(Vector3(sin(w.chew * 16.0) * 0.2 if w.chew > 0 else 0.0, sin(w.t * 0.7) * 0.35 if not foe else 0.0, 0.4 if w.sulk > 0 else 0.0), k)
			w.limbs[4].rotation = Vector3(sin(w.t * 1.7) * 0.15 + (0.5 if foe else 0.0), sin(w.t * 2.3) * 0.4, 0)
		"goohawk":
			var fl := sin(b.t * 17)
			for i in 2:
				var s := 1.0 if i else -1.0
				b.limbs[i].visible = true; b.limbs[i].rotation = b.limbs[i].rotation.lerp(Vector3(0, 0, s * fl * 0.8) if b.flying else Vector3(-0.42, 0, s * -1.36), 1.0 - exp(-dt * (30 if b.flying else 9))); b.limbs[i].scale = b.limbs[i].scale.lerp(Vector3.ONE * (1.0 if b.flying else 0.72), k); b.limbs[i].position.x = s * (0.15 if b.flying else 0.2)
			b.body.rotation.x = lerp_angle(b.body.rotation.x, (-0.35 if foe else -0.75) if b.flying else 0.0, k); b.body.position.y = 0.0 if b.flying else absf(sin(b.t * 2.2)) * 0.02
			b.head.rotation = b.head.rotation.lerp(Vector3((0.2 if foe else 0.6) if b.flying else sin(b.chew * 16) * 0.5 * float(b.chew > 0), sin(b.t * 0.9) * 0.4 if not b.flying else 0.0, 0.5 if b.sulk > 0 else sin(b.t * 0.37) * 0.25), k)

# ---------- E ----------
func seek(c: Vector3, f: Vector3) -> Dictionary:
	for b in nodes.values():
		if not ok(b) or b.far or b.act or b.born > 0 or b.position.distance_to(main.player.position) > 3.8: continue
		var to: Vector3 = b.mid() - c
		if to.dot(f) <= 0 or to.cross(f).length() > maxf(Beast.SIZE[b.kind], 0.5): continue
		var r := rec(b.uid)
		if not r: continue
		var n := title(r)
		var food: bool = main.hand != "" and Kit.FOOD.has(main.hand)
		return {"what": "pal", "d": b, "say": ("Feed " + n if food else ("Take %s along" % n if r.at != Vector3.INF else "Pet %s   (R: name)" % n))}
	return {}
func use(b: Beast) -> void:
	var r := rec(b.uid)
	if not r: return
	if main.hand != "" and Kit.FOOD.has(main.hand) and b.chew <= 0:
		var k: String = main.hand
		main.give(k, -1, false); b.chew = 1.4; b.hp = minf(b.hp + top(b) * 0.35, top(b)); bond(r, 6.0 if b.kind == "goohawk" and k == "blueapple" else 2.5); main.magic.burst(b.mid() + Vector3(0, 0.4, 0), Color(1, 0.6, 0.7), 8, 1.6); Kit.sfx("crunch", -2, 1.1); return
	if r.at != Vector3.INF:
		if belt().size() >= BELT: main.say("Your belt is full"); return
		r.at = Vector3.INF; r.out = out_now().size() < OUT; main.say("%s comes with you" % title(r)); tick = 0.0; return
	if b.chew > 0: return
	b.chew = 1.0; b.sulk = 0.0
	if b.t - b.petted > 45.0 or b.petted == 0.0: b.petted = b.t; bond(r, 2.0)
	main.magic.burst(b.mid() + Vector3(0, 0.5, 0), Color(1, 0.55, 0.7), 6, 1.3); main.player.jab = 0.6; chat(b)

func _process(dt: float) -> void:
	if not main or not main.world: return
	if wheel and (main.mode != "play" or main.grab): wheel = false
	var slow: bool = wheel and not main.net.on
	if slow and not slowed and Engine.time_scale == 1.0: slowed = true; Engine.time_scale = 0.22
	elif slowed and not slow: slowed = false; Engine.time_scale = 1.0
	for q in pops.duplicate():
		q.t += dt; q.at.y += dt * 0.9
		if q.t > 1.1: pops.erase(q)
	if main.stopped(): return
	prey_t -= dt; order_t -= dt; tick -= dt
	gloom = move_toward(gloom, moves.dark, dt * 2.5)
	if tick <= 0: tick = 0.5; mind(0.5)
	if by == null: ty = ""
	for j in jars.duplicate():
		j.t += dt
		if j.phase == "fly": fly_jar(j, dt)
		else: hold_jar(j, dt)
	if main.net.on and jars and Engine.get_process_frames() % 6 == 0: for j in jars: main.net.tell(["jar", j.id, j.n.global_position, j.c], false)
	for g in ghosts.keys():
		ghosts[g].t += dt
		if ghosts[g].t > 1.5: ghosts[g].n.queue_free(); ghosts.erase(g)
func heard_jar(id: String, at: Vector3, c: Color) -> void: # a friend is catching something
	if at == Vector3.INF:
		if ghosts.has(id): main.magic.burst(ghosts[id].n.position, Color(0.9, 0.95, 1), 14, 3); ghosts[id].n.queue_free(); ghosts.erase(id)
		return
	if not ghosts.has(id): ghosts[id] = {"n": jar_node(), "t": 0.0}
	ghosts[id].t = 0.0; ghosts[id].n.position = at; shine(ghosts[id].n, c)

# ---------- saved with you, not with the world ----------
func pack() -> Dictionary:
	for b in nodes.values(): if ok(b): note(b)
	return {"all": all.duplicate(true), "order": order if order != "attack" else "defend", "gave": gave}
func unpack(d: Dictionary) -> void:
	all = d.get("all", []).duplicate(true); order = d.get("order", "defend"); post = main.player.position; gave = d.get("gave", false)
	if gave: return
	gave = true; main.give("beastjar", 4, false); main.tips.erase("jars") # four to begin with. SUGGESTED

# ---------- what you see ----------
func spot(h: Hud, at: Vector3) -> Vector2: # where that is on the screen
	var c: Camera3D = main.player.cam
	return Vector2(-999, -999) if c.is_position_behind(at) else c.unproject_position(at) * h.size / Vector2(main.view.size)
func tag(h: Hud, t: String, p: Vector2, px := 12) -> float: # the name of a type, on its colour
	var w := h.wide(t, px) + 16
	var c := Color(TYPES[t][0])
	h.box_(Rect2(p.x, p.y - px * 0.85, w, px * 1.7), c.darkened(0.25), c.lightened(0.35), int(px * 0.85), 1); h.text(t, Vector2(p.x + w / 2, p.y - 0.5), px); return w + 4
func plate(h: Hud, b: Beast) -> void:
	var p := spot(h, b.mid() + Vector3(0, Beast.SIZE[b.kind] + (0.75 if b.down <= 0 else 1.0), 0))
	if p.x < -900: return
	p = p.clamp(Vector2(120, 110), Vector2(h.size.x - 120, h.size.y - 240))
	var jar: bool = main.hand == "beastjar" and EASE.has(b.kind)
	var n := "%s   Lv %d" % [label(b), b.lv]
	h.text(n, p, 17, Color(1, 0.95, 0.8)); h.meter(Rect2(p.x - 62, p.y + 12, 124, 10), clampf(b.hp / top(b), 0, 1), Color("ff6a5a"))
	var x: float = p.x
	for t in OF[b.kind]: x -= (h.wide(t, 11) + 20) / 2.0
	for t in OF[b.kind]: x += tag(h, t, Vector2(x, p.y + 33), 11)
	if jar:
		var c := chance(b)
		var o := odds(c)
		var q := Vector2(p.x, p.y - 28)
		h.pill(Rect2(q.x - 74, q.y - 14, 148, 28), "p_dark"); h.draw_circle(q + Vector2(-56, 0), 7.0 + sin(Time.get_ticks_msec() * 0.008) * 1.2, o); h.text(odds_word(c), q + Vector2(8, 0), 15, o.lightened(0.3))
func draw(h: Hud, W: float, H: float) -> void:
	var shown := []
	for b in main.herd.all:
		if b.uid == "" and b.alive and b.visible and not b.jarred and not b.tame and (b == seen or b.grudge_t > 0 or b.down > 0) and b.position.distance_to(main.player.position) < 26: shown.append(b)
	for b in shown.slice(0, 4): plate(h, b)
	for q in pops:
		var p := spot(h, q.at)
		if p.x > -900: var s: float = 1.0 + 0.5 * maxf(0.15 - q.t, 0.0) / 0.15; h.text(q.s, p, int(q.px * s), Color(q.c, clampf((1.1 - q.t) * 3.0, 0, 1)))
	var y := H * 0.31
	for r in out_now(): # the two that are out, down the left side
		var c := Vector2(48, y)
		var b: Beast = nodes.get(r.uid) if nodes.has(r.uid) and ok(nodes[r.uid]) else null
		face(h, r, c, 33.0, b == null)
		h.pill(Rect2(c.x + 32, c.y - 25, maxf(h.wide(title(r), 16) + 62, 112), 26), "p_dark"); h.text(title(r), c + Vector2(44, -12), 16, Color.WHITE, false); h.text("Lv %d" % r.lv, c + Vector2(50 + h.wide(title(r), 16), -11), 12, Color(0.8, 0.86, 1), false)
		h.meter(Rect2(c.x + 38, c.y + 5, 104, 9), clampf(b.hp / top(b) if b else r.hp, 0, 1), Color("7ce06a"))
		if b:
			var up := clampf(1.0 - b.cd[3] / Moves.LIST[r.kind][3][4], 0, 1) # the big one is getting ready
			h.meter(Rect2(c.x + 38, c.y + 17, 104, 6), up, Color("ffd84a") if up >= 1.0 else Color("b08a4a"))
			if b.act: h.text(Moves.LIST[r.kind][b.act.i][0] + "!", c + Vector2(38, 34), 14, Color("ffe88a"), false)
		y += 86
	if out_now(): h.keycap("T", Vector2(22, y - 34), 11); h.text(["Attacking", "Coming", "Staying", "Defending you"][["attack", "come", "stay", "defend"].find(order)], Vector2(38, y - 34), 13, Color(0.85, 0.92, 1), false)
func face(h: Hud, r: Dictionary, c: Vector2, rad: float, dim := false) -> void:
	h.draw_texture_rect(Kit.ui("b_" + ("dark" if dim else "blue")), Rect2(c - Vector2(rad, rad), Vector2(rad, rad) * 2), false)
	var t: Texture2D = h.show_.beast(r.kind, r.v)
	if t: h.draw_texture_rect(t, Rect2(c - Vector2(rad, rad) * 0.9, Vector2(rad, rad) * 1.8), false, Color(0.5, 0.5, 0.6) if dim else Color.WHITE)
	h.draw_arc(c, rad + 1.5, -PI / 2, -PI / 2 + TAU, 40, Color(0.03, 0.05, 0.2, 0.8), 5.0, true)
func mini_(k: String, v: int) -> Beast: # one that only stands there
	var b: Beast = Wild.new() if Wild.NAMES.has(k) else Beast.new()
	b.setup(main, k, v, Vector3.ZERO); b.set_process(false); b.rotation = Vector3.ZERO; return b

# ---------- hold T ----------
func open_wheel() -> void:
	if all.is_empty(): main.say("You have no beasts yet. Throw a Beast Jar at one that is knocked out"); return
	wheel = true; pick = -1; main.wheel_at = Vector2.ZERO; Kit.sfx("click")
func close_wheel() -> void:
	if not wheel: return
	wheel = false
	if pick >= 10: tell_all(ORDERS[pick - 10][0])
	elif pick >= 0: swap(pick)
func right_click() -> void:
	if pick < 0 or pick >= 10: return
	wheel = false; settle_here(pick)
func draw_wheel(h: Hud, W: float, H: float) -> void:
	var c := Vector2(W / 2, H / 2 - 6)
	h.draw_rect(Rect2(0, 0, W, H), Color(0.02, 0.03, 0.14, 0.5))
	var at: Vector2 = main.wheel_at
	var d := at.length()
	var l := belt()
	pick = -1
	if d > 26 and d < 122: pick = 10 + posmod(roundi((at.angle() + PI / 2) / (PI / 2)), 4)
	elif d >= 122: pick = posmod(roundi((at.angle() + PI / 2) / (TAU / BELT)), BELT)
	if pick >= 0 and pick < 10 and pick >= l.size(): pick = -1
	h.draw_arc(c, 214, 0, TAU, 64, Color(0.3, 0.5, 1.0, 0.16), 118, true); h.draw_arc(c, 273, 0, TAU, 64, Color(0.75, 0.88, 1, 0.45), 2, true); h.draw_arc(c, 155, 0, TAU, 64, Color(0.75, 0.88, 1, 0.3), 2, true)
	for i in BELT:
		var p := c + Vector2.from_angle(-PI / 2 + i * TAU / BELT) * 214
		var on := pick == i
		var rad := h.swell("pal%d" % i, 62.0 if on else 50.0, 30.0)
		if i >= l.size(): h.draw_texture_rect(Kit.ui("b_dark"), Rect2(p - Vector2(34, 34), Vector2(68, 68)), false, Color(1, 1, 1, 0.45)); continue
		var r: Dictionary = l[i]
		if on or r.out: h.draw_texture_rect(Kit.ui("glow_b"), Rect2(p - Vector2(rad, rad) * 1.35, Vector2(rad, rad) * 2.7), false, Color(1, 0.86, 0.42) if on else Color(0.5, 1, 0.6, 0.8))
		face(h, r, p, rad, r.ko); h.draw_arc(p, rad + 1.5, -PI / 2, -PI / 2 + TAU * clampf(r.hp, 0, 1), 40, Color("ff6a5a") if r.ko else Color("7ce06a"), 5.0, true)
		h.pill(Rect2(p.x - 58, p.y + rad - 14, 116, 26), "p_green" if r.out else ("p_red" if r.ko else "p_dark")); h.text(title(r) + "  " + str(r.lv), Vector2(p.x, p.y + rad - 1), 14)
	for i in 4:
		var q: Array = ORDERS[i]
		h.glass("", c + Vector2.from_angle(-PI / 2 + i * PI / 2) * 76, h.swell("ord%d" % i, 39.0 if pick == 10 + i else 31.0, 20.0), q[3], q[2], "", pick == 10 + i, order != q[0] and pick != 10 + i)
	h.text(ORDERS[pick - 10][1] if pick >= 10 else "", c, 16, Color(1, 0.94, 0.7))
	h.draw_circle(c + at.limit_length(262), 7, Color(0.05, 0.05, 0.2, 0.7)); h.draw_circle(c + at.limit_length(262), 5, Color.WHITE)
	if pick >= 0 and pick < 10: about(h, l[pick], Rect2(c.x + 300 if W > 1180 else W - 316, c.y - 226, 308, 452))
	h.pill(Rect2(W / 2 - 300, H - 40, 600, 32), "capsule"); h.text(ORDERS[pick - 10][4] if pick >= 10 else ("Let go of T: %s.   Right click: let it live here" % ("back in its jar" if pick >= 0 and l[pick].out else "send it out") if pick >= 0 else "Point at a beast or an order, and let go of T"), Vector2(W / 2, H - 24), 15)
func about(h: Hud, r: Dictionary, b: Rect2) -> void:
	h.pane(b, 1); var x := b.position.x + 20; var y := b.position.y + 28
	h.text(title(r), Vector2(x, y), 23, Color(1, 0.94, 0.7), false); h.text("Level %d" % r.lv, Vector2(b.end.x - 78, y), 15); y += 30
	var tx := x
	for t in OF[r.kind]: tx += tag(h, t, Vector2(tx, y), 13)
	y += 28; h.text("Health", Vector2(x, y), 13, Color(0.8, 0.88, 1), false); h.meter(Rect2(x + 62, y - 5, 200, 10), r.hp, Color("7ce06a")); y += 20
	h.text("Bond", Vector2(x, y), 13, Color(0.8, 0.88, 1), false); h.meter(Rect2(x + 62, y - 5, 200, 10), r.bond / 100.0, Color("ff8ab0")); y += 20
	h.text("Growth", Vector2(x, y), 13, Color(0.8, 0.88, 1), false); h.meter(Rect2(x + 62, y - 5, 200, 10), float(r.xp) / need(r.lv), Color("8ab8ff")); y += 27
	for i in 4:
		var m: Array = Moves.LIST[r.kind][i]
		h.text(m[0], Vector2(x, y), 16, Color("ffd84a") if i == 3 else Color.WHITE, false); tag(h, m[1], Vector2(b.end.x - 28 - h.wide(m[1], 11), y), 11); y += 19
		for w in h.wrap_text(m[5], 262, 13): h.text(w, Vector2(x, y), 13, Color(0.82, 0.88, 1), false); y += 16
		y += 8
	for w in h.wrap_text("Knocked out. Resting" if r.ko else HOW[r.how], 262, 13): h.text(w, Vector2(x, y), 13, Color("ffb0a0") if r.ko else Color(0.75, 0.95, 0.8), false); y += 16
