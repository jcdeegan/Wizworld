class_name Net extends Node
# Playing together. One computer, the host, keeps the world, the clock and the save. Everybody runs their own wizard.
# How it stays the same for all: most things are compared a few times a second and only what changed is sent, so no
# other script has to announce what it did. A beast is run by one computer at a time (far = false there), usually
# whoever is nearest, so its thoughts are always about the wizard it can see. The others show a puppet (far = true).
# Alone, on is false and nothing in here does anything.
const PROTO := 7 # raise this whenever a message or the world changes shape
const PORTS := [24870, 24871, 24872, 24873]
const LAN := 24876
const MOST := 3 # guests
const ABC := "ABCDEFGHJKLMNPQRSTUVWXYZ23456789"
const OWN := ["hp", "bag", "slots", "sel", "found", "home", "tips", "pos", "yaw", "notes", "known", "deeds", "mixes", "home_on", "tried", "stolen", "hobby", "photo", "craft", "look", "robe", "seen", "map", "pals"] # what is yours, not the world's
const LOUD := ["cast", "ember", "thunder", "shatter", "quill", "zap", "splash", "mold", "whack", "fall", "door", "wall", "teleport", "flush", "rain", "shriek", "laugh", "roar", "growl", "squeal", "squawk", "twinkle", "squelch", "spew", "squirt", "puff", "teen", "wheeze", "creak", "crackle", "clack", "squeak", "chime", "bubble"]
const DUEL := 0.5 # how much of a spell's strength another wizard feels. SUGGESTED
var main: Node
var page := Together.new()
var on := false
var host := false
var state := "" # "", hosting, calling, loading, in
var note := "" # what the page says
var code := ""
var typed := ""
var typing := false
var peer: ENetMultiplayerPeer
var me := 0
var gid := "" # who you are, the same every time you visit
var friends := {} # peer id -> Friend
var waiting := {} # peer id -> when it knocked
var guests := {} # gid -> their own things, kept in the host's save
var who_is := {} # peer id -> gid
var quiet := false # putting in what somebody else did
var fight := false
var rest := false
var rest_at := Vector3.ZERO
var root := 0.0 # something holds your feet
var root_no := 0.0
var fumble := 0.0
var last_foe := ""
var last_foe_t := 0.0
var port := 0
var key_ := 0
var router := "" # "", asking, open, shut
var thread: Thread
var lan_out: PacketPeerUDP
var lan_in: PacketPeerUDP
var lan := {} # address -> [name, port, key, when]
var t := 0.0
var call_t := 0.0
var ticks := {"me": 0.0, "scan": 0.0, "herd": 0.0, "pose": 0.0, "sky": 0.0, "lan": 0.0, "slow": 0.0, "mine": 15.0}
var count_ := 0
var known := {} # what the others were last told: "kind:id" -> hash
var props := {}
var corners := {}
var fxs := []
var heard := 0
var last_skip := -1.0
var poses := {}
var bolts := []
var ghosts := {} # temps of others: id -> temp
var sent_t := 0 # bytes, for tests
var talk := "" # what you are typing to them
var lines := [] # what was said: [who, words, seconds]
var held_by := {} # what others float about: key -> peer

# ---------- small helpers ----------
func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	Kit.heard = sound; page.net = self
	var c := ConfigFile.new()
	var f := "user://me.cfg"
	for a in OS.get_cmdline_user_args(): if a.begins_with("--who="): f = "user://me_%s.cfg" % a.trim_prefix("--who=")
	c.load(f); gid = c.get_value("me", "id", "")
	if gid == "": gid = "%08x%08x" % [randi(), randi()]; c.set_value("me", "id", gid); c.save(f)
func key(e: InputEventKey) -> bool: return page.key(e)
func fire(d: Dictionary) -> void: if on and not quiet: tell(["fire", d.i])
func bow(l: Array) -> void: if on and not quiet: tell(["bow"] + l if l else ["nobow"])
func gate(c: Vector2i, i: int, open: bool) -> void: if on and not quiet: tell(["gate", c, i, open])
func guest() -> bool: return on and not host
func clear_of(p: Vector3, r: float) -> bool: return not friends.values().any(func(f): return f.position.distance_to(p) < r) # is no friend near this?
func near(r: float) -> bool: return on and main.player != null and not clear_of(main.player.position, r)
func dueling(f: Friend) -> bool: return fight and f.fight
func rivals() -> Array: return friends.values().filter(func(f): return dueling(f) and f.alive and not f.shade) if on else []
# By Your Side: straight to a friend, wherever they are
var whom := 0
var meet_t := 0.0
func guide_() -> Friend: # the one it goes to
	if friends.has(whom): return friends[whom]
	return friends.values()[0] if friends else null
func next_friend() -> void:
	var l := friends.keys(); l.sort()
	if l.size() < 2: main.say("There is nobody else" if l else "Nobody is here but you"); return
	whom = l[(l.find(guide_().id) + 1) % l.size()]; main.say("To %s" % called(whom)); Kit.sfx("click")
func where_to() -> String:
	var f := guide_()
	if not f: return "Nobody is here but you"
	return "Left: go to %s, %d m away" % [f.called, roundi(f.position.distance_to(main.player.position))] + (". Right: another friend" if friends.size() > 1 else "")
func visit() -> bool:
	var f := guide_()
	if not on or not f: main.say("Nobody is here but you"); return false
	if not f.alive: main.say("%s is down. Wait a moment" % f.called); return false
	if dueling(f): main.say("Not in the middle of a duel"); return false
	if f.position.distance_to(main.player.position) < 3.0: main.say("%s is right there" % f.called); return false
	go_to(f.id); return true
func go_to(id: int) -> void:
	Kit.sfx("teleport"); main.magic.burst(main.player.position + Vector3(0, 1, 0), Color(0.45, 1, 0.9), 26, 3.5)
	await main.fade(1.0, 0.4)
	if on and friends.has(id) and main.mode != "dead":
		var f: Friend = friends[id]
		var p: Player = main.player
		main.land_at(f.goal); p.position = f.goal + Vector3(0, 0.1, 0)
		for i in 2: await get_tree().physics_frame # what they stand on has to be there first
		if on and friends.has(id):
			p.position = beside(f); p.velocity = Vector3.ZERO; p.fall = 0
			var to: Vector3 = f.goal - p.position
			if Vector2(to.x, to.z).length() > 0.3: p.yaw = atan2(-to.x, -to.z); p.pitch = 0.0
			Kit.sfx("teleport", -6, 1.4); main.magic.burst(p.position + Vector3(0, 1, 0), Color(0.45, 1, 0.9), 22, 3.0)
	elif main.mode != "dead": main.say("They are gone")
	await main.fade(0.0, 0.4)
func beside(f: Friend) -> Vector3: # room to stand, on the same floor, with no wall in between
	for r in [1.4, 2.1, 0.9]:
		for i in 10:
			var q: Vector3 = f.goal + Vector3(sin(f.yaw + i * 0.63), 0, cos(f.yaw + i * 0.63)) * r
			var h: Dictionary = main.ray(q + Vector3(0, 1.1, 0), q - Vector3(0, 1.6, 0), 1 | 2 | 4)
			if not h or h.normal.y < 0.6 or not main.nature.pool_at(h.position, 0.4).is_empty() or main.sites.burns(h.position) or Biomes.LAVA > h.position.y and main.land.biome(q.x, q.z) == Biomes.HELL: continue
			if main.ray(f.goal + Vector3(0, 1.2, 0), h.position + Vector3(0, 1.2, 0), 2 | 4) or not main.arts.room(h.position + Vector3(0, 0.05, 0)): continue
			return h.position + Vector3(0, 0.05, 0)
	var under: Dictionary = main.ray(f.goal + Vector3(0, 0.5, 0), f.goal - Vector3(0, 60, 0), 1 | 4) # flying, or swimming
	return under.position + Vector3(0, 0.05, 0) if under and under.position.y > 0.0 and f.goal.y > under.position.y + 3.0 else f.goal + Vector3(0, 0.1, 0)
