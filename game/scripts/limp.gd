class_name Limp extends Node3D
# Anything that falls down and does not get up: every part becomes a body of its own, held to the next at the joint.
# After a while it turns to dust. The grains let go, drift apart, gather into a cloud, and the cloud thins out.
const LAYER := 32
const MOST := 7 # the oldest goes to dust early when there are more
static var all: Array[Limp] = []
static var tones := {} # the average colour of a texture
var main: Node
var parts := [] # {"rb", "ms": meshes, "from": what it hangs on}
var life := 36.0
var t := 0.0
var dusty := -1.0
var cloud: MultiMeshInstance3D
var solids := [] # materials that crumble
var size := 1.0
var bones: Skeleton3D # a wizard is one soft skin over its bones
var lead: RigidBody3D # the part a camera should watch
var toward := Vector3(0.5, 0, 0.2)

static func drop(m: Node, from: Beast, push: Vector3) -> Limp:
	var l := Limp.new()
	l.main = m; m.world.add_child(l); l.life = randf_range(30.0, 45.0)
	var nodes: Array = [from.body, from.head] + from.limbs
	var kept := []
	for n in nodes:
		var ms := l.skins(n, nodes)
		if ms.is_empty(): continue
		kept.append(n); l.part(n, ms)
	for i in range(1, kept.size()):
		var up: Node = kept[i].get_parent()
		while up and up != from and not up in kept: up = up.get_parent()
		var k: int = kept.find(up)
		if k < 0 or k == i or from.kind == "snake" and i > 1: # a row of pieces: each holds on to the nearest one before it
			k = 0
			for j in i: if l.parts[j].rb.global_position.distance_to(l.parts[i].rb.global_position) < l.parts[k].rb.global_position.distance_to(l.parts[i].rb.global_position): k = j
		l.joint(i, k, kept[i].global_position)
	l.ready_(from.SIZE[from.kind], push)
	return l
func skins(n: Node3D, stops: Array) -> Array: # the meshes that belong to this part and not to the next
	var out := []
	if not is_instance_valid(n) or not n.visible: return out
	for c in n.get_children():
		if c in stops or not c is Node3D or not c.visible: continue
		if c is MeshInstance3D and c.mesh and not c.mesh is QuadMesh: out.append(c)
		out.append_array(skins(c, stops))
	return out
func part(n: Node3D, ms: Array) -> void:
	var rb := RigidBody3D.new()
	add_child(rb); rb.global_transform = Transform3D(n.global_basis.orthonormalized(), n.global_position)
	var box := AABB()
	var own := []
	for i in ms.size():
		var mi := MeshInstance3D.new()
		mi.mesh = ms[i].mesh; mi.material_override = ms[i].material_override; mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		rb.add_child(mi); mi.global_transform = ms[i].global_transform; own.append(mi)
		var b: AABB = mi.transform * mi.mesh.get_aabb()
		box = b if i == 0 else box.merge(b)
	body(rb, box); parts.append({"rb": rb, "ms": own, "from": -1, "box": box})
func body(rb: RigidBody3D, box: AABB) -> void:
	var cs := CollisionShape3D.new()
	var h := (box.size * 0.5 * 0.84).max(Vector3.ONE * 0.03)
	var pts := PackedVector3Array()
	for x in [-1.0, 1.0]: for y in [-1.0, 1.0]: for z in [-1.0, 1.0]: # a box with its corners rubbed off, so it rolls and slumps
		pts.append(Vector3(x, y * 0.6, z * 0.6) * h); pts.append(Vector3(x * 0.6, y, z * 0.6) * h); pts.append(Vector3(x * 0.6, y * 0.6, z) * h)
	cs.shape = ConvexPolygonShape3D.new(); cs.shape.points = pts; cs.position = box.get_center(); rb.add_child(cs)
	rb.mass = clampf(h.x * h.y * h.z * 8.0 * 300.0, 0.3, 60.0); rb.collision_layer = LAYER; rb.collision_mask = 1 | 2 | 4 | LAYER
	rb.gravity_scale = 1.45; rb.linear_damp = 0.12; rb.angular_damp = 1.6; rb.continuous_cd = true
	rb.physics_material_override = PhysicsMaterial.new(); rb.physics_material_override.friction = 0.6; rb.physics_material_override.bounce = 0.12
