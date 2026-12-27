class_name Luft extends Node3D
## Selber fliegen: Propellerflugzeug, Hubschrauber und Kamikaze-Drohne (alles ueber das Cheat-Menue)
const N := {"plane": "Schwarzwald Flyer", "heli": "Hubschrauber", "drone": "Kamikaze-Drohne"}
var P: Player
var kind := "plane"
var v := 0.0
var vel := Vector3.ZERO
var yaw := 0.0
var bank := 0.0
var pit := 0.0
var gas := .7
var fp := false
var look := Vector2.ZERO
var body := Node3D.new()
var prop: Array = []
var snd: AudioStreamPlayer3D
var home := Vector3.ZERO
var ground := false
var t := 0.0
var over := false
static func go(k: String) -> void:
	var p := G.player
	if p.mode != "walk" or G.main.busy or G.main._indoor(): G.toast.emit("Dafür musst du draußen zu Fuß sein"); return
	var x := Luft.new(); x.kind = k; G.main.add_child(x); x.start()
## Fallschirmsprung von ueberall: 1200 m ueber dir geht es los
static func schirm() -> void:
	var p := G.player
	if p.mode != "walk" or G.main.busy or G.main._indoor(): G.toast.emit("Dafür musst du draußen zu Fuß sein"); return
	G.main.para(Transform3D(Basis(Vector3.UP, p.rotation.y), p.global_position + Vector3(0, 1200, 0)), "sprung")
## nur ansehen: Fluggeraet eines Mitspielers
func puppe() -> void:
	over = true; add_child(body); set_physics_process(false); set_process_unhandled_input(false)
	match kind:
		"plane": _plane()
		"heli": _heli()
		"drone": _drone()
	snd = Sfx.loop3("bike" if kind != "plane" else "car", self, 22.0); snd.volume_db = -8; snd.pitch_scale = {"plane": 1.0, "heli": .55, "drone": 1.8}[kind]
func start() -> void:
	Live.flug = self
	P = G.player; home = P.global_position; yaw = P.rotation.y; P.mode = "para"; P.visible = false; P.col.disabled = true; add_child(body)
	match kind:
		"plane": global_position = home + Vector3(0, 160, 0); v = 52; _plane()
		"heli": global_position = home + Vector3(0, 38, 0); _heli()
		"drone": global_position = home + Vector3(0, 12, 0); v = 6; fp = true; _drone()
	snd = Sfx.loop3("bike" if kind != "plane" else "car", self, 22.0); snd.volume_db = -8; P.cam.make_current(); P.cam.global_position = global_position + Basis(Vector3.UP, yaw) * Vector3(0, 4, -12); reset_physics_interpolation()
	G.toast.emit({"plane": "W/S Gas, A/D Kurve, Leertaste Nase hoch, Strg Nase runter, V Ansicht, F abspringen mit Fallschirm", "heli": "W/S vor und zurück, A/D drehen, Leertaste hoch, Strg runter, V Ansicht, F aussteigen", "drone": "Mit der Maus lenken, W schneller, S langsamer. Linksklick sprengt, F bricht ab"}[kind])
func _rohr(b: MB, z: float, y: float, pts: Array, c: Color, m := "paint") -> void:
	b.xf = Transform3D(Basis(Vector3.RIGHT, PI / 2), Vector3(0, y, z)); var a := []
	for q: Vector2 in pts: a.append(q)
	b.lathe(Vector3.ZERO, a, c, 24, m); b.xf = Transform3D()
func _rotor(p: Vector3, l: float, n: int, w: float, flat: bool) -> void:
	var r := Node3D.new(); r.position = p; body.add_child(r); var b := MB.new()
	for i in n:
		var a := TAU * i / n; b.xf = Transform3D(Basis(Vector3.UP, a) * Basis(Vector3.RIGHT, .12)); b.box(Vector3(0, 0, l * .5), Vector3(w, .025 if l < 2 else .07, l), Color(.10, .10, .11), "metal"); b.xf = Transform3D()
	b.cyl(Vector3(0, -.08, 0), w * .6, .16, Color(.5, .5, .52), 14, "metal"); r.add_child(b.node()); r.set_meta("flat", flat); prop.append(r)
	if not flat: r.rotation.x = PI / 2