func fresh_id() -> String: count_ += 1; return "%d-%d" % [me, count_]
func called(p: int) -> String: return friends[p].called if friends.has(p) else "Your friend"

# ---------- the room code ----------
static func pack_code(ip: String, port_: int, k: int) -> String:
	var q := ip.split(".")
	if q.size() != 4: return ""
	var n := 0
	for x in q: n = (n << 8) | (int(x) & 255)
	n = (n << 18) | ((k & 0xffff) << 2) | (PORTS.find(port_) & 3)
	var out := ""
	for i in 10: out = ABC[n & 31] + out; n >>= 5
	return out.left(5) + "-" + out.right(5)
static func read_code(s: String) -> Array: # [address, port, key], or nothing
	var n := 0
	var got := 0
	for ch in s.to_upper():
		var i := ABC.find(ch)
		if i < 0: continue
		n = (n << 5) | i; got += 1
	if got != 10: return []
	var ip := n >> 18
	return ["%d.%d.%d.%d" % [(ip >> 24) & 255, (ip >> 16) & 255, (ip >> 8) & 255, ip & 255], PORTS[n & 3], (n >> 2) & 0xffff]
static func inner(ip: String) -> bool: # an address that only means something at home
	var q := ip.split(".")
	if q.size() != 4: return true
	var a := int(q[0]); var b := int(q[1])
	return a in [0, 10, 127] or a == 192 and b == 168 or a == 172 and b >= 16 and b < 32 or a == 169 and b == 254 or a == 100 and b >= 64 and b < 128
static func home_ip() -> String:
	var best := "127.0.0.1"
	for a in IP.get_local_addresses():
		if a.count(".") == 3 and inner(a) and not a.begins_with("127.") and not a.begins_with("169.254"):
			best = a
			if a.begins_with("192.168."): break
	return best

# ---------- opening and joining ----------
func open_door() -> void: # let friends into the world you are in
	if on: return
	peer = ENetMultiplayerPeer.new()
	port = 0
	for p in PORTS:
		if peer.create_server(p, MOST + 1) == OK: port = p; break
	if port == 0: note = "The game could not open a door on this computer"; peer = null; return
	peer.peer_connected.connect(func(i: int): waiting[i] = t); peer.peer_disconnected.connect(went)
	on = true; host = true; me = 1; state = "hosting"; key_ = randi() & 0xffff; count_ = 0; known = {}
	code = pack_code(home_ip() if not main.robot else "127.0.0.1", port, key_); note = "Friends in your house can join now"
	begin()
	lan_out = PacketPeerUDP.new(); lan_out.set_broadcast_enabled(true); lan_out.set_dest_address("255.255.255.255" if not main.robot else "127.0.0.1", LAN)
	if main.robot: router = "shut"; return
	router = "asking"; thread = Thread.new(); thread.start(ask_router.bind(port))
func ask_router(p: int) -> Array: # off to the side: this takes a few seconds
	var u := UPNP.new()
	if u.discover(2500, 2, "InternetGatewayDevice") != UPNP.UPNP_RESULT_SUCCESS or not u.get_gateway() or not u.get_gateway().is_valid_gateway(): return ["none", "", null]
	if u.add_port_mapping(p, p, "Wizworld", "UDP", 0) != UPNP.UPNP_RESULT_SUCCESS: return ["refused", "", null]
	return ["ok", u.query_external_address(), u]
var up_: UPNP
func router_said(a: Array) -> void:
	up_ = a[2]
	if a[0] == "ok" and not inner(a[1]) and a[1] != "":
		router = "open"; code = pack_code(a[1], port, key_); note = "Open to friends anywhere. Give them this code"
	else:
		router = "shut"
		note = "Only friends in your house can join. " + {"none": "Your router did not answer", "refused": "Your router would not open a door", "ok": "Your internet company keeps this house hidden"}[a[0]]
func look_round() -> void: # worlds open in this house
	if lan_in: return
	lan_in = PacketPeerUDP.new(); lan = {}
	if lan_in.bind(LAN) != OK: lan_in = null
func stop_looking() -> void:
	if lan_in: lan_in.close(); lan_in = null
func join(c: String) -> void:
	var q := read_code(c)
	if q.is_empty(): note = "A code has ten letters and numbers"; Kit.sfx("nope", -8); return
	for a in lan: if lan[a][2] == q[2]: q[0] = a; q[1] = lan[a][1] # it is right here in the house
	call_up(q[0], q[1], q[2])
func call_up(ip: String, p: int, k: int) -> void:
	hang_up()
	peer = ENetMultiplayerPeer.new()
	if peer.create_client(ip, p) != OK: peer = null; note = "That did not work"; return
	key_ = k; state = "calling"; call_t = 12.0; note = "Knocking"
func hang_up() -> void:
	if peer: peer.close()
	peer = null; state = ""
func leave(why := "") -> void: # out of the shared world
	if not peer: return
	if on:
		tell(["bye", why])
		for i in 8: if peer.get_connection_status() == MultiplayerPeer.CONNECTION_CONNECTED: peer.poll(); OS.delay_msec(12)
	if up_: up_.delete_port_mapping(port, "UDP"); up_ = null
	if lan_out: lan_out.close(); lan_out = null
	hang_up(); clean()
func clean() -> void:
	if main.world and on:
		on = false
		for f in friends: drop_pals(f)
		for z in main.herd.all: z.far = false; z.goal = z.position; z.think = 0.0
		main.demon.far = false
		for f in friends.values(): f.queue_free()
		for k in ghosts.keys(): fade_ghost(k)
		for d in main.nature.all: if held_by.has(d.i): d.busy = false
	on = false; host = false; me = 0; friends = {}; waiting = {}; who_is = {}; known = {}; props = {}; corners = {}; fxs = []; poses = {}; bolts = []; ghosts = {}; held_by = {}; fight = false; rest = false; root = 0; fumble = 0; code = ""; router = ""; lines = []
func _exit_tree() -> void:
	leave()
	if thread and thread.is_started(): thread.wait_to_finish()
func begin() -> void: # give everything in the world a name both sides know
	var b: Build = main.build
	for p in b.pieces: p.nid = fresh_id()
	for q in b.things: q.nid = fresh_id()
	for z in main.herd.all: z.nid = z.id if z is Wild and z.id != "" else fresh_id(); z.owner_ = me; z.far = false; z.ver = 0
	for d in main.drops: d.nid = fresh_id()
	scan(true); herd_facts(true)

# ---------- sending ----------
func tell(m: Array, sure := true, to := 0) -> void: # to 0: everybody else
	if not peer or peer.get_connection_status() != MultiplayerPeer.CONNECTION_CONNECTED: return
	put([to, me, m], sure, 1 if not host else to)
func put(m: Array, sure: bool, to: int) -> void:
	var b := var_to_bytes(m)
	sent_t += b.size()
	peer.transfer_channel = 0
	peer.transfer_mode = MultiplayerPeer.TRANSFER_MODE_RELIABLE if sure else MultiplayerPeer.TRANSFER_MODE_UNRELIABLE
	if to != 0: peer.set_target_peer(to); peer.put_packet(b); return
	for id in friends.keys() + waiting.keys().filter(func(q): return who_is.has(q) and not friends.has(q)): peer.set_target_peer(id); peer.put_packet(b)
