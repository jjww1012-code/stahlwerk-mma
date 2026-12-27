extends Node
## --test=freunde: Spezialschlaege vorfuehren
var o := {}
var i := 1
func _ready() -> void:
	for a in OS.get_cmdline_user_args(): if a.begins_with("--"): var q := a.substr(2).split("="); o[q[0]] = q[1] if q.size() > 1 else "1"
	Street.test = true; DisplayServer.window_set_flag(DisplayServer.WINDOW_FLAG_NO_FOCUS, true); DisplayServer.window_set_flag(DisplayServer.WINDOW_FLAG_MOUSE_PASSTHROUGH, true); _run()
func foto() -> void: await RenderingServer.frame_post_draw; get_viewport().get_texture().get_image().save_jpg("%s_%02d.jpg" % [o.out, i], .85); i += 1
func warte(t: float) -> void: await get_tree().create_timer(t).timeout
func _run() -> void:
	var m := G.main; await get_tree().process_frame; seed(5); G.new_game(Looks.cast("Simon"), 9); G.S.hour = 13.0; await m._begin(false); G.ui.close(); var P := G.player; var F: Freunde
	for ort in [["pedro", Vector3(196, 163.5, 108)], ["leo", Vector3(131, 162, -122)], ["home", m.sites.pos.home], ["gym", m.sites.pos.gym], ["fsh", m.sites.pos.fsh], ["rest", m.sites.pos.rest], ["netto", m.sites.pos.netto]]:
		P.global_position = ort[1]; await m._ready_world(); P.global_position.y = maxf(ort[1].y, G.world.height(ort[1].x, ort[1].z)) + .3; Input.mouse_mode = Input.MOUSE_MODE_VISIBLE; await warte(5); F = m.street.get_children().filter(func(x): return x is Freunde)[0]
		for n in Freunde.L: if Freunde.L[n][0] == ort[0]: print(ort[0], " ", n, " ", "da " + str(F.da[n].global_position.snappedf(.1)) if F.da.has(n) else "FEHLT")
	P.global_position = Vector3(196, 163.5, 108); await m._ready_world(); P.global_position.y = G.world.height(196, 108) + .2; await warte(5); var S: Street = m.street; var basis := P.global_position
	for n in ["Sam", "Luis", "Alex", "Branko"]:
		if not F.da.has(n): continue
		var h: Human = F.da[n].hum; P.global_position = basis; P.rotation.y = .6; P.pitch = 0; G.S.hp = 100.0; await warte(.3); var f = -P.cam.global_basis.z; f.y = 0; S._setz(h, P.global_position + f.normalized() * 3.0); S.duell(h); S.st(h).cd = .2
		await warte(.6); await foto()
		for k in 5: await warte(.35); await foto()
		S.wound(h, "kopf", "head", 200, f, "spez"); await warte(.6); await foto(); print(n, " besiegt: ", G.S.get("spez"), " hp ich ", snappedf(G.S.hp, 1))
	var h2: Human = F.da["Alex"].hum; await warte(16); print("Alex zustand ", S.st(h2).s); S.st(h2).crew = true; S.st(h2).s = "folgt"; P.global_position = basis; await warte(4); print("Abstand Crew ", h2.global_position.distance_to(P.global_position)); await foto()
	var ped: Human = m.traffic.peds.filter(func(x): return x.ready_ and not x.ragdoll)[0]; var ff = -P.cam.global_basis.z; S.st(ped).s = "steht"; S.st(ped).t = 99.0; ped.global_position = P.global_position + ff * 1.3; G.S.sp = "Sam"; await warte(.4); var e := InputEventAction.new(); e.action = "special"; e.pressed = true; Input.parse_input_event(e); await warte(.45); await foto(); await warte(.4); await foto(); print("mein Spezialschlag: hp ", S.st(ped).hp, " ", S.st(ped).s)
	print("fps ", Engine.get_frames_per_second(), " Speicher MB ", int(OS.get_static_memory_usage() / 1e6)); G.playing = false; OS.kill(OS.get_process_id())
