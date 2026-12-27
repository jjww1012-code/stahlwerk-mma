class_name Fight extends Node3D
## Ablauf eines Kampfes: Einmarsch, Runden, Treffer, Boden, Ringrichter, Punktrichter, Kamera, Anzeige
var O: Dictionary
var A: Dictionary          # Ort
var r := 4.3
var sq := false
var me: Fighter
var op: Fighter
var ref := Human.new()
var cam := Camera3D.new()
var phase := "intro"       # intro fight ground break over card
var pt := 0.0
var rnd := 1
var clock := 0.0
var clock_total := 0.0
var cards := []
var yaw := 0.0
var pitch := 0.0
var shake := 0.0
var fovk := 0.0
var hud: FightHud
var G_ := {}               # Boden: top, bot, esc, sub, st, len
var hype := .3
var slow := 0.0
var big: Label
var msg_t := 0.0
var red := 0.0
var win: Fighter
var how := ""
var camo := false
var refp := Vector3(0, 0, 2)
var net := false
var auto := false          # Tests: beide KI
var _press := {}
var dmgk := 1.0
var backp: Transform3D
func start(o: Dictionary, a: Dictionary) -> void:
	O = o; A = a; r = a.r; sq = a.get("sq", false); add_child(cam); cam.near = .05; cam.far = 9000; cam.fov = 60; global_transform = Transform3D(a.basis, a.c); reset_physics_interpolation(); net = o.has("net"); lead = not net or o.get("lead", false); rdy = [false, net and Net.early]; Net.early = false; dmgk = .40 if o.kind == "spar" else .78; clock = o.len; var P := G.player; backp = P.global_transform; P.mode = "fight"; P.visible = false; P.col.disabled = true
	me = Fighter.new(); me.setup(self, G.body_look(), "me"); op = Fighter.new(); op.setup(self, o.look, "net" if net else "ai"); me.foe = op; op.foe = me; me.moves = G.S.moves; for k in me.st: me.st[k] = float(G.S[k])
	me.hp.body = clampf(60 + G.S.hp * .4, 40, 100); me.stam = clampf(55 + G.S.energy * .45, 40, 100); me.focus_b.def = 1.0 + (.0 if G.S.cond > 50 else (50 - G.S.cond) * .006); if "chin" in G.S.moves: me.focus_b.def *= .85
	op.lvl = clampf(o.lvl / 100.0, .03, 1); op.style = o.style; var b := {"box": {"str": 4, "tec": 6, "grd": -18}, "kick": {"spd": 6, "tec": 3, "grd": -14}, "grap": {"grd": 14, "str": 5, "tec": -8}, "mma": {}}[o.style] as Dictionary; for k in op.st: op.st[k] = clampf(o.lvl + b.get(k, 0), 4, 100)
	if net: for k in o.st: op.st[k] = o.st[k]
	me.position = Vector3(-1.5, 0, 0); op.position = Vector3(1.5, 0, 0); me.rotation.y = PI / 2; op.rotation.y = -PI / 2; if o.get("side", 0) == 1: me.position.x = 1.5; op.position.x = -1.5; me.rotation.y = -PI / 2; op.rotation.y = PI / 2
	add_child(ref); ref.setup(Looks.mk(777, {"sex": 0.0, "outfit": "male_casualsuit03", "top": [.05, .05, .06], "toptint": .9, "pants": [.05, .05, .05], "pantstint": .9, "shoes": "shoes03", "hat": "", "hair": "short02", "hairc": [.2, .18, .16], "beard": {"chin": 0.0, "jaw": 0.0, "mus": 0.0, "side": 0.0, "stub": .4, "dens": 1.0}, "skin": "middleage_caucasian_male"}, "npc")); ref.position = refp; hud = FightHud.new(); hud.F = self; G.ui.add_child(hud); G.ui.hud.visible = false; big = G.ui._sh(Kit.lab("", 76, Kit.PAPER, true)); big.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT); big.offset_top = -160; big.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER; big.vertical_alignment = VERTICAL_ALIGNMENT_CENTER; big.add_theme_constant_override("outline_size", 10); big.add_theme_color_override("font_outline_color", Color(0, 0, 0, .6)); hud.add_child(big)
	if A.has("crowd"): A.crowd.visible = true
	if A.has("npc") and is_instance_valid(A.npc): A.npc.visible = false
	cam.make_current(); Input.mouse_mode = Input.MOUSE_MODE_CAPTURED; phase = "intro"; pt = 0; Sfx.ambient("crowd", -12 if A.has("crowd") else -30); say_big("%s\ngegen\n%s" % [me.nm, op.nm], 3.4); _screens("%s\nVS\n%s" % [me.nm.to_upper(), op.nm.to_upper()])
func _screens(s: String) -> void: for l in A.get("screens", []): if is_instance_valid(l): l.text = s; l.pixel_size = (.75 if s.length() < 16 else .5) / 128.0
func say_big(s: String, d := 1.6) -> void: big.text = s; msg_t = d; big.modulate.a = 1
var subout_ := false
var rx := false       # gerade eine Nachricht der Gegenseite ausfuehren: nichts zuruecksenden
var lead := true      # diese Seite entscheidet Runden und Punkte
var rdy := [false, false]
var np := Vector3.INF
var ny := 0.0
func send(kind: String, a: Array) -> void: if net and Net.on and not rx: Net.fight_send(kind, a)
func ready_up() -> void:
	phase = "next"; rdy[0] = true; send("ready", []); _both()