func joint(i: int, k: int, at: Vector3, swing := 1.35, twist := 0.6) -> void:
	var a: RigidBody3D = parts[k].rb
	var b: RigidBody3D = parts[i].rb
	var j := ConeTwistJoint3D.new()
	var way: Vector3 = b.global_transform * parts[i].box.get_center() - at
	way = way.normalized() if way.length() > 0.02 else Vector3.UP
	var y := (Vector3.UP if absf(way.y) < 0.9 else Vector3.RIGHT).cross(way).normalized()
	add_child(j); j.global_transform = Transform3D(Basis(way, y, way.cross(y)), at)
	j.node_a = j.get_path_to(a); j.node_b = j.get_path_to(b); j.set_param(ConeTwistJoint3D.PARAM_SWING_SPAN, swing); j.set_param(ConeTwistJoint3D.PARAM_TWIST_SPAN, twist)
	parts[i].from = k; b.mass = maxf(b.mass, a.mass * 0.14)
func ready_(big: float, push: Vector3) -> void:
	size = big; lead = parts[0].rb if parts else null
	for a in parts: for b in parts: if a != b: a.rb.add_collision_exception_with(b.rb)
	for q in parts: q.rb.linear_velocity = push * randf_range(0.8, 1.15); q.rb.angular_velocity = Vector3(randf_range(-1, 1), randf_range(-1, 1), randf_range(-1, 1)) * (2.0 + push.length() * 0.45)
	all = all.filter(func(l): return is_instance_valid(l)); all.append(self)
	var up := all.filter(func(l): return l.dusty < 0 and not l.bones)
	for i in maxi(up.size() - MOST, 0): up[i].life = minf(up[i].life, up[i].t)