func _process(dt: float) -> void:
	t += dt; root = maxf(root - dt, 0); root_no = maxf(root_no - dt, 0); fumble = maxf(fumble - dt, 0); last_foe_t -= dt
	if thread and thread.is_started() and not thread.is_alive():
		var a: Array = thread.wait_to_finish()
		if state == "hosting": router_said(a)
		elif a[2]: a[2].delete_port_mapping(port, "UDP")
	if lan_in: listen()
	if not peer: return
	peer.poll()
	var s := peer.get_connection_status()
	if state == "calling":
		call_t -= dt
		if s == MultiplayerPeer.CONNECTION_CONNECTED:
			me = peer.get_unique_id(); state = "loading"; call_t = 40.0; note = "Going through the door"
			put([1, me, ["hello", PROTO, key_, gid]], true, 1)
		elif s == MultiplayerPeer.CONNECTION_DISCONNECTED or call_t <= 0:
			hang_up(); note = "Nobody answered. Is their world still open?"; return
	elif state in ["loading", "in"] and s != MultiplayerPeer.CONNECTION_CONNECTED:
		lost(); return
	if state == "loading":
		call_t -= dt
		if call_t <= 0: hang_up(); note = "Their world did not arrive"; return
	while peer and peer.get_available_packet_count() > 0:
		var from := peer.get_packet_peer()
		var raw := peer.get_packet()
		var m: Variant = bytes_to_var(raw)
		if not m is Array or m.size() != 3 or not m[0] is int or not m[2] is Array or m[2].is_empty() or not m[2][0] is String: continue
		if host:
			if not who_is.has(from): knock(from, m[2]); continue
			m[1] = from # nobody can speak for somebody else
			if m[0] == 0: for id in friends: if id != from: put(m, not m[2][0] in ["me", "pose", "fx"], id)
			elif m[0] != 1:
				if friends.has(m[0]): put(m, true, m[0])
				continue
		if m[1] is int: got(m[1], m[2])
	if not on: return
	if host: mind_door()
	if main.world and main.mode != "title": share(dt)
func listen() -> void:
	while lan_in.get_available_packet_count() > 0:
		var m: Variant = bytes_to_var(lan_in.get_packet())
		if m is Array and m.size() == 5 and m[0] is String and m[0] == "WIZWORLD" and m[1] is int and m[2] is String and m[3] is int and m[4] is int and m[1] == PROTO and m[3] in PORTS: lan[lan_in.get_packet_ip()] = [m[2].left(18), m[3], m[4], t]
	for a in lan.keys(): if t - lan[a][3] > 5.0: lan.erase(a)
func mind_door() -> void: # somebody who knocks and then says nothing
	for id in waiting.keys(): if not who_is.has(id) and t - waiting[id] > 10.0: waiting.erase(id); peer.disconnect_peer(id)
func knock(id: int, m: Array) -> void:
	if m.size() != 4 or m[0] != "hello" or not m[1] is int or not m[2] is int or not m[3] is String: return
	var no := ""
	if m[1] != PROTO: no = "You two have different versions of the game. Both get the newest one"
	elif m[2] != key_: no = "That code is not for this world any more"
	elif friends.size() >= MOST: no = "Their world is full"
	elif m[3] == gid or m[3] in who_is.values(): no = "You are already in there"
	if no != "": put([id, 1, ["no", no]], true, id); return
	who_is[id] = m[3].left(32)
	quiet = true
	if main.magic.held: main.magic.set_down(false)
	scan(true); herd_facts(true)
	quiet = false
	var w: Dictionary = main.everything()
	for k in OWN: w.erase(k)
	w.erase("beasts"); w.erase("guests")
	var b: Build = main.build
	w["names"] = [b.pieces.map(func(p): return p.nid), b.things.filter(func(q): return not q.has("temp")).map(func(q): return q.nid)]
	w["herd"] = main.herd.all.map(func(z): return [z.nid, z.owner_, z.ver, z.position, z.rotation.y, z.facts()])
	w["dead"] = main.herd.gone
	w["drops"] = main.drops.map(func(d): return [d.nid, d.k, d.n.position])
	w["there"] = friends.keys().map(func(f): return [f, friends[f].look, friends[f].robe])
	w["host"] = [main.look, main.robe.save_png_to_buffer(), main.player.position]
	var pics: Dictionary = main.photo.foreign.duplicate()
	for q in b.things: if q.has("pic"): pics[q.pic] = main.photo.by_id(q.pic)
	w["foreign"] = pics
	w["mine"] = guests.get(who_is[id], {})
	var raw := var_to_bytes(w)
	put([id, 1, ["world", raw.size(), raw.compress(FileAccess.COMPRESSION_ZSTD)]], true, id)
func went(id: int) -> void:
	waiting.erase(id)
	var g: String = who_is.get(id, "")
	who_is.erase(id)
	if not friends.has(id): return
	main.say("%s has gone" % called(id)); drop_friend(id)
	if not host: return
	tell(["left", id])
	for z in main.herd.all: # what they were looking after
		if z.owner_ != id: continue
		take_over(z)
		if z.tame: z.who = g; z.stay = true; z.chore = "stay" if z is Wild else ""; z.home = z.position
func drop_friend(id: int) -> void:
	friends[id].queue_free(); friends.erase(id); drop_pals(id)
	for k in ghosts.keys(): if k.begins_with("%d-" % id): fade_ghost(k)
	for k in held_by.keys(): if held_by[k] == id: held_by.erase(k)
func drop_pals(id: int) -> void: # their beasts go with them
	for z in main.herd.all.duplicate(): if z.uid != "" and z.owner_ == id and z.far: main.herd.all.erase(z); poses.erase(z.nid); known.erase("b:" + z.nid); z.queue_free()
func lost() -> void: # the host is gone
	var was := state
	hang_up(); clean()
	if was == "in": main.hud.fans.clear(); main.file = main.newest(); main.start(-1 if main.has_save() else 1, true); main.hud.page = "friends"; look_round(); Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	note = "Their world has closed. Your things are kept there for next time" if was == "in" else "The door closed again"

# ---------- arriving in somebody's world ----------
func arrive(w: Dictionary) -> void:
	main.save() # your own world, if you were in one
	on = true; host = false; state = "in"; count_ = 0; known = {}
	var mine: Dictionary = w.mine
	var new_here: bool = mine.is_empty()
	var beside: Vector3 = w.host[2] + Vector3(1.4, 0.3, 0.8)
	var s := {"hp": 100.0, "bag": {}, "slots": ["", "", "", "", "", "", "", "", ""], "sel": -1, "found": [], "home": Vector3.INF, "tips": {}, "pos": beside, "yaw": 0.0, "notes": {}, "known": {}, "deeds": {}, "mixes": {}, "map": {}}
	s.merge(mine, true); s.merge(w, true)
	if new_here: # you look the way you do at home
		var f: String = main.newest()
		var o: Variant = FileAccess.open(f, FileAccess.READ).get_var() if FileAccess.file_exists(f) else null
		if o is Dictionary and o.has("look"): s.look = o.look; s.robe = o.robe
	photo_h = 0
	quiet = true
	main.start(-1, false, s)
	var b: Build = main.build
	for i in b.pieces.size(): b.pieces[i].nid = w.names[0][i]
	for i in b.things.size(): b.things[i].nid = w.names[1][i]
	main.herd.gone = w.dead
	for q in w.herd: put_beast(q[0], q[1], q[2], q[3], q[4], q[5])
	for q in w.drops: put_drop(q[0], q[1], q[2], Vector3.ZERO)
	quiet = false
	scan(true); quiet = false
	friends[1] = Friend.make(main, 1, w.host[0], w.host[1]); friends[1].position = w.host[2]
	for q in w.there: friends[q[0]] = Friend.make(main, q[0], q[1], q[2])
	if new_here and main.land.y(beside.x, beside.z) > w.host[2].y + 1.0: main.player.position = w.host[2] + Vector3(0, 0.1, 0)
	note = ""; stop_looking(); say_hello()
	main.say("You are in %s's world" % called(1), 5.0)
	if not main.made: main.open_wizard(true)
func say_hello() -> void: tell(["here", main.look, main.robe.save_png_to_buffer()])
func my_things() -> Dictionary:
	var a: Dictionary = main.everything()
	var out := {}
	for k in OWN: if a.has(k): out[k] = a[k]
	var h := hash(out.photo)
	if h == photo_h: out.erase("photo") # pictures are heavy: once is enough
	photo_h = h
	return out
var photo_h := 0

