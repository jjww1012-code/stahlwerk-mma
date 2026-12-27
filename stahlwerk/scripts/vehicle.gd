class_name Vehicle extends CharacterBody3D
## Fahrphysik fuer Auto, Motorrad, Roller. Fahrer: Spieler, KI (Polizei, Dieb, Rennen) oder Netz.
const SP := {
	"car": {"n": "Merkur GT", "pw": 330.0, "a": 9.8, "vm": 88.0, "br": 12.5, "grip": 12.0, "L": 2.74, "st": .60, "box": Vector3(1.86, .74, 4.3), "bike": false, "eye": Vector3(.40, 1.02, -.16), "cam": Vector3(0, 1.75, -5.4), "snd": "car", "gears": [0, 17, 30, 44, 59, 75, 95]},
	"car2": {"n": "Merkur GT Carbon", "pw": 430.0, "a": 11.5, "vm": 95.0, "br": 14.0, "grip": 14.0, "L": 2.74, "st": .60, "box": Vector3(1.86, .74, 4.3), "bike": false, "eye": Vector3(.40, 1.02, -.16), "cam": Vector3(0, 1.75, -5.4), "snd": "car", "gears": [0, 18, 32, 47, 63, 80, 100]},
	"bike": {"n": "Schwarzwald RR 1000", "pw": 520.0, "a": 11.8, "vm": 83.0, "br": 11.5, "grip": 13.0, "L": 1.42, "st": .55, "box": Vector3(.50, .80, 1.7), "bike": true, "eye": Vector3(0, 0, 0), "cam": Vector3(0, 1.75, -3.7), "snd": "bike", "gears": [0, 24, 36, 47, 58, 69, 90]},
	"scooter": {"n": "Vespina 50", "pw": 52.0, "a": 3.6, "vm": 14.5, "br": 8.0, "grip": 9.0, "L": 1.25, "st": .6, "box": Vector3(.50, .75, 1.5), "bike": true, "eye": Vector3(0, 0, 0), "cam": Vector3(0, 1.7, -3.5), "snd": "bike", "gears": [0, 20]},
	"hatch": {"n": "Kompaktwagen", "pw": 125.0, "a": 5.4, "vm": 52.0, "br": 10.0, "grip": 9.6, "L": 2.6, "st": .60, "box": Vector3(1.8, .85, 4.0), "bike": false, "eye": Vector3(.38, 1.22, -.05), "cam": Vector3(0, 1.9, -5.4), "snd": "car", "gears": [0, 11, 20, 30, 42, 56]},
	"sedan": {"n": "Limousine", "pw": 190.0, "a": 6.8, "vm": 62.0, "br": 10.8, "grip": 10.4, "L": 2.72, "st": .60, "box": Vector3(1.8, .85, 4.3), "bike": false, "eye": Vector3(.38, 1.20, -.05), "cam": Vector3(0, 1.9, -5.7), "snd": "car", "gears": [0, 13, 24, 36, 50, 66]},
	"van": {"n": "Transporter", "pw": 120.0, "a": 4.2, "vm": 45.0, "br": 8.8, "grip": 8.0, "L": 2.95, "st": .60, "box": Vector3(1.86, 1.2, 4.6), "bike": false, "eye": Vector3(.40, 1.45, .35), "cam": Vector3(0, 2.4, -6.4), "snd": "car", "gears": [0, 9, 17, 27, 38, 50]},
	"police": {"n": "Streifenwagen", "pw": 235.0, "a": 8.4, "vm": 68.0, "br": 11.5, "grip": 11.5, "L": 2.72, "st": .60, "box": Vector3(1.8, .85, 4.2), "bike": false, "eye": Vector3(.4, 1.2, 0), "cam": Vector3(0, 1.9, -5.6), "snd": "car", "gears": [0, 15, 27, 40, 55, 72]}}
