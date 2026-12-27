extends Node
## Zeit je Skriptklasse: ruft _process/_physics_process selbst auf und misst. ort:x,y,z,yaw
func _all(n: Node, o: Array) -> void:
	o.append(n)
	for c in n.get_children(true): _all(c, o)
func prims(n: Node) -> int:
	var o := []; _all(n, o); var s := 0
	for c in o:
		if c is MeshInstance3D and c.is_visible_in_tree() and c.mesh is ArrayMesh: for i in c.mesh.get_surface_count(): s += c.mesh.surface_get_array_index_len(i) / 3 if c.mesh.surface_get_array_index_len(i) > 0 else c.mesh.surface_get_array_len(i) / 3
	return s
func _ready() -> void:
	var m := G.main; await get_tree().process_frame; G.new_game(Looks.cast("Simon"), 9); G.S.hour = 12.0; await m._begin(false); G.ui.close(); G.S.q.stage = 2; G.S.member = 9; G.player.mode = "off"; DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_DISABLED)
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--") or not a.contains(":"): continue
		var q := a.split(":"); var v := q[1].split_floats(","); var tr := Transform3D(); if q[0] != "w": tr = Sites.frame(m.sites.cfg.sites.filter(func(x): return x.n == q[0])[0])
		var p: Vector3 = tr * Vector3(v[0], v[1], v[2]); G.player.global_position = p - Vector3(0, 1.6, 0); await m._ready_world(); m.tcam.global_position = p; m.tcam.global_basis = tr.basis * Basis(Vector3.UP, deg_to_rad(v[3])); m.tcam.make_current(); await get_tree().create_timer(3).timeout
		var w0 := Time.get_ticks_usec(); for i in 40: await get_tree().process_frame
		var f0 := (Time.get_ticks_usec() - w0) / 40000.0; var L := []; _all(get_tree().root, L); var P := []; var F := []
		for n in L:
			if n == self or not n.get_script(): continue
			if n.is_processing(): P.append(n); n.set_process(false)
			if n.is_physics_processing(): F.append(n); n.set_physics_process(false)
		var tm := {}; var cnt := {}; var K := 40; var tot := 0
		for i in K:
			await get_tree().process_frame
			for n in P: if is_instance_valid(n): var t := Time.get_ticks_usec(); n._process(.025); var d := Time.get_ticks_usec() - t; var k: String = n.get_script().resource_path.get_file() + " process"; tm[k] = tm.get(k, 0) + d; if i == 0: cnt[k] = cnt.get(k, 0) + 1
			for n in F: if is_instance_valid(n): var t := Time.get_ticks_usec(); n._physics_process(.0166); var d := Time.get_ticks_usec() - t; var k: String = n.get_script().resource_path.get_file() + " physics"; tm[k] = tm.get(k, 0) + d; if i == 0: cnt[k] = cnt.get(k, 0) + 1
		w0 = Time.get_ticks_usec(); for i in 40: await get_tree().process_frame
		var f1 := (Time.get_ticks_usec() - w0) / 40000.0; print("== %s Bild %.1f ms, ohne Skripte %.1f ms, Knoten %d" % [a, f0, f1, L.size()]); var ks := tm.keys(); ks.sort_custom(func(x, y): return tm[x] > tm[y]); for k in ks.slice(0, 12): print("  %-28s x%-3d %6.2f ms" % [k, cnt.get(k, 0), tm[k] / 1000.0 / K])
		var H := L.filter(func(n): return n is Human); var sk := 0; for h in H: if h.is_visible_in_tree(): sk += 1
		print("  Menschen ", H.size(), " sichtbar ", sk, " Dreiecke je Mensch ", prims(H[0]) if H.size() else 0); for n in P: if is_instance_valid(n): n.set_process(true)
		for n in F: if is_instance_valid(n): n.set_physics_process(true)
	G.playing = false; OS.kill(OS.get_process_id())
