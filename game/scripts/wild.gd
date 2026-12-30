class_name Wild extends Beast
# The beasts of the other lands. JC invented them all. Looks are in looks.gd, where they live in herd.gd.
# Each kind thinks in the function named after it, like in beast.gd.
const NAMES := {"lili": "Lili", "sporetail": "Sporetail", "teenster": "Teenster", "eagle": "Mullet Eagle", "crab": "Hermit Crab", "elk": "Tree Elk", "lion": "Black Lion", "gnome": "Stone Gnome", "troll": "Troll", "shroomie": "Shroomie", "porcubean": "Porcubean", "yeti": "Yeti", "angler": "Anglerfish", "sunfish": "Sunfish", "wiztrap": "Venus Wiztrap", "snake": "Watersnake", "fish": "Fish", "shark": "Shark", "squid": "Squid", "tropic": "Tropical Fish", "seahorse": "Seahorse", "blobfish": "Blobfish", "goblin": "Goblin"}
const WET := ["lili", "angler", "sunfish", "snake", "fish", "shark", "squid", "tropic", "seahorse", "blobfish"]
const FIERCE := ["lili", "sporetail", "teenster", "eagle", "elk", "lion", "troll", "shroomie", "yeti", "snake", "shark", "squid", "angler", "wiztrap"] # hit one of these and it hits back
const DROPS := {"lili": [["lilivine", 3]], "sporetail": [["sporesac", 2]], "teenster": [["cleangel", 2]], "eagle": [["proudfeather", 2], ["mullet", 1]], "crab": [["crabclaw", 2]], "elk": [["livingbark", 3]], "lion": [["blackmane", 2]], "gnome": [["stone", 2]], "troll": [["trolltooth", 2]], "shroomie": [["purplegoo", 2]], "porcubean": [["beanquill", 2], ["redbean", 1], ["blackbean", 1]], "yeti": [["yetifur", 3]], "angler": [["lure", 1], ["fish", 1]],
	"sunfish": [["sunscale", 1], ["fish", 1]], "wiztrap": [["nectar", 2]], "snake": [["stormscale", 2]], "fish": [["fish", 1]], "shark": [["sharktooth", 3]], "squid": [["ink", 3]], "tropic": [["brightscale", 1]], "seahorse": [["brightscale", 1]], "blobfish": [["blobjelly", 2]], "goblin": [["goblinscale", 2]]}
const LOVES := {"gnome": "jam", "shroomie": "cocoabean", "eagle": "pie"} # a SUGGESTED favourite food each, for the player to find out. JC decides
const CLOSE := {"eagle": ["blueapple", "candyapple", "cider", "mooncider", "greenpie", "fishpie", "tart", "grilledfish"], "gnome": ["berry", "blueapple", "pie", "cider"], "shroomie": ["coffeebean", "blackbean", "redbean", "greenbean"]} # getting warmer
const CRY := {"lili": "creak", "sporetail": "wheeze", "teenster": "teen", "eagle": "screech", "crab": "clack", "elk": "bellow", "lion": "growl", "gnome": "giggle", "troll": "grunt", "shroomie": "squeak", "porcubean": "squeak", "yeti": "roar", "wiztrap": "hiss", "snake": "hiss", "goblin": "cackle"}
const LOW := {"elk": -0.9, "crab": -0.25} # the lowest ground each will stand on. The others stay dry
const WORK := {"wood": ["pine", "oak", "palm", "deadtree", "kapok", "redwood", "snowpine", "oldoak", "willow", "log", "blueapple", "birch", "maple", "cypress", "spruce", "snowspruce", "snag", "bigstump", "beantree", "joshua", "acacia"], "stone": ["rock", "pebble", "vinerock", "snowrock", "sandrock"], "berry": ["bush", "winterberry", "seagrape"]}
const CHORES := ["follow", "wood", "stone", "berry", "stay"]
const ASK := {"follow": "Come with me", "wood": "Gather wood", "stone": "Gather stone", "berry": "Gather berries", "stay": "Stay here"}
const HOLDS := 8 # what a gnome can carry
var id := "" # where it was born, so nobody comes twice
var kept := false # yours, or an elk you rode: saved with the world
var phase := "roam"
var seen_t := 0.0
var wind := 0.0 # winding up to strike
var stun := 0.0
var slow := 0.0
var hide_ := 0.0
var fright := 0.0
var off := Vector3.ZERO # its place in the school
var ring := 6.0
var depth := 1.2 # how much water it wants under it
var sight := 0.0
var clear := false
var rest := 0.0
var glim: MeshInstance3D = null # an anglerfish's light on the ice
# gnomes
var chore := "follow"
var sack := {}
var spot_: Dictionary = {} # the tree or bush it is busy with
var done := 0.0
var owed := 0.0
var able := false
var route: Array[Vector3] = []
var store: Dictionary = {}
var stuck := 0.0
var prank := randf_range(6, 40)
var loot := ""
var door: Dictionary = {}
var door_t := 0.0
var shown: MeshInstance3D
# elks
var rise := 0.0
var fresh := 0.0 # slept well in a stable
var aloft := false

func shapes() -> void: Looks.dress(self)
func title() -> String: return called if called != "" else NAMES[kind]
func say(_id: String) -> void: cry(1.25)
func hear(_id: String) -> void: pass
func cry(pitch := 1.0, db := 0.0) -> void:
	if CRY.has(kind): Kit.sfx(CRY[kind], db, pitch, position, main.player.position)
func swims() -> bool: return kind in WET
func bad(q: Vector3) -> bool:
	var g: float = main.land.y(q.x, q.z)
	if swims(): return g > -1.15 or main.sites.inside(q, 1.0)
	if main.arts.in_dome(q) and not tame: return true
	if not main.nature.pool_at(q, 0.5).is_empty(): return true
	if g < LOW.get(kind, 0.75): return true
	if kind == "gnome" and tame and not route.is_empty(): return false # it is on its way through your door
	return main.build.room_at(q) >= 0 and main.build.room_at(position) < 0 or main.sites.inside(q)
func settle(dt: float) -> void:
	var g: float = floor_at(position).y if tame and main.build.room_at(position) >= 0 else main.land.y(position.x, position.z)
	position.y = lerpf(position.y, g, 1.0 - exp(-dt * 14))
func walk(to: Vector3, speed: float, dt: float) -> bool: return super.walk(to, (speed if dread <= 0 else maxf(speed, 4.6)) * (0.45 if slow > 0 else 1.0), dt)
func near_to(to: Vector3, reach: float, speed: float, dt: float) -> bool: # right up to something solid
	var far := Vector2(to.x - position.x, to.z - position.z).length()
	if far < reach: pace = lerpf(pace, 0.0, 1.0 - exp(-dt * 9)); settle(dt); turn_to(to - position, dt); stuck = 0; return true
	if far < reach + 1.5: blocked = 0.3; detour = 0
	stuck += dt; walk(to, speed, dt)
	return false
func be_afraid(p: Player) -> void: # the ones that hunt forget about you and go somewhere else, on their own legs
	if kind in ["porcubean", "gnome", "goblin", "blobfish", "shroomie"]: mood = "flee"; return
	mood = "calm"; seen_t = 0.0; clear = false
	if phase in ["slam", "stalk"]: phase = "roam"
	if grounded() and (think <= 0 or goal.distance_to(p.position) < position.distance_to(p.position)):
		think = 1.6; var away := ((position - p.position) * Vector3(1, 0, 1)).normalized()
		for a in [0.0, 0.5, -0.5, 1.0, -1.0, 1.7, -1.7]:
			goal = position + away.rotated(Vector3.UP, a) * 13
			if not bad(goal) and not bad(position.lerp(goal, 0.5)): break
func sees(p: Player, d: float, far: float) -> bool: # looked up a few times a second
	if dread > 0: clear = false; return false
	if d > far * (0.6 if p.duck else 1.0) or main.safe or main.feel("shade") or main.mode == "dead": sight = 0; clear = false; return false
	if sight <= 0: sight = 0.3; clear = main.ray(mid() + Vector3(0, 0.3, 0), p.cam.global_position, 1 | 4).is_empty() and not (grounded() and scared())
	return clear
func scared() -> bool: return main.build.things.any(func(q): return q.kind == "scarebeast" and q.node.global_position.distance_to(position) < 9.5 or q.kind == "goblincandle" and kind == "goblin" and q.node.global_position.distance_to(position) < 13.0)
func strike(n: float, force: float, up := 3.0) -> void:
	var p: Player = main.player
	main.damage(n * main.pals.fierce(self)); p.velocity += ((p.position - position) * Vector3(1, 0, 1)).normalized() * force + Vector3(0, up, 0)

# ---------- being hit ----------
func shove(w: Vector3) -> void: push = w * {"elk": 0.3, "troll": 0.15, "yeti": 0.35, "wiztrap": 0.0, "shark": 0.4, "squid": 0.3}.get(kind, 1.0)
func hurt(n: float) -> void:
	if not alive or tame or jarred or stall != Vector3.INF or down > 0 and not main.pals.finish(self): return
	main.net.take_over(self)
	if kind == "crab" and hide_ > 0: n *= 0.3; Kit.sfx("clack", 0, 0.8, position, main.player.position)
	n = main.pals.land(self, n * main.pals.might() * (1.25 if main.hobby.drawn.has(kind) else 1.0))
	if still > 0 and not iced: still = 0.0
	hp -= n; flash = 0.25; think = 0.0; mood_t = 13.0; mood = "angry" if kind in FIERCE else "flee"; prank = 60; fright = 3.0
	if kind == "elk" and hp < 30: mood = "flee"
	if kind == "crab": hide_ = 3.0
	main.magic.burst(mid(), {"elk": Color(0.6, 0.45, 0.3), "gnome": Color(0.7, 0.7, 0.7), "shroomie": Color(0.75, 0.4, 1), "wiztrap": Color(0.5, 0.9, 0.35), "squid": Color(1, 0.55, 0.7), "lili": Color(0.5, 0.9, 0.35), "sporetail": Color(0.6, 0.25, 0.85)}.get(kind, Color(0.85, 0.35, 0.3)), 8, 2.5)
	cry(1.1, 1)
	if kind == "goblin": empty_sack()
	elif loot != "": main.drop(loot, position + Vector3(0, 0.6, 0)); loot = ""; carry_look(); prank = 150.0
	if hp <= 0 and not main.pals.floor_(self): fall()
func fall() -> void:
	go_limp(); alive = false; visible = false; gone_day = main.days; kept = false
	if main.mount == self: main.climb_down()
	if main.grab.get("by") == self: main.wriggle_free(true)
	if id != "": main.herd.gone[id] = main.days; main.net.dead(id, main.days)
	main.magic.burst(mid(), Color(0.95, 0.85, 0.7), 24, 4.5); Kit.sfx("squelch" if kind in ["shroomie", "wiztrap", "squid", "blobfish"] else "whack", 1, 0.7, mid(), main.player.position)
	for q in DROPS[kind]:
		for i in q[1]: main.drop(q[0], mid() + Vector3(randf_range(-0.4, 0.4), 0.2, randf_range(-0.4, 0.4)))

# ---------- every frame ----------
func _process(dt: float) -> void:
	if far and main: main.net.puppet(self, dt); return
	if not main or not main.mode in ["play", "panel", "notes", "cauldron", "name", "store", "dead"] and not (main.net.on and not main.stopped()): return
	if uid != "": fresh = 0.0; stun -= dt; wind -= dt; super._process(dt); return
	fresh -= dt; sight -= dt; stun -= dt; slow -= dt; hide_ -= dt; fright -= dt; wind -= dt; rest -= dt; prank -= dt; door_t -= dt
	if alive and main.mount == self: # you have the reins. player.gd moves it
		t += dt; flash -= dt; gait(dt); return
	if tame or kept:
		var far: float = position.distance_to(main.player.position)
		if far > 85.0 and not (tame and chore == "follow" and not stay): # it gets on with things while you are away
			visible = false
			if tame and WORK.has(chore) and able: owed += dt
			return
		if owed > 0: pay()
	super._process(dt)
	if jarred or down > 0: return
	if grudge_t > 0 and alive and not Moves.LIST.has(kind): grudge_t -= dt; main.pals.bump(self)
	if alive and grounded() and visible and stall == Vector3.INF: make_way(dt)
