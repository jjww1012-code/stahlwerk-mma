extends Node
## Multiplayer (ENet). PORT fuer das Spiel, PORT+1 fuer die Suche im WLAN
const READY := true
const PORT := 26870
var on := false
var host := false
## id -> {name, look, st, lv, reg, mode, p, y, v, k, col, d, av, veh}
var peers := {}
var main: Node
var udp: PacketPeerUDP
var seek := Callable()
var seen := {}
var _t := 0.0
var _h := 0.0
var _s := 0.0
var _said := false
var foe := 0
var asked := 0
## Server ohne Fenster: dauerhafter Raum, spielt selbst nicht mit.   Start: Stahlwerk --headless -- --server --key=12345 --ip=1.2.3.4
var ded := false
var srv := false      # wir haengen an so einem Server
var uhr := 12.0
var tag := 1
func start_server() -> void:
	var o := {}
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--") and "=" in a: o[a.get_slice("=", 0).substr(2)] = a.substr(a.find("=") + 1)
	Engine.max_fps = 60; ded = true; var e := ENetMultiplayerPeer.new()
	sid = o.get("id", ""); if o.has("dir"): Srv.dir = o.dir
	raum = Treff.sauber(o.get("raum", "")); if raum == "": raum = Treff.neu_code()
	oeff = OS.get_cmdline_user_args().has("--offen"); weg = Treff.aussen(PORT)
	if weg.is_empty() or e.create_server(PORT, 12) != OK:
		print("Port %d ist belegt" % PORT)
		if sid != "": Srv.schreib({"id": sid, "raum": raum, "err": "Port %d ist belegt. Läuft gerade noch ein anderer Raum oder Server auf diesem PC?" % PORT})
		get_tree().quit(1); return
	multiplayer.multiplayer_peer = e; on = true; host = true; key = Treff.wort(raum)
	print("STAHLWERK-SERVER Version %s, UDP-Port %d, bis zu 12 Spieler" % [VER, PORT])
	udp = PacketPeerUDP.new(); if udp.bind(PORT + 1) != OK: udp = null
	print("Raum-Code: ", Treff.schoen(raum)); _open_way(not OS.get_cmdline_user_args().has("--ohne-upnp"))
var sid := ""
var _ss := 0.0
func _server(dt: float) -> void:
	_erneuern(dt); _treff(dt)
	if udp:
		while udp.get_available_packet_count() > 0:
			var s := udp.get_packet().get_string_from_utf8(); var ip := udp.get_packet_ip()
			if s == "STAHLWERK?": udp.set_dest_address(ip, udp.get_packet_port()); udp.put_packet("STAHLWERK!Server".to_utf8_buffer())
	_ss -= dt
	if sid != "" and _ss <= 0:
		_ss = 1.5; var aus := Srv.soll_aus(sid); var l := []
		for id in peers: l.append(str(peers[id].name))
		Srv.schreib({"id": sid, "raum": raum, "offen": oeff, "ver": VER, "code": code, "stat": stat, "leute": l, "aus": aus})
		if aus: stop(); get_tree().quit(); return
	uhr += dt / 60.0 * (.36 if uhr > 6.0 and uhr < 21.0 else .9)
	if uhr >= 24.0: uhr -= 24.0; tag += 1
	_h -= dt
	if _h <= 0 and peers.size(): _h = 4.0; _hour.rpc(uhr, tag)
func setup(m: Node) -> void:
	main = m; process_mode = Node.PROCESS_MODE_ALWAYS
	var M := multiplayer as SceneMultiplayer; M.auth_callback = _auth; M.auth_timeout = 8.0; M.peer_authenticating.connect(_authing)
	M.peer_authentication_failed.connect(func(_id): if not host: stop(); G.toast.emit("Der Raum-Code stimmt nicht oder ihr habt verschiedene Spielversionen"))
	multiplayer.peer_connected.connect(_in); multiplayer.peer_disconnected.connect(_out)
	multiplayer.connected_to_server.connect(func(): on = true; _jn = {}; _treff_zu(); G.toast.emit("Verbunden"))
	multiplayer.connection_failed.connect(_fehl)
	multiplayer.server_disconnected.connect(func(): var srv_war := srv; stop(); G.toast.emit("Die Verbindung ist weg" if srv_war else "Der Host hat das Spiel beendet"))
