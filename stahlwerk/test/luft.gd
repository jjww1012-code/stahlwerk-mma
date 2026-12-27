extends Node
## Fluggeraete, Explosion, Ueberfall, Bergfahrt, Spezialschlag
var out := ""; var n := 0
func shot(t: String) -> void:
	await RenderingServer.frame_post_draw; n += 1; get_viewport().get_texture().get_image().save_jpg(out + "_%d.jpg" % n, .88); print("BILD ", n, " ", t, " fps ", Engine.get_frames_per_second())
func w(t: float) -> void: await get_tree().create_timer(t).timeout
func _ready() -> void:
	for a in OS.get_cmdline_user_args(): if a.begins_with("--out="): out = a.substr(6)
	var m := G.main; await get_tree().process_frame; G.new_game(Looks.cast("Simon"), 9); G.S.hour = 11.0; await m._begin(false); G.ui.close(); var p := G.player
	p.place(Vector3(131, m.world.height(131, -122) + .3, -122), 2.6); await m._ready_world(); await w(1); Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
	for k in ["heli"]:
		Luft.go(k); Input.action_press("fwd"); Input.action_press("jump"); await w(1.2); Input.action_release("jump"); Input.action_press("left"); await w(1.6); await shot(k); var x: Luft = m.get_children().filter(func(q): return q is Luft)[-1]; print(k, " pos ", x.global_position, " v ", x.vel.length(), " modus ", p.mode)
		Input.action_release("left"); Input.action_release("fwd"); x.fp = true; await w(.4); await shot(k + " innen"); x._zurueck(); await w(2.5); print("zurueck ", p.mode, " ", p.global_position)
	Luft.go("drone"); await w(.8); await shot("drohne"); var d: Luft = m.get_children().filter(func(q): return q is Luft)[-1]; d.pit = -.8; var c0 := 0
	while is_instance_valid(d) and not d.over and c0 < 60: await w(.05); c0 += 1
	await w(.12); p.cam.global_position = d.global_position + Vector3(12, 5, 12) if is_instance_valid(d) else p.cam.global_position; if is_instance_valid(d): p.cam.look_at(d.global_position)
	await w(.1); await shot("explosion"); await w(4); print("NACH DROHNE ", p.mode, " ", p.global_position)
	Luft.schirm(); await w(1.5); await shot("schirm"); print("SCHIRM ", p.mode, " y ", p.global_position.y); for q in m.get_children(): if q is Glider: q.queue_free()
	p.leave(m.sites.pos.netto); await m._ready_world(); await w(1.5); var geld: float = G.S.money; print("ZEUGEN ", Story.zeugen().size()); Story.heimlich = true; var wa: String = G.ITEMS.keys()[0]; Story._greif(wa, "Obst"); print("INV ", G.S.inv, " dialog ", G.ui.modal); G.ui.close()
	G.S.str = 60; Story.ueberfall(); G.ui.close(); for i in 3: Story.kasse(i)
	print("RAUB ", G.S.money - geld, " rest ", Story.raub); G.ui.close(); Story.raub = 0; Story.heimlich = false
	var home: Vector3 = m.sites.pos.home; print("HOME ", home, " VICTORIA ", m.sites.pos.get("victoria"))
	var s = m.street; p.place(Vector3(131, m.world.height(131, -122) + .3, -122), 0); await m._ready_world(); await w(1); G.S.energy = 100
	var h: Human = null; for q in m.traffic.peds: if is_instance_valid(q) and not s.busy(q): h = q; break
	if h: h.global_position = p.global_position + p.global_basis.z * 1.1; h.set_meta("s", h.get_meta("s", 0)); var hp0: float = s.st(h).hp; print("SPEZ methoden ", s.get_method_list().filter(func(q): return q.name.contains("spez")).map(func(q): return q.name)); var e := InputEventAction.new(); e.action = "special"; e.pressed = true; Input.parse_input_event(e)
	if h: for i in 14: await w(.1); if is_instance_valid(h) and i < 5: h.global_position = p.global_position + p.global_basis.z * 1.1
	if h and is_instance_valid(h): print("SPEZ hp ", s.st(h).hp, " zustand ", s.st(h).s)
	G.playing = false; OS.kill(OS.get_process_id())
