class_name Arts extends Node3D
# The spells that beasts, plants and old places teach, things that last only a while, thrown jars, and how you pick all of it up by watching.
var main: Node
var auras := {} # what is on you: name -> seconds
var guard := 0.0 # how much Shellback will still take
var temps: Array[Dictionary] = [] # ice, bridges, stalks: all gone again soon
var study := ["", 0.0, 0.0] # what you are getting the hang of, how far along, how long to show it
var last := "" # what Echo repeats
var last_froze := -99.0
var last_moon := -99.0
var last_gale := -99.0
var last_thorn := -99.0
var tick := 0.0
var calls := 0.0
var trunk_at := -1
var now := 0.0
const MOVERS := ["beside", "comet", "stepin", "vine", "rush", "blink", "stalk", "wing", "quake", "stride", "dome", "bridge", "hut"] # not while something carries you
const TEACH := { # beast: spell, how near, does it have to notice you
	"fairy": ["fetch", 6.5], "bigfoot": ["stride", 55.0], "crab": ["shell", 3.6], "lion": ["roar", 15.0], "wiztrap": ["vine", 9.0], "troll": ["quake", 14.0], "shroomie": ["bounce", 5.5], "porcubean": ["quills", 6.5], "yeti": ["freeze", 16.0], "angler": ["flare", 12.0], "snake": ["storm", 9.0],
	"fish": ["gills", 5.0], "shark": ["rush", 13.0], "squid": ["ink", 13.0], "tropic": ["brush", 5.0], "seahorse": ["wind", 4.5], "blobfish": ["sigh", 5.0], "sunfish": ["rain", 6.0], "gnome": ["pocket", 5.0], "goblin": ["twice", 5.5], "eagle": ["party", 12.0], "lili": ["lilypad", 9.0], "sporetail": ["sporecloud", 14.0], "teenster": ["clean", 6.0]}
const PLACES := {"sandcastle": "ridge", "school": "seek", "church": "mend", "henge": "turnsun", "shack": "timber", "mushhouse": "sprout", "beanhouse": "stalk", "igloo": "dome", "icework": "freeze", "boathouse": "wind", "treehouse": "hut", "outhouse": "flush", "castle": "bridge", "galleon": "twice", "reef": "gills"}

func feel(b: String) -> bool: return auras.get(b, 0.0) > 0
func give(b: String, s: float) -> void: auras[b] = maxf(auras.get(b, 0.0), s)
func fx(p: Vector3, c: Color, n := 10, v := 3.0, t := "spark", s := 0.22) -> void: main.magic.burst(p, c, n, v, t, s)
func foes(at: Vector3, r: float) -> Array: return main.foes().filter(func(f): return f.mid().distance_to(at) < r + (f.SIZE[f.kind] if f is Beast else (f.fat if f is Fiend else 1.0)))
func hold(f: Node3D, s: float, iced := false) -> void: # it stops where it is
	if f is Friend: f.hold(s, iced); return
	main.net.take_over(f) if f is Beast else (main.net.take_demon() if f.far else null)
	if f is Demon: f.slow = maxf(f.slow, s); return
	f.still = s; f.iced = iced; f.push = Vector3.ZERO
	if main.grab.get("by") == f: main.wriggle_free()
	if not iced: return
	var g := Geo.new()
	var r: float = f.SIZE[f.kind]
	for i in 9:
		var a := i * 2.4
		var o := Vector3(cos(a), 0, sin(a)) * r * (0.55 + 0.1 * (i % 4))
		g.tube("ice", [o - Vector3(0, 0.1, 0), o * 0.9 + Vector3(0, r * (0.5 + 0.22 * (i % 4)), 0)], [r * 0.22, 0.01], 4, 1, Color(1.3, 1.4, 1.5))
	var n := Kit.show_mesh(g.mesh({"glow": 0.25}), f)
	if not f.grounded(): n.position.y = -r * 0.4
	var tw := n.create_tween()
	tw.tween_interval(s); tw.tween_callback(n.queue_free)
func in_dome(p: Vector3) -> bool: return temps.any(func(t): return t.kind == "dome" and t.n.global_position.distance_to(p) < 3.1)
func over(p: Vector3) -> Vector3: return Vector3(p.x, maxf(main.land.y(p.x, p.z), 0.0), p.z)

# ---------- things that do not last ----------
func stand(kind: String, g: Geo, xf: Transform3D, secs: float, deck := Sites.NONE, opts := {}) -> Dictionary:
	var b := StaticBody3D.new()
	b.collision_layer = 4; b.collision_mask = 0; b.set_meta("temp", kind)
	var cs := CollisionShape3D.new()
	cs.shape = ConcavePolygonShape3D.new(); cs.shape.backface_collision = true; cs.shape.set_faces(g.skin); b.add_child(cs)
	Kit.show_mesh(g.mesh(opts), b); add_child(b); b.global_transform = xf
	var t := {"kind": kind, "n": b, "t": secs}
	if main.net.on: t.geo = [g.arrays(), g.skin, opts]
	if deck != Sites.NONE: t.on = [deck, main.sites.up[deck].xf.affine_inverse() * xf]
	temps.append(t)
	return t
func stand_from(kind: String, geo: Array, xf: Transform3D, secs: float) -> Dictionary: # somebody else made it
	var b := StaticBody3D.new()
	b.collision_layer = 4; b.collision_mask = 0; b.set_meta("temp", kind)
	var cs := CollisionShape3D.new()
	cs.shape = ConcavePolygonShape3D.new(); cs.shape.backface_collision = true; cs.shape.set_faces(geo[1]); b.add_child(cs)
	Kit.show_mesh(Geo.finish(geo[0], geo[2]), b); add_child(b); b.global_transform = xf
	var t := {"kind": kind, "n": b, "t": secs}
	temps.append(t)
	return t
func snare_ring(at: Vector3, faint := false) -> Node3D:
	var g := Geo.new()
	var c := Color(0.35, 1.0, 0.45) if not faint else Color(0.3, 0.5, 0.3)
	var flat: float = at.y - main.land.y(at.x, at.z) # on a floor it lies flat, on the land it follows the land
	var low := func(x: float, z: float) -> Vector3: return Vector3(x, (main.land.y(at.x + x, at.z + z) - at.y if flat < 0.15 else 0.0) + 0.07, z)
	for i in 24:
		var a := TAU * i / 24.0
		var b := TAU * (i + 0.7) / 24.0
		g.quad("white*glow", low.call(cos(a) * 0.98, sin(a) * 0.98), low.call(cos(b) * 0.98, sin(b) * 0.98), low.call(cos(b) * 0.8, sin(b) * 0.8), low.call(cos(a) * 0.8, sin(a) * 0.8), Vector3(0, -9, 0), Vector2.ONE, c)
	var n := Kit.show_mesh(g.mesh(), self, Vector3.ZERO, 0.0 if not faint else 7.0) # a rival sees it only from close by
	n.global_position = at
	return n
func gone(t: Dictionary) -> void:
	main.net.temp_gone(t)
	temps.erase(t)
	var at: Vector3 = t.n.global_position
	for d in main.drops: # whatever lay on it falls
		if d.n.position.distance_to(at) < 16 and d.v == Vector3.ZERO: d.v = Vector3(0, -0.1, 0)
	if t.kind in ["ice", "dome"]: fx(at, Color(0.8, 0.95, 1), 16, 3, "spark", 0.2); Kit.sfx("shatter", -6, 1.0, at, main.player.position)
	t.n.queue_free()
func limit(kind: String, n: int) -> void:
	var l := temps.filter(func(t): return t.kind == kind)
	while l.size() > n: gone(l.pop_front())

