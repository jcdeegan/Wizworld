class_name Lucky extends Node3D
# After rain, a rainbow. Where it comes down stands a pot of gold, and somebody who would rather you did not find it. All words SUGGESTED.
const LASTS := 105.0
const HALF := 0.715 # from the middle of the bow to where it meets the ground
const SAY := ["Too late. It is already somewhere else", "Gone. He will not use that spot again"]
var main: Node
var on := false
var t := 0.0 # what is left of it
var show_ := 0.0
var pot := Vector3.INF
var side := 1.0
var mid := 0.0 # which way the middle of it is
var spot: Node3D
var man: Node3D
var arms: Array[Node3D] = []
var legs: Array[Node3D] = []
var beam: MeshInstance3D
var glad := 0.0
var saw := false
var got := 0
static func pot_model(g: Geo) -> void:
	g.tube("pale", [Vector3(0, 0.03, 0), Vector3(0, 0.1, 0), Vector3(0, 0.24, 0), Vector3(0, 0.36, 0), Vector3(0, 0.4, 0), Vector3(0, 0.44, 0)], [0.14, 0.24, 0.29, 0.23, 0.22, 0.26], 10, 1, Color(0.2, 0.2, 0.25)); g.cap("pale", Vector3(0, 0.41, 0), 0.22, 10, Vector3.ZERO, Color(0.9, 0.62, 0.16))
	for i in 3: var a := i * TAU / 3; g.tube("pale", [Vector3(cos(a) * 0.17, 0.08, sin(a) * 0.17), Vector3(cos(a) * 0.22, 0, sin(a) * 0.22)], [0.035, 0.02], 4, 1, Color(0.18, 0.18, 0.22))
	for i in 26: # a heap, and a few that slid off
		var a := i * 2.4
		var r := 0.19 * sqrt(i / 26.0)
		var b := Basis(Vector3(cos(a), 0, sin(a)), 0.5 + 0.25 * (i % 3))
		var at := Vector3(cos(a) * r, 0.53 - r * 0.5, sin(a) * r) if i < 23 else Vector3(cos(a) * 0.4, 0.012, sin(a) * 0.4)
		if i >= 23: b = Basis()
		g.tube("pale", [at - b.y * 0.011, at + b.y * 0.011], [0.052, 0.052], 8, 0.2, Color(1.35, 0.98, 0.3)); g.cap("pale", at + b.y * 0.012, 0.05, 8, at, Color(1.5, 1.15, 0.42))
static func body(g: Geo) -> void:
	var coat := Color(0.16, 0.52, 0.2)
	g.tube("cloth", [Vector3(0, 0.24, 0), Vector3(0, 0.34, 0), Vector3(0, 0.52, 0), Vector3(0, 0.58, 0)], [0.17, 0.135, 0.12, 0.06], 9, 1, coat); g.tube("pale", [Vector3(0, 0.345, 0), Vector3(0, 0.385, 0)], [0.142, 0.138], 9, 0.3, Color(0.2, 0.15, 0.13)); g.box("pale", Vector3(0, 0.365, -0.14), Vector3(0.07, 0.055, 0.02), Vector3.ZERO, Color(1.4, 1.05, 0.35))
	for y in [0.43, 0.49]: g.ball("pale", Vector3(0, y, -0.125), Vector3.ONE * 0.012, 3, 5, 0, 1, 1, Color(1.4, 1.05, 0.35))
	g.ball("skin", Vector3(0, 0.68, 0), Vector3(0.105, 0.11, 0.1), 6, 9, 0, 1, 1, Color(1.0, 0.76, 0.62)); g.ball("skin", Vector3(0, 0.67, -0.11), Vector3(0.025, 0.024, 0.032), 4, 6, 0, 1, 1, Color(1.0, 0.6, 0.5))
	for s in [-1.0, 1.0]: g.ball("white", Vector3(s * 0.04, 0.705, -0.09), Vector3(0.019, 0.021, 0.012), 4, 6); g.ball("white*black", Vector3(s * 0.038, 0.703, -0.1), Vector3(0.009, 0.011, 0.007), 3, 5); g.ball("skin", Vector3(s * 0.108, 0.68, 0), Vector3(0.014, 0.036, 0.026), 3, 5, 0, 1, 1, Color(1.0, 0.72, 0.58)); g.tube("fur", [Vector3(s * 0.018, 0.735, -0.1), Vector3(s * 0.066, 0.748, -0.085)], [0.013, 0.007], 4, 1, Color(1.5, 0.55, 0.2)); g.tube("fur", [Vector3(s * 0.1, 0.72, -0.02), Vector3(s * 0.095, 0.62, -0.04)], [0.022, 0.035], 5, 1, Color(1.5, 0.55, 0.2))
	g.ball("fur", Vector3(0, 0.59, -0.055), Vector3(0.1, 0.085, 0.07), 5, 9, 0.12, 4, 1, Color(1.5, 0.55, 0.2)); g.tube("fur", [Vector3(0, 0.56, -0.07), Vector3(0, 0.44, -0.12)], [0.07, 0.008], 6, 1, Color(1.4, 0.5, 0.18)); g.tube("skin", [Vector3(-0.03, 0.632, -0.112), Vector3(0, 0.624, -0.12), Vector3(0.03, 0.632, -0.112)], [0.005, 0.008, 0.005], 4, 1, Color(0.6, 0.2, 0.18))
	g.tube("cloth", [Vector3(0, 0.765, 0), Vector3(0, 0.78, 0)], [0.185, 0.18], 12, 0.3, coat * 0.85); g.cap("cloth", Vector3(0, 0.781, 0), 0.18, 12, Vector3.ZERO, coat * 0.9); g.cap("cloth", Vector3(0, 0.764, 0), 0.185, 12, Vector3(0, 2, 0), coat * 0.7); g.tube("cloth", [Vector3(0, 0.78, 0), Vector3(0, 0.98, 0.01)], [0.105, 0.12], 10, 0.6, coat); g.cap("cloth", Vector3(0, 0.98, 0.01), 0.12, 10, Vector3.ZERO, coat * 1.1); g.tube("pale", [Vector3(0, 0.79, 0), Vector3(0, 0.83, 0)], [0.11, 0.113], 10, 0.3, Color(0.2, 0.15, 0.13)); g.box("pale", Vector3(0, 0.81, -0.112), Vector3(0.06, 0.055, 0.015), Vector3.ZERO, Color(1.4, 1.05, 0.35))
