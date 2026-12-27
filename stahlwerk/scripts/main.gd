extends Node3D
## Ablauf: Titel -> Editor -> Welt. Alles bleibt eine Szene, keine Ladebildschirme beim Betreten von Gebaeuden.
var sky: Sky2
var world: World
var sites: Sites
var ui: GameUI
var title: Control
var tcam := Camera3D.new()
var tt := 0.0
var busy := false
var fight_n: Node
var police: Node
var traffic: Node
var people: Node
var load_l: Label
var _st := 0.0
var vehs := {}
var theft: Theft
var street: Street
var cre: Creator
func _ready() -> void:
	if OS.get_cmdline_user_args().has("--server"):
		G.main = self; set_process(false); set_physics_process(false); set_process_input(false); set_process_unhandled_input(false); Net.setup(self); Net.start_server(); return
	G.main = self; _curtain(); sky = Sky2.new(); add_child(sky); sky.set_time(17.6); world = World.new(); G.world = world; add_child(world); ui = GameUI.new(); G.ui = ui; add_child(ui); tcam.far = 26000; tcam.fov = 55; add_child(tcam); quality(); _region("bb"); Net.setup(self); to_title(false)
	var a := OS.get_cmdline_user_args(); for x in a: if x.begins_with("--test="): var t = load("res://test/%s.gd" % x.substr(7)).new(); add_child(t)
func _curtain() -> void:
	var cl := CanvasLayer.new(); cl.layer = 90; add_child(cl); var r := ColorRect.new(); r.color = Color(.035, .035, .04); r.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT); cl.add_child(r); var l := Kit.lab("STAHLWERK", 90, Kit.PAPER, true); l.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT); l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER; l.vertical_alignment = VERTICAL_ALIGNMENT_CENTER; cl.add_child(l); await get_tree().process_frame; var t := 0.0
	while t < 25 and (t < 1.5 or not world or not world.ready_near): await get_tree().process_frame; t += get_process_delta_time()
	var w := create_tween().set_parallel(); w.tween_property(r, "color:a", 0.0, .7); w.tween_property(l, "modulate:a", 0.0, .5); await get_tree().create_timer(.8).timeout; cl.queue_free()
## Automatik: haelt das Spiel fluessig, indem Aufloesung und Schatten der Rechenlast folgen
var dyn := 1.0
var ft_ := 16.0
var dt_ := 3.0
func _auto(dt: float) -> void:
	if dt > .25: return
	ft_ = lerpf(ft_, dt * 1000, .06); dt_ -= dt
	if dt_ > 0: return
	dt_ = .7; var o := dyn
	if ft_ > 21.5: dyn = maxf(.55, dyn - (.12 if ft_ > 33 else .06))
	elif ft_ < 17.2 and dyn < 1.0: dyn = minf(1.0, dyn + .03); dt_ = 2.5
	if absf(o - dyn) > .001: _dyn()
func _dyn() -> void:
	var q := int(G.cfg.quality); var v := get_viewport(); var px := float(v.size.x * v.size.y); var lim := minf(1.0, sqrt([900000.0, 1500000.0, 3700000.0][q] / maxf(1.0, px))); v.scaling_3d_scale = clampf(lim * dyn, .33, 1.0)
	v.mesh_lod_threshold = lerpf(5.0, 1.5, clampf((dyn - .55) / .45, 0, 1)); sky.env.ssao_enabled = q > 0 and dyn > .7; sky.sun.directional_shadow_max_distance = [90, 150, 240][q] * clampf(dyn, .6, 1.0); sky.sun.directional_shadow_mode = DirectionalLight3D.SHADOW_PARALLEL_4_SPLITS if q == 2 else DirectionalLight3D.SHADOW_PARALLEL_2_SPLITS
func quality() -> void:
	var v := get_viewport(); v.scaling_3d_mode = Viewport.SCALING_3D_MODE_FSR; sky.sun.shadow_enabled = G.cfg.shadows; dyn = 1.0; _dyn()
	if not v.size_changed.is_connected(_dyn): v.size_changed.connect(_dyn)
func _region(r: String) -> void:
	if sites: sites.queue_free()
	sites = Sites.new(); add_child(sites); if r == "bb": sites.setup(world)
	world.setup(r, tcam if not G.player else G.player)
	if r == "paris": Paris.setup(sites, world)
