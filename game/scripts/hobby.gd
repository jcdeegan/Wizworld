class_name Hobby extends Node3D
# What a wizard does with the time: fishing, flowers and dyes, stars, old hand tools, runes on a sash, and drawing beasts.
# Every name and sentence in here is SUGGESTED. JC has not looked at them yet.
const MODES := ["stars", "carve", "sketch", "craft", "album", "camera", "paint", "treasure", "map", "broom"] # the last four belong to craft.gd, photo.gd and painting.gd
var main: Node
var gear := Node3D.new() # the tool in your hand
var gear_kind := ""
var gear_tip := Node3D.new()
var tick := 0.0
var now := 0.0
var cool := 0.0
var uses := 0
var last_tool := ""
var hands_t := 0.0 # tools working by themselves
var hands_tick := 0.0
var cosy := 0 # different old things around you, at home
var creep := 60.0

func pack() -> Dictionary: return {"caught": caught, "runes": runes, "sash": sash, "lens": lens, "drawn": drawn, "stars": stars, "sky": lit, "seen": sighted, "tea": tea}
func unpack(s: Dictionary) -> void:
	caught = s.get("caught", {}); runes = s.get("runes", {}); sash.assign(s.get("sash", ["", "", "", "", ""])); lens = s.get("lens", 0); drawn = s.get("drawn", {}); stars = s.get("stars", []); lit = s.get("sky", {}); sighted = s.get("seen", {}); tea = s.get("tea", -1)
func _ready() -> void:
	var r := RandomNumberGenerator.new()
	r.seed = 77
	for i in 2200:
		var y := r.randf_range(0.02, 1.0)
		var a := r.randf() * TAU
		dust.append([Vector3(cos(a) * sqrt(1 - y * y), y, sin(a) * sqrt(1 - y * y)), r.randf_range(0.25, 1.0), [Color(1, 1, 1), Color(0.75, 0.85, 1), Color(1, 0.88, 0.7)][r.randi() % 3]])
	for i in 1500: # a river of faint ones, right across
		var a := r.randf() * PI
		var v := Vector3(cos(a), sin(a) * 0.86, sin(a) * 0.5) + Vector3(r.randfn(0, 0.05), r.randfn(0, 0.05), r.randfn(0, 0.05))
		dust.append([v.normalized(), r.randf_range(0.0, 0.3), Color(0.85, 0.82, 1)])
	add_child(line); line.visible = false; add_child(bob); bob.visible = false
	var g := Geo.new()
	g.box("white", Vector3(0, 0, -0.5), Vector3(0.012, 0.012, 1.0)); line.mesh = g.mesh({"tint": Color(0.9, 0.92, 0.88)})
	var f := Geo.new()
	f.ball("white", Vector3(0, 0.05, 0), Vector3(0.085, 0.085, 0.085), 4, 7, 0, 1, 1, Color(0.9, 0.22, 0.18)); f.ball("white", Vector3(0, -0.01, 0), Vector3(0.088, 0.06, 0.088), 3, 7); f.tube("white", [Vector3(0, 0.1, 0), Vector3(0, 0.22, 0)], [0.012, 0.01], 4); Kit.show_mesh(f.mesh(), bob)
	main.player.cam.add_child(gear); gear.add_child(gear_tip)

# ---------- in your hand ----------
func tool_model(k: String) -> Array: # the thing itself, and where its far end is
	var g := Geo.new()
	var wood := Color(1.3, 1.0, 0.72)
	var tip := Vector3(0, 0.75, 0)
	match k:
		"rod", "brightrod":
			var c := Color(1.25, 0.9, 0.6) if k == "rod" else Color(0.5, 1.5, 1.6)
			g.tube("oldplanks", [Vector3(0, -0.5, 0), Vector3(0, 0.0, 0), Vector3(0, 0.6, -0.05), Vector3(0, 1.15, -0.2)], [0.03, 0.026, 0.017, 0.007], 5, 2, c); g.tube("bark", [Vector3(0, -0.4, 0), Vector3(0, -0.12, 0)], [0.036, 0.036], 6)
			g.tube("pale", [Vector3(-0.05, 0.03, 0), Vector3(0.05, 0.03, 0)], [0.055, 0.055], 8, 0.3, Color(1.01, 0.80, 0.42)); g.box("pale", Vector3(0.075, 0.03, 0.03), Vector3(0.02, 0.02, 0.09), Vector3.ZERO, Color(0.84, 0.76, 0.63)); tip = Vector3(0, 1.15, -0.2)
		"rake", "rainrake", "fairyrake", "vinerake":
			var c: Color = {"vinerake": Color(0.4, 0.75, 0.38), "rake": Color(0.58, 0.64, 0.76), "rainrake": Color(0.29, 0.55, 0.92), "fairyrake": Color(0.80, 0.50, 0.92)}[k]
			g.tube("oldplanks", [Vector3(0, -0.6, 0), Vector3(0, 0.7, 0)], [0.026, 0.024], 5, 3, wood); g.box("pale", Vector3(0, 0.7, 0), Vector3(0.46, 0.045, 0.045), Vector3.ZERO, c)
			for i in 6: g.tube("pale", [Vector3(-0.21 + i * 0.084, 0.7, 0), Vector3(-0.21 + i * 0.084, 0.68, -0.09), Vector3(-0.21 + i * 0.084, 0.62, -0.15)], [0.012, 0.011, 0.003], 4, 1, c)
		"hammer", "stormhammer", "quakehammer", "greedhammer":
			var c: Color = {"greedhammer": Color(0.95, 0.78, 0.35), "hammer": Color(0.58, 0.64, 0.76), "stormhammer": Color(0.38, 0.48, 0.97), "quakehammer": Color(0.84, 0.57, 0.38)}[k]
			g.tube("oldplanks", [Vector3(0, -0.5, 0), Vector3(0, 0.5, 0)], [0.03, 0.026], 5, 3, wood); g.box("pale", Vector3(0, 0.5, 0), Vector3(0.13, 0.15, 0.36), Vector3.ZERO, c); g.box("pale", Vector3(0, 0.5, -0.19), Vector3(0.16, 0.18, 0.05), Vector3.ZERO, c * 1.2); tip = Vector3(0, 0.5, -0.22)
		"wrench", "moonwrench":
			var c := Color(0.67, 0.53, 0.44) if k == "wrench" else Color(0.50, 0.50, 0.97)
			g.box("pale", Vector3(0, 0.05, 0), Vector3(0.055, 0.7, 0.035), Vector3.ZERO, c); g.box("pale", Vector3(0, 0.43, 0), Vector3(0.17, 0.09, 0.05), Vector3.ZERO, c)
			for s in [-1.0, 1.0]: g.box("pale", Vector3(s * 0.075, 0.51, 0), Vector3(0.045, 0.14, 0.05), Vector3(0, 0, s * -0.15), c * 1.1)
		"sketchbook":
			g.box("bark", Vector3(-0.12, 0.12, -0.02), Vector3(0.34, 0.44, 0.03), Vector3(-0.35, 0.15, 0), Color(1.5, 0.95, 0.75)); g.box("white", Vector3(-0.12, 0.125, 0.002), Vector3(0.3, 0.4, 0.02), Vector3(-0.35, 0.15, 0), Color(0.95, 0.88, 0.72))
			g.tube("white", [Vector3(0.0, 0.0, 0.07), Vector3(0.09, 0.2, 0.09)], [0.004, 0.014], 5, 1, Color(0.9, 0.66, 0.25))
		"steelsword", "embersword", "frostsword", "stormsword", "tyranthorn", "steelhammer", "steelrake", "bow", "fairybow", "spear", "homespear", "sharkspear", "glider": tip = main.craft.tool(g, k)
		"camera": tip = main.photo.hold(g)
		"broom": Broom.model(g, Broom.of(main.look), Broom.in_hand())
		"frame": Photo.frame_model(g); tip = Vector3(0, 0.36, 0)
		"woodspan", "steelspan":
			for i in 4: g.box("planks" if k == "woodspan" else "wall_steel", Vector3(0.02 * (i % 2), 0.02 + i * 0.05, -0.1), Vector3(0.42, 0.035, 0.12), Vector3(0, 0.1 * (i % 3 - 1), 0), Color.WHITE)
	return [g, tip]
func hold_gear(k: String) -> void:
	if gear_kind == k: return
	if line_on: reel_in()
	gear_kind = k; gear.visible = k != ""
	for c in gear.get_children(): if c != gear_tip: c.queue_free()
	main.player.staff.visible = k == ""
	if k == "": return
	var m := tool_model(k)
	gear_tip.position = m[1]
	Kit.show_mesh(m[0].mesh({"front": 0.6}), gear)
	if k == "frame" and main.photo.by_id(main.photo.chosen): gear.add_child(main.photo.picture(main.photo.chosen, 0.74, 0.02)); gear.get_child(-1).material_override.set_shader_parameter("front", 0.6)
	if k in Craft.SPEARS: var sp := Kit.show_mesh(main.craft.spear_.mesh({"front": 0.6}), gear, Vector3(0.0, 0.42, -0.42)); sp.rotation = Vector3(0.62, 0.0, 0.0)
	if k in Craft.BOWS: notch()
	var at := Vector3(0, -0.24, 0)
	var h := Geo.new()
	h.ball("skin", at + Vector3(0, 0, 0.012), Vector3(0.062, 0.058, 0.062), 4, 7)
	for i in 4: h.ball("skin", at + Vector3(-0.047, 0.036 - i * 0.025, 0), Vector3(0.03, 0.014, 0.037), 3, 5)
	var s := Geo.new()
	s.tube("cloth", [at + Vector3(0.03, -0.05, 0.09), at + Vector3(0.1, -0.18, 0.3), at + Vector3(0.2, -0.42, 0.7)], [0.085, 0.12, 0.17], 7, 2)
	Kit.show_mesh(h.mesh({"front": 0.6, "tint": Color(main.look.skin)}), gear); Kit.show_mesh(s.mesh({"front": 0.6, "tint": Color(main.look.robe)}), gear)
var string_: MeshInstance3D
var on_string: MeshInstance3D
func notch() -> void:
	string_ = Kit.show_mesh(ImmediateMesh.new(), gear); string_.material_override = Kit.mat("white", {"front": 0.6, "tint": Color(0.92, 0.88, 0.76)}); on_string = null
