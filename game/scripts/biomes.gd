class_name Biomes
# Where each biome is and what its land is like. The numbers never change once a world exists, or saved worlds would shift.
enum { HOME, BEACH, MARSH, JUNGLE, FIELDS, REDWOOD, FUNGI, BEAN, SNOWPINE, ICELAKE, LAKE, OVERGROWN, POND, OCEAN, TROPIC, DESERT, HELL }
const NAMES := ["Where You Fell", "Tropical Beach", "Marsh", "Jungle", "Grassy Fields", "Redwood Forest", "Fungi Haven", "Beanland", "Snowy Pine Woods", "Icy Lake", "Lake", "Overgrown Forest", "Pond", "Ocean", "Tropical Ocean", "Desert", "Hell"]
#              home  beach marsh jungl field redwd fungi bean  snowp icelk lake  overg pond  ocean tropic
const BASE := [5.5, 1.9, 0.35, 8.0, 5.0, 9.0, 5.5, 5.5, 13.0, -7.0, -8.0, 6.5, 3.4, -17.0, -8.0, 6.5, 10.0]
const BROAD := [9.0, 1.2, 0.7, 12.0, 4.0, 9.0, 7.0, 3.0, 17.0, 2.0, 2.5, 7.0, 2.0, 5.0, 4.0, 5.0, 13.0]
const FINE := [1.3, 0.5, 1.7, 1.6, 0.5, 1.0, 1.6, 0.6, 1.4, 0.8, 0.8, 1.3, 0.4, 1.0, 2.6, 0.35, 1.6]
const TONE := [Color(1, 1, 1), Color(1.25, 1.15, 0.8), Color(0.72, 0.78, 0.62), Color(0.6, 0.92, 0.52), Color(1.02, 0.94, 0.72), Color(1.25, 0.72, 0.6), Color(0.95, 0.72, 1.55), Color(1.45, 0.92, 0.62), Color(0.8, 0.95, 1.1), Color(0.8, 0.95, 1.1), Color(0.95, 1.1, 0.85), Color(0.66, 0.95, 0.6), Color(0.84, 0.94, 0.74), Color(1, 1, 1), Color(1, 1, 1), Color(1.5, 1.15, 0.75), Color(1.5, 0.5, 0.42)]
const MUD := [0.0, 0.0, 0.40, 0.13, 0.0, 0.3, 0.12, 0.34, 0.0, 0.0, 0.0, 0.10, 0.02, 0.0, 0.0, 0.0, 0.0]
# air colour, how far you can see, water colour, how clear the water is
const AIR := [Color(1, 1, 1), Color(1.12, 1.08, 1.0), Color(0.86, 0.92, 0.78), Color(0.8, 1.0, 0.78), Color(1.06, 1.06, 1.0), Color(1.0, 0.9, 0.8), Color(0.98, 0.8, 1.15), Color(1.12, 0.96, 0.8), Color(1.14, 1.2, 1.3), Color(1.1, 1.2, 1.34), Color(1.0, 1.05, 1.08), Color(0.8, 0.96, 0.78), Color(1, 1.02, 0.98), Color(0.94, 1.02, 1.12), Color(1.0, 1.12, 1.16), Color(1.24, 1.06, 0.84), Color(1.25, 0.62, 0.45)]
const SIGHT := [1.0, 1.12, 0.72, 0.8, 1.12, 0.95, 0.9, 1.05, 0.9, 1.1, 1.1, 0.78, 1.0, 1.12, 1.12, 1.12, 1.05] # never past 1.13: land is only made 120 m ahead
const WATER := [Color(1, 1, 1), Color(0.95, 1.6, 1.45), Color(0.75, 0.72, 0.45), Color(0.7, 1.0, 0.7), Color(1, 1.05, 1.05), Color(0.8, 0.95, 0.9), Color(1.15, 0.8, 1.4), Color(1.2, 0.85, 0.6), Color(0.85, 1.05, 1.2), Color(0.85, 1.1, 1.3), Color(0.95, 1.1, 1.15), Color(0.7, 1.0, 0.7), Color(0.85, 1.05, 0.8), Color(0.7, 0.85, 1.05), Color(0.8, 1.7, 1.6), Color(0.9, 1.3, 1.15), Color(1.6, 0.5, 0.3)]
const CLEAR := [0.8, 0.5, 0.88, 0.8, 0.75, 0.8, 0.75, 0.8, 0.8, 0.8, 0.72, 0.85, 0.72, 0.84, 0.45, 0.6, 0.9]
const COLD := [SNOWPINE, SNOWPINE, SNOWPINE, ICELAKE, ICELAKE]
const MILD := [FIELDS, FIELDS, REDWOOD, REDWOOD, OVERGROWN, OVERGROWN, FUNGI, MARSH, LAKE, POND]
const HOT := [JUNGLE, JUNGLE, JUNGLE, BEAN, BEAN, MARSH, FUNGI, POND]
const PUSH := [0, -8, 0, 8, 12, 14, 0, 0, 8, 0, 0, 10, -16, 10, 6, 8, 30] # some kinds run larger
const SIDES := [Vector2i(1, 0), Vector2i(-1, 0), Vector2i(0, 1), Vector2i(0, -1)]
const CELL := 240.0
const BLEND := 58.0
var sd := 0
var dry := 0.0 # deserts begin past this distance. Worlds from before there were any keep the land you already know. Below 0: none
var open := true # false: the first worlds, an island with sea all round. New lands start across the water
var broad := FastNoiseLite.new()
var fine := FastNoiseLite.new()
var warp := FastNoiseLite.new()
var heat := FastNoiseLite.new()
var tide := FastNoiseLite.new()
var pools := FastNoiseLite.new()
var bends := FastNoiseLite.new()
var cells := {}
# Hell: one to a world, five patches in a cross, far from anything you had seen. The Demon Castle stands in the middle of it.
const NOWHERE := Vector2i(-99999, -99999)
const LAVA := 7.0 # anything lower than this in Hell is under it
const FLOOR := 11.0 # what the castle stands on
var hell := NOWHERE # its middle patch
var first_town := NOWHERE # the nearest one (oldtown.gd)
var hell_from := 1000.0 # no nearer than this
var used := [] # places somebody knows, in an older world: Hell keeps well away from them
var pit := Vector2.INF # the very middle
var pit_yaw := 0.0 # the castle looks towards where you fell
func find_hell() -> void:
	for warm in [1, 0]: # somewhere hot if there is any, otherwise somewhere mild
		for i in 420:
			var c := Vector2i((Vector2.from_angle((hash([sd, 60]) % 628) / 100.0 + i * 2.39996) * (hell_from + 40.0 + i * (4.0 if warm else 9.0)) / CELL).floor())
			if climate(c) < warm or climate(c) > 1 or middle(c).length() < hell_from or used.any(func(p): return p.distance_to(middle(c)) < 750.0): continue
			if SIDES.any(func(o): return climate(c + o) > 1): continue
			hell = c; break
		if hell != NOWHERE: break
	if hell == NOWHERE: hell = Vector2i(ceili((hell_from if used.is_empty() else used.map(func(p): return p.length()).max() + 800.0) / CELL) + 1, 0)
	place_hell()
