extends Node
var P: Player
var cam := Camera3D.new()
var out := ""
func shot(n: String) -> void:
	await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_jpg(out + n + ".jpg", .85)
func _ready() -> void:
	for a in OS.get_cmdline_user_args(): if a.begins_with("--out="): out = a.substr(6)
	var m := G.main; await get_tree().process_frame; seed(5); G.new_game(Looks.cast("Simon"), 9); G.S.hour = 11.0; await m._begin(false); G.ui.close(); P = G.player; add_child(cam)
	await get_tree().create_timer(3).timeout
	G.S.energy = 40.0; var e0: float = G.S.energy; await get_tree().create_timer(3).timeout; print("ENERGIE ", e0, " -> ", G.S.energy)
	P.puste = 0; await get_tree().create_timer(2).timeout; print("PUSTE nach 2 s ", P.puste, " atem ", P.atem)
	var best = null; var bd := 1e9; var nn := 0
	for k in G.world.chunks:
		var q = G.world.chunks[k]
		if q.near and is_instance_valid(q.nn) and q.nn.has_meta("cars"):
			for a in q.nn.get_meta("cars"):
				nn += 1; var d: float = a.t.origin.distance_to(P.global_position)
				if d < bd: bd = d; best = a
	print("GEPARKT ", nn, " naechstes ", bd)
	if best:
		P.place(best.t * Vector3(1.6, .3, 0), 0); await get_tree().create_timer(1).timeout; print("LABEL ", m.theft.label()); await shot("k1")
		Input.mouse_mode = Input.MOUSE_MODE_CAPTURED; Input.action_press("veh"); await get_tree().create_timer(3.2).timeout; Input.action_release("veh"); print("MODUS ", P.mode, " ", P.veh.kind if P.veh else "-")
		if P.veh: P.veh.fpv = false; Input.action_press("fwd"); await get_tree().create_timer(3).timeout; await shot("k2"); print("TEMPO ", P.veh.v); Input.action_release("fwd"); P.veh.v = 0; P.veh.fpv = true; P.veh.hum.head(false); await get_tree().create_timer(.6).timeout; await shot("k3"); P.veh.v = 0; P.veh.exit()
	await get_tree().create_timer(3).timeout; print("STERNE ", m.police.stars); m.police.stars = 0
	for i in 40: if m.traffic.cars.size(): break
	else: await get_tree().create_timer(.5).timeout
	print("VERKEHR ", m.traffic.cars.size())
	if m.traffic.cars.size():
		var c = m.traffic.cars[0]; c.stop = 9.0; c.v = 0; P.place(c.global_transform * Vector3(1.9, .3, 0), 0); await get_tree().create_timer(.8).timeout; print("LABEL ", m.theft.label()); m.theft.press(); await get_tree().create_timer(1.2).timeout; print("MODUS ", P.mode)
		if P.veh: await shot("k4"); m.police.stars = 2; m.police._bust(); await get_tree().create_timer(.5).timeout; print("NACH FESTNAHME ", P.mode, " Geld ", G.S.money); await shot("k5"); G.ui.close()
	var t0 := Time.get_ticks_msec(); var n0 := Engine.get_process_frames(); await get_tree().create_timer(4).timeout; print("FPS ", (Engine.get_process_frames() - n0) * 1000.0 / (Time.get_ticks_msec() - t0))
	G.playing = false; OS.kill(OS.get_process_id())
