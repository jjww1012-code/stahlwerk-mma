class_name Player extends CharacterBody3D
## Spieler zu Fuss: Ego-Sicht mit eigenem Koerper
var cam := Camera3D.new()
var hum: Human
var col := CollisionShape3D.new()
var pitch := 0.0
var bob := 0.0
var spd := 0.0
var mode := "walk"   # walk, veh, fight, off, para, swim
var veh: Node3D
var ray := RayCast3D.new()
var focus: Object
var eye := 1.68
var duck := 0.0
var stepd := 0.0
var shake := 0.0
var fov_add := 0.0
var third := false
var carry := 0.0
var vy0 := 0.0
var lights := false
## Puste: nur zum Sprinten, laedt in Sekunden nach. Die Tages-Energie bleibt davon unberuehrt
var puste := 100.0
var atem := false
func _init() -> void:
	name = "Player"; collision_layer = 2; collision_mask = 1 | 4 | 8 | 16; var c := CapsuleShape3D.new(); c.radius = .3; c.height = 1.75; col.shape = c; col.position.y = .875; add_child(col); floor_max_angle = deg_to_rad(52); floor_snap_length = .45; add_child(cam); cam.near = .06; cam.far = 24000; cam.fov = 76; cam.top_level = true; cam.physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF
	ray.target_position = Vector3(0, 0, 2.6); ray.collision_mask = 1 | 4 | 8 | 16 | 32; ray.collide_with_areas = true; add_child(ray); ray.enabled = false
func _ready() -> void: remake()
func remake() -> void:
	if hum: hum.queue_free()
	hum = Human.new(); add_child(hum); var a := G.body_look(); if a.get("outfit", "fight") == "fight": a.outfit = "male_casualsuit03" if a.get("sex", 0.0) < .5 else "female_casualsuit01"
	hum.setup(a, {"both": true}); hum.headon = third; hum.built.connect(func(): eye = hum.hgt - .11); hum._fist(.35)
func save_pos() -> void:
	if G.world.region != "bb": return # in Paris bleibt der letzte Ort in Baden-Baden gespeichert
	if mode in ["walk", "veh"]: var p := global_position if mode == "walk" else veh.global_position + Vector3(0, .5, 0); G.S.pos = [p.x, p.y, p.z, rotation.y]
func _unhandled_input(e: InputEvent) -> void:
	if e is InputEventMouseMotion and Input.mouse_mode == Input.MOUSE_MODE_CAPTURED and mode in ["walk", "para", "mit"]: rotation.y -= e.relative.x * G.cfg.sens; pitch = clampf(pitch - e.relative.y * G.cfg.sens * (-1 if G.cfg.invert else 1), -1.45, 1.45)
	if mode == "mit" and e.is_action_pressed("veh"): get_viewport().set_input_as_handled(); Net.live.aussteigen(); return
	if mode != "walk" or Input.mouse_mode != Input.MOUSE_MODE_CAPTURED: return
	if e.is_action_pressed("use") and focus: get_viewport().set_input_as_handled(); _use()
	elif e.is_action_pressed("veh"):
		var v := near_veh()
		if Net.on and Net.live.einsteigen(): pass
		elif v: enter(v)
		elif G.main.theft: G.main.theft.press()
	elif e.is_action_pressed("cam"): third = not third; hum.head(third)
func _use() -> void:
	var f = focus; if f.has_meta("act"): f.get_meta("act").call()
func near_veh() -> Node3D:
	var b: Node3D = null; var d := 3.6
	for v in get_tree().get_nodes_in_group("veh"): var q: float = v.global_position.distance_to(global_position); if q < d and v.can_enter(): d = q; b = v
	return b
func enter(v: Node3D) -> void:
	veh = v; mode = "veh"; col.disabled = true; visible = false; v.enter(self); G.ui.set_focus("")
