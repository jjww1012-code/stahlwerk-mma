class_name Street extends Node3D
## Faeuste und Waffen auf der Strasse: Trefferzonen am Koerper, Reaktionen, Verletzungen, Flucht, Gegenwehr
const W := {
	"faust": {"n": "Fäuste"},
	"bat": {"n": "Baseballschläger", "p": 40, "d": 38.0, "cd": .62, "r": 1.75},
	"pistole": {"n": "Pistole", "p": 450, "d": 34.0, "cd": .19, "mag": 15, "rl": 1.5, "sp": .010, "rec": .028, "am": 60, "ap": 30, "az": 56.0},
	"flinte": {"n": "Schrotflinte", "p": 900, "d": 15.0, "cd": .85, "mag": 6, "rl": 2.4, "sp": .045, "rec": .085, "n_": 8, "am": 24, "ap": 40, "az": 58.0},
	"gewehr": {"n": "Sturmgewehr", "p": 2200, "d": 27.0, "cd": .095, "mag": 30, "rl": 2.1, "sp": .016, "rec": .018, "auto": true, "am": 120, "ap": 80, "az": 44.0}}
const ORDER := ["faust", "bat", "pistole", "flinte", "gewehr"]
var cur := "faust"
var cd := 0.0
var rl := 0.0
var aim := 0.0
var kick := 0.0
var swing := -1.0
var swung := false
var hit_t := -1.0       # Zeitpunkt, an dem der Schlag ankommt
var hit := {}
var tgt := Vector3.ZERO
var hand := "handR"
var reach := 0.0
var side := 0
var up_t := 0.0         # Faeuste bleiben kurz oben
var model: Node3D
var mz := Vector3.ZERO  # Muendung im Waffenraum
var gripL := Vector3.ZERO
var von := 0            # Mitspieler, der gerade trifft (0: man selbst)
var V := {}             # Opfer: instance_id -> Zustand
var holes: Array = []
var flash := OmniLight3D.new()
var fl_t := 0.0
var cl := CanvasLayer.new()
var cross := Label.new()
var amm := Label.new()
var hurt_t := 0.0
var schrei_t := 0.0
var fleck: ImageTexture
var out := false
static var test := false   # Testlauf: Maus nicht einfangen
func _ready() -> void:
	flash.light_color = Color(1, .78, .42); flash.omni_range = 9; flash.light_energy = 0; add_child(flash)
	add_child(cl); cl.layer = 2; _fleck()
	cross = Kit.lab("+", 26, Color(1, 1, 1, .8)); cross.set_anchors_and_offsets_preset(Control.PRESET_CENTER); cl.add_child(cross)
	amm = Kit.lab("", 24, Kit.PAPER, true); amm.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_RIGHT); amm.position += Vector2(-250, -70); cl.add_child(amm)
	if not G.S.has("waf"): G.S.waf = {}
	if G.S.waf.has(G.S.get("wcur", "")): equip(G.S.wcur)
func _on() -> bool:
	var p := G.player; return G.playing and is_instance_valid(p) and p.mode in ["walk", "veh", "mit"] and not G.main.busy and not G.ui.modal and not out and (test or Input.mouse_mode == Input.MOUSE_MODE_CAPTURED)
# ---------------------------------------------------------------- Besitz
func own() -> Array: return ORDER.filter(func(k): return k == "faust" or G.S.waf.has(k))
func give(k: String) -> void:
	var w: Dictionary = W[k]
	if not G.S.waf.has(k): G.S.waf[k] = [w.get("mag", 0), w.get("am", 0)]
	else: G.S.waf[k][1] += w.get("am", 0)
	equip(k)
func equip(k: String) -> void:
	cur = k; G.S.wcur = k; rl = 0; swing = -1; hit_t = -1
	if model: model.queue_free(); model = null
	if k == "faust": return
	model = Node3D.new(); model.top_level = true; add_child(model); var b := MB.new(); _build(k, b); var m := MeshInstance3D.new(); m.mesh = b.mesh(); m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; model.add_child(m); model.visible = false