# ---------- what is heard ----------
func got(from: int, m: Array) -> void:
	var f: Friend = friends.get(from)
	match m[0]:
		"no": hang_up(); note = m[1]
		"world":
			if state != "loading" or m[1] > 256000000: return
			var w: Variant = bytes_to_var(m[2].decompress(m[1], FileAccess.COMPRESSION_ZSTD))
			if w is Dictionary: arrive(w)
			return
	if not on or main.mode == "title" or not main.world: return
	quiet = true
	match m[0]:
		"here":
			if not f: friends[from] = Friend.make(main, from, m[1], m[2]); friends[from].position = main.player.position; waiting.erase(from); f = friends[from]; arrived(from)
			else: f.dress(m[1], m[2])
		"left", "bye":
			if m[0] == "bye" and from == 1: quiet = false; lost(); return
			if m[0] == "left": from = m[1]
			if m[0] == "bye" and host: peer.disconnect_peer(from)
			elif friends.has(from): main.say("%s has gone" % called(from)); drop_friend(from)
		"me": if f: f.heard(m)
		"mine":
			if host and who_is.has(from) and not guests.has(who_is[from]): guests[who_is[from]] = {}
			if host and who_is.has(from): guests[who_is[from]].merge(m[1], true)
		"pieces": put_pieces(m[1], m[2])
		"things": put_things(m[1])
		"props": for q in m[1]: put_prop(q)
		"land": put_land(m[1])
		"site": put_site(m[1], m[2])
		"gate":
			var u: Dictionary = main.sites.up.get(m[1], {})
			if u and u.gates[m[2]].open != m[3]: main.sites.use({"what": "gate", "d": [m[1], m[2]], "far": true})
		"beast": put_beast(m[1], m[2], m[3], m[4], m[5], m[6], from)
		"own": owned(m[1], m[2], m[3], m[4], m[5], m[6])
		"nobeast": lose_beast(m[1], from)
		"pose": for q in m[1]: poses[q[0]] = [q[1], q[2], q[3], t]
		"dead": main.herd.gone[m[1]] = m[2]
		"demon": put_demon(from, m)
		"take": if main.demon.alive and main.demon.far: take_demon()
		"drop": put_drop(m[1], m[2], m[3], m[4])
		"want":
			if host:
				var d := find_drop(m[1])
				if d: tell(["yours", m[1]], true, from); main.drops.erase(d); d.n.queue_free(); tell(["nodrop", m[1]])
		"yours":
			var d := find_drop(m[1])
			if d: main.give(d.k, 1); d.n.queue_free(); main.drops.erase(d)
		"nodrop":
			var d := find_drop(m[1])
			if d: d.n.queue_free(); main.drops.erase(d)
		"fx": play_fx(m[1])
		"palfx": if near(200): main.pals.moves.fx(m[1], m[2], m[3], false)
		"palhit":
			var z := find_beast(m[1])
			if z and z.uid != "" and not z.far: main.pals.harm(z, clampf(m[2], 0, 200), null)
		"jar": main.pals.heard_jar(m[1], m[2], m[3])
		"bolt": put_bolt(m)
		"temp": put_ghost(m[1], m[2], m[3], m[4], m[5], m[6])
		"notemp": fade_ghost(m[1])
		"fire":
			var d := prop_of(m[1])
			if d: main.blaze.light(d, 0); if main.blaze.all: main.blaze.all[-1].far = main.blaze.all[-1].d == d
		"sky": put_sky(m)
		"skip": main.skip = m[1]; last_skip = m[1]
		"sleep": rest = false; main.sleep_now()
		"bow": if near(300): main.lucky.shared(m)
		"nobow": if main.lucky.on: main.lucky.end("%s got to the gold first" % called(from))
		"say": hear(from, m[1])
		"gift":
			if Kit.ITEMS.has(m[1]) and m[2] is int and m[2] > 0 and m[2] <= 99: main.give(m[1], m[2]); main.fanfare("i_" + m[1], "gold", "%s gave you something" % called(from), Kit.ITEMS[m[1]][0] + (" x %d" % m[2] if m[2] > 1 else ""))
		"oss", "ossact", "osshurt", "ossnip", "ossfact", "pals": main.ossify.got(from, m)
		"wave": if f: f.body.wave(); if f.position.distance_to(main.player.position) < 45.0 and f.visible: main.say("%s waves" % called(from)); Kit.sfx("twinkle", -12, 1.3, f.position, main.player.position)
		"up": if main.mode == "dead": main.passing.helped(called(from))
		"heal": if main.mode != "dead": main.hp = minf(main.hp + clampf(m[1], 0, 60), 100); main.say("%s mended you" % called(from)); main.magic.burst(main.player.position + Vector3(0, 1, 0), Color(1, 0.5, 0.6), 14, 2)
		"hurt", "hold", "shove", "drag", "fumble", "swap": if f and dueling(f): struck_by(f, m)
	quiet = false
func arrived(id: int) -> void:
	main.fanfare("s_star", "green", "%s is here" % called(id), "Press Enter to talk. Look at them and press E to give what you hold")
	Kit.sfx("chime", -3)
	if host:
		for z in main.herd.all: if z.tame and z.who == who_is.get(id, "?"): hand_over(z, id) # their beasts know them again
func hear(from: int, words: Variant) -> void:
	if not words is String or not friends.has(from): return
	var s: String = words.left(90)
	lines.append([called(from), s, 9.0]); friends[from].says = s; friends[from].says_t = 6.0; Kit.sfx("click", -6, 1.4)
	if lines.size() > 5: lines.pop_front()
func speak(s: String) -> void:
	s = s.strip_edges().left(90)
	if s == "" or not on: return
	tell(["say", s]); lines.append(["You", s, 9.0])
	if lines.size() > 5: lines.pop_front()

# ---------- dueling ----------
func struck_by(f: Friend, m: Array) -> void:
	quiet = false # what this does to you is yours to tell
	last_foe = f.called; last_foe_t = 6.0
	var pl: Player = main.player
	if main.mode in ["dead", "wizard"]: return
	if main.feel("backfire") and m[0] != "drag" and not m.back() is String: # it goes back where it came from
		main.arts.auras.erase("backfire"); main.magic.burst(pl.position + Vector3(0, 1.2, 0), Color(0.7, 0.6, 1), 26, 5); Kit.sfx("clack", 2, 1.6); main.say("Right back at them")
		tell(m + ["back"], true, f.id); return
	match m[0]:
		"hurt": main.damage(clampf(m[1], 0, 80))
		"hold":
			if root_no <= 0: root = clampf(m[1], 0, 3.0); root_no = root + 4.0; main.say("You cannot move" if not m[2] else "You are frozen to the ground"); main.player.pull_off(); if m[2]: main.magic.burst(pl.position + Vector3(0, 0.5, 0), Color(0.7, 0.92, 1), 14, 2)
		"shove": pl.velocity += (m[1] as Vector3).limit_length(18.0) + Vector3(0, 3.0, 0); pl.position.y += 0.1; pl.shake = 0.2
		"drag": if main.mode == "play": pl.velocity += (m[1] as Vector3).limit_length(4.0)
		"fumble": fumble = clampf(m[1], 0, 5.0); pl.jab = 1.0; pl.sway = Vector2(0.4, 0.5); Kit.sfx("clack", 0, 0.7); main.say("Your staff slips. No spells for a moment")
		"swap":
			if main.mount or main.sites.riding != Sites.NONE: return
			pl.pull_off(); pl.position = m[1]; pl.velocity = Vector3.ZERO; main.magic.burst(pl.position + Vector3(0, 1, 0), Color(0.6, 0.5, 1), 20, 3); Kit.sfx("teleport", -4, 1.2)
func toggle_fight() -> void:
	if friends.is_empty() and not fight: main.say("There is nobody here to duel"); return
	if fight and main.fighting > 0 and last_foe_t > 0: main.say("Not in the middle of it"); return
	fight = not fight
	if not fight: main.say("You have stopped dueling"); return
	var ready_ := friends.values().filter(func(f): return f.fight)
	if ready_: duel_on(ready_[0])
	else: main.say("Ready to duel. It starts when they press J too", 5.0)