func leave(p: Vector3) -> void: global_position = p; velocity = Vector3.ZERO; mode = "walk"; col.disabled = false; visible = true; veh = null; reset_physics_interpolation(); cam.make_current()
func place(p: Vector3, yaw: float) -> void: global_position = p; rotation.y = yaw; velocity = Vector3.ZERO; pitch = 0; reset_physics_interpolation()
func axis() -> Vector2: return Vector2(Input.get_axis("right", "left"), Input.get_axis("back", "fwd")).limit_length(1.0) if Input.mouse_mode == Input.MOUSE_MODE_CAPTURED else Vector2.ZERO
func _physics_process(dt: float) -> void:
	if mode != "walk": return
	if G.world and not G.world.ready_near: velocity = Vector3.ZERO; return
	var a := axis(); var run = Input.is_action_pressed("sprint") and a.y > .1 and not atem; var mv = (5.2 + G.S.spd * .028) if run else 2.0 if duck < .5 else 1.1; if a == Vector2.ZERO: mv = 0.0
	var w = basis * Vector3(a.x, 0, a.y) * mv; var fl := is_on_floor(); velocity.x = lerpf(velocity.x, w.x, minf(1, dt * (11 if fl else 2))); velocity.z = lerpf(velocity.z, w.z, minf(1, dt * (11 if fl else 2)))
	puste = clampf(puste + (-dt * 100.0 / (22.0 + G.S.sta * .5) if run else dt * (18.0 if mv == 0.0 else 12.0)), 0, 100)
	if puste <= 0: atem = true
	elif puste > 25: atem = false
	if run: G.S.cond = minf(100, G.S.cond + dt * .012); G.S.sta = minf(100, G.S.sta + dt * .0035)
	if fl:
		if velocity.y < 0: velocity.y = -.5
		if vy0 < -11: G.S.hp = maxf(5, G.S.hp + (vy0 + 11) * 7); shake = .5; Sfx.play("fall"); G.toast.emit("Autsch!")
		if Input.is_action_just_pressed("jump") and Input.mouse_mode == Input.MOUSE_MODE_CAPTURED: velocity.y = 4.6
	else: velocity.y -= 14.0 * dt
	vy0 = velocity.y; _stairs(dt); move_and_slide(); spd = Vector2(velocity.x, velocity.z).length(); duck = lerpf(duck, 1.0 if Input.is_action_pressed("duck") else 0.0, minf(1, dt * 9))
	stepd += spd * dt; if fl and stepd > (1.5 if run else .78): stepd = 0; Sfx.play("step", -14 if not run else -9, randf_range(.8, 1.15))
	hum.loco(spd * (-1.0 if a.y < -.2 else 1.0) if a.y >= -.2 else spd); if a.y < -.2 and hum.base == "walk": hum.base_sp = -absf(hum.base_sp)
	if G.world and global_position.y < G.world.height(global_position.x, global_position.z) - 30: global_position.y = G.world.height(global_position.x, global_position.z) + 2
	_bounds(self); _look(); _fuesse()
var keller: Array = []   # Gelaende, das im Treppenhaus zum Keller nicht zaehlt
var _yalt := 0.0
var _valt := 0.0
var _hg := 0.0
var _fg := [0.0, 0.0]
var _fz := [0.0, 0.0]
## Koerperhaltung: Huefte dreht in Laufrichtung, Lehnen beim Anlaufen, Bremsen und in Kurven, Fuesse stehen auf Schraegen und Stufen
func _haltung(dt: float) -> void:
	if dt <= 0: return
	var l := global_basis.inverse() * Vector3(velocity.x, 0, velocity.z); var w := 0.0; if spd > .4: w = atan2(l.x, l.z) if l.z > -.15 else atan2(-l.x, -l.z)
	var g := 1.0 - exp(-dt * 9.0); hum.rotation.y = lerp_angle(hum.rotation.y, clampf(w, -1.0, 1.0), g); var dreh := clampf(wrapf(rotation.y - _yalt, -PI, PI) / dt, -5, 5); _yalt = rotation.y; var be := clampf((spd - _valt) / dt, -14, 14); _valt = spd
	hum.lean = hum.lean.lerp(Vector3(duck * .5 + clampf(be * .012, -.10, .13) + minf(spd / 6.0, 1.0) * .06, -hum.rotation.y * .85, clampf(-dreh * spd * .012, -.16, .16)), g)
	var lo := 0.0; if spd < .25: lo = minf(_fz[0], _fz[1])
	_hg = lerpf(_hg, lo, g); hum.hip_off = Vector3(0, -duck * .38 + _hg, -duck * .1); hum.ik.clear()
	if spd < .25 and duck < .3 and is_on_floor():
		for i in 2: _fg[i] = lerpf(_fg[i], _fz[i], g); var f: String = ["footL", "footR"][i]; if absf(_fg[i]) > .012: var p := hum.bpos(f); p.y = hum.global_position.y + _fg[i] + .088 * hum.hgt / 1.76; hum.ik.append([f, p, 1.0])
	else: _fg = [0.0, 0.0]