func _plane() -> void:
	var b := MB.new(); var w := Color(.93, .93, .91); var r := Color(.75, .08, .07)
	_rohr(b, -4.6, 0, [Vector2(.02, 0), Vector2(.16, .1), Vector2(.34, 1.8), Vector2(.60, 3.4), Vector2(.70, 4.6), Vector2(.68, 5.8), Vector2(.52, 6.7), Vector2(.22, 7.05), Vector2(0, 7.1)], w)
	b.box(Vector3(0, .02, .1), Vector3(1.43, .10, 3.6), r, "paint")
	for s: float in [-1.0, 1.0]:
		for i in 6: # Fluegel mit Profil, nach aussen schmaler
			var x0 := .5 + i * .86; var x1 := x0 + .87; var c0 := 1.7 - i * .10; var c1 := c0 - .10; var y0 := .82 + i * .035; var y1 := y0 + .035; var c := w if i < 5 else r
			var o := [Vector3(s * x0, y0, .9), Vector3(s * x1, y1, .9), Vector3(s * x1, y1 + .13, .9 - c1 * .3), Vector3(s * x0, y0 + .15, .9 - c0 * .3), Vector3(s * x0, y0, .9 - c0), Vector3(s * x1, y1, .9 - c1)]
			b.quad(o[0], o[1], o[2], o[3], c, "two"); b.quad(o[3], o[2], o[5], o[4], c, "two"); b.quad(o[4], o[5], o[1], o[0], c, "two")
		b.rod(Vector3(s * .6, -.35, .4), Vector3(s * 2.7, .88, .3), .035, w, 8, "metal"); b.box(Vector3(s * 1.0, .02, -4.1), Vector3(1.8, .06, .8), w, "paint"); b.box(Vector3(s * 1.0, .02, -4.45), Vector3(1.8, .05, .2), r, "paint")
		b.rod(Vector3(s * .4, -.5, .1), Vector3(s * 1.05, -1.15, .1), .05, w, 8, "metal"); b.xf = Transform3D(Basis(Vector3.BACK, PI / 2), Vector3(s * 1.15, -1.2, .1)); b.cyl(Vector3(0, -.07, 0), .24, .14, Color(.06, .06, .06), 18, "leather"); b.xf = Transform3D()
	b.box(Vector3(0, .65, -4.25), Vector3(.07, 1.35, .75), r, "paint"); b.box(Vector3(0, .72, .55), Vector3(1.12, .42, 1.7), Color(.08, .10, .12), "dglass"); b.box(Vector3(0, .96, .2), Vector3(1.2, .07, 2.0), w, "paint")
	b.rod(Vector3(0, -.5, 1.7), Vector3(0, -1.2, 1.8), .045, w, 8, "metal"); b.xf = Transform3D(Basis(Vector3.BACK, PI / 2), Vector3(0, -1.22, 1.8)); b.cyl(Vector3(0, -.06, 0), .2, .12, Color(.06, .06, .06), 18, "leather"); b.xf = Transform3D()
	body.add_child(b.node()); _rotor(Vector3(0, 0, 2.55), .95, 3, .13, false)
