extends Node
func _ready() -> void:
	var out := ""; var L := []
	for a in OS.get_cmdline_user_args(): if a.begins_with("--out="): out = a.substr(6)
	elif not a.begins_with("--"): L.append(a)
	var m := G.main; await get_tree().process_frame; G.new_game(Looks.cast("Simon"), 9); G.S.hour = 12.0; await m._begin(false); G.ui.close(); G.S.q.stage = 2; G.S.member = 9; G.player.mode = "off"; G.player.global_position = m.sites.pos.gym; await m._ready_world(); var n := Sites.frame(m.sites.cfg.sites.filter(func(x): return x.n == "gym")[0]); var i := 1
	for k in L:
		m.train(k, n * ({"bag": Vector3(1.75, 0, -13.6), "bench": Vector3(3.6, 0, -6.2), "squat": Vector3(3.1, 0, -8.8), "curl": Vector3(4, 0, -11), "run": Vector3(-.8, .2, -2.1), "rope": Vector3(.3, 0, -8.4)}[k] as Vector3)); m.trn.auto = true; await get_tree().create_timer(4.2).timeout; await RenderingServer.frame_post_draw; get_viewport().get_texture().get_image().save_jpg("%s_%d.jpg" % [out, i], .85); i += 1; if k == "curl": while is_instance_valid(m.trn): await get_tree().process_frame
		else: m.trn._end()
		await get_tree().create_timer(.3).timeout
	G.playing = false; OS.kill(OS.get_process_id())
