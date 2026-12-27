class_name Traffic extends Node3D
## Autoverkehr, Fussgaenger und die Linienbusse nach echtem Fahrplan
var cars: Array = []
var peds: Array = []
var buses := {}
var B := {}              # Fahrplan
var tick := 0.0
var maxc := 16
var maxp := 9
var rn := RandomNumberGenerator.new()
var ride = null          # Bus, in dem der Spieler sitzt
const COL := [Color(.75, .76, .78), Color(.05, .055, .06), Color(.88, .88, .87), Color(.30, .32, .35), Color(.04, .10, .28), Color(.45, .03, .03), Color(.12, .20, .14), Color(.55, .50, .42)]
class Car extends AnimatableBody3D:
	var k := ""; var dr := 1; var s := 0.0; var v := 8.0; var m: Node3D; var stop := 0.0; var sd := 0; var kind := ""; var push := Vector3.ZERO; var yawv := 0.0
	var nk: Array = []
func _ready() -> void: rn.randomize(); WorkerThreadPool.add_task(_load)
func _load() -> void:
	var p := Pack.open("res://data/bb/bus.bin"); if not p: return
	var d := {"pat": p.meta["pat"], "heads": p.meta["heads"], "p": p.v3("p"), "pi": p.i32("pi"), "sd": p.f32("sd"), "si": p.i32("si"), "tp": p.i32("tp"), "tb": p.i32("tb"), "th": p.i32("th"), "tt": p.i32("tt"), "to": p.i32("to")}; var cum := PackedFloat32Array(); cum.resize(d.p.size())
	for i in d.pi.size() - 1:
		var c := 0.0
		for j in range(d.pi[i], d.pi[i + 1]):
			if j > d.pi[i]: c += Vector2(d.p[j].x - d.p[j - 1].x, d.p[j].z - d.p[j - 1].z).length()
			cum[j] = c
	d.cum = cum; var st := {}
	for i in d.pi.size() - 1:
		var j: int = d.pi[i]; var nm: Array = d.pat[i].s
		for q in nm.size():
			while j < d.pi[i + 1] - 1 and cum[j] < d.sd[d.si[i] + q] - .1: j += 1
			var P: Vector3 = d.p[j]; var T: Vector3 = d.p[mini(j + 1, d.pi[i + 1] - 1)] - d.p[maxi(j - 1, d.pi[i])]; T.y = 0; T = T.normalized(); var key := "%s %d %d" % [nm[q], int(P.x / 8), int(P.z / 8)]; if not st.has(key): st[key] = [nm[q], P + Vector3(-T.z, 0, T.x) * 5.0]
	d.st = st.values(); set.call_deferred("B", d)
## Fahrplanzeit: laeuft in Echtzeit, fuer alle Mitspieler gleich (7 bis 20 Uhr, dann von vorn)
static func now() -> float: return 7 * 3600.0 + fmod(Net.zeit(), 13 * 3600.0)
func _process(dt: float) -> void:
	if not G.playing or not G.player: return
	var bb: bool = G.world.region == "bb"
	var pp := G.player.global_position; tick -= dt; for q in buses.values(): _busmove(q, dt)
	if ride: _ride(dt)
	if tick <= 0: tick = .5; Roads.refresh(); _spawn(pp); if bb: _bus(pp); _stopnear(pp)
	for p in peds: _ped(p, dt, pp)
var sb: StaticBody3D
## Fahrplan-Aushang an der naechsten Haltestelle
func _stopnear(pp: Vector3) -> void:
	if B.is_empty(): return
	if not sb: sb = StaticBody3D.new(); sb.collision_layer = 32; sb.collision_mask = 0; var c := CollisionShape3D.new(); var b := BoxShape3D.new(); b.size = Vector3(3, 2.4, 3); c.shape = b; sb.add_child(c); add_child(sb); sb.set_meta("act", func(): _plan(sb.get_meta("nm"), sb.global_position)); sb.set_meta("nm", ""); sb.set_meta("txt", "")
	var bd := 30.0
	for s in B.st: var d := Vector2(s[1].x - pp.x, s[1].z - pp.z).length(); if d < bd: bd = d; sb.set_meta("nm", s[0]); sb.set_meta("txt", "Fahrplan: " + s[0]); sb.global_position = Vector3(s[1].x, G.world.height(s[1].x, s[1].z) + 1.3, s[1].z)
