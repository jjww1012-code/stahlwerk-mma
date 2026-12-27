extends Node
func _ready() -> void:
	var out := ""; for a in OS.get_cmdline_user_args(): if a.begins_with("--out="): out = a.substr(6)
	var m := G.main; await get_tree().process_frame; seed(5); G.new_game(Looks.cast("Simon"), 9); G.S.hour = 11.0; await m._begin(false); G.ui.close(); var P := G.player; var p := Vector3(214, 0, 112); p.y = m.world.height(p.x, p.z) + .3; P.place(p, 0); await m._ready_world(); await get_tree().create_timer(2).timeout; m.wanted(3); var cam := Camera3D.new(); add_child(cam); cam.fov = 60; cam.far = 20000; var i := 1
	for k in 13:
		await get_tree().create_timer(1.5).timeout
		for u in m.police.units: if is_instance_valid(u): printraw("[d%.0f v%.1f p%d st%.1f] " % [u.global_position.distance_to(P.global_position), u.v, u.get_meta("path").size(), u.get_meta("stuck", 0.0)])
		print("")
		if k % 3 == 2 and m.police.units.size():
			var u: Vehicle = m.police.units[0]; cam.global_position = u.global_transform * Vector3(-2.6, 2.2, -6); cam.look_at(u.global_transform * Vector3(0, .8, 2)); cam.make_current(); await RenderingServer.frame_post_draw; await RenderingServer.frame_post_draw; get_viewport().get_texture().get_image().save_jpg("%s_%d.jpg" % [out, i], .85); i += 1
	for h in m.traffic.peds: if h.ready_ and i < 7: cam.global_position = h.global_position + h.global_basis.z * 3.2 + Vector3(.3, 1.5, 0); cam.look_at(h.global_position + Vector3(0, 1, 0)); await RenderingServer.frame_post_draw; await RenderingServer.frame_post_draw; get_viewport().get_texture().get_image().save_jpg("%s_%d.jpg" % [out, i], .85); i += 1
	G.playing = false; OS.kill(OS.get_process_id())
