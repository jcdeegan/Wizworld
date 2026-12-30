extends Node
# Wizworld: the loop, input, day and night, cauldron, saving.
const DAY := 900.0
var mode := "title" # title, play, panel, notes, cauldron, menu, dead
var robot := false
var quiet := false # tests: never grab the real mouse
var robot_go := Vector2.ZERO
var file := "user://wizworld.save"
var view := SubViewport.new()
var frame := SubViewportContainer.new()
var world: Node3D
var land: Land
var roam: Roam
var seen := {} # biomes you have set foot in
var biome := -1
var air := [Color.WHITE, 1.0, Color.WHITE, 0.8]
var nature: Nature
var build: Build
var magic: Magic
var demon: Demon
var ossify: Ossify
var herd: Herd
var sites: Sites
var grab := {} # what has hold of you, and how far out you are
var mount: Wild = null # the elk you are on
var store := {} # the trunk or shelf you have open
var home_on := [] # home on something that floats: [which, where on it]
var fresh := {} # things you have not looked at yet
var up_key := false # tests: Space
var naming: Beast
var typed := ""
var player: Player
var hud: Hud
var notes := Notes.new()
var sky: MeshInstance3D
var cine: Camera3D
var beds := {}

var sd := 1
var clock := 0.30
var days := 0
var hp := 100.0
var hurt := 0.0
var bag := {}
var slots := ["", "", "", "", "", "", "", "", ""]
var sel := -1
var hand := ""
var turn := 0.0
var building := false
var tool := 0
var boost := ""
var boost_t := 0.0
var found: Array = []
var home := Vector3.INF
var safe := false
var fighting := 0.0
var near_demon := 999.0
var drops: Array[Dictionary] = []
var target := {}
var preview: MeshInstance3D
var preview_kind := ""
var pot: Array[String] = []
var brew := 0.0
var brew_long := 2.1 # how long this one takes
var brewer: Brew
var tried := {} # pairs that made nothing, so you need not try them twice
var last_pair := []
var brew_spot := {}
var brew_view := [] # where the camera starts, where it ends, both measured from the cauldron, and how far along it is
var brew_note := ""
var black := 0.0
var passing := Passing.new()
var sense := 1.0
var tips := {}
var whack := 0.0
var was_night := false
var look_t := 0.0
var save_t := 60.0
var falling := false
var look := Wizard.blank()
var robe := Image.create_empty(160, 96, false, Image.FORMAT_RGBA8)
var made := false # have you met your wizard yet?
var salon: Salon
var mood_t := 0.0
var idle_t := 120.0
var arts: Arts
var hobby: Hobby
var painting: Painting
var yard: Yard
var hoard: Hoard
var inkmap: InkMap
var broom: Broom
var stable: Stable
var pals: Pals
var kin: Kin
var foggy := 0.0 # morning fog, how much of it there is right now
var craft: Craft
var photo: Photo
var living: Living
var net := Net.new() # playing together. See net.gd
var blaze: Blaze
var critters: Critters
var lucky: Lucky
var sun_at := Vector3.UP
var sting := 0.0
var station := 0 # which kind the building tool sets down
var stolen := {} # what goblins got away with. Hit any goblin to get it back
var skip := -1.0 # the time of day the sky is hurrying to
var seed_ := "" # what you last planted
var last_got := ""
var last_kind := ""
var hue_at := 0
var wheel_on := false # every spell you know, while you hold F
var wheel_at := Vector2.ZERO

func _ready() -> void:
	randomize()
	var back := CanvasLayer.new()
	back.layer = 0; add_child(back)
	frame.stretch = true; frame.stretch_shrink = 3; frame.mouse_filter = Control.MOUSE_FILTER_IGNORE
	frame.set_anchors_preset(Control.PRESET_FULL_RECT); frame.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	var sm := ShaderMaterial.new()
	sm.shader = load("res://shaders/screen.gdshader"); frame.material = sm
	view.own_world_3d = true; view.msaa_3d = Viewport.MSAA_DISABLED; view.handle_input_locally = false
	back.add_child(frame); frame.add_child(view)
	var front := CanvasLayer.new()
	front.layer = 1; add_child(front)
	hud = Hud.new(); hud.main = self; notes.main = self
	front.add_child(notes); front.add_child(hud); add_child(passing); net.main = self; add_child(net)
	for n in ["day", "night", "fire", "music_day", "music_night", "music_boss"]:
		var a := AudioStreamPlayer.new()
		var s: AudioStreamWAV = load("res://sound/%s.wav" % n)
		s.loop_mode = AudioStreamWAV.LOOP_FORWARD; s.loop_end = int(s.get_length() * s.mix_rate)
		a.stream = s; a.volume_db = -60; add_child(a); a.play(); beds[n] = a
	var c := ConfigFile.new()
	if c.load("user://options.cfg") == OK:
		sense = c.get_value("o", "sense", 1.0); Kit.volume = c.get_value("o", "volume", 0.8)
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--tour="):
			file = "user://tour.save"
			var t: Node = load("res://scripts/tour.gd").new()
			t.main = self; t.dir = a.trim_prefix("--tour="); add_child(t)
			return
	file = newest()
	start(randi() % 9999 if not has_save() else 1, true)

func has_save() -> bool: return FileAccess.file_exists(file)
# Up to eight worlds, each in its own file. The first keeps the old name, so older saves are simply world 1.
const WORLDS := 8
var shelf := [] # what the list of worlds shows
func stem() -> String:
	var s := file.trim_suffix(".save")
	return s.left(-2) if s.length() > 2 and s[-2] == "-" and s[-1].is_valid_int() else s
func slot_file(i: int) -> String: return stem() + (".save" if i == 0 else "-%d.save" % (i + 1))
func newest() -> String:
	var best := slot_file(0)
	var when := -1
	for i in WORLDS:
		var f := slot_file(i)
		if FileAccess.file_exists(f) and FileAccess.get_modified_time(f) > when: best = f; when = FileAccess.get_modified_time(f)
	return best
func free_slot() -> int:
	for i in WORLDS:
		if not FileAccess.file_exists(slot_file(i)): return i
	return -1
func read_shelf() -> void:
	shelf = []
	for i in WORLDS:
		var f := slot_file(i)
		if not FileAccess.file_exists(f): continue
		var s: Variant = FileAccess.open(f, FileAccess.READ).get_var()
		if not s is Dictionary: shelf.append({"file": f, "name": "World %d" % (i + 1), "about": "This one cannot be read", "bad": true, "when": 0}); continue
		var who: String = s.look.name if s.has("look") and s.look.name != "" else "World %d" % (i + 1)
		var w := FileAccess.get_modified_time(f)
		var t := Time.get_datetime_dict_from_unix_time(w + Time.get_time_zone_from_system().bias * 60)
		var n: int = s.get("seen", {}).size()
		shelf.append({"file": f, "name": who, "when": w, "bad": false, "look": s.get("look", {}), "hat": Color(s.look.hatc) if s.has("look") else Color(0.5, 0.6, 0.8), "about": "Day %d, %s. %s %d, %d:%02d" % [s.days + 1, "%d land%s found" % [n, "" if n == 1 else "s"] if n else "no new lands yet", ["Jan", "Feb", "Mar", "Apr", "May", "Jun", "Jul", "Aug", "Sep", "Oct", "Nov", "Dec"][t.month - 1], t.day, t.hour, t.minute]})
	shelf.sort_custom(func(a, b): return a.when > b.when)
func enter_world(f: String) -> void:
	file = f; start(-1)
	if not made: open_wizard(true)
func new_world() -> bool:
	var i := free_slot()
	if i < 0: return false
	file = slot_file(i); start(randi() % 9999); save_t = 5; open_wizard(true)
	return true
func bin_world(f: String) -> void: # to the Trash, so a mistake can be undone
	if robot or OS.move_to_trash(ProjectSettings.globalize_path(f)) != OK: DirAccess.rename_absolute(f, f + ".old")
	read_shelf()
	if f == file: file = newest(); start(-1 if has_save() else randi() % 9999, true)
func to_title() -> void:
	save(); net.leave(); file = newest(); start(-1, true); hud.page = ""

# ---------- making the world ----------
func start(new_seed: int, title := false, given := {}) -> void: # given: a world that came from a friend
	var s := given
	if s: new_seed = s.seed
	elif has_save() and (title or new_seed < 0):
		var f := FileAccess.open(file, FileAccess.READ)
		s = f.get_var(); new_seed = s.seed
	if world: world.free()
	world = Node3D.new(); view.add_child(world)
	sd = new_seed; clock = 0.30; days = 0; hp = 100; bag = {}; slots = ["", "", "", "", "", "", "", "", ""]; sel = -1; hand = ""; building = false; ideas = []; idea_t = 0.0; tool = 0; boost = ""; boost_t = 0; found = []; tried = {}; home = Vector3.INF; safe = false; fighting = 0; drops = []; grab = {}; mount = null; target = {}; preview = null; preview_kind = ""; pot = []; brew = 0; tips = {}; near_demon = 999; falling = false; store = {}; home_on = []; fresh = {}; made = false; stolen = {}; skip = -1.0; seed_ = ""; last_got = ""; last_kind = ""; wheel_on = false; look = Wizard.blank(); robe = Image.create_empty(160, 96, false, Image.FORMAT_RGBA8)
	notes.pages = {}; notes.start(false)
	land = Land.new(); nature = Nature.new(); build = Build.new(); magic = Magic.new(); arts = Arts.new(); arts.main = self; hobby = Hobby.new(); hobby.main = self; craft = Craft.new(); craft.main = self; yard = Yard.new(); yard.main = self; hoard = Hoard.new(); hoard.main = self; inkmap = InkMap.new(); inkmap.main = self; stable = Stable.new(); stable.main = self; kin = Kin.new(); kin.main = self; broom = Broom.new(); broom.main = self; broom.visible = false; photo = Photo.new(); photo.main = self; painting = Painting.new(); painting.main = self; living = Living.new(); living.main = self; blaze = Blaze.new(); blaze.main = self; critters = Critters.new(); critters.main = self; lucky = Lucky.new(); lucky.main = self; passing.stop(); passing.main = self; Limp.all = []; demon = Demon.new(); ossify = Ossify.new(); ossify.main = self; herd = Herd.new(); pals = Pals.new(); pals.main = self; sites = Sites.new(); roam = Roam.new(); player = Player.new(); cine = Camera3D.new()
	nature.told = net.prop; land.told = net.corner; nature.land = land; roam.land = land; roam.nature = nature; roam.sites = sites; nature.sites = sites; sites.main = self; sites.land = land; build.main = self; build.land = land; magic.main = self; demon.main = self; herd.main = self; player.main = self
	for n in [land, nature, build, yard, hoard, stable, kin, inkmap, broom, magic, arts, demon, ossify, herd, pals, sites, roam, cine, blaze, critters]: world.add_child(n)
	salon = Salon.new(); salon.main = self; salon.visible = false; world.add_child(salon)
	cine.far = 700; cine.fov = 60
	var ball := SphereMesh.new()
	ball.radius = 500; ball.height = 1000; ball.radial_segments = 24; ball.rings = 16
	var sk := ShaderMaterial.new()
	sk.shader = load("res://shaders/sky.gdshader"); sk.render_priority = -100; # behind the sea, always
	ball.material = sk
	sky = Kit.show_mesh(ball, world)
	world.add_child(living); world.add_child(lucky)
	land.bio.dry = 0.0 if not s else s.get("dry", known_land(s))
	if s.has("hell"): land.bio.hell = s.hell
	elif s: land.bio.used = known_places(s) # an older world: well away from everything you have touched
	land.build(sd, not s or s.has("wide")) # worlds from before December 27, 2026 keep their island, with sea round it
	seen = s.get("seen", {}); biome = -1
	nature.populate(sd)
	player.position = Vector3(0, land.y(0, 0) + 0.2, 0)
	player.yaw = -0.6
	photo.foreign = s.get("foreign", {}); hobby.unpack(s.get("hobby", {})); photo.unpack(s.get("photo", {})); craft.unpack(s.get("craft", {}))
	if s:
		clock = s.clock; days = s.days; nature.day = days; hp = s.hp; bag = s.bag; slots = s.slots; sel = s.sel; found = s.found; home = s.home; home_on = s.get("home_on", []); tips = s.tips; tried = s.get("tried", {}); stolen = s.get("stolen", {})
		player.position = s.pos; player.yaw = s.yaw; notes.pages = s.notes
		if s.has("look"): made = true; look.merge(s.look, true); Staffs.tidy(look.staff); robe.load_png_from_buffer(s.robe); robe.convert(Image.FORMAT_RGBA8)
		magic.known = s.known; magic.deeds = s.deeds; magic.mixes = s.mixes
		land.unpack(s.land); nature.unpack(s.nature); build.unpack(s.build)
		for cj in 9:
			for ci in 9: nature.grass(Vector2i(ci, cj))
		if not s.has("beasts"): # an older world: new plants must not grow through what you built
			for d in nature.all:
				if d.k in ["blueapple", "shadowbush"] and (build.room_at(d.p) >= 0 or build.things.any(func(t): return t.p.distance_to(d.p) < 2.5) or build.pieces.any(func(q): return Array(q.a).any(func(c): return Vector2(c.x - d.p.x, c.z - d.p.z).length() < 4.0))): nature.take(d, 1e9)
	sites.unpack(s.get("sites", {})); nature.free = func(p: Vector3, r: float) -> bool: return build.room_at(p) < 0 and not build.things.any(func(t): return t.p.distance_to(p) < r) and not build.pieces.any(func(q): return Array(q.a).any(func(c): return Vector2(c.x - p.x, c.z - p.z).length() < r))
	nature.crash(); land.finish(); land.dirty.clear(); roam.arrive(player.position)
	sites.arrive(player.position); world.add_child(player); world.add_child(hobby); world.add_child(craft); world.add_child(photo); hobby.paint_dome()
	hud.show_.ahead()
	if not given: herd.populate(sd, s.get("beasts", {})); net.guests = s.get("guests", {})
	else: herd.today = days
	pals.unpack(s.get("pals", {})); was_night = is_night(); inkmap.unpack(s.get("map", {})); notes.start(not s.is_empty())
	if title: mode = "title"; cine.current = true
	else: play()

