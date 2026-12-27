class_name Brew extends Node3D
# Everything you see while something is brewing. It is a child of the cauldron, so on a boat it all goes along.
var main: Node
var soup := MeshInstance3D.new()
var mat := ShaderMaterial.new()
var ladle := Node3D.new()
var fires: Array[MeshInstance3D] = []
var bubbles: Array[Dictionary] = []
var rays := MeshInstance3D.new()
var prize: MeshInstance3D # what came out, hanging in the air
var one := REST
var two := REST
var blend := 0.0
var blend_to := 0.0
var spin := 0.0
var fast := 0.5 # how quickly it turns
var heat := 0.0
var suck := 0.0
var flash := 0.0
var wave := 2.0
var kick := 0.0 # the camera's jump when it is done
var rings := [Vector4(0, 0, 9, 0), Vector4(0, 0, 9, 0)]
var next_ring := 0
var show_t := 0.0
var glory := 0.0
var card := {} # what the interface writes about it
var next_bubble := 0.0
var steam := 0.0
var sour := 0.0 # it did not like that
var done := 0.0 # 0 to 1 while brewing
const REST := Color(0.30, 0.72, 0.34)
const TOP := Vector3(0, 0.72, 0)
static var hues := {}

static func hue(k: String) -> Color: # the colour something turns the water, from its own picture
	if hues.has(k): return hues[k]
	var im: Image = Kit.tex("i_" + k).get_image()
	if im.is_compressed(): im.decompress()
	var c := Vector3.ZERO
	var n := 0.0001
	for y in im.get_height():
		for x in im.get_width():
			var q := im.get_pixel(x, y)
			if q.a < 0.5 or q.v < 0.2: continue
			var w := 0.08 + q.s * q.v # its brightest colour counts most
			c += Vector3(q.r, q.g, q.b) * w; n += w
	c /= n
	var o := Color(c.x, c.y, c.z)
	hues[k] = Color.from_hsv(o.h, clampf(o.s * 1.35, 0, 0.92), clampf(o.v * 1.05, 0.3, 0.8))
	return hues[k]

func _ready() -> void:
	mat.shader = load("res://shaders/brew.gdshader")
	var s := SurfaceTool.new()
	s.begin(Mesh.PRIMITIVE_TRIANGLES)
	for i in 5: # rings, so that it can sink in the middle
		for k in 16:
			var q := []
			for o in [[i, k], [i, k + 1], [i + 1, k + 1], [i + 1, k]]: q.append(Vector3(cos(TAU * o[1] / 16.0), 0, sin(TAU * o[1] / 16.0)) * 0.46 * o[0] / 5.0)
			for o in [0, 1, 2, 0, 2, 3]: s.add_vertex(q[o])
	soup.mesh = s.commit(); soup.material_override = mat; soup.position = TOP + Vector3(0, 0.012, 0); soup.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; soup.extra_cull_margin = 1.0; add_child(soup)
	var g := Geo.new() # nobody holds it
	g.tube("bark", [Vector3(0.17, -0.14, 0), Vector3(0.25, 0.2, 0), Vector3(0.36, 0.62, 0)], [0.022, 0.024, 0.03], 5, 2, Color(1.7, 1.45, 1.2)); g.ball("bark", Vector3(0.15, -0.16, 0), Vector3(0.08, 0.03, 0.06), 3, 6, 0, 1, 1, Color(1.5, 1.3, 1.1)); g.ball("iron", Vector3(0.365, 0.635, 0), Vector3(0.04, 0.03, 0.04), 3, 6, 0, 1, 1, Color(1.8, 1.7, 1.2))
	Kit.show_mesh(g.mesh(), ladle); ladle.position = TOP; add_child(ladle)
	for i in 6:
		var f := Kit.sprite("flame", 0.26, 1.0)
		f.position = Vector3(cos(i * TAU / 6 + 0.35) * 0.4, 0.1, sin(i * TAU / 6 + 0.35) * 0.4); add_child(f); fires.append(f)
	var b := Geo.new()
	b.ball("white", Vector3.ZERO, Vector3.ONE, 4, 7)
	var ball := b.mesh()
	for i in 14:
		var m := MeshInstance3D.new()
		var sm := ShaderMaterial.new()
		sm.shader = Kit.solid; sm.set_shader_parameter("tex", Kit.tex("white")); sm.set_shader_parameter("glow", 0.6); sm.set_shader_parameter("goo", 1.0)
		m.mesh = ball; m.material_override = sm; m.visible = false; m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; add_child(m); bubbles.append({"n": m, "m": sm, "t": -1.0, "long": 1.0, "big": 0.05})
	var q := QuadMesh.new()
	q.size = Vector2(1.7, 1.7)
	var rm := ShaderMaterial.new()
	rm.shader = load("res://shaders/rays.gdshader"); rays.mesh = q; rays.material_override = rm; rays.visible = false; rays.extra_cull_margin = 2.0; add_child(rays)

