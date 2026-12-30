class_name Magic extends Node3D
# Spells: learning by doing, cooldowns, getting better with use, and mixing.
var main: Node
var deeds := {}
var known := {} # id -> times used
var wait := {}
var orbs: Array[Dictionary] = []
var bolts: Array[Dictionary] = []
var bits: Array[Dictionary] = []
var held := {}
var last_glow := -99.0
var mixes := {}
var now := 0.0

var arts: Arts: # what the beasts and old places teach
	get: return main.arts
func rank(id: String) -> int: # 1 to 5
	var n: int = known.get(id, 0)
	return 1 + int(n >= 10) + int(n >= 30) + int(n >= 70) + int(n >= 140)

func power(id: String) -> int: # rank, helped or held back by your staff's energy
	var e: Array = Kit.ENERGY[main.look.staff.energy]
	return clampi(rank(id) + int(id in e[3]) - int(id in e[4]), 1, 6)
func deed(id: String, n := 1) -> void:
	if known.has(id): return
	deeds[id] = deeds.get(id, 0) + n
	if deeds[id] >= Kit.SPELLS[id][5]: learn(id)
func learn(id: String) -> void:
	if known.has(id): return
	known[id] = 0
	var i: int = main.slots.find("")
	if i >= 0: main.slots[i] = id
	main.fanfare("s_" + id, Kit.SPELLS[id][1], "You learned " + Kit.SPELLS[id][0], Kit.SPELLS[id][3] + (". On key %d" % (i + 1) if i >= 0 else ". Hold F to find it"))
	if known.size() >= 4: main.tip("wheel", "Hold F to see every spell you know, and let go on the one you want")
	Kit.sfx("learn"); main.staff_talk("learn", true)

func burst(p: Vector3, col: Color, n := 8, speed := 3.0, tex := "spark", size := 0.22, ride: Node3D = null) -> void: # ride: something that may be moving
	main.net.spark(p, col, n, speed, tex, size)
	for i in n:
		var s := Kit.sprite(tex, size, 1.0)
		s.material_override = Kit.mat(tex, {"bill": 1.0, "glow": 1.0, "tint": col})
		(ride if ride else self).add_child(s); s.global_position = p
		bits.append({"n": s, "v": Vector3(randf_range(-1, 1), randf_range(0.1, 1.4), randf_range(-1, 1)) * speed, "t": randf_range(0.3, 0.8), "size": 1.0})

func can(id: String) -> bool: return wait.get(id, 0.0) <= 0.0
func used(id: String) -> void:
	var before := rank(id)
	known[id] = known.get(id, 0) + 1
	if id != "echo": arts.last = id; main.pals.last_spell = id
	if id == "mold": deed("flat")
	wait[id] = Kit.SPELLS[id][2] * (1.0 - 0.12 * (rank(id) - 1)) * (0.75 if id in Kit.ENERGY[main.look.staff.energy][3] else (1.3 if id in Kit.ENERGY[main.look.staff.energy][4] else 1.0))
	wait[id] *= 1.0 - minf(0.08 * main.hobby.rune("quick"), 0.5)
	main.player.jab = 1.0
	for b in main.herd.all:
		if b.tame: b.hear(id)
	if rank(id) > before: main.say("%s grew stronger. Rank %d" % [Kit.SPELLS[id][0], rank(id)]); Kit.sfx("learn", -8, 1.4)

