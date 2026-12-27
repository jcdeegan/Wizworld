class_name Geo
# Builds low-poly models in code. Faces are flat and point away from a middle, so winding never matters.
var parts := {}
var hard := false # while true, everything drawn is also something you bump into
var skin := PackedVector3Array()
var neat := false # balls cut into even triangles. Older models keep the cut they were approved with

func st(m: String) -> SurfaceTool:
	if not parts.has(m):
		parts[m] = SurfaceTool.new()
		parts[m].begin(Mesh.PRIMITIVE_TRIANGLES)
	return parts[m]

func tri(m: String, a: Vector3, b: Vector3, c: Vector3, ua: Vector2, ub: Vector2, uc: Vector2, mid: Vector3, col := Color.WHITE) -> void:
	if hard: skin.append(a); skin.append(b); skin.append(c)
	var n := (b - a).cross(c - a)
	if n.length_squared() < 1e-12: return
	n = n.normalized()
	if n.dot((a + b + c) / 3.0 - mid) < 0.0: n = -n
	var s := st(m)
	for p in [[a, ua], [b, ub], [c, uc]]:
		s.set_normal(n); s.set_color(col); s.set_uv(p[1]); s.add_vertex(p[0])

func quad(m: String, a: Vector3, b: Vector3, c: Vector3, d: Vector3, mid: Vector3, uv := Vector2.ONE, col := Color.WHITE) -> void:
	tri(m, a, b, c, Vector2(0, uv.y), uv, Vector2(uv.x, 0), mid, col)
	tri(m, a, c, d, Vector2(0, uv.y), Vector2(uv.x, 0), Vector2.ZERO, mid, col)

func box(m: String, at: Vector3, size: Vector3, turn := Vector3.ZERO, col := Color.WHITE, per := 1.0) -> void:
	var b := Basis.from_euler(turn)
	var v := []
	for i in 8: v.append(at + b * (Vector3((i & 1) - 0.5, ((i >> 1) & 1) - 0.5, ((i >> 2) & 1) - 0.5) * size))
	for f in [[0, 1, 3, 2, 0, 1], [4, 5, 7, 6, 0, 1], [0, 4, 6, 2, 2, 1], [1, 5, 7, 3, 2, 1], [0, 1, 5, 4, 0, 2], [2, 3, 7, 6, 0, 2]]:
		quad(m, v[f[0]], v[f[1]], v[f[2]], v[f[3]], at, Vector2(size[f[4]], size[f[5]]) / per, col)

func tube(m: String, pts: Array, radii: Array, sides := 5, vrep := 1.0, col := Color.WHITE) -> void:
	var rings := []
	for i in pts.size():
		var d: Vector3 = (pts[mini(i + 1, pts.size() - 1)] - pts[maxi(i - 1, 0)]).normalized()
		var s := d.cross(Vector3.FORWARD if absf(d.z) < 0.9 else Vector3.UP).normalized()
		var t := d.cross(s)
		var r := []
		for k in sides + 1:
			var an := TAU * k / sides
			r.append(pts[i] + (s * cos(an) + t * sin(an)) * radii[i])
		rings.append(r)
	for i in pts.size() - 1:
		var mid: Vector3 = (pts[i] + pts[i + 1]) * 0.5
		for k in sides:
			var u0 := float(k) / sides * 2.0
			var u1 := float(k + 1) / sides * 2.0
			var v0 := float(i) / (pts.size() - 1) * vrep
			var v1 := float(i + 1) / (pts.size() - 1) * vrep
			tri(m, rings[i][k], rings[i][k + 1], rings[i + 1][k + 1], Vector2(u0, v0), Vector2(u1, v0), Vector2(u1, v1), mid, col)
			tri(m, rings[i][k], rings[i + 1][k + 1], rings[i + 1][k], Vector2(u0, v0), Vector2(u1, v1), Vector2(u0, v1), mid, col)

