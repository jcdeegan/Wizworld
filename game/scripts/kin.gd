class_name Kin extends Node
# Beasts notice each other: some fight, some chase, some play. Nobody dies of it and nothing is lost, the loser runs.
# It only steers: it sets where they are going (goal) and how fast (hurry), and each kind walks there in its own way. The moment one of them notices you, it is over.
# Beasts that are yours are never part of it. Who gets on with whom is SUGGESTED, JC decides.
const WAYS := {"elk,elk": "spar", "crab,crab": "spar", "lion,lion": "spar", "troll,yeti": "spar", "troll,troll": "spar", "goblin,gnome": "spar", "goblin,goblin": "spar", "goblin,shroomie": "spar", "shroomie,thig": "spar", "goblin,porcubean": "spar",
	"lion>elk": "hunt", "lion>thig": "hunt", "lion>gnome": "hunt", "lion>porcubean": "sting", "goblin>thig": "sting", "sporetail>gnome": "hunt", "yeti>elk": "hunt", "goblin>fairy": "sting", "sporetail>shroomie": "hunt",
	"gnome,gnome": "tag", "thig,thig": "tag", "shroomie,shroomie": "tag", "gnome,shroomie": "tag", "gnome,thig": "tag", "porcubean,porcubean": "tag", "porcubean,shroomie": "tag", "gnome,porcubean": "tag", "sporetail,sporetail": "tag", "teenster,teenster": "tag",
	"fairy,fairy": "ring", "fairy>gnome": "ring", "fairy>shroomie": "ring", "fairy>elk": "ring", "fairy>thig": "ring", "fairy>teenster": "ring",
	"teenster>thig": "wash", "teenster>goblin": "wash", "teenster>gnome": "wash", "teenster>shroomie": "wash"}
const STEP := {"thig": 1.3, "gnome": 1.4, "shroomie": 1.2, "crab": 0.6, "elk": 1.2, "lion": 1.6, "troll": 1.1, "yeti": 1.8, "porcubean": 0.9, "sporetail": 1.1, "teenster": 1.6, "goblin": 1.7, "fairy": 1.0} # how fast each strolls
const TOP := {"thig": 4.2, "gnome": 4.4, "shroomie": 3.8, "crab": 1.8, "elk": 7.0, "lion": 7.0, "troll": 3.0, "yeti": 5.0, "porcubean": 3.0, "sporetail": 4.4, "teenster": 5.2, "goblin": 5.4, "fairy": 1.0}
var main: Node
var acts := []
var tired := {} # beast -> when it feels like it again
var now := 0.0
var tick := 2.0
var often := 0.3

func way_of(a: Beast, b: Beast) -> Array: # [what they do, who starts, who the other is]
	var l := [a.kind, b.kind]; l.sort(); var k: String = WAYS.get(l[0] + "," + l[1], "")
	if k != "": return [k, a, b]
	k = WAYS.get(a.kind + ">" + b.kind, "")
	if k != "": return [k, a, b]
	k = WAYS.get(b.kind + ">" + a.kind, "")
	return [k, b, a] if k != "" else []
func can(z) -> bool:
	if not is_instance_valid(z) or z.is_queued_for_deletion() or not z.alive or z.far or z.tame or z.kept_() or z.mood != "calm" or z.still > 0 or z.dread > 0 or z == main.mount or z.stall != Vector3.INF: return false
	if z is Wild: var w: Wild = z; if w.loot != "" or w.spot_ or w.hide_ > 0 and w.kind != "porcubean" or w.phase in ["stalk", "run", "leave", "hunt", "load", "slam"] or main.grab.get("by") == z: return false
	return true
func busy(z: Beast) -> bool: return acts.any(func(q): return is_same(q.a, z) or is_same(q.b, z))
func start(a: Beast, b: Beast) -> bool:
	var w := way_of(a, b)
	if not w: return false
	acts.append({"a": w[1], "b": w[2], "k": w[0], "t": 0.0, "phase": "back" if w[0] == "spar" else "go", "left": randi_range(2, 4), "all": 0.0, "swap": 0.0, "mid": (a.position + b.position) / 2.0}); voice(w[1], 1.1); return true
func stop(q: Dictionary) -> void:
	acts.erase(q)
	for z in [q.a, q.b]: if is_instance_valid(z): z.hurry = 1.0; tired[z.get_instance_id()] = now + randf_range(45, 110); if z.mood == "calm": z.think = 0.0