func draw_string_() -> void: # the string follows your hand
	if not is_instance_valid(string_) or not gear_kind in Craft.BOWS: return
	var im: ImmediateMesh = string_.mesh
	var nock := Vector3(0, -0.15, 0.1 + main.craft.pull * 0.34)
	im.clear_surfaces(); im.surface_begin(Mesh.PRIMITIVE_TRIANGLES)
	for e in [Vector3(0, -0.78, 0.1), Vector3(0, 0.3, 0.1)]:
		for w in [Vector3(0.002, 0, 0), Vector3(0, 0, 0.002)]:
			for v in [e - w, e + w, nock + w, e - w, nock + w, nock - w, e + w, e - w, nock + w, nock + w, e - w, nock - w]: im.surface_set_normal(Vector3.UP); im.surface_set_color(Color.WHITE); im.surface_set_uv(Vector2.ZERO); im.surface_add_vertex(v)
	im.surface_end()
	var a: String = main.craft.ammo() if main.craft.pulling else ""
	if (a != "") != is_instance_valid(on_string):
		if is_instance_valid(on_string): on_string.queue_free(); on_string = null
		else: var g := Geo.new(); Craft.dart(g, a); on_string = Kit.show_mesh(g.mesh({"front": 0.6}), gear)
	if is_instance_valid(on_string): on_string.position = nock - Vector3(0, 0, 0.72)
func use(k: String) -> void:
	match Kit.ITEMS[k][1]:
		"carve": main.open("carve"); return
		"dye": dye(k); return
	if cool > 0: return
	match k:
		"rod", "brightrod": fish(); return
		"sketchbook": draw_beast(); return
		"inkmap": main.inkmap.open(); return
		"broom": main.broom.hop(); cool = 0.3; return
		"bow", "fairybow", "spear", "homespear", "sharkspear":
			if k in Craft.BOWS and main.craft.ammo() == "": main.say("You have no arrows. The Woodbench makes them"); cool = 0.5; return
			if main.count(k) < 1: main.say("It is still out there"); cool = 0.5; return
			main.craft.pulling = true; main.craft.pull = 0.0; return
		"glider": main.say("Jump from somewhere high while you hold it"); cool = 0.6; return
		"frame": main.photo.hang(); cool = 0.3; return
		"woodspan", "steelspan": main.craft.lay(k); cool = 0.5; return
	cool = 0.55; main.player.jab = 1.0; last_tool = k; uses += 1; main.magic.deed("helping")
	match k:
		"rake", "rainrake", "fairyrake", "vinerake": rake(k, reach_point())
		"steelrake": rake(k, reach_point(), 4.6)
		"steelsword", "embersword", "frostsword", "stormsword", "tyranthorn": main.craft.swing(k)
		"hammer", "stormhammer", "quakehammer", "steelhammer", "greedhammer": hammer(k)
		"wrench", "moonwrench": wrench(k)
func reach_point() -> Vector3:
	var h: Dictionary = main.aim(4.5, 1 | 4)
	if h: return h.position
	var f: Vector3 = -main.player.cam.global_basis.z * Vector3(1, 0, 1)
	var p: Vector3 = main.player.position + f.normalized() * 1.8
	return Vector3(p.x, main.land.y(p.x, p.z), p.z)
func ripe(q: Dictionary) -> bool: return q.gone < 0 and q.get("picked", -1.0) < 0 and not Nature.FINDS.has(q.k) and Nature.label(q.k) != "" and (q.k != "moonbell" or main.is_night())
func rake(k: String, at: Vector3, r := 2.5) -> int:
	var n := 0
	for q in main.nature.near(at, r):
		if not ripe(q): continue
		main.harvest(q); n += 1
		if k == "vinerake" and randf() < 0.5: main.nature.back(q); main.magic.burst(q.p + Vector3(0, 0.4, 0), Color(0.5, 1, 0.5), 4, 1.5)
		if k == "fairyrake" and q.k != "blueapple" and q.k != "flowers": var g: Array = Nature.gives(q.k); main.give(g[0], g[1])
		elif k == "fairyrake" and q.k == "flowers": main.give(bloom(q), 2)
	for q in main.drops:
		if q.n.position.distance_to(at) < r + 1.0: q.erase("on"); q.v = (main.player.position - q.n.position) * 1.2 + Vector3(0, 3, 0); n += 1
	for t in main.build.things.duplicate():
		if t.kind != "plot" or t.node.global_position.distance_to(at) > r + 0.6: continue
		n += 1
		if t.crop != "" and t.g >= 1.0:
			var c: String = t.crop
			main.reap(t)
			if main.count(c) > 0: main.plant(t, c) # and in goes the next lot
		if k == "rainrake": t.wet = 1.0; main.build.fill_plot(t)
	Kit.sfx("scribble", 0, 0.7)
	main.magic.burst(at + Vector3(0, 0.15, 0), {"rainrake": Color(0.5, 0.8, 1), "fairyrake": Color(1, 0.7, 1)}.get(k, Color(0.6, 0.5, 0.35)), 8, 2.0, "drop" if k == "rainrake" else "spark", 0.16)
	if n == 0:
		var b: int = main.land.biome(at.x, at.z)
		if main.land.y(at.x, at.z) > 0.0 and main.build.room_at(at) < 0 and main.sites.deck_under(main.player.position) == Sites.NONE:
			if b in [Biomes.BEACH, Biomes.TROPIC, Biomes.DESERT]:
				main.give("sand", 2)
				if randf() < 0.08 + 0.05 * rune("luck"): main.give("shell", 1)
			elif randf() < 0.4 and not main.land.frozen(at.x, at.z): main.give("fiber", 1)
	return n
func hammer(k: String) -> void:
	var who: Node3D = main.struck(3.6)
	var h: Dictionary = main.aim(4.0, 2 | 4)
	var at: Vector3 = who.mid() if who else (h.position if h else reach_point())
	if who: who.hurt(15.0 if k == "hammer" else 22.0)
	elif h and h.collider.has_meta("prop"): smash(h.collider.get_meta("prop"), h.position, k)
	if k == "stormhammer" and (who or h) and now - last_storm > 4.0: last_storm = now; main.arts.strike(at, 24, 2.6)
	if k == "quakehammer":
		var p: Vector3 = at if who or h else reach_point()
		main.player.shake = 0.3; Kit.sfx("fall", 2, 1.5); main.magic.burst(p + Vector3(0, 0.2, 0), Color(0.7, 0.55, 0.4), 18, 4)
		for q in main.nature.near(p, 5.0):
			if q.k in Flora.STONY and (not h or not h.collider.has_meta("prop") or not is_same(q, h.collider.get_meta("prop"))): smash(q, q.p + Vector3(0, 0.5, 0), k)
		for f in main.arts.foes(p, 4.2):
			if f != who: f.hurt(12); f.shove((f.global_position - p).normalized() * 6 + Vector3(0, 3, 0))
	if not who and not h: Kit.sfx("whack", -8, 0.8)
var last_storm := -9.0
func smash(d: Dictionary, at: Vector3, k := "hammer") -> void: # a hammer is for stone. On wood it is only a stick
	if d.gone >= 0: return
	if not d.k in Flora.STONY: 
		if d.node and Nature.hits(d.k) > 0: main.chop(d, 1, at)
		return
	if Nature.hits(d.k) <= 0 or not d.node: 
		if ripe(d): main.harvest(d)
		return
	main.chop(d, 3 if k != "steelhammer" else 99, at)
	if d.hp <= 0: for i in 2 if k != "greedhammer" else 6: main.drop("stone", d.p + Vector3(randf_range(-0.5, 0.5), 0.9, randf_range(-0.5, 0.5)))
	if d.hp <= 0: # iron runs through some of it, most of all in cold places
		var cold: bool = main.land.biome(d.p.x, d.p.z) in [Biomes.SNOWPINE, Biomes.ICELAKE]
		if randf() < (0.75 if cold else 0.35) + (0.2 if k == "steelhammer" else 0.0) + 0.05 * rune("luck"): main.drop("ironstone", d.p + Vector3(0, 1.0, 0)); if cold or k == "steelhammer": main.drop("ironstone", d.p + Vector3(0.3, 1.0, 0.2))
func wrench(k: String) -> void:
	var h: Dictionary = main.aim(14.0 if k == "moonwrench" else 4.0, 1 | 2 | 4)
	if not h or not h.collider.has_meta("thing"): main.say("Aim at something you set down"); Kit.sfx("nope", -8); return
	var t: Dictionary = h.collider.get_meta("thing")
	if t.has("temp"): return
	if k == "moonwrench": # straight into your satchel, whatever was in it too
		if main.magic.held.has("thing"): return
		main.magic.burst(t.node.global_position + Vector3(0, 0.4, 0), Color(0.7, 0.75, 1), 14, 3); main.build.take_down(h); Kit.sfx("chime", -4, 1.3); return
	if t.has("on"): main.say("Everything on a boat is tied down"); return
	var to: float = t.rot + PI / 8
	if Build.SOLID.has(t.kind) and Build.SOLID[t.kind].y >= 0.15:
		var s: Vector3 = Build.SOLID[t.kind]
		var q := PhysicsShapeQueryParameters3D.new()
		q.shape = BoxShape3D.new(); q.shape.size = Vector3(maxf(s.x - 0.08, 0.05), maxf(s.y - 0.22, 0.05), maxf(s.z - 0.08, 0.05)); q.exclude = [t.node.get_rid()]
		q.collision_mask = 2 | 4
		var fits := false
		for i in 15: # the next way round that touches nothing
			q.transform = Transform3D(Basis(Vector3.UP, to), t.p + Vector3(0, 0.18 + q.shape.size.y / 2, 0))
			if main.world.get_world_3d().direct_space_state.intersect_shape(q, 1).is_empty(): fits = true; break
			to += PI / 8
		if not fits: main.say("There is no room to turn it"); Kit.sfx("nope", -8); return
	t.rot = wrapf(to, -PI, PI); t.node.rotation.y = t.rot; main.herd.startle(t.p, 1.6); Kit.sfx("reel", 0, 1.5)