func colour() -> Color: return one.lerp(two, blend)
func lamp() -> Array: return [soup.global_position + Vector3(0, 0.45, 0), colour() * (0.35 + heat * 0.75 + flash * 1.6 + glory * 0.25), 3.5 + heat * 2.5 + flash * 5.0]
func ring(at: Vector3, hard: float) -> void:
	rings[next_ring] = Vector4(at.x / 0.46, at.z / 0.46, 0, hard); next_ring = 1 - next_ring
func fed(k: String, at: Vector3) -> void: # something fell in
	put_away(); one = colour(); two = hue(k); blend = 0.0; blend_to = 0.62; ring(at, 1.0); fast = maxf(fast, 2.0)
	main.magic.burst(to_global(TOP + at), two.lightened(0.25), 9, 2.1, "drop", 0.12, self); main.magic.burst(to_global(TOP + at), colour().lightened(0.3), 5, 1.4, "spark", 0.16, self)
func burst(k: String, first: bool) -> void: # it worked
	var c := hue(k)
	ring(Vector3.ZERO, 1.6); flash = 0.75 if first else 0.35; wave = 0.0; kick = 1.0 if first else 0.5; suck = 0.0; one = colour(); two = c; blend = 0.0; blend_to = 0.8; glory = 1.0 if first else 0.55; show_t = 3.4 if first else 1.5
	main.magic.burst(to_global(TOP), c.lightened(0.3), 26 if first else 12, 4.2, "spark", 0.24, self); main.magic.burst(to_global(TOP), one, 14 if first else 7, 3.4, "drop", 0.16, self)
	if first: main.magic.burst(to_global(TOP + Vector3(0, 0.4, 0)), Color(1, 0.88, 0.45), 18, 5.0, "spark", 0.3, self)
	prize = Kit.sprite("i_" + k, 0.43, 0.8); prize.position = TOP; prize.scale = Vector3.ONE * 0.1; add_child(prize)
	var t := prize.create_tween() # its own, so they end together
	t.set_parallel(true); t.tween_property(prize, "position", Vector3(0, 1.2, 0), 0.5).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT); t.tween_property(prize, "scale", Vector3.ONE, 0.45).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	rays.material_override.set_shader_parameter("tint", Color(1, 0.82, 0.35) if first else c.lightened(0.2)); rays.material_override.set_shader_parameter("many", 11.0 if first else 7.0)
func refuse(both: Array) -> void: # it did not
	sour = 1.0; suck = 0.0; one = colour(); two = Color(0.36, 0.33, 0.28); blend = 0.0; blend_to = 0.7; ring(Vector3.ZERO, 1.2); kick = 0.35
	main.magic.burst(to_global(TOP), Color(0.45, 0.42, 0.36), 12, 2.4, "drop", 0.16, self)
	for i in 4: puff(Color(0.42, 0.38, 0.46), 0.5)
	for i in both.size():
		var s := Kit.sprite("i_" + both[i], 0.3, 0.6)
		s.position = TOP; add_child(s)
		var out := Vector3(-0.75 if i == 0 else 0.75, 0, 0.15).rotated(Vector3.UP, atan2(toward().x, toward().z))
		var t := s.create_tween()
		t.tween_property(s, "position", TOP + out * 0.6 + Vector3(0, 0.75, 0), 0.26).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_QUAD); t.tween_property(s, "position", TOP + out * 1.2 + Vector3(0, -0.1, 0), 0.34).set_ease(Tween.EASE_IN).set_trans(Tween.TRANS_QUAD); t.tween_callback(s.queue_free)