func _build(k: String, b: MB) -> void:
	# Lauf zeigt nach -Z, Griff im Ursprung
	var bk := Color(.035, .036, .04); var gr := Color(.16, .165, .175); var ho := Color(.30, .15, .07); var gu := Color(.05, .05, .052)
	match k:
		"bat":
			b.lathe(Vector3.ZERO, [Vector2(0, -.12), Vector2(.026, -.12), Vector2(.026, -.105), Vector2(.0145, -.095), Vector2(.0145, .20), Vector2(.018, .30), Vector2(.030, .48), Vector2(.034, .62), Vector2(.034, .70), Vector2(.026, .73), Vector2(0, .74)], Color(.56, .36, .18), 18, "std", Basis(Vector3.RIGHT, -PI / 2))
			b.lathe(Vector3.ZERO, [Vector2(.0165, -.09), Vector2(.0165, .16)], gu, 14, "rubber", Basis(Vector3.RIGHT, -PI / 2)); gripL = Vector3(0, 0, .055)
		"pistole":
			Gear.bev(b, Vector3(0, .062, -.055), Vector3(.026, .032, .185), .004, bk, "metal"); Gear.bev(b, Vector3(0, .038, -.045), Vector3(.024, .020, .165), .003, gr, "std"); b.xf = Transform3D(Basis(Vector3.RIGHT, -.24), Vector3(0, -.012, .012))
			Gear.bev(b, Vector3(0, -.018, .016), Vector3(.028, .098, .046), .007, gu, "rubber")
			b.xf = Transform3D()
			b.rod(Vector3(0, .064, -.149), Vector3(0, .064, -.158), .0065, Color(.01, .01, .01), 10, "metal"); b.torus(Vector3(0, .016, -.030), .020, .003, gr, 16, "std", Basis(Vector3.BACK, PI / 2)); b.box(Vector3(0, .012, -.024), Vector3(.005, .020, .006), bk, "metal")
			b.box(Vector3(0, .081, -.142), Vector3(.004, .007, .006), Color(.9, .9, .9)); for s in [-1, 1]: b.box(Vector3(s * .007, .081, .030), Vector3(.007, .007, .006), bk)
			for i in 6: for s in [-1, 1]: b.box(Vector3(s * .0132, .062, .006 + i * .0055), Vector3(.0012, .024, .0022), gr)
			mz = Vector3(0, .064, -.16); gripL = Vector3(-.012, -.018, .010)
		"flinte":
			b.rod(Vector3(0, .058, -.08), Vector3(0, .058, -.62), .0125, bk, 14, "metal"); b.rod(Vector3(0, .032, -.08), Vector3(0, .032, -.55), .0125, gr, 14, "metal"); Gear.bev(b, Vector3(0, .040, .01), Vector3(.040, .060, .20), .008, bk, "metal")
			b.rod(Vector3(0, .032, -.26), Vector3(0, .032, -.44), .021, ho, 14); for i in 9: b.torus(Vector3(0, .032, -.275 - i * .019), .0205, .0018, Color(.18, .08, .04), 14, "std", Basis(Vector3.RIGHT, PI / 2))
			b.rod(Vector3(0, .028, .10), Vector3(0, -.012, .22), .017, ho, 12); Gear.bev(b, Vector3(0, -.028, .31), Vector3(.036, .110, .20), .012, ho); Gear.bev(b, Vector3(0, -.028, .416), Vector3(.038, .114, .016), .004, gu, "rubber")
			b.torus(Vector3(0, .004, .045), .021, .003, bk, 16, "metal", Basis(Vector3.BACK, PI / 2)); b.ball(Vector3(0, .073, -.61), .0035, Color(.85, .65, .2), 8, "metal"); mz = Vector3(0, .058, -.63); gripL = Vector3(0, .012, -.265)
		"gewehr":
			Gear.bev(b, Vector3(0, .050, -.02), Vector3(.036, .058, .25), .006, bk, "metal"); Gear.bev(b, Vector3(0, .055, -.26), Vector3(.040, .046, .23), .008, gu, "std"); b.rod(Vector3(0, .058, -.37), Vector3(0, .058, -.53), .0085, bk, 12, "metal"); b.rod(Vector3(0, .058, -.53), Vector3(0, .058, -.575), .012, gr, 12, "metal")
			for i in 14: b.box(Vector3(0, .083, .09 - i * .033), Vector3(.021, .006, .017), bk, "metal")
			for i in 5: for s in [-1, 1]: b.box(Vector3(s * .0205, .055, -.18 - i * .040), Vector3(.002, .012, .024), Color(.01, .01, .01))
			for i in 5: Gear.bev(b, Vector3(0, -.010 - i * .026, -.060 - i * i * .0028), Vector3(.024, .032, .058), .004, gr, "std")
			Gear.bev(b, Vector3(0, -.030, .078), Vector3(.030, .090, .040), .009, gu, "rubber"); b.torus(Vector3(0, .008, .035), .020, .003, bk, 16, "metal", Basis(Vector3.BACK, PI / 2))
			b.rod(Vector3(0, .052, .10), Vector3(0, .052, .25), .014, gr, 12, "metal"); Gear.bev(b, Vector3(0, .026, .27), Vector3(.034, .098, .10), .010, gu); Gear.bev(b, Vector3(0, .026, .325), Vector3(.036, .104, .012), .004, gu, "rubber")
			b.box(Vector3(0, .090, .02), Vector3(.030, .008, .050), bk, "metal"); b.torus(Vector3(0, .114, .02), .019, .0028, bk, 24, "metal", Basis(Vector3.RIGHT, PI / 2)); b.ball(Vector3(0, .114, .02), .0011, Color(1, .06, .03), 6, "emit"); b.box(Vector3(0, .092, -.50), Vector3(.004, .024, .006), bk); mz = Vector3(0, .058, -.58); gripL = Vector3(0, .030, -.20)
# ---------------------------------------------------------------- Eingabe
func _unhandled_input(e: InputEvent) -> void:
	if not _on(): return
	if e is InputEventMouseButton and e.pressed and e.button_index in [MOUSE_BUTTON_WHEEL_UP, MOUSE_BUTTON_WHEEL_DOWN]:
		var o := own(); if o.size() < 2: return
		equip(o[wrapi(o.find(cur) + (1 if e.button_index == MOUSE_BUTTON_WHEEL_UP else -1), 0, o.size())]); Sfx.play("ui", -10); G.ui.info(W[cur].n); get_tree().create_timer(1.2).timeout.connect(func(): G.ui.info("")); return
	if G.player.mode != "walk" and not W[cur].has("mag"): return
	if cur == "faust":
		if e.is_action_pressed("hitL"): _box(["jab", "hookL"][side % 2] if up_t > 0 else "jab", "handL")
		elif e.is_action_pressed("hitR"): _box(["cross", "hookR"][side % 2] if up_t > 0 else "cross", "handR")
		elif e.is_action_pressed("kickL"): _box("lowR", "footR")
		elif e.is_action_pressed("special"):
			if G.S.get("sp", "") == "": G.toast.emit("Du kannst noch keinen Spezialschlag. Besieg einen deiner Leute in der Stadt.")
			elif sp_cd <= 0 and not ich.has("sp") and G.player.puste > 15: sp_cd = 2.5; G.player.puste -= 15; hit_t = -1; cd = .8; up_t = 0; _sp_start(ich, G.player.hum, G.S.sp)
	elif cur == "bat":
		if e.is_action_pressed("hitL") and cd <= 0: swing = 0.0; swung = false; cd = W.bat.cd; Net.live.ev("schlag", []); Sfx.at("swish", G.player.cam.global_position, 0, .7)
	else:
		if e.is_action_pressed("hitL"): _fire()
		elif e.is_action_pressed("special"): _reload()