func cast(id: String, alt: bool, first: bool) -> void:
	if id == "" or not known.has(id) or not can(id): return
	if not first and not id in ["mold", "split"]: return
	if main.net.fumble > 0:
		if first: main.say("Your staff will not listen yet"); Kit.sfx("nope", -8)
		return
	var pl: Player = main.player
	var hit: Dictionary = main.aim(16.0, 1 | 2 | 4)
	var at: Vector3 = hit.position if hit else pl.cam.global_position - pl.cam.global_basis.z * 14.0
	var tip: Vector3 = pl.tip.global_position
	main.pals.ty = Pals.SPELL.get(id, "")
	match id:
		"split":
			burst(at, Color(1.0, 0.7, 0.35), 4, 2.0); Kit.sfx("cast", -10, 1.3)
			var who: Node3D = main.struck(16.0)
			if who: who.hurt(8 + power(id) * 2)
			elif hit and hit.collider.has_meta("prop"): main.chop(hit.collider.get_meta("prop"), 2 + power(id), at)
			used(id)
		"lift":
			if held: set_down(alt)
			else: pick_up(hit)
		"mold":
			if not hit or hit.collider.collision_layer != 1: return
			for r in main.build.rooms:
				var f := PackedVector2Array()
				for q in r.top: f.append(Vector2(q.x, q.z))
				if Geometry2D.is_point_in_polygon(Vector2(at.x, at.z), f): main.say("The house holds its land still"); return
			if main.sites.holds(at, 3.6 + power(id) * 0.5): main.say("This has stood too long to move"); return
			var big := 3.6 + power(id) * 0.5
			var y: float = pl.position.y
			var lvl := Input.is_key_pressed(KEY_SHIFT)
			main.land.edit(at, big, func(_q: Vector2, was: float, d: float) -> float:
				var k := pow(maxf(1.0 - d / big, 0.0), 0.8)
				if lvl: return lerpf(was, y, k)
				return was + (-0.75 if alt else 0.75) * k)
			main.nature.reseat(at, big)
			main.land.flush()
			for t in main.build.things:
				if Vector2(t.p.x - at.x, t.p.z - at.z).length() < big and not t.get("up", false): t.p.y = main.land.y(t.p.x, t.p.z); t.node.position = t.p
			if pl.position.y < main.land.y(pl.position.x, pl.position.z): pl.position.y = main.land.y(pl.position.x, pl.position.z) + 0.05
			burst(at, Color(0.7, 0.55, 0.35), 3, 2.0); Kit.sfx("mold", -8)
			main.herd.startle(at, big)
			var gc := Land.corner(at.x, at.z)
			var sandy: bool = at.y < 0.9 and main.land.look(gc.x, gc.y)[1].b < 0.3 or main.land.look(gc.x, gc.y)[1].r > 0.4
			if alt and sandy and randf() < 0.6: main.drop("sand", at + Vector3(0, 0.6, 0))
			elif alt and at.y < 3.2 and randf() < 0.55: main.drop("clay", at + Vector3(0, 0.6, 0))
			used(id)
		"glow":
			var o := {"n": Kit.sprite("spark", 0.4, 1.0), "stay": alt, "t": 60.0 + 40.0 * power(id), "p": at + (hit.normal * 0.7 if hit else Vector3.ZERO) if alt else tip}
			o.n.material_override = Kit.mat("spark", {"bill": 1.0, "glow": 1.0, "tint": Color(1.0, 0.92, 0.6)})
			add_child(o.n); o.n.global_position = tip; orbs.append(o)
			var deck: Vector2i = main.sites.deck_of(hit.collider) if alt and hit else Sites.NONE
			if deck != Sites.NONE: o.on = [deck, main.sites.up[deck].xf.affine_inverse() * o.p] # left on a boat, it goes with the boat
			if orbs.filter(func(q): return q.stay == alt).size() > (4 if alt else 1):
				for q in orbs:
					if q.stay == alt: q.t = 0.0; break
			last_glow = now; Kit.sfx("cast", -8, 1.5); used(id)
		"ember":
			if held and held.kind == "prop": # Lift + Emberbolt
				mix("Meteor", "Lift, then Emberbolt"); held.fire = true; set_down(true); Kit.sfx("ember"); used(id); return
			var sun := now - last_glow < 2.5
			if sun: mix("Sunflare", "Glow, then quickly Emberbolt"); last_glow = -99
			var b := {"n": Kit.sprite("flame" if not sun else "spark", 0.55 if not sun else 1.1, 1.0), "v": (at - tip).normalized() * 26.0, "t": 1.6, "dmg": (16 + power(id) * 4) * (2.5 if sun else 1.0), "sun": sun}
			if sun: b.n.material_override = Kit.mat("spark", {"bill": 1.0, "glow": 1.0, "tint": Color(1, 0.9, 0.5)})
			add_child(b.n); b.n.global_position = tip; bolts.append(b)
			Kit.sfx("ember", -3, 0.7 if sun else 1.0); used(id)
		"home":
			if alt:
				if main.arts.in_dome(pl.position): main.say("Ice melts. Make a home of something that stays"); return
				if not main.safe: main.say("Stand inside a finished house to make it home"); return
				main.home = pl.position; var deck: Vector2i = main.sites.deck_under(pl.position); main.home_on = [deck, main.sites.up[deck].xf.affine_inverse() * pl.position] if deck != Sites.NONE else []; main.say("This is home now"); Kit.sfx("learn", -6, 0.8); used(id); wait[id] = 1.0; return
			if main.home == Vector3.INF: main.say("You have no home yet. Right click inside a finished house"); return
			if main.fighting > 0: main.say("Not while something is hunting you"); return
			used(id); main.travel(main.home_at())
		"gust":
			var d := -pl.cam.global_basis.z
			if alt:
				if main.demon.alive and main.demon.global_position.distance_to(pl.position) < 13: main.demon.shove(d * (13.0 + power(id) * 2)); main.demon.hurt(4)
				for b in main.ossify.imps.values(): if b.global_position.distance_to(pl.position) < 11 and (b.global_position - pl.cam.global_position).normalized().dot(d) > 0.5: b.shove(d * 13.0); b.hurt(4)
				for b in main.net.rivals() + main.herd.all:
					var off: Vector3 = b.mid() - pl.cam.global_position
					if b.alive and not b.tame and off.length() < 11 and off.normalized().dot(d) > 0.6: b.shove(d * (11.0 + power(id) * 2))
				burst(tip + d * 2, Color(0.7, 1, 0.95), 10, 5); arts.last_gale = arts.now
			else:
				var moon := 1.0
				if arts.now - arts.last_moon < 4.0: moon = 1.75; arts.last_moon = -99.0; mix("Moonshot", "Moonstep, then quickly Gust")
				pl.velocity = Vector3(d.x * 9, 8.5 + power(id) * 0.7, d.z * 9) * moon; pl.position.y += 0.1; burst(pl.position, Color(0.7, 1, 0.95), 10, 3)
			Kit.sfx("cast", -2, 0.6); used(id)
		"regrow":
			var n := 0
			for d in main.nature.near(at, 5.0 + power(id)):
				if d.gone < 0 and d.get("picked", -1.0) >= 0: main.nature.ripen(d); burst(d.p + Vector3(0, 2.8, 0), Color(0.4, 0.6, 1), 8, 2); n += 1
				elif d.gone >= 0 and not Nature.FINDS.has(d.k) and not main.build.room_at(d.p) >= 0: main.nature.bring(d); main.herd.startle(d.p, 1.6); burst(d.p + Vector3(0, 0.6, 0), Color(0.5, 1, 0.45), 4, 2); n += 1
			if n == 0: main.say("Nothing here to bring back"); return
			Kit.sfx("cast", -4, 0.9); used(id)
		"toast":
			var n := 0
			for q in [["mushroom", "toasted"], ["fish", "grilledfish"]]:
				var m: int = mini(main.count(q[0]), power(id) - n)
				if m > 0: main.give(q[0], -m, false); main.give(q[1], m); n += m
			if n == 0: main.say("You have nothing to toast"); return
			burst(tip, Color(1, 0.6, 0.3), 6, 1.5); Kit.sfx("ember", -10, 1.6); used(id)
		_:
			if arts.cast(id, alt, hit, at, tip): used(id)