# ---------- the spells ----------
func cast(id: String, alt: bool, hit: Dictionary, at: Vector3, tip: Vector3) -> bool: # true when it worked
	var pl: Player = main.player
	var c: Camera3D = pl.cam
	var d := -c.global_basis.z
	var pw: int = main.magic.power(id)
	if id in MOVERS and (main.mount or main.broom.riding or main.sites.riding != Sites.NONE or pl.climb): main.say("Not while you are holding on to something"); return false
	if id in ["storm", "flush", "starfall"]: # beasts are not solid, so what you point at counts, not the hill behind it
		var who: Node3D = main.struck(26.0)
		if who: at = who.global_position; hit = {}
	match id:
		# to fight with
		"quills":
			var n := 3 + pw / 2
			var all := now - last_thorn < 3.0
			if all: main.magic.mix("Quillstorm", "Thorncoat, then quickly Quillshot"); last_thorn = -99.0; n = 18
			for i in n:
				var v := d.rotated(Vector3.UP, (i - (n - 1) / 2.0) * (0.06 if not all else TAU / n))
				var g := Geo.new()
				g.tube("teeth", [Vector3(0, 0, 0.18), Vector3(0, 0, 0), Vector3(0, 0, -0.26)], [0.012, 0.026, 0.002], 4, 1, Color(0.75, 0.25, 0.22))
				var q := Kit.show_mesh(g.mesh({"glow": 0.4}), main.magic)
				q.global_position = tip if not all else pl.position + Vector3(0, 1.1, 0) + v * 0.6; q.look_at(q.global_position + v, Vector3.UP if absf(v.y) < 0.95 else Vector3.RIGHT)
				main.magic.bolts.append({"n": q, "v": v * 34.0, "t": 0.8, "dmg": 6 + pw * 1.5, "sun": false, "quill": true})
			Kit.sfx("quill", -2)
		"thorns": give("thorns", 16.0 + pw * 4); last_thorn = now; fx(pl.position + Vector3(0, 1, 0), Color(0.7, 0.35, 0.3), 16, 3.5); Kit.sfx("quill", -4, 0.6)
		"shell": guard = 24.0 + pw * 9; fx(pl.position + Vector3(0, 1, 0), Color(1, 0.6, 0.4), 14, 2.5); Kit.sfx("clack", 0, 0.6); main.say("Nothing gets in, for a while")
		"freeze":
			var who: Node3D = main.struck(13.0)
			if who:
				hold(who, 4.0 + pw * 1.2, true); last_froze = now; fx(who.mid(), Color(0.7, 0.92, 1), 18, 3); Kit.sfx("freeze"); return true
			var o := c.global_position
			var w := o + d * (-o.y / d.y) if d.y < -0.02 else Vector3.INF
			if w == Vector3.INF or w.distance_to(o) > 14.0 + pw or main.land.y(w.x, w.z) > -0.25 or hit and hit.position.distance_to(o) < w.distance_to(o) - 0.4 or pl.under: main.say("Aim at water, or at something with a pulse"); return false
			if main.land.frozen(w.x, w.z): main.say("That is ice already"); return false
			for s in main.sites.up.values():
				if s.afloat and Vector2(s.q.p.x - w.x, s.q.p.z - w.z).length() < s.q.half.length() + 2.6: main.say("Too close to the boat"); return false
			var g := Geo.new()
			g.hard = true
			var r := 1.9 + pw * 0.16
			var rim := []
			for i in 11: rim.append(Vector3(cos(TAU * i / 11), 0, sin(TAU * i / 11)) * r * (0.86 + 0.14 * absf(sin(i * 2.7 + w.x))))
			for i in 11:
				var a: Vector3 = rim[i]
				var b: Vector3 = rim[(i + 1) % 11]
				g.tri("ice", Vector3(0, 0.1, 0), a + Vector3(0, 0.08, 0), b + Vector3(0, 0.08, 0), Vector2(0.5, 0.5), Vector2(a.x, a.z) * 0.3, Vector2(b.x, b.z) * 0.3, Vector3(0, -1, 0)); g.quad("ice", a * 0.9 - Vector3(0, 0.35, 0), b * 0.9 - Vector3(0, 0.35, 0), b + Vector3(0, 0.08, 0), a + Vector3(0, 0.08, 0), Vector3.ZERO, Vector2.ONE, Color(0.7, 0.85, 1))
			stand("ice", g, Transform3D(Basis(), Vector3(w.x, 0, w.z)), 30.0 + pw * 6); limit("ice", 8 + pw); fx(Vector3(w.x, 0.3, w.z), Color(0.8, 0.95, 1), 14, 2.5); Kit.sfx("freeze", 0, 1.2)
		"storm":
			at = hit.position if hit else over(at)
			var sky: Dictionary = main.ray(at + Vector3(0, 40, 0), at + Vector3(0, 0.3, 0), 4)
			if sky: at = sky.position
			strike(at, 26 + pw * 6, 2.6)
			if now - last_gale < 2.5: # the push gathered them up
				main.magic.mix("Thunderhead", "Gust with the right button, then quickly Stormcall"); last_gale = -99.0
				for f in foes(at, 12.0).slice(0, 5): strike(f.mid() - Vector3(0, 0.5, 0), 22 + pw * 5, 1.2)
			if hit and hit.collider.has_meta("prop"): main.chop(hit.collider.get_meta("prop"), 4 + pw, at)
		"quake":
			if pl.is_on_floor(): stomp(0.0)
			elif pl.wet: main.say("There is nothing to stamp on"); return false
			else: pl.slam = pl.position.y; pl.velocity = Vector3(0, -24, 0); Kit.sfx("cast", -4, 0.5)
		"roar":
			var any := false
			for f in foes(pl.position, 15.0 + pw):
				if f is Demon or f is Friend: f.shove((f.global_position - pl.position).normalized() * 9); continue
				main.net.take_over(f)
				f.mood = "flee"; f.mood_t = 8.0 + pw; f.think = 0; f.still = 0.0; f.dread = 8.0 + pw; any = true
				if f is Wild and f.kind == "lion": f.phase = "leave"
				if main.grab.get("by") == f: main.wriggle_free()
			Kit.sfx("roar", 2, 0.75); pl.shake = 0.35; fx(tip + d, Color(1, 0.8, 0.5), 16, 6)
		"flush": temps.append({"kind": "whirl", "n": whirl(over(at) + Vector3(0, 0.12, 0)), "t": 4.0 + pw * 0.4, "pw": pw}); Kit.sfx("flush")
		"ink": give("shade", 9.0 + pw * 2.5); fx(pl.position + Vector3(0, 1.0, 0), Color(0.12, 0.08, 0.18), 34, 4.0, "smoke", 0.7); Kit.sfx("squelch", 0, 0.7); main.fighting = 0.0
		"sigh":
			var n := 0
			for f in foes(pl.position, 11.0 + pw):
				if f is Demon: continue
				hold(f, 9.0 + pw * 2); f.mood = "calm"; f.mood_t = 0; n += 1; fx(f.mid() + Vector3(0, 0.6, 0), Color(0.5, 0.6, 0.9), 5, 1.0, "drop", 0.14)
			if n == 0: main.say("Nobody here to feel anything"); return false
			Kit.sfx("sigh"); main.say("Everything stops, and feels a little sad")
		# to get about
		"stride": give("stride", 12.0 + pw * 4); fx(pl.position, Color(0.75, 0.6, 0.45), 12, 3); Kit.sfx("cast", -4, 0.6)
		"moonstep": give("float", 20.0 + pw * 8); last_moon = now; fx(pl.position + Vector3(0, 0.6, 0), Color(0.75, 0.78, 1), 18, 2); Kit.sfx("chime", -4, 1.3)
		"gills": give("gills", 60.0 + pw * 20); fx(pl.position + Vector3(0, 1.3, 0), Color(0.6, 0.9, 1), 14, 1.5, "drop"); Kit.sfx("bubble", -2, 1.4)
		"wind":
			give("wind", 30.0 + pw * 10); Kit.sfx("cast", 0, 0.5); fx(pl.position + Vector3(0, 2, 0), Color(0.8, 1, 0.95), 16, 4)
			if main.sites.riding == Sites.NONE: main.say("The next boat you steer will fly")
		"wing": give("wing", 8.0 + pw * 2); pl.velocity.y = maxf(pl.velocity.y, 7.0); fx(pl.position + Vector3(0, 1.2, 0), Color(1, 0.35, 0.2), 20, 3.5); Kit.sfx("flap", 2, 0.6); main.tip("wing", "Hold Space to climb")
		"vine":
			if alt: # bring it here
				var who: Node3D = main.struck(20.0)
				if who:
					who.shove((pl.position - who.mid()).normalized() * (13.0 + pw) + Vector3(0, 2, 0)); fx(who.mid(), Color(0.45, 0.8, 0.3), 8); Kit.sfx("snap", 0, 1.3); return true
				var n := 0
				for q in main.drops:
					if q.n.position.distance_to(at) < 3.5: q.erase("on"); q.v = (pl.position - q.n.position) * 1.4 + Vector3(0, 4, 0); n += 1
				if n == 0: main.say("Nothing there to pull"); return false
				Kit.sfx("snap", 0, 1.3); return true
			var h: Dictionary = main.ray(c.global_position, c.global_position + d * (17.0 + pw * 2), 1 | 2 | 4)
			if not h: main.say("Too far for the vine"); return false
			var g := Geo.new()
			g.tube("bark", [Vector3.ZERO, Vector3(0.05, 0, -0.35), Vector3(-0.04, 0, -0.7), Vector3(0, 0, -1)], [0.03, 0.035, 0.03, 0.05], 5, 1, Color(0.7, 1.5, 0.5))
			pl.pull = {"to": h.position + h.normal * 0.35, "t": 2.2, "n": Kit.show_mesh(g.mesh({"glow": 0.2}), self), "stuck": 0.0}
			var deck: Vector2i = main.sites.deck_of(h.collider)
			if deck != Sites.NONE: pl.pull.on = [deck, main.sites.up[deck].xf.affine_inverse() * pl.pull.to]
			Kit.sfx("snap", 0, 0.9)
		"rush": pl.dash = {"v": (d if pl.wet or pl.under else (d * Vector3(1, 0, 1)).normalized() + Vector3(0, 0.08, 0)) * (19.0 + pw), "t": 0.34, "hit": []}; pl.pull = {}; fx(pl.position + Vector3(0, 0.8, 0), Color(0.6, 0.8, 1), 14, 3, "drop" if pl.wet else "spark"); Kit.sfx("rush")
		"blink":
			var far := 9.0 + pw * 1.6
			var h: Dictionary = main.ray(c.global_position, c.global_position + d * far, 1 | 2 | 4)
			var to: Vector3 = (h.position + h.normal * 0.5 if h else c.global_position + d * far) - Vector3(0, 0.0 if h and h.normal.y > 0.5 else 0.9, 0)
			var got := false
			main.magic.deed("switch")
			for i in 9:
				var p := to.lerp(pl.position, i / 9.0)
				p.y = maxf(p.y, main.land.y(p.x, p.z) + 0.05)
				if room(p) and not (main.land.frozen(p.x, p.z) and p.y < 0.05): got = true; to = p; break
			if not got or to.distance_to(pl.position) < 1.2: main.say("Not enough room there"); return false
			fx(pl.position + Vector3(0, 1, 0), Color(0.45, 0.3, 0.7), 18, 2.5); pl.position = to; pl.velocity *= 0.3; pl.fall = 0; pl.pull = {}; fx(to + Vector3(0, 1, 0), Color(0.6, 0.45, 0.9), 14, 2.5); Kit.sfx("teleport", -4, 1.7)
		"stalk":
			for t in temps:
				if t.kind == "stalk" and (alt or t.n.global_position.distance_to(pl.position) < 14): t.t = 0.0; return false # let it down
			if alt: return false
			if not pl.is_on_floor() or main.sites.deck_under(pl.position) != Sites.NONE or pl.position.y > main.land.y(pl.position.x, pl.position.z) + 0.4 or main.build.room_at(pl.position) >= 0: main.say("It needs open earth under you"); return false
			var up: Dictionary = main.ray(pl.position + Vector3(0, 1.8, 0), pl.position + Vector3(0, 11.0 + pw * 1.5, 0), 2 | 4)
			var tall := minf(8.0 + pw * 1.4, (up.position.y - pl.position.y - 2.4) if up else 99.0)
			if tall < 3.0: main.say("Something is in the way up there"); return false
			var g := Geo.new()
			g.hard = true
			g.tube("beanskin", [Vector3(0, -tall - 0.6, 0), Vector3(0.12, -tall * 0.7, 0.05), Vector3(-0.12, -tall * 0.4, 0), Vector3(0.05, -tall * 0.15, 0.05), Vector3(0, -0.05, 0)], [0.34, 0.27, 0.22, 0.17, 0.3], 7, 5)
			for i in 10:
				var a := TAU * i / 10
				var b := TAU * (i + 1) / 10
				g.tri("broadleaf", Vector3(0, 0.02, 0), Vector3(cos(a), 0, sin(a)) * (1.35 + 0.12 * (i % 2)), Vector3(cos(b), 0, sin(b)) * (1.35 + 0.12 * ((i + 1) % 2)), Vector2(0.5, 0.9), Vector2(0.3, 0.3), Vector2(0.7, 0.3), Vector3(0, -3, 0))
			g.hard = false
			for i in int(tall / 1.1): var a := i * 2.4; g.tri("broadleaf", Vector3(0, -i * 1.1 - 0.9, 0), Vector3(cos(a - 0.4) * 0.8, -i * 1.1 - 0.6, sin(a - 0.4) * 0.8), Vector3(cos(a + 0.4) * 0.8, -i * 1.1 - 0.6, sin(a + 0.4) * 0.8), Vector2(0.5, 0.95), Vector2(0.2, 0.2), Vector2(0.8, 0.2), Vector3(0, -99, 0))
			var t := stand("stalk", g, Transform3D(Basis(), pl.position + Vector3(0, 0.02, 0)), 40.0 + pw * 8)
			t.base = pl.position.y; t.top = pl.position.y + tall; t.y = pl.position.y; Kit.sfx("grow")
		"bounce":
			if not hit or hit.normal.y < 0.6: main.say("Aim at the ground"); return false
			pad(at, main.sites.deck_of(hit.collider), 45.0 + pw * 10); Kit.sfx("squeak", 0, 0.7)
		# land and building
		"bridge":
			var a := pl.position + Vector3(0, -0.02, 0)
			var to: Vector3 = at if hit else c.global_position + d * (10.0 + pw * 2)
			var way := to - a
			if way.length() > 10.0 + pw * 2: way = way.normalized() * (10.0 + pw * 2)
			if way.length() < 2.0: main.say("You could just step over there"); return false
			if absf(way.normalized().y) > 0.72: main.say("Too steep to walk"); return false
			if main.sites.deck_under(pl.position) != Sites.NONE or hit and main.sites.afloat(hit.collider): main.say("It will not hold on to something that floats"); return false
			a += way.normalized() * 0.45; way -= way.normalized() * 0.45
			var n := maxi(int(way.length() / 0.75), 2)
			var g := Geo.new()
			for i in n: g.box("white", Vector3(0, -0.05, -(i + 0.5) * way.length() / n), Vector3(1.35 - 0.12 * (i % 2), 0.07, way.length() / n * 0.86), Vector3.ZERO, Color(0.75, 0.9, 1.0) if i % 2 else Color(0.55, 0.75, 1.0))
			g.skin.clear()
			for f in [[Vector3(-0.68, 0, 0), Vector3(0.68, 0, 0), Vector3(0.68, 0, -way.length())], [Vector3(-0.68, 0, 0), Vector3(0.68, 0, -way.length()), Vector3(-0.68, 0, -way.length())]]:
				for q in f: g.skin.append(q)
			stand("bridge", g, Transform3D(Basis.looking_at(way.normalized(), Vector3.UP), a), 22.0 + pw * 5, Sites.NONE, {"glow": 0.9}); limit("bridge", 3); Kit.sfx("chime", 0, 1.6); fx(a + way * 0.5, Color(0.7, 0.88, 1), 20, 4)
		"dome":
			for t in temps:
				if t.kind == "dome" and t.n.global_position.distance_to(pl.position) < 4: gone(t); return false
			if main.build.room_at(pl.position) >= 0 or not pl.is_on_floor(): main.say("Not in here"); return false
			for i in 12:
				var e := pl.position + Vector3(0, 0.8, 0)
				if main.ray(e, e + Vector3(cos(i * 0.524), 0.25, sin(i * 0.524)) * 2.75, 2 | 4): main.say("There is no room for it here"); return false
			var g := Geo.new()
			g.hard = true
			for j in 4:
				for i in 12:
					var q := []
					for o in [[i, j], [i + 1, j], [i + 1, j + 1], [i, j + 1]]: q.append(Vector3(cos(TAU * o[0] / 12.0) * cos(PI / 2 * o[1] / 4.0), sin(PI / 2 * o[1] / 4.0) - 0.14, sin(TAU * o[0] / 12.0) * cos(PI / 2 * o[1] / 4.0)) * 2.7)
					g.quad("icebrick", q[0], q[1], q[2], q[3], Vector3.ZERO, Vector2(0.5, 0.5), Color.WHITE * (1.0 + 0.08 * ((i + j) % 2)))
			stand("dome", g, Transform3D(Basis(), pl.position), 30.0 + pw * 12, main.sites.deck_under(pl.position))
			for f in main.foes():
				if f is Beast and f.global_position.distance_to(pl.position) < 3.6: main.net.take_over(f); f.position += ((f.position - pl.position) * Vector3(1, 0, 1)).normalized() * 3.4
			if main.grab: main.wriggle_free()
			main.look_t = 0; Kit.sfx("freeze", 2, 0.7); main.say("Cast it again to let yourself out")
		"flat", "ridge":
			if not hit or hit.collider.collision_layer != 1: main.say("Aim at the land"); return false
			var r := (5.0 + pw * 0.7) if id == "flat" else 0.0
			var a := pl.position + (d * Vector3(1, 0, 1)).normalized() * 2.5
			var mid := at if id == "flat" else (a + at) / 2
			if id == "ridge":
				if a.distance_to(at) < 3 or a.distance_to(at) > 24: main.say("Aim a little %s off" % ("further" if a.distance_to(at) < 3 else "less far")); return false
				r = a.distance_to(at) / 2 + 2.6
			if not free_land(mid, r): return false
			var y := pl.position.y
			if id == "flat": dig(mid, r, func(_q: Vector2, was: float, f: float) -> float: return lerpf(y, was, smoothstep(r * 0.6, r, f)))
			else:
				var p1 := Vector2(a.x, a.z)
				var p2 := Vector2(at.x, at.z)
				var high := (2.4 + pw * 0.3) * (-1.0 if alt else 1.0)
				dig(mid, r, func(q: Vector2, was: float, _f: float) -> float: return was + high * smoothstep(2.2, 0.5, q.distance_to(Geometry2D.get_closest_point_to_segment(q, p1, p2))))
			fx(mid + Vector3(0, 0.6, 0), Color(0.7, 0.55, 0.35), 24, 5); Kit.sfx("mold", 2, 0.7); pl.shake = 0.2
		"hut": return hut(d)
		"timber":
			var n := 0
			for q in main.nature.near(pl.position, 5.0 + pw):
				if q.gone >= 0 or not Nature.big(q.k) or q.k in Flora.STONY or q.k == "blueapple" or q.get("busy", false): continue
				main.chop(q, 3 + pw * 1.5, q.p + Vector3(0, 1.1, 0)); n += 1
			if n == 0: main.say("No trees near enough"); return false
			Kit.sfx("whack", 2, 0.6)
		"brush":
			if not hit or not hit.collider.has_meta("piece"): main.say("Aim at something you built"); return false
			var ks: Array = Kit.PAINT.keys()
			var p: Dictionary = hit.collider.get_meta("piece")
			main.hue_at = posmod(main.hue_at + (1 if alt else 0), ks.size())
			main.build.remember({}); p.tint = Kit.PAINT[ks[main.hue_at]]; main.build.draw_piece(p); fx(at, Brew.hue(ks[main.hue_at]), 12, 2.5, "drop"); Kit.sfx("splash", -5, 1.2); main.say(Kit.ITEMS[ks[main.hue_at]][0])
		# things that grow
		"furrow":
			if not hit or hit.collider.collision_layer != 1 or hit.position.distance_to(pl.position) > 9 or at.y < 0.4: main.say("Aim at dry earth, close by"); return false
			if main.count("wood") < 1: main.say("One wood for the edges"); return false
			main.hand = "plot"
			var s: Dictionary = main.spot_for()
			main.hand = ""
			if not s or s.has("full"): main.say("There is no room for it there"); return false
			main.give("wood", -1, false); main.build.add_thing("plot", s.p, s.rot); fx(s.p + Vector3(0, 0.3, 0), Color(0.5, 0.36, 0.22), 14, 2.5); Kit.sfx("mold", -2, 1.3); main.tip("plot", "Press E on it to plant something you carry")
		"rain":
			var o := pl.position if alt else over(at)
			temps.append({"kind": "rain", "n": cloud(o + Vector3(0, 7.5, 0)), "t": 6.0, "r": 5.0 + pw, "at": o}); Kit.sfx("rain")
		"sow":
			var n := 0
			for t in main.build.things:
				if t.kind != "plot" or t.crop != "" or t.node.global_position.distance_to(pl.position) > 7.0 + pw: continue
				var k: String = main.pick_seed(main.seed_)
				if k == "": break
				main.plant(t, k); n += 1
			if n == 0: main.say("No empty garden beds here, or nothing to plant"); return false
			Kit.sfx("pick", 0, 0.7)
		"sprout":
			if not hit or hit.normal.y < 0.5: main.say("Aim at the ground"); return false
			for i in 1 + (pw + 1) / 2: main.drop(["mushroom", "mushroom", "glowcap"][randi() % 3], at + Vector3(randf_range(-0.7, 0.7), 0.3, randf_range(-0.7, 0.7)))
			fx(at, Color(0.9, 0.7, 0.5), 12, 2); Kit.sfx("grow", -4, 1.6)
		"fetch":
			var n := 0
			for q in main.nature.near(pl.position, 6.0 + pw * 1.5):
				if q.gone >= 0 or q.get("picked", -1.0) >= 0 or Nature.FINDS.has(q.k) or Nature.label(q.k) == "" or q.k == "moonbell" and not main.is_night(): continue
				fx(q.p + Vector3(0, 0.4, 0), Color(1, 0.8, 1), 5, 2); main.harvest(q); n += 1
			for t in main.build.things:
				if t.kind == "plot" and t.crop != "" and t.g >= 1 and t.node.global_position.distance_to(pl.position) < 6.0 + pw * 1.5: main.reap(t); n += 1
			for q in main.drops:
				if q.n.position.distance_to(pl.position) < 14: q.erase("on"); q.v = (pl.position - q.n.position) + Vector3(0, 4, 0); n += 1
			if n == 0: main.say("Nothing loose around here"); return false
			Kit.sfx("twinkle", -2, 1.2)
		# from hobbies
		"fishcall":
			var n := 0
			for i in 40:
				var q := pl.position + Vector3(cos(i * 2.4), 0, sin(i * 2.4)) * (2.0 + i * 0.35)
				if n >= 2 + pw or main.land.y(q.x, q.z) > -0.5 or main.land.frozen(q.x, q.z): continue
				main.drop("fish", Vector3(q.x, 0.2, q.z)); main.drops[-1].v = (pl.position - q) * 0.9 + Vector3(0, 6, 0); fx(Vector3(q.x, 0.1, q.z), Color(0.8, 0.95, 1), 8, 3, "drop"); n += 1
			if n == 0: main.say("There is no open water close by"); return false
			Kit.sfx("splash", 2)
		"runeflare":
			if main.hobby.sash.count("") == 5: main.say("Your sash is empty. Press G"); return false
			give("runes", 20.0 + pw * 4); fx(pl.position + Vector3(0, 1.2, 0), Color(0.75, 0.6, 1), 24, 3); Kit.sfx("chime", 0, 0.7)
		"helping": if not main.hobby.helping(): return false
		"flashbulb", "develop", "stepin", "thirdeye", "daydream": return main.photo.spell(id, pw)
		"starfall":
			var c0: Vector3 = hit.position if hit else over(at)
			for i in 4 + pw:
				var q: Vector3 = c0 + Vector3(randf_range(-1, 1), 0, randf_range(-1, 1)) * (0.3 + i * 0.22)
				var s := Kit.sprite("i_star", 0.5, 1.0)
				add_child(s); s.global_position = q + Vector3(randf_range(-4, 4), 17, randf_range(-4, 4))
				var tw := s.create_tween()
				tw.tween_interval(i * 0.13); tw.tween_property(s, "global_position", q + Vector3(0, 0.3, 0), 0.4).set_ease(Tween.EASE_IN)
				tw.tween_callback(func() -> void:
					for f in foes(q, 2.6): f.hurt(8 + pw * 2)
					fx(q + Vector3(0, 0.3, 0), Color(1, 0.9, 0.55), 10, 4); Kit.sfx("star", -9, 1.4, q, main.player.position); s.queue_free())
			Kit.sfx("star", 0, 0.6)
		"comet":
			pl.pull = {}; pl.dash = {"v": (d + Vector3(0, 0.35, 0)).normalized() * (21.0 + pw), "t": 0.5, "hit": []}; pl.position.y += 0.1; give("float", 5.0); fx(pl.position + Vector3(0, 0.6, 0), Color(0.6, 0.85, 1), 26, 4); Kit.sfx("rush", 0, 1.3)
		"eclipse":
			give("eclipse", 14.0 + pw * 3); give("shade", 14.0 + pw * 3); main.fighting = 0.0; Kit.sfx("sigh", 2, 0.5)
			for f in foes(pl.position, 40.0):
				if f is Beast: main.net.take_over(f); f.mood = "calm"; f.mood_t = 0.0
		# to help yourself
		"backfire": give("backfire", 1.6 + pw * 0.15); fx(pl.position + Vector3(0, 1.1, 0), Color(0.7, 0.6, 1), 16, 2.0); Kit.sfx("chime", 0, 1.5)
		"fumble":
			var who: Node3D = main.struck(18.0)
			if not who: main.say("Point at somebody"); return false
			fx(who.mid(), Color(1, 0.7, 0.3), 16, 3.5); Kit.sfx("clack", 0, 0.8)
			if who is Friend: main.net.tell(["fumble", 3.0 + pw * 0.3], true, who.id)
			else:
				if who is Wild and who.kind == "goblin": who.hurt(1)
				hold(who, 2.0 + pw * 0.4)
				if who is Beast and who.alive: who.mood = "calm"; who.mood_t = 0.0
		"snare":
			var g: Dictionary = main.ray(at + Vector3(0, 0.5, 0), at - Vector3(0, 9, 0), 1 | 4)
			if not g or g.normal.y < 0.6 or g.collider.has_meta("temp") or main.sites.afloat(g.collider): main.say("It needs steady ground"); return false
			temps.append({"kind": "snare", "n": snare_ring(g.position), "t": 90.0, "pw": pw}); fx(g.position, Color(0.4, 1, 0.5), 10, 1.5); Kit.sfx("snap", -6, 0.8)
			var l := temps.filter(func(t): return t.kind == "snare" and not t.has("far"))
			while l.size() > 3: gone(l.pop_front())
		"decoy":
			var w := Friend.stand_in(main, null)
			w.global_transform = Transform3D(Basis(Vector3.UP, pl.yaw), pl.position)
			temps.append({"kind": "decoy", "n": w, "t": 6.0 + pw * 0.5}); give("shade", 6.0 + pw * 0.5); give("decoy", 3.0 + pw * 0.3); main.fighting = 0.0; fx(pl.position + Vector3(0, 1, 0), Color(0.5, 0.65, 1), 12, 2); Kit.sfx("teleport", -6, 1.5)
		"switch":
			var who: Node3D = main.struck(22.0)
			if not who or who is Demon: main.say("Point at a beast or a wizard"); return false
			if main.mount or main.broom.riding or main.sites.riding != Sites.NONE or main.grab: main.say("Not while you are holding on to something"); return false
			var there: Vector3 = who.global_position
			if not room(there + Vector3(0, 0.1, 0)) or there.y < main.land.y(there.x, there.z) - 0.2: main.say("You would not fit there"); return false
			if who is Friend: main.net.tell(["swap", pl.position], true, who.id)
			else: main.net.take_over(who); who.position = Vector3(pl.position.x, maxf(pl.position.y, there.y if not who.grounded() else -99.0), pl.position.z); who.goal = who.position; who.think = 0.0
			fx(pl.position + Vector3(0, 1, 0), Color(0.5, 1, 0.9), 14, 2.5); pl.position = there + Vector3(0, 0.05, 0); pl.velocity = Vector3.ZERO; pl.fall = 0; fx(there + Vector3(0, 1, 0), Color(0.5, 1, 0.9), 14, 2.5); Kit.sfx("teleport", -3, 1.2)
		"mend":
			for f in main.net.friends.values(): if f.alive and f.position.distance_to(pl.position) < 6.0: main.net.tell(["heal", 18.0 + pw * 7], true, f.id); fx(f.mid(), Color(1, 0.7, 0.8), 14, 2)
			main.hp = minf(main.hp + 18 + pw * 7, 100); give("mend", 6.0); fx(pl.position + Vector3(0, 1.2, 0), Color(1, 0.7, 0.8), 18, 2); Kit.sfx("chime", 0, 0.8)
		"turnsun":
			if main.fighting > 0: main.say("Not while something is hunting you"); return false
			main.skip = 0.79 if alt else 0.28; Kit.sfx("learn", -2, 0.6); main.say("The sky starts to turn")
		"glass":
			var n: int = mini(main.count("sand"), 1 + pw)
			if n < 1: main.say("You have no sand"); return false
			main.give("sand", -n, false); main.give("jar", n); fx(tip, Color(1, 0.8, 0.5), 10, 1.5); Kit.sfx("ember", -8, 1.8)
		"seek": return seek(alt)
		"pocket":
			var l: Array = main.build.things.filter(func(t): return t.kind == "trunk")
			if l.is_empty(): main.say("You have no trunk anywhere"); return false
			l.sort_custom(func(x, y): return x.node.global_position.distance_to(pl.position) < y.node.global_position.distance_to(pl.position))
			trunk_at = posmod(trunk_at + 1, l.size()) if alt else 0
			var t: Dictionary = l[trunk_at]
			main.open_store.call_deferred({"name": "Trunk, %d steps away" % int(t.node.global_position.distance_to(pl.position) / 0.7), "box": t.box, "lid": t.get("lid"), "shelf": false}); Kit.sfx("teleport", -8, 1.8)
		"twice":
			if main.last_got == "" or main.last_got == "star" or not Kit.sorted_as(main.last_got, "raw"): main.say("Pick up something plain first"); return false
			main.give(main.last_got, 1); fx(tip, Color(1, 0.86, 0.4), 12, 2); Kit.sfx("twinkle", -2, 0.8)
		"potcall":
			if not main.spot_free("cauldron"): main.say("There is no room for it there"); return false
			for t in temps.duplicate():
				if t.kind == "pot": fade_pot(t)
			var s: Dictionary = main.spot_for_kind("cauldron")
			var th: Dictionary = main.build.add_thing("cauldron", s.p, s.rot)
			th.temp = true; main.sites.moor(th, s.o); temps.append({"kind": "pot", "n": th.node, "thing": th, "t": 90.0 + pw * 20}); fx(s.p + Vector3(0, 0.8, 0), Color(0.5, 1, 0.6), 24, 3.5); Kit.sfx("teleport", -4, 0.9)
		"flare":
			for t in temps.duplicate():
				if t.kind == "flare": temps.erase(t); t.n.queue_free()
			var s := Kit.sprite("spark", 1.1, 1.0)
			s.material_override = Kit.mat("spark", {"bill": 1.0, "glow": 1.0, "tint": Color(1, 0.9, 0.65)}); add_child(s); s.global_position = tip; temps.append({"kind": "flare", "n": s, "t": 45.0 + pw * 15}); give("owl", 45.0 + pw * 15); Kit.sfx("cast", 0, 1.7)
		"call":
			var n := 0
			for b in main.herd.all:
				if not b.tame or not b.alive or main.mount == b or b.uid != "": continue
				b.stay = alt; n += 1
				if b is Wild: b.chore = "stay" if alt else "follow"; b.home = b.position; b.route.clear(); b.spot_ = {}
				if alt or b.position.distance_to(pl.position) < 22 or pl.wet or main.sites.deck_under(pl.position) != Sites.NONE: continue
				for i in 10: # it comes running from just out of sight
					var q: Vector3 = main.herd.on_land(pl.position.x + cos(i * 2.4 + pl.yaw) * (7 + i * 0.4), pl.position.z + sin(i * 2.4 + pl.yaw) * (7 + i * 0.4))
					if not b.bad(q) and main.herd.ok(q): b.position = q + Vector3(0, 2.0 if b.kind == "goohawk" else 0.0, 0); fx(q + Vector3(0, 0.6, 0), Color(0.6, 1, 0.6), 8, 2); break
			for b in main.herd.all: # and the elk you last rode
				if b.kind == "elk" and b.kept_() and b.alive and main.mount == null and not alt and not pl.wet:
					var q: Vector3 = main.herd.on_land(pl.position.x - d.x * 5, pl.position.z - d.z * 5)
					if b.position.distance_to(pl.position) > 12 and not b.bad(q) and main.herd.ok(q): b.position = q; b.home = q; b.goal = q
					b.rest = 25.0; n += 1; break
			if n == 0: main.say("Nobody answers. You have no friends out here yet"); return false
			Kit.sfx("bellow", -2, 1.2); main.say("They stay where they are" if alt else "They are coming")
		"beside":
			if alt: main.net.next_friend(); return false
			return main.net.visit()
		"lilypad":
			var o: Vector3 = c.global_position; var way: Vector3 = -c.global_basis.z # where your eyes meet the water
			var q: Vector3 = o + way * (o.y / -way.y) if way.y < -0.05 and o.y > 0.1 else Vector3(pl.position.x, 0, pl.position.z) - pl.global_basis.z * 2.0
			if Vector2(q.x - pl.position.x, q.z - pl.position.z).length() > 11.0: main.say("Too far away"); return false
			if main.land.y(q.x, q.z) > -0.25 or main.land.frozen(q.x, q.z) or main.land.biome(q.x, q.z) == Biomes.HELL or main.sites.inside(q, 0.8): main.say("It only opens on open water"); return false
			lilypad(q, 45.0 + pw * 12)
		"sporecloud":
			var q: Vector3 = at if hit else at - Vector3(0, 1, 0)
			var who: Node3D = main.struck(16.0) # on whoever you point at, not on the hill behind
			if who: q = who.mid() - Vector3(0, 0.5, 0)
			spores(q + Vector3(0, 0.5, 0), pw); Kit.sfx("puff", 0, 1.0, q, pl.position)
		"clean":
			wash(12.0 + pw * 4); var n := 0
			for f in foes(pl.position + Vector3(0, 1, 0), 7.0 + pw * 0.5):
				var to: Vector3 = f.mid() - c.global_position
				if to.normalized().dot(-c.global_basis.z) < 0.5: continue
				slip(f, 3.0 + pw * 0.5); n += 1
			for i in 26: fx(tip - c.global_basis.z * randf_range(1.6, 6.0) + Vector3(randf_range(-1, 1), randf_range(-0.6, 0.6), 0), Color(0.75, 0.97, 1), 1, 0.8, "drop", 0.14)
		"party": give("party", 26.0 + pw * 5); fx(pl.position + Vector3(0, 1.5, 0), Color(1, 0.75, 0.3), 16, 2.5); Kit.sfx("lick", -3)
		"horde": main.ossify.call_pals(pw); main.say("They giggle. They are yours")
		"echo":
			if last == "" or not main.magic.known.has(last): main.say("Cast something first"); return false
			var was: float = main.magic.wait.get(last, 0.0)
			var kept := last
			main.magic.wait[last] = 0.0; main.magic.cast(last, alt, true); main.magic.wait[kept] = was; Kit.sfx("squawk", -8, 1.4)
		_: return false
	return true