func known_places(s: Dictionary) -> Array:
	var l := {Vector2i.ZERO: true, Vector2i(Vector2(s.pos.x, s.pos.z) / 50.0): true}
	if s.home != Vector3.INF: l[Vector2i(Vector2(s.home.x, s.home.z) / 50.0)] = true
	for p in s.build.get("pieces", []): if p.a.size() > 0: l[Vector2i(Vector2(p.a[0].x, p.a[0].z) / 50.0)] = true
	for p in s.build.get("things", []): var v: Variant = p[1] if p is Array else p.get("p"); if v is Vector3: l[Vector2i(Vector2(v.x, v.z) / 50.0)] = true
	for k in ["lost", "loose", "bare"]: for id in s.nature.get(k, {}): if id is Vector3i: l[Vector2i(Land.tile_mid(Vector2i(id.x, id.y)) / 50.0)] = true
	for c in s.get("sites", {}): if c is Vector2i and absi(c.x) < 9999: l[Vector2i(Vector2(c) * Biomes.CELL / 50.0)] = true
	return l.keys().map(func(v): return Vector2(v) * 50.0)
func known_land(s: Dictionary) -> float: # how far out an older world has been used. Deserts start well past that
	var far: float = Vector2(s.pos.x, s.pos.z).length()
	if s.home != Vector3.INF: far = maxf(far, Vector2(s.home.x, s.home.z).length())
	for p in s.build.get("pieces", []):
		if p.a.size() > 0: far = maxf(far, Vector2(p.a[0].x, p.a[0].z).length())
	for k in ["lost", "loose", "bare"]:
		for id in s.nature.get(k, {}): if id is Vector3i: far = maxf(far, Land.tile_mid(Vector2i(id.x, id.y)).length())
	for c in s.get("sites", {}): if c is Vector2i and absi(c.x) < 9999: far = maxf(far, (Vector2(c) * Biomes.CELL).length())
	return maxf(far, 1.0)
func save() -> void:
	if mode == "title" or not world: return
	if magic.held: magic.set_down(false)
	if net.guest(): net.tell(["mine", net.my_things()], true, 1); return # their computer keeps it
	var all := everything()
	var f := FileAccess.open(file + ".new", FileAccess.WRITE)
	f.store_var(all); f.close()
	DirAccess.rename_absolute(file + ".new", file)
func everything() -> Dictionary: # the world and you
	var kept := bag
	bag = bag.duplicate(); craft.call_home() # arrows still lying about are saved as if you had picked them up
	var all := {"seed": sd, "seen": seen, "clock": clock, "days": days, "hp": maxf(hp, 20), "bag": bag, "slots": slots, "sel": sel, "found": found, "home": home, "tips": tips, "pos": player.position, "yaw": player.yaw, "notes": notes.pages,
		"known": magic.known, "deeds": magic.deeds, "mixes": magic.mixes, "land": land.pack(), "nature": nature.pack(days), "build": build.pack(), "beasts": herd.pack(), "sites": sites.pack(), "home_on": home_on, "tried": tried, "stolen": herd.sacks(), "hobby": hobby.pack(), "photo": photo.pack(), "craft": craft.pack(), "map": inkmap.pack(), "pals": pals.pack()}.merged({"wide": true} if land.bio.open else {}).merged({"dry": land.bio.dry, "hell": land.bio.hell}).merged({"look": look, "robe": robe.save_png_to_buffer()} if made else {}).merged({"guests": net.guests} if net.guests else {}).merged({"foreign": photo.foreign} if photo.foreign else {})
	bag = kept
	return all
func stopped() -> bool: return mode == "title" or mode in ["menu", "wizard"] and not net.on # nobody can stop a world with two in it
func keep_options() -> void:
	if robot: return # a test must never change what you chose
	var c := ConfigFile.new()
	c.set_value("o", "sense", sense); c.set_value("o", "volume", Kit.volume); c.save("user://options.cfg")
func _notification(w: int) -> void:
	if w == NOTIFICATION_WM_CLOSE_REQUEST:
		save(); net.leave(); get_tree().quit()
	elif w == NOTIFICATION_APPLICATION_FOCUS_OUT and mode == "play" and not robot and not quiet: open("menu")

func open_store(d: Dictionary) -> void:
	var by := net.in_use(d.box, d.get("cell", ""))
	if by != "": say("%s has it open" % by); return
	store = d; open("store"); Kit.sfx("door", -4, 1.3)
	if d.lid: create_tween().tween_property(d.lid, "rotation:x", -1.25, 0.3)
func shut_store() -> void:
	if store.lid and is_instance_valid(store.lid): create_tween().tween_property(store.lid, "rotation:x", 0.0, 0.25)
	store = {}; save_t = minf(save_t, 6)
func fits_store(k: String) -> bool: return not store.shelf or Kit.ITEMS[k][1] in ["", "eat"] and k != "jar" and (store.box.has(k) or store.box.size() < 8)
func stow(k: String, n: int, into: bool) -> void:
	n = mini(n, count(k) if into else store.box.get(k, 0))
	if n < 1: return
	if into and not fits_store(k): hud.wrong = "Every jar is taken" if Kit.ITEMS[k][1] in ["", "eat"] and k != "jar" else "Jars are for ingredients"; Kit.sfx("nope"); return
	hud.wrong = ""
	if into: store.box[k] = store.box.get(k, 0) + n; give(k, -n, false)
	else:
		store.box[k] -= n; give(k, n, false)
		if store.box[k] <= 0: store.box.erase(k)
	Kit.sfx("pick", -8, 0.8 if into else 1.1)
	if store.has("thing"): build.fill_jars(store.thing)
func play() -> void:
	if mode == "paint": painting.keep()
	if mode == "cauldron": tidy_pot() # however you leave it, nothing stays in there
	if store: shut_store()
	mode = "play"; player.cam.current = true; notes.visible = false; hud.drag = ""
	if not robot and not quiet: Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
func open(what: String) -> void:
	if build.drawing: build.end_wall()
	if build.knob: build.let_go()
	if build.roofing: build.end_roof()
	mode = what; wheel_on = false; hud.typing = false; hud.hunt = "" if what == "notes" else hud.hunt; hud.wrong = ""; hud.roll = [0, 0]; notes.visible = what == "notes"; Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	Kit.sfx("page" if what == "notes" else "click")

# ---------- helpers ----------
func feel(b: String) -> bool: return boost == b or arts.auras.get(b, 0.0) > 0 # from food or from a spell
func might() -> float: return 1.6 if feel("strong") else 1.0
func time_on(part: float) -> void: # some of a day goes by
	clock += part
	if clock >= 1.0: clock -= 1.0; days += 1; nature.day = days; nature_returns()
	build.grow(part); yard.grow(part)
func can_sleep() -> bool: return is_night() or clock > 0.72
func sleep() -> void: # the whole night, if you want
	if not can_sleep(): say("You are not tired yet"); return
	if fighting > 0: say("Not while something is hunting you"); return
	if black > 0 or not net.all_rest(): return
	sleep_now()
func sleep_now() -> void:
	if mode in ["menu", "store", "cauldron", "panel", "spells", "plans"]: play()
	Kit.sfx("breath", -4, 0.7)
	await fade(1.0, 1.1)
	if mode != "dead":
		var part := fposmod(0.27 - clock, 1.0)
		time_on(part); hp = 100; player.breath = 1.0; demon.alive = false; demon.visible = false; demon.far = false; demon.next = 60
		for b in herd.all:
			if b is Wild and b.tame and Wild.WORK.has(b.chore) and b.able: b.owed += part * DAY
		save_t = 3
	await fade(0.0, 1.6)
	say("You slept until morning")
func is_night() -> bool: return clock < 0.21 or clock > 0.80
func count(k: String) -> int: return bag.get(k, 0)
func give(k: String, n: int, show := true) -> void:
	if n > 0 and not bag.has(k): fresh[k] = true
	bag[k] = count(k) + n
	if bag[k] <= 0: bag.erase(k)
	if n > 0 and show:
		if Kit.sorted_as(k, "raw"): last_got = k
		if k == "sand": magic.deed("glass", n)
		hud.gain(k, n); Kit.sfx("pick", -8); think_of(k)
	if hand == k and count(k) == 0: hand = ""
	if n > 0 and Kit.ITEMS[k][1] == "part": tip("part", "That would look good on your staff. Press C")
	if k == "wood" and n > 0: tip("build", "Your staff can build. Press B")
func say(t: String, s := 3.2) -> void: hud.say(t, s)
func staff_talk(kind: String, now := false) -> void: # feelings only. Nothing out here speaks
	if mood_t > 0 and not now: return
	mood_t = 40.0; idle_t = randf_range(150, 280)
	hud.mood = Kit.ENERGY[look.staff.energy][6][kind] % (look.staff.name if look.staff.name != "" else "Your staff"); hud.mood_t = 5.0
func open_wizard(first := false, page := "face") -> void:
	if fighting > 0: say("Not while something is hunting you"); return
	if magic.held: magic.set_down(false)
	if building: set_build(false)
	salon.visible = true; cine.current = true; salon.enter(first); salon.page = page; open("wizard")
func finish_wizard(first: bool) -> void:
	made = true; salon.visible = false; cine.h_offset = 0; cine.fov = 60; player.dress(); play(); staff_talk("hello", true)
	if first: say("Your spell went wrong. This is not Volcania", 6.0)
	else: tip("dressed", "Looking good")
	save_t = 3
func wave() -> void: # hello, to anybody at all
	if player.hi > 0.4 or grab or sites.riding != Sites.NONE: return
	player.wave(); Kit.sfx("cast", -16, 1.9); net.tell(["wave"])
	for b in herd.all: # your friends wave back, in their own way
		if b.tame and b.alive and b.position.distance_to(player.position) < 13.0 and b is Wild: b.cry(1.15, -3); magic.burst(b.mid() + Vector3(0, 0.5, 0), Color(1, 0.6, 0.7), 4, 1.2)