func toward() -> Vector3: return ((to_local(main.cine.global_position) - TOP) * Vector3(1, 0, 1)).normalized()
func put_away() -> void: # the last thing it made goes into your satchel
	show_t = 0.0; card = {}; glory = 0.0
	if not is_instance_valid(prize): return
	var s := prize
	prize = null
	if s.has_meta("going"): return
	var c: Camera3D = main.cine
	var t := s.create_tween()
	t.set_parallel(true); t.tween_property(s, "position", to_local(c.global_position - c.global_basis.z * 0.9 - c.global_basis.x * 0.95 - c.global_basis.y * 0.25), 0.32).set_ease(Tween.EASE_IN).set_trans(Tween.TRANS_QUAD); t.tween_property(s, "scale", Vector3.ONE * 0.25, 0.32); t.chain().tween_callback(s.queue_free)
func puff(c: Color, big := 0.3) -> void:
	var s := Kit.sprite("smoke", big, 0.5)
	s.material_override = Kit.mat("smoke", {"bill": 1.0, "glow": 0.5, "goo": 1.0, "tint": Color(snappedf(c.r, 0.1), snappedf(c.g, 0.1), snappedf(c.b, 0.1))}) # a few shades only, they are kept
	s.position = TOP + Vector3(randf_range(-0.28, 0.28), 0.05, randf_range(-0.28, 0.28)); s.scale = Vector3.ONE * 0.4; add_child(s)
	var t := s.create_tween()
	t.set_parallel(true); t.tween_property(s, "position", s.position * Vector3(1.6, 1, 1.6) + Vector3(0, randf_range(0.7, 1.1), 0), 1.5); t.tween_property(s, "scale", Vector3.ONE * 1.1, 1.1); t.chain().tween_property(s, "scale", Vector3.ONE * 0.05, 0.25); t.chain().tween_callback(s.queue_free)

