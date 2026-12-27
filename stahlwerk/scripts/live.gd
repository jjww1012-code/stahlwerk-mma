class_name Live extends Node
## Gemeinsame Welt im Mehrspieler: jedes Spiel steuert die Leute und Wagen, die es selbst erzeugt hat, und schickt sie live an die anderen.
## Fremde Figuren sind Puppen (Meta "fern"). Wer eine Puppe trifft, meldet den Treffer an das Spiel, dem sie gehoert.
static var flug: Node = null    # Luft oder Glider des eigenen Spielers
static var bahn: Node = null    # Merkur-Bergbahn
var N: Node
var fig := {}                   # "besitzer:nr" -> {id, nr, art, n, h, e, t, rag, act}
var mein := {}                  # nr -> eigener Knoten
var wl: Array = []              # fremde Wagen (Traffic.Car)
var weg := {}                   # geklaute fremde Wagen, kurz nicht neu anlegen
var echo := false               # gerade wird eine fremde Meldung ausgefuehrt
var nr := 0
var _t := 0.0
var _w: Node = null             # Strasse, zu der die Puppen gehoeren
func an() -> bool: return N.on and not N.ded and N.peers.size() > 0 and G.playing and is_instance_valid(G.player)
func ich() -> int: return N.multiplayer.get_unique_id()
func jetzt() -> float: return Time.get_ticks_msec() * .001
func str_() -> Street: var s = G.main.street if G.main else null; return s if is_instance_valid(s) else null
# ---------------------------------------------------------------- senden
func _nr(n: Object) -> int:
	if not n.has_meta("lnr"): nr += 1; n.set_meta("lnr", nr); mein[nr] = n
	return n.get_meta("lnr")
func _mensch(k, h: Human, seed_: int) -> Array:
	var rag := false; var p := h.global_position; var S := str_(); var y := h.global_rotation.y
	if h.ragdoll and S and S.V.has(h.get_instance_id()):
		var r = S.V[h.get_instance_id()].rag
		if is_instance_valid(r): rag = true; p = r.pelvis()
	return [k, 0, p, y, seed_, h.base, h.base_sp, h.act, h.act_sp, h.act_up, rag]
func _liste() -> Array:
	var L := []; var T = G.main.traffic; var S := str_()
	if is_instance_valid(T):
		for h in T.peds: if is_instance_valid(h) and h.ready_ and h.has_meta("look"): L.append(_mensch(_nr(h), h, h.get_meta("look")))
		for c in T.cars: if is_instance_valid(c): L.append([_nr(c), 1, c.global_position, c.global_basis.get_rotation_quaternion(), c.kind, c.get_meta("col", Color.GRAY), c.v])
	if S:
		for o in S.V.values(): if o.npc and o.s != "" and is_instance_valid(o.h) and o.h.ready_ and not o.h.has_meta("fern"): L.append(_mensch((o.h.get_parent() as Npc).nm, o.h, 0))
	var F: Array = get_tree().get_nodes_in_group("veh"); if is_instance_valid(G.main.police): F = F + G.main.police.units
	for v in F: if is_instance_valid(v) and v is Vehicle and v.netp == null and v != G.player.veh and v.is_inside_tree(): L.append([_nr(v), 2, v.global_position, v.yaw, v.kind, v.col, v.v, v.steer, v.whl, v.global_basis.get_euler().x])
	return L
func _senden() -> void:
	for k in mein.keys(): if not is_instance_valid(mein[k]): mein.erase(k)
	var L := _liste(); var reg: String = G.world.region
	for id in N.peers:
		var q: Dictionary = N.peers[id]; if not q.has("p") or q.reg != reg: continue
		var M := L.filter(func(e): return (e[2] as Vector3).distance_to(q.p) < (150.0 if e[1] == 0 else 340.0))
		for i in range(0, M.size(), 6): N._welt.rpc_id(id, reg, M.slice(i, i + 6)) # kleine Pakete, damit unterwegs nichts verloren geht
## Meldung an alle: Schuss, Blut, Knall ...
func ev(k: String, a: Array) -> void: if not echo and an(): N._ev.rpc(k, a)
func zu(id: int, k: String, a: Array) -> void: if N.peers.has(id): N._ev.rpc_id(id, k, a)
## Kennung einer Figur, die auf jedem Rechner dieselbe meint
func ref(h: Human) -> Array:
	if h.has_meta("fern"): var F = fig.get(h.get_meta("fern")); return [F.id, F.nr] if F else []
	if h.get_parent() is Npc: return [ich(), (h.get_parent() as Npc).nm]
	return [ich(), _nr(h)]
