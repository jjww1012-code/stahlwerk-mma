exec(open("../werkstatt/p19.py").read().split('P("street.gd"')[0])
g=open("scripts/glider.gd").read()
a=g.index("func start(tr"); b=g.index("func _unhandled_input"); c=g.index("func _physics_process"); d=g.index("func _process"); st=g[a:b]
i=st.index("var b := MB.new()"); j=st.index("G.toast.emit(\"A/D"); bau=st[i:j]
bau=bau.replace("	b.box(Vector3(0, .62","	schirm.add_child(b.node()); add_child(schirm); b = MB.new()\n	b.box(Vector3(0, .62",1).replace("var a := G.body_look(); if","if",1)
kopf=st[:i].split("\n",1)[1].strip()
g=g[:a]+'''var kind := "gleit"         # "gleit": Gleitschirm mit Aufwind, "sprung": freier Fall und Fallschirm
var auf := 1.0              # Schirm: 0 zu, 1 offen
var zieh := false
var schirm := Node3D.new()
var saeulen := {}
func bau(a: Dictionary) -> void:
	'''+bau.rstrip().rstrip(";")+'''
## nur ansehen: Schirm eines Mitspielers
func puppe(a: Dictionary) -> void: set_physics_process(false); set_process(false); set_process_unhandled_input(false); bau(a.duplicate(true)); h.head(true)
func zeig_schirm(k: float) -> void:
	auf = k; schirm.visible = k > .03; schirm.scale = Vector3(lerpf(.15, 1, k), lerpf(.6, 1, k), lerpf(.3, 1, k)); h.rotation.x = 1.25 * (1.0 - k); h.position = Vector3(0, .5, -.4) * (1.0 - k)
func start(tr: Transform3D) -> void:
	Live.flug = self; '''+kopf+''' bau(G.body_look()); Sfx.ambient("wind", -14); P.cam.make_current()
	if kind == "sprung": auf = 0.0; vy = -12.0; v = 16.0; look.y = -.35; G.toast.emit("Freier Fall! W kopfüber noch schneller, S bremsen, A/D drehen, Leertaste zieht den Schirm")
	else: G.toast.emit("A/D lenken, W schneller, S bremsen, V Ansicht. In den hellen Säulen steigst du auf: darin kreisen.")
	zeig_schirm(auf)
## Aufwinde an zufaelligen Punkten, alle 15 Minuten neu, bei allen Mitspielern gleich
const ZE := 650.0
static func blase(ix: int, iz: int) -> Dictionary:
	var s := int(Net.zeit() / 900.0); var r := RandomNumberGenerator.new(); r.seed = hash("%d %d %d" % [ix, iz, s])
	if r.randf() < .35: return {}
	return {"p": Vector2((ix + .2 + r.randf() * .6) * ZE, (iz + .2 + r.randf() * .6) * ZE), "r": r.randf_range(75, 125), "w": r.randf_range(5.0, 9.0), "s": s}
func _thermik(o: Vector3, agl: float) -> float:
	var cx := floori(o.x / ZE); var cz := floori(o.z / ZE); var w := 0.0; var da := {}
	for ix in range(cx - 1, cx + 2):
		for iz in range(cz - 1, cz + 2):
			var q := blase(ix, iz); if q.is_empty(): continue
			var e := Vector2(o.x, o.z).distance_to(q.p); w = maxf(w, q.w * (1.0 - smoothstep(q.r * .45, q.r, e)) * smoothstep(5, 40, agl) * (1 - smoothstep(1300, 1700, agl)))
			var k := "%d %d %d" % [ix, iz, q.s]; da[k] = 1; if not saeulen.has(k): saeulen[k] = _saeule(q)
	for k in saeulen.keys(): if not da.has(k): saeulen[k].queue_free(); saeulen.erase(k)
	return w
func _saeule(q: Dictionary) -> Node3D:
	var c := CPUParticles3D.new(); c.top_level = true; c.amount = 150; c.lifetime = 34; c.preprocess = 34; c.emission_shape = CPUParticles3D.EMISSION_SHAPE_RING; c.emission_ring_axis = Vector3.UP; c.emission_ring_radius = q.r * .6; c.emission_ring_inner_radius = q.r * .25; c.emission_ring_height = 10
	c.direction = Vector3.UP; c.spread = 3; c.gravity = Vector3.ZERO; c.initial_velocity_min = 14; c.initial_velocity_max = 20; c.scale_amount_min = 1.2; c.scale_amount_max = 3.0; var m := SphereMesh.new(); m.radius = .5; m.height = 1; m.radial_segments = 8; m.rings = 4
	var t := StandardMaterial3D.new(); t.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED; t.albedo_color = Color(1, .97, .85, .30); t.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA; m.material = t; c.mesh = m; c.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; add_child(c); c.global_position = Vector3(q.p.x, G.world.height(q.p.x, q.p.y), q.p.y); return c
'''+g[b:c]+'''func _physics_process(dt: float) -> void:
	t += dt; var c := Input.mouse_mode == Input.MOUSE_MODE_CAPTURED; var s := Input.get_axis("right", "left") if c else 0.0; var g := Input.get_axis("back", "fwd") if c else 0.0; var W: World = G.world; var o := global_position; var gh := W.height(o.x, o.z); var agl := o.y - gh; var tx := ""
	if kind == "sprung" and not zieh:
		if agl < 150.0 + absf(vy) or t > .5 and c and Input.is_action_just_pressed("jump"): zieh = true; Sfx.at("swish", o, 8, .4); G.toast.emit("Schirm offen. A/D lenken, W schneller, kurz vor dem Boden S ziehen")
		bank = lerpf(bank, s * .5, minf(1, dt * 3)); yaw += s * 1.7 * dt; v = lerpf(v, 14.0 + (g * 24.0 if g > 0 else g * 8.0), minf(1, dt * 1.2)); vy = move_toward(vy, -58.0 - (g * 34.0 if g > 0 else g * 12.0), dt * 26.0); tx = "Freier Fall   Leertaste: Schirm"
	elif kind == "sprung":
		zeig_schirm(minf(1, auf + dt * .9)); bank = lerpf(bank, s * .6, minf(1, dt * 2.6)); yaw += s * 1.15 * dt; v = lerpf(v, 15.0 + (g * 10.0 if g > 0 else g * 8.0), minf(1, dt * 1.6)); vy = lerpf(vy, -7.0 - (g * 7.0 if g > 0 else g * 4.8), minf(1, dt * (.8 + auf * 2.2))); tx = "Fallschirm"
	else:
		bank = lerpf(bank, s * .72, minf(1, dt * 2.4)); yaw += 9.8 * tan(bank) / maxf(v * .62, 5) * dt; v = lerpf(v, 15.0 + (g * 12.0 if g > 0 else g * 6.0), minf(1, dt * 1.1))
		var sl := (W.height(o.x + 60, o.z) - W.height(o.x - 60, o.z)) / 120.0; var th := _thermik(o, agl); lift = lerpf(lift, clampf(sl * 6.2, 0, 3.6) * (1 - smoothstep(60, 260, agl)) + th, minf(1, dt * 1.6)); var sink := 1.1 + pow(maxf(0, v - 15.0), 2) * .045 + (1 - cos(bank)) * 3.0 + maxf(0, 10.5 - v) * .5; vy = lerpf(vy, lift - sink, minf(1, dt * 1.8)); tx = "Aufwind, hier kreisen!" if th > 1.5 else "Gleitschirm"
	var f := Vector3(sin(yaw), 0, cos(yaw)); global_position += (f * v + Vector3(0, vy, 0)) * dt; dist += v * dt; pit = lerpf(pit, -(v - 15) * .02, dt * 2); rotation = Vector3(-pit, yaw, 0); rotate_object_local(Vector3.BACK, -bank); Player._bounds(self); P.global_position = global_position; P.rotation.y = yaw; top = maxf(top, global_position.y)
	var r := get_world_3d().direct_space_state.intersect_ray(PhysicsRayQueryParameters3D.create(o + Vector3(0, 1, 0), global_position + f * 1.2 + Vector3(0, .1, 0), 1 | 4 | 16)); gh = W.height(global_position.x, global_position.z); if r or global_position.y < gh + .35: _land(r); return
	if Engine.get_physics_frames() % 10 == 0: G.ui.info("%s   %d m über Grund   %d km/h   %+.1f m/s" % [tx, int(global_position.y - gh), int(Vector2(v, vy).length() * 3.6), vy])
'''+g[d:]
g=g.replace("vy < -4.2 or v > 13.5","vy < -8.5 or v > 24.5").replace("	c.fov = lerpf(c.fov, 82, dt * 3)","	c.fov = lerpf(c.fov, 98.0 if kind == \"sprung\" and not zieh else 82.0, dt * 3)")
open("scripts/glider.gd","w").write(g)
P("main.gd",[("func para(t: Transform3D) -> void:","func para(t: Transform3D, art := \"gleit\") -> void:"),("	var g := Glider.new(); add_child(g); g.start(t)","	var g := Glider.new(); g.kind = art; add_child(g); g.start(t)")])
P("luft.gd",[("p.global_position + Vector3(0, 180, 0)))","p.global_position + Vector3(0, 1200, 0)), \"sprung\")"),("Gleitschirm von ueberall: 180 m","Fallschirmsprung von ueberall: 1200 m"),("var g := Glider.new(); G.main.add_child(g);","var g := Glider.new(); g.kind = \"sprung\"; G.main.add_child(g);")])
P("ui.gd",[("[\"Gleitschirm hier starten\"","[\"Fallschirmsprung hier\"")])
# Laternen umfahren
P("props.gd",[("body.add_child(c); if t == 2: cd.c = c\n","body.add_child(c); if t == 2: cd.c = c\n			if t in [1, 12]: var ma := {\"c\": c, \"k\": key, \"i\": by[key].size() - 1, \"mi\": null, \"p\": p}; c.set_meta(\"mast\", ma); masten.append(ma)\n"),
 ("	var by := {}; var cars := []\n","	var by := {}; var cars := []; var masten := []\n"),
 ("		for q in cars: if q.k == t: q.mi = mi\n","		for q in cars + masten: if q.k == t: q.mi = mi\n"),
 ("	n.set_meta(\"lamps\", lp)\n","""	n.set_meta("lamps", lp); n.set_meta("masten", masten)
## Laterne oder Schild knickt um; true, wenn sie noch stand
static func umfahren(ma: Dictionary, f: Vector3) -> bool:
	if not is_instance_valid(ma.c) or ma.c.disabled or not is_instance_valid(ma.mi): return false
	ma.c.set_deferred("disabled", true); var mm: MultiMesh = ma.mi.multimesh; var tr: Transform3D = ma.mi.global_transform * mm.get_instance_transform(ma.i); mm.set_instance_transform(ma.i, Transform3D(Basis().scaled(Vector3.ONE * .0001), Vector3(0, -500, 0)))
	var m := MeshInstance3D.new(); m.mesh = mm.mesh; ma.mi.add_child(m); m.global_transform = tr; var ax := Vector3.UP.cross(Vector3(f.x, 0, f.z).normalized()); if ax.length() < .5: ax = Vector3.RIGHT
	var w := m.create_tween(); w.tween_method(func(u: float): m.global_basis = Basis(ax.normalized(), u) * tr.basis, 0.0, 1.5, .55).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN); Sfx.at("crash", tr.origin, -6, 1.5)
	var nn: Node = ma.mi.get_parent(); if nn.has_meta("lamps"): var l: Array = nn.get_meta("lamps"); for i in range(l.size() - 1, -1, -1): if (l[i] as Vector3).distance_to(ma.p) < .3: l.remove_at(i)
	return true
""")])
P("vehicle.gd",[("func _hit(want: Vector3) -> void:\n","""func _hit(want: Vector3) -> void:
	var cs = get_slide_collision(0).get_collider_shape()
	if cs is CollisionShape3D and cs.has_meta("mast"):
		var ma: Dictionary = cs.get_meta("mast"); if Props.umfahren(ma, want): Net.live.ev("mast", [ma.p, want]); v -= signf(v) * .28; global_position += get_slide_collision(0).get_remainder()
		return
"""),("S.bike and imp > 10.5:","S.bike and imp > 24.0:")])
P("live.gd",[("		\"autsch\": S._autsch(null, a[0])\n","""		"autsch": S._autsch(null, a[0])
		"mast":
			for c in G.world.chunks.values():
				if not is_instance_valid(c.nn) or not c.nn.has_meta("masten"): continue
				for ma in c.nn.get_meta("masten"): if (ma.p as Vector3).distance_to(a[0]) < .4: Props.umfahren(ma, a[1])
"""),
 ("# ---------------------------------------------------------------- Mitspieler\n","""# ---------------------------------------------------------------- Mitfahren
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
	var voll := N.peers.values().filter(func(q): return q.get("mode", "") == "mit" and q.d.get("i", 0) == b).map(func(q): return q.d.s)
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
"""),
 ("	if N.ded: return\n	var S := str_() if G.playing","	if N.ded: return\n	if mit.size() and G.playing and is_instance_valid(G.player): _mit()\n	var S := str_() if G.playing"),
 ("	elif md == \"para\" and is_instance_valid(flug):","	elif md == \"mit\" and mit.size(): return [md, p, y, 0.0, \"\", c, {\"i\": mit.id, \"s\": mit.s, \"n\": P.pitch, \"w\": S.cur if S and S.W[S.cur].has(\"mag\") else \"\", \"z\": S.aim if S else 0.0}]\n	elif md == \"para\" and is_instance_valid(flug):"),
 ("	if not q.get(\"av\") or not is_instance_valid(q.av):\n		var a: Dictionary = q.look","	var sitz: Vehicle = null\n	if q.mode == \"mit\":\n		sitz = wagen_von(int(d.i)); fest = true\n		if not sitz:\n			if q.get(\"av\") and is_instance_valid(q.av): q.av.visible = false\n			return\n		z = sitz.global_transform * sitz.body.transform * platz(sitz, int(d.s)); yw = sitz.yaw\n	if not q.get(\"av\") or not is_instance_valid(q.av):\n		var a: Dictionary = q.look"),
 ("	if fest: n.global_position = z; n.rotation.y = yw; if h.ready_: h.play(\"idle\")\n","	if sitz: n.global_transform = Transform3D((sitz.global_basis * sitz.body.basis).orthonormalized(), z); if h.ready_: h.play(\"ride\" if sitz.S.bike else \"drive\")\n	elif fest: n.global_position = z; n.rotation = Vector3(0, yw, 0); if h.ready_: h.play(\"idle\")\n"),
 ("		n.global_position = n.global_position.lerp(z, minf(1, dt * 11)); n.rotation.y = lerp_angle(n.rotation.y, yw, minf(1, dt * 11))\n","		n.global_position = n.global_position.lerp(z, minf(1, dt * 11)); n.rotation = Vector3(0, lerp_angle(n.rotation.y, yw, minf(1, dt * 11)), 0)\n"),
 ("\"\" if fest else str(d.get(\"w\", \"\"))","\"\" if fest and not sitz else str(d.get(\"w\", \"\"))"),
 ("Basis(Vector3.UP, n.rotation.y + PI) * Basis(Vector3.RIGHT, float(q.d","Basis(Vector3.UP, float(q.y) + PI) * Basis(Vector3.RIGHT, float(q.d"),
])
P("player.gd",[("mode in [\"walk\", \"para\"]: rotation.y","mode in [\"walk\", \"para\", \"mit\"]: rotation.y"),
 ("	if mode != \"walk\" or Input.mouse_mode != Input.MOUSE_MODE_CAPTURED: return\n","	if mode == \"mit\" and e.is_action_pressed(\"veh\"): get_viewport().set_input_as_handled(); Net.live.aussteigen(); return\n	if mode != \"walk\" or Input.mouse_mode != Input.MOUSE_MODE_CAPTURED: return\n"),
 ("		if v: enter(v)\n","		if Net.on and Net.live.einsteigen(): pass\n		elif v: enter(v)\n")])
