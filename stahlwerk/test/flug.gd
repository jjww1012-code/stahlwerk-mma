extends Node
## --test=flug --out= : Flugzeug, Kabine, Vorfeld
var o := {}
var i := 1
var cam := Camera3D.new()
func shot(t: String) -> void:
	await get_tree().create_timer(.5).timeout; await RenderingServer.frame_post_draw; get_viewport().get_texture().get_image().save_jpg("%s_%d.jpg" % [o.out, i], .88); print("BILD ", i, " ", t, " fps ", Engine.get_frames_per_second()); i += 1
func _ready() -> void:
	for a in OS.get_cmdline_user_args(): if a.begins_with("--"): var q := a.substr(2).split("="); o[q[0]] = q[1] if q.size() > 1 else "1"
	_run()
func _run() -> void:
	var m := G.main; await get_tree().process_frame; G.new_game(Looks.cast("Simon"), 9); G.S.hour = 16.5; await m._begin(false); G.ui.close(); G.player.mode = "off"; G.ui.visible = false
	var kab := Flieger.cabin(); m.add_child(kab); var c = m._sky_clouds(null); m.tcam.make_current(); await get_tree().create_timer(1.5).timeout
	m._cabin(kab, .5); await shot("kabine"); m._cabin(kab, 3.5); await shot("schwenk"); m._cabin(kab, 6.5); await shot("fenster"); kab.queue_free(); c.queue_free()
	G.player.global_position = Vector3(-11006, 126, -2180); await m._ready_world(); await get_tree().create_timer(2.5).timeout; var T: Transform3D = m.sites.get_meta("apron"); add_child(cam); cam.far = 26000; cam.fov = 65; cam.make_current()
	for q in [[Vector3(24, 3, -42), Vector3(0, 2, -66)], [Vector3(8, 2, -46), Vector3(2, 2, -60)], [Vector3(-60, 14, -40), Vector3(10, 0, -70)]]: cam.global_position = T * q[0]; cam.look_at(T * q[1]); await shot("vorfeld")
	G.playing = false; OS.kill(OS.get_process_id())