func _heli() -> void:
	var b := MB.new(); var c := Color(.05, .12, .30); var w := Color(.92, .92, .90)
	_rohr(b, -1.7, 0, [Vector2(.02, 0), Vector2(.55, .15), Vector2(.92, .9), Vector2(1.0, 1.8), Vector2(.95, 2.6), Vector2(.72, 3.3), Vector2(.35, 3.7), Vector2(0, 3.82)], c)
	_rohr(b, -6.6, .35, [Vector2(.10, 0), Vector2(.16, 1.5), Vector2(.28, 4.0), Vector2(.45, 5.3)], c); b.box(Vector3(0, -.10, .1), Vector3(2.03, .14, 2.1), w, "paint")
	for s: float in [-1.0, 1.0]:
		b.box(Vector3(s * .84, .38, 1.0), Vector3(.10, .62, .95), Color(.05, .07, .09), "dglass"); b.box(Vector3(s * .90, .38, -.15), Vector3(.10, .60, .95), Color(.05, .07, .09), "dglass"); b.rod(Vector3(s * 1.05, -1.42, -1.5), Vector3(s * 1.05, -1.42, 1.7), .05, Color(.2, .2, .22), 10, "metal"); b.rod(Vector3(s * 1.05, -1.42, 1.7), Vector3(s * 1.05, -1.22, 2.0), .05, Color(.2, .2, .22), 10, "metal")
		for z: float in [-.8, 1.0]: b.rod(Vector3(s * .6, -.7, z), Vector3(s * 1.05, -1.42, z), .04, Color(.2, .2, .22), 8, "metal")
	b.box(Vector3(0, .34, 1.62), Vector3(1.05, .55, .55), Color(.05, .07, .09), "dglass"); b.box(Vector3(0, 1.05, -.4), Vector3(.75, .45, 1.6), c, "paint"); b.cyl(Vector3(0, 1.2, -.2), .09, .55, Color(.4, .4, .42), 12, "metal")
	b.box(Vector3(0, .95, -6.5), Vector3(.08, 1.4, .7), w, "paint"); b.box(Vector3(0, .4, -5.6), Vector3(1.7, .06, .45), w, "paint"); body.add_child(b.node()); _rotor(Vector3(0, 1.78, -.2), 4.6, 4, .24, true)
	_rotor(Vector3(.2, .95, -6.6), .75, 3, .1, true); prop[1].rotation.z = PI / 2
func _drone() -> void:
	var b := MB.new(); b.box(Vector3.ZERO, Vector3(.10, .045, .26), Color(.08, .08, .09), "metal"); b.box(Vector3(0, .05, -.02), Vector3(.07, .05, .15), Color(.75, .65, .10)); b.ball(Vector3(0, .02, .14), .025, Color(.02, .02, .03), 10, "dglass")
	_rohr(b, -.02, -.055, [Vector2(.0, -.15), Vector2(.035, -.12), Vector2(.035, .14), Vector2(.0, .24)], Color(.20, .26, .14), "metal")
	for s: float in [-1.0, 1.0]:
		for z: float in [-1.0, 1.0]: b.rod(Vector3(0, 0, 0), Vector3(s * .16, 0, z * .16), .010, Color(.05, .05, .05), 6, "metal"); b.cyl(Vector3(s * .16, -.005, z * .16), .016, .035, Color(.6, .1, .1), 10, "metal"); _rotor(Vector3(s * .16, .04, z * .16), .075, 2, .016, true)
	body.add_child(b.node())
func _unhandled_input(e: InputEvent) -> void:
	if Input.mouse_mode != Input.MOUSE_MODE_CAPTURED or over: return
	if e is InputEventMouseMotion:
		if kind == "drone": yaw -= e.relative.x * G.cfg.sens; pit = clampf(pit - e.relative.y * G.cfg.sens, -1.45, 1.2)
		else: look = Vector2(wrapf(look.x - e.relative.x * G.cfg.sens, -PI, PI), clampf(look.y - e.relative.y * G.cfg.sens, -1.2, .9))
	elif e.is_action_pressed("cam"): fp = not fp
	elif e.is_action_pressed("hitL") and kind == "drone": _knall()
	elif e.is_action_pressed("veh"): get_viewport().set_input_as_handled(); _raus()
