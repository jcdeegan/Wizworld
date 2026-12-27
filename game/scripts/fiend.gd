class_name Fiend extends Demon
# Something of Ossify's that you can hit: one of his hands, his face, or one of his little demons.
# It is a Demon to every spell and weapon, so whatever works on the Demon works here. ossify.gd decides what a hit does.
var os: Node # Ossify
var part := "" # hand0, hand1, body. "" for a little demon
var id := ""
var fat := 1.0
var pal := false # one of yours
var post := -1 # which guard room it belongs to
var spot := Vector3.ZERO # where it stands when nothing is going on. In the castle's own measure, like position
var cool := 1.0
var up := 0.0 # climbing out of the floor
var aim_ := Vector3.ZERO
var stuck := 0.0
var turn_ := 0.0
func _ready() -> void:
	alive = true
	if part != "": return
	var d: Demon = main.demon
	for q in d.get_children(): # the same bones as the big one, borrowed
		var n: Node3D = q.duplicate(); add_child(n)
		if q == d.head: head = n
		for i in 2:
			if q == d.wings[i]: wings[i] = n
			if q == d.arms[i]: arms[i] = n
	t = randf() * 9.0; cool = randf_range(0.8, 2.0); fat = 0.55
func _process(_dt: float) -> void: pass # ossify.gd moves them
func hurt(n: float) -> void: if alive and dying <= 0: os.hit(self, n * main.might())
func shove(v: Vector3) -> void: if part == "": push = v * 0.8
func mid() -> Vector3: return global_position
func hit_by(cam: Camera3D, reach: float) -> bool:
	if not alive: return false
	var to := global_position - cam.global_position; var along := to.dot(-cam.global_basis.z)
	return along > 0 and along < reach + fat and (to + cam.global_basis.z * along).length() < fat + 0.25
func flap(dt: float, near := 0.0) -> void:
	t += dt
	for i in 2:
		var s := -1.0 if i == 0 else 1.0
		wings[i].rotation = Vector3(0, s * -0.25 + s * sin(t * 9.0) * 0.4, s * sin(t * 9.0) * 0.5); arms[i].rotation = Vector3(near * 1.5 + sin(t * 2.3 + i) * 0.2, 0, s * 0.1)
	if dying > 0: dying = maxf(dying - dt, 0.0); rotation.y += dt * 16.0
	up = move_toward(up, 1.0, dt * 1.6); scale = Vector3.ONE * maxf(0.42 * up * (dying / 0.5 if dying > 0 else 1.0) * (1.0 + flash), 0.01); flash = move_toward(flash, 0.0, dt * 2.0)