func _both() -> void: if rdy[0] and rdy[1]: rdy = [false, false]; _round()
## Nachrichten des Mitspielers: op ist seine Figur
func recv(m: String, a: Array) -> void:
	if phase in ["over", "card"]: return
	rx = true
	match m:
		"pos": if a.size() == 6: np = a[0]; ny = a[1]; op.block = a[2]; op.duck_on = a[3]; op.stam = a[4]; if a[5].has_all(["head", "body", "leg"]): op.hp = a[5]
		"ready": rdy[1] = true; _both()
		"strike":
			if phase == "fight" and Moves.M.has(a[0]):
				op.stam = maxf(op.stam, 20)
				if not op.strike(a[0], a[1]) and op.state not in ["down", "ko", "rise"]: op.state = "free"; op.strike(a[0], a[1])
		"hit": if phase == "fight" and Moves.M.has(a[0]): rx = false; land(op, me, a[0], clampf(a[1], 0, 60), a[2], a[3])
		"fall": if phase == "fight": _drop(op, a[0], a[1], a[2], a[3], me)
		"shoot": if phase == "fight": op.state = "free"; op.stam = maxf(op.stam, 30); shoot(op)
		"stuff": if me.state == "shoot": me.done = true; me.state = "stun"; me.stun = .8; me.t = 0; say_big("Abgewehrt", .7)
		"tdfail": op.state = "stun"; op.stun = .5; op.t = 0; say_big("Takedown abgewehrt!", .7)
		"td": if phase == "fight": _to_ground(op, me)
		"gnp": if phase == "ground" and G_.top == op: G_.cd = 0; op.stam = maxf(op.stam, 20); gnp(op, a[0], a[1])
		"ghit":
			if phase == "ground" and G_.bot == me:
				var dm := clampf(a[0], 0, 60); me.hp.head = maxf(0, me.hp.head - dm); op.S.land += 1; op.S.dmg += dm; op.R.dmg += dm; shake = .3; red = .4; me.h.flinch = Vector3(0, .5, 0); Sfx.at("hit", me.h.bpos("head"), -3)
				if me.hp.head <= 0: rx = false; me.state = "ko"; me.t = 0; me.rag = Ragdoll.start(me.h, Vector3.ZERO); send("gko", []); finish(op, "Technischer K.o.")
		"gko": if phase == "ground": op.state = "ko"; op.t = 0; op.rag = Ragdoll.start(op.h, Vector3.ZERO); finish(me, "Technischer K.o.")
		"sub": if phase == "ground" and G_.top == op: G_.sub = "sub_rnc"; G_.sv = 45.0; op.S.sub += 1; say_big("Aufgabegriff!\nF oder R hämmern!", 1.2)
		"subout": if phase == "ground": G_.sv = 0.0; subout_ = true
		"stand": if phase == "ground": _stand(bool(a[0]) if a.size() else false)
		"card": _card_in(a[0], a[1])
		"over": finish(op if a[0] else me, str(a[1]).left(40))
	rx = false
func _card_in(c: Array, last: bool) -> void:
	if phase == "ground": _stand(false)
	var f := []; for x in c: f.append([x[1], x[0]])
	if last: cards.append(f); phase = "break"; pt = -99
	else: rx = false; _end_round(f)
func _unhandled_input(e: InputEvent) -> void:
	if Input.mouse_mode != Input.MOUSE_MODE_CAPTURED: return
	if e is InputEventMouseMotion: yaw = clampf(yaw - e.relative.x * G.cfg.sens * .7, -.7, .7); pitch = clampf(pitch - e.relative.y * G.cfg.sens * .7, -.9, .5); return
	if phase == "intro" and pt > .6 and (e.is_action_pressed("hitL") or e.is_action_pressed("jump")): pt = 9
	if e.is_action_pressed("cam"): camo = not camo
	for k in ["hitL", "hitR", "kickL", "kickR", "grap", "special"]: if e.is_action_pressed(k): _act(k); get_viewport().set_input_as_handled(); return
func _on(a: String) -> bool: return Input.is_action_pressed(a) and Input.mouse_mode == Input.MOUSE_MODE_CAPTURED
func _act(k: String) -> void:
	if phase == "ground": _ground_key(k); return
	if phase != "fight" or me.state in ["down", "ko", "rise", "shoot"]: return
	if k == "grap":
		if op.state == "shoot" and op.t < .36: op.done = true; op.state = "stun"; op.stun = .8; op.t = 0; op.stam -= 16; send("stuff", []); say_big("Takedown abgewehrt!", .9); G.S.grd = minf(100, G.S.grd + .1); return
		if op.state == "down" and me.dist() < 2.0: _to_ground(me, op); return
		shoot(me); return
	var side := Input.get_axis("right", "left"); var low := pitch < -.30; var sh := _on("sprint"); var du := _on("duck"); var id := ""; var fw := _on("fwd")
	match k:
		"hitL": id = "upperL" if du else "bodyL" if low else "check" if _on("back") and "check" in me.moves else "hookL" if absf(side) > .3 else "jab"
		"hitR": id = "upperR" if du else "bodyR" if low else "elbow" if absf(side) > .3 and me.dist() < 1.02 and "elbow" in me.moves else "hookR" if absf(side) > .3 else "overhand" if sh and fw and "overhand" in me.moves else "cross"
		"kickL": id = "calf" if du and "calf" in me.moves else "lowL" if du else "headL" if sh else "frontL"
		"kickR": id = "lowR" if du else "headR" if sh else "kneeB" if me.dist() < 1.02 and "kneeB" in me.moves else "side" if fw and "side" in me.moves else "bodyK"
		"special": id = "superman" if fw else "spinK" if side > .3 else "spinF" if side < -.3 else "knee"
	if not me.can(id): 
		if not hinted.has(id): hinted[id] = 1; G.toast.emit("%s musst du erst lernen (Handy, Technik)" % Moves.name_(id))
		id = {"upperL": "hookL", "upperR": "hookR", "bodyL": "jab", "bodyR": "cross", "special": ""}.get(id, "lowR" if k.begins_with("kick") else "cross")
	if me.block: me.block = false
	var pw := sh and k.begins_with("hit")
	if me.strike(id, pw):
		if me.combo > 1: tip("Kombo x%d" % (me.combo + 1), Kit.GOLD)
		elif me.stale > 1: tip("Zu oft dasselbe – er liest dich!", Kit.RED)
		return
	# waehrend des Schlags gedrueckt: bis zu drei Techniken werden als Kombo vorgemerkt
	if me.q.size() < 3: me.q.append([id, pw])
