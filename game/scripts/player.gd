class_name Player extends CharacterBody3D
var main: Node
var cam := Camera3D.new()
var staff := Node3D.new()
var tip: Node3D
var yaw := 0.0
var pitch := 0.0
var bob := 0.0
var jab := 0.0
var fall := 0.0
var sway := Vector2.ZERO
var stride := 0.0
var wet := false # in the water
var under := false # eyes under it
var breath := 1.0
var gasp := 0.0
var climb := {} # the ladder you are on
var numb := 0.0 # just been shocked
const LUNGS := 40.0 # seconds
var duck := false # crouching. X, or hold Ctrl
var low := 0.0
var hull := CollisionShape3D.new()
var icy := false
var pull := {} # the vine you are on
var dash := {}
var slam := -1.0 # how high you were when you started to come down hard
var shake := 0.0
var sunk := 0.0 # in quicksand, 0 to 1
func pull_off() -> void:
	if pull: pull.n.queue_free()
	pull = {}
func head_room() -> bool:
	var q := PhysicsShapeQueryParameters3D.new()
	q.shape = SphereShape3D.new(); q.shape.radius = 0.28; q.transform = Transform3D(Basis(), position + Vector3(0, 1.42, 0)); q.collision_mask = 2 | 4
	return get_world_3d().direct_space_state.intersect_shape(q, 1).is_empty()
func sit_low(on: bool) -> void:
	if on == duck: return
	if not on and not head_room(): return # something is right over your head
	duck = on; hull.shape.height = 1.08 if on else 1.7; hull.position.y = 0.54 if on else 0.85

func _ready() -> void:
	collision_layer = 16; collision_mask = 1 | 2 | 4
	floor_max_angle = deg_to_rad(52); floor_snap_length = 0.4
	hull.shape = CapsuleShape3D.new()
	hull.shape.radius = 0.32; hull.shape.height = 1.7; hull.position.y = 0.85
	add_child(hull)
	cam.position.y = 1.6; cam.near = 0.06; cam.far = 700; cam.fov = 72
	add_child(cam)
	dress()
	cam.add_child(staff); cam.add_child(other); other.visible = false

var other := Node3D.new() # your other hand. It waves
var hi := 0.0
func wave() -> void: hi = Wizard.HI
func dress() -> void: # hold the staff you made, in the sleeve you chose
	for c in staff.get_children(): c.free()
	var l: Dictionary = main.look
	var n := Staffs.build(l.staff, {"front": 0.6})
	staff.add_child(n); tip = n.get_node("tip")
	var h := Geo.new()
	var at := Staffs.mid(l.staff, -0.24)
	var fist := maxf(0.062, Staffs.girth(l.staff, -0.24) + 0.02) # closes round even the thickest staff
	h.ball("skin", at + Vector3(0, 0, 0.012), Vector3(fist, 0.058, fist), 4, 7)
	for i in 4: h.ball("skin", at + Vector3(-fist * 0.75, 0.036 - i * 0.025, 0.0), Vector3(0.03, 0.014, fist * 0.6), 3, 5)
	var s := Geo.new()
	s.tube("cloth", [at + Vector3(0.03, -0.05, 0.09), at + Vector3(0.1, -0.18, 0.3), at + Vector3(0.2, -0.42, 0.7)], [0.085, 0.12, 0.17], 7, 2)
	var t := Geo.new()
	t.tube("cloth", [at + Vector3(0.025, -0.04, 0.07), at + Vector3(0.04, -0.065, 0.115)], [0.095, 0.1], 7, 0.2)
	for q in [[h, l.skin], [s, l.robe], [t, l.trim]]: Kit.show_mesh(q[0].mesh({"front": 0.6, "tint": Color(q[1])}), staff)
	for c in other.get_children(): c.free()
	var hs := Geo.new(); var ht := Geo.new() # turns at the elbow, which is the origin
	hs.tube("cloth", [Vector3(-0.02, -0.12, 0.12), Vector3(0, 0, 0), Vector3(0, 0.27, 0)], [0.12, 0.1, 0.085], 7, 2); ht.tube("cloth", [Vector3(0, 0.255, 0), Vector3(0, 0.3, 0)], [0.093, 0.099], 7, 0.2)
	for q in [[Wizard.open_hand(Vector3(0, 0.335, 0), Vector3.UP, 1.35), l.skin], [hs, l.robe], [ht, l.trim]]: Kit.show_mesh(q[0].mesh({"front": 0.6, "tint": Color(q[1])}), other)