func _box(c: String, l: String) -> void:
	if cd > 0: return
	var p := G.player; var sp = 1.45 + G.S.spd * .005; side += 1; up_t = 2.2; hand = l; p.hum.do(c, sp, l.begins_with("hand")); hit_t = Human.contact(c) / sp; cd = hit_t + .10; reach = 1.0 if l.begins_with("hand") else 1.25; Sfx.at("swish", p.cam.global_position, -8)
	p.puste = maxf(0, p.puste - 3); var q := _pick(p.cam.global_position, -p.cam.global_basis.z, reach + .75, .16); hit = q; tgt = q.p if q.size() else p.cam.global_position - p.cam.global_basis.z * .72 - Vector3(0, .12, 0)
	if q.size() and q.d > reach + .1: p.velocity += -Vector3(p.cam.global_basis.z.x, 0, p.cam.global_basis.z.z).normalized() * 2.6
# ---------------------------------------------------------------- Zielen am Koerper statt an einer Kapsel
func people() -> Array:
	var o := []
	if is_instance_valid(G.main.traffic):
		for h in G.main.traffic.peds: if is_instance_valid(h): o.append(h)
	var c: Vector3 = G.player.global_position
	for n in get_tree().get_nodes_in_group("npc"): if n.global_position.distance_squared_to(c) < 14400 and n.is_visible_in_tree(): o.append(n.hum)
	if Net.on: o.append_array(Net.live.leute(c))
	return o
## naechste Koerperstelle an einer Linie: {h, z, p, d, b}
func _pick(o: Vector3, f: Vector3, L: float, tol := 0.0) -> Dictionary:
	var best := {}; var bd := L
	for h in people():
		if not h.ready_ or not h.sk: continue
		var c: Vector3 = h.bpos("chest"); var a := (c - o).dot(f); if a < -1 or a > L + 1.5 or (o + f * a).distance_to(c) > 1.3 + tol: continue
		for q in [["kopf", "head", "", .115, "head"], ["rumpf", "hips", "neck", .165, "chest"], ["bein", "ulegL", "llegL", .085, "ulegL"], ["bein", "llegL", "footL", .065, "llegL"], ["bein", "ulegR", "llegR", .085, "ulegR"], ["bein", "llegR", "footR", .065, "llegR"], ["arm", "uarmL", "handL", .055, "uarmL"], ["arm", "uarmR", "handR", .055, "uarmR"]]:
			var s: Vector3 = h.bpos(q[1]); var e: Vector3 = h.bpos(q[2]) if q[2] != "" else s + Vector3(0, .13, 0)
			var x := Geometry3D.get_closest_points_between_segments(o, o + f * L, s, e); var r: float = q[3] + tol; if x[0].distance_to(x[1]) > r: continue
			var d = o.distance_to(x[0]) - q[3]; if d < bd: bd = d; best = {"h": h, "z": q[0], "p": x[1] - f * q[3] * .9, "d": d, "b": q[4]}
	return best
func _wall(o: Vector3, f: Vector3, L: float) -> Dictionary:
	var r := PhysicsRayQueryParameters3D.create(o, o + f * L, 1 | 4 | 16); r.exclude = [G.player.get_rid()] + G.player.keller; var ew := _wagen(); if ew: r.exclude = r.exclude + [ew.get_rid()]
	return get_world_3d().direct_space_state.intersect_ray(r)
# ---------------------------------------------------------------- Schiessen
## Fahrzeug, in dem man gerade sitzt
func _wagen() -> Vehicle:
	var p := G.player; if p.mode == "veh": return p.veh as Vehicle
	return Net.live.wagen_von(Live.mit.id) if p.mode == "mit" and Live.mit.size() else null
## Waffe aus dem Fahrzeug heraus: im Cockpit vor der Kamera, sonst am Seitenfenster
func _fahrwaffe(p: Player, on: bool) -> void:
	var V := _wagen(); model.visible = on and V != null and W[cur].has("mag"); if not model.visible: return
	var B_: Basis = p.cam.global_basis; if p.mode == "mit" or V.fpv: model.global_transform = Transform3D(B_ * Basis(Vector3.RIGHT, kick * .13), p.cam.global_position + B_ * Vector3(.17 * (1.0 - aim), lerpf(-.20, -.09, aim), -.44 + kick * .05))
	else: model.global_transform = Transform3D(B_, V.global_transform * (Vector3(.35, 1.15, .45) if V.S.bike else Vector3(1.02, 1.0, .35)))
func _reload() -> void:
	var a: Array = G.S.waf[cur]; if rl > 0 or a[0] >= W[cur].mag: return
	if a[1] <= 0: G.toast.emit("Keine Munition mehr. Nachschub gibt es im Handy unter Waffen."); return
	rl = W[cur].rl; Sfx.play("door", -12, 1.9)