func strike(at: Vector3, dmg: float, r: float) -> void: # lightning
	var g := Geo.new()
	var p := []
	for i in 9: p.append(Vector3(randf_range(-0.9, 0.9) * (1.0 if i > 0 else 0.0), i * 4.0, randf_range(-0.9, 0.9) * (1.0 if i > 0 else 0.0)))
	g.tube("white", p, [0.03, 0.09, 0.1, 0.11, 0.12, 0.13, 0.14, 0.15, 0.15], 4); g.tube("white", [p[4], p[4] + Vector3(1.6, -2.5, 0.8), p[4] + Vector3(2.0, -4.6, 1.6)], [0.07, 0.05, 0.01], 3)
	var n := Kit.show_mesh(g.mesh({"glow": 1.0, "tint": Color(0.9, 0.95, 1)}), self)
	n.global_position = at; temps.append({"kind": "bolt", "n": n, "t": 0.22}); fx(at + Vector3(0, 0.3, 0), Color(0.85, 0.92, 1), 22, 5); Kit.sfx("thunder", 2, 1.0, at, main.player.position); main.player.shake = 0.25
	for f in foes(at, r): f.hurt(dmg)
func stomp(high: float) -> void: # from your own two feet, or from a height
	var pw: int = main.magic.power("quake")
	var p: Vector3 = main.player.position
	var k := 1.0 + clampf(high / 6.0, 0, 2.0)
	var r := (4.5 + pw * 0.5) * (1.0 + clampf(high / 14.0, 0, 0.8))
	if high > 4.0: main.magic.mix("Skyfall", "Trollstomp while high in the air")
	for f in foes(p, r):
		if not f is Demon and not f.grounded(): continue
		var n := (12.0 + pw * 4) * k
		if f is Beast and f.still > 0 and f.iced: n *= 2.5; f.still = 0; main.magic.mix("Shatter", "Frostbreath, then Trollstomp"); fx(f.mid(), Color(0.8, 0.95, 1), 26, 5); Kit.sfx("shatter")
		f.hurt(n); f.shove((f.mid() - p).normalized() * 10 * k + Vector3(0, 2, 0))
	for q in main.nature.near(p, r * 0.8):
		if q.gone < 0 and q.k in Flora.STONY and not q.get("busy", false): main.chop(q, 3 + pw, q.p + Vector3(0, 0.6, 0))
	for i in 20: main.magic.burst(p + Vector3(cos(i * 0.314), 0.05, sin(i * 0.314)) * r * 0.6, Color(0.7, 0.58, 0.42), 1, 3.0, "spark", 0.3)
	main.herd.startle(p, r + 4); main.player.shake = 0.35 * k; Kit.sfx("fall", 4, 1.5)
