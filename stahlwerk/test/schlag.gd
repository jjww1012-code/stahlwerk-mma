extends Node
## --test=schlag --out= : Schlaege von der Seite in Zeitlupe, danach Kombo-Tempo messen
var o := {}
func _ready() -> void:
	for a in OS.get_cmdline_user_args(): if a.begins_with("--"): var q := a.substr(2).split("="); o[q[0]] = q[1] if q.size() > 1 else "1"
	process_mode = Node.PROCESS_MODE_ALWAYS; _run()
func _run() -> void:
	var m := G.main; await get_tree().process_frame; seed(3); G.new_game(Looks.cast("Simon"), 9); G.S.hour = 12.0; await m._begin(false); G.ui.close(); for k in ["str", "spd", "sta", "tec", "def", "grd"]: G.S[k] = 45
	G.S.moves = Moves.M.keys() + Moves.X.keys(); var f: Dictionary = Looks.rnd(53, "any"); f.name = "Testgegner"
	await m.fight({"name": "T", "nick": "", "look": f, "style": "mma", "lvl": .01, "place": "gym", "kind": "spar", "rounds": 3, "len": 200.0, "purse": 0}); var F: Fight = m.fight_n; F.camo = true; F.pt = 9
	while F.phase != "fight": await get_tree().process_frame
	F.op.ctrl = "ruhe"; await get_tree().create_timer(1.0).timeout; var c := Camera3D.new(); add_child(c); c.fov = 42; var i := 1
	for id in String(o.get("k", "jab,cross,hookL,overhand,elbow,kneeB")).split(","):
		var me := F.me; me.h.rotation.y = 0; F.op.hp = {"head": 100.0, "body": 100.0, "leg": 100.0}; F.op.state = "free"; me.stam = 100; me.state = "free"; me.q.clear()
		var near: bool = Moves.M[id].r < 1.1; var di := .98 if near else 1.22; F.op.global_position = me.global_position + me.fwd() * di; await get_tree().create_timer(.5).timeout
		var mi := (me.global_position + F.op.global_position) * .5; c.global_position = mi + me.global_basis.x * 2.9 + Vector3(0, 1.05, 0); c.look_at(mi + Vector3(0, .92, 0)); var p0 := me.global_position; me.strike(id, false); print(id, " ct ", me.ct, " dauer ", me.dur)
		for u in [.45, 1.0, 1.5]:
			while me.state == "strike" and me.t < me.ct * u: await get_tree().process_frame
			c.make_current(); get_tree().paused = true; await RenderingServer.frame_post_draw; await RenderingServer.frame_post_draw; get_viewport().get_texture().get_image().save_jpg("%s_%02d.jpg" % [o.out, i], .85); i += 1; get_tree().paused = false
		print("   Schritt ", (me.global_position - p0).length()); await get_tree().create_timer(.5).timeout
	# Tempo: Viererkombo
	F.me.hist.clear(); F.op.global_position = F.me.global_position + F.me.fwd() * 1.1; var n0: int = F.me.S.thrown; var t0 := Time.get_ticks_msec(); F.me.strike("jab"); F.me.q = [["cross", false], ["hookL", false], ["cross", false]]
	while F.me.S.thrown < n0 + 4 and Time.get_ticks_msec() - t0 < 6000: await get_tree().process_frame
	print("Viererkombo ", Time.get_ticks_msec() - t0, " ms, geworfen ", F.me.S.thrown - n0); G.playing = false; OS.kill(OS.get_process_id())