func duel_on(f: Friend) -> void:
	main.fanfare("s_backfire", "red", "Duel with %s" % f.called, "Your spells can hurt each other now. J to stop"); Kit.sfx("roar", -8, 1.5)
	for id in ["backfire", "fumble", "snare", "decoy", "switch"]: # you cannot duel without a few tricks
		if not main.magic.known.has(id): main.magic.known[id] = 0
	main.tip("duelspells", "Dueling taught you five spells. Hold F to find them")

# ---------- looking for what changed ----------
func share(dt: float) -> void:
	for k in ticks: ticks[k] -= dt
	watch_fast()
	if ticks.me <= 0: ticks.me = 0.05; tell_me()
	if ticks.scan <= 0: ticks.scan = 0.2; scan()
	if ticks.herd <= 0: ticks.herd = 0.25; herd_facts()
	if ticks.pose <= 0: ticks.pose = 0.1; tell_poses()
	if not host and ticks.mine <= 0:
		ticks.mine = 15.0
		if not main.magic.held and main.made: main.save()
	if ticks.slow <= 0:
		ticks.slow = 1.0; share_out(); check_look(); meet_t = meet_t + 1.0 if friends else 0.0
		if meet_t > 5.0 and main.mode == "play" and not main.magic.known.has("beside"): main.magic.learn("beside")
	if host and ticks.sky <= 0:
		ticks.sky = 1.0
		tell(["sky", main.clock, main.days, main.living.now, main.living.left, main.living.shake_t])
	if lan_out and ticks.lan <= 0: ticks.lan = 1.5; lan_out.put_packet(var_to_bytes(["WIZWORLD", PROTO, main.look.name if main.look.name != "" else "A wizard", port, key_]))
	if main.skip != last_skip:
		if main.skip >= 0: tell(["skip", main.skip])
		last_skip = main.skip
	if rest and (main.player.position.distance_to(rest_at) > 1.0 or main.fighting > 0): rest = false; main.say("You get up again")
	if rest and host and friends.values().all(func(f): return f.rest): rest = false; tell(["sleep"]); main.sleep_now()
	for l in lines.duplicate():
		l[2] -= dt
		if l[2] <= 0: lines.erase(l)
	move_bolts(dt); move_held(dt); heard = 0
func all_rest() -> bool: # everybody has to want the morning
	if not on or friends.is_empty(): return true
	rest = true; rest_at = main.player.position
	main.say("Waiting for the others to lie down too", 5.0)
	return false
var look_h := 0
func check_look() -> void:
	var h := hash([main.look, main.hobby.sash])
	if look_h != 0 and h != look_h: say_hello()
	look_h = h
func watch_fast() -> void: # things that come and go too quickly to compare
	if fxs:
		if near(110): tell(["fx", fxs.slice(0, 40)], false)
		fxs = []
	if props:
		var l := []
		for i in props: var d: Dictionary = props[i]; l.append([d.i, d.gone, d.get("picked", -1.0), [d.p, d.rot, d.k, d.s, d.v] if d.has("moved") else [], d.get("why", Vector3.ZERO)]); d.erase("why")
		tell(["props", l]); props = {}
	if corners: tell(["land", corners]); corners = {}
	for b in main.magic.bolts:
		if b.has("told") or b.has("prop"): continue
		b.told = true; tell(["bolt", b.n.global_position, b.v, "flask" if b.has("flask") else ("quill" if b.has("quill") else ("sun" if b.sun else "fire")), b.get("flask", "")])
	for s in main.craft.shots:
		if s.has("told"): continue
		s.told = true; tell(["bolt", s.n.global_position, s.v, "shot", s.k])
	for q in main.arts.temps:
		if q.has("nid") or q.has("far") or q.kind in ["pot", "guide", "flare"]: continue
		q.nid = fresh_id(); q.shared = true
		var opts := {}
		for k in q: if k in ["top", "base", "y", "pw", "r", "at"]: opts[k] = q[k]
		tell(["temp", q.nid, q.kind, q.get("geo", []), q.n.global_transform, q.t, opts])
	for q in main.magic.orbs:
		if q.has("nid") or not q.stay: continue
		q.nid = fresh_id(); tell(["temp", q.nid, "orb", [], Transform3D(Basis(), q.p), q.t, {}])
func tell_me() -> void:
	var p: Player = main.player
	var a: Arts = main.arts
	var gone_: bool = main.mode == "dead"
	var fl := int(main.broom.riding) << 12 | int(p.duck) | int(p.wet) << 1 | int(gone_) << 2 | int(main.mode != "play" and not gone_) << 3 | int(fight) << 4 | int(rest) << 5 | int(a.guard > 0 or a.feel("backfire")) << 6 | int(a.feel("decoy")) << 7 | int(a.feel("wing") or p.gliding()) << 8 | int(main.magic.orbs.any(func(o): return not o.stay)) << 9 | int(p.is_on_floor()) << 10 | int(root > 0) << 11
	var held := []
	if main.magic.held: held = [key_of(main.magic.held), main.magic.held.n.global_position, main.magic.held.n.rotation.y]
	for b in main.magic.bolts: if b.has("prop"): held = [key_of(b.prop), b.n.global_position, b.n.rotation.y]
	var boat := []
	if main.sites.riding != Sites.NONE and main.sites.state[main.sites.riding].has("at"): boat = [main.sites.riding] + main.sites.state[main.sites.riding].at
	tell(["me", p.position, p.yaw, p.pitch, p.velocity if not main.mount else Vector3.ZERO, fl, main.hp, main.hand, held, main.mount.nid if main.mount else "", boat, store_id()], false)
func key_of(h: Dictionary) -> Variant: return h.d.get("nid", "") if h.kind == "thing" else h.d.i
func store_id() -> String:
	if main.mode == "store" and main.store:
		if main.store.has("cell"): return str(main.store.cell)
		for q in main.build.things: if q.has("box") and is_same(q.box, main.store.box): return q.nid if q.has("nid") else ""
	return ""
func in_use(box: Dictionary, cell := "") -> String: # is somebody else's hand in there?
	if not on: return ""
	var id := cell
	if id == "":
		for q in main.build.things: if q.has("box") and is_same(q.box, box): id = q.get("nid", "")
	for f in friends.values(): if id != "" and f.store == id: return f.called
	return ""
func piece_hash(p: Dictionary) -> int: return hash([p.kind, p.mat, p.a, p.b, p.tint, p.open, p.room, p.cost, p.get("skin", 0), p.get("glass", 0), snappedf(p.get("ivy", 0.0), 0.1), p.get("noivy", false)])
func thing_hash(q: Dictionary) -> int:
	return hash([q.kind, Vector3.ZERO if q.get("on") is Array else (q.p as Vector3).snapped(Vector3.ONE * 0.01), 0.0 if q.get("on") is Array else snappedf(q.rot, 0.01), q.get("box", 0), q.get("on", 0), [q.crop, int(q.g * 4), q.wet > 0] if q.kind == "plot" else 0, q.get("dye", ""), q.get("span", 0), q.get("pic", 0), hash(q.art) if q.has("art") else 0, q.get("yard", 0)])
func differ(l: Array, pre: String, h: Callable, first: bool) -> Array: # [what changed, who is gone]
	var seen := {}
	var out := []
	for q in l:
		if q.get("nid", "") == "" or seen.has(q.nid): q.nid = fresh_id() # new, or copied from another
		seen[q.nid] = true
		var n: int = h.call(q)
		if known.get(pre + q.nid) != n:
			known[pre + q.nid] = n
			if not first: out.append(q)
	var gone := []
	for k in known.keys():
		if k.begins_with(pre) and not seen.has(k.trim_prefix(pre)): known.erase(k); gone.append(k.trim_prefix(pre))
	return [out, gone]
