class_name Photo extends Node3D
# Film photography: a camera you put together, lenses that each see the world their own way, film to develop, an album, and frames for the wall.
# Every name and sentence is SUGGESTED, JC has not looked at them yet.
const LENS := ["plainlens", "tapelens", "flashlens", "reellens", "fliplens", "greenlens", "instantlens", "tinlens", "pinklens", "nightlens", "dreamlens"] # the number is the look in lens.gdshader
const BODIES := {"box": "Wooden box", "fold": "Folding", "reel": "Reel", "slab": "Slab", "clam": "Clam"}
const COLOURS := {"": Color(1.0, 0.66, 0.5), "reddye": Color(1.7, 0.35, 0.33), "orangedye": Color(1.9, 0.9, 0.35), "yellowdye": Color(1.9, 1.5, 0.45), "greendye": Color(0.55, 1.2, 0.5), "bluedye": Color(0.45, 0.75, 1.6), "purpledye": Color(1.0, 0.55, 1.6), "whitedye": Color(2.0, 1.95, 1.8), "blackdye": Color(0.4, 0.38, 0.42)}
const FILMS := ["film", "moonfilm", "fairyfilm"]
const CHARMS := ["", "farglass", "softshutter"]
const MOST := 48
const SIZE := Vector2i(320, 240)
var main: Node
var set_ := {"body": "box", "col": "", "lens": "plainlens", "charm": "", "film": "film"}
var album := [] # every picture, oldest first
var next_id := 1
var up := false # looking through it
var zoom := 1.0
var cool := 0.0
var flash_t := 0.0
var shut := 0.0 # the finder goes black for a moment
var dream := 0.0
var busy := false
var glass := SubViewport.new()
var sheet := ColorRect.new()
var stamp := Control.new()
var texs := {}
var page := 0
var open_ := 0 # the picture you are looking at closely
var sure := false
var chosen := 0 # which one goes into the next frame
var tick := 1.0
var stage: SubViewport
var turn_: Node3D
var stage_of := ""

func pack() -> Dictionary: return {"set": set_, "album": album, "next": next_id, "chosen": chosen}
func unpack(s: Dictionary) -> void: set_.merge(s.get("set", {}), true); album = s.get("album", []); next_id = s.get("next", 1 if not main.net.guest() else 1000000 + randi() % 100000000); chosen = s.get("chosen", 0)
func _ready() -> void:
	glass.size = SIZE; glass.disable_3d = true; glass.render_target_update_mode = SubViewport.UPDATE_DISABLED; add_child(glass)
	var sm := ShaderMaterial.new()
	sm.shader = load("res://shaders/lens.gdshader"); sheet.material = sm; sheet.size = SIZE; glass.add_child(sheet)
	sm.set_shader_parameter("src", main.view.get_texture())
	stamp.size = SIZE; stamp.draw.connect(draw_stamp); glass.add_child(stamp)

# ---------- what is on the camera ----------
func lens() -> String: return set_.lens if set_.lens == "plainlens" or main.count(set_.lens) > 0 else "plainlens"
func charm() -> String: return set_.charm if set_.charm != "" and main.count(set_.charm) > 0 else ""
func film() -> String:
	if main.count(set_.film) > 0: return set_.film
	for f in FILMS:
		if main.count(f) > 0: return f
	return ""
func waiting() -> int: return album.filter(func(q): return q.raw).size()
func shown() -> Array: return album.filter(func(q): return not q.get("gone", false))
var foreign := {} # pictures other wizards hung on these walls
func by_id(i: int) -> Dictionary:
	for q in album: if q.i == i: return q
	return foreign.get(i, {})
func tex_of(i: int) -> Texture2D:
	if not texs.has(i):
		var q := by_id(i)
		if not q: return Kit.tex("white")
		var im := Image.new()
		im.load_webp_from_buffer(q.img); if q.get("art", false): im = Painting.big(im)
		texs[i] = ImageTexture.create_from_image(im)
	return texs[i]