func make_way(dt: float) -> void: # never stands inside you
	var p: Player = main.player
	if absf(p.position.y - position.y) > 2.0 or main.grab.get("by") == self or kind == "wiztrap": return
	var w := (position - p.position) * Vector3(1, 0, 1)
	var gap: float = ROOM[kind] + 0.3
	if w.length() >= gap or w.length() < 0.01: return
	var to := position + w.normalized() * minf(gap - w.length(), dt * 6.0)
	if not bad(to): position = to

# ---------- E ----------
func prompt() -> String:
	if not alive or main.mount == self: return ""
	if stall != Vector3.INF: return "Let %s out" % Stable.called(self)
	if kind == "elk": return "Climb on" if mood == "calm" else ""
	if kind == "teenster": return "Hold out your hands" if mood == "calm" else ""
	if not kind in LOVES: return ""
	if tame:
		if load_() > 0: return "Take %d %s   (R: name)" % [load_(), ", ".join(sack.keys().map(func(k): return Kit.ITEMS[k][0].to_lower()))]
		if kind == "gnome": return ASK[CHORES[(CHORES.find(chore) + 1) % CHORES.size()]] + "   (R: name)"
		return ("Come with me" if stay else "Stay here") + "   (R: name)"
	if mood != "calm": return ""
	if main.hand != "" and Kit.ITEMS[main.hand][1] == "eat": return "Offer " + Kit.ITEMS[main.hand][0].to_lower()
	return "Look at the " + NAMES[kind].to_lower()
func use() -> void:
	if stall != Vector3.INF: main.stable.out(self); return
	if kind == "elk": main.climb_on(self); return
	if kind == "teenster":
		pump_t = 0.5; turn_to(main.player.position - position, 1.0)
		if dry > 0: main.say("The pump only wheezes. Give it a while"); Kit.sfx("puff", -6, 1.8); return
		dry = 75.0; main.arts.wash(20.0); cry(1.1); main.say("Your hands have never been this clean"); return
	if not tame:
		if main.hand == "" or Kit.ITEMS[main.hand][1] != "eat": main.say("It keeps looking at your hands. Maybe it is hungry"); cry(1.2); return
		taste(main.hand); return
	if load_() > 0:
		for k in sack: main.give(k, sack[k])
		sack = {}; able = true; carry_look(); cry(1.3); hop(); return
	if kind == "gnome":
		chore = CHORES[(CHORES.find(chore) + 1) % CHORES.size()]; stay = chore == "stay"; home = position; route.clear(); spot_ = {}; store = {}; stuck = 0; able = false
		main.say({"follow": "%s comes with you", "wood": "%s goes looking for wood", "stone": "%s goes looking for stone", "berry": "%s goes looking for berries", "stay": "%s sits down here"}[chore] % title())
		if WORK.has(chore): main.tip("gnome", "It can carry %d things. Put a trunk nearby and it fills that" % HOLDS)
	else: stay = not stay; chore = "stay" if stay else "follow"; home = position; main.say(("%s waits here" if stay else "%s comes with you") % title())
	cry(1.2); hop(); main.save_t = minf(main.save_t, 5)
func hop() -> void:
	if not is_inside_tree(): return
	var tw := create_tween()
	tw.tween_property(body, "position:y", 0.28, 0.12).set_ease(Tween.EASE_OUT); tw.tween_property(body, "position:y", 0.0, 0.14).set_ease(Tween.EASE_IN)
func taste(k: String) -> void:
	if chew > 0: return
	chew = 1.2
	if k != LOVES[kind]:
		main.say(("It licks the %s. Close, but not quite" if k in CLOSE[kind] else "It sniffs the %s and pushes it back") % Kit.ITEMS[k][0].to_lower()); cry(0.8); return
	main.give(k, -1); trust += 1; cry(1.4); hop(); main.magic.burst(mid() + Vector3(0, 0.3, 0), Color(1, 0.8, 0.4), 12, 2.4)
	if trust < TRUST: main.say(["It eats the whole thing in one go", "It would like another. And quickly"][trust - 1]); return
	tame = true; kept = true; stay = false; chore = "follow"; mood = "calm"; loot = ""; hp = HP[kind]
	main.fanfare("i_" + k, {"shroomie": "violet", "eagle": "orange"}.get(kind, "green"), "A %s is yours" % NAMES[kind], {"shroomie": "It spits at whatever is after you. E: stay", "eagle": "It dives at whatever is after you. E: stay"}.get(kind, "Press E to give it things to do")); Kit.sfx("learn" if kind != "eagle" else "lick", -3, 1.3 if kind != "eagle" else 1.0); main.save_t = 4
	await get_tree().create_timer(2.0).timeout
	if is_inside_tree() and main.mode == "play" and main.grab.is_empty(): main.name_beast(self)
func load_() -> int:
	var n := 0
	for k in sack: n += sack[k]
	return n

# ---------- things in common ----------
func legs(rate: float, big: float, four := false, first := 0) -> float:
	var sw := sin(t * rate) * clampf(pace / 1.5, 0, 1) * big
	if four:
		for i in 4: limbs[first + i].rotation.x = sw * (1 if i in [0, 3] else -1)
	else: limbs[first].rotation.x = sw; limbs[first + 1].rotation.x = -sw
	return sw
func look_at_you(p: Player, d: float, far: float, dt: float, tall: float, most := 1.0) -> void:
	var to := p.cam.global_position - position - Vector3(0, tall, 0)
	var a := clampf(wrapf(atan2(-to.x, -to.z) - rotation.y, -PI, PI), -most, most) if d < far else 0.0
	head.rotation.y = lerpf(head.rotation.y, a, 1.0 - exp(-dt * 5)); head.rotation.x = lerpf(head.rotation.x, clampf(atan2(to.y, Vector2(to.x, to.z).length()), -0.6, 0.6) if d < far else 0.0, 1.0 - exp(-dt * 5))
func run_away(p: Player, speed: float, dt: float) -> void:
	if think <= 0:
		think = 1.4; var away := ((position - p.position) * Vector3(1, 0, 1)).normalized()
		for a in [0.0, 0.5, -0.5, 1.0, -1.0, 1.7, -1.7, 2.4, -2.4]:
			goal = position + away.rotated(Vector3.UP, a) * 11
			if not bad(goal) and not bad(position.lerp(goal, 0.5)): break
	if walk(goal, speed, dt): think = minf(think, 0.2)

# ---------- on land ----------
func crab(dt: float, p: Player, d: float) -> void: # sideways, and inside its shell the moment you hurry
	if d < 2.7 and p.velocity.length() > 2.6 and hide_ <= 0: hide_ = 2.4; Kit.sfx("clack", -4, 1.2, position, p.position)
	var inn := hide_ > 0
	if inn: pace = 0; settle(dt)
	else:
		if think <= 0: think = randf_range(3, 9); stroll(6.0)
		walk(goal, 0.6, dt)
	head.position = head.position.lerp(Vector3(0, 0.15, 0.08) if inn else Vector3(0, 0.13, -0.1), 1.0 - exp(-dt * 14)); head.scale = head.scale.lerp(Vector3.ONE * (0.42 if inn else 1.0), 1.0 - exp(-dt * 14))
	body.rotation.y = lerp_angle(body.rotation.y, PI / 2 if pace > 0.1 else 0.0, 1.0 - exp(-dt * 6)); body.position.y = lerpf(body.position.y, -0.045 if inn else 0.0, 1.0 - exp(-dt * 12))
	for i in 6: limbs[i].rotation.z = sin(t * 16 + i * 2.1) * clampf(pace * 1.4, 0, 1) * 0.35
	for i in 2: limbs[6 + i].rotation.y = sin(t * 1.3 + i * 2) * 0.2

func elk(dt: float, p: Player, d: float) -> void: # wants no trouble
	var eating := false
	match mood:
		"angry":
			if p.wet or d > 30: mood = "calm"
			wind = maxf(wind, 0)
			walk(p.position, 6.8, dt)
			if d < 2.3 and bite <= 0: bite = 2.0; strike(15, 9, 4); push = (position - p.position).normalized() * 6; Kit.sfx("whack", 2, 0.7)
		"flee": run_away(p, 8.0, dt)
		_:
			if d < 4.5 and not kept or rest > 0: pace = lerpf(pace, 0, 1.0 - exp(-dt * 5)); settle(dt)
			else:
				if think <= 0: think = randf_range(9, 22); stroll(3.5 if kept else 16.0)
				eating = walk(goal, 1.2, dt)
			look_at_you(p, d, 12.0, dt, 2.2)
	if talk <= 0: talk = randf_range(30, 70); cry(randf_range(0.9, 1.05), -2)
	gait(dt)
	if mood != "calm" or d >= 12.0: head.rotation.x = lerpf(head.rotation.x, 0.5 if mood == "angry" and d < 6 else (-1.05 if eating and fmod(t, 14.0) < 8 and mood == "calm" else 0.0), 1.0 - exp(-dt * 3)); head.rotation.y = lerpf(head.rotation.y, 0, 1.0 - exp(-dt * 3))
	if d < 40 and randf() < dt * 0.5: main.magic.burst(position + Vector3(randf_range(-0.6, 0.6), 3.2, randf_range(-1.6, -0.8)), Color(0.55, 0.75, 0.3), 1, 0.3, "spark", 0.1)
func gait(_dt: float) -> void:
	var sw := legs(3.4 + pace * 1.15, 0.3 + minf(pace * 0.05, 0.35), true)
	if aloft:
		for i in 4: limbs[i].rotation.x = 0.7 if i < 2 else -0.7
	body.position.y = absf(sw) * 0.13; body.rotation.x = sw * 0.05
func saddle() -> Vector3: return position + basis * Vector3(0, 1.15 + body.position.y, 0.02)
func ridden(dt: float, go: Vector2, run: bool, space: bool) -> void: # in step with the player's own physics
	var p: Player = main.player
	var speed := (10.5 if run else 6.2) * (1.2 if main.feel("swift") else 1.0) * (1.18 if fresh > 0 else 1.0) * (0.55 if main.land.y(position.x, position.z) < -0.25 and not aloft else 1.0)
	var want := (Basis(Vector3.UP, p.yaw) * Vector3(go.x, 0, go.y)) * speed
	vel.x = lerpf(vel.x, want.x, 1.0 - exp(-dt * (5.0 if not aloft else 1.2))); vel.z = lerpf(vel.z, want.z, 1.0 - exp(-dt * (5.0 if not aloft else 1.2)))
	var flat := Vector3(vel.x, 0, vel.z) + push * Vector3(1, 0, 1)
	push = push.lerp(Vector3.ZERO, 1.0 - exp(-dt * 3))
	if flat.length() > 0.15:
		turn_to(flat, dt, 4.5)
		var way := ZERO3
		for a in [0.0, 0.7, -0.7, 1.25, -1.25]: # round a trunk rather than into it
			if passable(flat.normalized().rotated(Vector3.UP, a)): way = flat.normalized().rotated(Vector3.UP, a) * flat.length() * cos(a); break
		if way == ZERO3: vel.x = 0; vel.z = 0
		position += way * dt; pace = lerpf(pace, way.length(), 1.0 - exp(-dt * 6))
	else:
		pace = lerpf(pace, 0.0, 1.0 - exp(-dt * 8))
		if absf(wrapf(p.yaw - rotation.y, -PI, PI)) > 0.45: turn_to(Basis(Vector3.UP, p.yaw) * Vector3.FORWARD, dt, 2.5) # looks where you look
	var g := ground(position)
	if space and not aloft and p.climb.is_empty(): rise = 7.6; aloft = true; cry(1.15, -6)
	if aloft:
		rise -= 17.0 * dt; position.y += rise * dt
		if position.y <= g: position.y = g; aloft = false; rise = 0; Kit.sfx("step", 0, 0.6)
	elif position.y > g + 0.9: aloft = true; rise = 0
	else: position.y = lerpf(position.y, g, 1.0 - exp(-dt * 16))