func _plan(nm: String, p: Vector3) -> void:
	var l := []; for d in board_for(nm, p, 9): l.append(["Linie %s   %s" % [d[1], d[2]], "jetzt" if d[0] < 40 else "in %d min" % int(ceil(d[0] / 60.0)), null])
	if l.is_empty(): l.append(["In der nächsten Stunde fährt hier nichts", "", null])
	l.append(["Schließen", "", G.ui.close]); var t := int(now()); G.ui.list(nm, "Dienstagsfahrplan KVV, Buszeit %02d:%02d Uhr" % [t / 3600, t / 60 % 60], l)
func _physics_process(dt: float) -> void:
	if not G.playing or not G.player: return
	var pp := G.player.global_position; for c in cars: _drive(c, dt, pp)
# ---------------------------------------------------------------- Autos
func _spawn(pp: Vector3) -> void:
	for i in range(cars.size() - 1, -1, -1): if cars[i].global_position.distance_to(pp) > 330 or not Roads.E.has(cars[i].k): cars[i].queue_free(); cars.remove_at(i)
	for i in range(peds.size() - 1, -1, -1): if peds[i].global_position.distance_to(pp) > (95 if not peds[i].get("ragdoll") or Net.on else 60) or not Roads.E.has(peds[i].get_meta("k")): peds[i].queue_free(); peds.remove_at(i)
	if Roads.E.is_empty() or G.main.busy: return
	nt -= 1; if nt <= 0: nt = 4; _near(pp)
	for t in 5:
		if nearp.is_empty() or peds.size() + Net.live.zahl(0) >= maxp: break
		var k: String = nearp[rn.randi() % nearp.size()]; if not Roads.E.has(k): break
		var e: Dictionary = Roads.E[k]; var s = rn.randf() * e.len; var d: float = Roads.at(e, s)[0].distance_to(pp); var f = G.player.cam.global_basis.z.dot(pp - Roads.at(e, s)[0]) / maxf(d, .1); if d > (18 if f < -.2 else 45) and d < 85: _newped(k, s); break
	var ks := Roads.E.keys(); var night: bool = G.hr() < 6 or G.hr() > 22
	for t in 14:
		var k: String = ks[rn.randi() % ks.size()]; var e: Dictionary = Roads.E[k]; var s = rn.randf() * e.len; var a := Roads.at(e, s); var d: float = a[0].distance_to(pp)
		if e.drv and cars.size() + Net.live.wl.size() < (maxc if not night else 6) and d > 85 and d < 290 and e.len > 12 and absf(a[0].y - pp.y) < 90: _newcar(k, e, s)
var nt := 0
var nearp: Array = []
func _near(pp: Vector3) -> void:
	nearp.clear(); maxp = 9 if G.hr() > 6 and G.hr() < 22 else 3
	for k in Roads.E:
		var e: Dictionary = Roads.E[k]; if e.len < 8 or e.l != 0 or not (e.h in ["footway", "pedestrian", "living_street", "residential", "tertiary", "secondary", "path"]): continue
		var c: Vector3 = e.p[e.p.size() / 2]; if absf(c.x - pp.x) < 90 and absf(c.z - pp.z) < 90: nearp.append(k)
func _newcar(k: String, e: Dictionary, s: float) -> void:
	var c := Car.new(); c.k = k; c.s = s; c.dr = 1 if e.o == 1 or e.o == 0 and rn.randf() < .5 else -1; c.kind = ["hatch", "sedan", "hatch", "van"][rn.randi() % 4]; c.sd = rn.randi(); c.v = e.s / 3.6 * .8; c.collision_layer = 16; c.collision_mask = 0; c.sync_to_physics = false; var cc: Color = COL[rn.randi() % COL.size()]; c.set_meta("col", cc); c.m = VModel.car(c.kind, cc, false); c.add_child(c.m); var cs := CollisionShape3D.new(); var b := BoxShape3D.new(); b.size = Vector3(1.8, 1.2, 4.2); cs.shape = b; cs.position.y = .8; c.add_child(cs); add_child(c)
	c.set_meta("bump", func(_o, w: Vector3): c.push += w * .5; c.yawv = rn.randf_range(-1, 1) * w.length() * .08; c.stop = 5.0; Sfx.at("horn", c.global_position); if w.length() > 9 and G.player.veh == _o: G.main.wanted(1))
	for m in c.m.find_children("*", "MeshInstance3D", true, false): m.visibility_range_end = 340
	if G.hr() < 7 or G.hr() > 19: c.m.get_node("shell").material_override.set_shader_parameter("lights", 1.0)
	cars.append(c); _place(c)