func cap(m: String, ring_mid: Vector3, r: float, sides: int, below: Vector3, col := Color.WHITE) -> void:
	for k in sides:
		var a := TAU * k / sides
		var b := TAU * (k + 1) / sides
		var va := Vector3(cos(a), 0, sin(a))
		var vb := Vector3(cos(b), 0, sin(b))
		tri(m, ring_mid, ring_mid + va * r, ring_mid + vb * r, Vector2(0.5, 0.5), Vector2(va.x, va.z) * 0.5 + Vector2(0.5, 0.5), Vector2(vb.x, vb.z) * 0.5 + Vector2(0.5, 0.5), below, col)

func ball(m: String, at: Vector3, r: Vector3, rings := 4, sides := 6, rough := 0.0, sd := 1, uvs := 2.0, col := Color.WHITE) -> void:
	var rn := RandomNumberGenerator.new()
	rn.seed = sd
	var g := []
	for i in rings + 1:
		var row := []
		var ph := PI * i / rings
		for k in sides:
			var th := TAU * (k + 0.5 * (i % 2)) / sides
			row.append(at + Vector3(sin(ph) * cos(th), cos(ph), sin(ph) * sin(th)) * r * (1.0 + rn.randf_range(-rough, rough)))
		row.append(row[0])
		if i == 0 or i == rings:
			for k in row.size(): row[k] = row[0]
		g.append(row)
	for i in rings:
		for k in sides:
			var u := Vector2(k, i) / Vector2(sides, rings) * uvs
			var e := Vector2(uvs / sides, uvs / rings)
			if neat and i % 2 == 0:
				tri(m, g[i][k], g[i][k + 1], g[i + 1][k], u, u + Vector2(e.x, 0), u + Vector2(0, e.y), at, col)
				tri(m, g[i][k + 1], g[i + 1][k + 1], g[i + 1][k], u + Vector2(e.x, 0), u + e, u + Vector2(0, e.y), at, col)
				continue
			tri(m, g[i][k], g[i][k + 1], g[i + 1][k + 1], u, u + Vector2(e.x, 0), u + e, at, col)
			tri(m, g[i][k], g[i + 1][k + 1], g[i + 1][k], u, u + e, u + Vector2(0, e.y), at, col)

func cards(m: String, w: float, h: float, n := 2) -> void:
	for i in n:
		var d := Vector3(cos(PI * i / n), 0, sin(PI * i / n)) * w * 0.5
		var q := [-d, d, d + Vector3(0, h, 0), -d + Vector3(0, h, 0)]
		var s := st(m)
		for k in [0, 1, 2, 0, 2, 3]:
			s.set_normal(Vector3.UP); s.set_color(Color.WHITE)
			s.set_uv([Vector2(0, 1), Vector2(1, 1), Vector2(1, 0), Vector2(0, 0)][k]); s.add_vertex(q[k])

func mesh(opts := {}) -> ArrayMesh:
	var am := ArrayMesh.new()
	for m in parts:
		parts[m].commit(am)
		am.surface_set_material(am.get_surface_count() - 1, Kit.mat(m, opts))
	return am

func arrays() -> Dictionary: # for models made on another thread: finish them with Geo.finish on the main one
	var out := {}
	for m in parts: out[m] = parts[m].commit_to_arrays()
	return out
