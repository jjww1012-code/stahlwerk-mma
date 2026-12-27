extends "res://test/real.gd"
## Knopf "Server auf diesem PC starten": starten, Menue, beitreten, beenden. Der Router wird nicht angefasst
func _run() -> void:
	Srv.dir = "user://server_test"; Srv.weg = "--ohne-upnp"; var m := G.main; while not m.world.ready_near: await w(.5)
	await w(1); m._hide(); G.ui.net(m._show); await w(.7); await shot("menue"); print("LAGE vorher ", Srv.lage())
	Srv.start(); var t := 0.0
	while Srv.lage() != "an" and t < 15: await w(.25); t += .25
	print("LAGE ", Srv.lage(), " nach ", t, " s"); await w(9); G.ui.net(m._show); await w(.8); await shot("laeuft")
	print("ROUTER ", str(Srv._l.get("stat", "")).left(60), " | Code da: ", str(Srv._l.get("code", "")) != "")
	Net.join(str(Srv._l.get("code", ""))); await w(5); print("VERBUNDEN ", Net.on, " am Server ", Net.srv, " Leute ", Srv._lies().get("leute")); G.ui.net(m._show); await w(.8); await shot("drin")
	Srv.beenden(); t = 0.0
	while Srv.lage() != "aus" and t < 12: await w(.25); t += .25
	print("BEENDET ", Srv.lage(), " nach ", t, " s"); await w(3); print("Verbindung noch da: ", Net.on); get_tree().quit()
