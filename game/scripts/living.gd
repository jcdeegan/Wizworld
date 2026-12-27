class_name Living extends Node3D
# The air of each land and its weather: what falls, what drifts, what it does to the light, and small marks you leave. SUGGESTED numbers.
const SKY := { # what the weather can be, and how often. "" is fair
	Biomes.HOME: {"": 60, "rain": 22, "storm": 6, "wind": 3}, Biomes.BEACH: {"": 74, "rain": 14, "storm": 6, "wind": 4}, Biomes.MARSH: {"": 40, "rain": 42, "storm": 10}, Biomes.JUNGLE: {"": 40, "rain": 44, "storm": 14},
	Biomes.FIELDS: {"": 62, "rain": 18, "wind": 8, "hail": 4, "storm": 5}, Biomes.REDWOOD: {"": 62, "rain": 28, "storm": 4}, Biomes.FUNGI: {"": 70, "rain": 26}, Biomes.BEAN: {"": 66, "wind": 14, "rain": 18},
	Biomes.SNOWPINE: {"": 42, "snow": 50, "wind": 4}, Biomes.ICELAKE: {"": 44, "snow": 46, "hail": 5, "wind": 4}, Biomes.LAKE: {"": 64, "rain": 24, "hail": 3, "storm": 5}, Biomes.OVERGROWN: {"": 56, "rain": 34, "storm": 6},
	Biomes.POND: {"": 64, "rain": 30}, Biomes.OCEAN: {"": 54, "rain": 24, "storm": 14, "wind": 6}, Biomes.TROPIC: {"": 74, "rain": 16, "storm": 8}, Biomes.DESERT: {"": 74, "sand": 18, "wind": 6, "rain": 1}, Biomes.HELL: {"": 100}}
const LOOK := { # fog colour, how far you see, sun, clouds, wind, words when it starts
	"": [Color(1, 1, 1), 1.0, 1.0, 0.0, 1.0, ""], "rain": [Color(0.80, 0.86, 0.93), 0.82, 0.62, 0.75, 1.4, "It starts to rain"], "storm": [Color(0.56, 0.61, 0.72), 0.70, 0.36, 1.0, 2.3, "Thunder, not far off"],
	"snow": [Color(1.06, 1.08, 1.12), 0.72, 0.75, 0.7, 1.0, "Snow"], "wind": [Color(1.0, 0.98, 0.94), 0.95, 0.92, 0.35, 3.6, "The wind is getting up"], "sand": [Color(1.12, 0.82, 0.50), 0.27, 0.55, 0.6, 3.8, "Sand in the air. Find some shelter"],
	"hail": [Color(0.80, 0.86, 0.95), 0.80, 0.55, 0.95, 1.8, "Hail. Get under something"]}
