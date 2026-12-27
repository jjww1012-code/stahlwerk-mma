extends Node
## --test=chef : UFB-Chef im Festspielhaus ansehen und ansprechen
var out := ""
var n := 0
func w(t: float) -> void: await get_tree().create_timer(t).timeout
func shot(t: String) -> void:
	await RenderingServer.frame_post_draw; n += 1; get_viewport().get_texture().get_image().save_jpg(out + "_%d.jpg" % n, .88); print("BILD ", n, " ", t, " fps ", Engine.get_frames_per_second())
func find(x: Node, nm: String) -> Node3D:
	if x is Npc and "Leon" in str(x.get("who")) + str(x.get("nm")) + str(x.name) + str(x.get("title")): return x
	for c in x.get_children():
		var r := find(c, nm)
		if r: return r
	return null
func _ready() -> void:
	for a in OS.get_cmdline_user_args(): if a.begins_with("--out="): out = a.substr(6)
	var m := G.main; await get_tree().process_frame; G.new_game(Looks.cast("Simon"), 9); G.S.hour = 12.0; await m._begin(false); G.ui.close()
	G.player.place(m.sites.pos.fsh, 0); G.player.mode = "walk"; await m._ready_world(); await w(3)
	var p := find(m, "Leon"); print("CHEF ", p, " ", p.global_position if p else "")
	if p:
		var cam := Camera3D.new(); add_child(cam); cam.fov = 50; cam.global_position = p.global_position + p.global_basis.z * 2.4 + Vector3(0, 1.6, 0); cam.look_at(p.global_position + Vector3(0, 1.3, 0)); cam.make_current(); await w(1.5); await shot("chef")
	for r in [0, 5]:
		G.S.rank = r; Story.talk("Leon"); await w(.8); await shot("gespraech rang %d" % r); G.ui.close(); await w(.3)
	OS.kill(OS.get_process_id())
