def sub(p,L):
    s=open(p).read()
    for a,b in L:
        assert s.count(a)==1,(p,s.count(a),a[:90]); s=s.replace(a,b)
    open(p,"w").write(s)
s=open("scripts/street.gd").read()
i=s.index('		"kampf":\n'); j=s.index("func _geh("); 
s=s[:i]+'''		"kampf":
			if o.has("sp"): _spez(o, h, null, dt); return
			var d := pp - h.global_position; d.y = 0; var L := d.length(); var du: bool = o.get("duell", false)
			if o.t <= 0 or L > 16 or o.hp < 28 and not du or G.player.mode != "walk": o.duell = false; o.s = ""; _los(o, pp); return
			if ziel == null and not o.get("crew", false): ziel = h
			_ran(o, h, d, L, null, dt)
		"folgt":
			if o.has("sp"): _spez(o, h, ziel, dt); return
			if is_instance_valid(ziel) and ziel != h:
				var z := st(ziel)
				if z.hp > 0 and not z.tot and z.s != "liegt" and not z.get("crew", false) and ziel.global_position.distance_to(pp) < 22 and G.player.mode == "walk":
					var d2 := ziel.global_position - h.global_position; d2.y = 0; _ran(o, h, d2, d2.length(), ziel, dt); return
				if z.tot or z.hp <= 0 or ziel.global_position.distance_to(pp) > 25: ziel = null
			else: ziel = null
			var b := G.player.global_basis; var i := posmod(h.get_instance_id(), 5) - 2; var g := pp + b.z * 1.7 * (1 if (-G.player.cam.global_basis.z).dot(b.z) < 0 else -1) + b.x * i * .7; var w := g - h.global_position; w.y = 0; var E := w.length()
			if (E > 40 or absf(g.y - h.global_position.y) > 5 and E > 8) and G.player.mode == "walk": _setz(h, g + Vector3(0, .2, 0)); return
			if E > .7: _geh(h, w / E * (5.2 if E > 6 else 3.4 if E > 3 else 1.5), dt); h.play("run" if E > 3 else "walk", 1.0, .2); h.global_rotation.y = lerp_angle(h.global_rotation.y, atan2(w.x, w.z), minf(1, dt * 7))
			else: h.play("idle", 1.0, .25)
		"heim":  # Npc geht zurueck an seinen Platz
			var n: Node3D = h.get_parent(); var d: Vector3 = o.home - h.global_position; d.y = 0
			if d.length() < .15 or o.t < -14: _setz(h, o.home); h.rotation = Vector3.ZERO; h.play((n as Npc).clip); o.s = ""; o.hp = 130.0 if o.has("spez") else 100.0; o.bein = 0; o.wo = []; h.lean = Vector3.ZERO; n.set_process(true); return
			_geh(h, d.normalized() * minf(1.2, d.length() * 3 + .2), dt); h.play("walk"); h.global_rotation.y = lerp_angle(h.global_rotation.y, atan2(d.x, d.z), .12)
## heranlaufen und zuschlagen; zh null heisst: Ziel ist der Spieler
func _ran(o: Dictionary, h: Human, d: Vector3, L: float, zh: Human, dt: float) -> void:
	h.global_rotation.y = lerp_angle(h.global_rotation.y, atan2(d.x, d.z), minf(1, dt * 8)); o.cd = o.get("cd", .5) - dt; var f := d / maxf(L, .01)
	if o.has("hit"):
		o.hit -= dt
		if o.hit <= 0:
			o.erase("hit")
			if L < 1.45:
				if zh: Sfx.at("hit", zh.bpos("head")); wound(zh, "kopf", "head", randf_range(9, 15), f, "faust")
				else: _autsch(h, f)
	var r := 1.15; if o.has("spez") and Freunde.SP[o.spez].has("leap") and o.get("spn", 1) <= 0: r = 2.6
	if L > r: _geh(h, f * (3.4 if L > 3 else 1.5) * (1.0 - .5 * o.bein), dt); h.play("run" if L > 3 else "stance", 1.0, .15)
	else:
		h.play("stance", 1.0, .15)
		if o.cd <= 0:
			o.spn = o.get("spn", 1) - 1
			if o.has("spez") and o.spn < 0: o.spn = randi_range(2, 3); o.cd = 1.6; _sp_start(o, h, o.spez); return
			var c: String = ["jab", "cross", "hookL", "hookR"].pick_random(); h.do(c, 1.15); o.hit = Human.contact(c) / 1.15; o.cd = randf_range(.75, 1.7); Sfx.at("swish", h.global_position, -8)
# ---------------------------------------------------------------- Spezialschlaege
var ich := {}
var sp_cd := 0.0
var ziel: Human
func duell(h: Human) -> void:
	var o := st(h); o.duell = true; o.crew = false; o.hp = 130.0; o.s = "kampf"; o.t = 120.0; o.cd = 1.2; o.spn = 0; h.get_parent().set_process(false); if cur != "faust": equip("faust")
	G.toast.emit("%s zeigt dir: %s. Gewinne, dann gehört der Schlag dir." % [o.spez, Freunde.SP[o.spez].n])
func _sp_start(o: Dictionary, h: Human, k: String) -> void:
	o.sp = {"k": k, "i": 0, "y": h.global_rotation.y}; _sp_hit(o, h); laut(h, "au")
	if Freunde.SP[k].has("slow"): Engine.time_scale = .32; get_tree().create_timer(1.3, true, false, true).timeout.connect(func(): if Engine.time_scale == .32: Engine.time_scale = 1.0)
func _sp_hit(o: Dictionary, h: Human) -> void:
	var q: Array = Freunde.SP[o.sp.k].h[o.sp.i]; var T: float
	if q[0] == "": T = .42 / q[1]
	else: h.do(q[0], q[1]); T = Human.contact(q[0]) / q[1]
	o.sp.T = T; o.sp.t = 0.0; o.sp.da = false; Sfx.at("swish", h.global_position, -2, .8)
func _spez(o: Dictionary, h: Human, zh: Human, dt: float) -> void:
	var S: Dictionary = Freunde.SP[o.sp.k]; var q: Array = S.h[o.sp.i]; o.sp.t += dt; var u: float = o.sp.t / o.sp.T; var me: bool = h == G.player.hum; var f: Vector3; var L := 9.0; var tr := {}
	if me: f = -G.player.cam.global_basis.z; tr = _pick(G.player.cam.global_position, f, S.r + .55, .34); L = 0.0 if tr.size() else 9.0; f = Vector3(f.x, 0, f.z).normalized()
	else: var zp: Vector3 = zh.global_position if is_instance_valid(zh) else G.player.global_position; var d := zp - h.global_position; d.y = 0; L = d.length(); f = d / maxf(L, .01)
	if S.has("leap") and u < 1.0 and L > .95:
		if me: G.player.velocity.x = f.x * S.leap; G.player.velocity.z = f.z * S.leap
		else: _geh(h, f * S.leap, dt)
	if S.has("spin") and not me: h.global_rotation.y = atan2(f.x, f.z) + TAU * smoothstep(0, 1, minf(1, u))
	elif not me: h.global_rotation.y = atan2(f.x, f.z)
	if q[0] == "": h.lean = Vector3(sin(minf(1, u * .5) * PI) * .75, 0, 0)
	if u >= 1.0 and not o.sp.da:
		o.sp.da = true; var dm: float = q[2] if q[2] > 0 else [12, 24, 40, 75].pick_random(); var st_: Vector3 = f * q[4] + Vector3(0, q[5], 0); var last: bool = o.sp.i == S.h.size() - 1; var b: String = {"kopf": "head", "rumpf": "chest", "bein": "ulegR"}[q[3]]
		if me: dm *= .75 + G.S.str * .008; if tr.size(): zh = tr.h
		if (me and tr.size()) or (not me and L < S.r + .3):
			if zh: Sfx.at("hit2", zh.bpos(b), 3); if me: ziel = zh; G.player.shake = .3
			else: _autsch(h, f, dm * .55, st_)
			if zh: var z := st(zh); z.v = st_; wound(zh, q[3], b, dm, f, "spez" if last else "faust"); if dm > 25 and q[3] == "kopf": _blut(zh.bpos("head"), f, .7)
	if u >= 1.25 or q[0] == "" and u >= 2.0:
		if o.sp.i < S.h.size() - 1: o.sp.i += 1; _sp_hit(o, h)
		elif u >= 1.7: h.lean = Vector3.ZERO; o.erase("sp")
func _setz(h: Human, p: Vector3) -> void:
	if h.get_parent() is Npc: h.get_parent().global_position = p; h.position = Vector3.ZERO
	else: h.global_position = p
'''+s[j:]
open("scripts/street.gd","w").write(s)
sub("scripts/street.gd",[
('n.y = r.position.y if r.size() else p.y; h.global_position = n\n','n.y = r.position.y if r.size() else p.y; _setz(h, n)\n'),
('"wund": [], "wo": []}; return V[k]','"wund": [], "wo": [], "home": h.get_parent().global_position if npc else Vector3.ZERO}; return V[k]'),
('	elif art == "auto" or d > 30','	elif art in ["auto", "spez"] or d > 30'),
('		if is_instance_valid(G.main.traffic): G.main.wanted(1)\n','		if is_instance_valid(G.main.traffic) and not o.npc: G.main.wanted(1)\n		if o.get("duell", false): _gewonnen(o)\n'),
('	h.ik.clear(); h.act = ""; o.rag','	h.ik.clear(); h.act = ""; h.lean = Vector3.ZERO; o.erase("sp"); o.erase("hit"); if o.npc: h.get_parent().collision_layer = 0; h.get_parent().set_process(false)\n	o.rag'),
('o.rag = null; h.global_position = r.position if r.size() else Vector3(p.x, G.world.height(p.x, p.z), p.z)','o.rag = null; _setz(h, r.position if r.size() else Vector3(p.x, G.world.height(p.x, p.z), p.z)); if o.npc: h.get_parent().collision_layer = 8'),
('	var h: Human = o.h; var nah :=','	var h: Human = o.h\n	if o.get("crew", false): o.s = "folgt"; return\n	var nah :='),
('	if o.npc: o.s = "heim"','	if o.get("crew", false): o.s = "folgt"; return\n	if o.npc: o.s = "heim"'),
('func _autsch(h: Human, f: Vector3) -> void:','func _autsch(_h: Human, f: Vector3, dm := 0.0, st_ := Vector3.ZERO) -> void:'),
('	hurt_t = .25; var d: float = randf_range(4, 8) * (1.2','	hurt_t = .25; var d: float = (dm if dm > 0 else randf_range(4, 8)) * (1.2'),
('G.player.velocity += f * 1.6;','G.player.velocity += f * 1.6 + st_;'),
('	out = true; var p := G.player; p.mode = "off"; await','	for k in V:\n		if V[k].get("duell", false): V[k].duell = false; _los(V[k], G.player.global_position); G.S.hp = 40.0; G.player.shake = 1.0; G.toast.emit(V[k].spez + ": Stark gekämpft. Versuch es gleich nochmal."); return\n	out = true; var p := G.player; p.mode = "off"; await'),
('		elif e.is_action_pressed("kickL"): _box("lowR", "footR")\n','''		elif e.is_action_pressed("kickL"): _box("lowR", "footR")
		elif e.is_action_pressed("special"):
			if G.S.get("sp", "") == "": G.toast.emit("Du kannst noch keinen Spezialschlag. Besieg einen deiner Leute in der Stadt.")
			elif sp_cd <= 0 and not ich.has("sp") and G.player.puste > 15: sp_cd = 2.5; G.player.puste -= 15; hit_t = -1; cd = .8; up_t = 0; _sp_start(ich, G.player.hum, G.S.sp)
'''),
('	schrei_t -= dt\n','	schrei_t -= dt; sp_cd -= dt; if ich.has("sp"): _spez(ich, G.player.hum, null, dt)\n'),
('# ---------------------------------------------------------------- Spieler steckt ein\n','''func _gewonnen(o: Dictionary) -> void:
	o.duell = false; if not G.S.has("spez"): G.S.spez = []
	if o.spez not in G.S.spez: G.S.spez.append(o.spez)
	G.S.sp = o.spez; G.S.fame += 1; G.toast.emit("Gewonnen! Neuer Spezialschlag auf Taste R: " + Freunde.SP[o.spez].n); G.save(true)
# ---------------------------------------------------------------- Spieler steckt ein
'''),
('	wound(q.h, q.z, q.b, d, f, "faust")\n' if False else '\n	wound(q.h, q.z, q.b, d, f, "faust")','\n	ziel = q.h; wound(q.h, q.z, q.b, d, f, "faust")'),
('"zu": 0.0,','') if False else ('## Wer es mitbekommt','## Wer es mitbekommt'),
])
sub("scripts/main.gd",[("street = Street.new(); add_child(street); park()","street = Street.new(); add_child(street); street.add_child(Freunde.new()); park()")])
sub("scripts/traffic.gd",[('	if not hard and h.has_meta("dodge"): p += h.get_meta("dodge")\n','	if not hard and h.has_meta("dodge"):\n		p += h.get_meta("dodge"); var bo: Vector3 = h.get_meta("dodge"); if bo.length() > .6: var bq := PhysicsRayQueryParameters3D.create(Vector3(p.x, h.global_position.y + 1.0, p.z), Vector3(p.x, h.global_position.y - 2.5, p.z), 1 | 4); var br := get_world_3d().direct_space_state.intersect_ray(bq); if br.size(): p.y = br.position.y\n')])
sub("scripts/ui.gd",[('			_rows(x, l)\n		"Fahrzeuge":','			for k in S.get("spez", []): l.append(["Spezialschlag: " + Freunde.SP[k].n + "   (von %s)" % k, "Taste R" if S.get("sp", "") == k else "auswählen", _spezial.bind(k)])\n			_rows(x, l)\n		"Fahrzeuge":'),('func _alle_waffen() -> void:','func _spezial(k: String) -> void: G.S.sp = k; phone("Waffen")\nfunc _alle_waffen() -> void:'),('["Block / Ausweichen"','["Straße: Spezialschlag (von deinen Leuten)", "R"], ["Block / Ausweichen"')])