var tip_s := ""
var tip_t := 0.0
var tip_c := Color.WHITE
func tip(t: String, c := Color.WHITE, d := .8) -> void: tip_s = t; tip_t = d; tip_c = c
# ---------------------------------------------------------------- Treffer
func resolve(a: Fighter, b: Fighter, id: String, pw: bool) -> void:
	if a.ctrl == "net": return # das entscheidet die Gegenseite
	var m: Dictionary = Moves.M[id]; var d := a.dist(); var to := (b.global_position - a.global_position); to.y = 0; to = to.normalized(); var ang := absf(a.fwd().angle_to(to)); if a.h.rotation.y != 0: ang = 0
	if d > m.r + .22 or ang > .75 or b.state in ["ko", "down", "rise"]: a.missed(m); return
	if m.z == "head" and b.duck > .55 and not id.begins_with("upper"): _dodged(a, b, m); return
	if b.slip_t > 0 and m.z == "head" and not id.begins_with("hook"): _dodged(a, b, m); return
	if a.ctrl == "ai" and randf() > .74 + a.lvl * .24: a.missed(m); _whiff(b); return
	# Parade: Deckung genau im richtigen Moment
	if not net and b.block and m.z != "leg" and (b.bt < .17 if b.ctrl == "me" else randf() < b.lvl * .10):
		a.stagger(.42); a.expo = .95; b.stam = minf(b.smax, b.stam + 5); shake = maxf(shake, .10); Sfx.at("block", b.h.bpos("chest"), 0, 1.35)
		if b == me: tip("PARIERT! Jetzt kontern", Kit.GOLD, 1.0)
		else: tip("Er hat pariert!", Kit.RED)
		return
	var dm: float = m.d * (.55 + a.st.str * .0095) * (1.45 if pw else 1.0) * (.55 + .45 * a.stam / 100.0) * randf_range(.85, 1.15) * a.focus_b.atk * dmgk; var cnt: bool = b.state == "strike" and not b.done or b.state == "stun" or b.expo > 0; dm *= a.mul * _range(m, d); if cnt and a == me: tip("KONTER!", Kit.GOLD)
	if cnt: dm *= 1.35 + (.2 if "counter" in a.moves else 0.0)
	# hohe Deckung schuetzt den Kopf, tiefe (Ducken + Block) den Koerper
	var bl: bool = b.block and m.z != "leg"; var fit: bool = (m.z == "body") == (b.duck > .4)
	if bl: dm *= .16 if fit else .58
	if bl and not net:
		b.gd -= m.d * (2.1 if pw else 1.35) * a.mul
		if b.gd <= 0: b.gd = 55.0; b.stagger(.85); b.expo = .8; tip("Deckung gebrochen!", Kit.GOLD if a == me else Kit.RED, 1.1)
	if bl and not fit: bl = false
	dm *= (1.18 - b.st.def * .0036) * b.focus_b.def; land(a, b, id, dm, bl, cnt); send("hit", [id, dm, bl, cnt])
## Kicks brauchen Platz, Haken und Aufwaertshaken Naehe
func _range(m: Dictionary, d: float) -> float:
	if str(m.l).begins_with("foot"): return clampf(remap(d, .70, 1.05, .55, 1.0), .55, 1.0)
	return 1.0 if m.r < 1.2 or m.has("leap") else clampf(remap(d, .62, .85, .72, 1.0), .72, 1.0)
func _dodged(a: Fighter, b: Fighter, m: Dictionary) -> void:
	a.missed(m); a.expo = maxf(a.expo, .6); _whiff(b); if b == me: tip("Ausgewichen – kontern!", Kit.GOLD)
func _whiff(b: Fighter) -> void: if b == me: Sfx.play("swish", -4, 1.3)
func land(a: Fighter, b: Fighter, id: String, dm: float, bl: bool, cnt: bool) -> void:
	var m: Dictionary = Moves.M[id]; var dirv := b.global_position - a.global_position; dirv.y = 0; dirv = dirv.normalized(); var side := 1.0 if str(m.l).ends_with("L") else -1.0; if a.h.mirror: side = -side
	var p := b.hitpoint(m.z, a.h.bpos("chest")); a.S.land += 1; a.S.dmg += dm; a.R.dmg += dm; var heavy := dm > 9.5
	Sfx.at("block" if bl else "slap" if m.z == "leg" else "hit2" if heavy else "hit", p, clampf(-9 + dm * .7, -9, 5), 1.0 if not heavy else .92); b.hurt(m.z, dm, dirv, heavy, side); if bl: b.stam = maxf(0, b.stam - m.d * .55); b.vel += dirv * .5
	if m.has("push") and not bl: b.vel += dirv * m.push
	if b == me: shake = maxf(shake, clampf(dm * .055, .12, .9)); red = maxf(red, clampf(dm * .05, .1, .8)); pitch += randf_range(-.02, .05) * dm * .1
	elif a == me: fovk = -clampf(dm * .25, .5, 5); if heavy and not bl: slow = .09; shake = maxf(shake, .14)
	if not bl: _spray(p, dirv, dm, b.cut > .2); if m.z == "head" and randf() < dm * .012: b.cut = minf(1, b.cut + .4)
	hype = minf(1, hype + dm * .018); if heavy and not bl: Sfx.ambient("crowd", -5 if A.has("crowd") else -24)
	if bl or b.state in ["ko", "down"]: return
	if b.ctrl == "net": return
	var z: String = m.z; var lim: float = 15.5 + b.hp.head * .12 + (4 if "chin" in b.moves else 0)
	if b.hp[z] <= 0:
		var out: bool = O.kind != "spar" and (z != "leg" or b.kds > 1) and (b.kds >= 1 or randf() < .62 or dm > 13); _drop(b, dirv, z, clampf(dm / 10, .7, 2.6), out, a)
	elif z == "head" and dm > lim and randf() < (.55 if cnt else .32): _drop(b, dirv, z, clampf(dm / 9, .8, 2.8), O.kind != "spar" and b.hp.head < 45 and randf() < .6, a)
	elif z == "head" and (dm > lim * .72 or b.hp.head < 26 and dm > 6) or z == "body" and dm > 14: b.stagger(clampf(dm * .075, .5, 1.7)); if b == op: say_big("Angeschlagen!", .8)