# ---------- a whole wizard ----------
static func wizard(m: Node, who: Wizard, push: Vector3) -> Limp:
	var l := Limp.new()
	l.main = m; m.world.add_child(l); l.life = 9999.0; l.global_transform = who.global_transform
	var H: float = who.neck
	var arm := {}
	for s in [-1.0, 1.0]: arm[s] = who.arms_[s] # shoulder, elbow, hand
	who.hi = 0.0; for q in who.free_arm: if is_instance_valid(q): q.transform = Transform3D()
	if who.free_arm.size() > 4 and is_instance_valid(who.free_arm[4]): who.free_arm[3].visible = true; who.free_arm[4].visible = false
	var defs := [["hips", Vector3(0, H * 0.52, 0), Vector3(0.40, H * 0.26, 0.32), -1], ["chest", Vector3(0, H * 0.80, 0), Vector3(0.42, H * 0.30, 0.32), 0], ["head", who.skull_at, Vector3(who.skull_r.x * 2.1, who.skull_r.y * 2.1, who.skull_r.z * 2.1), 1]]
	for s in [1.0, -1.0]: var a: Array = arm[s]; defs.append(["arm", (a[0] + a[2]) / 2.0, Vector3(0.13, 0.13, a[0].distance_to(a[2])), 1, a])
	for s in [1.0, -1.0]: defs.append(["leg", Vector3(s * 0.11, H * 0.21, 0), Vector3(0.19, H * 0.40, 0.26), 0])
	var sk := Skeleton3D.new()
	l.add_child(sk); l.bones = sk
	for d in defs:
		var rb := RigidBody3D.new()
		var b := Basis()
		if d[0] == "arm": b = Basis.looking_at((d[4][2] - d[4][0]).normalized(), Vector3.UP)
		l.add_child(rb); rb.transform = Transform3D(b, d[1])
		var box := AABB(-d[2] / 2.0, d[2])
		l.body(rb, box); l.parts.append({"rb": rb, "ms": [], "from": d[3], "box": box, "rest": rb.transform})
		var i := sk.add_bone(d[0] + str(sk.get_bone_count()))
		sk.set_bone_rest(i, rb.transform); sk.set_bone_pose_position(i, rb.transform.origin); sk.set_bone_pose_rotation(i, rb.transform.basis.get_rotation_quaternion())
	var pins := [Vector3.ZERO, Vector3(0, H * 0.65, 0), Vector3(0, H * 0.99, 0), arm[1.0][0], arm[-1.0][0], Vector3(0.11, H * 0.42, 0), Vector3(-0.11, H * 0.42, 0)]
	for i in range(1, defs.size()): l.joint(i, defs[i][3], l.global_transform * pins[i], [0.0, 0.6, 0.65, 1.35, 1.35, 0.8, 0.8][i], 0.35)
	var skin := sk.create_skin_from_rest_transforms()
	for mi in who.get_children():
		if not mi is MeshInstance3D or not mi.visible or mi.is_queued_for_deletion(): continue
		var am := ArrayMesh.new()
		for s in mi.mesh.get_surface_count():
			var ar: Array = mi.mesh.surface_get_arrays(s)
			var bn := PackedInt32Array()
			var wt := PackedFloat32Array()
			for v in ar[Mesh.ARRAY_VERTEX]:
				var w := weights(mi.transform * v, H, who, arm)
				for q in w: bn.append(q[0]); wt.append(q[1])
			ar[Mesh.ARRAY_BONES] = bn; ar[Mesh.ARRAY_WEIGHTS] = wt
			am.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, ar); am.surface_set_material(s, mi.mesh.surface_get_material(s))
		var n := MeshInstance3D.new()
		n.mesh = am; n.material_override = mi.material_override; n.custom_aabb = AABB(Vector3(-60, -60, -60), Vector3(120, 120, 120)); n.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		sk.add_child(n); n.skeleton = NodePath(".."); n.skin = skin; l.parts[0].ms.append(n)
	if is_instance_valid(who.staff): # it slips out of your hand
		var st: Array = l.skins(who.staff, [])
		if st: l.part(who.staff, st)
	l.ready_(0.9, push); l.lead = l.parts[1].rb
	return l
static func weights(v: Vector3, H: float, who: Wizard, arm: Dictionary) -> Array: # four bones for every corner
	var s := 1.0 if v.x >= 0 else -1.0
	var a: Array = arm[s]
	var r: float = maxf(who.body.call(v.y), 0.05) if v.y < H else 0.12
	var out := sqrt(pow(v.x / r, 2.0) + pow(v.z / (r * 0.8), 2.0)) # 1 is on the cloth of the robe
	var near := minf(v.distance_to(Geometry3D.get_closest_point_to_segment(v, a[0], a[1])), v.distance_to(Geometry3D.get_closest_point_to_segment(v, a[1], a[2])))
	var f := clampf((v - a[0]).dot((a[2] - a[0]).normalized()) / a[0].distance_to(a[2]), 0, 1)
	var on_arm := 0.0
	if v.y < H * 0.99 and near < 0.22: on_arm = maxf(smoothstep(0.98, 1.22, out) * smoothstep(0.0, 0.28, f), 1.0 if v.distance_to(a[2]) < 0.09 else 0.0)
	var up := smoothstep(H * 0.97, H * 1.02, v.y)
	var chest := smoothstep(H * 0.56, H * 0.74, v.y)
	var leg := 1.0 - smoothstep(H * 0.22, H * 0.50, v.y)
	var side := smoothstep(-0.12, 0.12, v.x)
	if on_arm > 0.0: return [[3 if s > 0 else 4, on_arm], [1, (1.0 - on_arm) * maxf(chest, 0.001)], [0, (1.0 - on_arm) * (1.0 - maxf(chest, 0.001))], [2, 0.0]]
	if leg > 0.0: return [[0, 1.0 - leg], [5, leg * side], [6, leg * (1.0 - side)], [1, 0.0]]
	return [[2, up], [1, (1.0 - up) * chest], [0, (1.0 - up) * (1.0 - chest)], [5, 0.0]]