func _fehl() -> void:
	if not _jn.is_empty(): _jn.t = 0.0; return
	stop(); G.toast.emit("Verbindung hat nicht geklappt")
func me() -> String: return str(G.S.get("look", {}).get("name", "")) if G.playing else "im Hauptmenü"
func info() -> String:
	if srv: return "Verbunden mit dem Server. Ihr seht euch in der Stadt und könnt gegeneinander kämpfen."
	if not host: return "Verbunden mit dem Host. Ihr seht euch in der Stadt und könnt gegeneinander kämpfen."
	var a := []; for x in IP.get_local_addresses(): if x.begins_with("192.168.") or x.begins_with("10.") or (x.begins_with("172.") and int(x.get_slice(".", 1)) in range(16, 32)): a.append(x)
	return "Du bist der Host. Deine Adresse im WLAN: %s" % (", ".join(a) if a.size() else "kein WLAN gefunden")
func names() -> Array:
	var a := ["%s (du)" % me()]; for id in peers: a.append(str(peers[id].name))
	return a
func stop() -> void:
	_close_way(); _jn = {}; _treff_zu(); for id in peers.keys(): _out(id, true)
	if udp: udp.close(); udp = null
	if multiplayer.multiplayer_peer: multiplayer.multiplayer_peer.close()
	multiplayer.multiplayer_peer = null; on = false; host = false; srv = false; seek = Callable(); _said = false; asked = 0
func start_host(inet := false, offen := false) -> void:
	stop(); var e := ENetMultiplayerPeer.new(); if inet: weg = Treff.aussen(PORT)
	if (inet and weg.is_empty()) or e.create_server(PORT, 7) != OK: G.toast.emit("Dein Server läuft schon, spiel einfach dort mit" if Srv.lage() == "an" else "Port %d ist belegt" % PORT); return
	multiplayer.multiplayer_peer = e; on = true; host = true; udp = PacketPeerUDP.new(); if udp.bind(PORT + 1) != OK: udp = null
	raum = Treff.neu_code(); oeff = offen; key = Treff.wort(raum); log = []; G.toast.emit("Dein Spiel ist offen")
	if inet: _open_way(upnp)
func join(ip: String) -> void:
	if ip == "": G.toast.emit("Gib erst einen Raum-Code oder eine Adresse ein"); return
	stop(); log = []; key = 0; var c := Treff.sauber(ip)
	if c != "": _suche(c); return
	var e := ENetMultiplayerPeer.new()
	if e.create_client(ip, PORT) != OK: G.toast.emit("Die Adresse stimmt nicht"); return
	multiplayer.multiplayer_peer = e; G.toast.emit("Verbinde mit %s ..." % ip)
## Spiele im WLAN suchen; f(name, adresse) fuer jeden Fund
func search(f: Callable) -> void:
	seek = f; seen = {}; _schau = 3.0
	if not treff or host or not _jn.is_empty(): raeume = {}; _wer = 0.0; _treff_auf("")
	treff.abo(Treff.BASIS + "liste/+"); _s = 0; if udp: udp.close()
	udp = PacketPeerUDP.new(); udp.set_broadcast_enabled(true); udp.bind(0)
func _process(dt: float) -> void:
	if ded: _server(dt); return
	_treff(dt)
	if udp:
		while udp.get_available_packet_count() > 0:
			var s := udp.get_packet().get_string_from_utf8(); var ip := udp.get_packet_ip()
			if host and s == "STAHLWERK?": udp.set_dest_address(ip, udp.get_packet_port()); udp.put_packet(("STAHLWERK!" + me()).to_utf8_buffer())
			elif not host and s.begins_with("STAHLWERK!") and not seen.has(ip): seen[ip] = 1; if seek.is_valid(): seek.call(s.substr(10, 30), ip)
		if not host and seek.is_valid():
			_s -= dt
			if _s <= 0: _s = 1.0; for a in ["255.255.255.255", "127.0.0.1"]: udp.set_dest_address(a, PORT + 1); udp.put_packet("STAHLWERK?".to_utf8_buffer())
	if not on: return
	_erneuern(dt)
	if G.playing != _said: _said = G.playing; if peers.size(): _hello.rpc(_card())
	for id in peers: _show(id, dt)
	_t -= dt; _h -= dt
	if _t > 0 or peers.is_empty() or not G.playing or not is_instance_valid(G.player): return
	_t = .066; var P := G.player; var F = main.fight_n; var md = "fight" if F and is_instance_valid(F) else P.mode; var d := {}; var p := P.global_position; var y := P.rotation.y; var v = P.spd; var kd := ""; var c := Color.WHITE
	if md == "veh" and P.veh: var V: Vehicle = P.veh; p = V.global_position; y = V.yaw; kd = V.kind; c = V.col; d = {"p": p, "y": y, "v": V.v, "s": V.steer, "w": V.whl, "x": V.global_basis.get_euler().x}
	_pos.rpc(G.world.region, md, p, y, v, kd, c, d)
	if host and _h <= 0: _h = 4.0; _hour.rpc(float(G.S.hour), int(G.S.day))