func _drop(b: Fighter, dirv: Vector3, z: String, pw: float, out: bool, a: Fighter) -> void:
	b.kds += 1; a.S.kd += 1; a.R.kd += 1; b.fall(dirv, z, pw, out); slow = .55 if out else .25; hype = 1; Sfx.ambient("crowd", 0 if A.has("crowd") else -18); send("fall", [dirv, z, pw, out]); if out: finish(a, "K.o." if z == "head" else "Technischer K.o.")
	else: say_big("NIEDERSCHLAG!" if b == op else "Du bist am Boden!", 1.4); if b.kds >= 4 and O.kind != "spar": finish(a, "Technischer K.o.")
func _spray(p: Vector3, d: Vector3, dm: float, blood: bool) -> void:
	var g := CPUParticles3D.new(); g.one_shot = true; g.explosiveness = 1.0; g.amount = int(clampf(dm * 1.4, 4, 26)); g.lifetime = .55; g.direction = d + Vector3(0, .5, 0); g.spread = 40; g.initial_velocity_min = 1.0; g.initial_velocity_max = 2.0 + dm * .12; g.gravity = Vector3(0, -9, 0); var s := SphereMesh.new(); s.radius = .006; s.height = .012; s.radial_segments = 5; s.rings = 3; var mt := StandardMaterial3D.new(); mt.albedo_color = Color(.45, .02, .02) if blood else Color(.85, .9, .95, .7); mt.roughness = .2; s.material = mt; g.mesh = s; add_child(g); g.global_position = p; g.emitting = true; get_tree().create_timer(1.2).timeout.connect(g.queue_free)
# ---------------------------------------------------------------- Boden
func shoot(a: Fighter) -> void:
	if not a.avail() or a.stam < 14: return
	if a == me and not "takedown" in me.moves: G.toast.emit("Den Takedown lernst du bei Oleg (Handy, Technik)"); return
	a.state = "shoot"; a.t = 0; a.done = false; a.stam -= 13; a.block = false; a.h.ik.clear(); a.h.snap(.12); a.h.do("shoot", 1.0); send("shoot", [])
	if a == op: say_big("F: Takedown abwehren!", .45)
func takedown(a: Fighter, b: Fighter) -> void:
	if a.ctrl == "net": return
	if a.dist() > 1.25 or b.state in ["ko", "down", "rise"]: return
	var p: float = .52 + (a.st.grd - b.st.grd) * .009 + (.15 if b.state == "stun" else 0.0) + (100 - b.stam) * .002 - (.12 if b.ctrl == "me" and b.block else 0.0); if b.state == "strike" and not b.done: p += .15
	if randf() > clampf(p, .12, .93): b.vel += a.fwd() * 1.5; a.stun = .5; a.state = "stun"; a.t = 0; say_big("Abgewehrt", .7); send("tdfail", []); return
	send("td", []); _to_ground(a, b)
func _to_ground(a: Fighter, b: Fighter) -> void:
	a.S.td += 1; a.R.td += 1; phase = "ground"; if b.rag: var p := b.rag.pelvis(); var d := b.rag.dir(); b.global_position = Vector3(p.x, global_position.y, p.z); b.rotation.y = atan2(d.x, d.z) - global_rotation.y; b.rag.stop(); b.rag = null
	else: b.h.snap(.4); b.rotation.y = atan2(a.position.x - b.position.x, a.position.z - b.position.z)
	b.position = b.position.limit_length(r - 1.0); b.position.y = 0; for f in [a, b]: f.h.ik.clear(); f.h.act = ""; f.h.lean = Vector3.ZERO; f.h.hip_off = Vector3.ZERO; f.h.rotation.y = 0; f.block = false; f.duck_on = false; f.duck = 0; f.q.clear(); f.feet.clear(); f.vel = Vector3.ZERO; f.stun = 0; f.h.look = Vector2.ZERO
	a.h.snap(.4); a.state = "top"; b.state = "bot"; a.rotation.y = b.rotation.y + PI; a.position = b.position + b.basis.z * .10; b.h.play("down", 1, .01); a.h.play("mount", 1, .01); Sfx.at("fall", b.global_position); hype = minf(1, hype + .3); G_ = {"top": a, "bot": b, "esc": 0.0, "sub": "", "sv": 50.0, "t": 0.0, "cd": .8, "ai": 1.0}; yaw = 0; pitch = 0; say_big("Takedown!", .9)
func _ground_key(k: String) -> void:
	if G_.is_empty(): return
	if G_.sub != "":
		if k in ["grap", "special"]: G_.sv += (2.6 + me.st.str * .02) * (1 if G_.top == me else -1)
		return
	if G_.top == me:
		if k in ["hitL", "hitR"]: gnp(me, k == "hitL", _on("sprint"))
		elif k == "special": sub(me)
		elif k == "grap": _stand(false)
	elif k in ["grap", "hitL", "hitR"]: G_.esc += 2.0 + me.st.grd * .035 + me.st.str * .012; me.stam = maxf(0, me.stam - .5)
func gnp(a: Fighter, left: bool, pw: bool) -> void:
	if G_.cd > 0 or a.stam < 5: return
	G_.cd = .42 if not pw else .75; a.stam -= 4.5 if not pw else 8.0; a.h.snap(.08); a.h.do("gnpL" if left else "gnpR", 1.25 if not pw else .95); a.S.thrown += 1; var b: Fighter = G_.bot; send("gnp", [left, pw]); await get_tree().create_timer(.26 if not pw else .34).timeout
	if phase != "ground" or G_.is_empty() or a.ctrl == "net": return
	var bl := b.block and randf() < .75; var dm = (8.0 if not pw else 13.0) * (.5 + a.st.str * .009) * (.6 + .4 * a.stam / 100) * (.2 if bl else 1.0) * dmgk * (1.15 - b.st.def * .003); a.S.land += 1; a.S.dmg += dm; a.R.dmg += dm; var p := b.h.bpos("head") + Vector3(0, .1, 0); Sfx.at("block" if bl else "hit", p, -3); b.hp.head = maxf(0, b.hp.head - dm); b.h.flinch = Vector3(0, .5 if left else -.5, 0); b.fl = Vector3.ZERO; if b == me: shake = .3; red = .4
	else: shake = .1; fovk = -2
	if not bl: _spray(p, Vector3.UP, dm, b.cut > .2); if randf() < .10: b.cut = minf(1, b.cut + .35)
	send("ghit", [dm])
	if b.hp.head > 0 or b.ctrl == "net": return
	if O.kind == "spar": b.hp.head = 20; _stand(true)
	else: b.state = "ko"; b.t = 0; b.rag = Ragdoll.start(b.h, Vector3.ZERO); finish(a, "Technischer K.o.")
