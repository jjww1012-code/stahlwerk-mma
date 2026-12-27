extends Node3D
func _ready() -> void:
	var out := OS.get_cmdline_user_args()[0]; var s := Sky2.new(); add_child(s); s.set_time(10); var b := MB.new(); b.box(Vector3(0, -.05, 0), Vector3(60, .1, 60), Color(.32, .32, .33), "std"); add_child(b.node()); var cam := Camera3D.new(); add_child(cam); cam.fov = 40; cam.near = .05; cam.make_current()
	var L := [VModel.car("car", Color(.62, .015, .012)), VModel.bike(Color(.02, .10, .55)), VModel.scooter(Color(.35, .62, .55)), VModel.car("hatch", Color(.7, .7, .72), false), VModel.car("sedan", Color(.05, .07, .1), false), VModel.car("van", Color(.85, .85, .83), false)]
	for i in L.size(): add_child(L[i]); L[i].position = Vector3([0, 3.0, 4.4, -3.2, -6, -9][i], 0, [0, .3, .3, -2, -3, -4][i])
	var hu := Human.new(); L[1].add_child(hu); hu.setup(Looks.cast("Simon"), {}, false); hu.play("ride"); hu.position = Vector3(0, 0, -.38); var hs := Human.new(); L[2].add_child(hs); hs.setup(Looks.cast("Pedro"), {}, false); hs.play("scooter"); hs.position = Vector3(0, 0, -.4)
	var bu := MeshInstance3D.new(); bu.mesh = VModel.bus(); add_child(bu); bu.position = Vector3(2, 0, -9); bu.rotation.y = .9; var i := 1
	for c in [[Vector3(4.0, 1.5, 4.6), Vector3(0, .55, 0)], [Vector3(-3.6, 1.6, -5.2), Vector3(0, .6, 0)], [Vector3(5.6, 1.2, 3.0), Vector3(3.6, .65, .2)], [Vector3(-6, 2.6, 8), Vector3(-4, .8, -3)], [Vector3(.40, 1.02, -.12), Vector3(.40, .92, 3)], [Vector3(.2, 1.3, 2.6), Vector3(3.0, .7, .2)]]:
		cam.look_at_from_position(c[0], c[1]); cam.fov = 78 if i == 5 else 40
		for q in 6: await RenderingServer.frame_post_draw
		get_viewport().get_texture().get_image().save_jpg(out + "_%d.jpg" % i, .9); i += 1
	OS.kill(OS.get_process_id())