const ZERO3 := Vector3.ZERO
func ground(q: Vector3) -> float: # earth, ice, or anything built
	var g: float = main.land.y(q.x, q.z)
	if main.land.frozen(q.x, q.z): g = maxf(g, 0.1)
	var h: Dictionary = main.ray(q + Vector3(0, 1.1, 0), q - Vector3(0, 1.2, 0), 4)
	return maxf(g, h.position.y) if h and h.normal.y > 0.6 and main.sites.deck_of(h.collider) == Sites.NONE else g # it will not board a boat
func passable(way: Vector3) -> bool:
	var side := Vector3(-way.z, 0, way.x) * 0.42
	var from := position + Vector3(0, 1.0, 0)
	for o in [Vector3.ZERO, side, -side]:
		if main.ray(from + o, from + o + way * 1.55, 2 | 4) and not main.land.frozen(from.x, from.z): return false
		if main.ray(from + o + Vector3(0, 1.3, 0), from + o + Vector3(0, 1.3, 0) + way * 1.7, 2 | 4): return false # your head has to fit too
	var q := position + way * 1.1
	var g := ground(q)
	return g > -1.0 and (g - position.y < 1.3) and not main.sites.inside(q, 0.3) and (main.build.room_at(q) < 0 or main.build.room_at(position) >= 0)

func lion(dt: float, p: Player, d: float) -> void: # it has already seen you
	var low := 0.0
	var seen := sees(p, d, 30.0) and not p.wet
	seen_t = 3.0 if seen else seen_t - dt
	var facing := (mid() - p.cam.global_position).normalized().dot(-p.cam.global_basis.z)
	match phase:
		"roam":
			if think <= 0: think = randf_range(6, 14); stroll(22.0)
			walk(goal, 1.6, dt)
			if seen: phase = "stalk"; think = 0; wind = randf_range(3.0, 6.0); Kit.sfx("growl", -6, 0.8, position, p.position)
		"stalk": # low, from the side, and it stops when you look
			low = 1.0
			if seen_t <= 0 or d > 40: phase = "roam"; think = 0; mood = "calm"
			elif facing > 0.93 and d < 20 and d > 7: pace = lerpf(pace, 0, 1.0 - exp(-dt * 8)); settle(dt); turn_to(p.position - position, dt)
			else:
				if think <= 0: think = 0.8; goal = p.position + ((position - p.position) * Vector3(1, 0, 1)).normalized().rotated(Vector3.UP, 0.5 if get_index() % 2 else -0.5) * maxf(d - 5.0, 1.0)
				walk(goal, 2.7, dt)
			if seen and wind <= 0 and d < 15 or d < 5.5 and seen: phase = "run"; think = 4.5; mood = "angry"; mood_t = 6; Kit.sfx("growl", 4, 1.0, position, p.position)
		"run":
			mood = "angry"; mood_t = 2.0; walk(p.position, 8.4, dt); low = -0.4
			if d < 2.3 and bite <= 0: bite = 1.5; strike(17, 9, 3.5); Kit.sfx("growl", 2, 1.3); phase = "leave"; think = 0; rest = 4.5
			elif think <= 0 or seen_t <= 0 or p.wet: phase = "leave"; think = 0; rest = 4.0
		"leave":
			mood = "calm"; run_away(p, 6.5, dt)
			if rest <= 0: phase = "stalk"; wind = randf_range(3.0, 7.0); think = 0
	var sw := legs(4 + pace * 1.5, 0.35 + minf(pace * 0.05, 0.4), true)
	if pace > 6: # a real gallop: fronts together, backs together
		for i in 4: limbs[i].rotation.x = sin(t * 15 + (0.0 if i < 2 else 2.4)) * 0.85
		body.rotation.x = sin(t * 15) * 0.09
	else: body.rotation.x = 0
	body.position.y = lerpf(body.position.y, -0.17 * maxf(low, 0) + absf(sw) * 0.03, 1.0 - exp(-dt * 6))
	look_at_you(p, d, 30.0 if phase != "roam" else 0.0, dt, 1.1, 0.8)
	limbs[4].rotation = Vector3(sin(t * 1.7) * 0.15 + (0.5 if phase == "run" else 0.0), sin(t * 2.3) * 0.4, 0)
	if talk <= 0: talk = randf_range(20, 45); cry(0.75, -5)

func troll(dt: float, p: Player, d: float) -> void: # slow in every way
	var puzzled := false
	if mood == "angry":
		if d > 17 or p.wet: mood = "calm"; seen_t = 0; Kit.sfx("grunt", 0, 0.9, position, p.position)
		elif wind > 0: pace = 0; settle(dt) # arms going up: this is your chance
		elif phase == "slam":
			phase = "roam"; bite = 1.4; Kit.sfx("fall", 2, 1.3, position, p.position); main.magic.burst(position - basis.z * 1.8, Color(0.6, 0.5, 0.4), 16, 4)
			var to := (p.position - position) * Vector3(1, 0, 1)
			if to.length() < 3.5 and to.normalized().dot(-basis.z) > 0.2 and absf(p.position.y - position.y) < 2.2: strike(26, 11, 6)
		elif d < 2.9 and bite <= 0: phase = "slam"; wind = 0.95; Kit.sfx("grunt", 4, 0.8, position, p.position)
		else: walk(p.position, 3.3, dt)
	else:
		phase = "roam"; seen_t = seen_t + dt * 1.4 if d < 4.2 and dread <= 0 and not main.safe and not main.feel("shade") else maxf(seen_t - dt, 0)
		if seen_t > 1.6: mood = "angry"; mood_t = 9; seen_t = 0; Kit.sfx("grunt", 5, 0.7, position, p.position)
		puzzled = d < 22 and not main.feel("shade") and dread <= 0
		if puzzled: pace = lerpf(pace, 0, 1.0 - exp(-dt * 4)); settle(dt); turn_to(p.position - position, dt, 1.2)
		else:
			if think <= 0: think = randf_range(8, 18); stroll(11.0)
			walk(goal, 1.1, dt)
	if talk <= 0: talk = randf_range(9, 24); cry(randf_range(0.75, 1.0), 0)
	look_at_you(p, d, 22.0, dt, 2.2, 0.7)
	head.rotation.z = lerpf(head.rotation.z, sin(t * 0.8) * 0.38 if puzzled else 0.0, 1.0 - exp(-dt * 2)) # tips its head from side to side
	var sw := legs(2.2 + pace, 0.5, false, 2)
	var up := clampf(1.0 - wind / 0.6, 0, 1) * 2.7 if phase == "slam" else 0.0
	limbs[0].rotation.x = lerpf(limbs[0].rotation.x, up - sw * 0.7 + (1.9 if puzzled and sin(t * 0.5) > 0.4 else 0.0), 1.0 - exp(-dt * (9 if up > 0 else 4))); limbs[0].rotation.z = -0.1; limbs[0].rotation.y = -0.5 if puzzled and sin(t * 0.5) > 0.4 else 0.0 # and scratches it
	limbs[1].rotation.x = lerpf(limbs[1].rotation.x, up + sw * 0.7, 1.0 - exp(-dt * (9 if up > 0 else 4))); limbs[1].rotation.z = 0.1
	body.rotation.z = sw * 0.1; body.position.y = absf(sw) * 0.07 + sin(t * 1.1) * 0.015

func porcubean(dt: float, p: Player, d: float) -> void: # harmless. Rattles anyway
	var still := false
	if mood == "flee": run_away(p, 3.4, dt)
	elif d < 2.8 and p.velocity.length() > 1.0 or hide_ > 0:
		if hide_ <= 0: Kit.sfx("rattle", -3, 1.0, position, p.position)
		hide_ = maxf(hide_, 0.8) if d < 2.8 else hide_
		still = true; pace = 0; settle(dt); turn_to(position - p.position, dt, 4) # shows you its back
	else:
		if think <= 0: think = randf_range(4, 10); stroll(9.0)
		still = walk(goal, 0.9, dt)
	var sw := legs(9 + pace * 3, 0.55, true)
	var puff := hide_ > 0
	body.scale = Vector3.ONE * (1.12 + sin(t * 50) * 0.02 if puff else 1.0); head.position = head.position.lerp(Vector3(0, 0.22, -0.2) if puff else Vector3(0, 0.27, -0.3), 1.0 - exp(-dt * 9))
	head.rotation.x = lerpf(head.rotation.x, -0.5 + sin(t * 8) * 0.14 if still and not puff else 0.0, 1.0 - exp(-dt * 5)); body.rotation.z = sw * 0.12
	if talk <= 0: talk = randf_range(10, 25); cry(1.3, -8)

func yeti(dt: float, p: Player, d: float) -> void: # does not want visitors
	var seen := sees(p, d, 34.0 if mood != "angry" else 48.0)
	if seen and not p.wet: seen_t = 6.0
	else: seen_t -= dt
	if seen_t > 0 and mood != "angry": mood = "angry"; Kit.sfx("roar", 5, 0.85, position, p.position); rest = 1.1
	if mood == "angry":
		mood_t = maxf(mood_t, 0.5) if seen_t > 0 else mood_t
		if seen_t <= 0 and mood_t < 8: mood = "calm"; think = 0
		if rest > 0: pace = 0; settle(dt); turn_to(p.position - position, dt) # beats its chest first
		elif phase == "slam":
			pace = 0; settle(dt)
			if wind <= 0:
				phase = "roam"; bite = 1.2; Kit.sfx("whack", 3, 0.5, position, p.position)
				if d < 3.2: strike(20, 13, 5)
		elif d < 2.5 and bite <= 0: phase = "slam"; wind = 0.4
		else: walk(p.position, 6.3, dt)
	else:
		if think <= 0: think = randf_range(7, 16); stroll(18.0)
		walk(goal, 1.8, dt)
	var sw := legs(3.4 + pace * 1.1, 0.7, false, 2)
	var up := 2.6 if phase == "slam" and wind > 0 else (2.2 + sin(t * 22) * 0.4 if rest > 0 and mood == "angry" else 0.0)
	for i in 2:
		var s := -1.0 if i == 0 else 1.0
		limbs[i].rotation.x = lerpf(limbs[i].rotation.x, up + (-sw if i == 0 else sw), 1.0 - exp(-dt * 12)); limbs[i].rotation.z = s * (0.12 if up == 0 else -0.25)
	body.rotation.x = -0.14 - pace * 0.03; body.position.y = absf(sw) * 0.09
	look_at_you(p, d, 34.0, dt, 2.4, 0.8)
	if talk <= 0: talk = randf_range(25, 60); cry(0.7, -4)
	if pace > 0.8 and d < 45: main.herd.footprint(self, dt * pace)

