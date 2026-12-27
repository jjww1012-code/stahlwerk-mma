extends Node3D
func _ready() -> void:
	var out := OS.get_cmdline_user_args()[0]; print(Human.data().bones); print(Human.data().ab); for k in Human.data().clips: var c: Array = Human.data().clips[k]; printraw(k, " n", c[1], " loop", c[2], " c", snappedf(c[3], .01), "; ")
	print(""); var s := Sky2.new(); add_child(s); s.set_time(11); var b := MB.new(); b.box(Vector3(0, -.05, 0), Vector3(40, .1, 40), Color(.5, .5, .5), "mat"); add_child(b.node()); var i := 0; var cam := Camera3D.new(); add_child(cam); cam.position = Vector3(0, 3.4, 9.6); cam.rotation.x = -.25; cam.fov = 60; cam.make_current(); var H := []
	for k in ["down", "mount", "gnpR", "shoot", "getup", "stance", "guard", "jab", "roundR", "frontR", "sideR", "sit", "drive", "ride"]:
		var h := Human.new(); add_child(h); h.position = Vector3(-6 + (i % 7) * 2, 0, -2.6 + (i / 7) * 3.4); h.rotation.y = PI / 2 if i < 5 else .5; h.setup(Looks.rnd(1001 + i % 3), {}, false); var c := Human.contact(k); h.play(k, 0, 0); h.base_t = c if c > 0 else .4; i += 1; H.append(h)
	for q in 8: await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_jpg(out + "_1.jpg", .9); OS.kill(OS.get_process_id())