func _process(dt: float) -> void:
	if not main or main.stopped() or not main.mode in ["play", "panel", "notes", "cauldron", "name", "store", "dead"]: return
	now += dt; tick -= dt
	for q in acts.duplicate(): run(q, dt)
	if tick > 0: return
	tick = 1.0
	if acts.size() >= 3 or main.ossify.bar(): return
	var p: Vector3 = main.player.position; var l: Array = main.herd.all.filter(func(z): return STEP.has(z.kind) and z.visible and z.position.distance_to(p) < 52 and z.position.distance_to(p) > 9 and tired.get(z.get_instance_id(), 0.0) < now and can(z) and not busy(z)); l.shuffle()
	for i in l.size():
		for j in range(i + 1, l.size()):
			var far: float = l[i].position.distance_to(l[j].position)
			if far > 15.0 or absf(l[i].position.y - l[j].position.y) > 4.0 or not way_of(l[i], l[j]): continue
			if randf() < often: start(l[i], l[j]); return
	if tired.size() > 200: tired = {}

# ---------- one of them, every frame ----------
func to(z: Beast, q: Vector3, speed: float) -> void:
	z.think = 1.0; z.goal = q; z.hurry = clampf(speed / STEP[z.kind], 0.0, 6.0)
	if z.kind != "fairy": z.goal.y = main.land.y(q.x, q.z)
func stand(z: Beast, at: Vector3, dt: float) -> void:
	if z.kind == "fairy": to(z, z.position, 1.0); return
	to(z, z.position, 1.0); z.turn_to(at - z.position, dt, 5.0)
func flee(z: Beast, from: Vector3, speed: float) -> void: # away, but round whatever is there
	if z.kind == "fairy": to(z, z.position + (z.position - from).normalized() * 3.0 + Vector3(0, 1, 0), 1.0); return
	if z.goal.distance_to(z.position) > 2.5 and z.hurry > 1.2 and (z.goal - z.position).dot(z.position - from) > 0: to(z, z.goal, speed); return
	var away := ((z.position - from) * Vector3(1, 0, 1)).normalized()
	for a in [0.4, -0.4, 0.9, -0.9, 1.5, -1.5, 2.2, -2.2]:
		var q: Vector3 = z.position + away.rotated(Vector3.UP, a) * 8.0
		if not z.bad(q) and not z.bad(z.position.lerp(q, 0.5)): to(z, q, speed); return
	to(z, z.home, speed)
func voice(z: Beast, pitch := 1.0) -> void:
	if z is Wild: (z as Wild).cry(pitch, -4)
	else: Kit.sfx({"thig": "oink", "fairy": "twinkle"}.get(z.kind, "chime"), -5, pitch, z.position, main.player.position)
func bump(a: Beast, b: Beast, hard: float) -> void: # b gets the worst of it
	var way := ((b.position - a.position) * Vector3(1, 0, 1)).normalized(); b.push = way * hard; b.flash = 0.2; main.magic.burst((a.mid() + b.mid()) / 2.0, Color(0.85, 0.78, 0.62), 9, 2.6); Kit.sfx("whack", -5, 1.1, b.position, main.player.position); voice(b, 1.25)