# ---------- every frame ----------
func _physics_process(dt: float) -> void:
	if not is_instance_valid(main) or dusty > 1.6: return
	var p: Vector3 = main.player.position
	for q in parts:
		var rb: RigidBody3D = q.rb
		var at := rb.to_global(q.box.get_center())
		if at.length() > 1e6 or not at.is_finite(): queue_free(); return
		var g: float = main.land.y(at.x, at.z)
		if at.y < g - 0.9: rb.global_position.y += g - at.y + 0.3; rb.linear_velocity = Vector3.ZERO
		if at.y < 0.0 and g < -0.1: # it floats, and rocks a little
			rb.apply_central_force(Vector3(0, rb.mass * 14.2 * clampf(-at.y * 4.0, 0.0, 1.5), 0)); rb.linear_velocity *= exp(-dt * 1.8); rb.angular_velocity *= exp(-dt * 1.5)
		if main.mode == "play" and not bones: # you can shove it along with your feet
			var d := (at - p) * Vector3(1, 0, 1)
			if d.length() < 0.42 + q.box.size.length() * 0.22 and absf(at.y - p.y - 0.4) < 1.0 and main.player.velocity.length() > 0.8: rb.sleeping = false; rb.apply_central_impulse((d.normalized() * 1.1 + Vector3(0, 0.5, 0)) * rb.mass * minf(main.player.velocity.length(), 7.0) * dt * 7.0)
func _process(dt: float) -> void:
	if not is_instance_valid(main): return
	t += dt
	if bones and dusty < 1.7:
		var back := bones.global_transform.affine_inverse()
		for i in bones.get_bone_count():
			var x: Transform3D = back * parts[i].rb.global_transform
			bones.set_bone_pose_position(i, x.origin); bones.set_bone_pose_rotation(i, x.basis.get_rotation_quaternion())
	if t > life and dusty < 0: crumble()
	if dusty >= 0:
		dusty += dt; cloud.material_override.set_shader_parameter("age", dusty)
		for m in solids: m.set_shader_parameter("gone", clampf(dusty / 1.6, 0, 1))
		if dusty > 1.7 and solids:
			solids = []
			for q in parts:
				for mi in q.ms: mi.visible = false
				q.rb.freeze = true
		if dusty > 7.6: all.erase(self); queue_free()
static func blow(at: Vector3, r: float, v: Vector3) -> void: # wind and bangs move what lies about
	for l in all: if is_instance_valid(l) and l.dusty < 0: for q in l.parts:
		if q.rb.global_position.distance_to(at) < r: q.rb.sleeping = false; q.rb.apply_central_impulse((v + Vector3(randf_range(-1, 1), randf_range(0, 1), randf_range(-1, 1))) * q.rb.mass)

# ---------- dust ----------
static func tone(tex: Texture2D) -> Color:
	if not tex: return Color.WHITE
	if tones.has(tex): return tones[tex]
	var im := tex.get_image()
	if im.is_compressed(): im.decompress()
	im.convert(Image.FORMAT_RGBA8)
	var c := Vector3.ZERO
	var n := 0.0
	for i in 40: var q := im.get_pixel(randi() % im.get_width(), randi() % im.get_height()); c += Vector3(q.r, q.g, q.b) * q.a; n += q.a
	c /= maxf(n, 0.01); tones[tex] = Color(c.x, c.y, c.z); return tones[tex]
