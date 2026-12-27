class_name Passing extends Node
# When you die: you step out of yourself, see the wizard fall, and wake up at home. All words are drafts for JC.
var main: Node
var limp: Limp
var t := -1.0 # seconds since it happened
var waking := false
var eye := Vector3.ZERO # what the camera watches
var around := 0.0
var by := "" # what did it
var by_t := 0.0
var line := ""
var lids := 0.0 # 1: your eyes are shut
const LINES := ["The dark goes quiet", "Everything stops for a moment", "The staff goes out", "You lie very still"]
func blame(n: float) -> void: # remembered for a few seconds, whoever is nearest and angry
	if n <= 0: return
	var p: Vector3 = main.player.position
	by = ""; by_t = 6.0
	if main.net.last_foe_t > 0 and main.net.fight: by = "It was " + main.net.last_foe; return
	if main.player.breath <= 0: by = "The water kept you"; return
	if main.grab and is_instance_valid(main.grab.by): by = "It was the " + main.grab.by.title(); return
	var best: float = 9.0
	if main.demon.alive and main.demon.global_position.distance_to(p) < best: best = main.demon.global_position.distance_to(p); by = "It was the Demon"
	for b in main.herd.all:
		if b.alive and not b.tame and (b.mood == "angry" or b is Wild and b.kind in Wild.FIERCE) and b.position.distance_to(p) < best: best = b.position.distance_to(p); by = "It was the " + (b.title() if b is Wild else {"thig": "Thig", "bigfoot": "Bigfoot", "fairy": "Fairies", "goohawk": "Goohawk"}[b.kind])
func start() -> void:
	var p: Player = main.player
	t = 0.0; waking = false; line = LINES.pick_random() if not main.is_night() else LINES[0]; around = randf_range(-0.5, 0.5)
	var who := Wizard.new()
	main.world.add_child(who); who.position = p.position; who.rotation.y = p.yaw; who.runes = main.hobby.sash; who.wear(main.look, ImageTexture.create_from_image(main.robe))
	limp = Limp.wizard(main, who, p.velocity.limit_length(9.0) * 0.8 + p.global_basis.z * 1.6 + Vector3(0, 2.2, 0)); who.queue_free()
	eye = p.position + Vector3(0, 1.4, 0)
	main.cine.global_transform = p.cam.global_transform; main.cine.fov = p.cam.fov; main.cine.current = true; p.staff.visible = false; p.velocity = Vector3.ZERO
	Kit.sfx("fall", 2, 0.8); Engine.time_scale = 0.45 if not main.robot and not main.net.on else 1.0 # slowly at first
func step(dt: float) -> void:
	by_t -= dt
	if lids > 0 and main.mode != "dead": lids = maxf(lids - dt * 0.55, 0)
	if main.mode != "dead" or t < 0: return
	var real := dt / Engine.time_scale
	t += real; main.player.staff.visible = false; main.hobby.gear.visible = false
	if t > 1.3 and Engine.time_scale < 1.0: Engine.time_scale = minf(Engine.time_scale + real * 0.8, 1.0)
	if not is_instance_valid(limp) or not is_instance_valid(limp.lead): return
	var c: Camera3D = main.cine
	var at: Vector3 = limp.lead.global_position + Vector3(0, 0.25, 0)
	if waking: at = eye + Vector3(0, real * 0.5, 0) # it goes up with the dust
	eye = eye.lerp(at, 1.0 - exp(-real * 4.0))
	around += real * 0.11
	var far := lerpf(2.3, 3.3, smoothstep(0.0, 5.0, t))
	var a: float = main.player.yaw + around
	var to := eye + Vector3(sin(a) * far, lerpf(0.8, 1.15, smoothstep(0.0, 3.0, t)), cos(a) * far)
	var wall: Dictionary = main.ray(eye + Vector3(0, 0.3, 0), to, 1 | 2 | 4)
	if wall: to = (eye + Vector3(0, 0.3, 0)).lerp(wall.position, 0.86)
	to.y = maxf(to.y, maxf(main.land.y(to.x, to.z), 0.0) + 0.35)
	var k := smoothstep(0.0, 0.9, t)
	c.global_position = c.global_position.lerp(to, (1.0 - exp(-real * 5.0)) * maxf(k, 0.15))
	var want := c.global_transform.looking_at(eye, Vector3.UP).basis.get_rotation_quaternion()
	c.quaternion = c.quaternion.slerp(want, (1.0 - exp(-real * 7.0)) * maxf(k, 0.1)); c.fov = lerpf(c.fov, 56.0, 1.0 - exp(-real * 2))