# ---------- you could make this now ----------
var ideas := [] # [what, its name, where]
var idea_t := 0.0
func think_of(k: String) -> void: # k just went into your satchel. Is it the last thing you needed?
	if not made or not mode in ["play", "wheel"] or ideas.size() > 2: return
	for s in Craft.ORDER:
		if Craft.about(s)[1].has(k) and not tips.has("can:" + s) and craft.has_for(s):
			tips["can:" + s] = true
			if not build.things.any(func(t): return t.kind == s): ideas.append([s, Craft.about(s)[0], "Press B, then 7"]); return
	for s in ["woodbench", "stonecutter", "hobbytable", "camerabench", "forge"]:
		if not build.things.any(func(t): return t.kind == s): continue
		for r in (craft.pages() if s == "woodbench" else craft.list(s)):
			var need: Dictionary = Craft.needs(r[2]) if r[2] is Array else r[2]
			if not need.has(k) or tips.has("can:" + r[0]) or r[2] is Array and Craft.big(r[2]) > craft.side: continue
			if not need.keys().all(func(q): return count(q) >= need[q]): continue
			tips["can:" + r[0]] = true
			if count(r[0]) == 0: ideas.append([r[0], Kit.ITEMS[r[0]][0], "At your " + Craft.about(s)[0]]); return
func tip(id: String, t: String) -> void:
	if tips.has(id): return
	tips[id] = true; hud.say(t, 6.0)
func struck(far: float) -> Node3D: # the nearest creature you are pointing at, if no wall is in the way
	var wall := aim(far, 1 | 2 | 4)
	var c := player.cam.global_position
	var best: Node3D = null
	var near := (c.distance_to(wall.position) if wall else far) + 0.6
	for f in foes():
		var d: float = c.distance_to(f.mid())
		if d - (f.SIZE[f.kind] if f is Beast else (f.fat if f is Fiend else 1.0)) < near and f.hit_by(player.cam, far): best = f; near = d
	return best
func foes() -> Array: return ([demon] if demon.alive else []) + ossify.targets() + net.rivals() + herd.all.filter(func(b): return b.alive and not b.tame and not b.jarred and b != mount)
# ---------- held, and riding ----------
func seize(b: Wild) -> void: # it has you
	if grab or mode == "dead" or sites.riding != Sites.NONE: return
	wheel_on = false; player.pull_off()
	if mount: climb_down()
	if mode != "play": play()
	if magic.held: magic.set_down(false)
	if building: set_build(false)
	player.climb = {}; grab = {"by": b, "out": 0.25, "t": 0.0, "bite": 1.0}; damage(6); Kit.sfx("squelch", 4, 0.7)
	hud.words = ""
func struggle() -> void: # every click, every time
	if not grab: return
	grab.out += 0.085; player.jab = 1.0; player.sway += Vector2(randf_range(-0.1, 0.1), randf_range(-0.1, 0.1)); Kit.sfx("whack", -4, randf_range(1.0, 1.5))
	var b: Wild = grab.by
	b.hp -= 1.5; b.flash = 0.12; magic.burst(b.mid(), Color(1, 0.6, 0.6), 2, 2)
	if b.hp <= 0: b.hurt(1)
	elif grab.out >= 1.0: wriggle_free(); magic.deed("fumble")
func wriggle_free(quiet_ := false) -> void:
	if not grab: return
	var b: Wild = grab.by
	grab = {}
	if is_instance_valid(b): b.let_you_go(player)
	player.fall = 0
	if not quiet_: Kit.sfx("spew", 2, 0.8); say("Out")
func held_tight(dt: float) -> void:
	if not is_instance_valid(grab.by) or not grab.by.alive: grab = {}; return
	grab.t += dt; grab.out = maxf(grab.out - dt * 0.15, 0.0); grab.bite -= dt; fighting = maxf(fighting, 3)
	if grab.bite <= 0: grab.bite = 1.0; damage(7 if grab.by.kind == "wiztrap" else 6)
func climb_on(b: Wild) -> void:
	if mount or grab or sites.riding != Sites.NONE: return
	broom.off()
	for f in net.friends.values(): if f.mount == b.nid: say("%s is riding that one" % f.called); return
	net.take_over(b)
	if magic.held: magic.set_down(false)
	if building: set_build(false)
	mount = b; b.kept = true; b.mood = "calm"; b.vel = Vector3.ZERO; b.push = Vector3.ZERO; b.aloft = false; b.head.rotation = Vector3.ZERO; player.climb = {}; b.cry(1.0); tip("elk", "Shift to run, Space to leap. E to climb down")
func climb_down(at := Vector3.INF) -> void: # to a side with room
	if not mount: return
	var b := mount
	mount = null; b.home = b.position; b.goal = b.position; b.rest = 25.0; b.think = 20.0; b.aloft = false; b.position.y = b.ground(b.position); save_t = minf(save_t, 6)
	if at != Vector3.INF: return
	for o in [Vector3(-1.4, 0, 0), Vector3(1.4, 0, 0), Vector3(0, 0, 1.9), Vector3(0, 0, -1.9)]:
		var q: Vector3 = b.position + b.basis * o
		if ray(b.position + Vector3(0, 1.2, 0), q + Vector3(0, 1.2, 0), 2 | 4) or absf(b.ground(q) - b.position.y) > 1.2: continue
		player.position = Vector3(q.x, b.ground(q) + 0.05, q.z); player.velocity = Vector3.ZERO; player.fall = 0; return
	player.velocity = Vector3.ZERO; player.fall = 0
func name_beast(b: Beast) -> void: naming = b; typed = b.called; open("name")
func done_naming() -> void:
	if not is_instance_valid(naming): play(); return
	naming.called = typed.strip_edges(); play(); say("%s it is" % naming.title()); naming.say("pretty"); save_t = 3
func fanfare(icon: String, col: String, a: String, b: String) -> void: hud.fanfare(icon, col, a, b)
func ray(a: Vector3, b: Vector3, mask: int) -> Dictionary:
	var q := PhysicsRayQueryParameters3D.create(a, b, mask)
	return world.get_world_3d().direct_space_state.intersect_ray(q)
func aim(far: float, mask: int) -> Dictionary:
	var c := player.cam.global_position
	return ray(c, c - player.cam.global_basis.z * far, mask)
func drop(k: String, p: Vector3) -> void:
	var s := Kit.sprite("i_" + k, 0.42)
	world.add_child(s); s.position = p
	drops.append({"k": k, "n": s, "v": Vector3(randf_range(-1.5, 1.5), 3, randf_range(-1.5, 1.5)), "t": 0.0}); net.new_drop(drops[-1])

func chop(d: Dictionary, dmg: float, at: Vector3) -> void:
	d.hp -= dmg; last_kind = d.k
	magic.burst(at, Color(0.8, 0.6, 0.4) if not d.k in Flora.STONY else Color(0.8, 0.8, 0.8), 5, 2.5); Kit.sfx("whack", 0, 1.0 if not d.k in Flora.STONY else 1.5)
	var m: Node3D = d.node.get_child(d.node.get_child_count() - 1)
	var tw := create_tween()
	tw.tween_property(m, "rotation:z", 0.05, 0.05); tw.tween_property(m, "rotation:z", 0.0, 0.12)
	herd.startle(d.p, 3.4)
	if d.hp > 0: return
	var g: Array = Nature.gives(d.k)
	if d.k in Flora.STONY: magic.deed("mold")
	else:
		magic.deed("split")
		d.why = (d.p - player.position) * Vector3(1, 0, 1); topple(d, d.why); Kit.sfx("fall")
	if d.k == "blueapple" and d.get("picked", -1.0) < 0:
		for i in 3: drop("blueapple", d.p + Vector3(randf_range(-1, 1), 2.4, randf_range(-1, 1)))
	for i in g[1]: drop(g[0] if g[0] != "beans" else ["coffeebean", "redbean", "blackbean"].pick_random(), d.p + Vector3(randf_range(-0.6, 0.6), 0.8 + 0.2 * i, randf_range(-0.6, 0.6)))
	nature.take(d, days)
func m_scale(d: Dictionary) -> Vector3: return Vector3.ONE * d.s
func topple(d: Dictionary, away: Vector3) -> void: # it comes down away from whoever cut it
	var m: Node3D = d.node.get_child(d.node.get_child_count() - 1)
	var f := Kit.show_mesh(m.mesh, world, d.p)
	f.scale = m.scale
	var ax := Vector3.UP.cross(away.normalized()).normalized() if away.length() > 0.01 else Vector3.RIGHT
	var t2 := f.create_tween()
	t2.tween_method(func(a: float) -> void: f.basis = Basis(ax, a).scaled(m_scale(d)), 0.0, 1.5, 1.05).set_ease(Tween.EASE_IN).set_trans(Tween.TRANS_QUAD)
	t2.tween_interval(0.5); t2.tween_callback(f.queue_free)
func harvest(d: Dictionary) -> void:
	last_kind = d.k
	if not d.k in Flora.STONY: magic.deed("furrow")
	if d.k == "blueapple":
		give("blueapple", 3); nature.pluck(d, days); tip("blue", "Something out there might like these"); return
	if d.k == "flowers":
		give(Hobby.bloom(d), 2); nature.take(d, days); tip("bloom", "Flowers in a glass jar make dye"); return
	var g: Array = Nature.gives(d.k)
	if d.k in ["tallgrass", "drygrass"]: g = ["fiber", 1]
	if g[0] == "beans": g = ["redbean", g[1]]
	if Kit.ITEMS.has(g[0]): give(g[0], g[1]) # some things only grow there to be pretty
	nature.take(d, days)
	match d.k:
		"pebble": magic.deed("lift")
		"glowcap": magic.deed("glow")
		"bush", "shadowbush": magic.deed("regrow")
	if d.k == "shadowbush": magic.deed("blink")
	if d.k == "moonbell": magic.deed("moonstep")

func damage(n: float) -> void:
	if mode == "dead" or mode == "wizard": return # nothing reaches you at the mirror
	if feel("backfire"): # whatever did it gets it back, and more
		var near := arts.foes(player.position + Vector3(0, 1, 0), 14.0)
		near.sort_custom(func(a, b): return a.mid().distance_to(player.position) < b.mid().distance_to(player.position))
		arts.auras.erase("backfire"); magic.burst(player.position + Vector3(0, 1.2, 0), Color(0.7, 0.6, 1), 26, 5); Kit.sfx("clack", 2, 1.6)
		if near: near[0].hurt(n * 1.5 + 6.0)
		return
	magic.deed("backfire")
	if arts.guard > 0: # the shell takes it
		var held_: float = minf(n, arts.guard)
		arts.guard -= held_; n -= held_; Kit.sfx("clack", 0, 0.8); magic.burst(player.position + Vector3(0, 1.1, 0), Color(1, 0.6, 0.4), 8, 3)
		if arts.guard <= 0: say("The shell breaks"); Kit.sfx("shatter", -4)
	if feel("thorns"):
		for f in arts.foes(player.position + Vector3(0, 0.8, 0), 2.6): f.hurt(14)
	if n <= 0: return
	if feel("hard"): n *= 0.5
	n *= 1.0 - minf(0.10 * hobby.rune("guard"), 0.6)
	if hobby.rune("thorn") > 0:
		for f in arts.foes(player.position + Vector3(0, 0.8, 0), 2.6): f.hurt(5.0 * hobby.rune("thorn"))
	staff_talk("hurt"); passing.blame(n); hp -= n; hurt = 1.0; fighting = 8.0; Kit.sfx("hurt")
	if mode == "cauldron": leave_pot()
	if mode in ["panel", "notes", "name", "store"] or mode in Hobby.MODES or net.on and mode in ["menu", "spells", "plans"]: play()
	if hp <= 0: die()
