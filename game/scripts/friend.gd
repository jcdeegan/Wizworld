class_name Friend extends Node3D
# Another wizard, run by somebody else's computer. It has what spells expect of anything they can hit.
const SIZE := {"wizard": 0.5}
var main: Node
var id := 0
var called := "Your friend"
var look := {}
var robe := PackedByteArray()
var kind := "wizard"
var alive := true
var tame := false
var still := 0.0
var iced := false
var slow := 0.0
var mood := "calm"
var mood_t := 0.0
var dread := 0.0
var think := 0.0
var push := Vector3.ZERO
var hp := 100.0
var fight := false
var rest := false
var busy := false
var duck := false
var wet := false
var shade := false # nobody can see where it went
var glow := false
var held := []
var store := ""
var hand := ""
var mount := ""
var broom: Node3D
var boat := []
var seat: Beast
var goal := Vector3.ZERO
var speed := Vector3.ZERO
var yaw := 0.0
var pitch := 0.0
var since := 0.0
var body: Wizard
var limp: Limp
var bubble: MeshInstance3D
var wings := []
var frost: MeshInstance3D
var tool_: Node3D
var tool_of := ""
var bob := 0.0
var jab := 0.0
var flash := 0.0
var says := ""
var says_t := 0.0
var fl := 0
var pulled := Vector3.ZERO
var pull_t := 0.0

static func make(m: Node, i: int, l: Dictionary, r: PackedByteArray) -> Friend:
	var f := Friend.new()
	f.main = m; f.id = i; m.world.add_child(f); f.body = Wizard.new(); f.add_child(f.body); f.dress(l, r)
	var g := Geo.new(); g.ball("white", Vector3(0, 0.95, 0), Vector3(0.75, 1.1, 0.75), 8, 12, 0, 1, 1, Color(0.7, 0.6, 1.0))
	f.bubble = Kit.show_mesh(g.mesh({"goo": 1.0, "glow": 0.5}), f); f.bubble.visible = false
	g = Geo.new()
	for k in 7: var a := k * 2.4; g.tube("ice", [Vector3(cos(a) * 0.42, -0.1, sin(a) * 0.42), Vector3(cos(a) * 0.34, 0.35 + 0.16 * (k % 4), sin(a) * 0.34)], [0.13, 0.01], 4, 1, Color(1.3, 1.4, 1.5))
	f.frost = Kit.show_mesh(g.mesh({"glow": 0.25}), f); f.frost.visible = false
	for s in [-1.0, 1.0]:
		g = Geo.new(); g.quad("wing", Vector3(0, 0.1, 0), Vector3(1.0 * s, 0.8, 0.1), Vector3(1.05 * s, -0.25, 0.1), Vector3(0, -0.5, 0), Vector3(0, 0, -5)); g.quad("wing", Vector3(0, 0.1, 0.01), Vector3(1.0 * s, 0.8, 0.11), Vector3(1.05 * s, -0.25, 0.11), Vector3(0, -0.5, 0.01), Vector3(0, 0, 5))
		var w := Kit.show_mesh(g.mesh(), f, Vector3(0.05 * s, 1.0, 0.2)); w.visible = false; f.wings.append(w)
	return f
static func stand_in(m: Node, f: Friend) -> Node3D: # a copy that only looks like somebody
	var w := Wizard.new()
	m.arts.add_child(w)
	if f: w.wear(f.look, f.paint())
	else: w.runes = m.hobby.sash; w.wear(m.look, ImageTexture.create_from_image(m.robe))
	return w
func paint() -> ImageTexture:
	var im := Image.new()
	if robe.is_empty() or im.load_png_from_buffer(robe) != OK: im = Image.create_empty(160, 96, false, Image.FORMAT_RGBA8)
	return ImageTexture.create_from_image(im)