func _fire() -> void:
	if cd > 0 or rl > 0: return
	var w: Dictionary = W[cur]; var a: Array = G.S.waf[cur]; if a[0] <= 0: Sfx.play("ui", -4, 1.6); cd = .25 if a[1] > 0 else 1.6; _reload(); return
	a[0] -= 1; cd = w.cd; var c = G.player.cam; var o: Vector3 = c.global_position; if G.player.mode == "veh" and _wagen() and not _wagen().fpv: o -= c.global_basis.z * maxf(0, (_wagen().global_position - o).dot(-c.global_basis.z) + .6)
	var m: Vector3 = model.global_transform * mz; kick = 1.0; fl_t = .05; flash.global_position = m; G.player.pitch = clampf(G.player.pitch + w.rec, -1.45, 1.45); G.player.rotation.y += randf_range(-.3, .3) * w.rec
	Net.live.ev("schuss", [cur, m]); Sfx.at("gun", m, 6, {"pistole": 1.15, "flinte": .62, "gewehr": .95}[cur]); Sfx.at("hit2", m, 0, .8); var sum := {}
	for i in w.get("n_", 1):
		var s: float = w.sp * lerpf(1.0, .30, aim) * (1.0 + G.player.spd * .15); var f: Vector3 = (-c.global_basis.z + c.global_basis.x * randfn(0, s) + c.global_basis.y * randfn(0, s)).normalized(); var r := _wall(o, f, 260); var L: float = o.distance_to(r.position) if r.size() else 260.0; var q := _pick(o, f, L)
		if q.size():
			_blut(q.p, f); _wunde(q.h, q.b, q.p, f, .10 if cur == "flinte" else .17); var k: int = q.h.get_instance_id(); if not sum.has(k): sum[k] = [q, 0.0, f]
			sum[k][1] += w.d * {"kopf": 3.2, "rumpf": 1.0, "arm": .55, "bein": .6}[q.z] * clampf(1.25 - q.d * (.035 if cur == "flinte" else .004), .25, 1)
		elif r.size(): _loch(r, f)
		var en: Vector3 = o + f * minf(L, q.d if q.size() else L); _spur(m, en); Net.live.ev("spur", [m, en, q.is_empty() and r.size() > 0])
	for k in sum: wound(sum[k][0].h, sum[k][0].z, sum[k][0].b, sum[k][1], sum[k][2], "schuss")
	alarm(o, 55); if sum.size() or randf() < .35: G.main.wanted(1)
func blitz(p: Vector3) -> void: fl_t = .05; flash.global_position = p
func _spur(a: Vector3, b: Vector3) -> void:
	var d := b - a; if d.length() < 3: return
	var m := MeshInstance3D.new(); var x := BoxMesh.new(); x.size = Vector3(.012, .012, minf(d.length(), 9)); var t := StandardMaterial3D.new(); t.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED; t.albedo_color = Color(1, .85, .5, .7); t.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA; x.material = t; m.mesh = x; m.top_level = true; m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; add_child(m)
	m.look_at_from_position(a + d.normalized() * x.size.z * .5, b, Vector3.UP if absf(d.normalized().y) < .98 else Vector3.RIGHT); var w := create_tween(); w.tween_property(m, "global_position", b - d.normalized() * x.size.z * .5, clampf(d.length() / 420.0, .02, .3)); w.tween_callback(m.queue_free)
func _loch(r: Dictionary, f: Vector3) -> void:
	var c = r.collider
	if c is Vehicle: c.hp = maxf(0, c.hp - W[cur].get("d", 20.0) * .22); Sfx.at("crash", r.position, -14, 2.0)
	elif c is Object and c.has_meta("bump"): c.get_meta("bump").call(null, f * 1.0); Sfx.at("crash", r.position, -14, 2.0)
	_wolke(r.position, r.normal, Color(.55, .52, .47), 7, .035); if c is AnimatableBody3D or c is CharacterBody3D or c is RigidBody3D: return
	var m := MeshInstance3D.new(); var q := CylinderMesh.new(); q.top_radius = .006; q.bottom_radius = .011; q.height = .002; q.radial_segments = 8; q.rings = 0; var t := StandardMaterial3D.new(); t.albedo_color = Color(.03, .03, .03); q.material = t; m.mesh = q; m.top_level = true; add_child(m)
	var n: Vector3 = r.normal; var x := (Vector3.RIGHT if absf(n.x) < .9 else Vector3.BACK).cross(n).normalized(); m.global_transform = Transform3D(Basis(x, n, x.cross(n)), r.position + n * .004); holes.append(m); if holes.size() > 60: holes.pop_front().queue_free()
func _wolke(p: Vector3, n: Vector3, c: Color, cnt: int, s: float) -> void:
	var g := CPUParticles3D.new(); g.top_level = true; g.one_shot = true; g.explosiveness = 1.0; g.amount = cnt; g.lifetime = .55; g.direction = n; g.spread = 38; g.initial_velocity_min = .8; g.initial_velocity_max = 2.8; g.gravity = Vector3(0, -7, 0); var b := SphereMesh.new(); b.radius = s * .5; b.height = s; b.radial_segments = 6; b.rings = 3; var t := StandardMaterial3D.new(); t.albedo_color = c; t.roughness = .5; b.material = t; g.mesh = b; add_child(g); g.global_position = p; g.emitting = true; get_tree().create_timer(1.2).timeout.connect(g.queue_free)
func _blut(p: Vector3, f: Vector3, viel := 1.0) -> void:
	Net.live.ev("blut", [p, f, viel])
	_wolke(p, -f + Vector3(0, .4, 0), Color(.28, .01, .01), int(9 * viel), .020); _wolke(p, f, Color(.24, .005, .005), int(12 * viel), .014)
	var r := _wall(p + f * .5, (f + Vector3(0, -.9, 0)).normalized(), 3.0); if r.size() and not r.collider is CharacterBody3D: _boden(r.position, r.normal, randf_range(.20, .42) * viel, 0.0)
