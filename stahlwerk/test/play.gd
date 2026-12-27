extends Node
## --test=play --out=pfad --h=stunde  ort:x,y,z,yaw,pitch[,fov] ...  (ort = Site-Name -> lokale Koordinaten, w = Welt mit Hoehe ueber Boden)
var out := ""; var h := 12.0; var L := []; var cam := Camera3D.new()
func _ready() -> void:
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--out="): out = a.substr(6)
		elif a.begins_with("--h="): h = float(a.substr(4))
		elif not a.begins_with("--"): L.append(a)
	add_child(cam); cam.far = 26000; cam.near = .05; _run()
func _run() -> void:
	var m := G.main; await get_tree().process_frame; print("start ", Time.get_ticks_msec()); G.new_game(Looks.cast("Simon"), 9); G.S.hour = h; await m._begin(false); m.ui.hud.visible = false; G.player.mode = "off"; G.player.visible = false; var i := 1; print("welt da ", Time.get_ticks_msec())
	for s in L:
		var q: PackedStringArray = s.split(":"); var a := q[1].split_floats(","); var xf := Transform3D(); if q[0] != "w": xf = Sites.frame(m.sites.cfg.fsh) if q[0] == "fsh" else Sites.frame(m.sites.cfg.sites.filter(func(x): return x.n == q[0])[0])
		var p := xf * Vector3(a[0], a[1], a[2]); G.player.global_position = p; await m._ready_world(); if q[0] == "w": p.y = m.world.height(a[0], a[2]) + a[1]
		G.player.global_position = p; cam.global_transform = Transform3D(xf.basis * Basis.from_euler(Vector3(deg_to_rad(a[4]), deg_to_rad(a[3]), 0)), p); cam.fov = a[5] if a.size() > 5 else 75.0; cam.make_current(); cam.reset_physics_interpolation(); G.S.hour = h; m.sky.set_time(h); if m.sites.arena.has("crowd") and is_instance_valid(m.sites.arena.crowd): m.sites.arena.crowd.visible = true
		for k in 50: await RenderingServer.frame_post_draw
		get_viewport().get_texture().get_image().save_jpg("%s_%d.jpg" % [out, i], .88); print(Time.get_ticks_msec(), " ", s, " fps ", Engine.get_frames_per_second(), " prim ", RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_PRIMITIVES_IN_FRAME), " draws ", RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_DRAW_CALLS_IN_FRAME)); i += 1
	G.playing = false; OS.kill(OS.get_process_id())
