extends Node
## Beitritt ueber den Treffpunkt ohne Fenster: --code=XXXXX-XXXXX | --liste   [--nur=stun|v6|lan]
var fight_n = null
var trn = null
var busy := false
var world = null
func _ready() -> void:
	var o := {}; for a in OS.get_cmdline_user_args(): if "=" in a: o[a.get_slice("=", 0).substr(2)] = a.substr(a.find("=") + 1)
	G.toast.connect(func(t): print("MELDUNG ", t)); Net.setup(self); await get_tree().create_timer(.3).timeout
	var c := str(o.get("code", "")); var t0 := Time.get_ticks_msec()
	if c == "":
		Net.search(func(n, ip): print("WLAN ", n))
		while Time.get_ticks_msec() - t0 < 20000 and Net.offene().is_empty(): await get_tree().process_frame
		print("LISTE nach ", Time.get_ticks_msec() - t0, " ms: ", Net.offene().map(func(q): return [q.n, q.p, q.m])); if Net.offene().is_empty(): get_tree().quit(); return
		c = Net.offene()[0].c
	t0 = Time.get_ticks_msec(); Net.join(c); var gez := false
	while not Net.on and Time.get_ticks_msec() - t0 < 45000:
		await get_tree().process_frame
		if not Net._jn.is_empty() and Net._jn.k >= 0 and not gez:
			gez = true; print("WEGE ", Net._jn.wo.map(func(z): return ("v6" if ":" in z[0] else "lan" if Raum.near_ip(z[0]) else "aussen") + " " + str(z[1])))
			if o.has("nur"):
				var w: Array = Net._jn.wo.filter(func(z): return (":" in z[0]) == (o.nur == "v6") and Raum.near_ip(z[0]) == (o.nur == "lan")); print("nur ", o.nur, " ", w.size())
				if w.size(): Net._jn.wo = w; Net._jn.k = 0; Net._versuch()
		if not gez and Net._jn.is_empty(): break
	print("VERBUNDEN ", Net.on, " am Server ", Net.srv, " nach ", Time.get_ticks_msec() - t0, " ms"); await get_tree().create_timer(2.5).timeout
	print("noch da ", Net.on, " Server erkannt ", Net.srv); Net.stop(); get_tree().quit()