func _card() -> Dictionary:
	if ded: return {"name": "Server", "srv": true}
	if not G.playing: return {"name": "im Hauptmenü"}
	var st := {}; for k in G.STN: st[k] = float(G.S[k])
	return {"name": me(), "look": G.body_look(), "st": st, "lv": G.ovr()}
func _in(id: int) -> void: peers[id] = {"name": "...", "reg": "", "mode": "", "av": null, "veh": null}; _hello.rpc_id(id, _card())
func _out(id: int, quiet := false) -> void:
	if not peers.has(id): return
	var q: Dictionary = peers[id]; _drop(q); peers.erase(id); if not quiet: G.toast.emit("%s ist raus" % q.name)
	if foe == id: foe = 0; var F = main.fight_n; if F and is_instance_valid(F) and F.net: F.rx = true; F.finish(F.me, "Aufgabe (Verbindung weg)"); F.rx = false
func _drop(q: Dictionary) -> void:
	for k in ["av", "veh"]: if q.get(k) and is_instance_valid(q[k]): q[k].queue_free()
	q.av = null; q.veh = null
@rpc("any_peer", "call_remote", "reliable")
func _hello(c: Dictionary) -> void:
	var id := multiplayer.get_remote_sender_id(); if not peers.has(id): return
	if id == 1 and c.get("srv", false): srv = true; _drop(peers[1]); peers.erase(1); return
	var q: Dictionary = peers[id]; if ded: print("dabei: ", str(c.get("name", "?")).left(24))
	var neu: bool = c.has("look") and not q.has("look"); _drop(q); q.name = str(c.get("name", "?")).left(24)
	if c.get("look") is Dictionary: q.look = c.look; q.st = c.get("st", {}); q.lv = float(c.get("lv", 20)); if neu: G.toast.emit("%s ist dabei" % q.name)
	else: q.mode = ""
@rpc("any_peer", "call_remote", "unreliable_ordered")
func _pos(reg: String, md: String, p: Vector3, y: float, v: float, kd: String, c: Color, d: Dictionary) -> void:
	var id := multiplayer.get_remote_sender_id(); if not peers.has(id): return
	var q: Dictionary = peers[id]; q.reg = reg; q.mode = md; q.p = p; q.y = y; q.v = v; q.k = kd; q.col = c; q.d = d
@rpc("authority", "call_remote", "unreliable")
func _hour(h: float, d: int) -> void: if G.playing: G.S.hour = h; G.S.day = maxi(int(G.S.day), d)
## Mitspieler in der Stadt zeigen
func _show(id: int, dt: float) -> void:
	var q: Dictionary = peers[id]; if not G.playing or not is_instance_valid(G.player) or not q.has("look") or not q.has("p") or q.reg != G.world.region or q.mode not in ["walk", "veh"] or q.p.distance_to(G.player.global_position) > 600:
		if q.av or q.veh: _drop(q)
		return
	if q.mode == "veh" and Vehicle.SP.has(q.k):
		if q.av: q.av.queue_free(); q.av = null
		if q.veh and is_instance_valid(q.veh) and q.veh.kind != q.k: q.veh.queue_free(); q.veh = null
		if not q.veh or not is_instance_valid(q.veh): q.veh = Vehicle.make(q.k, q.col, q.p, q.y); q.veh.netp = q.d; q.veh.tmp = true; main.add_child(q.veh); q.veh.rider(q.look); _tag(q.veh, q.name, 2.1)
		if q.d.has("p") and q.d.has("v"): q.veh.netp = q.d
		return
	if q.veh: q.veh.queue_free(); q.veh = null
	if not q.av or not is_instance_valid(q.av):
		var a: Dictionary = q.look.duplicate(true); if a.get("outfit", "fight") == "fight": a.outfit = "male_casualsuit03" if a.get("sex", 0.0) < .5 else "female_casualsuit01"
		var n := Node3D.new(); main.add_child(n); n.global_position = q.p; var h := Human.new(); h.name = "h"; n.add_child(h); h.setup(a, {"expr": false}); _tag(n, q.name, 2.15); q.av = n
	var n: Node3D = q.av; if n.global_position.distance_to(q.p) > 8: n.global_position = q.p
	n.global_position = n.global_position.lerp(q.p, minf(1, dt * 11)); n.rotation.y = lerp_angle(n.rotation.y, q.y, minf(1, dt * 11)); n.get_node("h").loco(q.v)