# ---------- flowers and dyes ----------
static func bloom(d: Dictionary) -> String: return [["whiteflower", "yellowflower"], ["redflower", "redflower"], ["blueflower", "blueflower"]][d.v][int(absf(d.p.x * 7.0)) % 2]
const CLOTHS := {"reddye": "983038", "bluedye": "2c4c9c", "yellowdye": "c8a030", "whitedye": "e4ded0", "greendye": "3c7a3c", "purpledye": "6a3c9c", "orangedye": "c06a28", "blackdye": "24222c"}
func dye(k: String) -> void: # something you own, or else your robe. Shift for the hat
	var h: Dictionary = main.aim(6.0, 1 | 2 | 4)
	if h and h.collider.has_meta("thing"):
		var t: Dictionary = h.collider.get_meta("thing")
		if t.has("temp") or t.get("dye", "") == k or (k == "whitedye" and t.get("dye", "") == ""): Kit.sfx("nope", -8); return
		t.dye = k if k != "whitedye" else ""; colour(t); main.magic.burst(t.node.global_position + Vector3(0, 0.5, 0), Kit.DYE[k], 14, 2.5, "drop", 0.16)
		main.say("Clean again" if k == "whitedye" else "%s, dyed" % Kit.ITEMS[t.kind][0])
	else:
		var part := "hatc" if Input.is_key_pressed(KEY_SHIFT) else "robe"
		if main.look[part] == CLOTHS[k]: main.say("It is that colour already"); Kit.sfx("nope", -8); return
		main.look[part] = CLOTHS[k]; main.player.dress(); main.tip("hatdye", "Hold Shift to dye your hat instead. Aim at furniture to dye that"); main.say("Your %s soaks it up" % ("hat" if part == "hatc" else "robe"))
	main.give(k, -1, false); Kit.sfx("splash", -5, 1.2); main.save_t = minf(main.save_t, 6)
func colour(t: Dictionary) -> void:
	var c: Color = Kit.DYE.get(t.get("dye", ""), Color.WHITE)
	var todo: Array = t.node.get_children()
	while todo:
		var n: Node = todo.pop_back()
		if t.has("inside") and n == t.inside: continue
		todo.append_array(n.get_children())
		if not n is MeshInstance3D or n.material_override: continue
		for i in n.mesh.get_surface_count():
			var m: ShaderMaterial = n.mesh.surface_get_material(i)
			if c == Color.WHITE: n.set_surface_override_material(i, null); continue
			if not m or m.get_shader_parameter("glow"): continue
			var was: Variant = m.get_shader_parameter("tint")
			var d: ShaderMaterial = m.duplicate()
			d.set_shader_parameter("tint", c * (was if was is Color else Color.WHITE)); n.set_surface_override_material(i, d)

# ---------- old things, at home ----------
const KNACKS := ["musicbox", "snowglobe", "chinacat", "shipbell", "oldclock", "woodduck", "teapot", "oldboot", "marblehead", "shipbottle"]
const TOUCH := {"easel": "Paint", "telescope": "Look at the stars", "musicbox": "Wind it up", "snowglobe": "Shake it", "shipbell": "Ring it", "oldclock": "Look at the time", "teapot": "Look inside"}
var tea := -1
func touch(t: Dictionary) -> void:
	var p: Vector3 = t.node.global_position
	match t.kind:
		"telescope": look_up(t)
		"easel": main.painting.sit(t)
		"musicbox":
			Kit.sfx("musicbox", 0, 1.0, p, main.player.position)
			for b in main.herd.all:
				if b.alive and b.mood == "angry" and b.position.distance_to(p) < 16: b.mood = "calm"; b.mood_t = 0.0
			main.say("Everything nearby goes quiet to listen")
		"snowglobe": Kit.sfx("twinkle", -4, 0.8); main.magic.burst(p + Vector3(0, 0.3, 0), Color.WHITE, 16, 1.2, "spark", 0.1); main.say("It snows on a very small house")
		"shipbell":
			Kit.sfx("chime", 4, 0.5, p, main.player.position); var n := 0
			for b in main.herd.all:
				if b is Wild and b.alive and b.kind == "goblin" and b.position.distance_to(p) < 34: b.dread = 9.0; b.be_afraid(main.player); n += 1
			main.say("Something small runs away" if n else "It carries a long way")
		"oldclock":
			var left := fposmod((0.80 if not main.is_night() else 0.21) - main.clock, 1.0) * 15.0
			main.say("It stopped at ten past three. Somehow you still know: %d minutes until %s" % [ceili(left), "morning" if main.is_night() else "dark"])
		"teapot":
			if tea == main.days: main.say("Empty. Maybe tomorrow")
			else: tea = main.days; main.give("fairytea", 1); main.say("Still warm. Nobody made it")

# ---------- fishing ----------
const POOLS := {Biomes.LAKE: ["fish", "fish", "sunscale", "fiber"], Biomes.POND: ["fish", "sunscale", "fiber", "fiber"], Biomes.MARSH: ["fish", "fiber", "bone", "glowcap"], Biomes.OCEAN: ["fish", "fish", "brightscale", "blobjelly", "sharktooth"], Biomes.TROPIC: ["fish", "brightscale", "brightscale", "shell"], Biomes.BEACH: ["fish", "fish", "shell", "crabclaw"]}
var caught := {}
var line := MeshInstance3D.new()
var bob := Node3D.new()
var line_on := false
var phase := "" # fly, wait, bite, reel
var fly := {}
var t_ := 0.0
var far := 1.0 # how far out it still is
var strain := 0.0
var run := 0.0 # above 0 it is pulling, below 0 it rests
var might := 1.0
var hold := false # tests
func water_ahead() -> Vector3:
	var c: Vector3 = main.player.cam.global_position
	var d: Vector3 = -main.player.cam.global_basis.z
	var n := -c.y / d.y if d.y < -0.02 else 99.0
	var flat := Vector3(d.x, 0, d.z)
	if flat.length() < 0.05 or c.y < 0.1: return Vector3.INF
	var r := clampf(n * flat.length(), 3.0, 14.0)
	flat = flat.normalized()
	for i in 6: # a little nearer or farther will do
		var q := c + flat * maxf(r - i * 0.9, 2.5); q.y = 0.0
		if main.land.y(q.x, q.z) < -0.4 and not main.land.frozen(q.x, q.z) and main.ray(c, q + Vector3(0, 0.12, 0), 1 | 2 | 4).is_empty(): return q
	return Vector3.INF
func fish() -> void:
	match phase:
		"":
			var q := water_ahead()
			if main.player.wet or main.player.under: main.say("Not while you are in it"); return
			if q == Vector3.INF: main.say("Aim at open water"); Kit.sfx("nope", -8); return
			line_on = true; phase = "fly"; t_ = 0.0; fly = {"a": gear_tip.global_position, "z": q}; main.player.jab = 1.0; Kit.sfx("reel", -4, 1.4); main.tip("fish1", "Wait for it. When the float goes under, click")
		"wait": reel_in(); cool = 0.4
		"bite":
			phase = "reel"; far = 1.0; strain = 0.25; run = 0.0; t_ = 0.0; might = randf_range(0.75, 1.25); Kit.sfx("reel"); main.tip("fish2", "Hold the button to reel. Let go when it pulls, or the line snaps")
func reel_in() -> void: line_on = false; phase = ""; line.visible = false; bob.visible = false
func fishing(dt: float) -> void:
	if not line_on: return
	if not gear_kind in ["rod", "brightrod"] or main.mode != "play" or main.player.wet or main.grab or bob.visible and bob.position.distance_to(main.player.position) > 26.0: reel_in(); return
	t_ += dt
	bob.visible = true; line.visible = true
	var rest := Vector3(fly.z.x, 0.0, fly.z.z)
	match phase:
		"fly":
			var f := minf(t_ / 0.7, 1.0)
			bob.position = fly.a.lerp(fly.z, f) + Vector3(0, sin(f * PI) * 1.8, 0)
			if f >= 1.0: phase = "wait"; t_ = 0.0; fly.when = randf_range(3.5, 11.0) * (0.55 if gear_kind == "brightrod" else 1.0); fly.nib = fly.when * randf_range(0.4, 0.7); Kit.sfx("plop", -4); main.magic.burst(rest + Vector3(0, 0.1, 0), Color(0.8, 0.95, 1), 5, 1.5, "drop", 0.12)
		"wait":
			var dip := 0.0
			if fly.nib > 0 and t_ > fly.nib: dip = sin((t_ - fly.nib) * 14) * 0.05; if t_ > fly.nib + 0.7: fly.nib = 0.0
			bob.position = rest + Vector3(0, sin(now * 1.7) * 0.025 - absf(dip), 0)
			if t_ > fly.when: phase = "bite"; t_ = 0.0; Kit.sfx("plop", 3, 0.7); main.magic.burst(rest + Vector3(0, 0.15, 0), Color(0.85, 0.97, 1), 14, 2.6, "drop", 0.16)
		"bite":
			bob.position = rest + Vector3(0, -0.28 + sin(now * 25) * 0.05, 0)
			if t_ > 1.3: phase = "wait"; t_ = 0.0; fly.when = randf_range(3.0, 7.0); fly.nib = 1.5; main.say("Too slow. It took a look and left")
		"reel":
			var pull: bool = hold or (not main.robot and Input.is_mouse_button_pressed(MOUSE_BUTTON_LEFT))
			run -= dt
			if run < -1.3: run = randf_range(0.6, 1.3) * might
			if pull:
				strain += dt * ((1.0 * might) if run > 0 else 0.10); far -= dt * (0.06 if run > 0 else 0.30)
				if int(t_ * 2.2) != int((t_ - dt) * 2.2): Kit.sfx("reel", -9, 1.0 + strain * 0.5)
			else: strain -= dt * 0.55; far += dt * (0.10 if run > 0 else 0.03)
			strain = maxf(strain, 0.0)
			var in_: Vector3 = main.player.position * Vector3(1, 0, 1)
			var to := rest.lerp(in_, clampf(1.0 - far, 0, 0.9))
			bob.position = to + Vector3(sin(now * 9) * 0.25 if run > 0 else 0.0, -0.1, cos(now * 7) * 0.25 if run > 0 else 0.0)
			if run > 0 and randf() < dt * 14: main.magic.burst(Vector3(bob.position.x, 0.1, bob.position.z), Color(0.85, 0.97, 1), 2, 2.0, "drop", 0.14)
			main.player.shake = maxf(main.player.shake, 0.03 if run > 0 and pull else 0.0)
			if strain >= 1.0: Kit.sfx("whack", 0, 1.8); main.say("The line snaps. It keeps the hook"); reel_in(); cool = 0.6; return
			if far > 1.5: main.say("It got away"); reel_in(); return
			if far <= 0.0: land_catch(catch_(fly.z)); return
	var a := gear_tip.global_position
	line.global_position = a
	var z := bob.global_position + Vector3(0, 0.2, 0)
	if a.distance_to(z) > 0.05: line.look_at(z, Vector3.UP if absf((z - a).normalized().y) < 0.98 else Vector3.RIGHT); line.scale = Vector3(1, 1, a.distance_to(z))