func _fleck() -> void:
	# unregelmaessiger Blutfleck mit Spritzern
	var n := FastNoiseLite.new(); n.seed = 9; n.frequency = .035; var im := Image.create(96, 96, true, Image.FORMAT_RGBA8); var r := RandomNumberGenerator.new(); r.seed = 4; var tr := []
	for i in 22: var w := r.randf() * TAU; var d := r.randf_range(24, 44); tr.append([Vector2(48 + cos(w) * d, 48 + sin(w) * d), r.randf_range(1.0, 3.6)])
	for y in 96:
		for x in 96:
			var v := Vector2(x, y); var a := smoothstep(27.0, 22.0, v.distance_to(Vector2(48, 48)) + n.get_noise_2d(x, y) * 26.0)
			for q in tr: a = maxf(a, smoothstep(q[1] + .8, q[1] - .8, v.distance_to(q[0])))
			im.set_pixel(x, y, Color(.20, .004, .004, a * .94))
	im.generate_mipmaps(); fleck = ImageTexture.create_from_image(im)
func _dek(s: Vector3) -> Decal:
	var d := Decal.new(); d.texture_albedo = fleck; d.size = s; d.upper_fade = .05; d.lower_fade = .05; d.distance_fade_enabled = true; d.distance_fade_begin = 45; d.distance_fade_length = 10; return d
func _quer(n: Vector3) -> Basis: var x := (Vector3.RIGHT if absf(n.x) < .9 else Vector3.BACK).cross(n).normalized(); return Basis(x, n, x.cross(n)) * Basis(Vector3.UP, randf() * TAU)
func _boden(p: Vector3, n: Vector3, s: float, wachs: float) -> void:
	var d := _dek(Vector3(s, .22, s)); d.top_level = true; add_child(d); d.global_transform = Transform3D(_quer(n), p); holes.append(d)
	if wachs > 0: create_tween().tween_property(d, "size", Vector3(wachs, .22, wachs), 7.0)
	if holes.size() > 60: holes.pop_front().queue_free()
## Blut auf Kleidung und Haut, haengt am Knochen
func _wunde(h: Human, b: String, p: Vector3, f: Vector3, s: float) -> void:
	if not h.sk or not h.B.idx.has(b): return
	if Net.on and not Net.live.echo: Net.live.ev("wunde", [Net.live.ref(h), b, h.bone(b).affine_inverse() * p, f, s])
	var o := st(h); if o.wund.size() > 7: o.wund.pop_front().queue_free()
	var a := BoneAttachment3D.new(); h.sk.add_child(a); a.bone_idx = h.B.idx[b]; var d := _dek(Vector3(s, .20, s)); a.add_child(d); d.global_transform = Transform3D(_quer(-f), p + f * .05); o.wund.append(a)
	o.wo = [b, h.bone(b).affine_inverse() * p]
func laut(h: Human, w: String) -> void:
	if schrei_t > 0 and w == "schrei": return
	if w == "schrei": schrei_t = .22
	if Net.on and not Net.live.echo: Net.live.ev("laut", [Net.live.ref(h), w])
	Sfx.at("%s%s%d" % [w, "W" if h.A.get("sex", 0.0) > .5 else "M", randi() % 3], h.bpos("head"), 2 if w == "schrei" else -3, randf_range(.94, 1.06))
func _lache(p: Vector3) -> void:
	Net.live.ev("lache", [p])
	var r := _wall(p + Vector3(0, .5, 0), Vector3.DOWN, 2.5); if r.size(): _boden(r.position, r.normal, .25, randf_range(1.2, 1.8))
# ---------------------------------------------------------------- Opfer
func st(h: Human) -> Dictionary:
	var k := h.get_instance_id(); if V.has(k): return V[k]
	var npc: bool = h.get_parent() is Npc; var mut: bool = h.A.get("muscle", .5) > .72 or hash(k) % 100 < 24
	V[k] = {"h": h, "hp": 100.0, "s": "", "t": 0.0, "bein": 0.0, "mut": mut, "npc": npc, "rag": null, "tot": false, "v": Vector3.ZERO, "wund": [], "wo": [], "home": h.get_parent().global_position if npc else Vector3.ZERO}; return V[k]
func busy(h: Human) -> bool: var k := h.get_instance_id(); return V.has(k) and V[k].s != ""
## Treffer: Zone, Knochen, Schaden, Richtung, Art (faust, schlaeger, schuss, auto)
func wound(h: Human, z: String, b: String, d: float, f: Vector3, art: String) -> void:
	if not is_instance_valid(h): return
	if Net.on and Net.live.treffer(h, z, b, d, f, art): return
	var o := st(h); if von: o.fremd = von
	else: o.erase("fremd")
	if h.ragdoll and is_instance_valid(o.rag) and o.rag.rb.has(b): o.rag.rb[b].apply_impulse(f * minf(d, 60) * .4)
	if o.tot: return
	o.hp -= d; if z == "bein" and d > 9: o.bein = minf(1, o.bein + d / 60.0)
	var l := h.global_basis.inverse() * f; h.flinch = Vector3(l.z, 0, -l.x) * clampf(d / 28.0, .15, .8) * (1.0 if z == "kopf" else .6)
	if o.hp > 0 and d > 5: laut(h, "schrei" if art == "schuss" or art == "auto" or d > 45 else "au"); h.expr(0, .7)
	if h.ragdoll and o.hp > 0: return
	if o.hp <= 0:
		o.tot = art == "schuss" and not o.npc; _fall(o, b, f, d); o.t = 1e9 if o.tot else randf_range(11, 17); o.hp = 0
		if o.tot: _lache(h.bpos("chest")); get_tree().create_timer(45).timeout.connect(func(): _weg(h))
		if is_instance_valid(G.main.traffic) and not o.npc:
			if von: Net.live.zu(von, "gesucht", [])
			else: G.main.wanted(1)
		if o.get("duell", false): _gewonnen(o)
	elif art in ["auto", "spez"] or d > 30 and (z != "arm" or art != "schuss") or z == "bein" and d > 20 or randf() < d / 90.0: _fall(o, b, f, d); o.t = randf_range(1.6, 3.2)
	else: o.s = "taumel"; o.t = .38; o.v = Vector3(f.x, 0, f.z).normalized() * clampf(d * .10, .5, 2.4); h.act = ""; h.play("stance" if o.mut and art != "schuss" else "idle", 1.0, .1)
	alarm(h.global_position, 16)
