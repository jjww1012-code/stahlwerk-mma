extends Node
var cam := Camera3D.new()
var out := ""
var n := 0
func shot() -> void:
	await RenderingServer.frame_post_draw
	n += 1; get_viewport().get_texture().get_image().save_jpg(out + "_%d.jpg" % n, .88)
func _ready() -> void:
	for a in OS.get_cmdline_user_args(): if a.begins_with("--out="): out = a.substr(6)
	var m := G.main; await get_tree().process_frame; seed(5); G.new_game(Looks.cast("Simon"), 9); G.S.hour = 11.0; G.cfg.day = false; await m._begin(false); G.ui.close(); var P := G.player; add_child(cam); cam.far = 9000
	await get_tree().create_timer(1.5).timeout; var c := {}; var bad := {}; var moved := 0
	for k in G.world.chunks:
		var q = G.world.chunks[k]; if not q.near or q.roads.is_empty(): continue
		var p := Pack.open("%sn_%d_%d.bin" % [G.world.dir, k.x, k.y]); var o := Vector3(k.x * 512.0, 0, k.y * 512.0); var a := p.f32("pr"); var b := Props.clean(a, q.roads, q.h, o)
		for z in [[a, c], [b, bad]]:
			for i in range(0, z[0].size(), 5): var t := int(z[0][i]); if t in [13, 14, 15]: continue
			else: var r := Props._road(Vector2(z[0][i + 1], z[0][i + 3]), q.roads); if r.size() and r.d < r.w - (.7 if t == 2 else 0.0): z[1][t] = z[1].get(t, 0) + 1
		moved += a.size() / 5 - b.size() / 5
	print("AUF DER STRASSE vorher ", c, " nachher ", bad, " weggelassen ", moved)
	cam.make_current(); m.busy = false; P.mode = "off"
	cam.global_position = Vector3(60, G.world.height(60, 0) + 230, 330); cam.look_at(Vector3(40, G.world.height(40, -60), -60)); await get_tree().create_timer(1).timeout; await shot()
	var r := Roads.nearest(Vector3(214, 160, 112), 60); var d: Vector3 = r.dir; cam.global_position = r.pos + Vector3(0, 2.2, 0); cam.look_at(cam.global_position + d * 10); await shot()
	G.S.hour = 1.0; m.sky.set_time(1.0); await get_tree().create_timer(1.5).timeout; await shot(); cam.global_position.y += 25; cam.look_at(cam.global_position + d * 20 - Vector3(0, 8, 0)); await shot()
	P.mode = "walk"; P.cam.make_current(); G.S.hour = 12.0; G.ui.phone("Cheats"); await get_tree().create_timer(.4).timeout; await shot(); G.ui.close(); m.theft.give("bike"); await get_tree().create_timer(1).timeout; print("SPAWN ", m.theft.stolen.size(), " ", m.theft.stolen[-1].kind)
	for v0 in [20.0, 40.0, 60.0]:
		var v := Vehicle.make("car", Color.RED, Vector3(0, 700, 0), 0); m.add_child(v); v.set_physics_process(false); v.ai = func(_u, _d): pass; v.v = v0; v.grounded = true
		var gk := 1.0 + clampf((v0 - 12.0) / 30.0, 0, 1) * .95; print("TEMPO ", int(v0 * 3.6), " km/h: Kurvenradius ", snappedf(v0 * v0 / (v.S.grip * gk * 1.12), 1), " m, vorher ", snappedf(v0 * v0 / (v.S.grip * 1.12), 1), " m"); v.queue_free()
	G.playing = false; OS.kill(OS.get_process_id())