func die() -> void:
	mode = "dead"; grab = {}; climb_down(player.position); photo.up = false
	if magic.held: magic.set_down(false)
	passing.start()
func come_back() -> void:
	hp = 100; fighting = 0
	if not demon.far: demon.alive = false; demon.visible = false; demon.next = 40
	var out := ossify.thrown and ossify.on; var gate := ossify.global_transform * Vector3(0, 0.4, 74); ossify.thrown = false
	land_at(gate if out else (home_at() if home != Vector3.INF else Vector3(0, land.y(0, 0) + 0.2, 0)))
	cine.fov = 60; player.cam.current = true; player.staff.visible = true; play(); black = 0.0
	say("You wake up. Everything you carried is still here" if not out else "He had you thrown out. Everything you carried is still here")
func fade(to: float, s: float) -> void:
	var t := create_tween()
	t.tween_property(self, "black", to, s); await t.finished
func travel(p: Vector3) -> void:
	Kit.sfx("teleport"); magic.burst(player.position + Vector3(0, 1, 0), Color(0.5, 0.7, 1), 30, 4)
	await fade(1.0, 0.45)
	land_at(p + Vector3(0, 0.1, 0))
	await fade(0.0, 0.5)
func land_at(p: Vector3) -> void:
	grab = {}; climb_down(p); player.pull_off(); player.dash = {}; player.slam = -1.0
	player.climb = {}; player.velocity = Vector3.ZERO; player.position = p; player.breath = 1.0; roam.arrive(p); sites.arrive(p)
	if home_on and home != Vector3.INF and p.distance_to(home) < 40: player.position = home_at() + Vector3(0, 0.15, 0) # it floated a little since
func home_at() -> Vector3: # some homes drift
	if home_on and sites.plans.get(home_on[0], {}):
		var q: Dictionary = sites.plans[home_on[0]]
		home = (sites.up[home_on[0]].xf if sites.up.has(home_on[0]) else sites.float_at({"cell": home_on[0], "q": q})) * home_on[1]
	return home

func check_safe() -> void: # solid walls all the way round, and something overhead
	var e := player.position + Vector3(0, 1.3, 0)
	var walls := 0
	for i in 20:
		var a := TAU * i / 20.0
		if ray(e, e + Vector3(cos(a), 0, sin(a)) * 22.0, 4 | 8): walls += 1
	var roof := 0
	for o in [Vector3.ZERO, Vector3(0.7, 0, 0.7), Vector3(-0.7, 0, 0.7), Vector3(0.7, 0, -0.7), Vector3(-0.7, 0, -0.7)]:
		if ray(e, e + o + Vector3(0, 16, 0), 4): roof += 1
	safe = walls >= 19 and roof >= 4 and not ossify.inside() # his house is nobody's shelter
	if safe: magic.deed("home")

# ---------- cauldron ----------
func open_pot(t: Dictionary) -> void:
	open("cauldron")
	brew_spot = t; pot = []; brew = 0; brew_note = "Pick two things to throw in"; hud.hunt = ""
	brewer = Brew.new(); brewer.main = self; t.node.add_child(brewer)
	var from := player.cam.global_transform
	var side: Vector3 = ((player.position - t.p) * Vector3(1, 0, 1)).normalized() if player.position.distance_to(t.p) > 0.1 else Vector3.BACK
	cine.global_transform = from; cine.current = true; player.staff.visible = false
	var to := Transform3D(Basis(), t.p + Vector3(0, 2.05, 0) + side * 1.5).looking_at(t.p + Vector3(0, 0.88, 0), Vector3.UP)
	var back: Transform3D = t.node.global_transform.affine_inverse()
	brew_view = [back * from, back * to, 0.0]
func watch_pot(dt: float) -> void: # some cauldrons stand on boats, so the view rides with this one
	if not is_instance_valid(brew_spot.get("node")): leave_pot(); return
	brew_view[2] = minf(brew_view[2] + dt / 0.5, 1.0)
	cine.global_transform = brew_spot.node.global_transform * (brew_view[0] as Transform3D).interpolate_with(brew_view[1], 0.5 - cos(brew_view[2] * PI) * 0.5)
	cine.global_position += cine.global_basis * (brewer.shake() + Vector3(0, 0, -0.22 * brewer.heat)); cine.fov = brewer.zoom()
	var s := frame.material
	s.set_shader_parameter("brew", clampf(brew_view[2] * 0.35 + brewer.heat * 0.75, 0, 1)); s.set_shader_parameter("brew_tint", brewer.colour().lightened(0.15)); s.set_shader_parameter("wave", brewer.wave); s.set_shader_parameter("flash", brewer.flash * 0.7)
	var q := cine.unproject_position(brewer.soup.global_position) / Vector2(view.size)
	s.set_shader_parameter("brew_at", q)
func pair(a: String, b: String) -> String: return a + "+" + b if a < b else b + "+" + a
func toss(k: String) -> void:
	if brew > 0 or pot.size() >= 2 or count(k) < 1: return
	give(k, -1); pot.append(k)
	var s := Kit.sprite("i_" + k, 0.36)
	var pot_: Node3D = brew_spot.node # everything here is measured from the cauldron, wherever it drifts
	pot_.add_child(s)
	var off := Vector3(-0.12 if pot.size() == 1 else 0.14, 0, 0.05)
	var top := Vector3(0, 0.75, 0) + off
	s.global_position = cine.global_position - cine.global_basis.z * 0.9 - cine.global_basis.y * 0.3 - cine.global_basis.x * 0.7
	var t := s.create_tween()
	var it: WeakRef = weakref(brewer)
	t.tween_property(s, "position", top + Vector3(0, 0.75, 0), 0.22).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_QUAD); t.tween_property(s, "position", top, 0.16).set_ease(Tween.EASE_IN).set_trans(Tween.TRANS_QUAD)
	t.tween_callback(func() -> void:
		s.queue_free(); Kit.sfx("splash")
		if it.get_ref(): it.get_ref().fed(k, off))
	brew_note = Kit.ITEMS[k][0] + " and..." if pot.size() == 1 else ""
	if pot.size() == 2:
		var i := Kit.recipe(pot[0], pot[1])
		brew_long = (0.95 if found.has(i) else 2.1) if last_pair != [pot[0], pot[1]] or not found.has(i) else 0.6 # the first time is worth waiting for
		brew = brew_long; last_pair = [pot[0], pot[1]]; Kit.sfx("bubble", -6)
		Kit.sfx("boil", -5, 2.1 / brew_long)
func again() -> void: # the same two once more
	if brew > 0 or not pot.is_empty() or last_pair.is_empty(): return
	var a: String = last_pair[0]
	var b: String = last_pair[1]
	if count(a) < (2 if a == b else 1) or count(b) < 1: brew_note = "You have run out"; Kit.sfx("nope", -8); return
	toss(a); toss(b)
func finish_brew() -> void:
	var a := pot[0]
	var b := pot[1]
	pot = []; brew = 0
	var i := Kit.recipe(a, b)
	var where := Craft.home_of(Kit.RECIPES[i][2]) if i >= 0 else ""
	if where != "":
		give(a, 1, false); give(b, 1, false); brew_note = "Nothing magic about that. Try a " + Craft.STATIONS[where][0]; last_pair = []; tip("station", "Build stations in building mode (B), number 7. Right click changes which one")
		brewer.refuse([a, b]); Kit.sfx("burp"); return
	if i < 0:
		give(a, 1, false); give(b, 1, false); brew_note = "It spits both back out"; tried[pair(a, b)] = true; last_pair = []
		brewer.refuse([a, b]); Kit.sfx("burp"); return
	var r: Array = Kit.RECIPES[i]
	var first := not found.has(i)
	give(r[2], r[3], false); brewer.burst(r[2], first); Kit.sfx("reveal" if first else "spew", 0, 1.0 if first else 1.15)
	brew_note = "%s x%d" % [Kit.ITEMS[r[2]][0], r[3]]
	brewer.card = {"k": r[2], "n": r[3], "first": first}
	if first:
		found.append(i)
func leave_pot() -> void: play()
func tidy_pot() -> void:
	mode = ""
	for k in pot: give(k, 1, false)
	pot = []; brew = 0; last_pair = []; cine.fov = 60; player.staff.visible = true
	if is_instance_valid(brewer): brewer.queue_free()
	for q in [["brew", 0.0], ["wave", 2.0], ["flash", 0.0]]: frame.material.set_shader_parameter(q[0], q[1])

# ---------- using what you hold ----------
func use_item(alt: bool) -> void:
	if hand == "camera": photo.use(alt); return
	if yard.use(alt) or hoard.use(hand, alt): return
	if hand == "broom" and alt: broom.hop(true); return
	if alt and hand in Craft.BOWS: craft.next_ammo(); return
	if alt: hand = ""; sel = -1; return
	var k := hand
	match Kit.ITEMS[k][1]:
		"eat":
			var f: Array = Kit.FOOD[k]
			hp = minf(hp + f[0], 100); Kit.sfx("pick", -4, 0.6)
			if f[1] != "": boost = f[1]; boost_t = f[2]
			give(k, -1); say(f[3])
		"place": put(k)
		"throw":
			give(k, -1, false)
			if k == "beastjar": pals.fling()
			else: arts.fling(k)
		"tool", "dye", "carve": hobby.use(k)
		"paint":
			var h := aim(12, 4)
			if h and h.collider.has_meta("piece"):
				var p: Dictionary = h.collider.get_meta("piece")
				build.remember({k: 1}); p.tint = Kit.PAINT[k]
				build.draw_piece(p); give(k, -1); Kit.sfx("splash", -4)
			else: say("Aim at something you built")
func spot_for() -> Dictionary:
	var h := aim(9, 1 | 4)
	if not h or h.normal.y < 0.6 or h.collider.has_meta("temp"): return {}
	var s := {"p": h.position, "rot": player.yaw + turn, "o": h.collider}
	if not Build.SOLID.has(hand): return s
	var back: Vector3 = player.position - h.position # if it would stand in a wall or another thing, slide it out towards you
	back.y = 0; back = back.normalized()
	for i in 8:
		if room_for(hand, h.position + back * i * 0.1, s.rot): s.p = h.position + back * i * 0.1; return s
	s.full = true
	return s
func room_for(k: String, p: Vector3, turned: float) -> bool:
	var size: Vector3 = Build.SOLID[k]
	if Build.BACK.has(k): size.y = Build.BACK[k][0].y + Build.BACK[k][1].y / 2
	if size.y < 0.15: return true # rugs go under anything
	var q := PhysicsShapeQueryParameters3D.new()
	q.shape = BoxShape3D.new(); q.shape.size = Vector3(maxf(size.x - 0.08, 0.05), maxf(size.y - 0.22, 0.05), maxf(size.z - 0.08, 0.05))
	q.transform = Transform3D(Basis(Vector3.UP, turned), p + Vector3(0, 0.18 + q.shape.size.y / 2, 0)); q.collision_mask = 2 | 4
	return world.get_world_3d().direct_space_state.intersect_shape(q, 1).is_empty()
func spot_for_kind(k: String) -> Dictionary: # as if you were holding one
	var was := hand
	hand = k
	var s := spot_for()
	hand = was
	return s
func spot_free(k: String) -> bool:
	var s := spot_for_kind(k)
	return not s.is_empty() and not s.has("full")
func pick_seed(first := "") -> String: # what would you plant?
	if Wares.CROPS.has(hand): return hand
	if first != "" and count(first) > 0: return first
	for k in bag:
		if Wares.CROPS.has(k): return k
	return ""
func plant(t: Dictionary, k: String) -> void:
	give(k, -1, false); t.crop = k; t.g = 0.0; t.wet = maxf(t.wet, 0.4); seed_ = k; build.fill_plot(t); magic.burst(t.node.global_position + Vector3(0, 0.3, 0), Color(0.5, 0.36, 0.22), 6, 1.5); Kit.sfx("mold", -8, 1.5)
