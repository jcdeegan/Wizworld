class_name Works
# Tools for putting up a structure on another thread. y = 0 is the floor, the front faces +z.
# While g.hard is true, whatever is drawn is also solid.
var g := Geo.new()
var r := RandomNumberGenerator.new()
var ground: Callable # height of the land under (x, z), measured from the floor
var trunks := [] # [place, turn, what is inside]
var bits := [] # [item, place]
var gates := [] # [hinge, turn, width, height, texture]
var lamps := [] # [place, colour, reach]
var ladders := [] # [foot, top, the way you face while climbing]
var furn := [] # [kind, place, turn]
var statues := [] # [place, turn, size]
var boat := {} # speed, seat, what E says
var board := Vector3.INF # where you end up if you climb on from the water
var oars := [] # [where it pivots, side, model]
var house := false
var fires := [] # [place, size]
var pools := [] # lava with a rim round it: [place, half width]
var guards := [] # [place, how many, half size of the room]
var land := 0 # the biome it stands in
var ways := [] # doors of a town, seen from its well
var spins := [] # what the wind turns: [hub, speed, model]
var plan := {} # how generated rooms were dealt

func soft(f: Callable) -> void: # draw without making it solid
	var was := g.hard
	g.hard = false; f.call(); g.hard = was
func box(m: String, at: Vector3, size: Vector3, turn := Vector3.ZERO, col := Color.WHITE, per := 2.0) -> void: g.box(m, at, size, turn, col, per)
func wall(m: String, a: Vector3, b: Vector3, h: float, t := 0.24, holes := [], col := Color.WHITE, per := 2.0) -> void: # holes: [from, to, bottom, top] along the wall
	var d := b - a
	var long := Vector2(d.x, d.z).length()
	var yaw := atan2(-d.z, d.x)
	var u := d / long
	var put := func(x0: float, x1: float, y0: float, y1: float) -> void:
		if x1 - x0 > 0.01 and y1 - y0 > 0.01: g.box(m, a + u * (x0 + x1) * 0.5 + Vector3(0, (y0 + y1) * 0.5, 0), Vector3(x1 - x0, y1 - y0, t), Vector3(0, yaw, 0), col, per)
	var x := 0.0
	for o in holes:
		put.call(x, o[0], 0.0, h); put.call(o[0], o[1], 0.0, o[2]); put.call(o[0], o[1], o[3], h); x = o[1]
	put.call(x, long, 0.0, h)
func pane(a: Vector3, b: Vector3, o: Array, m := "panes", col := Color.WHITE) -> void: # fills a hole
	var u := (b - a).normalized()
	var w: float = o[1] - o[0]
	var h: float = o[3] - o[2]
	var p: Vector3 = a + u * o[0] + Vector3(0, o[2], 0)
	g.quad(m, p, p + u * w, p + u * w + Vector3(0, h, 0), p + Vector3(0, h, 0), p + u.cross(Vector3.UP), Vector2(maxf(roundf(w / 1.2), 1), maxf(roundf(h / 1.2), 1)), col)
func boards(a: Vector3, b: Vector3, o: Array, n := 3) -> void: # nailed over a hole
	var u := (b - a).normalized()
	var out := Vector3.UP.cross(u)
	for i in n:
		var y := lerpf(o[2], o[3], (i + 0.5) / n)
		g.box("oldplanks", a + u * (o[0] + o[1]) * 0.5 + Vector3(0, y, 0) - out * 0.12, Vector3(o[1] - o[0] + 0.4, 0.2, 0.05), Vector3(0, atan2(-u.z, u.x), r.randf_range(-0.12, 0.12)), Color.WHITE * r.randf_range(0.75, 1.0), 2)
func gate(a: Vector3, b: Vector3, o: Array, m := "oldplanks") -> void: # a door in a hole
	var u := (b - a).normalized()
	gates.append([a + u * o[0] + Vector3(0, o[2], 0), atan2(-u.z, u.x), o[1] - o[0], o[3] - o[2], m])
func pad(m: String, x: float, z: float, wide: float, deep: float, down := 3.0, col := Color.WHITE) -> void: # floor and foundation in one
	box(m, Vector3(x, -down * 0.5, z), Vector3(wide, down, deep), Vector3.ZERO, col)
func mound(m: String, x: float, z: float, wide: float, deep: float, down := 3.0, col := Color.WHITE) -> void: # the same, but round, spreading out towards the ground
	var n := 18
	for ring in [[1.0, 0.0, 1.12, -0.7], [1.12, -0.7, 1.35, -down]]:
		for i in n:
			var a := TAU * i / n
			var b := TAU * (i + 1) / n
			var p := func(t: float, k: float, y: float) -> Vector3: return Vector3(x + cos(t) * wide * 0.5 * k, y, z + sin(t) * deep * 0.5 * k)
			g.quad(m, p.call(a, ring[2], ring[3]), p.call(b, ring[2], ring[3]), p.call(b, ring[0], ring[1]), p.call(a, ring[0], ring[1]), Vector3(x, ring[1] - 2.0, z), Vector2(0.7, absf(ring[3] - ring[1]) / 2.0), col)
			if ring[1] == 0.0: g.tri(m, Vector3(x, 0, z), p.call(a, 1.0, 0.0), p.call(b, 1.0, 0.0), Vector2.ZERO, Vector2(cos(a), sin(a)) * wide / 4, Vector2(cos(b), sin(b)) * wide / 4, Vector3(x, -5, z), col)
