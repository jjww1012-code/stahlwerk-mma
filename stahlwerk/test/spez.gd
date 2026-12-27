extends Node
## Fluggeraete, Explosion, Ueberfall, Bergfahrt, Spezialschlag
var out := ""; var n := 0
func shot(t: String) -> void:
	await RenderingServer.frame_post_draw; n += 1; get_viewport().get_texture().get_image().save_jpg(out + "_%d.jpg" % n, .88); print("BILD ", n, " ", t, " fps ", Engine.get_frames_per_second())
func w(t: float) -> void: await get_tree().create_timer(t).timeout
func _ready() -> void:
	for a in OS.get_cmdline_user_args(): if a.begins_with("--out="): out = a.substr(6)
	var m := G.main; await get_tree().process_frame; G.new_game(Looks.cast("Simon"), 9); G.S.hour = 11.0; await m._begin(false); G.ui.close(); var p := G.player
	p.place(Vector3(131, m.world.height(131, -122) + .3, -122), 2.6); await m._ready_world(); await w(1); Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
	var s = m.street; p.place(Vector3(131, m.world.height(131, -122) + .3, -122), 0); await m._ready_world(); await w(1); G.S.energy = 100; G.S.sp = Freunde.SP.keys()[0]; G.S.spez = [G.S.sp]; p.pitch = 0; print("SP ", G.S.sp, " ", Freunde.SP[G.S.sp])
	var h: Human = null; for q in m.traffic.peds: if is_instance_valid(q) and not s.busy(q): h = q; break
	print("FIGUR ", h != null)
	for r in 3:
		s.sp_cd = 0; p.puste = 100; var d: Vector3 = h.global_basis.z; d.y = 0; d = d.normalized(); p.place(h.global_position + d * 1.2, atan2(-d.x, -d.z)); await get_tree().physics_frame
		var e := InputEventAction.new(); e.action = "special"; e.pressed = true; Input.parse_input_event(e); await w(.7); print("SPEZ ", r, " hp ", s.st(h).hp, " zustand ", s.st(h).s); if s.st(h).hp < 100: break
		await w(.6)
	G.playing = false; OS.kill(OS.get_process_id())
