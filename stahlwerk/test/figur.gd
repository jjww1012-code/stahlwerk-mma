extends Node
## --test=figur --out=  : Editor-Ansichten und Stand der Figuren
var o := {}
func _ready() -> void:
	for a in OS.get_cmdline_user_args(): if a.begins_with("--"): var q := a.substr(2).split("="); o[q[0]] = q[1] if q.size() > 1 else "1"
	_run()
func _run() -> void:
	await get_tree().create_timer(1.0).timeout; var L := CanvasLayer.new(); L.layer = 90; add_child(L); var c := Creator.new(); L.add_child(c); var a := Looks.cast("Simon"); c.start(a, func(_x): pass, func(): pass); var i := 1
	for q in [["Vorlage", "", 0], ["Kopf", "", 0], ["Bart", "", 0], ["Körper", "", 0], ["Kampf-Outfit", "", 0], ["Straße", "", 0], ["Körper", "gross", 0], ["Körper", "klein", PI], ["Tattoos", "", 1.45]]:
		if q[1] == "gross": c.A.cm = 206.0; c.A.weight = 1.1; c.A.t["Oberschenkellänge"] = .8; c.shape()
		if q[1] == "klein": c.A.cm = 160.0; c.A.weight = .3; c.A.t["Oberschenkellänge"] = -.8; c.shape()
		c._open(q[0]); if q[2] != 0: c.yaw = q[2]
		await get_tree().create_timer(2.2).timeout; await RenderingServer.frame_post_draw; get_viewport().get_texture().get_image().save_jpg("%s_%d.jpg" % [o.out, i], .88); i += 1
		print(q[0], " Fuss L %.3f R %.3f soll %.3f gy %.3f" % [c.hum.bpos("footL").y, c.hum.bpos("footR").y, c.hum.J[Human.B.idx["footL"]].y, c.hum.gy])
	c._undo(); await get_tree().create_timer(.5).timeout; print("rueckgaengig ", c.A.cm, " schritte ", c.hist.size())
	OS.kill(OS.get_process_id())