func room(p: Vector3) -> bool: # could you stand here?
	var q := PhysicsShapeQueryParameters3D.new()
	q.shape = CapsuleShape3D.new(); q.shape.radius = 0.3; q.shape.height = 1.5; q.transform = Transform3D(Basis(), p + Vector3(0, 0.95, 0)); q.collision_mask = 2 | 4
	return main.world.get_world_3d().direct_space_state.intersect_shape(q, 1).is_empty()
func pad(at: Vector3, deck: Vector2i, secs: float) -> void: # something to jump on
	var g := Geo.new()
	g.hard = true
	g.tube("flesh", [Vector3(0, 0, 0), Vector3(0, 0.16, 0), Vector3(0, 0.3, 0)], [0.55, 0.85, 0.6], 10, 1, Color(1.1, 0.7, 0.95)); g.cap("flesh", Vector3(0, 0.3, 0), 0.6, 10, Vector3.ZERO, Color(1.3, 0.85, 1.1))
	stand("bounce", g, Transform3D(Basis(), at), secs, deck, {"glow": 0.2}); limit("bounce", 4); fx(at, Color(1, 0.6, 0.9), 12, 2.5)
func whirl(at: Vector3) -> Node3D:
	var n := Node3D.new()
	add_child(n); n.global_position = at
	for i in 3:
		var g := Geo.new()
		for k in 9:
			var a := k * 0.5
			var r0 := 3.4 - k * 0.34
			g.quad("white", Vector3(cos(a) * r0, 0, sin(a) * r0), Vector3(cos(a) * (r0 - 0.35), 0, sin(a) * (r0 - 0.35)), Vector3(cos(a + 0.5) * (r0 - 0.66), 0, sin(a + 0.5) * (r0 - 0.66)), Vector3(cos(a + 0.5) * (r0 - 0.34), 0, sin(a + 0.5) * (r0 - 0.34)), Vector3(0, -9, 0), Vector2.ONE, Color(0.35, 0.65, 0.85) * (0.7 + k * 0.06))
		Kit.show_mesh(g.mesh({"glow": 0.7}), n).rotation.y = i * TAU / 3
	return n
