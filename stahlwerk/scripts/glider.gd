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
func start(tr: Transform3D) -> void:
	P = G.player; P.mode = "para"; P.visible = false; P.col.disabled = true; global_position = tr.origin + tr.basis.z * 2 + Vector3(0, 2.5, 0); yaw = atan2(tr.basis.z.x, tr.basis.z.z); top = global_position.y; var b := MB.new(); var n := 26; var cs := [Color(.85, .12, .08), Color(.95, .93, .88), Color(.1, .12, .16)]
	var f := func(i: int, u: float) -> Vector3: var a := (i / float(n) - .5) * 2.05; var c := 1.25 * cos(a * .72) + .75; return Vector3(sin(a) * 5.4, 6.9 + cos(a) * 1.55 - 1.4 + sin(u * PI) * .30 * (1 if u < 1 else 0), (.42 - u) * c * 1.25)
	for i in n:
		for k in 5: var u := k / 5.0; var u2 := (k + 1) / 5.0; var c: Color = cs[(i / 3) % 3] if i > 2 and i < n - 3 else cs[0]; b.quad(f.call(i, u), f.call(i + 1, u), f.call(i + 1, u2), f.call(i, u2), c, "two")
		if i % 3 == 1: for z in [.12, .7]: b.rod(f.call(i, z), Vector3(signf(i - n / 2.0) * .24, 1.42, .05), .006, Color(.15, .15, .15), 4)
	b.box(Vector3(0, .62, -.12), Vector3(.52, .14, .62), Color(.08, .08, .09), "leather"); b.box(Vector3(0, .98, -.36), Vector3(.50, .72, .22), Color(.5, .06, .05), "leather"); add_child(b.node()); h = Human.new(); add_child(h); var a := G.body_look(); if a.get("outfit", "fight") == "fight": a.outfit = "male_casualsuit03"
	h.headon = false; h.setup(a, {"both": true}); h.play("para", 1, 0); G.toast.emit("A/D lenken, W schneller, S bremsen, V Ansicht. An der Westseite trägt der Hangwind."); Sfx.ambient("wind", -14); P.cam.make_current()
func _unhandled_input(e: InputEvent) -> void:
	if e is InputEventMouseMotion and Input.mouse_mode == Input.MOUSE_MODE_CAPTURED: look = Vector2(wrapf(look.x - e.relative.x * G.cfg.sens, -PI, PI), clampf(look.y - e.relative.y * G.cfg.sens, -1.3, 1.0))
	elif e.is_action_pressed("cam"): fp = not fp; h.head(not fp)
func _physics_process(dt: float) -> void:
	t += dt; var c := Input.mouse_mode == Input.MOUSE_MODE_CAPTURED; var s := Input.get_axis("right", "left") if c else 0.0; var g := Input.get_axis("back", "fwd") if c else 0.0; bank = lerpf(bank, s * .62, minf(1, dt * 1.7)); yaw += 9.8 * tan(bank) / maxf(v, 5) * dt; var tv := 10.2 + (g * 4.2 if g > 0 else g * 3.4); v = lerpf(v, tv, minf(1, dt * .9)); var f := Vector3(sin(yaw), 0, cos(yaw)); var o := global_position; var W := G.world
	# Hangaufwind: Westwind trifft auf Hang; Thermik in Blasen
	var gh := W.height(o.x, o.z); var sl := (W.height(o.x + 60, o.z) - W.height(o.x - 60, o.z)) / 120.0; var agl := o.y - gh; var th := maxf(0, sin(o.x * .0061 + 1.3) * sin(o.z * .0053)) * 3.4 * smoothstep(30, 200, agl) * (1 - smoothstep(900, 1500, agl)); lift = lerpf(lift, clampf(sl * 6.2, 0, 3.6) * (1 - smoothstep(60, 260, agl)) + th, dt * 1.2)
	var sink := 1.05 + pow(maxf(0, v - 9.5), 2) * .055 + (1 - cos(bank)) * 5.0 + maxf(0, 7.4 - v) * .7; vy = lerpf(vy, lift - sink, minf(1, dt * 1.6)); global_position += (f * v + Vector3(0, vy, 0)) * dt; dist += v * dt; pit = lerpf(pit, -(v - 10) * .025, dt * 2); rotation = Vector3(-pit, yaw, 0); rotate_object_local(Vector3.BACK, -bank); Player._bounds(self); P.global_position = global_position; P.rotation.y = yaw; top = maxf(top, global_position.y); h.lean.z = bank * .2
	var sp := get_world_3d().direct_space_state; var r := sp.intersect_ray(PhysicsRayQueryParameters3D.create(o + Vector3(0, 1, 0), global_position + f * 1.2 + Vector3(0, .1, 0), 1 | 4 | 16)); gh = W.height(global_position.x, global_position.z); if r or global_position.y < gh + .35: _land(r)
	if Engine.get_physics_frames() % 10 == 0: G.ui.info("Höhe %d m   über Grund %d m   %d km/h   %+.1f m/s" % [int(global_position.y), int(global_position.y - gh), int(v * 3.6), vy])
func _process(dt: float) -> void:
	var tr := get_global_transform_interpolated(); var c := P.cam; if Input.mouse_mode == Input.MOUSE_MODE_CAPTURED: look.x = lerpf(look.x, 0, dt * .15)
	if fp and h.ready_: c.global_position = h.bpos("head") + tr.basis * Vector3(0, .10, .11); c.global_basis = tr.basis * Basis(Vector3.UP, PI + look.x) * Basis(Vector3.RIGHT, look.y - .08)
	else: var o := tr.origin + Basis(Vector3.UP, yaw + look.x) * Vector3(0, 5.5 - look.y * 4, -14); c.global_position = c.global_position.lerp(o, minf(1, dt * 5)); c.look_at(tr.origin + Vector3(0, 3, 0))
	c.fov = lerpf(c.fov, 82, dt * 3)
func _land(r: Dictionary) -> void:
	var hard = vy < -4.2 or v > 13.5 or r and r.normal.y < .5; var q := global_position; if r: q = r.position + r.normal * .5
	q.y = maxf(q.y, G.world.height(q.x, q.z)) + .3; P.leave(q); P.rotation.y = yaw; G.ui.info(""); Sfx.ambient("wind", -80); Sfx.at("fall", q); if hard: G.S.hp = maxf(8, G.S.hp - 14 - absf(vy) * 3); P.shake = 1; G.toast.emit("Harte Landung!")
	else: G.toast.emit("Saubere Landung! Flug: %.1f km in %d:%02d" % [dist / 1000.0, int(t) / 60, int(t) % 60])
	Story.flown(dist, not hard); queue_free()