func run(q: Dictionary, dt: float) -> void:
	var p: Vector3 = main.player.position
	if not can(q.a) or not can(q.b) or q.a.position.distance_to(p) < 6.0 or q.b.position.distance_to(p) < 6.0 or q.a.position.distance_to(p) > 75.0 or q.all > 32.0 or q.a.position.distance_to(q.b.position) > 26.0 or q.a.position.distance_to(q.mid) > 34.0: stop(q); return
	var a: Beast = q.a; var b: Beast = q.b; var gap: float = Beast.ROOM[a.kind] + Beast.ROOM[b.kind]; var d := Vector2(a.position.x - b.position.x, a.position.z - b.position.z).length(); q.t += dt; q.all += dt; q.swap -= dt
	match q.k:
		"spar":
			match q.phase:
				"back": # they size each other up
					var way := ((a.position - b.position) * Vector3(1, 0, 1)).normalized()
					if d > gap + 6.5: to(a, b.position, STEP[a.kind] * 1.8); to(b, a.position, STEP[b.kind] * 1.8)
					elif d < gap + 2.2: to(a, a.position + way * 2.5, STEP[a.kind] * 1.6); to(b, b.position - way * 2.5, STEP[b.kind] * 1.6)
					else: stand(a, b.position, dt); stand(b, a.position, dt)
					if q.t > 2.2 and d < gap + 7.0: q.phase = "charge"; q.t = 0.0; voice(a, 0.9)
				"charge":
					to(a, b.position, TOP[a.kind]); to(b, a.position, TOP[b.kind])
					if d < gap + 0.55:
						q.left -= 1; q.t = 0.0; q.phase = "back" if q.left > 0 else "over"
						if randf() < 0.5 and q.left <= 0: q.a = b; q.b = a
						bump(q.a, q.b, 5.0); q.a.push = (q.a.position - q.b.position).normalized() * (2.5 if q.left > 0 else 0.5)
					elif q.t > 4.0: stop(q)
				"over": # and that settles it
					stand(q.a, q.b.position, dt); flee(q.b, q.a.position, TOP[q.b.kind])
					if q.swap <= 0: q.swap = 9.0; voice(q.a, 0.85)
					if q.t > 3.5: stop(q)
		"hunt", "sting":
			if q.phase == "go":
				to(a, b.position, TOP[a.kind] * 0.98)
				if d < 9.0: flee(b, a.position, TOP[b.kind] * (0.9 if q.all > 6.0 else 1.05))
				if d < gap + 0.5:
					q.t = 0.0; q.phase = "over"
					if q.k == "sting": Kit.sfx("rattle" if b.kind == "porcubean" else ("twinkle" if b.kind == "fairy" else "squeal"), -3, 1.0, b.position, main.player.position); bump(b, a, 7.0) # that was a mistake
					else: bump(a, b, 6.0)
				elif q.t > 11.0: q.t = 0.0; q.phase = "over"; q.miss = true
			else:
				if q.k == "sting" and not q.has("miss"): flee(a, b.position, TOP[a.kind]); stand(b, a.position, dt)
				else: stand(a, b.position, dt); flee(b, a.position, TOP[b.kind])
				if q.t > 3.5: stop(q)
		"tag":
			if q.swap > 0: stand(a, b.position, dt) # counts to two first
			else: to(a, b.position, TOP[a.kind] * 0.95)
			flee(b, a.position, TOP[b.kind] * (0.62 if q.t > 3.0 else 0.8))
			if d < gap + 0.4 and q.swap <= 0:
				q.a = b; q.b = a; q.swap = 1.1; q.t = 0.0; q.left -= 0.5; voice(a, 1.35); main.magic.burst(b.mid() + Vector3(0, 0.4, 0), Color(1.0, 0.85, 0.45), 6, 1.6, "spark", 0.12)
				for z in [a, b]: if z is Wild and z.kind in ["gnome", "shroomie"]: (z as Wild).hop()
				if q.left <= 0: stop(q)
			elif q.t > 9.0: stop(q)
		"ring": # round and round
			var c: Vector3 = b.mid() + Vector3(0, 0.5, 0) if b.kind != "fairy" else q.mid + Vector3(0, 2.0 + sin(q.all * 0.8) * 0.6, 0); var wide := 1.1 if b.kind != "fairy" else 1.5; var turn: float = q.all * 2.6
			if b.kind == "elk": c.y += 1.2; wide = 1.6
			to(a, c + Vector3(cos(turn), sin(q.all * 3.1) * 0.3, sin(turn)) * wide, 1.0)
			if b.kind == "fairy": to(b, c - Vector3(cos(turn), sin(q.all * 3.1) * 0.3, sin(turn)) * wide, 1.0)
			else: stand(b, a.position, dt)
			if q.swap <= 0: q.swap = 2.2; voice(a, randf_range(1.0, 1.4))
			if q.all > 14.0: stop(q)
		"wash":
			stand(b, a.position, dt)
			if q.phase == "go":
				to(a, b.position, 3.4)
				if d < gap + 1.1: q.phase = "rub"; q.t = 0.0
				elif q.t > 10.0: stop(q)
			elif q.phase == "rub":
				stand(a, b.position, dt)
				if q.swap <= 0: q.swap = 0.7; a.set("pump_t", 0.5); Kit.sfx("squirt", -8, 1.3, a.position, main.player.position); main.magic.burst(b.mid(), Color(0.8, 0.95, 1.0), 9, 1.3, "spark", 0.16)
				if q.t > 4.0: q.phase = "over"; q.t = 0.0; bump(a, b, 0.6); main.magic.burst(b.mid(), Color(0.95, 1.0, 1.0), 20, 3.4, "spark", 0.13)
			else:
				stand(a, b.position, dt); flee(b, a.position, TOP[b.kind] * 0.8)
				if q.t > 2.5: stop(q)