func cloud(at: Vector3) -> Node3D:
	var g := Geo.new()
	for i in 7: g.ball("snow", Vector3(cos(i * 0.9) * 1.7 * (i % 3), 0.3 * (i % 2), sin(i * 0.9) * 1.5 * (i % 3)), Vector3(1.5, 0.7, 1.3), 4, 7, 0.1, i, 1, Color(0.62, 0.66, 0.76))
	var n := Kit.show_mesh(g.mesh({"goo": 1.0}), self)
	n.global_position = at
	return n
func free_land(mid: Vector3, r: float) -> bool: # the same rules as Moldland
	for q in main.build.rooms:
		var f := PackedVector2Array()
		for v in q.top: f.append(Vector2(v.x, v.z))
		if Geometry2D.is_point_in_polygon(Vector2(mid.x, mid.z), f) or Array(f).any(func(v): return v.distance_to(Vector2(mid.x, mid.z)) < r + 1): main.say("The house holds its land still"); return false
	if main.sites.holds(mid, r): main.say("This has stood too long to move"); return false
	return true
func dig(mid: Vector3, r: float, change: Callable) -> void: # and everything on it goes along
	main.land.edit(mid, r, change); main.nature.reseat(mid, r); main.land.flush()
	for t in main.build.things:
		if Vector2(t.p.x - mid.x, t.p.z - mid.z).length() < r and not t.get("up", false): t.p.y = main.land.y(t.p.x, t.p.z); t.node.position = t.p
	var p: Player = main.player
	p.position.y = maxf(p.position.y, main.land.y(p.position.x, p.position.z) + 0.05); main.herd.startle(mid, r)