func look(d: Vector2) -> void:
	yaw -= d.x; pitch = clampf(pitch - d.y, -1.5, 1.5)
	sway += d * 0.6

func _physics_process(dt: float) -> void:
	if not main or main.mode == "title": return
	rotation.y = yaw; cam.rotation.x = pitch
	var go := Vector2.ZERO
	var run := false
	if main.mode == "play" and not main.robot:
		go = Vector2(float(Input.is_key_pressed(KEY_D)) - float(Input.is_key_pressed(KEY_A)), float(Input.is_key_pressed(KEY_S)) - float(Input.is_key_pressed(KEY_W))).limit_length(1.0)
		run = Input.is_key_pressed(KEY_SHIFT) and not main.building
	elif main.robot: go = main.robot_go
	var space: bool = (Input.is_key_pressed(KEY_SPACE) and not main.robot or main.up_key) and main.mode == "play"
	var held_on: bool = main.sites.riding != Sites.NONE
	var ctrl: bool = Input.is_key_pressed(KEY_CTRL) and not main.robot and main.mode == "play"
	if ctrl and not duck and not wet and not main.broom.riding: sit_low(true); set_meta("ctrl", true)
	elif not ctrl and has_meta("ctrl"):
		sit_low(false)
		if not duck: remove_meta("ctrl")
	if duck and (wet or main.mount or held_on or climb): sit_low(false)
	if duck: run = false
	shake = maxf(shake - dt, 0)
	if pull or dash:
		if main.grab or main.mount or held_on or climb or numb > 0: pull_off(); dash = {}
		elif pull and swing(dt, space): carry(dt); return
		elif dash and shoot(dt): carry(dt); return
	numb = maxf(numb - dt, 0)
	if main.net.root > 0: go = Vector2.ZERO; space = false
	if numb > 0: go = Vector2.ZERO; space = false; cam.rotation.z = randf_range(-0.04, 0.04)
	else: cam.rotation.z = lerpf(cam.rotation.z, 0, 1.0 - exp(-dt * 10))
	under = position.y < -1.62 and not held_on and main.mount == null
	breath = clampf(breath + (-dt / LUNGS / (1.0 + 0.6 * main.hobby.rune("breath")) * (0.0 if (main.feel("gills") or main.feel("fin")) else 1.0) if under else dt / 3.0), 0, 1)
	gasp -= dt
	if breath <= 0 and gasp <= 0: gasp = 1.3; main.damage(9); Kit.sfx("bubble")
	if main.grab and is_instance_valid(main.grab.by): position = position.lerp(main.grab.by.hold_at(), 1.0 - exp(-dt * 14)); velocity = Vector3.ZERO; fall = 0; carry(dt); return
	if main.mount: # sitting down, so your eyes are lower
		main.mount.ridden(dt, go, run, space); position = main.mount.saddle(); velocity = Vector3.ZERO; wet = false; fall = 0; carry(dt); return
	if main.broom.riding:
		main.broom.fly(dt, go, run, space); carry(dt); return
	if climb: hang(dt, go, space); carry(dt); return
	main.sites.steer = go if held_on else Vector2.ZERO
	if held_on: position = main.sites.seat(); velocity = Vector3.ZERO; wet = false; fall = 0; carry(dt); return
	var was := wet
	wet = position.y < -0.9
	if wet and not was and velocity.y < -2.5: Kit.sfx("splash"); main.magic.burst(Vector3(position.x, 0.1, position.z), Color(0.8, 0.95, 1), 9, 3.0, "drop", 0.2)
	var speed: float = 4.4 * (1.6 if run else 1.0) * (1.25 if main.yard.on_path and not wet else 1.0) * (1.3 if main.feel("swift") else 1.0) * (1.7 if main.feel("stride") else 1.0) * (0.55 if wet else 1.0) * (0.5 if duck else 1.0) * (1.0 + 0.06 * main.hobby.rune("stride")) * (0.22 if sunk > 0.02 else 1.0)
	var want := basis * Vector3(go.x, 0, go.y) * speed
	var grip := 11.0 if is_on_floor() or wet else 2.5
	icy = is_on_floor() and (on_temp("ice") or position.y < 0.45 and main.land.frozen(position.x, position.z))
	if icy: grip = 1.5 if go != Vector2.ZERO else 0.55 # you slide on
	velocity.x = lerpf(velocity.x, want.x, 1.0 - exp(-dt * grip)); velocity.z = lerpf(velocity.z, want.z, 1.0 - exp(-dt * grip))
	if wet and (position.y < -1.35 or pitch < -0.6 and go.y < 0): # swim where you look
		var to := cam.global_basis * Vector3(go.x, 0, go.y) * 3.2 * (1.45 if run else 1.0) * (1.8 if main.feel("fin") else 1.0) * (1.3 if main.feel("swift") else 1.0) + Vector3(0, 3.0 if space else ((2.6 if position.y > -3.5 else 0.2) if go == Vector2.ZERO else 0.0), 0)
		velocity = velocity.lerp(to, 1.0 - exp(-dt * 4)); fall = 0.0
	elif wet: velocity.y = lerpf(velocity.y, clampf((-0.95 - position.y) * 4.0, -1, 3) + (3.4 if space else 0.0), 1.0 - exp(-dt * 5))
	elif main.feel("wing") and slam < 0: velocity.y = lerpf(velocity.y, 4.6 if space else -1.5, 1.0 - exp(-dt * 3.5)); fall = 0.0
	elif gliding(): # the nose goes where you look: down is fast, up is slow
		var ahead := -basis.z
		var fast := clampf(8.0 - pitch * 7.0, 5.0, 15.0)
		velocity.y = lerpf(velocity.y, clampf(-1.5 + minf(pitch, 0.25) * 6.0, -9.0, -0.9) - (1.6 if fast < 6.5 else 0.0), 1.0 - exp(-dt * 3.0)); velocity.x = lerpf(velocity.x, ahead.x * fast, 1.0 - exp(-dt * 2.6)); velocity.z = lerpf(velocity.z, ahead.z * fast, 1.0 - exp(-dt * 2.6)); fall = 0.0
	else: velocity.y -= (6.0 if main.feel("float") and velocity.y < 0 and slam < 0 else 17.0) * dt
	if is_on_floor():
		if fall > 0.85: main.magic.deed("gust")
		fall = 0.0
		if slam >= 0: main.arts.stomp(slam - position.y); slam = -1.0
		if space and duck: sit_low(false)
		elif space and sunk > 0.02: velocity.y = 2.2; sunk = maxf(sunk - 0.13, 0.0); velocity += basis * Vector3(go.x, 0, go.y) * 3.4; Kit.sfx("squelch", -8)
		elif space: velocity.y = 6.6 * (1.35 if main.feel("float") else 1.0) * (1.25 if main.feel("stride") else 1.0)
	elif velocity.y < 0 and not wet: fall += dt
	if wet and slam >= 0: slam = -1.0
	var hard := velocity.y
	move_and_slide()
	if is_on_floor() and hard < -1.0 and on_temp("bounce"): velocity.y = 13.5; fall = 0.0; position.y += 0.05; Kit.sfx("squeak", 0, 0.8); main.arts.fx(position, Color(1, 0.6, 0.9), 8, 3)
	if position.y < main.land.y(position.x, position.z) - 1.2: position.y = main.land.y(position.x, position.z) + 0.3
	carry(dt)