func catch_(at: Vector3) -> String:
	var luck: float = rune("luck") + (1.0 if gear_kind == "brightrod" else 0.0)
	var r := randf()
	if r < 0.05 + 0.03 * luck: return ["ring", "oldkey", "crystal", "bell"].pick_random()
	if r < 0.24 + 0.06 * luck: # something somebody lost. New ones first
		var l := KNACKS.filter(func(k): return not caught.has(k))
		return (l if l else KNACKS).pick_random()
	return POOLS.get(main.land.biome(at.x, at.z), ["fish", "fish", "fiber"]).pick_random()
func land_catch(k: String) -> void:
	var first := not caught.has(k)
	caught[k] = caught.get(k, 0) + 1
	main.give(k, 1); main.magic.deed("fishcall"); main.magic.burst(bob.position + Vector3(0, 0.3, 0), Color(0.85, 0.97, 1), 12, 3, "drop", 0.16); Kit.sfx("splash", -2, 1.2); reel_in(); cool = 0.6; main.save_t = minf(main.save_t, 8)
	if first: main.fanfare("i_" + k, "teal", Kit.ITEMS[k][0], "Pulled out of the water. Set it down at home" if k in KNACKS else "The first one you have caught")
	if k in KNACKS: main.tip("knack", "Old things make a house a home. You heal faster under a roof with them around")

# ---------- runes ----------
const RUNES := { # name, the way through the nine dots, colour, words
	"guard": ["Shield", [0, 2, 5, 7, 3, 0], Color(0.55, 0.7, 1.0), "Everything hurts a little less"],
	"hearth": ["Hearth", [6, 0, 4, 2, 8], Color(1.0, 0.6, 0.35), "You heal faster"],
	"stride": ["Road", [6, 1, 8, 4], Color(0.6, 1.0, 0.6), "Quicker feet, all the time"],
	"breath": ["Tide", [0, 3, 4, 1, 2, 5, 8], Color(0.4, 0.95, 0.95), "You can stay under far longer"],
	"lantern": ["Lamp", [3, 1, 5, 7, 3], Color(1.0, 0.9, 0.5), "A soft light around you at night"],
	"thorn": ["Bramble", [0, 4, 2, 4, 7], Color(0.8, 0.4, 0.5), "What hits you up close gets hurt"],
	"quick": ["Spark", [2, 3, 5, 6], Color(0.8, 0.6, 1.0), "Spells come back sooner"],
	"luck": ["Clover", [4, 0, 1, 4, 2, 5, 4, 7], Color(0.6, 1.0, 0.45), "Better things find you, and your hook"]}
var runes := {}
var sash: Array[String] = ["", "", "", "", ""]
var carving := "guard"
var cut: Array[int] = []
func rune(k: String) -> float: return sash.count(k) * (2.0 if main.feel("runes") else 1.0)
func dot(i: int, c: Vector2) -> Vector2: return c + Vector2((i % 3 - 1) * 74, (i / 3 - 1) * 88)
func carve_at(m: Vector2) -> void: # drag from dot to dot
	var need: Array = RUNES[carving][1]
	if cut.size() >= need.size(): return
	if m.distance_to(dot(need[cut.size()], stone_at)) < 25:
		if cut.is_empty() and main.count("blankrune") < 1: main.say("You need a Smooth Stone. Stone and sand"); Kit.sfx("nope", -6); cutting = false; return
		cut.append(need[cut.size()]); Kit.sfx("carve", -3, 0.9 + cut.size() * 0.06)
		if cut.size() == need.size():
			main.give("blankrune", -1, false); runes[carving] = runes.get(carving, 0) + 1; cutting = false; done_t = 1.4; Kit.sfx("learn", -5, 1.2); main.magic.deed("runeflare")
			var i := sash.find("")
			if i >= 0: wear_rune(i, carving)
var cutting := false
var done_t := 0.0
var stone_at := Vector2.ZERO
func wear_rune(i: int, k: String) -> void:
	if sash[i] != "": runes[sash[i]] = runes.get(sash[i], 0) + 1; sash[i] = ""
	if k != "" and runes.get(k, 0) > 0:
		runes[k] -= 1; sash[i] = k
		if runes[k] <= 0: runes.erase(k)
	Kit.sfx("click", 0, 0.8); main.save_t = minf(main.save_t, 6)
func rune_sign(h: Hud, k: String, c: Vector2, s: float, col: Color, w: float, upto := 99) -> void:
	var p := PackedVector2Array()
	for i in mini(RUNES[k][1].size(), upto): p.append(c + (dot(RUNES[k][1][i], Vector2.ZERO)) * s)
	if p.size() > 1: h.draw_polyline(p, col, w)
func stone(h: Hud, c: Vector2, r: Vector2, col: Color) -> void:
	var p := PackedVector2Array()
	for i in 15: var a := i * TAU / 15; p.append(c + Vector2(cos(a), sin(a)) * r * (1.0 + 0.04 * sin(i * 2.7)))
	h.draw_colored_polygon(p, col); p.append(p[0]); h.draw_polyline(p, col.darkened(0.55), 3.0)
func draw_carve(h: Hud, W: float, H: float) -> void:
	var box := Rect2(W / 2 - 510, H / 2 - 290, 1020, 560)
	h.pane(box, 1); h.text("Runes", box.position + Vector2(510, 34), 26, Color(1, 0.94, 0.7)); h.glass("h_close", box.end - Vector2(34, 526), 18, "red", "s_remove", "Close")
	var i := 0
	for k in RUNES:
		var r := Rect2(box.position + Vector2(28, 62 + i * 58), Vector2(250, 50))
		h.cap("h_rune_" + k, r, "", 15, k == carving); stone(h, r.position + Vector2(30, 25), Vector2(17, 19), Color(0.42, 0.43, 0.48)); rune_sign(h, k, r.position + Vector2(30, 25), 0.13, RUNES[k][2], 2.5)
		h.text(RUNES[k][0], r.position + Vector2(58, 25), 17, Color.WHITE, false); h.text("x%d" % (runes.get(k, 0)), r.position + Vector2(222, 25), 15, Color(1, 0.94, 0.7)); i += 1
	stone_at = box.position + Vector2(510, 262)
	stone(h, stone_at + Vector2(5, 8), Vector2(152, 176), Color(0.05, 0.06, 0.12, 0.6)); stone(h, stone_at, Vector2(150, 172), Color(0.44, 0.45, 0.5)); stone(h, stone_at - Vector2(10, 14), Vector2(122, 140), Color(0.5, 0.51, 0.56))
	var c: Color = RUNES[carving][2]
	var need: Array = RUNES[carving][1]
	rune_sign(h, carving, stone_at, 1.0, Color(0.2, 0.2, 0.26, 0.35), 5.0)
	for d in 9: h.draw_circle(dot(d, stone_at), 6, Color(0.2, 0.2, 0.26, 0.5))
	if done_t > 0: rune_sign(h, carving, stone_at, 1.0, Color(c, 0.35), 26.0); rune_sign(h, carving, stone_at, 1.0, c.lightened(0.3), 9.0)
	elif cut:
		rune_sign(h, carving, stone_at, 1.0, Color(0.14, 0.13, 0.18), 13.0, cut.size()); rune_sign(h, carving, stone_at, 1.0, c, 5.0, cut.size())
		if cutting: h.draw_line(dot(cut[-1], stone_at), h.get_local_mouse_position(), Color(c, 0.6), 4.0)
	if done_t <= 0 and cut.size() < need.size(): h.draw_arc(dot(need[cut.size()], stone_at), 17 + sin(now * 5) * 3, 0, TAU, 24, Color(1, 0.9, 0.5), 3.0)
	h.text(RUNES[carving][3], box.position + Vector2(510, 468), 17); h.text("%d Smooth Stone%s. Hold the button and go from dot to dot" % [main.count("blankrune"), "" if main.count("blankrune") == 1 else "s"], box.position + Vector2(510, 498), 14, Color(0.8, 0.88, 1))
	# the sash
	var a := box.position + Vector2(790, 70)
	var z := box.position + Vector2(930, 480)
	var side := (z - a).orthogonal().normalized() * 36
	h.draw_colored_polygon(PackedVector2Array([a + side, z + side, z - side, a - side]), Color(0.40, 0.25, 0.17))
	for s in [-1.0, 1.0]: h.draw_line(a + side * s, z + side * s, Color(0.22, 0.13, 0.1), 4.0); h.draw_dashed_line(a + side * s * 0.82, z + side * s * 0.82, Color(0.75, 0.6, 0.4, 0.8), 2.0, 8.0)
	for q in 5:
		var p := a.lerp(z, 0.1 + q * 0.2)
		h.draw_circle(p, 31, Color(0.2, 0.12, 0.1))
		if sash[q] != "": stone(h, p, Vector2(25, 28), Color(0.45, 0.46, 0.52)); rune_sign(h, sash[q], p, 0.2, RUNES[sash[q]][2], 3.5)
		else: h.draw_arc(p, 26, 0, TAU, 24, Color(0.6, 0.45, 0.32, 0.6), 2.0)
		h.hots.append(["h_sash_%d" % q, p, 31.0])
		if h.over(p, 31): h.hover_say = ("Take off " + RUNES[sash[q]][0]) if sash[q] != "" else ("Wear " + RUNES[carving][0] if runes.get(carving, 0) > 0 else "Room for a rune")
	h.text("Your sash", box.position + Vector2(860, 520), 16, Color(1, 0.94, 0.7))