func _npc(nm: String, p: Vector3) -> Npc:
	var b: Npc = null; var bd := INF
	for n in get_tree().get_nodes_in_group("npc"): if n is Npc and n.nm == nm and n.global_position.distance_to(p) < bd: bd = n.global_position.distance_to(p); b = n
	return b
func finde(r: Array) -> Human:
	if r.size() < 2: return null
	var n = null
	if int(r[0]) == ich() and not r[1] is String: n = mein.get(int(r[1]))
	else:
		var F = fig.get("%d:%s" % [r[0], r[1]])
		if F: n = F.h
		elif r[1] is String: var x := _npc(r[1], G.player.global_position); n = x.hum if x else null
	return n if is_instance_valid(n) and n is Human and n.ready_ and n.sk else null
## Treffer auf eine Puppe: der Besitzer rechnet, hier nur das Zucken. true = erledigt
func treffer(h: Human, z: String, b: String, d: float, f: Vector3, art: String) -> bool:
	if not h.has_meta("fern"): return false
	var F = fig.get(h.get_meta("fern")); if not F: return true
	var l := h.global_basis.inverse() * f; h.flinch = Vector3(l.z, 0, -l.x) * clampf(d / 28.0, .15, .8); zu(F.id, "treffer", [F.nr, z, b, d, f, art]); return true
func leute(c: Vector3, r := 120.0) -> Array:
	var o := []
	for F in fig.values(): if F.art == 0 and not F.nr is String and is_instance_valid(F.h) and F.h.global_position.distance_to(c) < r: o.append(F.h)
	return o
func zahl(a: int) -> int: return 0 if fig.is_empty() else fig.values().filter(func(F): return F.art == a).size()
func geklaut(c: Node) -> void:
	if not c.has_meta("fern"): return
	var k: String = c.get_meta("fern"); var F = fig.get(k); if not F: return
	weg[k] = jetzt() + 3.0; fig.erase(k); wl.erase(c); zu(F.id, "wagenweg", [F.nr])
# ---------------------------------------------------------------- empfangen
func nimm(id: int, reg: String, L: Array) -> void:
	if not an() or not G.world or reg != G.world.region or not is_instance_valid(G.main.traffic): return
	var t := jetzt()
	for e in L:
		var k := "%d:%s" % [id, e[0]]; var F = fig.get(k)
		if weg.has(k): if weg[k] > t: continue
		if F == null: F = _neu(id, k, e); if F == null: continue
		F.e = e; F.t = t
func _neu(id: int, k: String, e: Array):
	var F := {"id": id, "nr": e[0], "art": e[1], "n": null, "h": null, "e": e, "t": jetzt(), "rag": null, "act": ""}; var T: Traffic = G.main.traffic
	match int(e[1]):
		0:
			if e[0] is String:
				var n := _npc(e[0], e[2]); if not n or not n.hum or not n.hum.ready_ or n.hum.has_meta("fern"): return null
				var S := str_(); if S: var o := S.st(n.hum); if o.s != "": return null
				F.n = n; F.h = n.hum; F.home = n.global_position; F.lay = n.collision_layer; n.set_process(false); n.collision_layer = 0
			else:
				var h := Human.new(); T.add_child(h); h.global_position = e[2]; h.setup(Looks.rnd(int(e[4]), "npc"), {"layers": 6, "expr": false}); h._fist(.3); F.n = h; F.h = h
			F.h.set_meta("fern", k)
		1:
			var c := Traffic.Car.new(); c.kind = str(e[4]); if c.kind not in ["hatch", "sedan", "van"]: return null
			c.collision_layer = 16; c.collision_mask = 0; c.sync_to_physics = false; c.set_meta("col", e[5]); c.m = VModel.car(c.kind, e[5], false); c.add_child(c.m); var cs := CollisionShape3D.new(); var b := BoxShape3D.new(); b.size = Vector3(1.8, 1.2, 4.2); cs.shape = b; cs.position.y = .8; c.add_child(cs); T.add_child(c); c.global_transform = Transform3D(Basis(e[3] as Quaternion), e[2])
			for m in c.m.find_children("*", "MeshInstance3D", true, false): m.visibility_range_end = 340
			if G.hr() < 7 or G.hr() > 19: c.m.get_node("shell").material_override.set_shader_parameter("lights", 1.0)
			c.set_meta("fern", k); c.set_meta("bump", func(o, w: Vector3): Sfx.at("horn", c.global_position); zu(id, "rempler", [e[0], w]); if o and o == G.player.veh and w.length() > 9: G.main.wanted(1)); F.n = c; wl.append(c)
		2:
			if not Vehicle.SP.has(str(e[4])): return null
			var v := Vehicle.make(e[4], e[5], e[2], e[3]); v.tmp = true; v.netp = _vd(e); T.add_child(v); F.n = v
	fig[k] = F; return F