func wiztrap(dt: float, p: Player, d: float) -> void: # a plant, and it can wait
	position.y = main.land.y(position.x, position.z)
	if position.y < 0.0 or main.build.room_at(position) >= 0: alive = false; visible = false; return # drowned, or somebody built a house on it
	var eating: bool = main.grab.get("by") == self
	var here: bool = d < 3.7 and stun <= 0 and not main.safe and main.mode == "play" and main.mount == null and p.position.y - position.y < 2.8 and p.position.y - position.y > -1.5
	var open_ := 0.72 + sin(t * 0.8) * 0.06
	var bend := 0.0
	if stun > 0: open_ = 0.25; bend = -0.5
	elif eating: open_ = 0.05 + absf(sin(t * 7)) * 0.1; bend = 0.25; turn_to(-basis.z, dt)
	else:
		if d < 8: turn_to(p.position - position, dt, 1.6)
		if here and wind <= 0 and phase == "roam" and bite <= 0: phase = "snap"; wind = 0.5; Kit.sfx("hiss", 3, 1.0, position, p.position) # it shivers just before
		elif phase == "snap":
			open_ = 1.05; bend = -0.15 + sin(t * 60) * 0.03
			if wind <= 0:
				phase = "roam"; bite = 2.4; Kit.sfx("snap", 5, 1.0, position, p.position); limbs[1].rotation.x = 0; limbs[2].rotation.x = 0
				if d < 3.7 and here: main.seize(self)
	limbs[0].rotation = limbs[0].rotation.lerp(Vector3(bend, 0, sin(t * 0.6) * 0.06), 1.0 - exp(-dt * 7))
	limbs[1].rotation.x = lerpf(limbs[1].rotation.x, -open_ * 0.45, 1.0 - exp(-dt * (22 if eating else 5))); limbs[2].rotation.x = lerpf(limbs[2].rotation.x, open_ * 0.9, 1.0 - exp(-dt * (22 if eating else 5)))
	head.rotation.x = lerpf(head.rotation.x, 0.0 if eating else 0.12, 1.0 - exp(-dt * 5))

# ---------- your gnome, and everyone else's ----------
func gnome(dt: float, p: Player, d: float) -> void:
	if tame: chores(dt, p, d)
	elif mood == "flee":
		run_away(p, 5.0, dt)
	elif loot != "": # it has something of yours, and thinks this is very funny
		run_away(p, 4.8, dt)
		if fmod(t, 1.3) < dt: cry(1.2, -2)
		if rest <= 0 or d > 16: main.drop(loot, position + Vector3(0, 0.6, 0)); loot = ""; carry_look(); prank = randf_range(100, 200)
	elif main.hand != "" and Kit.ITEMS[main.hand][1] == "eat" and d < 9 and d > 1.7 and main.mode == "play": near_to(p.position, 1.6, 2.0, dt); prank = maxf(prank, 5)
	elif prank <= 0 and d < 12 and main.mode == "play" and main.fighting <= 0 and not main.safe and main.mount == null and pick_pocket() != "":
		walk(p.position, 3.6, dt)
		if d < 1.4: loot = pick_pocket(); main.give(loot, -1, false); rest = 7.0; think = 0; main.say("The gnome took a %s, and is very pleased about it" % {"berry": "berry", "stone": "stone", "wood": "stick", "mushroom": "mushroom"}[loot]); cry(1.0, 3); carry_look()
		elif prank < -9: prank = randf_range(20, 50)
	elif d < 3.0 and p.velocity.length() < 3.0: pace = lerpf(pace, 0, 1.0 - exp(-dt * 7)); settle(dt); turn_to(p.position - position, dt)
	else:
		if think <= 0: think = randf_range(4, 11); stroll(9.0)
		walk(goal, 1.4, dt)
	var sw := legs(11 + pace * 2, 0.8, false, 2)
	var busy := tame and done > 0
	for i in 2: # round hands, held up by nothing
		var s := -1.0 if i == 0 else 1.0
		var at := Vector3(s * 0.32, 0.34 + sin(t * 2.4 + i * 2) * 0.03, -0.04 + (-sw if i == 0 else sw) * 0.2)
		if loot != "" or load_() > 0: at = Vector3(s * 0.17, 0.98, -0.02) # carried over its head
		elif busy: at = Vector3(s * 0.15, 0.42 + sin(t * 13 + i * PI) * 0.12, -0.3)
		elif chew > 0: at = Vector3(s * 0.1, 0.5, -0.25)
		limbs[i].position = limbs[i].position.lerp(at, 1.0 - exp(-dt * 12))
	look_at_you(p, d, 7.0 if not busy else 0.0, dt, 0.6, 0.9); head.rotation.z = sin(t * 1.9) * 0.08 + sin(chew * 14) * 0.2 * float(chew > 0)
	if body.position.y < 0.02 or pace > 0.3: body.position.y = absf(sw) * 0.09
	body.rotation.z = sw * 0.13
	if talk <= 0: talk = randf_range(12, 30); cry(randf_range(0.95, 1.15), -5)
	if door and door_t <= 0:
		if main.build.pieces.has(door) and door.open: main.build.toggle(door) # brought up properly
		door = {}
func pick_pocket() -> String:
	for k in ["berry", "stone", "wood", "mushroom"]:
		if main.count(k) > 3: return k
	return ""
func carry_look() -> void: # what it is holding, for you to see
	if shown: shown.queue_free(); shown = null
	var k: String = loot if loot != "" else (sack.keys()[0] if load_() > 0 else "")
	if k == "": return
	shown = Kit.sprite("i_" + k, 0.34); shown.position = Vector3(0, 1.2, 0) if kind != "goblin" else Vector3(0.0, 0.98, 0.3); body.add_child(shown)
# ---------- goblins. JC's: they steal ----------
var much := 1
var frozen_ := 0.0
func goblin(dt: float, p: Player, d: float) -> void:
	var low := 0.0
	var eyed: bool = d < 16 and -p.cam.global_basis.z.dot((mid() - p.cam.global_position).normalized()) > 0.86 and main.ray(p.cam.global_position, mid(), 1 | 4).is_empty()
	if loot != "": # got it
		run_away(p, 5.7, dt)
		if fmod(t, 1.7) < dt: cry(1.0, 0)
		if rest <= 0 or d > 36: # over the hills with it. Any goblin will have it from now on
			main.stolen[loot] = main.stolen.get(loot, 0) + much
			if d < 60: main.say("It got away with your %s. Goblins share, so catch any one of them" % Kit.ITEMS[loot][0].to_lower(), 5.0)
			loot = ""; carry_look(); prank = randf_range(70, 150)
	elif mood == "flee": run_away(p, 5.9, dt)
	elif scared(): # it will not come near that
		run_away(p, 4.0, dt); prank = 8.0
	elif prank <= 0 and spot_ == {}: # what would be fun to take?
		prank = 0.7; spot_ = {}
		var near := 11.0
		for q in main.drops:
			var far: float = q.n.position.distance_to(position)
			if far < near and q.t > 2.0 and q.n.position.distance_to(p.position) > 5.2 and not q.has("on") and not bad(q.n.position): near = far; spot_ = {"drop": q}
		if not spot_ and d > 7.0:
			for q in main.build.things:
				if q.kind == "trunk" and q.box and not q.has("on") and q.p.distance_to(position) < 14 and q.p.distance_to(p.position) > 6.0 and main.build.room_at(q.p) < 0 and not main.sites.inside(q.p): spot_ = {"trunk": q}
		if not spot_ and d < 17 and main.mode == "play" and main.fighting <= 0 and not main.safe and not main.feel("shade") and main.mount == null and not p.wet and pick_shiny() != "": spot_ = {"you": true}; frozen_ = 0.0
		if not spot_: idle(dt)
		else: rest = 14.0
	elif spot_:
		var over: bool = rest <= 0
		if spot_.has("drop"):
			var q: Dictionary = spot_["drop"]
			if over or not main.drops.has(q) or q.n.position.distance_to(p.position) < 4.0: spot_ = {}; prank = 6.0
			elif near_to(q.n.position, 0.9, 3.4, dt): loot = q.k; much = 1; q.n.queue_free(); main.drops.erase(q); got(d)
		elif spot_.has("trunk"):
			var q: Dictionary = spot_["trunk"]
			if over or not main.build.things.has(q) or not q.box or d < 4.0: spot_ = {}; prank = 10.0
			elif near_to(q.p, 1.25, 3.4, dt):
				loot = q.box.keys().pick_random(); much = mini(q.box[loot], 4); q.box[loot] -= much
				if q.box[loot] <= 0: q.box.erase(loot)
				Kit.sfx("door", 0, 1.3, position, p.position)
				if q.get("lid"): var tw := create_tween(); tw.tween_property(q.lid, "rotation:x", -1.2, 0.2); tw.tween_interval(0.5); tw.tween_property(q.lid, "rotation:x", 0.0, 0.2)
				got(d)
		else: # you. It only moves while you are not looking
			if over or d > 22 or main.safe or main.mode != "play" or main.mount or main.feel("shade") or pick_shiny() == "": spot_ = {}; prank = randf_range(14, 30)
			elif eyed and d > 2.2 and frozen_ < 3.2: frozen_ += dt; rest += dt * 0.6; pace = lerpf(pace, 0.0, 1.0 - exp(-dt * 12)); settle(dt); low = 0.3
			else:
				if not eyed: frozen_ = 0.0
				near_to(p.position, 1.0, 5.2 if frozen_ > 3 else 3.7, dt); low = 0.12
				if d < 1.35 and absf(p.position.y - position.y) < 1.4:
					loot = pick_shiny(); much = clampi(main.count(loot) / 3, 1, 5); main.give(loot, -much, false); p.sway += Vector2(0.25, 0.1)
					got(d); main.say("A goblin took %d %s!  Hit it and it drops everything" % [much, Kit.ITEMS[loot][0].to_lower()], 4.5)
	else: idle(dt)
	var sw := legs(12 + pace * 1.6, 0.9, false, 2)
	for i in 2: # long arms, never quite still
		var s := -1.0 if i == 0 else 1.0
		var want := Vector3(sw * (0.8 if i == 0 else -0.8) + 0.15 + sin(t * 2.0 + i) * 0.08, 0, s * 0.12)
		if loot != "": want = Vector3(-2.5 + sin(t * 9 + i) * 0.1, 0, -s * 0.35) # holding the sack on its back
		elif low > 0.1: want = Vector3(1.15 + sin(t * 11 + i * 2) * 0.18, 0, -s * 0.2) # fingers going
		limbs[i].rotation = limbs[i].rotation.lerp(want, 1.0 - exp(-dt * 10))
	body.position.y = absf(sw) * 0.05 - low * 0.35; body.rotation.x = lerpf(body.rotation.x, -low * 0.9 - (0.12 if pace > 3 else 0.0), 1.0 - exp(-dt * 8)); body.rotation.z = sw * 0.07
	look_at_you(p, d, 15.0 if loot == "" else 0.0, dt, 0.75, 1.0); head.rotation.z = sin(t * 1.3) * 0.12
	if talk <= 0: talk = randf_range(14, 34); cry(randf_range(0.85, 1.1), -6)
func idle(dt: float) -> void:
	if think <= 0: think = randf_range(3, 9); stroll(12.0)
	walk(goal, 1.7, dt)
func got(_d: float) -> void: spot_ = {}; rest = 15.0; think = 0.0; prank = 60.0; carry_look(); cry(1.15, 3); main.save_t = minf(main.save_t, 8); main.magic.deed("twice", 2)
func pick_shiny() -> String: # never what you are holding or keep on your bar, and never your last one
	var l: Array = main.bag.keys().filter(func(k): return main.count(k) > 2 and k != main.hand and not ("i:" + k) in main.slots and Kit.ITEMS[k][1] != "part")
	return l.pick_random() if l else ""
func empty_sack() -> void: # its own loot, and what every other goblin got away with
	spot_ = {}; prank = 150.0
	if loot != "": main.stolen[loot] = main.stolen.get(loot, 0) + much; loot = ""; carry_look()
	if main.stolen.is_empty(): return
	for k in main.stolen: # at most a few to pick up. The rest goes straight to you
		var n: int = main.stolen[k]
		for i in mini(n, 4): main.drop(k, position + Vector3(randf_range(-0.4, 0.4), 0.7, randf_range(-0.4, 0.4)))
		if n > 4: main.give(k, n - 4)
	main.stolen = {}; Kit.sfx("spew", 0, 1.3, position, main.player.position); main.say("Everything it stole falls out")