# ---------- drawing beasts ----------
const MORE := {"fairy": "Fairy", "bigfoot": "Bigfoot", "thig": "Thig", "goohawk": "Goohawk"}
var drawn := {} # kind -> picture
var pics := {}
var model_: Beast # who is sitting for you
var draw_t := 0.0
var show_page := 0
static func name_of(k: String) -> String: return MORE.get(k, Wild.NAMES.get(k, k))
func kinds() -> Array: return MORE.keys() + Wild.NAMES.keys()
func before_you(far_ := 24.0) -> Beast: # whoever you are looking at
	var best: Beast = null
	var c: Camera3D = main.player.cam
	var off_ := 0.0
	for b in main.herd.all:
		if not b.alive or not b.visible: continue
		var to: Vector3 = b.mid() - c.global_position
		if to.length() > far_: continue
		var off := to.normalized().dot(-c.global_basis.z)
		if off < 0.955 or off < off_: continue
		if main.ray(c.global_position, b.mid(), 1 | 4): continue
		best = b; off_ = off
	return best
func draw_beast() -> void:
	if model_: return
	var b := before_you()
	if not b: show_page = 0; main.open("sketch"); return
	if drawn.has(b.kind): main.say("You have a %s already. Look away and click to open the book" % name_of(b.kind)); cool = 0.5; return
	model_ = b; draw_t = 0.0; Kit.sfx("scribble")
func sketching(dt: float) -> void:
	if not model_: return
	if not is_instance_valid(model_) or not model_.alive or gear_kind != "sketchbook" or main.mode != "play": model_ = null; return
	var c: Camera3D = main.player.cam
	var to: Vector3 = model_.mid() - c.global_position
	if to.length() > 28 or to.normalized().dot(-c.global_basis.z) < 0.9: model_ = null; main.say("Keep it in front of you until you are done"); return
	var was := draw_t
	draw_t += dt / 3.0
	if int(was * 5) != int(draw_t * 5): Kit.sfx("scribble", -3, randf_range(0.9, 1.2))
	if draw_t >= 1.0: var b := model_; model_ = null; finish_drawing(b)
func finish_drawing(b: Beast) -> void:
	var k := b.kind
	drawn[k] = PackedByteArray() # yours, even if you leave before the ink dries
	var v := SubViewport.new()
	v.size = Vector2i(112, 112); v.own_world_3d = true; v.transparent_bg = true; v.render_target_update_mode = SubViewport.UPDATE_ALWAYS; add_child(v)
	var n: Node3D = b.body.duplicate(0)
	n.visible = true; n.transform = Transform3D(Basis(Vector3.UP, PI + 0.6), Vector3.ZERO); v.add_child(n)
	var box := AABB()
	var got := false
	for q in n.find_children("*", "MeshInstance3D", true, false):
		var xf := Transform3D()
		var e: Node3D = q
		while e != n: xf = e.transform * xf; e = e.get_parent()
		var one: AABB = n.transform * (xf * q.get_aabb())
		box = box.merge(one) if got else one; got = true
	var cam := Camera3D.new()
	cam.projection = Camera3D.PROJECTION_ORTHOGONAL; cam.size = maxf(maxf(box.size.y, box.size.x), 0.2) * 1.14; cam.near = 0.01; cam.far = 60; v.add_child(cam); cam.position = box.get_center() + Vector3(0, 0, box.size.z / 2 + 1.0); cam.current = true
	await RenderingServer.frame_post_draw
	await RenderingServer.frame_post_draw
	if not is_instance_valid(v) or not is_inside_tree(): return
	var im := ink(v.get_texture().get_image())
	v.queue_free(); drawn[k] = im.save_png_to_buffer(); pics.erase(k)
	main.fanfare("s_sketch", "gold", name_of(k), "Drawn. %d of %d in your book" % [drawn.size(), kinds().size()]); Kit.sfx("reveal", -4); main.save_t = minf(main.save_t, 6)
	main.tip("knowing", "You know its shape now. Your spells and tools hurt that kind more")
	if Arts.TEACH.has(k) and not main.magic.known.has(Arts.TEACH[k][0]): main.magic.learn(Arts.TEACH[k][0])
static func ink(im: Image) -> Image: # a photograph would be cheating
	im.convert(Image.FORMAT_RGBA8)
	var w := im.get_width()
	var out := Image.create_empty(w, w, false, Image.FORMAT_RGBA8)
	var lo := 9.0
	var hi := 0.0
	for y in w: for x in w:
		var c := im.get_pixel(x, y)
		if c.a > 0.5: lo = minf(lo, c.get_luminance()); hi = maxf(hi, c.get_luminance())
	var pen := Color(0.2, 0.13, 0.12)
	for y in range(1, w - 1): for x in range(1, w - 1):
		var c := im.get_pixel(x, y)
		if c.a <= 0.5:
			if im.get_pixel(x - 1, y).a > 0.5 or im.get_pixel(x + 1, y).a > 0.5 or im.get_pixel(x, y - 1).a > 0.5 or im.get_pixel(x, y + 1).a > 0.5: out.set_pixel(x, y, pen)
			continue
		var l := (c.get_luminance() - lo) / maxf(hi - lo, 0.02)
		var r := (im.get_pixel(x + 1, y).get_luminance() - lo) / maxf(hi - lo, 0.02)
		var d := (im.get_pixel(x, y + 1).get_luminance() - lo) / maxf(hi - lo, 0.02)
		var dark := l < 0.12 or absf(l - r) + absf(l - d) > 0.34 or l < 0.3 and (x + y) % 3 == 0 or l < 0.5 and (x - y + w) % 5 == 0
		var wash := Color.from_hsv(c.h, c.s * 0.75, 0.95)
		out.set_pixel(x, y, Color(pen, 0.92) if dark else Color(wash, 0.32))
	return out
func pic(k: String) -> Texture2D:
	if not pics.has(k):
		var im := Image.new()
		if not drawn.has(k) or drawn[k].is_empty() or im.load_png_from_buffer(drawn[k]) != OK: return null
		pics[k] = ImageTexture.create_from_image(im)
	return pics[k]
func draw_book(h: Hud, W: float, H: float) -> void:
	var box := Rect2(W / 2 - 500, H / 2 - 300, 1000, 580)
	h.veil(Color(0.08, 0.04, 0.02, 0.55)); h.pane(box.grow(14), 2, 30)
	for s in 2: h.box_(Rect2(box.position.x + 2 + s * 501, box.position.y + 2, 495, 576), Color(0.91, 0.85, 0.70), Color(0.7, 0.58, 0.4), 16, 3)
	var ks := kinds()
	for i in 8:
		var at := show_page * 8 + i
		if at >= ks.size(): break
		var k: String = ks[at]
		var c := box.position + Vector2(130 + (i % 4) * 245 + (6 if i % 4 > 1 else 0), 150 + (i / 4) * 270)
		var t := pic(k)
		if t: h.draw_texture_rect(t, Rect2(c - Vector2(100, 108), Vector2(200, 200)), false)
		else: h.draw_dashed_line(c + Vector2(-50, 60), c + Vector2(50, 60), Color(0.45, 0.35, 0.28, 0.5), 2.0, 7.0)
		page_text(h, name_of(k) if drawn.has(k) else "?", c + Vector2(0, 112), 19)
	page_text(h, "%d of %d" % [drawn.size(), ks.size()], box.position + Vector2(250, 562), 16)
	if show_page > 0: h.cap("h_prev", Rect2(box.position + Vector2(20, 540), Vector2(90, 32)), "Back", 15)
	if (show_page + 1) * 8 < ks.size(): h.cap("h_next", Rect2(box.position + Vector2(890, 540), Vector2(90, 32)), "Next", 15)
	h.glass("h_close", box.position + Vector2(985, 14), 18, "red", "s_remove", "Close")
func page_text(h: Hud, t: String, c: Vector2, px: int) -> void: h.draw_string(h.font, c - Vector2(h.font.get_string_size(t, 0, -1, px).x / 2, 0), t, HORIZONTAL_ALIGNMENT_LEFT, -1, px, Color(0.25, 0.17, 0.14))

