extends Node
## --k=bike --at=x,z --fp --wh --shots --every  Tasten: fwd + automatisches Lenken entlang der Strasse
var o := {}
func _ready() -> void:
	for a in OS.get_cmdline_user_args(): if a.begins_with("--"): var q := a.substr(2).split("="); o[q[0]] = q[1] if q.size() > 1 else "1"
	_run()
func _run() -> void:
	var m := G.main; await get_tree().process_frame; seed(4); G.new_game(Looks.cast("Simon"), 9); G.S.hour = float(o.get("h", "12")); var k: String = o.get("k", "car"); G.S.veh[k] = {}; await m._begin(false); G.ui.close(); var at: PackedFloat64Array = o.get("at", "160,40").split_floats(","); var p := Vector3(at[0], 0, at[1]); p.y = m.world.height(p.x, p.z) + 1; G.player.place(p, 0); await m._ready_world(); m.bring(k); await get_tree().create_timer(.6).timeout
	var v: Vehicle = m.vehs[k]; if o.has("fp"): G.cfg.vfp = true
	G.player.enter(v); if o.has("wanted"): m.wanted(int(o.wanted))
	var i := 1; var ev := float(o.get("every", "2")); var tm := 0.0; var tot := 0.0; var P := PackedVector3Array()
	if o.has("to"): var q: PackedFloat64Array = o.to.split_floats(","); P = Roads.path(v.global_position, Vector3(q[0], 0, q[1])); print("weg ", P.size())
	RenderingServer.viewport_set_measure_render_time(get_viewport().get_viewport_rid(), true)
	while i <= int(o.get("shots", "4")):
		await get_tree().physics_frame; var dt := get_physics_process_delta_time(); tm += dt; tot += dt; Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
		if P.size() > 1:
			v.set_meta("path", P); v.set_meta("pt", 99.0); Police.follow(v, dt, P[-1], float(o.get("vm", "30")), false); _k("fwd", v.thr > .5); _k("back", v.brk > .3); _k("left", v.sin_ > .18); _k("right", v.sin_ < -.18)
		else: _k("fwd", true)
		_k("wheelie", o.has("wh") and tot > 1.0)
		if tm > ev: tm = 0; await RenderingServer.frame_post_draw; get_viewport().get_texture().get_image().save_jpg("%s_%d.jpg" % [o.out, i], .85); i += 1; print("%.1f v %.0f km/h y %.1f gnd %s whl %.2f vl %.1f pos %s cars %d peds %d bus %d fps %d proc %.1f phys %.1f prim %d draw %d" % [tot, v.v * 3.6, v.global_position.y - m.world.height(v.global_position.x, v.global_position.z), v.grounded, v.whl, v.vl, v.global_position.round(), m.traffic.cars.size(), m.traffic.peds.size(), m.traffic.buses.size(), Engine.get_frames_per_second(), Performance.get_monitor(Performance.TIME_PROCESS) * 1000, Performance.get_monitor(Performance.TIME_PHYSICS_PROCESS) * 1000, RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_PRIMITIVES_IN_FRAME), RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_DRAW_CALLS_IN_FRAME)])
	G.playing = false; OS.kill(OS.get_process_id())
func _k(a: String, on: bool) -> void:
	if on: Input.action_press(a)
	else: Input.action_release(a)
