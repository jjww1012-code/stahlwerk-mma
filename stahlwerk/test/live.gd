extends Node
## Gemeinsame Welt: --role=host (Fenster) und --role=join, ueber 127.0.0.1
var out := ""
var n := 0
var R := ""
func say(a) -> void: print(R, " ", a)
func w(t: float) -> void: await get_tree().create_timer(t).timeout
func bis(f: Callable, t: float) -> bool:
	while t > 0:
		if f.call(): return true
		await w(.1); t -= .1
	return false
func shot(t: String, von := Vector3.INF, auf := Vector3.ZERO) -> void:
	if R != "host": return
	var c := Camera3D.new(); if von != Vector3.INF: G.main.add_child(c); c.global_position = von; c.look_at(auf); c.fov = 60; c.make_current(); await w(.15)
	await RenderingServer.frame_post_draw; n += 1; get_viewport().get_texture().get_image().save_jpg(out + "_%d.jpg" % n, .88); say("BILD %d %s fps %d" % [n, t, Engine.get_frames_per_second()]); if von != Vector3.INF: G.player.cam.make_current()
	c.queue_free()
func _ready() -> void:
	var o := {}
	for a in OS.get_cmdline_user_args(): if a.begins_with("--"): var q := a.substr(2).split("="); o[q[0]] = q[1] if q.size() > 1 else "1"
	get_window().unfocusable = true; get_window().mouse_passthrough = true; get_viewport().set_disable_input(true); out = o.get("out", ""); R = o.get("role", "host"); var m := G.main; await get_tree().process_frame; seed(3 if R == "host" else 8); var l := Looks.cast("Simon" if R == "host" else "Pedro"); l.name = "Anna" if R == "host" else "Ben"; G.new_game(l, 9 if R == "host" else 8)
	await m._begin(false); G.ui.close(); Street.test = true; var P := G.player; var c := Vector3(131, 0, -122); var L: Live = Net.live
	if R == "host": Net.upnp = false; Net.start_host(false); P.place(Vector3(c.x, G.world.height(c.x, c.z) + .3, c.z), 0)
	else: await w(1.0); Net.join("127.0.0.1"); P.place(Vector3(c.x + 1, G.world.height(c.x + 1, c.z + 5) + .3, c.z + 5), PI)
	if not await bis(func(): return Net.peers.size() > 0 and Net.peers.values()[0].has("p") and Net.peers.values()[0].has("look"), 60): say("KEINE VERBINDUNG"); OS.kill(OS.get_process_id()); return
	await m._ready_world(); var id: int = Net.peers.keys()[0]; var q: Dictionary = Net.peers[id]; await w(9); var S: Street = m.street; var T: Traffic = m.traffic
	say("ZEIT %.2f stunde %.2f bus %.1f bahn %.1f" % [Net.zeit(), G.hr(), Traffic.now(), OrtBahn.jetzt()])
	say("EIGEN leute %d wagen %d FREMD leute %d wagen %d rest %d" % [T.peds.size(), T.cars.size(), L.zahl(0), L.zahl(1), L.zahl(2)])
	for h in T.peds.slice(0, 2): say("ICH ped %s %s" % [h.get_meta("lnr", 0), h.global_position.snapped(Vector3.ONE * .1)])
	for F in L.fig.values().slice(0, 2): say("PUPPE %s art %s %s" % [F.nr, F.art, F.n.global_position.snapped(Vector3.ONE * .1)])
	if R == "join":
		if not o.has("kurz"):
			S.give("pistole"); await w(6); S.blitz(P.global_position); S._fire(); await w(.3); S._fire(); await w(2)
			var h: Human = null; for x in L.leute(P.global_position, 200): if h == null or x.global_position.distance_to(c) < h.global_position.distance_to(c): h = x
			if h: say("TREFFE PUPPE %s" % h.get_meta("fern")); S.wound(h, "kopf", "head", 200, Vector3(0, 0, 1), "schuss"); await w(1.5); say("PUPPE LIEGT %s" % (is_instance_valid(h) and h.ragdoll))
			else: say("KEINE PUPPE")
			var e: Human = null; for x in T.peds: if x.ready_ and not x.ragdoll: e = x; break
			if e: say("TREFFE EIGENE %s" % L.ref(e)[1]); S.wound(e, "kopf", "head", 200, Vector3(0, 0, 1), "schuss")
		await w(5); Luft.go("drone"); var d = Live.flug; d.set_physics_process(false); await w(.5); d.global_position = Vector3(c.x + 1, G.world.height(c.x, c.z) + 3, c.z + 9); await w(4); d._knall(); await w(4); say("NACH DROHNE %s" % P.mode)
		await bis(func(): return P.mode == "walk", 5); await w(1); Luft.schirm(); await w(2); say("FALL %s vy %.0f" % [Live.flug.kind, Live.flug.vy]); var t0 := Time.get_ticks_msec(); await bis(func(): return P.mode == "walk", 90); say("GELANDET nach %.0f s" % ((Time.get_ticks_msec() - t0) * .001 + 2))
		P.place(Vector3(c.x + 1, G.world.height(c.x + 1, c.z + 3) + .3, c.z + 3), PI); say("BEREIT"); await bis(func(): return q.mode == "veh" and is_instance_valid(q.veh), 60); await w(1); P.global_position = q.veh.global_position + Vector3(2, .3, 0); say("EINSTEIGEN %s %s" % [L.einsteigen(), Live.mit]); await w(6); say("MIT %s abstand %.1f" % [P.mode, P.global_position.distance_to(q.p)]); S._fire(); await w(2)
		await bis(func(): return q.mode != "veh", 20); await w(1); say("DANACH %s" % P.mode); await w(3)
	else:
		await w(4); await shot("waffe", q.p + Vector3(1.6, 1.7, -2.2), q.p + Vector3(0, 1.2, 0)); say("SEHE %s waffe %s" % [q.mode, q.d.get("w")]); await bis(func(): return o.has("kurz") or T.peds.any(func(x): return x.ragdoll), 14); var r: Human = null; for x in T.peds: if x.ragdoll: r = x
		say("MEIN PED LIEGT %s" % (r != null)); await w(1.2)
		if is_instance_valid(r): var b = r.bpos("chest"); await shot("ped", b + Vector3(2.5, 1.6, 2.5), b)
		await w(1); say("PUPPE LIEGT %s" % L.fig.values().any(func(F): return F.art == 0 and F.h.ragdoll))
		await bis(func(): return is_instance_valid(q.get("fl")), 20); await w(2.5); if is_instance_valid(q.get("fl")): await shot("drohne", q.fl.global_position + Vector3(1.2, .8, -2), q.fl.global_position)
		await bis(func(): return q.mode == "para" and not q.d.a, 10); await w(.1); await shot("knall", c + Vector3(-2, G.world.height(c.x, c.z) + 3, -8), Vector3(c.x + 1, G.world.height(c.x, c.z) + 2, c.z + 9)); await bis(func(): return q.k == "sprung", 15); await w(1.5); if is_instance_valid(q.get("fl")): await shot("sprung", q.fl.global_position + Vector3(4, 1, 5), q.fl.global_position)
		await bis(func(): return q.mode == "para" and q.k == "sprung" and q.d.k > .95, 40); if is_instance_valid(q.get("fl")): await shot("schirm", q.fl.global_position + Vector3(9, 3, 11), q.fl.global_position + Vector3(0, 3, 0))
		await bis(func(): return q.mode == "walk", 60); await w(1.5); m.theft.give("car2"); await w(.5); var v: Vehicle = m.theft.stolen.back(); v.global_position = Vector3(c.x - 1, G.world.height(c.x - 1, c.z) + .4, c.z); P.enter(v); await bis(func(): return q.mode == "mit", 15); await w(1.5); await shot("mitfahrer", v.global_transform * Vector3(-2.6, 1.7, 3.4), v.global_position + Vector3(0, .9, 0)); Input.mouse_mode = Input.MOUSE_MODE_CAPTURED; Input.action_press("fwd"); await w(1.2); Input.action_release("fwd"); say("FAHRE v %.0f" % v.v); await w(1); v.v = 0
		var ma = null; var bd := INF
		for ch in G.world.chunks.values(): if is_instance_valid(ch.nn) and ch.nn.has_meta("masten"): for x in ch.nn.get_meta("masten"): if x.p.distance_to(v.global_position) < bd: bd = x.p.distance_to(v.global_position); ma = x
		if ma:
			v.global_position = ma.p + Vector3(0, .3, -7); v.yaw = 0; v.v = 20; var v0 := 20.0
			while not ma.c.disabled and v.global_position.distance_to(ma.p) < 12:
				v0 = v.v; await get_tree().physics_frame
			say("LATERNE weg %s tempo %.1f -> %.1f" % [ma.c.disabled, v0, v.v]); await shot("laterne", ma.p + Vector3(4, 2, -4), ma.p + Vector3(0, 1, 0))
		v.v = 0; await w(1.5); v.exit(); await w(3)
	say("ENDE"); OS.kill(OS.get_process_id())
