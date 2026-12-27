extends Node
## Dreiecke im Gym nach Knoten, groesste zuerst
func _ready() -> void:
	var m := G.main; await get_tree().process_frame; G.new_game(Looks.cast("Simon"), 9); G.S.hour = 12.0; await m._begin(false); G.ui.close(); var tr := Sites.frame(m.sites.cfg.sites.filter(func(x): return x.n == "gym")[0]); G.player.mode = "off"; G.player.global_position = tr * Vector3(0, .1, -9); await m._ready_world(); await get_tree().create_timer(1).timeout
	var L := []; var p: Vector3 = tr * Vector3(0, 1.7, -9)
	for g in get_tree().root.find_children("*", "GeometryInstance3D", true, false):
		if not g.is_visible_in_tree(): continue
		var me: Mesh = g.mesh if g is MeshInstance3D else g.multimesh.mesh if g is MultiMeshInstance3D and g.multimesh else null
		if not me: continue
		var n := 0; for i in me.get_surface_count(): n += (me.surface_get_array_index_len(i) if me is ArrayMesh else 300) / 3
		var k: int = g.multimesh.instance_count if g is MultiMeshInstance3D else 1; var bb: AABB = g.global_transform * g.get_aabb(); var c := p.clamp(bb.position, bb.end); var d := c.distance_to(p)
		if g.visibility_range_end > 0 and d > g.visibility_range_end: continue
		if d < 150: L.append([n * k / 1000, n, k, int(d), str(g.get_path()).right(60)])
	L.sort_custom(func(a, b): return a[0] > b[0]); for i in 14: print(L[i])
	G.playing = false; OS.kill(OS.get_process_id())