func dress(l: Dictionary, r: PackedByteArray) -> void:
	look = Wizard.blank(); look.merge(l, true); Staffs.tidy(look.staff); robe = r
	called = str(look.name).strip_edges().left(18)
	if called == "": called = "The other wizard"
	body.wear(look, paint()); tool_of = ""; if is_instance_valid(broom): broom.queue_free()
func heard(m: Array) -> void: # twenty times a second
	since = 0.0
	goal = m[1]; yaw = m[2]; pitch = m[3]; speed = m[4]; hp = m[6]; hand = m[7]; held = m[8]; mount = m[9]; boat = m[10]; store = m[11]
	var was := fl
	fl = m[5]
	duck = fl & 1; wet = fl & 2; busy = fl & 8; rest = fl & 32; shade = fl & 128; glow = fl & 512
	if bool(fl & 16) != fight:
		fight = fl & 16
		if fight and main.net.fight: main.net.duel_on(self)
		elif fight: main.say("%s wants to duel. Press J to accept" % called, 6.0); Kit.sfx("chime", -4, 0.8)
		elif main.net.fight: main.say("%s has stopped dueling" % called)
	if bool(fl & 4) == alive: # it fell, or it got up
		alive = not fl & 4
		if not alive: fall()
		else:
			if is_instance_valid(limp): Limp.all.erase(limp); limp.queue_free()
			position = goal; body.visible = true
	if was == 0 or position.distance_to(goal) > 9.0: position = goal
	if boat and boat[0] != main.sites.riding: # they have the tiller
		if not main.sites.state.has(boat[0]): main.sites.state[boat[0]] = {}
		var s: Dictionary = main.sites.state[boat[0]]
		s.at = [(s.at[0] as Vector3).lerp(boat[1], 0.4), lerp_angle(s.at[1], boat[2], 0.4)] if s.has("at") and (s.at[0] as Vector3).distance_to(boat[1]) < 9 else [boat[1], boat[2]]
func fall() -> void:
	limp = Limp.wizard(main, body, speed.limit_length(8.0) * 0.8 + Vector3(0, 2.2, 0)); body.visible = false
	Kit.sfx("fall", 0, 0.8, position, main.player.position); main.say("%s has fallen. Help them up with E" % called, 6.0)

# ---------- what spells ask of it ----------
func mid() -> Vector3:
	if not alive and is_instance_valid(limp) and is_instance_valid(limp.lead): return limp.lead.global_position
	return global_position + Vector3(0, 0.95 if not duck else 0.6, 0)
func head_at() -> Vector3: return global_position + Vector3(0, 1.6 if not duck else 1.1, 0)
func hit_by(cam: Camera3D, far: float) -> bool:
	if not alive: return false
	var to := mid() - cam.global_position
	var along := to.dot(-cam.global_basis.z)
	return along > 0 and along < far + 0.6 and (to + cam.global_basis.z * along).length() < 0.75 + along * 0.02
func grounded() -> bool: return bool(fl & 1024)
func bad(_q: Vector3) -> bool: return true
func hurt(n: float) -> void:
	if not main.net.dueling(self) or not alive: return
	flash = 0.25; main.fighting = maxf(main.fighting, 6.0); main.magic.burst(mid(), Color(1, 0.5, 0.4), 8, 2.8); Kit.sfx("hurt", -6, 1.2)
	main.net.last_foe = called; main.net.last_foe_t = 6.0
	main.net.tell(["hurt", n * main.might() * Net.DUEL], true, id)
func hold(s: float, cold: bool) -> void: if main.net.dueling(self): main.net.tell(["hold", minf(s * 0.5, 3.0), cold], true, id)
func shove(v: Vector3) -> void: if main.net.dueling(self): main.net.tell(["shove", v], true, id)
func drag(v: Vector3) -> void: pulled += v