func _vd(e: Array) -> Dictionary: return {"p": e[2], "y": e[3], "v": e[6], "s": e[7], "w": e[8], "x": e[9]}
func _frei(k: String) -> void:
	var F: Dictionary = fig[k]; fig.erase(k); if not is_instance_valid(F.n): return
	if F.nr is String:
		var n: Npc = F.n; var h: Human = F.h; if is_instance_valid(F.rag): F.rag.stop()
		h.remove_meta("fern"); h.position = Vector3.ZERO; h.rotation = Vector3.ZERO; n.global_position = F.home; n.collision_layer = F.lay; n.set_process(true); h.play(n.clip)
	else:
		if F.art == 1: wl.erase(F.n)
		F.n.queue_free()
func leer() -> void:
	for k in fig.keys(): _frei(k)
	fig = {}; mein = {}; wl = []; weg = {}
func _process(dt: float) -> void:
	if N.ded: return
	if mit.size() and G.playing and is_instance_valid(G.player): _mit()
	var S := str_() if G.playing else null
	if S != _w: fig = {}; mein = {}; wl = []; weg = {}; _w = S
	if not an() or not S:
		if fig.size(): leer()
		return
	_t -= dt; if _t <= 0: _t = .1; _senden()
	var t := jetzt(); var pp := G.player.global_position; var vh: Vehicle = G.player.veh as Vehicle if G.player.veh is Vehicle else null
	for k in fig.keys():
		var F: Dictionary = fig[k]
		if t - F.t > .8 or not is_instance_valid(F.n) or not N.peers.has(F.id): _frei(k); continue
		match int(F.art):
			0: _puppe(F, dt, S); if vh and vh.velocity.length() > 1.0 and not F.h.ragdoll and pp.distance_to(F.h.global_position) < 4 and t > F.get("cd", 0.0) and Traffic._beruehrt(vh, F.h.global_position): F.cd = t + .8; _anfahren(vh, F.h)
			1:
				var c: Traffic.Car = F.n; var q: Quaternion = F.e[3]; c.v = F.e[6]; var z: Vector3 = F.e[2] + q * Vector3.BACK * c.v * minf(t - F.t, .3)
				if c.global_position.distance_to(z) > 12: c.global_position = z
				c.global_transform = Transform3D(Basis(c.global_basis.get_rotation_quaternion().slerp(q, minf(1, dt * 9))), c.global_position.lerp(z, minf(1, dt * 10))); for i in 4: (c.m.get_node("w%d/s" % i) as Node3D).rotation.x += c.v / .32 * dt
			2: F.n.netp = _vd(F.e)
func _anfahren(vh: Vehicle, h: Human) -> void:
	var pv := vh.velocity; var tp := pv.length(); var hart := tp > 4.5; Sfx.at("hit2" if hart else "block", h.global_position, 2 if hart else -6); if hart: vh.v *= .9; G.main.wanted(1)
	treffer(h, "rumpf" if hart else "bein", "chest", clampf((tp - 3.0) * 6.5, 2, 130), pv.normalized(), "auto" if hart else "schubs")
