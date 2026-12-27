extends Node3D
## hum.tscn -- out
func _ready() -> void:
	var out := OS.get_cmdline_user_args()[0]; var e := Sky2.new(); add_child(e); e.set_time(11.0); e.env.fog_enabled = false; var fl := MeshInstance3D.new(); fl.mesh = PlaneMesh.new(); fl.mesh.size = Vector2(30, 30); add_child(fl)
	var c := Camera3D.new(); c.fov = 32; add_child(c); c.make_current(); var t0 := Time.get_ticks_msec()
	var L := [ {}, {"muscle": 1.0, "weight": .75, "cm": 188.0, "hlen": .15, "beard": {"stub": .8, "chin": .5, "jaw": .4, "mus": .5, "side": .4, "dens": .95}, "tat": [{"i": 2, "z": "Brust"}, {"i": 0, "z": "Oberarm links", "n": 2}, {"i": 6, "z": "Unterarm rechts"}, {"i": 9, "z": "Bauch", "s": .8}], "bodyhair": .7},
		{"muscle": .45, "weight": .95, "cm": 174.0, "eth": [0.0, 1.0, 0.0], "skin": "young_african_male", "hlen": .0, "buzz": 1.0, "pat": 2, "shorts2": [.9, .7, .1]}, {"eth": [0.0, 0.0, 1.0], "skin": "young_asian_male", "hair": "short02", "cm": 170.0, "pat": 4}, {"outfit": "male_casualsuit03", "hair": "short01", "hairc": [.35, .2, .08], "eye": "blue_eye", "skin": "young_caucasian_male2"}, {"sex": 1.0, "outfit": "female_sportsuit01", "hair": "ponytail01", "skin": "young_caucasian_female", "cm": 168.0, "muscle": .5, "shoes": "shoes03"} ]
	var hs := []; var cl := ["guard", "stance", "idle", "jab", "walk", "idle"]
	for i in L.size(): var h := Human.new(); add_child(h); h.position.x = (i - 2.5) * -1.0; h.setup(L[i], {"expr": i == 0}, false); hs.append(h); h.set_process(false); h.play(cl[i], 1, 0); h.fade = 1; h.base_t = .233; h.pose(0.0)
	print("build ms ", (Time.get_ticks_msec() - t0) / 6.0)
	c.position = Vector3(0, 1.1, 8.6); c.look_at(Vector3(0, .92, 0)); await _snap(out + "_1.jpg")
	c.fov = 14; for k in 2: var p: Vector3 = hs[k].bpos("head") + Vector3(0, .08, 0); c.position = p + Vector3(.5, .05, 2.2); c.look_at(p); await _snap(out + "_%d.jpg" % (k + 2))
	var p: Vector3 = hs[1].position + Vector3(0, 1.3, 0); c.fov = 26; c.position = p + Vector3(-.5, .1, 2.8); c.look_at(p); await _snap(out + "_4.jpg"); get_tree().quit()
func _snap(f: String) -> void:
	for i in 6: await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_jpg(f, .88)