static func model(g: Geo, body: String, col: Color, glass_: Color) -> void: # looking along -z
	var brass := Color(1.0, 0.78, 0.4)
	var grey := Color(0.7, 0.74, 0.82)
	var ring := func(z0: float, z1: float, r0: float, r1: float, c: Color, y := 0.0) -> void: g.tube("pale", [Vector3(0, y, -z0), Vector3(0, y, -z1)], [r0, r1], 10, 1, c)
	var eye := func(z: float, r: float, y := 0.0) -> void: g.ball("white", Vector3(0, y, -z), Vector3(r, r, r * 0.35), 4, 10, 0, 1, 1, glass_); g.ball("white*glow", Vector3(-r * 0.35, y + r * 0.4, -z - r * 0.28), Vector3(r, r, r) * 0.16, 2, 5)
	match body:
		"fold":
			g.box("bark", Vector3.ZERO, Vector3(0.24, 0.17, 0.05), Vector3.ZERO, col)
			for s in [-1.0, 1.0]: g.box("pale", Vector3(s * 0.122, 0, 0), Vector3(0.008, 0.172, 0.054), Vector3.ZERO, brass)
			for i in 6: g.box("bark", Vector3(0, 0, -0.035 - i * 0.017), Vector3(0.14 - i * 0.012, 0.13 - i * 0.012, 0.012 if i % 2 else 0.018), Vector3.ZERO, Color(0.5, 0.36, 0.34) * (1.1 if i % 2 else 0.7))
			g.box("planks", Vector3(0, -0.078, -0.08), Vector3(0.12, 0.01, 0.13), Vector3.ZERO, Color(1.1, 0.8, 0.6)); g.box("pale", Vector3(0, 0, -0.137), Vector3(0.1, 0.1, 0.012), Vector3.ZERO, brass); ring.call(0.14, 0.17, 0.042, 0.038, brass); eye.call(0.168, 0.032); g.box("pale", Vector3(0.06, 0.1, 0), Vector3(0.05, 0.03, 0.035), Vector3.ZERO, brass)
		"reel":
			g.box("bark", Vector3(0, 0, 0), Vector3(0.09, 0.17, 0.24), Vector3.ZERO, col); g.box("pale", Vector3(0, 0, 0), Vector3(0.095, 0.02, 0.245), Vector3.ZERO, grey)
			for z in [-0.06, 0.07]: g.tube("pale", [Vector3(-0.022, 0.15, z), Vector3(0.022, 0.15, z)], [0.066, 0.066], 12, 1, grey * 0.8); for s in [-1.0, 1.0]: g.cap("pale", Vector3(s * 0.022, 0.15, z), 0.066, 12, Vector3(0, 0, s * -PI / 2), grey); g.ball("pale", Vector3(s * 0.024, 0.15, z), Vector3(0.012, 0.018, 0.018), 3, 6, 0, 1, 1, brass)
			ring.call(0.12, 0.2, 0.04, 0.045, grey); eye.call(0.198, 0.037); g.tube("oldplanks", [Vector3(0, -0.085, 0.03), Vector3(0, -0.22, 0.06)], [0.028, 0.032], 7, 1, Color(0.9, 0.62, 0.5))
		"slab":
			g.box("pale", Vector3.ZERO, Vector3(0.24, 0.14, 0.045), Vector3.ZERO, col * 0.62); g.box("pale", Vector3(0, -0.005, -0.024), Vector3(0.232, 0.1, 0.004), Vector3.ZERO, grey); ring.call(0.024, 0.05, 0.048, 0.044, grey * 1.15); eye.call(0.048, 0.034)
			g.box("white*glow", Vector3(0.078, 0.042, -0.026), Vector3(0.05, 0.024, 0.008), Vector3.ZERO, Color(0.95, 0.97, 1.0)); g.box("pale", Vector3(0.07, 0.075, 0), Vector3(0.036, 0.012, 0.022), Vector3.ZERO, brass)
			g.box("white", Vector3(0, 0, 0.0235), Vector3(0.13, 0.095, 0.003), Vector3.ZERO, Color(0.16, 0.2, 0.26))
		"clam":
			g.box("pale", Vector3(0, -0.075, 0.012), Vector3(0.12, 0.16, 0.028), Vector3(0.18, 0, 0), col * 0.62); g.box("pale", Vector3(0, 0.09, -0.004), Vector3(0.12, 0.16, 0.022), Vector3(-0.12, 0, 0), col * 0.68); g.tube("pale", [Vector3(-0.05, 0.006, 0), Vector3(0.05, 0.006, 0)], [0.016, 0.016], 7, 1, grey)
			g.box("white*glow", Vector3(0, 0.095, 0.0085), Vector3(0.095, 0.115, 0.004), Vector3(-0.12, 0, 0), Color(0.5, 0.68, 0.85))
			for y in 4:
				for x in 3: g.box("white", Vector3(-0.034 + x * 0.034, -0.03 - y * 0.03, 0.034 - y * 0.0055), Vector3(0.026, 0.02, 0.006), Vector3(0.18, 0, 0), Color(0.88, 0.92, 0.98))
			g.tube("pale", [Vector3(0, 0.12, -0.016), Vector3(0, 0.12, -0.028)], [0.024, 0.022], 9, 1, grey); g.ball("white", Vector3(0, 0.12, -0.028), Vector3(0.017, 0.017, 0.006), 3, 8, 0, 1, 1, glass_); g.tube("pale", [Vector3(0.05, 0.16, -0.01), Vector3(0.05, 0.21, -0.015)], [0.007, 0.006], 5, 1, grey)
		_:
			g.box("bark", Vector3.ZERO, Vector3(0.2, 0.17, 0.15), Vector3.ZERO, col)
			for y in [-0.08, 0.08]: g.box("oldplanks", Vector3(0, y, 0), Vector3(0.212, 0.018, 0.162), Vector3.ZERO, Color(1.25, 0.9, 0.65))
			for x in [-0.1, 0.1]: g.box("oldplanks", Vector3(x, 0, 0), Vector3(0.016, 0.17, 0.162), Vector3.ZERO, Color(1.25, 0.9, 0.65))
			ring.call(0.075, 0.1, 0.066, 0.062, brass); ring.call(0.1, 0.15, 0.052, 0.056, brass); eye.call(0.148, 0.045); g.box("pale", Vector3(0, 0.115, 0.02), Vector3(0.055, 0.05, 0.08), Vector3.ZERO, brass); g.tube("pale", [Vector3(0.075, 0.09, -0.02), Vector3(0.075, 0.108, -0.02)], [0.014, 0.014], 7, 1, brass)