func stores() -> Array: # your trunks and jars nearby, nearest first
	var out: Array = main.build.things.filter(func(q): return q.has("box") and q.p.distance_to(home) < 45.0 and sack.keys().any(func(k): return Wild.fits(q, k)))
	out.sort_custom(func(a, b): return a.p.distance_to(position) < b.p.distance_to(position))
	return out
static func fits(q: Dictionary, k: String) -> bool: return q.kind != "jarshelf" or Kit.ITEMS[k][1] in ["", "eat"] and k != "jar" and (q.box.has(k) or q.box.size() < 8)
func put_away(q: Dictionary) -> void:
	for k in sack.keys():
		if fits(q, k): q.box[k] = q.box.get(k, 0) + sack[k]; sack.erase(k)
	if q.kind == "jarshelf": main.build.fill_jars(q)
	carry_look()
func within(p: Vector3) -> int: # between the walls themselves. room_at counts the doorstep too
	for i in main.build.rooms.size():
		var f := PackedVector2Array()
		for q in main.build.rooms[i].top: f.append(Vector2(q.x, q.z))
		if absf(p.y - main.build.rooms[i].top[0].y) < 5.0 and Geometry2D.is_point_in_polygon(Vector2(p.x, p.z), f): return i
	return -1
func doorway(to: Vector3, from: Vector3) -> Array: # [ok, the points to walk through], when one of them is in a room
	var r: int = within(to)
	var s: int = within(from)
	if r == s: return [true, []]
	var best := []
	var near := 1e9
	for q in main.build.pieces:
		if q.kind != "door": continue
		var m: Vector3 = (q.a[0] + q.a[1] + q.b[0] + q.b[1]) / 4.0
		var w: Vector3 = ((q.a[1] - q.a[0]) * Vector3(1, 0, 1)).normalized()
		var n := Vector3(-w.z, 0, w.x)
		var A := m + n * 1.0
		var B := m - n * 1.0
		if within(B) == s and within(A) == r: pass
		elif within(A) == s and within(B) == r: var x := A; A = B; B = x
		else: continue
		var far := from.distance_to(B)
		if far < near: near = far; best = [B, A]
	return [not best.is_empty(), best]
func head_for(to: Vector3) -> bool:
	var w := doorway(to, position)
	route.clear()
	if not w[0]: return false
	for q in w[1]: route.append(q)
	route.append(to); stuck = 0
	return true
func follow_route(reach: float, dt: float) -> bool: # through doors, opening them
	if route.is_empty(): return true
	for q in main.build.pieces:
		if q.kind == "door" and not q.open and route.size() > 1:
			var m: Vector3 = (q.a[0] + q.a[1]) / 2.0
			if m.distance_to(position) < 1.7: main.build.toggle(q); door = q; door_t = 4.0
	if route.size() < 3 and route.size() > 1: blocked = 0.3; detour = 0 # straight through the doorway
	if near_to(route[0], 0.55 if route.size() > 1 else reach, 2.4, dt): route.pop_front(); stuck = 0
	return route.is_empty()
func chores(dt: float, p: Player, d: float) -> void:
	if chore == "stay": pace = lerpf(pace, 0, 1.0 - exp(-dt * 7)); settle(dt); return
	if chore == "follow": trail(dt, p, d); return
	if load_() >= HOLDS: # full: home with it, or to you
		done = 0
		if store.is_empty() and rest <= 0:
			rest = 3.0
			for q in stores():
				if head_for(q.p): store = q; phase = "carry"; break
		if store:
			if not main.build.things.has(store): store = {}; route.clear(); return
			if stuck > 16: store = {}; route.clear(); rest = 20.0; return # no way in
			if follow_route(1.25, dt): put_away(store); store = {}; Kit.sfx("door", -8, 1.5, position, p.position); cry(1.3, -3); hop(); leave_room()
			return
		if d > 3.0 and d < 30.0 and main.build.room_at(p.position) < 0: near_to(p.position, 2.4, 2.4, dt) # nowhere to put it. It brings it to you
		else: pace = lerpf(pace, 0, 1.0 - exp(-dt * 7)); settle(dt); turn_to(p.position - position, dt)
		if load_() >= HOLDS and d < 4 and talk < 8: talk = 20; main.say("%s can hold no more" % title())
		return
	if not route.is_empty():
		follow_route(0.6, dt)
		if stuck > 12: route.clear()
	elif spot_.is_empty() or spot_.gone >= 0 or spot_.get("picked", -1.0) >= 0:
		done = 0; pace = lerpf(pace, 0, 1.0 - exp(-dt * 7)); settle(dt)
		if rest <= 0:
			rest = 1.5; spot_ = find_work(); able = not spot_.is_empty()
			if not able and talk < 6 and d < 25: talk = 25; main.say("%s finds nothing like that here" % title())
	else:
		var wide: float = maxf(Nature.tree(spot_.k)[3] if Nature.tree(spot_.k) else 0.3, 1.0 if spot_.k in Flora.STONY else 0.0) * spot_.s
		if near_to(spot_.p, wide + 0.55, 1.9, dt):
			done += dt
			if fmod(done, 0.9) < dt: Kit.sfx("whack" if chore != "berry" else "pick", -14, 1.6, position, p.position)
			if done > 5.0:
				done = 0; var k := chore
				sack[k] = sack.get(k, 0) + 1; carry_look()
				if load_() % 3 == 0: spot_ = {}; rest = 0.4 # a little from each. Nothing is used up
		elif stuck > 9: spot_ = {}; stuck = 0; rest = 1.0
func leave_room() -> void:
	if within(position) >= 0 and not head_for(home): route.clear()
func find_work() -> Dictionary:
	var l: Array = main.nature.near(home, 26.0).filter(func(x): return x.gone < 0 and x.k in WORK[chore] and x.get("picked", -1.0) < 0 and not x.get("busy", false) and main.land.y(x.p.x, x.p.z) > 0.6 and main.build.room_at(x.p) < 0 and not main.sites.inside(x.p))
	l.sort_custom(func(a, b): return a.p.distance_to(position) < b.p.distance_to(position))
	return l[randi() % mini(l.size(), 3)] if l else {}
func pay() -> void: # everything it did while you were gone
	var n := int(owed / 9.0)
	owed = 0
	if n < 1: return
	var room := HOLDS - load_()
	sack[chore] = sack.get(chore, 0) + mini(n, room)
	for q in stores():
		if doorway(q.p, home)[0]: sack[chore] = n; put_away(q); break
	carry_look()
func trail(dt: float, p: Player, d: float) -> void: # comes with you
	var mine: Array = main.herd.all.filter(func(b): return b is Wild and b.tame and b.chore == "follow")
	var n := mine.find(self)
	var at := p.position + p.basis * Vector3([-1.1, 1.1, 0.0, -2.0, 2.0, -0.8, 0.8][n % 7], 0, 1.9 + 0.9 * (n / 3))
	if d > 32 or absf(p.position.y - position.y) > 12: # left behind: it finds its own way
		if not bad(at) and main.sites.riding == Sites.NONE and p.is_on_floor(): position = Vector3(at.x, main.land.y(at.x, at.z), at.z); main.magic.burst(mid(), Color(0.6, 0.8, 0.5), 8, 2)
		return
	if d > 3.4: walk(at if not bad(at) else p.position, clampf(d * 1.3, 2.4, 8.5), dt)
	else: pace = lerpf(pace, 0, 1.0 - exp(-dt * 7)); settle(dt); turn_to(p.position - position, dt, 3)

func shroomie(dt: float, p: Player, d: float) -> void:
	var foe: Node3D = null
	if tame:
		if bite <= 0: foe = menace(p)
		if foe: bite = 1.3; wind = 0.3; main.herd.goo(self, foe.mid(), true); turn_to(foe.mid() - position, 1.0)
		if stay: pace = lerpf(pace, 0, 1.0 - exp(-dt * 7)); settle(dt)
		else: trail(dt, p, d)
	elif mood == "angry":
		if d > 20 or main.safe: mood = "calm"
		turn_to(p.position - position, dt)
		if d < 5: run_away(p, 2.6, dt)
		else: pace = 0; settle(dt)
		if bite <= 0 and d < 14: bite = 2.0; wind = 0.3; main.herd.goo(self, p.cam.global_position - Vector3(0, 0.4, 0), false)
	elif main.hand != "" and Kit.ITEMS[main.hand][1] == "eat" and d < 9 and d > 1.7: near_to(p.position, 1.6, 1.8, dt)
	elif d < 5.0 and p.velocity.length() < 3.0: pace = lerpf(pace, 0, 1.0 - exp(-dt * 7)); settle(dt); turn_to(p.position - position, dt)
	else:
		if think <= 0: think = randf_range(4, 10); stroll(8.0)
		walk(goal, 1.2, dt)
	var h := absf(sin(t * 7.5)) * clampf(pace / 1.2, 0, 1) # it bounces everywhere
	body.position.y = maxf(h * 0.2, body.position.y - dt * 1.5) if pace > 0.2 else maxf(body.position.y - dt * 1.2, 0)
	var sq := 1.0 + sin(t * 3.0) * 0.02 - h * 0.08 + (0.22 if wind > 0 else 0.0)
	head.scale = Vector3(1.0 / sq, sq, 1.0 / sq); head.rotation = Vector3(-0.25 if wind > 0 else 0.0, 0, sin(t * 2.2) * 0.07 + sin(chew * 14) * 0.15 * float(chew > 0))
	for i in 2: limbs[i].rotation.x = sin(t * 7.5 + i * PI) * clampf(pace, 0, 1) * 0.6; limbs[2 + i].rotation.z = (1.0 if i else -1.0) * h * 1.2
	if talk <= 0: talk = randf_range(10, 28); cry(randf_range(0.95, 1.2), -6)
func menace(p: Player) -> Node3D: # what is after you?
	var dm: Demon = main.demon
	if dm.alive and dm.dying <= 0 and dm.position.distance_to(position) < 16 and not main.safe: return dm
	var best: Node3D = null
	var near := 15.0
	for b in main.herd.all:
		if not b.alive or b.tame or b == main.mount or not (b.mood == "angry" or main.grab.get("by") == b): continue
		var far: float = b.position.distance_to(position)
		if far < near and b.position.distance_to(p.position) < 18 and main.ray(mid() + Vector3(0, 0.3, 0), b.mid(), 1 | 4).is_empty(): near = far; best = b
	return best

# ---------- in the water ----------
func floor_of(q: Vector3) -> float: return main.land.y(q.x, q.z)
func swim(to: Vector3, speed: float, dt: float, top := -0.45, turn := 5.0) -> void:
	if slow > 0: speed *= 0.45
	var low := floor_of(to) + depth
	to.y = clampf(to.y, minf(low, top), top) if low < top else top
	var way := to - position
	vel = vel.lerp(way.normalized() * speed * clampf(way.length() * 0.9, 0.05, 1), 1.0 - exp(-dt * 3.0))
	var next := position + (vel + push) * dt
	if bad(next) and not bad(position): vel = -vel * 0.4; think = 0; next = position # never up the beach
	var g := floor_of(next)
	next.y = clampf(next.y, minf(g + depth * 0.7, top), top)
	position = next; pace = vel.length()
	if pace > 0.15: turn_to(vel, dt, turn); body.rotation.x = lerpf(body.rotation.x, clampf(atan2(vel.y, Vector2(vel.x, vel.z).length()), -0.6, 0.6), 1.0 - exp(-dt * 4))
func wag(rate: float, big: float) -> void: limbs[0].rotation.y = sin(t * (rate + pace * 3.0)) * big; body.rotation.y = -sin(t * (rate + pace * 3.0) - 0.6) * big * 0.16
func deep(r: float) -> void: # somewhere new, still in the water
	for i in 10:
		var q := home + Vector3(randf_range(-r, r), 0, randf_range(-r, r))
		if not bad(q) and not bad(position.lerp(q, 0.5)): goal = Vector3(q.x, lerpf(floor_of(q) + depth, -1.0, randf()), q.z); return
	goal = home
