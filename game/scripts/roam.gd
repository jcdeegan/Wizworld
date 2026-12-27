class_name Roam extends Node
# Makes new land ahead of you and puts away what is far behind. A little each frame, heights on other threads.
const R := 3 # tiles you can see, each way. 3 is at least 120 m, past the fog
var land: Land
var nature: Nature
var sites: Sites
var here := Vector2i(9999, 9999)
var jobs := {} # tile -> [task, box]
var todo: Array[Vector2i] = []
var worst := 0 # microseconds, for the tests

func far(c: Vector2i) -> int: return maxi(absi(c.x - here.x), absi(c.y - here.y))
func _exit_tree() -> void:
	for c in jobs: WorkerThreadPool.wait_for_task_completion(jobs[c][0])
	jobs.clear()
func arrive(p: Vector3) -> void: # after a jump: the ground under you now, the rest in the next second
	move(p)
	for c in ring(2): heights(c)
	for c in ring(1): land_tile(c); sites.ready_for(c, true); nature.sprout(c)
func ring(r: int) -> Array[Vector2i]:
	var out: Array[Vector2i] = []
	for j in range(-r, r + 1):
		for i in range(-r, r + 1): out.append(here + Vector2i(i, j))
	return out
func heights(c: Vector2i) -> void:
	if land.tiles.has(c): return
	if jobs.has(c): collect(c)
	else: land.keep(c, land.sheet(c, land.near_tile(c)))
func collect(c: Vector2i) -> void:
	WorkerThreadPool.wait_for_task_completion(jobs[c][0]); land.keep(c, jobs[c][1][0]); jobs.erase(c)
func land_tile(c: Vector2i) -> void:
	if not land.chunks.has(c): land.make(c)
func inner(c: Vector2i) -> bool: return c.x > 0 and c.y > 0 and c.x < 8 and c.y < 8 # never needs outside heights
func move(p: Vector3) -> void:
	var c := Land.tile_of(p.x, p.z)
	if c == here: return
	here = c
	for q in land.tiles.keys():
		if far(q) > R + 2: land.forget(q)
	for q in nature.grown.keys():
		if far(q) > R + 1: nature.wither(q)
	todo = ring(R).filter(func(q): return not land.chunks.has(q) or not nature.grown.has(q) or nature.growing.has(q) or not nature.tufts.has(q))
	todo.sort_custom(func(a, b): return Vector2(a - here).length_squared() < Vector2(b - here).length_squared())
func step(p: Vector3) -> void:
	move(p)
	land.water.position = Vector3(snappedf(p.x, 16.0), 0, snappedf(p.z, 16.0))
	var t0 := Time.get_ticks_usec()
	for c in jobs.keys():
		if WorkerThreadPool.is_task_completed(jobs[c][0]): collect(c)
	while not todo.is_empty() and Time.get_ticks_usec() - t0 < 2500: # one thing at a time
		var c := todo[0]
		if land.chunks.has(c):
			if not sites.ready_for(c): break # what stands here decides where plants may grow
			if nature.sprout(c, true): todo.pop_front()
			continue
		var wait := false
		for j in range(-1, 2):
			for i in range(-1, 2):
				var q := c + Vector2i(i, j)
				if land.tiles.has(q): continue
				wait = true
				if not jobs.has(q) and jobs.size() < 4:
					var box := [null]
					var near := land.near_tile(q)
					jobs[q] = [WorkerThreadPool.add_task(func() -> void: box[0] = land.sheet(q, near)), box]
		if wait: break
		land.make(c)
	nature.warm()
	worst = maxi(worst, Time.get_ticks_usec() - t0)