func _process(dt: float) -> void:
	since += dt; says_t -= dt; flash = maxf(flash - dt, 0); jab = move_toward(jab, 0, dt * 3.0); pull_t -= dt
	if pulled != Vector3.ZERO and pull_t <= 0: pull_t = 0.1; if main.net.dueling(self): main.net.tell(["drag", pulled * 4.0], true, id); pulled = Vector3.ZERO
	still = 0.0; mood = "calm"; dread = 0.0
	if not alive: return
	visible = not shade
	var to := goal + speed * minf(since, 0.2)
	var was := position
	position = position.lerp(to, 1.0 - exp(-dt * 14.0))
	if mount != "" and is_instance_valid(seat) and seat.nid == mount: position = seat.saddle() if seat is Wild else position
	rotation.y = lerp_angle(rotation.y, yaw, 1.0 - exp(-dt * 14.0))
	var v := Vector2(position.x - was.x, position.z - was.z).length() / maxf(dt, 0.001)
	var flying: bool = fl & 4096
	if flying and not is_instance_valid(broom): var g := Geo.new(); Broom.model(g, Broom.of(look)); broom = Kit.show_mesh(g.mesh(), self, Vector3(0, 0.72, 0))
	elif not flying and is_instance_valid(broom): broom.queue_free()
	if flying and is_instance_valid(broom): broom.rotation = Vector3(clampf(pitch * 0.7, -0.6, 0.6), 0, 0); broom.position.y = 0.72 + sin(Time.get_ticks_msec() * 0.0023) * 0.03
	var walking := not flying and v > 0.6 and mount == "" and not boat and fl & 1024
	bob = bob + dt * minf(v, 9.0) * 1.75 if walking else lerpf(bob, roundf(bob / PI) * PI, 1.0 - exp(-dt * 6))
	var low := 1.0 if duck else (0.55 if mount != "" or boat or flying else 0.0)
	var k := 1.0 - exp(-dt * 10.0)
	body.scale = body.scale.lerp(Vector3(1.0 + low * 0.1, 1.0 - low * 0.32, 1.0 + low * 0.1) * (1.0 + flash * 0.25), k)
	body.position.y = lerpf(body.position.y, absf(sin(bob)) * 0.07 if walking else (0.0 if mount == "" else 0.1), k)
	var swim := wet and not fl & 1024
	body.rotation = Vector3(lerpf(body.rotation.x, (-0.75 if swim and v > 0.8 else (-0.1 if v > 5 else 0.0)) - sin(jab * PI) * 0.22 + clampf(pitch, -0.5, 0.5) * 0.18, k), 0, lerpf(body.rotation.z, sin(bob) * 0.06, k))
	if rest: body.rotation.x = lerpf(body.rotation.x, 1.35, k)
	bubble.visible = fl & 64 != 0; bubble.rotation.y += dt; frost.visible = fl & 2048 != 0
	for i in 2: wings[i].visible = fl & 256 != 0; wings[i].rotation.y = (0.5 + sin(Time.get_ticks_msec() * 0.009) * 0.45) * (1 if i == 0 else -1)
	if walking and fmod(bob, PI) < dt * v * 1.75 and position.distance_to(main.player.position) < 18: Kit.sfx("step", -12, 0.95, position, main.player.position)
	carry()
func carry() -> void: # what is in their hand instead of the staff
	if hand == tool_of: return
	tool_of = hand
	if is_instance_valid(tool_): tool_.queue_free()
	tool_ = null
	var has: bool = hand != "" and not (hand == "broom" and fl & 4096) and Kit.ITEMS.has(hand)
	if is_instance_valid(body.staff): body.staff.visible = not has
	if not has: return
	tool_ = Node3D.new(); body.add_child(tool_); tool_.position = body.hand_at + Vector3(0, 0.02, -0.05)
	if Kit.ITEMS[hand][1] == "tool" and not hand in Craft.SPEARS:
		var m: Array = main.hobby.tool_model(hand)
		if m and m[0] is Geo and m[0].parts: Kit.show_mesh(m[0].mesh(), tool_).scale = Vector3.ONE * 0.8; return
	var s := Kit.sprite("i_" + hand, 0.34); s.position = Vector3(0, 0.12, 0); tool_.add_child(s)