func glass_colour() -> Color: return [Color(0.3, 0.42, 0.62), Color(0.36, 0.3, 0.6), Color(0.75, 0.85, 1.0), Color(0.85, 0.5, 0.2), Color(0.3, 0.62, 0.8), Color(0.42, 0.6, 0.22), Color(0.72, 0.6, 0.5), Color(0.5, 0.48, 0.46), Color(0.95, 0.35, 0.62), Color(0.25, 0.8, 0.5), Color(0.62, 0.35, 0.8)][LENS.find(lens())]
func hold(g: Geo) -> Vector3: # in your hand
	var q := Geo.new()
	model(g, set_.body, COLOURS.get(set_.col, Color.WHITE), glass_colour())
	return Vector3(0, 0, -0.2)

# ---------- taking a picture ----------
func use(alt: bool) -> void:
	if alt: up = not up; Kit.sfx("click", -4); return
	if not up: up = true; Kit.sfx("click", -4); return
	snap()
func ready_to() -> bool:
	if busy or cool > 0: return false
	if film() == "": main.say("Out of film. The Camera Bench makes more"); Kit.sfx("nope", -8); return false
	if shown().size() >= MOST: main.say("The album is full. Throw a few away (P)"); Kit.sfx("nope", -8); return false
	return true
func snap() -> void:
	if not ready_to(): return
	var f := film()
	var who := subjects(main.player.cam)
	main.give(f, -1, false); cool = 0.9; busy = true
	if lens() == "flashlens": flash_t = 0.22; for i in 2: await get_tree().process_frame
	await take(f, who, main.player.position)
	if lens() == "flashlens": bang(9.0, 1.4)
	elif charm() != "softshutter": main.herd.startle(main.player.position, 5.0)
	busy = false
func subjects(c: Camera3D) -> Array: # who is in it
	var out := []
	for b in main.herd.all:
		if not b.alive or not b.visible or b.kind in out: continue
		var to: Vector3 = b.mid() - c.global_position
		if to.length() > 26.0 * maxf(zoom, 1.0) or to.normalized().dot(-c.global_basis.z) < cos(deg_to_rad(c.fov * 0.5)) or main.ray(c.global_position, b.mid(), 1 | 4): continue
		out.append(b.kind)
	return out
func aim_glass(size_: Vector2i, f: String) -> void: # get the picture ready to be drawn
	if glass.size != size_: glass.size = size_
	sheet.size = size_; stamp.size = size_; stamp.queue_redraw()
	var sm: ShaderMaterial = sheet.material
	sm.set_shader_parameter("wide", float(main.view.size.x) / main.view.size.y); sm.set_shader_parameter("shape", float(size_.x) / size_.y); sm.set_shader_parameter("look", LENS.find(lens()))
	sm.set_shader_parameter("night", 1.0 if main.is_night() else 0.0); sm.set_shader_parameter("lift", 2.0 if f == "moonfilm" and main.is_night() else 1.0)
func take(f: String, who: Array, from: Vector3) -> void:
	aim_glass(SIZE, f)
	glass.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	await get_tree().process_frame
	await RenderingServer.frame_post_draw
	if not is_inside_tree(): return
	var im := glass.get_texture().get_image()
	im.convert(Image.FORMAT_RGB8)
	Kit.sfx("shutter"); shut = 0.16
	var spot := ""
	for q in main.sites.plans.values():
		if q and not main.sites.state.get(q.cell, {}).has("skip") and Sites.covers(q, from.x, from.z, 14.0): spot = q.kind
	album.append({"i": next_id, "img": im.save_webp_to_buffer(true, 0.86), "raw": true, "lens": lens(), "at": from, "day": main.days, "clock": main.clock, "land": main.land.biome(from.x, from.z), "spot": spot, "who": who}); next_id += 1
	if f == "fairyfilm": develop()
	elif waiting() == 1: main.tip("develop", "Develop your film at the Camera Bench. Then it goes in the album (P)")
func develop() -> int:
	var n := 0
	for q in album:
		if not q.raw: continue
		q.raw = false; n += 1
		var old := album.filter(func(z): return not z.raw and z.i != q.i)
		main.magic.deed("develop"); main.magic.deed("thirdeye")
		if q.who: main.magic.deed("flashbulb")
		if not old.any(func(z): return z.land == q.land): main.magic.deed("stepin")
		if not old.any(func(z): return z.lens == q.lens): main.magic.deed("daydream")
	if n: Kit.sfx("plop"); chosen = album[-1].i; page = 99
	return n
func title(q: Dictionary) -> String:
	var a := "Your painting" if q.get("art", false) else ""
	if q.who: a = Hobby.name_of(q.who[0]) + (" and %s" % Hobby.name_of(q.who[1]) if q.who.size() > 1 else "")
	if q.get("self", false): a = "You" + (", and " + a if a else "")
	var land_: String = Relics.KINDS[q.spot][0] if Relics.KINDS.has(q.spot) else Biomes.NAMES[q.land]
	return a + ", " + land_ if a else land_