func _fall(o: Dictionary, b: String, f: Vector3, d: float) -> void:
	var h: Human = o.h; o.s = "liegt"; if h.ragdoll: return
	h.ik.clear(); h.act = ""; h.lean = Vector3.ZERO; o.erase("sp"); o.erase("hit"); if o.npc: h.get_parent().collision_layer = 0; h.get_parent().set_process(false)
	o.rag = Ragdoll.start(h, o.v + f * clampf(d * .02, .2, 1.4), b, f * clampf(d * (.9 if b != "head" else .35), 6, 70)); Sfx.at("fall", h.global_position, -4); h.expr(0, 1.0)
func _weg(h: Human) -> void:
	if not is_instance_valid(h): return
	V.erase(h.get_instance_id()); if is_instance_valid(G.main.traffic): G.main.traffic.peds.erase(h)
	h.queue_free()
## Wer es mitbekommt, rennt weg
func alarm(p: Vector3, r: float) -> void:
	if not is_instance_valid(G.main.traffic): return
	for h in G.main.traffic.peds:
		if not is_instance_valid(h) or busy(h) or h.global_position.distance_to(p) > r: continue
		_flieh(h, p, randf_range(7, 13)); if randf() < .4: get_tree().create_timer(randf_range(.05, .9)).timeout.connect(func(): if is_instance_valid(h) and not busy(h): laut(h, "schrei"))
func _flieh(h: Human, p: Vector3, t: float) -> void:
	h.set_meta("run", t); var e: Dictionary = Roads.E.get(h.get_meta("k", ""), {}); if e.is_empty(): return
	var a := Roads.at(e, h.get_meta("s")); if (a[1] as Vector3).dot(h.global_position - p) * h.get_meta("d") < 0: h.set_meta("d", -h.get_meta("d"))
func _physics_process(dt: float) -> void:
	for k in V.keys():
		var o: Dictionary = V[k]; if not is_instance_valid(o.h): V.erase(k); continue
		if o.s != "": _opfer(o, dt)
		o.h.ik.clear()
		if o.wo.size() and o.wo[0] == "chest" and o.hp < 80 and not o.h.ragdoll and o.s in ["", "taumel", "heim"] and o.h.sk: o.h.ik.append(["handR", o.h.bone("chest") * o.wo[1] + o.h.global_basis.z * .06, .9]) # haelt sich die Wunde
	if hurt_t > 0: hurt_t -= dt
	schrei_t -= dt; sp_cd -= dt; if ich.has("sp"): _spez(ich, G.player.hum, null, dt)
func _opfer(o: Dictionary, dt: float) -> void:
	var h: Human = o.h; o.t -= dt; var pp: Vector3 = G.player.global_position; var fr: bool = o.has("fremd")
	if fr and not Net.peers.has(o.fremd): o.erase("fremd"); fr = false
	if fr: pp = Net.peers[o.fremd].get("p", pp)
	h.flinch = h.flinch.lerp(Vector3.ZERO, minf(1, dt * 7))
	match o.s:
		"liegt":
			if o.t > 0 or not is_instance_valid(o.rag) or o.rag.speed() > 1.2 and o.t > -3: return
			var p: Vector3 = o.rag.pelvis(); var d: Vector3 = o.rag.dir(); var r := _wall(p + Vector3(0, .4, 0), Vector3.DOWN, 3); o.rag.stop(); o.rag = null; _setz(h, r.position if r.size() else Vector3(p.x, G.world.height(p.x, p.z), p.z)); if o.npc: h.get_parent().collision_layer = 8
			h.global_rotation = Vector3(0, atan2(d.x, d.z), 0); var lang := h.do("getup", 1.5 if o.hp > 30 else .9); h.play("idle"); o.s = "steht"; o.t = lang; o.hp = maxf(o.hp, 30); h.expr(0, 0.0)
		"steht":
			if o.t <= 0: _nach(o, pp)
		"taumel":
			_geh(h, o.v, dt); o.v = o.v.lerp(Vector3.ZERO, minf(1, dt * 6)); if o.t <= 0: _nach(o, pp)
		"kampf":
			if o.has("sp"): _spez(o, h, null, dt); return
			var d := pp - h.global_position; d.y = 0; var L := d.length(); var du: bool = o.get("duell", false)
			if o.t <= 0 or L > 16 or o.hp < 28 and not du or not fr and G.player.mode != "walk": o.duell = false; o.s = ""; _los(o, pp); return
			if ziel == null and not fr and not o.get("crew", false): ziel = h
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
				elif o.has("fremd"): Net.live.zu(o.fremd, "autsch", [f])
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
func _geh(h: Human, v: Vector3, dt: float) -> void:
	var p := h.global_position; var n := p + v * dt; if v.length() > .3 and _wall(p + Vector3(0, .8, 0), v.normalized(), .35).size(): n = p
	var r := _wall(n + Vector3(0, .9, 0), Vector3.DOWN, 2.4); n.y = r.position.y if r.size() else p.y; _setz(h, n)