func scan(first := false) -> void:
	var b: Build = main.build
	if not first and (b.knob or main.mode == "paint"): return
	var d := differ(b.pieces, "p:", piece_hash, first)
	var rh := hash(b.rooms.map(func(r): return [r.top, r.get("roof", false)]))
	var fresh_rooms: bool = known.get("rooms") != rh
	known["rooms"] = rh
	if not first and (d[0] or d[1] or fresh_rooms):
		var l := {}
		for p in d[0]: l[p.nid] = b.pack_piece(p)
		for n in d[1]: l[n] = null
		tell(["pieces", l, b.rooms.duplicate(true) if fresh_rooms else null])
	var held: Variant = main.magic.held.d if main.magic.held and main.magic.held.kind == "thing" else null
	d = differ(b.things.filter(func(q): return not q.has("temp")), "t:", func(q): return thing_hash(q) if held == null or not is_same(q, held) else known.get("t:" + q.nid, 0), first)
	if not first and (d[0] or d[1]):
		var l := {}
		for q in d[0]:
			l[q.nid] = [b.pack_thing(q)]
			if q.has("pic"): l[q.nid].append(main.photo.by_id(q.pic))
		for n in d[1]: l[n] = null
		tell(["things", l])
	for c in main.sites.state:
		var s: Dictionary = main.sites.state[c].duplicate()
		s.erase("found")
		if c == main.sites.riding or friends.values().any(func(f): return f.boat and f.boat[0] == c): s.erase("at")
		if s.is_empty(): continue
		var h := hash([s.get("trunks", 0), s.get("bits", 0), s.get("skip", 0), s.get("lit", 0), s.get("dug", 0), s.get("gone", 0), [(s.at[0] as Vector3).snapped(Vector3.ONE * 0.1), snappedf(s.at[1], 0.05)] if s.has("at") else 0])
		if known.get("s:" + str(c)) != h:
			known["s:" + str(c)] = h
			if not first: tell(["site", c, s])

# ---------- putting in what others did ----------
func put_pieces(l: Dictionary, rooms: Variant) -> void:
	var b: Build = main.build
	if b.knob: b.let_go(true)
	var by := {}
	for p in b.pieces: by[p.get("nid", "")] = p
	for n in l:
		var p: Dictionary = by.get(n, {})
		if l[n] == null:
			if p: b.drop_piece(p)
			known.erase("p:" + n); continue
		var q: Dictionary = l[n]
		if p and p.kind == q.kind:
			var was: bool = p.open
			var same: bool = hash([p.a, p.b, p.tint, p.mat, Yard.KEEP.slice(0, 3).map(func(k): return p.get(k, 0))]) == hash([q.a, q.b, q.tint, q.mat, Yard.KEEP.slice(0, 3).map(func(k): return q.get(k, 0))])
			for k in ["mat", "a", "b", "tint", "room", "cost"]: p[k] = q[k]
			for k in Yard.KEEP:
				if q.has(k): p[k] = q[k]
				else: p.erase(k)
			if same and was != q.open: b.toggle(p)
			else: p.open = q.open; b.draw_piece(p)
		else:
			if p: b.drop_piece(p)
			q.nid = n; q.node = null; b.add_piece(q); p = q
		known["p:" + n] = piece_hash(p)
	if rooms != null: b.rooms.assign(rooms); known["rooms"] = hash(b.rooms.map(func(r): return [r.top, r.get("roof", false)]))
	b.undo.clear() # you cannot undo past what somebody else built
func put_things(l: Dictionary) -> void:
	var b: Build = main.build
	var by := {}
	for q in b.things: by[q.get("nid", "")] = q
	for n in l:
		var q: Dictionary = by.get(n, {})
		if l[n] == null:
			if q: remove_thing(q)
			known.erase("t:" + n); continue
		var a: Array = l[n][0]
		if l[n].size() > 1 and l[n][1]: main.photo.foreign[l[n][1].i] = l[n][1]
		if q and main.magic.held and is_same(main.magic.held.d, q): continue # it is in your air now
		if q and q.kind == a[0] and hash([q.get("dye", ""), q.get("span", 0), q.get("pic", 0), q.get("art", 0), q.get("yard", 0)]) == hash([a[6], a[7].get("span", 0), a[7].get("pic", 0), a[7].get("art", 0), a[7].get("yard", 0)]):
			q.p = a[1]; q.rot = a[2]; q.node.position = q.p; q.node.rotation.y = q.rot
			if a[4]: q.on = a[4]
			else: q.erase("on")
			if q.has("box"): q.box.clear(); q.box.merge(a[3]); if q.kind == "jarshelf": b.fill_jars(q)
			if a[5]: q.crop = a[5][0]; q.g = a[5][1]; q.wet = a[5][2]; b.fill_plot(q)
		else:
			if q: remove_thing(q)
			q = b.unpack_thing(a); q.nid = n
		known["t:" + n] = thing_hash(q)
func remove_thing(q: Dictionary) -> void:
	if main.mode == "cauldron" and is_same(main.brew_spot, q): main.leave_pot()
	if main.mode == "store" and main.store and q.has("box") and is_same(main.store.box, q.box): main.play()
	q.erase("art"); main.build.drop_thing(q)
func prop(d: Dictionary) -> void: # nature tells us
	if on and not quiet and d.has("i"): props[d.i] = d
func prop_of(i: Variant) -> Dictionary:
	var l: Array = main.nature.all
	if i is int and i >= 0 and i < l.size() and l[i].i is int and l[i].i == i: return l[i]
	for d in l: if typeof(d.i) == typeof(i) and d.i == i: return d
	return {}
func put_prop(q: Array) -> void:
	var na: Nature = main.nature
	var d := prop_of(q[0])
	if not d: # nobody has been there on this computer
		if q[1] >= 0: na.lost[q[0]] = q[1]
		else: na.lost.erase(q[0])
		if q[2] >= 0: na.bare[q[0]] = q[2]
		else: na.bare.erase(q[0])
		if q[3]: na.loose[q[0]] = q[3]
		return
	d.busy = false; held_by.erase(q[0])
	if main.magic.held and is_same(main.magic.held.d, d): return
	if q[3]: na.place(d, q[3][0]); d.rot = q[3][1]; if d.node: d.node.rotation.y = d.rot; d.node.collision_layer = 2
	if q[1] >= 0 and d.gone < 0:
		if q[4] != Vector3.ZERO and d.node and Nature.big(d.k): main.topple(d, q[4]) # it was cut down
		na.take(d, q[1])
	elif q[1] < 0 and d.gone >= 0: na.bring(d)
	if d.gone < 0 and q[2] >= 0 and d.get("picked", -1.0) < 0: na.pluck(d, q[2])
	elif d.gone < 0 and q[2] < 0 and d.get("picked", -1.0) >= 0: na.ripen(d)
func corner(i: int, j: int, y: float) -> void: if on and not quiet: corners[Vector2i(i, j)] = y
func put_land(l: Dictionary) -> void:
	var la: Land = main.land
	var lo := Vector2(1e9, 1e9)
	var hi := -lo
	for c in l:
		la.set_corner(c.x, c.y, l[c])
		var q := Vector2(c.x * Land.STEP - Land.HALF, c.y * Land.STEP - Land.HALF)
		lo = lo.min(q); hi = hi.max(q)
	var mid := Vector3((lo.x + hi.x) / 2, 0, (lo.y + hi.y) / 2)
	var r := lo.distance_to(hi) / 2 + 2.0
	if r < 60: main.nature.reseat(mid, r)
	la.flush()
	for q in main.build.things: if Vector2(q.p.x - mid.x, q.p.z - mid.z).length() < r and not q.get("up", false) and not q.has("on"): q.p.y = la.y(q.p.x, q.p.z); q.node.position = q.p; known["t:" + q.get("nid", "")] = thing_hash(q)
	var p: Player = main.player
	if p.position.y < la.y(p.position.x, p.position.z): p.position.y = la.y(p.position.x, p.position.z) + 0.05
