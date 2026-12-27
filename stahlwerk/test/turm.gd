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
	await see("strasse", Vector3(-600, 2, -330), Vector3(-900, 8, -450)); await see("weg", Vector3(-2500, 3, 60), Vector3(-3035, 60, 280)); await see("ring", Vector3(-2925, 5, 390), Vector3(-2960, 12, 340))
	G.player.global_position = m.sites.pos.eiffel; await m._ready_world(); print("TURM ", m.sites.pos.eiffel, " boden ", G.world.height(m.sites.pos.eiffel.x, m.sites.pos.eiffel.z)); m.fight({"name": "Jean Moreau", "nick": "", "look": Looks.rnd(61, "any"), "style": "mma", "lvl": 30.0, "place": "eiffel", "kind": "custom", "rounds": 3, "len": 40.0, "purse": 0}); await w(9); await shot("kampf")
	G.playing = false; OS.kill(OS.get_process_id())