func mix(n: String, how: String) -> void:
	if mixes.has(n): return
	mixes[n] = how
	main.fanfare("s_star", "gold", "Spells mixed: " + n, how)
	Kit.sfx("learn", 0, 1.2)

# ---------- Lift ----------
func pick_up(hit: Dictionary) -> void:
	var o: Object = hit.collider if hit else null
	if o and main.net.held_by.has(o.get_meta("prop").i if o.has_meta("prop") else -1): main.say("Somebody else has hold of that"); return
	if o and o.has_meta("prop"):
		var d: Dictionary = o.get_meta("prop")
		if not d.k in Flora.STONY and rank("lift") < 3: main.say("Trees are too heavy until Lift reaches rank 3"); return
		held = {"kind": "prop", "d": d, "n": d.node, "fire": false}; d.busy = true
	elif o and o.has_meta("thing") and (Yard.line(o.get_meta("thing")) or o.get_meta("thing").kind == "stable"): main.say("It is fixed to the ground. Take it down instead"); return
	elif o and o.has_meta("thing"): held = {"kind": "thing", "d": o.get_meta("thing"), "n": o, "fire": false}
	else: main.say("Aim at a boulder or something you placed"); return
	held.layer = held.n.collision_layer; held.n.collision_layer = 0; held.p = held.n.global_position
	main.herd.startle(held.p, 3.2); Kit.sfx("cast", -6, 0.8); used("lift")
func set_down(throw: bool) -> void:
	var h := held
	held = {}
	var c: Camera3D = main.player.cam
	if throw and h.kind == "prop":
		bolts.append({"n": h.n, "v": -c.global_basis.z * 19.0 + Vector3(0, 3, 0), "t": 4.0, "dmg": 26 * (1.8 if h.fire else 1.0), "sun": false, "prop": h})
		Kit.sfx("cast", -2, 0.6); used("lift"); return
	settle(h)
func settle(h: Dictionary) -> void:
	var p: Vector3 = h.n.global_position
	var low: Dictionary = main.ray(p + Vector3(0, 1.0, 0), p - Vector3(0, 60, 0), 1 | 4)
	p.y = low.position.y if low else main.land.y(p.x, p.z)
	h.n.collision_layer = h.layer
	if h.kind == "prop" and low and main.sites.afloat(low.collider): # nothing that heavy stays on a deck
		var u: Dictionary = main.sites.up[low.collider.get_meta("site")]
		p = u.xf * (Vector3(signf((u.xf.affine_inverse() * p).x + 0.01) * (u.q.half.x + 1.5), 0, 0)); p.y = main.land.y(p.x, p.z); h.n.global_position = p
		main.say("It rolls overboard"); Kit.sfx("splash")
	if h.kind == "prop": h.d.busy = false; main.nature.place(h.d, p)
	else:
		h.d.p = p; h.d.rot = h.n.rotation.y; h.d.up = p.y > main.land.y(p.x, p.z) + 0.04; h.n.position = p; main.sites.moor(h.d, low.collider if low else null)
	main.herd.startle(p, 1.4); Kit.sfx("wall", -8, 0.7)