func bang(r: float, s: float) -> int: # light in their eyes
	var n := 0
	var c: Camera3D = main.player.cam
	for f in main.arts.foes(main.player.position + Vector3(0, 1, 0), r):
		var to: Vector3 = f.mid() - c.global_position
		if to.normalized().dot(-c.global_basis.z) < 0.35 or main.ray(c.global_position, f.mid(), 1 | 4): continue
		main.arts.hold(f, s); n += 1
	return n
func lamps() -> Array:
	return [[main.player.position + Vector3(0, 1.7, 0) - main.player.cam.global_basis.z * 0.6, Color(0.95, 1.0, 1.1) * (1.0 if main.is_night() else 0.3), 17.0]] if flash_t > 0 else []

# ---------- spells ----------
func spell(id: String, pw: int) -> bool:
	match id:
		"flashbulb":
			flash_t = 0.35; bang(13.0 + pw, 2.6 + pw * 0.5); Kit.sfx("shutter", 3, 0.7); Kit.sfx("star", -6, 1.6)
			var m: ShaderMaterial = main.frame.material
			create_tween().tween_method(func(v: float) -> void: m.set_shader_parameter("flash", v), 0.8, 0.0, 0.5)
		"develop":
			if waiting() == 0: main.say("There is nothing to develop"); return false
			var n := develop()
			main.fanfare("s_develop", "violet", "%d developed" % n, "Press P to look at the album")
		"stepin":
			var q := {}
			var h: Dictionary = main.aim(9.0, 1 | 4)
			if h and h.collider.has_meta("thing") and h.collider.get_meta("thing").has("pic"): q = by_id(h.collider.get_meta("thing").pic)
			if not q: q = by_id(chosen)
			if not q or q.raw: main.say("Aim at a photograph on a wall, or look at one in the album first (P)"); return false
			main.play(); main.travel(q.at)
		"thirdeye":
			if main.count("camera") < 1: main.say("It needs your camera"); return false
			if not ready_to(): return false
			portrait()
		"daydream": dream = 22.0 + pw * 4; main.arts.give("shade", dream); Kit.sfx("sigh", 0, 1.4)
	return true
func portrait() -> void: # the camera floats off, turns round, and takes one of you
	busy = true; cool = 1.5
	var f := film()
	var pl: Player = main.player
	main.give(f, -1, false)
	var fwd := -pl.global_basis.z
	var eye := pl.position + Vector3(0, 1.45, 0)
	var out := eye + fwd * 2.7 + pl.global_basis.x * 0.7 + Vector3(0, 0.15, 0)
	var wall: Dictionary = main.ray(eye, out, 1 | 2 | 4)
	if wall: out = eye.lerp(wall.position, 0.88)
	var who := Wizard.new()
	main.world.add_child(who); who.position = pl.position; who.rotation.y = pl.yaw; who.runes = main.hobby.sash; who.wear(main.look, ImageTexture.create_from_image(main.robe))
	var st := Staffs.build(main.look.staff)
	who.add_child(st); st.position = Vector3(0.42, 0.85, -0.18)
	var c := Camera3D.new()
	main.world.add_child(c); c.fov = 58; c.near = 0.06; c.far = 700; c.look_at_from_position(out, pl.position + Vector3(0, 1.12, 0)); c.current = true
	if lens() == "flashlens": flash_t = 0.3
	for i in 2: await get_tree().process_frame
	var seen_ := subjects(c)
	await take(f, seen_, pl.position)
	if album: album[-1].self = true
	who.queue_free(); c.queue_free()
	if main.mode == "play": pl.cam.current = true
	main.say("Click"); busy = false

# ---------- on the wall ----------
func hang() -> void:
	var q := by_id(chosen)
	if not q or q.raw: main.say("Pick a photograph in the album first (P)"); return
	var h: Dictionary = main.aim(6.0, 1 | 4)
	if not h or absf(h.normal.y) > 0.35 or h.collider.has_meta("temp") or h.collider.has_meta("thing"): main.say("Aim at a wall"); return
	var n: Vector3 = (h.normal * Vector3(1, 0, 1)).normalized()
	var side := Vector3.UP.cross(n)
	var mid: Vector3 = h.position + n * 0.012
	for x in [-0.44, 0.44]:
		for y in [-0.34, 0.34]:
			var e: Vector3 = mid + side * x + Vector3(0, y, 0)
			if not main.ray(e + n * 0.25, e - n * 0.3, 1 | 4): main.say("There is not enough wall there"); return
			if main.ray(mid + n * 0.2, e + n * 0.2, 1 | 4): main.say("Something is in the way"); return
	for t in main.build.things:
		if t.kind == "frame" and t.node.global_position.distance_to(mid - Vector3(0, 0.36, 0)) < 1.4:
			var d: Vector3 = t.node.global_position + Vector3(0, 0.36, 0) - mid
			if absf(d.dot(side)) < 0.94 and absf(d.y) < 0.74 and absf(d.dot(n)) < 0.3: main.say("Too close to the other one"); return
	main.give("frame", -1, false)
	var t: Dictionary = main.build.add_thing("frame", mid - Vector3(0, 0.36, 0), atan2(n.x, n.z))
	t.up = true; t.pic = chosen; dress(t); main.sites.moor(t, h.collider); Kit.sfx("wall", -4, 1.4)
