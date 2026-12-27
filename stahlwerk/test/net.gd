extends Node
## Zwei Instanzen: --role=host (mit Fenster) und --role=join
var out := ""
var n := 0
var R := ""
func say(a) -> void: print(R, " ", a)
func w(t: float) -> void: await get_tree().create_timer(t).timeout
func shot(t: String) -> void:
	if R != "host": return
	await RenderingServer.frame_post_draw; n += 1; get_viewport().get_texture().get_image().save_jpg(out + "_%d.jpg" % n, .88); say("BILD %d %s fps %d" % [n, t, Engine.get_frames_per_second()])
func _ready() -> void:
	var o := {}
	for a in OS.get_cmdline_user_args(): if a.begins_with("--"): var q := a.substr(2).split("="); o[q[0]] = q[1] if q.size() > 1 else "1"
	out = o.get("out", ""); R = o.get("role", "host"); var m := G.main; await get_tree().process_frame; seed(3 if R == "host" else 8); var l := Looks.cast("Simon" if R == "host" else "Pedro"); l.name = "Anna" if R == "host" else "Ben"; G.new_game(l, 9 if R == "host" else 8); G.S.hour = 12.0
	for k in ["str", "spd", "sta", "tec", "def", "grd"]: G.S[k] = 45.0
	G.S.moves = Moves.M.keys() + Moves.X.keys(); await m._begin(false); G.ui.close(); var P := G.player; var c := Vector3(131, 0, -110); var t := 0.0
	if o.has("ded"): Net.join(o.code); P.place(Vector3(c.x + (0.0 if R == "host" else 1.0), G.world.height(c.x, c.z) + .3, c.z + (0.0 if R == "host" else 5.0)), 0.0 if R == "host" else PI)
	elif R == "host": Net.upnp = false; Net.start_host(true, true); P.place(Vector3(c.x, G.world.height(c.x, c.z) + .3, c.z), 0)
	else:
		await w(1.0); Net.search(func(nm, ip): pass); t = 0.0
		while Net.offene().is_empty() and t < 40: await w(.25); t += .25
		say("LISTE %s" % [Net.offene().map(func(q): return q.n)]); if Net.offene().is_empty(): get_tree().quit(); return
		Net.join(Net.offene()[0].c); P.place(Vector3(c.x + 1.0, G.world.height(c.x, c.z + 5) + .3, c.z + 5), PI)
	t = 0.0
	while (Net.peers.is_empty() or not Net.peers.values()[0].has("p") or not Net.peers.values()[0].has("look")) and t < 30: await w(.25); t += .25
	say("VERBUNDEN %s nach %.1f namen %s" % [Net.on, t, Net.names()]); if Net.peers.is_empty(): OS.kill(OS.get_process_id()); return
	var id: int = Net.peers.keys()[0]; await m._ready_world(); Net.say("Hallo von " + Net.me()); await w(1.0); say("CHAT %s" % [Net.log])
	if R == "join": await w(5); m.theft.give("bike"); await w(.5); var v: Vehicle = m.theft.stolen.back(); v.global_position = Vector3(c.x + 1.5, G.world.height(c.x, c.z + 5) + .4, c.z + 5); P.enter(v); await w(4); say("FAEHRT " + P.mode); v.v = 0; v.exit(); await w(1); Net.challenge(id)
	else: await w(2.5); await shot("zu fuss"); say("SEHE %s %s" % [Net.peers[id].name, Net.peers[id].get("p")]); await w(4.5); await shot("motorrad"); say("MODUS %s fahrzeug %s" % [Net.peers[id].mode, is_instance_valid(Net.peers[id].veh)]); await w(1)
	t = 0.0
	while not (m.fight_n and is_instance_valid(m.fight_n)) and t < 20:
		await w(.1); t += .1
		if R == "host" and G.ui.modal and t > .5 and Net.foe == 0 and Net.peers.has(id) and Net.peers[id].mode == "walk" and t > 4: await shot("frage"); G.ui.close(); Net._yes(id)
	var F: Fight = m.fight_n; if not F: say("KEIN KAMPF"); OS.kill(OS.get_process_id()); return
	F.O.len = 14.0; F.O.rounds = 2; F.auto = true; t = 0.0; var ph := ""
	while is_instance_valid(F) and F.phase not in ["over", "card"] and t < 60:
		await w(.5); t += .5
		if not is_instance_valid(F): break
		if F.phase != ph or fmod(t, 5) < .3: ph = F.phase; say("%.1f %s r%d uhr %.0f ich %s kopf %.0f gegner %s kopf %.0f abstand %.2f" % [t, F.phase, F.rnd, F.clock, F.me.state, F.me.hp.head, F.op.state, F.op.hp.head, F.me.dist()])
		if R == "host" and absf(t - 6.0) < .1 or R == "host" and absf(t - 11.0) < .1: await shot("kampf")
	if is_instance_valid(F) and F.win: say("ERGEBNIS sieger %s durch %s karten %s" % [F.win.nm, F.how, F.cards])
	await w(1.0); await shot("ende"); if R == "join": Net.stop()
	await w(2.0); say("NACH TRENNUNG %s peers %d" % [Net.on, Net.peers.size()]); G.playing = false; OS.kill(OS.get_process_id())
