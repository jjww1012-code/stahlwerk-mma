class_name Police extends Node3D
## Fahndung: Streifenwagen verfolgen dich. Anhalten = Strafzettel, abhaengen = Sterne verschwinden.
var stars := 0
var units: Array = []
var hide_t := 0.0
var bust_t := 0.0
var rep := 0.0
var thief: Vehicle       # Verfolgungsjagd: Rollerdieb
var th_t := 0.0
var ev := 150.0
func add(n: int) -> void:
	if rep > 0 or G.cfg.nopol: return
	rep = 2.5; stars = clampi(stars + n, 0, 5); hide_t = 0; G.toast.emit("Die Polizei sucht dich"); Sfx.play("horn", -10)
func _process(dt: float) -> void:
	if not G.playing or not G.player or G.world.region != "bb": return
	rep -= dt; var p := G.player; var pp := p.global_position; ev -= dt; if ev <= 0: ev = randf_range(260, 420); _event()
	_speed(pp); if thief: _thief(dt, pp)
	if stars == 0:
		for u in units: if is_instance_valid(u): u.queue_free()
		units.clear(); return
	units = units.filter(func(u): return is_instance_valid(u)); if units.size() < mini(stars + 1, 4) and Engine.get_process_frames() % 90 == 0: _unit(pp)
	var near := 1e9; for u in units: near = minf(near, u.global_position.distance_to(pp)); if u.global_position.distance_to(pp) > 420: u.queue_free()
	var pv: float = absf(p.veh.v) if p.veh is Vehicle else p.spd
	if near > 150 or units.is_empty() or p.mode == "off": hide_t += dt
	else: hide_t = maxf(0, hide_t - dt * 2)
	if hide_t > 16: hide_t = 0; stars -= 1; G.toast.emit("Abgehängt!" if stars == 0 else "Noch %d Sterne" % stars)
	if near < 7 and pv < 1.2 and p.mode in ["walk", "veh"]: bust_t += dt
	else: bust_t = maxf(0, bust_t - dt)
	if bust_t > 2.6: _bust()
func _unit(pp: Vector3) -> void:
	for i in 12:
		var a := randf() * TAU; var q := Roads.nearest(pp + Vector3(cos(a), 0, sin(a)) * randf_range(90, 150), 60); if q.is_empty() or q.pos.distance_to(pp) < 60: continue
		var to: Vector3 = pp - q.pos; var d: Vector3 = q.dir * signf(q.dir.dot(to) + .001); var u := Vehicle.make("police", Color.WHITE, q.pos + Vector3(0, .3, 0), atan2(d.x, d.z)); u.ai = chase; u.set_meta("path", PackedVector3Array()); u.set_meta("pt", 0.0); add_child(u); u.v = 14; units.append(u); return
## KI-Fahrer: entlang der Strassen, auf den letzten Metern direkt
func chase(u: Vehicle, dt: float) -> void: var t: Vector3 = G.player.global_position; var pv: float = G.player.veh.v if G.player.veh is Vehicle else 0.0; follow(u, dt, t, 9.0 + stars * 2.0 + maxf(pv, 0), true)
static func follow(u: Vehicle, dt: float, t: Vector3, vmax: float, ram: bool) -> void:
	var o := u.global_position; var d := o.distance_to(t); var pt: float = u.get_meta("pt", 0.0) - dt; var P: PackedVector3Array = u.get_meta("path", PackedVector3Array())
	if pt <= 0 and d > 24: P = Roads.path(o, t); pt = randf_range(1.6, 2.6); u.set_meta("path", P)
	u.set_meta("pt", pt); var goal := t; var turn := 0.0
	if d > 24 and P.size() > 1: # naechster Punkt voraus
		var bi := 0; var bd := INF; for i in P.size(): var q := Vector2(P[i].x - o.x, P[i].z - o.z).length(); if q < bd: bd = q; bi = i
		var la := 7.0 + absf(u.v) * .55; var i := bi; var acc := 0.0; while i < P.size() - 1 and acc < la: acc += P[i].distance_to(P[i + 1]); i += 1
		goal = P[i]; var j := i; var acc2 := 0.0; while j < P.size() - 1 and acc2 < absf(u.v) * 1.1: acc2 += P[j].distance_to(P[j + 1]); j += 1
		turn = absf(u.global_basis.z.signed_angle_to(Vector3(P[j].x - o.x, 0, P[j].z - o.z), Vector3.UP))
	var l := goal - o; l.y = 0; var a := u.global_basis.z.signed_angle_to(l, Vector3.UP); u.sin_ = clampf(a * 2.4, -1, 1); var vm := minf(vmax, u.S.vm) * clampf(1.25 - turn * 1.1 - absf(a) * .5, .22, 1.0); if ram and d < 12: vm = minf(vm, maxf(4, d * 1.1 + (G.player.veh.v if G.player.veh is Vehicle else 0.0)))
	u.thr = 1.0 if u.v < vm - .5 else 0.0; u.brk = clampf((u.v - vm) * .25, 0, 1); u.hb = false
	var stuck: float = u.get_meta("stuck", 0.0); if absf(u.v) < 1.2 and d > 9: stuck += dt
	else: stuck = maxf(0, stuck - dt * .5)
	if stuck > 1.5: u.thr = 0; u.brk = 1.0; u.sin_ = -signf(a + .01); if stuck > 3.2: stuck = 0; u.v = 0
	u.set_meta("stuck", stuck)