func _physics_process(dt: float) -> void:
	if over: return
	t += dt; var c := Input.mouse_mode == Input.MOUSE_MODE_CAPTURED; var s := Input.get_axis("right", "left") if c else 0.0; var g := Input.get_axis("back", "fwd") if c else 0.0; var u := Input.get_axis("duck", "jump") if c else 0.0; var o := global_position; var gh: float = G.world.height(o.x, o.z)
	match kind:
		"plane":
			gas = clampf(gas + g * dt * .5, 0, 1); bank = lerpf(bank, s * (0.0 if ground else .95), minf(1, dt * 1.8)); pit = lerpf(pit, u * .55, minf(1, dt * 1.3)); yaw += (9.8 * tan(bank) / maxf(v, 24) if not ground else s * .5) * dt
			v = maxf(0, move_toward(v, 24 + gas * 66 if not ground or gas > .1 else 0.0, dt * (9.0 if gas > .5 else 6.0)) - sin(pit) * 7.0 * dt); var f := Vector3(sin(yaw) * cos(pit), sin(pit), cos(yaw) * cos(pit)); vel = f * v; vel.y -= maxf(0, 34 - v) * .55
			if ground: vel.y = maxf(0, vel.y) if v > 30 and u > 0 else 0.0
		"heli":
			var f := Vector3(sin(yaw), 0, cos(yaw)); yaw += s * 1.3 * dt; bank = lerpf(bank, s * .22 * clampf(vel.length() / 25.0, .2, 1), dt * 2); pit = lerpf(pit, -g * .30, minf(1, dt * 2)); vel = vel.lerp(f * g * (58.0 if g > 0 else 16.0) + Vector3(0, u * 13.0, 0), minf(1, dt * .9)); if ground: vel.x *= .8; vel.z *= .8
		"drone": v = lerpf(v, 20.0 + g * (28.0 if g > 0 else 16.0), minf(1, dt * 2)); bank = lerpf(bank, s * .5, dt * 4); yaw += s * 1.4 * dt; vel = Vector3(sin(yaw) * cos(pit), sin(pit), cos(yaw) * cos(pit)) * v
	var n := o + vel * dt; var low: float = {"plane": 1.45, "heli": 1.48, "drone": .12}[kind]; var d := n - o; var r := {}
	if d.length() > .001: r = get_world_3d().direct_space_state.intersect_ray(PhysicsRayQueryParameters3D.create(o, n + d.normalized() * (2.4 if kind != "drone" else .2), 1 | 4 | 16))
	if r and r.normal.y < .6 and vel.length() > (9.0 if kind != "drone" else 0.0): _knall(); return
	var fl := get_world_3d().direct_space_state.intersect_ray(PhysicsRayQueryParameters3D.create(n + Vector3(0, 1.5, 0), n - Vector3(0, low + .3, 0), 1 | 4)); gh = maxf(G.world.height(n.x, n.z), fl.position.y if fl else -1e5)
	if n.y <= gh + low:
		if kind == "drone" or vel.y < -7.5 or kind == "plane" and absf(bank) > .5: _knall(); return
		ground = true; n.y = gh + low; pit = lerpf(pit, 0.0, dt * 6); vel.y = maxf(0, vel.y)
	elif n.y > gh + low + .25: ground = false
	global_position = n; rotation = Vector3(0, yaw, 0); body.rotation = Vector3(-pit, 0, -bank); Player._bounds(self); P.global_position = global_position; P.rotation.y = yaw
	if Engine.get_physics_frames() % 10 == 0: G.ui.info("%s   Höhe %d m   %d km/h%s" % [N[kind], int(n.y - gh), int(vel.length() * 3.6), "   Gas %d %%" % int(gas * 100) if kind == "plane" else ""])
func _process(dt: float) -> void:
	for r: Node3D in prop: r.rotate_object_local(Vector3.UP, dt * 38.0)
	if over: return
	var c := P.cam; var tr := get_global_transform_interpolated(); snd.pitch_scale = clampf({"plane": .6 + gas * .5, "heli": .55, "drone": 1.6 + v * .015}[kind], .2, 3); look.x = lerpf(look.x, 0, dt * .3)
	if fp:
		var e: Vector3 = {"plane": Vector3(0, .62, .75), "heli": Vector3(.3, .45, 1.95), "drone": Vector3(0, .05, .2)}[kind]; var bb := tr.basis * body.basis; body.visible = kind != "drone" and kind != "heli"; c.global_position = tr.origin + bb * e; c.global_basis = bb * Basis(Vector3.UP, PI + (look.x if kind != "drone" else 0.0)) * Basis(Vector3.RIGHT, look.y if kind != "drone" else 0.0)
	else: body.visible = true; var l: float = {"plane": 13.0, "heli": 13.5, "drone": 1.6}[kind]; c.global_position = c.global_position.lerp(tr.origin + Basis(Vector3.UP, yaw + look.x) * Vector3(0, l * (.28 - look.y * .5), -l), minf(1, dt * 9)); c.look_at(tr.origin + Vector3(0, l * .08, 0))
	c.fov = lerpf(c.fov, 80, dt * 3)
