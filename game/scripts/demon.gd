class_name Demon extends Node3D
# JC's first monster: red, horns, wings, a face, and a huge smile full of sharp yellow teeth.
# Comes at night, flies, never fast. It cannot enter a house, so it waits outside and looks in.
var main: Node
const HAUNTS := [Biomes.HOME, Biomes.MARSH, Biomes.REDWOOD, Biomes.OVERGROWN, Biomes.SNOWPINE, Biomes.HELL] # it keeps to dark, lonely land. Claude's pick, JC may change it
var alive := false
var far := false # somebody else runs it
var owner_ := 0
var goal_ := [Vector3.ZERO, 0.0]
var hp := 60.0
var next := 25.0
var head := Node3D.new()
var wings := [Node3D.new(), Node3D.new()]
var arms := [Node3D.new(), Node3D.new()]
var push := Vector3.ZERO
var bite := 0.0
var talk := 4.0
var t := 0.0
var flash := 0.0
var dying := 0.0
var slow := 0.0 # covered in Goohawk goo
var face_mats: Array[ShaderMaterial] = []

func _ready() -> void:
	visible = false
	var b := Geo.new()
	# a starved body: ribs over a thin spine, and a tail where the legs should be
	b.tube("demon", [Vector3(0, 0.05, 0.05), Vector3(0, -0.25, 0.02), Vector3(0, -0.7, 0.06), Vector3(0, -1.0, 0.12)], [0.16, 0.34, 0.2, 0.13], 7, 2)
	for i in 4: b.tube("wing", [Vector3(-0.3, -0.24 - i * 0.12, 0.08), Vector3(-0.2, -0.28 - i * 0.12, -0.24 + i * 0.03), Vector3(0, -0.24 - i * 0.12, -0.33 + i * 0.05), Vector3(0.2, -0.28 - i * 0.12, -0.24 + i * 0.03), Vector3(0.3, -0.24 - i * 0.12, 0.08)], [0.025, 0.035, 0.03, 0.035, 0.025], 4, 1, Color(1.9, 1.3, 1.3))
	b.tube("demon", [Vector3(0, -0.95, 0.1), Vector3(0.1, -1.5, 0.3), Vector3(-0.12, -2.1, 0.25), Vector3(0.05, -2.7, 0.6)], [0.13, 0.09, 0.055, 0.01], 5, 3)
	Kit.show_mesh(b.mesh(), self)
	var g := Geo.new()
	g.ball("demon", Vector3(0, 0.1, 0), Vector3(0.4, 0.52, 0.4), 7, 9, 0.05, 4, 1.5)
	g.ball("demon", Vector3(0, -0.28, -0.06), Vector3(0.33, 0.24, 0.34), 4, 8, 0.05, 6, 1.0, Color(0.8, 0.8, 0.8))
	for s in [-1.0, 1.0]:
		g.ball("white", Vector3(s * 0.17, 0.2, -0.32), Vector3(0.115, 0.15, 0.08), 4, 7, 0, 1, 1, Color(0.02, 0, 0)) # empty sockets
		g.tube("demon", [Vector3(s * 0.03, 0.25, -0.43), Vector3(s * 0.2, 0.39, -0.38), Vector3(s * 0.34, 0.40, -0.22)], [0.04, 0.055, 0.03], 4, 1, Color(0.6, 0.6, 0.6))
		g.tube("iron", [Vector3(s * 0.2, 0.48, -0.08), Vector3(s * 0.42, 0.74, -0.12), Vector3(s * 0.5, 1.02, 0.0), Vector3(s * 0.38, 1.3, 0.12), Vector3(s * 0.26, 1.42, 0.02)], [0.115, 0.09, 0.065, 0.035, 0.004], 5, 3, Color(1.5, 1.2, 1.2))
		g.tube("demon", [Vector3(s * 0.36, 0.12, 0.0), Vector3(s * 0.62, 0.24, 0.12)], [0.09, 0.005], 4)
	g.tube("demon", [Vector3(0, 0.12, -0.38), Vector3(0, -0.01, -0.46)], [0.02, 0.05], 4, 1, Color(0.7, 0.7, 0.7))
	# the smile: wider than the head should allow, curling up at both ends
	var lip := []
	var low := []
	for i in 13:
		var u := (i - 6) / 6.0
		var a := u * 1.45
		var y := -0.24 + 0.3 * pow(absf(u), 2.2)
		var r := 0.44 - 0.02 * absf(u)
		lip.append(Vector3(sin(a) * r, y + 0.10 * (1 - u * u), -cos(a) * r * 0.98)); low.append(Vector3(sin(a) * r * 0.97, y - 0.16 * (1 - u * u), -cos(a) * r * 0.95))
	for i in 12: g.quad("white", low[i], low[i + 1], lip[i + 1], lip[i], Vector3.ZERO, Vector2.ONE, Color(0.05, 0, 0.005))
	g.tube("wing", lip, [0.012, 0.022, 0.026, 0.028, 0.03, 0.03, 0.03, 0.03, 0.03, 0.028, 0.026, 0.022, 0.012], 4, 4, Color(1.3, 1, 1)); g.tube("wing", low, [0.012, 0.022, 0.026, 0.028, 0.03, 0.03, 0.03, 0.03, 0.03, 0.028, 0.026, 0.022, 0.012], 4, 4, Color(1.3, 1, 1))
	Kit.show_mesh(g.mesh(), head)
	var th := Geo.new()
	for i in 22:
		var f := 0.5 + i * 11.0 / 21.0
		var k := int(f)
		var u := absf(f - 6) / 6.0
		var top: Vector3 = lip[k].lerp(lip[k + 1], f - k) * 1.02
		var bot: Vector3 = low[k].lerp(low[k + 1], f - k) * 1.02
		var ln := (top.y - bot.y) * (0.72 + 0.2 * (i % 3) * 0.5)
		var ww := 0.03 * (1.1 - u * 0.5)
		if i % 2 == 0: th.tube("teeth", [top, top + Vector3(0, -ln, 0)], [ww, 0.002], 4, 1)
		else: th.tube("teeth", [bot, bot + Vector3(0, ln, 0)], [ww, 0.002], 4, 1)
	Kit.show_mesh(th.mesh({"glow": 0.45}), head)
	var e := Geo.new()
	for s in [-1.0, 1.0]: e.ball("white", Vector3(s * 0.16, 0.185, -0.40), Vector3(0.022, 0.03, 0.02), 3, 5)
	Kit.show_mesh(e.mesh({"glow": 1.0, "tint": Color(1.0, 0.9, 0.35)}), head)
	head.position = Vector3(0, 0.4, -0.12); add_child(head)
	for i in 2:
		var s := -1.0 if i == 0 else 1.0
		var w := Geo.new()
		var tips := [Vector3(s * 1.15, 1.15, 0.1), Vector3(s * 2.35, 0.75, 0.2), Vector3(s * 2.2, -0.35, 0.25), Vector3(s * 1.35, -0.95, 0.2), Vector3(s * 0.45, -0.85, 0.1)]
		w.tube("demon", [Vector3.ZERO, tips[0]], [0.07, 0.045], 4)
		for k in range(1, 5): w.tube("demon", [tips[0], tips[k]], [0.035, 0.01], 3)
		for k in range(1, 4): # torn skin between the fingers
			var m: Vector3 = (tips[k] + tips[k + 1]) / 2.0
			m = m.lerp(tips[0], 0.3)
			w.tri("wing", tips[0], tips[k], m, Vector2(0, 0), Vector2(1, 0), Vector2(0.5, 1), Vector3(0, 0, -9)); w.tri("wing", tips[0], m, tips[k + 1], Vector2(0, 0), Vector2(0.5, 1), Vector2(1, 1), Vector3(0, 0, -9))
		w.tri("wing", tips[0], tips[4], Vector3.ZERO, Vector2.ZERO, Vector2.ONE, Vector2(1, 0), Vector3(0, 0, -9))
		wings[i].position = Vector3(s * 0.14, -0.1, 0.22); add_child(wings[i]); Kit.show_mesh(w.mesh(), wings[i])
		var a := Geo.new()
		a.tube("demon", [Vector3.ZERO, Vector3(s * 0.2, -0.6, 0.06), Vector3(s * 0.16, -1.25, -0.22)], [0.065, 0.045, 0.035], 5, 3)
		for k in 4: a.tube("teeth" if k < 0 else "iron", [Vector3(s * 0.16, -1.22, -0.22), Vector3(s * (0.06 + k * 0.07), -1.42, -0.32), Vector3(s * (0.04 + k * 0.08), -1.72, -0.3)], [0.028, 0.02, 0.002], 3, 1, Color(1.4, 1.0, 1.0))
		arms[i].position = Vector3(s * 0.32, -0.12, 0); add_child(arms[i]); Kit.show_mesh(a.mesh(), arms[i])

