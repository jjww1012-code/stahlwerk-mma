extends Node
## --test=kamera --out= --p=x,y,z,tx,ty,tz;...  freie Kamera mit echten Hoehen (auch unter der Erde)
var o := {}
func _ready() -> void:
	for a in OS.get_cmdline_user_args(): if a.begins_with("--"): var q := a.substr(2).split("="); o[q[0]] = q[1] if q.size() > 1 else "1"
	_run()
func _run() -> void:
	var m := G.main; await get_tree().process_frame; seed(3); G.new_game(Looks.cast("Simon"), 9); G.S.hour = float(o.get("h", "13")); await m._begin(false); G.ui.close(); G.ui.hud.visible = false; var P := G.player; m.busy = true; P.mode = "off"; P.visible = false; var c := Camera3D.new(); c.far = 6000; c.fov = 70; add_child(c); var i := 1
	for s in String(o.p).split(";"):
		var v := s.split(","); var a := Vector3(float(v[0]), float(v[1]), float(v[2])); P.global_position = a; await m._ready_world(); P.global_position = a; c.global_position = a; c.look_at(Vector3(float(v[3]), float(v[4]), float(v[5]))); c.make_current(); await get_tree().create_timer(2.0).timeout
		await RenderingServer.frame_post_draw; get_viewport().get_texture().get_image().save_jpg("%s_%02d.jpg" % [o.out, i], .85); i += 1; var rq := PhysicsRayQueryParameters3D.create(a + Vector3(0, .5, 0), a - Vector3(0, 8, 0), 1); var rr := P.get_world_3d().direct_space_state.intersect_ray(rq); print("  boden ", (a.y - rr.position.y) if rr.size() else "KEINER"); print(s, " fps ", Engine.get_frames_per_second())
	G.playing = false; OS.kill(OS.get_process_id())