func _tag(n: Node3D, t: String, y: float) -> void:
	var l := Label3D.new(); l.text = t; l.font = Kit.font(700); l.font_size = 64; l.pixel_size = .0032; l.position.y = y; l.billboard = BaseMaterial3D.BILLBOARD_ENABLED; l.outline_size = 14; l.visibility_range_end = 90; n.add_child(l)
# ---- Kampf gegen Mitspieler
func busy() -> bool: return not G.playing or main.busy or main.world.region != "bb" or (main.fight_n and is_instance_valid(main.fight_n)) or (main.trn and is_instance_valid(main.trn))
func challenge(id: int) -> void:
	if busy(): G.toast.emit("Das geht gerade nicht. Kämpfe laufen im Stahlwerk in Baden-Baden."); return
	if not peers.has(id) or not peers[id].has("look"): G.toast.emit("Der Mitspieler ist noch im Menü"); return
	asked = id; _ask.rpc_id(id); G.toast.emit("Herausforderung an %s ist raus" % peers[id].name)
@rpc("any_peer", "call_remote", "reliable")
func _ask() -> void:
	var id := multiplayer.get_remote_sender_id()
	if busy() or not peers.has(id) or not peers[id].has("look"): _answer.rpc_id(id, false); return
	G.ui.dialog("Herausforderung", "%s (Stärke %d) will im Stahlwerk gegen dich kämpfen. 3 Runden, 90 Sekunden." % [peers[id].name, int(peers[id].lv)], [["Annehmen", func(): G.ui.close(); _yes(id)], ["Ablehnen", func(): G.ui.close(); if peers.has(id): _answer.rpc_id(id, false)]])
func _yes(id: int) -> void:
	if not peers.has(id): G.toast.emit("Der Mitspieler ist weg"); return
	_answer.rpc_id(id, true); _go(id, 1)
@rpc("any_peer", "call_remote", "reliable")
func _answer(ok: bool) -> void:
	var id := multiplayer.get_remote_sender_id(); if id != asked: return
	asked = 0; if not ok: G.toast.emit("%s kann oder will gerade nicht" % peers[id].name); return
	_go(id, 0)
func _go(id: int, side: int) -> void:
	foe = id; var q: Dictionary = peers[id]; var look: Dictionary = q.look.duplicate(true); look.name = q.name
	var st := {}; for k in G.STN: st[k] = clampf(float(q.st.get(k, 20)), 1, 100)
	main.fight({"name": q.name, "nick": "", "look": look, "style": "mma", "lvl": q.lv, "place": "gym", "kind": "net", "rounds": 3, "len": 90.0, "purse": 0, "net": id, "st": st, "side": side, "lead": side == 0})
func fight_send(k: String, a: Array) -> void: if foe and peers.has(foe): (_fast if k == "pos" else _fm).rpc_id(foe, k, a)
func fight_end() -> void: foe = 0
@rpc("any_peer", "call_remote", "reliable")
func _fm(k: String, a: Array) -> void: _take(k, a)
@rpc("any_peer", "call_remote", "unreliable_ordered", 1)
func _fast(k: String, a: Array) -> void: _take(k, a)
func _take(k: String, a: Array) -> void:
	var F = main.fight_n; if multiplayer.get_remote_sender_id() != foe: return
	if F and is_instance_valid(F) and F.net and F.op: F.recv(k, a)
	elif k == "ready": early = true