func put_site(c: Vector2i, s: Dictionary) -> void:
	var si: Sites = main.sites
	if not si.state.has(c): si.state[c] = {}
	var mine: Dictionary = si.state[c]
	for i in s.get("trunks", {}):
		if not mine.has("trunks"): mine.trunks = {}
		if mine.trunks.has(i): mine.trunks[i].clear(); mine.trunks[i].merge(s.trunks[i])
		else: mine.trunks[i] = s.trunks[i]
	if s.has("bits"):
		mine.bits = s.bits
		if si.up.has(c): for i in s.bits: if si.up[c].bits.has(i): si.up[c].bits[i].queue_free(); si.up[c].bits.erase(i)
	if s.has("skip"): mine.skip = s.skip
	for k in ["lit", "p", "gone"]: if s.has(k): mine[k] = s[k]
	if s.has("dug"): mine.dug = maxi(s.dug, mine.get("dug", 0)) # two can dig at once
	if s.has("at") and c != si.riding: mine.at = s.at; si.start_plan(c)
	known["s:" + str(c)] = hash([mine.get("trunks", 0), mine.get("bits", 0), mine.get("skip", 0), mine.get("lit", 0), mine.get("dug", 0), mine.get("gone", 0), [(mine.at[0] as Vector3).snapped(Vector3.ONE * 0.1), snappedf(mine.at[1], 0.05)] if mine.has("at") else 0])
func find_drop(n: String) -> Dictionary:
	for d in main.drops: if d.get("nid", "") == n: return d
	return {}
func new_drop(d: Dictionary) -> void: if on and not quiet: d.nid = fresh_id(); tell(["drop", d.nid, d.k, d.n.position, d.v])
func put_drop(n: String, k: String, p: Vector3, v: Vector3) -> void:
	main.drop(k, p); main.drops[-1].nid = n; main.drops[-1].v = v
func may_take(d: Dictionary) -> bool: # two hands reach for one thing: the host says whose it is
	if not on or not d.has("nid"): return true
	if host: tell(["nodrop", d.nid]); return true
	if not d.get("asked", false): d.asked = true; tell(["want", d.nid], true, 1)
	return false
func put_sky(m: Array) -> void:
	var gap := fposmod(m[1] - main.clock + 0.5, 1.0) - 0.5
	if m[2] != main.days or absf(gap) > 0.004:
		main.clock = m[1]
		if m[2] != main.days: main.days = m[2]; main.nature.day = m[2]; main.nature_returns()
	if not friends.has(1) or main.player.position.distance_to(friends[1].position) > 260: return
	if main.living.now != m[3]: main.living.set_weather(m[3], m[4])
	main.living.left = maxf(m[4], 3.0)
	if m[5] > 1.0 and main.living.shake_t <= 0: main.living.quake(m[5])

# ---------- beasts ----------
func find_beast(n: String) -> Beast:
	for z in main.herd.all: if z.nid == n: return z
	return null
func herd_facts(first := false) -> void:
	var seen := {}
	for z in main.herd.all.duplicate():
		if z.nid == "": z.nid = z.id if z is Wild and z.id != "" and not find_beast(z.id) else fresh_id(); z.owner_ = me
		seen[z.nid] = true
		if z.far: continue
		var f: Array = z.facts()
		var h := hash(f)
		if known.get("b:" + z.nid) != h:
			known["b:" + z.nid] = h
			if not first: tell(["beast", z.nid, me, z.ver, z.position, z.rotation.y, f])
	for k in known.keys():
		if not k.begins_with("b:") or seen.has(k.trim_prefix("b:")): continue
		known.erase(k); tell(["nobeast", k.trim_prefix("b:")])
	var de: Demon = main.demon
	if not de.far and (de.alive or known.get("demon", false)):
		known["demon"] = de.alive; tell(["demon", de.alive, de.position, de.rotation.y, de.hp, de.dying > 0], de.alive != known.get("demon_", false) or not de.alive)
		known["demon_"] = de.alive
func put_beast(n: String, who: int, ver: int, p: Vector3, yaw: float, f: Array, from := 0) -> void:
	var z := find_beast(n)
	if not z:
		z = main.herd.add(f[0], f[1], f[2]); z.nid = n; z.ver = ver; z.owner_ = who; z.position = p; z.rotation.y = yaw
	elif from != 0 and not z.far: # we both think it is ours
		if z.ver > ver or z.ver == ver and me < who: return
	elif ver < z.ver: return
	z.ver = ver; z.owner_ = who; z.far = who != me
	z.learn_facts(f)
	if not z.far: known["b:" + n] = hash(f)
	else: known.erase("b:" + n)
func lose_beast(n: String, from: int) -> void:
	var z := find_beast(n)
	if not z or z.owner_ != from: return
	for c in main.herd.nests: main.herd.nests[c].erase(z)
	poses.erase(n); main.herd.all.erase(z); z.queue_free()
func take_over(z: Beast) -> void: # it is ours to run from here on
	if not z.far: return
	z.far = false; z.ver += 1; z.owner_ = me; z.goal = z.position; z.think = 0.0; poses.erase(z.nid)
	var f: Array = z.facts()
	known["b:" + z.nid] = hash(f); tell(["own", z.nid, me, z.ver, z.position, z.rotation.y, f])
func hand_over(z: Beast, id: int) -> void:
	if z.far or z == main.mount or main.grab.get("by") == z: return
	z.ver += 1; z.owner_ = id; z.far = true; known.erase("b:" + z.nid)
	tell(["own", z.nid, id, z.ver, z.position, z.rotation.y, z.facts()])
func owned(n: String, who: int, ver: int, p: Vector3, yaw: float, f: Array) -> void:
	put_beast(n, who, ver, p, yaw, f)
	var z := find_beast(n)
	if z and z.far and main.mount == z: main.climb_down()
	if z and z.far and main.grab.get("by") == z: main.grab = {}
	if z and not z.far: z.goal = z.position; z.think = 0.0
func yours(z: Beast) -> bool: # may you tell this one what to do?
	return not on or not z.tame or not z.far
func share_out() -> void: # every beast to whoever is nearest
	var p: Vector3 = main.player.position
	for z in main.herd.all.duplicate():
		if z.far: continue
		var d: float = z.position.distance_to(p)
		if z is Wild and z.id != "" and not z.kept_() and d > 190 and clear_of(z.position, 190) and not main.herd.nests.values().any(func(l): return z in l):
			main.herd.let_go(z); main.herd.all.erase(z); z.queue_free(); continue
		if z.tame or z == main.mount or z.still > 0 or z.mood == "angry" and d < 30 or main.grab.get("by") == z: continue
		var best := d - 8.0
		var to := 0
		for f in friends.values(): if f.alive and f.position.distance_to(z.position) < best: best = f.position.distance_to(z.position); to = f.id
		if to != 0 and best < 90: hand_over(z, to)
	var de: Demon = main.demon
	if de.alive and not de.far and de.dying <= 0:
		for f in friends.values(): if f.alive and f.position.distance_to(de.position) + 12 < de.position.distance_to(p): give_demon(f.id); break
func tell_poses() -> void:
	var l := []
	for z in main.herd.all:
		if z.far or not z.alive or not z.visible or clear_of(z.position, 105): continue
		var r: PackedFloat32Array = z.pose()
		var h := hash([(z.position as Vector3).snapped(Vector3.ONE * 0.02), snappedf(z.rotation.y, 0.03)])
		if known.get("o:" + z.nid) == h and int(t * 10) % 10 != 0: continue
		known["o:" + z.nid] = h
		l.append([z.nid, z.position, z.rotation.y, r])
		if l.size() == 6: tell(["pose", l], false); l = []
	if l: tell(["pose", l], false)
func puppet(z: Beast, dt: float) -> void: # move it the way its owner says
	var q: Array = poses.get(z.nid, [])
	var d: float = z.position.distance_to(main.player.position)
	z.t += dt; z.flash -= dt; z.visible = z.alive and d < 105 and not z.jarred
	if not q or not z.alive: return
	var k := 1.0 - exp(-dt * 11.0)
	z.position = z.position.lerp(q[0], k) if z.position.distance_to(q[0]) < 8.0 else q[0]
	z.rotation.y = lerp_angle(z.rotation.y, q[1], k); z.put_pose(q[2], k)
	if z == main.mount: return
	for f in friends.values(): if f.mount == z.nid: f.seat = z
	z.body.scale = (Vector3.ONE * 0.8 if z.kind == "fairy" else Vector3.ONE) * (1.0 + maxf(z.flash, 0) * 0.5) if z.flash > 0 or z.body.scale.x > 1.01 else z.body.scale