func _nach(o: Dictionary, pp: Vector3) -> void:
	var h: Human = o.h
	if o.get("crew", false): o.s = "folgt"; return
	var nah := h.global_position.distance_to(pp) < 9
	if o.mut and o.hp > 28 and nah and cur in ["faust", "bat"] and G.player.mode == "walk":
		o.s = "kampf"; o.t = 25.0; if o.npc: h.get_parent().set_process(false)
	else: _los(o, pp)
func _los(o: Dictionary, pp: Vector3) -> void:
	var h: Human = o.h; h.lean = Vector3(.10, 0, .10) * o.bein
	if o.get("crew", false): o.s = "folgt"; return
	if o.npc: o.s = "heim"; o.t = 0; h.get_parent().set_process(false); return
	o.s = ""; var e: Dictionary = Roads.E.get(h.get_meta("k", ""), {})
	if e.size():
		var q := h.global_position; var a := _weg_s(e, q); h.set_meta("s", a[0]); if h.has_meta("dodge"): h.remove_meta("dodge")
		var rot := h.rotation; G.main.traffic._pedpos(h, true); h.set_meta("dodge", Vector3(q.x - h.global_position.x, 0, q.z - h.global_position.z)); h.global_position = q; h.rotation = rot
	_flieh(h, pp, 14.0)
func _weg_s(e: Dictionary, q: Vector3) -> Array:
	var b := 0.0; var bd := INF; var s := 0.0
	while s <= e.len:
		var a := Roads.at(e, s); var d: float = Vector2(a[0].x - q.x, a[0].z - q.z).length(); if d < bd: bd = d; b = s
		s += 1.0
	return [b, bd]
func limp(h: Human) -> float: var k := h.get_instance_id(); return 1.0 - .6 * V[k].bein if V.has(k) else 1.0
func _gewonnen(o: Dictionary) -> void:
	o.duell = false; if not G.S.has("spez"): G.S.spez = []
	if o.spez not in G.S.spez: G.S.spez.append(o.spez)
	G.S.sp = o.spez; G.S.fame += 1; G.toast.emit("Gewonnen! Neuer Spezialschlag auf Taste R: " + Freunde.SP[o.spez].n); G.save(true)
# ---------------------------------------------------------------- Spieler steckt ein
func _autsch(_h: Human, f: Vector3, dm := 0.0, st_ := Vector3.ZERO) -> void:
	if hurt_t > 0 or out: return
	hurt_t = .25; var d: float = (dm if dm > 0 else randf_range(4, 8)) * (1.2 - G.S.def * .006)
	if Input.is_action_pressed("block"): d *= .25; Sfx.play("block")
	G.S.hp = maxf(0, G.S.hp - d); G.player.shake = .7; G.player.velocity += f * 1.6 + st_; Sfx.play("hit", -2)
	if G.S.hp <= 1: _ko()
func _ko() -> void:
	for k in V:
		if V[k].get("duell", false): V[k].duell = false; _los(V[k], G.player.global_position); G.S.hp = 40.0; G.player.shake = 1.0; G.toast.emit(V[k].spez + ": Stark gekämpft. Versuch es gleich nochmal."); return
	out = true; var p := G.player; p.mode = "off"; await G.ui.fade_to(1.0); G.S.hp = 45.0; var c: float = minf(60.0, maxf(0, G.S.money)); G.S.money -= c
	for k in V: if V[k].s == "kampf": _los(V[k], p.global_position)
	if is_instance_valid(G.main.police): G.main.police.stars = 0
	p.mode = "walk"; out = false; G.main.travel(G.main.sites.pos.get(G.S.home if G.world.region == "bb" else "paris", p.global_position)); G.toast.emit("K.o. auf der Straße. Der Sanitäter hat dich heimgebracht, das kostet %s." % G.eur(c))
# ---------------------------------------------------------------- Bild: Haende, Waffe, Fadenkreuz
func _process(dt: float) -> void:
	var on := _on(); var p := G.player; cd = maxf(0, cd - dt); up_t = maxf(0, up_t - dt); kick = lerpf(kick, 0.0, minf(1, dt * 12)); fl_t -= dt; flash.light_energy = 1.4 if fl_t > 0 else 0.0
	cross.visible = on and (cur != "faust" or up_t > 0); amm.visible = on and W[cur].has("mag"); if not is_instance_valid(p): return
	if amm.visible: amm.text = "%s   %s" % [W[cur].n, "lädt nach" if rl > 0 else "%d / %d" % G.S.waf[cur]]
	if p.mode != "walk" and model: _fahrwaffe(p, on)
	if p.mode != "walk" and not W[cur].has("mag"): cross.visible = false; return
	if not on: aim = 0; p.fov_add = 0; return
	var gun: bool = W[cur].has("mag"); aim = move_toward(aim, 1.0 if gun and rl <= 0 and Input.is_action_pressed("hitR") else 0.0, dt * 6); p.fov_add = -(76.0 - W[cur].get("az", 76.0)) * smoothstep(0, 1, aim)
	if gun and W[cur].get("auto", false) and Input.is_action_pressed("hitL"): _fire()
	if rl > 0:
		rl -= dt
		if rl <= 0: var a: Array = G.S.waf[cur]; var n := mini(W[cur].mag - a[0], a[1]); a[0] += n; a[1] -= n; Sfx.play("door", -10, 2.3)
	if hit_t >= 0:
		hit_t -= dt; if hit_t < 0: _land()
	if swing >= 0:
		swing += dt / .42; if swing >= .42 and not swung: swung = true; _bat()
		if swing >= 1: swing = -1