func gliding() -> bool: return main.hand == "glider" and main.count("glider") > 0 and main.mode == "play" and not is_on_floor() and velocity.y < 0.5 and slam < 0 and not wet and numb <= 0
func on_temp(kind: String) -> bool:
	for i in get_slide_collision_count():
		var h := get_slide_collision(i)
		if h.get_collider() and h.get_collider().get_meta("temp", "") == kind and h.get_normal().y > 0.5: return true
	return false
func swing(dt: float, space: bool) -> bool: # pulled along by a vine
	if pull.has("on") and main.sites.up.has(pull.on[0]): pull.to = main.sites.up[pull.on[0]].xf * pull.on[1]
	var from := position + Vector3(0, 0.9, 0)
	var to_: Vector3 = pull.to
	var way := to_ - from
	pull.t -= dt; fall = 0.0; slam = -1.0
	velocity = velocity.lerp(way.normalized() * 17.0, 1.0 - exp(-dt * 9))
	var was := position
	move_and_slide()
	pull.stuck = pull.stuck + dt if position.distance_to(was) < 17.0 * dt * 0.15 else 0.0
	var n: Node3D = pull.n
	var a := tip.global_position
	n.global_position = a
	if a.distance_to(pull.to) > 0.1: n.look_at(pull.to, Vector3.UP if absf((pull.to - a).normalized().y) < 0.98 else Vector3.RIGHT); n.scale = Vector3(1, 1, a.distance_to(pull.to))
	if way.length() < 1.3 or pull.t <= 0 or space or pull.stuck > 0.25:
		velocity = velocity * 0.35 + Vector3(0, 5.8 if pull.to.y > position.y - 0.5 else 2.0, 0); pull_off()
	return true