static func frame_model(g: Geo) -> void: # stands on its lower edge, back against z = 0
	var c := Color(1.15, 0.8, 0.55)
	for s in [-1.0, 1.0]: g.box("oldplanks", Vector3(s * 0.43, 0.36, 0.025), Vector3(0.06, 0.72, 0.05), Vector3.ZERO, c); g.box("oldplanks", Vector3(0, 0.36 + s * 0.33, 0.026), Vector3(0.92, 0.06, 0.052), Vector3.ZERO, c * 1.1)
	g.box("white", Vector3(0, 0.36, 0.008), Vector3(0.82, 0.62, 0.014), Vector3.ZERO, Color(0.92, 0.9, 0.84))
func picture(id: int, w: float, z: float) -> MeshInstance3D:
	var quad := QuadMesh.new()
	quad.size = Vector2(w, w * 0.75)
	var n := MeshInstance3D.new()
	n.mesh = quad; n.position = Vector3(0, 0.36, z); n.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var s := ShaderMaterial.new()
	s.shader = Kit.solid; s.set_shader_parameter("tex", tex_of(id)); s.set_shader_parameter("glow", 0.12); n.material_override = s
	return n
func dress(t: Dictionary) -> void: t.node.add_child(picture(t.pic, 0.74, 0.02))
func watch_walls() -> void: # the wall may go before the picture does
	for t in main.build.things.duplicate():
		if t.kind != "frame" or not is_instance_valid(t.node) or t.node.global_position.distance_to(main.player.position) > 14.0: continue
		var c: Vector3 = t.node.global_transform * Vector3(0, 0.36, 0.0)
		if main.ray(c, c - t.node.global_basis.z * 0.4, 1 | 4): t.loose = 0; continue
		t.loose = t.get("loose", 0) + 1
		if t.loose < 3: continue
		main.build.drop_thing(t); main.give("frame", 1); main.say("A picture lost its wall. You caught it")

# ---------- every frame ----------
func _process(dt: float) -> void:
	if not main or not main.player or main.stopped() or main.mode == "menu" and not main.net.on: return
	cool = maxf(cool - dt, 0); flash_t = maxf(flash_t - dt, 0); shut = maxf(shut - dt, 0); dream = maxf(dream - dt, 0); tick -= dt
	if tick <= 0: tick = 1.0; watch_walls()
	if up and (main.mode != "play" or main.hand != "camera" or main.building or main.grab or main.mount): up = false
	if not up: zoom = 1.0
	main.player.cam.fov = lerpf(main.player.cam.fov, 72.0 / zoom if not up else rad_to_deg(2 * atan(tan(deg_to_rad(36)) / (zoom * 1.12))), 1.0 - exp(-14 * dt))
	var on: bool = up or dream > 0 and main.mode == "play"
	if on and not busy: aim_glass(SIZE if up else Vector2i(480, 270), film())
	glass.render_target_update_mode = SubViewport.UPDATE_ALWAYS if on or busy else SubViewport.UPDATE_DISABLED
	if main.mode == "camera": show_stage(dt)
	elif stage: stage.queue_free(); stage = null; stage_of = ""
func wheel(up_: bool) -> void: # looking through it
	zoom = clampf(zoom * (1.15 if up_ else 0.87), 1.0, 5.0 if charm() == "farglass" else 1.8)
func draw_stamp() -> void: # what cheap cameras write on your memories
	var f: Font = main.hud.font
	var h := int(main.clock * 24)
	var time_ := "%02d:%02d" % [h, int(main.clock * 1440) % 60]
	var s := stamp.size
	match lens():
		"tapelens":
			for q in [[Vector2(1.5, 1.5), Color(0, 0, 0, 0.5)], [Vector2.ZERO, Color(0.95, 0.97, 1.0, 0.92)]]:
				stamp.draw_string(f, Vector2(16, 28) + q[0], "REC", 0, -1, 15, q[1]); stamp.draw_string(f, Vector2(16, s.y - 34) + q[0], time_, 0, -1, 14, q[1]); stamp.draw_string(f, Vector2(16, s.y - 18) + q[0], "DAY %d" % (main.days + 1), 0, -1, 14, q[1])
			stamp.draw_circle(Vector2(56, 23), 4.5, Color(0.95, 0.15, 0.12, 0.95))
		"flashlens":
			var t := "%s  day %d" % [time_, main.days + 1]
			var w := f.get_string_size(t, 0, -1, 13).x
			stamp.draw_string(f, Vector2(s.x - w - 13, s.y - 13), t, 0, -1, 13, Color(0.35, 0.05, 0, 0.6)); stamp.draw_string(f, Vector2(s.x - w - 14, s.y - 14), t, 0, -1, 13, Color(1.0, 0.55, 0.12))
