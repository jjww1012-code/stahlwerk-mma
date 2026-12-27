class_name Glider extends Node3D
## Gleitschirm: Hangaufwind, Sinkrate, Kurvenflug, Bremse. Start am Merkur.
var P: Player
var v := 9.0
var yaw := 0.0
var bank := 0.0
var pit := 0.0
var vy := 0.0
var lift := 0.0
var t := 0.0
var h: Human
var look := Vector2.ZERO
var top := 0.0
var dist := 0.0
var fp := true
var kind := "gleit"         # "gleit": Gleitschirm mit Aufwind, "sprung": freier Fall und Fallschirm
var auf := 1.0              # Schirm: 0 zu, 1 offen
var zieh := false
var schirm := Node3D.new()
var saeulen := {}
func bau(wer: Dictionary) -> void:
	var b := MB.new(); var n := 26; var cs := [Color(.85, .12, .08), Color(.95, .93, .88), Color(.1, .12, .16)]
	var f := func(i: int, u: float) -> Vector3: var a := (i / float(n) - .5) * 2.05; var c := 1.25 * cos(a * .72) + .75; return Vector3(sin(a) * 5.4, 6.9 + cos(a) * 1.55 - 1.4 + sin(u * PI) * .30 * (1 if u < 1 else 0), (.42 - u) * c * 1.25)
	for i in n:
		for k in 5: var u := k / 5.0; var u2 := (k + 1) / 5.0; var c: Color = cs[(i / 3) % 3] if i > 2 and i < n - 3 else cs[0]; b.quad(f.call(i, u), f.call(i + 1, u), f.call(i + 1, u2), f.call(i, u2), c, "two")
		if i % 3 == 1: for z in [.12, .7]: b.rod(f.call(i, z), Vector3(signf(i - n / 2.0) * .24, 1.42, .05), .006, Color(.15, .15, .15), 4)
	schirm.add_child(b.node()); add_child(schirm); b = MB.new()
	b.box(Vector3(0, .62, -.12), Vector3(.52, .14, .62), Color(.08, .08, .09), "leather"); b.box(Vector3(0, .98, -.36), Vector3(.50, .72, .22), Color(.5, .06, .05), "leather"); add_child(b.node()); h = Human.new(); add_child(h); var a := wer; if a.get("outfit", "fight") == "fight": a.outfit = "male_casualsuit03"
	h.headon = false; h.setup(a, {"both": true}); h.play("para", 1, 0)
## nur ansehen: Schirm eines Mitspielers
func puppe(a: Dictionary) -> void: set_physics_process(false); set_process(false); set_process_unhandled_input(false); bau(a.duplicate(true)); h.head(true)
func zeig_schirm(k: float) -> void:
	auf = k; schirm.visible = k > .03; schirm.scale = Vector3(lerpf(.15, 1, k), lerpf(.6, 1, k), lerpf(.3, 1, k)); h.rotation.x = 1.25 * (1.0 - k); h.position = Vector3(0, .5, -.4) * (1.0 - k)
func start(tr: Transform3D) -> void:
	Live.flug = self; P = G.player; P.mode = "para"; P.visible = false; P.col.disabled = true; global_position = tr.origin + tr.basis.z * 2 + Vector3(0, 2.5, 0); yaw = atan2(tr.basis.z.x, tr.basis.z.z); top = global_position.y; bau(G.body_look()); Sfx.ambient("wind", -14); P.cam.make_current()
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
func _unhandled_input(e: InputEvent) -> void:
	if e is InputEventMouseMotion and Input.mouse_mode == Input.MOUSE_MODE_CAPTURED: look = Vector2(wrapf(look.x - e.relative.x * G.cfg.sens, -PI, PI), clampf(look.y - e.relative.y * G.cfg.sens, -1.3, 1.0))
	elif e.is_action_pressed("cam"): fp = not fp; h.head(not fp)
func _physics_process(dt: float) -> void:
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
func _process(dt: float) -> void:
	var tr := get_global_transform_interpolated(); var c := P.cam; if Input.mouse_mode == Input.MOUSE_MODE_CAPTURED: look.x = lerpf(look.x, 0, dt * .15)
	if fp and h.ready_: c.global_position = h.bpos("head") + tr.basis * Vector3(0, .10, .11); c.global_basis = tr.basis * Basis(Vector3.UP, PI + look.x) * Basis(Vector3.RIGHT, look.y - .08)
	else: var o := tr.origin + Basis(Vector3.UP, yaw + look.x) * Vector3(0, 5.5 - look.y * 4, -14); c.global_position = c.global_position.lerp(o, minf(1, dt * 5)); c.look_at(tr.origin + Vector3(0, 3, 0))
	c.fov = lerpf(c.fov, 98.0 if kind == "sprung" and not zieh else 82.0, dt * 3)
func _land(r: Dictionary) -> void:
	var hard = vy < -8.5 or v > 24.5 or r and r.normal.y < .5; var q := global_position; if r: q = r.position + r.normal * .5
	q.y = maxf(q.y, G.world.height(q.x, q.z)) + .3; P.leave(q); P.rotation.y = yaw; G.ui.info(""); Sfx.ambient("wind", -80); Sfx.at("fall", q); if hard: G.S.hp = maxf(8, G.S.hp - 14 - absf(vy) * 3); P.shake = 1; G.toast.emit("Harte Landung!")
	else: G.toast.emit("Saubere Landung! Flug: %.1f km in %d:%02d" % [dist / 1000.0, int(t) / 60, int(t) % 60])
	Story.flown(dist, not hard); queue_free()