func _puppe(F: Dictionary, dt: float, S: Street) -> void:
	var h: Human = F.h; if not is_instance_valid(h) or not h.ready_: return
	var e: Array = F.e; h.flinch = h.flinch.lerp(Vector3.ZERO, minf(1, dt * 7)); var p: Vector3 = e[2]
	if e[10]:
		if not h.ragdoll: h.ik.clear(); h.act = ""; F.rag = Ragdoll.start(h, (p - h.global_position - Vector3(0, .9, 0)).limit_length(1.0) * 3.0, "chest", F.get("stoss", Vector3.ZERO)); Sfx.at("fall", h.global_position, -4); h.expr(0, 1.0)
		if is_instance_valid(F.rag):
			var d: Vector3 = p - F.rag.pelvis(); if d.length() > .12: for b in F.rag.rb.values(): b.linear_velocity = b.linear_velocity.lerp(d * 5.0, minf(1, dt * 6))
		return
	if h.ragdoll:
		if is_instance_valid(F.rag): F.rag.stop()
		F.rag = null; S._setz(h, p); h.global_rotation = Vector3(0, e[3], 0); h.expr(0, 0.0)
	S._setz(h, p if h.global_position.distance_to(p) > 5 else h.global_position.lerp(p, minf(1, dt * 10))); h.global_rotation = Vector3(0, lerp_angle(h.global_rotation.y, e[3], minf(1, dt * 10)), 0); _anim(F, h, e[5], e[6], e[7], e[8], e[9])
func _anim(F: Dictionary, h: Human, base: String, sp: float, act: String, asp: float, up: bool) -> void:
	var C: Dictionary = Human.data().clips
	if C.has(base): h.play(base, sp)
	if act != F.act:
		F.act = act; if act != "" and C.has(act): h.do(act, asp, up)
# ---------------------------------------------------------------- Meldungen
func hoere(id: int, k: String, a: Array) -> void:
	if not an() or not N.peers.has(id): return
	var S := str_(); if not S or N.peers[id].get("reg", "") != G.world.region: return
	var pp := G.player.global_position; echo = true
	match k:
		"schuss":
			if Street.W.has(a[0]) and pp.distance_to(a[1]) < 700:
				S.blitz(a[1]); Sfx.at("gun", a[1], 6, {"pistole": 1.15, "flinte": .62, "gewehr": .95}.get(a[0], 1.0)); Sfx.at("hit2", a[1], 0, .8); S.alarm(a[1], 55); var q: Dictionary = N.peers[id]; q.kick = 1.0
		"spur":
			if pp.distance_to(a[0]) < 500: S._spur(a[0], a[1]); if a[2]: var f: Vector3 = (a[1] - a[0]).normalized(); var r := S._wall(a[1] - f * .5, f, 1.0); if r.size() and not r.collider is Vehicle: S._loch(r, f)
		"blut": if pp.distance_to(a[0]) < 160: S._blut(a[0], a[1], a[2])
		"lache": if pp.distance_to(a[0]) < 160: S._lache(a[0])
		"wunde":
			var h := finde(a[0]); if h and h.B.idx.has(a[1]): S._wunde(h, a[1], h.bone(a[1]) * (a[2] as Vector3), a[3], a[4])
		"laut":
			var h := finde(a[0]); if h: S.laut(h, a[1])
		"ton": if pp.distance_to(a[1]) < 200: Sfx.at(a[0], a[1], a[2], a[3])
		"schlag": N.peers[id].swing = 0.0
		"boom": if pp.distance_to(a[0]) < 3000: Luft.boom(a[0], a[1], false); S.alarm(a[0], 70)
		"treffer":
			var h: Human = null
			if a[0] is String: var n := _npc(a[0], N.peers[id].get("p", pp)); h = n.hum if n else null
			else: var n = mein.get(int(a[0])); h = n if is_instance_valid(n) and n is Human else null
			if h and h.ready_ and not h.has_meta("fern"): echo = false; S.von = id; S.wound(h, a[1], a[2], clampf(a[3], 0, 200), a[4], a[5]); S.von = 0
		"autsch": S._autsch(null, a[0])
		"mast":
			for c in G.world.chunks.values():
				if not is_instance_valid(c.nn) or not c.nn.has_meta("masten"): continue
				for ma in c.nn.get_meta("masten"): if (ma.p as Vector3).distance_to(a[0]) < .4: Props.umfahren(ma, a[1])
		"gesucht": G.main.wanted(1)
		"rempler": var c = mein.get(int(a[0])); if is_instance_valid(c) and c.has_meta("bump"): c.get_meta("bump").call(self, a[1])
		"wagenweg": var c = mein.get(int(a[0])); if is_instance_valid(c) and c is Traffic.Car: G.main.traffic.cars.erase(c); c.queue_free()
	echo = false