func sub(a: Fighter) -> void:
	var have := [] if a == me else ["sub_rnc", "sub_arm"]; if a == me: for s in ["sub_rnc", "sub_arm"]: if s in me.moves: have.append(s)
	if have.is_empty(): G.toast.emit("Aufgabegriffe lernst du über das Handy (Technik)"); return
	G_.sub = have.back(); G_.sv = 45.0 + (a.st.grd - G_.bot.st.grd) * .25; a.S.sub += 1; send("sub", []); say_big("%s!\nF oder R hämmern!" % Moves.name_(G_.sub), 1.2)
func _stand(esc: bool) -> void:
	if G_.is_empty(): return
	var a: Fighter = G_.top; var b: Fighter = G_.bot; G_ = {}; phase = "fight"; send("stand", [esc])
	for f in [a, b]: f.h.snap(.4); f.t = 0; f.h.flinch = Vector3.ZERO; f.h.play("stance", 1, .01); f.feet.clear()
	a.position -= b.basis.z * -.9; b.state = "rise"; b.dur = b.h.do("getup", 2.9); b.t = 0; a.state = "free"; if esc: a.stun = .5; a.state = "stun"
func _ground(dt: float) -> void:
	var a: Fighter = G_.top; var b: Fighter = G_.bot; G_.t += dt; G_.cd -= dt; G_.ai -= dt; a.S.ctl += dt; a.R.ctl += dt; a.t += dt; b.t += dt; b.h.flinch = b.h.flinch.lerp(Vector3.ZERO, dt * 8); for f in [a, b]: f._wear(dt); f.stam = minf(f.smax, f.stam + dt * 3.4)
	b.block = _on("jump") or _on("block") if b == me else b.ctrl == "ai" and sin(G_.t * 2.3) > .5 - b.lvl; b.bw = lerpf(b.bw, 1.0 if b.block else 0.0, dt * 10); if b.block: var hd := b.h.bpos("head"); b.h.ik = [["handL", hd + b.global_basis.x * .10 + Vector3(0, .24, 0) + b.fwd() * .08, b.bw], ["handR", hd - b.global_basis.x * .10 + Vector3(0, .24, 0) + b.fwd() * .08, b.bw]]
	else: b.h.ik.clear()
	if G_.sub != "":
		if a.ctrl != "me": G_.sv += dt * (5 + a.st.grd * .22)
		if b.ctrl == "ai": G_.sv -= dt * (6 + b.st.grd * .22 + b.stam * .05)
		var hd := b.h.bpos("neck"); a.h.ik = [["handL", hd + Vector3(0, .1, 0) + a.global_basis.x * .08, 1.0], ["handR", hd + Vector3(0, .12, 0) - a.global_basis.x * .08, 1.0]]; a.h.lean.x = lerpf(a.h.lean.x, .55, dt * 5); shake = maxf(shake, .05)
		if G_.sv >= 100 and b.ctrl != "net": a.h.ik.clear(); finish(a, "Aufgabe (%s)" % Moves.name_(G_.sub)); return
		if G_.sv <= 0 and b.ctrl == "net" and not subout_: G_.sv = 1.0
		if G_.sv <= 0: subout_ = false; if b == me: send("subout", [])
		if G_.sv <= 0: a.h.ik.clear(); a.h.lean.x = 0; G_.sub = ""; G_.esc += 45; say_big("Befreit!", .8)
		return
	if a.ctrl == "ai" and G_.ai <= 0:
		G_.ai = randf_range(.55, 1.3) * (1.4 - a.lvl * .6)
		if randf() < (.12 if a.style == "grap" else .03) and G_.t > 3: sub(a)
		else: gnp(a, randf() < .5, randf() < .25)
	if b.ctrl == "ai": G_.esc += dt * (7 + b.st.grd * .11 + b.stam * .05 - a.st.grd * .06)
	else: G_.esc += dt * 2.0
	if G_.esc >= 100 and b.ctrl != "net" or G_.t > 28: _stand(true); say_big("Wieder auf den Beinen", .8)
# ---------------------------------------------------------------- Ablauf
func _process(dt: float) -> void:
	slow = maxf(0, slow - dt / maxf(Engine.time_scale, .05)); Engine.time_scale = .28 if slow > 0 else 1.0; pt += dt; msg_t -= dt; big.modulate.a = clampf(msg_t * 3, 0, 1); shake = maxf(0, shake - dt * 1.9); red = maxf(0, red - dt * 1.1); fovk = lerpf(fovk, 0, minf(1, dt * 7)); hype = lerpf(hype, .22, dt * .3)
	if A.has("crowd") and is_instance_valid(A.crowd): A.crowd.material_override.set_shader_parameter("hype", hype if phase != "intro" else .55)
	if Engine.get_process_frames() % 90 == 0: Sfx.ambient("crowd", lerpf(-16, -4, hype) if A.has("crowd") else -34)
	match phase:
		"intro":
			for f in [me, op]: f.h.play("stance", 1)
			if pt > 4.4 or auto and pt > .5:
				if net: ready_up()
				else: _round()
		"fight":
			clock -= dt; clock_total += dt
			if pt > 1.0:
				if auto: me.ai(dt)
				else: _me(dt)
				if op.ctrl == "ai": op.ai(dt)
			if net and np != Vector3.INF and op.state in ["free", "strike", "stun"]: var dv: Vector3 = op.basis.inverse() * (np - op.position); op.mv = (Vector2(dv.x, dv.z) * 5.0).limit_length(1.0); op.position = op.position.lerp(np, minf(1, dt * 9)); op.rotation.y = lerp_angle(op.rotation.y, ny, minf(1, dt * 12))
			me.step(dt); op.step(dt); if clock <= 0 and me.state not in ["down", "ko"] and op.state not in ["down", "ko"]: _end_round()
		"ground": clock -= dt; clock_total += dt; _ground(dt); if phase == "ground" and clock <= 0: _stand(false); _end_round()
		"break", "next":
			for f in [me, op]: f.step(dt)
			if net and phase == "break" and pt > 14: _next({})
		"over":
			for f in [me, op]: if f.state in ["ko", "win", "down"] or f.rag: f.step(dt)
			if pt > (4.6 if how != "Punkte" else 3.0): _card()
	_ref(dt); _cam(dt); hud.queue_redraw(); if net and me and Engine.get_process_frames() % 3 == 0: send("pos", [me.position, me.rotation.y, me.block, me.duck_on, me.stam, me.hp])