var early := false
# ---- Raum im Internet: der Host bittet seinen Router um eine Freigabe, der Raum-Code enthaelt die Adresse und ein Kennwort
const VER := "17"
var code := ""        # Raum-Code, wenn der Weg offen ist
var stat := ""        # Stand fuer das Menue
var online := false
var key := 0
var log: Array = []   # Chat
var _ct := 0.0
var _th: Thread
var _up: UPNP
var _run := 0
func _auth(id: int, d: PackedByteArray) -> void:
	if not host: return
	var M := multiplayer as SceneMultiplayer; var q := d.get_string_from_utf8().split("|"); var pe := (M.multiplayer_peer as ENetMultiplayerPeer).get_peer(id)
	if q.size() == 2 and q[0] == VER and (int(q[1]) == key or Raum.near_ip(pe.get_remote_address())): M.complete_auth(id)
	else: M.disconnect_peer(id)
func _authing(id: int) -> void:
	if host: return
	var M := multiplayer as SceneMultiplayer; M.send_auth(id, ("%s|%d" % [VER, key]).to_utf8_buffer()); M.complete_auth(id)
func _open_way(mit_upnp := true) -> void:
	_close_way(); online = true; code = Treff.schoen(raum); _er = 0.0; stat = "Dein Raum wird angemeldet ..."; _run += 1; var r := _run
	_treff_auf(Treff.BASIS + "liste/" + Treff.kenn(raum)); treff.abo(Treff.BASIS + "r/" + Treff.kenn(raum)); _li = 0.0
	if oeff: treff.abo(Treff.BASIS + "wer")
	if not mit_upnp: _er = -INF; return
	if _th and _th.is_started(): _th.wait_to_finish()
	_th = Thread.new(); _th.start(_way.bind(r))
## Freigaben laufen nach 4 Stunden ab: rechtzeitig verlaengern. Klappt es noch nicht, alle 5 Minuten neu fragen
var _er := 0.0
func _erneuern(dt: float) -> void:
	if not online or not host: return
	_er += dt; if _er < (3600.0 if _up else 300.0) or (_th and _th.is_alive()): return
	_er = 0.0; if _th and _th.is_started(): _th.wait_to_finish()
	_th = Thread.new(); _th.start(_way.bind(_run))
func _way(r: int) -> void:
	var u := UPNP.new(); var ok := false; var ip := ""
	if u.discover(2500, 2) == UPNP.UPNP_RESULT_SUCCESS and u.get_gateway() and u.get_gateway().is_valid_gateway():
		ip = u.query_external_address()
		if ip != "" and not Raum.near_ip(ip):
			ok = u.add_port_mapping(PORT, PORT, "Stahlwerk", "UDP", 14400) == UPNP.UPNP_RESULT_SUCCESS or u.add_port_mapping(PORT, PORT, "Stahlwerk", "UDP", 0) == UPNP.UPNP_RESULT_SUCCESS
	_way_done.call_deferred(r, u if ok else null, ip)
func _way_done(r: int, u: UPNP, ip: String) -> void:
	if _th and _th.is_started(): _th.wait_to_finish()
	if r != _run or not host:
		if u: u.delete_port_mapping(PORT, "UDP")
		return
	if not u and _up: return     # Verlaengern hat gerade nicht geklappt, die alte Freigabe gilt noch
	if u: _up = u; _upip = ip
func _close_way() -> void:
	_run += 1; code = ""; stat = ""; online = false; _upip = ""
	if _up: _up.delete_port_mapping(PORT, "UDP"); _up = null
func _exit_tree() -> void:
	_close_way(); _treff_zu()
	if _th and _th.is_started(): _th.wait_to_finish()
# ---- Treffpunkt: Adressen tauschen, dann gleichzeitig aufeinander zu senden (so laesst jeder Router die Antwort des anderen rein)
var treff: Treff
var raum := ""
var oeff := false
var upnp := true      # im Test aus
var weg := {}         # eigene Adresse von aussen
var raeume := {}      # offene Raeume: kennung -> {n, c, p, m, t}
var _upip := ""
var _li := 0.0
var _jn := {}         # laufender Beitritt
var _stoss := []      # [ip, port, wie oft noch]
var _st := 0.0
var _wach := 0.0
var _gefragt := {}
var _wer := 0.0
var _schau := 0.0     # so lange bleibt die Liste ohne offenes Menue noch verbunden
func _treff_auf(w: String) -> void:
	_treff_zu(); treff = Treff.new(w); treff.post = _brief
