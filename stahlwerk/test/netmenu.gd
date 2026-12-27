extends "res://test/real.gd"
func _run() -> void:
	var m := G.main; while not m.world.ready_near: await w(.5)
	await w(1); m._hide(); G.ui.net(m._show); await w(.5); await shot("menue"); Net.start_host(); Net.online = true; Net.code = "3NAHC-VQDP5"; Net.stat = "Dein Raum ist offen. Schick deinen Freunden diesen Code:"; G.ui.net(m._show); await w(.7); await shot("raum"); Net.stop(); G.ui.close()
	m._create(9); await w(3); await shot("editor"); get_tree().quit()