# Surfaces that lie on, or nearly on, each other flicker. This finds them, and decides which one is on top (UV2.x: how many lie under it).
static func sort_flat(a: Dictionary, near := 0.035) -> int:
	var tris := [] # [surface, first corner, normal, distance, area]
	var cells := {}
	for m in a:
		if m.ends_with("sway"): continue
		var v: PackedVector3Array = a[m][Mesh.ARRAY_VERTEX]
		for i in range(0, v.size(), 3):
			var n := (v[i + 1] - v[i]).cross(v[i + 2] - v[i]); var l := n.length()
			if l < 0.004: continue # a sliver
			n /= l
			var s := n # one name for both ways of facing
			if s.y < -0.01 or absf(s.y) <= 0.01 and (s.x < -0.01 or absf(s.x) <= 0.01 and s.z < 0): s = -s
			var d := s.dot(v[i])
			var key := Vector4i(roundi(s.x * 60), roundi(s.y * 60), roundi(s.z * 60), floori(d / near))
			tris.append([m, i, s, d, l * 0.5, (a[m][Mesh.ARRAY_NORMAL] as PackedVector3Array)[i].dot(s) > 0])
			if not cells.has(key): cells[key] = []
			cells[key].append(tris.size() - 1)
	var over := [] # [under, on top]
	for key in cells:
		var mine: Array = cells[key]
		var also: Array = cells.get(key + Vector4i(0, 0, 0, 1), [])
		if mine.size() + also.size() < 2: continue
		var s: Vector3 = tris[mine[0]][2]
		var x := s.cross(Vector3.UP if absf(s.y) < 0.9 else Vector3.RIGHT).normalized(); var y := s.cross(x)
		var flat := []
		for id in mine + also:
			var v: PackedVector3Array = a[tris[id][0]][Mesh.ARRAY_VERTEX]; var i: int = tris[id][1]
			var p := PackedVector2Array()
			for k in 3: p.append(Vector2(v[i + k].dot(x), v[i + k].dot(y)))
			var r := Rect2(p[0], Vector2.ZERO).expand(p[1]).expand(p[2]); flat.append([r.position.x, r, p, id])
		flat.sort_custom(func(q, w): return q[0] < w[0])
		for i in flat.size():
			var end: float = flat[i][1].end.x - 0.02
			for j in range(i + 1, flat.size()):
				if flat[j][0] > end: break
				var c: Rect2 = flat[i][1].intersection(flat[j][1])
				if c.size.y < 0.02 or c.size.x < 0.02: continue
				var p: Array = tris[flat[i][3]]; var q: Array = tris[flat[j][3]]
				if key.w != floori(p[3] / near) and key.w != floori(q[3] / near) or absf(p[3] - q[3]) > near: continue
				if (p[2] as Vector3).dot(q[2]) < 0.9995: continue
				var area := 0.0
				for z in Geometry2D.intersect_polygons(flat[i][2], flat[j][2]):
					for k in z.size(): area += z[k].cross(z[(k + 1) % z.size()]) * 0.5
				if absf(area) < 0.004: continue
				var top: bool = q[4] < p[4] if absf(q[4] - p[4]) > 0.001 else flat[j][3] > flat[i][3] # the smaller one, when they are level
				if p[5] == q[5] and absf(p[3] - q[3]) > 0.0015: top = (q[3] > p[3]) == p[5] # else the outer one
				over.append([flat[i][3], flat[j][3]] if top else [flat[j][3], flat[i][3]])
	var layer := {}
	for go in 4:
		var moved := false
		for o in over:
			var n: int = mini(layer.get(o[0], 0) + 1, 5)
			if n > layer.get(o[1], 0): layer[o[1]] = n; moved = true
		if not moved: break
	var out := {}
	for m in a: var l := PackedVector2Array(); l.resize(a[m][Mesh.ARRAY_VERTEX].size()); l.fill(Vector2(0, 0.0 if m.ends_with("sway") else 1.0)); out[m] = l
	for id in layer:
		for k in 3: out[tris[id][0]][tris[id][1] + k] = Vector2(layer[id], 1)
	for m in a: a[m][Mesh.ARRAY_TEX_UV2] = out[m]
	return over.size()
static func finish(a: Dictionary, opts := {}) -> ArrayMesh:
	var am := ArrayMesh.new()
	for m in a:
		am.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, a[m]); am.surface_set_material(am.get_surface_count() - 1, Kit.mat(m, opts))
	return am