func _ready() -> void:
	var n := Node3D.new(); spot = n; add_child(n); n.visible = false
	var g := Geo.new(); pot_model(g); Kit.show_mesh(g.mesh(), n, Vector3.ZERO, 120.0)
	man = Node3D.new(); n.add_child(man); g = Geo.new(); body(g); Kit.show_mesh(g.mesh(), man, Vector3.ZERO, 120.0)
	for s in [-1.0, 1.0]:
		var a := Geo.new(); a.tube("cloth", [Vector3.ZERO, Vector3(s * 0.05, -0.1, 0), Vector3(s * 0.05, -0.19, -0.02)], [0.042, 0.04, 0.045], 6, 1, Color(0.16, 0.52, 0.2)); a.ball("skin", Vector3(s * 0.05, -0.22, -0.02), Vector3.ONE * 0.034, 4, 6, 0, 1, 1, Color(1.0, 0.76, 0.62)); arms.append(Kit.show_mesh(a.mesh(), man, Vector3(s * 0.115, 0.52, 0), 120.0))
		var l := Geo.new(); l.tube("cloth", [Vector3.ZERO, Vector3(0, -0.07, 0)], [0.066, 0.056], 6, 1, Color(0.42, 0.28, 0.18)); l.tube("cloth", [Vector3(0, -0.07, 0), Vector3(0, -0.2, 0)], [0.036, 0.03], 6, 1, Color(1.1, 1.08, 0.98)); l.ball("skin", Vector3(0, -0.215, -0.03), Vector3(0.042, 0.035, 0.075), 4, 7, 0, 1, 1, Color(0.16, 0.12, 0.12)); l.box("pale", Vector3(0, -0.19, -0.07), Vector3(0.045, 0.03, 0.02), Vector3.ZERO, Color(1.4, 1.05, 0.35)); legs.append(Kit.show_mesh(l.mesh(), man, Vector3(s * 0.065, 0.25, 0), 120.0))
	var q := PlaneMesh.new(); q.orientation = PlaneMesh.FACE_Z; q.size = Vector2(1.8, 15); q.subdivide_depth = 14; q.center_offset = Vector3(0, 7.5, 0)
	beam = MeshInstance3D.new(); beam.mesh = q; var m := ShaderMaterial.new(); m.shader = load("res://shaders/bowfall.gdshader"); beam.material_override = m; beam.extra_cull_margin = 40.0; beam.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; n.add_child(beam)
func begin(far := Vector2(75, 125)) -> bool: # across from the sun. The end has to come down somewhere you can stand
	if on or main.is_night(): return false
	var p: Vector3 = main.player.position
	var back := atan2(-main.sun_at.z, -main.sun_at.x)
	pot = Vector3.INF
	for i in 60:
		var s := 1.0 if (i + main.days) % 2 else -1.0
		var a := back + s * HALF + randf_range(-0.012, 0.012) * i
		var r := randf_range(far.x, far.y)
		var x := p.x + cos(a) * r
		var z := p.z + sin(a) * r
		var g := Vector3(x, main.land.y(x, z), z)
		if g.y < 0.9 or main.land.slope(x, z) < 0.86 or main.build.room_at(g) >= 0 or main.sites.holds(g, 3.0) or not main.nature.pool_at(g, 2.0).is_empty() or main.nature.near(g, 3.4).any(func(d): return d.gone < 0 and Nature.big(d.k)): continue
		pot = g; side = s; mid = a - s * HALF; break
	if pot == Vector3.INF: mid = back
	on = true; t = LASTS; saw = false; glad = 0.0; spot.visible = pot != Vector3.INF
	if spot.visible:
		spot.position = pot; man.position = Vector3(0.75, 0, 0.1); man.scale = Vector3.ONE; man.visible = true
		main.net.bow([pot, side, mid, t])
		main.tip("rainbow", "A rainbow. They say there is something at the end of it, if you are quick")
	return true