func _treff_zu() -> void:
	if treff: treff.zu(); treff = null
	_stoss = []; _gefragt = {}
func _brief(t: String, d: PackedByteArray) -> void:
	if t == Treff.BASIS + "wer":
		if host and oeff: _li = minf(_li, randf_range(.1, 1.2) + maxf(0, 3.0 - (45.0 - _li)))
		return
	if t.begins_with(Treff.BASIS + "liste/"): _eintrag(t.get_slice("/", 3), Treff.klar(d))
	elif host and online and t == Treff.BASIS + "r/" + Treff.kenn(raum): _anklopfen(Treff.lies(raum, d))
	elif not _jn.is_empty() and t == str(_jn.th): _antwort(Treff.lies(_jn.c, d))
func _eintrag(k: String, q: Dictionary) -> void:
	if q.is_empty(): raeume.erase(k); return
	var c := Treff.sauber(str(q.get("c", ""))); if c == "" or Treff.kenn(c) != k or str(q.get("v", "")) != VER or (raeume.size() >= 40 and not raeume.has(k)): return
	raeume[k] = {"n": str(q.get("n", "?")).replace("\n", " ").left(24), "c": c, "p": clampi(int(q.get("p", 1)), 0, 12), "m": clampi(int(q.get("m", 8)), 1, 12), "t": float(q.get("t", 0))}
## nur Raeume, die sich in den letzten drei Minuten gemeldet haben
func offene() -> Array:
	_schau = 3.0
	var now := Time.get_unix_time_from_system(); var a := raeume.values().filter(func(q): return absf(now - q.t) < 180.0); a.sort_custom(func(x, y): return x.p > y.p); return a.slice(0, 12)
func _anklopfen(q: Dictionary) -> void:
	var n := str(q.get("n", "")); if n.length() != 16 or not n.is_valid_hex_number() or _gefragt.size() > 60: return
	var k := n + str(int(q.get("i", 0))); if _gefragt.has(k): return
	_gefragt[k] = 1; var wo := []
	for a in (q.a if q.get("a") is Array else []).slice(0, 4): if Treff.gueltig(a): _stoss.append([str(a[0]), int(a[1]), 14])
	if weg.get("ip", "") != "": wo.append([weg.ip, weg.aus])
	if _upip != "" and int(weg.get("aus", 0)) != PORT: wo.append([_upip, PORT])
	for x in Treff.eigene(true): wo.append([x, PORT])
	treff.sende(Treff.BASIS + "a/" + n, Treff.packe(raum, {"v": VER, "a": wo, "l": Treff.eigene(false), "voll": peers.size() >= (12 if ded else 7)}))
func _suche(c: String) -> void:
	weg = Treff.aussen(0); if weg.get("ip", "") == "" : G.toast.emit("Keine Verbindung zum Internet"); return
	var n := Crypto.new().generate_random_bytes(8).hex_encode(); _jn = {"c": c, "n": n, "th": Treff.BASIS + "a/" + n, "wo": [], "k": -1, "i": 0, "t": 14.0, "f": 0.0}
	_treff_auf(""); treff.abo(_jn.th); key = Treff.wort(c); G.toast.emit("Ich suche den Raum ...")
func _frage() -> void:
	var a := [[weg.ip, weg.aus]]; for x in Treff.eigene(true): a.append([x, weg.port])
	_jn.i += 1; _jn.f = 2.0; treff.sende(Treff.BASIS + "r/" + Treff.kenn(_jn.c), Treff.packe(_jn.c, {"n": _jn.n, "i": _jn.i, "a": a}))
func _antwort(q: Dictionary) -> void:
	if q.is_empty() or _jn.k >= 0: return
	if str(q.get("v", "")) != VER: stop(); G.toast.emit("Der Raum hat Version %s, du hast %s" % [str(q.get("v", "?")).left(6), VER]); return
	if q.get("voll", false): stop(); G.toast.emit("Der Raum ist voll"); return
	var wo := []; var six := Treff.eigene(true).size() > 0; var gleich := false
	for a in (q.a if q.get("a") is Array else []).slice(0, 6):
		if not Treff.gueltig(a): continue
		if str(a[0]) == str(weg.ip): gleich = true
		if six or not ":" in str(a[0]): wo.append([str(a[0]), int(a[1])])
	if gleich and q.get("l") is Array: for x in q.l.slice(0, 3): if Treff.gueltig([x, PORT]): wo.push_front([str(x), PORT])
	if wo.is_empty(): return
	_jn.wo = wo; _jn.k = 0; _versuch()