func reap(t: Dictionary) -> void:
	var k: String = t.crop
	give(k, Wares.CROPS[k][2]); t.crop = ""; t.g = 0.0; build.fill_plot(t); magic.burst(t.node.global_position + Vector3(0, 0.5, 0), Color(0.6, 1, 0.5), 12, 2.5)
func put(k: String) -> void:
	var s := spot_for()
	if not s: say("Aim at the ground or a floor"); return
	if s.has("full"): say("Something is in the way"); return
	if Craft.STATIONS.has(k):
		if not craft.afford(k): say("That needs " + craft.price(k)); return
		for i in Craft.STATIONS[k][1]: give(i, -Craft.STATIONS[k][1][i], false)
	var cost: int = {"hearth": 8, "cauldron": 5}.get(k, 0)
	if cost and count("stone") < cost: say("That needs %d stone" % cost); return
	if cost: give("stone", -cost, false)
	elif not Craft.STATIONS.has(k): give(k, -1)
	var t := build.add_thing(k, s.p, s.rot)
	t.up = s.p.y > land.y(s.p.x, s.p.z) + 0.04
	sites.moor(t, s.o); herd.startle(s.p, 1.6)
	Kit.sfx("wall", -3, 0.8)
	if k == "telescope": tip("scope", "Press E on it at night, under open sky")
	if k in Hobby.KNACKS and count(k) == 0: tip("knack", "Old things make a house a home. You heal faster under a roof with them around")
	if k == "trunk": tip("trunk", "Walk up to it and press E to put things away")
	if k == "jarshelf": tip("jars", "Eight jars. Press E to fill them")
	if k == "hearth" and not t.has("on"): await get_tree().physics_frame; build.chimney(t)
	if k == "plot": tip("plot", "Press E on it to plant something you carry")
	if k == "scarebeast": tip("scare", "Fierce beasts and goblins will not come near it")
	if k == "cauldron": tip("pot2", "Walk up to it and press E")

# ---------- input ----------
func set_build(on: bool) -> void:
	building = on; hand = ""; hud.words = ""
	if not on:
		build.knobs.clear(); build.hot = -1
		if build.drawing: build.end_wall()
	Kit.sfx("click")
	if on: tip("b2", "Hold the left button and draw your walls. Meet where you started")
func choose(i: int) -> void:
	hand = ""
	if building:
		if build.drawing or build.knob or build.roofing: return
		if i == 8:
			build.pick = (build.pick + 1) % 4; say("Building with " + build.mats[build.pick]); hud.show_.pics.clear(); hud.show_.meshes.clear()
		else: tool = i
	elif sel == i: sel = -1
	else: take_slot(i)
	Kit.sfx("click")
func take_slot(i: int) -> void: # a spell, or something from your satchel
	sel = i; hand = ""
	if not slots[i].begins_with("i:"): return
	var k: String = slots[i].substr(2)
	if count(k) > 0: hand = k
	else: say("You have no %s left" % Kit.ITEMS[k][0].to_lower())
func _input(e: InputEvent) -> void:
	if e is InputEventMouseMotion:
		if mode == "play" and (quiet or Input.mouse_mode == Input.MOUSE_MODE_CAPTURED):
			var d: Vector2 = e.relative * 0.0024 * sense
			if build.roofing: build.roofing.pitch = clampf(build.roofing.pitch - e.relative.y * 0.012, 0.2, 7.0)
			elif wheel_on or pals.wheel: wheel_at = (wheel_at + e.relative * 1.3).limit_length(310)
			else: player.look(d)
		elif mode == "notes": notes.motion(e.position)
		elif mode == "wizard": salon.motion(e.position, e.relative)
		elif mode in Hobby.MODES: hobby.motion(e.position, e.relative)
	elif e is InputEventMouseButton: mouse(e)
	elif e is InputEventKey and e.pressed: key(e)
	elif e is InputEventKey and e.keycode == KEY_F and wheel_on: close_wheel()
	elif e is InputEventKey and e.keycode == KEY_T and pals and pals.wheel: pals.close_wheel()
func close_wheel() -> void: # let go of F, and what you were pointing at is in your hand
	wheel_on = false
	if hud.wheel_pick == "": return
	var i: int = slots.find(hud.wheel_pick)
	if i < 0:
		i = sel if sel >= 0 else maxi(slots.find(""), 0)
		slots[i] = hud.wheel_pick
	sel = i; hand = ""; Kit.sfx("click", 0, 1.3)
func mouse(e: InputEventMouseButton) -> void:
	if mode == "dead":
		if e.pressed and e.button_index == MOUSE_BUTTON_LEFT: passing.wake()
		return
	if wheel_on:
		if e.pressed and e.button_index == MOUSE_BUTTON_LEFT: close_wheel()
		return
	if mode == "play" and pals.wheel:
		if e.pressed and e.button_index == MOUSE_BUTTON_LEFT: pals.close_wheel()
		elif e.pressed and e.button_index == MOUSE_BUTTON_RIGHT: pals.right_click()
		return
	if mode != "play":
		if e.button_index == MOUSE_BUTTON_LEFT:
			if e.pressed:
				if hud.press(e.position): return
				if mode == "notes": notes.press(e.position, true)
				elif mode == "wizard" and not salon.panel(hud).has_point(e.position): salon.grab(e.position)
			else:
				hud.release(e.position)
				if mode == "wizard": salon.let_go()
				if mode == "notes": notes.press(e.position, false)
		elif e.button_index == MOUSE_BUTTON_RIGHT and e.pressed: hud.right(e.position)
		elif mode in ["panel", "store", "cauldron", "spells", "notes"] and e.pressed and e.button_index in [MOUSE_BUTTON_WHEEL_UP, MOUSE_BUTTON_WHEEL_DOWN]: hud.wheel(e.position, -1 if e.button_index == MOUSE_BUTTON_WHEEL_UP else 1)
		elif mode in Hobby.MODES and e.pressed and e.button_index in [MOUSE_BUTTON_WHEEL_UP, MOUSE_BUTTON_WHEEL_DOWN]: hobby.wheel(e.button_index == MOUSE_BUTTON_WHEEL_UP)
		elif mode == "wizard" and e.pressed and e.button_index in [MOUSE_BUTTON_WHEEL_UP, MOUSE_BUTTON_WHEEL_DOWN]: salon.wheel(e.button_index == MOUSE_BUTTON_WHEEL_UP)
		return
	if Input.mouse_mode != Input.MOUSE_MODE_CAPTURED and not robot and not quiet: Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
	var up := e.button_index == MOUSE_BUTTON_WHEEL_UP
	if (up or e.button_index == MOUSE_BUTTON_WHEEL_DOWN) and e.pressed:
		if photo.up: photo.wheel(up)
		elif build.knob: build.knob.far = clampf(build.knob.far + (0.35 if up else -0.35), 1.5, 18)
		elif magic.held or hand != "" and Kit.ITEMS[hand][1] == "place" and (sel < 0 or Input.is_key_pressed(KEY_SHIFT)) or building and tool in [5, 6]: turn += 0.26 if up else -0.26
		elif building: tool = posmod(tool + (-1 if up else 1), 8); Kit.sfx("click", -8)
		else: take_slot(posmod(sel + (-1 if up else 1), 9)); Kit.sfx("click", -8)
		return
	if e.button_index == MOUSE_BUTTON_LEFT: act(e.pressed, false)
	elif e.button_index == MOUSE_BUTTON_RIGHT: act(e.pressed, true)

func act(down: bool, alt: bool) -> void:
	if grab:
		if down: struggle()
		return
	if building and hand == "":
		if alt:
			if down and build.knob: build.let_go(true)
			elif down and build.drawing: build.drawing = false; build.clear_ghosts()
			elif down and build.roofing: build.roofing = {}; build.clear_ghosts()
			elif down and tool == 6: station = (station + 1) % Craft.ORDER.size(); Kit.sfx("click")
			return
		var h := aim(18, 1 | 4)
		match Build.TOOLS[tool][0]:
			"wall":
				if down and h and h.collider.has_meta("temp"): say("That will be gone soon. Build on something that stays")
				elif down and h and sites.afloat(h.collider): say("Walls would never stay straight out here")
				elif down and h:
					if count(build.mats[build.pick]) < 1: say("You need %s. Hit a %s with your staff" % [build.mats[build.pick], "tree" if build.pick == 0 else "boulder"] if build.pick < 2 else ("You need brick. A Stonecutter makes it" if build.pick == 2 else "You need steel. A Forge makes it"))
					else: build.start_wall(h.position)
				elif not down and build.drawing: build.end_wall()
			"pull":
				if down: build.grab(player.cam)
				elif build.knob: build.let_go()
			"roof":
				if down and h: build.start_roof(h.position)
				elif not down and build.roofing: build.end_roof()
			"door", "window":
				if down and h: build.open_wall(h.collider.get_meta("piece") if h.collider.has_meta("piece") else {}, h.position, Build.TOOLS[tool][0])
			"hearth", "cauldron":
				if down: put(Build.TOOLS[tool][0] if tool != 6 else Craft.ORDER[station])
			"remove":
				if down: build.take_down(h)
		return
	if yard.k != "":
		if alt and down: yard.cancel()
		elif not alt and not down: yard.finish()
		return
	if not down: return
	if hand != "": use_item(alt)
	elif magic.held and slot_spell() != "ember": magic.set_down(alt)
	elif slot_spell() != "": magic.cast(slot_spell(), alt, true)
	else: bonk()
func slot_spell() -> String: return slots[sel] if sel >= 0 and not slots[sel].begins_with("i:") else ""
func bonk() -> void: # just a stick, for now
	if whack > 0 or grab: return
	whack = 0.42; player.jab = 1.0
	var who := struck(3.4)
	var h := aim(3.6, 2 | 4)
	if who: who.hurt(6)
	elif h and h.collider.has_meta("prop"): chop(h.collider.get_meta("prop"), 1, h.position)
	elif h and h.collider.has_meta("piece"): yard.trim(h.collider.get_meta("piece"))