var kind := "car"
var stolen := false
var tmp := false             # aus dem Cheat-Menue, wird nicht gespeichert
var S: Dictionary
var body := Node3D.new()     # neigt sich
var mdl: Node3D
var drv: Player
var ai: Callable
var hum: Human
var v := 0.0                 # laengs
var vl := 0.0                # quer
var vy := 0.0
var steer := 0.0
var thr := 0.0
var brk := 0.0
var hb := false
var sin_ := 0.0
var whl := 0.0               # Wheelie-Winkel
var whv := 0.0
var wheelie := false
var lean := 0.0
var squat := 0.0
var air := 0.0
var spin := 0.0
var grounded := true
var yaw := 0.0
var up := Vector3.UP
var eng: AudioStreamPlayer3D
var skid: AudioStreamPlayer3D
var siren: AudioStreamPlayer3D
var wdist := 0.0
var fpv := false
var crash_t := 0.0
var lights := false
var hp := 100.0
var gear := 1
var look := Vector2.ZERO
var look_t := 0.0
var camv := Vector3.ZERO
var camp := Vector3.ZERO
var asleep := 0.0
var netp = null
var over: ColorRect
var blue: Array = []
static func make(k: String, col: Color, p: Vector3, y: float) -> Vehicle:
	var x := Vehicle.new(); x.kind = k; x.S = SP[k]; x.yaw = y; x.position = p; x.col = col; return x
var col := Color(.6, .02, .02)
func _ready() -> void:
	collision_layer = 16; collision_mask = 1 | 4 | 16; motion_mode = MOTION_MODE_FLOATING; platform_floor_layers = 0; if kind != "police": add_to_group("veh")
	var c := CollisionShape3D.new(); var s := BoxShape3D.new(); s.size = S.box; c.shape = s; c.position.y = .46 + s.size.y / 2; add_child(c); add_child(body); rotation.y = yaw
	match kind:
		"car", "car2": mdl = VModel.car("car", col); if kind == "car2": mdl.get_node("shell").material_override.set_shader_parameter("carbon", 1.0)
		"bike": mdl = VModel.bike(col)
		"scooter": mdl = VModel.scooter(col)
		"hatch", "sedan", "van": mdl = VModel.car(kind, col, false); var ins := VModel._inside(); ins.position = Vector3(0, .16 if kind != "van" else .40, 0 if kind != "van" else .5); mdl.add_child(ins)
		"police": mdl = VModel.car("sedan", Color(.72, .74, .76)); _police()
	body.add_child(mdl); eng = Sfx.loop3(S.snd, self, 7.0); eng.volume_db = -80; skid = Sfx.loop3("skid", self, 6.0); skid.volume_db = -80
func _police() -> void:
	var b := MB.new(); b.box(Vector3(0, .80, .2), Vector3(1.87, .16, 3.0), Color(.02, .12, .55), "paint"); b.box(Vector3(0, 1.52, -.30), Vector3(1.05, .10, .26), Color(.1, .1, .12)); mdl.add_child(b.node())
	for q in [1.0, -1.0]: var m := MeshInstance3D.new(); var x := BoxMesh.new(); x.size = Vector3(.36, .13, .22); m.mesh = x; m.position = Vector3(q * .32, 1.60, -.30); var e := StandardMaterial3D.new(); e.albedo_color = Color(.02, .1, .9); e.emission_enabled = true; e.emission = Color(.05, .25, 1); e.emission_energy_multiplier = 0; m.material_override = e; mdl.add_child(m); blue.append(e)
	var l := Label3D.new(); l.text = "POLIZEI"; l.font = Kit.font(700); l.font_size = 96; l.pixel_size = .0022; l.position = Vector3(.945, .80, .1); l.rotation.y = PI / 2; mdl.add_child(l); var r := l.duplicate(); r.position.x = -.945; r.rotation.y = -PI / 2; mdl.add_child(r)
	siren = Sfx.loop3("siren", self, 14.0); siren.volume_db = -80
func can_enter() -> bool: return drv == null and not ai.is_valid() and netp == null
func label() -> String: return "%s fahren" % S.n
func enter(p: Player) -> void:
	drv = p; fpv = G.cfg.get("vfp", false); rider(G.body_look()); camp = global_position + global_basis * (S.cam as Vector3); lights = G.hr() < 7 or G.hr() > 19; if not over: _over()
	Sfx.at("door", global_position); p.cam.make_current(); p.fov_add = 0; G.toast.emit("W/S Gas und Bremse, Leertaste Handbremse, V Ansicht, F aussteigen" + (", Strg Wheelie" if S.bike else ""))
