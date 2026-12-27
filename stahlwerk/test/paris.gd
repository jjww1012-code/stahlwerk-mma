extends Node
## Flug nach Paris, Wahrzeichen, Kampf in der Pyramide, Rueckflug, Speicherstand
var out := ""
var n := 0
var cam: Camera3D
func shot(t: String) -> void:
	await RenderingServer.frame_post_draw; n += 1; get_viewport().get_texture().get_image().save_jpg(out + "_%d.jpg" % n, .88); print("BILD ", n, " ", t, " fps ", Engine.get_frames_per_second(), " region ", G.world.region)
func w(t: float) -> void: await get_tree().create_timer(t).timeout
func see(t: String, p: Vector3, to: Vector3) -> void:
	G.player.global_position = Vector3(p.x, G.world.height(p.x, p.z) + .3, p.z) + (p - to).normalized() * Vector3(4, 0, 4); G.player.mode = "off"; await G.main._ready_world(); cam.global_position = p + Vector3(0, G.world.height(p.x, p.z), 0); cam.look_at(to + Vector3(0, G.world.height(to.x, to.z), 0)); cam.make_current(); await w(1.0); await shot(t)
func _ready() -> void:
	var o := {}
	for a in OS.get_cmdline_user_args(): if a.begins_with("--"): var q := a.substr(2).split("="); o[q[0]] = q[1] if q.size() > 1 else "1"
	out = o.get("out", ""); var m := G.main; await get_tree().process_frame; G.new_game(Looks.cast("Simon"), 9); G.S.hour = 11.0; await m._begin(false); G.ui.close(); var home := G.player.global_position
	m.fly("paris"); await w(2.5); await shot("flug bb"); var t := 0.0
	while m.world.region != "paris" and t < 20: await w(.1); t += .1
	while not m.tcam.current and t < 40: await w(.1); t += .1
	while G.ui.blk.color.a > .1 and t < 40: await w(.1); t += .1
	await w(1.5); await shot("flug paris")
	while m.busy and t < 60: await w(.1); t += .1
	await w(1.0); print("ANKUNFT ", G.player.global_position, " mode ", G.player.mode, " boden ", G.world.height(G.player.global_position.x, G.player.global_position.z), " pos gespeichert ", G.S.pos, " heim ", home); await shot("ankunft")
	print("LISTE ", Story.here("paris"), " ", Story.here("fsh")); cam = Camera3D.new(); cam.far = 26000; cam.fov = 70; add_child(cam)
	if not o.has("kampf"):
		if not o.has("str"): await see("hof", Vector3(-62, 7, 22), Vector3(0, 6, 0)); await see("bogen", Vector3(-262, 2, -80), Vector3(-215, 7, -82)); await see("obelisk", Vector3(-1040, 3, -470), Vector3(-1075, 14, -505)); await see("eiffel", Vector3(-2860, 6, 150), Vector3(-3035, 110, 280)); await see("seine", Vector3(-300, 45, 260), Vector3(-900, 0, 0))
		else:
			for q in [Vector3(-300, 34, -300), Vector3(330, 34, -200), Vector3(-250, 34, 400)]:
				G.player.global_position = q; G.player.mode = "off"; await m._ready_world(); Roads.refresh(); var r := Roads.nearest(q, 90); print("STRASSE ", r.get("pos"), " ", r.get("dir")); if r.size(): var a: Vector3 = r.pos; var e: Vector3 = a + r.dir * 40; await see("strasse", Vector3(a.x, 1.8, a.z), Vector3(e.x, 4, e.z))
			G.player.global_position.y += .3; G.player.mode = "walk"; G.player.cam.make_current(); await w(1); m.theft.give("bike"); await w(3); await shot("motorrad")
		print("VERKEHR ", m.traffic.cars.size() if "cars" in m.traffic else -1, " peds ", m.traffic.peds.size())
	else:
		G.player.place(m.sites.pos.paris, 0); G.player.mode = "walk"; await m._ready_world(); m.fight({"name": "Jean", "nick": "", "look": Looks.rnd(61, "any"), "style": "mma", "lvl": 40.0, "place": "paris", "kind": "custom", "rounds": 3, "len": 40.0, "purse": 0}); await w(4.0); var F: Fight = m.fight_n; F.auto = true; await shot("kampf"); await w(4); await shot("kampf 2"); await w(4); await shot("kampf 3")
		F.finish(F.me, "K.o."); t = 0.0
		while is_instance_valid(m.fight_n) and t < 14: await w(.5); t += .5; G.ui.close() if t > 8 else null; if t > 9 and is_instance_valid(m.fight_n) and G.ui.done.is_valid(): G.ui.done.call()
		print("KAMPF WEG ", not is_instance_valid(m.fight_n), " mode ", G.player.mode); G.ui.close(); G.player.mode = "walk"; m.busy = false
		if is_instance_valid(m.fight_n): m.fight_n.queue_free(); m.fight_n = null
	G.player.mode = "walk"; m.fly("bb"); t = 0.0; await w(1)
	while m.busy and t < 40: await w(.1); t += .1
	await w(1.0); await shot("zurueck"); print("ZURUECK ", G.player.global_position, " ", G.world.region, " mode ", G.player.mode, " fahrzeuge ", m.vehs.keys()); G.playing = false; OS.kill(OS.get_process_id())