func shoot(dt: float) -> bool: # a rush forward
	dash.t -= dt; velocity = dash.v; fall = 0.0; move_and_slide()
	wet = position.y < -0.9
	for f in main.arts.foes(position + Vector3(0, 0.8, 0), 1.3):
		if f in dash.hit: continue
		dash.hit.append(f); f.hurt(12 + main.magic.power("rush") * 3); f.shove(dash.v * 0.6 + Vector3(0, 2, 0))
	if randf() < dt * 50: main.arts.fx(position + Vector3(0, 0.8, 0), Color(0.7, 0.88, 1), 1, 1.0, "drop" if wet else "spark")
	if position.y < main.land.y(position.x, position.z) - 1.0: position.y = main.land.y(position.x, position.z) + 0.1
	if dash.t <= 0 or is_on_wall(): velocity *= 0.35; dash = {}
	return true
func hang(dt: float, go: Vector2, space: bool) -> void: # W up, S down, Space to let go
	if not main.sites.up.has(climb.cell): climb = {}; return
	var xf: Transform3D = main.sites.up[climb.cell].xf
	var l: Array = climb.l
	var tall: float = l[1].y - l[0].y
	climb.t += -go.y * dt * 2.7; velocity = Vector3.ZERO; fall = 0.0; wet = false
	if absf(go.y) > 0.1:
		stride += dt
		if stride > 0.42: stride = 0; Kit.sfx("step", -10, 0.8)
	if climb.t >= tall + 0.05: position = xf * (l[1] + l[2] * 1.15 + Vector3(0, 0.12, 0)); climb = {}; return
	if climb.t < -0.05 or space: position = xf * (l[0] + Vector3(0, maxf(climb.t, 0.05), 0) - l[2] * 0.15); climb = {}; return
	position = xf * (l[0].lerp(l[1], clampf(climb.t / tall, 0, 1)))
func carry(dt: float) -> void: # the hand and the staff
	var v := Vector2(velocity.x, velocity.z).length()
	if is_on_floor() and v > 1.0 and not icy:
		bob += dt * v * 1.75; stride += v * dt
		if stride > 2.1: stride = 0; Kit.sfx("step", -14, 1.0); main.living.stepped()
	jab = move_toward(jab, 0, dt * 3.6); sway = sway.lerp(Vector2.ZERO, 1.0 - exp(-dt * 9))
	low = lerpf(low, 1.0 if duck else 0.0, 1.0 - exp(-dt * 11))
	cam.position = Vector3(0, 1.6 - low * 0.65 - sunk * 1.35 * (1.0 - low * 0.5) + sin(bob * 2) * 0.03, 0) + (Vector3(randf_range(-1, 1), randf_range(-1, 1), 0) * shake * 0.16 if shake > 0 else Vector3.ZERO)
	other.visible = hi > 0.0
	if hi > 0.0:
		hi = maxf(hi - dt, 0.0); var u := Wizard.lift(hi)
		other.position = Vector3(-0.40 - sway.x * 0.2, lerpf(-0.95, -0.36, u) + sin(bob * 2.0) * 0.006 + sway.y * 0.2, -0.80); other.rotation = Vector3(-0.08, 0.12, 0.06 + sin((Wizard.HI - hi) * 11.5) * 0.36 * u)
	var j := sin(jab * PI)
	staff.position = Vector3(0.50 + sin(bob) * 0.012 - sway.x * 0.25 - j * 0.12, -0.46 + absf(cos(bob)) * 0.014 + sway.y * 0.2 + j * 0.08, -0.72 - j * 0.22)
	staff.rotation = Vector3(-0.22 - j * 0.75, 0.1, -0.02 + j * 0.42)
