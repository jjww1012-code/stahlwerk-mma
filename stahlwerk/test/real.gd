extends Node
## echter Ablauf ueber Knoepfe, Tasten und Maus
var out := ""; var i := 1
func shot(t: String) -> void:
	await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_jpg("%s_%02d.jpg" % [out, i], .85); i += 1; print("BILD ", i - 1, " ", t, " fps ", Engine.get_frames_per_second())
func w(t: float) -> void: await get_tree().create_timer(t, true, false, true).timeout
func key(k: int, on: bool) -> void:
	var e := InputEventKey.new(); e.physical_keycode = k; e.keycode = k; e.pressed = on; Input.parse_input_event(e)
func tap(k: int) -> void:
	key(k, true); await w(.12); key(k, false); await w(.08)
func mb(b: int) -> void:
	for on in [true, false]:
		var e := InputEventMouseButton.new(); e.button_index = b; e.pressed = on; e.position = Vector2(800, 450); Input.parse_input_event(e); await w(.06)
func all(n: Node, l: Array) -> Array:
	if n is Button and n.is_visible_in_tree(): l.append(n)
	for c in n.get_children(): all(c, l)
	return l
func click(t: String) -> bool:
	for b in all(G.ui, []):
		if t in b.text: print("klick ", b.text); b.pressed.emit(); await w(.5); return true
	print("KNOPF FEHLT ", t, " da: ", all(G.ui, []).map(func(b): return b.text)); return false
func _ready() -> void:
	for a in OS.get_cmdline_user_args(): if a.begins_with("--out="): out = a.substr(6)
	_run()
func _run() -> void:
	var m := G.main; while not m.world.ready_near: await w(.5)
	await w(3); await shot("titel"); await click("Neues Spiel"); await shot("plaetze"); G.ui.close(); m._create(9); await w(2.5); await shot("editor")
	var cs := all(G.ui, []).map(func(b): return b.text); print(cs)
	m.cre.A.name = "Tester"
	for t in ["Fertig", "Los", "Übernehmen", "Spiel starten"]: if cs.any(func(x): return t in x):
			await click(t); break
	var tt := 0.0
	while not G.ui.modal and tt < 40:
		await w(.5)
		tt += .5
	print("dialog nach ", tt); await w(1.5); await shot("start"); await click("Los geht"); Input.mouse_mode = Input.MOUSE_MODE_CAPTURED; await w(.5); var p0 := G.player.global_position; key(KEY_W, true); await w(2); key(KEY_W, false); print("gelaufen ", p0.distance_to(G.player.global_position)); await shot("wohnung")
	await tap(KEY_TAB); await w(.6); await shot("handy"); await tap(KEY_TAB); await w(.3); await tap(KEY_M); await w(.8); await shot("karte"); await tap(KEY_M); await tap(KEY_ESCAPE); await w(.5); await shot("pause"); await click("Weiter")
	print("pos ok, sparring"); G.S.q.stage = 3; Story.sparring(); await w(.5); await shot("sparringliste"); await click("Denis (locker)"); tt = 0.0
	while (not m.fight_n or m.fight_n.phase != "fight") and tt < 40:
		await w(.5)
		tt += .5
	print("kampf nach ", tt); Input.mouse_mode = Input.MOUSE_MODE_CAPTURED; await shot("ring"); var F: Fight = m.fight_n; var t := 0; var hp0 := str(F.op.hp)
	while is_instance_valid(F) and t < 60:
		Input.mouse_mode = Input.MOUSE_MODE_CAPTURED if F.phase == "fight" else Input.mouse_mode
		if F.phase == "fight":
			key(KEY_W, F.me.global_position.distance_to(F.op.global_position) > 1.15); await mb([1, 2, 1, 2][t % 4])
			if t % 5 == 4: await tap(KEY_Q)
			if t % 7 == 6: await tap(KEY_E)
		else: await w(.4)
		await w(.35); t += 1; if t % 12 == 0: await shot("%s r%d op %s me %s" % [F.phase, F.rnd, F.op.hp, F.me.hp])
	key(KEY_W, false); await shot("ende " + (F.phase if is_instance_valid(F) else "weg")); print(all(G.ui, []).map(func(b): return b.text)); G.save(true); print("gespeichert ", G.peek(9).get("look", {}).get("name", "?")); G.playing = false; OS.kill(OS.get_process_id())