# what hangs in the air on a quiet day: texture, colours, size, how many, way, wander, glow, spin, only at night (1) or by day (2)
const AIR := {
	Biomes.HOME: ["speck", Color(1.0, 0.95, 0.7), Color(1.0, 0.9, 0.6), 0.035, 0.30, Vector3(0.1, 0.02, 0.05), 0.8, 0.7, 0.0, 2], Biomes.FIELDS: ["fluff", Color(1, 1, 0.95), Color(1, 0.97, 0.8), 0.07, 0.42, Vector3(0.35, 0.03, 0.12), 1.0, 0.5, 0.6, 2],
	Biomes.FUNGI: ["speck", Color(0.85, 0.55, 1.0), Color(0.45, 1.0, 0.9), 0.055, 1.0, Vector3(0.05, 0.14, 0.02), 1.1, 1.0, 0.0, 0], Biomes.REDWOOD: ["speck", Color(1.0, 0.85, 0.55), Color(0.9, 1.0, 0.7), 0.035, 0.5, Vector3(0.04, -0.05, 0.03), 0.9, 0.6, 0.0, 0],
	Biomes.OVERGROWN: ["aleaf", Color(1.2, 0.85, 0.35), Color(0.85, 1.0, 0.45), 0.13, 0.22, Vector3(0.3, -0.55, 0.15), 1.4, 0.1, 1.0, 0], Biomes.JUNGLE: ["speck", Color(0.8, 1.0, 0.6), Color(1.0, 0.95, 0.6), 0.04, 0.5, Vector3(0.03, 0.03, 0.02), 1.0, 0.6, 0.0, 0],
	Biomes.BEAN: ["abean", Color(0.75, 0.32, 0.22), Color(0.5, 0.75, 0.3), 0.13, 0.10, Vector3(2.4, -0.25, 0.8), 1.2, 0.1, 1.6, 0], Biomes.SNOWPINE: ["speck", Color(1, 1, 1), Color(0.85, 0.94, 1.0), 0.03, 0.5, Vector3(0.15, -0.22, 0.05), 0.7, 0.9, 0.0, 0],
	Biomes.ICELAKE: ["speck", Color(0.9, 0.97, 1), Color(0.75, 0.9, 1.0), 0.03, 0.5, Vector3(0.2, -0.12, 0.08), 0.7, 1.0, 0.0, 0], Biomes.DESERT: ["speck", Color(1.0, 0.82, 0.5), Color(0.95, 0.75, 0.45), 0.035, 0.4, Vector3(1.3, 0.0, 0.4), 0.8, 0.2, 0.0, 0],
	Biomes.MARSH: ["speck", Color(0.75, 0.9, 0.5), Color(0.6, 0.8, 0.5), 0.04, 0.45, Vector3(0.03, 0.05, 0.02), 1.2, 0.5, 0.0, 0], Biomes.POND: ["fluff", Color(1, 1, 0.92), Color(1, 0.9, 0.95), 0.06, 0.30, Vector3(0.2, 0.02, 0.1), 1.0, 0.5, 0.5, 2],
	Biomes.LAKE: ["fluff", Color(1, 1, 0.95), Color(1, 1, 0.9), 0.05, 0.18, Vector3(0.25, 0.02, 0.1), 1.0, 0.5, 0.5, 2],
	Biomes.HELL: ["speck", Color(1.0, 0.5, 0.12), Color(1.0, 0.8, 0.3), 0.045, 1.0, Vector3(0.25, 0.85, 0.1), 1.3, 1.0, 0.0, 0]}
var main: Node
var now := "" # the weather
var amt := 0.0 # how much of it there is
var left := 100.0
var land_ := -1
var look := [Color.WHITE, 1.0, 1.0, 0.0, 1.0] # what light() uses, always easing
var falls := {} # the layers
var cover := Image.create_empty(24, 24, false, Image.FORMAT_RF)
var cover_tex: ImageTexture
var scan := 0
var flash := 0.0
var bolt := 9.0
var hail_t := 0.0
var shake_t := 0.0 # an earthquake, while above zero
var star := -9.0
var star_next := 40.0
var dawn := 0.0 # the northern lights
var seen_wet := false
var prints: MultiMeshInstance3D
var print_i := 0
var foot := 1.0
var breath_t := 2.0
var rings: MultiMeshInstance3D
var ring_i := 0
var puffs := {}
var flocks: Array[Dictionary] = []
var tick := 0.0
var beds := {}
var gust := 1.0
var t := 0.0
var skin := -1 # which land the drifting layer is dressed for

func _ready() -> void:
	cover.fill(Color(-99, 0, 0)); cover_tex = ImageTexture.create_from_image(cover)
	layer("fall", 1700, Vector3(19, 12, 19)); layer("air", 260, Vector3(34, 14, 34)); layer("blow", 200, Vector3(34, 10, 34)); layer("lights", 150, Vector3(44, 5, 44))
	prints = marks(90, "print"); rings = marks(70, "ring")
	for i in 2: # far away, and always far away
		var f := {"n": [], "a": randf() * TAU, "up": 0.36 + 0.14 * i, "v": 0.010 * (1 if i else -1), "off": randf() * 200.0}
		for k in 9:
			var g := SurfaceTool.new()
			g.begin(Mesh.PRIMITIVE_TRIANGLES)
			for p in [Vector3(0, 0, -0.5), Vector3(-2.3, 0, 0.5), Vector3(0, 0, 0.4), Vector3(0, 0, -0.5), Vector3(0, 0, 0.4), Vector3(2.3, 0, 0.5)]: g.add_vertex(p)
			var n := MeshInstance3D.new()
			n.mesh = g.commit(); var sm := ShaderMaterial.new(); sm.shader = load("res://shaders/far.gdshader"); sm.render_priority = -90; n.material_override = sm; n.extra_cull_margin = 5.0
			n.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; add_child(n); f.n.append(n)
		flocks.append(f)
	for b in ["rainbed", "windbed"]:
		var a := AudioStreamPlayer.new()
		var s: AudioStreamWAV = load("res://sound/%s.wav" % b)
		s.loop_mode = AudioStreamWAV.LOOP_FORWARD; s.loop_end = int(s.get_length() * s.mix_rate); a.stream = s; a.volume_db = -60; add_child(a); a.play(); beds[b] = a