# ---- Titel
func to_title(save := true) -> void:
	if save: G.save(true)
	ui.close(); G.playing = false; _clean(); Input.mouse_mode = Input.MOUSE_MODE_VISIBLE; if world.region != "bb": _region("bb")
	world.focus = tcam; tcam.make_current(); if title: title.queue_free()
	title = Control.new(); title.theme = Kit.theme(); title.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT); ui.add_child(title); var g := TextureRect.new(); var gt := GradientTexture2D.new(); var gr := Gradient.new(); gr.set_color(0, Color(0, 0, 0, .82)); gr.set_color(1, Color(0, 0, 0, 0)); gt.gradient = gr; g.texture = gt; g.set_anchors_and_offsets_preset(Control.PRESET_LEFT_WIDE); g.offset_right = 900; title.add_child(g)
	var v := VBoxContainer.new(); v.set_anchors_and_offsets_preset(Control.PRESET_LEFT_WIDE); v.offset_left = 90; v.offset_right = 540; v.alignment = BoxContainer.ALIGNMENT_CENTER; title.add_child(v); var l := Kit.lab("STAHLWERK", 104, Kit.PAPER, true); l.add_theme_constant_override("line_spacing", -20); v.add_child(l); v.add_child(Kit.lab("Kämpfer aus Baden-Baden", 26, Kit.RED.lightened(.2), true)); var s := Control.new(); s.custom_minimum_size.y = 34; v.add_child(s)
	var last := -1; var lt := ""; for i in 5: var p := G.peek(i); if p.size() and p.get("when", "") > lt: lt = p.when; last = i
	if last >= 0: var p := G.peek(last); v.add_child(Kit.btn("Weiter   %s, Tag %d" % [p.look.get("name", ""), p.day], _load.bind(last), 24))
	for q in [["Neues Spiel", _slots.bind(true)], ["Laden", _slots.bind(false)], ["Mitspielen (Multiplayer)", func(): _hide(); ui.net(_show)], ["Einstellungen", func(): _hide(); ui.settings(_show)], ["Steuerung", func(): _hide(); ui.keys(_show)], ["Beenden", func(): G.ende()]]: v.add_child(Kit.btn(q[0], q[1], 24))
	Sfx.ambient("beat", -16)
func _hide() -> void: title.visible = false
func _show() -> void: ui.close(); title.visible = true
func _slots(neu: bool) -> void:
	_hide(); var l := []
	for i in 5:
		var p := G.peek(i); var t := "Platz %d   leer" % (i + 1) if p.is_empty() else "Platz %d   %s, Tag %d, %d Siege" % [i + 1, p.look.get("name", ""), p.day, p.w]
		l.append([t, p.get("when", ""), (func(): _create(i) if p.is_empty() else ui.dialog("Platz überschreiben?", "%s wird gelöscht und durch ein neues Spiel ersetzt." % p.look.get("name", "Der Spielstand"), [["Ja, neu anfangen", _create.bind(i)], ["Abbrechen", _slots.bind(true)]])) if neu else (_load.bind(i) if p.size() else null)])
	l.append(["Zurück", "", _show]); ui.list("Neues Spiel" if neu else "Spiel laden", "Fünf Plätze, automatisch gespeichert wird jede Minute", l)
func _create(i: int) -> void:
	ui.close(); _hide(); var c = Creator.new(); cre = c; ui.add_child(c); c.start({"name": ""}, func(a): c.queue_free(); G.new_game(a, i); _begin(true), func(): c.queue_free(); _show())
func _load(i: int) -> void: if G.load_slot(i): ui.close(); _begin(false)
func _clean() -> void:
	for x in [fight_n, police, theft, street, traffic, people, G.player]: if is_instance_valid(x): x.queue_free()
	for k in vehs: if is_instance_valid(vehs[k]): vehs[k].queue_free()
	fight_n = null; police = null; theft = null; street = null; traffic = null; people = null; G.player = null; vehs = {}; busy = false
