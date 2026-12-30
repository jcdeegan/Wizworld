extends Node
# Plays the game by itself, checks the rules and saves pictures. See tools/test.sh
var main: Node
var dir := ""
var bad := 0
var part := "learn"
var m: Magic
var b: Build
var c := Vector3(-14, 0, 16)
func ok(what: String, yes: bool) -> void:
	print(("ok    " if yes else "FAIL  ") + what)
	if not yes: bad += 1
func shot(n: String) -> void:
	for i in 3: await get_tree().process_frame
	RenderingServer.force_draw(false); RenderingServer.force_draw(false) # hidden windows never draw by themselves on a Mac
	get_viewport().get_texture().get_image().save_png("%s/%s.png" % [dir, n])
func wait(s: float) -> void: await get_tree().create_timer(s).timeout
func at(x: float, z: float, tx: float, tz: float, ty := INF) -> void:
	var p: Player = main.player
	p.position = Vector3(x, (0.1 if main.land.y(x, z) < 0.1 and main.land.frozen(x, z) else main.land.y(x, z)) + 0.1, z); p.velocity = Vector3.ZERO
	face(Vector3(tx, main.land.y(tx, tz) + 1.2 if ty == INF else ty, tz))
	await wait(0.15)
func face(t: Vector3) -> void:
	var p: Player = main.player
	var d := t - (p.position + Vector3(0, 1.6, 0))
	p.yaw = atan2(-d.x, -d.z); p.pitch = atan2(d.y, Vector2(d.x, d.z).length())
	p.rotation.y = p.yaw; p.cam.rotation.x = p.pitch
func prop(kinds: Array) -> Dictionary:
	var best := {}
	for d in main.nature.all:
		if d.k in kinds and d.gone < 0 and (not best or d.p.length() < best.p.length()): best = d
	return best
func bump(d: Dictionary) -> void: # stand next to it and look at it
	var o := Vector3(cos(d.rot), 0, sin(d.rot)) * 2.3
	await at(d.p.x + o.x, d.p.z + o.z, d.p.x, d.p.z, d.p.y + 0.6)

func _ready() -> void:
	main.robot = true; main.quiet = true
	for f in [DisplayServer.WINDOW_FLAG_MOUSE_PASSTHROUGH, DisplayServer.WINDOW_FLAG_NO_FOCUS]: DisplayServer.window_set_flag(f, true) # real clicks go straight through a test window
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--part="): part = a.trim_prefix("--part=")
	main.file = "user://tour_%s.save" % part
	if FileAccess.file_exists(main.file): DirAccess.remove_absolute(main.file)
	await get_tree().process_frame
	if part == "learn": main.start(77, true); await wait(1.2); await shot("01_title")
	main.start(77); await wait(0.5)
	m = main.magic; b = main.build
	if part == "learn": await shot("02_wake"); ok("starts with no spells", m.known.is_empty())
	if not part in ["old1", "old2", "old3", "old4", "old5", "old6", "old7", "old8", "old9", "way1", "way2", "way3", "way4", "way5", "way6", "way7", "party1", "party2", "party3", "party4", "party5", "party6", "flat", "yard1", "yard4", "yard5", "early", "wave", "pals", "lili", "sporetail", "teenster", "eagle1", "eagle2", "air1", "air2", "air3", "air4", "air5", "air6", "air7", "air8", "air9", "ossi", "hell1", "hell2", "hell3", "hell4", "hell5", "duo5", "duo6", "hell6", "hell11", "ice", "cost", "learn", "build", "hand", "wizard", "finish", "old", "new", "beasts", "tame", "mine", "zoo", "map", "map2", "map3", "walk", "biomes1", "biomes2", "biomes3", "fast", "sea", "fit", "worlds", "sites1", "sites2", "sites3", "sites4", "sail", "store", "birds", "crash", "faces", "hunt", "drown", "ride", "shroom", "nests1", "nests2", "nests3", "spells1", "spells2", "spells3", "spells4", "farm", "goblin", "slide", "wares", "jars", "fishing", "stars", "tools", "runes", "sketch", "look", "look2", "knacks", "couch", "couch", "bench", "stations", "steel", "photo", "flying", "limp", "wet", "dying", "duo1", "duo2", "duo3", "duo4", "together"]: await cabin()
	await call("part_" + part)
	print("DONE %s, %d failed" % [part, bad]); get_tree().quit()
func part_learn() -> void:
	# learning by doing, through the real whack and pick-up code
	for k in ["pine", "rock"]:
		var d := prop([k])
		await bump(d)
		for i in 8:
			if d.gone >= 0: break
			main.act(true, false); await wait(0.46)
			if i == 2: await shot("03_" + k)
		ok("whacking brings down a " + k, d.gone >= 0)
	ok("tree teaches Splitwood", m.known.has("split")); ok("boulder teaches Moldland", m.known.has("mold"))
	await wait(1.6)
	ok("wood flies to you", main.count("wood") > 0 or main.drops.size() > 0)
	for k in [["pebble", 4, "lift"], ["glowcap", 3, "glow"], ["bush", 5, "regrow"], ["mushroom", 3, ""], ["reed", 3, ""], ["bone", 2, ""]]:
		for i in k[1]:
			var d := prop([k[0]])
			await bump(d); main.seek()
			for q in 3: # something else may lie closer to the middle
				if d.gone >= 0 or not main.target or main.target.what != "prop": break
				if not is_same(main.target.d, d): print("took %s first, beside the %s" % [main.target.d.k, d.k])
				main.interact(); main.seek()
		if k[2] != "": ok("%d %s teaches %s" % [k[1], k[0], k[2]], m.known.has(k[2]))
	await at(3.2, -3.4, 1.6, -2.2); main.seek(); main.interact(); ok("strange fire teaches Emberbolt", m.known.has("ember")); await shot("04_crash")
	# the world
	await at(Land.LAKE.x + 34, Land.LAKE.y - 6, Land.LAKE.x, Land.LAKE.y); await shot("05_lake")
	await at(Land.RUIN.x - 21, Land.RUIN.y - 8, Land.RUIN.x, Land.RUIN.y, 11); await shot("06_ruin")
	await at(Land.HILL.x, Land.HILL.y, 0, 0, 18); await shot("07_hill")
func cabin() -> void:
	# a cabin, drawn as a wobbly loop
	main.bag["mushroom"] = 1; main.bag["wood"] = 200; main.bag["stone"] = 80; main.bag["brick"] = 40
	var best := 99.0
	for x in range(-40, 41, 4): # find a flat clearing
		for z in range(-40, 41, 4):
			var q := Vector2(x, z)
			if q.length() < 16 or main.land.y(x, z) < 2: continue
			var s := 0.0
			for o in [Vector2(6, 0), Vector2(-6, 0), Vector2(0, 6), Vector2(0, -6), Vector2(8, 8)]: s += absf(main.land.y(x + o.x, z + o.y) - main.land.y(x, z))
			for d in main.nature.near(Vector3(x, 0, z), 8): s += 0.8 if d.gone < 0 and Nature.HP.has(d.k) else 0.0
			if s < best: best = s; c = Vector3(x, 0, z)
	for d in main.nature.near(c, 14):
		if d.gone < 0 and Nature.HP.has(d.k) and d.p.distance_to(Vector3(c.x, d.p.y, c.z)) < 9: main.nature.take(d, 0)
	main.player.position = Vector3(c.x, main.land.y(c.x, c.z + 9) + 0.1, c.z + 9)
	main.set_build(true)
	var loop := [Vector2(-3.4, -2.6), Vector2(3.5, -2.5), Vector2(3.4, 2.7), Vector2(-3.5, 2.6), Vector2(-3.3, -2.2)]
	b.start_wall(ground(c, loop[0]))
	for i in 4:
		for k in range(1, 15): b.more_wall(ground(c, loop[i].lerp(loop[i + 1], k / 14.0) + Vector2(sin(k * 2.0), cos(k * 3.0)) * 0.12), 0.05)
		if i == 2: await at(c.x + 5.5, c.z + 9.5, c.x, c.z); await shot("08_drawing")
	b.end_wall()
	ok("a loop becomes a room", b.rooms.size() == 1)
	ok("a wobbly box is squared into 4 walls", b.pieces.filter(func(p): return p.kind == "wall").size() == 4)
	b.start_roof(Vector3(c.x, b.rooms[0].top[0].y, c.z)); await shot("09_roof"); b.roofing.pitch = 2.4; b.end_roof()
	ok("roof goes on", b.rooms[0].roof)
	await wait(0.1)
	for t in [["door", Vector2(0, 9)], ["window", Vector2(9, 0.4)], ["window", Vector2(-9, 0.4)], ["window", Vector2(2.4, 9)]]:
		var o: Vector2 = t[1]
		await at(c.x + o.x, c.z + o.y, c.x + (o.x if o.y > 5 else 0.0), c.z + (o.y if o.x > 5 or o.x < -5 else 0.0)); main.tool = 3 if t[0] == "door" else 4; main.act(true, false); await wait(0.1)
	ok("door and windows cut into walls", b.pieces.filter(func(p): return p.kind == "door").size() == 1 and b.pieces.filter(func(p): return p.kind == "window").size() == 3)
	await at(c.x, c.z + 1.6, c.x - 0.6, c.z - 1.8, main.land.y(c.x, c.z)); main.tool = 5; main.act(true, false); await wait(0.3)
	await at(c.x, c.z + 1.6, c.x + 2.2, c.z - 0.2, main.land.y(c.x, c.z)); main.tool = 6; main.act(true, false); await wait(0.3)
	ok("fireplace and cauldron stand inside", b.things.size() == 2); ok("chimney finds its way out", b.pieces.any(func(p): return p.kind == "chimney"))
	main.set_build(false)
	await wait(0.4); ok("inside a finished house is safe", main.safe); ok("finished house teaches Homeward", m.known.has("home")); ok("fire toasts", m.known.has("toast"))
	main.home = Vector3.INF; m.cast("home", true, true); ok("home is set", main.home != Vector3.INF)
	await at(c.x + 2.0, c.z + 1.5, c.x - 1.5, c.z - 1.8); await shot("10_inside")
	await at(c.x + 6.5, c.z + 9, c.x, c.z, main.land.y(c.x, c.z) + 2.2); await wait(0.3); ok("outside is not safe", not main.safe); await shot("11_cabin")
func part_build() -> void:
	await cabin()
	# pull a roof corner
	main.set_build(true); main.tool = 1; await wait(0.2); await shot("12_knobs")
	var top := 0
	for k in b.knobs.size():
		if b.knobs[k].at.y - b.knobs[k].at.distance_to(main.player.position) * 0.1 > b.knobs[top].at.y - b.knobs[top].at.distance_to(main.player.position) * 0.1: top = k
	face(b.knobs[top].at); await wait(0.2); b.grab(main.player.cam)
	var was: Vector3 = b.knob.at
	await wait(0.1); ok("grabbing a dot does not make it jump", b.knob.at.distance_to(was) < 0.05)
	main.player.look(Vector2(0.03, -0.13)); await wait(0.2); ok("looking up pulls the corner up", b.knob.at.y > was.y + 0.8); b.let_go(); await at(c.x + 6.5, c.z + 9, c.x, c.z, main.land.y(c.x, c.z) + 2.2); await shot("13_pulled")
	var n := b.pieces.size()
	b.go_back(); ok("undo puts it back", b.pieces.size() == n); main.set_build(false)
	# round tower
	main.set_build(true); b.pick = 1
	var tc := c + Vector3(-13, 0, 2)
	for d in main.nature.near(tc, 6): main.nature.take(d, 0)
	b.start_wall(ground(tc, Vector2(2.6, 0)))
	for k in range(1, 41): b.more_wall(ground(tc, Vector2(2.6, 0).rotated(TAU * k / 41.0)), 0.05)
	b.end_wall(); ok("a circle becomes a round room", b.rooms.size() == 2 and b.rooms[1].top.size() >= 5); b.start_roof(b.rooms[1].top[0]); b.roofing.pitch = 3.5; b.end_roof(); main.set_build(false)
	await at(tc.x + 6, tc.z + 9, tc.x, tc.z, main.land.y(tc.x, tc.z) + 3); await shot("14_tower")
	# walk out of the front door for real
	main.build.toggle(main.build.pieces.filter(func(q): return q.kind == "door")[0]); await wait(0.5)
	await at(c.x, c.z + 0.6, c.x, c.z + 9); main.robot_go = Vector2(0, -1); await wait(1.6); main.robot_go = Vector2.ZERO; ok("you can walk out of the door", main.player.position.z > c.z + 4)
	await at(c.x + 7, c.z + 10, c.x, c.z, main.land.y(c.x, c.z) + 2); await wait(1.0)
	main.open("menu"); await shot("26_menu")
func part_magic() -> void:
	for id in Kit.ORDER: m.known[id] = 0; main.slots[Kit.ORDER.find(id)] = id
	# every spell
	main.clock = 0.5
	await at(c.x + 8, c.z + 12, c.x + 16, c.z + 18, main.land.y(c.x + 16, c.z + 18)); var h0: float = main.land.y(c.x + 16, c.z + 18)
	for i in 5: m.wait = {}; m.cast("mold", false, true)
	ok("Moldland raises the ground", absf(main.land.y(c.x + 16, c.z + 18) - h0) > 0.5 or m.known["mold"] == 5); await shot("15_mold")
	var rk := prop(["rock"]); await bump(rk); m.wait = {}; m.cast("lift", false, true); await wait(0.7); ok("Lift floats a boulder", not m.held.is_empty()); await shot("16_lift")
	m.wait = {}; m.cast("ember", false, true); ok("Lift then Emberbolt makes a Meteor", m.mixes.has("Meteor")); await wait(2.5)
	m.wait = {}; m.cast("glow", false, true); m.cast("ember", false, true); ok("Glow then Emberbolt makes a Sunflare", m.mixes.has("Sunflare")); await wait(0.8)
	var tr := prop(["pine", "oak"]); await bump(tr); main.player.position += (main.player.position - tr.p) * 3; await wait(0.1); face(tr.p + Vector3(0, 1.2, 0)); await wait(0.1)
	for i in 3:
		if tr.gone < 0: m.wait = {}; m.cast("split", false, true)
	ok("Splitwood fells a tree from afar", tr.gone >= 0)
	m.wait = {}; face(tr.p); await wait(0.1); m.cast("regrow", false, true); ok("Regrow brings it back", tr.gone < 0)
	main.bag["mushroom"] = 2; m.wait = {}; m.cast("toast", false, true); ok("Hearthhand toasts", main.count("toasted") > 0)
	var y0: float = main.player.position.y; m.wait = {}; m.cast("gust", false, true); await wait(0.4); ok("Gust lifts you", main.player.position.y > y0 + 1)
	main.fighting = 5; m.wait = {}; m.cast("home", false, true); await wait(0.6); ok("no teleport in a fight", main.player.position.distance_to(main.home) > 4)
	main.fighting = 0; main.demon.alive = false; m.wait = {}; m.cast("home", false, true); await wait(1.3); ok("Homeward goes home", main.player.position.distance_to(main.home) < 2)
func part_brew() -> void: # what brewing looks like, moment by moment
	var ct: Dictionary = b.things.filter(func(t): return t.kind == "cauldron")[0]
	for k in Kit.ITEMS: if Kit.ITEMS[k][1] != "part": main.bag[k] = 5
	main.found = [0, 1, 2, 3]; main.open_pot(ct); await wait(0.8); await shot("170_pot")
	main.toss("berry"); await wait(0.55); await shot("171_one_in"); main.toss("moonbell"); await wait(0.9); await shot("172_boiling"); await wait(0.75); await shot("173_late"); await wait(0.2); await shot("174_hush")
	while main.brew > 0: await get_tree().process_frame
	await wait(0.03); await shot("175_burst"); await wait(0.7); await shot("176_prize"); ok("it made something new", main.found.has(4) and main.brewer.card.size() > 0)
	await wait(1.2); main.toss("nectar"); await wait(0.5); main.toss("moonbell"); await wait(2.4); await shot("177_other")
	main.toss("ink"); await wait(0.3); main.toss("bone"); await wait(1.6); await shot("177b_dark"); await wait(0.9); await shot("178_refused"); ok("it remembers what made nothing", main.tried.size() >= 1 or Kit.recipe("ink", "bone") >= 0)
	main.toss("berry"); await wait(0.45); main.toss("moonbell"); await wait(1.2); var had: int = main.count("cordial"); main.key(keyed(KEY_SPACE)); await wait(1.1); ok("Space makes the same again", main.count("cordial") == had + 1)
	main.hud.hunt = "moon"; await wait(0.2); await shot("179_search"); main.hud.hunt = ""; main.toss("berry"); main.damage(1); await wait(0.1); ok("being hit throws you out, and gives back what was in there", main.mode == "play" and main.count("berry") > 0 and main.pot.is_empty() and main.player.staff.visible)
func part_pot() -> void:
	for id in Kit.ORDER: m.known[id] = 0; main.slots[Kit.ORDER.find(id)] = id
	# the cauldron
	var ct: Dictionary = b.things.filter(func(t): return t.kind == "cauldron")[0]
	main.open_pot(ct); await wait(0.7); main.bag["fiber"] = 6; main.bag["bone"] = 2; main.bag["clay"] = 5; main.bag["moonbell"] = 3; main.bag["berry"] = 5; main.bag["ash"] = 2; main.bag["glowcap"] = 4
	var w0: int = main.count("wood"); main.toss("wood"); await wait(0.45); await shot("17_cauldron"); main.toss("glowcap"); await wait(2.4); ok("a bad mix gives both back", main.count("wood") == w0)
	for i in Kit.RECIPES.size():
		var r: Array = Kit.RECIPES[i]
		if Craft.home_of(r[2]) != "": continue
		main.bag[r[0]] = main.count(r[0]) + 2; main.bag[r[1]] = main.count(r[1]) + 2
		var had: int = main.count(r[2]); main.toss(r[0]); main.toss(r[1]); main.brew = 0.02; await wait(0.08)
		if i == 2: await wait(0.2); await shot("18_made")
		if main.count(r[2]) < had + 1: ok("recipe " + r[2], false)
	var seen := {}
	for r in Kit.RECIPES: var key: Array = [r[0], r[1]]; key.sort(); seen[key] = 1
	ok("no two recipes clash", seen.size() == Kit.RECIPES.size()); ok("every item has a name and picture", Kit.RECIPES.all(func(r): return Kit.ITEMS.has(r[2]) and FileAccess.file_exists("res://textures/i_%s.png.import" % r[2]) and (Kit.ITEMS[r[2]][1] != "eat" or Kit.FOOD.has(r[2]))))
	await wait(0.2); await shot("18b_full_bag")
	ok("all %d recipes work and are written down" % Kit.RECIPES.size(), main.found.size() == Kit.RECIPES.filter(func(r): return Craft.home_of(r[2]) == "").size())
	var before: int = main.count("wood"); main.bag["rope"] = 2; main.toss("rope"); main.toss("wood"); main.brew = 0.02; await wait(0.1); ok("plain work is sent to a station", main.count("wood") == before and main.brew_note.contains("Woodbench")); main.leave_pot()
	main.hud.fans.clear()
	# notebook, driven with real mouse events
	main.notes.pages = {}
	main.open("notes"); main.notes.go("mine"); await wait(0.1)
	var a := main.notes.area(1) as Rect2
	for s in 3: mouse(a.position + Vector2(80 + s * 60, 200), a.position + Vector2(140 + s * 60, 120 + s * 60))
	main.notes.tool = "text"; click(a.position + Vector2(50, 340))
	for ch in "Day 1. I am not in Volcania.":
		var e := InputEventKey.new()
		e.pressed = true; e.unicode = ch.unicode_at(0); Input.parse_input_event(e)
	await wait(0.2); ok("notes take ink and typing", main.notes.page(1).ink.size() == 3 and main.notes.page(1).text[0][1].begins_with("Day 1")); await shot("19_notes")
	main.notes.drop_caret(); main.notes.tool = "pen"; main.play()
	main.open("panel"); await wait(0.1); await shot("20_satchel")
	# drag Emberbolt to slot 9 with the mouse
	main.open("spells"); main.hud.pages.school = 0; await wait(0.2)
	for q in main.hud.hots.duplicate():
		if q[0] == "spell_ember":
			var to: Vector2 = main.hud.hots.filter(func(z): return z[0] == "slot8")[0][1].get_center(); mouse(q[1].get_center(), to)
	await wait(0.2); ok("drag a spell onto a slot", main.slots[8] == "ember"); main.play()
func furnish() -> void:
	for k in [["rug", Vector2(0, 0.4)], ["chair", Vector2(-2.2, 1.2)], ["table", Vector2(2.4, 1.6)], ["torch", Vector2(2.7, -2.0)]]: b.add_thing(k[0], ground(c, k[1]) + Vector3(0, 0.08, 0), 0.6)
	b.add_thing("ward", ground(c, Vector2(20, -20)), 0)
func part_night() -> void:
	for id in Kit.ORDER: m.known[id] = 0; main.slots[Kit.ORDER.find(id)] = id
	await furnish()
	# night and the demon
	main.clock = 0.9; await wait(0.2)
	await at(c.x + 2.5, c.z + 2.0, c.x - 1.5, c.z - 1.9); await shot("21_night_in")
	await at(c.x + 7, c.z + 10, c.x, c.z, main.land.y(c.x, c.z) + 2); await shot("22_night_out")
	var p: Player = main.player
	var dm: Demon = main.demon
	var fwd := -p.basis.z
	dm.rise(p.position + Vector3(fwd.z, 0, -fwd.x) * 1.0 + fwd * 9 + Vector3(0, 2.2, 0)); await wait(0.7); face(dm.global_position); await wait(0.5); await shot("23_demon")
	var h1: float = main.hp # before it reaches you: the first bite can come during the picture
	for i in 12:
		await wait(0.25); face(dm.global_position + Vector3(0, 0.3, 0))
		if dm.global_position.distance_to(p.position) < 3.3: break
	await shot("24_demon_close"); await wait(1.6); ok("the demon hurts you outside", main.hp < h1)
	main.hp = 100; dm.shove(fwd * 14); await wait(0.6); face(dm.global_position); m.wait = {}; m.cast("ember", false, true); await wait(0.9); ok("Emberbolt hurts it", dm.hp < 60)
	p.position = main.home; await wait(0.4); main.hp = 90; dm.global_position = main.home + Vector3(0, 1.2, 7); await wait(3.5)
	ok("the demon stays out of the house", dm.global_position.distance_to(p.position) > 4 and main.hp >= 90 and main.safe)
	p.position = Vector3(c.x + 2.0, p.position.y, c.z - 0.6); dm.set_process(false); dm.position = Vector3(c.x + 2.5, main.land.y(c.x, c.z) + 1.35, c.z + 5.0); dm.rotation.y = 0; dm.head.rotation = Vector3(0, 0, 0.25); face(dm.position + Vector3(0, 0.3, 0)); await shot("25_waiting"); dm.set_process(true)
	dm.hurt(999); await wait(1.7); ok("it can die, and leaves ash", not dm.alive and main.drops.any(func(q): return q.k == "ash"))
	var bagged: int = main.count("wood"); main.damage(500); await until(func(): return main.passing.can_wake(), 9.0); main.key(keyed(KEY_E)); await until(func(): return main.mode == "play", 9.0); await wait(0.5); ok("death keeps everything, wakes at home", main.count("wood") == bagged and main.hp > 90 and p.position.distance_to(main.home) < 2)
func part_save() -> void:
	for id in Kit.ORDER: m.known[id] = 0; main.slots[Kit.ORDER.find(id)] = id
	await furnish()
	main.found = [0, 3]; main.notes.page(1).ink.append([1, PackedVector2Array([Vector2(3, 3), Vector2(90, 40)])])
	await at(c.x + 14, c.z + 12, c.x + 16, c.z + 18, main.land.y(c.x + 16, c.z + 18))
	for i in 4: m.wait = {}; m.cast("mold", false, true)
	main.player.position = main.home; main.mode = "play"
	# saving
	main.mode = "play"; main.save(); var np: int = b.pieces.size(); var nk: int = m.known.size(); var hh: float = main.land.y(c.x + 16, c.z + 18)
	main.start(-1); await wait(0.6)
	ok("save and load", main.build.pieces.size() == np and main.magic.known.size() == nk and main.found.size() == 2 and main.notes.page(1).ink.size() == 1 and absf(main.land.y(c.x + 16, c.z + 18) - hh) < 0.01 and main.build.things.size() == 7)
	main.clock = 0.5; await wait(0.3); ok("still safe after loading", main.safe)
func part_speed() -> void:
	await furnish()
	await at(c.x + 7, c.z + 10, c.x, c.z, main.land.y(c.x, c.z) + 2)
	DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_DISABLED); await wait(0.7)
	var f0 := Engine.get_frames_drawn(); await wait(3.0); print("speed ", (Engine.get_frames_drawn() - f0) / 3.0, " frames a second")
func ground(c: Vector3, o: Vector2) -> Vector3: return Vector3(c.x + o.x, main.land.y(c.x + o.x, c.z + o.y), c.z + o.y)
func click(p: Vector2) -> void: mouse(p, p)
func mouse(a: Vector2, z: Vector2) -> void:
	var e := InputEventMouseButton.new()
	e.button_index = MOUSE_BUTTON_LEFT; e.pressed = true; e.position = a; main._input(e)
	for i in range(1, 9):
		var v := InputEventMouseMotion.new()
		v.position = a.lerp(z, i / 8.0); main._input(v)
	e = InputEventMouseButton.new(); e.button_index = MOUSE_BUTTON_LEFT; e.position = z; main._input(e)

# ---------- played with real key and mouse events ----------
func tap(k: Key, hold := 0.06) -> void:
	press(k, true); await wait(hold); press(k, false); await wait(0.06)
func press(k: Key, down: bool) -> void:
	var e := InputEventKey.new()
	e.keycode = k; e.physical_keycode = k; e.pressed = down; Input.parse_input_event(e)
func button(down: bool, which := MOUSE_BUTTON_LEFT) -> void:
	var e := InputEventMouseButton.new()
	e.button_index = which; e.pressed = down; e.position = Vector2(640, 360); Input.parse_input_event(e)
func turn(d: Vector2, steps := 1) -> void: # radians
	for i in steps:
		var e := InputEventMouseMotion.new()
		e.relative = d / steps / 0.0024; e.position = Vector2(640, 360); Input.parse_input_event(e); await get_tree().process_frame
func part_hand() -> void:
	var tr := prop(["pine", "oak"])
	await bump(tr); main.robot = false
	button(true); await wait(2.7); button(false); ok("holding the button chops a tree down", tr.gone >= 0); await wait(2.2)
	var got: int = main.count("wood"); print("wood in the bag: ", got); main.bag["wood"] = 70; main.bag["stone"] = 30
	c = Vector3(-14, 0, 16)
	for d in main.nature.near(c, 9): main.nature.take(d, 0)
	main.player.position = Vector3(c.x, main.land.y(c.x, c.z) + 0.1, c.z); await wait(0.2)
	await tap(KEY_B); await tap(KEY_1); ok("B then 1 picks Draw Walls", main.building and main.tool == 0)
	if main.tool == 0: await turn(Vector2(0, main.player.pitch + 0.46), 4)
	await wait(0.1); button(true); await wait(0.1); await turn(Vector2(TAU * 0.5, 0), 50); await shot("30_hand_draw"); await turn(Vector2(TAU * 0.485, 0), 50); button(false); await wait(0.3)
	ok("turning round while holding draws a house around you", b.rooms.size() == 1)
	await tap(KEY_3); await turn(Vector2(0, -0.42), 4); button(true); await wait(0.1); await turn(Vector2(0, -0.3), 10); await wait(0.1); button(false); await wait(0.3); ok("3 and a hold makes the roof", b.rooms.size() == 1 and b.rooms[0].roof)
	await tap(KEY_4); button(true); button(false); await wait(0.3); ok("4 and a click makes a door", b.pieces.any(func(p): return p.kind == "door"))
	ok("wood was spent", main.count("wood") < 70); await tap(KEY_B); await wait(0.4); ok("it counts as a house", main.safe); await shot("31_hand_house")
	var dr: Dictionary = b.pieces.filter(func(p): return p.kind == "door")[0]
	face((dr.a[0] + dr.a[2]) / 2.0); press(KEY_W, true); await wait(0.45); press(KEY_W, false); await wait(0.25); print("door from here: ", ((dr.a[0] + dr.a[2]) / 2.0).distance_to(main.player.position), " offers ", main.target.get("say", "nothing")); await tap(KEY_E); await wait(0.6); await shot("32_hand_door"); ok("E opens the door", dr.open)
	press(KEY_W, true); await wait(1.5); press(KEY_W, false); await wait(0.3); ok("E opens it and W walks out", not main.safe)
	await tap(KEY_TAB); ok("Tab opens the satchel", main.mode == "panel"); await tap(KEY_TAB); await tap(KEY_N); ok("N opens the notes", main.mode == "notes"); await tap(KEY_ESCAPE); await tap(KEY_ESCAPE); ok("Esc opens the menu", main.mode == "menu"); await tap(KEY_ESCAPE); ok("and closes it", main.mode == "play")
	var y0: float = main.player.position.y; press(KEY_SPACE, true); await wait(0.25); press(KEY_SPACE, false); ok("Space jumps", main.player.position.y > y0 + 0.4)
	main.clock = 0.9; main.demon.next = 0.2; await wait(1.0); ok("a demon comes by itself at night", main.demon.alive)
	var d0: float = main.demon.global_position.distance_to(main.player.position); await wait(3.0); ok("and drifts towards you", main.demon.global_position.distance_to(main.player.position) < d0 - 4)
	main.clock = 0.4; await wait(2.0); ok("and is gone by day", not main.demon.alive)

# ---------- the creator, driven with mouse events ----------
func tapon(id: String) -> void:
	await get_tree().process_frame; await get_tree().process_frame
	var h: Array = main.hud.hots.filter(func(q): return q[0] == id)
	if h.is_empty(): ok("button " + id, false); return
	click(h[-1][1].get_center() if h[-1][1] is Rect2 else h[-1][1]); await get_tree().process_frame
func part_wizard() -> void:
	main.robot = false
	main.open_wizard(true); await wait(0.5); await shot("40_face")
	for p in ["eyes", "mouth", "hair", "beard", "hat", "body"]: await tapon("z_page_" + p); await wait(0.45); await shot("41_" + p)
	await tapon("z_pick_cut_1"); ok("clicking a choice changes the wizard", main.look.cut == 1)
	var sl: Array = main.hud.hots.filter(func(q): return q[0] == "z_slide_tall" and q[1] is Rect2)[0]
	mouse(sl[1].position + Vector2(20, 14), sl[1].end - Vector2(12, 14)); ok("sliders drag", main.look.tall > 0.9); main.look.tall = 0.5
	await tapon("z_page_paint"); await wait(0.5)
	var mid := Vector2(370, 400)
	await tapon("z_ink_4"); mouse(mid + Vector2(-60, 0), mid + Vector2(60, 40)); await tapon("z_stamp_s_c_energy"); click(mid + Vector2(-10, -70)); await wait(0.2)
	var dots := 0
	for y in 96:
		for x in 160: dots += int(main.salon.img.get_pixel(x, y).a > 0.5)
	ok("you can draw on the robe", dots > 60); await shot("42_paint")
	await tapon("z_undo"); await tapon("z_undo"); ok("undo cleans it", main.salon.img.is_invisible()); mouse(mid + Vector2(-60, 0), mid + Vector2(60, 40))
	await tapon("z_page_staff"); await wait(0.6); await shot("43_staff"); await tapon("z_pick_head_1"); await tapon("z_pick_shaft_2"); await wait(0.2); await shot("44_crook")
	await tapon("z_name_staff")
	for ch in "Gerald":
		var e := InputEventKey.new()
		e.pressed = true; e.unicode = ch.unicode_at(0); Input.parse_input_event(e)
	await wait(0.1); ok("the staff takes a name", main.look.staff.name == "Gerald")
	await tapon("z_page_parts"); await wait(0.4); await shot("45_no_parts")
	for k in Nature.FINDS: main.bag[k] = 2
	await wait(0.4)
	var n := 0
	for k in Nature.FINDS:
		var h: float = -0.75 + n * 0.1
		await tapon("z_add_" + k)
		var at: Vector3 = main.salon.bench.to_global(Staffs.mid(main.look.staff, h))
		var p: Vector2 = main.cine.unproject_position(at) / Vector2(main.view.size) * main.hud.size
		if p.y < 700: click(p + Vector2(4 if n % 2 else -4, 0))
		n += 1; main.salon.adding = ""; await wait(0.06)
	print("parts attached: ", main.look.staff.parts.size()); ok("parts attach where you click", main.look.staff.parts.size() >= 8); await wait(0.2); await shot("46_parts")
	var had: int = main.look.staff.parts.size()
	var pk: String = main.look.staff.parts[main.salon.part].k
	await tapon("z_part_more"); await tapon("z_part_off"); ok("and come off again, back into the bag", main.look.staff.parts.size() == had - 1 and main.count(pk) == 2)
	await tapon("z_page_energy"); await wait(0.4); await tapon("z_energy_cinder"); await wait(0.3); ok("energy is chosen", main.look.staff.energy == "cinder"); await shot("47_energy")
	await tapon("z_page_body"); await tapon("z_done"); await wait(0.5); ok("Begin starts the game", main.mode == "play" and main.made); await shot("48_in_hand")
	m.known = {"ember": 0, "regrow": 0}; m.used("ember"); m.used("regrow"); ok("Cinder is quicker with fire, slower with Regrow", m.wait.ember < 0.9 and m.wait.regrow > 8.0 and m.power("ember") == 2)
	await tap(KEY_C); ok("C opens it again", main.mode == "wizard"); await tap(KEY_ESCAPE); ok("Esc closes it", main.mode == "play")
	var mine: String = str(main.look); main.save(); main.start(-1); await wait(0.4); ok("your wizard, robe and staff are saved", str(main.look) == mine and not main.robe.is_invisible())
	var fd: Array = main.nature.all.filter(func(d): return d.k == "feather"); print("parts hidden on the island: ", main.nature.all.filter(func(d): return Nature.FINDS.has(d.k)).size())
	main.robot = true; await bump(fd[0]); main.player.position = main.player.position.lerp(fd[0].p, 0.2); await wait(0.2); face(fd[0].p + Vector3(0, 0.4, 0)); main.seek(); await shot("49_find"); var c0: int = main.count("feather"); main.interact(); ok("parts can be found and picked up", main.count("feather") == c0 + 1); main.robot = false
	main.open_wizard(); main.salon.click("z_page_body", Vector2.ZERO); seed(4)
	for i in 12: main.look = Wizard.roll(main.look); main.salon.stale = true; main.salon.spin = 0.35; await wait(0.12); await shot("5%s_roll" % char(97 + i))
	main.salon.spin = PI; await wait(0.3); await shot("5z_back")
func part_new() -> void: # the title screen, clicked
	main.start(5, true); await wait(0.3); await tapon("new"); await wait(0.5); ok("New world opens the creator", main.mode == "wizard" and main.salon.first)
	await tapon("z_done"); await wait(0.4); ok("Begin drops you into the world", main.mode == "play")
func first(k: String) -> Beast: return main.herd.all.filter(func(q): return q.kind == k and q.alive and not q.tame)[0]
func open_field() -> Vector3: # a clear flat spot
	var best := 99.0
	var at_ := Vector3.ZERO
	for x in range(-90, 91, 5):
		for z in range(-90, 91, 5):
			if Vector2(x, z).length() < 14 or main.land.y(x, z) < 1.6 or Vector2(x, z).distance_to(Land.RUIN) < 24: continue
			var s := 0.0
			for o in [Vector2(6, 0), Vector2(-6, 0), Vector2(0, 6), Vector2(0, -6)]: s += absf(main.land.y(x + o.x, z + o.y) - main.land.y(x, z))
			for d in main.nature.near(Vector3(x, 0, z), 10): s += 0.6 if d.gone < 0 and Nature.HP.has(d.k) else 0.0
			if s < best: best = s; at_ = Vector3(x, main.land.y(x, z), z)
	for d in main.nature.near(at_, 11):
		if d.gone < 0 and Nature.HP.has(d.k): main.nature.take(d, 0)
	return at_
func part_zoo() -> void: # portraits, everyone holding still
	main.clock = 0.45; var o := open_field(); main.demon.next = 999
	for b_ in main.herd.all: b_.set_process(false); b_.position.y = -50
	var pose := func(k: String, n: int, off: Vector3, yaw: float) -> Beast:
		var q: Beast = main.herd.all.filter(func(z): return z.kind == k)[n]
		var g := o + off; q.position = Vector3(g.x, main.land.y(g.x, g.z) + off.y, g.z); q.rotation.y = yaw; q.visible = true; return q
	var hk := []
	for i in 4:
		var q: Beast = pose.call("goohawk", i, Vector3(-1.35 + i * 0.9, 0, 0), PI + 0.45 - i * 0.1); hk.append(q)
		for k in 2: q.limbs[k].rotation = Vector3(-0.42, 0, (1.0 if k else -1.0) * -1.36); q.limbs[k].scale = Vector3.ONE * 0.72; q.limbs[k].position.x = (1.0 if k else -1.0) * 0.2
	print("goohawk colours ", hk.map(func(q): return q.v))
	await at(o.x, o.z + 2.6, o.x, o.z, o.y + 0.6); await shot("80_goohawks")
	for k in 2: hk[1].limbs[k].rotation = Vector3.ZERO; hk[1].limbs[k].scale = Vector3.ONE
	hk[1].body.rotation.x = -0.75; hk[1].position.y += 1.2; await shot("80b_fly")
	for q in hk: q.position.y = -50
	for i in 3: pose.call("thig", i, Vector3(-1.6 + i * 1.6, 0, -0.4 * (i % 2)), [PI + 0.7, PI * 0.55, 0.4][i])
	await at(o.x, o.z + 3.2, o.x, o.z, o.y + 0.5); await shot("81_thigs")
	for i in 3: main.herd.all.filter(func(z): return z.kind == "thig")[i].position.y = -50
	for i in 5: pose.call("fairy", i, Vector3(-0.9 + i * 0.45, 1.5 + 0.15 * (i % 2), 0), PI + 0.3 - i * 0.15)
	await at(o.x, o.z + 1.6, o.x, o.z, o.y + 1.55); await shot("82_fairies")
	for i in 5: main.herd.all.filter(func(z): return z.kind == "fairy")[i].position.y = -50
	var bf: Beast = pose.call("bigfoot", 0, Vector3.ZERO, PI + 0.35); await at(o.x, o.z + 4.4, o.x, o.z, o.y + 1.6); await shot("83_bigfoot"); await at(o.x, o.z + 2.4, o.x, o.z, o.y + 2.2); await shot("83b_face"); bf.position.y = -50
	var ap := prop(["blueapple"]); await at(ap.p.x + 5, ap.p.z + 4, ap.p.x, ap.p.z, ap.p.y + 2.4); await shot("84_blueapple")
	var sb := prop(["shadowbush"]); await at(sb.p.x + 1.6, sb.p.z + 1.3, sb.p.x, sb.p.z, sb.p.y + 0.5); await shot("85_shadow_day"); main.clock = 0.95; await wait(0.2); m.cast("glow", false, true); m.known["glow"] = 0; m.cast("glow", true, true); await wait(0.4); await shot("86_shadow_night")
	# every new thing you can make and set down
	main.clock = 0.7; var i := 0
	for k in ["bench", "stoneseat", "statue", "bed", "bluerug", "barrel", "perch", "glowjar", "firebowl", "moonlamp", "redtorch", "bluetorch"]:
		var g := o + Vector3((i % 6 - 2.5) * 1.9, 0, -(i / 6) * 2.4); b.add_thing(k, Vector3(g.x, main.land.y(g.x, g.z), g.z), 0.3); i += 1
	await at(o.x, o.z + 5.0, o.x, o.z - 1.0, o.y + 0.5); await shot("87_things")
func part_beasts() -> void:
	var p: Player = main.player
	main.clock = 0.4; var o := open_field(); print("field ", o)
	# plants
	var ap := prop(["blueapple"]); var ax := Vector3(cos(ap.rot + 2), 0, sin(ap.rot + 2)) * 2.3
	await at(ap.p.x + ax.x, ap.p.z + ax.z, ap.p.x, ap.p.z, ap.p.y + 1.9); main.seek(); ok("a tree offers blueapples", main.target.get("say", "") == "Pick blueapples"); main.interact()
	ok("three blueapples, and the tree stays", main.count("blueapple") == 3 and ap.gone < 0 and ap.picked >= 0); main.seek(); ok("it is bare for now", main.target.get("say", "") != "Pick blueapples")
	main.days += 2; main.nature_returns(); ok("two days later they are back", ap.picked < 0)
	var sb := prop(["shadowbush"]); await bump(sb); main.seek()
	for q in 3:
		if sb.gone < 0 and main.target: main.interact(); main.seek()
	ok("shadowberries can be picked", main.count("shadowberry") == 2)
	# Thigs
	var th := first("thig"); th.position = o; th.home = o; th.goal = o; th.think = 9; await at(o.x, o.z + 5, o.x, o.z, o.y + 0.5)
	main.act(true, false); ok("too far to whack", th.hp == main.pals.top(th)); await at(o.x, o.z + 2.2, o.x, o.z, o.y + 0.5); main.whack = 0; main.act(true, false); ok("whacking a Thig makes it angry", th.hp < main.pals.top(th) and th.mood == "angry")
	var h0: float = main.hp; p.position = Vector3(o.x, o.y + 0.2, o.z + 7); await wait(1.8); ok("it charges and hurts", main.hp < h0); await shot("88_thig")
	m.known["split"] = 0; m.wait = {}; th.push = Vector3.ZERO
	for i in 9:
		if not th.alive: break
		face(th.mid()); m.wait = {}; main.hp = 100; m.cast("split", false, true); await wait(0.12)
	kill_(th); ok("a Thig can be beaten and drops thorns", not th.alive and main.drops.any(func(q): return q.k == "thorn"))
	for z in main.herd.all:
		if z.kind == "thig": z.mood = "calm"; z.mood_t = 0
	# fairies
	main.hp = 100; main.fighting = 0; p.velocity = Vector3.ZERO; await at(o.x, o.z + 5, o.x, o.z, o.y + 1.6); var fy := first("fairy"); fy.position = o + Vector3(0, 1.6, 0); fy.home = fy.position; await wait(2.5); ok("a calm fairy never shoots", main.herd.shots.is_empty() and main.hp >= 99)
	fy.hurt(4); await wait(1.2); await shot("89_fairy"); await wait(4.0); ok("an angry one shoots sparks that sting", main.hp < 100)
	fy.mood = "calm"; fy.mood_t = 0; for s in main.herd.shots: s.t = 0.0
	# Bigfoot
	await wait(0.2); var bf := first("bigfoot"); var far := 0.0
	for i in 24: # somewhere he can be seen from
		var q := o + Vector3(26, 0, 0).rotated(Vector3.UP, TAU * i / 24.0); q.y = main.land.y(q.x, q.z)
		if q.y > 1.0 and main.ray(o + Vector3(0, 1.6, 0), q + Vector3(0, 1.0, 0), 1 | 2).is_empty(): far = TAU * i / 24.0; break
	var bp := o + Vector3(26, 0, 0).rotated(Vector3.UP, far)
	bf.position = Vector3(bp.x, main.land.y(bp.x, bp.z), bp.z); bf.mood = "calm"; bf.stare = 1; bf.home = bf.position; await at(o.x, o.z, bp.x, bp.z); var was: Vector3 = bf.position; await wait(1.2)
	face(bf.mid()); print("he is at ", bf.position, " seen: ", main.ray(p.cam.global_position, bf.mid(), 1 | 2).is_empty(), " drawn ", bf.visible); ok("Bigfoot stands and watches from far off", bf.position.distance_to(was) < 0.6); await shot("90_far")
	var cl := bp.lerp(o, 0.42); await at(cl.x, cl.z, bp.x, bp.z); var d0: float = bf.position.distance_to(p.position); await wait(0.6); face(bf.mid()); await shot("91_going"); await wait(2.4); print("got away ", d0, " to ", bf.position.distance_to(p.position), " prints ", main.herd.prints.size())
	ok("and leaves when you come close", bf.position.distance_to(p.position) > d0 + 6); ok("leaving footprints", main.herd.prints.size() > 3)
	main.boost = "shade"; main.boost_t = 20; bf.mood = "calm"; bf.mood_t = 0; bf.position = Vector3(o.x, o.y, o.z); bf.think = 9; bf.goal = bf.position; await at(o.x, o.z + 6, o.x, o.z); await wait(1.0); ok("shadowberries let you get close", bf.mood == "calm" and bf.position.distance_to(p.position) < 9); await shot("92_close")
	main.boost = ""; main.hp = 100; bf.hurt(5); await wait(2.2); ok("hitting Bigfoot is a mistake", main.hp < 100); bf.hurt(900); ok("but nobody ever catches Bigfoot", bf.alive and bf.mood == "flee")
	# everyone minds their own business for a while
	main.hp = 100; p.position = Vector3(o.x, o.y + 0.2, o.z); Engine.time_scale = 6.0; await wait(60.0); Engine.time_scale = 1.0
	var lost: Array = main.herd.all.filter(func(z): return z.alive and (main.land.y(z.position.x, z.position.z) < 0.3 and z.kind in ["thig", "bigfoot"] or z.position.y < main.land.y(z.position.x, z.position.z) - 0.6 or not z.position.is_finite()))
	ok("after a minute nobody is drowned, buried or lost", lost.is_empty()); print(lost.map(func(z): return [z.kind, z.position]))
func part_tame() -> void:
	var p: Player = main.player
	main.clock = 0.4; var o := open_field(); var hk := first("goohawk"); print("colour ", hk.v)
	hk.home = o; hk.position = o + Vector3(0, 0, -9); hk.perched = hk.position; hk.think = 60; hk.flying = false; await at(o.x, o.z + 4, o.x, o.z - 9, o.y + 0.5)
	main.bag["blueapple"] = 5; main.hand = "blueapple"; hk.think = 0; await wait(4.5); print("came to ", hk.position.distance_to(p.position)); ok("holding a blueapple brings it over", hk.position.distance_to(p.position) < 3.2); face(hk.mid()); await wait(0.2); await shot("93_offer")
	face(hk.mid()); main.seek(); ok("E offers a blueapple", main.target.get("say", "") == "Give a blueapple")
	for i in 3: face(hk.mid()); main.seek(); main.interact(); await wait(1.6)
	ok("three blueapples and it is yours", hk.tame and main.count("blueapple") == 2); await wait(0.9); ok("you are asked for a name", main.mode == "name")
	for ch in "Gloop":
		var e := InputEventKey.new()
		e.pressed = true; e.unicode = ch.unicode_at(0); Input.parse_input_event(e)
	await wait(0.2); await shot("94_name"); await tapon("named"); ok("it keeps the name", hk.called == "Gloop" and main.mode == "play")
	main.hand = ""; await wait(0.3); await shot("95_talk"); p.position += Vector3(14, 0, 10); p.position.y = main.land.y(p.position.x, p.position.z) + 0.1; await wait(4.0); print("follows at ", hk.position.distance_to(p.position)); ok("it follows you", hk.position.distance_to(p.position) < 5.5)
	p.position = Vector3(o.x, o.y + 0.1, o.z); await wait(3.5); face(hk.mid()); await wait(0.1); main.seek(); ok("E tells it to stay", main.target.get("say", "").begins_with("Stay")); await shot("96_landed")
	var pr: Dictionary = b.add_thing("perch", floor_(hk.position + Vector3(2, 0, -1)), 0.0); main.interact(); await wait(3.5); ok("it sits on the perch", hk.stay and hk.position.distance_to(pr.p + Vector3(0, 1.26, 0)) < 0.5); face(hk.mid()); await shot("97_perch")
	p.position += Vector3(12, 0.5, 0); await wait(1.5); ok("and stays there", hk.position.distance_to(pr.p) < 2); p.position = Vector3(o.x, o.y + 0.1, o.z); await wait(0.3)
	hk.order(); m.known["glow"] = 0; hk.echo_id = ""
	for i in 40: hk.echo_t = 0; hk.hear("glow")
	ok("it repeats your spells", hk.echo_id == "glow"); hk.talk = 50; hk.echo_t = 0.05; await wait(0.2); ok("in English", main.hud.speech == "Glow!")
	main.clock = 0.9; main.demon.rise(p.position + Vector3(3, 2.5, -9)); await wait(0.6); ok("it warns you about the demon", main.hud.speech == "Red thing! Red thing!"); face(main.demon.global_position); await wait(1.2); await shot("98_spit"); await wait(2.0); ok("and spits goo at it", main.demon.hp < 60)
	main.demon.alive = false; main.demon.visible = false; main.clock = 0.4; main.hp = 100; hk.hurt(99); ok("you cannot hurt your own", hk.alive)
	hk.gift = 0.1; main.fighting = 0
	for i in 40:
		if hk.gift < 1: await wait(0.25)
	ok("it brings you things", hk.gift > 1)
	main.save(); main.start(-1); await wait(0.6); var again: Array = main.herd.all.filter(func(z): return z.tame); ok("it is still yours after saving", again.size() == 1 and again[0].called == "Gloop" and again[0].v == hk_v(again[0])); ok("and there are still eight Goohawks", main.herd.all.filter(func(z): return z.kind == "goohawk").size() == 8)
func hk_v(z: Beast) -> int: return z.v
func floor_(q: Vector3) -> Vector3: return Vector3(q.x, main.land.y(q.x, q.z), q.z)
func part_mine() -> void: # JC's world as it is now. Give a COPY with --save=
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--save="): DirAccess.copy_absolute(a.trim_prefix("--save="), ProjectSettings.globalize_path(main.file))
	main.start(-1); await wait(0.8); b = main.build
	print("day ", main.days, " pieces ", b.pieces.size(), " rooms ", b.rooms.size(), " things ", b.things.map(func(t): return t.kind), " bag ", main.bag, " found ", main.found, " spells ", main.magic.known.keys()); await shot("100_mine")
	var inside: Array = main.nature.all.filter(func(d): return d.gone < 0 and d.k in ["blueapple", "shadowbush"] and b.room_at(d.p) >= 0); ok("no new plant grows in the house", inside.is_empty())
	var near: Array = main.nature.all.filter(func(d): return d.k == "blueapple" and d.gone < 0).map(func(d): return d.p.distance_to(main.player.position)); near.sort(); print("nearest blueapple trees ", near.slice(0, 3))
	var bits: int = b.pieces.size(); var had: Dictionary = main.bag.duplicate(); main.mode = "play"; main.save(); main.start(-1); await wait(0.6); print("again: ", main.build.pieces.size(), " of ", bits, ", beasts ", main.herd.all.size(), ", bag changes ", had.keys().filter(func(k): return had[k] != main.bag.get(k, 0)), main.bag.keys().filter(func(k): return not had.has(k)), " drops ", main.drops.size()); ok("it saves and loads again", main.build.pieces.size() == bits and main.bag == had and main.herd.all.size() >= 20)
	ok("still an island", not main.land.bio.open and main.land.y(176, 0) < -8 and main.land.y(0, -177) < -8)
	var round_ := {}; var dry := Vector2.INF
	for i in 60:
		var v := Vector2.from_angle(i * TAU / 60) * 300; var k: int = main.land.biome(v.x, v.y); round_[Biomes.NAMES[k]] = round_.get(Biomes.NAMES[k], 0) + 1
		if dry == Vector2.INF and main.land.y(v.x, v.y) > 2 and k != 0: dry = v
	print("across the water: ", round_); ok("there is new land across the water", dry != Vector2.INF)
	var swim := 0
	for i in range(150, 300, 2): swim += 2 if main.land.y(dry.normalized().x * i, dry.normalized().y * i) < 0 else 0
	print("swim: ", swim, " m"); var home_: Vector3 = main.player.position
	await at(dry.normalized().x * 150, dry.normalized().y * 150, dry.x, dry.y, 6); await wait(1.0); await shot("102_shore")
	await main.travel(Vector3(dry.x, main.land.y(dry.x, dry.y), dry.y)); await wait(1.2); face(Vector3(dry.x * 1.2, main.land.y(dry.x, dry.y) + 3, dry.y * 1.2)); await wait(0.2); await shot("103_newland"); ok("and things grow there", main.nature.near(main.player.position, 40).size() > 10); await main.travel(home_)
	for q in [Vector3(9, 0, 9), Vector3(-9, 0, 9)]: await at(q.x, q.z, 0, 0); await shot("101_mine" + ("a" if q.x > 0 else "b"))
func part_finish() -> void: # run out of wood half way round, then come back and close the room
	c = Vector3(-14, 0, 16)
	for d in main.nature.near(c, 12): main.nature.take(d, 0)
	main.bag["wood"] = 14; main.set_build(true); await at(c.x, c.z + 9, c.x, c.z)
	var loop := [Vector2(-3.4, -2.6), Vector2(3.5, -2.5), Vector2(3.4, 2.7), Vector2(-3.5, 2.6)]
	b.start_wall(ground(c, loop[0]))
	for i in 3:
		for k in range(1, 15): b.more_wall(ground(c, loop[i].lerp(loop[i + 1], k / 14.0)), 0.05)
	await shot("60_running_out"); b.end_wall(); ok("running out leaves a half-built wall", b.rooms.size() == 0 and b.pieces.size() > 3)
	main.bag["wood"] = 60; b.web = b.corners(); var ends: Array = b.loose(); ok("it has two loose ends", ends.size() == 2); await shot("61_loose_ends")
	var from: Vector3 = ends[0] if ends[0].distance_to(ground(c, loop[0])) > 1.5 else ends[1]
	b.start_wall(from + Vector3(0.7, 0, 0.5))
	for q in [loop[2], loop[3], loop[0]]:
		var s: Vector3 = b.path[-1]
		for k in range(1, 15): b.more_wall(s.lerp(ground(c, q), k / 14.0), 0.05)
	await shot("62_closing"); b.end_wall(); ok("carrying on closes the room", b.rooms.size() == 1 and b.pieces.any(func(p): return p.kind == "floor")); print("corners: ", b.rooms[0].top.size() if b.rooms else 0)
	b.start_roof(Vector3(c.x, b.rooms[0].top[0].y, c.z)); b.end_roof(); ok("and takes a roof", b.rooms[0].roof)
	# a lean-to that borrows a wall
	var t: PackedVector3Array = b.rooms[0].top
	var u := (t[1] - t[0]).normalized() * 3.5
	var out := Vector3(-u.z, 0, u.x)
	if Geometry2D.is_point_in_polygon(Vector2(t[0].x + out.x * 0.1 + u.x * 0.1, t[0].z + out.z * 0.1 + u.z * 0.1), PackedVector2Array(Array(t).map(func(q): return Vector2(q.x, q.z)))): out = -out
	for d in main.nature.near(t[0], 12): main.nature.take(d, 0)
	b.start_wall(t[0])
	for leg in [t[0] + out, t[1] + out, t[1]]:
		var s: Vector3 = b.path[-1]
		for k in range(1, 15): b.more_wall(s.lerp(leg, k / 14.0), 0.05)
	b.end_wall(); ok("a second room can borrow a wall", b.rooms.size() == 2); main.set_build(false); await at(c.x + 7, c.z + 11, c.x, c.z, main.land.y(c.x, c.z) + 2); await shot("63_finished")
func part_old() -> void: # a world saved before the creator existed. Give a COPY with --save=
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--save="): DirAccess.copy_absolute(a.trim_prefix("--save="), ProjectSettings.globalize_path(main.file))
	main.start(-1, true); await wait(0.4); await tapon("continue"); await wait(0.4); ok("Continue on an older world asks who you are", main.mode == "wizard" and main.salon.first)
	await tapon("z_done"); await wait(0.3); ok("then puts you back in it", main.mode == "play" and main.made)
	DirAccess.remove_absolute(main.file)
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--save="): DirAccess.copy_absolute(a.trim_prefix("--save="), ProjectSettings.globalize_path(main.file))
	main.start(-1); await wait(0.6); b = main.build; m = main.magic
	ok("the old world loads", b.pieces.size() == 27 and main.count("wood") == 58 and not main.made); await shot("70_old")
	main.set_build(true); b.web = b.corners(); var e: Array = b.loose(); ok("its wall has two loose ends", e.size() == 2)
	if e.size() < 2: return
	await at(-3, 5, e[0].x, e[0].z); await shot("71_old_ends"); b.start_wall(e[0])
	for leg in [Vector3(5.5, 0, -2.5), e[1]]: # round the outside of the fire
		var s: Vector3 = b.path[-1]
		for k in range(1, 20): b.more_wall(s.lerp(leg, k / 19.0), 0.05)
	b.end_wall(); ok("one more stretch makes it a room", b.rooms.size() == 1); print("wood left ", main.count("wood"))
	ok("the crash fire is not buried", main.nature.fire_at.y > b.rooms[0].top[0].y - b.HIGH - 0.1); await at(-3, 6, 1.6, -2.2); await shot("72_old_floor")
	main.bag["wood"] = 200; b.start_roof(b.rooms[0].top[0]); b.roofing.pitch = 3.0; b.end_roof()
	main.set_build(false); await at(-2, 3, 1.6, -2.2); await wait(0.4); ok("with a roof it is a safe house", main.safe); await shot("73_old_inside"); await at(-17, 19, -2, 4, 8); await shot("74_old_roof")
	main.save(); main.start(-1); await wait(0.5); ok("and it still is after saving", main.build.rooms.size() == 1 and main.nature.fire_at.y > main.build.rooms[0].top[0].y - b.HIGH - 0.1)

# ---------- the endless world ----------
func part_map2() -> void: await part_map()
func part_map3() -> void: await part_map()
func part_map() -> void: # a picture of 4 km of world, and how much of it is what
	var bio: Biomes = main.land.bio
	var cols := ["ffffff", "ffe28a", "6b6b3a", "1e8a2e", "b8e05a", "8a3b22", "b060ff", "7a4a20", "dff0ff", "9fd8ff", "3a7cff", "2e5a2a", "7fd0c0", "12306a", "20c8c8"]
	for s in [{"map": 77, "map2": 5, "map3": 901}[part]]:
		bio = Biomes.new(); bio.setup(s, true)
		var img := Image.create_empty(200, 200, false, Image.FORMAT_RGB8)
		var tally := {}; var nearest := {}
		for j in 200:
			for i in 200:
				var x := (i - 100) * 20.0; var z := (j - 100) * 20.0
				var q := bio.sample(x, z, bio.around(x, z)); var k: int = q[3]
				tally[k] = tally.get(k, 0) + 1; nearest[k] = minf(nearest.get(k, 1e9), Vector2(x, z).length())
				img.set_pixel(i, j, (Color(cols[k]) if k < cols.size() else Color("e8c070")) * (0.55 if q[0] < 0 and not k in [9, 10, 13, 14] else clampf(0.8 + q[0] * 0.012, 0.6, 1.1)))
		img.resize(800, 800, Image.INTERPOLATE_NEAREST); img.save_png("%s/map_%d.png" % [dir, s])
		var line := ""
		for k in Biomes.NAMES.size(): line += "%s %d%% (%d m)  " % [Biomes.NAMES[k], roundi(tally.get(k, 0) / 400.0), nearest.get(k, -1)]
		print("seed ", s, ": ", line); ok("every biome is within 2 km, seed %d" % s, tally.size() == Biomes.NAMES.size())
		var runs := {} # walk straight lines and time each crossing
		for line2 in 24:
			var was := -1; var from := 0.0; var a := line2 * 0.7
			for i in 700:
				var x := cos(a) * (i - 350) * 10.0 + line2 * 90 - 1000; var z := sin(a) * (i - 350) * 10.0 + line2 * 70
				var k: int = bio.sample(x, z, bio.around(x, z))[3]
				if k != was:
					if was > 0 and from > 0: runs.get_or_add(was, []).append((i - from) * 10.0)
					was = k; from = i
		var all := []
		for k in runs: all.append_array(runs[k])
		all.sort(); var land := []
		for k in runs:
			if k < 13: land.append_array(runs[k])
		land.sort()
		print("crossings, metres: middle %d, a tenth are under %d, a tenth are over %d, longest on land %d, at sea %d" % [all[all.size() / 2], all[all.size() / 10], all[all.size() * 9 / 10], land[-1], all[-1]]); ok("no land takes ages to cross", land[-1] < 900)
		await wait(0.05)
func find_biome(k: int) -> Vector2: # the middle of the nearest patch
	var bio: Biomes = main.land.bio
	var best := Vector2.INF
	for r in range(1, 14):
		for i in range(-r, r + 1):
			for j in range(-r, r + 1):
				if maxi(absi(i), absi(j)) != r: continue
				var q := bio.cell(Vector2i(i, j))
				if q[1] == k and q[0].length() > 260 and (best == Vector2.INF or q[0].length() < best.length()): best = q[0]
		if best != Vector2.INF: return best
	return best
func see_biome(k: int) -> void:
	var p := find_biome(k)
	if p == Vector2.INF: ok("found " + Biomes.NAMES[k], false); return
	main.roam.arrive(Vector3(p.x, 0, p.y))
	var best := p; var score := -1e9
	for i in 60: # a dry spot with a view
		var q := p + Vector2.from_angle(i * 2.4) * sqrt(i) * 7.0
		if main.land.biome(q.x, q.y) != k: continue
		var y: float = main.land.y(q.x, q.y)
		var s: float = -absf(y - 3.0) * 0.5 - i * 0.12 + main.land.slope(q.x, q.y) * 3 - 5.0 * main.nature.near(Vector3(q.x, 0, q.y), 3.5).filter(func(d): return Nature.big(d.k)).size()
		if y < 0.6: s -= 8
		if s > score: score = s; best = q
	main.player.position = Vector3(best.x, maxf(main.land.y(best.x, best.y), 0.0) + 0.2, best.y); main.player.velocity = Vector3.ZERO
	main.hud.fans.clear()
	await wait(1.6)
	var n := {}
	for d in main.nature.all:
		if d.i is Vector3i and main.land.biome(d.p.x, d.p.z) == k and d.gone < 0: n[d.k] = n.get(d.k, 0) + 1
	print(Biomes.NAMES[k], " at ", Vector2i(best), " grows ", n)
	ok("%s has its plants" % Biomes.NAMES[k], n.size() >= 2)
	ok("you stand on something in " + Biomes.NAMES[k], main.player.position.y > main.land.y(best.x, best.y) - 0.5 and main.player.position.y > -1.6)
	for i in 2:
		var a := i * 2.6 + k
		var o := best + Vector2.from_angle(a) * 20
		face(Vector3(o.x, main.player.position.y + 2.6, o.y)); await wait(0.25); await shot("b%02d_%s%s" % [k, Biomes.NAMES[k].to_lower().replace(" ", "_"), "ab"[i]])
func part_biomes1() -> void:
	main.clock = 0.45
	for k in range(1, 6): await see_biome(k)
func part_biomes2() -> void:
	main.clock = 0.45
	for k in range(6, 11): await see_biome(k)
func part_biomes3() -> void:
	main.clock = 0.45
	for k in range(11, 15): await see_biome(k)
	# down among the corals, with the water out of the way
	main.land.water.visible = false; var p := find_biome(Biomes.TROPIC); main.player.set_physics_process(false); main.player.position = Vector3(p.x, main.land.y(p.x, p.y) + 1.5, p.y); face(main.player.position + Vector3(8, 0.2, 5)); await wait(0.6); await shot("b14_corals")
	main.land.water.visible = true; main.player.set_physics_process(true)
func part_walk() -> void: # a long straight run, then very far away, then home again
	var pl: Player = main.player
	main.clock = 0.45; pl.set_physics_process(false)
	var a := [pl.position.x, pl.position.z]
	var slow := 0; var frames := 0; var worst := 0.0; var over := 0
	main.roam.worst = 0
	var t0 := Time.get_ticks_msec(); var holes := 0; var last := Time.get_ticks_usec()
	while Time.get_ticks_msec() - t0 < 22000: # 30 m a second, four times a sprint
		await get_tree().process_frame
		var now := Time.get_ticks_usec(); var dt := (now - last) / 1e6; last = now
		pl.position.x += 30.0 * dt; pl.position.z += 11.0 * dt; pl.position.y = maxf(main.land.y(pl.position.x, pl.position.z), 0) + 1.0; pl.yaw = -PI / 2 - 0.35; pl.rotation.y = pl.yaw
		if not main.land.chunks.has(Land.tile_of(pl.position.x, pl.position.z)): holes += 1
		frames += 1; worst = maxf(worst, dt); over += int(dt > 0.0334)
	print("ran %d m, %d frames, slowest %.1f ms, over 33 ms: %d, most time making land in one frame %.1f ms" % [Vector2(pl.position.x - a[0], pl.position.z - a[1]).length(), frames, worst * 1000, over, main.roam.worst / 1000.0])
	ok("there was always ground underfoot", holes == 0); ok("no long freezes", worst < 0.1 and over < 12)
	print("tiles %d, chunks %d, plants %d, nodes %d" % [main.land.tiles.size(), main.land.chunks.size(), main.nature.all.size(), get_tree().get_node_count()]); ok("far land is put away", main.land.tiles.size() <= 121 and main.land.chunks.size() < 81 + 122)
	# change something out here, leave, come back
	pl.set_physics_process(true); await wait(0.6)
	var tree := {}
	for d in main.nature.all:
		if d.i is Vector3i and d.gone < 0 and d.p.y > 1.0 and (not tree or d.p.distance_to(pl.position) < tree.p.distance_to(pl.position)): tree = d
	var id: Vector3i = tree.i; var spot: Vector3 = tree.p; print("took ", tree.k, " ", id); main.nature.take(tree, main.days)
	main.land.edit(spot, 5.0, func(_q: Vector2, was: float, _d: float) -> float: return was + 3.0); main.nature.reseat(spot, 6); main.land.flush(); var high: float = main.land.y(spot.x, spot.z)
	await main.travel(Vector3(0, main.land.y(0, 0), 0)); await wait(1.0); ok("that tile is gone while you are home", not main.land.tiles.has(Land.tile_of(spot.x, spot.z)))
	await main.travel(spot); await wait(1.0); var back: Array = main.nature.all.filter(func(d): return d.i is Vector3i and d.i == id)
	ok("changed land is still changed when you return", absf(main.land.y(spot.x, spot.z) - high) < 0.01); ok("what you took is still gone", back.size() == 1 and back[0].gone >= 0)
	main.mode = "play"; main.save(); main.start(-1); await wait(1.0); pl = main.player
	back = main.nature.all.filter(func(d): return d.i is Vector3i and d.i == id); print("saved: height ", main.land.y(spot.x, spot.z) - high, " found ", back.size(), " gone ", back.map(func(d): return d.gone), " off by ", pl.position - spot); ok("and after saving", absf(main.land.y(spot.x, spot.z) - high) < 0.01 and back.size() == 1 and back[0].gone >= 0 and pl.position.distance_to(spot) < 5)
	# a house out here
	main.nature.day = 0
	for far in [20000.0, 60000.0]:
		var p := Vector3(far, 0, far * 0.3)
		for i in 200:
			if main.land.y(p.x, p.z) > 2: break
			p.x += 25
		await main.travel(Vector3(p.x, main.land.y(p.x, p.z), p.z)); await wait(1.2); var s0: Vector3 = pl.position; main.robot_go = Vector2(0, -1); await wait(1.5); main.robot_go = Vector2.ZERO
		print("at %d km: %s, walked %.1f m" % [far / 1000, Biomes.NAMES[main.land.biome(pl.position.x, pl.position.z)], pl.position.distance_to(s0)]); await shot("far_%d" % (far / 1000)); ok("you can still walk %d km out" % (far / 1000), pl.position.distance_to(s0) > 2.0)

func part_fast() -> void: # frames a second in every biome
	DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_DISABLED); Engine.max_fps = 0; main.clock = 0.45
	for k in range(1, 15):
		var p := find_biome(k)
		if p == Vector2.INF: continue
		main.roam.arrive(Vector3(p.x, 0, p.y)); main.player.position = Vector3(p.x, maxf(main.land.y(p.x, p.y), 0) + 0.3, p.y); await wait(1.3)
		var f0 := Engine.get_frames_drawn(); await wait(1.2); var fps := (Engine.get_frames_drawn() - f0) / 1.2
		print("%s %d frames a second" % [Biomes.NAMES[k], fps]); ok("smooth in " + Biomes.NAMES[k], fps > 90)

func part_sea() -> void:
	main.clock = 0.45; await see_biome(Biomes.OCEAN); print("eye ", main.player.cam.global_position, " water ", main.land.water.position, " floor ", main.land.y(main.player.position.x, main.player.position.z), " chunks ", main.land.chunks.size(), " todo ", main.roam.todo.size())
	await shot("s_all"); main.land.water.visible = false; await shot("s_nowater"); main.land.water.visible = true
	for c in main.land.chunks: main.land.chunks[c][0].visible = false
	await shot("s_noland")
	main.nature.visible = false; await shot("s_noplants")

func part_fit() -> void: # every size against every shape: nothing may sink into anything
	seed(12); var deep := 0; var touch := 0; var n := 0
	for i in 160:
		var s := Staffs.blank(); s.shaft = i % 6; s.head = (i / 6) % 7; s.thick = [0.0, 0.5, 1.0][i % 3]; s.bend = randf(); s.size = randf()
		for k in 7: s.parts.append(Staffs.fresh(Staffs.PARTS.pick_random(), randf_range(-0.9, 0.6), randf() * TAU)); s.parts[-1].s = randf_range(0.6, 1.8); s.parts[-1].t += randf_range(-0.6, 0.6)
		Staffs.tidy(s)
		for p in s.parts:
			var t := Staffs.at(s, p); n += 1; var in_ := false
			for v in Staffs.cloud(p.k):
				var q := t * v; var m := Staffs.mid(s, q.y); if Vector2(q.x - m.x, q.z - m.z).length() < Staffs.girth(s, q.y, p.a) - 0.02: in_ = true
			deep += int(in_)
		for a in 7:
			for c2 in range(a + 1, 7): touch += int(Staffs.clash(Staffs.core(s, s.parts[a]), Staffs.core(s, s.parts[c2])))
	print("%d parts on 160 staffs: %d inside the wood, %d pairs still touching" % [n, deep, touch]); ok("parts stay out of the wood", deep <= n / 50); ok("parts stay out of each other", touch <= n / 50)
	main.open_wizard(); main.salon.set_process(false); main.salon.who.visible = false; main.hud.visible = false
	var o: Vector3 = main.salon.global_position + Vector3(0, 40, 0); var cam: Camera3D = main.cine
	var pic := Image.create_empty(160, 96, false, Image.FORMAT_RGBA8); var tx := ImageTexture.create_from_image(pic)
	for sheet in 3:
		var row := []
		for i in 6:
			var l := Wizard.blank(); var e := sheet * 6 + i
			l.headw = float(e % 2); l.headh = float((e / 2) % 2); l.build = [0.0, 1.0, 0.5][e % 3]; l.tall = [0.0, 1.0][(e / 3) % 2]; l.shape = float(e % 2); l.cut = e % 5; l.hat = (e + 1) % 7; l.hair = [3, 7, 1, 4, 5, 8, 2, 6, 0, 9][e % 10]; l.beard = [5, 0, 4, 6, 3, 0, 1][e % 7]; l.jaw = e % 4; l.glasses = e % 4; l.ears = e % 3; l.eye = e % 8; l.nose = e % 6; l.mouth = e % 8
			for k in ["eyes", "eyex", "noses", "mouths"]: l[k] = float((e + k.length()) % 2)
			for k in ["eyey", "nosey", "mouthy", "browy"]: l[k] = [0.0, 1.0, 0.5][(e + k.length()) % 3]
			l.robe = Wizard.CLOTH[e % 12]; l.trim = Wizard.CLOTH[(e + 5) % 12]; l.hatc = Wizard.CLOTH[(e + 3) % 12]
			l.staff.shaft = e % 6; l.staff.head = e % 7; l.staff.thick = [1.0, 0.0, 0.6][e % 3]; l.staff.size = float(e % 2); l.staff.bend = 0.7; l.staff.wood = Staffs.WOODS[e % 8]
			for k in 5: l.staff.parts.append(Staffs.fresh(Staffs.PARTS[(e * 5 + k) % 19], -0.7 + k * 0.24, 4.7 + k * 0.5))
			Staffs.tidy(l.staff)
			var w := Wizard.new(); main.salon.add_child(w); w.wear(l, tx); w.global_position = o + Vector3((i - 2.5) * 1.75, 0, 0); row.append(w)
			var st := Staffs.build(l.staff); w.add_child(st); st.position = Vector3(0, 6.0, 0)
		cam.current = true; cam.h_offset = 0; cam.fov = 40
		cam.global_position = o + Vector3(0, 1.15, -8.2); cam.rotation = Vector3(0, PI, 0); await wait(0.3); await shot("fit_%d_front" % sheet)
		for w in row: w.rotation.y = 1.9
		await wait(0.1); await shot("fit_%d_side" % sheet)
		for w in row: w.rotation.y = 0.0
		cam.global_position = o + Vector3(0, 6.1, -8.2); cam.fov = 40; await wait(0.1); await shot("fit_%d_staff" % sheet)
		for w in row: w.queue_free()

func part_worlds() -> void: # several saves side by side
	for i in main.WORLDS:
		for e in ["", ".old"]:
			if FileAccess.file_exists(main.slot_file(i) + e): DirAccess.remove_absolute(main.slot_file(i) + e)
	var first: String = main.slot_file(0)
	main.start(5, true); await wait(0.4); ok("no worlds yet", not main.has_save())
	await tapon("new"); await wait(0.3); main.look.name = "Ada"; main.finish_wizard(true); main.give("wood", 7); main.save(); ok("the first world keeps the old file name", main.file == first and main.has_save())
	await tap(KEY_ESCAPE); await wait(0.2); await shot("110_menu"); await tapon("to_title"); await wait(0.5); ok("you can go back to the title", main.mode == "title"); await shot("111_title")
	await tapon("new"); await wait(0.3); main.look.name = "Bo"; main.look.hatc = Wizard.CLOTH[2]; main.finish_wizard(true); main.give("stone", 3); main.days = 4; main.save()
	ok("a new world never replaces another", main.file != first and FileAccess.file_exists(first))
	main.to_title(); await wait(0.4); await tapon("worlds"); await wait(0.3); await shot("112_worlds"); ok("both are listed", main.shelf.size() == 2)
	for i in 2:
		if main.shelf[i].name == "Ada": await tapon("w_open_%d" % i); break
	await wait(0.4); ok("opening one brings back its own things", main.look.name == "Ada" and main.count("wood") == 7 and main.count("stone") == 0 and main.mode == "play")
	main.to_title(); await wait(0.4); await tapon("worlds")
	for i in 2:
		if main.shelf[i].name == "Bo": await tapon("w_bin_%d" % i); await wait(0.2); await shot("113_sure"); ok("one click never deletes", main.shelf.size() == 2); await tapon("w_bin_%d" % i); break
	ok("two clicks throw it away, and only that one", main.shelf.size() == 1 and main.shelf[0].name == "Ada" and FileAccess.file_exists(first))
	for i in 7: main.file = main.slot_file(i + 1); main.mode = "play"; main.save()
	main.to_title(); await wait(0.4); await tapon("new"); await wait(0.2); ok("with eight worlds it asks you to clear one", main.mode == "title" and main.hud.page == "worlds" and main.shelf.size() == 8); await shot("114_full")
	for i in main.WORLDS:
		for e in ["", ".old"]:
			if FileAccess.file_exists(main.slot_file(i) + e): DirAccess.remove_absolute(main.slot_file(i) + e)

# ---------- structures ----------
const VIEWS := { # where to look from, at what, then the same indoors. Measured from the middle of each, front is +z
	"sandcastle": [[Vector3(5, 4, 13), Vector3(0, 1.5, 0)], [Vector3(-1.5, 1.7, 2.6), Vector3(1.6, 0.6, -2)]], "school": [[Vector3(24, 7, 24), Vector3(2, 3, 0)], [Vector3(-9.6, 1.7, -0.4), Vector3(-9.2, 1.3, -6)], [Vector3(-13, 1.7, 2.9), Vector3(6, 1.4, 2.6)], [Vector3(15.8, 1.7, 0.2), Vector3(8, 3.4, -5.4)], [Vector3(-3, 5.3, 2), Vector3(-14, 4.4, -5)], [Vector3(-20, 12, 20), Vector3(0, 2, 0)]],
	"church": [[Vector3(8, 5, 24), Vector3(0, 4, 4)], [Vector3(0, 1.8, 7.5), Vector3(0, 2.6, -9)], [Vector3(0.8, 1.9, -4.2), Vector3(0, 3.6, -8.6)]], "henge": [[Vector3(6, 4, 20), Vector3(0, 2, 0)], [Vector3(0, 2.0, 6.5), Vector3(0, 1.8, -5)]], "shack": [[Vector3(5, 3, 11), Vector3(0, 1.5, 0)], [Vector3(1.7, 1.8, 2.0), Vector3(-1.2, 0.8, -2)]],
	"mushhouse": [[Vector3(5, 3.6, 13), Vector3(0, 3, 0)], [Vector3(0.3, 1.8, 2.3), Vector3(0, 1.0, -2)]], "beanhouse": [[Vector3(4, 3.4, 13), Vector3(0, 2, 0)], [Vector3(-0.3, 1.8, 1.9), Vector3(2.4, 0.7, -1.4)], [Vector3(1.5, 1.8, 0.6), Vector3(-4, 0.8, 0)]], "igloo": [[Vector3(5, 3, 12), Vector3(0, 1.4, 0)], [Vector3(0, 1.7, 2.2), Vector3(0.2, 0.6, -2)]], "icework": [[Vector3(7, 3.4, 17), Vector3(0, 1.8, 0)], [Vector3(-2.4, 2.0, -7), Vector3(-6, 2.0, -3)]],
	"boathouse": [[Vector3(7, 3.4, 15), Vector3(0, 1.8, 0)], [Vector3(-1.6, 2.4, 1.0), Vector3(1.6, 1.2, -3)]], "treehouse": [[Vector3(7, 4.5, 17), Vector3(0, 6.5, 0)], [Vector3(0.6, 8.2, 2.0), Vector3(-1, 7.2, -2.4)], [Vector3(-3.4, 3.0, 9.5), Vector3(0, 6.4, 0)]], "outhouse": [[Vector3(2.4, 1.9, 5.4), Vector3(0, 1.2, 0)], [Vector3(0, 1.8, 0.7), Vector3(0, 0.5, -0.7)]],
	"rowboat": [[Vector3(3.4, 2.4, 4.0), Vector3(0, 0.3, 0)]], "sailboat": [[Vector3(9, 3.6, 9), Vector3(0, 3, 0)]], "trawler": [[Vector3(11, 4.4, 12), Vector3(0, 1.8, 0)], [Vector3(0.9, 2.7, -0.7), Vector3(-0.4, 1.6, -3.2)]], "galleon": [[Vector3(22, 8, 20), Vector3(0, 5, 0)], [Vector3(0, 4.6, 9.9), Vector3(0.6, 3.6, 14)], [Vector3(1.5, 5.0, -10), Vector3(0, 4.0, 10)]],
	"castle": [[Vector3(9, 5, 19), Vector3(-1, 3.5, 0)], [Vector3(0, 2.4, 2), Vector3(0, 2.2, -6)], [Vector3(24, 24, 34), Vector3(0, 12, 0)]], "reef": [[Vector3(6, 6, 12), Vector3(0, 0.5, 0)], [Vector3(2, 3.0, 4.5), Vector3(0, 1.5, 0)]]}
const DOORS := {"school": [Vector3(10.1, 0.1, 9.0), 4.0], "church": [Vector3(0, 0.1, 10.7), 5.0], "shack": [Vector3(0, 0.1, 4.2), 3.5], "mushhouse": [Vector3(0, 0.1, 3.5), 3.2], "beanhouse": [Vector3(0, 0.1, 3.3), 2.6], "igloo": [Vector3(0, 0.1, 5.5), 4.8], "outhouse": [Vector3(0, 0.1, 1.2), 1.0]}
func find_site(kind: String) -> Vector2i: # the nearest one, planning as we go
	var s: Sites = main.sites
	for ring in 26:
		for i in range(-ring, ring + 1):
			for j in range(-ring, ring + 1):
				if maxi(absi(i), absi(j)) != ring: continue
				var q := Vector2i(i, j)
				if not main.land.bio.cell(q)[1] in Relics.WHERE.keys().filter(func(k): return kind in Relics.WHERE[k]): continue
				s.start_plan(q)
				if s.jobs.has(q): s.got_plan(q)
				if s.plans[q] and s.plans[q].kind == kind: return q
	return Sites.NONE
func look_from(a: Vector3, z: Vector3) -> void:
	for n in main.player.cam.get_children(): n.visible = false
	main.cine.current = true; main.cine.fov = 72; main.cine.global_position = a; main.cine.look_at(z)
func part_sites1() -> void: await look_over(["school", "sandcastle", "church", "henge"])
func part_sites2() -> void: await look_over(["shack", "mushhouse", "beanhouse", "igloo", "icework"])
func part_sites3() -> void: await look_over(["boathouse", "treehouse", "outhouse", "rowboat", "sailboat"])
func part_sites4() -> void: await look_over(["trawler", "galleon", "castle", "reef"])
func look_over(kinds: Array) -> void:
	var s: Sites = main.sites
	var p: Player = main.player
	for kind in kinds:
		main.clock = 0.45; main.hud.visible = false
		var q := find_site(kind)
		ok("there is a %s somewhere" % kind, q != Sites.NONE)
		if q == Sites.NONE: continue
		var pl: Dictionary = s.plans[q]
		var t0 := Time.get_ticks_msec()
		p.position = pl.p + Vector3(0, 30, 0); main.land_at(Vector3(pl.p.x, 30, pl.p.z)); var t1 := Time.get_ticks_msec()
		var u: Dictionary = s.up.get(q, {})
		ok("%s stands, %d m from where you fell" % [kind, pl.p.length()], not u.is_empty())
		if not u: continue
		var tri := 0
		for b1 in u.w.g.parts: tri += 1
		print("%s: %d textures, %d solid triangles, %d trunks, %d things lying about, arrival %d ms" % [kind, tri, u.w.g.skin.size() / 3, u.w.trunks.size(), u.w.bits.size(), t1 - t0])
		for i in 90: await get_tree().process_frame; if main.roam.todo.is_empty(): break
		var n := 0
		for v in VIEWS[kind]:
			var a: Vector3 = u.xf * v[0]
			if n == 0 or kind == "school" and n == 5 or kind == "treehouse" and n == 2: a.y = maxf(a.y, maxf(main.land.y(a.x, a.z), 0.0 if u.q.on != "deep" else -99.0) + 1.0)
			p.position = a; p.velocity = Vector3.ZERO; p.set_physics_process(false); p.under = a.y < 0.0
			for i in 3: main.light(9.0)
			look_from(a, u.xf * v[1]); await wait(0.2); p.under = a.y < 0.0; await shot("site_%s_%d" % [kind, n]); n += 1
		p.set_physics_process(true); p.cam.current = true; for n_ in p.cam.get_children(): n_.visible = true
		# plants stay out
		var inside_: Array = main.nature.all.filter(func(d): return d.gone < 0 and d.i is Vector3i and u.q.on == "land" and Sites.covers(u.q, d.p.x, d.p.z, 0.5)); ok("nothing grows through it", inside_.is_empty())
		if DOORS.has(kind): # walk in by the front door like anybody would
			var d: Array = DOORS[kind]
			var from: Vector3 = u.xf * (d[0] + Vector3(0, 0, 1.0)); from.y = maxf(u.xf.origin.y, main.land.y(from.x, from.z)) + 0.1
			p.position = from; p.velocity = Vector3.ZERO; face(u.xf * (d[0] + Vector3(0, 1.0, -3))); await wait(0.4); main.seek()
			ok("the door asks to be opened", main.target.get("what", "") == "gate")
			if main.target: main.interact()
			await wait(0.6); main.robot_go = Vector2(0, -1); await wait(d[1] / 4.4 + 0.35); main.robot_go = Vector2.ZERO; await wait(0.3)
			var v2: Vector3 = u.xf.affine_inverse() * p.position
			ok("you can walk in (%.1f, %.1f, %.1f)" % [v2.x, v2.y, v2.z], v2.z < d[0].z - d[1] * 0.6 and v2.y > -0.3)
			main.check_safe(); ok("it counts as shelter", main.safe or kind == "church")
			# and from the ground up the steps
			var far: Vector3 = u.xf * (d[0] + Vector3(0, 0, 7.0)); far.y = main.land.y(far.x, far.z) + 0.1
			p.position = far; p.velocity = Vector3.ZERO; face(u.xf * (d[0] + Vector3(0, 1.0, 0))); p.pitch = 0; main.robot_go = Vector2(0, -1); await wait(8.4 / 4.4 + 0.6); main.robot_go = Vector2.ZERO
			v2 = u.xf.affine_inverse() * p.position; ok("the steps work (%.1f, %.1f)" % [v2.y, v2.z], v2.z < d[0].z and v2.y > -0.25)
		if u.w.trunks:
			for i in u.w.trunks.size():
				var tr: Array = u.w.trunks[i]
				var at_: Vector3 = u.xf * (tr[0] + Basis(Vector3.UP, tr[1]) * Vector3(0, 0, 1.25))
				if kind in ["castle", "reef"]: p.set_physics_process(false)
				p.position = at_ + Vector3(0, 0.06, 0); p.velocity = Vector3.ZERO; face(u.xf * (tr[0] + Vector3(0, 0.45, 0))); await wait(0.25); main.seek()
				ok("trunk %d can be reached" % i, main.target.get("what", "") == "chest")
				if main.target.get("what", "") != "chest": print("   saw ", main.target.get("what", "nothing"), " from ", u.xf.affine_inverse() * p.position); await shot("site_%s_trunk%d" % [kind, i]); continue
				main.interact()
				if i == 0: main.hud.visible = true; await wait(0.4); await shot("site_%s_loot" % kind); main.hud.visible = false
				ok("and has something in it: %s" % str(main.store.box), main.store.box.size() > 0); main.hud.press_id("empty"); main.play()
			p.set_physics_process(true)
			main.interact(); ok("it stays empty once you took it all", main.store.box.is_empty() if main.store else true); main.play()
		var some := 0
		for i in u.w.bits.size():
			var bp: Vector3 = u.xf * u.w.bits[i][1]
			some += int(not main.ray(bp + Vector3(0, 0.12, 0), bp + Vector3(0, 1.2, 0), 4).is_empty())
		ok("nothing lies buried", some == 0)
		if not main.robot: return
func part_crash() -> void:
	main.clock = 0.42; main.hud.visible = false
	for q in [[Vector3(9, 4, 9), Vector3(0, 0.4, -1), "a"], [Vector3(-11, 5, 3), Vector3(1, 0.5, -1), "b"], [Vector3(3, 1.8, -5.6), Vector3(0, 0.8, 0), "c"], [Vector3(0, 12, 6), Vector3(0, 0, -0.5), "d"]]:
		look_from(Vector3(q[0].x, main.land.y(q[0].x, q[0].z) + q[0].y - 2.0, q[0].z), q[1] + Vector3(0, main.land.y(0, 0), 0)); await wait(0.5); await shot("crash_" + q[2])
	main.clock = 0.9; look_from(Vector3(8, main.land.y(8, 8) + 2.4, 8), Vector3(0, main.land.y(0, 0) + 1, -1)); await wait(0.5); await shot("crash_night"); main.player.cam.current = true; main.hud.visible = true
	var out := 0
	for i in 12: # can you walk out of the hole?
		var a := TAU * i / 12.0
		await at(0, 0, cos(a) * 5, sin(a) * 5); main.player.pitch = 0; main.robot_go = Vector2(0, -1); await wait(2.4); main.robot_go = Vector2.ZERO
		out += int(Vector2(main.player.position.x, main.player.position.z).length() > 7.0)
	ok("you can walk out in %d of 12 directions" % out, out >= 6)
	var before: float = main.nature.fire_at.y
	main.land.edit(Vector3(1.6, 0, -2.2), 5.0, func(_q: Vector2, was: float, d: float) -> float: return was + maxf(1.0 - d / 5.0, 0)); main.nature.reseat(main.nature.fire_at, 5.0); main.land.flush(); ok("the wreck follows the ground", main.nature.fire_at.y > before + 0.2)
func part_birds() -> void: # the things JC caught
	main.clock = 0.4
	var hk: Array = main.herd.all.filter(func(z): return z.kind == "goohawk")
	var rock := {}
	for d in main.nature.all:
		if d.k == "rock" and d.gone < 0 and d.p.y > 1.5 and d.p.length() < 90 and main.land.slope(d.p.x, d.p.z) > 0.9 and main.nature.near(d.p, 4.0).filter(func(x): return x.gone < 0 and Nature.big(x.k)).size() == 1: rock = d; break
	var b1: Beast = hk[0]; var b2: Beast = hk[1]; var b3: Beast = hk[2]
	for z in main.herd.all: if not z in [b1, b2, b3]: z.position += Vector3(0, 0, 400); z.home = z.position; z.perched = Vector3.INF
	for z in [b1, b2, b3]: z.home = rock.p; z.mood = "calm"; z.think = 60.0; z.talk = 90.0
	b1.position = b1.seat_on(rock); b1.perched = b1.position; b1.flying = false
	b2.position = rock.p + Vector3(6, 3, 0); b3.position = rock.p + Vector3(-6, 3, 0); b2.hop_to(b1.position); b3.hop_to(b1.position)
	await at(rock.p.x + 7, rock.p.z + 7, rock.p.x, rock.p.z, rock.p.y + 1)
	var closest := 9.0
	for i in 420:
		await get_tree().process_frame
		for q in [[b1, b2], [b1, b3], [b2, b3]]: closest = minf(closest, q[0].position.distance_to(q[1].position))
		if i == 60: await shot("birds_one_rock")
	ok("three birds, one rock: never closer than %.2f m" % closest, closest > 0.7); ok("only one of them got it", [b1, b2, b3].filter(func(z): return not z.flying and z.position.distance_to(b1.seat_on(rock)) < 0.3).size() <= 1)
	b1.position = b1.seat_on(rock); b1.perched = b1.position; b1.flying = false; b1.think = 60; await wait(0.6); ok("it sits still on a whole rock", not b1.flying)
	rock.hp = 1; main.chop(rock, 5, rock.p); await wait(0.1); ok("break the rock and it flies off", b1.flying); await shot("birds_off"); await wait(5.0); ok("and lands on something real", b1.flying or b1.held_up())
	var tree := prop(["blueapple"])
	for z in [b1, b2, b3]: z.home = tree.p; z.think = 60; z.mood = "calm"
	b2.position = b2.seat_on(tree); b2.perched = b2.position; b2.flying = false; await at(tree.p.x + 5, tree.p.z + 5, tree.p.x, tree.p.z, tree.p.y + 2); await wait(0.6); ok("a branch holds it", not b2.flying)
	main.nature.take(tree, 0); await wait(0.6); ok("no branch, no bird, however the tree went", b2.flying)
	for z in [b1, b2]: z.tame = true; z.stay = false; z.position = main.player.position + Vector3(2, 1, 0) # two of your own
	closest = 9.0
	main.robot_go = Vector2(0, -1)
	for i in 500:
		await get_tree().process_frame
		if i == 240: main.robot_go = Vector2.ZERO
		if i > 40: closest = minf(closest, b1.position.distance_to(b2.position))
	main.robot_go = Vector2.ZERO; ok("two of your own never overlap (%.2f m)" % closest, closest > 0.6); face(b1.mid()); await shot("birds_two")
	b1.order(); await wait(1.5); var where_: Vector3 = b1.position; main.land.edit(where_, 4.0, func(_q: Vector2, was: float, d: float) -> float: return was - 3.0 * maxf(1.0 - d / 4.0, 0)); main.nature.reseat(where_, 4.0); main.land.flush(); await wait(3.5); ok("dig the ground away and it finds new footing", b1.held_up() or b1.flying)
func part_store() -> void:
	main.clock = 0.42
	for k in ["wood", "stone", "mushroom", "berry", "stew", "torch", "redpaint", "feather", "glowcap", "clay", "moonbell", "blueapple", "bone", "rope", "sand", "jar", "ash", "shadowberry"]: main.give(k, 12, false)
	main.give("trunk", 1); main.give("jarshelf", 1); main.fresh = {"stew": true, "sand": true}; main.found = [0, 3, 18, 19]
	await at(0, 24, 4, 24)
	main.open("panel"); await wait(0.2)
	var pt: Vector2 = main.hud.hots.filter(func(h): return h[0] == "item_mushroom")[0][1].get_center()
	main.hud.shown = "mushroom"; await shot("120_satchel")
	main.hud.hover_item = "stew"; main.key(keyed(KEY_4)); ok("food goes on the bar", main.slots[3] == "i:stew"); main.hud.hover_item = "clay"; main.hud.hover_spell = ""; main.key(keyed(KEY_5)); ok("clay does not", main.slots[4] == "")
	await tapon("hunt"); for ch in "mush": var e := InputEventKey.new(); e.pressed = true; e.unicode = ch.unicode_at(0); main._input(e)
	await wait(0.15); ok("search finds mushrooms only", main.hud.listed() == ["mushroom"]); await shot("121_search"); main.hud.hunt = ""; main.hud.typing = false
	main.play(); main.choose(3); ok("pressing 4 puts stew in your hand", main.hand == "stew"); main.hp = 40; main.act(true, false); ok("and you eat it", main.hp > 60 and main.count("stew") == 11)
	main.hand = "trunk"; await wait(0.1); main.player.pitch = -0.62; await wait(0.1); main.put("trunk"); await wait(0.2)
	var t: Dictionary = b.things[-1]; ok("a trunk is placed", t.kind == "trunk"); face(t.p + Vector3(0, 0.4, 0)); await wait(0.1); main.seek(); ok("it opens (%s)" % main.target.get("what", "nothing"), main.target.get("what", "") == "box"); main.interact(); await wait(0.4)
	await tapon("put_wood"); ok("left click moves the whole pile", main.count("wood") == 0 and t.box.wood == 12); righton("put_stone"); ok("right click moves one", main.count("stone") == 11 and t.box.stone == 1)
	await tapon("match"); ok("matching things follow", main.count("stone") == 0); await wait(0.15); await shot("122_trunk"); main.play(); await wait(0.4); await shot("123_trunk_out")
	await at(0, 30, 4, 30); main.player.pitch = -0.45; await wait(0.1); main.hand = "jarshelf"; main.put("jarshelf"); await wait(0.2); var j: Dictionary = b.things[-1]; j.node.rotation.y = -PI / 2; j.rot = -PI / 2; face(j.p + Vector3(0, 0.8, 0)); await wait(0.1); main.seek(); main.interact(); await wait(0.1)
	for k in ["mushroom", "berry", "glowcap", "clay", "moonbell"]: await tapon("put_" + k)
	await tapon("put_torch"); ok("jars take ingredients, not torches", j.box.size() == 5 and main.count("torch") == 12); await wait(0.1); await shot("124_jars"); main.play(); await wait(0.3); await shot("125_jars_out")
	main.save(); main.start(-1); await wait(0.6); var ts: Array = main.build.things; ok("what you stored is saved", ts.any(func(q): return q.kind == "trunk" and q.box.get("wood", 0) == 12) and ts.any(func(q): return q.kind == "jarshelf" and q.box.size() == 5)); ok("so is the bar", main.slots[3] == "i:stew")
	b = main.build; var tk: Dictionary = b.things.filter(func(q): return q.kind == "trunk")[0]; b.take_down({"collider": tk.node}); ok("taking a trunk down gives everything back", main.count("wood") == 12 and main.count("trunk") == 1)
func keyed(k: int) -> InputEventKey:
	var e := InputEventKey.new()
	e.keycode = k; e.pressed = true; return e
func righton(id: String) -> void:
	for h in main.hud.hots:
		if h[0] == id: main.hud.right(h[1] if h[1] is Vector2 else h[1].get_center()); return
	print("no button ", id)
func part_sail() -> void: # boats, swimming and the ladder
	var s: Sites = main.sites; var p: Player = main.player
	main.clock = 0.42; clear_beasts() # nobody bites the tester
	var q := find_site("rowboat"); var pl: Dictionary = s.plans[q]
	main.land_at(pl.p + Vector3(3.2, -0.9, 0)); await wait(0.8); ok("you float", p.wet and p.position.y > -1.3); face(s.up[q].xf.origin); await wait(0.1); main.seek(); ok("a boat can be climbed from the water", main.target.get("what", "") == "board"); main.interact(); await wait(0.5); ok("and you stand in it", not p.wet and p.position.y > -0.2); await shot("130_aboard")
	main.give("pot", 1); main.hand = "pot"; p.pitch = -1.15; await wait(0.1); main.put("pot"); await wait(0.1); var t: Dictionary = b.things[-1] if b.things else {}; ok("a pot set on the deck belongs to the boat", t.has("on"))
	p.position = s.up[q].xf * (s.up[q].w.boat.seat + Vector3(0, 0.2, 0)); await wait(0.2); main.seek()
	ok("you can take the oars", main.target.get("what", "") == "helm"); s.use({"what": "helm", "d": q}); var from: Vector3 = s.where(q); var yaw0: float = s.state[q].at[1]
	main.robot_go = Vector2(0, -1); await wait(3.0); await shot("131_rowing"); main.robot_go = Vector2(1, -1); await wait(1.5); main.robot_go = Vector2.ZERO
	ok("it rows (%.1f m) and turns" % from.distance_to(s.where(q)), from.distance_to(s.where(q)) > 5 and absf(wrapf(s.state[q].at[1] - yaw0, -PI, PI)) > 0.4); ok("what is on deck comes along", t.p.distance_to(s.up[q].xf.origin) < 2.5)
	# into the shore
	var hit := false
	for i in 40:
		var a: Array = s.state[q].at; var near_ := 1e9; var way := Vector3.ZERO
		if i == 0:
			for k in 64:
				for r in range(10, 400, 6):
					var c2 := Vector3(cos(k * TAU / 64), 0, sin(k * TAU / 64)); var w: Vector3 = a[0] + c2 * r
					if main.land.y(w.x, w.z) > 0.3:
						if r < near_: near_ = r; way = c2
						break
			if near_ > 1e8: break
			a[0] += way * maxf(near_ - 16.0, 0); a[1] = atan2(-way.x, -way.z); p.yaw = a[1]; await wait(0.3); main.robot_go = Vector2(0, -1)
		await wait(0.2)
		if s.up[q].get("v", 0.0) == 0.0 and i > 8: hit = true; break
	main.robot_go = Vector2.ZERO; ok("the shore stops it", hit and main.land.y(s.where(q).x, s.where(q).z) < -0.3)
	main.robot_go = Vector2(0, 1); await wait(2.0); main.robot_go = Vector2.ZERO; ok("and it can back out", absf(s.up[q].v) > 0.2)
	s.use({"what": "leave"}); await wait(0.6); ok("letting go leaves you standing in the boat", not p.wet)
	var was: Vector3 = s.where(q); main.save(); main.start(-1); await wait(0.6); s = main.sites; p = main.player; b = main.build; m = main.magic; clear_beasts(); ok("the boat is where you left it after loading, with you in it", s.where(q).distance_to(was) < 0.5 and s.up.has(q) and not p.wet and p.position.distance_to(was) < 3.0); ok("and so is your pot", main.build.things.any(func(z): return z.has("on") and z.p.distance_to(was) < 2.5))
	# under water
	q = find_site("castle"); pl = s.plans[q]; main.land_at(Vector3(pl.p.x, -0.9, pl.p.z) + Basis(Vector3.UP, pl.yaw) * Vector3(3, 0, 8)); await wait(0.6)
	p.pitch = -1.2; main.robot_go = Vector2(0, -1); await wait(2.4); ok("you dive where you look (%.1f)" % p.position.y, p.position.y < -4.0 and p.under and p.breath < 0.98); await shot("132_dive"); await wait(1.5); main.robot_go = Vector2.ZERO; p.pitch = 0.2; await wait(0.3); await shot("133_deep")
	p.breath = 0.02; var hp0: float = main.hp; await wait(2.4); ok("no air hurts", main.hp < hp0); main.hp = 100; main.up_key = true; await until(func(): return not p.under, 9.0); main.up_key = false; await wait(1.4); ok("Space brings you up (%.1f)" % p.position.y, not p.under and p.position.y > -1.4); ok("breath comes back", p.breath > 0.15)
	# the ladder
	q = find_site("treehouse"); main.land_at(s.plans[q].p + Vector3(0, 30, 0)); var u: Dictionary = s.up[q]; var l: Array = u.w.ladders[0]
	p.position = u.xf * (l[0] + Vector3(0, 0.1, 0.35)); p.velocity = Vector3.ZERO; face(u.xf * (l[0] + Vector3(0, 1.6, -1))); await wait(0.4); main.seek(); ok("the ladder asks", main.target.get("what", "") == "ladder"); main.interact(); main.robot_go = Vector2(0, -1); await wait(1.2); await shot("134_ladder"); await wait(2.6); main.robot_go = Vector2.ZERO; await wait(0.4)
	ok("you are up in the tree (%.1f above the ground)" % (p.position.y - main.land.y(p.position.x, p.position.z)), p.position.y > (u.xf * l[1]).y - 0.4 and p.is_on_floor()); main.seek(); ok("and can climb down again", main.target.get("what", "") == "ladder")
	main.interact(); main.robot_go = Vector2(0, 1); await wait(3.6); main.robot_go = Vector2.ZERO; await wait(0.3); ok("back on the ground", p.climb.is_empty() and p.position.y < main.land.y(p.position.x, p.position.z) + 0.8)
	# home on the drifting boathouse
	q = find_site("boathouse"); main.land_at(s.plans[q].p + Vector3(0, 20, 0)); u = s.up[q]; p.position = u.xf * Vector3(0, 0.9, -0.5); p.velocity = Vector3.ZERO; await wait(0.5); main.check_safe(); ok("the boathouse shelters you", main.safe)
	main.magic.known.home = 0; main.magic.wait = {}; main.magic.cast("home", true, true); ok("and can be home", main.home_on.size() == 2); main.clock += 0.05; main.land_at(Vector3(0, main.land.y(0, 0), 0)); await wait(0.3); main.land_at(main.home_at()); await wait(0.6); u = s.up[q]; var v3: Vector3 = u.xf.affine_inverse() * p.position; ok("Homeward finds it wherever it drifted (%.1f %.1f %.1f)" % [v3.x, v3.y, v3.z], absf(v3.x) < 1.0 and v3.y > 0.4 and absf(v3.z + 0.5) < 1.0)
	# cooking while it drifts: the view, the bubbles and what comes out all stay with the cauldron
	var pot_ := b.add_thing("cauldron", u.xf * Vector3(0.6, 0.62, -1.2), 0.0); var deck: Dictionary = main.ray(u.xf * Vector3(-0.6, 1.4, -1.2), u.xf * Vector3(-0.6, -0.5, -1.2), 4); s.moor(pot_, deck.get("collider")); ok("the cauldron belongs to the boathouse", pot_.has("on"))
	main.give("fish", 1); main.give("mushroom", 1); main.open_pot(pot_); await wait(0.8); var seen: Vector3 = pot_.node.global_transform.affine_inverse() * main.cine.global_position; var from2: Vector3 = pot_.node.global_position; var yaw2: float = pot_.node.global_rotation.y; await shot("135_brew_start")
	main.toss("fish"); await wait(0.5); main.toss("mushroom"); var strayed := 0.0
	for i in 60:
		main.clock += 0.9 / main.DAY; await get_tree().process_frame; await get_tree().process_frame
		strayed = maxf(strayed, (pot_.node.global_transform.affine_inverse() * (main.cine.global_position + main.cine.global_basis.z * 0.22 * main.brewer.heat)).distance_to(seen)) # it leans in on purpose while the pot heats
	print("boathouse moved %.1f m and turned %.2f, view strayed %.3f" % [pot_.node.global_position.distance_to(from2), pot_.node.global_rotation.y - yaw2, strayed]); ok("the boathouse moved", pot_.node.global_position.distance_to(from2) > 0.8); ok("and the view stayed on the cauldron", strayed < 0.12); await wait(1.3); await shot("136_brew_moved"); main.leave_pot()
# ---------- the beasts of the other lands ----------
func bring(k: String, p: Vector3, v := 0) -> Beast:
	var q: Beast = main.herd.add(k, v, p); q.position = p; return q
func part_faces() -> void: # one portrait each, holding still
	main.clock = 0.42; main.demon.next = 999; var o := open_field()
	for q in main.herd.all: q.set_process(false); q.position.y = -90
	for q in main.nature.near(o, 9): if q.gone < 0: main.nature.take(q, 1e9)
	var far := {"crab": 1.0, "elk": 5.2, "lion": 3.0, "gnome": 1.5, "troll": 5.0, "shroomie": 1.5, "porcubean": 1.5, "yeti": 5.0, "angler": 2.5, "sunfish": 1.0, "wiztrap": 5.6, "snake": 2.4, "fish": 1.4, "shark": 4.4, "squid": 5.0, "tropic": 1.1, "seahorse": 1.1, "blobfish": 1.7}
	for k in far:
		var l := []
		var many: int = {"fish": 4, "tropic": 4, "sunfish": 2, "seahorse": 4, "crab": 2, "gnome": 3, "shroomie": 3}.get(k, 1)
		for i in many:
			var g := o + Vector3((i - (many - 1) / 2.0) * (0.75 if k in ["gnome", "shroomie"] else 0.5), 0, 0)
			var q := bring(k, Vector3(g.x, main.land.y(g.x, g.z) + (1.3 if k in Wild.WET and k != "blobfish" else 0.0), g.z), i); q.set_process(false); q.rotation.y = PI + 0.6 if k not in ["fish", "tropic", "sunfish", "shark", "snake"] else PI / 2 + 0.55; l.append(q)
			if k == "wiztrap": q.limbs[1].rotation.x = -0.32; q.limbs[2].rotation.x = 0.65; q.head.rotation.x = 0.1
			if k == "seahorse": q.rotation.y = PI / 2 + 0.4
			if k == "squid":
				for a in 40: q.limbs[a].rotation.x = 0.16 * (1 if a % 5 else -2)
		var m0: float = l[0].mid().y
		await at(o.x, o.z + far[k], o.x, o.z, m0 + (0.6 if k == "elk" else 0.0)); main.player.position.y = maxf(main.player.position.y, m0 - 1.5); main.player.set_physics_process(false); face(Vector3(o.x, m0 + (0.6 if k == "elk" else 0.0), o.z)); await shot("face_" + k); main.player.set_physics_process(true)
		for q in l: main.herd.all.erase(q); q.free()
	main.clock = 0.45; var i := 0
	for k in ["furrug", "manerug", "anglerlamp", "sunjar", "stormlamp"]:
		var g := o + Vector3((i % 5 - 2) * 1.7, 0, -0.5); b.add_thing(k, Vector3(g.x, main.land.y(g.x, g.z), g.z), 0.2); i += 1
	main.clock = 0.78; await at(o.x, o.z + 3.6, o.x, o.z - 0.5, o.y + 0.4); await shot("face_zthings")
func near_biome(k: int) -> Vector3: # the nearest good spot of it, with the land made
	var p := find_biome(k) if k != Biomes.HOME else Vector2(14, 22); await main.travel(Vector3(p.x, maxf(main.land.y(p.x, p.y), 0.2), p.y)); await wait(1.2); return main.player.position
func clear_beasts() -> void:
	for q in main.herd.all.duplicate():
		if q is Wild: main.herd.all.erase(q); q.queue_free()
	main.herd.nests.clear(); main.herd.tick = 1e9; main.hp = 100; main.fighting = 0
func on(p: Vector3) -> Vector3: return Vector3(p.x, main.land.y(p.x, p.z), p.z)
func until(f: Callable, s: float) -> bool:
	var t0 := Time.get_ticks_msec()
	while Time.get_ticks_msec() - t0 < s * 1000:
		if f.call(): return true
		await get_tree().process_frame
	return false
func part_hunt() -> void: # the ones on land
	main.clock = 0.42; main.demon.next = 999; var p: Player = main.player; var o := open_field(); clear_beasts()
	for q in main.nature.near(o, 22): if q.gone < 0 and Nature.big(q.k): main.nature.take(q, 1e9)
	await at(o.x, o.z, o.x, o.z - 8)
	var li := bring("lion", on(o + Vector3(0, 0, -18))) as Wild; var seen := {}
	ok("the lion hunts you and bites", await until(func(): seen[li.phase] = 1; face(o + Vector3(0, 1, 9)); return main.hp < 95, 25.0)); print("lion went through ", seen.keys()); ok("it stalks first", seen.has("stalk") and seen.has("run")); await shot("130_lion")
	kill_(li); ok("it leaves a black mane", main.drops.any(func(q): return q.k == "blackmane")); clear_beasts()
	await at(o.x, o.z, o.x, o.z - 8); var tr := bring("troll", on(o + Vector3(0, 0, -12))) as Wild; await wait(4.0); ok("a troll only looks, from far off", tr.mood == "calm" and main.hp > 99); await shot("131_troll")
	tr.position = on(p.position + Vector3(0, 0, -3.4)); ok("too close, and it swings", await until(func(): return main.hp < 90, 9.0)); await shot("132_troll_close"); p.position = on(o + Vector3(0, 0, 19)); await wait(2.0); ok("walk away and it forgets", tr.mood == "calm"); clear_beasts()
	await at(o.x, o.z, o.x, o.z - 8); var ye := bring("yeti", on(o + Vector3(0, 0, -20))) as Wild; ok("a yeti comes from far away", await until(func(): face(ye.mid()); return main.hp < 95, 14.0)); await shot("133_yeti"); clear_beasts()
	# the trap
	await at(o.x, o.z, o.x, o.z - 8); var w := bring("wiztrap", on(o + Vector3(0, 0, -6))) as Wild; await wait(1.5); face(w.mid()); ok("the trap waits", main.grab.is_empty()); await shot("134_trap")
	p.position = on(o + Vector3(0, 0, -2.9)); ok("step close and it eats you", await until(func(): return not main.grab.is_empty(), 4.0)); await wait(0.9); await shot("135_eaten"); var h: float = main.hp; ok("it hurts in there", h < 95)
	main.key(keyed(KEY_TAB)); ok("no satchel in a mouth", main.mode == "play")
	for i in 20:
		if main.grab.is_empty(): break
		main.act(true, false); await wait(0.12)
	ok("fast clicking gets you out", main.grab.is_empty()); await wait(1.0); ok("outside it, on the ground", p.position.distance_to(w.position) > 1.8 and absf(p.position.y - main.land.y(p.position.x, p.position.z)) < 1.0); await wait(1.5); ok("it needs a while", main.grab.is_empty()); face(w.mid()); await shot("136_out")
	w.stun = 0; w.bite = 0; w.phase = "roam"; main.hp = 100; p.position = on(w.position + Vector3(0, 0, 2.2)); await until(func(): return not main.grab.is_empty(), 4.0); main.damage(500); await until(func(): return main.passing.can_wake(), 9.0); main.key(keyed(KEY_E)); await until(func(): return main.mode == "play", 9.0); await wait(0.5); ok("dying lets go of you", main.grab.is_empty() and main.mode == "play" and main.hp > 90); clear_beasts()
	# gentle ones
	await at(o.x, o.z, o.x, o.z - 8); var cr := bring("crab", on(o + Vector3(0, 0, -4))) as Wild; var po := bring("porcubean", on(o + Vector3(3, 0, -4))) as Wild; await wait(1.0); p.velocity = Vector3(0, 0, -5); p.position = on(o + Vector3(0.6, 0, -2.4)); main.robot_go = Vector2(0, -1); await wait(0.35); main.robot_go = Vector2.ZERO; ok("a crab hides when you hurry", cr.hide_ > 0); await wait(0.5); face(cr.mid()); await shot("137_crab"); po.hurt(3); await wait(1.0); ok("a porcubean runs", po.mood == "flee"); main.hp = 100; await wait(1.0); ok("and never hurts you", main.hp >= 100); clear_beasts()
	# everyone together, and nobody inside anybody
	for k in ["elk", "elk", "gnome", "gnome", "shroomie", "porcubean", "crab", "troll", "lion"]: bring(k, on(o + Vector3(randf_range(-5, 5), 0, -9 + randf_range(-5, 5))), randi() % 3)
	p.position = on(o + Vector3(0, 0, 40)); main.boost = "shade"; main.boost_t = 99; await wait(6.0); var mixed := 0; var wild: Array = main.herd.all.filter(func(q): return q is Wild and q.alive)
	for a in wild:
		for z in wild:
			if a != z and a.mid().distance_to(z.mid()) < (Beast.ROOM[a.kind] + Beast.ROOM[z.kind]) * 0.6: mixed += 1; print(a.kind, " in ", z.kind)
	ok("nobody stands inside anybody", mixed == 0); ok("all on their feet", wild.all(func(q): return absf(q.position.y - main.land.y(q.position.x, q.position.z)) < 0.4))
func part_drown() -> void: # the ones in the water
	main.clock = 0.42; main.demon.next = 999; var p: Player = main.player
	var o := await near_biome(Biomes.OCEAN); clear_beasts(); print("ocean floor ", main.land.y(o.x, o.z))
	for r in 60: # deep water
		if main.land.y(o.x, o.z) < -9: break
		o += Vector3(4, 0, 2).rotated(Vector3.UP, r * 0.3)
	p.position = Vector3(o.x, -1.0, o.z); await wait(0.5)
	var sh := bring("shark", Vector3(o.x + 12, -2, o.z)) as Wild; sh.home = sh.position; ok("the shark circles, then bites", await until(func(): face(sh.mid()); return main.hp < 95, 18.0)); await shot("140_shark"); clear_beasts()
	var sq := bring("squid", Vector3(o.x + 7, -3, o.z)) as Wild; sq.home = sq.position; ok("the squid wraps you up", await until(func(): p.position.y = maxf(p.position.y, -2.5); return not main.grab.is_empty(), 14.0)); await wait(1.0); face(sq.head.global_position); await shot("141_squid"); var y0 := p.position.y; await wait(1.2); ok("and drags you down", p.position.y < y0 - 0.3)
	for i in 24:
		if main.grab.is_empty(): break
		main.act(true, false); await wait(0.12)
	ok("you can break free", main.grab.is_empty()); await wait(1.5); ok("it swims away", sq.position.distance_to(p.position) > 3.0); clear_beasts()
	p.position = Vector3(o.x, -3.0, o.z); var school := []
	for i in 6: var f := bring("fish", Vector3(o.x + 6, -4, o.z), 1) as Wild; f.ring = 5.0; f.depth = 0.7; f.off = Vector3((i % 3 - 1) * 0.85, (i % 2) * 0.55, (i / 3) * 0.95); school.append(f)
	await wait(4.0); face(school[0].position); await shot("142_school"); var close := 0
	for a in school:
		for z in school:
			if a != z and a.position.distance_to(z.position) < 0.35: close += 1
	ok("a school keeps its shape", close == 0); school[0].hurt(20); ok("fish can be caught", main.drops.any(func(q): return q.k == "fish")); await wait(1.0); clear_beasts()
	o = await near_biome(Biomes.POND); clear_beasts(); var best := Vector3.INF
	for i in range(-40, 41, 3):
		for j in range(-40, 41, 3):
			var q := on(o + Vector3(i, 0, j))
			if main.land.biome(q.x, q.z) == Biomes.POND and (best == Vector3.INF or q.y < best.y): best = q
	print("deepest pond ", best.y); p.position = Vector3(best.x, -1.0, best.z); var sn := bring("snake", Vector3(best.x + 3, -0.1, best.z)) as Wild; sn.home = sn.position; main.hp = 100; ok("the snake shocks you in the water", await until(func(): face(sn.mid()); return main.hp < 95, 12.0)); await shot("143_snake"); clear_beasts()
	o = await near_biome(Biomes.ICELAKE); clear_beasts(); best = Vector3.INF
	for i in range(-48, 49, 3):
		for j in range(-48, 49, 3):
			var q := on(o + Vector3(i, 0, j))
			if main.land.frozen(q.x, q.z) and q.y < -3 and (best == Vector3.INF or q.distance_to(o) < best.distance_to(o)): best = q
	print("ice over ", best); p.position = Vector3(best.x, 0.4, best.z); await wait(0.5); var an := bring("angler", Vector3(best.x + 5, -2, best.z)) as Wild; an.home = an.position; main.hp = 100; await wait(6.0); ok("the anglerfish follows you under the ice", Vector2(an.position.x - p.position.x, an.position.z - p.position.z).length() < 4.0 and an.position.y < -1.0); ok("and cannot reach you", main.hp >= 100); main.clock = 0.86; face(Vector3(an.position.x, 0, an.position.z)); await wait(0.3); await shot("144_angler_night"); main.clock = 0.42; await wait(0.3); face(Vector3(an.position.x, 0, an.position.z)); await shot("145_angler_day")
	p.set_physics_process(false); p.position = Vector3(an.position.x + 3, -3.0, an.position.z); await wait(0.2); face(an.position + Vector3(0, 0.3, 0)); await shot("146_angler_under"); p.set_physics_process(true); clear_beasts()
	o = await near_biome(Biomes.TROPIC); clear_beasts(); main.herd.tick = 0; p.position.y = -2.0; await wait(4.0); var here: Array = main.herd.all.filter(func(q): return q is Wild); print("tropical ocean: ", here.map(func(q): return q.kind)); ok("nobody out of the water", here.all(func(q): return not q.kind in Wild.WET or q.position.y <= 0.0)); if here: p.set_physics_process(false); p.position = here[0].position + Vector3(1.5, 0.2, 1.5); await wait(0.4); face(here[0].position); await shot("147_tropic"); p.set_physics_process(true)
func part_ride() -> void: # elks
	main.clock = 0.42; main.demon.next = 999; var p: Player = main.player; var o := open_field(); clear_beasts()
	await at(o.x, o.z, o.x, o.z - 5); var e := bring("elk", on(o + Vector3(0, 0, -3.2))) as Wild; e.rotation.y = PI / 2; await wait(0.3); face(e.mid()); main.seek(); ok("you can climb on an elk", main.target.get("say", "") == "Climb on"); await shot("150_elk"); main.interact(); await wait(0.4); ok("and you are up", main.mount == e and p.position.y > main.land.y(p.position.x, p.position.z) + 0.8); p.yaw = PI; p.pitch = -0.2; await wait(1.8); await shot("151_riding")
	var from := e.position; main.robot_go = Vector2(0, -1); await wait(2.5); print("rode ", e.position.distance_to(from)); ok("it carries you quickly", e.position.distance_to(from) > 9.0); main.up_key = true; await wait(0.25); main.up_key = false; ok("it leaps", e.aloft or e.position.y > main.land.y(e.position.x, e.position.z) + 0.3); await wait(1.2)
	var tree := prop(["pine", "oak"]); p.yaw = 0; e.position = on(tree.p + Vector3(0, 0, 5)); e.vel = Vector3.ZERO; await wait(2.2); ok("it goes round a tree", Vector2(e.position.x - tree.p.x, e.position.z - tree.p.z).length() > 0.7); main.robot_go = Vector2.ZERO
	await wait(0.5); main.seek(); ok("E climbs down", main.target.get("what", "") == "down"); main.interact(); await wait(0.6); ok("beside it, on the ground", main.mount == null and p.position.distance_to(e.position) > 0.9 and p.is_on_floor()); await wait(1.0); ok("it waits for you", e.position.distance_to(p.position) < 6.0)
	var cp: Array = main.herd.pack().kept; ok("an elk you rode is remembered", cp.size() == 1 and cp[0].kind == "elk"); e.hurt(5); ok("hit it and it minds", e.mood == "angry"); clear_beasts()
func part_pets() -> void: # a gnome and its chores. The cabin is at c
	main.clock = 0.42; main.demon.next = 999; var p: Player = main.player; var o := open_field(); clear_beasts(); o = ground(c, Vector2(4, 9))
	await at(o.x, o.z, o.x, o.z - 3); var g := bring("gnome", on(o + Vector3(0, 0, -2.2))) as Wild; g.prank = 999; await wait(0.4); face(g.mid()); main.give("jam", 3); main.give("berry", 2); main.hand = "berry"; main.seek(); ok("you can offer it food", main.target.get("say", "") == "Offer berries"); main.interact(); ok("wrong food is handed back", main.count("berry") == 2 and g.trust == 0); await shot("152_offer")
	for i in 3: g.chew = 0; main.hand = "jam"; g.use()
	ok("jam wins it over", g.tame and main.count("jam") == 0); await wait(2.3); ok("and you name it", main.mode == "name"); main.typed = "Pebble"; await shot("153_name"); main.done_naming(); ok("it has a name", g.called == "Pebble")
	p.position = on(o + Vector3(7, 0, 4)); await wait(3.5); ok("it follows you", g.position.distance_to(p.position) < 5.0)
	# a trunk behind a closed door
	var tk := b.add_thing("trunk", ground(c, Vector2(0.4, 0.2)) + Vector3(0, 0.08, 0), 0.0); var door: Dictionary = b.pieces.filter(func(q): return q.kind == "door")[0]
	if door.open: b.toggle(door)
	g.position = ground(c, Vector2(1, 8)); p.position = ground(c, Vector2(4, 11)); await wait(0.5); face(g.mid()); g.use(); ok("told to gather wood", g.chore == "wood"); g.home = ground(c, Vector2(0, 8)); Engine.time_scale = 4.0
	ok("it knocks wood off a tree", await until(func(): return g.load_() > 0, 14.0)); print(g.position - c, " at work on ", g.spot_.get("k"), " ", (g.spot_.p - g.position) if g.spot_ else 0, " done ", g.done, " stuck ", g.stuck, " route ", g.route.size(), " able ", g.able); p.position = g.position + Vector3(1.5, 0.1, 1.8); await wait(0.2); face(g.mid()); await shot("154_work")
	g.sack = {"wood": 7}; ok("it fills up and carries it through the door into the trunk", await until(func(): return tk.box.get("wood", 0) >= 7, 14.0)); print("trunk ", tk.box, " gnome at ", g.position - c, " holds ", g.sack, " rooms ", b.room_at(tk.p), b.room_at(g.position), " way ", g.doorway(tk.p, g.position), " stores ", g.stores().size(), " store ", g.store.size(), " route ", g.route, " stuck ", g.stuck, " rest ", g.rest, " open ", door.open); await wait(6.0); ok("and comes out again", b.room_at(g.position) < 0); ok("closing the door behind it", not door.open)
	b.drop_thing(tk); g.sack = {"wood": 8}; g.route.clear(); g.store = {}; p.position = ground(c, Vector2(5, 10)); await wait(8.0); Engine.time_scale = 1.0; ok("with no trunk it brings it to you", g.position.distance_to(p.position) < 5.0 and g.load_() == 8); face(g.mid()); await shot("155_full"); var w0: int = main.count("wood"); g.use(); ok("and you take it", main.count("wood") == w0 + 8 and g.load_() == 0)
	g.owed = 100.0; g.chore = "stone"; await wait(0.3); ok("it worked while you were away", g.load_() == 8)
func part_shroom() -> void: # a Shroomie, a thief, and saving them
	main.clock = 0.42; main.demon.next = 999; var p: Player = main.player; var o := open_field(); clear_beasts(); var g := bring("gnome", on(o + Vector3(2, 0, 2))) as Wild; g.trust = 2; main.give("jam", 1); main.hand = "jam"; g.use(); g.called = "Pebble"; g.sack = {"stone": 8}; await wait(2.3); main.done_naming()
	await at(o.x, o.z, o.x, o.z - 5); var s := bring("shroomie", on(o + Vector3(0, 0, -2))) as Wild; main.give("cocoabean", 3); await wait(0.3)
	for i in 3: s.chew = 0; main.hand = "cocoabean"; s.use()
	ok("cocoa beans win a Shroomie", s.tame); await wait(2.3); main.done_naming(); var ln := bring("lion", on(o + Vector3(0, 0, -11))) as Wild; ln.phase = "run"; ln.think = 9; ln.mood = "angry"; var lh: float = ln.hp; ok("it spits at what is after you", await until(func(): face(ln.mid()); return ln.hp < lh, 8.0)); await shot("156_spit"); main.hp = 100
	ln.hurt(999); var saved: Dictionary = main.herd.pack(); ok("both are saved", saved.kept.size() == 2); main.save(); main.start(-1); await wait(1.0); m = main.magic; b = main.build; p = main.player
	var again: Array = main.herd.all.filter(func(q): return q is Wild and q.tame); ok("and still yours after loading", again.size() == 2 and again.any(func(q): return q.called == "Pebble" and q.load_() == 8))
	# somebody mischievous
	clear_beasts(); await at(o.x, o.z, o.x, o.z - 6); main.give("berry", 9); main.hand = ""; var th := bring("gnome", on(o + Vector3(0, 0, -6))) as Wild; th.prank = 0; ok("a wild one takes something and runs", await until(func(): return th.loot != "", 12.0)); await wait(0.5); face(th.mid()); await shot("157_thief"); ok("and drops it again", await until(func(): return th.loot == "", 12.0))
func part_nests1() -> void: await who(range(1, 6))
func part_nests2() -> void: await who(range(6, 11))
func part_nests3() -> void: await who(range(11, 15))
func who(l0: Array) -> void: # who lives where
	main.clock = 0.42; main.demon.next = 999; main.boost = "shade"; main.boost_t = 9999; var t0 := {}
	for k in l0:
		await near_biome(k); await wait(2.4); main.hp = 100
		var l: Array = main.herd.all.filter(func(q): return q.id != "" if q is Wild else q.kind == "fairy" and q.home.length() > 200); var n := {}
		for q in l: n[q.kind] = n.get(q.kind, 0) + 1; t0[q.kind] = true
		print("%s: %s, all beasts %d" % [Biomes.NAMES[k], n, main.herd.all.size()])
		var lost: Array = l.filter(func(q): return q is Wild and q.alive and (q.kind in Wild.WET and q.position.y > 0.05 or not q.kind in Wild.WET and q.position.y < main.land.y(q.position.x, q.position.z) - 0.7)); ok("  all where they belong", lost.is_empty()); if lost: print(lost.map(func(q): return [q.kind, q.position]))
	print("met ", t0.keys()); ok("nobody is left behind", main.herd.all.size() < 130)
	if l0[0] != 1: return
	var a := []; await near_biome(Biomes.MARSH)
	for q in main.herd.all: if q is Wild: a.append([q.id, q.home])
	await main.travel(Vector3(0, main.land.y(0, 0), 0)); await wait(1.5); await near_biome(Biomes.MARSH); ok("the same ones live there when you return", a.all(func(z): return main.herd.all.any(func(q): return q is Wild and q.id == z[0] and q.home.distance_to(z[1]) < 0.1)))

# ---------- the big spell update, 2026-12-27 ----------
func calm_field() -> Vector3:
	main.clock = 0.42; main.demon.next = 9999; var o := open_field(); clear_beasts()
	for q in main.herd.all.duplicate(): main.herd.all.erase(q); q.queue_free()
	for q in main.nature.near(o, 26): if q.gone < 0: main.nature.take(q, 1e9)
	for id in Kit.SPELLS: m.known[id] = 12
	main.tips = {"duck": 1, "plot": 1, "wing": 1, "scare": 1}; return o
func zap_(id: String, alt := false) -> bool: # did it go off?
	m.wait[id] = 0.0; var n: int = m.known[id]; m.cast(id, alt, true); return m.known[id] > n
func dummy(k: String, p: Vector3) -> Beast:
	var q := bring(k, on(p)); q.home = q.position; q.goal = q.position; return q
func part_spells1() -> void: # to fight with
	var o := await calm_field(); var p: Player = main.player
	ok("every spell has a picture, words and a place on the wheel", Kit.SPELLS.keys().all(func(id): return FileAccess.file_exists("res://ui/s_%s.png.import" % id) and Kit.SPELLS[id].size() == 6 and Kit.GROUPS.any(func(g): return id in g[2])) and Kit.GROUPS.all(func(g): return g[2].size() <= 14))
	await at(o.x, o.z + 6, o.x, o.z, o.y + 1.0)
	var y := dummy("yeti", o); await wait(0.1); y.hp = 150; face(y.mid())
	ok("Quillshot", zap_("quills")); await wait(0.1); await shot("200_quills"); await wait(0.4); ok("quills hurt", y.hp < 150)
	y.position = on(o); face(y.mid()); ok("Frostbreath", zap_("freeze")); await wait(0.35); await shot("201_frozen"); var was := y.position; await wait(0.8); ok("a frozen yeti stays put", y.position.distance_to(was) < 0.05 and y.iced)
	var h0 := y.hp; await at(o.x, o.z + 2.4, o.x, o.z, o.y + 1.4); ok("Trollstomp", zap_("quake")); await shot("202_shatter"); ok("stomping on something frozen shatters it", m.mixes.has("Shatter") and h0 - y.hp > 30)
	y.hp = 150; y.position = on(o); y.still = 9; await at(o.x, o.z + 7, o.x, o.z, o.y + 1.4); h0 = y.hp; ok("Stormcall", zap_("storm")); await shot("203_storm"); ok("lightning hurts", y.hp < h0)
	y.still = 0; await at(o.x, o.z + 4, o.x, o.z, o.y + 1.4); zap_("gust", true); await wait(0.2); face(y.mid()); zap_("storm"); ok("Thunderhead", m.mixes.has("Thunderhead"))
	y.hp = 150; y.still = 0; var d0 := y.position.distance_to(p.position); ok("Lionsroar", zap_("roar")); await wait(1.8); ok("it runs, %.1f m further" % (y.position.distance_to(p.position) - d0), y.position.distance_to(p.position) > d0 + 3)
	main.herd.all.erase(y); y.queue_free()
	var l := []
	for i in 3: l.append(dummy("porcubean", o + Vector3(cos(i * 2.1) * 6, 0, sin(i * 2.1) * 6)))
	await at(o.x, o.z + 9, o.x, o.z, o.y); ok("Whirlpool", zap_("flush")); await wait(1.2); await shot("204_whirl"); await wait(1.6)
	var c0: Vector3 = main.arts.temps[0].n.global_position if main.arts.temps else o; print("pulled to ", l.map(func(q): return snappedf(q.position.distance_to(c0), 0.1)))
	ok("it drags them together", l.filter(func(q): return q.position.distance_to(c0) < 3.8).size() >= 2)
	ok("Great Sigh", zap_("sigh")); await wait(0.6); ok("they stop and stare", l.all(func(q): return q.still > 0)); await shot("205_sigh")
	main.hp = 100; ok("Shellback", zap_("shell")); main.damage(10); ok("the shell takes it", main.hp > 99.9); main.arts.guard = 0
	ok("Thorncoat", zap_("thorns")); l[0].position = p.position + Vector3(1, 0, 0); h0 = l[0].hp; main.damage(4); ok("thorns prick back", l[0].hp < h0 or not l[0].alive); zap_("quills"); ok("Quillstorm", m.mixes.has("Quillstorm"))
	ok("Inkveil", zap_("ink") and main.feel("shade")); await wait(0.15); await shot("206_ink")
	main.damage(1); main.arts.auras.clear(); main.boost = "strong"; main.boost_t = 9; ok("strong food makes spells hit harder", main.might() > 1.5); main.boost = "hard"; main.hp = 100; main.damage(20); ok("hard skin halves it", absf(main.hp - 90) < 1.0); main.boost = ""
func part_spells2() -> void: # getting about
	var o := await calm_field(); var p: Player = main.player; main.robot_go = Vector2.ZERO
	await at(o.x, o.z + 6, o.x, o.z, o.y + 1.5); var z0 := p.position
	ok("Sharkrush", zap_("rush")); await wait(0.6); ok("you shoot forward", p.position.distance_to(z0) > 4)
	z0 = p.position; await at(o.x, o.z + 8, o.x, o.z - 3, o.y + 1.5); z0 = p.position; ok("Shadowstep", zap_("blink")); await wait(0.2); ok("you are over there, on the ground", p.position.distance_to(z0) > 6 and absf(p.position.y - on(p.position).y) < 1.2)
	await at(o.x, o.z, o.x, o.z - 5, o.y + 9); p.position = on(o); ok("Beanstalk", zap_("stalk")); await wait(2.2); await shot("210_stalk"); ok("it lifts you", p.position.y > o.y + 6 and p.is_on_floor()); p.pitch = -0.9; await wait(0.1); await shot("211_from_up")
	var top := p.position.y; m.wait["quake"] = 0; p.velocity = Vector3(5, 5, 0); await wait(0.35); zap_("quake"); await until(func(): return p.is_on_floor(), 3); await wait(0.1); ok("a stomp from up there is Skyfall", m.mixes.has("Skyfall") or p.position.y > top - 4)
	zap_("stalk"); await wait(4.5); ok("the stalk goes back down", not main.arts.temps.any(func(t): return t.kind == "stalk"))
	await at(o.x, o.z + 4, o.x, o.z, o.y); ok("Bouncecap", zap_("bounce")); await wait(0.2); await shot("212_bounce")
	var pad: Dictionary = main.arts.temps.filter(func(t): return t.kind == "bounce")[0]; p.position = pad.n.global_position + Vector3(0, 2.5, 0); p.velocity = Vector3.ZERO; var hi := 0.0
	for i in 100: await get_tree().process_frame; hi = maxf(hi, p.position.y - pad.n.global_position.y)
	ok("it throws you up, %.1f m" % hi, hi > 4)
	await at(o.x + 5, o.z + 5, o.x, o.z, o.y + 1); ok("Demonwing", zap_("wing")); main.up_key = true; await wait(1.4); ok("Space climbs", p.position.y > on(p.position).y + 4); await shot("213_wing"); main.up_key = false; main.arts.auras.clear(); await until(func(): return p.is_on_floor(), 5)
	ok("Moonstep", zap_("moonstep")); zap_("gust"); ok("Moonshot", m.mixes.has("Moonshot")); await wait(0.5); main.arts.auras.clear(); await until(func(): return p.is_on_floor(), 9)
	ok("Bigstep", zap_("stride")); await at(o.x, o.z + 8, o.x, o.z); z0 = p.position; main.robot_go = Vector2(0, -1); await wait(1.0); main.robot_go = Vector2.ZERO; ok("long steps, %.1f m a second" % p.position.distance_to(z0), p.position.distance_to(z0) > 6.0)
	for id in ["gills", "wind"]: ok(Kit.SPELLS[id][0], zap_(id))
	# a wall to pull yourself to, and a boulder
	main.bag["wood"] = 200; await at(o.x, o.z + 7, o.x, o.z - 2, o.y + 1.6); ok("Raise a Hut", zap_("hut")); await wait(0.4); await shot("214_hut"); ok("a whole house: walls, roof, door and window", b.rooms.size() == 1 and b.rooms[0].roof and b.pieces.any(func(q): return q.kind == "door") and b.pieces.any(func(q): return q.kind == "window") and main.count("wood") == 174); print("wood left ", main.count("wood"))
	var mid := Vector3.ZERO
	for q in b.rooms[0].top: mid += q / b.rooms[0].top.size()
	await at(mid.x, mid.z + 13, mid.x, mid.z, mid.y + 1.2); z0 = p.position; ok("Vinegrab", zap_("vine")); await wait(0.25); await shot("215_vine"); await wait(1.4); ok("the vine pulls you there", p.position.distance_to(z0) > 7 and p.pull.is_empty())
	await at(mid.x, mid.z, mid.x, mid.z - 1); p.position.y = mid.y - 2.4; await wait(0.5); ok("the hut is safe to be in", main.safe); await shot("216_in_hut")
func part_spells3() -> void: # land, building and handy ones
	var o := await calm_field(); var p: Player = main.player
	await at(o.x, o.z + 6, o.x, o.z - 5, o.y); ok("Ridge", zap_("ridge")); await wait(0.3); await at(o.x + 8, o.z + 6, o.x, o.z - 1, o.y + 1); await shot("220_ridge")
	await at(o.x, o.z + 6, o.x, o.z - 5, o.y + 1); ok("Flatland", zap_("flat")); await wait(0.3); await shot("221_flat")
	await at(o.x, o.z + 9, o.x, o.z + 3, o.y + 1.6); p.pitch = 0.12; ok("Lightbridge", zap_("bridge")); await wait(0.3); await shot("222_bridge")
	var br: Dictionary = main.arts.temps.filter(func(t): return t.kind == "bridge")[0]; p.position = br.n.global_transform * Vector3(0, 0.3, -8); p.velocity = Vector3.ZERO; await wait(0.8); ok("it holds you, %.1f m up" % (p.position.y - on(p.position).y), p.is_on_floor() and p.position.y > on(p.position).y + 0.5)
	main.arts.gone(br); await at(o.x - 8, o.z + 4, o.x - 14, o.z); ok("Frosthouse", zap_("dome")); await wait(0.6); await shot("223_dome"); ok("nothing gets in, and you are safe", main.safe and main.arts.in_dome(p.position)); m.cast("home", true, true); ok("but it is no home", main.home.distance_to(p.position) > 3)
	zap_("dome"); ok("and it lets you out", not main.arts.temps.any(func(t): return t.kind == "dome"))
	main.bag["wood"] = 60; await at(o.x + 8, o.z + 4, o.x + 8, o.z); p.pitch = -0.6; b.add_piece(b.piece("wall", "wood", [Vector3(o.x + 6, o.y, o.z), Vector3(o.x + 10, o.y, o.z), Vector3(o.x + 10, o.y + 2.6, o.z), Vector3(o.x + 6, o.y + 2.6, o.z)], [Vector3(o.x + 6, o.y, o.z - 0.3), Vector3(o.x + 10, o.y, o.z - 0.3), Vector3(o.x + 10, o.y + 2.6, o.z - 0.3), Vector3(o.x + 6, o.y + 2.6, o.z - 0.3)])); await wait(0.1); face(Vector3(o.x + 8, o.y + 2.3, o.z))
	ok("Brightbrush", zap_("brush", true)); await wait(0.2); await shot("224_brush"); ok("paint without paint", b.pieces[-1].tint != Color.WHITE)
	main.bag["sand"] = 9; ok("Sandglass", zap_("glass") and main.count("jar") > 0)
	main.give("clay", 1); ok("Twice", zap_("twice") and main.count("clay") == 2)
	await at(o.x, o.z + 4, o.x, o.z, o.y); ok("Potcall", zap_("potcall")); await wait(0.3); await shot("225_pot"); ok("a real cauldron", b.things[-1].kind == "cauldron"); main.save(); ok("one that is not saved", b.pack().things.is_empty()); main.arts.fade_pot(main.arts.temps.filter(func(t): return t.kind == "pot")[0]); ok("and goes away", b.things.is_empty())
	var tr := b.add_thing("trunk", on(o + Vector3(-9, 0, -4)), 0.0); tr.box = {"clay": 3}; await at(o.x + 9, o.z + 6, o.x, o.z); ok("Far Pocket", zap_("pocket")); await wait(0.2); ok("opens a trunk from afar", main.mode == "store" and main.store.box.has("clay")); main.play()
	main.last_kind = "pine"; ok("Seekspark", zap_("seek")); await wait(1.0); await shot("226_seek"); ok("the other way finds something old", zap_("seek", true))
	main.hp = 30; ok("Mend", zap_("mend") and main.hp > 50)
	ok("Sprout", (func() -> bool: p.pitch = -0.6; p.cam.rotation.x = -0.6; return zap_("sprout")).call()); await wait(0.5); await shot("227_sprout")
	var pine := prop(["pine", "oak"]); await bump(pine); ok("Timber", zap_("timber")); await wait(0.3)
	var q := bring("gnome", on(o + Vector3(12, 0, 12))); q.tame = true; q.kept = true; q.chore = "stay"; await at(o.x - 30, o.z - 20, o.x, o.z); ok("Come Here", zap_("call")); await wait(0.6); print("gnome now %.1f m away" % q.position.distance_to(p.position)); ok("your gnome comes", q.chore == "follow" and (q.position.distance_to(p.position) < 12 or q.pace > 1))
	m.wait["glow"] = 0; m.cast("glow", false, true); var orbs := m.orbs.size(); ok("Echo", zap_("echo")); ok("repeats your last spell", m.orbs.size() >= orbs and main.arts.last == "glow")
	main.clock = 0.9; await wait(0.2); ok("Nightlure", zap_("flare")); await wait(2.0); await shot("228_flare"); ok("Turn the Sun", zap_("turnsun")); await until(func(): return main.skip < 0, 8); ok("morning, %.2f" % main.clock, main.clock > 0.27 and main.clock < 0.3)
func part_spells4() -> void: # picking them up, the wheel and the satchel
	var o := await calm_field(); var p: Player = main.player; m.known = {}; m.deeds = {}; main.slots = ["", "", "", "", "", "", "", "", ""]
	await at(o.x, o.z + 4, o.x, o.z, o.y + 0.5); var pb := dummy("porcubean", o); pb.set_process(false); await wait(2.4); await shot("230_watching"); ok("watching teaches a little at a time", m.deeds.get("quills", 0) > 0); await until(func(): return m.known.has("quills"), 7); ok("and then you know Quillshot", m.known.has("quills")); await wait(0.6); await shot("231_learned")
	ok("it goes on your bar", "quills" in main.slots)
	for id in Kit.SPELLS: m.known[id] = randi() % 40
	main.hud.fans.clear(); main.tips = {}; tap(KEY_F, 0.0) if false else press(KEY_F, true); await wait(0.1); ok("F opens the wheel", main.wheel_on)
	main.wheel_at = Vector2.from_angle(-PI / 2 + TAU / 6) * 90; await wait(0.1); main.wheel_at *= 2.1; await wait(0.15); await shot("232_wheel"); var want: String = main.hud.wheel_pick; press(KEY_F, false); await wait(0.1); ok("letting go holds the spell: " + want, want != "" and main.slot_spell() == want and not main.wheel_on)
	main.open("spells"); await wait(0.15); await shot("233_panel"); main.play()
	m.known = {"split": 3, "glow": 1, "quills": 0}; m.deeds = {"thorns": 2, "vine": 1}; main.open("spells"); await wait(0.15); await shot("235_panel_new"); main.play()
	main.arts.auras = {"stride": 40.0, "gills": 80.0, "thorns": 9.0}; main.arts.guard = 30.0; main.boost = "owl"; main.boost_t = 100; await wait(0.1); await shot("236_feelings")
func part_farm() -> void:
	var o := await calm_field(); var p: Player = main.player
	for k in Wares.CROPS: main.bag[k] = 3
	main.bag["wood"] = 20; var beds := []
	for i in 6:
		await at(o.x - 5 + (i % 3) * 3.2, o.z + 5.0 - (i / 3) * 4.0, o.x - 5 + (i % 3) * 3.2, o.z + 2.2 - (i / 3) * 4.0, o.y); var ok_ := zap_("furrow")
		if i == 0: ok("Furrow makes a garden bed", ok_ and b.things.size() == 1 and main.count("wood") == 19)
	beds = b.things.filter(func(t): return t.kind == "plot"); print("%d beds" % beds.size()); ok("beds never overlap", beds.all(func(x): return beds.all(func(y): return x == y or x.p.distance_to(y.p) > 1.2)))
	var t: Dictionary = beds[0]; await at(t.p.x, t.p.z + 2, t.p.x, t.p.z, t.p.y); main.seek(); ok("E offers to plant", main.target and main.target.what == "plot"); main.seed_ = "berry"; main.interact(); ok("planted, one berry gone", t.crop == "berry" and main.count("berry") == 2)
	await wait(0.2); await shot("240_planted"); main.seek(); main.interact(); ok("not ready yet", t.crop == "berry")
	var crops := ["berry", "mushroom", "greenbean", "moonbell", "fiber", "glowcap"]
	for i in beds.size(): beds[i].crop = crops[i]; beds[i].g = 0.5; b.fill_plot(beds[i])
	var mid := Vector3.ZERO
	for q in beds: mid += q.p / beds.size()
	await at(mid.x, mid.z + 6.5, mid.x, mid.z, mid.y); await shot("241_half"); face(mid); ok("Raincall", zap_("rain")); await wait(1.5); await shot("242_rain"); ok("rain wets them", beds.filter(func(q): return q.wet > 0.5).size() >= 3)
	var dry: Dictionary = {"kind": "plot"}; dry = beds[0]; dry.g = 0.0; dry.wet = 0.0; beds[1].g = 0.0; beds[1].wet = 1.0; b.grow(0.05); ok("wet beds grow three times as fast", beds[1].g > dry.g * 2.9)
	var pk: Dictionary = b.pack(); ok("beds are saved", pk.things[1][5][0] == "mushroom" and pk.things[1][5][1] > 0)
	main.skip = 0.79; await until(func(): return main.skip < 0, 8); b.grow(0.5); await wait(0.2); ok("they ripen as time goes by", beds.all(func(q): return q.g >= 1)); main.clock = 0.42; await wait(0.2); await shot("243_ripe")
	var had: int = main.count("mushroom"); await at(beds[1].p.x, beds[1].p.z + 2, beds[1].p.x, beds[1].p.z, beds[1].p.y); main.seek(); main.interact(); ok("picking gives more than you planted", main.count("mushroom") == had + 4 and beds[1].crop == "")
	await at(mid.x, mid.z + 2.0, mid.x, mid.z, mid.y); ok("Gatherlight picks the rest", zap_("fetch") and beds.filter(func(q): return q.crop != "").size() < 3); ok("Sow plants them again", zap_("sow") and beds.filter(func(q): return q.crop != "").size() >= 4); await wait(0.2); await shot("244_sown")
	# sleeping the night away
	main.clock = 0.86; var bed := b.add_thing("furbed", on(o + Vector3(8, 0, 8)), 0.3); await at(bed.p.x + 1.9, bed.p.z, bed.p.x, bed.p.z, bed.p.y + 0.3); main.seek(); ok("a bed offers sleep at night", main.target and main.target.what == "sleep"); await shot("245_bed"); var day: int = main.days; main.interact(); await wait(4.0); ok("and then it is morning, a day later", main.clock > 0.26 and main.clock < 0.3 and main.days == day + 1 and main.black < 0.05)
func part_goblin() -> void:
	var o := await calm_field(); var p: Player = main.player
	var g: Wild = dummy("goblin", o); g.set_process(false); g.rotation.y = PI + 0.5; await at(o.x, o.z + 1.9, o.x, o.z, o.y + 0.65); await shot("250_goblin"); g.rotation.y = 0.6; await wait(0.1); await shot("251_back")
	var g2: Wild = dummy("goblin", o + Vector3(1.2, 0, -0.4)); g2.v = 1; g2.set_process(false); g2.rotation.y = PI - 0.4; g.rotation.y = PI + 0.2; await at(o.x + 0.6, o.z + 3.0, o.x + 0.6, o.z, o.y + 0.7); await shot("252_two"); main.herd.all.erase(g2); g2.queue_free(); g.set_process(true)
	main.bag = {"berry": 9, "clay": 6, "wood": 1}; main.hand = "berry"; g.position = on(o + Vector3(0, 0, -9)); g.prank = 0; main.home = Vector3.INF
	await at(o.x, o.z, o.x, o.z - 9, o.y + 0.6); await wait(1.2); var was := g.position; await wait(0.6); ok("it freezes while you look at it", g.position.distance_to(was) < 0.6 and g.spot_.has("you")); await shot("253_caught_looking")
	p.yaw += PI; await until(func(): return g.loot != "", 9.0); ok("and robs you from behind", g.loot == "clay" and main.count("clay") < 6 and main.count("berry") == 9); face(g.mid()); await wait(0.5); await shot("254_runs"); ok("it runs away with it", g.position.distance_to(p.position) > 1.5)
	g.rest = 0; await wait(0.3); ok("goblins share what they get away with", main.stolen.get("clay", 0) > 0 and g.loot == ""); main.save(); ok("and that is saved", main.herd.sacks().get("clay", 0) > 0)
	g.position = on(p.position + Vector3(0, 0, -3)); g.hurt(3); await wait(2.5); var on_ground: int = main.drops.filter(func(q): return q.k == "clay").size(); print("%d clay in the bag, %d on the ground" % [main.count("clay"), on_ground]); ok("hit one and it all comes back", main.count("clay") + on_ground == 6 and main.stolen.is_empty())
	var tr := b.add_thing("trunk", on(o + Vector3(-12, 0, 0)), 0.0); tr.box = {"stone": 9}; g.mood = "calm"; g.mood_t = 0; g.prank = 0; g.spot_ = {}; g.position = on(o + Vector3(-12, 0, 5)); await at(o.x + 14, o.z, o.x, o.z); await until(func(): return tr.box.stone < 9, 9.0); ok("it goes through a trunk left outside", tr.box.stone < 9)
	g.loot = ""; g.prank = 0; g.mood = "calm"; g.spot_ = {}; b.add_thing("scarebeast", on(o + Vector3(-12, 0, 2)), 0.0); g.position = on(o + Vector3(-12, 0, 5)); await wait(2.5); ok("a Scarebeast keeps it off", g.position.distance_to(on(o + Vector3(-12, 0, 2))) > 5)
	main.stolen = {"stone": 9}; g.position = on(o); g.hurt(99); ok("a goblin that falls gives everything back", main.stolen.is_empty())
func part_slide() -> void: # ice, crouching, and ice you make
	var p: Player = main.player; var q := find_site("sandcastle"); main.demon.next = 9999; main.clock = 0.42; var pl: Dictionary = main.sites.plans[q]; p.position = pl.p + Vector3(0, 30, 0); main.land_at(Vector3(pl.p.x, 30, pl.p.z)); clear_beasts()
	var xf: Transform3D = main.sites.up[q].xf; p.position = xf * Vector3(0, 0.4, 6.6); await wait(0.4); face(xf * Vector3(0, 1.0, 0)); await shot("260_door"); main.robot_go = Vector2(0, -1); await wait(1.6); var stand := (xf.affine_inverse() * p.position).z
	p.position = xf * Vector3(0, 0.4, 6.6); p.velocity = Vector3.ZERO; await wait(0.2); face(xf * Vector3(0, 0.9, 0)); p.sit_low(true); await wait(2.6); var low := (xf.affine_inverse() * p.position).z; main.robot_go = Vector2.ZERO; print("standing gets to %.1f, crouching to %.1f" % [stand, low]); ok("the sandcastle door is too low to walk through", stand > 3.4); ok("but you can crouch through it", low < 3.0)
	await shot("261_inside"); p.position = xf * Vector3(0, 0.1, 3.6); await wait(0.1); p.sit_low(false); ok("you cannot stand up under the door", p.duck); p.position = xf * Vector3(0, 0.1, 2.2); await wait(0.1); p.sit_low(false); ok("you can inside", not p.duck)
	var ice := await near_biome(Biomes.ICELAKE); clear_beasts(); var best := Vector3.INF
	for i in 400:
		var z := ice + Vector3(cos(i * 2.4), 0, sin(i * 2.4)) * i * 0.2
		if range(8).all(func(a): return main.land.frozen(z.x + cos(a * 0.785) * 7, z.z + sin(a * 0.785) * 7) and main.land.y(z.x + cos(a * 0.785) * 7, z.z + sin(a * 0.785) * 7) < 0.3): best = z; break
	if best == Vector3.INF: best = ice
	p.position = Vector3(best.x, 0.5, best.z); p.velocity = Vector3.ZERO; await wait(0.8); print("on the ice at %.2f" % p.position.y); main.robot_go = Vector2(0, -1); await wait(1.0); ok("ice is slippery underfoot", p.icy); main.robot_go = Vector2.ZERO; var a0 := p.position; await wait(0.9); var slid := p.position.distance_to(a0); ok("you keep sliding, %.1f m" % slid, slid > 1.2); await shot("262_ice")
	# floes
	for id in Kit.SPELLS: m.known[id] = 12
	var sea := await near_biome(Biomes.LAKE); clear_beasts(); await at(sea.x, sea.z, sea.x + 5, sea.z); p.position.y = 1.2
	var go := func() -> bool:
		for i in 24:
			face(p.position + Vector3(cos(i * 0.26) * 4, -0.6, sin(i * 0.26) * 4)); if zap_("freeze"): return true
		return false
	ok("Frostbreath makes a floe", go.call()); await wait(0.2); await shot("263_floe"); var fl: Array = main.arts.temps.filter(func(t): return t.kind == "ice")
	if fl: p.position = fl[0].n.global_position + Vector3(0, 1.0, 0); p.velocity = Vector3.ZERO; await wait(0.8); ok("and it carries you", p.is_on_floor() and not p.wet); fl[0].t = 0.05; await wait(0.8); ok("until it is gone", p.position.y < 0.0)
func part_wares() -> void: # everything new that you can set down
	p_staff(false)
	var o := await calm_field(); var l := ["lantern", "candle", "moonbasin", "toadstool", "quillpost", "sharkjaw", "fishrack", "fishbowl", "brightjar", "fairyjar", "hourglass", "campfire", "littletree", "beanpot", "crate", "potiontable", "banner", "bluebanner", "desk", "boneseat", "sunthrone", "fursofa", "furbed", "scarebeast", "toothpost", "glowpost", "stonelamp", "bonelamp"]
	ok("all of them have a size", l.all(func(k): return Build.SOLID.has(k)))
	for pg in 4:
		for t in b.things.duplicate(): b.drop_thing(t)
		var x := -3.4
		for k in l.slice(pg * 7, pg * 7 + 7):
			var w := maxf(Build.SOLID[k].x, 0.5); x += w / 2 + 0.12; b.add_thing(k, on(o + Vector3(x, 0, 0)), 0.25); x += w / 2 + 0.12
		await at(o.x, o.z + 4.6, o.x, o.z, o.y + 0.7); main.hud.visible = false; await shot("27%d_wares" % pg)
		main.clock = 0.9; await wait(0.2); await shot("27%d_wares_night" % pg); main.clock = 0.42; await wait(0.1)
	main.hud.visible = true; p_staff(true)
func p_staff(on_: bool) -> void:
	for z in main.player.cam.get_children(): if z is Node3D: z.visible = on_
func part_jars() -> void: # throwing things
	var o := await calm_field(); var p: Player = main.player
	for k in ["firejar", "goojar", "stormjar", "sleepjar", "inkjar", "quillball", "smokejar", "bouncejar", "growjar"]:
		main.bag[k] = 2; main.hand = k; main.hp = 100; var y := dummy("troll", o); y.set_process(true); y.think = 9; await at(o.x, o.z + 7.5, o.x, o.z, o.y + 0.9); y.position = on(o); var h0 := y.hp
		main.use_item(false); ok("throwing uses one " + k, main.count(k) == 1); await wait(0.62); await shot("28_" + k); await wait(0.5)
		match k:
			"firejar", "stormjar", "quillball": ok(k + " hurts", y.hp < h0)
			"goojar", "inkjar", "sleepjar": ok(k + " holds it", y.still > 0)
			"smokejar": ok("smoke hides you", main.feel("shade"))
			"bouncejar": ok("something to jump on", main.arts.temps.any(func(t): return t.kind == "bounce"))
		main.herd.all.erase(y); y.queue_free(); main.arts.auras.clear()

# ---------- hobbies ----------
func hold_(k: String) -> void:
	main.bag[k] = maxi(main.count(k), 1); main.sel = -1; main.hand = k; main.hobby.cool = 0.0; await wait(0.1)
func shore() -> Array: # somewhere to stand, and the water in front of it
	for r in range(20, 700, 6):
		for i in 24:
			var a := i * TAU / 24
			var p := on(Vector3(cos(a) * r, 0, sin(a) * r))
			if p.y < 0.35 or p.y > 1.6 or main.land.biome(p.x, p.z) in [Biomes.ICELAKE, Biomes.SNOWPINE] or main.sites.holds(p, 6.0): continue
			for j in 8:
				var o := Vector3(cos(j * TAU / 8), 0, sin(j * TAU / 8))
				if range(4, 11).all(func(z): return main.land.y(p.x + o.x * z, p.z + o.z * z) < -0.5): return [p, p + o * 8]
	return []
func part_fishing() -> void:
	main.clock = 0.42; main.demon.next = 9999
	var h: Hobby = main.hobby
	var s := shore()
	ok("there is a shore to fish from", s.size() == 2)
	if s.is_empty(): return
	clear_beasts(); main.roam.arrive(s[0]); await at(s[0].x, s[0].z, s[1].x, s[1].z, 0.0)
	await hold_("rod"); ok("the rod is in your hand", h.gear_kind == "rod" and not main.player.staff.visible)
	main.act(true, false); ok("the line goes out", h.line_on); await wait(1.0); await shot("30_waiting"); ok("the float is on the water", h.phase == "wait" and absf(h.bob.position.y) < 0.2)
	h.fly.when = 0.0; await wait(0.15); ok("something bites", h.phase == "bite"); await shot("30_bite")
	main.act(true, false); ok("hooked", h.phase == "reel")
	h.hold = true; h.run = 9.0; await wait(1.6); ok("the line snaps if you never let go", h.phase == "")
	h.hold = false; var fishes := 0
	for n in 3:
		h.cool = 0; main.act(true, false); await wait(0.9); h.fly.when = 0.0; await wait(0.15); main.act(true, false)
		var t := 0.0
		while h.phase == "reel" and t < 22: h.hold = h.run <= 0 and h.strain < 0.8; await get_tree().process_frame; t += get_process_delta_time(); if n == 0 and t > 1.4 and t < 1.45: await shot("30_reel")
		fishes += int(not h.caught.is_empty() and h.phase == ""); print("reeled in ", t, " ", h.caught)
	var all := 0
	for k in h.caught: all += h.caught[k]
	ok("three catches out of three", all == 3)
	h.cool = 0; main.act(true, false); await wait(0.9); main.player.position.x += 40; await wait(0.2); ok("walking off brings the line in", not h.line_on)
	await at(s[0].x, s[0].z, s[1].x, s[1].z, 0.0); h.cool = 0; main.act(true, false); await wait(0.3); main.hand = ""; await wait(0.2); ok("putting the rod away does too", not h.line_on and main.player.staff.visible)
	face(s[0] - (s[1] - s[0]) + Vector3(0, 0.5, 0)); await hold_("rod"); main.act(true, false); ok("no fishing on dry land", not h.line_on)
	var got := {}
	h.caught.clear()
	for i in 600: var k := h.catch_(s[1]); got[k] = got.get(k, 0) + 1
	print(got); ok("old things turn up too", Hobby.KNACKS.all(func(k): return got.has(k)))
	m.known["fishcall"] = 0; await at(s[0].x, s[0].z, s[1].x, s[1].z, 0.0); main.hand = ""; main.drops.clear(); m.cast("fishcall", false, true); await wait(0.5); ok("fish come when called", main.drops.size() > 0); await shot("30_fishcall")
func part_stars() -> void:
	var o := await calm_field(); var h: Hobby = main.hobby
	m.known = {}
	var t := b.add_thing("telescope", on(o), 0.4); await at(o.x + 1.3, o.z + 1.8, o.x, o.z, o.y + 1.1); await shot("31_telescope"); main.seek(); ok("E looks through it", main.target.get("what", "") == "touch")
	main.interact(); ok("not by day", main.mode == "play"); main.clock = 0.95; await wait(0.3); main.interact(); await wait(0.2); ok("at night it opens", main.mode == "stars"); await shot("31_sky")
	for k in Hobby.SKY:
		if Hobby.SKY[k][5] > 0: continue
		h.aim_ = Vector2(Hobby.SKY[k][2], Hobby.SKY[k][3]); h.wide = 34; h.chart = k; h.from_ = []; await wait(0.05)
		for l in Hobby.SKY[k][7]:
			click(h.spot(Hobby.star_way(k, l[0]), main.hud)); await wait(0.03); click(h.spot(Hobby.star_way(k, l[1]), main.hud)); await wait(0.03); h.from_ = []
		ok(Hobby.SKY[k][0] + " found by clicking its stars", k in h.stars)
		if k == "boat": main.hud.fans.clear(); await shot("31_boat")
	ok("and each taught a spell", ["pocket", "potcall", "seek", "wind", "mend", "flare"].all(func(q): return m.known.has(q)))
	main.play()
	for l in Hobby.LENSES: main.give(l, 1)
	main.hud.fans.clear(); main.seek(); main.interact(); await wait(0.1); ok("lenses go in", h.lens == 3 and main.count("starlens") == 0)
	for i in 5:
		var v := h.up_at(i); h.aim_ = Vector2(rad_to_deg(atan2(-v.x, -v.z)), rad_to_deg(asin(v.y))); h.wide = 14; await wait(0.08); click(h.spot(v, main.hud)); await wait(0.05)
		ok("saw " + Hobby.PLANETS[i][0], h.sighted.has(Hobby.PLANETS[i][0]) and main.feel(Hobby.PLANETS[i][2]))
		if i == 2: main.hud.fans.clear(); await shot("31_planet")
	for i in 4:
		var f: Array = Hobby.FAR_[i]; h.aim_ = Vector2(f[2], f[3]); h.wide = 14; await wait(0.08); click(h.spot(Hobby.way(f[2], f[3]), main.hud)); await wait(0.05); ok("saw " + f[0], h.sighted.has(f[0]))
		if i == 1: main.hud.fans.clear(); await shot("31_galaxy")
	for k in Hobby.SKY:
		if k in h.stars: continue
		h.aim_ = Vector2(Hobby.SKY[k][2], Hobby.SKY[k][3]); h.wide = 34; await wait(0.05)
		for l in Hobby.SKY[k][7]: h.join([k, l[0]], [k, l[1]])
	ok("all twelve", h.stars.size() == 12 and m.known.has("starfall") and m.known.has("comet") and m.known.has("eclipse"))
	var apart := 99.0
	for k in Hobby.SKY:
		for j in Hobby.SKY:
			if j <= k: continue
			for i in Hobby.SKY[k][6].size():
				for q in Hobby.SKY[j][6].size(): apart = minf(apart, rad_to_deg(Hobby.star_way(k, i).angle_to(Hobby.star_way(j, q))))
	print("closest two shapes ", apart); ok("no two shapes run into each other", apart > 2.5)
	main.play(); main.hud.fans.clear(); await at(o.x, o.z + 5, o.x, o.z); main.player.yaw = deg_to_rad(124); main.player.pitch = 0.42; main.player.rotation.y = main.player.yaw; main.player.cam.rotation.x = 0.42; await wait(0.3); await shot("31_overhead")
	await at(o.x, o.z + 9, o.x, o.z, o.y + 1); var y := dummy("troll", o + Vector3(0, 0, 3)); y.set_process(false); var h0 := y.hp; ok("starfall goes off", zap2("starfall")); await wait(0.35); await shot("31_starfall"); await wait(1.2); print("troll ", h0, " -> ", y.hp, " at ", y.position, " you ", main.player.position, " foes ", main.arts.foes(y.position, 3).size()); ok("starfall hurts", y.hp < h0)
	main.herd.all.erase(y); y.queue_free(); var y0: float = main.player.position.y; main.player.pitch = 0.5; main.player.cam.rotation.x = 0.5; ok("comet goes off", zap2("comet")); await wait(0.5); ok("and lifts you", main.player.position.y > y0 + 2.5); await wait(2.5)
	main.arts.auras.clear(); ok("eclipse goes off", zap2("eclipse")); await wait(1.5); ok("and hides you", main.feel("shade")); await shot("31_eclipse")
	var s0 := h.pack(); h.unpack(bytes_to_var(var_to_bytes(s0))); ok("the sky is remembered", h.stars.size() == 12 and h.lens == 3)
func zap2(id: String) -> bool:
	if not m.known.has(id): m.known[id] = 10
	return zap_(id)
func part_tools() -> void:
	var o := await calm_field(); var h: Hobby = main.hobby; var n: Nature = main.nature
	for k in ["rake", "rainrake", "fairyrake", "hammer", "stormhammer", "quakehammer", "wrench", "moonwrench", "sketchbook", "rod", "brightrod"]: await at(o.x, o.z + 4, o.x, o.z, o.y + 1.2); await hold_(k); await shot("32_" + k)
	var fl := prop(["flowers"]); await at(fl.p.x + 1.5, fl.p.z, fl.p.x, fl.p.z, fl.p.y); main.hand = ""; main.seek(); print(main.target.get("say", "")); await hold_("rake"); main.act(true, false); await wait(0.2)
	ok("the rake picks flowers", fl.gone >= 0 and main.bag.keys().any(func(k): return k.ends_with("flower"))); await shot("32_raking")
	var p := b.add_thing("plot", on(o), 0.0); main.bag["berry"] = 9; main.plant(p, "berry"); p.g = 1.0; b.fill_plot(p); await at(o.x, o.z + 2.4, o.x, o.z, o.y + 0.2); await hold_("rainrake"); main.act(true, false); await wait(0.1); ok("a raked bed is picked, planted and wet", p.crop == "berry" and p.g < 0.5 and p.wet > 0.9)
	b.drop_thing(p)
	var r := prop(["rock"]); await bump(r); await hold_("hammer"); var hits_ := 0
	while r.gone < 0 and hits_ < 9: h.cool = 0; main.act(true, false); hits_ += 1; await wait(0.12)
	print("hits to break a boulder ", hits_); ok("a hammer breaks stone fast", r.gone >= 0 and hits_ <= 2)
	var y := dummy("troll", o); y.set_process(false); await at(o.x, o.z + 2.6, o.x, o.z, o.y + 1.2); var h0 := y.hp
	for k in ["hammer", "stormhammer", "quakehammer"]: h0 = y.hp; await hold_(k); main.act(true, false); ok(k + " hurts", y.hp < h0); await wait(0.1); await shot("32_hit_" + k)
	main.herd.all.erase(y); y.queue_free()
	var t := b.add_thing("chair", on(o), 0.0); await at(o.x, o.z + 2.2, o.x, o.z, o.y + 0.4); await hold_("wrench"); main.act(true, false); ok("the wrench turns a chair", absf(t.rot) > 0.3 and is_equal_approx(t.node.rotation.y, t.rot))
	var w := b.add_thing("chair", on(o + Vector3(0.86, 0, 0)), 0.0); await wait(0.1); var tb := b.add_thing("trunk", on(o + Vector3(0, 0, -6)), 0.0); tb.box["stone"] = 4; main.bag.erase("stone"); await at(o.x + 3, o.z - 1, o.x, o.z - 6, main.land.y(o.x, o.z - 6) + 0.25); await hold_("moonwrench"); main.act(true, false); await wait(0.1); ok("the moon wrench fetches a trunk and what was in it", main.count("trunk") == 1 and main.count("stone") == 4 and not tb in b.things)
	h.last_tool = "rake"; m.known["helping"] = 5; await at(fl.p.x + 30, fl.p.z, fl.p.x, fl.p.z); var before: int = main.nature.near(main.player.position, 10).filter(func(q): return h.ripe(q)).size(); m.cast("helping", false, true); await wait(3.0); print("ripe around you: ", before, " -> ", main.nature.near(main.player.position, 10).filter(func(q): return h.ripe(q)).size()); ok("the rake works by itself", before == 0 or main.nature.near(main.player.position, 10).filter(func(q): return h.ripe(q)).size() < before)
func part_runes() -> void:
	var o := await calm_field(); var h: Hobby = main.hobby
	await at(o.x, o.z + 4, o.x, o.z); main.bag["blankrune"] = 9; tap(KEY_G); await wait(0.2); ok("G opens the sash", main.mode == "carve"); await wait(0.1); await shot("33_empty")
	for k in Hobby.RUNES:
		await tapon("h_rune_" + k); await wait(0.06); var way: Array = Hobby.RUNES[k][1]
		h.press("", h.dot(way[0], h.stone_at))
		for i in range(1, way.size()): h.motion(h.dot(way[i], h.stone_at), Vector2.ZERO); if k == "luck" and i == 5: await shot("33_carving")
		ok(Hobby.RUNES[k][0] + " carved", h.runes.get(k, 0) + h.sash.count(k) == 1); h.release(Vector2.ZERO); await wait(0.05); h.done_t = 0; await wait(0.05)
	ok("five on the sash, three in the pocket", h.sash.count("") == 0 and h.runes.size() == 3 and main.count("blankrune") == 1); await shot("33_full")
	await tapon("h_sash_0"); await wait(0.1); ok("one comes off", h.sash[0] == ""); h.carving = "luck"; await tapon("h_sash_0"); await wait(0.1); ok("another goes on", h.sash[0] == "luck"); main.play()
	h.sash.assign(["guard", "guard", "thorn", "breath", "lantern"]); main.hp = 100; main.damage(50); print("50 hurt you by ", 100 - main.hp); ok("shields help", main.hp > 57); main.hp = 100; main.fighting = 0
	main.clock = 0.95; await wait(0.4); await at(o.x, o.z + 4, o.x, o.z); await shot("33_lamp")
	await hold_("rake"); b.add_thing("cauldron", on(o), 0.0); main.open_pot(b.things[-1]); await wait(0.2); ok("no rake floating over the cauldron", not h.gear.visible and not main.player.staff.visible); main.leave_pot(); await wait(0.1); ok("rake back, staff still away", h.gear.visible and not main.player.staff.visible); main.hand = ""; await wait(0.1); ok("staff back", main.player.staff.visible and not h.gear.visible)
	ok("runeflare", zap2("runeflare")); ok("and they count double", h.rune("guard") == 4.0); main.clock = 0.42
	for l in [[0.0, 0.0, 0.0], [1.0, 1.0, 1.0], [0.5, 0.3, 0.5]]:
		main.look.tall = l[0]; main.look.build = l[1]; main.look.shape = l[2]; main.look.beard = 0; main.open_wizard(false, "body"); await wait(0.35); main.salon.spin = 0.35; await wait(0.2); await shot("33_worn_%d" % int(l[0] * 10)); main.salon.spin = 3.4; await wait(0.2); await shot("33_back_%d" % int(l[0] * 10)); main.finish_wizard(false); await wait(0.1)
func part_sketch() -> void:
	var o := await calm_field(); var h: Hobby = main.hobby; main.bag["sketchbook"] = 1; m.known = {}
	var land_ := ["fairy", "bigfoot", "thig", "goohawk", "eagle", "crab", "elk", "lion", "gnome", "troll", "shroomie", "porcubean", "yeti", "goblin", "wiztrap"]
	for k in h.kinds():
		if not Beast.HP.has(k): print("no such beast ", k); continue
		var y := dummy(k, o); y.set_process(false)
		if k in land_.slice(0, 2):
			y.position.y += 1.2 if k == "fairy" else 0.0; await at(o.x, o.z + 5, o.x, o.z, y.mid().y); await hold_("sketchbook"); main.act(true, false); ok("you start to draw", h.model_ == y); await wait(1.4); await shot("34_drawing_" + k); await wait(1.9); ok("and finish", h.drawn.has(k))
		else: h.finish_drawing(y)
		for i in 3: await get_tree().process_frame; RenderingServer.force_draw(false)
		await wait(0.05); ok("a picture of the " + k, h.pic(k) != null)
		main.herd.all.erase(y); y.queue_free()
	ok("drawing teaches what they teach", m.known.has("fetch") and m.known.has("stride")); main.hud.fans.clear(); await hold_("sketchbook"); await at(o.x, o.z + 5, o.x, o.z); main.act(true, false); await wait(0.1); ok("the book opens", main.mode == "sketch")
	for i in 4: h.show_page = i; await wait(0.1); await shot("34_page%d" % i)
	main.play(); print("size of the book ", var_to_bytes(h.drawn).size())
func part_look() -> void: await look_at_([1, 2, 3, 4, 5, 6, 7])
func part_look2() -> void: await look_at_([8, 9, 10, 11, 12, 13, 14, 0])
func look_at_(l: Array) -> void:
	main.demon.next = 9999
	for k in l:
		var p := Vector3.ZERO; if k > 0: p = await near_biome(k)
		main.roam.arrive(p); clear_beasts()
		for q in [["day", 0.45], ["night", 0.95]]:
			main.clock = q[1]; await at(p.x, p.z, p.x + 10, p.z + 7); main.player.pitch = 0.02; main.player.cam.rotation.x = 0.02
			for i in 9: main.mood(1.0, k, main.is_night())
			await wait(0.4); main.hud.visible = false; await shot("35_%02d_%s" % [k, q[0]]); main.hud.visible = true
func part_knacks() -> void:
	p_staff(false); var o := await calm_field(); var h: Hobby = main.hobby; var l: Array = Hobby.KNACKS + ["goblincandle", "growcandle", "starcandle", "telescope"]
	for pg in 2:
		for t in b.things.duplicate(): b.drop_thing(t)
		var x := -1.7
		for k in l.slice(pg * 7, pg * 7 + 7): var w := maxf(Build.SOLID[k].x, 0.3); x += w / 2 + 0.08; b.add_thing(k, on(o + Vector3(x, 0, 0)), 0.25); x += w / 2 + 0.08
		await at(o.x, o.z + 2.4, o.x, o.z, o.y + 0.35); main.hud.visible = false; await shot("36_%d" % pg); main.hud.visible = true
	for t in b.things.duplicate(): b.drop_thing(t)
	for k in Hobby.TOUCH:
		if k in ["telescope", "easel"]: continue
		var t := b.add_thing(k, on(o), 0.0); await at(o.x, o.z + 1.8, o.x, o.z, o.y + 0.15); main.seek(); ok("you can use the " + k, main.target.get("what", "") == "touch"); main.interact(); await wait(0.1); b.drop_thing(t); await wait(0.05)
	ok("tea, once a day", main.count("fairytea") == 1)
	var ch := b.add_thing("fursofa", on(o), 0.0); var tr := b.add_thing("trunk", on(o + Vector3(2.2, 0, 0)), 0.0); b.add_thing("fursofa", on(o + Vector3(-2.4, 0, 0)), 0.0)
	await at(o.x, o.z + 3.4, o.x, o.z, o.y + 0.4); await hold_("reddye"); main.act(true, false); ok("a sofa dyed red", ch.get("dye", "") == "reddye"); await hold_("greendye"); face(tr.p + Vector3(0, 0.3, 0)); await wait(0.1); main.act(true, false); ok("a trunk dyed green", tr.get("dye", "") == "greendye"); await at(o.x, o.z + 4.4, o.x, o.z, o.y + 0.4); main.hud.visible = false; await shot("36_dyed"); main.hud.visible = true
	var s := b.pack(); var kept_: int = s.things.filter(func(q): return q[6] != "").size(); ok("the colours are saved", kept_ == 2)
	for t in b.things.duplicate(): b.drop_thing(t)
	b.unpack({"pieces": [], "rooms": [], "things": s.things}); ok("and come back", b.things.filter(func(q): return q.get("dye", "") != "").size() == 2)
	face(o + Vector3(0, 30, 0)); await hold_("purpledye"); main.act(true, false); ok("a purple robe", main.look.robe == Hobby.CLOTHS.purpledye)
	for t in b.things.duplicate(): b.drop_thing(t)
	b.add_thing("goblincandle", on(o + Vector3(1, 0, 0)), 0.0); var gb := dummy("goblin", o + Vector3(4, 0, 0)); ok("goblins mind the candle", gb.scared()); var tl := dummy("troll", o + Vector3(4, 0, 0)); ok("trolls do not", not tl.scared())
	var t0 := Time.get_ticks_usec(); for k in Kit.ITEMS: ok("icon for " + k, ResourceLoader.exists("res://textures/i_%s.png" % k)) if not ResourceLoader.exists("res://textures/i_%s.png" % k) else null
	for i in Kit.SPELLS: if not ResourceLoader.exists("res://ui/s_%s.png" % i): ok("icon for spell " + i, false)
	for g in Kit.GROUPS: ok(g[0] + " fits the wheel", g[2].size() <= 14)
	ok("every spell is on the wheel", Kit.SPELLS.keys().all(func(q): return Kit.GROUPS.any(func(g): return q in g[2])))
	p_staff(true); print(t0 > 0)

func part_bench() -> void: # how long one picture takes to draw. Works even when the window is covered
	main.demon.next = 9999
	for k in [1, 3, 4, 5, 11]:
		var p := Vector3.ZERO
		p = await near_biome(k); main.roam.arrive(p)
		for q in [0.45, 0.95]:
			main.clock = q; await at(p.x, p.z, p.x + 10, p.z + 7); main.player.pitch = 0.02; main.player.cam.rotation.x = 0.02
			await wait(0.6); var best := 9e9
			for r in 4:
				var t0 := Time.get_ticks_usec()
				for i in 40: RenderingServer.force_draw(false)
				get_viewport().get_texture().get_image(); best = minf(best, (Time.get_ticks_usec() - t0) / 40000.0)
			var t1 := Time.get_ticks_usec()
			for i in 40: main._process(0.016); main.hobby._process(0.016) if "hobby" in main else null
			print("bench ", Biomes.NAMES[k], " ", "day" if q < 0.5 else "night", " draw %.2f ms, rules %.2f ms" % [best, (Time.get_ticks_usec() - t1) / 40000.0])

func part_couch() -> void:
	p_staff(false); var o := await calm_field()
	var t := b.add_thing("fursofa", on(o), 0.0); main.hud.visible = false
	var i := 0
	for q in [Vector3(0.6, 0, 1.9), Vector3(2.0, 0, 1.0), Vector3(-0.9, 0, -2.0)]: await at(o.x + q.x, o.z + q.z, o.x, o.z, o.y + 0.55); await shot("37_couch%d" % i); i += 1
	main.hud.visible = true
	ok("the back stops you", not main.ray(on(o) + Vector3(0, 0.95, -2), on(o) + Vector3(0, 0.95, 0), 4).is_empty())
	t.dye = "bluedye"; main.hobby.colour(t); main.hud.visible = false; await at(o.x + 0.6, o.z + 1.9, o.x, o.z, o.y + 0.55); await shot("37_couch_blue"); main.hud.visible = true; p_staff(true)

func part_stations() -> void:
	var o := await calm_field(); var cr: Craft = main.craft
	main.set_build(true); main.tool = 6; main.station = 0; main.bag.clear(); main.hud.queue_redraw()
	await at(o.x, o.z + 3, o.x, o.z, o.y); main.act(true, true); ok("right click picks another station", main.station == 1); main.act(true, false); await wait(0.1); ok("no wood, no bench", not b.things.any(func(t): return t.kind == "woodbench"))
	var spots := [Vector3(-4.2, 0, 0), Vector3(-1.7, 0, 0), Vector3(0.6, 0, 0), Vector3(2.9, 0, 0), Vector3(6, 0, 0)]
	for i in 5:
		var k: String = Craft.ORDER[i + 1]
		for q in Craft.STATIONS[k][1]: main.bag[q] = Craft.STATIONS[k][1][q]
		main.station = i + 1; await at(o.x + spots[i].x, o.z + 3, o.x + spots[i].x, o.z, o.y); main.player.pitch = -0.45; main.player.cam.rotation.x = -0.45; main.player.yaw = 0.0; await wait(0.1); main.act(true, false); await wait(0.1)
		ok("a %s stands there, and is paid for" % k, b.things[-1].kind == k and Craft.STATIONS[k][1].keys().all(func(q): return main.count(q) == 0))
	main.set_build(false); main.hud.visible = false; p_staff(false)
	for i in 5: var t: Dictionary = b.things[-5 + i]; var n: Vector3 = t.node.global_position; await at(n.x + 0.9, n.z + 2.5, n.x, n.z, n.y + 0.85); await shot("40_" + t.kind)
	main.hud.visible = true; p_staff(true)
	for t in b.things.slice(-5):
		face(t.p); await at(t.p.x, t.p.z + 2.0, t.p.x, t.p.z, t.p.y + 0.6); main.seek(); ok("E opens the " + t.kind, main.target.get("what", "") == "station"); main.key(keyed(KEY_E)); await wait(0.1); ok("and it does", main.mode == "craft")
		if t.kind == "woodbench": await grid_(cr); main.play(); continue
		var l := cr.list(t.kind); var bad_ := 0
		for i in l.size():
			for q in l[i][2]: main.bag[q] = main.count(q) + l[i][2][q]
			var had: int = main.count(l[i][0])
			if not cr.make(i) or main.count(l[i][0]) < had + 1 or not Kit.ITEMS.has(l[i][0]) or not FileAccess.file_exists("res://textures/i_%s.png.import" % l[i][0]): bad_ += 1; print("   bad ", l[i])
		ok("all %d things can be made at the %s" % [l.size(), t.kind], bad_ == 0); cr.pick = 1; await shot("41_" + t.kind); main.play()
	var every := {}
	for s in Craft.MOVED: for k in Craft.MOVED[s]: ok("moved " + k + " was a recipe", Kit.RECIPES.any(func(r): return r[2] == k)) if not Kit.RECIPES.any(func(r): return r[2] == k) else null; every[k] = 1
	main.set_build(true); var f: Dictionary = b.things.filter(func(t): return t.kind == "forge")[0]; main.bag.clear(); b.take_down({"collider": f.node}); ok("taking the forge down gives everything back", main.count("brick") == 14 and main.count("sunscale") == 1); main.set_build(false)
func part_steel() -> void:
	var o := await calm_field(); var cr: Craft = main.craft
	for k in Craft.SWORDS:
		main.bag[k] = 1; await hold_(k); await at(o.x, o.z + 2, o.x, o.z, o.y + 1); await wait(0.6); await shot("42_" + k)
	var y := dummy("troll", o); y.set_process(false); var z := dummy("troll", o + Vector3(1.6, 0, 0)); z.set_process(false)
	await hold_("steelsword"); var h0 := y.hp; var h1 := z.hp; await at(o.x + 0.8, o.z + 2.4, o.x + 0.8, o.z, o.y + 1.2); main.hobby.cool = 0; main.act(true, false); await wait(0.1); ok("one swing hits both", y.hp < h0 and z.hp < h1)
	await hold_("embersword"); main.hobby.cool = 0; h0 = y.hp; main.act(true, false); await wait(2.2); ok("ember goes on burning", y.hp <= h0 - 32 - 14)
	await hold_("frostsword"); main.hobby.cool = 0; main.act(true, false); await wait(0.1); ok("frost holds it", y.still > 0.5)
	for q in [y, z]: main.herd.all.erase(q); q.queue_free()
	var n := 0
	for i in 12:
		var d := prop(["rock"])
		if not d: break
		await bump(d); await hold_("steelhammer"); main.hobby.cool = 0; main.act(true, false); await wait(0.05); if d.gone >= 0: n += 1
	ok("a steel hammer takes one hit (%d of 12)" % n, n >= 10); await wait(1.5); ok("ironstone turns up", main.count("ironstone") + main.drops.filter(func(q): return q.k == "ironstone").size() > 0)
	# bridges
	main.magic.known["mold"] = 5
	for i in range(-6, 7): main.land.edit(o + Vector3(0, 0, i * 1.0), 2.6, func(_q: Vector2, was: float, _d: float) -> float: return minf(was, o.y - 3.0))
	main.land.flush(); await wait(0.3)
	var p0 := Vector3(o.x - 5.5, 0, o.z); var p1 := Vector3(o.x + 5.5, 0, o.z); p0.y = main.land.y(p0.x, p0.z); p1.y = main.land.y(p1.x, p1.z)
	main.bag["woodspan"] = 20; main.bag["steelspan"] = 20
	await at(p0.x, p0.z, p1.x, p1.z, p1.y); await wait(0.3); await hold_("woodspan"); main.act(true, false); await wait(0.2); ok("wood does not reach that far", not b.things.any(func(t): return t.has("span")))
	print("note: ", main.hud.note, " ", p0, p1); await hold_("steelspan"); main.hobby.cool = 0; main.hud.note_t = 0; main.act(true, false); await wait(0.3); print("note: ", main.hud.note); await shot("43_gap"); if b.things.is_empty(): ok("steel does", false); return
	var t: Dictionary = b.things[-1]; ok("steel does", t.has("span")); if not t.has("span"): return
	await shot("43_bridge_walk"); main.hand = ""
	var low := 99.0
	for i in 30: main.player.position += Vector3(0.36, 0, 0); main.player.velocity.y = 0; await wait(0.06); low = minf(low, main.player.position.y)
	ok("you can walk over it (lowest %.1f, bank %.1f)" % [low, p0.y], low > minf(p0.y, p1.y) - 0.4)
	main.hud.visible = false; p_staff(false); await at(o.x + 1.5, o.z + 8, o.x, o.z, p0.y - 0.6); main.player.position.y = p0.y + 1.0; await shot("43_steelspan")
	main.save(); main.start(-1); await wait(0.6); b = main.build; ok("a bridge is saved", b.things.any(func(q): return q.has("span") and q.node.get_child_count() > 3))
	t = b.things.filter(func(q): return q.has("span"))[0]; var had: int = main.count("steelspan"); b.take_down({"collider": t.node}); ok("and comes back in pieces", main.count("steelspan") == had + t.n)
	p0 = o + Vector3(0, 0, -9); p1 = o + Vector3(6.4, 0, -9); p0.y = main.land.y(p0.x, p0.z); p1.y = main.land.y(p1.x, p1.z)
	await at(p0.x, p0.z, p1.x, p1.z, p1.y + 0.05); await wait(0.2); await hold_("woodspan"); main.hobby.cool = 0; main.act(true, false); await wait(0.2); print("wood bridge ", b.things[-1].kind); main.hud.visible = false; p_staff(false); await at(o.x + 1, o.z - 4, o.x + 3, o.z - 9, p0.y + 0.4); await shot("43_woodspan"); main.hud.visible = true; p_staff(true)
	# steel walls
	main.bag["steel"] = 60; b.pick = 3; ok("steel is a building material", b.mats[b.pick] == "steel"); b.pick = 0
	# what stood on something comes down
	var tb := b.add_thing("table", on(o + Vector3(0, 0, 14)), 0.0); await wait(0.1); var cup := b.add_thing("teapot", tb.p + Vector3(0, 0.76, 0), 0.0); cup.up = true; await wait(0.1); b.take_down({"collider": tb.node}); await wait(0.8); ok("a teapot falls when its table goes", absf(cup.node.global_position.y - on(o + Vector3(0, 0, 14)).y) < 0.15)
func part_photo() -> void:
	var ph: Photo = main.photo; var o := await calm_field()
	for l in Photo.LENS: main.bag[l] = 1
	main.bag["camera"] = 1; main.bag["film"] = 60; main.bag["frame"] = 3; main.bag["farglass"] = 1; main.bag["moonfilm"] = 5; main.bag["fairyfilm"] = 3
	main.clock = 0.42; var y := dummy("gnome", o); y.set_process(false); y.rotation.y = 0.4
	for bd in Photo.BODIES: ph.set_.body = bd; ph.set_.col = ["", "reddye", "greendye", "bluedye", "purpledye"][Photo.BODIES.keys().find(bd)]; main.hobby.gear_kind = "-"; await hold_("camera"); await at(o.x + 1, o.z + 4, o.x, o.z, o.y + 0.8); await wait(0.3); await shot("44_body_" + bd)
	main.act(true, true); await wait(0.1); ok("right click looks through it", ph.up)
	for l in Photo.LENS:
		ph.set_.lens = l; ph.cool = 0; await wait(0.12); if l in ["plainlens", "tapelens"]: await shot("45_finder_" + l)
		var n := ph.album.size(); main.act(true, false); await wait(0.1); RenderingServer.force_draw(false); await wait(0.4); ok("a picture with the " + l, ph.album.size() == n + 1 and l == ph.album[-1].lens)
		if ph.album.size() > n: var im := Image.new(); im.load_webp_from_buffer(ph.album[-1].img); im.save_png("%s/46_%s.png" % [dir, l])
	ok("it knows who is in it", ph.album[0].who.has("gnome")); ok("film was used", main.count("film") == 60 - Photo.LENS.size()); print("bytes a picture ", ph.album.reduce(func(a, q): return a + q.img.size(), 0) / ph.album.size())
	ok("nothing is developed yet", ph.waiting() == Photo.LENS.size()); ph.develop(); ok("now it is, and it teaches", ph.waiting() == 0 and m.known.has("develop") and m.known.has("daydream") and m.known.has("flashbulb") and m.known.has("thirdeye"))
	main.play(); main.key(keyed(KEY_P)); ph.page = 0; await wait(0.1); await shot("47_album"); ph.press("h_pic_4"); await wait(0.1); await shot("47_close"); main.play()
	main.open("camera"); await wait(0.5); await shot("48_camera"); ph.press("h_set_body_fold"); await wait(0.1); ok("a new body", ph.set_.body == "fold"); main.play()
	# yourself
	ph.set_.lens = "instantlens"; main.hand = ""; ph.cool = 0; await at(o.x, o.z + 5, o.x, o.z + 9); m.known["thirdeye"] = 0; var n2 := ph.album.size(); ok("Third Eye", zap2("thirdeye")); for i in 6: await wait(0.08); RenderingServer.force_draw(false)
	ok("took one of you", ph.album.size() == n2 + 1 and ph.album[-1].get("self", false) and main.player.cam.current); if ph.album.size() > n2: var im := Image.new(); im.load_webp_from_buffer(ph.album[-1].img); im.save_png(dir + "/46_self.png")
	ph.develop()
	# on a wall
	var w := on(o + Vector3(8, 0, 0)); b.add_piece(b.piece("wall", "wood", [w + Vector3(-2, 2.7, -0.15), w + Vector3(2, 2.7, -0.15), w + Vector3(2, 2.7, 0.15), w + Vector3(-2, 2.7, 0.15)], [w + Vector3(-2, -0.4, -0.15), w + Vector3(2, -0.4, -0.15), w + Vector3(2, -0.4, 0.15), w + Vector3(-2, -0.4, 0.15)], {"cost": 4})); await wait(0.1)
	ph.chosen = 4; await at(w.x - 0.7, w.z + 2.6, w.x - 0.7, w.z, w.y + 1.5); await hold_("frame"); main.hobby.cool = 0; main.act(true, false); await wait(0.1); ok("hung on the wall", b.things[-1].kind == "frame" and b.things[-1].get("pic", 0) == 4)
	main.hobby.cool = 0; main.act(true, false); await wait(0.1); ok("two cannot overlap", b.things.filter(func(t): return t.kind == "frame").size() == 1); ph.chosen = ph.album[-1].i; await at(w.x + 0.7, w.z + 2.6, w.x + 0.7, w.z, w.y + 1.5); main.hobby.cool = 0; main.act(true, false); await wait(0.1); main.hand = ""; await at(w.x + 0.3, w.z + 2.7, w.x, w.z, w.y + 1.3); await shot("49_wall")
	m.known["stepin"] = 0; ph.album.filter(func(q): return q.i == 4)[0].at = o + Vector3(-20, 1, 0); face(b.things[-2].node.global_position + Vector3(0, 0.36, 0)); ok("Step Inside", zap2("stepin")); await wait(1.4); ok("and you are there", main.player.position.distance_to(o + Vector3(-20, 1, 0)) < 3.0)
	main.save(); main.start(-1); await wait(0.6); b = main.build; m = main.magic; ph = main.photo; ok("pictures and frames are saved", ph.album.size() == n2 + 1 and b.things.filter(func(t): return t.has("pic") and t.node.get_child_count() > 2).size() == 2)
	await at(w.x, w.z + 3, w.x, w.z, w.y + 1); var had: int = main.count("frame"); b.drop_piece(b.pieces[-1]); await wait(4.4); ok("no wall, no picture on it", b.things.filter(func(t): return t.kind == "frame").is_empty() and main.count("frame") == had + 2)
	# at night, and dreaming
	main.clock = 0.95; main.bag["nightlens"] = 1; ph.set_.lens = "nightlens"; await wait(0.3); await hold_("camera"); ph.up = true; await wait(0.2); await shot("45_finder_night"); ph.set_.lens = "flashlens"; ph.cool = 0; ph.snap(); for i in 5: await wait(0.08); RenderingServer.force_draw(false)
	var im2 := Image.new(); im2.load_webp_from_buffer(ph.album[-1].img); im2.save_png(dir + "/46_flash_night.png"); ph.up = false; main.hand = ""; main.clock = 0.42; ph.set_.lens = "tapelens"; m.known["daydream"] = 0; ok("Daydream", zap2("daydream")); await wait(1.0); await shot("45_daydream"); ok("and nothing hunts you", main.feel("shade")); ok("Flashbulb", zap2("flashbulb"))

func grid_(cr: Craft) -> void:
	main.bag.clear(); cr.side = 2
	for i in cr.pages().size(): if Craft.big(cr.pages()[i][2]) <= 2: var q: Array = cr.pages()[i]; for k in Craft.needs(q[2]): main.bag[k] = Craft.needs(q[2])[k]
	main.bag["wood"] = 4; cr.held = "wood"; cr.brush = 1; main.hud.queue_redraw(); await wait(0.1)
	for c in [0, 1, 5, 6]: cr.touch(c)
	ok("four boards make frames", cr.result() == ["frame", 4, -1]); await shot("41_grid2")
	var had: int = main.count("frame"); ok("made", cr.build_it() and main.count("frame") == had + 4 and main.count("wood") == 0 and cr.laid("wood") == 0)
	ok("a 3 pattern does not fit", not cr.lay_out(Craft.rows_of(Craft.PLANS[1])))
	for s in [3, 4, 5]:
		for k in Craft.GROW[s]: main.bag[k] = Craft.GROW[s][k]
		cr.grow_grid(); ok("grows to %d" % s, cr.side == s)
	var bad_ := 0
	for q in cr.pages():
		main.bag = Craft.needs(q[2]); var h0: int = main.count(q[0])
		if not cr.lay_out(q[2]) or cr.result().is_empty() or cr.result()[0] != q[0] or not cr.build_it() or main.count(q[0]) < h0 + 1 or not FileAccess.file_exists("res://textures/i_%s.png.import" % q[0]): bad_ += 1; print("   bad ", q)
	ok("all %d patterns work" % cr.pages().size(), bad_ == 0)
	cr.wipe(); main.bag = {"wood": 40, "rope": 9, "furrug": 6, "crystal": 2, "fiber": 12, "stone": 9, "steel": 3}
	for c in [18, 14, 10]: pass
	cr.cells[23] = "wood"; cr.cells[19] = "stone"; cr.cells[13 + 5 - 1] = ""; cr.wipe()
	cr.cells[2 * 5 + 2] = "wood"; cr.cells[1 * 5 + 3] = "stone"; cr.cells[3 * 5 + 1] = "wood"; ok("a pattern works anywhere in the grid", cr.result() == ["spear", 1, -1])
	cr.wipe(); cr.cells[0] = "stone"; cr.cells[6] = "wood"; cr.cells[12] = "wood"; ok("and mirrored", cr.result() == ["spear", 1, -1])
	for r in cr.pages(): if r[0] == "throne": cr.lay_out(r[2])
	await wait(3.0); main.hud.queue_redraw(); await shot("41_grid5"); main.save(); cr.side = 2; cr.unpack({"side": 5}); ok("the size is kept", cr.pack().side == 5)
func loose(f := 1.0) -> void:
	main.hobby.cool = 0; main.act(true, false); main.craft.pull = f; main.craft.loose_ = true; await wait(0.05)
func part_flying() -> void:
	var o := await calm_field(); var cr: Craft = main.craft
	main.bag = {"bow": 1, "fairybow": 1, "spear": 1, "homespear": 1, "sharkspear": 1, "arrow": 20, "emberarrow": 5, "frostarrow": 5, "stormarrow": 5, "glider": 1, "greedhammer": 1, "vinerake": 1}
	for k in ["bow", "fairybow", "spear", "homespear", "sharkspear", "glider", "greedhammer", "vinerake"]: await hold_(k); await at(o.x, o.z + 8, o.x, o.z, o.y + 1); await wait(0.5); await shot("50_" + k)
	await hold_("bow"); main.act(true, false); await wait(1.0); await shot("50_drawn"); ok("holding draws it", cr.pull > 0.8); cr.loose_ = true; await wait(0.1); ok("letting go looses one", cr.shots.size() == 1 and main.count("arrow") == 19)
	await wait(1.5); ok("it sticks somewhere", cr.shots.size() == 0 or cr.shots[0].state == "stuck")
	if cr.shots: var q: Vector3 = cr.shots[0].n.global_position; await at(q.x, q.z, o.x, o.z, o.y); await wait(0.5); ok("walk over it and it is yours", main.count("arrow") == 20 and cr.shots.is_empty())
	var y := dummy("troll", o); y.set_process(false)
	for d in [6.0, 18.0]:
		var h0: float = y.hp; await at(o.x, o.z + d, o.x, o.z, y.mid().y + d * d * 0.0018); await loose(); await wait(0.9); ok("an arrow hits from %d away (%.0f)" % [d, h0 - y.hp], y.hp < h0); y.hp = h0
	for k in ["emberarrow", "frostarrow", "stormarrow"]:
		cr.ammo_ = k; y.hp = 200; y.still = 0; await at(o.x, o.z + 6, o.x, o.z, y.mid().y); await loose(); await wait(0.5); ok(k + " hits", y.hp < 200); if k == "frostarrow": ok("and holds", y.still > 0.5)
		await wait(1.5 if k == "emberarrow" else 0.1); if k == "emberarrow": ok("and burns", y.hp <= 200 - 15 - 15)
	for k in ["spear", "sharkspear", "homespear"]:
		y.hp = 200; await hold_(k); await at(o.x, o.z + 7, o.x, o.z, y.mid().y + 0.1); await loose(); ok(k + " leaves your hand", main.count(k) == 0); await wait(0.25); await shot("51_" + k); await wait(0.7); ok(k + " hits (%.0f)" % (200 - y.hp), y.hp < 180)
		if k == "homespear": await wait(2.0); ok("and comes back", main.count(k) == 1 and not cr.shots.any(func(q): return q.k == k))
		else: ok("and stays out there", main.count(k) == 0 and cr.shots.size() > 0); main.save(); ok("a save still has it", main.count(k) == 0)
	main.herd.all.erase(y); y.queue_free()
	await hold_("homespear"); await at(o.x, o.z, o.x, o.z - 10, o.y + 30); await loose(); await wait(6.0); ok("missing brings it back too", main.count("homespear") == 1)
	main.start(-1); await wait(0.6); cr = main.craft; b = main.build; m = main.magic; ok("loading gives the thrown spear back", main.count("spear") == 1)
	o = await calm_field(); main.hand = ""; main.bag["glider"] = 1; await hold_("glider"); var P: Player = main.player
	await at(o.x, o.z, o.x, o.z - 10, o.y); P.position.y += 14; P.pitch = 0; var p0 := P.position; await wait(2.0); var gone := Vector2(P.position.x - p0.x, P.position.z - p0.z).length(); ok("a glider carries you %.0f across and only %.1f down" % [gone, p0.y - P.position.y], gone > 5 and p0.y - P.position.y < 6); await shot("51_glide")
func seen_(n: String) -> void: RenderingServer.force_draw(false); await shot(n)
func part_limp() -> void:
	var o := await calm_field(); main.clock = 0.42; main.hud.visible = false; p_staff(false); main.hand = ""
	var zoo := ["troll", "elk", "gnome", "goblin", "lion", "crab"]
	for i in zoo.size():
		var y := dummy(zoo[i], on(o + Vector3((i - 2.5) * 2.6, 0, -1.5 * (i % 2)))); y.set_process(false); y.rotation.y = i * 0.9
	await at(o.x, o.z + 9.5, o.x, o.z, o.y + 0.6); await seen_("60_before")
	for y in main.herd.all.duplicate(): if y.alive and y.position.distance_to(o) < 14: kill_(y)
	ok("six fell", Limp.all.size() == zoo.size()); await wait(0.35); await seen_("60_falling"); await wait(3.0); await seen_("60_lying")
	var bad_ := 0; var fast := 0.0
	for l in Limp.all:
		for q in l.parts:
			var c: Vector3 = q.rb.to_global(q.box.get_center()); fast = maxf(fast, q.rb.linear_velocity.length())
			if c.y < main.land.y(c.x, c.z) - 0.35 or c.distance_to(o) > 22: bad_ += 1; print("   lost a part ", c, main.land.y(c.x, c.z))
			if q.from >= 0: var j: float = q.rb.global_position.distance_to(l.parts[q.from].rb.global_position); if j > 3.0: bad_ += 1; print("   came apart ", j)
	ok("every part is still attached, and on the ground", bad_ == 0); ok("and it lies still (%.2f)" % fast, fast < 0.9)
	for i in zoo.size(): var c: Vector3 = Limp.all[i].lead.global_position; await at(c.x + 1.6, c.z + 2.6, c.x, c.z, c.y); await seen_("61_" + zoo[i])
	var one: Limp = Limp.all[0]; one.life = 0.0; var c0: Vector3 = one.lead.global_position; await at(c0.x + 1, c0.z + 5.5, c0.x, c0.z, c0.y + 0.6); await wait(0.9); await seen_("62_dust1"); await wait(1.0); await seen_("62_dust2"); await wait(1.2); await seen_("62_dust3"); await wait(1.5); await seen_("62_dust4"); await wait(3.6); ok("and then nothing is left", not is_instance_valid(one) and Limp.all.size() == zoo.size() - 1)
	for i in 6: var y := dummy("gnome", on(o + Vector3(i * 0.8 - 2, 0, 3))); y.set_process(false); y.hurt(9999)
	await wait(0.3); ok("the oldest go early when there are many", Limp.all.filter(func(l): return l.dusty < 0).size() <= Limp.MOST + 1)
func part_wet() -> void: # a body in the water floats
	var s := await shore(); if s.is_empty(): ok("found water", false); return
	var y := dummy("elk", s[1]); y.set_process(false); y.position = Vector3(s[1].x, -0.3, s[1].z); y.hurt(9999); await wait(4.0); ok("it floats (%.2f)" % Limp.all[-1].lead.global_position.y, absf(Limp.all[-1].lead.global_position.y) < 1.2)
func part_dying() -> void:
	var o := await calm_field(); main.clock = 0.42; main.bag["wood"] = 7; main.home = on(o + Vector3(14, 0, 0)); main.home_on = []
	var y := dummy("troll", on(o + Vector3(1.5, 0, -2.5))); y.mood = "angry"; y.mood_t = 9; y.set_process(false)
	await at(o.x, o.z, o.x, o.z - 6, o.y + 1); main.damage(999); ok("you are dead", main.mode == "dead" and Limp.all.size() == 1); ok("it knows who (%s)" % main.passing.by, main.passing.by.contains("Troll"))
	await wait(0.6); await seen_("63_die1"); await wait(1.4); await seen_("63_die2"); await wait(2.0); await seen_("63_die3")
	var l: Limp = Limp.all[0]; var bad_ := 0
	for q in l.parts: var c: Vector3 = q.rb.global_position; if c.y < main.land.y(c.x, c.z) - 0.35: bad_ += 1; print("   under ", c)
	ok("all of you is above ground", bad_ == 0); main.key(keyed(KEY_E)); ok("E wakes you", main.passing.waking); await wait(0.7); await seen_("63_die4"); await wait(1.4)
	ok("you wake at home", main.mode == "play" and main.player.position.distance_to(main.home) < 3 and main.hp == 100 and main.count("wood") == 7 and main.player.cam.current); await seen_("63_wake1"); await wait(1.3); await seen_("63_wake2"); await wait(1.0)
	for i in 3: main.look = Wizard.roll(main.look); main.player.position = on(o + Vector3(i * 4, 0, 8)); main.player.velocity = Vector3(3, 0, 0); main.damage(999); await wait(3.0); await seen_("64_look%d" % i); main.passing.wake(); await wait(2.4); ok("awake again", main.mode == "play")
	var P: Player = main.player; P.position = on(o); main.damage(999); await wait(0.5); main.start(-1); await wait(0.5); ok("loading in the middle of it is fine", main.mode == "play" and Engine.time_scale == 1.0)

# ---------- the living world ----------
func still_air(k := "") -> void: main.living.set_weather(k, 9999.0); main.living.amt = 1.0; var l: Array = Living.LOOK[k]; main.living.look = [l[0], l[1], l[2], l[3], l[4]]
func hush() -> void: for q in main.critters.all.duplicate(): main.critters.gone(q)
func pic(n: String, secs := 0.6) -> void: main.hud.visible = false; main.hud.note_t = 0; await wait(secs); await shot(n); main.hud.visible = true
func first_(k: String, from: Vector3, r := 90.0) -> Dictionary:
	var best := {}
	for d in main.nature.near(from, r): if d.k == k and d.gone < 0 and (best.is_empty() or d.p.distance_to(from) < best.p.distance_to(from)): best = d
	return best
func part_air1() -> void: # the desert and what can hurt you there
	clear_beasts(); still_air(); main.clock = 0.42
	var o := await near_biome(Biomes.DESERT); clear_beasts(); ok("there is a desert", main.land.biome(o.x, o.z) == Biomes.DESERT)
	await at(o.x, o.z, o.x + 20, o.z - 14, o.y + 1.2); await pic("a1_desert", 2.0)
	var seen_ := {}
	for d in main.nature.all: seen_[d.k] = true
	print("plants made here: ", seen_.keys().filter(func(k): return Nature.big(k) or Sprouts.PICK.has(k) or Sprouts.POOLS.has(k)))
	var c := first_("cactus", o); ok("a cactus stands in it", not c.is_empty())
	if c: await at(c.p.x + 3.4, c.p.z + 3.0, c.p.x, c.p.z, c.p.y + 1.6); await pic("a1_cactus"); main.hp = 100; main.sting = 0; main.player.position = c.p + Vector3(Sprouts.SPINY.cactus * c.s + 0.1, 0.1, 0); await wait(0.3); ok("a cactus pricks", main.hp < 100)
	for k in ["lavapool", "quicksand"]:
		var d := first_(k, o, 170.0)
		if d.is_empty(): # further off
			for i in 14: await main.travel(on(o + Vector3(cos(i * 0.9), 0, sin(i * 0.9)) * (60 + i * 14))); await wait(0.25); d = first_(k, main.player.position, 120.0); if d: break
		ok("there is " + k, not d.is_empty())
		if d.is_empty(): continue
		await main.travel(on(d.p + Vector3(4.6, 0, 3.2))); await at(d.p.x + 4.6, d.p.z + 3.2, d.p.x, d.p.z, d.p.y); clear_beasts(); await pic("a1_" + k, 1.0)
		main.hp = 100; main.sting = 0; main.player.position = d.p + Vector3(0, 0.15, 0); await wait(0.7)
		if k == "lavapool": ok("lava burns and throws you up", main.hp <= 86)
		else:
			ok("quicksand holds you", main.player.sunk > 0.03); await wait(1.6); ok("and you sink", main.player.sunk > 0.25); main.up_key = true; var deep: float = main.player.sunk; await wait(1.6); main.up_key = false; ok("jumping gets you up again", main.player.sunk < deep)
		main.hp = 100; await at(d.p.x + 9, d.p.z, d.p.x, d.p.z)
	ok("no beast will walk into a pool", main.nature.all.filter(func(d): return Sprouts.POOLS.has(d.k)).all(func(d): return not main.nature.pool_at(d.p, 0.5).is_empty()))
func part_air2() -> void: await lands_([Biomes.HOME, Biomes.BEACH, Biomes.MARSH, Biomes.JUNGLE, Biomes.FIELDS])
func part_air3() -> void: await lands_([Biomes.REDWOOD, Biomes.FUNGI, Biomes.BEAN, Biomes.SNOWPINE, Biomes.ICELAKE])
func part_air4() -> void: await lands_([Biomes.LAKE, Biomes.OVERGROWN, Biomes.POND, Biomes.TROPIC, Biomes.DESERT])
func lands_(l: Array) -> void: # what grows, hangs in the air and moves in each land
	main.clock = 0.42
	for k in l:
		still_air(); var o := await near_biome(k); clear_beasts(); hush()
		for i in 60: main.critters.try_one(true)
		var who := {}
		for q in main.critters.all: who[q.k] = who.get(q.k, 0) + 1
		print(Biomes.NAMES[k], " by day: ", who); ok("something lives in " + Biomes.NAMES[k], who.size() >= 1)
		var y: float = maxf(main.land.y(o.x, o.z), 0.0)
		await at(o.x, o.z, o.x + 14, o.z - 14, y + 0.8); await pic("a2_%02d" % k, 1.8)
		main.clock = 0.9; hush(); for i in 60: main.critters.try_one(true)
		who = {}
		for q in main.critters.all: who[q.k] = who.get(q.k, 0) + 1
		print("   by night: ", who); await pic("a2_%02dn" % k, 1.2); main.clock = 0.42
func part_air5() -> void: # all weather
	var o := await calm_field(); main.clock = 0.42; clear_beasts()
	for k in ["rain", "storm", "hail", "wind"]:
		still_air(k); if k == "storm": main.living.flash = 0.0
		await at(o.x, o.z + 4, o.x + 9, o.z - 9, o.y + 1.5); await pic("a5_" + k, 6.0)
		ok(k + " can be seen", main.living.falls["fall" if k != "wind" else "blow"].amt > 0.3)
		if k == "hail": main.hp = 100; main.living.hail_t = 0; await wait(0.3); ok("hail stings", main.hp < 100)
	still_air(); main.living.quake(3.0); await wait(0.5); ok("the ground shakes", main.player.shake > 0.1); await wait(3.0); ok("and stops", main.player.shake < 0.05)
	main.clock = 0.42; still_air("rain"); await near_biome(Biomes.SNOWPINE); still_air("snow"); clear_beasts(); await pic("a5_snow", 6.0)
	await near_biome(Biomes.DESERT); still_air("sand"); clear_beasts(); await pic("a5_sand", 6.0)
func part_air6() -> void: # the rainbow, and who is at the end of it
	var o := await calm_field(); clear_beasts(); hush(); still_air(); main.clock = 0.33; await wait(0.3)
	ok("a rainbow comes", main.lucky.begin()); var L: Lucky = main.lucky; ok("with an end you can reach", L.pot != Vector3.INF)
	await wait(8.0); var mid := Vector3(cos(L.mid), 0, sin(L.mid)); await at(o.x, o.z, o.x + mid.x * 10, o.z + mid.z * 10, o.y + 3.4); await pic("a6_bow", 0.5)
	if L.pot == Vector3.INF: return
	var a: Vector3 = main.player.position - L.pot; a.y = 0; a = a.normalized()
	await main.travel(on(L.pot + a * 38.0)); await at(L.pot.x + a.x * 38, L.pot.z + a.z * 38, L.pot.x, L.pot.z, L.pot.y + 7); await pic("a6_near", 1.0)
	await at(L.pot.x + a.x * 3.4, L.pot.z + a.z * 3.4, L.pot.x, L.pot.z, L.pot.y + 0.6); await pic("a6_man", 1.0)
	await at(L.pot.x + a.x * 1.8, L.pot.z + a.z * 1.8, L.pot.x, L.pot.z, L.pot.y + 0.4); main.seek(); ok("you can take the gold", main.target.get("what", "") == "gold"); main.interact(); ok("and you have it", main.count("gold") >= 6 and main.count("goldpot") == 1)
	await pic("a6_cross", 0.4); await wait(3.0); ok("he is gone", not L.on)
	main.clock = 0.33; ok("another rainbow", L.begin()); L.t = 1.0; await wait(1.6); ok("too slow, and it is gone", not L.on)
func part_air7() -> void: # everybody in a row
	var o := await calm_field(); clear_beasts(); hush(); still_air(); main.clock = 0.5; main.critters.set_process(false)
	var i := 0
	for k in Critters.KINDS:
		var small: float = {"butterfly": 3.0, "moth": 3.0, "bee": 7.0, "dragonfly": 3.0, "beetle": 6.0, "snail": 4.0, "jumpbean": 4.0, "lizard": 2.4, "scorpion": 3.0, "frog": 2.6, "songbird": 2.4, "bat": 2.0, "deer": 0.7, "vulture": 0.8, "squirrel": 2.0, "rabbit": 1.6, "hedgehog": 2.0}.get(k, 1.4)
		var x := (i % 7) * 1.15 - 3.45; var y := (i / 7) * 1.0
		var q: Dictionary = main.critters.put(k, Vector3(o.x + x, o.y + 0.5 + y, o.z - 0.6), i % 3); q.n.rotation.y = 2.4; q.n.scale = Vector3.ONE * small
		if k in Critters.AIRY: main.critters.flap(q, 0.35)
		i += 1
	main.player.staff.visible = false
	for w in 6: main.player.position = Vector3(o.x - 2.2 + (w % 2) * 4.0, o.y + 0.1 + (w / 2) * 1.35 - 0.6, o.z + 1.9); face(Vector3(main.player.position.x, o.y + 0.75 + (w / 2) * 1.35, o.z - 0.6)); main.player.set_physics_process(false); await pic("a7_row%d" % w, 0.3)
	main.player.set_physics_process(true); main.player.staff.visible = true; await at(o.x, o.z + 5.2, o.x, o.z - 1, o.y + 2.0); main.critters.set_process(true)
	hush(); main.critters.surface(Vector3(o.x, 0, o.z - 14), 0.0); main.critters.nessie.position.y = o.y + 0.4; main.critters.set_process(false); main.critters.stand(Vector3(o.x + 3.4, o.y, o.z - 3)); main.critters.moth.rotation.y = PI + 0.3
	await pic("a7_famous", 0.5); main.critters.set_process(true); await wait(0.5); ok("it flies when you are close", main.critters.man.get("up", 0.0) > 0)
	hush(); var r: Dictionary = main.critters.put("rabbit", on(o + Vector3(2, 0, 0))); await wait(1.5); ok("rabbits run from you", r.mode != "idle")
func part_air9() -> void: # painting, and small things that only happen if you wait
	var o := await calm_field(); clear_beasts(); hush(); still_air(); main.clock = 0.42
	var b: Build = main.build; var pt: Painting = main.painting; var ph: Photo = main.photo
	var t := b.add_thing("easel", o, 0.0)
	await at(o.x, o.z + 1.9, o.x, o.z, o.y + 1.0); main.seek(); ok("the easel asks you to paint", main.target.get("say", "") == "Paint"); main.interact(); await wait(0.2); ok("a canvas", main.mode == "paint" and pt.im != null)
	var r := pt.board(main.hud); var to := func(x: float, y: float) -> Vector2: return r.position + Vector2(x, y) / Vector2(Painting.SIZE) * r.size
	var draw := func(c: String, s: int, l: Array) -> void:
		pt.press("p_col_" + c, Vector2.ZERO); pt.press("p_size_%d" % s, Vector2.ZERO); pt.press("", to.call(l[0].x, l[0].y)); for q in l: pt.move(to.call(q.x, q.y))
		pt.up()
	pt.press("p_tool_fill", Vector2.ZERO); pt.press("p_col_6fb7e8", Vector2.ZERO); pt.press("", to.call(5, 5)); ok("fill covers it", pt.im.get_pixel(90, 70).is_equal_approx(Color("6fb7e8"))); pt.press("p_tool_brush", Vector2.ZERO)
	draw.call("3f8a3f", 3, [Vector2(0, 66), Vector2(30, 58), Vector2(60, 62), Vector2(96, 56)]); draw.call("3f8a3f", 3, [Vector2(0, 70), Vector2(96, 68)]); draw.call("f6c945", 3, [Vector2(78, 14), Vector2(79, 14)])
	draw.call("5b2a22", 1, [Vector2(26, 60), Vector2(27, 36)]); draw.call("1f4a33", 3, [Vector2(20, 34), Vector2(34, 32), Vector2(27, 24)]); pt.press("p_tool_dry", Vector2.ZERO); draw.call("9cc94e", 2, [Vector2(20, 28), Vector2(32, 26)]); draw.call("f5f1e6", 3, [Vector2(48, 16), Vector2(60, 18)]); pt.press("p_tool_brush", Vector2.ZERO)
	var had := pt.im.get_data(); draw.call("1c1a26", 3, [Vector2(10, 10), Vector2(80, 60)]); ok("a stroke shows", pt.im.get_data() != had); pt.back(); ok("undo takes it back", pt.im.get_data() == had)
	pt.suck(to.call(78, 14)); ok("right click takes a color", pt.col.is_equal_approx(Color("f6c945"))); await wait(0.1); await shot("p1_paint")
	pt.press("p_wipe", Vector2.ZERO); ok("starting again asks first", pt.im.get_data() == had); main.play(); await wait(0.1); ok("the easel keeps it", t.has("art") and t.node.has_node("art")); await pic("p2_easel", 0.3)
	var kept := b.pack(); ok("and so does the save", kept.things.any(func(q): return q[7].has("art")))
	b.drop_thing(t); await wait(0.1); b.unpack({"pieces": [], "rooms": b.rooms.duplicate(), "things": kept.things.filter(func(q): return q[0] == "easel")}); t = b.things[-1]; ok("it comes back after loading", t.has("art") and t.node.has_node("art")); pt.spare = null
	main.seek(); main.interact(); await wait(0.1); ok("you can go on with it", pt.im.get_data() == had)
	var n := ph.album.size(); pt.press("p_done", Vector2.ZERO); await wait(0.2); ok("finished, it is in the album", ph.album.size() == n + 1 and main.mode == "album" and not t.has("art")); main.hud.note_t = 0; await shot("p3_album")
	main.bag["frame"] = 1; ph.press("h_hang"); ok("ready to hang", main.hand == "frame" and ph.chosen == ph.album[-1].i and main.mode == "play"); ph.open_album(ph.album[-1].i); ph.press("h_shut"); ok("back to the album", ph.open_ == 0); ph.page = 0; ph.press("h_on"); ok("the pages turn", ph.page == 1); main.play(); main.hand = ""; b.drop_thing(t)
	main.critters.still = 30.0; main.critters.guest(0.0); for i in 400: main.critters.still = 30.0; main.critters.guest(0.1); if is_instance_valid(main.critters.friend): break
	ok("stand still and someone sits on your staff", is_instance_valid(main.critters.friend)); await pic("p4_friend", 0.4); main.player.velocity = Vector3(3, 0, 0); main.critters.guest(0.1); ok("it leaves when you move", not is_instance_valid(main.critters.friend))
	hush(); var lk := await near_biome(Biomes.LAKE); var leaps := 0
	for i in 60: main.living.fish_t = 0.0; main.living.fish(0.001, main.player.position + Vector3(0, 1.6, 0), false); if main.living.fishes: leaps += 1; break
	ok("fish jump in the lake", leaps > 0); if main.living.fishes: var q: Vector3 = main.living.fishes[0].n.position; face(q + Vector3(0, 0.6, 0)); await pic("p5_fish", 0.32)
	await wait(2.0); ok("and land again", main.living.fishes.is_empty())
	var row := 0
	o = await calm_field(); hush(); main.critters.set_process(false); main.player.staff.visible = false
	for k in ["rabbit", "squirrel", "frog", "songbird", "fox", "deer", "tortoise", "hedgehog", "penguin", "duck"]:
		var q: Dictionary = main.critters.put(k, Vector3(o.x + (row % 5) * 1.0 - 2.0, o.y + 0.3 + (row / 5) * 1.15, o.z), row % 3); q.n.rotation.y = 2.3; q.n.scale = Vector3.ONE * {"rabbit": 1.6, "deer": 0.6, "frog": 3.0, "songbird": 2.6, "squirrel": 2.0, "hedgehog": 2.2, "tortoise": 1.4, "fox": 0.9}.get(k, 1.2); row += 1
	await at(o.x, o.z + 2.7, o.x, o.z, o.y + 1.2); await pic("p6_animals", 0.3)
func part_cost() -> void: # how long each model takes the first time
	var l := []; var a := []
	for k in Critters.KINDS:
		for v in 3: var t := Time.get_ticks_usec(); main.critters.body(k, v); a.append([(Time.get_ticks_usec() - t) / 1000.0, k + str(v)])
	for k in Sprouts.TREES.keys() + Sprouts.PICK.keys() + ["tallgrass", "dandelion", "clover", "drygrass", "burrow", "lanternvine", "lavapool", "quicksand", "agave", "barrelcactus"] + Flora.TREES.keys() + Flora.PICK.keys():
		for v in 3: var t := Time.get_ticks_usec(); main.nature.model(k, v); l.append([(Time.get_ticks_usec() - t) / 1000.0, k + str(v)])
	for q in [a, l]: q.sort(); q.reverse(); print("all ", q.reduce(func(s, w): return s + w[0], 0.0), " ms, ", q.slice(0, 14))
func part_ice() -> void:
	still_air(); main.clock = 0.42; var o := await near_biome(Biomes.ICELAKE); clear_beasts(); hush(); var n := {}
	for i in 400:
		var a := randf() * TAU; var r := randf_range(5, 30); var q := Vector3(o.x + cos(a) * r, 0, o.z + sin(a) * r); var k := "%s %s frozen %s" % [Biomes.NAMES[main.land.biome(q.x, q.z)], "low" if main.land.y(q.x, q.z) < 0.1 else ("shore" if main.land.y(q.x, q.z) < 0.7 else "high"), main.land.frozen(q.x, q.z)]; n[k] = n.get(k, 0) + 1
	print(o, n, Critters.WHO[Biomes.ICELAKE]); await at(o.x, o.z, o.x + 14, o.z - 14, o.y + 1.0); await pic("ice", 0.5)
func part_air8() -> void: # fire in the trees
	var o := await near_biome(Biomes.REDWOOD); clear_beasts(); hush(); still_air(); main.clock = 0.5
	var d := {}
	for q in main.nature.near(main.player.position, 40.0): if main.blaze.can(q) and main.nature.clear_of(q.p, 6.0): d = q; break
	ok("a tree to burn", not d.is_empty())
	if d.is_empty(): return
	await at(d.p.x + 5.5, d.p.z + 5.5, d.p.x, d.p.z, d.p.y + 2.5); m.known["ember"] = 0; main.kindle(d); ok("it catches", main.blaze.all.size() == 1); await pic("a8_fire", 6.0)
	for i in 24: await wait(0.5); if d.gone >= 0: break
	ok("it burns down", d.gone >= 0); ok("and leaves a stump and charcoal", main.blaze.stumps.size() >= 1 and (main.drops.size() > 0 or main.count("charcoal") > 0)); await pic("a8_stump", 0.8)
	still_air("rain"); var e := {}
	for q in main.nature.near(main.player.position, 40.0): if main.blaze.can(q): e = q; break
	if e: main.kindle(e); ok("nothing catches in the rain", not e.has("lit"))

# ---------- the screens ----------
func look_around(name_: String) -> void: await wait(0.6); await shot(name_)
func part_gui1() -> void:
	main.mode = "title"; main.hud.page = ""; await look_around("g_title"); main.shelf = []
	for i in 5: var l := Wizard.roll(Wizard.blank()); l.name = ["Bo", "Ada", "Pim", "Old Hob", "Wren"][i]; main.shelf.append({"file": "x%d" % i, "name": l.name, "when": i, "bad": false, "look": l, "hat": Color.RED, "about": "Day %d, 3 lands found. Dec 27, 7:11" % (i + 2)})
	main.hud.page = "worlds"; await wait(0.5); await look_around("g_worlds"); main.hud.page = ""; main.play(); await look_around("g_new")
	for k in Kit.ITEMS: main.give(k, 5 + k.length() * 3, false)
	for i in 40: main.found.append(i * 2)
	for g in Kit.GROUPS: for k in g[2]: if k != "comet" and k != "sigh": main.magic.known[k] = k.length() * 9
	main.slots = ["ember", "gust", "split", "lift", "i:mushroom", "regrow", "i:hammer", "", ""]; main.sel = 0; main.hp = 72
	await look_around("g_play"); main.hand = "chair"; main.sel = -1; await look_around("g_hand"); main.hand = ""
	main.open("panel"); await wait(2.2); await look_around("g_satchel"); main.hud.shelf_ = 3; await wait(2.0); main.hud.shown = "wardrobe"; await look_around("g_satchel2"); main.hud.shelf_ = 5; main.hud.shown = "stormsword"; await wait(1.0); main.hud.shown = "stormsword"; await look_around("g_satchel3"); main.hud.shelf_ = 0
	await tapon("b_spells"); ok("the tabs go from page to page", main.mode == "spells")
	for i in 7: main.hud.pages.school = i; main.hud.pages.spell = ""; await wait(1.5); await shot("g_spells%d" % i)
	main.open("plans"); await wait(0.8); await look_around("g_plans"); await tapon("plan_2"); ok("a picture starts the tool", main.building and main.tool == 2 and main.mode == "play"); await look_around("g_building")
	main.tool = 6; main.station = 3; await look_around("g_station_pick"); main.set_build(false)
	main.open("menu"); await look_around("g_menu"); var v: float = main.sense
	for q in main.hud.hots.duplicate(): if q[0] == "slide_1": click(q[1].position + Vector2(q[1].size.x * 0.25, 18))
	ok("sliders slide", absf(main.sense - v) > 0.1); main.sense = 1.0; main.play()
	main.wheel_on = true; main.wheel_at = Vector2.from_angle(-PI / 2) * 188; main.hud.pages.school = 0; await look_around("g_wheel0"); main.hud.pages.school = 1; main.wheel_at = Vector2.from_angle(-PI / 6) * 290; await look_around("g_wheel1"); main.hud.pages.school = 3; main.wheel_at = Vector2.from_angle(PI / 2) * 188; await look_around("g_wheel3"); main.wheel_on = false
func part_gui2() -> void:
	for k in Kit.ITEMS: main.give(k, 5 + k.length() * 3, false)
	for i in 60: main.found.append(i * 2)
	var at: Vector3 = main.player.position + Vector3(0, 0, -3)
	for k in ["woodbench", "forge", "camerabench", "hobbytable", "stonecutter"]:
		var t: Dictionary = main.build.add_thing(k, Vector3(at.x, main.land.y(at.x, at.z), at.z), 0); main.craft.open_at(t); await wait(2.0); await look_around("g_" + k)
		if k == "woodbench": main.craft.side = 3; main.craft.cells[0] = "wood"; main.craft.cells[1] = "wood"; main.craft.cells[5] = "wood"; main.craft.cells[6] = "wood"; await look_around("g_woodbench2")
		if k == "camerabench": main.open("camera"); await look_around("g_camera")
		main.play(); main.build.drop_thing(t)
	var tr: Dictionary = main.build.add_thing("trunk", Vector3(at.x, main.land.y(at.x, at.z), at.z), 0); main.open_store({"box": tr.get("box", {}), "name": "Trunk", "lid": null, "shelf": false}); await wait(0.5); main.stow("wood", 5, true); main.stow("berry", 3, true); await look_around("g_trunk"); main.play()
	var pt: Dictionary = main.build.add_thing("cauldron", Vector3(at.x, main.land.y(at.x, at.z), at.z), 0); await wait(0.2); main.open_pot(pt); await wait(1.2); await look_around("g_pot"); main.toss("berry"); await look_around("g_pot1"); main.toss("berry"); await wait(1.0); await shot("g_pot2"); await wait(1.8); await shot("g_pot3"); main.play()
	main.open_wizard(true); await look_around("g_wizard"); main.salon.page = "staff"; await look_around("g_staff"); main.salon.page = "parts"; await look_around("g_parts"); main.salon.page = "energy"; await look_around("g_energy"); main.play()
	main.open("notes"); await look_around("g_notes"); main.play(); main.open("carve"); await look_around("g_carve"); main.play(); main.photo.open_album(); await look_around("g_album"); main.key(keyed(KEY_V)); await wait(0.1); ok("V goes from the album to the spells", main.mode == "spells"); main.photo.open_album(); await wait(0.15); await tapon("b_notes"); ok("a tab goes from the album to the notes", main.mode == "notes"); await tapon("b_bag"); ok("and from the notes to the satchel", main.mode == "panel"); main.play()
# ---------- two games at once: run duo1 with duo2 (the world) and duo3 with duo4 (dueling, sleeping, coming back) ----------
func meet(n: String, secs := 25.0) -> void: # both wait here for the other
	var mine := "%s/duo_%s_%s" % [dir, part, n]
	var other := "%s/duo_%s_%s" % [dir, {"duo1": "duo2", "duo2": "duo1", "duo3": "duo4", "duo4": "duo3", "duo5": "duo6", "duo6": "duo5", "duo7": "duo8", "duo8": "duo7"}[part], n]
	FileAccess.open(mine, FileAccess.WRITE).store_string("x")
	while not FileAccess.file_exists(other) and secs > 0: await wait(0.05); secs -= 0.05
	if secs <= 0: ok("the other one got to " + n, false)
	await wait(0.6)
func leave_(n: String, s: String) -> void: # in its own function, so the file is closed
	var f := FileAccess.open(dir + "/duo_" + n, FileAccess.WRITE)
	f.store_string(s); f.close()
func pair_() -> int: return 0 if part in ["duo1", "duo2"] else (2 if part in ["duo3", "duo4"] else (6 if part in ["duo7", "duo8"] else 4))
func pair() -> String: return str(pair_())
func pal() -> Friend: return main.net.friends.values()[0] if main.net.friends else null
func beside(k: String) -> Dictionary:
	for q in b.things: if q.kind == k: return q
	return {}
func duo(first: bool) -> void:
	var net: Net = main.net
	net.gid = "one" if first else "two"
	main.made = true
	main.look.name = "Bo" if first else "Pim"
	var p: Player = main.player
	if first:
		c = Vector3(-14, main.land.y(-14, 16), 16)
		b.add_thing("trunk", Vector3(c.x + 3, main.land.y(c.x + 3, c.z), c.z), 0.0)
		b.add_thing("lantern" if Kit.ITEMS.has("lantern") else "chair", Vector3(c.x - 3, main.land.y(c.x - 3, c.z), c.z), 0.4)
		main.nature.take(prop(["rock"]), 0)
		p.position = c; net.open_door()
		var q := Net.read_code(net.code); ok("a code can be read back", q[0] == "127.0.0.1" and q[1] == net.port and q[2] == net.key_)
		q = Net.read_code(Net.pack_code("203.114.255.9", 24873, 65001).to_lower()); ok("any code can be read back", q == ["203.114.255.9", 24873, 65001])
		FileAccess.open(dir + "/duo_code" + pair(), FileAccess.WRITE).store_string(net.code)
	else:
		while not FileAccess.file_exists(dir + "/duo_code" + pair()): await wait(0.1)
		await wait(0.2)
		if part == "duo2": net.look_round(); await wait(2.2); ok("the world shows up in the house", net.lan.size() == 1); net.stop_looking()
		var good := FileAccess.get_file_as_string(dir + "/duo_code" + pair()); var q := Net.read_code(good)
		net.call_up(q[0], q[1], (q[2] + 1) & 0xffff); await wait(1.2); ok("a wrong code is turned away", not net.on and net.note.contains("code"))
		net.join(good)
	var w := 0.0
	while not net.friends and w < 20: await wait(0.1); w += 0.1
	ok("they meet", net.friends.size() == 1)
	if not net.friends: return
	main.look.name = "Bo" if first else "Pim"
	if not first: main.look.robe = Wizard.CLOTH[7]; main.look.hatc = Wizard.CLOTH[7]; main.look.beard = 2; main.made = true; if main.mode == "wizard": main.finish_wizard(false)
	await meet("in"); b = main.build; m = main.magic; p = main.player
	var sum := [b.things.size(), b.pieces.size(), main.herd.all.size(), main.nature.all.filter(func(d): return d.gone >= 0 and not d.i is Vector3i).size(), main.sd]
	FileAccess.open("%s/duo_sum_%s" % [dir, part], FileAccess.WRITE).store_string(str(sum)); await meet("sum")
	ok("same world on both sides", FileAccess.get_file_as_string(dir + "/duo_sum_duo" + str(1 + pair_()) + "") == FileAccess.get_file_as_string(dir + "/duo_sum_duo" + str(2 + pair_()) + "")); print(sum)
	c = Vector3(-14, main.land.y(-14, 16), 16)
	# standing face to face
	await at(c.x - 1.6 if first else c.x + 1.6, c.z, c.x + 1.6 if first else c.x - 1.6, c.z); await meet("face"); await shot("duo_%s_face" % part)
	ok("the friend stands where they are", pal().position.distance_to(Vector3(c.x + (1.6 if first else -1.6), pal().position.y, c.z)) < 0.4 and pal().called == ("Pim" if first else "Bo"))
	var ground0: float = main.land.y(c.x + 6, c.z + 6)
	if pair_() == 0: await duo_world(first, ground0)
	elif pair_() == 4: await duo_hell(first)
	elif pair_() == 6: await duo_way(first)
	else: await duo_fight(first)
func duo_world(first: bool, ground0: float) -> void:
	var net: Net = main.net
	var p: Player = main.player
	# building, trunks and trees
	if first: for i in 3: b.add_piece(b.wall_set(PackedVector3Array([Vector3(c.x - 3 + i * 2, c.y, c.z - 4), Vector3(c.x - 1 + i * 2, c.y, c.z - 4)]), false, c.y)[0])
	await meet("wall"); ok("walls appear", b.pieces.size() == 3)
	var tr := beside("trunk")
	if not first: main.bag["wood"] = 30; main.open_store({"box": tr.box, "name": "Trunk", "lid": null, "shelf": false}); main.stow("wood", 12, true)
	await meet("trunk")
	if first: main.open_store({"box": tr.box, "name": "Trunk", "lid": null, "shelf": false}); ok("a trunk in use stays shut", main.mode == "play")
	await meet("trunk2"); main.play(); await meet("trunk3"); ok("what goes in a trunk is there for both", tr.box.get("wood", 0) == 12)
	if not first: b.drop_piece(b.pieces[1]); b.drop_thing(beside("lantern") if beside("lantern") else beside("chair")); var o := prop(["pine", "oak"]); main.chop(o, 99, o.p); leave_("tree", var_to_str(o.i))
	await meet("cut"); ok("a wall comes down for both", b.pieces.size() == 2); var tree: Dictionary = net.prop_of(str_to_var(FileAccess.get_file_as_string(dir + "/duo_tree"))); ok("a tree falls for both", tree.gone >= 0)
	if first: main.land.edit(c + Vector3(6, 0, 6), 3.0, func(_q: Vector2, was: float, d: float) -> float: return was + 2.0 * maxf(1.0 - d / 3.0, 0.0)); main.land.flush()
	await meet("land"); ok("land rises for both", main.land.y(c.x + 6, c.z + 6) > ground0 + 1.0)
	# fences, gates, paper
	if first: main.yard.lay("fence", [on(c + Vector3(-3, 0, 5)), on(c + Vector3(-1, 0, 5))], 2); var gg: Dictionary = b.add_thing("fencegate", on(c + Vector3(0.5, 0, 5)), 0.0); gg.yard = {"open": false}; main.yard.dress(gg); b.pieces[0].skin = {"a": "starpaper"}; b.draw_piece(b.pieces[0])
	await meet("yard1"); await wait(1.0); ok("a fence, a gate and paper for both", things_of("fence").size() == 1 and things_of("fencegate").size() == 1 and b.pieces.any(func(q): return q.get("skin", {}).get("a", "") == "starpaper"))
	if not first and things_of("fencegate"): main.yard.turn_gate(things_of("fencegate")[0])
	await meet("yard2"); await wait(1.0); ok("a gate opens for both", things_of("fencegate").size() == 1 and things_of("fencegate")[0].yard.open)
	# a treasure for two
	if first: main.hoard.bury()
	await meet("dig0"); await wait(1.0); var tk: Vector2i = main.hoard.open_one(); ok("the same treasure for both", tk != Sites.NONE)
	if tk != Sites.NONE:
		if not first: for i in 5: main.sites.state[tk].dug += 1; await wait(0.3)
		await meet("dig1"); await wait(1.2); ok("dug up for both", main.sites.state[tk].dug == 5 and main.sites.state[tk].trunks[0].has("gold"))
	# one thing on the ground, two pairs of hands
	var n0: int = main.count("glim") if Kit.ITEMS.has("glim") else 0
	if first: main.drop("mushroom", c + Vector3(0, 1, 0))
	var m0: int = main.count("mushroom"); await at(c.x + (0.3 if first else -0.3), c.z, c.x, c.z - 3); await wait(2.0)
	leave_("got_" + part, str(main.count("mushroom") - m0)); await meet("drop")
	print("got ", main.count("mushroom") - m0, " left ", main.drops.size()); ok("only one of them gets it", int(FileAccess.get_file_as_string(dir + "/duo_got_duo1")) + int(FileAccess.get_file_as_string(dir + "/duo_got_duo2")) == 1)
	# a gift, a word, a mend
	await at(c.x - 1.2 if first else c.x + 1.2, c.z, c.x + 1.2 if first else c.x - 1.2, c.z); await meet("gift0")
	if first: main.bag["berry"] = 3; main.hand = "berry"; main.seek(); ok("looking at a friend", main.target.get("what", "") == "friend"); await shot("duo_give"); main.interact(); main.hand = ""; net.speak("Hello there")
	else: main.bag.erase("berry"); main.hp = 40
	await meet("gift"); if not first: ok("a gift arrives", main.count("berry") == 1); ok("words arrive", net.lines.size() > 0); await shot("duo_words")
	if first: m.known["mend"] = 0; duo_cast("mend"); 
	await meet("mend"); if not first: ok("Mend helps a friend", main.hp > 52)
	# beasts
	var z := find_or_make(first)
	await meet("beast"); z = net.find_beast(FileAccess.get_file_as_string(dir + "/duo_beast")); ok("a beast is there for both", z != null and z.alive)
	if z:
		FileAccess.open("%s/duo_at_%s" % [dir, part], FileAccess.WRITE).store_var([z.position, z.far]); await meet("beast2")
		var a1: Array = FileAccess.open(dir + "/duo_at_duo1", FileAccess.READ).get_var(); var a2: Array = FileAccess.open(dir + "/duo_at_duo2", FileAccess.READ).get_var()
		ok("in the same place, run by one", a1[0].distance_to(a2[0]) < 1.6 and a1[1] != a2[1])
		print("beast ", z.kind, " ", z.hp, " far ", z.far); if first != a2[1]: z.hurt(3) # the one who does not run it
		await wait(0.1); await meet("beast3"); print("beast now ", z.hp, " of ", z.HP.get(z.kind, 0)); ok("both see it hurt", z.hp < z.HP[z.kind])
		if not first: kill_(z)
		await meet("beast4"); ok("and gone for both", not z.alive)
	# far apart, and then not
	await wait(4.0); ok("being together teaches By Your Side", m.known.has("beside")); main.hud.fans.clear(); await meet("far0")
	if first: main.land_at(Vector3(c.x + 420, 0, c.z)); p.position = Vector3(c.x + 420, main.land.y(c.x + 420, c.z) + 0.2, c.z); await wait(1.5)
	await meet("far1"); await wait(0.5)
	if not first:
		ok("the friend is far", pal().goal.distance_to(p.position) > 300); print(net.where_to()); main.hp = 100; m.wait = {}; m.cast("beside", false, true); await wait(2.2)
		print("landed ", p.position, " friend ", pal().goal); ok("and now beside them", p.position.distance_to(pal().goal) < 4.0 and p.position.y > main.land.y(p.position.x, p.position.z) - 0.3); face(pal().mid()); await wait(0.3); await shot("duo_beside")
		m.wait = {}; ok("not when they are right there", not net.visit())
	await meet("far2")
	print("sent %d KB" % (net.sent_t / 1024)); await meet("end")
func duo_fight(first: bool) -> void:
	var net: Net = main.net
	var p: Player = main.player
	# dueling
	main.hp = 100; m.known["ember"] = 3; await at(c.x - 3 if first else c.x + 3, c.z, c.x + 3 if first else c.x - 3, c.z); await meet("d0")
	if first: pal().hurt(20)
	await meet("d1"); ok("nobody is hurt in peace", main.hp > 99.0)
	net.toggle_fight(); await meet("d2"); ok("the duel is on", net.dueling(pal()) and m.known.has("fumble")); await shot("duo_%s_duel" % part)
	if first: main.slots[0] = "ember"; main.take_slot(0); face(pal().mid()); main.act(true, false); main.act(false, false); await wait(0.1); await shot("duo_ember")
	else: await wait(0.35); await shot("duo_ember2")
	await meet("d3"); if not first: ok("Ember hits a wizard", main.hp < 99.0); print("hp ", main.hp)
	await wait(0.6); main.hp = 100
	if first: face(pal().mid()); duo_cast("fumble")
	await wait(0.4); if not first: ok("Fumble stops spells", net.fumble > 0); var t0: int = m.bolts.size(); m.wait = {}; m.cast("ember", false, true); ok("really", m.bolts.size() == t0)
	await meet("d4"); await wait(3.0)
	if not first: duo_cast("backfire")
	await meet("d5"); if first: pal().hurt(30)
	await wait(0.6); print("backfire: hp ", main.hp); ok("Backfire sends it back", main.hp < 99 if first else main.hp > 99); await meet("d6"); main.hp = 100; await wait(0.4)
	if first: main.arts.temps.append({"kind": "snare", "n": main.arts.snare_ring(pal().position), "t": 30.0, "pw": 0})
	await wait(0.5); await shot("duo_%s_snare" % part); if not first: ok("a snare holds", net.root > 0 and main.hp < 99)
	await meet("d7"); await wait(3.0); var from := p.position
	if first: face(pal().mid()); ok("Switch works", duo_cast("switch"))
	await wait(0.5); ok("they trade places", p.position.distance_to(from) > 4.0); await meet("d8")
	if first: duo_cast("decoy")
	await wait(0.6); await shot("duo_%s_decoy" % part); if not first: ok("the real one is gone from sight", pal().shade and not pal().visible and main.arts.temps.any(func(q): return q.kind == "decoy"))
	await meet("d9"); await wait(3.5); main.hp = 100 if first else 5; await wait(0.5)
	if first: pal().hurt(40)
	await wait(1.2); if not first: ok("you can lose", main.mode == "dead" and main.passing.by.contains("Bo"))
	else: ok("the loser lies down", not pal().alive); face(pal().mid()); await shot("duo_fallen")
	await meet("d10"); if first: net.use(pal())
	await meet("d11"); if not first: ok("a friend helps you up", main.mode == "play" and main.hp > 40)
	else: ok("and they stand again", pal().alive)
	net.toggle_fight(); main.fighting = 0.0; if net.fight: net.fight = false
	# the night
	main.fighting = 0.0; var day0: int = main.days; main.clock = 0.85 if first else main.clock; await wait(1.5); ok("the same hour", main.is_night())
	await meet("n0"); if first: main.sleep(); await wait(0.5); ok("sleep waits for the other", net.rest and main.days == day0); await shot("duo_wait")
	await meet("n1"); if not first: main.sleep()
	await wait(4.0); ok("then it is morning for both", main.days > day0 or not main.is_night()); await meet("n2")
	main.open("menu"); main.hud.page = "friends"; await wait(0.5); for i in 14: RenderingServer.force_draw(false); await get_tree().process_frame
	await shot("duo_%s_page" % part); main.hud.page = ""; main.play()
	print("sent %d KB" % (net.sent_t / 1024))
	# going and coming back
	if not first: main.bag["stone"] = 77; main.to_title(); ok("home again", main.mode == "title" and not net.on)
	await meet("bye"); await wait(0.5)
	if first: ok("the friend has gone", net.friends.is_empty()); main.robot = true; main.save(); ok("their things are in the save", main.everything().guests.has("two"))
	else: net.join(FileAccess.get_file_as_string(dir + "/duo_code" + pair()))
	await meet("again"); await wait(1.5); ok("back together", net.friends.size() == 1)
	if not first: ok("with what they had", main.count("stone") == 77)
	await meet("end"); if first: main.net.leave(); ok("alone again", not net.on and main.mode == "play")
	await wait(1.5); if not first: ok("a closed world sends you home", main.mode == "title" and net.note.contains("closed")); await shot("duo_closed")
	await wait(0.5)
func find_or_make(first: bool) -> Beast:
	if first:
		var z: Beast = main.herd.add("lion" if Wild.NAMES.has("lion") else "scarebeast", 0, c + Vector3(0, 0, -9)); z.position = Vector3(c.x, main.land.y(c.x, c.z - 9), c.z - 9); z.kept = true if z is Wild else false
		z.still = 60.0
		main.net.herd_facts(); FileAccess.open(dir + "/duo_beast", FileAccess.WRITE).store_string(z.nid); return z
	return null
func part_duo1() -> void: await duo(true)
func part_duo2() -> void: await duo(false)
func part_duo3() -> void: await duo(true)
func part_duo4() -> void: await duo(false)
func part_together() -> void: # the pages, alone
	main.look.name = "Bo"; main.made = true
	main.mode = "title"; main.hud.page = "friends"; await wait(0.4); await shot("t_title"); main.net.typed = "WZ42HD7KQM"; main.net.lan = {"x": ["Pim", 24870, 1, 1e9]}; await wait(0.3); await shot("t_code"); main.net.typed = ""
	main.hud.page = ""; await shot("t_front"); main.play(); main.open("menu"); await shot("t_menu"); await tapon("n_open"); ok("the menu leads there", main.hud.page == "friends")
	await tapon("n_host"); ok("the door opens", main.net.on and main.net.code.length() == 11); await wait(1.0); await shot("t_host")
	await tapon("n_shut"); ok("and shuts", not main.net.on and main.mode == "play")
	for k in ["backfire", "fumble", "snare", "decoy", "switch"]: m.known[k] = 3
	main.open("spells"); main.hud.pages.school = 6
	for k in ["backfire", "fumble", "snare", "decoy", "switch"]: main.hud.pages.spell = k; await wait(1.7); await shot("t_" + k)
	main.play(); main.wheel_on = true; main.wheel_at = Vector2.from_angle(-PI / 2 + 6 * TAU / 7) * 100; await wait(0.5); await shot("t_wheel"); main.wheel_on = false
	# and what they do to beasts
	c = Vector3(-14, main.land.y(-14, 16), 16); await at(c.x, c.z, c.x, c.z - 5)
	var z: Beast = main.herd.add("lion" if Wild.NAMES.has("lion") else "scarebeast", 0, c + Vector3(0, 0, -5)); z.position = Vector3(c.x, main.land.y(c.x, c.z - 5), c.z - 5); await wait(0.2); face(z.mid())
	duo_cast("fumble"); ok("Fumble stops a beast", z.still > 0)
	var was: Vector3 = main.player.position; face(z.mid()); duo_cast("switch"); ok("Switch with a beast", main.player.position.distance_to(was) > 3)
	main.arts.give("backfire", 2.0); main.hp = 90; var h0: float = z.hp; main.damage(10); ok("Backfire on a beast", main.hp >= 90 and z.hp < h0)
	for i in 4: at(c.x + 3, c.z, c.x + 3, c.z - 2.5); await wait(0.2); face(Vector3(c.x + 3, c.y, c.z - 2.5)); duo_cast("snare")
	ok("three snares at most", main.arts.temps.filter(func(t): return t.kind == "snare").size() == 3); await shot("t_snares")
	duo_cast("decoy"); await wait(1.0); await shot("t_decoyed"); ok("a copy walks off", main.arts.temps.any(func(t): return t.kind == "decoy")); await wait(7.5); ok("and stops", not main.arts.temps.any(func(t): return t.kind == "decoy"))
func duo_cast(id: String) -> bool:
	m.known[id] = maxi(m.known.get(id, 0), 0); m.wait = {}
	var p: Player = main.player
	var h: Dictionary = main.aim(30.0, 1 | 2 | 4)
	return main.arts.cast(id, false, h, h.position if h else p.position - p.global_basis.z * 5, p.tip.global_position)
# ---------- Hell and Ossify ----------
func hellspot(x: float, z: float) -> Vector3: # measured from the castle's middle, front towards +z
	var q: Vector2 = main.land.bio.pit + Vector2(x, z).rotated(-main.land.bio.pit_yaw); return Vector3(q.x, main.land.y(q.x, q.y), q.y)
func to_hell(a: Vector2, look_: Vector2) -> void:
	main.land_at(hellspot(a.x, a.y) + Vector3(0, 0.2, 0)); main.player.position = hellspot(a.x, a.y) + Vector3(0, 0.2, 0); face(hellspot(look_.x, look_.y) + Vector3(0, 4, 0)); main.hot = 1.0; await wait(1.5)
func part_ossi() -> void: # the model on its own
	await to_hell(Vector2(26, 100), Vector2(0, 100))
	var o := OssiBody.new(); var p := hellspot(0, 100)
	main.world.add_child(o); o.position = p; o.rotation.y = main.land.bio.pit_yaw + PI
	var cam := Camera3D.new(); main.world.add_child(cam); cam.fov = 50; cam.current = true; main.hud.visible = false; main.player.visible = false
	for q in [["ossi_front", Vector3(0, 4.2, 17), 4.0], ["ossi_side", Vector3(12, 5.5, 11), 4.0], ["ossi_face", Vector3(1.5, 4.4, 7.4), 4.7], ["ossi_back", Vector3(-9, 7, -13), 4.0]]:
		cam.global_position = p + q[1].rotated(Vector3.UP, main.land.bio.pit_yaw); cam.look_at(p + Vector3(0, q[2], 0)); o.t += 0.2; o.pose(); await wait(0.3); await shot(q[0])
	o.roar.visible = true; o.grin.visible = false; o.high = 3.2; o.hand_at = [Vector3(-4.4, 2.6, -1.8), Vector3(5.6, 0, -1.6)]; o.pose(); cam.global_position = p + Vector3(-3, 2.0, 13).rotated(Vector3.UP, main.land.bio.pit_yaw); cam.look_at(p + Vector3(0, 3.6, 0)); await wait(0.3); await shot("ossi_roar")
func part_hell1() -> void: # the land, the road, the outside
	await to_hell(Vector2(0, 330), Vector2(0, 100)); await shot("h_far"); print("hell at ", main.land.bio.pit, " cell ", main.land.bio.hell, " from ", main.land.bio.pit.length())
	ok("this is Hell", main.land.biome(main.player.position.x, main.player.position.z) == Biomes.HELL)
	await to_hell(Vector2(0, 112), Vector2(0, 40)); await wait(1.5); await shot("h_front"); await to_hell(Vector2(3, 82), Vector2(0, 48)); await wait(0.5); await shot("h_gate"); await to_hell(Vector2(58, 84), Vector2(0, 0)); await shot("h_side")
	var u: Dictionary = main.sites.up[main.land.bio.hell]; print("faces ", u.w.g.skin.size() / 3, " fires ", u.w.fires.size(), " worst ", main.sites.worst)
	ok("the road is dry all the way", range(60, 340, 2).all(func(z): return not main.land.lava(hellspot(0, z).x, hellspot(0, z).z)))
	var hot := 0; for i in 400: var q := hellspot(randf_range(-200, 200), randf_range(-200, 300)); hot += int(main.land.lava(q.x, q.z)); 
	print("lava ", hot / 4, "%"); ok("plenty of lava, plenty of land", hot > 40 and hot < 260)
func inside_(p: Vector3) -> Vector3: return main.sites.up[main.land.bio.hell].xf * p
func part_hell2() -> void: # the rooms of two different worlds, and the hall
	await to_hell(Vector2(0, 60), Vector2(0, 0)); await wait(1.0)
	var u: Dictionary = main.sites.up[main.land.bio.hell]; var d: Dictionary = u.w.plan; var n := 0
	main.player.position = inside_(Vector3(0, 0.2, -8)); face(inside_(Vector3(0, 6, -46))); await wait(0.6); await shot("h_hall"); main.player.position = inside_(Vector3(12, 0.2, -38)); face(inside_(Vector3(-4, 5, -6))); await wait(0.4); await shot("h_hall2")
	for q in d.rooms:
		n += 1
		var a: Vector3 = Tyranny.mid(q.at) + Vector3(4.6, 0.2, 1.2); var b: Vector3 = Tyranny.mid(q.at + q.size - Vector2i.ONE) + Vector3(-3, 1.6, -2)
		main.player.position = inside_(a); main.player.velocity = Vector3.ZERO; face(inside_(b)); await wait(0.35); await shot("h_room%02d_%s" % [n, q.theme])
func part_hell3() -> void: # every castle can be walked, whatever the dice say
	var r := RandomNumberGenerator.new(); var seen := {}; var fine := true
	for s in 300:
		r.seed = s; var d := Tyranny.deal(r); seen[str(d.rooms)] = true
		var at := [Vector2i(2, 0)]; var been := {Vector2i(2, 0): true}
		while at: var c: Vector2i = at.pop_back(); for o in [Vector2i(1, 0), Vector2i(-1, 0), Vector2i(0, 1), Vector2i(0, -1)]: var q: Vector2i = c + o; if d.room.has(q) and not been.has(q) and (d.room[q] == d.room[c] or d.ways.has([c, q]) or d.ways.has([q, c])): been[q] = true; at.append(q)
		if been.size() != 20 or d.room.size() != 20: fine = false
	ok("all 300 castles join up", fine); ok("and nearly all differ", seen.size() > 295)
func hall() -> void: # in the hall, in front of him
	await to_hell(Vector2(0, 62), Vector2(0, 0)); await wait(0.6); main.player.position = inside_(Vector3(0, 0.2, -10)); main.player.velocity = Vector3.ZERO; face(inside_(Vector3(0, 5, -42))); await wait(0.3)
func at_him(p: Vector3, look_ := 4.0) -> void: main.player.position = inside_(p); main.player.velocity = Vector3.ZERO; face(inside_(main.ossify.pos + Vector3(0, look_, 0)))
func part_hell4() -> void: # the whole fight, hit by hit
	var o: Ossify = main.ossify
	await to_hell(Vector2(0, 62), Vector2(0, 0)); await wait(0.6); main.player.position = inside_(Vector3(0, 0.2, 2.0)); await wait(0.3)
	ok("he waits on his throne", o.on and o.mode == "throne"); ok("nobody is safe in his house", not main.safe)
	await hall(); await wait(0.4); await shot("f_wake"); ok("he notices you", o.mode == "wake"); await wait(1.0); await shot("f_leap"); await wait(2.0); ok("and comes down", o.mode == "fight")
	var f: Fiend = o.parts.body; var h0 := o.hp; f.hurt(50); ok("he does not feel it up there", o.hp == h0)
	var me := func() -> Array: return [0, o.here(main.player.position), false]
	for k in ["slam", "spit", "breath", "rain"]:
		main.hp = 100; main.mode = "play"; o.act = {}; o.stuck = [0.0, 0.0]; o.rest = 99.0; at_him(o.pos + Vector3(2, 0, 9.5)); await wait(0.5); o.attack(k, me.call(), [me.call()])
		var late: float = {"slam": 0.8, "spit": 1.3, "breath": 2.4, "rain": 1.35}[k]; await wait(late); await shot("f_" + k); await wait(0.55); await shot("f_%s2" % k); await wait(1.6); ok("%s hurts if you stand there" % k, main.hp < 100); print(k, " hp ", main.hp); main.hp = 100; main.player.position = inside_(Vector3(-13, 0.2, -30)); await wait(1.0)
	main.hp = 100; o.sweep(); o.rest = 99.0; o.act = {}; o.horde(); await wait(1.0); at_him(o.pos + Vector3(0, 0, 11)); await wait(0.6); await shot("f_horde"); ok("a horde", o.imps.size() >= 3); await wait(3.5); ok("they bite", main.hp < 100)
	for q in o.imps.values(): q.hurt(40)
	await wait(0.8); ok("and can be beaten", o.imps.is_empty())
	for round_ in 3:
		main.hp = 100; o.rest = 99.0; o.act = {}; o.stuck = [0.0, 0.0]; at_him(o.pos + Vector3(0, 0, 10)); await wait(0.9)
		var i := round_ % 2; o.stuck[i] = 2.0; await wait(0.1); o.parts["hand%d" % i].hurt(56); await wait(0.1); ok("down he goes", o.mode == "down"); await wait(0.8); at_him(o.pos + Vector3(1.5, 0, 6.5), 3.0); await wait(0.2)
		if round_ == 0: await shot("f_down")
		o.parts.body.hurt(150); o.parts.body.hurt(150); await wait(0.3)
		if round_ < 2: ok("only a third at a time", absf(o.hp - o.most * (2 - round_) / 3.0) < 1 and o.mode == "rise" and o.phase == round_ + 2); await wait(2.2)
	ok("beaten", o.mode == "end"); await wait(2.6); await shot("f_end"); await wait(2.4); ok("gone for good", o.mode == "gone" and o.beaten()); ok("the horn", main.count("tyranthorn") == 1); ok("the spell", main.magic.known.has("horde")); main.player.position = inside_(Vector3(0, 0.2, -34.2)); face(inside_(Ossify.BOWL)); await wait(0.5); await shot("f_after")
	main.look_t = 0; await wait(0.3); ok("the bowl asks", main.target.get("what", "") == "bowl"); main.bag["ash"] = 3; main.interact(); ok("he can be called back", o.mode == "throne" and not o.beaten() and main.count("ash") == 0)
func part_hell5() -> void: # the horn, the little horde, being thrown out, the guards
	var o: Ossify = main.ossify; await to_hell(Vector2(0, 62), Vector2(0, 0)); await wait(0.5)
	var g: Array = main.sites.up[o.cell].w.guards[0]; main.player.position = inside_(g[0] + Vector3(0, 0.2, 0)); await wait(1.4); ok("guards wake", not o.imps.is_empty()); face(o.imps.values()[0].global_position); await shot("f_guards"); await wait(2.5); ok("and find you", main.hp < 100)
	main.hp = 100; main.magic.learn("horde"); main.magic.wait.clear(); main.magic.cast("horde", false, true); await wait(1.2); ok("three of your own", o.pals.size() == 3); await shot("f_pals"); var n := o.imps.size(); main.hp = 100; await wait(5.0); ok("they fight for you", o.imps.size() < n or o.imps.values().any(func(f): return f.hp < 26)); print("left ", o.imps.size(), " of ", n)
	for f in o.imps.values(): f.hurt(99)
	await wait(0.8); ok("the room stays empty", o.imps.is_empty() or o.imps.values().all(func(f): return f.post != 0)); ok("and the world remembers", main.sites.state[o.cell].cleared.has(0)); o.pal_t = 0.0; await wait(0.8)
	await hold_("tyranthorn"); await wait(0.4); await shot("f_horn"); var i := o.imp("x", o.here(main.player.position - main.player.basis.z * 1.8 + Vector3(0, 1.2, 0)), 500, -1); await wait(0.9); i.cool = 9; i.position = o.here(main.player.position - main.player.basis.z * 1.6 + Vector3(0, 1.2, 0)); var h0 := i.hp; main.player.velocity.y = 5.0; await wait(0.15); main.hobby.cool = 0; main.act(true, false); await shot("f_ring"); await wait(0.2); print("horn ", h0 - i.hp); ok("a heavy swing and a ring of fire", h0 - i.hp >= 58)
	o.lose("x"); await hall(); await wait(3.5); main.hp = 3; o.singe(20, "It was Ossify's hand"); await wait(0.3); ok("you can die here", main.mode == "dead"); ok("and know why", main.passing.by == "It was Ossify's hand"); await wait(3.2); await shot("f_dead"); main.passing.wake(); await wait(4.0); ok("thrown out at the gate", o.here(main.player.position).z > 60 and main.mode == "play"); await wait(3.5); ok("and he sits down again", o.mode == "throne" and o.hp == Ossify.HP)
func part_duo5() -> void: await duo(true)
func part_duo6() -> void: await duo(false)
func duo_hell(first: bool) -> void: # him, on two screens
	var o: Ossify = main.ossify; var sd := -1.0 if first else 1.0
	if not first: await wait(2.0) # so that the host has him
	await to_hell(Vector2(sd * 2, 66), Vector2(0, 0)); await wait(1.0); await meet("gate"); ok("the castle stands for both", o.on)
	if not first: await wait(1.5)
	main.player.position = inside_(Vector3(sd * 9, 0.2, -7)); await meet("hall"); ok("he sits still for both", o.mode == "throne")
	if first: main.player.position = inside_(Vector3(-9, 0.2, -11))
	await wait(4.2); await meet("awake"); ok("he wakes on both screens", o.mode == "fight" and o.keeper == 1); ok("and is tougher for two", o.most == Ossify.HP or o.most == Ossify.HP + 250.0); print("most ", o.most, " ", o.mode, " keeper ", o.keeper, " me ", main.net.me)
	if first: o.rest = 99.0; o.act = {}; o.stuck = [0.0, 0.0]
	main.hp = 100; main.player.position = inside_(o.pos + Vector3(sd * 8, 0, 9)); face(inside_(o.pos + Vector3(0, 4, 0))); await wait(0.6); await meet("seen"); await shot("duo_%s_oss" % part)
	if first: o.act = {"k": "none", "t": 0.0, "tell": 1.0, "time": 5.0}
	await wait(1.2); leave_("pos_" + part, var_to_str(o.pos)); await meet("pos"); var there: Vector3 = str_to_var(FileAccess.get_file_as_string(dir + "/duo_pos_" + ("duo6" if first else "duo5"))); print("hp apart ", there.distance_to(o.pos), " keeper ", o.keeper); ok("in the same place", there.distance_to(o.pos) < 0.3)
	if first: o.act = {}; var q: Array = o.people().filter(func(z): return z[0] != 1)[0]; o.attack("slam", q, [q])
	await wait(3.0); ok("his hand finds the other one only" if first else "his hand finds me", main.hp > 80 if first else main.hp <= 74); print("hp ", main.hp); await meet("slam")
	if first: o.horde()
	await wait(0.9); ok("the same horde", o.imps.size() >= 4); await meet("horde")
	if first: for f in o.imps.values(): f.hurt(40)
	await wait(1.2); ok("gone for both", o.imps.is_empty()); await meet("nohorde")
	if first: o.rest = 99.0; o.act = {}
	main.hp = 100; await wait(0.8); if not first: o.parts.hand0.hurt(70); o.parts.hand0.hurt(70)
	await wait(0.6); ok("the guest brings him down", o.mode == "down"); await meet("down"); await shot("duo_%s_down" % part)
	if not first: o.parts.body.hurt(150); o.parts.body.hurt(200)
	await wait(0.6); print("hp left ", o.hp, " ", o.mode); ok("the guest hurts him", o.hp < o.most * 0.7 and o.phase == 2 or o.mode == "rise"); await meet("hurt")
	main.hp = 100; var kept := o.hp
	if first: main.player.position = hellspot(0, 90) + Vector3(0, 0.3, 0) # the one who runs him walks out
	await wait(4.0); main.hp = 100; await meet("handed"); print("keeper ", o.keeper, " hp ", o.hp, " was ", kept); ok("the other one takes him over", o.keeper != 1 and absf(o.hp - kept) < 1 and o.mode == "fight")
	if first: main.player.position = inside_(Vector3(-9, 0.2, -8))
	await meet("back"); main.hp = 100; await wait(0.8); ok("and keeps him", o.keeper != 1)
	if not first:
		for i in 2: o.phase = 3; o.mode = "down"; o.mode_t = 0.0; o.act = {}; o.hp = 30.0
	await wait(0.4); if first: for i in 3: o.parts.body.hurt(150); await wait(0.1)
	await wait(1.0); ok("beaten on both", o.mode == "end"); await meet("end"); await wait(5.0); ok("both get the horn", main.count("tyranthorn") == 1); ok("both get the spell", main.magic.known.has("horde")); ok("and the world knows", o.beaten() and o.mode == "gone"); await meet("gone")
	if first: main.magic.wait.clear(); o.call_pals(2)
	await wait(1.0); ok("a friend's little demons", o.pals.size() == 3 if first else o.their_pals.size() == 1); await shot("duo_%s_pals" % part); await meet("pals")
	if first: main.bag["ash"] = 3; o.call_back()
	await wait(0.6); ok("called back for both", o.mode in ["throne", "wake"] and not o.beaten()); await meet("bye")
func part_hell6() -> void: # how smooth, and how long the worst frame on the way in
	DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_DISABLED); Engine.max_fps = 0
	await to_hell(Vector2(0, 260), Vector2(0, 0)); await wait(1.5); main.sites.worst = 0; var late := 0.0; var last := Time.get_ticks_usec()
	for i in 1400:
		if i == 700: print("again"); late = 0.0; main.player.position = hellspot(0, 500); await wait(1.5); last = Time.get_ticks_usec()
		main.player.position = hellspot(0, 260 - (i % 700) * 0.28) + Vector3(0, 0.3, 0); await get_tree().process_frame
		var n := Time.get_ticks_usec()
		if i % 700 > 3 and n - last > 25000: print("  %.1f ms at %d m, bits %d, process %.1f physics %.1f draws %d sites %d herd %d tufts %d chunks %d nodes %d" % [(n - last) / 1000.0, 260 - (i % 700) * 0.28, main.sites.bit_by_bit.size(), Performance.get_monitor(Performance.TIME_PROCESS) * 1000, Performance.get_monitor(Performance.TIME_PHYSICS_PROCESS) * 1000, Performance.get_monitor(Performance.RENDER_TOTAL_DRAW_CALLS_IN_FRAME), main.sites.up.size(), main.herd.all.size(), main.nature.tufts.size(), main.land.chunks.size(), Performance.get_monitor(Performance.OBJECT_NODE_COUNT)])
		if i % 700 > 3: late = maxf(late, (n - last) / 1000.0)
		last = n
	print("worst frame on the way in %.1f ms, castle step %.1f ms" % [late, main.sites.worst / 1000.0]); ok("no hitch on the way in", late < 45)
	var o: Ossify = main.ossify
	for q in [["front", Vector3(0, 0.3, 80), Vector3(0, 8, 0)], ["rooms", Tyranny.mid(Vector2i(0, 0)) + Vector3(0, 0.3, 0), Tyranny.mid(Vector2i(4, 3)) + Vector3(0, 2, 0)], ["fight", Vector3(0, 0.3, -12), Vector3(0, 4, -40)]]:
		main.player.position = inside_(q[1]); face(inside_(q[2])); await wait(1.0 if q[0] != "fight" else 3.6); if q[0] == "fight": o.phase = 3; o.horde(); o.attack("rain", o.people()[0], o.people())
		main.hp = 100; var f0 := Engine.get_frames_drawn(); await wait(1.5); var fps := (Engine.get_frames_drawn() - f0) / 1.5; print("%s %d frames a second" % [q[0], fps]); ok("smooth in the " + q[0], fps > 90)
func part_hell7() -> void: # an older world gets its Hell too. Give a COPY with --save=
	for a in OS.get_cmdline_user_args(): if a.begins_with("--save="): DirAccess.copy_absolute(a.trim_prefix("--save="), ProjectSettings.globalize_path(main.file))
	main.start(-1); await wait(0.8); var h: Vector2 = main.land.bio.pit; print("hell ", main.land.bio.hell, " at ", h, " far ", h.distance_to(Vector2(main.player.position.x, main.player.position.z)))
	ok("Hell is somewhere", main.land.bio.hell != Biomes.NOWHERE); var where: Vector2i = main.land.bio.hell; main.mode = "play"; main.save(); main.start(-1); await wait(0.5); ok("and stays there", main.land.bio.hell == where)
	ok("nothing you built stands in it", main.build.things.all(func(t): return Vector2(t.p.x, t.p.z).distance_to(h) > 400)); await to_hell(Vector2(0, 90), Vector2(0, 0)); ok("and he is home", main.ossify.on); await shot("h_old")
func part_hell8() -> void: await part_hell7()
func part_hell9() -> void: await part_hell7()
func part_hell10() -> void: await part_hell7()
func part_hell11() -> void: # what is it that stops for a moment on the road?
	DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_DISABLED); Engine.max_fps = 0; await to_hell(Vector2(0, 200), Vector2(0, 0))
	for w in ["all", "nothing drawn of the castle", "no living", "no herd", "no plants drawn", "no ossify", "no hud", "all again"]:
		main.player.position = hellspot(0, 520); await wait(1.2); var o: Node = {"no living": main.living, "no herd": main.herd, "no ossify": main.ossify, "no hud": main.hud}.get(w)
		if o: o.process_mode = Node.PROCESS_MODE_DISABLED; if o is CanvasItem: o.visible = false
		main.sites.visible = w != "nothing drawn of the castle"; main.nature.visible = w != "no plants drawn"; main.roam.worst = 0; var last := Time.get_ticks_usec(); var out := []
		for i in 360:
			main.player.position = hellspot(0, 180 - i * 0.28) + Vector3(0, 0.3, 0); await get_tree().process_frame; var n := Time.get_ticks_usec(); if i > 3 and n - last > 22000: out.append("%.0f ms at %d" % [(n - last) / 1000.0, 180 - i * 0.28])
			last = n
		if o: o.process_mode = Node.PROCESS_MODE_INHERIT; if o is CanvasItem: o.visible = true
		print(w, ": ", out, " roam ", main.roam.worst / 1000.0)

# ---------- the Mullet Eagle ----------
func part_eagle1() -> void: # what it looks like, what it eats, and what it does for you
	var o := await calm_field(); var p: Player = main.player; m.known.erase("party")
	await at(o.x, o.z + 2.4, o.x, o.z, o.y + 0.7); var e := dummy("eagle", o) as Wild; e.set_process(false)
	for q in [["front", PI], ["side", PI + 1.4], ["back", 0.4]]: e.rotation.y = q[1]; await wait(0.25); await shot("300_" + q[0])
	for i in 3: var x := dummy("eagle", o + Vector3(i * 1.0 - 1.0, 0, 0.2)); x.set_process(false); x.rotation.y = PI + 0.4 - i * 0.4; main.herd.all.erase(x); x.name = "x%d" % i; x.set_meta("mine", 1)
	e.visible = false; await wait(0.2); await shot("300_three"); for x in main.herd.get_children(): if x.has_meta("mine"): x.queue_free()
	e.visible = true; e.set_process(true); await at(o.x, o.z + 3, o.x, o.z, o.y + 0.7)
	main.give("pie", 3); main.give("blueapple", 1); main.hand = "blueapple"; e.use(); ok("close, but not that", e.trust == 0 and not e.tame); e.chew = 0
	for i in 3: e.chew = 0; main.hand = "pie"; e.use()
	ok("its favorite wins it over", e.tame); await wait(2.4); main.done_naming(); main.hand = ""
	await at(o.x + 14, o.z + 9, o.x + 14, o.z - 3); await wait(3.0); ok("it comes along", e.position.distance_to(p.position) < 7); print(e.phase, " ", e.position - p.position)
	face(e.mid()); await wait(0.1); await shot("301_along")
	var g := dummy("lion", Vector3(p.position.x, 0, p.position.z - 9)) as Wild; g.mood = "angry"; g.mood_t = 20; var h0: float = g.hp; main.hp = 100; var seen := await until(func(): main.hp = 100; g.mood_t = 20; g.mood = "angry"; face(g.mid()); return e.phase == "dive", 9.0); await shot("302_dives"); ok("it dives for you", seen)
	ok("and hits", await until(func(): main.hp = 100; g.mood = "angry"; g.mood_t = 20; return g.hp < h0, 12.0)); g.hurt(999); main.hp = 100
	ok("then comes back to you", await until(func(): return e.position.distance_to(p.position) < 5 and e.phase != "climb", 10.0))
	main.save(); main.start(-1); await wait(1.0); m = main.magic; b = main.build; ok("still yours after loading", main.herd.all.any(func(q): return q.kind == "eagle" and q.tame))
func part_eagle2() -> void: # a wild one that has had enough of you, its spell, and what it leaves
	var o := await calm_field(); var p: Player = main.player; m.known.erase("party")
	await at(o.x, o.z + 5.0, o.x, o.z, o.y + 0.7); var e := dummy("eagle", o) as Wild
	ok("it warns you first", await until(func(): face(e.mid()); return e.seen_t > 0.5, 4.0) and e.mood == "calm"); await shot("303_stares")
	ok("then it has had enough", await until(func(): face(e.mid()); p.position = Vector3(e.position.x, p.position.y, e.position.z + 3.0); return e.mood == "angry", 12.0)); main.hp = 100
	ok("it hangs in the air", await until(func(): face(e.mid()); return e.phase == "aim", 8.0)); await wait(0.25); face(e.mid()); await shot("304_aims")
	ok("talons", await until(func(): return main.hp < 100, 10.0)); print("hp ", main.hp); main.hp = 100
	var skid := await until(func(): # step aside at the last moment
		face(e.mid()); e.mood = "angry"; e.mood_t = 9; main.hp = 100
		if e.phase == "dive": p.position += p.basis.x * 0.16
		return e.phase == "skid", 25.0)
	ok("step aside and it lands on its face", skid); await wait(0.5); face(e.mid()); await shot("305_skid"); await wait(1.4); face(e.mid()); await shot("306_hair")
	e.mood = "calm"; e.mood_t = 0; e.seen_t = 0; e.drop_to(on(o)); m.known.erase("party")
	for i in 14: await at(e.position.x, e.position.z + 9.5, e.position.x, e.position.z, e.mid().y); await wait(0.9); main.hp = 100; if m.known.has("party"): break
	ok("watching it teaches Party in the Back", m.known.has("party")); main.hud.fans.clear(); main.hp = 100
	main.herd.all.erase(e); e.queue_free(); await at(o.x, o.z, o.x, o.z - 5); m.known["party"] = 12; ok("cast", zap_("party"))
	var g := dummy("goblin", on(p.position + p.basis.z * 2.0)) as Wild; g.mood = "angry"; g.mood_t = 9; var h0 := g.hp; ok("what is behind you is thrown", await until(func(): return g.hp < h0, 3.0)); await wait(0.15); p.yaw += PI; p.rotation.y = p.yaw; await wait(0.05); await shot("307_party")
	var w := dummy("eagle", o + Vector3(0, 0, -4)) as Wild; w.hurt(999); await wait(1.0); ok("it leaves something", main.drops.size() > 0 or main.count("proudfeather") > 0)
	m.known = {"party": 5, "beside": 3, "backfire": 3, "home": 3}; main.open("spells"); main.hud.pages.school = 7; main.hud.pages.spell = "party"; await wait(2.0); await shot("308_party"); main.hud.pages.school = 1; main.hud.pages.spell = "beside"; await wait(1.7); await shot("308_beside"); main.play()
	main.wheel_on = true; main.wheel_at = Vector2.from_angle(-PI / 2 + 7 * TAU / 8) * 100; await wait(0.5); await shot("309_wheel"); main.wheel_on = false
	b.add_thing("eaglestatue", on(o + Vector3(0, 0, -2.4)), PI * 0.0); await at(o.x, o.z, o.x, o.z - 2.4, o.y + 0.9); await shot("310_statue")

# ---------- JC's three from the notebook ----------
func portrait(k: String, at_: Vector3, v: int, views: Array) -> Wild: # [name, camera from there, looking at there]
	var e := bring(k, at_, v) as Wild; e.position = at_; e.rotation.y = PI; e.set_process(false)
	var cam := Camera3D.new(); main.world.add_child(cam); cam.fov = 45; cam.current = true; main.hud.visible = false; main.player.visible = false
	for q in views: cam.global_position = at_ + q[1]; cam.look_at(at_ + q[2]); await wait(0.2); await shot("%s_%s" % [k, q[0]])
	cam.queue_free(); main.hud.visible = true; main.player.visible = true; main.player.cam.current = true; return e
func part_pals() -> void: # the models, holding still
	var o := await calm_field(); await at(o.x, o.z + 30, o.x, o.z)
	var l := await portrait("lili", o + Vector3(0, 2.6, 0), 0, [["front", Vector3(0.6, 0.35, 4.3), Vector3(0, -0.95, 0)], ["side", Vector3(3.4, 1.3, 2.2), Vector3(0, -0.8, 0)], ["top", Vector3(0.3, 2.6, 1.6), Vector3(0, -0.1, 0)]])
	for i in 2: l.limbs[i].rotation.z = (-0.75 if i else 0.75) * -1.0; l.limbs[2 + i].rotation = Vector3(1.7, 0, (0.35 if i else -0.35)); l.limbs[4 + i].rotation.x = 0.5
	l.queue_free(); main.herd.all.erase(l)
	var s := await portrait("sporetail", o, 0, [["front", Vector3(0.7, 0.75, 2.4), Vector3(0, 0.55, 0.3)], ["side", Vector3(-3.0, 1.0, 0.7), Vector3(0, 0.55, -0.1)], ["back", Vector3(1.6, 1.4, -2.7), Vector3(0, 0.6, -0.2)]]); s.queue_free(); main.herd.all.erase(s)
	var t_ := await portrait("teenster", o, 0, [["side", Vector3(4.2, 1.5, 0.5), Vector3(0, 1.0, 0.0)], ["front", Vector3(1.4, 1.8, 3.2), Vector3(0, 1.15, 0.2)], ["face", Vector3(0.75, 1.95, 2.0), Vector3(0, 1.74, 0.75)], ["back", Vector3(-1.6, 2.2, -2.6), Vector3(0, 1.15, -0.2)]]); t_.queue_free()
func leave(k: String, i: String) -> void: # hurt it to death: it leaves something
	var w := dummy(k, main.player.position - main.player.global_basis.z * 3.0) as Wild; w.hurt(999); await wait(1.0); ok(k + " leaves something", main.drops.size() > 0 or main.count(i) > 0)
func part_lili() -> void: # one lily pad is not a lily pad
	main.clock = 0.42; main.demon.next = 999; var p: Player = main.player; m.known.erase("lilypad")
	var o := await near_biome(Biomes.POND); clear_beasts(); var best := Vector3.INF
	for i in 1600: # the deepest water round here
		var a := i * 2.4; var r := sqrt(i) * 1.6; var q := Vector3(o.x + cos(a) * r, 0, o.z + sin(a) * r); var y: float = main.land.y(q.x, q.z)
		if best == Vector3.INF or y < best.y: best = Vector3(q.x, y, q.z)
		if y < -3.4: break
	print("water ", best.y); var shore := best
	for i in 60: shore = best + Vector3(cos(0.7), 0, sin(0.7)) * i * 0.7; if main.land.y(shore.x, shore.z) > 0.15: break
	print("shore ", shore.distance_to(best)); await at(shore.x, shore.z, best.x, best.z, 0.0)
	var e := bring("lili", Vector3(best.x, 0, best.z)) as Wild; e.home = e.position; ok("it fits there", main.herd.fits("lili", e.position)); await wait(1.2); face(e.position); await shot("400_pad")
	var away := best.lerp(shore, minf(5.0 / shore.distance_to(best), 0.6)); p.position = Vector3(away.x, -0.9, away.z); print("under me ", main.land.y(away.x, away.z)); face(e.position + Vector3(0, -0.6, 0)); var d0 := e.position.distance_to(p.position); await wait(1.5); await shot("401_near"); print("watched ", d0, " to ", e.position.distance_to(p.position))
	ok("it takes hold", await until(func(): p.position.y = maxf(p.position.y, -1.6); return main.grab.get("by") == e, 14.0)); print(e.phase, " ", e.position - p.position, " wet ", p.wet, " rest ", e.rest, " dread ", e.dread, " mood ", e.mood); await wait(0.9); face(e.mid()); await shot("402_held"); main.player.visible = false
	var cam := Camera3D.new(); main.world.add_child(cam); cam.current = true; cam.global_position = e.position + e.basis * Vector3(2.6, -0.7, -2.2); cam.look_at(e.position + Vector3(0, -0.8, 0)); await wait(0.1); await shot("403_from_outside"); cam.queue_free(); p.cam.current = true; p.visible = true
	ok("and it hurts", main.hp < 100)
	for i in 30:
		if main.grab.is_empty(): break
		main.act(true, false); await wait(0.12)
	ok("you can break free", main.grab.is_empty()); main.hp = 100; await wait(1.6); ok("it lets you be for a while", main.grab.is_empty()); clear_beasts()
	m.known["lilypad"] = 10; await at(shore.x, shore.z, best.x, best.z, 0.0); var q := shore.lerp(best, minf(5.0 / shore.distance_to(best), 0.8)); face(Vector3(q.x, 0, q.z)); await wait(0.1); ok("Lilypad", zap_("lilypad")); await wait(0.3); await shot("404_spell")
	var pad: Array = main.arts.temps.filter(func(t): return t.kind == "lilypad"); ok("a pad opened", pad.size() == 1)
	if pad: p.position = pad[0].n.global_position + Vector3(0, 0.6, 0); await wait(0.8); ok("it holds you up", p.is_on_floor() and p.position.y > 0.05 and not p.wet)
	await calm_field(); m.known = {"lilypad": 9, "sporecloud": 9, "clean": 9}; await leave("lili", "lilivine"); main.open("spells"); main.hud.pages.school = 7
	for s in ["lilypad", "sporecloud", "clean"]: main.hud.pages.spell = s; await wait(1.6); await shot("405_" + s)
	main.play()
func part_sporetail() -> void:
	var o := await calm_field(); var p: Player = main.player; m.known.erase("sporecloud"); main.arts.auras.clear()
	await at(o.x, o.z + 9, o.x, o.z, o.y + 0.6); var e := dummy("sporetail", o) as Wild; main.hp = 100
	ok("it warns you with its tail", await until(func(): face(e.mid()); return e.phase == "load", 12.0)); await wait(0.55); face(e.mid()); await shot("410_tail")
	ok("poison", await until(func(): main.hp = maxf(main.hp, 40); face(e.mid()); return main.feel("poison"), 16.0)); await shot("411_cloud")
	main.hp = 2.0; e.set_process(false); await wait(2.6); ok("poison never kills", main.mode != "dead" and main.hp >= 1.0); e.set_process(true); main.hp = 100
	await until(func(): face(e.mid()); return e.phase == "hunt" and e.position.distance_to(p.position) < 9.0, 5.0); await shot("412_circles"); p.position = on(e.position + Vector3(0, 0, 4)); var d0 := 4.0
	ok("it backs away from you", await until(func(): main.hp = 100; face(e.mid()); return e.position.distance_to(p.position) > d0 + 1.0, 6.0))
	ok("watching it teaches Sporecloud", await until(func(): main.hp = 100; face(e.mid()); return m.known.has("sporecloud"), 30.0)); clear_beasts(); main.hud.fans.clear(); main.hp = 100
	main.arts.auras.clear(); await at(o.x, o.z, o.x, o.z - 5); m.known["sporecloud"] = 12; var g := dummy("goblin", o + Vector3(0, 0, -5)) as Wild; g.set_process(false); var h0 := g.hp; face(g.mid()); ok("cast", zap_("sporecloud")); await wait(1.3); await shot("413_spell"); ok("it hurts them", g.hp < h0); clear_beasts(); await wait(1.0)
	main.arts.spores(p.position + Vector3(0, 1, 0), 3); await wait(0.8); ok("your own spores leave you alone", not main.feel("poison"))
	await leave("sporetail", "sporesac")
func part_teenster() -> void:
	var o := await calm_field(); var p: Player = main.player; m.known.erase("clean")
	await at(o.x, o.z + 7, o.x, o.z, o.y + 1.2); var e := dummy("teenster", o) as Wild
	ok("it comes to look at you", await until(func(): face(e.mid()); return e.position.distance_to(p.position) < 3.0, 9.0)); await wait(0.6); face(e.mid() + Vector3(0, 0.6, 0)); await shot("420_hello"); ok("and does no harm", main.hp >= 100)
	main.hp = 50; main.arts.give("poison", 9.0); ok("it offers", e.prompt() != ""); e.use(); await wait(0.15); await shot("421_pump"); ok("washes off poison and heals", not main.feel("poison") and main.hp > 60); var h1: float = main.hp; e.use(); ok("not twice in a row", main.hp < h1 + 5)
	ok("it loses interest", await until(func(): return e.bored > 12.0, 14.0)); ok("then walks off", await until(func(): return e.position.distance_to(p.position) > 5.0, 12.0)); await shot("422_leaves")
	main.arts.auras.clear(); main.hp = 100; p.position = on(e.position + Vector3(0, 0, 6)); face(e.mid()); e.hurt(5); ok("do not hit it", e.mood == "angry")
	ok("sanitizer in the eyes", await until(func(): face(e.mid()); return main.herd.shots.size() > 0, 6.0)); await shot("423_squirts"); ok("it hurts", await until(func(): face(e.mid()); return main.hp < 100, 8.0)); await wait(0.6); face(e.mid()); await shot("424_angry")
	ok("watching it teaches Squeaky Clean", await until(func(): main.hp = 100; face(e.mid()); return m.known.has("clean"), 20.0)); clear_beasts(); main.hud.fans.clear(); main.arts.auras.clear()
	await at(o.x, o.z, o.x, o.z - 5); m.known["clean"] = 12; var g := dummy("goblin", o + Vector3(0, 0, -4)) as Wild; g.mood = "angry"; face(g.mid()); ok("cast", zap_("clean")); await wait(0.2); await shot("425_spell"); ok("it slips", g.still > 0)
	main.arts.poison(5.0); ok("clean means no poison", not main.feel("poison")); clear_beasts()
	main.arts.smash("sporejar", o + Vector3(0, 0, -5), {}); main.arts.smash("soapjar", o + Vector3(2, 0, -5), {}); await wait(0.3); await leave("teenster", "cleangel")
	b.add_thing("lilytable", on(o + Vector3(0, 0, -2.4)), 0.0); await at(o.x, o.z, o.x, o.z - 2.4, o.y + 0.4); await shot("426_table")
	for k in ["lili", "sporetail", "teenster"]: print(k, " lives in ", Herd.LIVES.keys().filter(func(q): return Herd.LIVES[q].any(func(r): return r[0] == k)).size(), " lands")

# ---------- the first day, and waving ----------
func part_early() -> void: # a brand new world, from the crash
	main.save_t = 1e9; await wait(1.0); var p: Player = main.player
	for i in 4: p.position = Vector3(0, main.land.y(0, 0) + 0.2, 0); p.yaw = i * PI / 2 + 0.4; p.pitch = -0.05; await wait(0.6); await shot("430_look%d" % i)
	var near_: Array = main.nature.near(Vector3.ZERO, 60.0).filter(func(d): return d.gone < 0); var by := {}
	for d in near_: by[d.k] = by.get(d.k, 0) + 1
	print("plants in 60 m: ", near_.size(), " ", by); print("beasts in 75 m: ", main.herd.all.filter(func(q): return q.position.length() < 75).map(func(q): return q.kind)); print("critters: ", main.critters.all.size())
	ok("critters are about", main.critters.all.size() >= 10); ok("Thigs in sight", main.herd.all.any(func(q): return q.kind == "thig" and q.position.length() < 40)); ok("a Teenster somewhere", main.herd.all.any(func(q): return q.kind == "teenster"))
	ok("nothing grows on the crash", main.nature.near(Vector3.ZERO, 12.0).filter(func(d): return d.i is Vector3i and d.i.z >= 100000).size() == 0)
	await at(14, 14, 40, 40); await wait(0.8); await shot("431_walk"); print("fps ", Engine.get_frames_per_second())
	main.made = true; main.ideas = []; main.bag = {}; main.fighting = 0; main.give("wood", 10); ok("it says you could make a Woodbench", main.ideas.size() == 1 and main.ideas[0][0] == "woodbench"); await wait(1.0); await shot("432_idea")
	main.idea_t = 8.0; await wait(0.2); b.add_thing("woodbench", on(Vector3(16, 0, 18)), 0.0); main.give("fiber", 4); await wait(0.6); print(main.ideas); await shot("433_idea2"); main.ideas = []; main.give("wood", 5); ok("never twice", not main.ideas.any(func(q): return q[0] == "woodbench"))
func part_wave() -> void:
	var o := await calm_field(); await at(o.x, o.z + 2.4, o.x, o.z, o.y + 1.1)
	var w := Wizard.new(); main.world.add_child(w); w.wear(main.look, ImageTexture.create_from_image(main.robe)); w.position = o; w.rotation.y = PI; await wait(0.3); await shot("440_rest")
	w.wave(); main.wave(); ok("your hand is up", main.player.hi > 0)
	for i in 6: await wait(0.26); await shot("441_%d" % i)
	await wait(1.4); ok("and down again", main.player.hi <= 0 and w.hi <= 0); await shot("442_after")
	var l := Limp.wizard(main, w, Vector3(0, 2, 0)); w.visible = false; await wait(1.2); await shot("443_falls"); ok("a limp arm still comes along", is_instance_valid(l)); l.queue_free(); w.queue_free()

func part_flat() -> void: # surfaces that share a plane, in everything that is built
	for k in Relics.KINDS.keys() + ["tyranny"]:
		var w := Relics.raise(k, 5, func(_x, _z): return -0.6); var a := w.g.arrays(); var n := 0
		for m in a: n += (a[m][Mesh.ARRAY_VERTEX] as PackedVector3Array).size() / 3
		var t0 := Time.get_ticks_usec(); var o := Geo.sort_flat(a); print("%-10s %6d triangles, %5d pairs overlap, %d ms" % [k, n, o, (Time.get_ticks_usec() - t0) / 1000])
	ok("sorted", true)


# Flicker: surfaces that fight over the same place. Each part looks from many random spots while the camera creeps along by less
# than a dot. Best run with every triangle in one flat colour (see CLAUDE.md), so that only real fights count.
func part_figa() -> void: await fights(["school"], 22, 1)
func part_figb() -> void: await fights(["church"], 22, 2)
func part_figc() -> void: await fights(["school"], 22, 3)
func part_figd() -> void: await fights(["church"], 22, 4)
func part_fige() -> void: await fights(["castle", "shack", "galleon"], 12, 5)
func part_figf() -> void: await fights(["trawler", "boathouse", "treehouse", "outhouse"], 9, 6)
func part_figg() -> void: await to_hell(Vector2(0, 100), Vector2(0, 60)); await wait(4.0); await fights_in("tyranny", main.sites.up[main.land.bio.hell].xf, Vector2(33, 50), 26, 7)
func part_figh() -> void: await furnish(); await fights_in("house", Transform3D(Basis(), Vector3(c.x, main.land.y(c.x, c.z), c.z)), Vector2(6, 6), 14, 8); await fights_in("crash", Transform3D(Basis(), Vector3(0, main.land.y(0, 0), 0)), Vector2(8, 8), 8, 9)
func fights(kinds: Array, views: int, sd: int) -> void:
	for kind in kinds:
		main.clock = 0.45; var q := find_site(kind); if q == Sites.NONE: print("no ", kind); continue
		var pl: Dictionary = main.sites.plans[q]
		main.player.position = pl.p + Vector3(0, 30, 0); main.land_at(Vector3(pl.p.x, 30, pl.p.z))
		for i in 90: await get_tree().process_frame; if main.roam.todo.is_empty(): break
		await wait(0.6); await fights_in(kind, main.sites.up[q].xf, pl.half, views, sd)
func fights_in(kind: String, xf: Transform3D, half: Vector2, views: int, sd: int) -> void:
	var cam := Camera3D.new(); main.world.add_child(cam); cam.fov = 72; cam.near = 0.06; cam.far = 700; var r := RandomNumberGenerator.new(); r.seed = sd; var W := 320; var H := 180
	main.player.visible = false; main.hud.visible = false; main.critters.visible = false; main.herd.visible = false; Engine.time_scale = 0.001; cam.current = true
	var space: PhysicsDirectSpaceState3D = main.world.get_world_3d().direct_space_state; var n := 0; var all := 0; var bad := 0; var tries := 0; var worst := 0
	while n < views and tries < 900:
		tries += 1
		var out_: bool = n % 4 == 3; var k := 1.6 if out_ else 0.85
		var from: Vector3 = xf * Vector3(r.randf_range(-1, 1) * half.x * k, 1.7 if tries % 3 else 5.0, r.randf_range(-1, 1) * half.y * k)
		var down: Dictionary = space.intersect_ray(PhysicsRayQueryParameters3D.create(from, from - Vector3(0, 12, 0), 5)); if down.is_empty(): continue
		from = down.position + Vector3(0, 1.62, 0); var yaw := r.randf() * TAU
		if out_: var to: Vector3 = xf.origin - from; yaw = atan2(-to.x, -to.z)
		var way := Vector3(-sin(yaw), 0, -cos(yaw)); var ahead: Dictionary = space.intersect_ray(PhysicsRayQueryParameters3D.create(from, from + way * 1.6, 5))
		if not ahead.is_empty(): continue
		cam.rotation = Vector3(r.randf_range(-0.4, 0.15), yaw, 0); var side := cam.global_basis.x; var ims := []
		for j in 7:
			cam.global_position = from + side * j * 0.0006 + way * j * 0.0004
			await get_tree().process_frame; await get_tree().process_frame; RenderingServer.force_draw(false); RenderingServer.force_draw(false)
			var im := get_viewport().get_texture().get_image(); im.resize(W, H, Image.INTERPOLATE_NEAREST); im.convert(Image.FORMAT_RGB8); ims.append(im.get_data())
		var fl := PackedByteArray(); fl.resize(W * H)
		for i in W * H:
			var t := 0
			for j in 6: if absi(ims[j][i * 3] - ims[j + 1][i * 3]) + absi(ims[j][i * 3 + 1] - ims[j + 1][i * 3 + 1]) + absi(ims[j][i * 3 + 2] - ims[j + 1][i * 3 + 2]) > 40: t += 1
			if t >= 2: fl[i] = 1
		var out: Image = Image.create_from_data(W, H, false, Image.FORMAT_RGB8, ims[0]); var hit := 0
		for y in range(2, H - 2):
			for x in range(2, W - 2):
				if fl[y * W + x] == 0: continue
				var t := 0
				for dy in range(-2, 3): for dx in range(-2, 3): t += fl[(y + dy) * W + x + dx]
				if t >= 15: hit += 1; out.set_pixel(x, y, Color(1, 0, 1))
		all += hit; n += 1; worst = maxi(worst, hit); if hit > 25: bad += 1
		out.save_png(dir + "/fight_%s_%d%02d_%d.png" % [kind, sd, n, hit])
	print("%-10s %6d pixels in patches, %2d of %d views bad, worst %d" % [kind, all, bad, n, worst]); Engine.time_scale = 1.0; ok("looked at " + kind, n > 0)

# ---------- making a place your own ----------
func pull_line(q: String, l: Array) -> void: # hold, look along, let go
	var p: Player = main.player; main.set_build(false) if main.building else null; main.hand = q; main.bag[q] = 40; main.sel = -1
	face(l[0]); await wait(0.12); main.act(true, false); await wait(0.05)
	for i in range(1, l.size()):
		for j in 6: face((l[i - 1] as Vector3).lerp(l[i], (j + 1) / 6.0)); await wait(0.05)
	await wait(0.1)
func things_of(q: String) -> Array: return b.things.filter(func(t): return t.kind == q)
func part_yard1() -> void: # fences, gates, paths
	var o := await calm_field(); var p: Player = main.player; clear_beasts(); main.clock = 0.45
	await at(o.x, o.z + 5, o.x, o.z); var l := [on(o + Vector3(-3, 0, 0)), on(o + Vector3(0, 0, -1)), on(o + Vector3(3, 0, 0))]
	await pull_line("fence", l); await shot("500_dragging"); main.act(false, false); await wait(0.2)
	ok("a fence stands", things_of("fence").size() == 1 and main.yard.k == ""); var f: Dictionary = things_of("fence")[0]
	ok("it is paid for (%d used)" % f.yard.n, main.count("fence") == 40 - f.yard.n and f.yard.n >= 3); ok("it follows the ground", f.posts.all(func(q): return absf(q.y - main.land.y(q.x, q.z)) < 0.02)); main.hand = ""; await shot("501_fence")
	p.position = on(o + Vector3(-1.5, 0, 1.6)); face(on(o + Vector3(-1.5, 0, -4))); main.robot_go = Vector2(0, -1); await wait(1.2); main.robot_go = Vector2.ZERO; ok("you cannot walk through it", p.position.z > o.z - 0.9)
	await at(o.x, o.z + 5, o.x, o.z); var g: Vector3 = (f.posts[1] + f.posts[2]) / 2; main.hand = "fencegate"; main.bag["fencegate"] = 3; face(g + Vector3(0, 0.6, 0)); await wait(0.2); main.act(true, false); await wait(0.3)
	ok("a gate opens the fence up", things_of("fencegate").size() == 1 and things_of("fence").size() == 2); ok("no fence got lost", things_of("fence").reduce(func(a, t): return a + t.yard.n, 0) == f.yard.n); main.hand = ""; await shot("502_gate")
	var gt: Dictionary = things_of("fencegate")[0]; var out: Vector3 = Basis(Vector3.UP, gt.rot) * Vector3(0, 0, 1); if out.z < 0: out = -out
	p.position = on(gt.p + out * 1.8); face(gt.p + Vector3(0, 0.8, 0)); await wait(0.3); main.seek(); ok("E opens it", main.target.get("what", "") == "yard" and main.target.say == "Open"); main.interact(); await wait(0.5); await shot("503_open")
	face(gt.p - out * 4 + Vector3(0, 1.6, 0)); main.robot_go = Vector2(0, -1); await wait(1.3); main.robot_go = Vector2.ZERO; ok("and you walk through", (p.position - gt.p).dot(out) < -0.6)
	# dig under it
	var fx: Dictionary = things_of("fence")[0]; var was: float = fx.posts[0].y; p.position = on(o + Vector3(0, 0, 6)); m.known["mold"] = 9; var gi := Land.corner(fx.posts[0].x, fx.posts[0].z)
	for i in range(-2, 3): for j in range(-2, 3): main.land.set_corner(gi.x + i, gi.y + j, was + 0.8)
	await wait(2.4); print("ground went from %.2f to %.2f, the post stands at %.2f" % [was, main.land.y(fx.posts[0].x, fx.posts[0].z), fx.posts[0].y]); ok("the fence follows new ground", absf(fx.posts[0].y - main.land.y(fx.posts[0].x, fx.posts[0].z)) < 0.05)
	await at(o.x, o.z + 5, o.x, o.z)
	await pull_line("stonefence", [on(o + Vector3(-4, 0, 2.4)), on(o + Vector3(4, 0, 2.4))]); main.act(false, false); await wait(0.2); ok("a stone fence stands", things_of("stonefence").size() == 1); main.hand = ""; await shot("504_stone")
	# a path
	var w := on(o + Vector3(14, 0, 4)); await at(w.x, w.z + 5, w.x, w.z); await pull_line("pathstone", [on(w + Vector3(0, 0, 3.4)), on(w + Vector3(0.6, 0, 1)), on(w + Vector3(-0.4, 0, -2))]); main.act(false, false); await wait(0.2)
	ok("a path lies there", things_of("pathstone").size() == 1); main.hand = ""; await shot("505_path"); var t: Dictionary = things_of("pathstone")[0]; p.position = on(t.p + Vector3(0, 0, -0.5)); await wait(0.4); ok("you are on it", main.yard.on_path)
	p.position = on(w + Vector3(5, 0, 0)); await wait(0.4); ok("and now you are not", not main.yard.on_path)
	main.save(); var n := [things_of("fence").size(), things_of("fencegate").size(), things_of("stonefence").size(), things_of("pathstone").size()]; main.start(-1); await wait(1.0); b = main.build
	ok("all of it is saved", n == [things_of("fence").size(), things_of("fencegate").size(), things_of("stonefence").size(), things_of("pathstone").size()] and things_of("fencegate")[0].yard.open)
	p = main.player; t = things_of("pathstone")[0]; main.set_build(true); main.tool = 7; await at(t.p.x, t.p.z + 2, t.p.x, t.p.z - 0.4, t.p.y); var had: int = main.count("pathstone"); main.act(true, false); await wait(0.2); ok("taking a path up gives it back", things_of("pathstone").is_empty() and main.count("pathstone") == had + t.yard.n)
	t = things_of("fence").filter(func(z): return z.yard.n > 0)[0]; var fm: Vector3 = (t.posts[0] + t.posts[1]) / 2; await at(fm.x, fm.z - 3, fm.x, fm.z, fm.y + 0.4); had = main.count("fence"); var hh: Dictionary = main.aim(18, 1 | 4); print("AIM ", hh.get("position"), " ", fm, " ", p.position, " ", hh.collider.get_meta("thing", {}).get("kind", "land") if hh else "nothing", " tool ", main.tool, main.building, main.hand); main.act(true, false); await wait(0.2); ok("a fence too", main.count("fence") > had)
func part_yard2() -> void: # lanterns, strings, smoke
	var p: Player = main.player; clear_beasts(); main.clock = 0.93; var o := on(Vector3(c.x + 17, 0, c.z + 4)); await at(o.x, o.z, o.x, o.z - 4)
	main.bag["hanglamp"] = 9; main.hand = "hanglamp"; await wait(0.1); main.act(true, false); await wait(0.3); ok("on the ground it gets a post", things_of("hanglamp").size() == 1 and things_of("hanglamp")[0].yard.on == "post"); main.hand = ""; await wait(0.3); await shot("510_post")
	await at(c.x + 0.4, c.z + 1.2, c.x, c.z - 2, main.land.y(c.x, c.z) + 1.9); main.hand = "hanglamp"; await wait(0.2); main.act(true, false); await wait(0.2); print(things_of("hanglamp").map(func(t): return t.yard.on)); ok("on a wall it gets an arm", things_of("hanglamp").any(func(t): return t.yard.on == "wall"))
	p.pitch = 1.1; p.cam.rotation.x = 1.1; await wait(0.2); main.act(true, false); await wait(0.2); ok("and it hangs from a roof", things_of("hanglamp").any(func(t): return t.yard.on == "roof")); main.hand = ""; await at(c.x + 1.8, c.z + 2.0, c.x - 0.8, c.z - 1.6, main.land.y(c.x, c.z) + 1.7); await wait(0.4); await shot("511_inside")
	# a string between two posts
	var q := on(o + Vector3(0, 0, -7)); for x in [-3.0, 3.0]: b.add_piece(b.piece("post", "wood", [q + Vector3(x - 0.15, -0.4, -0.15), q + Vector3(x + 0.15, -0.4, -0.15), q + Vector3(x + 0.15, -0.4, 0.15), q + Vector3(x - 0.15, -0.4, 0.15)], [q + Vector3(x - 0.15, 3.0, -0.15), q + Vector3(x + 0.15, 3.0, -0.15), q + Vector3(x + 0.15, 3.0, 0.15), q + Vector3(x - 0.15, 3.0, 0.15)]))
	await at(q.x, q.z + 5, q.x, q.z, q.y + 2); await pull_line("lightstring", [q + Vector3(-3, 2.7, 0.1), q + Vector3(3, 2.7, 0.1)]); print("STR ", main.yard.k, " ", main.yard.pts, " ", q); main.act(false, false); await wait(0.3); ok("a string of lights hangs", things_of("lightstring").size() == 1); main.hand = ""; await shot("512_string")
	var held_: int = main.count("lightstring"); b.drop_piece(b.pieces[-1]); await wait(5.0); ok("it comes down when its post is gone", things_of("lightstring").is_empty() and main.count("lightstring") > held_); print("LAMPS ", things_of("hanglamp").map(func(t): return t.yard.on)); ok("lamps on something solid stay", things_of("hanglamp").size() == 3)
	# shaping the land next to a house leaves its lamps alone
	var lw: Dictionary = things_of("hanglamp").filter(func(t): return t.yard.on == "roof")[0]; var ly: float = lw.node.position.y; m.known["mold"] = 9; main.net.quiet = main.net.quiet
	for t in b.things: if not t.get("up", false) and t.kind == "hanglamp" and t.yard.on != "post": bad += 1
	ok("lamps up high do not follow the land", lw.get("up", false) and absf(lw.node.position.y - ly) < 0.01)
	# the chimney
	main.clock = 0.4; var h: Dictionary = things_of("hearth")[0]; await at(c.x + 9, c.z + 11, c.x, c.z, main.land.y(c.x, c.z) + 4); await wait(6.5); await shot("513_smoke"); ok("the chimney smokes", main.yard.smoke.has(h.node) and main.yard.smoke[h.node].top != Vector3.INF and main.yard.smoke[h.node].l.any(func(s): return s.visible))
	main.yard.turn_hearth(h); await wait(0.3); ok("no fire, no smoke", not main.yard.smoke[h.node].l.any(func(s): return s.visible)); var fr: Vector3 = Basis(Vector3.UP, h.rot) * Vector3(0, 0, 1.9); await at(h.p.x + fr.x, h.p.z + fr.z, h.p.x, h.p.z, h.p.y + 0.8); main.seek(); print(main.target.get("say", "")); await shot("514_out"); ok("E lights it again", main.target.get("say", "") == "Light the fire"); main.interact(); ok("lit", Yard.lit(h))
	main.yard.turn_hearth(h); main.save(); main.start(-1); await wait(0.8); b = main.build; print("COLD ", Yard.lit(things_of("hearth")[0]), things_of("hanglamp").size()); ok("a cold hearth is saved", not Yard.lit(things_of("hearth")[0]) and things_of("hanglamp").size() == 3)
func part_yard3() -> void: # paper, floors, glass, ivy
	var p: Player = main.player; clear_beasts(); main.clock = 0.42; var y0: float = main.land.y(c.x, c.z)
	for q in Yard.PAPERS.keys() + Yard.GLASS.keys(): main.bag[q] = 9
	await at(c.x + 1.6, c.z + 1.6, c.x - 1.5, c.z - 1.8, y0 + 1.4); await shot("520_before")
	var n := 0
	for i in 16:
		p.yaw = i * TAU / 16; p.pitch = 0.0; p.cam.rotation.x = 0.0; await wait(0.06); main.hand = ["leafpaper", "starpaper", "stripepaper"][int(i / 6.0)]; main.act(true, false); await wait(0.03)
	for q in b.pieces: n += q.get("skin", {}).size()
	ok("%d wall sides have paper" % n, n > 4); var left: int = main.count("leafpaper") + main.count("starpaper") + main.count("stripepaper"); ok("each took one sheet", 27 - left == n)
	p.pitch = -1.0; p.cam.rotation.x = -1.0; main.hand = "herringfloor"; await wait(0.1); main.act(true, false); await wait(0.1); ok("the floor has a pattern", b.pieces.any(func(q): return q.kind == "floor" and q.has("skin"))); main.hand = ""
	await at(c.x + 1.6, c.z + 1.6, c.x - 1.5, c.z - 1.8, y0 + 1.2); await shot("521_paper"); await at(c.x - 1.4, c.z - 1.0, c.x + 2, c.z + 1.4, y0 + 1.2); await shot("522_paper2")
	b.go_back(); ok("undo takes it off and gives it back", main.count("herringfloor") == 9 and not b.pieces.any(func(q): return q.kind == "floor" and q.has("skin")))
	var wn: Array = b.pieces.filter(func(q): return q.kind == "window"); var ks: Array = Yard.GLASS.keys()
	for i in wn.size():
		var mid: Vector3 = (wn[i].a[0] + wn[i].b[2]) / 2; await at(c.x, c.z, mid.x, mid.z, mid.y); main.hand = ks[i % 3]; await wait(0.1); main.act(true, false); await wait(0.1)
	ok("glass in %d windows" % wn.size(), b.pieces.filter(func(q): return q.has("glass")).size() == wn.size()); main.hand = ""
	var best := 0.0; var lit_ := 0
	for i in 12: # through the day
		main.clock = 0.26 + i * 0.04; main.light(0.1); await wait(0.6); var on_ := 0
		for z in main.yard.beams.values(): if z[0]: on_ += 1
		if on_ > lit_: lit_ = on_; best = main.clock
	print("most light at %.2f, through %d windows" % [best, lit_]); ok("colors land on the floor", lit_ > 0); main.clock = best; main.light(0.1); await wait(0.6)
	for z in main.yard.beams.values():
		if z[0]: var ab: AABB = z[0].get_aabb(); print(ab)
	for i in wn.size(): var mid: Vector3 = (wn[i].a[0] + wn[i].b[2]) / 2; var a := Vector3(c.x, 0, c.z) * 2 - mid; await at(lerpf(c.x, a.x, 0.75), lerpf(c.z, a.z, 0.75), mid.x, mid.z, mid.y - 0.7); await shot("523_glass%d" % i)
	main.clock = 0.93; await wait(0.7); ok("no sun, no colors", not main.yard.beams.values().any(func(z): return z[0] != null and z[0].material_override.get_shader_parameter("power") > 0.02))
	# ivy
	main.clock = 0.45; var w: Array = b.pieces.filter(func(q): return q.kind == "wall" and main.yard.wall_out(q) != "" and q.a[0].distance_to(q.a[1]) > 1.2); print(w.size(), " walls it could climb"); var wl: Dictionary = w[0]; var side: String = main.yard.wall_out(wl); var mw: Vector3 = (wl.a[0] + wl.a[2]) / 2; var o2: Vector3 = ((wl[side][0] - wl["b" if side == "a" else "a"][0]) * Vector3(1, 0, 1)).normalized()
	await at(mw.x + o2.x * 3.4, mw.z + o2.z * 3.4, mw.x, mw.z, mw.y); main.bag["ivycutting"] = 2; main.hand = "ivycutting"; await wait(0.1); main.act(true, false); await wait(0.1); ok("a cutting takes", b.pieces.any(func(q): return q.get("ivy", 0) > 0.2) and main.count("ivycutting") == 1); main.hand = ""; await shot("524_ivy0")
	main.player.position += o2 * 2.0; for i in 3: main.yard.grow(1.0); await wait(0.1); await shot("525_ivy%d" % i)
	var iv: Array = b.pieces.filter(func(q): return q.get("ivy", 0) > 0.2); print(iv.size(), " with ivy ", iv.map(func(q): return snappedf(q.ivy, 0.01)))
	main.save(); main.start(-1); await wait(0.8); b = main.build; ok("paper, glass and ivy are saved", b.pieces.any(func(q): return q.has("glass")) and b.pieces.any(func(q): return q.has("skin")) and b.pieces.any(func(q): return q.get("ivy", 0) > 0.5))
	p = main.player; await at(mw.x + o2.x * 2.2, mw.z + o2.z * 2.2, mw.x, mw.z, mw.y); main.sel = -1; main.hand = ""; var many: int = b.pieces.filter(func(q): return q.get("ivy", 0) > 0.05).size(); main.act(true, false); await wait(0.2); ok("a whack clears it", b.pieces.filter(func(q): return q.get("ivy", 0) > 0.05).size() == many - 1 and b.pieces.any(func(q): return q.get("noivy", false)))
	main.open("craft"); main.play()
func part_yard4() -> void: # the stations know them
	var need := Yard.LINES.keys() + Yard.SETS + Yard.PAPERS.keys() + Yard.GLASS.keys() + ["ivycutting"]; var from := {}
	for s in Craft.MORE: for r in Craft.MORE[s]: from[r[0]] = s
	for q in Craft.PLANS: from[q[0]] = "woodbench"
	ok("all of them can be made", need.all(func(q): return from.has(q))); ok("everything that goes in exists", Craft.MORE.values().all(func(l): return l.all(func(r): return r[2].keys().all(func(q): return Kit.ITEMS.has(q))))); ok("all have a picture", need.all(func(q): return ResourceLoader.exists("res://textures/i_%s.png" % q)))
	var plans := {}
	for q in Craft.PLANS: plans[str(q[2])] = 1
	ok("no two plans look alike", plans.size() == Craft.PLANS.size())
	for q in need: main.bag[q] = 7
	main.open("panel"); await wait(0.4); await shot("530_bag"); main.play()
	for q in ["hobbytable", "stonecutter"]: main.craft.open_at(b.add_thing(q, main.player.position + Vector3(0, 0, -2), 0.0)); await wait(0.5); await shot("531_" + q); main.play()

func part_yard5() -> void: # do fences hold animals in, and does the ground under a big pen cost much?
	var o := await calm_field(); clear_beasts(); main.clock = 0.45; var ring := []
	for i in 9: ring.append(on(o + Vector3(cos(i * TAU / 8), 0, sin(i * TAU / 8)) * 5.0))
	main.yard.lay("fence", ring, 16); var l := []
	for i in 4: l.append(dummy("thig", on(o + Vector3(cos(i * 1.6), 0, sin(i * 1.6)) * 2.0)))
	await at(o.x, o.z + 11, o.x, o.z); var far := 0.0
	for i in 50:
		await wait(0.4)
		if i % 6 == 0: for q in l: q.think = 0; q.home = o + Vector3(randf_range(-16, 16), 0, randf_range(-16, 16))
		for q in l: far = maxf(far, Vector2(q.position.x - o.x, q.position.z - o.z).length())
	await shot("540_pen"); print("farthest %.1f of 5" % far); ok("animals stay in a pen", far < 5.0)
# ---------- old places ----------
const OLD := {"cottage": [[Vector3(6, 3.2, 11), Vector3(0, 1.4, 0)], [Vector3(1.2, 1.7, 2.0), Vector3(-1, 0.8, -2)]], "pub": [[Vector3(8, 4, 13), Vector3(0, 2, 0)], [Vector3(4.2, 1.8, 3.2), Vector3(-2.5, 0.9, -2)], [Vector3(-4.6, 1.8, 2.9), Vector3(4.6, 0.8, -1.4)], [Vector3(1.0, 4.8, -0.6), Vector3(-3, 3.4, -2)]],
	"mill": [[Vector3(11, 5, 17), Vector3(0, 6, 0)], [Vector3(1.4, 1.8, 2.0), Vector3(-1, 0.9, -0.6)], [Vector3(1.7, 6.2, 1.6), Vector3(-1, 5.6, -0.8)]], "graveyard": [[Vector3(5, 5, 15), Vector3(0, 0.5, 0)], [Vector3(-3, 1.8, 6.4), Vector3(2, 0.4, -3)]],
	"square": [[Vector3(5, 3.6, 9), Vector3(0, 1, 0)], [Vector3(-3.4, 1.9, 0.2), Vector3(-3.9, 1.3, -2.4)]], "lighthouse": [[Vector3(14, 6, 20), Vector3(0, 8.5, 0)], [Vector3(1.0, 1.8, 2.2), Vector3(-1.5, 0.8, -1)], [Vector3(2.4, 16.0, 1.6), Vector3(0, 15.3, 0)]]}
func find_old(kind: String) -> Vector2i:
	var s: Sites = main.sites; var bio: Biomes = main.land.bio
	for ring in 22:
		for i in range(-ring, ring + 1):
			for j in range(-ring, ring + 1):
				if maxi(absi(i), absi(j)) != ring: continue
				var q := Vector2i(i, j); var w := Oldtown.wants(bio, q)
				if w != kind and not (w == "town" and kind in ["square", "cottage"]): continue
				s.start_plan(q); if s.jobs.has(q): s.got_plan(q)
				for k in s.plans: if s.plans[k] and s.plans[k].kind == kind and posmod(k.x + Oldtown.STEP / 2, Oldtown.STEP) - Oldtown.STEP / 2 == i and k.y == j and k.x > Oldtown.STEP / 2: return k
	return Sites.NONE
func old_look(kinds: Array) -> void:
	for kind in kinds:
		main.clock = 0.45; main.hud.visible = false; var q := find_old(kind); ok("there is a %s" % kind, q != Sites.NONE)
		if q == Sites.NONE: continue
		var pl: Dictionary = main.sites.plans[q]; var t0 := Time.get_ticks_msec(); main.land_at(pl.p + Vector3(0, 30, 0)); var u: Dictionary = main.sites.up.get(q, {}); ok("it stands", not u.is_empty())
		if not u: continue
		print("%s: %d m away in %s, %d triangles, %d trunks, arrival %d ms" % [kind, pl.p.length(), Biomes.NAMES[pl.land], u.w.g.skin.size() / 3, u.w.trunks.size(), Time.get_ticks_msec() - t0])
		for i in 90: await get_tree().process_frame; if main.roam.todo.is_empty(): break
		var n := 0
		for v in OLD[kind]:
			var a: Vector3 = u.xf * v[0]; if n == 0: a.y = maxf(a.y, main.land.y(a.x, a.z) + 1.2)
			look_from(a, u.xf * v[1]); await wait(0.15); await shot("60_%s%d" % [kind, n]); n += 1
	main.hud.visible = true
func part_old1() -> void: await old_look(["cottage", "square"])
func part_old2() -> void: await old_look(["pub", "mill"])
func part_old3() -> void: await old_look(["graveyard", "lighthouse"])
func part_old4() -> void: # how many there are, and one town from above
	var bio: Biomes = main.land.bio; var n := {}; var l := []
	for i in range(-15, 16): for j in range(-15, 16): var w := Oldtown.wants(bio, Vector2i(i, j)); n[w] = n.get(w, 0) + 1; if w == "town": l.append(bio.middle(Vector2i(i, j)))
	print("in 7.4 km square: ", n); l.sort_custom(func(a, b_): return a.length() < b_.length()); print("nearest towns ", l.slice(0, 4).map(func(q): return int(q.length())))
	var c_ := find_old("square"); ok("a town", c_ != Sites.NONE); var p0: Vector3 = main.sites.plans[c_].p; main.land_at(p0 + Vector3(0, 30, 0)); var t: Array = main.sites.plans.values().filter(func(q): return q and q.get("town", Sites.NONE) == main.sites.plans[c_].town); print("town: ", t.map(func(q): return "%s %d" % [q.kind, q.p.distance_to(p0)]))
	ok("a town of six or more", t.size() >= 6); var hit := 0
	for a in t: for z in t: if a.cell != z.cell and a.p.distance_to(z.p) < 5.0: hit += 1
	ok("no house in another", hit == 0); main.hud.visible = false
	for q in t: main.sites.start_works(q.cell); if main.sites.works.has(q.cell): main.sites.finish_works(q.cell)
	for i in 160: await get_tree().process_frame; if main.roam.todo.is_empty(): break
	var y: float = main.sites.up[c_].xf.origin.y
	look_from(p0 + Vector3(26, y + 20, 34), p0 + Vector3(0, y, 0)); await wait(0.3); await shot("61_town"); look_from(p0 + Vector3(-30, y + 9, 16), p0 + Vector3(0, y + 1, 0)); await wait(0.2); await shot("61_town2"); main.clock = 0.92; await wait(0.3); await shot("61_town3")
	var f := 0; var t0 := Time.get_ticks_usec(); while Time.get_ticks_usec() - t0 < 2000000: await get_tree().process_frame; f += 1
	print("%d frames a second in town" % (f / 2))

func climb_up(q: Vector2i, i: int) -> void: # up one of its ladders, the way a player does
	var u: Dictionary = main.sites.up[q]; var l: Array = u.w.ladders[i]; var p: Player = main.player
	p.position = u.xf * (l[0] - l[2] * 0.3 + Vector3(0, 0.1, 0)); face(u.xf * (l[0] + l[2] * 3 + Vector3(0, 1.6, 0))); await wait(0.25); main.seek(); if main.target.get("what", "") != "ladder": print("no ladder: ", main.target.get("say", "nothing")); return
	main.interact(); main.robot_go = Vector2(0, -1); for k in 60: await wait(0.1); if not p.climb: break
	main.robot_go = Vector2.ZERO; await wait(0.4)
func part_old5() -> void: # climb the lighthouse, light it, see it from afar
	var q := find_old("lighthouse"); var pl: Dictionary = main.sites.plans[q]; main.clock = 0.45; main.land_at(pl.p + Vector3(0, 30, 0)); var u: Dictionary = main.sites.up[q]; var p: Player = main.player; clear_beasts()
	p.position = u.xf * Vector3(0, 0.2, 4.6); face(u.xf * Vector3(0, 1.4, 0)); await wait(0.4); main.seek(); ok("the door opens", main.target.get("what", "") == "gate"); main.interact(); await wait(0.6); main.robot_go = Vector2(0, -1); await wait(1.5); main.robot_go = Vector2.ZERO; print(u.xf.affine_inverse() * p.position); ok("you walk in", (u.xf.affine_inverse() * p.position).length() < 3.0)
	for i in 3: await climb_up(q, i); var v: Vector3 = u.xf.affine_inverse() * p.position; ok("floor %d (you stand at %.1f)" % [i + 1, v.y], absf(v.y - [5.0, 10.0, 14.0][i]) < 0.3)
	face(u.xf * Oldtown.LENS); await wait(0.2); main.seek(); print(main.target.get("say", "")); ok("the lamp can be reached", main.target.get("what", "") == "beacon"); main.bag.erase("torch"); main.bag.erase("crystal"); main.interact(); ok("not without a torch and a crystal", not main.sites.state[q].get("lit"))
	main.bag["torch"] = 1; main.bag["crystal"] = 1; main.interact(); await wait(0.3); ok("it burns", main.sites.state[q].get("lit") and main.count("torch") == 0); main.clock = 0.93; await wait(0.5); await shot("620_lens")
	var way := Vector3.ZERO; for i in 16: var w := Vector3(cos(i * TAU / 16), 0, sin(i * TAU / 16)); if main.land.y(pl.p.x + w.x * 60, pl.p.z + w.z * 60) < 6 : way = w
	var a: Vector3 = pl.p + way * 48; a.y = maxf(main.land.y(a.x, a.z), 0) + 4; main.hud.visible = false; look_from(a, u.xf * Vector3(0, 11, 0)); await wait(1.2); await shot("621_night"); await wait(1.0); await shot("621_night2")
	var far: Vector3 = pl.p + way * 330; main.land_at(Vector3(far.x, maxf(main.land.y(far.x, far.z), 0) + 6, far.z)); a = Vector3(far.x, maxf(main.land.y(far.x, far.z), 0) + 14, far.z); look_from(a, pl.p + Vector3(0, 14, 0)); await wait(1.4); await shot("622_afar"); await wait(1.2); await shot("622_afar2"); main.hud.visible = true
	main.save(); main.start(-1); await wait(0.8); ok("still lit after loading", main.sites.state[q].get("lit") is Vector3)
	# the pub and the mill
	for w in [["pub", 3.18], ["mill", 4.4]]: q = find_old(w[0]); main.land_at(main.sites.plans[q].p + Vector3(0, 30, 0)); await climb_up(q, 0); var v: Vector3 = main.sites.up[q].xf.affine_inverse() * main.player.position; ok("up in the %s (%.2f)" % [w[0], v.y], absf(v.y - w[1]) < 0.3); await shot("623_" + w[0])
	var n := 0; var got := 0
	for c_ in main.sites.up: for i in main.sites.up[c_].w.trunks.size(): n += 1; got += main.sites.loot(c_, i).get("mapscrap", 0)
	print("%d trunks here, %d map pieces" % [n, got])
func part_old6() -> void: # torn map, cross, chest
	var h: Hoard = main.hoard; var p: Player = main.player; clear_beasts(); main.clock = 0.45; await calm_field(); clear_beasts()
	main.give("mapscrap", 2); main.hand = "mapscrap"; main.sel = -1; main.act(true, false); ok("two pieces are not enough", h.open_one() == Sites.NONE and main.count("mapscrap") == 2); main.give("mapscrap", 1); main.hand = "mapscrap"; await wait(0.5); main.act(true, false); await wait(0.2)
	var k := h.open_one(); ok("three make a map", k != Sites.NONE and main.count("treasuremap") == 1 and main.count("mapscrap") == 0 and main.mode == "treasure"); if k == Sites.NONE: return
	var t0 := Time.get_ticks_msec(); while not h.pic and Time.get_ticks_msec() - t0 < 9000: await wait(0.1)
	print("map drawn in %d ms" % (Time.get_ticks_msec() - t0)); await wait(0.2); await shot("630_map"); main.play(); var s: Dictionary = main.sites.state[k]; print("treasure %d m away: " % s.p.distance_to(p.position), s.trunks)
	main.land_at(Vector3(s.p.x + 9, main.land.y(s.p.x + 9, s.p.z + 6) + 0.2, s.p.z + 6)); await wait(1.0); clear_beasts(); ok("the cross is on the ground", h.marks.has(k)); face(Vector3(s.p.x, main.land.y(s.p.x, s.p.z), s.p.z)); await wait(0.2); await shot("631_cross"); main.hand = "treasuremap"; main.act(true, false); await wait(0.3); await shot("632_near"); main.play(); main.hand = ""
	p.position = Vector3(s.p.x, main.land.y(s.p.x, s.p.z + 1.7) + 0.1, s.p.z + 1.7)
	for i in Hoard.DIGS:
		face(Vector3(s.p.x, main.land.y(s.p.x, s.p.z) + 0.2, s.p.z)); await wait(0.15); main.seek(); if main.target.get("what", "") != "dig": print("cannot dig: ", main.target.get("say", "nothing")); break
		main.interact(); await wait(0.45); if i == 2: await shot("633_hole")
	await wait(0.8); ok("the chest is up", s.dug == Hoard.DIGS and h.marks[k].has("lid")); ok("the map is used up", main.count("treasuremap") == 0); face(Vector3(s.p.x, main.land.y(s.p.x, s.p.z) + 0.3, s.p.z)); await wait(0.2); await shot("634_chest"); main.seek(); print(main.target.get("say", "")); main.interact(); await wait(0.3); await shot("635_open"); ok("it opens", main.mode == "store")
	main.save(); main.play(); main.start(-1); await wait(1.0); s = main.sites.state[k]; ok("saved", s.dug == Hoard.DIGS and s.trunks[0].has("gold")); s.trunks[0].clear(); main.land_at(main.player.position + Vector3(30, 5, 0)); await wait(1.0); ok("an empty chest goes away once you leave", s.get("gone", false) and not main.hoard.marks.has(k))
	main.give("mapscrap", 3); main.hand = "mapscrap"; main.act(true, false); await wait(0.2); ok("another map leads somewhere else", main.hoard.open_one() != Sites.NONE and main.hoard.open_one() != k)

func walk_in(kinds: Array) -> void: # through the front door of a few of each, on whatever land they got
	for kind in kinds:
		var seen := 0; find_old(kind)
		for q in main.sites.plans.keys():
			var pl: Dictionary = main.sites.plans[q]
			if not pl or pl.kind != kind or seen >= 3: continue
			seen += 1; main.clock = 0.45; main.land_at(pl.p + Vector3(0, 30, 0)); clear_beasts()
			if not main.sites.up.has(q): ok("%s stands" % kind, false); continue
			var u: Dictionary = main.sites.up[q]; var inv: Transform3D = u.xf.affine_inverse(); var g: Array = u.w.gates[0]; var at: Vector3 = g[0] + Vector3(cos(g[1]), 0, -sin(g[1])) * g[2] / 2; at.y = 0; var out := 3.2; var s := Vector3(at.x, 0, at.z + out)
			var wp: Vector3 = u.xf * s; wp.y = main.land.y(wp.x, wp.z) + 0.15; main.player.position = wp; await wait(0.3)
			for go in 12:
				face(u.xf * (at + Vector3(0, 1.3, -0.5))); main.seek()
				if main.target.get("what", "") == "gate" and main.target.get("say", "").begins_with("Open"): main.interact(); await wait(0.5)
				main.robot_go = Vector2(0, -1); await wait(0.2); main.robot_go = Vector2.ZERO
				if (inv * main.player.position).z < at.z - 0.6: break
			if (inv * main.player.position).z > at.z - 0.5: for i in main.player.get_slide_collision_count(): var k: KinematicCollision3D = main.player.get_slide_collision(i); print("  against ", k.get_collider(), " gate ", k.get_collider().has_meta("gate"), " at ", inv * k.get_position(), " facing ", inv.basis * k.get_normal())
			var v: Vector3 = inv * main.player.position; ok("into the %s on %s (door z %.1f, you %.1f, %.1f)" % [kind, Biomes.NAMES[pl.land], at.z, v.z, v.y], v.z < at.z - 0.5)
func part_old7() -> void: await walk_in(["cottage", "pub"])
func part_old8() -> void: await walk_in(["mill", "graveyard", "lighthouse"])

func part_old9() -> void: # a town somewhere green, for looking at
	var bio: Biomes = main.land.bio; var got := Sites.NONE; main.clock = 0.42; main.hud.visible = false
	for ring in 16:
		for i in range(-ring, ring + 1):
			for j in range(-ring, ring + 1):
				var q := Vector2i(i, j)
				if got != Sites.NONE or maxi(absi(i), absi(j)) != ring or bio.cell(q)[1] != Biomes.FIELDS or Oldtown.wants(bio, q) != "town": continue
				main.sites.start_plan(q); if main.sites.jobs.has(q): main.sites.got_plan(q)
				if main.sites.plans.get(q + Vector2i(Oldtown.STEP, 0), {}): got = q + Vector2i(Oldtown.STEP, 0)
	ok("a green town", got != Sites.NONE); if got == Sites.NONE: return
	var p0: Vector3 = main.sites.plans[got].p; main.land_at(p0 + Vector3(0, 30, 0)); var t: Array = main.sites.plans.values().filter(func(q): return q and q.get("town", Sites.NONE) == main.sites.plans[got].town); print(t.map(func(q): return q.kind))
	for q in t: main.sites.start_works(q.cell); if main.sites.works.has(q.cell): main.sites.finish_works(q.cell)
	for i in 160: await get_tree().process_frame; if main.roam.todo.is_empty(): break
	var y: float = main.sites.up[got].xf.origin.y; var n := 0
	for a in [Vector3(22, 13, 26), Vector3(-26, 10, 20), Vector3(9, 3, 9)]: look_from(p0 + a + Vector3(0, y, 0), p0 + Vector3(0, y + 1, 0)); await wait(0.3); await shot("70_town%d" % n); n += 1
	for q in t: if q.kind in ["cottage", "pub", "mill"]: var u: Dictionary = main.sites.up[q.cell]; var a: Vector3 = u.xf * Vector3(5, 0, 11 if q.kind != "mill" else 16); a.y = main.land.y(a.x, a.z) + 2.2; look_from(a, u.xf * Vector3(0, 1.8 if q.kind != "mill" else 5.5, 0)); await wait(0.2); await shot("71_%s%d" % [q.kind, n]); n += 1
	main.clock = 0.9; look_from(p0 + Vector3(9, y + 3, 9), p0 + Vector3(0, y + 1, 0)); await wait(2.0); await shot("72_night")
	var sq: Dictionary = main.sites.up[got]; print("lit lamps: ", sq.w.lamps.size()); if sq.w.lamps: var l: Vector3 = sq.xf * sq.w.lamps[0][0]; var c: Vector3 = sq.xf.origin; main.player.position = l + (c - l).normalized() * 5.0; look_from(l + (l - c).normalized() * 6.0 + Vector3(2, 0.4, 0), l.lerp(c, 0.4)); await wait(1.0); await shot("72_night2")

# ---------- finding your way, the broom, stables, beasts among themselves, morning fog (2026-12-28) ----------
func part_way1() -> void: # field notes that write themselves
	var n: Notes = main.notes; n.pages = {}; main.found = [0, 3, 5, 7]; main.seen = {4: 0, 5: 1, 15: 2}; main.days = 2; main.hobby.caught = {"fish": 3}
	for k in ["ember", "lift", "wing"]: main.magic.known[k] = true
	main.craft.kind = "hobbytable"; for k in ["fiber", "berry"]: main.give(k, 20, false)
	var i: int = main.craft.list("hobbytable").find_custom(func(r): return r[0] == "inkmap"); ok("the hobby table makes a map", main.craft.make(i) and main.count("inkmap") == 1)
	n.look_round(); ok("brews are written down", n.lines("brew").size() == 4); ok("spells", n.lines("spell").size() >= 3); ok("lands", n.lines("land").size() == 4); ok("things made", n.lines("made").size() == 1); ok("a catch", n.lines("water").size() == 1)
	clear_beasts(); main.player.yaw = 0; var at: Vector3 = main.player.position + Vector3(0, 0, -5); at.y = main.land.y(at.x, at.z); main.herd.add("crab", 0, at); main.player.pitch = -0.3; await wait(1.5); ok("a beast you looked at", n.lines("beast").size() >= 1)
	main.open("notes"); await wait(0.4); await shot("701_contents")
	for c in ["brew", "spell", "beast", "land"]: n.go(c); await wait(0.2); await shot("702_" + c)
	click(n.area(1).position + Vector2(40, 200)); n.tool = "text"; click(n.area(1).position + Vector2(60, 330)); await wait(0.1); ok("you can write on any page", not n.caret.is_empty())
	for ch in "A blue one": main.key(typed_(ch))
	n.drop_caret(); main.hud.press(Vector2(n.book().position.x - 60, n.book().position.y + 42)); ok("the search box listens", main.hud.typing)
	for ch in "blue": main.key(typed_(ch))
	await wait(0.2); ok("it finds your own words too", n.hits().any(func(e): return e[5] == "own")); await shot("703_search")
	n.find_line(n.hits()[-1]); ok("and goes there", n.chapter == "land" and not n.searching())
	n.go("mine"); n.page(1).ink.append([1, PackedVector2Array([Vector2(3, 3), Vector2(90, 40)])]); n.go("water"); n.flip(1); ok("pages turn into the next chapter", n.chapter == "mine"); await wait(0.2); await shot("704_mine")
	main.play(); main.save(); var f: String = main.file; main.start(-1); await wait(0.6); ok("it is all kept", main.notes.page(1).ink.size() == 1 and main.notes.lines("brew").size() == 4 and main.file == f)
	main.notes.pages = {}; main.notes.start(true); ok("an older notebook fills itself in, without days", main.notes.lines("brew").size() == 4 and main.notes.lines("brew")[0][3] == -1)
func typed_(c: String) -> InputEventKey: var e := InputEventKey.new(); e.pressed = true; e.unicode = c.unicode_at(0); e.keycode = c.to_upper().unicode_at(0) as Key; return e
func part_way2() -> void: # the ink map
	var q: InkMap = main.inkmap; await tap(KEY_M); ok("no map yet", main.mode == "play"); main.give("inkmap", 1, false)
	var t0 := Time.get_ticks_msec()
	for p in [Vector2(0, 0), Vector2(90, 40), Vector2(170, 90), Vector2(250, 150), Vector2(320, 230), Vector2(390, 300), Vector2(-90, -60), Vector2(-180, -90), Vector2(-270, -60), Vector2(-360, 0), Vector2(-420, 90), Vector2(60, -120), Vector2(120, -220), Vector2(200, -320), Vector2(330, -360)]: q.see(p, 110.0)
	main.notes.learn("place:(9, 9)", ["Old Mill", Vector3(180, 0, 60)]); main.home = Vector3(20, 0, 12)
	await tap(KEY_M); ok("M opens it", main.mode == "map")
	while not q.todo.is_empty() or q.job >= 0: await get_tree().process_frame
	print("tiles ", q.seen.size(), " in ", Time.get_ticks_msec() - t0, " ms"); await wait(0.2); await shot("710_map")
	var W: float = main.hud.size.x; var H: float = main.hud.size.y; var c := q.whole(W, H).get_center()
	press_at(c + Vector2(120, 60)); ok("a click puts a mark there", q.marks.size() == 1 and q.naming)
	for ch in "Good fish": main.key(typed_(ch))
	main.key(keyed(KEY_ENTER)); ok("with a name", q.marks[0].n == "Good fish" and not q.naming); await wait(0.1); main.hud.press_id("h_lead"); ok("it leads you there", q.lead == 0)
	press_at(c + Vector2(-160, -90)); main.key(keyed(KEY_ENTER)); main.hud.press_id("h_mark_4"); ok("a mark can change", q.marks[1].k == 4); await wait(0.2); await shot("711_marks")
	main.hud.press(c); q.motion(Vector2(50, 0)); q.release(c + Vector2(50, 0)); ok("dragging moves the map, and marks nothing", q.marks.size() == 2)
	q.wheel(true); q.wheel(true); await wait(0.2); await shot("712_near"); for i in 14: q.wheel(false)
	await wait(0.2); await shot("713_far"); q.z = 1.4; q.mid = Vector2.ZERO
	q.right((q.marks[1].p - q.mid) * q.z + c); ok("right click rubs it out", q.marks.size() == 1 and q.lead == 0)
	main.hud.press_id("h_pin"); await wait(0.2); ok("pinning asks where", q.placing and q.pin.on); var r := q.pinned(W, H); main.hud.press(r.get_center()); q.motion(Vector2(-700, 300)); q.release(r.get_center()); var r2 := q.pinned(W, H); ok("it goes where you drag it", r2.position.x < r.position.x - 500 and r2.position.y > r.position.y + 200)
	main.hud.press(q.corner(W, H)); q.motion(Vector2(90, 60)); q.release(Vector2.ZERO); ok("any size", q.pinned(W, H).size.x > r2.size.x + 60); await shot("714_placing"); main.hud.press_id("h_here"); await wait(0.3); await shot("715_pinned"); ok("back in the game", main.mode == "play")
	main.save(); main.start(-1); await wait(0.6); q = main.inkmap; ok("map, marks and pin are kept", q.marks.size() == 1 and q.marks[0].n == "Good fish" and q.pin.on and q.seen.size() > 60 and q.lead == 0)
	main.give("inkmap", -1, false); await wait(0.3); ok("no map, no pin", not q.have())
func press_at(p: Vector2) -> void: main.hud.press(p); main.hud.release(p)

func part_way3() -> void: # the broom
	var b: Broom = main.broom; calm_field(); clear_beasts(); main.give("broom", 1, false); main.hand = "broom"; await wait(0.5); await shot("720_held")
	main.act(true, true); await wait(0.6); ok("right click opens its page", main.mode == "broom"); await shot("721_page")
	for id in ["h_stick_2", "h_brush_1", "h_charm_2", "h_bow_2", "h_wood_5", "h_straw_7", "h_cloth_4"]: main.hud.press_id(id)
	await wait(0.5); await shot("722_mine"); ok("it changed", Broom.of(main.look).charm == 2 and Broom.of(main.look).straw == 7); main.play()
	main.act(true, false); await wait(0.6); ok("you are on it", b.riding); var y0: float = main.player.position.y; main.up_key = true; await wait(2.5); main.up_key = false; ok("Space goes up", main.player.position.y > y0 + 8); print("up ", main.player.position.y - y0)
	main.robot_go = Vector2(0, -1); main.player.pitch = 0.0; var p0: Vector3 = main.player.position; await wait(2.0); await shot("723_flying"); print("speed ", p0.distance_to(main.player.position) / 2.0); ok("it flies where you look", p0.distance_to(main.player.position) > 12)
	main.player.pitch = -0.5; await wait(0.8); await shot("724_down"); main.robot_go = Vector2.ZERO; main.player.pitch = 0; await wait(1.5); var h0: float = main.player.position.y; await wait(1.0); ok("it stays up when you let go", absf(main.player.position.y - h0) < 0.8)
	var hp0: float = main.hp; main.seek(); ok("E lands", main.target.what == "offbroom"); main.interact(); for i in 80: if b.riding: await wait(0.1)
	await wait(0.6); ok("down, and in one piece", not b.riding and main.hp >= hp0 - 0.1); ok("on the ground", main.player.position.y - main.land.y(main.player.position.x, main.player.position.z) < 1.6 or main.player.is_on_floor())
	main.act(true, false); await wait(0.4); main.set_meta("sink", true); await wait(2.0); ok("it never digs into the ground", main.player.position.y > main.land.y(main.player.position.x, main.player.position.z) + 0.15); main.set_meta("sink", false)
	var f := Friend.make(main, 7, main.look, PackedByteArray()); f.goal = main.player.position + Vector3(0, 1.5, -4); f.position = f.goal; f.fl = 4096; f.alive = true; f.yaw = 1.2; look_from(f.goal + Vector3(0.5, 1.0, 3.2), f.goal + Vector3(0, 0.7, 0)); await wait(0.6); await shot("725_friend"); f.queue_free(); main.player.cam.current = true
	main.damage(200.0); await wait(0.3); ok("no flying when you are down", not b.riding or main.mode != "dead")

func put_beast(k: String, at: Vector3, v := 0) -> Beast: at.y = main.land.y(at.x, at.z) + (1.4 if k == "fairy" else 0.0); var b: Beast = main.herd.add(k, v, at); b.position = at; b.home = at; b.goal = at; return b
func part_way4() -> void: # a stable
	calm_field(); clear_beasts(); var st: Stable = main.stable; var p: Player = main.player; var c := p.position
	for r in 40: # somewhere flat and open
		var q := c + Vector3(cos(r * 2.4), 0, sin(r * 2.4)) * r * 2.5; main.land_at(q); p.yaw = 0; p.pitch = -0.35; main.give("stable", 1, false) if main.count("stable") < 1 else null; main.hand = "stable"; await wait(0.15); var h: Dictionary = main.aim(9.0, 1)
		if h and st.place(h).no == "": break
	await wait(0.3); await shot("730_ghost"); main.act(true, false); await wait(0.3); var l: Array = main.build.things.filter(func(t): return t.kind == "stable"); ok("it stands", l.size() == 1); if l.is_empty(): return
	main.hand = ""; var t: Dictionary = l[0]; var o: Vector3 = t.node.global_position; var b: Basis = t.node.global_basis
	await wait(0.8); ok("an empty stall is open", absf(t.gates[1].rotation.y) > 1.5 and t.bars[1].disabled)
	var elk: Wild = put_beast("elk", o + b * Vector3(3, 0, 5)); elk.kept = true; var gn: Wild = put_beast("gnome", o + b * Vector3(-3, 0, 6)); gn.tame = true; gn.kept = true; gn.called = "Biscuit"; var hw := put_beast("goohawk", o + b * Vector3(-1, 0, 6), 1); hw.tame = true
	p.position = o + b * Vector3(0.4, 0.3, 4.2); face(o + b * Vector3(0, 1.0, -1.6)); await wait(0.4); main.seek(); print("says: ", main.target.get("say", "")); ok("E leads one in", str(main.target.get("say", "")).begins_with("Lead"))
	for i in 3:
		main.seek()
		if main.target.get("what", "") == "yard" and main.target.has("i"): main.interact()
		else: st.lead(st.waiting(t), t, i)
		await wait(0.2)
	ok("each has its own stall", range(3).all(func(i): return st.who(t, i) != null)); await wait(6.0); for z in [elk, gn, hw]: print(z.kind, " ", z.position - o, " steps ", z.steps.size())
	ok("all in their places", [elk, gn, hw].all(func(z): return z.steps.is_empty() and Vector2(z.position.x - z.stall.x, z.position.z - z.stall.z).length() < 2.0)); ok("the gates are shut", range(3).all(func(i): return absf(t.gates[i].rotation.y) < 0.1 and not t.bars[i].disabled))
	look_from(o + b * Vector3(4.5, 3.0, 8.5), o + b * Vector3(0, 1.4, 0)); await wait(0.3); await shot("731_stable"); look_from(o + b * Vector3(0.6, 1.9, 5.0), o + b * Vector3(0, 1.2, 0)); await wait(0.2); await shot("732_front"); look_from(o + b * Vector3(-6.5, 3.5, -6.5), o + b * Vector3(0, 1.4, 0)); await wait(0.2); await shot("733_back"); p.cam.current = true; for n in p.cam.get_children(): n.visible = true
	var hp0: float = elk.hp; elk.hurt(50); ok("nothing hurts it", elk.hp == hp0)
	main.save(); main.start(-1); await wait(1.5); l = main.build.things.filter(func(q): return q.kind == "stable"); t = l[0]; ok("all still there after loading", main.herd.all.filter(func(z): return z.stall != Vector3.INF).size() == 3 and range(3).all(func(i): return main.stable.who(t, i) != null)); st = main.stable
	var z: Beast = main.herd.all.filter(func(q): return q.kind == "elk" and q.stall != Vector3.INF)[0]; z.rested = 100.0; st.out(z); await wait(4.0); print("out ", z.position - o); ok("it walks out", z.stall == Vector3.INF and z.position.distance_to(o) > 2.8 and z.fresh > 0)
	main.build.take_down({"collider": t.node, "position": o}); await wait(4.5); ok("no stable, no stalls", main.herd.all.all(func(q): return q.stall == Vector3.INF)); ok("you have it back", main.count("stable") == 1)
func part_way5() -> void: await kin_test([["elk", "elk", "spar"], ["lion", "thig", "hunt"], ["thig", "thig", "tag"], ["gnome", "shroomie", "tag"], ["fairy", "elk", "ring"]], 0)
func part_way6() -> void:
	await kin_test([["teenster", "thig", "wash"], ["goblin", "porcubean", "spar"], ["lion", "porcubean", "sting"], ["troll", "yeti", "spar"]], 5)
	var k: Kin = main.kin; var spot: Vector3 = get_meta("spot"); clear_beasts(); k.often = 1.0; k.tired = {}; for j in 4: put_beast("thig", spot + Vector3(j * 2 - 3, 0, 0), j)
	for j in 60: if k.acts.is_empty(): await wait(0.1)
	ok("they start by themselves", not k.acts.is_empty()); var mine: Beast = put_beast("elk", spot); (mine as Wild).kept = true; ok("yours are left alone", not k.can(mine))
func kin_test(who: Array, i: int) -> void: # beasts among themselves
	calm_field(); clear_beasts(); var c: Vector3 = main.player.position; var k: Kin = main.kin; k.often = 0.0
	var spot := Vector3.INF
	for r in 60: var q := c + Vector3(cos(r * 2.4), 0, sin(r * 2.4)) * (18 + r * 1.2); if main.land.y(q.x, q.z) > 1.2 and main.land.slope(q.x, q.z) > 0.9 and main.nature.near(q, 7.0).filter(func(d): return d.gone < 0 and Nature.big(d.k)).is_empty(): spot = q; break
	if spot == Vector3.INF: spot = c + Vector3(20, 0, 0)
	main.land_at(spot + Vector3(0, 0, 13)); face(spot); main.arts.auras["shade"] = 9999.0; set_meta("spot", spot); await wait(0.5)
	for w in who:
		clear_beasts(); var a := put_beast(w[0], spot + Vector3(-3.5, 0, 0)); var b := put_beast(w[1], spot + Vector3(3.5, 0, 0), 1); await wait(0.3); var hp := [a.hp, b.hp]; var began := k.start(a, b); var met := false; var far := 0.0; var shots_ := 0; var kind_: String = k.acts[0].k if k.acts else "?"
		var after := 0
		for s in 130:
			if met: after += 1
			if k.acts.is_empty() or after > 14: break
			await wait(0.1); var d := a.position.distance_to(b.position); far = maxf(far, a.position.distance_to(spot))
			if a.flash > 0 or b.flash > 0 or d < Beast.ROOM[w[0]] + Beast.ROOM[w[1]] + 0.9 or w[2] == "ring" and d < 3.5:
				if not met: met = true; look_from((a.position + b.position) / 2.0 + Vector3(1.5, 2.2, 5.5), (a.position + b.position) / 2.0 + Vector3(0, 0.8, 0)); await shot("74%d_%s_%s" % [i, w[0], w[1]]); main.player.cam.current = true
		print(w, " ", kind_, " met ", met, " far ", snappedf(far, 0.1)); ok("%s and %s: %s" % w, began and kind_ == w[2] and met); ok("nobody is hurt", a.alive and b.alive and a.hp >= hp[0] - 0.1 and b.hp >= hp[1] - 0.1); i += 1; for q in k.acts.duplicate(): k.stop(q)
func part_way7() -> void: # morning fog
	calm_field(); clear_beasts(); main.kin.often = 0.0
	var f := 0; while main.thick_today() < 0.8 and f < 60: main.days += 1; f += 1
	var lake := Vector3.INF
	for r in 200: var q := Vector3(cos(r * 2.4), 0, sin(r * 2.4)) * (20 + r * 0.9); if main.land.y(q.x, q.z) < -0.6: lake = q; break
	var stand_ := lake
	for r in 40: var q := lake.lerp(Vector3.ZERO, r / 40.0); if main.land.y(q.x, q.z) > 3.0: stand_ = q; break
	main.land_at(stand_); face(lake + Vector3(0, 1, 0)); main.player.pitch = -0.08
	for q in [0.15, 0.19, 0.22, 0.27, 0.34, 0.45]: main.clock = q; await wait(3.0); main.clock = q; print("fog at ", q, ": ", snappedf(main.foggy, 0.01)); await shot("75_fog_%d" % int(q * 100))
	ok("it is gone by late morning", main.foggy < 0.02)
func give_pal(k: String, lv := 1, out := true, v := 0) -> Dictionary: return {"uid": "t%d" % randi(), "kind": k, "v": v, "name": "", "lv": lv, "xp": 0, "bond": 50.0, "how": "sneak", "hp": 1.0, "ko": false, "out": out, "at": Vector3.INF, "day": 0, "know": {}}
func jar_at(z: Beast) -> void: # throws one, the way a player does, and waits for what comes of it
	var p: Player = main.player; main.give("beastjar", 1, false); main.hand = "beastjar"; face(z.mid() + Vector3(0, 0.12, 0)); await wait(0.05); main.pals.fling(); main.give("beastjar", -1, false)
	for i in 200: await wait(0.05); if main.pals.jars.is_empty(): break
func kill_(z: Beast) -> void: # some are only knocked out first
	if z.alive and z.down <= 0: z.hurt(9999)
	if z.down > 0: z.down = 5.0; z.hurt(9999)
func knock(z: Beast) -> void: z.hp = 0.5; z.still = 0.0; z.hurt(3.0)
func part_party1() -> void: # jars
	main.land_at(calm_field()); await wait(0.3); var P: Pals = main.pals; var p: Player = main.player; var o := p.position; p.yaw = 0.0
	ok("four jars to begin with", main.count("beastjar") == 4); ok("types", Pals.against("Flame", "elk") > 1.4 and Pals.against("Nature", "goohawk") <= 1.0 and Pals.OF.keys().size() >= Beast.HP.size()); for q in Pals.TYPES: ok(q + " beats two and loses to two", Pals.TYPES[q][1].size() == 2 and Pals.TYPES.values().filter(func(e): return q in e[1]).size() == 2)
	ok("far away is stronger", P.wild_lv("thig", Vector3(2000, 0, 0)) > 15 and P.wild_lv("thig", Vector3(20, 0, 0)) < 3)
	var z := put_beast("thig", o + Vector3(0, 0, -5)); z.rotation.y = PI; z.think = 99; z.goal = z.position; await wait(0.2)
	ok("facing you: hardly a chance", P.chance(z) < 0.03); z.rotation.y = 0; ok("from behind: small, but there", P.chance(z) > P.chance(z) * 0.5 and P.chance(z) > 0.04 and P.chance(z) < 0.12)
	z.rotation.y = PI; main.hand = "beastjar"; face(z.mid()); await wait(0.6); await shot("800_plate"); seed(5); await jar_at(z); ok("it smacks the jar away, and is angry", P.all.is_empty() and z.alive and z.mood == "angry")
	main.player.position = o; main.hp = 100; z.act = {}; P.moves.stop(z); z.position = on(o + Vector3(0, 0, -4)); knock(z); ok("knocked out, not dead", z.alive and z.down > 5); await wait(0.9); ok("now is the moment", P.chance(z) > 0.6); main.hand = "beastjar"; face(z.mid()); await wait(0.5); await shot("801_down")
	z.down = 0.1; await wait(0.4); ok("it wakes by itself", z.down <= 0 and z.hp > 5 and z.mood == "angry")
	for go in 8:
		if P.all: break
		main.hp = 100; p.position = o; P.moves.stop(z); z.position = on(o + Vector3(0, 0, -4)); knock(z); await wait(0.15)
		if go == 0:
			main.give("beastjar", 1, false); face(z.mid() + Vector3(0, 0.12, 0)); await wait(0.05); P.fling(); await wait(0.42); await shot("802_suck"); await wait(1.0); await shot("803_shake"); for i in 100: await wait(0.05); if P.jars.is_empty(): break
		else: await jar_at(z)
	ok("caught", P.all.size() == 1 and not z.alive); await wait(0.5); await shot("804_caught"); await wait(1.0); ok("and out beside you", P.nodes.size() == 1); var mine: Beast = P.nodes.values()[0]; ok("beaten, so it starts from nothing", P.all[0].how == "beaten" and P.all[0].bond < 5.0 and P.all[0].lv == z.lv + 2); face(mine.mid()); await wait(1.4); await shot("805_out")
	var y := put_beast("goohawk", o + Vector3(1, 0, -4), 2); knock(y); await wait(1.1); y.hurt(9.0); ok("hit again, it is over", not y.alive)
	y = put_beast("elk", o + Vector3(-1, 0, -5)); y.think = 99; await jar_at(y); ok("other kinds do not fit yet", y.alive and P.all.size() == 1)
	y = put_beast("goohawk", o + Vector3(1, 0, -4), 1); y.tame = true; y.stay = true; y.called = "Pip"; await jar_at(y); await wait(0.3); ok("your own Goohawk steps in", P.all.size() == 2 and P.all[1].name == "Pip" and P.all[1].how == "friend"); await wait(1.2); ok("two out", P.nodes.size() == 2)
	clear_wild(); y = put_beast("lion", o + Vector3(0, 0, -5)); knock(y)
	for go in 14:
		if P.all.size() > 2: break
		main.hp = 100; p.position = o; P.moves.stop(y); y.position = on(o + Vector3(0, 0, -5)); y.down = 0.0; knock(y); await wait(0.1); await jar_at(y)
	ok("a Black Lion too", P.all.size() == 3 and P.all[2].out == false); main.hp = 100; await wait(0.5)
	main.save(); main.start(-1); await wait(1.4); P = main.pals; ok("all of them are saved", P.all.size() == 3 and P.nodes.size() == 2 and P.all[1].name == "Pip"); ok("and not twice", main.herd.all.filter(func(e): return e.called == "Pip").size() == 1); ok("no new jars", P.gave)
func clear_wild() -> void: for q in main.herd.all.duplicate(): if q.uid == "": main.herd.all.erase(q); q.queue_free()
func arena(mine: String, foe: String, lv: int, v := 0) -> Array: # one of yours against a wild one, seen from the side
	var P: Pals = main.pals; clear_wild(); P.all.clear(); P.mind(0.1); await wait(0.1); var o: Vector3 = main.player.position; main.player.yaw = 0.0; main.hp = 100; P.all = [give_pal(mine, lv, true, v)]; P.order = "defend"; P.tick = 0.0; await wait(0.9)
	var a: Beast = P.nodes.values()[0]; var z := put_beast(foe, o + Vector3(2.0, 0, -7)); z.lv = 50; z.hp = P.top(z); a.position = on(o + Vector3(-2.0, 0, -7)); a.cd = [9.0, 9.0, 9.0, 9.0]; z.cd = [99.0, 99.0, 99.0, 99.0]; z.bite = 99.0; face(o + Vector3(0, 0.8, -7)); z.think = 0; return [a, z]
func film(i: int, l: Array, times: Array, name_: String) -> void: # pictures of one move, at these moments
	var P: Pals = main.pals; var a: Beast = l[0]; var z: Beast = l[1]; main.player.staff.visible = false; P.moves.start(a, i, z); var t := 0.0; var had: float = z.hp; var at_ := (a.position + z.position) * 0.5 + Vector3(0, 0.7, 0)
	for k in times.size(): await wait(maxf(times[k] - t, 0.01)); t = times[k]; face(at_); await shot("%s_%d" % [name_, k]); main.hp = 100
	for k in 80:
		if not a.act or a.act.i != i: break
		await wait(0.05); main.hp = 100
	print(Moves.LIST[a.kind][i][0], " took ", had - z.hp); await wait(0.6); ok("%s %s" % [a.kind, Moves.LIST[a.kind][i][0]], z.hp < had - 4.0 if i != 2 or a.kind != "thig" else a.hard > 0); ok("  and it stands again", a.body.visible and a.body.scale.distance_to(Vector3.ONE) < 0.7)
func part_party2() -> void: # every move of the Thig and the Goohawk
	main.land_at(calm_field()); await wait(0.3)
	var l: Array = await arena("thig", "troll", 8); await film(0, l, [0.25, 0.5], "810_tusk"); l = await arena("thig", "troll", 8); await film(1, l, [0.5, 0.7], "811_spike"); l = await arena("thig", "troll", 8); await film(2, l, [0.8], "812_mud"); l = await arena("thig", "troll", 8); await film(3, l, [0.8, 1.3, 1.9], "813_roll")
func part_party5() -> void:
	main.land_at(calm_field()); await wait(0.3); var l: Array = await arena("goohawk", "troll", 8); await film(0, l, [0.2, 0.36], "820_spit"); l = await arena("goohawk", "troll", 8); await film(1, l, [0.8, 1.1, 1.6, 2.2], "821_puddle"); main.pals.last_spell = "freeze"; l = await arena("goohawk", "troll", 8); await film(2, l, [0.4, 0.72], "822_again"); l = await arena("goohawk", "troll", 8); await film(3, l, [0.6, 1.1, 1.72, 2.05], "823_beak")
func part_party3() -> void: # the Black Lion's moves, and wild ones that fight you
	main.land_at(calm_field()); await wait(0.3); var P: Pals = main.pals; var l: Array = await arena("lion", "troll", 8); await film(0, l, [0.22, 0.36], "830_claw"); l = await arena("lion", "troll", 8); await film(1, l, [0.4, 0.75], "831_pounce"); l = await arena("lion", "troll", 8); await film(2, l, [0.7], "832_roar"); l = await arena("lion", "troll", 8); await film(3, l, [1.4, 1.9, 2.5, 3.4], "833_five")
	ok("the light comes back", await until(func(): return P.gloom < 0.05, 4.0))
func part_party6() -> void: # wild ones, and one of yours alone
	main.land_at(calm_field()); await wait(0.3); var P: Pals = main.pals
	for k in ["thig", "goohawk", "lion"]: # wild, alone with you
		P.all.clear(); clear_wild(); await wait(0.7); main.hp = 100; var o: Vector3 = main.player.position; var z := put_beast(k, o + Vector3(0, 0, -5)); z.hurt(1.0); z.mood = "angry"; z.mood_t = 20.0; z.grudge_t = 20.0; z.cd = [0.0, 0.5, 1.0, 1.5]; var low := 100.0
		for i in 160: await wait(0.05); face(z.mid()); low = minf(low, main.hp); main.hp = 100.0; if low < 95 and i > 60: break
		ok("a wild %s hits back" % k, low < 95.0); print(k, " took you to ", low, " at ", Engine.get_frames_per_second(), " fps"); await shot("834_wild_" + k)
	P.all.clear(); clear_wild(); main.hp = 100; P.all = [give_pal("thig", 5)]; await wait(1.0); var g := put_beast("thig", main.player.position + Vector3(0, 0, -8)); g.hurt(1.0); await wait(0.1); var secs := 0.0
	while g.down <= 0 and secs < 40: await wait(0.25); secs += 0.25; main.hp = 100
	ok("a level 5 Thig beats a wild one alone, in %.0f s" % secs, g.down > 0 or not g.alive); ok("and learns from it", P.all[0].xp > 0 or P.all[0].lv > 5)
	var gn := put_beast("elk", main.player.position + Vector3(4, 0, -4)); gn.lv = 9; gn.hp = P.top(gn); var me: Beast = P.nodes.values()[0]; me.hp = 1.0; P.harm(me, 20.0, gn); await wait(0.7); ok("knocked out: back in the jar, not dead", P.all.size() == 1 and P.all[0].ko and P.nodes.is_empty()); P.all[0].hp = 0.39; main.safe = true; for i in 60: P.mind(0.5)
	ok("a rest puts it right", not P.all[0].ko)
func part_party4() -> void: # the wheel, orders, and living somewhere
	main.land_at(calm_field()); await wait(0.3); var P: Pals = main.pals; var p: Player = main.player; var o := p.position; p.yaw = 0.0; P.all.clear(); await tap(KEY_T); ok("no beasts, no wheel", not P.wheel)
	P.all = [give_pal("thig", 6), give_pal("goohawk", 4, true, 2), give_pal("lion", 11, false), give_pal("goohawk", 2, false, 3), give_pal("thig", 3, false, 1)]; P.all[0].name = "Bram"; P.all[3].ko = true; P.all[3].hp = 0.15; await wait(1.6); ok("two are out", P.nodes.size() == 2); face(P.nodes.values()[0].mid()); await wait(0.8); await shot("840_beside")
	press(KEY_T, true); await wait(0.2); ok("T opens the wheel", P.wheel); ok("time slows down", Engine.time_scale < 0.5); main.wheel_at = Vector2.from_angle(-PI / 2 + 2 * TAU / 6) * 214; await wait(0.4); await shot("841_wheel"); ok("pointing at the lion", P.pick == 2); press(KEY_T, false); await wait(0.9); ok("it swaps with one of the two", P.all[2].out and P.out_now().size() == 2 and P.nodes.size() == 2); ok("time runs again", Engine.time_scale == 1.0)
	press(KEY_T, true); await wait(0.15); main.wheel_at = Vector2(0, 80); await wait(0.15); await shot("842_order"); press(KEY_T, false); await wait(0.1); ok("an order", P.order == "stay"); var was: Vector3 = p.position; p.position = on(o + Vector3(0, 0, 14)); await wait(2.5); ok("they stay", P.nodes.values().all(func(e): return e.position.distance_to(was) < 11))
	P.tell_all("defend"); p.position = on(o + Vector3(6, 0, 10)); await wait(5.0); ok("and come along again", P.nodes.values().all(func(e): return e.position.distance_to(p.position) < 5.0)); await shot("843_follow")
	p.position = on(o + Vector3(70, 0, 0)); await wait(1.8); ok("left behind, they come out of the jar next to you", P.nodes.values().all(func(e): return e.position.distance_to(p.position) < 8.0)); p.position = o; await wait(1.5)
	P.wheel = false; P.settle_here(4); await wait(1.0); ok("one lives here now", P.belt().size() == 4 and P.nodes.has(P.all[4].uid)); var h: Beast = P.nodes[P.all[4].uid]; p.position = on(h.position + Vector3(0, 0, 2.0)); face(h.mid()); await wait(0.1); face(h.mid()); main.seek(); ok("E takes it along", main.target.get("what", "") == "pal" and main.target.say.begins_with("Take")); main.interact(); await wait(0.6); ok("back on the belt", P.belt().size() == 5)
	var q: Beast = P.nodes.values()[0]; var r := P.rec(q.uid); var b0: float = r.bond; P.use(q); ok("petting it", r.bond > b0); q.chew = 0; main.give("berry", 1, false); main.hand = "berry"; P.use(q); ok("and feeding it", main.count("berry") == 0 and r.bond > b0 + 3)
	r.bond = 29.0; main.magic.known.erase(Pals.TEACHES[r.kind]); P.bond(r, 2.0); ok("a friend teaches you its spell", main.magic.known.has(Pals.TEACHES[r.kind])); await wait(0.4)
	press(KEY_T, true); await wait(0.15); main.damage(999); await wait(0.3); ok("dying closes the wheel", not P.wheel); main.passing.wake(); await wait(4.0); ok("time is right again", Engine.time_scale == 1.0)
	press(KEY_T, false); main.open("menu"); await wait(0.2); await shot("844_keys")
func part_duo7() -> void: await duo(true)
func part_duo8() -> void: await duo(false)
func duo_way(first: bool) -> void:
	# a stable, a broom and the fog are the same for both
	var q_ := c + Vector3(9, 0, -9); q_.y = main.land.y(q_.x, q_.z)
	if first:
		var t: Dictionary = main.build.add_thing("stable", q_ + Vector3(0, 0.4, 0), 0.0); t.yard = {"n": 1}; main.yard.dress(t); await wait(0.8)
		var e: Wild = put_beast("elk", q_ + Vector3(1, 0, 6)); e.kept = true; await wait(1.0); main.stable.lead(e, t, 1)
	await meet("st1"); await wait(4.5); var elks: Array = main.herd.all.filter(func(e): return e.kind == "elk" and e.alive and e.stall != Vector3.INF); ok("the elk is in the stable for both", elks.size() == 1 and main.build.things.any(func(t): return t.kind == "stable" and t.has("gates") and main.stable.who(t, 1) == elks[0]))
	await meet("st2"); if not first and elks: main.stable.out(elks[0])
	await wait(4.0); await meet("st3"); ok("the other one can let it out", elks.size() == 1 and elks[0].stall == Vector3.INF); if first: main.give("broom", 1, false); main.look.broom = {"straw": 3, "brush": 1}; main.hand = "broom"; main.broom.hop()
	await wait(1.0); await meet("br1"); if not first: ok("you see them ride", is_instance_valid(pal().broom)); face(pal().mid()); await wait(0.2); await shot("duo_broom")
	await meet("br2"); if first: main.broom.off(); main.hand = ""
	var pf := c + Vector3(0, 0, 9); main.herd.all.filter(func(e): return e.uid == "" and not e.far and e.position.distance_to(c) < 25).map(func(e): e.hp = 0.0; e.alive = false; e.visible = false) # beasts from jars
	if first: main.player.position = on(pf); main.player.yaw = 0.0; main.pals.all = [give_pal("thig", 9), give_pal("lion", 9)]; main.pals.all[0].name = "Bram"
	else: main.player.position = on(pf + Vector3(5, 0, 1))
	await wait(2.5); await meet("pal1"); var theirs: Array = main.herd.all.filter(func(e): return e.uid != "" and e.visible); ok("both see the same two beasts", theirs.size() == 2 and theirs.any(func(e): return e.called == "Bram" and e.lv == 9)); ok("they belong to one of you", main.pals.nodes.size() == (2 if first else 0))
	if theirs: face(theirs[0].mid()); await wait(0.3); await shot("duo_pals")
	if not first and theirs: var foe_: Beast = put_beast("thig", theirs[0].position + Vector3(3, 0, 0)); foe_.mood = "angry"; foe_.mood_t = 30.0; foe_.grudge = theirs[0]; foe_.grudge_t = 30.0
	await wait(0.6); await meet("pal2"); if first: main.pals.order = "attack"; main.pals.order_t = 20.0
	await wait(7.0); await shot("duo_palfight"); await meet("pal3"); ok("a fight between their beast and yours", main.herd.all.any(func(e): return e.kind == "thig" and e.uid == "" and (e.hp < 40 or not e.alive) and e.position.distance_to(pf) < 25) or first and main.pals.all.any(func(r): return r.xp > 0 or r.lv > 9))
	if first: main.pals.all.clear()
	await wait(1.5); await meet("pal4"); ok("put away for both", not main.herd.all.any(func(e): return e.uid != ""))
	leave_("fog_" + part, str(main.thick_today())); await meet("br3"); ok("the same fog", FileAccess.get_file_as_string(dir + "/duo_fog_duo7") == FileAccess.get_file_as_string(dir + "/duo_fog_duo8"))
	await meet("end")
func part_party7() -> void: # an older world gets its jars and loses nothing. Give a COPY with SAVE=
	for a in OS.get_cmdline_user_args(): if a.begins_with("--save="): DirAccess.copy_absolute(a.trim_prefix("--save="), ProjectSettings.globalize_path(main.file))
	main.start(-1); await wait(1.0); main.mode = "play"
	var jars: int = main.count("beastjar"); var made: int = main.build.pieces.size() + main.build.things.size(); var tame: int = main.herd.all.filter(func(z): return z.tame).size()
	print("jars ", jars, " built ", made, " tame ", tame, " health ", main.hp); ok("four jars", jars == 4); ok("every beast has health", main.herd.all.all(func(z): return z.hp > 0 and z.lv >= 1))
	await shot("840_old"); main.save(); main.start(-1); await wait(1.0)
	ok("still four after loading again", main.count("beastjar") == 4)
	ok("nothing is lost", main.build.pieces.size() + main.build.things.size() == made and main.herd.all.filter(func(z): return z.tame).size() == tame)