## Fahrerfigur
func rider(a: Dictionary) -> void:
	if hum: hum.queue_free()
	hum = Human.new(); body.add_child(hum); a = a.duplicate(true); if a.get("outfit", "fight") == "fight": a.outfit = "male_casualsuit03" if a.get("sex", 0.0) < .5 else "female_casualsuit01"
	hum.headon = not fpv or drv == null; hum.setup(a, {"both": drv != null, "expr": false}); hum.play({"bike": "ride", "scooter": "scooter"}.get(kind, "drive"), 1, 0); hum.position = {"bike": Vector3(0, 0, -.38), "scooter": Vector3(0, 0, -.4)}.get(kind, Vector3(.40, -.10, -.24)); hum.built.connect(func(): hum._fist(.85))
func exit() -> void:
	var p := drv; if not p: return
	if absf(v) > 9: G.toast.emit("Zu schnell zum Aussteigen"); return
	drv = null; if hum: hum.queue_free(); hum = null
	if over: over.queue_free(); over = null
	var side := global_basis.x * (1.55 if not S.bike else .85); var q := global_position + side; var sp := get_world_3d().direct_space_state; var ray := PhysicsRayQueryParameters3D.create(global_position + Vector3(0, .9, 0), q + Vector3(0, .9, 0), 1 | 4); if sp.intersect_ray(ray): q = global_position - side
	p.leave(q + Vector3(0, .3, 0)); p.rotation.y = yaw; p.fov_add = 0; Sfx.at("door", global_position); _save(); G.save(true)
func _save() -> void: if not tmp and G.S.veh.has(kind): G.S.veh[kind] = {"p": [global_position.x, global_position.y, global_position.z, yaw]}
func _unhandled_input(e: InputEvent) -> void:
	if not drv or Input.mouse_mode != Input.MOUSE_MODE_CAPTURED: return
	if e is InputEventMouseMotion: look = Vector2(wrapf(look.x - e.relative.x * G.cfg.sens, -PI, PI), clampf(look.y - e.relative.y * G.cfg.sens, -.7, .6)); look_t = 1.6
	elif e.is_action_pressed("veh"): get_viewport().set_input_as_handled(); exit()
	elif e.is_action_pressed("cam"): fpv = not fpv; G.cfg.vfp = fpv; if hum: hum.head(not fpv)
	elif e.is_action_pressed("horn"): Sfx.at("horn", global_position)
	elif e.is_action_pressed("light"): lights = not lights