func draw_dream(h: Hud, W: float, H: float) -> void: h.draw_texture_rect(glass.get_texture(), Rect2(0, 0, W, H), false, Color(1, 1, 1, clampf(dream, 0, 1)))
func draw_finder(h: Hud, W: float, H: float) -> void:
	var hh := H * 0.80
	var r := Rect2(W / 2 - hh * 2 / 3, H * 0.455 - hh / 2, hh * 4 / 3, hh)
	var dark := Color(0.045, 0.035, 0.04)
	for q in [Rect2(0, 0, W, r.position.y), Rect2(0, r.end.y, W, H - r.end.y), Rect2(0, r.position.y, r.position.x, hh), Rect2(r.end.x, r.position.y, W - r.end.x, hh)]: h.draw_rect(q, dark)
	h.draw_texture_rect(glass.get_texture(), r, false, Color.WHITE if shut <= 0 else Color(0.02, 0.02, 0.02))
	h.draw_rect(r.grow(2), Color(0.32, 0.24, 0.2), false, 4)
	var l := Color(1, 1, 1, 0.5)
	var c := r.get_center()
	for sx in [-1.0, 1.0]:
		for sy in [-1.0, 1.0]: var p := c + Vector2(sx * r.size.x * 0.4, sy * r.size.y * 0.38); h.draw_line(p, p - Vector2(sx * 26, 0), l, 2); h.draw_line(p, p - Vector2(0, sy * 26), l, 2)
	h.draw_arc(c, 13, 0, TAU, 24, l, 1.5)
	var who := subjects(main.player.cam) if Engine.get_process_frames() % 6 == 0 else last_who
	last_who = who
	if who: h.text(Hobby.name_of(who[0]), c + Vector2(0, r.size.y * 0.34), 17, Color(1, 1, 1, 0.9))
	var y := r.end.y + (H - r.end.y) / 2
	var f := film()
	if f != "": h.draw_texture_rect(Kit.tex("i_" + f), Rect2(r.position.x, y - 18, 36, 36), false)
	h.text("%d left" % main.count(f) if f != "" else "No film", Vector2(r.position.x + 44, y), 18, Color.WHITE if f != "" else Color(1, 0.6, 0.5), false)
	h.text(h.note if h.note_t > 0 else "Left: take it. Wheel: closer. Right: lower the camera", Vector2(W / 2, y), 16, Color(1, 0.95, 0.78) if h.note_t > 0 else Color(0.85, 0.9, 1, 0.85))
	h.text(Kit.ITEMS[lens()][0], Vector2(r.end.x - h.font.get_string_size(Kit.ITEMS[lens()][0], 0, -1, 16).x, y), 16, Color(1, 0.94, 0.7), false)
var last_who := []

# ---------- the album ----------
func draw_album(h: Hud, W: float, H: float) -> void:
	h.veil(Color(0.01, 0.06, 0.09, 0.6)); h.pages.ribbon(W)
	var b := Rect2(W / 2 - 500, H / 2 - 270, 1000, 606)
	h.pane(b.grow(14), 4, 30) # black paper pages in a glass cover
	for s in 2: h.box_(Rect2(b.position.x + 2 + s * 501, b.position.y + 2, 495, b.size.y - 4), Color(0.10, 0.09, 0.11, 0.94), Color(0.32, 0.5, 0.56, 0.5), 16)
	h.glass("h_close", b.position + Vector2(b.size.x + 4, -4), 19, "red", "s_remove")
	var l := shown()
	if open_ and by_id(open_): close_up(h, b, by_id(open_)); return
	if l.is_empty(): # empty places for pictures, and where to start
		for i in 8: h.draw_set_transform(Vector2(b.position.x + 134 + (i % 4 / 2) * 500 + (i % 2) * 232, b.position.y + 152 + (i / 4) * 272), sin(i * 2.7) * 0.035); h.box_(Rect2(-100, -75, 200, 150), Color(1, 1, 1, 0.03), Color(1, 1, 1, 0.13), 6)
		h.draw_set_transform(Vector2.ZERO)
		h.box_(Rect2(W / 2 - 250, b.get_center().y - 74, 500, 148), Color(0.05, 0.17, 0.24), Color(0.55, 0.85, 0.95, 0.9), 30, 3); var t: Texture2D = h.show_.pic("camerabench")
		if t: h.draw_texture_rect(t, Rect2(W / 2 - 236, b.get_center().y - 62, 124, 124), false)
		h.text("No photographs yet", Vector2(W / 2 - 96, b.get_center().y - 12), 23, Pages.TITLE, false); h.text("Make a camera and film at a Camera Bench", Vector2(W / 2 - 96, b.get_center().y + 20), 15, Pages.SOFT, false); return
	page = clampi(page, 0, (l.size() - 1) / 8)
	for i in range(page * 8, mini(l.size(), page * 8 + 8)):
		var q: Dictionary = l[i]
		var k := i - page * 8
		var side := k / 4
		var c := Vector2(b.position.x + 134 + side * 500 + (k % 2) * 232, b.position.y + 152 + (k % 4 / 2) * 272)
		var tilt := sin(q.i * 2.7) * 0.035
		h.draw_set_transform(c, tilt); print_(h, q, 200.0); h.draw_set_transform(Vector2.ZERO)
		h.hots.append(["h_pic_%d" % q.i, Rect2(c - Vector2(108, 86), Vector2(216, 196)), 0])
		h.text(title(q).left(30) if not q.raw else "Not developed yet", c + Vector2(0, 104), 14, Color(0.93, 0.88, 0.78))
	h.text("%d of %d" % [l.size(), MOST], b.position + Vector2(b.size.x - 46, b.size.y - 18), 14, Color(0.7, 0.66, 0.6))
	if page > 0: h.glass("h_back", Vector2(b.position.x - 10, H / 2), 24, "gold", "s_prev")
	if (page + 1) * 8 < l.size(): h.glass("h_on", Vector2(b.end.x + 10, H / 2), 24, "gold", "s_next")
	if waiting() > 0: h.text("Develop film at the Camera Bench", Vector2(b.position.x + 250, b.end.y - 18), 15, Color(0.9, 0.86, 0.75))
