extends "res://test/real.gd"
## echter Einkauf: durch die Tuer laufen, an Regale schauen, E druecken, bezahlen
var fr: Transform3D
var ok := 0
var bad: Array = []
func go(x: float, z: float) -> void:
	var p := G.player; var t := fr * Vector3(x, 0, z); var c := 0.0; key(KEY_W, true)
	while Vector2(p.global_position.x - t.x, p.global_position.z - t.z).length() > .35 and c < 12.0:
		var d := t - p.global_position; p.rotation.y = atan2(d.x, d.z); await get_tree().physics_frame; c += get_physics_process_delta_time()
	key(KEY_W, false); var l := fr.affine_inverse() * p.global_position
	if c >= 12.0: bad.append("haengt bei (%.1f, %.1f) auf dem Weg zu (%.1f, %.1f)" % [l.x, l.z, x, z])
	else: ok += 1
func look(x: float, y: float, z: float) -> String:
	var p := G.player; var t := fr * Vector3(x, y, z); var d := t - (p.global_position + Vector3(0, p.eye, 0)); p.rotation.y = atan2(d.x, d.z); p.pitch = atan2(d.y, Vector2(d.x, d.z).length()); await w(.3)
	return str(p.focus.get_meta("txt")) if is_instance_valid(p.focus) and p.focus.has_meta("txt") else "-"
func _run() -> void:
	var m := G.main; while not m.world.ready_near: await w(.5)
	G.new_game(Looks.cast("Simon"), 9); G.S.hour = 14.0; await m._begin(false); G.ui.close(); G.S.q.stage = 2; await w(1)
	fr = Sites.frame(m.sites.cfg.sites.filter(func(q): return q.n == "netto")[0]); G.player.place(fr * Vector3(13, .3, 3.0), 0); await w(3); Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
	await go(13, -1.0); await shot("tuer"); await go(13.2, -7.6); print("BLICK Getraenke ", await look(11.7, 1.0, -8.2)); await tap(KEY_E); await w(.4); await shot("regal")
	await click("Wasser")
	print("KORB ", Story.basket); G.ui.close(); await w(.3); Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
	await go(13.2, -13.2); await go(9.6, -13.3); print("BLICK Kuehl ", await look(9.6, 1.2, -14.6)); await shot("kuehlwand")
	for x: float in [-14.0]: await go(x, -13.0); await go(x, -5.4); print("GANG ", x, " ", await look(x - 1.6, 1.1, -7.5)); await go(x, -13.0)
	await go(-17.4, -13.0); await go(-17.4, -9.0); print("BLICK Brot ", await look(-19.2, 1.1, -9)); await shot("brot")
	await go(-17.4, -5.4); await go(-14.0, -5.4); print("BLICK Obst ", await look(-14.4, .8, -3.7)); await tap(KEY_E); await w(.4)
	await click("Banane")
	G.ui.close(); await w(.3); Input.mouse_mode = Input.MOUSE_MODE_CAPTURED; await go(4.0, -5.6); print("BLICK Kasse ", await look(5.2, 1.0, -3.6)); var g0: float = G.S.money; await tap(KEY_E); await w(.4); await shot("kasse"); await click("Bezahlen"); await w(.4)
	print("GELD ", g0, " -> ", G.S.money, " TASCHE ", G.S.inv, " KORB ", Story.basket); Story.basket = {"Apfel": 1}; Input.mouse_mode = Input.MOUSE_MODE_CAPTURED; G.ui.close(); G.player.place(fr * Vector3(13, .2, 12), 0); await w(1.5); print("DIEB draussen: Korb ", Story.basket, " Sterne ", m.police.stars if "police" in m else "?"); print("WEGE ok ", ok, " Probleme ", bad); get_tree().quit()