# ---------- the stars ----------
# Every shape: name, spell, where (degrees round, degrees up), size, lens it needs, stars, lines, words
const SKY := {
	"hat": ["The Hat", "pocket", 10, 34, 9.0, 0, [[-1, -0.6], [1, -0.6], [-0.5, -0.5], [0.5, -0.5], [0.15, 1.0]], [[0, 2], [2, 3], [3, 1], [2, 4], [4, 3]], "Pointed, and bent a little at the top"],
	"pot": ["The Cauldron", "potcall", 48, 52, 8.5, 0, [[-0.9, 0.5], [0.9, 0.5], [-0.65, -0.5], [0.65, -0.5], [0, -0.8]], [[0, 1], [0, 2], [2, 4], [4, 3], [3, 1]], "Round at the bottom, open at the top"],
	"key": ["The Key", "seek", 86, 30, 9.0, 0, [[-1, 0], [-0.6, 0.4], [-0.2, 0], [-0.6, -0.4], [1, 0], [1, -0.4]], [[0, 1], [1, 2], [2, 3], [3, 0], [2, 4], [4, 5]], "Nobody knows what it opens"],
	"boat": ["The Boat", "wind", 124, 24, 9.5, 0, [[-1, -0.2], [1, -0.2], [-0.6, -0.7], [0.6, -0.7], [0, -0.2], [0, 1], [0.7, 0]], [[0, 4], [4, 1], [0, 2], [2, 3], [3, 1], [4, 5], [5, 6]], "Low down, where the sky looks like water"],
	"bell": ["The Bell", "mend", 162, 48, 8.5, 0, [[0, 1], [-0.45, 0.4], [0.45, 0.4], [-0.8, -0.6], [0.8, -0.6], [0, -0.95]], [[0, 1], [0, 2], [1, 3], [2, 4], [3, 4], [4, 5]], "It has not rung in a long time"],
	"candle": ["The Candle", "flare", 200, 34, 8.0, 0, [[-0.3, -1], [0.3, -1], [-0.3, 0.2], [0.3, 0.2], [0, 0.55], [0, 1.1]], [[0, 1], [0, 2], [1, 3], [2, 3], [2, 4], [4, 5]], "Thin and straight, with one star for a flame"],
	"falling": ["The Falling One", "starfall", 236, 56, 9.5, 1, [[1, 1], [0.5, 0.45], [0, -0.05], [-0.5, -0.55], [-1, -0.35], [-0.55, -1.05]], [[0, 1], [1, 2], [2, 3], [3, 4], [3, 5]], "Always on its way down"],
	"moth": ["The Moth", "moonstep", 272, 28, 9.0, 1, [[0, 0.35], [0, -0.5], [-1, 0.8], [1, 0.8], [-0.75, -0.5], [0.75, -0.5]], [[0, 1], [0, 2], [2, 4], [4, 1], [0, 3], [3, 5], [5, 1]], "Two wings, and it has turned towards the moon"],
	"traveller": ["The Traveller", "comet", 308, 44, 9.5, 2, [[-1, 0.7], [-0.6, 0.35], [-0.6, 0.95], [0.1, 0.1], [0.3, 0.6], [1, -0.7]], [[0, 1], [1, 3], [3, 5], [0, 2], [2, 4], [4, 5]], "Something with a tail. It never comes back the same way"],
	"well": ["The Well", "blink", 340, 62, 8.0, 2, [[-0.7, -0.8], [0.7, -0.8], [-0.7, 0], [0.7, 0], [-0.7, 0.8], [0.7, 0.8], [0, 1.2]], [[0, 1], [0, 2], [1, 3], [2, 3], [2, 4], [3, 5], [4, 6], [6, 5]], "You could fall in and come out somewhere else"],
	"sleeper": ["The Sleeper", "sigh", 66, 74, 7.5, 3, [[-1, 0], [-0.55, 0.3], [-0.1, 0], [0.45, 0.15], [1, -0.1], [1, -0.45], [-1, -0.45]], [[0, 1], [1, 2], [2, 3], [3, 4], [4, 5], [5, 6], [6, 0]], "Lying down, almost at the top of the sky"],
	"door": ["The Open Door", "eclipse", 218, 76, 7.5, 3, [[-0.5, -1], [-0.5, 1], [0.4, 1], [0.4, -1], [1.0, 0.65], [1.0, -1.3]], [[0, 1], [1, 2], [2, 3], [2, 4], [4, 5], [5, 3]], "There is nothing behind it. That is the trouble"]}
const PLANETS := [["Rusk", Color(0.95, 0.45, 0.3), "strong", 40, 40, 11.0, false], ["Ovel", Color(0.45, 0.75, 1.0), "gills", 115, 58, 7.0, false], ["Mother Tam", Color(0.95, 0.82, 0.55), "mend", 180, 36, 4.0, true], ["Pim", Color(0.75, 1.0, 0.7), "swift", 255, 42, 17.0, false], ["Old Grey", Color(0.7, 0.66, 0.85), "owl", 325, 26, 2.5, true]] # name, colour, what looking at it does, where, degrees a day, ring
const FAR_ := [["The Spill", Color(0.8, 0.75, 1.0), 145, 72, 2], ["The Slow Wheel", Color(1.0, 0.85, 0.7), 290, 66, 2], ["The Other One", Color(0.65, 1.0, 0.95), 20, 58, 3], ["The Last Light", Color(1.0, 0.65, 0.8), 105, 46, 3]] # galaxies
const LENSES := ["clearlens", "moonlens", "starlens"]
var dust := []
var lens := 0
var stars := [] # found
var lit := {} # lines you have drawn so far
var sighted := {} # planets and galaxies -> the last day you looked
var aim_ := Vector2(0, 40) # degrees round, degrees up
var wide := 34.0
var from_ := []
var drag_ := false
var chart := "hat"
var easy := false # a Star Candle is burning
var shoot := {} # a falling star
var shoot_t := 9.0
var dome: MeshInstance3D
static func way(a: float, u: float) -> Vector3: return Vector3(-sin(deg_to_rad(a)) * cos(deg_to_rad(u)), sin(deg_to_rad(u)), -cos(deg_to_rad(a)) * cos(deg_to_rad(u)))
static func star_way(k: String, i: int) -> Vector3:
	var s: Array = SKY[k]
	var c := way(s[2], s[3])
	var side := Vector3.UP.cross(c).normalized() * -1.0
	return (c + (side * s[6][i][0] + side.cross(c).normalized() * s[6][i][1]) * tan(deg_to_rad(s[4]))).normalized()
func look_up(t: Dictionary) -> void:
	var p: Vector3 = t.node.global_position + Vector3(0, 1.6, 0)
	if not main.is_night(): main.say("Nothing up there but daylight. Come back at night"); return
	if main.ray(p, p + Vector3(0, 30, 0), 4): main.say("There is a roof in the way"); return
	while lens < 3 and main.count(LENSES[lens]) > 0:
		main.give(LENSES[lens], -1, false); lens += 1
		main.fanfare("i_" + LENSES[lens - 1], "gold", Kit.ITEMS[LENSES[lens - 1]][0], ["The planets are out there", "Galaxies, and fainter shapes", "You can see all the way to the end"][lens - 1])
	easy = main.build.things.any(func(q): return q.kind == "starcandle" and q.node.global_position.distance_to(p) < 9.0)
	aim_ = Vector2(rad_to_deg(main.player.yaw), clampf(rad_to_deg(main.player.pitch), 25, 70)); wide = 34.0; from_ = []; main.open("stars"); main.tip("stars", "Drag the sky to look around. Go from star to star to draw the shape on your chart")
func up_at(k: int) -> Vector3: return way(PLANETS[k][3] + (main.days + main.clock) * PLANETS[k][5], PLANETS[k][4])
func spot(v: Vector3, h: Hud) -> Vector2: # on the glass, or far off it
	var b := Basis.looking_at(way(aim_.x, aim_.y), Vector3.UP)
	var q := v * b
	if q.z > -0.05: return Vector2.INF
	return eye(h) + Vector2(q.x, -q.y) / -q.z * glass_r(h) / tan(deg_to_rad(wide / 2))
func eye(h: Hud) -> Vector2: return Vector2(h.size.x / 2 + 110, h.size.y / 2)
func glass_r(h: Hud) -> float: return h.size.y * 0.46
func can_see(k: String) -> bool: return SKY[k][5] <= lens
func star_near(m: Vector2, h: Hud) -> Array:
	var best := 24.0
	var out := []
	for k in SKY:
		if not can_see(k): continue
		for i in SKY[k][6].size():
			var p := spot(star_way(k, i), h)
			if p != Vector2.INF and p.distance_to(m) < best and p.distance_to(eye(h)) < glass_r(h): best = p.distance_to(m); out = [k, i]
	return out
func join(a: Array, b: Array) -> void:
	if a.is_empty() or b.is_empty() or a == b: return
	var n := -1
	if a[0] == b[0]:
		for i in SKY[a[0]][7].size():
			var l: Array = SKY[a[0]][7][i]
			if l == [a[1], b[1]] or l == [b[1], a[1]]: n = i
	if n < 0: Kit.sfx("nope", -10); return
	var k: String = a[0]
	if not lit.has(k): lit[k] = []
	if n in lit[k]: return
	lit[k].append(n); chart = k; Kit.sfx("star", -8, 0.8 + 0.08 * lit[k].size())
	if lit[k].size() == SKY[k][7].size() and not k in stars: found(k)
func found(k: String) -> void:
	stars.append(k); paint_dome(); Kit.sfx("star", 2); main.save_t = minf(main.save_t, 5)
	var id: String = SKY[k][1]
	if not main.magic.known.has(id): main.fanfare("s_star", "gold", SKY[k][0], "%d of %d shapes found" % [stars.size(), SKY.size()]); main.magic.learn(id)
	else: main.magic.known[id] += 20; main.fanfare("s_star", "gold", SKY[k][0], "%s grows stronger" % Kit.SPELLS[id][0])
	main.tip("dome", "It will be there whenever you look up at night")
func sight(k: String, words: String, boost: String) -> void:
	var first := not sighted.has(k)
	if sighted.get(k, -1) == main.days: main.say("You have already looked at it tonight"); return
	sighted[k] = main.days; Kit.sfx("star", -2, 0.7)
	if boost != "": main.arts.give(boost, 300.0)
	if first: main.fanfare("s_star", "teal", k, words); main.give("star", 1 if boost != "" else 3, false)
	else: main.say(words)