func layer(k: String, n: int, box: Vector3) -> void:
	var mm := MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D; mm.use_custom_data = true; mm.mesh = QuadMesh.new(); mm.instance_count = n
	for i in n: mm.set_instance_transform(i, Transform3D()); mm.set_instance_custom_data(i, Color(randf(), randf(), randf(), randf()))
	var m := MultiMeshInstance3D.new()
	var s := ShaderMaterial.new()
	s.shader = load("res://shaders/air.gdshader"); s.set_shader_parameter("box", box); s.set_shader_parameter("cover", cover_tex); s.set_shader_parameter("tex", Kit.tex("speck"))
	m.multimesh = mm; m.material_override = s; m.custom_aabb = AABB(Vector3(-1e6, -1e4, -1e6), Vector3(2e6, 2e4, 2e6)); m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; m.visible = false
	add_child(m); falls[k] = {"n": m, "m": s, "drift": Vector3.ZERO, "way": Vector3.ZERO, "amt": 0.0}
func marks(n: int, tex: String) -> MultiMeshInstance3D: # things that lie flat on the ground
	var mm := MultiMesh.new()
	var q := QuadMesh.new()
	q.orientation = PlaneMesh.FACE_Y
	mm.transform_format = MultiMesh.TRANSFORM_3D; mm.use_colors = true; mm.mesh = q; mm.instance_count = n
	for i in n: mm.set_instance_transform(i, Transform3D(Basis.from_scale(Vector3.ONE * 0.0001), Vector3(0, -99, 0))); mm.set_instance_color(i, Color.WHITE)
	var m := MultiMeshInstance3D.new()
	m.multimesh = mm; m.material_override = Kit.mat(tex); m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; m.custom_aabb = AABB(Vector3(-1e6, -1e4, -1e6), Vector3(2e6, 2e4, 2e6)); add_child(m)
	return m
func dress(k: String, tex: String, c: Color, c2: Color, size: Vector2, way: Vector3, opts := {}) -> void:
	var f: Dictionary = falls[k]
	f.way = way
	for q in {"tex": Kit.tex(tex), "tint": c, "tint2": c2, "size": size, "way": way.normalized() if way != Vector3.ZERO else Vector3.UP, "streak": opts.get("streak", 0.0), "wander": opts.get("wander", 0.0), "glow": opts.get("glow", 0.0), "spin": opts.get("spin", 0.0), "blink": opts.get("blink", 0.0), "low": 0.05}.keys():
		f.m.set_shader_parameter(q, {"tex": Kit.tex(tex), "tint": c, "tint2": c2, "size": size, "way": way.normalized() if way != Vector3.ZERO else Vector3.UP, "streak": opts.get("streak", 0.0), "wander": opts.get("wander", 0.0), "glow": opts.get("glow", 0.0), "spin": opts.get("spin", 0.0), "blink": opts.get("blink", 0.0), "low": 0.05}[q])