func _ground(o: Vector3) -> Dictionary: return get_world_3d().direct_space_state.intersect_ray(PhysicsRayQueryParameters3D.create(o + Vector3(0, 1.1, 0), o - Vector3(0, 2.5, 0), 1 | 4, [get_rid()]))
func _physics_process(dt: float) -> void:
	if netp != null: _net(dt); return
	if not G.world or not G.world.ready_near and drv: return
	if not drv and not ai.is_valid():
		if absf(v) < .3 and grounded: v = 0; asleep += dt; eng.volume_db = -80; if asleep > 1.0: return
		thr = 0; brk = .6; sin_ = 0; hb = true
	else: asleep = 0
	if drv: _ctl()
	elif ai.is_valid(): ai.call(self, dt)
	crash_t = maxf(0, crash_t - dt); if crash_t > 0: thr = 0; brk = .5
	# Lenkung
	var gk := 1.0 + clampf((absf(v) - 12.0) / 30.0, 0, 1) * .95 # mehr Halt bei Tempo, sonst laesst sich der Wagen kaum lenken
	var g: float = S.grip * gk * (.60 if hb and not S.bike else 1.0); steer = lerpf(steer, sin_, minf(1, dt * (7.0 if absf(sin_) > absf(steer) else 10.0) / (1.0 + absf(v) * .006)))
	var ml: float = minf(S.st, atan(S.L * S.grip * gk * 1.12 / maxf(v * v, 1))); var r: float = v * tan(steer * ml) / S.L; if hb and not S.bike and absf(v) > 6: r *= 1.35
	if not grounded: r *= .15
	if whl > .15: r *= .5
	yaw += r * dt
	# Laengs
	var a := 0.0; if grounded:
		a = minf(S.a, S.pw / maxf(absf(v), 4)) * thr * (0.0 if v >= S.vm else 1.0); if v > .6: a -= S.br * brk
		else: a -= 4.0 * brk; if v < -9: a = maxf(a, 0)
		if hb: a -= signf(v) * minf(absf(v) / maxf(dt, .001), 6.5)
		a -= v * absf(v) * S.pw / pow(S.vm, 3) * .92 + v * .02 + signf(v) * .12 * (1.0 if thr == 0 else 0.0)
	var slope := -(global_basis.z.y) * 9.8; if thr > .1 and slope * signf(thr) < 0 and grounded: slope *= .45; if absf(v) < 16: a += 2.2 * thr # Berge hoch: genug Kraft statt liegen bleiben
	v += (a + (slope if grounded else 0.0)) * dt; if thr == 0 and brk == 0 and absf(v) < .25 or not drv and not ai.is_valid() and absf(v) < .4: v = 0
	# Quer: beim Drehen bleibt der Schwung, Reifen bauen ihn ab
	var tot := Vector2(v, vl).rotated(-r * dt); v = tot.x; vl = tot.y; if grounded: vl = move_toward(vl, 0, g * dt * (1.0 if absf(vl) < 2.5 else (.42 if thr > .3 and absf(sin_) > .3 else .72))); if S.bike: vl = lerpf(vl, 0, minf(1, dt * 8))
	elif grounded and not hb and absf(vl) > .8 and v > 5: # aus dem Drift richtet sich der Wagen selbst wieder in Fahrtrichtung aus
		var ra := clampf(atan2(vl, v), -.9, .9) * minf(1, dt * (2.6 if absf(sin_) < .2 else .9)); yaw += ra; var t2 := Vector2(v, vl).rotated(-ra); v = t2.x; vl = t2.y
	_wheelie(dt)
	# Boden
	var b := Basis(Vector3.UP, yaw); var f := b.z; var L: float = S.L / 2; var hit := []; var n := Vector3.ZERO
	var o := global_position; var pts := [o + f * L, o - f * L] if S.bike else [o + f * L + b.x * .8, o + f * L - b.x * .8, o - f * L + b.x * .8, o - f * L - b.x * .8]; var ys := []
	for p in pts: var h := _ground(p); ys.append(h.position.y if h else -1e5)
	var hf: float = ys[0] if S.bike else (ys[0] + ys[1]) / 2; var hr: float = ys[1] if S.bike else (ys[2] + ys[3]) / 2; var gy := (hf + hr) / 2; var was := grounded
	if gy < -9e4: gy = G.world.height(o.x, o.z); hf = gy; hr = gy; ys = [gy, gy, gy, gy]
	vy -= 13.5 * dt; var ny := o.y + vy * dt; grounded = ny <= gy + .10 + (.12 if was else 0.0) and vy < 3.5
	if grounded:
		var slopev := clampf((gy - o.y) / dt, -30, 14); if air > .45: _land()
		air = 0; vy = lerpf(vy, slopev, .55) if absf(gy - o.y) < .5 else 0.0; if o.y < gy: vy = maxf(vy, 0)
		global_position.y = lerpf(o.y, gy, minf(1, dt * 26)) if absf(gy - o.y) < 1.2 else gy; n = Vector3(0, L * 2, 0) - f * (hf - hr); if not S.bike: n -= b.x * ((ys[0] + ys[2] - ys[1] - ys[3]) / 2 * (L * 2 / 1.6))
		up = up.lerp(n.normalized(), minf(1, dt * 12)).normalized()
	else: air += dt; up = up.lerp((Vector3.UP + f * clampf(-vy * .012 - (thr - brk) * .10, -.3, .35)).normalized(), minf(1, dt * 1.6)).normalized(); global_position.y = ny
	var x := up.cross(f).normalized(); if x.length() < .5: x = b.x
	global_basis = Basis(x.cross(up).cross(up) * -1.0 if false else x, up, x.cross(up)).orthonormalized()
	var want := global_basis.z * v + x * vl; want.y = 0 if grounded else 0; velocity = want; move_and_slide(); Player._bounds(self)
	if get_slide_collision_count(): _hit(want)
	_visual(dt, r, a)
func _ctl() -> void:
	var c = Input.mouse_mode == Input.MOUSE_MODE_CAPTURED and not G.main.busy; thr = Input.get_action_strength("fwd") if c else 0.0; brk = Input.get_action_strength("back") if c else .3; sin_ = Input.get_axis("right", "left") if c else 0.0; hb = c and Input.is_action_pressed("jump"); wheelie = c and Input.is_action_pressed("wheelie") and S.bike
	if G.S.drink > 0 and absf(v) > 20 and G.world.region == "bb": pass