P("street.gd",[("is_instance_valid(p) and p.mode == \"walk\" and not G.main.busy","is_instance_valid(p) and p.mode in [\"walk\", \"veh\", \"mit\"] and not G.main.busy"),
 ("	if cur == \"faust\":\n		if e.is_action_pressed(\"hitL\"): _box","	if G.player.mode != \"walk\" and not W[cur].has(\"mag\"): return\n	if cur == \"faust\":\n		if e.is_action_pressed(\"hitL\"): _box"),
 ("	if p.mode != \"walk\" and model: model.visible = false\n","	if p.mode != \"walk\" and model: _fahrwaffe(p, on)\n	if p.mode != \"walk\" and not W[cur].has(\"mag\"): cross.visible = false; return\n"),
 ("r.exclude = [G.player.get_rid()] + G.player.keller;","r.exclude = [G.player.get_rid()] + G.player.keller; var ew := _wagen(); if ew: r.exclude = r.exclude + [ew.get_rid()]\n	"),
 ("var o: Vector3 = c.global_position; var m: Vector3 = model","var o: Vector3 = c.global_position; if G.player.mode == \"veh\" and _wagen() and not _wagen().fpv: o -= c.global_basis.z * maxf(0, (_wagen().global_position - o).dot(-c.global_basis.z) + .6)\n	var m: Vector3 = model"),
 ("func _reload() -> void:\n","""## Fahrzeug, in dem man gerade sitzt
func _wagen() -> Vehicle:
	var p := G.player; if p.mode == "veh": return p.veh as Vehicle
	return Net.live.wagen_von(Live.mit.id) if p.mode == "mit" and Live.mit.size() else null
## Waffe aus dem Fahrzeug heraus: im Cockpit vor der Kamera, sonst am Seitenfenster
func _fahrwaffe(p: Player, on: bool) -> void:
	var V := _wagen(); model.visible = on and V != null and W[cur].has("mag"); if not model.visible: return
	var B_: Basis = p.cam.global_basis; if p.mode == "mit" or V.fpv: model.global_transform = Transform3D(B_ * Basis(Vector3.RIGHT, kick * .13), p.cam.global_position + B_ * Vector3(.17 * (1.0 - aim), lerpf(-.20, -.09, aim), -.44 + kick * .05))
	else: model.global_transform = Transform3D(B_, V.global_transform * (Vector3(.35, 1.15, .45) if V.S.bike else Vector3(1.02, 1.0, .35)))
func _reload() -> void:
"""),
])