func draw_stars(h: Hud, W: float, H: float) -> void:
	var c := eye(h)
	var R := glass_r(h)
	h.draw_rect(Rect2(0, 0, W, H), Color(0.008, 0.008, 0.02)); h.draw_circle(c, R, Color(0.018, 0.024, 0.075))
	for i in 7: h.draw_circle(c, R * (0.93 - i * 0.12), Color(0.05, 0.06, 0.16, 0.12))
	var fwd := way(aim_.x, aim_.y)
	var edge := cos(deg_to_rad(wide / 2 + 1.0))
	var zoom := sqrt(34.0 / wide)
	for d in dust:
		if d[0].dot(fwd) < edge: continue
		var p := spot(d[0], h)
		if p.distance_to(c) < R - 3: h.draw_circle(p, (0.8 + d[1] * 1.3) * zoom, Color(d[2], (0.42 + 0.5 * d[1]) * (0.8 + 0.2 * sin(now * 2 + d[0].x * 90))))
	for i in FAR_.size(): # galaxies turn, very slowly
		var f: Array = FAR_[i]
		if f[4] > lens: continue
		var p := spot(way(f[2], f[3]), h)
		if p == Vector2.INF or p.distance_to(c) > R - 10: continue
		for s in 90:
			var a := s * 0.13 + (PI if s % 2 else 0.0) + now * 0.02
			var q := Vector2(cos(a), sin(a) * 0.55).rotated(i * 1.1) * (2.0 + s * 0.42) * zoom
			if (p + q).distance_to(c) < R - 3: h.draw_circle(p + q, 1.7 * zoom, Color(f[1], 0.6 - s * 0.005))
		h.draw_circle(p, 4.5 * zoom, Color(1, 0.97, 0.9)); h.hots.append(["h_far_%d" % i, p, 34.0])
		if h.over(p, 34): h.hover_say = f[0] if sighted.has(f[0]) else "Look closer"
	if lens >= 1:
		for i in PLANETS.size():
			var f: Array = PLANETS[i]
			var p := spot(up_at(i), h)
			if p == Vector2.INF or p.distance_to(c) > R - 26: continue
			var r := 11.0 * zoom
			if f[6]: h.draw_set_transform(p, 0.4, Vector2(1, 0.3)); h.draw_arc(Vector2.ZERO, r * 1.9, 0, TAU, 40, Color(f[1].lightened(0.3), 0.7), r * 0.3); h.draw_set_transform(Vector2.ZERO)
			h.draw_circle(p, r, f[1].darkened(0.35)); h.draw_circle(p + Vector2(-r, -r) * 0.18, r * 0.8, f[1])
			for b in 3: h.draw_line(p + Vector2(-r * 0.75, (b - 1) * r * 0.42), p + Vector2(r * 0.6, (b - 1) * r * 0.42 + r * 0.1), f[1].darkened(0.18), r * 0.13)
			h.hots.append(["h_planet_%d" % i, p, r + 8]); 
			if h.over(p, r + 8): h.hover_say = f[0] if sighted.has(f[0]) else "Look closer"
	var m := h.get_local_mouse_position()
	var hot := star_near(m, h)
	for k in SKY:
		if not can_see(k) or way(SKY[k][2], SKY[k][3]).dot(fwd) < cos(deg_to_rad(wide / 2 + 16)): continue
		var P := []
		for i in SKY[k][6].size(): P.append(spot(star_way(k, i), h))
		var done_: bool = k in stars
		for n in lit.get(k, []):
			var a: Vector2 = P[SKY[k][7][n][0]]
			var z: Vector2 = P[SKY[k][7][n][1]]
			if a.distance_to(c) < R and z.distance_to(c) < R: h.draw_line(a, z, Color(1, 0.88, 0.5, 0.85) if done_ else Color(0.65, 0.85, 1, 0.8), 2.5)
		for i in P.size():
			if P[i] == Vector2.INF or P[i].distance_to(c) > R - 6: continue
			var on_: bool = hot == [k, i] or from_ == [k, i]
			var r: float = (4.6 + sin(now * 3 + i * 2) * 0.5) * zoom * (1.5 if on_ else 1.0)
			if easy or on_: h.draw_circle(P[i], r * 2.4, Color(1, 0.8, 0.4, 0.22))
			h.draw_circle(P[i], r, Color(1, 0.96, 0.82) if not done_ else Color(1, 0.86, 0.5)); h.draw_line(P[i] - Vector2(r * 2, 0), P[i] + Vector2(r * 2, 0), Color(1, 1, 1, 0.5), 1.3); h.draw_line(P[i] - Vector2(0, r * 2), P[i] + Vector2(0, r * 2), Color(1, 1, 1, 0.5), 1.3)
		if done_ and P.all(func(q): return q != Vector2.INF):
			var low: Vector2 = P.reduce(func(a, q): return a if a.y > q.y else q)
			if low.distance_to(c) < R - 30: h.text(SKY[k][0], low + Vector2(0, 26), 16, Color(1, 0.9, 0.6, 0.9))
	if from_: h.draw_line(spot(star_way(from_[0], from_[1]), h), m, Color(0.65, 0.85, 1, 0.6), 2.0)
	if shoot:
		var p := spot(shoot.p, h)
		if p != Vector2.INF and p.distance_to(c) < R - 20:
			var q: Vector2 = p + shoot.d * shoot.t * 260.0
			if q.distance_to(c) < R - 8: h.draw_line(q - shoot.d * 60.0, q, Color(1, 0.95, 0.8, 0.5), 3); h.draw_circle(q, 5, Color.WHITE); h.hots.append(["h_wish", q, 42.0])
	h.draw_arc(c, R + 9, 0, TAU, 96, Color(0.42, 0.29, 0.14), 20); h.draw_arc(c, R + 1, 0, TAU, 96, Color(0.85, 0.65, 0.32), 3); h.draw_arc(c, R + 19, 0, TAU, 96, Color(0.22, 0.14, 0.08), 4)
	var a_ := fposmod(aim_.x, 360.0)
	h.text(["North", "Northwest", "West", "Southwest", "South", "Southeast", "East", "Northeast"][int(fposmod(a_ + 22.5, 360.0) / 45.0)] + ", " + ("low" if aim_.y < 36 else ("high" if aim_.y > 60 else "halfway up")), Vector2(c.x, H - 14), 15, Color(1, 0.94, 0.75))
	# the chart
	var x := 24.0
	h.box_(Rect2(-30, -30, x + 236 + 48, H + 60), Color(0.06, 0.09, 0.24, 0.96), Color(0.62, 0.7, 0.92, 0.9), 34, 3); h.text("Star chart", Vector2(x, 30), 23, Color(1, 0.94, 0.7), false); h.text("%d of %d" % [stars.size(), SKY.size()], Vector2(x + 190, 32), 15, Color(0.8, 0.88, 1), false)
	var y := 54.0
	for k in SKY:
		var r := Rect2(x, y, 236, 27)
		if can_see(k): h.cap("h_chart_" + k, r, SKY[k][0], 14, k == chart)
		else: h.text("Too faint for this glass", r.position + Vector2(118, 14), 13, Color(0.6, 0.66, 0.85, 0.5))
		if k in stars: h.draw_circle(r.position + Vector2(18, 13), 5, Color(1, 0.86, 0.4))
		y += 30
	if can_see(chart):
		var card := Rect2(x, y + 8, 236, minf(H - y - 70, 236))
		h.draw_rect(card, Color(0.88, 0.80, 0.62)); h.draw_rect(card, Color(0.4, 0.27, 0.16), false, 4)
		var s: Array = SKY[chart]
		var mid := card.position + Vector2(118, card.size.y * 0.38)
		var big := card.size.y * 0.23
		for l in s[7]: h.draw_line(mid + Vector2(s[6][l[0]][0], -s[6][l[0]][1]) * big, mid + Vector2(s[6][l[1]][0], -s[6][l[1]][1]) * big, Color(0.45, 0.3, 0.2), 2.5)
		for q in s[6]: h.draw_circle(mid + Vector2(q[0], -q[1]) * big, 5, Color(0.25, 0.15, 0.12))
		var lines := h.wrap_text(s[8], 214, 13)
		for i in lines.size(): page_text(h, lines[i], card.position + Vector2(118, card.size.y * 0.72 + i * 16), 13)
		page_text(h, ["North", "Northwest", "West", "Southwest", "South", "Southeast", "East", "Northeast"][int(fposmod(s[2] + 22.5, 360.0) / 45.0)] + ", " + ("low" if s[3] < 36 else ("high" if s[3] > 60 else "halfway up")), card.position + Vector2(118, card.size.y - 12), 14)
	h.cap("h_close", Rect2(W - 116, 18, 96, 34), "Done", 16)
	if lens < 3: h.text("Next: " + Kit.ITEMS[LENSES[lens]][0], Vector2(W - 68, 72), 13, Color(0.8, 0.88, 1, 0.8))
func paint_dome() -> void: # the shapes you found, up there for everyone. There is only you
	if dome: dome.queue_free()
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var quad := func(a: Vector3, b: Vector3, side: Vector3, col: Color) -> void:
		for v in [a - side, a + side, b + side, a - side, b + side, b - side]: st.set_color(col); st.add_vertex(v * 470.0)
	for k in SKY:
		for i in SKY[k][6].size():
			var p := star_way(k, i)
			var u := Vector3.UP.cross(p).normalized() * (0.0062 if k in stars else 0.0045)
			var w := u.cross(p)
			quad.call(p - w, p + w, u, Color(1, 0.9, 0.6) if k in stars else Color(0.85, 0.88, 1))
		if k in stars:
			for l in SKY[k][7]:
				var a := star_way(k, l[0])
				var b := star_way(k, l[1])
				quad.call(a, b, (b - a).cross(a).normalized() * 0.0016, Color(0.55, 0.5, 0.32))
	var mt := StandardMaterial3D.new()
	mt.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED; mt.vertex_color_use_as_albedo = true; mt.blend_mode = BaseMaterial3D.BLEND_MODE_ADD; mt.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA; mt.cull_mode = BaseMaterial3D.CULL_DISABLED; mt.render_priority = -99
	dome = MeshInstance3D.new(); dome.mesh = st.commit(); dome.material_override = mt; dome.extra_cull_margin = 1000.0; main.sky.add_child(dome); dome.visible = false

# ---------- the three screens ----------
func draw_mode(h: Hud, W: float, H: float) -> void:
	match main.mode:
		"stars": draw_stars(h, W, H)
		"carve": draw_carve(h, W, H)
		"sketch": draw_book(h, W, H)
		"craft": main.craft.draw(h, W, H)
		"album": main.photo.draw_album(h, W, H)
		"camera": main.photo.draw_bench(h, W, H)
		"paint": main.painting.draw(h, W, H)
		"treasure": main.hoard.draw(h, W, H)
		"map": main.inkmap.draw(h, W, H)
		"broom": main.broom.draw(h, W, H)