# ---- Spielstart
func _begin(neu: bool) -> void:
	if title: title.queue_free(); title = null
	sites.redo(); Sfx.ambient("beat", -80); var p := Player.new(); G.player = p; add_child(p); world.focus = p; var S := G.S; var hm := Sites.frame(sites.cfg.sites[0]); if neu or S.pos.size() < 4: S.pos = [0, 0, 0, 0]; var q := hm * Vector3(-1.4, .1, -6.9); S.pos = [q.x, q.y, q.z, hm.basis.get_euler().y + PI * .9]
	p.place(Vector3(S.pos[0], S.pos[1] + .1, S.pos[2]), S.pos[3]); p.cam.make_current(); p.reset_physics_interpolation(); sky.set_time(G.hr()); ui.blk.color = Color.BLACK; load_l = Kit.lab("Baden-Baden wird aufgebaut ...", 28, Kit.PAPER, true); load_l.set_anchors_and_offsets_preset(Control.PRESET_CENTER); load_l.position -= Vector2(170, 20); ui.add_child(load_l)
	await _ready_world(); await get_tree().create_timer(.4).timeout; load_l.queue_free(); create_tween().tween_property(ui.blk, "color:a", 0.0, 1.0); ui.close(); spawn(); park()
	if neu: ui.dialog("Merkurstraße 6, Baden-Baden", "Eine Matratze, ein Kühlschrank mit einer Banane und %s auf dem Konto. Aber heute fängst du an. Das Stahlwerk sucht Leute, die kämpfen wollen." % G.eur(S.money), [["Los geht's", ui.close], ["Zeig mir die Steuerung", func(): ui.keys(ui.close)]])
func _ready_world() -> void:
	world.ready_near = false; await get_tree().process_frame; var t := 0.0
	while (not world.ready_near or world._t > .3) and t < 40: await get_tree().process_frame; t += get_process_delta_time()
	for i in 6: await get_tree().physics_frame
func spawn() -> void:
	traffic = Traffic.new(); add_child(traffic); police = Police.new(); add_child(police); theft = Theft.new(); add_child(theft); street = Street.new(); add_child(street); street.add_child(Freunde.new()); park()
const VCOL := {"car": Color(.62, .015, .012), "car2": Color(.05, .05, .06), "bike": Color(.02, .10, .55), "scooter": Color(.35, .62, .55)}
## eigene Fahrzeuge vor die Wohnung oder an den letzten Platz stellen
func park() -> void:
	if world.region != "bb": return
	var i := 0
	for k in G.S.veh:
		if vehs.has(k) and is_instance_valid(vehs[k]): continue
		var q: Dictionary = G.S.veh[k]; var p: Vector3; var y := 0.0
		if q.has("p") and Vector2(q.p[0], q.p[2]).length() < 14950: p = Vector3(q.p[0], q.p[1], q.p[2]); y = q.p[3]
		else: var t := _slot(sites.pos.get(G.S.home, Vector3.ZERO), ["bike", "scooter", "car", "car2"].find(k)); p = t.origin; y = t.basis.get_euler().y; G.S.veh[k] = {"p": [p.x, p.y, p.z, y]}
		var v := Vehicle.make(k, VCOL[k] if not q.has("c") else Color(q.c), p + Vector3(0, .25, 0), y); vehs[k] = v; add_child(v); i += 1
func _slot(p: Vector3, i: int) -> Transform3D:
	var r := Roads.nearest(p, 60); if r.is_empty(): return Transform3D(Basis(), p + Vector3(i * 2.4, .3, 4))
	var d: Vector3 = Vector3(r.dir.x, 0, r.dir.z).normalized(); var n := Vector3(-d.z, 0, d.x); if n.dot(p - r.pos) < 0: n = -n
	var s: Vector3 = r.pos + n * (r.e.w - (.55 if i < 2 else 1.05)) + d * ([-1.6, -3.4, 2.6, 7.6][i]); s.y = world.height(s.x, s.z); return Transform3D(Basis(Vector3.UP, atan2(d.x, d.z)), s)
func bring(k: String) -> void:
	if not vehs.has(k) or not is_instance_valid(vehs[k]): park(); return
	var t := _slot(G.player.global_position, ["bike", "scooter", "car", "car2"].find(k)); var v: Vehicle = vehs[k]; v.v = 0; v.vl = 0; v.yaw = t.basis.get_euler().y; v.global_position = t.origin + Vector3(0, .4, 0); v.asleep = 0; v.hp = 100; v.reset_physics_interpolation(); G.toast.emit("%s steht am Straßenrand" % v.S.n)
var zeitlupe := false
func zeit() -> void:
	if fight_on() or Net.on: return
	zeitlupe = not zeitlupe; Engine.time_scale = .3 if zeitlupe else 1.0; G.toast.emit("Zeitlupe an" if zeitlupe else "Zeitlupe aus")