func _bust() -> void:
	bust_t = 0; var f := stars * 180.0; stars = 0; var pv = G.player.veh; var geklaut: bool = pv is Vehicle and pv.stolen
	if geklaut: f += 300.0; pv.v = 0; pv.exit(); pv.queue_free()
	var pay: float = minf(f, maxf(0, G.S.money)); G.S.money -= pay; Story.busted(); G.ui.dialog("Polizei Baden-Baden", ("Das ist nicht dein Auto, Freundchen. Der Wagen geht zurück, und das macht %s." if geklaut else "So, das war's. Fahrzeugpapiere, und zwar flott. Macht %s Bußgeld. Und jetzt schön langsam weiterfahren.") % G.eur(f), [["Verstanden", G.ui.close]]); G.changed.emit()
## Blitzer: mit mehr als 110 durch die Stadt
func _speed(pp: Vector3) -> void:
	var v: Vehicle = G.player.veh as Vehicle if G.player.veh is Vehicle else null; if not v or v.v < 36 or stars > 0 or Engine.get_process_frames() % 60: return
	var q := Roads.nearest(pp, 14); if q.size() and q.e.s <= 50 and randf() < .22: G.toast.emit("Geblitzt mit %d km/h!" % int(v.v * 3.6)); Sfx.play("pop"); add(1)
# ---------------------------------------------------------------- Ereignis: Rollerdieb
func _event() -> void:
	if thief or stars or G.main.busy or G.player.mode == "off" or not G.player.is_inside_tree(): return
	var pp := G.player.global_position; if Vector2(pp.x, pp.z).length() > 2500: return
	var q := Roads.nearest(pp + G.player.global_basis.z * 30, 60); if q.is_empty(): return
	thief = Vehicle.make("scooter", Color(.7, .5, .1), q.pos + Vector3(0, .3, 0), atan2(q.dir.x, q.dir.z)); thief.ai = _flee; add_child(thief); thief.rider(Looks.rnd(randi_range(1, 300), "npc")); th_t = 90; G.ui.mark = thief.global_position; G.toast.emit("Haltet den Dieb! Er flieht auf dem Roller. Ramm ihn oder hol ihn ein!"); thief.set_meta("goal", Vector3.ZERO)
func _flee(u: Vehicle, dt: float) -> void:
	var g: Vector3 = u.get_meta("goal"); if g == Vector3.ZERO or u.global_position.distance_to(g) < 25: var ks := Roads.E.keys().filter(func(k): return Roads.E[k].drv); if ks.size(): var e: Dictionary = Roads.E[ks.pick_random()]; u.set_meta("goal", e.p[0]); u.set_meta("pt", 0.0)
	follow(u, dt, u.get_meta("goal"), 11.5, false)
func _thief(dt: float, pp: Vector3) -> void:
	if not is_instance_valid(thief): thief = null; return
	th_t -= dt; var d := thief.global_position.distance_to(pp); G.ui.mark = thief.global_position
	if d < 2.6 and thief.hum: _caught()
	elif th_t < 0 or d > 330: G.toast.emit("Der Dieb ist entkommen"); thief.queue_free(); thief = null; G.ui.mark = ""
func _caught() -> void:
	var t := thief; thief = null; var h := t.hum; t.hum = null; var gt := h.global_transform; h.reparent(G.main); h.global_transform = gt; Ragdoll.start(h, t.velocity + Vector3(0, 2.5, 0)); Sfx.at("hit2", gt.origin); t.ai = Callable(); G.earn(250, "Belohnung: Dieb gestellt"); G.S.fame += 1; G.ui.mark = ""; await get_tree().create_timer(15).timeout
	if is_instance_valid(h): h.queue_free()
	if is_instance_valid(t) and not t.drv: t.queue_free()