func key(e: InputEventKey) -> void:
	if net.key(e): return
	if mode == "dead":
		if e.keycode in [KEY_E, KEY_SPACE, KEY_ENTER]: passing.wake()
		return
	if mode == "notes" and notes.key(e): return
	if mode == "map" and inkmap.key(e): return
	if mode == "wizard": salon.key(e); return
	if mode == "name":
		if e.keycode in [KEY_ENTER, KEY_KP_ENTER, KEY_ESCAPE]: done_naming()
		elif e.keycode == KEY_BACKSPACE: typed = typed.left(-1)
		elif e.unicode >= 32 and typed.length() < 18: typed += char(e.unicode)
		return
	if mode in ["panel", "cauldron", "notes"] and hud.typing:
		if mode == "cauldron" and e.keycode in [KEY_ENTER, KEY_KP_ENTER] and hud.shelf_list: toss(hud.shelf_list[0]); hud.hunt = ""; hud.typing = false
		elif e.keycode in [KEY_ENTER, KEY_KP_ENTER, KEY_ESCAPE, KEY_TAB]: hud.typing = false
		elif e.keycode == KEY_BACKSPACE: hud.hunt = hud.hunt.left(-1)
		elif e.unicode >= 32 and hud.hunt.length() < 16: hud.hunt += char(e.unicode)
		return
	if e.echo: return
	var k := e.keycode
	if net.on and mode == "play" and k == KEY_J and not wheel_on: net.toggle_fight(); return
	if net.on and mode == "play" and k in [KEY_ENTER, KEY_KP_ENTER] and not wheel_on and not pals.wheel: net.talk = ""; open("talk"); return
	if mode in Hobby.MODES and not (mode == "album" and k in [KEY_TAB, KEY_I, KEY_V, KEY_B, KEY_N, KEY_C]): hobby.key(k); return
	if mode in ["panel", "spells"] and k >= KEY_1 and k <= KEY_9: hud.assign(k - KEY_1); return
	if mode == "plans" and k >= KEY_1 and k <= KEY_9: # straight to that tool
		if k == KEY_9: build.pick = (build.pick + 1) % 4; hud.show_.pics.clear(); hud.show_.meshes.clear()
		else: hud.start_with(k - KEY_1)
		return
	if mode in ["panel", "spells", "plans", "menu", "album"] and k in [KEY_TAB, KEY_I, KEY_V, KEY_B, KEY_N, KEY_C, KEY_P]: # from any page to any other
		var to: String = {KEY_TAB: "panel", KEY_I: "panel", KEY_V: "spells", KEY_B: "plans", KEY_N: "notes"}.get(k, "")
		if mode == "plans" and k == KEY_B: hud.start_with(tool) # B again: get on with it
		elif to == mode: play()
		elif to != "": open(to)
		elif k == KEY_C: play(); open_wizard()
		else: photo.open_album()
		return
	if mode in ["panel", "notes", "cauldron", "menu", "store", "spells", "plans"]:
		if k == KEY_ESCAPE or (mode == "store" and k in [KEY_E, KEY_TAB, KEY_I]) or (mode == "panel" and k in [KEY_TAB, KEY_I]) or (mode == "notes" and k == KEY_N) or (mode == "cauldron" and k == KEY_E):
			if mode == "cauldron": leave_pot()
			else: play()
		elif mode == "cauldron" and k == KEY_SPACE: again()
		elif mode == "notes" and k == KEY_LEFT: notes.flip(-1)
		elif mode == "notes" and k == KEY_RIGHT: notes.flip(1)
		return
	if mode != "play": return
	if grab: # hands full
		if k in [KEY_SPACE, KEY_E]: struggle()
		elif k == KEY_ESCAPE: open("menu")
		return
	if pals.wheel:
		if k == KEY_ESCAPE: pals.wheel = false
		return
	if wheel_on:
		if k >= KEY_1 and k <= KEY_9 and hud.wheel_pick != "": sel = k - KEY_1; slots[sel] = hud.wheel_pick; hand = ""; wheel_on = false; Kit.sfx("click")
		elif k == KEY_ESCAPE: wheel_on = false
		return
	if k >= KEY_1 and k <= KEY_9: choose(k - KEY_1); return
	match k:
		KEY_H: wave()
		KEY_X: if not broom.riding: player.sit_low(not player.duck)
		KEY_F:
			if building: say("Put the building tools away first (B)")
			elif magic.known.is_empty(): say("You know no spells yet")
			else: wheel_on = true; wheel_at = Vector2.ZERO; hud.wheel_pick = ""; Kit.sfx("click")
		KEY_ESCAPE:
			if hand != "": hand = ""
			elif building: set_build(false)
			else: open("menu")
		KEY_TAB, KEY_I: open("plans" if building else "panel")
		KEY_V: open("spells")
		KEY_N: open("notes")
		KEY_M:
			if inkmap.have(): inkmap.open()
			else: say("You have no map yet. The Hobby Table makes one, from reeds and berries")
		KEY_C: open_wizard()
		KEY_G: open("carve")
		KEY_P: photo.open_album()
		KEY_B:
			if building: set_build(false)
			else: open("plans")
		KEY_Q: hand = ""; sel = -1; Kit.sfx("click")
		KEY_Z:
			if building: build.go_back()
			else: pals.quick()
		KEY_T:
			if building: say("Put the building tools away first (B)")
			else: pals.open_wheel()
		KEY_E: interact()
		KEY_R:
			if target and target.what in ["hawk", "beast", "pal"] and target.d.tame: name_beast(target.d)
func interact() -> void:
	if not target: return
	match target.what:
		"pal": pals.use(target.d)
		"bowl": ossify.call_back()
		"prop":
			if target.d.k == "moonbell" and not is_night(): say("It is shut tight. Maybe at night"); return
			harvest(target.d)
		"hawk":
			if not net.yours(target.d): say("It only listens to %s" % net.called(target.d.owner_)); return
			net.take_over(target.d)
			if target.d.tame: target.d.order()
			elif count("blueapple") > 0: target.d.feed()
			else: say("It looks you over for something blue")
		"beast":
			if not net.yours(target.d): say("It only listens to %s" % net.called(target.d.owner_)); return
			if target.d.kind != "elk": net.take_over(target.d)
			target.d.use()
		"down": climb_down()
		"offbroom": broom.land()
		"gold": lucky.take()
		"touch": hobby.touch(target.d)
		"yard": yard.touch(target.d, target)
		"dig", "hoard": hoard.use_it(target)
		"beacon": hoard.light(target.d)
		"friend": net.use(target.d)
		"station": craft.open_at(target.d)
		"photo": photo.open_album(target.d.pic)
		"door": build.toggle(target.d)
		"box": open_store({"name": Kit.ITEMS[target.d.kind][0], "box": target.d.box, "lid": target.d.get("lid"), "shelf": target.d.kind == "jarshelf"}.merged({"thing": target.d} if target.d.kind == "jarshelf" else {}))
		"gate", "chest", "bit", "ladder", "board", "helm", "leave": sites.use(target)
		"pot": open_pot(target.d)
		"sleep": sleep()
		"plot":
			if target.d.crop == "":
				var k := pick_seed(seed_)
				if k == "": say("Berries, mushrooms, beans, reeds and moonbells all grow here"); return
				plant(target.d, k); magic.deed("sow")
			elif target.d.g >= 1.0: reap(target.d)
			else: say("Not ready yet" + (". It would grow faster wet" if target.d.wet <= 0 else ""))
		"fire": magic.deed("ember"); say("It does not hurt. It hums")
		"ruin": say("It will not open"); Kit.sfx("whack", -4, 0.5)
func seek() -> void: # what would E do right now?
	target = {}
	if player.climb or grab: return
	if mount: target = {"what": "down", "say": "Climb down"}; return
	if broom.riding: target = {"what": "offbroom", "say": "Keep flying" if broom.landing else "Land"}; return
	if lucky.close(): target = {"what": "gold", "say": "Take the gold"}; return
	var c := player.cam.global_position
	var f := -player.cam.global_basis.z
	var h := aim(3.4, 2 | 4 | 32)
	if net.on: target = net.seek(c, f)
	if target: return
	if h and h.collider.has_meta("thing") and h.collider.get_meta("thing").has("box") and sites.riding == Sites.NONE: target = {"what": "box", "d": h.collider.get_meta("thing"), "say": "Open " + Kit.ITEMS[h.collider.get_meta("thing").kind][0].to_lower()}; return
	target = ossify.seek(c, f)
	if target: return
	target = hoard.seek_light()
	if target: return
	target = sites.seek(c, f, h)
	if target: return
	target = hoard.seek()
	if target: return
	target = yard.seek(h)
	if target: return
	if h and h.collider.has_meta("thing"):
		var t: Dictionary = h.collider.get_meta("thing")
		if t.kind in ["bed", "furbed", "grandbed"] and can_sleep(): target = {"what": "sleep", "d": t, "say": "Sleep until morning"}; return
		if Craft.STATIONS.has(t.kind): target = {"what": "station", "d": t, "say": "Use the " + Craft.STATIONS[t.kind][0].to_lower()}; return
		if t.has("pic"): target = {"what": "photo", "d": t, "say": "Look closer"}; return
		if Hobby.TOUCH.has(t.kind): target = {"what": "touch", "d": t, "say": Hobby.TOUCH[t.kind]}; return
		if t.kind == "plot":
			var k := pick_seed(seed_) if t.crop == "" else ""
			target = {"what": "plot", "d": t, "say": ("Plant " + Kit.ITEMS[k][0].to_lower() if k != "" else "Look at the garden bed") if t.crop == "" else (("Pick " if t.g >= 1.0 else "Growing: ") + Kit.ITEMS[t.crop][0].to_lower() + ("" if t.g >= 1.0 else "  %d%%" % int(t.g * 100)))}; return
	if h and h.collider.has_meta("thing") and h.collider.get_meta("thing").kind == "cauldron": target = {"what": "pot", "d": h.collider.get_meta("thing"), "say": "Use cauldron"}; return
	if h and h.collider.has_meta("piece") and h.collider.get_meta("piece").kind == "door": target = {"what": "door", "d": h.collider.get_meta("piece"), "say": "Close" if h.collider.get_meta("piece").open else "Open"}; return
	target = pals.seek(c, f)
	if target: return
	var close := 9.0
	for b in herd.all:
		if not b is Wild or b.uid != "" or b.jarred or b.down > 0 or b.position.distance_to(player.position) > (4.6 if b.kind == "elk" else 3.4): continue
		var to: Vector3 = b.mid() - c
		var off := to.cross(f).length()
		if to.dot(f) <= 0 or off > (1.15 if b.kind == "elk" else 0.6) or off > close: continue
		var words: String = b.prompt()
		if words != "": close = off; target = {"what": "beast", "d": b, "say": words}
	if target: return
	for b in herd.all:
		if b.kind != "goohawk" or not b.alive or b.uid != "" or b.jarred or b.down > 0 or b.global_position.distance_to(player.position) > 3.8: continue
		var to: Vector3 = b.mid() - c
		if to.dot(f) > 0 and to.cross(f).length() < 0.55: target = {"what": "hawk", "d": b, "say": ("Come with me   (R: name)" if b.stay else "Stay here   (R: name)") if b.tame else ("Give a blueapple" if count("blueapple") > 0 else "Look at the Goohawk")}; return
	var best := 0.75
	for d in nature.near(player.position, 3.6):
		if d.gone >= 0 or Nature.label(d.k) == "": continue
		if d.get("picked", -1.0) >= 0: continue
		var to: Vector3 = d.p + Vector3(0, 0.25, 0) - c
		var off := to.cross(f).length() if to.dot(f) > 0 else 9.0
		if d.k == "blueapple": off = 0.2 + (to * Vector3(1, 0, 1)).cross((f * Vector3(1, 0, 1)).normalized()).length() * 0.6 if to.dot(f) > 0 or f.y > 0.6 else 9.0 # look anywhere up the tree
		if off < best: best = off; target = {"what": "prop", "d": d, "say": Nature.label(d.k)}
	if target: return
	if nature.fire_at.distance_to(player.position) < 3.0 and not magic.known.has("ember"): target = {"what": "fire", "say": "Touch the strange fire"}
	elif nature.ruin_door.distance_to(player.position) < 2.6: target = {"what": "ruin", "say": "Open"}

# ---------- every frame ----------
func _process(dt: float) -> void:
	if not world: return
	if not stopped():
		time_on(dt / DAY)
		if skip >= 0: # a spell is turning the sky
			var left := fposmod(skip - clock, 1.0)
			time_on(minf(left, dt * 0.14))
			if left <= dt * 0.14: skip = -1.0
	if view.get_camera_3d():
		roam.step(player.position if mode != "title" else Vector3.ZERO); sites.step(player.position if mode != "title" else Vector3.ZERO); hoard.step(dt)
	light(dt)
	if mode == "title":
		var a := Time.get_ticks_msec() / 24000.0
		cine.position = Vector3(cos(a) * 17, maxf(land.y(cos(a) * 17, sin(a) * 17), 2) + 4.0, sin(a) * 17)
		cine.look_at(Vector3(cos(a + 2.2) * 40, 8, sin(a + 2.2) * 40))
	elif not stopped(): live(dt)
	sky.global_position = view.get_camera_3d().global_position if view.get_camera_3d() else Vector3.ZERO
	hurt = move_toward(hurt, 0.0, dt * 1.2); passing.step(dt)
	frame.material.set_shader_parameter("gone", smoothstep(0.0, 1.6, passing.t) if mode == "dead" else 0.0)
	frame.material.set_shader_parameter("hurt", maxf(hurt, clampf((35 - hp) / 60, 0, 0.6)) * (1.0 if mode != "dead" else maxf(1.0 - passing.t, 0.0))); frame.material.set_shader_parameter("dark", maxf(black, 0.3 if grab else 0.0))
	hud.queue_redraw()
	if notes.visible: notes.queue_redraw()