func _me(_dt: float) -> void:
	var c := Input.mouse_mode == Input.MOUSE_MODE_CAPTURED; me.mv = Vector2(Input.get_axis("right", "left"), Input.get_axis("back", "fwd")).limit_length(1.0) if c else Vector2.ZERO; var bl := _on("jump") or _on("block"); tip_t = maxf(0, tip_t - _dt)
	if (Input.is_action_just_pressed("jump") or Input.is_action_just_pressed("block")) and me.feint(): tip("Finte", Color.WHITE, .5); op.think = maxf(op.think, .3)
	if bl and me.state == "free": me.block = true; me.q.clear()
	elif not bl: me.block = false
	me.duck_on = _on("duck"); me.yaw_off = yaw * .55; me.aimp = clampf(-pitch, -.4, .8); if Input.is_action_just_pressed("sprint") and absf(me.mv.x) > .3 and me.stam > 6: me.slip = signf(me.mv.x) * -1.0; me.slip_t = .34; me.stam -= 4; me.vel += me.global_basis.x * signf(me.mv.x) * 1.6
	yaw = lerpf(yaw, 0, _dt * 1.4)
	if op.state == "down" and op.t < .3 and me.dist() < 2.4 and msg_t < .2: say_big("F: Nachsetzen!", .7)
func _round() -> void:
	phase = "fight"; pt = 0; clock = O.len; Sfx.play("bell"); say_big("RUNDE %d" % rnd, 1.2); hype = .8
	if rnd == 1: me.position = Vector3(-1.5 * (1 if O.get("side", 0) == 0 else -1), 0, 0); op.position = -me.position
	for f in [me, op]: f.R = {"dmg": 0.0, "kd": 0, "td": 0, "ctl": 0.0}; f.state = "free"; f.feet.clear()
func _score(f: Fighter) -> float: return f.R.dmg + f.R.kd * 28 + f.R.td * 8 + f.R.ctl * .7
func _end_round(got := []) -> void:
	if not lead and got.is_empty(): phase = "break"; pt = -20; me.mv = Vector2.ZERO; me.q.clear(); return # die andere Seite wertet
	Sfx.play("bell"); var a := _score(me); var b := _score(op); var c := []; for j in 3: var n := (a + 4) * randf_range(.88, 1.12) - (b + 4) * randf_range(.88, 1.12); c.append([10, 8 if a > b * 2.4 + 20 else 9] if n > 0 else [8 if b > a * 2.4 + 20 else 9, 10])
	if got.size(): c = got
	cards.append(c); if net and lead: send("card", [c, rnd >= int(O.rounds)])
	if rnd >= int(O.rounds): _decision(); return
	phase = "break"; pt = 0; rnd += 1
	for f in [me, op]: f.mv = Vector2.ZERO; f.q.clear(); f.block = false; f.duck_on = false; f.stam = minf(f.smax, f.stam + 34 + f.st.sta * .3); f.hp.head = minf(100, f.hp.head + 7); f.hp.body = minf(100, f.hp.body + 7); f.hp.leg = minf(100, f.hp.leg + 8)
	if auto: _next({}); return
	var t := "Runde vorbei. " + ("Du führst. Nicht dumm werden!" if a > b else "Der war besser. Wach auf!") + (" Der Körper ist weich, geh runter!" if op.hp.body < op.hp.head else " Sein Kinn wackelt!" if op.hp.head < 50 else ""); G.ui.dialog("Oleg in der Ecke", t, [["Mehr Druck! (+15 % Schaden)", _next.bind({"atk": 1.15})], ["Deckung hoch! (-15 % Treffer-Schaden)", _next.bind({"def": .85})], ["Durchatmen (+25 Ausdauer)", _next.bind({"sta": 25})]]); G.ui.done = _next.bind({}); G.ui.hud.visible = false
func _next(b: Dictionary) -> void:
	if phase != "break" or net and pt < 0: return
	phase = "next"; G.ui.done = Callable(); me.focus_b.atk = b.get("atk", 1.0); me.focus_b.def *= b.get("def", 1.0); me.stam = minf(100, me.stam + b.get("sta", 0)); if not auto: G.ui.close()
	G.ui.hud.visible = false
	if net: ready_up()
	else: _round()
func _tot(j: int) -> Vector2i:
	var v := Vector2i.ZERO
	for c in cards: v += Vector2i(c[j][0], c[j][1])
	return v
func _decision() -> void:
	var x := 0
	for j in 3: var t := _tot(j); x += signi(t.x - t.y)
	finish(me if x > 0 or x == 0 and me.S.dmg >= op.S.dmg else op, "Punkte")