func shared(m: Array) -> void: # a rainbow somebody else can see too
	if on: return
	pot = m[1]; side = m[2]; mid = m[3]; t = m[4]; on = true; saw = false; glad = 0.0; spot.visible = true
	spot.position = pot; man.position = Vector3(0.75, 0, 0.1); man.scale = Vector3.ONE; man.visible = true
	main.tip("rainbow", "A rainbow. They say there is something at the end of it, if you are quick")
func end(why := "") -> void:
	if spot.visible: puff(pot); if spot.global_position.distance_to(main.player.position) < 40.0: Kit.sfx("cackle", -4, 1.3); if why != "": main.say(why)
	spot.visible = false; t = 0.0; on = false; pot = Vector3.INF
func puff(p: Vector3) -> void: main.magic.burst(p + Vector3(0, 0.5, 0), Color(1.0, 0.85, 0.3), 22, 3.2, "spark", 0.22); main.magic.burst(p + Vector3(0.7, 0.4, 0), Color(0.4, 0.9, 0.4), 12, 2.0, "smoke", 0.4)
func close() -> bool: return on and spot.visible and glad <= 0 and pot.distance_to(main.player.position) < 2.6
func take() -> void:
	if not close(): return
	var n := randi_range(6, 9)
	main.give("gold", n, false)
	if got == 0: main.give("goldpot", 1, false)
	main.net.bow([]); got += 1; glad = 2.6; Kit.sfx("star"); Kit.sfx("chime", -3); main.fanfare("i_goldpot", "gold", "The end of the rainbow", "%d gold coins%s" % [n, ", and you kept the pot" if got == 1 else ""])
func _process(dt: float) -> void:
	if not main or not main.sky or main.mode in ["title", "wizard"]: return
	var m: ShaderMaterial = main.sky.mesh.material
	show_ = move_toward(show_, 1.0 if on and t > 12.0 and not main.is_night() else 0.0, dt / (7.0 if on else 11.0))
	m.set_shader_parameter("bow", show_)
	if on or show_ > 0: m.set_shader_parameter("bow_at", Vector3(cos(mid), -0.18, sin(mid)).normalized())
	if not on or main.stopped(): return
	t -= dt
	if not spot.visible:
		if t <= 0: on = false
		return
	var p: Vector3 = main.player.position
	var to := pot - p
	var far := to.length()
	mid = lerp_angle(mid, atan2(to.z, to.x) - side * HALF, 1.0 - exp(-dt * (3.0 if far > 25 else 0.0))) # its end stays on the pot, however you walk
	beam.material_override.set_shader_parameter("on", show_); beam.material_override.set_shader_parameter("mid", Vector3(cos(mid), 0, sin(mid)))
	spot.position.y = main.land.y(pot.x, pot.z)
	if t <= 0 or main.is_night(): end(SAY.pick_random()); return
	var now := Time.get_ticks_msec() * 0.001
	var look_ := man.global_position - p
	if glad > 0: # you were in time. He is not pleased
		glad -= dt; man.rotation.y = atan2(look_.x, look_.z); man.position.y = absf(sin(now * 15.0)) * 0.1
		for i in 2: arms[i].rotation = Vector3(0, 0, (2.7 + sin(now * 22.0) * 0.35) * (1 if i else -1)); legs[i].rotation.x = sin(now * 15.0 + i * PI) * 0.7
		if glad <= 0: end()
		return
	if far < 20.0 and not saw: saw = true; Kit.sfx("giggle", -4, 1.2, man.global_position, p)
	if saw: man.rotation.y = lerp_angle(man.rotation.y, atan2(look_.x, look_.z), 1.0 - exp(-dt * 6))
	else: man.rotation.y += dt * 1.6
	var quick := 11.0 if saw else 7.5 # a jig: heel, toe, and up
	man.position.y = absf(sin(now * quick)) * (0.13 if saw else 0.08); man.rotation.z = sin(now * quick) * 0.09
	for i in 2: var k := 1.0 if i else -1.0; legs[i].rotation.x = maxf(sin(now * quick + i * PI), 0) * 1.1 * -1.0 + 0.2; arms[i].rotation = Vector3(0, 0, k * (0.75 + 0.2 * sin(now * quick * 0.5)))
	if randf() < dt * 3.0: main.magic.burst(spot.global_position + Vector3(0, 0.55, 0), Color(1, 0.88, 0.4), 1, 0.9, "spark", 0.13)
func lamps() -> Array: return [[spot.global_position + Vector3(0, 0.8, 0), Color(0.9, 0.68, 0.22), 5.0]] if on and spot.visible else []