func kindle(d: Dictionary) -> void: blaze.light(d)
func perils(dt: float) -> void: # lava, quicksand and thorns
	sting = maxf(sting - dt, 0)
	var p := player.position
	var up := p.y - land.y(p.x, p.z)
	var in_: Dictionary = nature.pool_at(p) if up < 0.6 and mode != "dead" and not mount and not grab and sites.riding == Sites.NONE else {}
	if in_ and in_.k == "quicksand" and not feel("float") and not feel("wing"):
		if player.sunk == 0: say("Quicksand. Jump, and keep jumping"); Kit.sfx("squelch", -4, 0.7)
		player.sunk = minf(player.sunk + dt * 0.17, 1.0)
		if player.sunk >= 1.0 and sting <= 0: sting = 1.0; damage(12); Kit.sfx("bubble", -4, 0.7)
	else:
		player.sunk = move_toward(player.sunk, 0.0, dt * 1.2)
		if in_ and in_.k == "lavapool" and sting <= 0:
			sting = 0.6; damage(14); Kit.sfx("ember", 0, 0.8); Kit.sfx("hiss", -4); magic.burst(p + Vector3(0, 0.3, 0), Color(1, 0.5, 0.15), 14, 4.0, "spark", 0.2); player.velocity.y = 6.5; player.position.y += 0.08; say("Lava. Get off")
	if (land.lava(p.x, p.z) and up < 0.5 or sites.burns(p)) and sting <= 0 and mode != "dead" and not grab and not feel("wing"):
		sting = 0.6; damage(16); Kit.sfx("ember", 0, 0.8); Kit.sfx("hiss", -4); magic.burst(p + Vector3(0, 0.3, 0), Color(1, 0.5, 0.15), 14, 4.0, "spark", 0.2); player.velocity.y = 7.0; player.position.y += 0.08; say("Lava. Get off")
	if sting <= 0 and up < 2.6 and mode != "dead":
		for d in nature.near(p, 1.6):
			if d.gone < 0 and Sprouts.SPINY.has(d.k) and Vector2(d.p.x - p.x, d.p.z - p.z).length() < Sprouts.SPINY[d.k] * d.s + 0.2:
				var off: Vector3 = ((p - d.p) * Vector3(1, 0, 1)).normalized()
				sting = 0.9; damage(4); player.velocity += off * 6.0; Kit.sfx("hurt", -6, 1.3); say("Ow. Spines"); break
func live(dt: float) -> void:
	mood_t -= dt; idle_t -= dt
	perils(dt)
	if grab: held_tight(dt)
	if idle_t <= 0 and fighting <= 0: staff_talk("home" if safe else "idle", true)
	look_t -= dt; whack = maxf(whack - dt, 0); fighting = maxf(fighting - dt, 0); save_t -= dt
	near_demon = near_demon if demon.alive else 999.0
	if demon.alive and near_demon < 24 and not safe: fighting = maxf(fighting, 3)
	if save_t <= 0 and mode == "play" and not robot and not magic.held and not build.drawing and not build.knob: save_t = 60; save()
	if feel("mend") and mode != "dead": hp = minf(hp + dt * 3.0, 100)
	if boost_t > 0:
		boost_t -= dt
		if boost_t <= 0: boost = ""
	if hp < 100 and fighting <= 0 and mode != "dead": hp = minf(hp + dt * ((2.2 if build.room_at(player.position) >= 0 else 1.3) * (1.0 + 0.12 * hobby.cosy) if safe else 0.7) * (1.0 + 0.5 * hobby.rune("hearth")), 100)
	if look_t <= 0:
		look_t = 0.12
		if mode == "play": seek()
		else: target = {}
		check_safe()
		if safe and build.room_at(player.position) < 0 and sites.deck_under(player.position) == Sites.NONE: tip("found", "Safe in here. You would heal faster under a roof you built")
		var at := land.biome(player.position.x, player.position.z)
		if at != biome and mode == "play":
			biome = at
			if at > 0 and not seen.has(at): seen[at] = days; fanfare("s_star", "teal", Biomes.NAMES[at], "You have never been here before")
		if building and tool == 0 and not build.drawing: build.web = build.corners()
		for t in build.things:
			if t.kind in ["hearth", "campfire"] and Yard.lit(t) and t.node.global_position.distance_to(player.position) < 3.8:
				magic.deed("ember")
				if count("mushroom") + count("fish") > 0: magic.deed("toast")
	if is_night() != was_night:
		was_night = is_night(); build.refresh_windows()
		if was_night: staff_talk("night", true); say("The light is going"); tip("night", "Something flies at night. Houses are safe")
		else: say("Morning")
	for d in drops.duplicate():
		d.t += dt
		if d.get("on") is Array and sites.up.has(d.on[0]): d.n.position = sites.up[d.on[0]].xf * d.on[1] # lying on a boat
		var p: Vector3 = d.n.position
		var to := player.position + Vector3(0, 0.8, 0) - p
		if d.t > 0.7 and to.length() < 5.0: d.erase("on"); d.n.position += to.normalized() * minf(dt * 11, to.length())
		elif not d.has("on"):
			d.v.y -= 12 * dt; p += d.v * dt
			var g := maxf(land.y(p.x, p.z), -0.1 if d.n.position.y > -0.4 else -99.0) + 0.25 # what falls from above floats. What was lost below sinks
			if d.n.position.y < -0.5: d.v = Vector3(d.v.x, maxf(d.v.y, -0.5), d.v.z) * (1.0 - dt * 1.5)
			if d.v != Vector3.ZERO: # a floor or a deck will do
				var fl := ray(d.n.position + Vector3(0, 0.2, 0), p - Vector3(0, 0.25, 0), 4)
				if fl: g = maxf(g, fl.position.y + 0.25)
				d.deck = sites.deck_of(fl.collider) if fl else Sites.NONE
				d.g = g
			else: g = d.get("g", g)
			if p.y < g: p.y = g; d.v = Vector3.ZERO
			d.n.position = p
			if d.v == Vector3.ZERO and d.get("deck", Sites.NONE) != Sites.NONE: d.on = [d.deck, sites.up[d.deck].xf.affine_inverse() * p]
		if d.t > 0.7 and to.length() < 0.7 and mode != "dead" and net.may_take(d):
			give(d.k, 1); d.n.queue_free(); drops.erase(d)
	if mode == "cauldron": watch_pot(dt)
	if mode == "cauldron" and brew > 0:
		brew -= dt
		if brew <= 0: finish_brew()
	if mode != "play": return
	if building and not robot:
		var h := aim(18, 1 | 4)
		if build.drawing: build.more_wall(h.position if h else Vector3.INF, dt)
	if building:
		if build.roofing: build.show_roof()
		if tool == 1:
			if build.knob: build.drag(player.cam)
			else:
				build.find_knobs(player.position); build.aim_knob(player.cam)
	if Input.is_mouse_button_pressed(MOUSE_BUTTON_LEFT) and not wheel_on and not pals.wheel and not building and hand == "" and not robot:
		if slot_spell() in ["split", "mold"]: magic.cast(slot_spell(), false, false)
		elif slot_spell() == "" and not magic.held: bonk()
	elif Input.is_mouse_button_pressed(MOUSE_BUTTON_RIGHT) and slot_spell() == "mold" and not building and hand == "" and not robot: magic.cast("mold", true, false)
	show_preview()

func show_preview() -> void:
	var k := ""
	if building and tool in [5, 6] and hand == "": k = Craft.ORDER[station] if tool == 6 else Build.TOOLS[tool][0]
	elif hand != "" and Kit.ITEMS[hand][1] == "place" and not Yard.mine(hand): k = hand
	var s := spot_for() if k != "" else {}
	if k != preview_kind or not s:
		if preview: preview.queue_free()
		preview = null; preview_kind = ""
	if s:
		if not preview:
			preview = Kit.show_mesh(build.model(k), world); preview_kind = k
			var m := ShaderMaterial.new()
			m.shader = load("res://shaders/ghost.gdshader"); preview.material_override = m
		preview.position = s.p; preview.rotation.y = s.rot; preview.material_override.set_shader_parameter("tint", Color(1.0, 0.25, 0.2) if s.has("full") else Color(0.4, 0.9, 1.0))

func nature_returns() -> void:
	for d in nature.all:
		if d.get("picked", -1.0) >= 0 and days - d.picked >= 2: nature.ripen(d)
		if d.gone >= 0 and days - d.gone >= 3 and not Nature.FINDS.has(d.k) and net.clear_of(d.p, 50) and d.p.distance_to(player.position) > 50 and build.room_at(d.p) < 0: nature.bring(d)

# How it feels to look at. By day like an old photograph, each land its own. At night like somewhere you should not be. SUGGESTED numbers
const MEMORY := [Color(1.05, 1.0, 0.9), Color(1.08, 1.0, 0.86), Color(0.95, 1.0, 0.84), Color(0.95, 1.05, 0.84), Color(1.1, 1.02, 0.82), Color(1.06, 0.97, 0.86), Color(1.03, 0.92, 1.05), Color(1.1, 0.98, 0.84), Color(0.98, 1.0, 1.06), Color(0.95, 1.0, 1.08), Color(1.0, 1.0, 0.96), Color(1.04, 1.02, 0.84), Color(1.02, 1.04, 0.88), Color(0.96, 1.02, 1.04), Color(1.06, 1.04, 0.92), Color(1.12, 1.0, 0.8), Color(1.08, 0.95, 0.9)]
const HAZE := [0.8, 1.0, 0.9, 0.8, 1.0, 0.75, 0.9, 0.85, 1.0, 1.0, 0.85, 0.9, 0.85, 0.8, 1.0, 1.0, 0.5]
var hot := 0.0 # how much of the light is Hell's own
var past := [Color.WHITE, 0.0, 0.0] # colour, how much day, how much dread
const DAMP := [1.0, 0.7, 1.0, 1.0, 0.9, 1.0, 1.0, 0.8, 0.8, 0.7, 1.0, 1.0, 1.0, 0.6, 0.5, 0.0, 0.0] # which lands wake up in fog. SUGGESTED
func thick_today() -> float: # some mornings none, some mornings a lot. The same on every computer
	var r := RandomNumberGenerator.new(); r.seed = hash([days, land.bio.sd, "fog"]); var f := r.randf(); return 0.0 if f < 0.25 else remap(f, 0.25, 1.0, 0.5, 1.0)
func mist(dt: float, at: int) -> void: # it lies on the water first, comes up over the land, and lifts when the sun has some strength
	var come := smoothstep(0.165, 0.275, clock); var lift := smoothstep(0.31, 0.40, clock); var much: float = smoothstep(0.165, 0.205, clock) * (1.0 - lift) * thick_today() * DAMP[at] * clampf(living.look[2] + 0.3, 0.3, 1.0)
	var p := player.position
	if mode in ["title", "wizard"] or hot > 0.05 or player.under or p.y < land.y(p.x, p.z) - 1.5: much = 0.0
	elif build.room_at(p) >= 0 or sites.inside(p): much *= 0.3 # it stays outside
	foggy = move_toward(foggy, much, dt * 0.35) if absf(foggy - much) < 0.9 or mode == "play" else much
	RenderingServer.global_shader_parameter_set("mist", Vector4(lerpf(0.4, 8.5, come) + lift * 7.0, foggy, 4.5 + lift * 5.0, fposmod(Time.get_ticks_msec() * 0.001, 6283.0)))
func mood(dt: float, at: int, night: bool) -> void:
	var fear := 0.0
	if night:
		fear = 0.3 if safe or mode == "title" else 0.8
		if not safe and (near_demon < 34 or fighting > 0): fear = 1.0
		if feel("owl"): fear *= 0.55
	if feel("eclipse"): fear = maxf(fear, 0.9)
	fear = maxf(fear, pals.gloom)
	var e := 1.0 - exp(-dt * 0.8)
	if mode == "wizard": fear = 0.0; e = 1.0
	past = [past[0].lerp(MEMORY[at], e), lerpf(past[1], 0.0 if night or mode == "wizard" else HAZE[at], e), lerpf(past[2], fear, e)]
	var s := frame.material
	s.set_shader_parameter("memory", Vector3(past[0].r, past[0].g, past[0].b)); s.set_shader_parameter("haze", past[1]); s.set_shader_parameter("dread", past[2])