# ---------------------------------------------------------------- Mitfahren
static var mit := {}            # {id, s}: bei wem und auf welchem Platz man sitzt
var _yw := 0.0
static func platz(V: Vehicle, s: int) -> Vector3:
	if V.S.bike: return Vector3(0, .10, -.82)
	return Vector3(-.40 if s % 2 == 1 else .40, -.10, -.24 if s == 1 else -1.02)
func wagen_von(id: int) -> Vehicle:
	var v = G.player.veh if id == ich() else N.peers[id].get("veh") if N.peers.has(id) else null
	return v if is_instance_valid(v) and v is Vehicle else null
func einsteigen() -> bool:
	if not an(): return false
	var P := G.player; var bd := 3.8; var b := 0
	for id in N.peers: var v := wagen_von(id); if v and N.peers[id].mode == "veh" and v.global_position.distance_to(P.global_position) < bd: bd = v.global_position.distance_to(P.global_position); b = id
	if b == 0: return false
	var V := wagen_von(b); if absf(V.v) > 4: G.toast.emit("Zu schnell zum Einsteigen"); return true
	var voll = N.peers.values().filter(func(q): return q.get("mode", "") == "mit" and q.d.get("i", 0) == b).map(func(q): return q.d.s)
	for s in range(1, 2 if V.S.bike else 4):
		if s in voll: continue
		mit = {"id": b, "s": s}; _yw = V.yaw; P.mode = "mit"; P.visible = false; P.col.disabled = true; P.rotation.y = V.yaw; P.pitch = 0; P.cam.make_current(); G.ui.set_focus(""); Sfx.play("door"); G.toast.emit("Du fährst bei %s mit. F: aussteigen, mit Waffe kannst du schießen" % N.peers[b].name); return true
	G.toast.emit("Alles besetzt"); return true
func aussteigen(zwang := false) -> void:
	var P := G.player; var V := wagen_von(mit.id) if mit.size() else null; if V and absf(V.v) > 9 and not zwang: G.toast.emit("Zu schnell zum Aussteigen"); return
	var p := P.global_position; if V: p = V.global_position + V.global_basis.x * (-1.7 if int(mit.s) % 2 == 1 else 1.7)
	mit = {}; P.leave(Vector3(p.x, maxf(p.y, G.world.height(p.x, p.z)) + .35, p.z)); Sfx.play("door")
func _mit() -> void:
	var P := G.player; if P.mode != "mit": mit = {}; return
	if not an() or not N.peers.has(mit.id) or N.peers[mit.id].mode != "veh" or not wagen_von(mit.id): aussteigen(true); return
	var V := wagen_von(mit.id); P.rotation.y += wrapf(V.yaw - _yw, -PI, PI); _yw = V.yaw; P.global_position = V.global_position
	var e: Vector3 = Vector3(0, 1.62, -.62) if V.S.bike else Vector3(-.38 if int(mit.s) % 2 == 1 else .38, V.S.eye.y, V.S.eye.z - (0.0 if int(mit.s) == 1 else .80)); P.cam.global_transform = Transform3D(Basis(Vector3.UP, P.rotation.y + PI) * Basis(Vector3.RIGHT, P.pitch), V.global_transform * V.body.transform * e); P.cam.fov = lerpf(P.cam.fov, 80.0, .1)
# ---------------------------------------------------------------- Mitspieler
## was der eigene Spieler gerade tut: [modus, ort, richtung, tempo, art, farbe, dazu]
func figur() -> Array:
	var P := G.player; var F = G.main.fight_n; var md: String = P.mode; var p := P.global_position; var y := P.rotation.y; var v: float = P.spd; var kd := ""; var c := Color.WHITE; var d := {}; var h: Human = P.hum; var T = G.main.traffic; var S := str_()
	if F and is_instance_valid(F) and F.me and F.me.h: md = "fight"; h = F.me.h; p = h.global_position; y = h.global_rotation.y; v = 0
	elif md == "veh" and P.veh: var V: Vehicle = P.veh; return [md, V.global_position, V.yaw, V.v, V.kind, V.col, {"p": V.global_position, "y": V.yaw, "v": V.v, "s": V.steer, "w": V.whl, "x": V.global_basis.get_euler().x}]
	elif md == "mit" and mit.size(): return [md, p, y, 0.0, "", c, {"i": mit.id, "s": mit.s, "n": P.pitch, "w": S.cur if S and S.W[S.cur].has("mag") else "", "z": S.aim if S else 0.0}]
	elif md == "para" and is_instance_valid(flug):
		kd = flug.kind; var b: Node3D = flug.body if flug is Luft else flug; return [md, flug.global_position, y, 0.0, kd, c, {"q": b.global_basis.get_rotation_quaternion(), "a": not flug.get("over") if flug is Luft else true, "k": flug.get("auf") if flug is Glider else 0.0, "h": flug.home if flug is Luft else p}]
	elif is_instance_valid(bahn) and bahn.fahrt >= 0: return ["bahn", p, y, 0.0, "", c, {"i": bahn.fahrt, "o": bahn.oben}]
	elif is_instance_valid(T) and T.ride: return ["bus", p, y, 0.0, "", c, {"i": T.ride.i}]
	if is_instance_valid(h) and h.ready_: d = {"b": h.base, "s": h.base_sp, "a": h.act, "t": h.act_sp, "u": h.act_up}
	if S and md == "walk" and S.cur != "faust": d.w = S.cur; d.z = S.aim
	d.n = P.pitch; return [md, p, y, v, kd, c, d]
