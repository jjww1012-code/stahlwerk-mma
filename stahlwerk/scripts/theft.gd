class_name Theft extends Node
## Autos klauen: geparkte knacken (F halten) oder den Fahrer rausziehen
static func kind_of(key: int) -> String: return "van" if key == 23 else ["hatch", "sedan", "hatch"][key % 3]
var prog := 0.0
var cur: Dictionary = {}
var stolen: Array = []
var _t := 0.0
var alarm: Vehicle
var alarm_t := 0.0
func _process(dt: float) -> void:
	var p := G.player
	if not G.playing or not is_instance_valid(p): return
	_dt -= dt
	if _dt <= 0: _dt = .2; _near_cars(p.global_position)
	_t -= dt
	if _t <= 0: _t = .15; cur = _find(p) if p.mode == "walk" and not G.main.busy else {}; _tidy(p)
	if alarm_t > 0:
		alarm_t -= dt
		if is_instance_valid(alarm):
			var on := fmod(alarm_t, .7) > .35
			if on != alarm.lights and not alarm.drv: alarm.lights = on
			if fmod(alarm_t, .7) < dt: Sfx.at("horn", alarm.global_position, -2)
	if cur.is_empty() or cur.has("car") or p.mode != "walk": prog = 0; return
	if Input.is_action_pressed("veh") and Input.mouse_mode == Input.MOUSE_MODE_CAPTURED and not p.near_veh():
		prog += dt / 2.4; G.ui.info("Schloss knacken  %d %%" % int(minf(prog, 1.0) * 100))
		if prog >= 1.0: prog = 0; G.ui.info(""); _parked(p)
	elif prog > 0: prog = 0; G.ui.info("")
## Geparkte Autos in der Naehe bekommen das genaue Modell, weiter weg reicht das einfache
const NEAR := 46.0
const MAXN := 16
var _dt := 0.0
var fine: Array = []
var _tpl := {}
func _hide_low(a: Dictionary, off: bool) -> void:
	if not is_instance_valid(a.mi): return
	var t: Transform3D = a.t
	a.mi.multimesh.set_instance_transform(a.i, Transform3D(Basis.from_scale(Vector3.ONE * .0001), t.origin - Vector3(0, 50, 0)) if off else t)
func _near_cars(o: Vector3) -> void:
	for i in range(fine.size() - 1, -1, -1):
		var f: Dictionary = fine[i]
		if not is_instance_valid(f.n): fine.remove_at(i); continue
		if f.a.gone or (f.a.t as Transform3D).origin.distance_to(o) > NEAR + 8.0:
			if not f.a.gone: _hide_low(f.a, false)
			f.a.erase("fine"); f.n.queue_free(); fine.remove_at(i)
	if fine.size() >= MAXN: return
	var best := {}; var bd := NEAR; var par: Node3D = null
	for k in G.world.chunks:
		var q = G.world.chunks[k]
		if not q.near or not is_instance_valid(q.nn) or not q.nn.has_meta("cars"): continue
		if absf(o.x - (k.x + .5) * 512.0) > 256.0 + NEAR or absf(o.z - (k.y + .5) * 512.0) > 256.0 + NEAR: continue
		for a: Dictionary in q.nn.get_meta("cars"):
			if a.gone or a.has("fine"): continue
			var d: float = (a.t as Transform3D).origin.distance_to(o)
			if d < bd: bd = d; best = a; par = q.nn
	if best.is_empty(): return
	var key: int = best.k
	if not _tpl.has(key): _tpl[key] = VModel.car(kind_of(key), Props.CARC[maxi(0, key - 20)], false)
	var m: Node3D = _tpl[key].duplicate(); m.transform = best.t; par.add_child(m); best["fine"] = true; _hide_low(best, true); fine.append({"n": m, "a": best})
func _exit_tree() -> void:
	for k in _tpl: if is_instance_valid(_tpl[k]): _tpl[k].free()
func label() -> String:
	if cur.is_empty(): return ""
	return "[F]  Fahrer rausziehen und losfahren" if cur.has("car") else "[F halten]  Auto knacken"
## F gedrueckt: fahrendes Auto sofort uebernehmen, geparktes braucht Halten (siehe _process)
func press() -> void:
	if cur.has("car"): _jack(G.player)