func _place(c: Car) -> void:
	var e: Dictionary = Roads.E.get(c.k, {}); if e.is_empty(): return
	var a := Roads.at(e, c.s); var d: Vector3 = a[1] * c.dr; var fl := Vector3(d.x, 0, d.z).normalized(); var p: Vector3 = a[0] + Vector3(-fl.z, 0, fl.x) * Roads.lane(e, c.dr); if e.l == 0: p.y = G.world.height(p.x, p.z)
	p += c.push; var yw := atan2(fl.x, fl.z); if c.get_meta("init", false): yw = lerp_angle(c.global_rotation.y, yw, .12); p = c.global_position.lerp(p, .22)
	c.set_meta("init", true); c.global_transform = Transform3D(Basis.from_euler(Vector3(-asin(clampf(d.normalized().y, -.4, .4)), yw, 0)), p)
func _drive(c: Car, dt: float, pp: Vector3) -> void:
	var e: Dictionary = Roads.E.get(c.k, {}); if e.is_empty(): return
	var f := c.global_basis.z; var tv: float = minf(e.s / 3.6, 33) * (.8 + (c.sd % 7) * .05); c.stop = maxf(0, c.stop - dt); if c.stop > 0: tv = 0
	else: c.push = c.push.lerp(Vector3.ZERO, dt * .5)
	var rest: float = (e.len - c.s) if c.dr > 0 else c.s; if rest < 16 and e.len > 20: tv = minf(tv, 4.5 + rest * .3)
	var look := 6.0 + c.v * 1.3; var o := c.global_position
	for q in cars: if q != c: tv = minf(tv, _gap(q.global_position - o, f, look, q.v if q.global_basis.z.dot(f) > .3 else 0.0))
	for q in Net.live.wl: if is_instance_valid(q): tv = minf(tv, _gap(q.global_position - o, f, look, q.v if q.global_basis.z.dot(f) > .3 else 0.0))
	if Net.on:
		for q in Net.peers.values(): if q.has("p") and q.get("reg", "") == G.world.region: tv = minf(tv, _gap(q.p - o, f, look, maxf(q.v, 0) if q.mode == "veh" else 0.0))
	for q in buses.values(): tv = minf(tv, _gap(q.n.global_position - q.n.global_basis.z * 5.0 - o, f, look + 3, q.v))
	if G.player.mode != "off": var pv: float = G.player.veh.v if G.player.veh else 0.0; tv = minf(tv, _gap(pp - o, f, look, maxf(pv, 0)))
	c.v = move_toward(c.v, tv, dt * (2.4 if tv > c.v else 8.0)); c.s += c.v * dt * c.dr; (c.m.get_node("shell") as MeshInstance3D).material_override.set_shader_parameter("brake", 1.0 if tv < c.v - .3 else 0.0)
	if c.s < 0 or c.s > e.len:
		var n := Roads.next(c.k, c.dr, c.sd); c.sd = c.sd * 31 + 7; if n.is_empty(): c.dr = -c.dr; c.s = clampf(c.s, 0, e.len)
		else: var over: float = maxf(-c.s, c.s - e.len); c.k = n[0]; c.dr = n[1]; var e2: Dictionary = Roads.E[c.k]; c.s = over if c.dr > 0 else e2.len - over
	_place(c); for i in 4: (c.m.get_node("w%d/s" % i) as Node3D).rotation.x += c.v / .32 * dt
func _gap(d: Vector3, f: Vector3, look: float, ov: float) -> float:
	var a := d.dot(f); if a < 1 or a > look or absf(d.y) > 4 or (d - f * a).length() > 1.7: return 99.0
	return maxf(0, ov + (a - 7.0) * .8)
# ---------------------------------------------------------------- Fussgaenger
## echter Fahrzeugumriss statt Kreis um die Mitte: vorbeifahren ist kein Treffer
static func _beruehrt(v: Vehicle, p: Vector3) -> bool:
	var l := v.global_transform.affine_inverse() * p; var b: Vector3 = v.S.box; return absf(l.x) < b.x * .5 + .16 and absf(l.z) < b.z * .5 + .20 and absf(l.y) < 1.8