func can_wake() -> bool: return t > 2.6 and not waking
func wake() -> void:
	if not can_wake(): return
	waking = true; Engine.time_scale = 1.0; Kit.sfx("twinkle", 0, 0.7)
	if is_instance_valid(limp):
		var home_: Vector3 = main.home if main.home != Vector3.INF else Vector3.ZERO
		limp.toward = ((home_ - eye) * Vector3(1, 0, 1)).normalized() * 1.2 + Vector3(0, 0.3, 0); limp.crumble() # and what is left of you goes home
	await get_tree().create_timer(3.4 if not main.robot else 0.8).timeout
	if main.mode != "dead": return
	await main.fade(1.0, 1.0)
	if main.mode != "dead": return
	if is_instance_valid(limp): Limp.all.erase(limp); limp.queue_free()
	t = -1.0; lids = 1.0; main.come_back()
func helped(by_whom: String) -> void: # somebody pulled you up
	if waking or t < 0: return
	if is_instance_valid(limp): Limp.all.erase(limp); limp.queue_free()
	stop(); lids = 0.6; main.hp = 45.0; main.fighting = 0.0; main.cine.fov = 60; main.player.staff.visible = true; main.player.velocity = Vector3.ZERO; main.black = 0.0; main.play()
	main.say("%s helped you up" % by_whom); Kit.sfx("chime", -2)
func stop() -> void: Engine.time_scale = 1.0; t = -1.0; waking = false
func draw(h: Hud, W: float, H: float) -> void:
	var bar := smoothstep(0.2, 1.4, t) * H * 0.105
	h.draw_rect(Rect2(0, 0, W, bar), Color.BLACK); h.draw_rect(Rect2(0, H - bar, W, bar), Color.BLACK)
	var out := 1.0 - (smoothstep(0.0, 1.0, t - wake_t) if waking else 0.0)
	if not waking: wake_t = t
	var a := smoothstep(1.3, 2.3, t) * out
	if a <= 0: return
	var y := H * 0.25
	var n := int(clampf((t - 1.3) * 22.0, 0, line.length()))
	h.text(line.left(n), Vector2(W / 2, y), 46, Color(1, 0.95, 0.84, a))
	var w := 210.0 * smoothstep(1.8, 3.0, t)
	h.draw_line(Vector2(W / 2 - w, y + 40), Vector2(W / 2 + w, y + 40), Color(1, 0.9, 0.7, a * 0.6), 2); h.draw_circle(Vector2(W / 2, y + 40), 4, Color(1, 0.9, 0.7, a))
	var b := smoothstep(2.2, 3.0, t) * out
	h.text(by if by != "" else "You were alone", Vector2(W / 2, y + 66), 20, Color(1, 0.72, 0.62, b))
	h.text("Day %d" % (main.days + 1), Vector2(W / 2, y + 94), 17, Color(0.85, 0.88, 1, b * 0.9))
	if can_wake():
		var c := smoothstep(2.6, 3.3, t)
		h.cap("h_wake", Rect2(W / 2 - 100, H * 0.905, 200, 44), "Wake up", 21, true)
		h.text("Nothing is lost. You still have everything you carried", Vector2(W / 2, H * 0.905 - 26), 15, Color(0.9, 0.92, 1, c))
var wake_t := 0.0
func draw_lids(h: Hud, W: float, H: float) -> void: # you open your eyes, shut them once more, and open them
	if lids <= 0: return
	var k := 1.0 - lids
	var open_ := smoothstep(0.0, 0.35, k) * 0.35 - smoothstep(0.35, 0.5, k) * 0.3 + smoothstep(0.5, 1.0, k) * 0.95
	for s in [-1.0, 1.0]:
		var pts := PackedVector2Array([Vector2(0, H / 2 + s * H), Vector2(W, H / 2 + s * H)])
		for i in 21: var f := 1.0 - i / 20.0; pts.append(Vector2(W * f, H / 2 + s * H * open_ * (0.12 + 0.75 * sin(f * PI))))
		h.draw_colored_polygon(pts, Color.BLACK)