func press(id: String, m: Vector2) -> bool:
	if id == "h_close": Kit.sfx("click"); main.play(); return true
	if main.mode == "map": main.inkmap.press(id, m); return true
	if main.mode == "broom": main.broom.press(id); return true
	if main.mode == "craft": main.craft.press(id, m); return true
	if main.mode in ["album", "camera"]: main.photo.press(id); return true
	if main.mode == "paint": main.painting.press(id, m); return true
	if id.begins_with("h_rune_"): carving = id.trim_prefix("h_rune_"); cut.clear(); done_t = 0; Kit.sfx("click"); return true
	if id.begins_with("h_sash_"): var i := int(id.right(1)); wear_rune(i, "" if sash[i] != "" else carving); return true
	if id == "h_next": show_page += 1; Kit.sfx("page"); return true
	if id == "h_prev": show_page -= 1; Kit.sfx("page"); return true
	if id.begins_with("h_chart_"): chart = id.trim_prefix("h_chart_"); Kit.sfx("click"); return true
	if id == "h_wish": shoot = {}; main.give("star", 1, false); main.fanfare("i_star", "gold", "Caught one", "A falling star, before it landed"); Kit.sfx("star"); return true
	if main.mode == "carve":
		if done_t > 0: return true
		cut.clear(); cutting = true; carve_at(m)
	if main.mode == "stars":
		var s := star_near(m, main.hud)
		if s:
			if from_: join(from_, s)
			from_ = s if from_ != s else []; drag_ = false; return true
		if id.begins_with("h_planet_"): var f: Array = PLANETS[int(id.right(1))]; sight(f[0], Kit.BOOSTS[f[2]] + ", for a while", f[2]); return true
		if id.begins_with("h_far_"): sight(FAR_[int(id.right(1))][0], "So far away that it may be gone. Three stars fell out of it", ""); return true
		from_ = []; drag_ = true
	return true
func release(m: Vector2) -> void:
	if main.mode == "map": main.inkmap.release(m)
	main.painting.up()
	main.craft.brush = 0
	drag_ = false
	if main.mode == "carve" and cutting: cutting = false; if cut.size() < RUNES[carving][1].size(): cut.clear()
	if main.mode == "stars" and from_:
		var s := star_near(m, main.hud)
		if s and s != from_: join(from_, s); from_ = []
func motion(m: Vector2, d: Vector2) -> void:
	if main.mode == "paint": main.painting.move(m)
	if main.mode == "map": main.inkmap.motion(d)
	if main.mode == "craft" and main.craft.brush: main.craft.touch(main.craft.cell_at(m))
	if main.mode == "carve" and cutting: carve_at(m)
	if main.mode == "stars" and drag_: pan(d * Vector2(1, 1) * wide / (glass_r(main.hud) * 2))
func pan(d: Vector2) -> void: aim_ = Vector2(aim_.x + d.x / maxf(cos(deg_to_rad(aim_.y)), 0.25), clampf(aim_.y + d.y, 12, 84))
func wheel(up: bool) -> void:
	if main.mode == "paint": main.painting.wheel(up)
	elif main.mode == "map": main.inkmap.wheel(up)
	elif main.mode == "stars": wide = clampf(wide * (0.88 if up else 1.14), 34.0 - lens * 7.0 - 8.0, 48.0)
	elif main.mode == "craft" and main.craft.kind == "woodbench":
		if main.hud.get_local_mouse_position().x < main.hud.size.x / 2: main.craft.stock += -1 if up else 1
		else: main.craft.book += -1 if up else 1
	elif main.mode == "craft": main.craft.roll += -1 if up else 1
	elif main.mode == "album" and main.photo.open_ == 0: main.photo.page += -1 if up else 1
	elif main.mode == "sketch": show_page = clampi(show_page + (-1 if up else 1), 0, (kinds().size() - 1) / 8)
func key(k: int) -> void:
	if main.mode == "album" and main.photo.open_ and k == KEY_ESCAPE: main.photo.open_ = 0; return
	if main.mode == "paint" and k == KEY_Z: main.painting.back(); return
	if k in [KEY_ESCAPE, KEY_E, KEY_G, KEY_TAB, KEY_P] or k == KEY_M and main.mode == "map": main.play()
	elif main.mode == "craft" and k in [KEY_ENTER, KEY_SPACE]:
		if main.craft.kind == "woodbench": main.craft.build_it()
		else: main.craft.make(main.craft.pick)
	elif main.mode == "album" and k in [KEY_LEFT, KEY_RIGHT]: main.photo.page += 1 if k == KEY_RIGHT else -1
	elif main.mode == "sketch" and k == KEY_RIGHT: wheel(false)
	elif main.mode == "sketch" and k == KEY_LEFT: wheel(true)

# ---------- over the game ----------
func draw_play(h: Hud, W: float, H: float) -> void:
	if main.photo.up: main.photo.draw_finder(h, W, H); return
	main.craft.draw_play(h, W, H); main.inkmap.draw_pin(h, W, H)
	if phase == "reel":
		var c := Vector2(W / 2, H * 0.66)
		var hard := strain > 0.7
		h.draw_rect(Rect2(c - Vector2(153, 11), Vector2(306, 22)), Color(0.05, 0.08, 0.18, 0.85)); h.draw_rect(Rect2(c - Vector2(150, 8), Vector2(300 * clampf(strain, 0, 1), 16)), Color(0.5, 0.9, 0.55).lerp(Color(1, 0.3, 0.2), strain))
		h.draw_rect(Rect2(c + Vector2(-153, 18), Vector2(306, 10)), Color(0.05, 0.08, 0.18, 0.85)); h.draw_circle(c + Vector2(-150 + 300 * clampf(1.0 - far, 0, 1), 23), 8, Color(0.9, 0.95, 1))
		h.text("It is pulling. Let go" if run > 0 else "Hold to reel", c - Vector2(0, 30), 18, Color(1, 0.6, 0.4) if run > 0 or hard else Color(0.85, 1, 0.85))
	elif phase == "bite": h.text("!", Vector2(W / 2, H / 2 - 60), 60, Color(1, 0.9, 0.4))
	if model_:
		var c := Vector2(W / 2, H / 2)
		h.draw_arc(c, 60, 0, TAU, 48, Color(0.05, 0.08, 0.2, 0.5), 9); h.draw_arc(c, 60, -PI / 2, -PI / 2 + TAU * draw_t, 48, Color(0.95, 0.88, 0.7), 6); h.text("Drawing " + name_of(model_.kind), c + Vector2(0, 92), 17)
func helping() -> bool:
	if last_tool == "" or last_tool.ends_with("wrench"): main.say("Use a rake or a hammer first. The spell copies your hands"); return false
	hands_t = 9.0 + main.magic.power("helping") * 1.5; hands_tick = 0.0; return true
func hands(dt: float) -> void:
	if hands_t <= 0: return
	hands_t -= dt; hands_tick -= dt
	if hands_tick > 0: return
	hands_tick = 0.6
	var best: Dictionary = {}
	var near := 10.0
	var p: Vector3 = main.player.position
	for q in main.nature.near(p, 10.0):
		var good: bool = ripe(q) if last_tool.ends_with("rake") else (q.gone < 0 and q.k in Flora.STONY and q.node != null and Nature.hits(q.k) > 0)
		if good and q.p.distance_to(p) < near: near = q.p.distance_to(p); best = q
	if best.is_empty(): return
	main.magic.burst(best.p + Vector3(0, 0.8, 0), Color(1, 0.8, 0.45), 8, 2)
	if last_tool.ends_with("rake"): rake(last_tool, best.p, 1.6)
	else: smash(best, best.p + Vector3(0, 0.6, 0))
func lamps() -> Array:
	var n := rune("lantern")
	return [[main.player.position + Vector3(0, 1.3, 0), Color(0.75, 0.6, 0.35) * minf(0.6 + n * 0.25, 1.6), 7.0 + n * 2.0]] if n > 0 and main.is_night() else []
func _process(dt: float) -> void:
	if not main or not main.player or main.stopped() or main.mode == "menu" and not main.net.on: return
	now += dt; tick -= dt; cool = maxf(cool - dt, 0); done_t -= dt
	if done_t <= 0 and cut.size() == RUNES[carving][1].size(): cut.clear()
	if main.mode == "play":
		hold_gear(main.hand if main.hand != "" and Kit.ITEMS[main.hand][1] == "tool" and not main.building and main.mount == null and not (main.broom.riding and main.hand == "broom") else "")
		gear.position = main.player.staff.position; gear.rotation = main.player.staff.rotation + Vector3(-0.1, 0, 0)
		hands(dt)
	elif main.mode == "wizard": hold_gear("")
	var away: bool = main.mode == "cauldron"
	draw_string_()
	if gear_kind in Craft.SPEARS and main.mode == "play": gear.position += Vector3(0.02, 0.1, 0.34) * main.craft.pull; gear.rotation.x -= 0.95 * main.craft.pull
	if gear_kind in Craft.BOWS and main.mode == "play": gear.position = gear.position.lerp(Vector3(0.1, 0.02, -0.62), main.craft.pull); gear.rotation = gear.rotation.lerp(Vector3(0, 0, -0.35), main.craft.pull)
	gear.visible = main.mode != "dead" and gear_kind != "" and not away and not main.photo.up and not (gear_kind in Craft.SPEARS and main.count(gear_kind) < 1); main.player.staff.visible = main.mode != "dead" and gear_kind == "" and not away
	fishing(dt); sketching(dt)
	if main.mode == "stars":
		var d := Vector2(Input.get_axis("ui_right", "ui_left") + float(Input.is_key_pressed(KEY_A)) - float(Input.is_key_pressed(KEY_D)), Input.get_axis("ui_down", "ui_up") + float(Input.is_key_pressed(KEY_W)) - float(Input.is_key_pressed(KEY_S)))
		if d and not main.robot: pan(d * dt * wide * 0.7)
		shoot_t -= dt
		if shoot:
			shoot.t += dt
			if shoot.t > 1.7: shoot = {}
		elif shoot_t <= 0: shoot_t = randf_range(14, 40); shoot = {"p": way(aim_.x + randf_range(-6, 6), aim_.y + randf_range(-3, 6)), "d": Vector2.from_angle(randf_range(0.4, 2.7)), "t": 0.0}
		if not main.is_night(): main.play(); main.say("The stars go out, one after another")
	if dome: dome.visible = main.is_night() and not main.player.under
	if tick <= 0:
		tick = 1.0
		var seen_ := {}
		if main.safe:
			for t in main.build.things: if t.kind in KNACKS and t.node.global_position.distance_to(main.player.position) < 9.0: seen_[t.kind] = true
		cosy = seen_.size()
	creep -= dt
	if creep <= 0: # you are the only one out here. So whose are those?
		creep = randf_range(80, 190)
		if main.is_night() and not main.safe and main.mode == "play" and main.fighting <= 0 and not main.player.wet:
			for i in 4: get_tree().create_timer(i * 0.52).timeout.connect(func() -> void: Kit.sfx("step", -13, 0.72))
