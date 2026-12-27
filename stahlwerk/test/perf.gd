extends Node
## misst GPU-/CPU-Zeit je Gruppe (ausblenden, Differenz). Argumente: ort:x,y,z,yaw
func ms(n := 14) -> Array:
	var v := get_viewport().get_viewport_rid(); var g := []; var c := []
	for i in 4: await get_tree().process_frame
	for i in n: await get_tree().process_frame; g.append(RenderingServer.viewport_get_measured_render_time_gpu(v)); c.append(RenderingServer.viewport_get_measured_render_time_cpu(v) + RenderingServer.get_frame_setup_time_cpu())
	g.sort(); c.sort(); return [g[n / 2], c[n / 2], Performance.get_monitor(Performance.RENDER_TOTAL_PRIMITIVES_IN_FRAME) / 1e6, Performance.get_monitor(Performance.RENDER_TOTAL_DRAW_CALLS_IN_FRAME), Performance.get_monitor(Performance.TIME_PROCESS) * 1000, Performance.get_monitor(Performance.TIME_PHYSICS_PROCESS) * 1000]
func show_(n: String, a: Array, b := []) -> void: print("%-34s gpu %5.1f cpu %5.1f prim %5.2fM draws %5d proc %5.1f phys %4.1f %s" % [n, a[0], a[1], a[2], a[3], a[4], a[5], "" if b.is_empty() else "-> spart gpu %.1f cpu %.1f prim %.2f draws %d" % [b[0] - a[0], b[1] - a[1], b[2] - a[2], b[3] - a[3]]])
func _ready() -> void:
	var m := G.main; await get_tree().process_frame; G.new_game(Looks.cast("Simon"), 9); G.S.hour = 12.0; await m._begin(false); G.ui.close(); G.S.q.stage = 2; G.S.member = 9; G.player.mode = "off"
	RenderingServer.viewport_set_measure_render_time(get_viewport().get_viewport_rid(), true); var full := false
	for a in OS.get_cmdline_user_args():
		if a == "--full": full = true
		if a.begins_with("--") or not a.contains(":"): continue
		var q := a.split(":"); var v := q[1].split_floats(","); var tr := Transform3D(); if q[0] != "w": tr = Sites.frame(m.sites.cfg.sites.filter(func(x): return x.n == q[0])[0])
		var p: Vector3 = tr * Vector3(v[0], v[1], v[2]); G.player.global_position = p - Vector3(0, 1.6, 0); await m._ready_world(); m.tcam.global_position = p; m.tcam.global_basis = tr.basis * Basis(Vector3.UP, deg_to_rad(v[3])); m.tcam.make_current(); await get_tree().create_timer(1.5).timeout
		var b := await ms(); print("== ", a, " Fenster ", get_viewport().get_visible_rect().size, " ", DisplayServer.window_get_size()); show_("alles", b); if not full: continue
		for P in [m, m.world, m.sites]: for c in P.get_children(): if c is Node3D and c.visible and c != m.world and c != m.sites and not c is Camera3D: c.visible = false; var e := await ms(8); c.visible = true; if b[2] - e[2] > .08 or b[0] - e[0] > 1.0 or b[1] - e[1] > .6: show_("  ohne %s %s" % [c.name.left(16), c.get_script().get_global_name() if c.get_script() else c.get_class()], e, b)
		m.sky.sun.shadow_enabled = false; show_("  ohne Sonnenschatten", await ms(8), b); m.sky.sun.shadow_enabled = true; m.sky.env.ssao_enabled = false; show_("  ohne SSAO", await ms(8), b); m.sky.env.ssao_enabled = true; m.sky.env.glow_enabled = false; show_("  ohne Glow", await ms(8), b); m.sky.env.glow_enabled = true; var o := get_viewport().scaling_3d_scale; get_viewport().scaling_3d_scale = .5; show_("  Aufloesung .5", await ms(8), b); get_viewport().scaling_3d_scale = o
	G.playing = false; OS.kill(OS.get_process_id())