func raeume(q: Dictionary) -> void:
	for k in ["av", "fl", "gun"]:
		if q.get(k) and is_instance_valid(q[k]): q[k].queue_free()
		q[k] = null
	q.gk = ""
func zeig(q: Dictionary, dt: float) -> void:
	var T = G.main.traffic; var d: Dictionary = q.d; var z: Vector3 = q.p; var yw: float = q.y; var fest := false
	if q.mode == "para" and d.has("q"):
		_flug(q, dt)
		if q.k != "drone": if q.get("av") and is_instance_valid(q.av): q.av.queue_free(); q.av = null
		if q.k != "drone": return
		z = d.h
	elif q.get("fl"): if is_instance_valid(q.fl): q.fl.queue_free()
	if q.mode != "para": q.fl = null
	if q.mode == "bus":
		if not is_instance_valid(T) or not T.buses.has(d.i): if q.get("av") and is_instance_valid(q.av): q.av.visible = false; return
		if not T.buses.has(d.i): return
		var n: Node3D = T.buses[d.i].n; z = n.global_transform * Vector3(-.55, .42, 3.6); yw = n.global_rotation.y; fest = true
	elif q.mode == "bahn":
		if not is_instance_valid(bahn) or bahn.wag.size() < 2: return
		var w: Node3D = bahn.wag[clampi(int(d.i), 0, 1)]; var a := OrtBahn.auge(d.o); z = w.global_transform * (a + Vector3(1.0, -1.62, -.25 * signf(a.z))); yw = w.global_rotation.y + (0.0 if d.o else PI); fest = true
	var sitz: Vehicle = null
	if q.mode == "mit":
		sitz = wagen_von(int(d.i)); fest = true
		if not sitz:
			if q.get("av") and is_instance_valid(q.av): q.av.visible = false
			return
		z = sitz.global_transform * sitz.body.transform * platz(sitz, int(d.s)); yw = sitz.yaw
	if not q.get("av") or not is_instance_valid(q.av):
		var a: Dictionary = q.look.duplicate(true); if a.get("outfit", "fight") == "fight" and q.mode != "fight": a.outfit = "male_casualsuit03" if a.get("sex", 0.0) < .5 else "female_casualsuit01"
		var n := Node3D.new(); G.main.add_child(n); n.global_position = z; var h := Human.new(); h.name = "h"; n.add_child(h); h.setup(a, {"expr": false}); N._tag(n, q.name, 2.15); q.av = n; q.act = ""
	var n: Node3D = q.av; n.visible = true; var h: Human = n.get_node("h")
	if sitz: n.global_transform = Transform3D((sitz.global_basis * sitz.body.basis).orthonormalized(), z); if h.ready_: h.play("ride" if sitz.S.bike else "drive")
	elif fest: n.global_position = z; n.rotation = Vector3(0, yw, 0); if h.ready_: h.play("idle")
	else:
		if n.global_position.distance_to(z) > 8: n.global_position = z
		n.global_position = n.global_position.lerp(z, minf(1, dt * 11)); n.rotation = Vector3(0, lerp_angle(n.rotation.y, yw, minf(1, dt * 11)), 0)
		if h.ready_:
			if d.has("b"): _anim(q, h, d.b, d.s, d.a, d.t, d.u)
			else: h.loco(q.v if q.mode == "walk" else 0.0)
	_waffe(q, n, h, dt, "" if fest and not sitz else str(d.get("w", "")))