func _wheelie(dt: float) -> void:
	if not S.bike: return
	var t := 0.0; if wheelie and grounded and v > 2.5: t = 1.5 + thr * 5.2
	var gv := 4.9 * cos(minf(whl * 1.28, 1.7)); if not wheelie and thr > .5: gv *= .82
	whv += (t - gv - brk * 9.0 - whv * 2.0) * dt; if whl > .95 and wheelie: whv -= (whl - .95) * 7.5 * dt * (1.6 - thr)
	whl += whv * dt
	if whl <= 0: whl = 0; whv = maxf(whv, 0) if t > gv else 0.0
	if whl > .16 and v > 3: wdist += v * dt; if drv and G.ui: G.ui.wheelie(wdist, whl)
	elif wdist > 0:
		if drv: if wdist > 25: G.toast.emit("Wheelie: %d m" % int(wdist)); Story.wheelie(wdist)
		wdist = 0
	if whl > 1.42 and drv: throw_off(Vector3(0, 2, 0) - global_basis.z * 2)
func _land() -> void:
	Sfx.at("crash" if air > 1.6 else "fall", global_position, -6); if drv: drv.shake = minf(1, air * .4); if air > .9: G.toast.emit("Sprung: %.1f Sekunden" % air); Story.jump(air)
	if S.bike and air > 5.0 and drv: throw_off(velocity * .6 + Vector3(0, 3, 0))
func _hit(want: Vector3) -> void:
	var cs = get_slide_collision(0).get_collider_shape()
	if cs is CollisionShape3D and cs.has_meta("mast"):
		var ma: Dictionary = cs.get_meta("mast"); if Props.umfahren(ma, want): Net.live.ev("mast", [ma.p, want]); v -= signf(v) * .28; global_position += get_slide_collision(0).get_remainder()
		return
	var real := get_real_velocity(); var loss := want.length() - Vector3(real.x, 0, real.z).length(); var c := get_slide_collision(0); var o := c.get_collider(); var nn := c.get_normal(); var imp := maxf(0, -want.dot(nn))
	if o is Vehicle: o.v += want.dot(o.global_basis.z) * .45; o.vl += want.dot(o.global_basis.x) * .45; o.asleep = 0
	if o and o.has_meta("bump"): o.get_meta("bump").call(self, want)
	var nv := want - nn * want.dot(nn) * 1.18; v = nv.dot(global_basis.z); vl = nv.dot(global_basis.x) * .5
	if imp > 4.0 and crash_t <= 0:
		Sfx.at("crash", global_position, clampf(-14 + imp, -12, 4)); crash_t = clampf(imp * .025, .1, .8); hp = maxf(0, hp - imp * .6); if drv: drv.shake = clampf(imp * .06, .2, 1)
		if drv and S.bike and imp > 24.0: throw_off(want * .55 + Vector3(0, 3.2, 0) + nn * 1.5)
		elif drv and imp > 16: G.S.hp = maxf(8, G.S.hp - (imp - 14) * 1.1)
## Vom Motorrad fliegen: Ragdoll, danach aufstehen
func throw_off(vel: Vector3) -> void:
	var p := drv; if not p or not hum: return
	drv = null; if over: over.queue_free(); over = null
	whl = 0; whv = 0; wdist = 0; var gt := hum.global_transform; hum.reparent(G.main); hum.global_transform = gt; hum.head(true); var h2 := hum; hum = null; var rd := Ragdoll.start(h2, vel, "chest", vel * 1.5); Sfx.at("fall", global_position); G.S.hp = maxf(6, G.S.hp - vel.length() * 1.6); G.main.busy = true; var cm := p.cam; var tm := 0.0; var off := -global_basis.z * 3.4 + Vector3(0, 1.8, 0)
	while tm < 3.6 and is_instance_valid(rd): var dt := get_process_delta_time(); tm += dt; var c := rd.pelvis(); cm.global_position = cm.global_position.lerp(c + off, minf(1, dt * 5)); cm.look_at(c); await get_tree().process_frame
	G.main.busy = false; if not is_instance_valid(p): return
	var q := rd.pelvis() if is_instance_valid(rd) else global_position; h2.queue_free(); p.leave(q + Vector3(0, .4, 0)); G.toast.emit("Autsch! Gesundheit %d" % int(G.S.hp)); hp = maxf(20, hp)