func print_(h: Hud, q: Dictionary, w: float) -> void: # paper with a picture on it, round the middle
	var r := Rect2(-w / 2, -w * 0.375, w, w * 0.75)
	h.draw_rect(r.grow(w * 0.045), Color(0, 0, 0, 0.35)); h.draw_rect(r.grow(w * 0.035), Color(0.93, 0.91, 0.85))
	if q.raw: h.draw_rect(r, Color(0.2, 0.12, 0.09)); for i in 7: h.draw_rect(Rect2(r.position.x + w * (0.035 + i * 0.14), r.position.y + 5, w * 0.08, 8), Color(0.42, 0.27, 0.18)); h.draw_rect(Rect2(r.position.x + w * (0.035 + i * 0.14), r.end.y - 13, w * 0.08, 8), Color(0.42, 0.27, 0.18))
	else: h.draw_texture_rect(tex_of(q.i), r, false)
	var corner := w * 0.07
	for s in [Vector2(-1, -1), Vector2(1, -1), Vector2(1, 1), Vector2(-1, 1)]:
		var p: Vector2 = s * (r.size / 2 + Vector2.ONE * w * 0.045)
		h.draw_colored_polygon(PackedVector2Array([p, p - Vector2(s.x * corner, 0), p - Vector2(0, s.y * corner)]), Color(0.35, 0.26, 0.2))
func close_up(h: Hud, b: Rect2, q: Dictionary) -> void:
	var c := Vector2(b.position.x + 372, b.position.y + 282)
	h.draw_set_transform(c); print_(h, q, 620.0); h.draw_set_transform(Vector2.ZERO)
	var x := b.position.x + 744
	var y := b.position.y + 60
	for w in h.wrap_text(title(q) if not q.raw else "Not developed yet", 230, 21): h.text(w, Vector2(x, y), 21, Color(1, 0.94, 0.78), false); y += 28
	h.text("Day %d" % (q.day + 1), Vector2(x, y + 6), 16, Color(0.85, 0.8, 0.72), false); h.text(Kit.ITEMS[q.lens][0] if not q.get("art", false) else "Painted by you", Vector2(x, y + 32), 16, Color(0.85, 0.8, 0.72), false); y += 84
	if not q.raw:
		h.cap("h_hang", Rect2(x, y, 226, 42), "Hang it on a wall", 17, main.count("frame") > 0); h.text("You have %d frames" % main.count("frame") if main.count("frame") else "Frames come from a Woodbench", Vector2(x + 113, y + 58), 14, Color(0.8, 0.76, 0.7)); y += 86
		if main.magic.known.has("stepin"): h.cap("h_step", Rect2(x, y, 226, 42), "Step inside", 17, main.magic.can("stepin")); y += 62
	h.cap("h_bin", Rect2(x, b.end.y - 118, 226, 38), "Really throw it away?" if sure else "Throw it away", 15)
	h.cap("h_shut", Rect2(x, b.end.y - 66, 226, 42), "Back to the album", 17)

# ---------- putting your camera together ----------
func show_stage(dt: float) -> void:
	var key_ := str(set_) + lens()
	if not stage:
		stage = SubViewport.new(); stage.size = Vector2i(200, 160); stage.own_world_3d = true; stage.transparent_bg = true; add_child(stage)
		var c := Camera3D.new()
		c.position = Vector3(0, 0.12, 0.62); c.rotation.x = -0.17; c.fov = 40; stage.add_child(c); turn_ = Node3D.new(); stage.add_child(turn_); turn_.rotation.y = PI + 0.5
	if stage_of != key_:
		stage_of = key_
		for c in turn_.get_children(): c.queue_free()
		var g := Geo.new()
		model(g, set_.body, COLOURS.get(set_.col, Color.WHITE), glass_colour()); Kit.show_mesh(g.mesh({"glow": 0.8}), turn_)
	turn_.rotation.y += dt * 0.6