func finish(w: Fighter, s: String) -> void:
	if phase in ["over", "card"]: return
	win = w; how = s; phase = "over"; pt = 0; hype = 1; send("over", [w == me, s]); Sfx.play("bell"); G_ = {}; for f in [me, op]: f.q.clear(); f.mv = Vector2.ZERO; f.h.ik.clear(); f.h.lean = Vector3.ZERO; f.block = false
	if w.state == "top": w.h.snap(.5); w.position -= w.fwd() * .5
	if w.state != "ko": w.state = "win"; w.t = 0; w.h.act = ""; w.h.rotation.y = 0; w.h.play("victory", 1, .4)
	var l := w.foe; if l.state in ["bot"]: l.state = "win"; l.h.play("down")
	elif l.state not in ["ko", "down"]: l.state = "win"; l.h.play("idle", 1, .4)
	say_big("K.O.!" if s == "K.o." else "T.K.O.!" if s.begins_with("Tech") else "AUFGABE!" if s.begins_with("Auf") else "ENTSCHEIDUNG", 2.6); _screens("SIEGER\n" + w.nm.to_upper()); Sfx.ambient("crowd", 1 if A.has("crowd") else -20)
func give_up() -> void: finish(op, "Aufgabe")
func _card() -> void:
	phase = "card"; pt = 0; Engine.time_scale = 1; if auto: print("ERGEBNIS ", win.nm, " ", how, " Runde ", rnd, " ", me.S, " ", op.S); _done(); return
	var l := []; for q in [["Geworfen", "thrown"], ["Getroffen", "land"], ["Schaden", "dmg"], ["Niederschläge", "kd"], ["Takedowns", "td"], ["Kontrolle (s)", "ctl"]]: l.append([q[0], "%d    :    %d" % [int(me.S[q[1]]), int(op.S[q[1]])], null])
	if how == "Punkte":
		for j in 3: var t := _tot(j); l.append(["Punktrichter %d" % (j + 1), "%d    :    %d" % [t.x, t.y], null])
	l.append(["Weiter", "", _done]); G.ui.list("SIEG!" if win == me else "Niederlage", "%s gewinnt durch %s in Runde %d" % [win.nm, how, rnd], l); G.ui.done = _done; G.ui.hud.visible = false
var left_ := false
func _done() -> void:
	if left_: return
	left_ = true; G.ui.done = Callable(); Engine.time_scale = 1; var w := win == me; if A.has("crowd") and is_instance_valid(A.crowd): A.crowd.visible = false
	_screens("UFB\nFIGHT NIGHT"); Sfx.ambient("crowd", -80); hud.queue_free(); var P := G.player; P.visible = true; P.col.disabled = false; P.mode = "walk"; P.global_transform = backp; P.reset_physics_interpolation(); P.cam.make_current(); G.main.busy = false; G.main.fight_n = null; if A.has("npc") and is_instance_valid(A.npc): A.npc.visible = true
	G.ui.close(); if not auto: Story.result(O, w, how, rnd)
	if O.kind == "net": Net.fight_end()
	queue_free()
func _exit_tree() -> void: Engine.time_scale = 1; if is_instance_valid(hud): hud.queue_free()
var hinted := {}
func _ref(dt: float) -> void:
	if not ref.ready_: return
	ref.visible = Vector2(cam.global_position.x - ref.global_position.x, cam.global_position.z - ref.global_position.z).length() > .95
	var m := (me.position + op.position) / 2; var d := op.position - me.position; var s := Vector3(-d.z, 0, d.x).normalized(); if s.dot(ref.position - m) < 0: s = -s
	if not fpv(): s = m - to_local(cam.global_position); s.y = 0; s = s.normalized()
	var g := m + s * 2.3; if sq: g = g.clamp(Vector3(-r, 0, -r), Vector3(r, 0, r))
	else: g = g.limit_length(r)
	var v := g - ref.position; var sp := clampf(v.length() * 1.5, 0, 2.2); if v.length() < .25: sp = 0
	ref.position += v.normalized() * sp * dt; ref.position.y = 0; ref.rotation.y = lerp_angle(ref.rotation.y, atan2(m.x - ref.position.x, m.z - ref.position.z), minf(1, dt * 6)); ref.loco(sp)
func _cam(dt: float) -> void:
	var j := Vector3(sin(pt * 47), cos(pt * 39), sin(pt * 53)) * shake * .022
	if phase in ["intro", "over", "card"] or camo or auto or not me.h.ready_:
		var c: Vector3 = (me.position + op.position) / 2; if phase == "over" and win and not auto: c = win.position if pt > 2 else c
		var a := pt * .28 + .9 if phase != "fight" else atan2(op.position.x - me.position.x, op.position.z - me.position.z) + PI / 2; var R := 3.7 if phase == "intro" else 2.9; var e := to_global(c + Vector3(sin(a) * R, 1.5, cos(a) * R)); cam.global_position = cam.global_position.lerp(e, 1.0 if pt < .1 else minf(1, dt * 4)) + j; cam.look_at(to_global(c + Vector3(0, 1.0 if phase != "ground" else .5, 0))); cam.fov = lerpf(cam.fov, 58, dt * 4); _body(true)
		return
	_body(false); var hd := me.h.bone("head"); var up := Vector3(0, .10, 0); var y := global_rotation.y + me.rotation.y + yaw * .45
	if me.rag: var b := me.rag.rb["head"].global_basis as Basis; var w := Transform3D(hd.basis * Basis(Vector3.UP, PI), hd.origin + hd.basis * Vector3(0, .08, .13)); cam.global_transform = cam.global_transform.interpolate_with(w, minf(1, dt * 20)); return
	var to := op.h.bpos("chest") - hd.origin; var tp := atan2(to.y + .12, Vector2(to.x, to.z).length()); var f := Vector3(sin(y), 0, cos(y)); var p := hd.origin + up + f * .10; var pt2 := tp * .75 + pitch
	if phase == "fight" and op.h.ready_: # Kopf des Gegners darf nie das Bild fuellen
		var near := .70 - p.distance_to(op.h.bpos("head") + Vector3(0, .1, 0)); if near > 0: near = minf(near, .36); p += -f * near + Vector3(0, near * .3, 0)
	if phase == "ground": pt2 = tp * .9 + pitch * .6; p = hd.origin + Vector3(0, .1, 0) + f * (.08 if G_.get("top") == me else -.02)
	if me.state == "rise": var q := Transform3D(hd.basis * Basis(Vector3.UP, PI), hd.origin + hd.basis * Vector3(0, .08, .13)); cam.global_transform = cam.global_transform.interpolate_with(q, minf(1, dt * 9)); return
	var bs := Basis(Vector3.UP, y + PI) * Basis(Vector3.RIGHT, pt2 + me.h.flinch.x * .35) * Basis(Vector3.BACK, me.slip * .16 + me.h.flinch.z * .3); cam.global_basis = cam.global_basis.orthonormalized().slerp(bs.orthonormalized(), minf(1, dt * 22)); cam.global_position = cam.global_position.lerp(p, minf(1, dt * 30)) + j; cam.fov = lerpf(cam.fov, 80, dt * 6) + fovk * dt * 10
