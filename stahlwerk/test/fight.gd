extends Node
## --test=fight --out= --place=gym|fsh --lv=60 --style=kick --shots=n --every=s --fp
var o := {}
func _ready() -> void:
	for a in OS.get_cmdline_user_args(): if a.begins_with("--"): var q := a.substr(2).split("="); o[q[0]] = q[1] if q.size() > 1 else "1"
	_run()
func _run() -> void:
	var m := G.main; await get_tree().process_frame; seed(int(o.get("seed", "3"))); G.new_game(Looks.cast("Simon"), 9); G.S.hour = 12.0; await m._begin(false); G.ui.close(); for k in ["str", "spd", "sta", "tec", "def", "grd"]: G.S[k] = 45
	G.S.moves = Moves.M.keys() + Moves.X.keys(); var f: Dictionary = Looks.rnd(int(o.get("seed", "3")) + 50, "any"); f.name = "Testgegner"
	await m.fight({"name": "T", "nick": "", "look": f, "style": o.get("style", "mma"), "lvl": float(o.get("lv", "45")), "place": o.get("place", "gym"), "kind": "custom", "rounds": 3, "len": float(o.get("len", "40")), "purse": 0}); var F: Fight = m.fight_n; F.auto = not o.has("fp")
	RenderingServer.viewport_set_measure_render_time(get_viewport().get_viewport_rid(), true); var i := 1; var ev := float(o.get("every", "3")); var t0 := Time.get_ticks_msec()
	if o.has("fp"): F.me.ctrl = "me"
	if o.has("ko"): F.pt = 9; await get_tree().create_timer(2.2).timeout; var dv := F.me.fwd(); F._drop(F.op, dv, o.ko, 2.0, true, F.me)
	while i <= int(o.get("shots", "6")) and is_instance_valid(F):
		await get_tree().create_timer(ev, true, false, true).timeout
		if not is_instance_valid(F): break
		await RenderingServer.frame_post_draw; get_viewport().get_texture().get_image().save_jpg("%s_%d.jpg" % [o.out, i], .85); i += 1; print("%.1f %s r%d me %s %s st%d %s | op %s %s st%d %s fps %d" % [(Time.get_ticks_msec() - t0) / 1000.0, F.phase, F.rnd, F.me.state, F.me.hp.values(), F.me.stam, F.me.k, F.op.state, F.op.hp.values(), F.op.stam, F.op.k, Engine.get_frames_per_second()]); print("   proc %.1f phys %.1f gpu %.1f cpu %.1f prim %d draws %d" % [Performance.get_monitor(Performance.TIME_PROCESS) * 1000, Performance.get_monitor(Performance.TIME_PHYSICS_PROCESS) * 1000, RenderingServer.viewport_get_measured_render_time_gpu(get_viewport().get_viewport_rid()), RenderingServer.viewport_get_measured_render_time_cpu(get_viewport().get_viewport_rid()), RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_PRIMITIVES_IN_FRAME), RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_DRAW_CALLS_IN_FRAME)])
		if o.has("fp") and F.phase == "intro": F.pt = 9
		if o.has("fp") and F.phase == "fight": F.me.strike(["jab", "cross", "hookL", "lowR", "bodyK", "upperR"][i % 6])
	if o.has("sim"): while is_instance_valid(F): await get_tree().process_frame
	G.playing = false; OS.kill(OS.get_process_id())