func draw_bench(h: Hud, W: float, H: float) -> void:
	var b := Rect2(W / 2 - 430, H / 2 - 262, 860, 470)
	var o := b.position
	h.pane(b, 4); h.text("Your camera", o + Vector2(38, 36), 25, Color(1, 0.94, 0.7), false); h.glass("h_close", o + Vector2(b.size.x - 8, 10), 19, "red", "s_remove")
	h.draw_rect(Rect2(o + Vector2(30, 70), Vector2(330, 264)), Color(0.05, 0.07, 0.16, 0.8))
	if stage: h.draw_texture_rect(stage.get_texture(), Rect2(o + Vector2(30, 70), Vector2(330, 264)), false)
	var about := {"plainlens": "Plain glass. Warm, a little grain", "pinklens": "Every leaf turns pink", "nightlens": "Sees in the dark", "dreamlens": "Two pictures on one piece of film"}
	var say_: String = about.get(lens(), Craft.ABOUT.get(lens(), ""))
	h.text(Kit.ITEMS[lens()][0], o + Vector2(195, 362), 19, Color(1, 0.94, 0.7)); var y := 390.0
	for w in h.wrap_text(say_, 330, 15): h.text(w, o + Vector2(195, y), 15, Color(0.85, 0.92, 1)); y += 21
	var x := 392.0
	h.text("Body", o + Vector2(x, 84), 16, Color(1, 0.9, 0.6), false)
	for i in BODIES.size(): var k: String = BODIES.keys()[i]; h.cap("h_set_body_" + k, Rect2(o + Vector2(x + i * 88, 98), Vector2(84, 32)), BODIES[k].replace("Wooden box", "Box"), 14, set_.body == k)
	h.text("Leather", o + Vector2(x, 154), 16, Color(1, 0.9, 0.6), false)
	for i in COLOURS.size():
		var k: String = COLOURS.keys()[i]
		var p: Vector2 = o + Vector2(x + 20 + i * 48, 186)
		if set_.col == k: h.draw_circle(p, 21, Color(1, 0.9, 0.5))
		h.draw_circle(p, 17, Color(0.05, 0.05, 0.1)); var c: Color = COLOURS[k]; h.draw_circle(p, 15, Color(c.r * 0.5, c.g * 0.42, c.b * 0.42)); h.hots.append(["h_set_col_" + k, p, 20])
	h.text("Lens", o + Vector2(x, 226), 16, Color(1, 0.9, 0.6), false)
	for i in LENS.size():
		var own: bool = i == 0 or main.count(LENS[i]) > 0
		h.glass("h_set_lens_" + LENS[i] if own else "", o + Vector2(x + 24 + (i % 7) * 62, 262 + (i / 7) * 56), 25, "gold" if lens() == LENS[i] else "blue", "i_" + LENS[i] if own else "s_unknown", Kit.ITEMS[LENS[i]][0] if own else "", lens() == LENS[i], not own)
	h.text("Fitting", o + Vector2(x, 360), 16, Color(1, 0.9, 0.6), false); h.text("Film", o + Vector2(x + 220, 360), 16, Color(1, 0.9, 0.6), false)
	for i in CHARMS.size():
		var k: String = CHARMS[i]
		var own: bool = k == "" or main.count(k) > 0
		h.glass("h_set_charm_" + k if own else "", o + Vector2(x + 24 + i * 62, 396), 25, "gold" if charm() == k else "blue", ("i_" + k if k else "s_remove") if own else "s_unknown", (Kit.ITEMS[k][0] if k else "Nothing") if own else "", charm() == k, not own)
	for i in FILMS.size():
		var k: String = FILMS[i]
		var own: bool = main.count(k) > 0
		h.glass("h_set_film_" + k if own else "", o + Vector2(x + 244 + i * 62, 396), 25, "gold" if film() == k else "blue", "i_" + k, Kit.ITEMS[k][0], film() == k, not own); h.text(str(main.count(k)), o + Vector2(x + 262 + i * 62, 416), 14)

func press(id: String) -> void:
	if id.begins_with("h_set_"):
		var q := id.trim_prefix("h_set_").split("_", true, 1)
		set_[q[0]] = q[1]; Kit.sfx("click"); main.hobby.gear_kind = "-"
	elif id.begins_with("h_pic_"):
		open_ = int(id.trim_prefix("h_pic_")); sure = false; Kit.sfx("page")
		if not by_id(open_).raw: chosen = open_
	elif id == "h_back": page -= 1; Kit.sfx("page")
	elif id == "h_on": page += 1; Kit.sfx("page")
	elif id == "h_shut": open_ = 0; Kit.sfx("page")
	elif id == "h_hang":
		if main.count("frame") < 1: Kit.sfx("nope", -6); return
		chosen = open_; main.play(); main.building = false; main.sel = -1; main.hand = "frame"; main.say("Aim at a wall and click")
	elif id == "h_step":
		chosen = open_
		if main.magic.can("stepin"): main.play(); main.magic.cast("stepin", false, true)
	elif id == "h_bin":
		if not sure: sure = true; return
		var q := by_id(open_)
		if main.build.things.any(func(t): return t.get("pic", 0) == open_): q.gone = true # one still hangs somewhere
		else: album.erase(q); texs.erase(open_)
		open_ = 0; sure = false; Kit.sfx("page", 0, 0.7)
func open_album(i := 0) -> void: open_ = i; sure = false; main.open("album"); Kit.sfx("page")
