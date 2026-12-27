extends Node
var P: Player
var cam := Camera3D.new()
var out := ""
func shot(n: String) -> void:
	await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_jpg(out + n + ".jpg", .85)
func taste() -> void:
	for an in [true, false]:
		var e := InputEventKey.new(); e.keycode = KEY_E; e.physical_keycode = KEY_E; e.pressed = an; Input.parse_input_event(e); await get_tree().create_timer(.2).timeout
func _ready() -> void:
	for a in OS.get_cmdline_user_args(): if a.begins_with("--out="): out = a.substr(6)
	var m := G.main; await get_tree().process_frame; seed(5); G.new_game(Looks.cast("Simon"), 9); G.S.hour = 11.0; await m._begin(false); G.ui.close(); P = G.player; add_child(cam)
	G.S.money = 50.0; P.place(Vector3(1945.4, G.world.height(1945.4, -363.3) + .5, -363.3), 0); await get_tree().create_timer(9).timeout
	var z: Node = G.world.get_node_or_null("Merkurbahn"); print("ZUG ", z != null)
	if z:
		var T: float = OrtBahn.HALT + OrtBahn.FAHRT; OrtBahn.vor += 2.0 * T - fposmod(OrtBahn.jetzt(), 2.0 * T) + 2.0
		await get_tree().create_timer(1).timeout; var w: Node3D = z.wag[0]; P.place(w.global_transform * Vector3(2.35, .4, 0), 0); await get_tree().create_timer(1.5).timeout; P.look_at(Vector3(w.global_position.x, P.global_position.y, w.global_position.z)); P.rotate_y(PI); await get_tree().create_timer(.4).timeout; print("MAUS ", Input.mouse_mode, " FENSTER ", get_window().has_focus()); print("FOKUS ", P.focus); print("ABSTAND ", P.global_position.distance_to(w.global_position)); await shot("_1")
		Input.mouse_mode = Input.MOUSE_MODE_CAPTURED; await taste(); await get_tree().create_timer(1).timeout
		print("EINSTIEG per E: ", P.mode, " fahrt ", z.fahrt, " Geld ", G.S.money)
		if z.fahrt < 0: z._ein(0); print("EINSTIEG direkt: ", P.mode)
		await shot("_2")
		for v: float in [60.0, 125.0, 190.0]: OrtBahn.vor += OrtBahn.HALT + v - fposmod(OrtBahn.jetzt(), 2.0 * T); await get_tree().create_timer(6).timeout; print("FAHRT ", v, " Hoehe ", P.global_position.y); await shot("_%d" % (3 + int(v) / 60))
		await get_tree().create_timer(8).timeout; Input.mouse_mode = Input.MOUSE_MODE_CAPTURED; print("MAUS ", Input.mouse_mode, " halt ", OrtBahn.lage(OrtBahn.jetzt())[2]); await taste(); await get_tree().create_timer(2).timeout
		print("AUSSTIEG ", P.mode, " ", P.global_position, " Boden ", G.world.height(P.global_position.x, P.global_position.z)); await shot("_9")
	G.playing = false; OS.kill(OS.get_process_id())