func _visual(dt: float, r: float, a: float) -> void:
	var la := clampf(v * r, -14, 14); spin += v / .33 * dt; var fr := get_physics_interpolation_mode(); squat = lerpf(squat, clampf(a * .0045, -.05, .04), minf(1, dt * 6))
	if S.bike:
		lean = lerpf(lean, -atan2(la, 9.8) * .92 - steer * .04, minf(1, dt * 7)); var w := whl; body.transform = Transform3D(Basis(Vector3.BACK, lean) * Basis(Vector3.RIGHT, -w), Vector3(0, 0, 0)); var piv := Vector3(0, .1, -.7); body.position = piv - body.basis * piv + Vector3(sin(-lean) * .06, 0, 0)
		var fn := mdl.get_node("front") as Node3D; fn.rotation.y = steer * clampf(1.3 - absf(v) * .06, .06, .6); fn.get_node("wf/s").rotation.x = spin * (1 if whl < .1 else .9); mdl.get_node("wb/s").rotation.x = spin; fn.get_node("speed").text = "%d" % int(absf(v) * 3.6); if drv == null and not ai.is_valid(): body.rotation.z = lerpf(body.rotation.z, .20, .2)
		if hum and hum.ready_ and hum.base in ["ride", "scooter"]: var g := .32 if kind == "bike" else .33; var gy := .0 if kind == "bike" else .10; var gz := -.13 if kind == "bike" else -.09; hum.ik = [["handL", fn.global_transform * Vector3(g - .02, gy + .03, gz - .02), 1.0], ["handR", fn.global_transform * Vector3(-g + .02, gy + .03, gz - .02), 1.0]]; hum.lean = Vector3(clampf(absf(v) * .006, 0, .30) - whl * .5, 0, 0)
	else:
		lean = lerpf(lean, clampf(la * .0052, -.07, .07), minf(1, dt * 5)); body.transform = Transform3D(Basis(Vector3.BACK, lean) * Basis(Vector3.RIGHT, -squat), Vector3(0, 0, 0))
		for i in 4: var w := mdl.get_node("w%d" % i) as Node3D; if i < 2: w.rotation.y = steer * minf(.55, S.st * (1.15 - minf(absf(v), 60) * .014)); (w.get_node("s") as Node3D).rotation.x = spin if not (hb and i > 1) else 0.0
		if mdl.has_node("inside"): var t := mdl.get_node("inside/steer/t") as Node3D; t.rotation.z = -steer * 1.9; mdl.get_node("inside/speed").text = "%d" % int(absf(v) * 3.6); if hum and hum.ready_: hum.ik = [["handL", t.global_transform * Vector3(.17, .03, -.02), 1.0], ["handR", t.global_transform * Vector3(-.17, .03, -.02), 1.0]]
		var m: ShaderMaterial = mdl.get_node("shell").material_override; m.set_shader_parameter("brake", 1.0 if brk > .1 and v > .5 or hb else 0.0); m.set_shader_parameter("lights", 1.0 if lights else 0.0)
	var sl := absf(vl) > 2.2 and grounded and absf(v) + absf(vl) > 5 or hb and absf(v) > 7 and grounded; skid.volume_db = lerpf(skid.volume_db, -8.0 if sl else -80.0, minf(1, dt * (14 if sl else 5)))
	var gs: Array = S.gears; gear = 1; while gear < gs.size() - 1 and v > gs[gear]: gear += 1
	var on := drv != null or ai.is_valid(); var rp := clampf((absf(v) - gs[gear - 1] * .55) / maxf(1, gs[mini(gear, gs.size() - 1)] - gs[gear - 1] * .55), 0, 1); eng.pitch_scale = lerpf(eng.pitch_scale, (.62 + rp * 1.25 + thr * .12) * (1.35 if kind == "scooter" else 1.0), minf(1, dt * 9)); eng.volume_db = lerpf(eng.volume_db, (-13 + thr * 7 + rp * 3) if on else -80.0, minf(1, dt * 6))
	if siren: var s2: bool = ai.is_valid(); siren.volume_db = -4.0 if s2 else -80.0; var ph := int(Time.get_ticks_msec() / 110) % 6; if blue.size(): blue[0].emission_energy_multiplier = 14.0 if s2 and ph in [0, 2] else 0.0; blue[1].emission_energy_multiplier = 14.0 if s2 and ph in [3, 5] else 0.0
