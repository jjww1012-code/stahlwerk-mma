import re
def P(f,L):
    s=open("scripts/"+f).read()
    for a,b in L:
        n=s.count(a)
        if n!=1: print("!!",f,n,a[:90]); continue
        s=s.replace(a,b)
    open("scripts/"+f,"w").write(s)
P("street.gd",[
 ("	for n in get_tree().get_nodes_in_group(\"npc\"): if n.global_position.distance_squared_to(c) < 14400 and n.is_visible_in_tree(): o.append(n.hum)\n	return o\n","	for n in get_tree().get_nodes_in_group(\"npc\"): if n.global_position.distance_squared_to(c) < 14400 and n.is_visible_in_tree(): o.append(n.hum)\n	if Net.on: o.append_array(Net.live.leute(c))\n	return o\n"),
 ("	if not is_instance_valid(h): return\n	var o := st(h)\n	if h.ragdoll and is_instance_valid(o.rag)","	if not is_instance_valid(h): return\n	if Net.on and Net.live.treffer(h, z, b, d, f, art): return\n	var o := st(h); if von: o.fremd = von\n	else: o.erase(\"fremd\")\n	if h.ragdoll and is_instance_valid(o.rag)"),
 ("		if is_instance_valid(G.main.traffic) and not o.npc: G.main.wanted(1)\n","		if is_instance_valid(G.main.traffic) and not o.npc:\n			if von: Net.live.zu(von, \"gesucht\", [])\n			else: G.main.wanted(1)\n"),
 ("func _blut(p: Vector3, f: Vector3, viel := 1.0) -> void:\n","func _blut(p: Vector3, f: Vector3, viel := 1.0) -> void:\n	Net.live.ev(\"blut\", [p, f, viel])\n"),
 ("func _lache(p: Vector3) -> void:\n","func _lache(p: Vector3) -> void:\n	Net.live.ev(\"lache\", [p])\n"),
 ("	if not h.sk or not h.B.idx.has(b): return\n	var o := st(h); if o.wund","	if not h.sk or not h.B.idx.has(b): return\n	if Net.on and not Net.live.echo: Net.live.ev(\"wunde\", [Net.live.ref(h), b, h.bone(b).affine_inverse() * p, f, s])\n	var o := st(h); if o.wund"),
 ("	if w == \"schrei\": schrei_t = .22\n","	if w == \"schrei\": schrei_t = .22\n	if Net.on and not Net.live.echo: Net.live.ev(\"laut\", [Net.live.ref(h), w])\n"),
 ("		_spur(m, o + f * minf(L, q.d if q.size() else L))\n","		var en: Vector3 = o + f * minf(L, q.d if q.size() else L); _spur(m, en); Net.live.ev(\"spur\", [m, en, q.is_empty() and r.size() > 0])\n"),
 ("	Sfx.at(\"gun\", m, 6, {\"pistole\": 1.15, \"flinte\": .62, \"gewehr\": .95}[cur]);","	Net.live.ev(\"schuss\", [cur, m]); Sfx.at(\"gun\", m, 6, {\"pistole\": 1.15, \"flinte\": .62, \"gewehr\": .95}[cur]);"),
 ("swing = 0.0; swung = false; cd = W.bat.cd;","swing = 0.0; swung = false; cd = W.bat.cd; Net.live.ev(\"schlag\", []);"),
 ("	if c is Vehicle: c.hp = maxf(0, c.hp - W[cur].d * .22);","	if c is Vehicle: c.hp = maxf(0, c.hp - W[cur].get(\"d\", 20.0) * .22);"),
 ("	var h: Human = o.h; o.t -= dt; var pp: Vector3 = G.player.global_position\n","	var h: Human = o.h; o.t -= dt; var pp: Vector3 = G.player.global_position; var fr: bool = o.has(\"fremd\")\n	if fr and not Net.peers.has(o.fremd): o.erase(\"fremd\"); fr = false\n	if fr: pp = Net.peers[o.fremd].get(\"p\", pp)\n"),
 ("or o.hp < 28 and not du or G.player.mode != \"walk\":","or o.hp < 28 and not du or not fr and G.player.mode != \"walk\":"),
 ("			if ziel == null and not o.get(\"crew\", false): ziel = h\n","			if ziel == null and not fr and not o.get(\"crew\", false): ziel = h\n"),
 ("				else: _autsch(h, f)\n","				elif o.has(\"fremd\"): Net.live.zu(o.fremd, \"autsch\", [f])\n				else: _autsch(h, f)\n"),
 ("var V := {}             # Opfer","var von := 0            # Mitspieler, der gerade trifft (0: man selbst)\nvar V := {}             # Opfer"),
 ("func _spur(a: Vector3, b: Vector3) -> void:\n","func blitz(p: Vector3) -> void: fl_t = .05; flash.global_position = p\nfunc _spur(a: Vector3, b: Vector3) -> void:\n"),
])
P("luft.gd",[
 ("static func boom(p: Vector3, r: float) -> void:\n","static func boom(p: Vector3, r: float, echt := true) -> void:\n	if echt: Net.live.ev(\"boom\", [p, r])\n"),
 ("Sfx.at(\"fall\", p, 6, .5); var st = G.main.street\n","Sfx.at(\"fall\", p, 6, .5); n.get_tree().create_timer(5).timeout.connect(n.queue_free); var st = G.main.street\n	if not echt: return\n"),
 ("	G.main.wanted(2); n.get_tree().create_timer(5).timeout.connect(n.queue_free)","	G.main.wanted(2)"),
 ("func start() -> void:\n","## nur ansehen: Fluggeraet eines Mitspielers\nfunc puppe() -> void:\n	over = true; add_child(body); set_physics_process(false); set_process_unhandled_input(false)\n	match kind:\n		\"plane\": _plane()\n		\"heli\": _heli()\n		\"drone\": _drone()\n	snd = Sfx.loop3(\"bike\" if kind != \"plane\" else \"car\", self, 22.0); snd.volume_db = -8; snd.pitch_scale = {\"plane\": 1.0, \"heli\": .55, \"drone\": 1.8}[kind]\nfunc start() -> void:\n	Live.flug = self\n"),
])
P("traffic.gd",[
 ("static func now() -> float: return 7 * 3600.0 + fmod(Time.get_unix_time_from_system(), 13 * 3600.0)","static func now() -> float: return 7 * 3600.0 + fmod(Net.zeit(), 13 * 3600.0)"),
 ("if nearp.is_empty() or peds.size() >= maxp: break","if nearp.is_empty() or peds.size() + Net.live.zahl(0) >= maxp: break"),
 ("cars.size() < (maxc if not night else 6)","cars.size() + Net.live.wl.size() < (maxc if not night else 6)"),
 ("	for q in buses.values(): tv = minf(tv, _gap(q.n","	for q in Net.live.wl: if is_instance_valid(q): tv = minf(tv, _gap(q.global_position - o, f, look, q.v if q.global_basis.z.dot(f) > .3 else 0.0))\n	if Net.on:\n		for q in Net.peers.values(): if q.has(\"p\") and q.get(\"reg\", \"\") == G.world.region: tv = minf(tv, _gap(q.p - o, f, look, maxf(q.v, 0) if q.mode == \"veh\" else 0.0))\n	for q in buses.values(): tv = minf(tv, _gap(q.n"),
 ("h.setup(Looks.rnd(rn.randi_range(1, 400), \"npc\"), {\"layers\": 6, \"expr\": false});","var sl := rn.randi_range(1, 400); h.set_meta(\"look\", sl); h.setup(Looks.rnd(sl, \"npc\"), {\"layers\": 6, \"expr\": false});"),
])
P("theft.gd",[
 ("		for c in tr.cars:\n","		for c in tr.cars + Net.live.wl:\n			if not is_instance_valid(c): continue\n"),
 ("G.main.traffic.cars.erase(c); c.queue_free()\n","Net.live.geklaut(c); G.main.traffic.cars.erase(c); c.queue_free()\n"),
])
P("ort_bahn.gd",[
 ("static func jetzt() -> float: return Time.get_ticks_msec() * .001 + vor","static func jetzt() -> float: return fmod(Net.zeit(), 1.0e7) + vor"),
 ("	func _ready() -> void:\n		physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF; OrtBahn._mats();","	func _ready() -> void:\n		Live.bahn = self; physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF; OrtBahn._mats();"),
])
P("net.gd",[
 ("const VER := \"18\"","const VER := \"19\""),
 ("var uhr := 12.0\n","var uhr := 12.0\nvar live := Live.new()\nvar versatz := 0.0     # Unterschied zur Uhr des Hosts\n## gemeinsame Uhr: Busse, Bergbahn und Aufwinde haengen nur daran\nfunc zeit() -> float: return Time.get_unix_time_from_system() + versatz\nfunc _init() -> void: live.N = self; live.name = \"live\"; add_child(live)\n"),
 ("	_t = .066; var P := G.player; var F = main.fight_n; var md = \"fight\" if F and is_instance_valid(F) else P.mode; var d := {}; var p := P.global_position; var y := P.rotation.y; var v = P.spd; var kd := \"\"; var c := Color.WHITE\n	if md == \"veh\" and P.veh: var V: Vehicle = P.veh; p = V.global_position; y = V.yaw; kd = V.kind; c = V.col; d = {\"p\": p, \"y\": y, \"v\": V.v, \"s\": V.steer, \"w\": V.whl, \"x\": V.global_basis.get_euler().x}\n	_pos.rpc(G.world.region, md, p, y, v, kd, c, d)\n	if host and _h <= 0: _h = 4.0; _hour.rpc(float(G.S.hour), int(G.S.day))","	_t = .05; var a := live.figur(); _pos.rpc(G.world.region, a[0], a[1], a[2], a[3], a[4], a[5], a[6])\n	if host and _h <= 0: _h = 1.0; _hour.rpc(G.hr(), int(G.S.day), zeit())"),
 ("_h = 4.0; _hour.rpc(uhr, tag)","_h = 1.0; _hour.rpc(uhr, tag, zeit())"),
 ("func _hour(h: float, d: int) -> void: if G.playing: G.S.hour = h; G.S.day = maxi(int(G.S.day), d)","func _hour(h: float, d: int, z: float) -> void:\n	var a := z - Time.get_unix_time_from_system(); versatz = a if absf(a - versatz) > .5 else lerpf(versatz, a, .1)\n	if G.playing: G.S.hour = h; G.S.day = maxi(int(G.S.day), d)\n@rpc(\"any_peer\", \"call_remote\", \"unreliable_ordered\", 2)\nfunc _welt(reg: String, L: Array) -> void: if not ded: live.nimm(multiplayer.get_remote_sender_id(), reg, L)\n@rpc(\"any_peer\", \"call_remote\", \"reliable\", 3)\nfunc _ev(k: String, a: Array) -> void: if not ded: live.hoere(multiplayer.get_remote_sender_id(), k, a)"),
 ("q.reg != G.world.region or q.mode not in [\"walk\", \"veh\"] or q.p.distance_to(G.player.global_position) > 600:\n		if q.av or q.veh: _drop(q)","q.reg != G.world.region or q.mode == \"\" or q.p.distance_to(G.player.global_position) > (4000 if q.mode == \"para\" else 700):\n		if q.av or q.veh or q.get(\"fl\"): _drop(q)"),
 ("		if q.av: q.av.queue_free(); q.av = null\n","		live.raeume(q)\n"),
 ("	for k in [\"av\", \"veh\"]: if q.get(k) and is_instance_valid(q[k]): q[k].queue_free()\n","	live.raeume(q)\n	for k in [\"av\", \"veh\"]: if q.get(k) and is_instance_valid(q[k]): q[k].queue_free()\n"),
])
s=open("scripts/net.gd").read()
a=s.index("	if not q.av or not is_instance_valid(q.av):\n		var a: Dictionary = q.look"); b=s.index("func _tag(n: Node3D")
s=s[:a]+"	live.zeig(q, dt)\n"+s[b:]; open("scripts/net.gd","w").write(s)
P("game.gd",[("func hr() -> float: return 13.0 if cfg.day else float(S.hour)","func hr() -> float: return 13.0 if cfg.day and (not Net.on or Net.host) else float(S.hour)")])