func raining() -> bool: return now in ["rain", "storm"] and amt > 0.3
func set_weather(k: String, secs := 120.0) -> void:
	if now in ["rain", "storm"] and k == "" and amt > 0.5 and randf() < 0.7 and not (main.net.guest() and main.net.near(260)): main.lucky.begin()
	if k == now: left = secs; return
	now = k; left = secs; amt = 0.0
	match k:
		"rain": dress("fall", "speck", Color(0.72, 0.84, 0.98), Color(0.6, 0.74, 0.9), Vector2(0.016, 0.62), Vector3(1.2, -16, 0.4), {"streak": 1.0, "glow": 0.35})
		"storm": dress("fall", "speck", Color(0.68, 0.8, 0.96), Color(0.55, 0.68, 0.86), Vector2(0.018, 0.85), Vector3(5.5, -18, 2.0), {"streak": 1.0, "glow": 0.35})
		"snow": dress("fall", "flake", Color(1, 1, 1), Color(0.9, 0.95, 1.0), Vector2(0.075, 0.075), Vector3(0.7, -1.5, 0.3), {"wander": 0.7, "glow": 0.4})
		"hail": dress("fall", "speck", Color(0.95, 0.98, 1), Color(0.8, 0.9, 1.0), Vector2(0.06, 0.06), Vector3(1.0, -15, 0.3), {"glow": 0.3})
		"sand": dress("fall", "speck", Color(0.96, 0.76, 0.46), Color(0.84, 0.62, 0.36), Vector2(0.03, 0.75), Vector3(15, -0.8, 5), {"streak": 1.0, "glow": 0.2})
	if k != "" and main.mode == "play" and main.hud.note_t <= 0: main.say(LOOK[k][5])
func quake(secs := 9.0) -> void:
	shake_t = secs; Kit.sfx("rumble", 4); main.herd.startle(main.player.position, 60.0); main.critters.spook(main.player.position, 60.0); main.say("The ground is moving")
func sheltered() -> bool:
	var p: Vector3 = main.player.position
	return main.build.room_at(p) >= 0 or not main.ray(p + Vector3(0, 1.7, 0), p + Vector3(0, 9, 0), 2 | 4).is_empty()
func open_sky(p: Vector3) -> bool: return main.build.room_at(p) < 0 and main.ray(p + Vector3(0, 0.6, 0), p + Vector3(0, 12, 0), 4).is_empty()

func _process(dt: float) -> void:
	if not main or not main.player or not main.view.get_camera_3d(): return
	var live: bool = not main.stopped()
	var eye: Vector3 = main.view.get_camera_3d().global_position
	var at: int = main.land.biome(eye.x, eye.z) if main.mode != "title" else 0
	var night: bool = main.is_night()
	t += dt
	if live:
		left -= dt
		if at != land_: land_ = at; if not SKY[at].has(now): left = minf(left, 4.0)
		if left <= 0: pick(at)
	amt = move_toward(amt, 1.0, dt / 9.0)
	var l: Array = LOOK[now]
	var e := 1.0 - exp(-dt * 0.28)
	look = [look[0].lerp(l[0], e), lerpf(look[1], l[1], e), lerpf(look[2], l[2], e), lerpf(look[3], l[3], e), lerpf(look[4], l[4], e)]
	gust = look[4] * (1.0 + 0.35 * sin(t * 0.7) * sin(t * 0.23)); RenderingServer.global_shader_parameter_set("wind_now", gust)
	flash = maxf(flash - dt * 3.2, 0.0); dawn = move_toward(dawn, 1.0 if night and at in [Biomes.SNOWPINE, Biomes.ICELAKE] and now == "" else 0.0, dt * 0.12)
	var sky: ShaderMaterial = main.sky.mesh.material
	sky.set_shader_parameter("clouds", look[3]); sky.set_shader_parameter("dawn", dawn)
	star_next -= dt
	if star_next <= 0: star_next = randf_range(25, 90); star = 0.0; sky.set_shader_parameter("star_a", randf() * TAU)
	star += dt; sky.set_shader_parameter("star_t", star if night and now == "" else 9.0)
	layers(dt, eye, at, night); roofs(eye); fly(dt, eye, night)
	var vol := linear_to_db(maxf(Kit.volume, 0.001))
	var damp: float = -9.0 if main.build.room_at(main.player.position) >= 0 else 0.0
	beds.rainbed.volume_db = move_toward(beds.rainbed.volume_db, (-7.0 if now == "storm" else -11.0) + damp + vol if now in ["rain", "storm", "hail"] and main.mode != "title" else -60.0, dt * 12)
	beds.windbed.volume_db = move_toward(beds.windbed.volume_db, -8.0 + damp + vol if now in ["wind", "sand", "storm"] and main.mode != "title" else -60.0, dt * 12)
	if live: happen(dt, eye, at, night)