func _process(dt: float) -> void:
	var busy: bool = main.brew > 0
	done = clampf(1.0 - main.brew / maxf(main.brew_long, 0.01), 0, 1) if busy else 0.0
	var pull := smoothstep(0.72, 0.98, done) # the last moment, when it all goes quiet and rushes down
	heat = lerpf(heat, 0.25 + done * 0.75 if busy else (0.22 if main.pot.size() == 1 else 0.06), 1.0 - exp(-dt * (6.0 if busy else 1.5)))
	fast = lerpf(fast, 2.0 + done * done * 16.0 if busy else (1.4 if main.pot.size() == 1 else 0.5), 1.0 - exp(-dt * 4)); spin += fast * dt
	suck = pull if busy else lerpf(suck, 0.0, 1.0 - exp(-dt * 12))
	if busy: blend_to = 0.5 + done * 0.25
	blend = lerpf(blend, blend_to, 1.0 - exp(-dt * 2.4))
	if not busy and main.pot.is_empty() and show_t <= 0: two = two.lerp(REST, dt * 0.35); one = one.lerp(REST, dt * 0.35) # it settles
	flash = move_toward(flash, 0, dt * 2.6); wave = minf(wave + dt * 1.7, 2.0); kick = lerpf(kick, 0, 1.0 - exp(-dt * 5)); sour = maxf(sour - dt, 0)
	for i in 2: rings[i].z += dt * 1.1
	mat.set_shader_parameter("one", one); mat.set_shader_parameter("two", two); mat.set_shader_parameter("blend", blend); mat.set_shader_parameter("spin", spin); mat.set_shader_parameter("boil", heat * (1.0 - pull)); mat.set_shader_parameter("suck", suck); mat.set_shader_parameter("hot", heat + flash); mat.set_shader_parameter("ring0", rings[0]); mat.set_shader_parameter("ring1", rings[1])
	ladle.rotation.y = -spin * 0.8; ladle.position = TOP + Vector3(0, sin(spin * 0.8) * 0.01 - pull * 0.12, 0)
	for i in 6: # the fire takes the colour of what is in there, and leaps as it gets close
		var k := 0.45 + heat * 1.1 + sin(Time.get_ticks_msec() * 0.013 + i * 2.0) * 0.12
		fires[i].scale = Vector3.ONE * k; fires[i].position.y = 0.02 + k * 0.1
	next_bubble -= dt
	if next_bubble <= 0 and pull < 0.5:
		next_bubble = lerpf(0.55, 0.045, heat) * randf_range(0.6, 1.4)
		for b in bubbles:
			if b.t >= 0: continue
			var a := randf() * TAU
			b.t = 0.0; b.long = lerpf(1.1, 0.4, heat) * randf_range(0.7, 1.2); b.big = randf_range(0.03, 0.075) * (1.0 + heat * 0.35)
			b.n.position = TOP + Vector3(cos(a), 0, sin(a)) * sqrt(randf()) * (0.44 - b.big); b.n.visible = true; b.m.set_shader_parameter("tint", (one if randf() < 0.5 else two).lightened(0.25)); break
	for b in bubbles:
		if b.t < 0: continue
		b.t += dt / b.long
		var s: float = b.big * smoothstep(0, 0.8, b.t)
		b.n.scale = Vector3(s, s * 0.8, s); b.n.position.y = TOP.y + s * 0.25 - suck * 0.2
		if b.t >= 1:
			b.t = -1.0; b.n.visible = false; Kit.sfx("blip", -20 + heat * 9, 0.7 + b.big * 2.0 + done * 1.1) # they climb the scale as it gets close
			if randf() < 0.6: main.magic.burst(b.n.global_position, colour().lightened(0.3), 1, 1.2, "drop", 0.07, self)
	steam -= dt
	if steam <= 0 and show_t <= 0: steam = lerpf(0.9, 0.13, heat); puff(colour().lerp(Color.WHITE, 0.55), 0.22 + heat * 0.14)
	if busy and randf() < dt * 16 * done: # sparks are drawn in from all round
		var a := randf() * TAU
		var s := Kit.sprite("spark", 0.12, 1.0)
		s.material_override = Kit.mat("spark", {"bill": 1.0, "glow": 1.0, "tint": Color(1, 0.95, 0.7)}); s.position = TOP + Vector3(cos(a) * 1.0, randf_range(0.2, 0.9), sin(a) * 1.0); add_child(s)
		var t := s.create_tween()
		t.tween_property(s, "position", TOP, 0.35).set_ease(Tween.EASE_IN).set_trans(Tween.TRANS_QUAD); t.tween_callback(s.queue_free)
	if show_t > 0:
		show_t -= dt
		if show_t <= 0: put_away()
	rays.visible = is_instance_valid(prize)
	if rays.visible:
		rays.position = prize.position; rays.scale = Vector3.ONE * (prize.scale.x * (1.0 + glory * 0.5)); rays.material_override.set_shader_parameter("power", glory * (0.75 + sin(Time.get_ticks_msec() * 0.006) * 0.12))
		if randf() < dt * 14 * glory: main.magic.burst(prize.global_position + Vector3(randf_range(-0.3, 0.3), randf_range(-0.3, 0.3), 0), Color(1, 0.9, 0.55), 1, 0.7, "spark", 0.13, self)
func shake() -> Vector3: # how far the camera is off
	var k := pow(done, 3.0) * 0.022 * (1.0 - suck) + kick * 0.03 + sour * 0.012
	return Vector3(randf_range(-k, k), randf_range(-k, k), 0)
func zoom() -> float: return 60.0 - heat * 5.0 - suck * 7.0 + kick * 13.0