func _newped(k: String, s: float) -> void:
	var h := Human.new(); add_child(h); var sl := rn.randi_range(1, 400); h.set_meta("look", sl); h.setup(Looks.rnd(sl, "npc"), {"layers": 6, "expr": false}); h.set_meta("k", k); h.set_meta("s", s); h.set_meta("d", 1 if rn.randf() < .5 else -1); h.set_meta("v", rn.randf_range(1.05, 1.6)); h.set_meta("side", (-1 if rn.randf() < .5 else 1)); h.set_meta("sd", rn.randi()); h._fist(.3); peds.append(h); _pedpos(h, true)
func _pedpos(h: Human, hard := false) -> void:
	var e: Dictionary = Roads.E.get(h.get_meta("k"), {}); if e.is_empty(): return
	var a := Roads.at(e, h.get_meta("s")); var d: Vector3 = a[1]; var n := Vector3(-d.z, 0, d.x).normalized(); var off: float = h.get_meta("side") * ((e.w + 1.2) if e.drv else minf(e.w * .5, 1.0)); var p: Vector3 = a[0] + n * off; if e.l == 0: p.y = G.world.height(p.x, p.z)
	if not hard and h.has_meta("dodge"):
		p += h.get_meta("dodge"); var bo: Vector3 = h.get_meta("dodge"); if bo.length() > .6: var bq := PhysicsRayQueryParameters3D.create(Vector3(p.x, h.global_position.y + 1.0, p.z), Vector3(p.x, h.global_position.y - 2.5, p.z), 1 | 4); var br := get_world_3d().direct_space_state.intersect_ray(bq); if br.size(): p.y = br.position.y
	h.global_position = p if hard else Vector3(lerpf(h.global_position.x, p.x, .2), p.y, lerpf(h.global_position.z, p.z, .2)); d *= h.get_meta("d"); h.rotation.y = atan2(d.x, d.z) if hard else lerp_angle(h.rotation.y, atan2(d.x, d.z), .15)
func _ped(h: Human, dt: float, pp: Vector3) -> void:
	if h.ragdoll or not h.ready_: return
	var sr: Street = G.main.street; if is_instance_valid(sr) and sr.busy(h): return
	if h.has_meta("dodge"):
		var dg: Vector3 = h.get_meta("dodge").move_toward(Vector3.ZERO, dt * 1.1); h.set_meta("dodge", dg); if dg == Vector3.ZERO: h.remove_meta("dodge")
	var pv := Vector3.ZERO; var vh: Vehicle = G.player.veh as Vehicle if G.player.veh is Vehicle else null; if vh: pv = vh.velocity
	var d := pp - h.global_position; var run := h.get_meta("run", 0.0) as float
	if vh and d.length() < 4 and is_instance_valid(sr) and _beruehrt(vh, h.global_position):
		var tp := pv.length()
		if tp > 1.0:
			Sfx.at("hit2" if tp > 5 else "block", h.global_position, 2 if tp > 5 else -6); var f := (pv.normalized() + (-d.normalized() if d.length() > .1 else Vector3.ZERO) * .45).normalized()
			if tp > 4.5: sr.st(h).v = pv * .55 + Vector3(0, 1.0 + tp * .09, 0); vh.v *= .90
			sr.wound(h, "rumpf" if tp > 4.5 else "bein", "chest", clampf((tp - 3.0) * 6.5, 2, 130), f, "auto" if tp > 4.5 else "schubs"); if tp > 4.5: G.main.wanted(1)
			return
	if vh and d.length() < 13 and pv.length() > 9 and pv.normalized().dot(-d.normalized()) > .8: run = 3.0
	run = maxf(0, run - dt); h.set_meta("run", run); var sp: float = h.get_meta("v") * (2.6 if run > 0 else 1.0) * (sr.limp(h) if is_instance_valid(sr) else 1.0); if d.length() < 1.0 and not vh and run <= 0: sp = 0
	var e: Dictionary = Roads.E.get(h.get_meta("k"), {}); if e.is_empty(): return
	var s: float = h.get_meta("s") + sp * dt * h.get_meta("d"); if s < 0 or s > e.len: h.set_meta("d", -h.get_meta("d")); s = clampf(s, 0, e.len)
	h.set_meta("s", s); h.loco(sp); _pedpos(h)
