def sub(p,L):
    s=open(p).read()
    for a,b in L:
        assert s.count(a)==1,(p,s.count(a),a[:90]); s=s.replace(a,b)
    open(p,"w").write(s)
import sys
sub("scripts/street.gd",[
(''' b.push(Transform3D(Basis(Vector3.RIGHT, -.24), Vector3(0, -.012, .012))) if b.has_method("push") else null
''',''' b.xf = Transform3D(Basis(Vector3.RIGHT, -.24), Vector3(0, -.012, .012))
'''),
('''			if b.has_method("pop"): b.pop()
''','''			b.xf = Transform3D()
'''),
('''	var o := st(h); if o.tot and h.ragdoll: if is_instance_valid(o.rag) and o.rag.rb.has(b): o.rag.rb[b].apply_impulse(f * minf(d, 60) * .35); 
	if o.tot: return
''','''	var o := st(h)
	if h.ragdoll and is_instance_valid(o.rag) and o.rag.rb.has(b): o.rag.rb[b].apply_impulse(f * minf(d, 60) * .4)
	if o.tot: return
'''),
('''	if h.ragdoll: if is_instance_valid(o.rag) and o.rag.rb.has(b): o.rag.rb[b].apply_impulse(f * minf(d, 60) * .5); if o.hp > 0: return
''','''	if h.ragdoll and o.hp > 0: return
'''),
('''	elif d > 30 and (z''','''	elif art == "auto" or d > 30 and (z'''),
('''	var o := []; if is_instance_valid(G.main.traffic): for h in G.main.traffic.peds: if is_instance_valid(h): o.append(h)
''','''	var o := []
	if is_instance_valid(G.main.traffic):
		for h in G.main.traffic.peds: if is_instance_valid(h): o.append(h)
'''),
('''				o.hit -= dt; if o.hit <= 0: o.erase("hit"); if L < 1.45: _autsch(h, d / maxf(L, .01))
''','''				o.hit -= dt
				if o.hit <= 0:
					o.erase("hit"); if L < 1.45: _autsch(h, d / maxf(L, .01))
'''),
('''				h.play("stance", 1.0, .15); if o.cd <= 0: var c''','''				h.play("stance", 1.0, .15)
				if o.cd <= 0: var c'''),
('''G.player.mode == "walk": o.s = "kampf"; o.t = 25.0; if o.npc: h.get_parent().set_process(false)
''','''G.player.mode == "walk":
		o.s = "kampf"; o.t = 25.0; if o.npc: h.get_parent().set_process(false)
'''),
('''	hurt_t = .25; var d: float = randf_range(4, 8) * (1.2 - G.S.def * .006); if Input.is_action_pressed("block"): d *= .3; Sfx.play("block"); return
''','''	hurt_t = .25; var d: float = randf_range(4, 8) * (1.2 - G.S.def * .006)
	if Input.is_action_pressed("block"): d *= .25; Sfx.play("block")
'''),
('''G.S.money -= c; for k in V: if V[k].s == "kampf": V[k].s = ""; _los(V[k], p.global_position)
''','''G.S.money -= c
	for k in V: if V[k].s == "kampf": _los(V[k], p.global_position)
'''),
('''G.player.velocity += -f * -1.6; Sfx.play("hit", -2); if h: pass
''','''G.player.velocity += f * 1.6; Sfx.play("hit", -2)
'''),
('''	if q.is_empty(): var r := _wall(p.cam.global_position, -p.cam.global_basis.z, W.bat.r); if r.size(): Sfx.at("crash", r.position, -10, 1.5); p.shake = .3; if r.collider.has_meta("bump"): r.collider.get_meta("bump").call(null, -p.cam.global_basis.z * 2)
	else: Sfx.at''','''	if q.is_empty():
		var r := _wall(p.cam.global_position, -p.cam.global_basis.z, W.bat.r); if r.is_empty(): return
		Sfx.at("crash", r.position, -10, 1.5); p.shake = .3; if r.collider.has_meta("bump"): r.collider.get_meta("bump").call(null, -p.cam.global_basis.z * 2)
	else:
		Sfx.at'''),
('''; G.S.str = minf(100, G.S.str + .01); G.main.wanted(1) if V.get(q.h.get_instance_id(), {}).get("hp", 1) <= 0 else null
''','''; G.S.str = minf(100, G.S.str + .01)
'''),
('''	while s <= e.len: var a := Roads.at(e, s); var d: float = Vector2(a[0].x - q.x, a[0].z - q.z).length(); if d < bd: bd = d; b = s
	s += 1.0
''','''	while s <= e.len:
		var a := Roads.at(e, s); var d: float = Vector2(a[0].x - q.x, a[0].z - q.z).length(); if d < bd: bd = d; b = s
		s += 1.0
'''),
('''var alt := h.get_meta("dodge", Vector3.ZERO) as Vector3; h.remove_meta("dodge"); ''','''if h.has_meta("dodge"): h.remove_meta("dodge")
		'''),
('''; h.rotation = rot; if alt == Vector3.ZERO: pass
''','''; h.rotation = rot
'''),
('''	o.s = ""; var e: Dictionary = Roads.E.get(h.get_meta("k", ""), {}); if e.size(): var q''','''	o.s = ""; var e: Dictionary = Roads.E.get(h.get_meta("k", ""), {})
	if e.size():
		var q'''),
('''	if p.mode != "walk": if model: model.visible = false
''','''	if p.mode != "walk" and model: model.visible = false
'''),
('''		rl -= dt; if rl <= 0: var a''','''		rl -= dt
		if rl <= 0: var a'''),
('''1.0]); if dt < 0: pass''','''1.0])'''),
(''' bs: Basis, dt: float) -> void:''',''' bs: Basis) -> void:'''),
])
sub("scripts/npc.gd",[("p.add_child(x); return x","p.add_child(x); x.add_to_group(\"npc\"); return x")])
s=open("scripts/player.gd").read(); i=s.rindex("	_haltung(dt)"); s=s[:i]+'''	_haltung(dt)
	if is_instance_valid(G.main.street): G.main.street.arms(hum, t.origin + o * hd, o * Basis(Vector3.UP, PI) * Basis(Vector3.RIGHT, pitch))
'''; open("scripts/player.gd","w").write(s)
s=open("scripts/main.gd").read()
s=s.replace("var theft: Theft\n","var theft: Theft\nvar street: Street\n",1)
s=s.replace("theft = Theft.new(); add_child(theft); park()","theft = Theft.new(); add_child(theft); street = Street.new(); add_child(street); park()",1)
s=s.replace("for x in [fight_n, police, theft, traffic, people, G.player]","for x in [fight_n, police, theft, street, traffic, people, G.player]",1).replace("police = null; theft = null; traffic = null; people","police = null; theft = null; street = null; traffic = null; people",1)
s=s.replace("for x in [police, theft, traffic]:","for x in [police, theft, street, traffic]:",1).replace("vehs = {}; police = null; theft = null; traffic = null\n","vehs = {}; police = null; theft = null; street = null; traffic = null\n",1)
assert s.count("street")>=7,s.count("street"); open("scripts/main.gd","w").write(s)
sub("scripts/traffic.gd",[('''	if h.ragdoll or not h.ready_: return
''','''	if h.ragdoll or not h.ready_: return
	var sr: Street = G.main.street; if is_instance_valid(sr) and sr.busy(h): return
	if h.has_meta("dodge"):
		var dg: Vector3 = h.get_meta("dodge").move_toward(Vector3.ZERO, dt * 1.1); h.set_meta("dodge", dg); if dg == Vector3.ZERO: h.remove_meta("dodge")
'''),
('''	if vh and d.length() < 2.1 and pv.length() > 5: Ragdoll.start(h, pv * .75 + Vector3(0, 2.0 + pv.length() * .10, 0), "chest", pv * 2); Sfx.at("hit2", h.global_position, 2); vh.v *= .86; G.main.wanted(1); get_tree().create_timer(14).timeout.connect(func(): if is_instance_valid(h): peds.erase(h); h.queue_free()); return
''','''	if vh and d.length() < 4 and is_instance_valid(sr) and _beruehrt(vh, h.global_position):
		var tp := pv.length()
		if tp > 1.0:
			Sfx.at("hit2" if tp > 5 else "block", h.global_position, 2 if tp > 5 else -6); var f := (pv.normalized() + (-d.normalized() if d.length() > .1 else Vector3.ZERO) * .45).normalized()
			if tp > 4.5: sr.st(h).v = pv * .55 + Vector3(0, 1.0 + tp * .09, 0); vh.v *= .90
			sr.wound(h, "rumpf" if tp > 4.5 else "bein", "chest", clampf((tp - 3.0) * 6.5, 2, 130), f, "auto" if tp > 4.5 else "schubs"); if tp > 4.5: G.main.wanted(1)
			return
'''),
('''(2.6 if run > 0 else 1.0); if d.length() < 1.3 and not vh: sp = 0
''','''(2.6 if run > 0 else 1.0) * (sr.limp(h) if is_instance_valid(sr) else 1.0); if d.length() < 1.0 and not vh and run <= 0: sp = 0
'''),
('''# ---------------------------------------------------------------- Fussgaenger
''','''# ---------------------------------------------------------------- Fussgaenger
## echter Fahrzeugumriss statt Kreis um die Mitte: vorbeifahren ist kein Treffer
static func _beruehrt(v: Vehicle, p: Vector3) -> bool:
	var l := v.global_transform.affine_inverse() * p; var b: Vector3 = v.S.box; return absf(l.x) < b.x * .5 + .16 and absf(l.z) < b.z * .5 + .20 and absf(l.y) < 1.8
''')])
sub("scripts/ui.gd",[('"Taxi", "Fahrzeuge", "Cheats"]: var b := Kit.btn','"Taxi", "Fahrzeuge", "Waffen", "Cheats"]: var b := Kit.btn'),
('''			l.append(["10.000 € aufs Konto"''','''			l.append(["Alle Waffen", "", _alle_waffen])
			l.append(["10.000 € aufs Konto"'''),
('''func _full() -> void:
''','''func _alle_waffen() -> void:
	for k in Street.ORDER.slice(1): G.main.street.give(k)
	phone("Cheats")
func _waffe(k: String, neu: bool) -> void:
	var w: Dictionary = Street.W[k]; if G.pay(w.p if neu else w.ap, w.n if neu else "Munition"): G.main.street.give(k)
	phone("Waffen")
func _full() -> void:
'''),
('''		"Fahrzeuge":
''','''		"Waffen":
			var l := []; x.add_child(Kit.lab("Wechseln mit dem Mausrad, zielen rechts, schießen links, nachladen R", 18, Kit.DIM))
			for k in Street.ORDER.slice(1):
				var w: Dictionary = Street.W[k]
				if not S.waf.has(k): l.append([w.n, G.eur(w.p), _waffe.bind(k, true)])
				elif w.has("mag"): l.append(["%s   noch %d Schuss" % [w.n, S.waf[k][0] + S.waf[k][1]], "%d Schuss für %s" % [w.am, G.eur(w.ap)], _waffe.bind(k, false)])
				else: l.append([w.n, "gekauft", null])
			_rows(x, l)
		"Fahrzeuge":
'''),
('["Block / Ausweichen"','["Straße: Faust / Tritt / Waffe wechseln", "Maustasten / Q / Mausrad"], ["Waffe: schießen / zielen / nachladen", "Links / rechts halten / R"], ["Block / Ausweichen"')])
print("ok")