func _land() -> void:
	var p := G.player; var q := _pick(p.cam.global_position, -p.cam.global_basis.z, reach + .25, .16); if q.is_empty(): 
		var r := _wall(p.cam.global_position, -p.cam.global_basis.z, reach); if r.size(): Sfx.at("block", r.position); p.shake = .15
		return
	var f: Vector3 = -p.cam.global_basis.z; var d: float = (13.0 if hand == "handR" else 9.0 if hand == "handL" else 15.0) * (.75 + G.S.str * .010) * {"kopf": 1.45, "rumpf": 1.0, "arm": .5, "bein": .8}[q.z]; Sfx.at("hit2" if d > 16 else "hit", q.p); p.shake = .12; if q.z == "kopf" and d > 13: _blut(q.p, f, .5); _wunde(q.h, q.b, q.p, f, .07)
	ziel = q.h; wound(q.h, q.z, q.b, d, f, "faust"); G.S.str = minf(100, G.S.str + .01)
func _bat() -> void:
	var p := G.player; var q := _pick(p.cam.global_position, -p.cam.global_basis.z, W.bat.r, .22)
	if q.is_empty():
		var r := _wall(p.cam.global_position, -p.cam.global_basis.z, W.bat.r); if r.is_empty(): return
		Sfx.at("crash", r.position, -10, 1.5); p.shake = .3; if r.collider.has_meta("bump"): r.collider.get_meta("bump").call(null, -p.cam.global_basis.z * 2)
	else:
		Sfx.at("hit2", q.p, 3, .9); p.shake = .3; wound(q.h, q.z, q.b, W.bat.d * (.8 + G.S.str * .008) * {"kopf": 1.6, "rumpf": 1.0, "arm": .7, "bein": .8}[q.z], (-p.cam.global_basis.z - p.cam.global_basis.x * .8).normalized(), "schlaeger"); if q.z == "kopf": _blut(q.p, -p.cam.global_basis.z); _wunde(q.h, q.b, q.p, -p.cam.global_basis.z, .15)
## vom Spieler nach der Koerperhaltung gerufen: Haende an Waffe oder Ziel ziehen
func arms(h: Human, eyep: Vector3, bs: Basis) -> void:
	h.grip.clear(); var zu := 1.0 if cur != "faust" or up_t > 0 else .35; if h.fist != zu: h._fist(zu)
	if cur == "faust":
		var w := 0.0; if hit_t >= 0: w = smoothstep(.16, .0, hit_t)
		elif cd > 0: w = clampf(cd / .10, 0, 1)
		if up_t > 0:
			var g := smoothstep(0.0, .5, up_t)
			for s in [["handL", Vector3(-.15, -.20, -.42)], ["handR", Vector3(.15, -.22, -.36)]]:
				var t: Vector3 = eyep + bs * s[1]; if s[0] == hand: t = t.lerp(tgt, w)
				h.ik.append([s[0], t, g]); if g > .6: h.grip[s[0]] = [bs * Vector3(0, .12, -1), bs * Vector3(.55 if s[0] == "handL" else -.55, -.8, 0)]
		return
	if not model: return
	model.visible = G.player.mode == "walk" and not G.main.busy
	if not model.visible: return
	var gb := Basis(); var o := Vector3.ZERO
	if cur == "bat":
		var a := [[Vector3(.24, -.30, -.40), Vector3(.35, .55, -.15)], [Vector3(.30, -.14, -.34), Vector3(1.35, .75, .2)], [Vector3(.02, -.22, -.52), Vector3(.0, -.05, 0.0)], [Vector3(-.26, -.26, -.38), Vector3(-1.5, -.1, 0.0)]]
		var i := 0; var j := 0; var u := 0.0
		if swing >= 0: 
			if swing < .22: j = 1; u = swing / .22
			elif swing < .42: i = 1; j = 2; u = (swing - .22) / .20
			elif swing < .62: i = 2; j = 3; u = (swing - .42) / .20
			else: i = 3; j = 0; u = smoothstep(0, 1, (swing - .62) / .38)
		o = (a[i][0] as Vector3).lerp(a[j][0], u); var e: Vector3 = (a[i][1] as Vector3).lerp(a[j][1], u); gb = Basis(Vector3.UP, -e.x) * Basis(Vector3.RIGHT, e.y) * Basis(Vector3.BACK, e.z)
	else:
		var hip := Vector3(.17, -.20, -.44) if cur == "pistole" else Vector3(.115, -.20, -.23); var ads := Vector3(0, -.086 if cur != "gewehr" else -.114, -.42 if cur == "pistole" else -.25); if cur == "flinte": ads.y = -.080
		o = hip.lerp(ads, smoothstep(0, 1, aim)); var l := sin(clampf(1.0 - rl / W[cur].get("rl", 1.0), 0, 1) * PI) if rl > 0 else 0.0; o += Vector3(0, -.10 * l + sin(G.player.bob) * .006 * (1 - aim), kick * .05); gb = Basis(Vector3.RIGHT, kick * .13 - l * .55) * Basis(Vector3.BACK, l * .5)
	model.global_transform = Transform3D(bs * gb, eyep + bs * o)
	var M := model.global_transform; var B_ := M.basis; var fr := B_ * (Vector3(0, -1, 0) if cur == "bat" else Vector3(0, -.12, -1)); var pr := B_ * Vector3(-1, 0, 0); var fl = B_ * {"bat": Vector3(0, -1, 0), "pistole": Vector3(.15, -.25, -1)}.get(cur, Vector3(.55, .25, -.8)); var pl := B_ * (Vector3(1, 0, 0) if cur in ["bat", "pistole"] else Vector3(-.1, 1, .1))
	h.ik.append(["handR", M * Vector3(0, -.020 if cur != "bat" else 0.0, .020 if cur != "bat" else -.04) - fr.normalized() * .078 - pr * .030, 1.0]); h.ik.append(["handL", M * gripL - fl.normalized() * .078 - pl.normalized() * .030, 1.0]); h.grip = {"handR": [fr, pr], "handL": [fl, pl]}