func in_sea(p: Player) -> bool: return (p.wet or p.under) and main.sites.riding == Sites.NONE and main.mode != "dead"

func fish(dt: float, p: Player, d: float) -> void: # a school turns together, and scatters together
	var w: float = main.herd.now * (0.9 / ring) + home.x
	var mid_ := home + Vector3(cos(w) * ring, sin(w * 0.7) * 0.7, sin(w) * ring)
	var to := mid_ + Basis(Vector3.UP, -w) * off
	if d < 3.0 and in_sea(p) and fright <= 0: fright = 1.4
	if fright > 0: to = position + (position - p.position).normalized() * 4.0
	swim(to, 5.5 if fright > 0 else 2.0, dt, -0.4, 7.0); wag(7.0, 0.55)
	for i in 2: limbs[1 + i].rotation.z = sin(t * 9 + i) * 0.3
func sunfish(dt: float, p: Player, d: float) -> void: fish(dt, p, d)
func tropic(dt: float, p: Player, d: float) -> void: fish(dt, p, d)
func seahorse(dt: float, p: Player, d: float) -> void:
	if think <= 0: think = randf_range(4, 9); deep(4.0)
	if d < 2.4 and in_sea(p): goal = position + (position - p.position).normalized() * 3.0
	swim(goal, 0.6, dt); body.rotation.x = sin(t * 0.9) * 0.1; body.position.y = sin(t * 1.4) * 0.08; limbs[0].rotation.y = sin(t * 26) * 0.4
func blobfish(dt: float, p: Player, d: float) -> void: # does not see the point
	position.y = lerpf(position.y, floor_of(position) + 0.02, 1.0 - exp(-dt * 3))
	if mood == "flee" and think <= 0: think = 3.0; deep(4.0)
	if mood == "flee" and not bad(goal): position += ((goal - position) * Vector3(1, 0, 1)).limit_length(1.0) * dt * 0.5; turn_to(goal - position, dt, 1)
	elif d < 9: turn_to(p.position - position, dt, 0.7)
	var br := sin(t * 1.1)
	body.scale = Vector3(1.0 + br * 0.03, 1.0 - br * 0.05, 1.0 + br * 0.03); limbs[2].rotation.y = sin(t * 1.3) * 0.2
	for i in 2: limbs[i].rotation.z = sin(t * 1.1 + i) * 0.18
	if d < 14 and randf() < dt * 0.4: main.magic.burst(position + Vector3(0, 0.5, -0.3), Color(0.8, 0.95, 1), 1, 0.5, "drop", 0.12)

func angler(dt: float, p: Player, d: float) -> void: # under the ice, and it knows where you are standing
	var above: bool = main.land.frozen(p.position.x, p.position.z) and p.position.y > -0.5 and d < 24 and not main.safe
	depth = 0.7
	if in_sea(p) and d < 26 and not main.feel("shade") and rest <= 0:
		mood = "angry"; mood_t = 3; swim(p.position + Vector3(0, 0.6, 0), 4.6, dt, -1.0)
		if d < 1.9 and bite <= 0: bite = 1.8; strike(18, 5, 0); Kit.sfx("snap", 2, 1.2); rest = 2.6; think = 0; push = (position - p.position).normalized() * 5
	elif above and mood == "calm": swim(Vector3(p.position.x, -1.3, p.position.z) + Vector3(cos(t * 0.35), 0, sin(t * 0.35)) * 1.6, 2.4, dt, -1.25, 2.5) # goes round and round beneath you
	else:
		if think <= 0: think = randf_range(6, 14); deep(16.0)
		swim(goal, 1.3, dt, -1.25, 2.5)
	if glim == null: # its light, soft on the underside of the ice, seen from above
		glim = MeshInstance3D.new(); var pm := PlaneMesh.new(); pm.size = Vector2(5.2, 5.2); glim.mesh = pm; glim.top_level = true; add_child(glim)
		var gm := StandardMaterial3D.new(); gm.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED; gm.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA; gm.cull_mode = BaseMaterial3D.CULL_DISABLED; gm.albedo_texture = load("res://textures/glim.png"); gm.texture_filter = BaseMaterial3D.TEXTURE_FILTER_NEAREST; gm.render_priority = 6; gm.disable_fog = true; glim.material_override = gm
	var l := position + basis * Vector3(0, 0.75, -0.9)
	glim.visible = main.land.frozen(l.x, l.z); glim.global_position = Vector3(l.x, 0.15, l.z)
	var bright := clampf(1.25 + l.y * 0.22, 0.25, 1.0) * (0.92 + sin(t * 2.1) * 0.08)
	glim.scale = Vector3.ONE * (1.35 - bright * 0.45); glim.material_override.albedo_color = Color(1, 1, 1, bright)
	wag(3.0, 0.5); head.rotation.x = lerpf(head.rotation.x, -0.55 if mood == "angry" and d < 5 else -0.08 + sin(t * 1.5) * 0.06, 1.0 - exp(-dt * 8))
	limbs[3].position = Vector3(sin(t * 1.3) * 0.06, 0.72 + sin(t * 1.9) * 0.04, -0.88)
func snake(dt: float, p: Player, d: float) -> void: # along the top of the pond
	depth = 0.3
	var prey: bool = in_sea(p) and d < 15 and not main.feel("shade") and rest <= 0
	if wind > 0: # it lights up first
		vel = vel.lerp(Vector3.ZERO, 1.0 - exp(-dt * 6))
		if randf() < dt * 30: main.magic.burst(position + basis * Vector3(0, 0.1, randf_range(-0.8, 1.2)), Color(1, 0.95, 0.4), 1, 1.2, "spark", 0.16)
	elif phase == "shock":
		phase = "roam"; bite = 3.6; rest = 1.6; think = 0; Kit.sfx("shock", 4, 1.0, position, p.position); main.magic.burst(position, Color(1, 0.97, 0.5), 22, 5)
		if in_sea(p) and d < 4.6: main.damage(13); p.numb = 0.8 # water carries it
	elif prey:
		mood = "angry"; mood_t = 2; swim(p.position + Vector3(0, 1.0, 0), 3.4, dt, -0.12)
		if d < 3.1 and bite <= 0: phase = "shock"; wind = 0.75; cry(1.2)
	else:
		if think <= 0: think = randf_range(5, 12); deep(11.0)
		swim(Vector3(goal.x, -0.12, goal.z), 1.3, dt, -0.12, 3.0)
	body.rotation.x = 0
	for i in 11:
		var a := t * (4.0 + pace * 1.6) - i * 0.75
		var big := 0.05 + i * 0.016
		limbs[i].position.x = sin(a) * big; limbs[i].rotation.y = atan2(cos(a) * -0.75 * big, 0.2) * -1.0
	head.position.x = sin(t * (4.0 + pace * 1.6) + 0.8) * 0.045
	if talk <= 0: talk = randf_range(14, 30); cry(1.0, -8)
func shark(dt: float, p: Player, d: float) -> void: # round you, and round you, and then
	var top := -0.72
	depth = 1.0
	if in_sea(p) and d < 38 and not main.feel("shade") and not bad(p.position):
		if phase == "roam": phase = "circle"; wind = randf_range(4, 7)
		if phase == "circle":
			mood = "calm"; var a := t * 0.62
			swim(p.position + Vector3(cos(a) * 7.5, 0.2, sin(a) * 7.5), 5.4, dt, top, 4)
			if wind <= 0: phase = "charge"; think = 4.0; main.herd.jaws(self)
		elif phase == "charge":
			mood = "angry"; mood_t = 2; swim(p.position + Vector3(0, 0.7, 0), 8.0, dt, top, 6)
			if (position - basis.z * 1.0).distance_to(p.position + Vector3(0, 0.9, 0)) < 1.6 and bite <= 0: bite = 2.0; strike(20, 6, 0); Kit.sfx("snap", 3, 0.8); main.magic.burst(p.position + Vector3(0, 1, 0), Color(0.8, 0.2, 0.2), 8, 2); phase = "circle"; wind = randf_range(4, 8)
			elif think <= 0: phase = "circle"; wind = randf_range(2, 5)
	else:
		phase = "roam"
		if think <= 0: think = randf_range(8, 18); deep(30.0)
		swim(goal, 2.4, dt, top, 1.6)
	wag(2.2, 0.4); head.rotation.x = lerpf(head.rotation.x, -0.5 if phase == "charge" and d < 5 else 0.0, 1.0 - exp(-dt * 9))
func squid(dt: float, p: Player, d: float) -> void: # wraps you up and takes you down
	depth = 1.3
	var got: bool = main.grab.get("by") == self
	var curl := 0.1
	if got:
		curl = 0.62; var q := position + Vector3(sin(t) * 0.3, -0.55, cos(t) * 0.3) * dt
		if not bad(q): position = Vector3(q.x, maxf(q.y, floor_of(q) + 1.6), q.z)
		rotation.y += dt * 0.25; body.rotation.x = lerpf(body.rotation.x, 0.0, 1.0 - exp(-dt * 3))
	elif stun > 0: # let go of you: away, in a cloud of ink
		swim(position + (position - p.position).normalized() * 6.0, 6.0, dt, -1.4); curl = 0.0
	elif in_sea(p) and d < 26 and not main.feel("shade") and rest <= 0:
		mood = "angry"; mood_t = 2; swim(p.position + Vector3(0, 0.9, 0), 4.4, dt, -0.75); curl = -0.28 if d < 5 else 0.05
		turn_to(p.position - position, dt, 5)
		if (position - basis.z * 1.2).distance_to(p.position + Vector3(0, 0.9, 0)) < 1.7 and bite <= 0: bite = 2.0; main.seize(self)
	else:
		if think <= 0: think = randf_range(7, 15); deep(18.0)
		swim(goal, 1.2, dt, -1.4, 1.5)
	for i in 8:
		for k in 5: limbs[i * 5 + k].rotation.x = lerpf(limbs[i * 5 + k].rotation.x, curl * (1.0 if k else -0.7) + sin(t * 2.0 - k * 0.8 + i * 0.8) * (0.14 if not got else 0.07), 1.0 - exp(-dt * 6))
	var to := p.cam.global_position - head.global_position
	head.rotation = Vector3(clampf(atan2(to.y, Vector2(to.x, to.z).length()), -0.5, 0.5), clampf(wrapf(atan2(-to.x, -to.z) - rotation.y, -PI, PI), -0.7, 0.7), 0)
func hold_at() -> Vector3: # where it has you
	if kind == "lili": var q := position + basis * Vector3(0, -1.85, -0.36); return Vector3(q.x, maxf(q.y, main.land.y(q.x, q.z) + 0.05), q.z)
	if kind == "wiztrap": return head.global_position + head.global_basis * Vector3(0, 0.0, -0.62) - Vector3(0, 1.62, 0)
	return position + basis * Vector3(0, -1.05, -1.75)
func let_you_go(p: Player) -> void:
	stun = 6.0; rest = 14.0; phase = "roam"; mood_t = 0; mood = "calm"
	if kind == "wiztrap":
		var out := -basis.z
		for a in [0.0, 0.8, -0.8, 1.6, -1.6, 3.1]: # spat out where there is room
			var q := position + out.rotated(Vector3.UP, a) * 3.6
			if main.ray(position + Vector3(0, 1.2, 0), q + Vector3(0, 1.2, 0), 2 | 4).is_empty() and main.land.y(q.x, q.z) - position.y < 2.0: out = out.rotated(Vector3.UP, a); break
		var g := position + out * 2.2
		p.position = Vector3(g.x, maxf(main.land.y(g.x, g.z), position.y) + 0.35, g.z); p.velocity = out * 6.0 + Vector3(0, 3.5, 0)
	else: p.velocity = -basis.z * 5.0 + Vector3(0, 2, 0); main.magic.burst(position - basis.z, Color(0.1, 0.07, 0.14) if kind == "squid" else Color(0.45, 0.8, 0.3), 30, 2.5, "drop", 0.5)