func _fuesse() -> void:
	if spd > .25 or not hum or not hum.ready_ or not is_on_floor(): _fz = [0.0, 0.0]; return
	var sp := get_world_3d().direct_space_state
	for i in 2:
		var p := hum.bpos(["footL", "footR"][i]); var r := PhysicsRayQueryParameters3D.create(Vector3(p.x, global_position.y + .5, p.z), Vector3(p.x, global_position.y - .45, p.z), 1 | 4 | 16); r.exclude = [get_rid()] + keller; var o := sp.intersect_ray(r); _fz[i] = clampf(o.position.y - global_position.y, -.32, .32) if o.size() else 0.0
static func _bounds(n: Node3D) -> void:
	var p := n.global_position; var r := Vector2(p.x, p.z).length(); if G.world and G.world.region == "bb" and r > 14900: var k := 14900.0 / r; n.global_position.x *= k; n.global_position.z *= k; G.toast.emit("Hier endet die Karte (15 km um den Leopoldsplatz)")
	if G.world and G.world.region == "paris" and (p.x < -3300 or p.x > 1200 or p.z < -1450 or p.z > 1000): n.global_position.x = clampf(p.x, -3300, 1200); n.global_position.z = clampf(p.z, -1450, 1000); G.toast.emit("Hier endet Paris")
func _stairs(_dt: float) -> void:
	# kleine Stufen hochsteigen
	if not is_on_floor() or spd < .3: return
	var d := Vector3(velocity.x, 0, velocity.z).normalized() * .22; if not test_move(global_transform, d): return
	var up := global_transform.translated(Vector3(0, .38, 0)); if test_move(global_transform, Vector3(0, .38, 0)) or test_move(up, d): return
	var kc := KinematicCollision3D.new(); var t2 := up.translated(d); if test_move(t2, Vector3(0, -.40, 0), kc) and kc.get_normal().y > .7: global_position.y += .38 + kc.get_travel().y + .01
func _look() -> void:
	ray.position.y = eye - duck * .55; ray.rotation.x = -pitch; ray.force_raycast_update(); var f: Object = null; if ray.is_colliding(): f = ray.get_collider()
	if f and not f.has_meta("act"): f = null
	focus = f; var s := ""; if f: s = "[E]  " + str(f.get_meta("txt")) 
	else:
		var v := near_veh()
		if v: s = "[F]  %s" % v.label()
		elif G.main.theft: s = G.main.theft.label()
	G.ui.set_focus(s)
func _process(dt: float) -> void:
	shake = maxf(0, shake - dt * 1.6)
	if mode != "walk" or not hum or not hum.ready_: return
	var t := get_global_transform_interpolated(); bob += spd * dt * 1.9; var b := minf(spd / 4.0, 1.0); var h := eye - duck * .55; var yb := t.basis.get_euler().y
	var y := rotation.y if true else yb; var o := Basis(Vector3.UP, y); var hd := Vector3(sin(bob) * .018 * b, h + absf(cos(bob)) * -.035 * b, .13 + duck * .12)
	cam.global_position = t.origin + o * hd; cam.global_basis = o * Basis(Vector3.UP, PI) * Basis(Vector3.RIGHT, pitch); cam.fov = lerpf(cam.fov, 76.0 + b * 4.0 + fov_add, minf(1, dt * 6)); if shake > 0: cam.rotate_object_local(Vector3.RIGHT, sin(Time.get_ticks_msec() * .06) * shake * .05); cam.rotate_object_local(Vector3.BACK, cos(Time.get_ticks_msec() * .05) * shake * .05)
	if third: cam.global_position += cam.global_basis * Vector3(.35, .1, 2.6)
	_haltung(dt)
	if is_instance_valid(G.main.street): G.main.street.arms(hum, t.origin + o * hd, o * Basis(Vector3.UP, PI) * Basis(Vector3.RIGHT, pitch))