func pick(at: int) -> void:
	if now != "": set_weather("", randf_range(150, 330)); return
	if randf() < 0.012 and main.mode == "play": quake(); left = 200; return # rarest of all
	var l: Dictionary = SKY[at]
	var n: float = randf() * l.values().reduce(func(a, b): return a + b, 0)
	for k in l:
		n -= l[k]
		if n <= 0:
			if k == "": left = randf_range(90, 200)
			else: set_weather(k, randf_range(70, 170) if k != "hail" else randf_range(35, 60))
			return
func layers(dt: float, eye: Vector3, at: int, night: bool) -> void:
	if at != skin:
		if falls.air.amt <= 0.01: # only changed while nobody can see it
			skin = at
			if AIR.has(at): var a: Array = AIR[at]; dress("air", a[0], a[1], a[2], Vector2.ONE * a[3], a[5], {"wander": a[6], "glow": a[7], "spin": a[8]})
			dress("lights", "speck", Color(0.85, 1.0, 0.35), Color(1.0, 0.9, 0.35), Vector2.ONE * 0.07, Vector3(0.02, 0, 0.02), {"wander": 1.7, "glow": 1.0, "blink": 0.62})
			dress("blow", "abean" if at == Biomes.BEAN else ("speck" if at in [Biomes.DESERT, Biomes.BEACH, Biomes.SNOWPINE, Biomes.ICELAKE] else "aleaf"), Color(0.8, 0.3, 0.2) if at == Biomes.BEAN else (Color(1, 0.8, 0.5) if at == Biomes.DESERT else Color(0.95, 0.95, 0.6)), Color(0.45, 0.7, 0.28) if at == Biomes.BEAN else Color(1.0, 0.72, 0.35), Vector2.ONE * 0.13, Vector3(9.5, -0.5, 3.4), {"wander": 1.0, "glow": 0.15, "spin": 3.0})
	var wet: bool = main.player.under or main.mode in ["title", "wizard"]
	var want := {"fall": amt if now not in ["", "wind"] else 0.0, "air": 0.0, "blow": amt if now == "wind" else (0.35 if now == "storm" else 0.0), "lights": 0.0}
	if at == skin and AIR.has(at) and now not in ["rain", "storm", "hail", "sand", "snow"] and not (AIR[at][9] == 2 and night): want.air = AIR[at][4]
	if at == skin and night and now in ["", "wind"] and at in [Biomes.HOME, Biomes.FIELDS, Biomes.MARSH, Biomes.POND, Biomes.OVERGROWN, Biomes.LAKE, Biomes.JUNGLE]: want.lights = 0.75
	for k in falls:
		var f: Dictionary = falls[k]
		f.amt = move_toward(f.amt, want[k] if not wet else 0.0, dt * (0.35 if k != "fall" else 0.2) * (1.0 if not wet else 9.0)); f.n.visible = f.amt > 0.005
		f.drift += f.way * dt
		if not f.n.visible: continue
		f.m.set_shader_parameter("amount", f.amt); f.m.set_shader_parameter("drift", f.drift); f.m.set_shader_parameter("eye", eye if k != "lights" else Vector3(eye.x, main.land.y(eye.x, eye.z) + 1.9, eye.z))
func roofs(eye: Vector3) -> void: # 14 squares a frame. It all comes round again in under a second
	var o := Vector2i(floori(eye.x / 1.5), floori(eye.z / 1.5))
	for i in 14:
		scan = (scan + 1) % 576
		var c := o + Vector2i(scan % 24 - 12, scan / 24 - 12)
		var x := (c.x + 0.5) * 1.5
		var z := (c.y + 0.5) * 1.5
		var h: Dictionary = main.ray(Vector3(x, eye.y + 16, z), Vector3(x, eye.y - 9, z), 4)
		cover.set_pixel(posmod(c.x, 24), posmod(c.y, 24), Color(h.position.y if h else -99.0, 0, 0))
	cover_tex.update(cover)