# ---------------------------------------------------------------- Busse
func _pos(t: int, sec: float) -> Array:
	# -> [punkt, richtung, tempo, haltIndex oder -1]
	var pt: int = B.tp[t]; var n: int = B.si[pt + 1] - B.si[pt]; var o: int = B.to[t]; var i := 0; while i < n - 1 and sec >= B.tt[o + i + 1]: i += 1
	var sd: PackedFloat32Array = B.sd; var b: int = B.si[pt]; var d: float = sd[b + i]; var stop := i; var v := 0.0
	if i < n - 1:
		var dep: float = maxf(B.tt[o + n + i], B.tt[o + i] + 14.0); var arr: float = B.tt[o + i + 1]; if arr - dep < 8: arr = dep + 8
		if sec > dep: var u := clampf((sec - dep) / (arr - dep), 0, 1); var L: float = sd[b + i + 1] - d; var e := u * u * (3 - 2 * u); e = lerpf(e, u, .55); d += L * e; stop = -1; v = L / (arr - dep)
	var a: int = B.pi[pt]; var z: int = B.pi[pt + 1]; var lo := a; var hi := z - 1
	while hi - lo > 1: var m := (lo + hi) / 2; if B.cum[m] <= d: lo = m
	else: hi = m
	var p: Vector3 = B.p[lo]; var q: Vector3 = B.p[hi]; var l: float = maxf(B.cum[hi] - B.cum[lo], .01); return [p.lerp(q, clampf((d - B.cum[lo]) / l, 0, 1)), (q - p).normalized(), v, stop]
func _bus(pp: Vector3) -> void:
	if B.is_empty(): return
	var t := now(); var n: int = B.tb.size()
	for i in n:
		var b: int = B.tb[i]; if b > t: break
		var o: int = B.to[i]; var last: int = B.tt[o + (B.to[i + 1] - o) / 2 - 1]; if t > b + last + 20:
			if buses.has(i): buses[i].n.queue_free(); buses.erase(i)
			continue
		var a := _pos(i, t - b); var d: float = a[0].distance_to(pp)
		if d < 380 and not buses.has(i): _newbus(i, a)
		elif d > 460 and buses.has(i) and ride != buses[i]: buses[i].n.queue_free(); buses.erase(i)
func _newbus(i: int, a: Array) -> void:
	var n := AnimatableBody3D.new(); n.collision_layer = 16; n.collision_mask = 0; n.sync_to_physics = false; var m := MeshInstance3D.new(); m.mesh = VModel.bus(); n.add_child(m); var cs := CollisionShape3D.new(); var b := BoxShape3D.new(); b.size = Vector3(2.5, 2.6, 11.9); cs.shape = b; cs.position.y = 1.7; n.add_child(cs); add_child(n); var W := []
	for q in [[1, 3.35], [-1, 3.35], [1, -3.0], [-1, -3.0]]: var w := MeshInstance3D.new(); w.mesh = VModel.wheel(.48, .28, false); w.position = Vector3(q[0] * 1.13, .48, q[1]); w.scale.x = q[0]; n.add_child(w); W.append(w)
	var hd := "%s  %s" % [B.pat[B.tp[i]].l, B.heads[B.th[i]]]
	for q in [[Vector3(0, 2.72, 6.03), 0.0], [Vector3(-1.31, 2.72, 3.2), -PI / 2], [Vector3(0, 2.72, -6.03), PI]]: var l := Label3D.new(); l.text = hd if q[1] != PI else str(B.pat[B.tp[i]].l); l.font = Kit.font(700); l.font_size = 72; l.pixel_size = .0034; l.modulate = Color(1, .62, .08); l.position = q[0]; l.rotation.y = q[1]; l.width = 660; l.shaded = false; n.add_child(l)
	var act := StaticBody3D.new(); act.collision_layer = 32; act.collision_mask = 0; var ac := CollisionShape3D.new(); var ab := BoxShape3D.new(); ab.size = Vector3(.5, 2.2, 11); ac.shape = ab; act.add_child(ac); act.position = Vector3(-1.45, 1.4, 0); act.set_meta("txt", "Einsteigen: Linie %s" % hd); act.set_meta("act", func(): _board(i)); n.add_child(act)
	var au := Sfx.loop3("bus", n, 6.0); buses[i] = {"i": i, "n": n, "v": 0.0, "w": W, "au": au, "init": true, "stop": -1}; n.set_meta("bump", func(_o, _w): Sfx.at("horn", n.global_position)); _busmove(buses[i], 1.0)