func _process(dt: float) -> void: if drv: _cam(dt)
func _cam(dt: float) -> void:
	var c := drv.cam; var tr := get_global_transform_interpolated(); drv.global_position = global_position; drv.rotation.y = yaw; look_t -= dt; if look_t < 0 and absf(v) > 2: look = look.lerp(Vector2.ZERO, minf(1, dt * 3)); 
	drv.shake = maxf(0, drv.shake - dt * 1.6); var sf := clampf((absf(v) - 12) / 70.0, 0, 1); var j := Vector3(sin(Time.get_ticks_msec() * .071), cos(Time.get_ticks_msec() * .083), 0) * (sf * sf * .018 + drv.shake * .07) * (1.0 if grounded else .2)
	if G.main.busy: return
	if fpv and hum and hum.ready_:
		var bt := tr * body.transform
		if S.bike: var hd := hum.bpos("head") + bt.basis.y * .11 + bt.basis.z * .10; var rl := lean * .55; c.global_position = hd + tr.basis * j * .5; c.global_basis = Basis(Vector3.UP, yaw + look.x + PI) * Basis(Vector3.RIGHT, -asin(clampf(-tr.basis.z.y, -1, 1)) * .8 + whl * .55 + look.y - .10) * Basis(Vector3.BACK, -rl)
		else: c.global_position = bt * (S.eye as Vector3) + tr.basis * j * .4; c.global_basis = bt.basis * Basis(Vector3.UP, look.x + PI - steer * .06) * Basis(Vector3.RIGHT, look.y - .06)
		c.fov = lerpf(c.fov, 76 + sf * 34, minf(1, dt * 4))
	else:
		var o: Vector3 = S.cam; var back := Basis(Vector3.UP, yaw + look.x - clampf(vl * .03, -.4, .4) * signf(v)); var tp := tr.origin + Vector3(0, .9, 0); var e := tp + back * Vector3(0, o.y - .9 + look.y * -2.0, o.z * (1.0 - sf * .16)); camp = camp.lerp(e, minf(1, dt * (9.0 + absf(v) * .35))); var sp := get_world_3d().direct_space_state.intersect_ray(PhysicsRayQueryParameters3D.create(tp, camp, 1 | 4)); var fin: Vector3 = sp.position + (tp - camp).normalized() * .25 if sp and absf(v) < 30 else camp; fin.y = maxf(fin.y, G.world.height(fin.x, fin.z) + .5) if tr.origin.y > G.world.height(tr.origin.x, tr.origin.z) - 1.5 else fin.y; c.global_position = fin + tr.basis * j; c.look_at(tp + tr.basis.z * (1.2 + sf * 3.0) + Vector3(0, .15, 0)); c.fov = lerpf(c.fov, 68 + sf * 40, minf(1, dt * 4))
	Sfx.ambient("wind", lerpf(-60, -5, minf(1, absf(v) / 65.0)) if absf(v) > 6 else -80.0); if over: (over.material as ShaderMaterial).set_shader_parameter("k", clampf((absf(v) - 26) / 45.0, 0, 1))
func _over() -> void:
	over = ColorRect.new(); over.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT); over.mouse_filter = Control.MOUSE_FILTER_IGNORE; var m := ShaderMaterial.new(); m.shader = load("res://shaders/speed.gdshader"); m.set_shader_parameter("k", 0.0); over.material = m; G.ui.add_child(over); G.ui.move_child(over, 0)
func _exit_tree() -> void: Sfx.ambient("wind", -80); if is_instance_valid(over): over.queue_free()
func _net(dt: float) -> void:
	var q: Dictionary = netp; global_position = global_position.lerp(q.p, minf(1, dt * 12)); yaw = lerp_angle(yaw, q.y, minf(1, dt * 12)); v = q.v; steer = q.s; whl = q.w; up = up.lerp(Vector3.UP, dt); global_basis = Basis.from_euler(Vector3(q.get("x", 0.0), yaw, 0)); _visual(dt, v * tan(steer * .2) / S.L, 0)