const KEYS := [ # time, fog, top of sky, sun, sky light, ground light, fog near, fog far
	[0.0, Color(0.085, 0.110, 0.140), Color(0.012, 0.018, 0.05), Color(0.13, 0.15, 0.27), Color(0.17, 0.19, 0.31), Color(0.08, 0.08, 0.14), 6.0, 62.0],
	[0.19, Color(0.095, 0.115, 0.155), Color(0.02, 0.03, 0.09), Color(0.13, 0.15, 0.27), Color(0.17, 0.19, 0.31), Color(0.08, 0.08, 0.14), 6.0, 62.0],
	[0.25, Color(0.78, 0.55, 0.50), Color(0.30, 0.34, 0.56), Color(0.95, 0.55, 0.35), Color(0.48, 0.46, 0.58), Color(0.34, 0.28, 0.32), 8.0, 88.0],
	[0.34, Color(0.66, 0.72, 0.68), Color(0.30, 0.46, 0.60), Color(0.95, 0.84, 0.64), Color(0.60, 0.65, 0.68), Color(0.38, 0.38, 0.36), 18.0, 105.0],
	[0.66, Color(0.68, 0.72, 0.64), Color(0.30, 0.45, 0.58), Color(0.98, 0.84, 0.60), Color(0.60, 0.64, 0.66), Color(0.38, 0.37, 0.34), 18.0, 105.0],
	[0.76, Color(0.82, 0.50, 0.34), Color(0.30, 0.25, 0.46), Color(1.0, 0.50, 0.26), Color(0.50, 0.42, 0.52), Color(0.32, 0.25, 0.28), 10.0, 92.0],
	[0.83, Color(0.10, 0.105, 0.155), Color(0.03, 0.03, 0.10), Color(0.13, 0.15, 0.27), Color(0.18, 0.19, 0.31), Color(0.09, 0.08, 0.15), 6.0, 66.0],
	[1.0, Color(0.085, 0.110, 0.140), Color(0.012, 0.018, 0.05), Color(0.13, 0.15, 0.27), Color(0.17, 0.19, 0.31), Color(0.08, 0.08, 0.14), 6.0, 62.0]]
func hell_sky() -> void: # you can see it burning from a very long way off, more so at night
	var to := land.bio.pit - Vector2(player.position.x, player.position.z)
	var s: ShaderMaterial = sky.mesh.material
	var far := to.length() - 330.0
	var k := clampf(1.0 - far / 2600.0, 0.0, 1.0) * (1.0 - hot) * (1.0 if is_night() else 0.55) if mode not in ["title", "wizard"] else 0.0
	s.set_shader_parameter("hell", hot); s.set_shader_parameter("burn", k); s.set_shader_parameter("burn_at", Vector3(to.x, 0, to.y).normalized()); s.set_shader_parameter("burn_wide", clampf(300.0 / maxf(far + 330.0, 1.0), 0.12, 0.9))
	if k > 0.35 and is_night() and mode == "play" and not feel("eclipse") and living.sheltered() == false: tip("burning", "Far away, something is burning. It never goes out")
func light(dt: float) -> void:
	var i := 0
	var clock: float = self.clock if mode != "wizard" else 0.5 # always good light for a mirror
	while i < KEYS.size() - 2 and clock > KEYS[i + 1][0]: i += 1
	var a: Array = KEYS[i]
	var b: Array = KEYS[i + 1]
	var f := smoothstep(0, 1, clampf((clock - a[0]) / (b[0] - a[0]), 0, 1))
	var owl := 1.9 if feel("owl") and is_night() else 1.0
	var at := land.biome(player.position.x, player.position.z) if mode != "title" else 0
	var ease_ := 1.0 - exp(-dt * 0.9) if mode != "wizard" else 1.0
	if mode == "wizard": at = 0
	air = [air[0].lerp(Biomes.AIR[at], ease_), lerpf(air[1], Biomes.SIGHT[at], ease_), air[2].lerp(Biomes.WATER[at], ease_), lerpf(air[3], Biomes.CLEAR[at], ease_)]
	hot = lerpf(hot, 1.0 if at == Biomes.HELL else 0.0, ease_)
	land.water.mesh.material.set_shader_parameter("tone", air[2]); land.water.mesh.material.set_shader_parameter("thick", air[3])
	var sky_: Array = living.look if mode not in ["title", "wizard"] else Living.LOOK[""] # the weather
	var lit_: Color = Color(1, 1, 1).lerp(Color(1.5, 1.6, 1.9), living.flash) if mode != "wizard" else Color.WHITE
	var rs := RenderingServer
	rs.global_shader_parameter_set("fog_color", (a[1].lerp(b[1], f) * air[0] * sky_[0] * lit_).lerp(Color(0.40, 0.095, 0.05), hot)); rs.global_shader_parameter_set("sun_color", (a[3].lerp(b[3], f) * owl * sky_[2]).lerp(Color(0.70, 0.34, 0.20), hot))
	rs.global_shader_parameter_set("sky_light", (a[4].lerp(b[4], f) * owl).lerp(Color(0.56, 0.36, 0.34), hot)); rs.global_shader_parameter_set("ground_light", (a[5].lerp(b[5], f) * owl).lerp(Color(0.72, 0.30, 0.14), hot)) # the same at noon and at midnight
	rs.global_shader_parameter_set("fog_range", Vector2(lerpf(a[6], b[6], f), lerpf(lerpf(a[7], b[7], f) * air[1] * sky_[1], 108.0, hot)) * (1.0 if owl == 1.0 else 1.3) * (0.45 if feel("eclipse") else 1.0))
	var n := is_night() and mode != "wizard"
	mood(dt, at, n); mist(dt, at)
	var ang := (fposmod(clock - 0.80, 1.0) / 0.41 if n else (clock - 0.21) / 0.59) * PI
	sun_at = Vector3(cos(ang), maxf(sin(ang), 0.12) * 0.9, 0.42).normalized()
	rs.global_shader_parameter_set("sun_dir", sun_at if mode != "wizard" else Vector3(0.45, 0.6, -0.75).normalized())
	hell_sky()
	if pals.gloom > 0: # Five Shadows
		var g_ := 1.0 - 0.86 * pals.gloom
		rs.global_shader_parameter_set("fog_color", a[1].lerp(b[1], f) * air[0] * sky_[0] * Color(g_ * 0.8, g_ * 0.7, g_)); rs.global_shader_parameter_set("sun_color", a[3].lerp(b[3], f) * g_); rs.global_shader_parameter_set("sky_light", a[4].lerp(b[4], f) * lerpf(1.0, 0.34, pals.gloom)); rs.global_shader_parameter_set("fog_range", Vector2(2.0, lerpf(90.0, 26.0, pals.gloom)))
	sky.mesh.material.set_shader_parameter("top", (a[2].lerp(b[2], f) * air[0] * sky_[0] * lit_ * (1.0 - 0.9 * pals.gloom)).lerp(Color(0.055, 0.012, 0.02), hot)); sky.mesh.material.set_shader_parameter("night", 1.0 if n else 0.0)
	if player.under and mode not in ["title", "wizard"]: # the sea closes over everything
		var lit: float = a[1].lerp(b[1], f).get_luminance() * 1.4
		var sea: Color = Color(0.08, 0.34, 0.40).lerp(Color(0.10, 0.52, 0.55), clampf((0.85 - air[3]) * 2.5, 0, 1)) * lit * air[2].lerp(Color.WHITE, 0.6)
		sea *= clampf(1.0 + player.position.y * 0.022, 0.45, 1.0); sea.a = 1.0
		rs.global_shader_parameter_set("fog_color", sea); rs.global_shader_parameter_set("fog_range", Vector2(1.0, lerpf(52.0, 24.0, air[3]) * (1.6 if owl > 1.0 else 1.0)))
		rs.global_shader_parameter_set("sun_color", a[3].lerp(b[3], f) * Color(0.35, 0.75, 0.85)); rs.set_default_clear_color(sea); sky.visible = false
	else: sky.visible = true
	# nearest six lamps
	var eye := view.get_camera_3d().global_position if view.get_camera_3d() else Vector3.ZERO
	var ls := []
	var flick := 1.0 + sin(Time.get_ticks_msec() * 0.011) * 0.05 + sin(Time.get_ticks_msec() * 0.027) * 0.05
	for t in build.things:
		if Build.LIGHT.has(t.kind) and Yard.lit(t):
			var l: Array = Build.LIGHT[t.kind]
			var dim := 1.0 if n or build.room_at(t.p) >= 0 else 0.4 # nothing outshines the sun
			ls.append([t.node.global_position + Basis(Vector3.UP, t.node.rotation.y) * l[0], l[1] * (flick if t.kind in ["torch", "redtorch", "bluetorch", "firebowl", "forge", "hearth", "campfire", "candle", "goblincandle", "growcandle", "starcandle"] else 1.0) * dim, l[2]])
	for s in sites.up.values():
		for l in s.w.lamps: ls.append([s.xf * l[0], l[1] * flick, l[2]])
	for o in magic.orbs: ls.append([o.n.global_position, Color(0.95, 0.85, 0.55) * clampf(o.t, 0, 1), 11.0 + magic.rank("glow")])
	ls.append_array(arts.lamps()); ls.append_array(hobby.lamps()); ls.append_array(photo.lamps()); ls.append_array(living.lamps()); ls.append_array(blaze.lamps()); ls.append_array(critters.lamps()); ls.append_array(lucky.lamps()); ls.append_array(net.lamps())
	for q in magic.bolts:
		if q.has("quill") or q.has("flask"): continue
		if not q.has("prop") or q.prop.fire: ls.append([q.n.global_position, Color(1.4, 0.7, 0.3) * (2.0 if q.sun else 1.0), 24.0 if q.sun else 9.0])
	if mode == "cauldron" and is_instance_valid(brewer): ls.append(brewer.lamp())
	ls.append([nature.fire_at + Vector3(0, 0.6, 0), Color(1.0, 0.5, 0.2) * flick, 8.0])
	if n: # fairies light the dark a little
		for z in herd.all:
			if z.kind == "fairy" and z.visible and z.alive: ls.append([z.global_position, Color(Beast.FAY[z.v % 5][0]) * 0.55, 5.0])
	for z in herd.all:
		if z is Wild and z.visible and z.alive and z.lamp(): ls.append(z.lamp())
	if demon.alive: ls.append([demon.global_position - demon.global_basis.z * 1.2 + Vector3(0, 0.6, 0), Color(0.75, 0.10, 0.05), 5.5])
	ls += ossify.lamps() + broom.lamps(); ls += yard.lamps() + hoard.lamps()
	ls.sort_custom(func(x, y): return x[0].distance_squared_to(eye) < y[0].distance_squared_to(eye))
	for k in 6:
		var l: Array = ls[k] if k < ls.size() else [Vector3(0, -999, 0), Color.BLACK, 1.0]
		rs.global_shader_parameter_set("lamp%d" % k, Vector4(l[0].x, l[0].y, l[0].z, l[2])); rs.global_shader_parameter_set("lampc%d" % k, Vector3(l[1].r, l[1].g, l[1].b))
	var fire := 99.0
	for t in build.things:
		if t.kind in ["hearth", "campfire", "firebowl", "forge"] and Yard.lit(t): fire = minf(fire, t.p.distance_to(eye))
	var vol := linear_to_db(maxf(Kit.volume, 0.001))
	var want := {"day": -50.0 if n else (-16.0 if safe else -9.0), "night": (-17.0 if safe else -7.0) if n else -50.0, "fire": -6.0 - fire * 2.2, "music_day": -50.0 if n or fighting > 0 else -15.0, "music_night": -50.0 if not n or fighting > 0 else -16.0, "music_boss": -9.0 if ossify.fighting() and ossify.in_hall(player.position) else -60.0}
	for k in beds: beds[k].volume_db = move_toward(beds[k].volume_db, maxf(want[k] + vol, -60), dt * 14)