func crumble() -> void:
	dusty = 0.0
	var mm := MultiMesh.new()
	var quad := QuadMesh.new()
	quad.size = Vector2.ONE * 2.0; mm.mesh = quad; mm.transform_format = MultiMesh.TRANSFORM_3D; mm.use_colors = true; mm.use_custom_data = true
	var got := []
	var mid := Vector3.ZERO
	var low := INF
	var high := -INF
	var many := []
	for q in parts: for mi in q.ms: for s in mi.mesh.get_surface_count(): many.append([mi, s, mi.mesh.surface_get_array_len(s) / 3])
	var total: float = maxf(many.reduce(func(a, b): return a + b[2], 0), 1)
	var want := clampf(320.0 + 220.0 * size, 320.0, 640.0)
	for e in many:
		var mi: MeshInstance3D = e[0]
		var ar: Array = mi.mesh.surface_get_arrays(e[1])
		var vs: PackedVector3Array = ar[Mesh.ARRAY_VERTEX]
		var mat: ShaderMaterial = mi.material_override if mi.material_override else mi.mesh.surface_get_material(e[1])
		var c := tone(mat.get_shader_parameter("tex")) if mat else Color.GRAY
		var tn = mat.get_shader_parameter("tint") if mat else null
		if tn is Color: c = c * tn
		for i in ceili(want * e[2] / total):
			var tri := 0
			var most := -1.0
			for k in 3: # the larger of three, so big faces get more of it
				var j := (randi() % maxi(vs.size() / 3, 1)) * 3
				var ar_ := (vs[j + 1] - vs[j]).cross(vs[j + 2] - vs[j]).length()
				if ar_ > most: most = ar_; tri = j
			var u := randf()
			var w := randf()
			if u + w > 1: u = 1 - u; w = 1 - w
			var v := vs[tri] * (1 - u - w) + vs[tri + 1] * u + vs[tri + 2] * w
			var at: Vector3
			if bones and ar[Mesh.ARRAY_BONES]:
				at = Vector3.ZERO
				for k in 4:
					var bi: int = ar[Mesh.ARRAY_BONES][tri * 4 + k]
					var wt: float = ar[Mesh.ARRAY_WEIGHTS][tri * 4 + k]
					if wt > 0: at += parts[bi].rb.global_transform * (parts[bi].rest.affine_inverse() * v) * wt
			else: at = mi.global_transform * v
			var vc: Color = ar[Mesh.ARRAY_COLOR][tri] if ar[Mesh.ARRAY_COLOR] else Color.WHITE
			got.append([at, c * vc]); mid += at; low = minf(low, at.y); high = maxf(high, at.y)
	if got.is_empty(): all.erase(self); queue_free(); return
	mid /= got.size(); mm.instance_count = got.size()
	for i in got.size(): # the top lets go first
		mm.set_instance_transform(i, Transform3D(Basis(), got[i][0])); mm.set_instance_color(i, got[i][1])
		mm.set_instance_custom_data(i, Color(randf(), randf(), clampf((high - got[i][0].y) / maxf(high - low, 0.1) * 0.6 + randf() * 0.4, 0, 1), randf()))
	cloud = MultiMeshInstance3D.new(); cloud.multimesh = mm; cloud.custom_aabb = AABB(mid - Vector3.ONE * 12, Vector3.ONE * 24); cloud.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var m := ShaderMaterial.new()
	m.shader = load("res://shaders/dust.gdshader"); m.set_shader_parameter("centre", mid); m.set_shader_parameter("size", size); m.set_shader_parameter("wind", toward); cloud.material_override = m
	main.world.add_child(cloud); cloud.global_transform = Transform3D(); tree_exiting.connect(cloud.queue_free)
	for q in parts: for mi in q.ms: # its own copies, so nothing else of this stuff crumbles
		if mi.material_override: mi.material_override = own(mi.material_override)
		else: for s in mi.mesh.get_surface_count(): mi.set_surface_override_material(s, own(mi.mesh.surface_get_material(s)))
	Kit.sfx("sigh", -8, 1.5, mid, main.player.position)
func own(m: Material) -> Material:
	var d: Material = m.duplicate()
	solids.append(d); return d