func lamp() -> Array: # light it gives off, if any
	if kind == "angler": return [position + basis * Vector3(0, 0.75, -0.9), Color(1.5, 0.92, 0.36) * (1.0 + sin(t * 2.1) * 0.12), 7.5]
	if kind == "snake" and wind > 0: return [position, Color(1.2, 1.1, 0.4) * randf_range(0.6, 1.2), 6.0]
	return []

# ---------- the Mullet Eagle ----------
# JC: a bald eagle with a mullet, kind of silly, super American, attacks with its talons
var miss := 0.0 # sitting in the dirt, putting its hair right
var lost_t := 0.0
func air(to: Vector3, speed: float, dt: float, turn := 3.5) -> float: # flies there. Gives back how far it still is
	var way := to - position
	vel = vel.lerp(way.normalized() * speed * clampf(way.length() * 0.6, 0.3, 1.0), 1.0 - exp(-dt * turn)); position += (vel + push) * dt
	position.y = maxf(position.y, maxf(main.land.y(position.x, position.z), 0.0) + 0.02); turn_to(vel, dt, 6.0); return way.length()
func seat() -> Vector3: # a boulder if there is one, or the ground
	var l: Array = main.nature.near(home, 26.0).filter(func(x): return x.gone < 0 and x.k in ["rock", "snowrock"] and not x.get("busy", false))
	l.shuffle()
	for x in l:
		var q: Vector3 = x.p + Vector3(0, 1.22 * x.s, 0)
		if q.distance_to(position) > 3.0 and not main.build.room_at(q) >= 0: return q
	stroll(14.0); return goal
func drop_to(q: Vector3) -> void: goal = q; phase = "land"; flying = true
func eagle(dt: float, p: Player, d: float) -> void:
	miss -= dt; chew = maxf(chew, 0.0)
	var foe: Node3D = null
	var stare_ := false
	if tame:
		mood = "calm"
		if phase in ["roam", "land", "soar", "beside"]:
			if bite <= 0 and not main.safe: bite = 0.5; foe = menace(p); if foe: prey = foe; phase = "climb"; flying = true; lost_t = 0.0; cry(1.1)
	elif mood == "angry" and not phase in ["climb", "aim", "dive", "skid"]:
		phase = "climb"; flying = true; prey = null; lost_t = 0.0
	elif mood == "flee" and phase != "away": phase = "away"; flying = true; think = 6.0; goal = position + ((position - p.position) * Vector3(1, 0, 1)).normalized() * 45.0 + Vector3(0, 16, 0)
	if mood == "calm" and not tame and phase in ["climb", "aim"]: drop_to(seat())
	if tame and phase in ["climb", "aim", "dive"] and (not is_instance_valid(prey) or not prey.get("alive")): phase = "beside"
	var target: Node3D = prey if tame else null
	var aim_at: Vector3 = target.mid() if target else p.position + Vector3(0, 1.0, 0)
	match phase:
		"climb": # up, and to one side
			lost_t += dt
			var side := ((position - aim_at) * Vector3(1, 0, 1)).normalized()
			if side == Vector3.ZERO: side = Vector3.RIGHT
			var up := aim_at + side.rotated(Vector3.UP, 0.7) * 8.0 + Vector3(0, 7.5, 0)
			if air(up, 10.0, dt) < 2.0 or lost_t > 4.0:
				if main.ray(mid(), aim_at, 2 | 4).is_empty(): phase = "aim"; wind = 0.75; cry(1.0, 3)
				elif lost_t > 12.0: mood = "calm"; prey = null; drop_to(seat()) if not tame else drop_to(floor_at(p.position + p.basis * Vector3(1.6, 0, 1)))
		"aim": # it hangs there. That is your moment to move
			vel = vel.lerp(Vector3(0, 0.6, 0), 1.0 - exp(-dt * 6)); position += vel * dt; turn_to(aim_at - position, dt, 9.0); goal = aim_at + (Vector3(p.velocity.x, 0, p.velocity.z) * 0.22 if not target else Vector3.ZERO)
			if wind <= 0: phase = "dive"; vel = (goal - mid()).normalized() * 19.0; think = 1.3; rest = 0.0; Kit.sfx("rush", -4, 1.2, position, p.position)
		"dive":
			position += vel * dt; turn_to(vel, dt, 12.0)
			var touch: bool = mid().distance_to(aim_at) < (1.35 if not target else 1.0 + target.SIZE[target.kind] if target is Beast else 1.9)
			if touch and rest <= 0:
				rest = 9.0; phase = "climb"; lost_t = 0.0; flying = true; vel = vel * Vector3(0.5, 0, 0.5) + Vector3(0, 8, 0)
				if target: target.hurt(16.0); target.shove(vel.normalized() * 7.0); bite = 3.5; phase = "beside"; prey = null
				else: strike(11, 8.0)
				Kit.sfx("whack", 0, 1.3, position, p.position); main.magic.burst(mid(), Color(0.95, 0.9, 0.8), 8, 3, "speck", 0.12)
			elif position.y <= maxf(main.land.y(position.x, position.z), 0.0) + 0.1 or think <= 0 or main.ray(mid(), mid() + vel * dt * 2.0, 1 | 2 | 4): # into the dirt, face first
				var g := floor_at(position + Vector3(0, 0.5, 0))
				if g.y < 0.1: phase = "climb"; lost_t = 0.0; vel = Vector3(0, 6, 0)
				else: position.y = g.y; phase = "skid"; miss = 3.0; flying = false; vel *= Vector3(0.45, 0, 0.45); Kit.sfx("squawk", 0, 0.7, position, p.position); main.magic.burst(position, Color(0.6, 0.5, 0.4), 12, 2.5, "speck", 0.16)
		"skid":
			var next := position + vel * dt
			if not bad(next): position = next
			vel = vel.lerp(Vector3.ZERO, 1.0 - exp(-dt * 3.0)); settle(dt); pace = 0.0
			if miss <= 0: phase = "climb" if mood == "angry" else "roam"; flying = mood == "angry"; lost_t = 0.0; prey = null; think = 4.0
		"away":
			air(goal, 13.0, dt)
			if think <= 0: mood = "calm"; home = position * Vector3(1, 0, 1); drop_to(seat())
		"soar": # round and round, looking good
			var a := t * 0.45
			air(home + Vector3(cos(a) * 13.0, 0, sin(a) * 13.0) + Vector3(0, main.land.y(home.x, home.z) - home.y + 12.0 + sin(t * 0.7), 0), 7.5, dt, 2.0)
			if think <= 0: drop_to(seat())
		"land":
			var to := goal - position
			var flat := Vector2(to.x, to.z).length()
			if main.ray(mid(), mid() + to.normalized() * 1.6, 2 | 4) and to.length() > 2.2: position += Vector3(0, 5, 0) * dt
			if air(goal + Vector3(0, clampf(flat * 0.35, 0.0, 5.0), 0), 7.5, dt) < 0.4: position = goal; flying = false; vel = Vector3.ZERO; phase = "roam"; think = randf_range(12, 26)
			lost_t += dt
			if lost_t > 14.0: lost_t = 0.0; goal = floor_at(position)
		"beside": # with you
			flying = true; prey = null
			var side := Vector3(1.9 if get_index() % 2 else -1.9, 2.3, 0.4)
			if grip <= 0: grip = 0.4; hidden = d < 16 and not main.ray(mid(), p.position + Vector3(0, 1.5, 0), 4).is_empty()
			if d > 42 and p.is_on_floor(): position = p.position + p.basis * (side + Vector3(0, 3, 4)); vel = Vector3.ZERO
			if hidden: drop_to(floor_at(position)) # you went in and shut the door
			else:
				air(p.position + p.basis * side, clampf(d * 1.6, 4.0, 14.0), dt, 5.0)
				if p.velocity.length() < 0.5 and d < 4.5:
					var q := floor_at(p.position + p.basis * Vector3(side.x, 0, 0.6))
					if q.y > 0.1: drop_to(q)
		_: # sitting
			stare_ = d < 12
			flying = false; settle_(dt)
			if tame:
				if not stay and (d > 5.0 or p.velocity.length() > 2.0 and d > 3.2) and not (hidden and d < 16 and grip > 0): phase = "beside"
				elif grip <= 0: grip = 0.6; hidden = not main.ray(mid(), p.position + Vector3(0, 1.5, 0), 4).is_empty()
				if gift <= 0 and d < 7 and main.mode == "play" and main.fighting <= 0: gift = randf_range(260, 420); main.drop("fish", position + Vector3(0, 0.6, 0)); cry(1.2, -4)
			else:
				var food: bool = main.hand != "" and Kit.ITEMS[main.hand][1] == "eat"
				var close: bool = d < 6.5 and not food and not main.safe and not main.feel("shade") and sees(p, d, 9.0)
				if close:
					if seen_t <= 0: cry(1.0, -2); main.tip("eagle", "You are very close to a very proud bird")
					seen_t += dt * (1.0 if p.velocity.length() > 0.6 or d < 3.5 else 0.35)
					if seen_t > 5.0: seen_t = 0.0; mood = "angry"; mood_t = 15.0; cry(0.9, 4)
				else: seen_t = maxf(seen_t - dt * 0.5, 0.0)
				if think <= 0 and not close and not food:
					if randf() < 0.55: phase = "soar"; think = randf_range(14, 24); flying = true; cry(1.0, -3)
					else: drop_to(seat())
	if tame: gift -= dt
	# how it holds itself
	var k := 1.0 - exp(-dt * 8.0)
	var up_ := phase == "aim"
	var stoop := phase == "dive"
	var fl := sin(t * (15.0 if up_ or vel.y > 1.5 else 8.0)) * (0.75 if up_ or vel.y > 0.5 else (0.12 if phase == "soar" else 0.45))
	var proud := clampf(seen_t / 5.0, 0.0, 1.0)
	body.rotation.x = lerp_angle(body.rotation.x, (0.35 if stoop else (-0.15 if up_ else -1.15)) if flying else (0.9 if miss > 2.0 else -0.12 * proud), k); body.position.y = lerpf(body.position.y, 0.35 if flying else 0.0, k); body.rotation.z = lerp_angle(body.rotation.z, -0.35 if phase == "soar" else (sin(t * 9) * 0.12 if miss > 0 else 0.0), k)
	for i in 2:
		var s := 1.0 if i else -1.0
		var w := Vector3(0, s * -0.85, s * 0.35) if stoop else (Vector3(0, 0, s * (0.18 + fl)) if flying else Vector3(-0.15, 0, s * (-1.42 + 0.75 * proud + (sin(t * 20) * 0.3 if miss > 0 else 0.0))))
		limbs[i].rotation = limbs[i].rotation.lerp(w, 1.0 - exp(-dt * (26.0 if flying else 9.0))); limbs[i].position.x = s * 0.17
		limbs[2 + i].rotation.x = lerp_angle(limbs[2 + i].rotation.x, -1.35 if stoop or up_ else (0.9 if flying else 0.0), k) # talons out
	var wave := sin(t * 6.0) * 0.08
	limbs[4].rotation = limbs[4].rotation.lerp(Vector3(1.15 + sin(t * 30) * 0.12 if stoop else (0.75 + sin(t * 9) * 0.12 if flying else wave * 0.5 - 0.1 * proud), 0, sin(t * 3.0) * 0.1 + (sin(t * 14) * 0.5 if miss > 0 and miss < 1.6 else 0.0)), k)
	if flying: head.rotation = head.rotation.lerp(Vector3(1.0 if not stoop and not up_ else -0.25, 0, 0), k)
	elif stare_ and miss <= 0: look_at_you(p, d, 12.0, dt, 1.0, 1.2); turn_to(p.position - position, dt, 2.0)
	else: head.rotation = head.rotation.lerp(Vector3(0.5 * float(miss > 2.0), sin(t * 0.8) * 0.6, sin(t * 0.5) * 0.12 + (sin(t * 14) * 0.35 if miss > 0 else 0.0)), k) # tosses its hair
	if chew > 0: head.rotation.x += sin(chew * 16) * 0.3 * dt * 20
	if talk <= 0: talk = randf_range(24, 60); if d < 45: cry(randf_range(0.95, 1.1), -5)