func place_hell() -> void:
	pit = middle(hell); pit_yaw = PI / 2 - (-pit).angle(); cells.clear(); first_town = NOWHERE
func hellish(c: Vector2i) -> bool: return hell != NOWHERE and absi(c.x - hell.x) + absi(c.y - hell.y) <= 1
func road(p: Vector2) -> bool: # nothing grows on it
	if hell == NOWHERE or p.distance_squared_to(pit) > 130000.0: return false
	var v := (p - pit).rotated(pit_yaw); return absf(v.x) < 8.0 and v.y > 0.0 and v.y < 340.0 or absf(v.x) < 44.0 and absf(v.y) < 60.0
func pit_height(p: Vector2, h: float) -> float: # what the castle needs of the land round it: level ground, a moat, one road in
	var v := (p - pit).rotated(pit_yaw)
	var out := Vector2(maxf(absf(v.x) - 36.0, 0.0), maxf(absf(v.y) - 53.0, 0.0)).length()
	if out < 70.0: h = lerpf(minf(h, 12.0), h, smoothstep(34.0, 70.0, out))
	if out < 36.0: h = LAVA - 1.0 if out > 15.0 else FLOOR
	if v.y > 60.0 and v.y < 350.0: # wide enough to be marched along
		h = lerpf(maxf(lerpf(FLOOR, maxf(h, 8.6), smoothstep(110.0, 260.0, v.y)), LAVA + 1.2), h, smoothstep(5.5, 9.0, absf(v.x)) if v.y < 320.0 else 1.0)
	return maxf(h, LAVA)