func fight_on() -> bool: return G.player == null or G.player.mode == "off"
func wanted(n: int) -> void: if police and world.region == "bb": police.add(n)
func travel(p: Vector3) -> void:
	ui.fade(func():
		if G.player.veh: G.player.veh.exit()
		G.player.place(p + Vector3(0, 1.0, 0), G.player.rotation.y); busy = true; await _ready_world(); busy = false; G.player.place(Vector3(p.x, maxf(p.y, world.height(p.x, p.z)) + .3, p.z), G.player.rotation.y))
func unstuck() -> void: travel(sites.pos.get(G.S.home if world.region == "bb" else "paris", Vector3(237, 163, 22)))
func edit_look(t: String, only: Array) -> void:
	busy = true; ui.close(); ui.hud.visible = false; Input.mouse_mode = Input.MOUSE_MODE_VISIBLE; G.player.mode = "off"; var c = Creator.new(); cre = c; c.only = only; ui.add_child(c); var e := func(): c.queue_free(); busy = false; G.player.mode = "walk"; G.player.remake(); ui.close()
	c.start(G.S.look, func(a): G.S.look = a; e.call(); G.save(true), e, t, "Übernehmen")
func custom_foe() -> void:
	busy = true; ui.close(); Input.mouse_mode = Input.MOUSE_MODE_VISIBLE; ui.hud.visible = false; G.player.mode = "off"; var c = Creator.new(); cre = c; ui.add_child(c); var e := func(): c.queue_free(); busy = false; G.player.mode = "walk"; ui.close()
	var a: Dictionary = G.S.q.get("foe", Looks.rnd(randi(), "any")); if a.get("name", "") == "": a.name = "Gegner"
	c.start(a, func(x): e.call(); _foe_lvl(x), e, "Baue deinen Gegner", "Weiter")
func _foe_lvl(x: Dictionary) -> void:
	G.S.q.foe = x; var l := []
	for s in [["Anfänger", 12.0], ["Amateur", 28.0], ["Profi", 50.0], ["Weltklasse", 75.0], ["Unmenschlich", 98.0]]:
		for y in [["Boxer", "box"], ["Kickboxer", "kick"], ["Ringer", "grap"]]:
			l.append(["%s, %s" % [s[0], y[0]], "Stärke %d" % int(s[1]), func(): ui.close(); fight({"name": x.name, "nick": "Eigenbau", "look": x, "style": y[1], "lvl": s[1], "place": "gym", "kind": "custom", "rounds": 3, "len": 90, "purse": 0})])
	ui.list("Wie stark ist %s?" % x.name, "Stil und Können", l)
var trn: Training
func train(k: String, p: Vector3) -> void:
	if busy: return
	busy = true; var n := Sites.frame(sites.cfg.sites.filter(func(x): return x.n == "gym")[0]); var ry := n.basis.get_euler().y; var kind := k; if k == "rope" and randf() < .4: kind = "push"
	var o: Array = {"bag": [Vector3(0, 0, .74), PI], "bench": [Vector3(.0, 0, 0), PI / 2], "squat": [Vector3(-.35, 0, 0), PI / 2], "curl": [Vector3(0, 0, 0), PI / 2], "run": [Vector3(0, 0, 0), 0.0], "pads": [Vector3.ZERO, .4], "grap": [Vector3.ZERO, .4]}.get(k, [Vector3.ZERO, .5])
	trn = Training.new(); ui.add_child(trn); trn.start(kind, p + n.basis * (o[0] as Vector3), ry + o[1])
	if k == "bag": for b in sites.bags: if is_instance_valid(b) and Vector2(b.global_position.x - p.x, b.global_position.z - p.z).length() < .3: trn.bag = b
## Kampfort laden, dann Kampf starten
func fight(o: Dictionary) -> void:
	if fight_n or busy: return
	busy = true; if G.player.veh: G.player.veh.exit()
	await ui.fade_to(1.0); var pl: String = o.get("place", "gym")
	if pl == "gym" and sites.gymring.is_empty() or pl != "gym": var t: Vector3 = sites.pos.get(pl, G.player.global_position); G.player.mode = "off"; G.player.global_position = t + Vector3(0, 1, 0); await _ready_world()
	var a: Dictionary = sites.gymring if pl == "gym" else (sites.eiffel if pl == "eiffel" else sites.arena)
	if a.is_empty(): busy = false; G.player.mode = "walk"; await ui.fade_to(0.0); G.toast.emit("Der Kampfort ist noch nicht geladen"); return
	var f := Fight.new(); fight_n = f; f.top_level = true; add_child(f); f.start(o, a); await ui.fade_to(0.0)