func _process(dt: float) -> void:
	if not main or main.stopped(): return
	now += dt
	for k in wait: wait[k] = maxf(wait[k] - dt * (2.0 if main.feel("quick") else 1.0), 0)
	if held:
		var c: Camera3D = main.player.cam
		var far := 4.2
		var to := c.global_position - c.global_basis.z * far - Vector3(0, 0.5, 0)
		to.y = maxf(to.y, main.land.y(to.x, to.z) + 0.1)
		held.n.global_position = held.n.global_position.lerp(to, 1.0 - exp(-dt * 8)); held.n.rotation.y = lerp_angle(held.n.rotation.y, main.player.yaw + main.turn, 1.0 - exp(-dt * 8))
		if randf() < dt * 12: burst(held.n.global_position + Vector3(randf_range(-0.6, 0.6), 0, randf_range(-0.6, 0.6)), Color(0.75, 0.5, 1), 1, 0.8, "spark", 0.14)
	for o in orbs.duplicate():
		o.t -= dt
		if o.t <= 0: o.n.queue_free(); orbs.erase(o); continue
		if o.has("on") and main.sites.up.has(o.on[0]): o.p = main.sites.up[o.on[0]].xf * o.on[1]
		var to: Vector3 = o.p if o.stay else main.player.cam.global_position + main.player.basis * Vector3(-0.9, 0.35 + sin(now * 1.7) * 0.12, -1.6)
		o.n.global_position = o.n.global_position.lerp(to, 1.0 - exp(-dt * 5))
	for b in bolts.duplicate():
		b.t -= dt
		var from: Vector3 = b.n.global_position
		if b.has("prop"): b.v.y -= 14 * dt; b.n.rotation.x += dt * 5
		if b.has("flask"): b.v.y -= 11 * dt
		var to: Vector3 = from + b.v * dt
		var done: bool = b.t <= 0
		if main.demon.alive and Geometry3D.get_closest_point_to_segment(main.demon.global_position, from, to).distance_to(main.demon.global_position) < 1.5:
			if not b.has("flask"): main.demon.hurt(b.dmg)
			if b.sun: main.demon.shove(b.v.normalized() * 16)
			done = true
		if not done:
			for f in main.ossify.targets() + main.net.rivals() + main.herd.all:
				if f.alive and (f is Fiend or not f.tame and not (f is Beast and f.jarred)) and Geometry3D.get_closest_point_to_segment(f.mid(), from, to).distance_to(f.mid()) < (f.fat if f is Fiend else f.SIZE[f.kind]) + 0.35:
					if not b.has("flask"): main.pals.ty = "Nature" if b.has("quill") else ("Stone" if b.has("prop") else ("Fantasy" if b.has("comet") else "Flame")); f.hurt(b.dmg)
					done = true; break
		var hit: Dictionary = main.ray(from, to, 1 | 2 | 4) if not done else {}
		if hit: to = hit.position; done = true
		b.n.global_position = to
		if not b.has("quill") and not b.has("flask") and (not b.has("prop") or b.prop.fire): if_trail(b, dt)
		if done:
			bolts.erase(b)
			if b.has("quill"): burst(to, Color(0.8, 0.4, 0.35), 3, 2.0, "spark", 0.14)
			elif b.has("flask"): arts.smash(b.flask, to, hit)
			else: burst(to, Color(1, 0.6, 0.25) if not b.sun else Color(1, 0.95, 0.6), 24 if b.sun else 10, 6 if b.sun else 3.5)
			if hit and not b.has("quill") and not b.has("flask") and (not b.has("prop") or b.prop.fire) and hit.collider.has_meta("prop"): main.kindle(hit.collider.get_meta("prop"))
			if b.has("prop"): b.n.rotation.x = 0; settle(b.prop)
			else: b.n.queue_free()
	for s in bits.duplicate():
		if not is_instance_valid(s.n): bits.erase(s); continue
		s.t -= dt; s.v.y -= 6 * dt; s.n.global_position += s.v * dt; s.n.scale = Vector3.ONE * clampf(s.t * 2.5, 0.05, 1)
		if s.t <= 0: s.n.queue_free(); bits.erase(s)
func if_trail(b: Dictionary, dt: float) -> void:
	if randf() < dt * 40: burst(b.n.global_position, Color(1, 0.55, 0.2), 1, 0.7, "spark", 0.2)