func _versuch() -> void:
	var z: Array = _jn.wo[_jn.k]; if multiplayer.multiplayer_peer: multiplayer.multiplayer_peer.close()
	_jn.t = 5.0; _frage(); var e := ENetMultiplayerPeer.new()
	if e.create_client(z[0], z[1], 0, 0, 0, weg.port) != OK: _jn.t = 0.0; return
	multiplayer.multiplayer_peer = e; print("Versuch %d von %d" % [_jn.k + 1, _jn.wo.size()])
func _treff(dt: float) -> void:
	if not treff: return
	treff.tick(dt)
	if host and online:
		stat = ("Dein Raum ist offen und steht in der Liste. Freunde kommen auch mit diesem Code rein:" if oeff else "Dein Raum ist offen. Schick deinen Freunden diesen Code:") if treff.da() else "Dein Raum wird angemeldet ..."
		_li -= dt; _st -= dt; _wach -= dt
		if _li <= 0 and treff.da():
			_li = 45.0; _gefragt = {}
			if oeff: treff.sende(Treff.BASIS + "liste/" + Treff.kenn(raum), JSON.stringify({"n": ("Server" if ded else me()).left(24), "c": raum, "v": VER, "p": peers.size() + (0 if ded else 1), "m": 12 if ded else 8, "t": int(Time.get_unix_time_from_system())}).to_utf8_buffer(), true)
		var h: ENetConnection = (multiplayer.multiplayer_peer as ENetMultiplayerPeer).host
		if _wach <= 0 and weg.get("stun", []).size() == 2: _wach = 12.0; h.socket_send(weg.stun[0], weg.stun[1], Treff._stun_frage())
		if _st <= 0 and _stoss.size():
			_st = .2; for q in _stoss: h.socket_send(q[0], q[1], PackedByteArray([255])); q[2] -= 1
			_stoss = _stoss.filter(func(q): return q[2] > 0)
	elif _jn.is_empty():
		_schau -= dt; _wer -= dt
		if _wer <= 0 and treff.da(): _wer = 15.0; treff.sende(Treff.BASIS + "wer", PackedByteArray([49]))
		if _schau <= 0: _treff_zu()
	else:
		_jn.t -= dt; _jn.f -= dt
		if _jn.f <= 0 and treff.da() and (_jn.k < 0 or _jn.t > 2.5): _frage()
		if _jn.t > 0: return
		if _jn.k < 0: var da := treff.da(); stop(); G.toast.emit("Den Raum gibt es gerade nicht. Stimmt der Code?" if da else "Der Treffpunkt im Internet antwortet nicht. Versuch es gleich noch mal."); return
		_jn.k += 1; if _jn.k >= _jn.wo.size(): stop(); G.toast.emit("Eure Router lassen keine direkte Verbindung zu. Lass mal jemand anderen den Raum öffnen."); return
		_versuch()
# ---- Chat
func say(t: String) -> void:
	t = t.strip_edges().left(140); if t == "" or not on: return
	_line(me(), t); _chat.rpc(t)
@rpc("any_peer", "call_remote", "reliable")
func _chat(t: String) -> void:
	var id := multiplayer.get_remote_sender_id(); if not peers.has(id): return
	var now := Time.get_ticks_msec(); if now - int(peers[id].get("ct", -9999)) < 400: return
	peers[id].ct = now; _line(str(peers[id].name), t.left(140))
func _line(n: String, t: String) -> void:
	t = t.replace("\n", " "); log.append("%s: %s" % [n, t]); if log.size() > 8: log.pop_front()
	G.toast.emit("%s: %s" % [n, t])
## zum Mitspieler springen
func goto_(id: int) -> void:
	if not peers.has(id) or not peers[id].has("p") or peers[id].reg != G.world.region or G.player.mode != "walk" or main.busy: G.toast.emit("Das geht gerade nicht"); return
	main.travel(peers[id].p + Vector3(1.5, .3, 1.5))