func _busmove(q: Dictionary, dt: float) -> void:
	if B.is_empty(): return
	var sec: float = now() - B.tb[q.i]; var a := _pos(q.i, sec); var f: Vector3 = _pos(q.i, sec + 5.0 / maxf(a[2], 2.5))[0] - a[0]; if f.length() < .5: f = a[1]
	f.y *= .6; f = f.normalized(); var fl := Vector3(f.x, 0, f.z).normalized(); var p: Vector3 = a[0] + Vector3(-fl.z, 0, fl.x) * (1.9 if a[3] < 0 else 2.6); var n: Node3D = q.n; if q.init: n.global_position = p; q.init = false; n.rotation.y = atan2(fl.x, fl.z)
	q.v = a[2]; q.stop = a[3]; n.global_position = n.global_position.lerp(p, minf(1, dt * 4)); n.rotation = Vector3(-asin(clampf(f.y, -.3, .3)), lerp_angle(n.rotation.y, atan2(fl.x, fl.z), minf(1, dt * 3)), 0); for w in q.w: w.rotation.x += q.v / .48 * dt
	(q.au as AudioStreamPlayer3D).pitch_scale = .8 + q.v * .035
func _board(i: int) -> void:
	if not buses.has(i) or G.player.mode != "walk": return
	if buses[i].stop < 0: G.toast.emit("Der Bus hält nur an der Haltestelle"); return
	if not G.pay(2.6, "Busfahrschein"): return
	ride = buses[i]; ride.last = ride.stop; var p := G.player; p.mode = "off"; p.visible = false; p.col.disabled = true; Sfx.play("door"); G.toast.emit("Linie %s. Aussteigen mit E, wenn der Bus hält." % B.pat[B.tp[i]].l)
func _ride(dt: float) -> void:
	var p := G.player; if not p or not is_instance_valid(ride.n) or not buses.has(ride.i): _alight(); return
	var n: Node3D = ride.n; var a: Vector2 = Vector2.ZERO; p.global_position = n.global_position; p.cam.global_transform = Transform3D(n.global_basis * Basis(Vector3.UP, PI + ride.get("ly", 0.0)) * Basis(Vector3.RIGHT, ride.get("lp", -.05)), n.global_transform * Vector3(.55, 2.05, 6.12)); p.cam.fov = lerpf(p.cam.fov, 80, dt * 4); var names: Array = B.pat[B.tp[ride.i]].s
	if ride.stop >= 0 and ride.stop != ride.last: ride.last = ride.stop; G.toast.emit("Haltestelle: %s   (E: aussteigen)" % names[ride.stop])
	if ride.stop >= 0 and Input.is_action_just_pressed("use"): _alight()
	elif ride.stop < 0 and Input.is_action_just_pressed("use"): G.toast.emit("Nächster Halt: %s" % names[mini(ride.last + 1, names.size() - 1)])
func _unhandled_input(e: InputEvent) -> void: if ride and e is InputEventMouseMotion: ride.ly = wrapf(ride.get("ly", 0.0) - e.relative.x * G.cfg.sens, -PI, PI); ride.lp = clampf(ride.get("lp", 0.0) - e.relative.y * G.cfg.sens, -1, 1)
func _alight() -> void:
	var p := G.player; var q: Vector3 = p.global_position; if is_instance_valid(ride.n): q = ride.n.global_transform * Vector3(-2.3, .5, 4.9)
	ride = null; Sfx.play("door"); p.leave(Vector3(q.x, G.world.height(q.x, q.z) + .4, q.z))
## naechste Abfahrten an einer Haltestelle (Name)
func board_for(nm: String, p: Vector3, cnt := 7) -> Array:
	var o := []; if B.is_empty(): return o
	var t := now(); for i in B.tb.size():
		if B.tb[i] > t + 3600: break
		var pt: int = B.tp[i]; var sn: Array = B.pat[pt].s; var a: int = B.to[i]; var n := sn.size()
		for j in n - 1: var dep: float = B.tb[i] + B.tt[a + n + j]; if dep > t and dep < t + 3600 and (nm == "" or sn[j] == nm): var sp: Vector3 = _at(pt, B.sd[B.si[pt] + j]); if Vector2(sp.x - p.x, sp.z - p.z).length() < 70: o.append([dep - t, B.pat[pt].l, B.heads[B.th[i]], sn[j]])
	o.sort_custom(func(x, y): return x[0] < y[0]); return o.slice(0, cnt)
func _at(pt: int, d: float) -> Vector3:
	for j in range(B.pi[pt], B.pi[pt + 1]): if B.cum[j] >= d - .1: return B.p[j]
	return B.p[B.pi[pt + 1] - 1]