func dead(id: String, day: int) -> void: if on and not quiet: tell(["dead", id, day])
func put_demon(from: int, m: Array) -> void: # there is only ever one
	var de: Demon = main.demon
	if m[1] and de.alive and not de.far and me < from: return
	if m[1] and (not de.alive or not de.far): de.rise(m[2]); de.far = true
	if not de.far: return
	de.goal_ = [m[2], m[3]]; de.hp = m[4]; de.owner_ = from
	if m[5] and de.dying <= 0: de.dying = 1.4
	if not m[1]: de.alive = false; de.visible = false; de.far = false; de.next = 60
func take_demon() -> void: main.demon.far = false; known["demon"] = true; tell(["demon", true, main.demon.position, main.demon.rotation.y, main.demon.hp, false])
func give_demon(id: int) -> void: tell(["take"], true, id)

# ---------- spells, sparks and sounds of others ----------
func spark(p: Vector3, c: Color, n: int, v: float, tex: String, size: float) -> void:
	if on and not quiet and fxs.size() < 40: fxs.append([p, c, mini(n, 24), v, tex, size])
func sound(n: String, db: float, pitch: float, from: Vector3) -> void:
	if not on or quiet or heard > 6 or not n in LOUD or not main.player: return
	heard += 1; fxs.append([from if from != Vector3.INF else main.player.position, n, db, pitch])
func play_fx(l: Array) -> void:
	var p: Vector3 = main.player.position
	for q in l:
		if (q[0] as Vector3).distance_to(p) > 120: continue
		if q[1] is String:
			if q[1] in LOUD: Kit.sfx(q[1], q[2], q[3], q[0], p)
		elif main.magic.bits.size() < 500: main.magic.burst(q[0], q[1], clampi(q[2], 0, 24), q[3], q[4] if q[4] in ["spark", "drop", "smoke", "flame", "leaf"] else "spark", q[5])
func put_bolt(m: Array) -> void:
	var n: Node3D
	match m[3]:
		"shot": var g := Geo.new(); Craft.dart(g, m[4]); n = Kit.show_mesh(g.mesh(), main.magic)
		"flask": n = Kit.sprite("i_" + m[4], 0.34, 0.2); main.magic.add_child(n)
		"quill": var g := Geo.new(); g.tube("teeth", [Vector3(0, 0, 0.18), Vector3(0, 0, -0.26)], [0.026, 0.002], 4, 1, Color(0.75, 0.25, 0.22)); n = Kit.show_mesh(g.mesh({"glow": 0.4}), main.magic)
		_: n = Kit.sprite("flame" if m[3] == "fire" else "spark", 0.55 if m[3] == "fire" else 1.1, 1.0); main.magic.add_child(n)
	n.global_position = m[1]
	bolts.append({"n": n, "v": m[2], "k": m[3], "t": 4.0 if m[3] in ["shot", "flask"] else 1.6})
func move_bolts(dt: float) -> void: # only to look at. Whoever threw it knows what it hit
	for b in bolts.duplicate():
		b.t -= dt
		if not is_instance_valid(b.n): bolts.erase(b); continue
		var from: Vector3 = b.n.global_position
		if b.k == "flask": b.v.y -= 11 * dt
		elif b.k == "shot": b.v.y -= 6.5 * dt
		var to: Vector3 = from + b.v * dt
		if b.k in ["shot", "quill"] and b.v.length() > 1: b.n.global_basis = Basis.looking_at(b.v.normalized(), Vector3.UP if absf(b.v.normalized().y) < 0.98 else Vector3.RIGHT)
		b.n.global_position = to
		if b.t <= 0 or main.ray(from, to, 1 | 2 | 4) or to.distance_to(main.player.position + Vector3(0, 1, 0)) < 0.7 and b.t < 3.8: b.n.queue_free(); bolts.erase(b)
func move_held(dt: float) -> void: # what somebody else is floating about
	for f in friends.values():
		if not f.held: continue
		var n: Node3D
		if f.held[0] is String:
			for q in main.build.things: if q.get("nid", "") == f.held[0]: n = q.node; break
		else:
			var d := prop_of(f.held[0])
			if d and d.gone < 0: n = d.node; d.busy = true; held_by[d.i] = f.id
		if n: n.global_position = n.global_position.lerp(f.held[1], 1.0 - exp(-dt * 12)); n.rotation.y = f.held[2]
func put_ghost(n: String, kind: String, geo: Array, xf: Transform3D, secs: float, opts: Dictionary) -> void:
	var a: Arts = main.arts
	var q := {}
	if geo: q = a.stand_from(kind, geo, xf, secs)
	else:
		var o := xf.origin
		var node: Node3D
		match kind:
			"whirl": node = a.whirl(o)
			"spores": node = a.puff_(o)
			"rain": node = a.cloud(o)
			"orb": node = Kit.sprite("spark", 0.4, 1.0); node.material_override = Kit.mat("spark", {"bill": 1.0, "glow": 1.0, "tint": Color(1.0, 0.92, 0.6)}); a.add_child(node); node.global_position = o
			"snare": node = a.snare_ring(o, true)
			"decoy": node = Friend.stand_in(main, friends.values().filter(func(f): return n.begins_with("%d-" % f.id)).front()); node.global_transform = xf
			"bolt": return # lightning comes with its own noise and sparks
			_: return
		q = {"kind": kind, "n": node, "t": secs}; a.temps.append(q)
	q.merge(opts); q.far = true; q.nid = n; ghosts[n] = q
func temp_gone(q: Dictionary) -> void: if on and q.get("shared", false): tell(["notemp", q.nid])
func fade_ghost(n: String) -> void:
	if not ghosts.has(n): return
	var q: Dictionary = ghosts[n]
	ghosts.erase(n); main.arts.temps.erase(q)
	if is_instance_valid(q.n): q.n.queue_free()
func lamps() -> Array:
	var out := []
	for f in friends.values(): if f.glow and f.visible: out.append([f.head_at() + Vector3(0.6, 0.3, 0), Color(0.95, 0.85, 0.55), 12.0])
	for b in bolts: if is_instance_valid(b.n) and b.k in ["fire", "sun"]: out.append([b.n.global_position, Color(1.4, 0.7, 0.3), 10.0])
	for k in ghosts: if ghosts[k].kind == "orb": out.append([ghosts[k].n.global_position, Color(0.95, 0.85, 0.55), 12.0])
	return out

# ---------- E on a friend ----------
func seek(c: Vector3, f: Vector3) -> Dictionary:
	for q in friends.values():
		var to: Vector3 = q.mid() - c
		if to.length() > 3.6 or to.dot(f) <= 0 or to.cross(f).length() > 0.7: continue
		if not q.alive: return {"what": "friend", "d": q, "say": "Help %s up" % q.called}
		var k: String = main.hand
		return {"what": "friend", "d": q, "say": "Give %s: %s" % [q.called, Kit.ITEMS[k][0].to_lower()] if k != "" else "Wave at " + q.called}
	return {}
func use(q: Friend) -> void:
	if not is_instance_valid(q): return
	if not q.alive: tell(["up"], true, q.id); Kit.sfx("twinkle", -2); main.magic.burst(q.mid(), Color(1, 0.8, 0.5), 16, 2.5); return
	var k: String = main.hand
	if k != "" and main.count(k) > 0:
		main.player.jab = 1.0
		var n: int = mini(10 if Input.is_key_pressed(KEY_SHIFT) and not main.robot else 1, main.count(k))
		main.give(k, -n, false); tell(["gift", k, n], true, q.id); main.say("You gave %s %s" % [q.called, Kit.ITEMS[k][0].to_lower()]); Kit.sfx("pick", -4)
	else: main.wave()
