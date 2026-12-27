extends Node
## Boxsack: starten, beenden auf allen Wegen, danach Bildzeit, Knoten und Speicher vergleichen
func ft(s: String) -> void:
	for i in 10: await get_tree().process_frame
	var w := Time.get_ticks_usec(); var mx := 0; var l := w
	for i in 60: await get_tree().process_frame; var n := Time.get_ticks_usec(); mx = maxi(mx, n - l); l = n
	print("%-30s Bild %5.1f ms max %5.1f | Knoten %d Waisen %d | RAM %d MB VRAM %d MB (Tex %d, Netze %d) | Modus %s busy %s Maus %d" % [s, (l - w) / 60000.0, mx / 1000.0, Performance.get_monitor(Performance.OBJECT_NODE_COUNT), Performance.get_monitor(Performance.OBJECT_ORPHAN_NODE_COUNT), OS.get_static_memory_usage() / 1048576, Performance.get_monitor(Performance.RENDER_VIDEO_MEM_USED) / 1048576, Performance.get_monitor(Performance.RENDER_TEXTURE_MEM_USED) / 1048576, Performance.get_monitor(Performance.RENDER_BUFFER_MEM_USED) / 1048576, G.player.mode, G.main.busy, Input.mouse_mode])
func key(a: String) -> void:
	for d in [true, false]: var e := InputEventAction.new(); e.action = a; e.pressed = d; Input.parse_input_event(e); await get_tree().process_frame
func _ready() -> void:
	var m := G.main; await get_tree().process_frame; G.new_game(Looks.cast("Simon"), 9); G.S.hour = 12.0; await m._begin(false); G.ui.close(); G.S.q.stage = 2; G.S.member = 9; DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_DISABLED)
	var n := Sites.frame(m.sites.cfg.sites.filter(func(x): return x.n == "gym")[0]); var b: Vector3 = n * Vector3(1.75, 0, -13.6); G.player.place(n * Vector3(1.75, .3, -11.5), n.basis.get_euler().y); await m._ready_world(); await get_tree().create_timer(3).timeout; await ft("vorher")
	for i in 3:
		G.S.energy = 100; Story.train("bag", b); await get_tree().create_timer(2.5).timeout; await ft("im Training"); await key("pause"); await get_tree().create_timer(.4).timeout; print("  Fenster offen: ", G.ui.modal != null)
		if i == 0: await key("pause")
		elif i == 1: G.ui.close()
		else: m.trn._leave()
		await get_tree().create_timer(2).timeout; await ft("danach (%s)" % ["ESC", "Schliessen", "Fertig"][i])
	get_viewport().scaling_3d_mode = Viewport.SCALING_3D_MODE_BILINEAR
	for s in [.5, .77, 1.0, 1.41]: get_viewport().scaling_3d_scale = s; await ft("Skala %.2f von 1600x900" % s)
	G.playing = false; OS.kill(OS.get_process_id())