func disc(m: String, x: float, y: float, z: float, wide: float, deep: float, col := Color.WHITE) -> void: soft(func() -> void:
	for i in 18:
		var a := Vector2.from_angle(TAU * i / 18.0) * Vector2(wide, deep) / 2
		var b := Vector2.from_angle(TAU * (i + 1) / 18.0) * Vector2(wide, deep) / 2
		g.tri(m, Vector3(x, y, z), Vector3(x + a.x, y, z + a.y), Vector3(x + b.x, y, z + b.y), Vector2.ZERO, a / 2, b / 2, Vector3(x, y - 5, z), col))
func floor_(m: String, x: float, y: float, z: float, wide: float, deep: float, col := Color.WHITE) -> void: soft(func() -> void: g.quad(m, Vector3(x - wide / 2, y, z - deep / 2), Vector3(x + wide / 2, y, z - deep / 2), Vector3(x + wide / 2, y, z + deep / 2), Vector3(x - wide / 2, y, z + deep / 2), Vector3(x, y - 5, z), Vector2(wide, deep) / 2.0, col))
func steps(x: float, z: float, wide: float, m: String, col := Color.WHITE) -> void: # down from the door to wherever the land is
	var i := 0
	while i < 60 and -i * 0.2 > ground.call(x, z + i * 0.34 + 0.1) + 0.04:
		i += 1
		var k := i
		soft(func() -> void: box(m, Vector3(x, -k * 0.2 - 0.9, z + (k - 0.5) * 0.34), Vector3(wide, 1.8, 0.34), Vector3.ZERO, col))
	i += 2 # even one small ledge would stop you, so there is always a ramp. the ramp you really walk on runs a little into the ground
	var a := [Vector3(x - wide / 2, 0, z - 0.02), Vector3(x + wide / 2, 0, z - 0.02), Vector3(x + wide / 2, -i * 0.2, z + i * 0.34), Vector3(x - wide / 2, -i * 0.2, z + i * 0.34)]
	for k in [0, 1, 2, 0, 2, 3]: g.skin.append(a[k])
func gable(m: String, x0: float, x1: float, z0: float, z1: float, y: float, rise: float, over := 0.4, ends := "oldplanks", col := Color.WHITE, gap := 0.0) -> void: # ridge runs along z
	var half := (x1 - x0) * 0.5
	var mx := (x0 + x1) * 0.5
	var ang := atan2(rise, half)
	var long := (half + over) / cos(ang)
	var n := maxi(int((z1 - z0 + over * 2) / 0.8), 1)
	var deep := (z1 - z0 + over * 2) / n
	for s in [-1.0, 1.0]:
		for i in n:
			if i > 0 and i < n - 1 and r.randf() < gap: continue
			g.box(m, Vector3(mx + s * (half + over) * 0.5, y + rise - tan(ang) * (half + over) * 0.5 + r.randf_range(-0.02, 0.02), z0 - over + (i + 0.5) * deep), Vector3(long, 0.1, deep), Vector3(0, 0, -s * ang), col * r.randf_range(0.85, 1.0), 2)
	for z in [z0, z1]:
		if ends != "": g.tri(ends, Vector3(x0, y, z), Vector3(x1, y, z), Vector3(mx, y + rise, z), Vector2(0, rise / 2), Vector2(half, rise / 2), Vector2(half / 2, 0), Vector3(mx, y, (z0 + z1) / 2), col)
func shell(m: String, rows: Array, sides: int, door: float, col := Color.WHITE, squash := Vector3.ONE, reps := Vector2(8, 4)) -> void: # a round wall. rows: [radius, height]. The side facing +z stays open below door
	var pt := func(i: int, k: int) -> Vector3:
		var a := TAU * (k - 0.5) / sides
		return Vector3(sin(a) * rows[i][0], rows[i][1], cos(a) * rows[i][0]) * squash
	for i in rows.size() - 1:
		for k in sides:
			if k == 0 and rows[i + 1][1] <= door + 0.01: continue
			var u := Vector2(float(k) / sides * reps.x, float(i) / (rows.size() - 1) * reps.y)
			var e := Vector2(reps.x / sides, reps.y / (rows.size() - 1))
			var mid := Vector3(0, (rows[i][1] + rows[i + 1][1]) * 0.5 * squash.y, 0)
			g.tri(m, pt.call(i, k), pt.call(i, k + 1), pt.call(i + 1, k + 1), u, u + Vector2(e.x, 0), u + e, mid, col)
			g.tri(m, pt.call(i, k), pt.call(i + 1, k + 1), pt.call(i + 1, k), u, u + e, u + Vector2(0, e.y), mid, col)