func hut(d: Vector3) -> bool: # four walls, a roof, a door and a window, out of the wood you carry
	var b: Build = main.build
	if b.drawing or b.roofing: return false
	if main.count("wood") < 26: main.say("That takes 26 wood. You have %d" % main.count("wood")); return false
	var f := (d * Vector3(1, 0, 1)).normalized()
	var s := Vector3(-f.z, 0, f.x)
	var mid: Vector3 = main.player.position + f * 4.6
	var lo := 99.0
	var hi := -99.0
	for i in 9:
		var q := mid + s * (i % 3 - 1) * 2.3 + f * (i / 3 - 1) * 2.3
		var y: float = main.land.y(q.x, q.z)
		lo = minf(lo, y); hi = maxf(hi, y)
	if lo < 0.7 or hi - lo > 1.6: main.say("Find somewhere flatter, and dry"); return false
	if main.sites.holds(mid, 4.0) or b.things.any(func(t): return t.p.distance_to(mid) < 3.8) or b.pieces.any(func(q): return Array(q.a).any(func(v): return Vector2(v.x - mid.x, v.z - mid.z).length() < 4.4)): main.say("Something stands there already"); return false
	if main.nature.near(mid, 3.9).any(func(q): return q.gone < 0 and Nature.big(q.k)): main.say("A tree or a boulder is in the way"); return false
	for x in main.herd.all:
		if x.alive and x.grounded() and x.global_position.distance_to(mid) < 3.4 + x.SIZE[x.kind]: main.say("Something is standing there"); return false
	for x in temps.duplicate(): # nothing of yours may end up in the walls
		if x.kind == "dome" and x.n.global_position.distance_to(mid) < 6.5 or x.kind == "pot" and x.n.global_position.distance_to(mid) < 3.8: main.say("Something stands there already"); return false
		if x.kind in ["bounce", "bridge", "stalk"] and x.n.global_position.distance_to(mid) < (4.2 if x.kind != "bridge" else 20.0): gone(x)
	var had: int = main.count("wood")
	var was: int = b.pick
	b.pick = 0
	var pts := PackedVector3Array()
	for q in [[-2.0, -1.9], [2.0, -1.9], [2.0, 1.9], [-2.0, 1.9]]: var v: Vector3 = mid + s * q[0] + f * q[1]; v.y = main.land.y(v.x, v.z); pts.append(v)
	var n: int = b.rooms.size()
	b.finish_wall({"pts": pts, "closed": true})
	if b.rooms.size() == n: b.pick = was; return false
	b.roofing = {"i": n, "pitch": 1.9}; b.end_roof()
	for o in [[-1.0, "door"], [1.0, "window"]]:
		var want: Vector3 = mid + f * 1.9 * o[0]
		var best := {}
		for p in b.pieces:
			if p.kind != "wall": continue
			var m: Vector3 = (p.a[0] + p.a[1] + p.b[0] + p.b[1]) / 4.0
			if Vector2(m.x - want.x, m.z - want.z).length() < 0.9: best = p
		if best: b.open_wall(best, want, o[1])
	main.give("wood", had - 26 - main.count("wood"), false) # always the same, however the land lies
	b.pick = was; b.refresh_windows(); fx(mid + Vector3(0, 2, 0), Color(0.9, 0.7, 0.45), 40, 6); Kit.sfx("fall", 0, 1.3); main.player.shake = 0.2; main.say("A little house. Press Z while building to take it back")
	return true
func seek(alt: bool) -> bool:
	var p: Vector3 = main.player.position
	var to := Vector3.INF
	var what := ""
	if alt: # something old
		for q in main.sites.plans.values():
			if not q: continue
			var o: Vector3 = main.sites.up[q.cell].xf.origin if main.sites.up.has(q.cell) else q.p
			if o.distance_to(p) > 22 and (to == Vector3.INF or o.distance_to(p) < to.distance_to(p)): to = o; what = "Something old"
	else:
		if main.last_kind == "": main.say("Pick something first, and it will know what to look for"); return false
		for q in main.nature.near(p, 110.0):
			if q.k == main.last_kind and q.gone < 0 and q.get("picked", -1.0) < 0 and (to == Vector3.INF or q.p.distance_to(p) < to.distance_to(p)): to = q.p; what = "Another one"
	if to == Vector3.INF: main.say("Nothing like that near here"); return false
	var s := Kit.sprite("spark", 0.45, 1.0)
	s.material_override = Kit.mat("spark", {"bill": 1.0, "glow": 1.0, "tint": Color(0.6, 1, 0.85)}); add_child(s); s.global_position = p + Vector3(0, 1.2, 0); temps.append({"kind": "guide", "n": s, "t": 7.0, "to": to}); main.say("%s, %d steps that way" % [what, int(to.distance_to(p) / 0.7)]); Kit.sfx("chime", -4, 1.5)
	return true