func _ende() -> void: over = true; G.ui.info(""); snd.volume_db = -80
func _raus() -> void:
	if kind == "drone": _zurueck(); return
	if ground and vel.length() < 8: _ende(); P.leave(global_position + global_basis.x * 2.2 + Vector3(0, .3 - (1.4 if kind == "plane" else 1.4), 0)); queue_free(); return
	if global_position.y - G.world.height(global_position.x, global_position.z) < 35: G.toast.emit("Zu tief zum Abspringen: erst landen oder höher steigen"); return
	_ende(); var g = Glider.new(); g.kind = "sprung"; G.main.add_child(g); g.start(Transform3D(Basis(Vector3.UP, yaw), global_position)); queue_free()
func _zurueck() -> void: _ende(); body.visible = false; P.leave(home); queue_free(); G.main.travel(home)
func _knall() -> void:
	_ende(); body.visible = false; boom(global_position, 9.0 if kind == "drone" else 13.0)
	if kind == "drone": await get_tree().create_timer(1.6).timeout; _zurueck(); return
	G.S.hp = maxf(8, G.S.hp - 45); P.shake = 1; var q := global_position - vel.normalized() * 4; q.y = G.world.height(q.x, q.z) + .4; P.leave(q); G.toast.emit("Abgestürzt! Du bist gerade noch rausgekommen."); queue_free()
## Explosion: Blitz, Feuerball, Rauch, Truemmer; wer in der Naehe steht, fliegt weg
static func boom(p: Vector3, r: float, echt := true) -> void:
	if echt: Net.live.ev("boom", [p, r])
	var n := Node3D.new(); G.main.add_child(n); n.global_position = p; var l := OmniLight3D.new(); l.light_color = Color(1, .65, .25); l.light_energy = 14; l.omni_range = r * 4; n.add_child(l); var tw := n.create_tween().set_parallel(); tw.tween_property(l, "light_energy", 0.0, .7)
	for q: Array in [[60, .9, Color(1, .55, .12), 9.0, 1.7, true], [46, 3.6, Color(.10, .10, .10, .8), 4.5, 3.0, false], [70, 1.8, Color(.12, .10, .08), 17.0, .12, false]]:
		var c := CPUParticles3D.new(); c.one_shot = true; c.explosiveness = .96; c.amount = q[0]; c.lifetime = q[1]; c.direction = Vector3.UP; c.spread = 95; c.initial_velocity_min = q[3] * .3; c.initial_velocity_max = q[3]; c.gravity = Vector3(0, 1.2 if q[4] > .5 else -11.0, 0); c.damping_min = 2.0 if q[4] > .5 else 0.0; c.damping_max = 5.0 if q[4] > .5 else .2; c.scale_amount_min = q[4] * .5; c.scale_amount_max = q[4] * r / 9.0
		var m := SphereMesh.new(); m.radius = .5; m.height = 1; m.radial_segments = 10; m.rings = 6; var s := StandardMaterial3D.new(); s.albedo_color = q[2]; s.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA; s.vertex_color_use_as_albedo = true; if q[5]: s.emission_enabled = true; s.emission = q[2]; s.emission_energy_multiplier = 5
		m.material = s; c.mesh = m; var gr := Gradient.new(); gr.set_color(0, Color(1, 1, 1, 1)); gr.set_color(1, Color(1, 1, 1, 0)); c.color_ramp = gr; n.add_child(c); c.emitting = true
	Sfx.at("knall", p, 12); Sfx.at("fall", p, 6, .5); n.get_tree().create_timer(5).timeout.connect(n.queue_free); var st = G.main.street
	if not echt: return
	if st:
		for h in st.people():
			if not is_instance_valid(h): continue
			var d: Vector3 = h.global_position + Vector3(0, .9, 0) - p; var a := d.length(); if a > r: continue
			st.wound(h, "rumpf", "chest", lerpf(95, 18, a / r), (d.normalized() + Vector3(0, .8, 0)).normalized(), "auto")
		st.alarm(p, 70)
	G.main.wanted(2)
