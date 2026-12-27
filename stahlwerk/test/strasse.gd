extends Node
## --test=strasse: Passanten schlagen, schiessen, anfahren
var o := {}
var i := 1
func _ready() -> void:
	for a in OS.get_cmdline_user_args(): if a.begins_with("--"): var q := a.substr(2).split("="); o[q[0]] = q[1] if q.size() > 1 else "1"
	Street.test = true; DisplayServer.window_set_flag(DisplayServer.WINDOW_FLAG_NO_FOCUS, true); DisplayServer.window_set_flag(DisplayServer.WINDOW_FLAG_MOUSE_PASSTHROUGH, true); _run()
func foto() -> void: await RenderingServer.frame_post_draw; get_viewport().get_texture().get_image().save_jpg("%s_%02d.jpg" % [o.out, i], .85); i += 1
func warte(t: float) -> void: await get_tree().create_timer(t).timeout
func _run() -> void:
	var m := G.main; await get_tree().process_frame; seed(5); G.new_game(Looks.cast("Simon"), 9); G.S.hour = 13.0; await m._begin(false); G.ui.close(); var P := G.player
	P.global_position = Vector3(196, 163.5, 108); await m._ready_world(); P.global_position.y = G.world.height(196, 108) + .2; Input.mouse_mode = Input.MOUSE_MODE_VISIBLE; await warte(6)
	var S: Street = m.street; print("Passanten ", m.traffic.peds.size(), " npc ", get_tree().get_nodes_in_group("npc").size(), " maus ", Input.mouse_mode == Input.MOUSE_MODE_CAPTURED, " on ", S._on())
	var los := func(a: String, an: bool) -> void: var e := InputEventAction.new(); e.action = a; e.pressed = an; Input.parse_input_event(e)
	var basis := P.global_position
	for w in ["faust", "bat", "pistole", "flinte", "gewehr"]:
		if w == "faust": S.equip(w)
		else: S.give(w)
		var peds: Array = m.traffic.peds.filter(func(x): return is_instance_valid(x) and x.ready_ and not S.busy(x) and not x.ragdoll and not S.V.has(x.get_instance_id())); if peds.is_empty(): print("keine Passanten"); break
		var h: Human = peds[0]; var ab: float = {"faust": .95, "bat": 1.35}.get(w, 2.6); P.global_position = basis; P.velocity = Vector3.ZERO; P.rotation.y = 0.6; P.pitch = 0; await warte(.3)
		var f := Vector3(sin(P.rotation.y), 0, cos(P.rotation.y)); if (-P.cam.global_basis.z).dot(f) < 0: f = -f
		S.st(h).s = "steht"; S.st(h).t = 99.0; h.global_position = P.global_position + f * ab; h.global_rotation = Vector3(0, atan2(-f.x, -f.z), 0); h.play("idle"); await warte(.4)
		for z in (4 if w == "faust" else 2):
			if not is_instance_valid(h): break
			var c := h.bpos("head" if w == "faust" else "chest"); var d: Vector3 = c - P.cam.global_position; P.pitch = atan2(d.y, Vector2(d.x, d.z).length()); await warte(.05); if z == 0: await foto()
			S.cd = 0; var a: String = "hitR" if w == "faust" and z % 2 else "hitL"; los.call(a, true); await warte(.10 if S.W[w].has("mag") else .2); los.call(a, false); await foto()
			await warte(.35); var v: Dictionary = S.V.get(h.get_instance_id(), {}); print(w, " ", z, " hp ", v.get("hp"), " zustand ", v.get("s"), " rag ", h.ragdoll, " mut ", v.get("mut"), " wunden ", v.get("wund", []).size()); await foto()
		await warte(1.2); if is_instance_valid(h): var zz = h.bpos("chest") - P.cam.global_position; P.pitch = atan2(zz.y, Vector2(zz.x, zz.z).length()); P.look_at(Vector3(h.bpos("chest").x, P.global_position.y, h.bpos("chest").z)); if (-P.cam.global_basis.z).dot(zz) < 0: P.rotation.y += PI
		await warte(.2); await foto()
	await warte(5); for k in S.V: print("nach 5s ", S.V[k].s, " hp ", S.V[k].hp, " tot ", S.V[k].tot)
	print("Sterne ", m.police.stars, " hp Spieler ", G.S.hp, " fps ", Engine.get_frames_per_second()); G.playing = false; OS.kill(OS.get_process_id())