# ---------- jars you throw ----------
# ---------- lily pads, spores and soap ----------
func lilypad(q: Vector3, secs: float) -> void:
	var g := Geo.new()
	g.hard = true
	for i in 13:
		var p := []
		for k in 2: var a := lerpf(0.17, TAU - 0.17, (i + k) / 13.0); p.append(Vector3(sin(a), 0, cos(a)) * 1.15)
		var up := Vector3(0, 0.1, 0)
		g.tri("leaf_pad", up * 0.6, p[0] + up, p[1] + up, Vector2(0.5, 0.5), Vector2(p[0].x, p[0].z) * 0.42 + Vector2(0.5, 0.5), Vector2(p[1].x, p[1].z) * 0.42 + Vector2(0.5, 0.5), Vector3(0, -9, 0)); g.quad("leaf_pad", p[0] + up, p[1] + up, p[1] - up, p[0] - up, Vector3.ZERO, Vector2(0.3, 0.1), Color(0.7, 0.85, 0.55))
	for i in 7: var a := i * TAU / 7; g.tri("skin", Vector3(0.55, 0.1, 0.2), Vector3(0.55 + cos(a) * 0.17, 0.22, 0.2 + sin(a) * 0.17), Vector3(0.55 + cos(a + 0.7) * 0.17, 0.22, 0.2 + sin(a + 0.7) * 0.17), Vector2.ZERO, Vector2.RIGHT, Vector2.ONE, Vector3(0.55, -2, 0.2), Color(1.3, 0.75, 0.95))
	stand("lilypad", g, Transform3D(Basis(Vector3.UP, randf() * TAU), Vector3(q.x, 0.02, q.z)), secs); limit("lilypad", 6); fx(Vector3(q.x, 0.2, q.z), Color(0.5, 1, 0.5), 14, 2.5); Kit.sfx("splash", -5, 1.3, q, main.player.position)
func puff_(at: Vector3) -> Node3D:
	var n := Node3D.new()
	add_child(n); n.global_position = at
	for i in 13:
		var big := i < 8
		var s := Kit.sprite("smoke" if big else "speck", randf_range(1.5, 2.3) if big else 0.09, 1.0)
		s.material_override = Kit.mat("smoke" if big else "speck", {"bill": 1.0, "glow": 0.5 if big else 1.0, "tint": [Color(0.5, 0.16, 0.7), Color(0.36, 0.1, 0.5), Color(0.72, 0.12, 0.3)][i % 3] if big else Color(1.0, 0.5, 0.95)})
		n.add_child(s); s.position = Vector3(cos(i * 2.4), 0, sin(i * 2.4)) * (0.35 + 0.16 * (i % 8)) + Vector3(0, 0.25 * (i % 4), 0); s.set_meta("o", s.position)
	return n
func spores(at: Vector3, pw: int) -> void: # pw -1: from a beast, and it is meant for you
	temps.append({"kind": "spores", "n": puff_(at), "t": 6.0 + pw * 0.6, "pw": pw}); fx(at, Color(0.7, 0.3, 0.95), 18, 3, "speck", 0.1)
	var l := temps.filter(func(t): return t.kind == "spores")
	if l.size() > 5: l[0].t = minf(l[0].t, 0.0)
var cough := 0.0
var sick := 0.0
func breathe(dt: float) -> void: # what the spores do to you, and to others
	cough -= dt; sick -= dt
	var go := cough <= 0
	if go: cough = 0.5
	var p: Player = main.player
	for t in temps:
		if t.kind != "spores": continue
		for s in t.n.get_children(): var o: Vector3 = s.get_meta("o"); s.position = o + Vector3(sin(now * 0.9 + o.x * 5.0), sin(now * 1.3 + o.z * 5.0) * 0.5, cos(now * 0.8 + o.z * 4.0)) * 0.22; s.visible = s.global_position.distance_to(p.cam.global_position) > 1.7 # you can still see the way out
		t.n.scale = Vector3.ONE * clampf(t.t * 0.9, 0.05, 1.0)
		if not go: continue
		if t.pw < 0:
			if main.mode != "dead" and (p.position + Vector3(0, 1, 0)).distance_to(t.n.global_position) < 2.2: poison(5.0)
		elif not t.has("far"):
			for f in foes(t.n.global_position, 2.3): f.hurt(3.0 + t.pw)
	if feel("poison") and sick <= 0 and main.mode != "dead": # it never finishes you off
		sick = 1.0; var was: float = main.hp; main.hp = minf(main.hp, maxf(main.hp - 3.0, 1.0)); fx(p.position + Vector3(0, 1.3, 0) - p.global_basis.z * 0.8, Color(0.65, 0.25, 0.9), 3, 0.8, "speck", 0.06)
		if main.hp < was: main.hurt = maxf(main.hurt, 0.35)
func poison(s: float) -> void:
	if feel("clean") or main.feel("hard") or main.safe and main.mode != "play": return
	if not feel("poison"): Kit.sfx("squelch", -4, 1.5); main.tip("poison", "Poisoned. Get out of the cloud. Somebody very clean could help")
	give("poison", s)
func wash(s: float) -> void:
	auras.erase("poison"); give("clean", s * 4.0); main.hp = minf(main.hp + s, 100.0); fx(main.player.position + Vector3(0, 1.0, 0) - main.player.global_basis.z * 1.5, Color(0.8, 0.98, 1), 20, 1.4, "drop", 0.09); Kit.sfx("squirt", 0)
func slip(f: Node3D, s: float) -> void: # legs in the air
	if f is Friend: hold(f, s * 0.5); return
	f.hurt(3); if not is_instance_valid(f) or not f.alive: return
	f.shove((f.global_position - main.player.position).normalized() * 6.0); hold(f, s); fx(f.mid(), Color(0.8, 0.98, 1), 12, 2.5, "drop", 0.18)
func fling(k: String) -> void:
	var c: Camera3D = main.player.cam
	var s := Kit.sprite("i_" + k, 0.34, 0.2)
	main.magic.add_child(s); s.global_position = c.global_position - c.global_basis.z * 0.6 + c.global_basis.x * 0.2
	main.magic.bolts.append({"n": s, "v": -c.global_basis.z * 17.0 + Vector3(0, 3.2, 0), "t": 4.0, "dmg": 0, "sun": false, "flask": k}); main.player.jab = 1.0; Kit.sfx("cast", -8, 0.8)
func smash(k: String, at: Vector3, hit: Dictionary) -> void:
	Kit.sfx("shatter" if k != "quillball" else "quill", 0, 1.1, at, main.player.position); fx(at, Color(0.85, 0.95, 1), 8, 3, "spark", 0.12)
	var c := Brew.hue(k)
	var r := 4.2
	match k:
		"firejar":
			fx(at, Color(1, 0.55, 0.2), 34, 6, "flame", 0.4); Kit.sfx("ember", 2, 0.6)
			for f in foes(at, r): f.hurt(34)
		"stormjar": strike(at, 42, 3.4)
		"goojar", "inkjar":
			fx(at, c, 28, 4, "drop", 0.3)
			for f in foes(at, r): # hurting would wake it, so that goes first
				f.hurt(4 if k == "inkjar" else 14)
				if f is Demon or f.alive: hold(f, 7.0 if k == "inkjar" else 4.0)
		"sporejar": spores(at + Vector3(0, 0.6, 0), 3)
		"soapjar":
			fx(at, Color(0.8, 0.98, 1), 34, 4, "drop", 0.25); Kit.sfx("squirt", 0, 1.0, at, main.player.position)
			for f in foes(at, r): slip(f, 5.0)
		"sleepjar":
			fx(at, c, 30, 2.5)
			for f in foes(at, r + 1): hold(f, 20.0)
		"smokejar": fx(at, Color(0.45, 0.45, 0.52), 40, 3.5, "smoke", 0.9); give("shade", 25.0); main.fighting = 0.0
		"quillball":
			for i in 14:
				var v := Vector3(cos(i * 0.449), randf_range(0.0, 0.35), sin(i * 0.449))
				var g := Geo.new()
				g.tube("teeth", [Vector3(0, 0, 0.18), Vector3(0, 0, -0.26)], [0.026, 0.002], 4, 1, Color(0.75, 0.25, 0.22))
				var q := Kit.show_mesh(g.mesh({"glow": 0.4}), main.magic)
				q.global_position = at + Vector3(0, 0.35, 0); q.look_at(q.global_position + v, Vector3.UP); main.magic.bolts.append({"n": q, "v": v * 26.0, "t": 0.5, "dmg": 13, "sun": false, "quill": true})
		"growjar":
			fx(at, Color(0.5, 1, 0.45), 30, 4)
			for d in main.nature.near(at, 9.0):
				if d.gone < 0 and d.get("picked", -1.0) >= 0: main.nature.ripen(d)
				elif d.gone >= 0 and not Nature.FINDS.has(d.k) and main.build.room_at(d.p) < 0: main.nature.bring(d); main.herd.startle(d.p, 1.6)
			for t in main.build.things:
				if t.kind == "plot" and t.crop != "" and t.node.global_position.distance_to(at) < 9: t.g = minf(t.g + 0.6, 1.0); main.build.fill_plot(t)
		"bouncejar": # it broke in the air, or on somebody: it still grows on whatever is under that
			var down: Dictionary = main.ray(at + Vector3(0, 0.3, 0), at - Vector3(0, 12, 0), 1 | 4)
			if hit and hit.normal.y > 0.6: down = hit
			if down and down.normal.y > 0.5 and down.position.y > 0.05 and not down.collider.has_meta("temp"): pad(down.position, main.sites.deck_of(down.collider), 90.0)
			else: main.say("It needs something to grow on")
func fade_pot(t: Dictionary) -> void:
	temps.erase(t); fx(t.n.global_position + Vector3(0, 0.6, 0), Color(0.5, 1, 0.6), 16, 2.5); main.build.drop_thing(t.thing)

# ---------- picking things up by watching ----------
func watch(id: String) -> void:
	if main.magic.known.has(id): return
	main.magic.deed(id)
	if not main.magic.known.has(id): study = [id, float(main.magic.deeds[id]) / Kit.SPELLS[id][5], 1.7]