var _bv := false
func fpv() -> bool: return phase in ["fight", "break"] and not camo and not auto
func _body(full: bool) -> void: if full != me.h.headon: me.h.head(full)
class FightHud extends Control:
	var F: Fight
	func _ready() -> void: set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT); mouse_filter = Control.MOUSE_FILTER_IGNORE; theme = Kit.theme()
	func _bar(p: Vector2, w: float, h: float, v: float, c: Color, rev := false) -> void:
		draw_rect(Rect2(p, Vector2(w, h)), Color(0, 0, 0, .6)); var x := w * clampf(v / 100.0, 0, 1); draw_rect(Rect2(p + Vector2(w - x if rev else 0.0, 0), Vector2(x, h)), c)
	func _tx(p: Vector2, s: String, sz: int, c := Kit.PAPER, al := HORIZONTAL_ALIGNMENT_LEFT, w := -1.0) -> void: var f := Kit.font(700); draw_string_outline(f, p, s, al, w, sz, 6, Color(0, 0, 0, .7)); draw_string(f, p, s, al, w, sz, c)
	func _side(f: Fighter, x: float, rev: bool) -> void:
		var w := 430.0; var y := 38.0; _tx(Vector2(x, y), f.nm, 28, Kit.PAPER, HORIZONTAL_ALIGNMENT_RIGHT if rev else HORIZONTAL_ALIGNMENT_LEFT, w)
		_bar(Vector2(x, y + 12), w, 15, f.hp.head, Color(.86, .16, .13).lerp(Color(1, .75, .2), 0.0 if f.hp.head > 30 else .5 + .5 * sin(F.pt * 12)), rev); var hw := (w - 8) / 2; _bar(Vector2(x, y + 31), hw, 9, f.hp.body if not rev else f.hp.leg, Color(.85, .45, .15) if not rev else Color(.65, .35, .6), rev); _bar(Vector2(x + hw + 8, y + 31), hw, 9, f.hp.leg if not rev else f.hp.body, Color(.65, .35, .6) if not rev else Color(.85, .45, .15), rev)
		_bar(Vector2(x, y + 45), w, 8, f.stam, Color(.35, .7, .9), rev); _bar(Vector2(x, y + 55), w, 4, f.gd, Color(.85, .85, .8), rev); _tx(Vector2(x, y + 76), "KOPF / KÖRPER / BEINE / AUSDAUER / DECKUNG", 12, Color(1, 1, 1, .6), HORIZONTAL_ALIGNMENT_RIGHT if rev else HORIZONTAL_ALIGNMENT_LEFT, w)
	func _draw() -> void:
		if F.red > 0: for i in 5: var k := 26.0 * (i + 1); var c := Color(.7, .02, .02, F.red * .11); draw_rect(Rect2(0, 0, size.x, k * 2), c); draw_rect(Rect2(0, size.y - k * 2, size.x, k * 2), c); draw_rect(Rect2(0, 0, k * 2.4, size.y), c); draw_rect(Rect2(size.x - k * 2.4, 0, k * 2.4, size.y), c)
		if F.phase in ["card"]: return
		_side(F.me, 34, false); _side(F.op, size.x - 464, true); var c := size.x / 2; draw_rect(Rect2(c - 82, 14, 164, 74), Color(.05, .055, .06, .85)); draw_rect(Rect2(c - 82, 14, 164, 4), Kit.RED); var t := maxi(0, int(ceil(F.clock))); _tx(Vector2(c - 82, 58), "%d:%02d" % [t / 60, t % 60], 40, Kit.PAPER, HORIZONTAL_ALIGNMENT_CENTER, 164); _tx(Vector2(c - 82, 80), "RUNDE %d / %d" % [F.rnd, int(F.O.rounds)], 15, Kit.DIM, HORIZONTAL_ALIGNMENT_CENTER, 164)
		if F.tip_t > 0 and F.phase == "fight": _tx(Vector2(c - 400, size.y * .70), F.tip_s, 30, Color(F.tip_c, clampf(F.tip_t * 4, 0, 1)), HORIZONTAL_ALIGNMENT_CENTER, 800)
		if F.phase == "fight" and F.rnd == 1 and F.pt < 14: _tx(Vector2(c - 600, size.y - 46), "Nach dem Treffer weiterschlagen = Kombo   Block im letzten Moment = Parade   Block beim Ausholen = Finte   Ducken + Block = tiefe Deckung", 18, Color(1, 1, 1, .75), HORIZONTAL_ALIGNMENT_CENTER, 1200)
		if F.phase == "ground" and F.G_.size():
			var top: bool = F.G_.top == F.me; var y := size.y - 130
			if F.G_.sub != "": _bar(Vector2(c - 230, y), 460, 20, F.G_.sv, Kit.GOLD); _tx(Vector2(c - 300, y - 12), "F / R HÄMMERN: " + ("Griff zuziehen!" if top else "Befreien!"), 24, Kit.PAPER, HORIZONTAL_ALIGNMENT_CENTER, 600)
			else: _bar(Vector2(c - 230, y), 460, 14, F.G_.esc, Color(.35, .7, .9)); _tx(Vector2(c - 420, y - 12), "Maus: schlagen   Shift: hart   R: Aufgabegriff   F: aufstehen" if top else "F hämmern: aufstehen   Leertaste: Kopf schützen", 22, Kit.PAPER, HORIZONTAL_ALIGNMENT_CENTER, 840)