func setup(s: int, wide: bool) -> void:
	sd = s; open = wide
	for q in [[broad, 0, 0.011, 3], [fine, 5, 0.05, 2], [warp, 31, 0.012, 2], [heat, 47, 0.00062, 1], [tide, 59, 0.0012, 1], [pools, 71, 0.022, 1], [bends, 83, 0.0045, 1]]:
		q[0].seed = s + q[1]; q[0].frequency = q[2]; q[0].fractal_octaves = q[3]
	if hell == NOWHERE: find_hell()
	else: place_hell()

func middle(c: Vector2i) -> Vector2:
	var r := hash([sd, c, 1])
	return (Vector2(c) + Vector2(0.5, 0.5) + Vector2((r % 1000) / 1000.0 - 0.5, ((r / 1000) % 1000) / 1000.0 - 0.5) * 0.42) * CELL
func climate(c: Vector2i) -> int: # -1 cold, 0 mild, 1 hot, 2 cold sea, 3 warm sea
	var p := middle(c)
	var t := heat.get_noise_2dv(p) + ((hash([sd, c, 2]) % 100) / 100.0 - 0.5) * 0.06
	if tide.get_noise_2dv(p) > 0.42: return 3 if t > 0.0 else 2
	return -1 if t < -0.28 else (1 if t > 0.16 else 0)
func draw(c: Vector2i, w: int) -> int:
	if w > 1: return TROPIC if w == 3 else OCEAN
	var l: Array = [COLD, MILD, HOT][w + 1]
	return l[hash([sd, c, 3]) % l.size()]
func rough_kind(c: Vector2i) -> int: # before beaches are laid. Every other cell avoids whatever its four neighbours are, so nothing goes on for ages
	var w := climate(c)
	var k := draw(c, w)
	if w > 1 or posmod(c.x + c.y, 2) == 0: return k
	var taken := {}
	for o in SIDES: taken[draw(c + o, climate(c + o))] = true
	if not taken.has(k): return k
	var l: Array = [COLD, MILD, HOT][w + 1]
	for i in l.size():
		var q: int = l[(hash([sd, c, 5]) + i) % l.size()]
		if not taken.has(q): return q
	return k
func cell(c: Vector2i) -> Array: # [middle, biome, how far it pushes its borders out, long way round, stretch, squeeze]
	if not cells.has(c):
		var k := rough_kind(c)
		if k != TROPIC and k != OCEAN and hash([sd, c, 4]) % 100 < 70: # most warm coasts are beaches
			for o in SIDES:
				if climate(c + o) == 3: k = BEACH; break
		if k != BEACH and dry >= 0.0 and posmod(c.x + c.y, 2) == 0 and climate(c) == 1 and hash([sd, c, 12]) % 100 < 62 and middle(c).length() > dry + 420.0 * float(dry > 0.0): k = DESERT # chosen last, so nothing else moves
		if hellish(c): k = HELL
		cells[c] = [middle(c), k, clampf(((hash([sd, c, 6]) % 1000) / 1000.0 - 0.5) * 60.0 + PUSH[k], -34.0, 34.0)]
		var r := hash([sd, c, 8])
		var long: float = [1.0, 1.0, 1.15, 1.35, 1.55][r % 5] # round, or drawn out one way
		cells[c].append_array([Vector2.from_angle((r / 7 % 314) / 100.0), 1.0 / long, pow(long, 0.75)])
	return cells[c]
func around(x: float, z: float) -> Array: # every cell that could matter within a tile of here
	var c := Vector2i(floori(x / CELL), floori(z / CELL))
	var out := []
	for i in range(-2, 3):
		for j in range(-2, 3):
			var q := cell(c + Vector2i(i, j))
			if q[0].distance_to(Vector2(x, z)) < CELL * 2.0: out.append(q)
	return out

# the first island, exactly as it always was
func isle(p: Vector2, sea: bool) -> float:
	var a := broad.get_noise_2dv(p)
	var y := 5.5 + a * 9.0 + fine.get_noise_2dv(p) * 1.3
	y += 24.0 * exp(-p.distance_squared_to(Land.HILL) / 900.0)
	y = lerpf(y, -4.0, exp(-pow(p.distance_to(Land.LAKE) / 27.0, 4.0)))
	y = lerpf(y, 7.0, exp(-pow(p.distance_to(Land.RUIN) / 21.0, 4.0)))
	y = lerpf(y, 5.2, exp(-pow(p.length() / 13.0, 4.0)))
	var dip := p.length()
	if dip < 6.0: y -= (6.0 - dip) * 0.32 # where the spell dropped you
	if sea: y = lerpf(maxf(y, -6.0), -9.0, smoothstep(132.0, 172.0, p.length() + broad.get_noise_2dv(p * 2.0) * 16.0))
	return y

