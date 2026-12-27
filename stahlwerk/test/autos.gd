extends Node
## --test=autos --out= : Nahaufnahme der Fahrzeuge auf der Strasse
var o := {}
func _ready() -> void:
	for a in OS.get_cmdline_user_args(): if a.begins_with("--"): var q := a.substr(2).split("="); o[q[0]] = q[1] if q.size() > 1 else "1"
	_run()
func _run() -> void:
	var m := G.main; await get_tree().process_frame; G.new_game(Looks.cast("Simon"), 9); G.S.hour = 16.5; await m._begin(false); G.ui.close(); G.player.mode = "off"; G.ui.visible = false
	var c := Vector3(48, 0, -240); G.player.global_position = Vector3(c.x + 9, G.world.height(c.x, c.z) + 1, c.z); await m._ready_world(); var cam := Camera3D.new(); cam.fov = 50; cam.far = 26000; add_child(cam); cam.make_current(); await get_tree().create_timer(2.5).timeout; var i := 1; var x := 0.0
	for k in ["sedan", "hatch", "van", "car"]:
		var n := VModel.car(k, [Color(.35, .02, .02), Color(.6, .62, .65), Color(.75, .75, .73), Color(.02, .10, .35)][i - 1]); add_child(n); n.position = Vector3(c.x, G.world.height(c.x, c.z) + .02, c.z); n.rotation.y = .95 if i < 4 else 2.6; cam.position = n.position + Vector3(2.3, 1.15, 4.6); cam.look_at(n.position + Vector3(0, .6, 0))
		await get_tree().create_timer(.6).timeout; await RenderingServer.frame_post_draw; get_viewport().get_texture().get_image().save_jpg("%s_%d.jpg" % [o.out, i], .9); i += 1; n.queue_free()
	G.playing = false; OS.kill(OS.get_process_id())