func notice() -> void: # once a second
	var p: Player = main.player
	for b in main.herd.all:
		if not b.alive or not b.visible: continue
		var d: float = b.global_position.distance_to(p.position)
		if TEACH.has(b.kind) and d < TEACH[b.kind][1] and not main.magic.known.has(TEACH[b.kind][0]) and (d < 7 or main.ray(p.cam.global_position, b.mid(), 1 | 4).is_empty()): watch(TEACH[b.kind][0])
		if b.tame and b.kind == "goohawk": watch("echo")
		if b.kind == "thig" and b.mood == "angry" and d < 6: watch("thorns")
	if main.mount: watch("call")
	if main.demon.alive and main.near_demon < 10: watch("wing")
	if main.sites.riding != Sites.NONE: watch("wind")
	if main.found.size() >= 20: watch("potcall")
	if p.sunk > 0.05: watch("snare")
	for u in main.sites.up.values():
		if u.q.kind == "sandcastle" and p.position.distance_to(u.xf.origin) < 11: main.tip("duck", "The door is low. X to crouch, X again to stand")
		for s in u.w.statues: if (u.xf * s[0]).distance_to(p.position) < 5.0: watch("decoy")
		if not PLACES.has(u.q.kind) or main.magic.known.has(PLACES[u.q.kind]): continue
		var v: Vector3 = u.xf.affine_inverse() * p.position
		if absf(v.x) < u.q.half.x + 1.0 and absf(v.z) < u.q.half.y + 1.0 and v.y > -4: watch(PLACES[u.q.kind])

var beat := 0.0
func behind(dt: float) -> void: # whatever comes up at your back
	beat -= dt
	if beat > 0 or main.mode != "play": return
	beat = 0.2
	var p: Player = main.player
	var f := -p.global_basis.z
	for q in foes(p.position + Vector3(0, 1, 0), 3.6):
		var to: Vector3 = (q.mid() - p.position) * Vector3(1, 0, 1)
		if to.normalized().dot(f) > -0.15 or q is Beast and not q.mood == "angry" and to.length() > 2.2: continue
		q.hurt(6 + main.magic.power("party") * 3); q.shove(to.normalized() * 15.0 + Vector3(0, 3, 0)); fx(p.position + to.normalized() * 0.8 + Vector3(0, 1.3, 0), Color(1, 0.75, 0.3), 18, 4.0); Kit.sfx("twang", 0, randf_range(0.9, 1.2)); beat = 0.9
func lamps() -> Array:
	var l := []
	for t in temps:
		if t.kind == "flare": l.append([t.n.global_position, Color(1.35, 1.2, 0.95) * clampf(t.t, 0, 1), 46.0])
		elif t.kind == "bolt": l.append([t.n.global_position + Vector3(0, 1.5, 0), Color(2.2, 2.4, 2.8), 30.0])
		elif t.kind == "bridge": l.append([t.n.global_transform * Vector3(0, 0.6, -3), Color(0.35, 0.45, 0.6), 8.0])
	if main.feel("shine"): l.append([main.player.position + Vector3(0, 1.4, 0), Color(1.0, 0.82, 0.45), 13.0])
	return l
func _process(dt: float) -> void:
	if not main or not main.player or main.stopped(): return
	now += dt; tick -= dt; study[2] -= dt
	for k in auras.keys():
		auras[k] -= dt
		if auras[k] <= 0: auras.erase(k)
	if tick <= 0 and main.mode in ["play", "wheel"]: tick = 1.0; notice()
	if feel("party"): behind(dt)
	breathe(dt)
	var p: Player = main.player
	for t in temps.duplicate():
		t.t -= dt
		if t.has("on") and main.sites.up.has(t.on[0]): t.n.global_transform = main.sites.up[t.on[0]].xf * t.on[1]
		match t.kind:
			"stalk":
				var to: float = t.top if t.t > 0 else t.base - 0.6
				var was: float = t.y
				t.y = move_toward(t.y, to, dt * (5.0 if t.t > 0 else 3.0)); t.n.global_position.y = t.y + 0.02
				if Vector2(p.position.x - t.n.global_position.x, p.position.z - t.n.global_position.z).length() < 1.4 and absf(p.position.y - was) < 0.8 and t.y != was and p.velocity.y <= 0.5: p.position.y = maxf(t.y + 0.04, main.land.y(p.position.x, p.position.z)); p.velocity.y = 0; p.fall = 0
				if t.t <= 0 and t.y <= t.base - 0.55: gone(t)
				continue
			"whirl":
				t.n.rotation.y -= dt * 7
				for f in foes(t.n.global_position, 9.0) if not t.has("far") else []:
					var way: Vector3 = (t.n.global_position - f.global_position) * Vector3(1, 0, 1)
					var step := (way.limit_length(1.0) * 6.0 + way.normalized().rotated(Vector3.UP, 1.2) * 3.0) * dt
					if f is Friend: f.drag(step); continue
					if f is Beast: main.net.take_over(f)
					if f is Fiend and f.part != "": continue
					if f is Demon: f.global_position += step * 0.6
					elif f.kind != "wiztrap" and not f.bad(f.position + step): f.position += step
				for q in main.drops:
					if q.n.position.distance_to(t.n.global_position) < 8: q.erase("on"); q.v = (t.n.global_position - q.n.position) * 2.0 + Vector3(0, 0.5, 0)
				if randf() < dt * 30: var a := randf() * TAU; fx(t.n.global_position + Vector3(cos(a), 0, sin(a)) * 3, Color(0.5, 0.8, 1), 1, 1.5, "drop", 0.18)
			"snare":
				if not t.has("far"):
					for f in foes(t.n.global_position + Vector3(0, 0.5, 0), 0.4):
						if (f.global_position - t.n.global_position).length() > 1.3 + (f.SIZE[f.kind] if f is Beast else 0.0): continue
						f.hurt(8.0 + t.pw * 2); if is_instance_valid(f) and f.alive: hold(f, 5.0 + t.pw * 0.5)
						fx(t.n.global_position, Color(0.4, 1, 0.5), 24, 4); Kit.sfx("snap", 2, 0.6); t.t = 0.0; break
			"decoy": # it walks on, as if nothing had happened
				var q: Vector3 = t.n.global_position - t.n.global_basis.z * dt * 2.6
				if main.ray(t.n.global_position + Vector3(0, 0.8, 0), q + Vector3(0, 0.8, 0) - t.n.global_basis.z * 0.5, 2 | 4) or main.land.y(q.x, q.z) < -0.6: t.n.rotation.y += dt * 3.0
				else: t.n.global_position = Vector3(q.x, move_toward(t.n.global_position.y, main.land.y(q.x, q.z), dt * 6.0) + absf(sin(t.t * 7.0)) * 0.004, q.z)
				t.n.rotation.z = sin(t.t * 7.0) * 0.06
			"rain":
				for i in 3: # drops from the cloud, and what they fall on
					var a := randf() * TAU
					var o: Vector3 = t.n.global_position + Vector3(cos(a), 0, sin(a)) * sqrt(randf()) * t.r * 0.8
					var s := Kit.sprite("drop", 0.16, 0.6)
					s.material_override = Kit.mat("drop", {"bill": 1.0, "glow": 0.6, "tint": Color(0.6, 0.8, 1)}); main.magic.add_child(s); s.global_position = o
					main.magic.bits.append({"n": s, "v": Vector3(0, -9, 0), "t": 0.62, "size": 1.0})
				for q in main.build.things:
					if q.kind == "plot" and q.wet < 0.95 and Vector2(q.node.global_position.x - t.at.x, q.node.global_position.z - t.at.z).length() < t.r + 0.5: q.wet = 1.0; main.build.fill_plot(q)
			"flare":
				var to := p.position + Vector3(0, 8.5, 0)
				if p.under: to.y = p.position.y + 4.0
				t.n.global_position = t.n.global_position.lerp(to, 1.0 - exp(-dt * 1.6))
			"guide":
				var way: Vector3 = t.to - t.n.global_position
				way.y = 0
				var q: Vector3 = t.n.global_position + way.limit_length(1.0) * dt * 9.0
				q.y = lerpf(q.y, maxf(main.land.y(q.x, q.z), 0) + 1.2, 1.0 - exp(-dt * 6)); t.n.global_position = q
				if randf() < dt * 26: fx(q, Color(0.6, 1, 0.85), 1, 0.4, "spark", 0.18)
				if way.length() < 0.8: t.t = minf(t.t, 0.0)
			"pot":
				if not is_instance_valid(t.n): temps.erase(t); continue
				if t.t <= 0 and main.mode == "cauldron" and is_same(main.brew_spot, t.thing): t.t = 1.0 # never while you are using it
				if t.t <= 0: fade_pot(t)
				continue
			"ice", "bridge", "dome", "bounce", "lilypad": t.n.visible = t.t > 3.0 or fmod(t.t * 5.0, 1.0) > 0.3 # a warning
		if t.t <= 0:
			if t.kind in ["ice", "dome", "bridge", "bounce", "lilypad"]: gone(t)
			else:
				if t.kind == "decoy": fx(t.n.global_position + Vector3(0, 1, 0), Color(0.5, 0.65, 1), 20, 3)
				main.net.temp_gone(t); temps.erase(t); t.n.queue_free()