# [height, tone with snow in alpha, Color(sand, ice, mud, 0), biome]. Runs on other threads too: reads only
func sample(x: float, z: float, near: Array) -> Array:
	var p := Vector2(x, z)
	var far := 0.0 # 0 where you fell, 1 out in the world
	if open: far = smoothstep(128.0, 176.0, p.length() + broad.get_noise_2dv(p * 2.0) * 18.0)
	else: far = minf(smoothstep(184.0, 222.0, maxf(absf(x), absf(z))), smoothstep(196.0, 262.0, p.length() + broad.get_noise_2dv(p * 2.0) * 26.0))
	if far <= 0.0: return [isle(p, not open), Color(1, 1, 1, 0), Color(0, 0, 0, 0), HOME if open or p.length() < 172.0 else OCEAN]
	var q := p + Vector2(warp.get_noise_2d(x, z), warp.get_noise_2d(z + 900.0, x - 400.0)) * 46.0
	var rag := bends.get_noise_2d(x + 5000.0, z) # borders are ragged in some places, smooth in others
	q += Vector2(bends.get_noise_2d(x, z), bends.get_noise_2d(z - 700.0, x + 300.0)) * 75.0 + Vector2(fine.get_noise_2d(x * 0.8, z * 0.8), fine.get_noise_2d(z * 0.8, x * 0.8 + 99.0)) * maxf(rag, 0.0) * 26.0
	var best := 1e9
	var who := HOME
	var ds := []
	for n in near:
		var o: Vector2 = q - n[0]
		var d: float = Vector2(o.dot(n[3]) * n[4], o.cross(n[3]) * n[5]).length() - n[2]
		ds.append(d)
		if d < best: best = d; who = n[1]
	var a := broad.get_noise_2dv(p)
	var b := fine.get_noise_2dv(p)
	var y := 0.0
	var sum := 0.0
	var tone := Color(0, 0, 0, 0)
	var more := Color(0, 0, 0, 0) # sand, ice, mud, hell
	for i in near.size():
		var w: float = 1.0 - (ds[i] - best) / BLEND
		if w <= 0.0: continue
		w = w * w * (3.0 - 2.0 * w); sum += w
		var k: int = near[i][1]
		var h: float = BASE[k] + a * BROAD[k] + b * FINE[k]
		if k == POND: h = lerpf(h, -2.8, smoothstep(0.22, 0.42, pools.get_noise_2dv(p)))
		elif k == BEAN: h += absf(sin(x * 0.055 + a * 4.0) * cos(z * 0.06)) * 6.0
		elif k == DESERT: h += pow(1.0 - absf(sin(x * 0.034 + z * 0.012 + a * 3.0)), 1.6) * 7.5 # dunes, with a crest
		elif k == TROPIC: h += smoothstep(0.35, 0.6, pools.get_noise_2dv(p)) * 9.5 # small sandy islands
		elif k == ICELAKE: h += smoothstep(0.32, 0.58, pools.get_noise_2dv(p)) * 9.0 # small snowy islands in the ice
		elif k == HELL: h = pit_height(p, h + pow(maxf(1.0 - absf(pools.get_noise_2dv(p * 0.7)) * 7.0, 0.0), 2.0) * 5.0) # crags
		y += h * w
		var t: Color = TONE[k] * w
		t.a = w if k == SNOWPINE or k == ICELAKE else 0.0
		tone += t
		more += Color(w if k == BEACH or k == TROPIC or k == DESERT else 0.0, w if k == ICELAKE else 0.0, MUD[k] * w, w if k == HELL else 0.0)
	y /= sum; tone = tone / sum; more = more / sum
	if far < 1.0:
		y = lerpf(isle(p, not open), y, far); tone = Color(1, 1, 1, 0).lerp(tone, far); more = more * far
		if far < 0.5: who = HOME if open else OCEAN
	return [clampf(y, -22.0, 60.0), tone, more, who]