func rise(at: Vector3) -> void:
	alive = true; visible = true; far = false; hp = 60; dying = 0; push = Vector3.ZERO; scale = Vector3.ONE
	position = at; talk = 1.5
func hurt(n: float) -> void:
	n *= main.might()
	if not alive or dying > 0: return
	if far: main.net.take_demon()
	hp -= n; flash = 0.2; Kit.sfx("shriek", -8, 1.5, global_position, main.player.position)
	main.magic.burst(global_position, Color(1, 0.2, 0.1), 8, 3)
	if hp <= 0: die(true)
func die(killed: bool) -> void:
	dying = 1.4; next = randf_range(60, 100); Kit.sfx("shriek", 0, 0.7)
	if killed:
		for i in 2: main.drop("ash", global_position + Vector3(i * 0.4, 0, 0))
func shove(v: Vector3) -> void:
	if far: main.net.take_demon()
	push = v
func mid() -> Vector3: return global_position
func hit_by(cam: Camera3D, far: float) -> bool:
	if not alive: return false
	var to := global_position - cam.global_position
	return to.length() < far and to.normalized().dot(-cam.global_basis.z) > 0.985

func follow(dt: float) -> void: # it is after somebody else
	var k := 1.0 - exp(-dt * 6.0)
	global_position = global_position.lerp(goal_[0], k) if global_position.distance_to(goal_[0]) < 14 else goal_[0]; rotation.y = lerp_angle(rotation.y, goal_[1], k)
	for i in 2: var s := -1.0 if i == 0 else 1.0; wings[i].rotation = Vector3(0, s * -0.25 + s * sin(t * 4.2) * 0.35, s * sin(t * 4.2) * 0.4)
	if dying > 0: dying = maxf(dying - dt, 0.0); scale = Vector3.ONE * maxf(dying / 1.4, 0.01)
	talk -= dt; main.near_demon = global_position.distance_to(main.player.position)
	if talk <= 0: talk = randf_range(5, 9); Kit.sfx("breath", 4, 0.85, global_position, main.player.position)