func _find(p: Player) -> Dictionary:
	var o := p.global_position; var best := {}; var bd := 3.1
	var tr: Traffic = G.main.traffic
	if tr:
		for c in tr.cars + Net.live.wl:
			if not is_instance_valid(c): continue
			var d: float = c.global_position.distance_to(o)
			if d < bd + .4 and c.v < 3.5: bd = d; best = {"car": c}
	for k in G.world.chunks:
		var q = G.world.chunks[k]
		if not q.near or not is_instance_valid(q.nn) or not q.nn.has_meta("cars"): continue
		if absf(o.x - (k.x + .5) * 512.0) > 262 or absf(o.z - (k.y + .5) * 512.0) > 262: continue
		for a in q.nn.get_meta("cars"):
			if a.gone: continue
			var d: float = (a.t as Transform3D).origin.distance_to(o)
			if d < bd: bd = d; best = {"park": a}
	return best
func _make(kind: String, col: Color, t: Transform3D) -> Vehicle:
	var f := t.basis.z; var v := Vehicle.make(kind, col, t.origin + Vector3(0, .15, 0), atan2(f.x, f.z)); v.stolen = true; G.main.traffic.add_child(v); stolen.append(v); return v
func _parked(p: Player) -> void:
	if not cur.has("park") or not G.main.traffic: return
	var a: Dictionary = cur.park; a.gone = true; cur = {}
	if is_instance_valid(a.mi): a.mi.multimesh.set_instance_transform(a.i, Transform3D(Basis.from_scale(Vector3.ONE * .0001), (a.t as Transform3D).origin - Vector3(0, 50, 0)))
	if is_instance_valid(a.c): a.c.disabled = true
	var v := _make(kind_of(a.k), Props.CARC[maxi(0, a.k - 20)], a.t); p.enter(v); G.S.q.cars = int(G.S.q.get("cars", 0)) + 1
	var seen := false
	for h in G.main.traffic.peds: if is_instance_valid(h) and h.global_position.distance_to(v.global_position) < 16: seen = true
	if seen or randf() < .4: alarm = v; alarm_t = 7.0; G.toast.emit("Zeugen! Jemand ruft die Polizei" if seen else "Die Alarmanlage geht los!"); _call(2.5)
	else: G.toast.emit("Sauber geknackt. Keiner hat was gemerkt.")
func _jack(p: Player) -> void:
	var c = cur.get("car"); cur = {}
	if not is_instance_valid(c) or not G.main.traffic: return
	var t: Transform3D = c.global_transform; var kind: String = c.kind; var col: Color = c.get_meta("col", Color(.3, .3, .32)); Net.live.geklaut(c); G.main.traffic.cars.erase(c); c.queue_free()
	var h := Human.new(); G.main.traffic.add_child(h); h.setup(Looks.rnd(randi_range(1, 400), "npc"), {"layers": 4, "expr": false}); h.global_transform = Transform3D(Basis(Vector3.UP, atan2(t.basis.x.x, t.basis.x.z)), t.origin + t.basis.x * 1.5); var push := t.basis.x * 3.2 + Vector3(0, 1.6, 0)
	h.built.connect(func(): if not h.ragdoll: Ragdoll.start(h, push, "chest", push))
	get_tree().create_timer(16).timeout.connect(func(): if is_instance_valid(h): h.queue_free())
	var v := _make(kind, col, t); p.enter(v); Sfx.at("hit2", t.origin); G.S.q.cars = int(G.S.q.get("cars", 0)) + 1; G.toast.emit("\"Hey! Mein Auto!\""); _call(3.5)
func _call(s: float) -> void:
	await get_tree().create_timer(s).timeout
	if G.playing and is_instance_valid(G.player): G.main.wanted(1)
## Cheat: Fahrzeug direkt vor den Spieler stellen
func give(k: String) -> void:
	var p := G.player; if p.mode != "walk": G.toast.emit("Dafür musst du draußen zu Fuß sein"); return
	var f := p.global_basis.z; var o := p.global_position + f * 3.6; var r := Roads.nearest(p.global_position, 25)
	if r.size(): o = r.pos; f = r.dir
	var v := Vehicle.make(k, G.main.VCOL.get(k, Props.CARC.pick_random()), o + Vector3(0, .5, 0), atan2(f.x, f.z)); v.tmp = true; G.main.traffic.add_child(v); stolen.append(v); G.toast.emit("%s steht vor dir, F zum Einsteigen" % v.S.n)
func _tidy(p: Player) -> void:
	for i in range(stolen.size() - 1, -1, -1):
		var v = stolen[i]
		if not is_instance_valid(v): stolen.remove_at(i)
		elif not v.drv and (v.global_position.distance_to(p.global_position) > 300 or stolen.size() > 4 and i == 0): v.queue_free(); stolen.remove_at(i)