func fly(dt: float, eye: Vector3, night: bool) -> void:
	for f in flocks:
		f.a += f.v * dt; f.off += dt
		var on: bool = not night and look[3] < 0.5 and fmod(f.off, 200.0) < 130.0 and not main.player.under and main.mode != "wizard"
		var d := Vector3(cos(f.a) * cos(f.up), sin(f.up), sin(f.a) * cos(f.up))
		var way := Vector3(-sin(f.a), 0, cos(f.a)) * signf(f.v)
		var out := Vector3(cos(f.a), 0, sin(f.a))
		for i in 9:
			var n: MeshInstance3D = f.n[i]
			n.visible = on
			if on: var arm := (i + 1) / 2; var s := 1.0 if i % 2 else -1.0; n.global_position = eye + d * 330.0 - way * arm * 7.0 + out * arm * s * 6.0 + Vector3(0, sin(f.off * 0.6 + i) * 1.4 + arm * s * 1.6, 0); n.look_at(n.global_position + way, Vector3.UP)

func happen(dt: float, eye: Vector3, at: int, night: bool) -> void:
	var p: Player = main.player
	if now == "storm" and amt > 0.4:
		bolt -= dt
		if bolt <= 0: bolt = randf_range(5, 17); flash = 1.0; get_tree().create_timer(randf_range(0.3, 1.6)).timeout.connect(func() -> void: Kit.sfx("thunder", randf_range(-9, 0), randf_range(0.6, 0.95)))
	hail_t -= dt
	if now in ["hail", "sand"] and amt > 0.5 and hail_t <= 0 and main.mode == "play":
		hail_t = 1.6
		if not sheltered() and not p.under: main.damage(2.0 if now == "hail" else 1.0)
	if shake_t > 0:
		shake_t -= dt; p.shake = maxf(p.shake, minf(shake_t * 0.12, 0.42))
		if randf() < dt * 9: var a := randf() * TAU; var r := randf_range(2, 12); var q := p.position + Vector3(cos(a) * r, 0, sin(a) * r); q.y = main.land.y(q.x, q.z) + 0.1; main.magic.burst(q, Color(0.72, 0.6, 0.46), 5, 2.6, "smoke", 0.5)
	tick -= dt
	if now in ["rain", "storm"] and amt > 0.3: # rings where it lands
		for i in 4:
			var a := randf() * TAU; var r := sqrt(randf()) * 9.0
			var x := eye.x + cos(a) * r; var z := eye.z + sin(a) * r
			var y := maxf(maxf(main.land.y(x, z), 0.0), cover.get_pixel(posmod(floori(x / 1.5), 24), posmod(floori(z / 1.5), 24)).r) + 0.035
			if y > eye.y: continue
			ring_i = (ring_i + 1) % rings.multimesh.instance_count
			rings.multimesh.set_instance_transform(ring_i, Transform3D(Basis.from_scale(Vector3.ONE * randf_range(0.07, 0.17)), Vector3(x, y, z)))
	elif rings.multimesh.get_instance_transform(ring_i).origin.y > -50: rings.multimesh.set_instance_transform(ring_i, Transform3D(Basis.from_scale(Vector3.ONE * 0.0001), Vector3(0, -99, 0))); ring_i = (ring_i + 1) % rings.multimesh.instance_count
	breath_t -= dt
	if breath_t <= 0: # you can see your breath
		breath_t = randf_range(2.8, 4.2)
		if at in [Biomes.SNOWPINE, Biomes.ICELAKE] and not p.under and main.mode == "play": main.magic.burst(eye - p.cam.global_basis.z * 0.55 - Vector3(0, 0.16, 0), Color(2.3, 2.4, 2.5), 2, 0.25, "smoke", 0.13)
	fish(dt, eye, night)
	if tick > 0: return
	tick = 0.4
	if gust > 1.5 and randf() < 0.5: Limp.blow(p.position, 26.0, Vector3(0.94, 0.12, 0.33) * (gust - 1.0) * 0.9)
	if raining():
		for q in main.build.things:
			if q.kind == "plot" and q.wet < 0.9 and open_sky(q.node.global_position): q.wet = 1.0; main.build.fill_plot(q)
	for d in main.nature.near(p.position, 1.1): # dandelions let go when you brush past
		if d.k == "dandelion" and d.gone < 0 and t - puffs.get(d.i, -99.0) > 40.0 and Vector2(p.velocity.x, p.velocity.z).length() > 1.0: puffs[d.i] = t; main.magic.burst(d.p + Vector3(0, 0.3, 0), Color(1, 1, 0.96), 7, 0.9, "fluff", 0.07)