func _process(dt: float) -> void:
	if not main or not main.mode in ["play", "panel", "notes", "cauldron", "name", "store"] and not (main.net.on and not main.stopped()): return
	t += dt
	if far and alive: follow(dt); return
	var p: Player = main.player
	if not alive:
		if (main.is_night() or main.hot > 0.7) and not main.robot:
			next -= dt
			if next <= 0 and not main.land.biome(p.position.x, p.position.z) in HAUNTS: next = 6.0
			elif next <= 0:
				var a := randf() * TAU
				var at := p.position + Vector3(cos(a), 0, sin(a)) * 42.0
				rise(Vector3(at.x, maxf(main.land.y(at.x, at.z), 0) + 6, at.z))
		return
	if dying > 0:
		dying -= dt; scale = Vector3.ONE * maxf(dying / 1.4, 0.01); rotation.y += dt * 14
		if randf() < dt * 30: main.magic.burst(global_position, Color(1, 0.3, 0.1), 2, 2)
		if dying <= 0: alive = false; visible = false
		return
	if not main.is_night() and main.hot < 0.4: die(false); return # in Hell it is always night enough
	if not main.robot and not main.land.biome(position.x, position.z) in HAUNTS and position.distance_to(p.position) > 9: die(false); return # it will not follow you out there
	var eye := p.cam.global_position
	var to := eye - global_position
	var d := to.length()
	var speed := 3.1
	var goal := eye + Vector3(0, 0.3, 0)
	var ward := Vector3.INF
	for q in main.build.things:
		if q.kind == "ward" and q.p.distance_to(global_position) < 13: ward = q.p
	if main.safe: # it knows where you are. It can wait.
		var out := Vector3(-to.x, 0, -to.z).normalized()
		goal = Vector3(eye.x, eye.y + 0.1, eye.z) + out.rotated(Vector3.UP, sin(t * 0.13) * 0.8) * 7.5; speed = 1.6
	if ward != Vector3.INF: goal = global_position + (global_position - ward).normalized() * 5; goal.y = global_position.y
	if main.feel("shade") and d > 3.0: goal = global_position + Vector3(sin(t * 0.2), 0, cos(t * 0.2)) * 5 # it has lost you
	slow = maxf(slow - dt, 0)
	if slow > 0: speed *= 0.35
	var step := (goal - global_position).limit_length(1.0) * speed
	var ground: float = maxf(main.land.y(global_position.x, global_position.z), 0)
	if global_position.y < ground + 1.9: step.y = maxf(step.y, 1.6)
	if not main.safe and d > 4 and main.ray(global_position, global_position + Vector3(step.x, 0, step.z).normalized() * 3.0, 4): step = Vector3(0, 3.0, 0)
	push = push.lerp(Vector3.ZERO, 1.0 - exp(-dt * 2)); global_position += (step + push) * dt
	if to.length() > 0.5:
		rotation.y = lerp_angle(rotation.y, atan2(-to.x, -to.z), 1.0 - exp(-dt * 3))
		head.rotation = Vector3(clampf(atan2(to.y, Vector2(to.x, to.z).length()), -0.8, 0.8), 0, sin(t * 0.7) * 0.3 + (0.12 if fmod(t, 5.0) < 0.12 else 0.0))
	var near := clampf(1.0 - d / 6.0, 0, 1)
	for i in 2:
		var s := -1.0 if i == 0 else 1.0
		wings[i].rotation = Vector3(0, s * -0.25 + s * sin(t * 4.2) * 0.35, s * sin(t * 4.2) * 0.4)
		arms[i].rotation = Vector3(near * 1.5 + sin(t * 1.3 + i) * 0.12, 0, s * 0.1)
	position.y += sin(t * 4.2) * dt * 0.35
	bite -= dt; talk -= dt; flash -= dt
	if d < 2.1 and bite <= 0 and not main.safe and not main.feel("shade"):
		bite = 1.7; main.damage(16); push = -to.normalized() * 5; Kit.sfx("laugh", 2, 1.1)
	if talk <= 0:
		talk = randf_range(5, 9); Kit.sfx("laugh" if randf() < 0.45 else "breath", 4, 0.85, global_position, p.position)
	if d > 95: alive = false; visible = false; next = 15
	main.near_demon = d
