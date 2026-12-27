extends Node
var out := ""
var n := 0
func shot() -> void:
	await get_tree().create_timer(.4).timeout; await RenderingServer.frame_post_draw
	n += 1; get_viewport().get_texture().get_image().save_jpg(out + "_%d.jpg" % n, .88)
func _ready() -> void:
	for a in OS.get_cmdline_user_args(): if a.begins_with("--out="): out = a.substr(6)
	var m := G.main; await get_tree().process_frame; G.new_game(Looks.cast("Simon"), 9); await m._begin(false); G.ui.close()
	G.ui.phone("Status"); await shot(); G.ui.phone("Cheats"); await shot(); G.ui.settings(G.ui.pause); await shot(); G.ui.phone("Fahrzeuge"); await shot()
	G.playing = false; OS.kill(OS.get_process_id())