## Rennen gegen Pedro auf dem Roller
var rc: Vehicle
func race() -> void:
	if rc and is_instance_valid(rc): return
	var pp := G.player.global_position; var goal: Vector3 = Vector3(131, 0, -122); goal.y = world.height(goal.x, goal.z); var r := Roads.nearest(pp, 90); if r.is_empty(): return
	rc = Vehicle.make("scooter", Color(.85, .55, .05), r.pos + Vector3(0, .3, 0), atan2(r.dir.x, r.dir.z)); add_child(rc); rc.rider(Looks.cast("Pedro")); ui.mark = goal; for s in ["3", "2", "1", "LOS!"]: G.toast.emit("Rennen: " + s); Sfx.play("pop"); await get_tree().create_timer(.8).timeout
	if not is_instance_valid(rc): return
	rc.ai = func(u, dt): Police.follow(u, dt, goal, 11.0, false)
	while is_instance_valid(rc) and G.playing:
		await get_tree().create_timer(.2).timeout
		if not is_instance_valid(rc) or not G.playing: return
		var a := Vector2(G.player.global_position.x - goal.x, G.player.global_position.z - goal.z).length(); var b := Vector2(rc.global_position.x - goal.x, rc.global_position.z - goal.z).length()
		if a < 26 or b < 24:
			ui.mark = ""; var won := a < 26
			if won: G.earn(80, "Rennen gegen Pedro")
			else: G.toast.emit("Pedro war schneller. Er lacht noch morgen darüber.")
			Story.raced(won); var x := rc; rc = null; x.ai = Callable(); await get_tree().create_timer(12).timeout
			if is_instance_valid(x): x.queue_free()
			return
func para(t: Transform3D, art := "gleit") -> void:
	if busy or G.player.mode != "walk": return
	var g = Glider.new(); g.kind = art; add_child(g); g.start(t)
## tief im Gym oder in der Halle
func _indoor() -> bool:
	if world.region != "bb" or not is_instance_valid(G.player) or not sites: return false
	for s in sites.cfg.sites:
		if s.n != "gym": continue
		var p := Sites.frame(s).affine_inverse() * G.player.global_position; var e := 0.0 if world.calm_ else 1.0; return p.x > s.box[0] - .5 and p.x < s.box[1] + .5 and p.z < -1.0 - e and p.z > -absf(s.box[2]) - 1.0 and p.y > -1.0 and p.y < 3.4
	return false
## Flug mit Air Baden: waehrend die Maschine fliegt, wird die andere Stadt geladen
func fly(r: String) -> void:
	if busy or (fight_n and is_instance_valid(fight_n)): return
	busy = true; ui.close(); if G.player.veh: G.player.veh.exit()
	G.save(true); await ui.fade_to(1.0); ui.hud.visible = false; G.player.mode = "off"
	for x in [police, theft, street, traffic]: if is_instance_valid(x): x.queue_free()
	for k in vehs: if is_instance_valid(vehs[k]): vehs[k].queue_free()
	vehs = {}; police = null; theft = null; street = null; traffic = null
	var fl := Flieger.plane(); add_child(fl); var kab := Flieger.cabin(); add_child(kab); kab.visible = false; var cl: Node3D = null; var tx := Kit.lab("Air Baden   %s" % ("Baden-Baden nach Paris" if r == "paris" else "Paris nach Baden-Baden"), 34, Kit.PAPER, true); tx.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_LEFT); tx.position += Vector2(70, -90); ui.add_child(tx)
	tcam.make_current(); Sfx.ambient("wind", -14); cl = _sky_clouds(cl); _plane(fl, 0.0); ui.fade_to(0.0); var t := 0.0
	while t < 5.0: t += get_process_delta_time(); _plane(fl, t); await get_tree().process_frame
	await ui.fade_to(1.0); fl.visible = false; kab.visible = true; t = 0.0; _cabin(kab, 0.0); ui.fade_to(0.0)
	while t < 7.0: t += get_process_delta_time(); _cabin(kab, t); await get_tree().process_frame
	await ui.fade_to(1.0); kab.queue_free(); fl.visible = true; _region(r); var p: Vector3 = sites.pos["paris" if r == "paris" else "term"]; G.player.global_position = p + Vector3(0, 1, 0); world.focus = G.player; await _ready_world()
	t = 0.0; cl = _sky_clouds(cl); _plane(fl, 0.0); ui.fade_to(0.0)
	while t < 5.0: t += get_process_delta_time(); _plane(fl, t); await get_tree().process_frame
	await ui.fade_to(1.0); fl.queue_free(); cl.queue_free(); tcam.fov = 60; tx.queue_free(); Sfx.ambient("wind", -80); G.skip_to(fposmod(G.S.hour + 1.5, 24)); var o: Vector3 = sites.live["paris"].global_position if r == "paris" else p + Vector3(0, 0, 10)
	G.player.place(p + Vector3(0, .2, 0), atan2(o.x - p.x, o.z - p.z)); G.player.mode = "walk"; G.player.cam.make_current(); G.player.reset_physics_interpolation(); Input.mouse_mode = Input.MOUSE_MODE_CAPTURED; sky.set_time(G.hr()); spawn(); ui.mark = ""; ui.hud.visible = true; busy = false; await ui.fade_to(0.0)
	G.toast.emit("Willkommen in Paris! Die Arena ist in der Glaspyramide." if r == "paris" else "Willkommen zurück in Baden-Baden"); G.save(true)