## Waffe in den Haenden des Mitspielers
func _waffe(q: Dictionary, n: Node3D, h: Human, dt: float, w: String) -> void:
	var S := str_(); if not S or not h.ready_: return
	if q.get("gk", "") != w:
		if q.get("gun") and is_instance_valid(q.gun): q.gun.queue_free()
		q.gun = null; q.gk = w; h.ik.clear(); h.grip.clear(); h._fist(1.0 if w != "" else .3)
		if w != "" and Street.W.has(w):
			var g := S.gripL; var mz := S.mz; var b := MB.new(); S._build(w, b); q.gl = S.gripL; S.gripL = g; S.mz = mz; q.gun = b.node(); q.gun.top_level = true; n.add_child(q.gun)
	h.ik.clear(); if not q.get("gun"): return
	var bat := w == "bat"; var eye := h.bpos("head") + Vector3(0, .06, 0); var bs := Basis(Vector3.UP, float(q.y) + PI) * Basis(Vector3.RIGHT, float(q.d.get("n", 0.0))); var o: Vector3; var gb := Basis(); q.kick = lerpf(q.get("kick", 0.0), 0.0, minf(1, dt * 12))
	if bat:
		var s: float = q.get("swing", -1.0); o = Vector3(.24, -.30, -.40); var e := Vector3(.35, .55, -.15)
		if s >= 0:
			s += dt / .42; q.swing = s if s < 1 else -1.0; var u := smoothstep(.1, .6, s) * (1.0 - smoothstep(.75, 1.0, s)); o = o.lerp(Vector3(-.26, -.26, -.38), u); e = e.lerp(Vector3(-1.5, -.1, 0), u)
		gb = Basis(Vector3.UP, -e.x) * Basis(Vector3.RIGHT, e.y) * Basis(Vector3.BACK, e.z)
	else:
		var pi_ := w == "pistole"; o = (Vector3(.17, -.20, -.44) if pi_ else Vector3(.115, -.20, -.23)).lerp(Vector3(0, -.086, -.42 if pi_ else -.25), float(q.d.get("z", 0.0))) + Vector3(0, 0, q.kick * .05); gb = Basis(Vector3.RIGHT, q.kick * .13)
	var M := Transform3D(bs * gb, eye + bs * o); q.gun.global_transform = M; var B := M.basis; var fr := B * (Vector3(0, -1, 0) if bat else Vector3(0, -.12, -1)); var pr := B * Vector3(-1, 0, 0); var fl: Vector3 = B * (Vector3(0, -1, 0) if bat else Vector3(.15, -.25, -1) if w == "pistole" else Vector3(.55, .25, -.8)); var pl := B * (Vector3(1, 0, 0) if w in ["bat", "pistole"] else Vector3(-.1, 1, .1))
	h.ik.append(["handR", M * Vector3(0, 0.0 if bat else -.020, -.04 if bat else .020) - fr.normalized() * .078 - pr * .030, 1.0]); h.ik.append(["handL", M * (q.gl as Vector3) - fl.normalized() * .078 - pl.normalized() * .030, 1.0]); h.grip = {"handR": [fr, pr], "handL": [fl, pl]}
func _flug(q: Dictionary, dt: float) -> void:
	var d: Dictionary = q.d; var x = q.get("fl")
	if x and (not is_instance_valid(x) or x.kind != q.k): if is_instance_valid(x): x.queue_free()
	if not x or not is_instance_valid(x) or x.kind != q.k:
		if q.k in ["plane", "heli", "drone"]: x = Luft.new(); x.kind = q.k; G.main.add_child(x); x.puppe()
		else: x = Glider.new(); x.kind = q.k; G.main.add_child(x); x.puppe(q.look)
		x.global_position = q.p; N._tag(x, q.name, 3.0 if q.k != "drone" else .7); q.fl = x
	x.visible = d.a; if x.global_position.distance_to(q.p) > 60: x.global_position = q.p
	x.global_position = x.global_position.lerp(q.p, minf(1, dt * 9)); x.global_basis = Basis(x.global_basis.get_rotation_quaternion().slerp(d.q, minf(1, dt * 9))); if x is Glider: x.zeig_schirm(d.k)