var prey: Node3D
func settle_(dt: float) -> void: # on a boulder it stays on the boulder
	grip -= dt
	if stuck > 0: stuck -= dt; return
	stuck = 0.5
	var h: Dictionary = main.ray(position + Vector3(0, 0.6, 0), position - Vector3(0, 0.5, 0), 1 | 2 | 4)
	if h: position.y = h.position.y
	else: drop_to(floor_at(position))

# ---------- three from JC's notebook ----------
var shut := 0.0
func lili(dt: float, p: Player, d: float) -> void: # a lily pad. It is closer every time you look
	depth = 0.9
	var got: bool = main.grab.get("by") == self
	var flat := Vector2(p.position.x - position.x, p.position.z - position.z).length()
	var facing := (mid() - p.cam.global_position).normalized().dot(-p.cam.global_basis.z)
	var watched: bool = facing > 0.8 and not p.under and main.mode == "play"
	var reach := 0.0
	var hunts: bool = dread <= 0 and stun <= 0 and rest <= 0 and not main.feel("shade") and main.mode != "dead"
	if got: vel = Vector3.ZERO; rotation.y += dt * 0.35; reach = 1.0
	elif stun > 0: swim(position + (position - p.position) * Vector3(1, 0, 1), 2.8, dt, 0.03)
	elif hunts and in_sea(p) and flat < 12.0:
		mood = "angry"; mood_t = 1.5; swim(p.position, 1.1 if watched else 3.1, dt, 0.03); reach = smoothstep(5.0, 1.5, flat)
		if flat < 4.0: turn_to(p.position - position, dt, 5.0)
		if flat < 1.15 and p.position.y < 0.6 and bite <= 0: bite = 2.0; main.seize(self); if main.grab.get("by") == self: Kit.sfx("snap", 2, 0.6, position, p.position)
	elif hunts and flat < 17.0 and flat > 3.0 and not watched: swim(p.position, 0.55, dt, 0.03) # it waits for you by the shore
	elif watched and flat < 17.0: vel = vel.lerp(Vector3.ZERO, 1.0 - exp(-dt * 6)) # nothing to see here
	else:
		if think <= 0: think = randf_range(9, 20); deep(7.0)
		swim(goal, 0.25, dt, 0.03)
	position.y = lerpf(position.y, -0.35 if got else 0.02 + sin(t * 1.1) * 0.015, 1.0 - exp(-dt * 5.0)); body.rotation.x = 0.0; pace = vel.length()
	var k := 1.0 - exp(-dt * 7.0)
	shut = lerpf(shut, 1.15 + sin(t * 9.0) * 0.12 if got else (-0.28 * reach if reach > 0.5 else 0.0), 1.0 - exp(-dt * (16.0 if got else 5.0)))
	var room_: float = -main.land.y(position.x, position.z)
	var tuck := clampf((2.3 - room_) / 1.0, 0.0, 1.0)
	for i in 2:
		var q := -1.0 if i == 0 else 1.0
		limbs[i].rotation.z = -q * shut
		limbs[2 + i].rotation = limbs[2 + i].rotation.lerp(Vector3(reach * 1.75 + sin(t * 1.3 + i) * 0.1, 0, q * (0.5 - reach * (0.75 if got else 0.2)) + sin(t * 0.9 + i * 2.0) * 0.08), k); limbs[4 + i].rotation = limbs[4 + i].rotation.lerp(Vector3(-0.5 * reach if not got else 0.7, 0, -q * 0.25), k)
		var kick := sin(t * (2.0 + pace * 3.0) + i * PI) * (0.12 + minf(pace, 2.0) * 0.22)
		limbs[6 + i].rotation = limbs[6 + i].rotation.lerp(Vector3(kick + tuck * 1.45, 0, q * 0.26), k); limbs[8 + i].rotation = limbs[8 + i].rotation.lerp(Vector3(-absf(kick) - tuck * 1.9, 0, -q * 0.2), k)

var tail_ := 0.0
const CURL := [-0.05, -0.5, -0.75, -0.8, -0.55]
func sporetail(dt: float, p: Player, d: float) -> void: # keeps its distance, and its smile
	var seen := sees(p, d, 24.0 if main.is_night() else 15.0) and not p.wet
	seen_t = 5.0 if seen else seen_t - dt
	if mood == "angry" and d < 26 and not main.safe: seen_t = maxf(seen_t, 0.5)
	if dread > 0: seen_t = 0.0
	if phase == "load": # tail up. Now you know
		pace = lerpf(pace, 0.0, 1.0 - exp(-dt * 9)); settle(dt); turn_to(p.position - position, dt, 7.0)
		if wind <= 0:
			phase = "hunt"; bite = maxf(bite, 0.7); rest = randf_range(3.2, 4.6); var tip_: Vector3 = limbs[12].global_transform * Vector3(0, 0, 0.5)
			if seen_t > 0: main.herd.spore(self, tip_, p.position + Vector3(0, 1.0, 0) + Vector3(p.velocity.x, 0, p.velocity.z) * 0.3); tail_ = -0.5
	elif seen_t > 0:
		if phase != "hunt": phase = "hunt"; rest = 1.2; cry(1.0, 2)
		mood = "angry"; mood_t = 1.5
		if d < 2.1 and bite <= 0: bite = 1.7; strike(10, 6); Kit.sfx("growl", 0, 1.4, position, p.position)
		elif rest <= 0 and d < 15 and d > 3.0 and clear: phase = "load"; wind = 0.85; cry(1.25, 3)
		elif d < 6.0: run_away(p, 4.4, dt)
		elif d > 12.0: walk(p.position, 3.6, dt)
		else: # round you, sideways
			if think <= 0: think = 1.3; goal = p.position + ((position - p.position) * Vector3(1, 0, 1)).normalized().rotated(Vector3.UP, 0.7 if get_index() % 2 else -0.7) * 8.5
			walk(goal, 2.2, dt)
	else:
		phase = "roam"; mood = "calm"
		if think <= 0: think = randf_range(6, 13); stroll(14.0)
		walk(goal, 1.1, dt)
	var k := 1.0 - exp(-dt * 7.0)
	tail_ = lerpf(tail_, 1.0 if phase == "load" else 0.0, 1.0 - exp(-dt * (6.0 if phase == "load" else 4.0)))
	var sw := legs(5.0 + pace * 2.4, 0.3 + minf(pace * 0.07, 0.4), true)
	for i in 4: limbs[4 + i].rotation.x = absf(sin(t * (5.0 + pace * 2.4) + (0.0 if i in [0, 3] else PI))) * clampf(pace, 0, 1) * (0.35 if i < 2 else -0.35)
	for i in 5: limbs[8 + i].rotation = Vector3(CURL[i] - tail_ * [0.55, 0.3, 0.15, 0.05, 0.1][i] + sin(t * 2.2 - i * 0.7) * 0.05, sin(t * 1.6 - i * 0.8) * 0.13 * (1.0 - tail_), 0)
	limbs[12].scale = Vector3.ONE * (1.0 + maxf(tail_, 0.0) * (0.3 + sin(t * 30.0) * 0.06))
	body.position.y = lerpf(body.position.y, -0.07 * maxf(tail_, 0.0) + absf(sw) * 0.02, k)
	if seen_t > 0: look_at_you(p, d, 26.0, dt, 0.65, 1.1)
	else: head.rotation = head.rotation.lerp(Vector3(0, sin(t * 0.6) * 0.5, 0), k)
	head.rotation.z = lerpf(head.rotation.z, 0.32 * sin(t * 0.8) if d < 26 else 0.0, k) # it tilts its head
	if talk <= 0: talk = randf_range(12, 30); cry(randf_range(0.85, 1.1), -4)

var pump_t := 0.0
var dry := 0.0
var bored := 0.0
func teenster(dt: float, p: Player, d: float) -> void: # very clean, very curious, and not to be hit
	pump_t -= dt; dry -= dt; bored -= dt
	var near_ := false
	if mood == "angry":
		if d > 24 or main.safe: mood = "calm"
		elif d < 2.0 and bite <= 0: bite = 1.6; strike(9, 10, 4.0); cry(1.2, 2); Kit.sfx("whack", 0, 1.1, position, p.position)
		elif bite <= 0 and d < 12 and main.ray(mid(), p.position + Vector3(0, 1, 0), 2 | 4).is_empty(): bite = 1.9; pump_t = 0.5; main.herd.gel(self, limbs[13].global_transform * Vector3(0, 0.25, 0.1), p.position + Vector3(0, 1.0, 0)); cry(1.1)
		if d > 5.5: walk(p.position, 5.2, dt)
		elif d > 2.4: walk(p.position, 2.2, dt)
		else: pace = lerpf(pace, 0, 1.0 - exp(-dt * 8)); settle(dt); turn_to(p.position - position, dt, 6.0)
	elif d < 9.0 and bored < 12.0 and p.velocity.length() < 5.0 and not main.safe and not main.feel("shade") and dread <= 0: # what is THAT
		near_ = near_to(p.position, 2.0, 2.4, dt)
		if near_: bored += dt * 2.0; if bored > 12.0: bored = 45.0; think = 0.0; cry(0.85)
	else:
		if think <= 0: think = randf_range(6, 14); stroll(16.0)
		walk(goal, 1.6, dt)
	var rate := 3.6 + pace * 1.7
	var sw := legs(rate, 0.32 + minf(pace * 0.06, 0.35), true)
	for i in 4: limbs[4 + i].rotation.x = -maxf(sin(t * rate + (1.2 if i in [0, 3] else 1.2 + PI)), 0.0) * clampf(pace / 1.5, 0, 1) * (0.5 + minf(pace * 0.1, 0.5))
	body.position.y = absf(sw) * 0.07; body.rotation.z = sin(t * rate) * 0.025 * clampf(pace, 0, 1)
	var k := 1.0 - exp(-dt * 8.0)
	var rub := sin(t * 13.0) * 0.14 * float(fmod(t, 7.0) < 3.0 and pace < 2.5) # always at it
	for i in 2:
		var q := -1.0 if i == 0 else 1.0
		limbs[8 + i].rotation = limbs[8 + i].rotation.lerp(Vector3((1.0 if near_ else 0.35) + rub * q - (0.5 * sin(t * rate + i * PI) * clampf(pace / 4.0, 0, 1)), 0, -q * 0.12), k)
		limbs[10 + i].rotation = limbs[10 + i].rotation.lerp(Vector3(0.5 + (0.35 if near_ else 0.0), 0, -q * 0.42), k)
	limbs[12].rotation = Vector3(sin(t * rate * 1.0 - 0.6) * 0.2 * clampf(pace, 0, 1.5) + sin(t * 1.4) * 0.05, 0, sin(t * rate * 0.5) * 0.25 * clampf(pace, 0, 1))
	limbs[13].position.y = 1.42 - 0.07 * absf(sin(clampf(pump_t, 0.0, 0.5) / 0.5 * TAU))
	look_at_you(p, d, 14.0, dt, 1.8, 1.0); head.rotation.z = lerpf(head.rotation.z, sin(t * 0.7) * 0.22 if near_ else 0.0, k)
	if talk <= 0: talk = randf_range(16, 40); cry(randf_range(0.95, 1.15), -4)