func _air() -> Vector3: return Vector3(-900, 620, -350) if world.region == "paris" else Vector3(0, 900, 300)
func _sky_clouds(old: Node3D) -> Node3D:
	if old: old.queue_free()
	var c := Flieger.clouds(_air() + Vector3(300, 0, 0)); add_child(c); return c
## Blick vom Fensterplatz: erst durch die Kabine, dann hinaus auf Fluegel und Wolken
func _cabin(n: Node3D, t: float) -> void:
	n.global_transform = Transform3D(Basis(Vector3.UP, 1.9) * Basis(Vector3.BACK, sin(t * .6) * .035) * Basis(Vector3.RIGHT, -.03), _air() + Basis(Vector3.UP, 1.9) * Vector3(0, 0, t * 80)); var k := smoothstep(2.6, 4.4, t); var e := Flieger.eye() + Vector3(.16 * k, .012 * sin(t * 9.0) * .4, .10 * k)
	var d := Vector3(-.55, -.06, 1.0).lerp(Vector3(1.0, -.10, .42), k).normalized(); tcam.global_position = n.global_transform * e; tcam.look_at(tcam.global_position + n.global_basis * d, n.global_basis.y); tcam.fov = lerpf(72, 58, k); tcam.near = .04
func _plane(n: Node3D, t: float) -> void:
	var c := Vector3(-900, 620, -350) if world.region == "paris" else Vector3(0, 900, 300); n.global_transform = Transform3D(Basis(Vector3.UP, 1.9) * Basis(Vector3.BACK, sin(t * .7) * .06), c + Basis(Vector3.UP, 1.9) * Vector3(0, t * 4, t * 95))
	tcam.near = .3; tcam.fov = 52; tcam.global_position = n.global_transform * Vector3(-25 + t * 3.2, 5.5 - t * .5, 25 - t * 5.5); tcam.look_at(n.global_transform * Vector3(0, .5, 2))
func _process(dt: float) -> void:
	_st -= dt; _auto(dt); if G.playing: world.calm(fight_n != null and is_instance_valid(fight_n) or trn != null and is_instance_valid(trn) or _indoor())
	if not G.playing and title: tt += dt * .02; var a := tt + 2.2; var c := Vector3(120, 165, -60); tcam.position = c + Vector3(cos(a) * 330, 95 + sin(a * .7) * 30, sin(a) * 330); tcam.look_at(c + Vector3(0, 18, 0)); if _st <= 0: _st = 1.0; sky.set_time(17.6)
	if not G.playing or not is_instance_valid(G.player): return
	if _st <= 0: _st = .5; sky.set_time(G.hr()); Story.tick(); var ins: bool = G.player.global_position.y < world.height(G.player.global_position.x, G.player.global_position.z) + 60 and G.S.hour > 6 and G.S.hour < 20; Sfx.ambient("birds", -26.0 if ins and not busy else -70.0)
