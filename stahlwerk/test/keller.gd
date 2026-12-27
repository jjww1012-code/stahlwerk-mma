extends Node
## --test=keller --out= : zu Fuss durch die Seitentuer und die Treppe hinunter ins Stahlwerk, dann wieder hoch
var o := {}
func _ready() -> void:
	for a in OS.get_cmdline_user_args(): if a.begins_with("--"): var q := a.substr(2).split("="); o[q[0]] = q[1] if q.size() > 1 else "1"
	_run()
var i := 1
func bild() -> void: await RenderingServer.frame_post_draw; get_viewport().get_texture().get_image().save_jpg("%s_%02d.jpg" % [o.out, i], .85); i += 1
func geh(n: Transform3D, ziele: Array) -> void:
	var P := G.player
	for z in ziele:
		var g: Vector3 = n * (z as Vector3); var t0 := Time.get_ticks_msec(); Input.action_press("fwd")
		while Vector2(P.global_position.x - g.x, P.global_position.z - g.z).length() > .3 and Time.get_ticks_msec() - t0 < 9000:
			var d := g - P.global_position; P.rotation.y = atan2(-d.x, -d.z) if o.get("um", "0") == "1" else atan2(d.x, d.z); await get_tree().physics_frame
		Input.action_release("fwd"); await get_tree().create_timer(.3).timeout; print("Ziel ", z, " bin ", n.affine_inverse() * P.global_position)
		await bild()
func _run() -> void:
	var m := G.main; await get_tree().process_frame; seed(3); G.new_game(Looks.cast("Simon"), 9); G.S.hour = 13.0; await m._begin(false); G.ui.close(); Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
	var s: Dictionary = m.sites.cfg.sites.filter(func(x): return x.n == "gymtor")[0]; var n := Sites.frame(s); var P := G.player; m.busy = false
	var st := n * Vector3(-3.4, .4, 5.5); P.global_position = st; await m._ready_world(); P.global_position = st; await get_tree().create_timer(2.0).timeout; var d := n * Vector3(-1.4, 0, 0) - P.global_position; P.rotation.y = atan2(d.x, d.z); await get_tree().create_timer(.5).timeout; await bild()
	if o.has("halle"):
		var g: Dictionary = m.sites.cfg.sites.filter(func(x): return x.n == "gym")[0]; var gn := Sites.frame(g); P.global_position = gn * Vector3(2.5, .1, -1.5); await get_tree().create_timer(1.5).timeout; var c := Camera3D.new(); add_child(c); c.fov = 78; c.make_current()
		for q in [[Vector3(4.6, 1.8, -1.0), Vector3(-7, 1, -12)], [Vector3(-10.8, 1.9, -15), Vector3(2, 1, -3)], [Vector3(4.4, 1.9, -15.2), Vector3(-6, 1, -2)], [Vector3(-10.6, 1.9, -4.5), Vector3(4, 1, -12)]]: c.global_position = gn * q[0]; c.look_at(gn * q[1]); await get_tree().create_timer(.6).timeout; await bild()
		print("innen ", m._indoor(), " fps ", Engine.get_frames_per_second()); G.playing = false; OS.kill(OS.get_process_id())
	if o.has("nah"):
		var mb: ShaderMaterial = G.world.mat_b; print("tor ", mb.get_shader_parameter("tora"), mb.get_shader_parameter("torb"), " n ", n.origin, n.basis.x); var c := Camera3D.new(); add_child(c); c.global_position = n * Vector3(-1.2, 1.5, 4.0); c.look_at(n * Vector3(-1.2, 1.2, 0)); c.make_current(); await get_tree().create_timer(.5).timeout; await bild(); c.global_position = n * Vector3(-1.2, 1.5, 7.5); await get_tree().create_timer(.5).timeout; await bild(); G.playing = false; OS.kill(OS.get_process_id())
	var xm: float = -.7 + 30 * .27 + .75; await geh(n, [Vector3(-1.4, 0, 1.2), Vector3(-1.4, 0, -.95), Vector3(1.5, 0, -.95), Vector3(4.5, 0, -.95), Vector3(xm, 0, -1.0), Vector3(xm, 0, -4.0)])
	print("im Keller ", m._indoor(), " Hoehe ", P.global_position.y); await geh(n, [Vector3(xm, 0, -1.0), Vector3(3.0, 0, -.95), Vector3(-1.4, 0, -.95), Vector3(-1.4, 0, 3.0)]); print("fertig"); G.playing = false; OS.kill(OS.get_process_id())