func ivy(a: Vector3, b: Vector3, h: float, much: float, out: float, m := "leaf_oak", col := Color(0.7, 0.95, 0.6)) -> void: # leaves that took the wall over
	var u := (b - a).normalized()
	var o := Vector3.UP.cross(u) * -signf(out)
	var long := a.distance_to(b)
	soft(func() -> void:
		for i in int(long * h * much):
			var x := r.randf_range(0, long)
			var s := r.randf_range(0.6, 1.5)
			var y := h * pow(r.randf(), 1.6)
			var p := a + u * x + Vector3(0, y, 0) + o * (absf(out) + r.randf_range(0.02, 0.16))
			var w := u * s
			g.quad(m, p - w * 0.5 + Vector3(0, -s * 0.5, 0), p + w * 0.5 + Vector3(0, -s * 0.5, 0) + o * 0.1, p + w * 0.5 + Vector3(0, s * 0.5, 0), p - w * 0.5 + Vector3(0, s * 0.5, 0) + o * 0.1, p - o, Vector2.ONE, col * r.randf_range(0.7, 1.1)))
func drape(p: Vector3, wide: float, long: float, yaw: float, col := Color.WHITE) -> void: # hanging moss
	var s := Vector3(cos(yaw), 0, -sin(yaw)) * wide * 0.5
	soft(func() -> void: g.quad("moss*sway" if p.y < 3.0 else "moss", p - s - Vector3(0, long, 0), p + s - Vector3(0, long, 0), p + s, p - s, p + Vector3(0, 0, 9), Vector2.ONE, col))
func fern(p: Vector3, size: float, col := Color.WHITE) -> void: soft(func() -> void:
	for i in 6: Flora.frond(g, "frond", p, TAU * i / 6.0 + r.randf_range(-0.3, 0.3), size, size * 0.55, size * 0.6, size * 0.2, col * r.randf_range(0.8, 1.05)))
func sapling(p: Vector3, tall: float, leaf := "leaf_oak", col := Color(0.8, 1, 0.7)) -> void:
	g.tube("bark", [p - Vector3(0, 0.3, 0), p + Vector3(0.1, tall * 0.5, 0.05), p + Vector3(-0.1, tall, 0)], [0.2, 0.14, 0.07], 5, 2)
	soft(func() -> void:
		for i in 3: g.ball(leaf, p + Vector3(cos(i * 2.1) * 0.8, tall + 0.3 * i, sin(i * 2.1) * 0.8), Vector3(1.3, 0.9, 1.3), 4, 6, 0.17, i, 3.0, col * (0.85 + 0.08 * i)))
func rubble(p: Vector3, spread: float, n: int, m: String, big := 0.5) -> void:
	for i in n:
		var v := Vector2.from_angle(r.randf() * TAU) * spread * sqrt(r.randf())
		var s := big * r.randf_range(0.4, 1.0)
		box(m, p + Vector3(v.x, s * 0.2, v.y), Vector3(s, s * 0.6, s * 0.7), Vector3(r.randf_range(-0.4, 0.4), r.randf() * TAU, r.randf_range(-0.4, 0.4)), Color.WHITE * r.randf_range(0.75, 1.0))
func block(p: Vector3, s: Vector3, turn := 0.0) -> void: # solid, but not drawn
	var b := Geo.new()
	b.hard = true; b.box("x", p + Vector3(0, s.y / 2, 0), s, Vector3(0, turn, 0)); g.skin.append_array(b.skin)
func set_down(kind: String, p: Vector3, turn := 0.0) -> void:
	furn.append([kind, p, turn])
	var s: Vector3 = Build.SOLID.get(kind, Vector3.ZERO)
	if s != Vector3.ZERO: block(p, s, turn)

# ---------- what you find ----------
const FINE := ["feather", "shell", "antler", "crystal", "bell", "oldkey", "skull", "ribbon", "ring", "thorn", "eyeball", "star"]
const COMMON := [["wood", 4, 12], ["stone", 3, 9], ["rope", 1, 3], ["clay", 2, 6], ["torch", 1, 4], ["bone", 1, 3], ["fiber", 2, 6], ["brick", 3, 8]]
func trunk(p: Vector3, turn: float, special := [], rich := 1) -> void:
	var box_ := {}
	for i in 2 + r.randi() % 2 + rich:
		var q: Array = COMMON[r.randi() % COMMON.size()]
		box_[q[0]] = box_.get(q[0], 0) + r.randi_range(q[1], q[2])
	for q in special:
		var n := r.randi_range(q[1], q[2])
		if n > 0: box_[q[0]] = box_.get(q[0], 0) + n
	for i in rich:
		if r.randf() < 0.75: var f: String = FINE[r.randi() % FINE.size()]; box_[f] = box_.get(f, 0) + 1
	trunks.append([p, turn, box_])
func bit(k: String, p: Vector3) -> void: bits.append([k, p])