var fish_t := 9.0
var fishes := [] # the ones in the air
func fish(dt: float, eye: Vector3, night: bool) -> void: # something jumps, out where it is deep
	fish_t -= dt
	if fish_t <= 0:
		fish_t = randf_range(7, 24)
		for i in 6:
			var a := randf() * TAU; var r := randf_range(9, 30); var q := Vector3(eye.x + cos(a) * r, -0.15, eye.z + sin(a) * r)
			if main.land.y(q.x, q.z) > -1.2 or main.land.frozen(q.x, q.z): continue
			var g := Geo.new(); g.neat = true; var c := Color(0.62, 0.74, 0.8) if randf() < 0.7 else Color(0.95, 0.6, 0.3)
			g.ball("skin", Vector3.ZERO, Vector3(0.05, 0.085, 0.2), 4, 7, 0, 1, 1, c); g.tri("skin", Vector3(0, 0, 0.16), Vector3(0, 0.1, 0.3), Vector3(0, -0.1, 0.3), Vector2.ZERO, Vector2.RIGHT, Vector2.ONE, Vector3(9, 0, 0), c * 0.8); g.ball("white*black", Vector3(0, 0.02, -0.15), Vector3(0.05, 0.014, 0.014), 3, 5)
			var n := Kit.show_mesh(g.mesh(), self, q, 60.0); n.scale = Vector3.ONE * 1.5; var w := randf() * TAU
			fishes.append({"n": n, "v": Vector3(sin(w) * 1.3, randf_range(3.4, 4.8), cos(w) * 1.3)}); splash(q); break
	for f in fishes.duplicate():
		f.v.y -= 9.0 * dt; f.n.position += f.v * dt; f.n.look_at(f.n.position + f.v, Vector3.UP if absf(f.v.normalized().y) < 0.95 else Vector3.RIGHT)
		if f.n.position.y < -0.2 and f.v.y < 0: splash(f.n.position); f.n.queue_free(); fishes.erase(f)
func splash(q: Vector3) -> void: main.magic.burst(Vector3(q.x, 0.08, q.z), Color(0.8, 0.95, 1), 7, 2.0, "drop", 0.12); Kit.sfx("plop", -9, randf_range(1.0, 1.4), q, main.player.position)
func stepped() -> void: # called at every step you take on land
	var p: Player = main.player
	if not p.is_on_floor() or absf(p.position.y - main.land.y(p.position.x, p.position.z)) > 0.25: return
	var g := Land.corner(p.position.x, p.position.z)
	var l: Array = main.land.look(g.x, g.y)
	var snow: bool = l[0].a > 0.55
	if not snow and l[1].r < 0.55: return
	foot = -foot; print_i = (print_i + 1) % prints.multimesh.instance_count
	var b := Basis(Vector3.UP, p.yaw)
	var q := p.position + b * Vector3(0.13 * foot, 0, 0)
	var n: Vector3 = main.land.norm(g.x, g.y)
	q.y = main.land.y(q.x, q.z) + 0.03
	prints.multimesh.set_instance_transform(print_i, Transform3D(Basis(Quaternion(Vector3.UP, n)) * b * Basis.from_scale(Vector3(0.17 * foot, 1, 0.34)), q)); prints.multimesh.set_instance_color(print_i, Color(0.62, 0.72, 0.86) if snow else Color(0.62, 0.5, 0.36))
	if snow: Kit.sfx("crunch", -15)
func lamps() -> Array: return [[main.player.position + Vector3(0, 9, 0), Color(0.8, 0.88, 1.1) * flash * 1.6, 60.0]] if flash > 0.02 else []
