class_name GameUI extends CanvasLayer
## HUD, Hinweise, Gespraeche, Listen, Handy, Karte, Pause
var root := Control.new()
var hud := Control.new()
var bars := {}
var focus_l: Label
var money_l: Label
var time_l: Label
var goal_l: Label
var speed_l: Label
var toasts := VBoxContainer.new()
var modal: Control
var mark: Variant = ""
var blk := ColorRect.new()
var mini: MiniMap
var beacon: Label
var star_l: Label
var ptab := "Status"
var _tk := 0.0
func _init() -> void:
	layer = 5; name = "UI"; process_mode = Node.PROCESS_MODE_ALWAYS
func _ready() -> void:
	root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT); root.theme = Kit.theme(); root.mouse_filter = Control.MOUSE_FILTER_IGNORE; add_child(root); hud.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT); hud.mouse_filter = Control.MOUSE_FILTER_IGNORE; root.add_child(hud)
	mini = MiniMap.new(); mini.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_LEFT); mini.position = Vector2(26, -236); mini.size = Vector2(210, 210); hud.add_child(mini); mini.set_anchors_preset(Control.PRESET_BOTTOM_LEFT, true)
	var v := VBoxContainer.new(); v.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_LEFT); v.offset_left = 252; v.offset_top = -156; v.offset_bottom = -28; v.alignment = BoxContainer.ALIGNMENT_END; v.add_theme_constant_override("separation", 4); hud.add_child(v)
	for q in [["puste", "Puste", Color(.85, .87, .9)], ["hp", "Gesundheit", Kit.RED], ["energy", "Energie", Color(.95, .75, .2)], ["food", "Essen", Color(.45, .72, .3)], ["drink", "Trinken", Color(.3, .6, .9)]]:
		var h := HBoxContainer.new(); var l := _sh(Kit.lab(q[1], 14)); l.custom_minimum_size.x = 78; h.add_child(l); var b := Kit.bar(q[2], 130, 8); b.size_flags_vertical = Control.SIZE_SHRINK_CENTER; h.add_child(b); v.add_child(h); bars[q[0]] = b
	var r := VBoxContainer.new(); r.set_anchors_and_offsets_preset(Control.PRESET_TOP_RIGHT); r.offset_left = -330; r.offset_right = -28; r.offset_top = 22; r.add_theme_constant_override("separation", 0); hud.add_child(r)
	money_l = _sh(Kit.lab("", 36, Kit.PAPER, true)); time_l = _sh(Kit.lab("", 18, Kit.PAPER)); star_l = _sh(Kit.lab("", 24, Color(.4, .6, 1), true)); for l in [money_l, time_l, star_l]: l.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT; r.add_child(l)
	goal_l = _sh(Kit.lab("", 19)); goal_l.position = Vector2(28, 24); goal_l.size.x = 620; goal_l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART; hud.add_child(goal_l)
	focus_l = _sh(Kit.lab("", 21)); focus_l.set_anchors_and_offsets_preset(Control.PRESET_CENTER); focus_l.offset_left = -400; focus_l.offset_right = 400; focus_l.offset_top = 70; focus_l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER; hud.add_child(focus_l)
	var dot := Kit.lab("·", 30); dot.set_anchors_and_offsets_preset(Control.PRESET_CENTER); dot.offset_left = -4; dot.offset_top = -22; dot.modulate.a = .7; dot.name = "Dot"; hud.add_child(dot)
	speed_l = _sh(Kit.lab("", 54, Kit.PAPER, true)); speed_l.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_RIGHT); speed_l.offset_left = -420; speed_l.offset_right = -32; speed_l.offset_top = -100; speed_l.offset_bottom = -24; speed_l.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT; speed_l.vertical_alignment = VERTICAL_ALIGNMENT_BOTTOM; hud.add_child(speed_l)
	beacon = _sh(Kit.lab("", 16, Kit.GOLD, true)); beacon.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER; hud.add_child(beacon)
	toasts.set_anchors_and_offsets_preset(Control.PRESET_TOP_WIDE); toasts.offset_top = 96; toasts.alignment = BoxContainer.ALIGNMENT_BEGIN; toasts.mouse_filter = Control.MOUSE_FILTER_IGNORE; root.add_child(toasts)
	blk.color = Color(0, 0, 0, 0); blk.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT); blk.mouse_filter = Control.MOUSE_FILTER_IGNORE; add_child(blk); G.toast.connect(toast)
func _sh(l: Label) -> Label:
	l.add_theme_color_override("font_shadow_color", Color(0, 0, 0, .75)); l.add_theme_constant_override("shadow_offset_x", 1); l.add_theme_constant_override("shadow_offset_y", 1); l.add_theme_constant_override("shadow_outline_size", 5); l.mouse_filter = Control.MOUSE_FILTER_IGNORE; return l
func toast(s: String) -> void:
	var l := _sh(Kit.lab(s, 21)); l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER; toasts.add_child(l); if toasts.get_child_count() > 5: toasts.get_child(0).queue_free()
	var t := create_tween(); t.tween_interval(3.4); t.tween_property(l, "modulate:a", 0.0, .5); t.tween_callback(l.queue_free)
func set_focus(s: String) -> void: if focus_l.text != s: focus_l.text = s
func fade(f: Callable) -> void:
	var t := create_tween(); t.tween_property(blk, "color:a", 1.0, .35); t.tween_callback(f); t.tween_interval(.35); t.tween_property(blk, "color:a", 0.0, .5)
var inf: Label
var whl_l: Label
var whl_t := 0.0
func info(t: String) -> void:
	if not inf: inf = _sh(Kit.lab("", 24, Kit.PAPER, true)); inf.set_anchors_and_offsets_preset(Control.PRESET_CENTER_BOTTOM); inf.offset_top = -120; inf.offset_left = -400; inf.offset_right = 400; inf.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER; hud.add_child(inf)
	inf.text = t
func wheelie(d: float, _a: float) -> void: info("WHEELIE  %d m" % int(d)); whl_t = .6
func fade_to(v: float) -> void:
	var t := create_tween(); t.set_pause_mode(Tween.TWEEN_PAUSE_PROCESS); t.set_ignore_time_scale(true); t.tween_property(blk, "color:a", v, .4); await t.finished
## Wird beim Schliessen des Fensters IMMER ausgefuehrt, egal ob per Knopf, ESC oder X
var done := Callable()
func open(c: Control) -> void:
	done = Callable()
	if modal: modal.queue_free()
	modal = c; root.add_child(c); hud.visible = false; Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
func close() -> void:
	if modal: modal.queue_free(); modal = null
	get_tree().paused = false; hud.visible = G.playing
	if G.playing: Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
	var d := done; done = Callable()
	if d.is_valid(): d.call()
func _unhandled_input(e: InputEvent) -> void:
	if not G.playing: return
	if e.is_action_pressed("pause"): 
		get_viewport().set_input_as_handled()
		if modal: close()
		else: pause()
	if G.main.busy or not G.player: return
	if e.is_action_pressed("chat") and Net.on and not modal: get_viewport().set_input_as_handled(); chat(); return
	if e.is_action_pressed("zeit") and not modal: G.main.zeit(); return
	for q in [["phone", "Status"], ["inv", "Inventar"], ["map", "Karte"], ["cheat", "Cheats"]]:
		if e.is_action_pressed(q[0]): 
			get_viewport().set_input_as_handled()
			if modal: close()
			else: phone(q[1])
func _process(dt: float) -> void:
	_tk -= dt; if not G.playing or G.S.is_empty(): hud.visible = false; return
	if not modal and not G.main.busy: hud.visible = true
	if whl_t > 0:
		whl_t -= dt
		if whl_t <= 0: info("")
	_beacon(); if _tk > 0: return
	_tk = .2; for k in bars: bars[k].value = G.S[k] if k != "puste" else (G.player.puste if is_instance_valid(G.player) else 100.0)
	money_l.text = G.eur(G.S.money); time_l.text = "Tag %d   %s Uhr" % [G.S.day, G.clock()]; var g := Story.goal(); goal_l.text = g[0]; if G.main.police: star_l.text = "★".repeat(G.main.police.stars) if G.main.police.stars else ""
func mark_pos() -> Variant:
	if mark is Vector3: return mark
	var k: String = mark if mark != "" else Story.goal()[1]; return G.main.sites.pos.get(k) if G.main.sites else null
func _beacon() -> void:
	var p = mark_pos(); var c := get_viewport().get_camera_3d(); if p == null or c == null or modal: beacon.visible = false; return
	var d := c.global_position.distance_to(p); if d < 14: mark = ""
	var v: Vector3 = p + Vector3(0, 2.6 + minf(d * .02, 30), 0); beacon.visible = d > 12 and not c.is_position_behind(v); if beacon.visible: beacon.text = "▼\n%s" % ("%d m" % int(d) if d < 1000 else "%.1f km" % (d / 1000)); beacon.size = beacon.get_minimum_size(); beacon.position = (c.unproject_position(v) - beacon.size / 2).clamp(Vector2(20, 90), root.size - Vector2(120, 260))
# ---- Dialog
func dialog(who: String, t: String, o: Array) -> void:
	var p := Kit.panel(); p.set_anchors_and_offsets_preset(Control.PRESET_CENTER_BOTTOM); p.offset_left = -430; p.offset_right = 430; p.offset_top = -330; p.offset_bottom = -40; p.grow_vertical = Control.GROW_DIRECTION_BEGIN
	var v := VBoxContainer.new(); p.add_child(v); v.add_child(Kit.lab(who, 25, Kit.RED.lightened(.25), true)); var l := Kit.lab(t, 20); l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART; l.custom_minimum_size = Vector2(820, 84); l.visible_ratio = 0; v.add_child(l); create_tween().tween_property(l, "visible_ratio", 1.0, minf(1.6, t.length() * .016))
	for i in o.size(): v.add_child(Kit.btn("%d   %s" % [i + 1, o[i][0]], o[i][1], 18))
	open(p); if v.get_child_count() > 2: v.get_child(2).grab_focus()
func list(title: String, sub: String, items: Array, w := 700.0) -> void:
	var p := Kit.panel(); p.set_anchors_and_offsets_preset(Control.PRESET_CENTER); p.offset_left = -w / 2; p.offset_right = w / 2; p.offset_top = -290; p.offset_bottom = 290; var v := VBoxContainer.new(); p.add_child(v); v.add_child(Kit.lab(title, 32, Kit.PAPER, true)); v.add_child(Kit.lab(sub, 16, Kit.DIM)); var s := Kit.scroll(); v.add_child(s[0]); _rows(s[1], items); v.add_child(Kit.btn("Schließen", close, 18, HORIZONTAL_ALIGNMENT_CENTER)); open(p)
func _rows(v: VBoxContainer, items: Array) -> void:
	for it in items:
		var b := Kit.btn(it[0], it[2] if it[2] is Callable else func(): pass, 18); b.disabled = not it[2] is Callable; var r := Kit.lab(it[1], 18, Kit.GOLD); r.set_anchors_and_offsets_preset(Control.PRESET_RIGHT_WIDE); r.offset_left = -260; r.offset_right = -14; r.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT; r.vertical_alignment = VERTICAL_ALIGNMENT_CENTER; b.add_child(r); v.add_child(b)
func pause() -> void:
	get_tree().paused = not Net.on; var l := [["Weiter", "", close], ["Speichern", "", func(): G.save(); close()], ["Einstellungen", "", func(): settings(pause)], ["Steuerung", "", func(): keys(pause)]]
	if G.main.busy and G.main.fight_n: l.append(["Kampf aufgeben", "", func(): close(); G.main.fight_n.give_up()])
	else:
		l.append(["Multiplayer", "Host" if Net.host else "verbunden" if Net.on else "", func(): net(pause)]); l.append(["Ich hänge fest (nach Hause)", "", func(): close(); G.main.unstuck()])
	l.append(["Speichern und zum Hauptmenü", "", func(): get_tree().paused = false; G.main.to_title()]); l.append(["Speichern und beenden", "", func(): G.save(true); G.ende()]); list("Pause", "%s   Tag %d" % [G.S.look.get("name", ""), G.S.day], l, 560)
func back(f: Callable) -> void: if f.is_valid(): f.call()
else: close()
func settings(f: Callable) -> void:
	var p := Kit.panel(); p.set_anchors_and_offsets_preset(Control.PRESET_CENTER); p.offset_left = -330; p.offset_right = 330; p.offset_top = -250; p.offset_bottom = 250; var v := VBoxContainer.new(); p.add_child(v); v.add_child(Kit.lab("Einstellungen", 32, Kit.PAPER, true)); v.add_child(Kit.slider("Lautstärke", 0, 1, G.cfg.vol, func(x): G.cfg.vol = x; G.save_cfg())); v.add_child(Kit.slider("Maus-Tempo", .0006, .006, G.cfg.sens, func(x): G.cfg.sens = x))
	for q in [["Maus umkehren", "invert"], ["Schatten", "shadows"]]: var c := CheckButton.new(); c.text = q[0]; c.button_pressed = G.cfg[q[1]]; c.toggled.connect(func(x): G.cfg[q[1]] = x; G.main.quality()); v.add_child(c)
	var h := HBoxContainer.new(); h.add_child(Kit.lab("Grafik", 17)); v.add_child(h); for i in 3: var b := Kit.btn(["Schnell", "Mittel", "Schön"][i], func(): G.cfg.quality = i; G.main.quality(); settings(f), 17); h.add_child(b); if int(G.cfg.quality) == i: b.add_theme_stylebox_override("normal", Kit.box(Kit.RED, 3, 11))
	v.add_child(Kit.btn("Vollbild an / aus", func(): DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_WINDOWED if DisplayServer.window_get_mode() == DisplayServer.WINDOW_MODE_FULLSCREEN else DisplayServer.WINDOW_MODE_FULLSCREEN), 17)); v.add_child(Kit.btn("Fertig", func(): G.save_cfg(); back(f), 18, HORIZONTAL_ALIGNMENT_CENTER)); open(p)
const KEYS := [["Laufen / Sprinten / Springen / Ducken", "WASD / Shift / Leertaste / Strg"], ["Benutzen, reden", "E"], ["Fahrzeug ein- und aussteigen", "F"], ["Auto klauen: geparktes / mit Fahrer", "F halten / F drücken"], ["Handy / Inventar / Karte / Cheats", "Tab / I / M / K"], ["Kamera wechseln / Licht / Hupe", "V / L / H"], ["Motorrad: Wheelie", "Strg halten + Gas"], ["Zeitlupe an / aus", "Z"], ["Schlag links / rechts", "Linke / rechte Maustaste"], ["Haken: seitlich laufen + Schlag", "A oder D + Maus"], ["Aufwärtshaken: ducken + Schlag", "Strg + Maus"], ["Körperschlag: nach unten schauen + Schlag", "Maus runter"], ["Tritt links / rechts", "Q / E"], ["Low Kick / High Kick", "Strg / Shift + Q oder E"], ["Fronttritt", "W + Q"], ["Kraftschlag", "Shift + Schlag"], ["Straße: Faust / Tritt / Waffe wechseln", "Maustasten / Q / Mausrad"], ["Waffe: schießen / zielen / nachladen", "Links / rechts halten / R"], ["Straße: Spezialschlag (von deinen Leuten)", "R"], ["Block / Ausweichen", "Leertaste / Shift + A oder D"], ["Takedown, Abwehr am Boden", "F"], ["Spezialtechnik", "R (mit W, A, D wechseln)"]]
func keys(f: Callable) -> void:
	var l := []; for k in KEYS: l.append([k[0], k[1], null])
	l.append(["Zurück", "", func(): back(f)]); list("Steuerung", "Ein Controller geht auch", l, 860)
# ---- Handy
func inventory() -> void: phone("Inventar")
func phone(t: String) -> void:
	ptab = t; var p := Kit.panel(); p.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT); p.offset_left = 150; p.offset_right = -150; p.offset_top = 60; p.offset_bottom = -60; var v := VBoxContainer.new(); p.add_child(v); var h := HBoxContainer.new(); v.add_child(h)
	for q in ["Status", "Karriere", "Technik", "Inventar", "Karte", "Taxi", "Fahrzeuge", "Waffen", "Cheats"]: var b := Kit.btn(q, phone.bind(q), 19); h.add_child(b); if q == t: b.add_theme_stylebox_override("normal", Kit.box(Kit.RED, 3, 11))
	var sp := Control.new(); sp.size_flags_horizontal = Control.SIZE_EXPAND_FILL; h.add_child(sp); h.add_child(Kit.btn("Schließen", close, 19)); open(p)
	if t == "Karte": var m := MapView.new(); m.size_flags_vertical = Control.SIZE_EXPAND_FILL; v.add_child(m); return
	var s := Kit.scroll(); v.add_child(s[0]); var x: VBoxContainer = s[1]; var S := G.S
	match t:
		"Status":
			x.add_child(Kit.lab("%s   Stärke %d" % [S.look.get("name", ""), G.ovr()], 30, Kit.PAPER, true)); for k in G.STN: _stat(x, G.STN[k], S[k], Kit.RED)
			_stat(x, "Kondition", S.cond, Color(.45, .72, .3)); for q in [["Gesundheit", "hp"], ["Energie", "energy"], ["Essen", "food"], ["Trinken", "drink"]]: _stat(x, q[0], S[q[1]], Color(.5, .55, .6))
			x.add_child(Kit.lab("Technikpunkte: %d     Bekanntheit: %d     Gym-Beitrag: noch %d Tage" % [S.pts, int(S.fame), S.member], 18, Kit.GOLD))
		"Karriere":
			x.add_child(Kit.lab("Bilanz %d Siege (%d K.o.), %d Niederlagen" % [S.w, S.ko, S.l], 26, Kit.PAPER, true)); if S.belts.size(): x.add_child(Kit.lab("Titel: " + ", ".join(S.belts), 18, Kit.GOLD))
			x.add_child(Kit.lab("UFB-Rangliste", 22, Kit.PAPER, true))
			for i in range(Story.ROSTER.size() - 1, -1, -1): var r: Array = Story.ROSTER[i]; var c := Kit.DIM if i < S.rank else Kit.GOLD if i == S.rank else Kit.PAPER; var hh := HBoxContainer.new(); x.add_child(hh); var a := Kit.lab("%s  %s  \"%s\"" % ["C" if i == Story.ROSTER.size() - 1 else "#%d" % (Story.ROSTER.size() - 1 - i), r[0], r[1]], 18, c); a.custom_minimum_size.x = 620; hh.add_child(a); hh.add_child(Kit.lab("Stärke %d     %s%s" % [r[4], G.eur(r[6]), "     besiegt" if i < S.rank else "     nächster Gegner" if i == S.rank else ""], 18, c))
			x.add_child(Kit.lab("Letzte Kämpfe", 22, Kit.PAPER, true)); for l in S.log.slice(0, 12): x.add_child(Kit.lab(l, 17))
			if S.log.is_empty(): x.add_child(Kit.lab("Noch kein Kampf.", 17, Kit.DIM))
		"Technik":
			x.add_child(Kit.lab("Technikpunkte: %d" % S.pts, 24, Kit.GOLD, true)); var l := []
			for d in [Moves.M, Moves.X]:
				for k in d:
					var m: Dictionary = d[k]; var ok: bool = k in S.moves; var tq: float = m.get("t", 0); var gq: float = m.get("g", 0); var can: bool = S.tec >= tq and S.grd >= gq and S.pts >= m.get("p", 0)
					l.append([m.n + ("   (Schaden %d)" % m.d if m.has("d") else ""), "gelernt" if ok else "%d Punkte   ab %s %d" % [m.get("p", 0), "Bodenkampf" if gq else "Technik", int(maxf(tq, gq))], null if ok or not can else (func(): S.pts -= m.get("p", 0); S.moves.append(k); G.toast.emit("Gelernt: " + m.n); phone("Technik"))])
			_rows(x, l)
		"Inventar":
			var l := []; for k in S.inv: var it: Dictionary = G.ITEMS.get(k, {}); l.append(["%s   x%d" % [k, S.inv[k]], "Essen +%d   Trinken +%d   Energie +%d" % [it.get("f", 0), it.get("d", 0), it.get("e", 0)], func(): G.eat(k); phone("Inventar")])
			if l.is_empty(): x.add_child(Kit.lab("Dein Rucksack ist leer. Im Netto an der Merkurstraße gibt es Nachschub.", 18, Kit.DIM))
			_rows(x, l)
		"Taxi":
			x.add_child(Kit.lab("Das Taxi bringt dich sofort hin", 18, Kit.DIM)); var l := []
			for q in [["Zuhause", S.home], ["Arena im Louvre", "paris"], ["Eiffelturm, Open-Air-Ring", "eiffel"], ["Stahlwerk", "gym"], ["Augustaplatz (Pedro und Bomsch)", "pedro"], ["Netto", "netto"], ["Festspielhaus", "fsh"], ["Restaurant Zum Schwarzwälder", "rest"], ["Merkur, Gleitschirm-Start", "para"], ["Flughafen", "term"]]:
				var z = G.main.sites.pos.get(q[1]); if z == null or (G.world.region == "paris") != (q[1] in ["paris", "eiffel"]): continue
				var d: float = G.player.global_position.distance_to(z); var c := snappedf(4.0 + d * .0021, .1); l.append([q[0], "%.1f km   %s" % [d / 1000, G.eur(c)], func(): _taxi(z, c)])
			if l.is_empty(): x.add_child(Kit.lab("Hier fahren keine Taxis.", 18))
			_rows(x, l)
		"Cheats":
			var l := []; var on := func(b: bool): return "AN" if b else "aus"
			l.append(["Immer Tag", on.call(G.cfg.day), func(): G.cfg.day = not G.cfg.day; G.save_cfg(); G.main.sky.set_time(G.hr()); phone("Cheats")])
			l.append(["Polizei ausschalten", on.call(G.cfg.nopol), func(): G.cfg.nopol = not G.cfg.nopol; G.save_cfg(); G.main.police.stars = 0; phone("Cheats")])
			for q in [["Sportwagen spawnen", "car"], ["Sportwagen Carbon spawnen", "car2"], ["Motorrad spawnen", "bike"], ["Roller spawnen", "scooter"], ["Limousine spawnen", "sedan"], ["Kompaktwagen spawnen", "hatch"], ["Transporter spawnen", "van"]]: l.append([q[0], "", func(): close(); G.main.theft.give(q[1])])
			for q in [["Flugzeug fliegen", "plane"], ["Hubschrauber fliegen", "heli"], ["Kamikaze-Drohne starten", "drone"]]: l.append([q[0], "", func(): close(); Luft.go(q[1])])
			l.append(["Gleitschirm hier starten", "", func(): close(); Luft.schirm()])
			l.append(["Zeitlupe (Taste Z)", on.call(G.main.zeitlupe), func(): G.main.zeit(); phone("Cheats")])
			l.append(["Alle Waffen", "", _alle_waffen])
			l.append(["10.000 € aufs Konto", "", func(): G.earn(10000, "Cheat"); phone("Cheats")])
			l.append(["Energie, Gesundheit, Essen, Trinken voll", "", _full])
			x.add_child(Kit.lab("Schnell öffnen mit der Taste K", 18, Kit.DIM)); _rows(x, l)
		"Waffen":
			var l := []; x.add_child(Kit.lab("Wechseln mit dem Mausrad, zielen rechts, schießen links, nachladen R", 18, Kit.DIM))
			for k in Street.ORDER.slice(1):
				var w: Dictionary = Street.W[k]
				if not S.waf.has(k): l.append([w.n, G.eur(w.p), _waffe.bind(k, true)])
				elif w.has("mag"): l.append(["%s   noch %d Schuss" % [w.n, S.waf[k][0] + S.waf[k][1]], "%d Schuss für %s" % [w.am, G.eur(w.ap)], _waffe.bind(k, false)])
				else: l.append([w.n, "gekauft", null])
			for k in S.get("spez", []): l.append(["Spezialschlag: " + Freunde.SP[k].n + "   (von %s)" % k, "Taste R" if S.get("sp", "") == k else "auswählen", _spezial.bind(k)])
			_rows(x, l)
		"Fahrzeuge":
			var l := []; for k in Garage.LIST: var g: Array = Garage.LIST[k]; var own: bool = S.veh.has(k); l.append([g[0] + "   " + g[2], "Bringen lassen (15 €)" if own else G.eur(g[1]), (func(): _bring(k)) if own else (func(): _buyv(k))])
			x.add_child(Kit.lab("Gekaufte Fahrzeuge stehen vor deinem Zuhause", 18, Kit.DIM)); _rows(x, l)
func _spezial(k: String) -> void: G.S.sp = k; phone("Waffen")
func _alle_waffen() -> void:
	for k in Street.ORDER.slice(1): G.main.street.give(k)
	phone("Cheats")
func _waffe(k: String, neu: bool) -> void:
	var w: Dictionary = Street.W[k]; if G.pay(w.p if neu else w.ap, w.n if neu else "Munition"): G.main.street.give(k)
	phone("Waffen")
func _full() -> void:
	for k in ["energy", "hp", "food", "drink"]: G.S[k] = 100.0
	phone("Cheats")
func _bring(k: String) -> void: if G.pay(15, "Fahrzeug-Lieferung"): close(); G.main.bring(k)
func _buyv(k: String) -> void: if G.pay(Garage.LIST[k][1], Garage.LIST[k][0]): G.S.veh[k] = {}; Sfx.play("coin"); G.main.park(); G.save(true); phone("Fahrzeuge")
func _taxi(p: Vector3, c: float) -> void: if G.pay(c, "Taxi"): close(); G.main.travel(p)
func _stat(x: VBoxContainer, n: String, v: float, c: Color) -> void:
	var h := HBoxContainer.new(); var l := Kit.lab(n, 18); l.custom_minimum_size.x = 170; h.add_child(l); var b := Kit.bar(c, 420, 14); b.value = v; b.size_flags_vertical = Control.SIZE_SHRINK_CENTER; h.add_child(b); h.add_child(Kit.lab("%d" % int(v), 18)); x.add_child(h)
func sleep() -> void:
	var f := func(h: float): close(); fade(func(): G.skip_to(h); G.S.energy = 100.0; G.S.hp = minf(100, G.S.hp + 45); G.S.cond = minf(100, G.S.cond + 1); G.save(); G.main.sky.set_time(G.hr()))
	dialog("Bett", "Schlafen füllt die Energie auf und speichert das Spiel.", [["Bis morgens schlafen (8:00)", f.bind(8.0)], ["Nickerchen (3 Stunden)", f.bind(fposmod(G.S.hour + 3, 24))], ["Bis zum Abend (19:00)", f.bind(19.0)], ["Doch nicht", close]])
func bracket(c: Dictionary, prize: float, go: Callable) -> void:
	var l := []; var nm := func(j: int) -> String: return Story.ROSTER[int(c.foes[j])][0]
	l.append([["Viertelfinale", "Halbfinale", "Finale"][int(c.r)], G.eur(prize), null]); for i in 3: l.append(["%s   gegen %s" % [["Viertelfinale", "Halbfinale", "Finale"][i], nm.call(i)], "gewonnen" if i < c.r else "jetzt" if i == c.r else "", null])
	l.append(["Kampf starten", "", go]); l.append(["Turnier abbrechen", "", func(): G.S.cup = {}; close()]); list("Schwarzwald-Cup", "Acht Kämpfer, drei Siege bis zum Pokal. Zwischenstand wird gespeichert.", l)
## Kasten fuer den Server auf diesem PC
func _srvbox(v: VBoxContainer, p: Control, f: Callable, sl: String) -> void:
	v.add_child(Kit.lab({"an": "Dein Server läuft", "startet": "Dein Server startet ...", "fehler": "Der Server konnte nicht starten"}[sl], 20, Kit.GOLD, true))
	var st := Kit.lab("", 17); st.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART; st.custom_minimum_size.x = 600; v.add_child(st)
	if sl == "fehler": st.text = str(Srv._l.get("err", "")); return
	if sl == "startet": st.text = "Das dauert ein paar Sekunden."; return
	var h := HBoxContainer.new(); v.add_child(h); var le := LineEdit.new(); le.editable = false; le.size_flags_horizontal = Control.SIZE_EXPAND_FILL; le.add_theme_color_override("font_uneditable_color", Kit.GOLD); h.add_child(le)
	h.add_child(Kit.btn("Kopieren", func(): DisplayServer.clipboard_set(le.text); toast("Code kopiert"), 18))
	var wer := Kit.lab("", 16, Kit.DIM); wer.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART; wer.custom_minimum_size.x = 600; v.add_child(wer)
	var neu := func():
		var q := Srv._l; var l: Array = q.get("leute", []); var c := str(q.get("code", ""))
		st.text = str(q.get("stat", "")) if str(q.get("ver", "")) == Net.VER else "Er läuft noch mit Version %s. Beende ihn und starte ihn neu." % q.get("ver", "?")
		le.text = c; h.visible = c != ""; le.add_theme_font_size_override("font_size", 28 if c.length() < 15 else 18)
		wer.text = ("Auf dem Server: " + ", ".join(l) if l.size() else "Gerade ist niemand auf dem Server.") + "\nLass den PC an und schalte den Ruhezustand aus, sonst ist der Server weg."
	neu.call(); var tm := Timer.new(); tm.wait_time = .6; tm.autostart = true; p.add_child(tm); tm.timeout.connect(neu)
	var b := HBoxContainer.new(); v.add_child(b)
	if not Net.on: b.add_child(Kit.btn("Selbst mitspielen", func(): Net.join("127.0.0.1"); back(f), 20))
	b.add_child(Kit.btn("Server beenden", func(): Srv.beenden(); toast("Der Server wird beendet"), 20))
func net(f: Callable) -> void:
	var p := Kit.panel(); p.set_anchors_and_offsets_preset(Control.PRESET_CENTER); p.offset_left = -380; p.offset_right = 380; p.offset_top = -330; p.offset_bottom = 330
	var sc := ScrollContainer.new(); sc.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED; p.add_child(sc)
	var v := VBoxContainer.new(); v.add_theme_constant_override("separation", 8); v.size_flags_horizontal = Control.SIZE_EXPAND_FILL; sc.add_child(v); v.add_child(Kit.lab("Multiplayer", 32, Kit.PAPER, true))
	var txt := func(t: String, n: int, c: Color) -> Label:
		var l := Kit.lab(t, n, c); l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART; l.custom_minimum_size.x = 600; v.add_child(l); return l
	var sl := Srv.lage(); var wt := Timer.new(); wt.wait_time = .5; wt.autostart = true; p.add_child(wt); wt.timeout.connect(func(): if Srv.lage() != sl: net(f))
	if sl != "aus": _srvbox(v, p, f, sl)
	if Net.on:
		if Net.online:
			var st: Label = txt.call(Net.stat, 18, Kit.PAPER)
			var h := HBoxContainer.new(); v.add_child(h); var le := LineEdit.new(); le.editable = false; le.size_flags_horizontal = Control.SIZE_EXPAND_FILL; le.text = Net.code; le.add_theme_color_override("font_uneditable_color", Kit.GOLD); le.add_theme_font_size_override("font_size", 28 if Net.code.length() < 15 else 18); h.add_child(le)
			var cp := Kit.btn("Kopieren", func(): DisplayServer.clipboard_set(Net.code); toast("Code kopiert"), 18); h.add_child(cp); h.visible = Net.code != ""
			var tm := Timer.new(); tm.wait_time = .4; tm.autostart = true; p.add_child(tm); tm.timeout.connect(func(): st.text = Net.stat; le.text = Net.code; h.visible = Net.code != "")
		else: txt.call(Net.info(), 18, Kit.DIM)
		v.add_child(Kit.lab("Spieler", 20, Kit.PAPER, true)); v.add_child(Kit.lab("• %s" % ("%s (du)" % Net.me() if G.playing else "Du (im Hauptmenü)"), 18))
		for id: int in Net.peers:
			var h := HBoxContainer.new(); var l := Kit.lab("• " + str(Net.peers[id].name), 18); l.size_flags_horizontal = Control.SIZE_EXPAND_FILL; h.add_child(l); v.add_child(h)
			if G.playing: h.add_child(Kit.btn("Hingehen", func(): close(); Net.goto_(id), 16)); h.add_child(Kit.btn("Kämpfen", func(): close(); Net.challenge(id), 16))
		if G.playing: txt.call("Mit T schreibst du im Chat.", 16, Kit.DIM)
		v.add_child(Kit.btn("Trennen", func(): Net.stop(); net(f), 18)); v.add_child(Kit.btn("Zurück", func(): back(f), 18)); open(p); return
	v.add_child(Kit.lab("Übers Internet", 20, Kit.PAPER, true)); txt.call("Am Router muss niemand etwas einstellen. Alle brauchen die gleiche Version (deine: %s)." % Net.VER, 16, Kit.DIM)
	if sl in ["aus", "fehler"]:
		v.add_child(Kit.btn("Offenen Raum starten (jeder kann mitspielen)", func(): Net.start_host(true, true); net(f), 20))
		v.add_child(Kit.btn("Raum nur für Freunde (mit Code)", func(): Net.start_host(true); net(f), 20))
		txt.call("Ein offener Raum steht mit deinem Namen in der Liste. Wer mitspielt, verbindet sich direkt mit dir und kann deine Internet-Adresse sehen. Bis zu 8 Spieler.", 16, Kit.DIM)
	var h := HBoxContainer.new(); var le := LineEdit.new(); le.placeholder_text = "Raum-Code von einem Freund"; le.size_flags_horizontal = Control.SIZE_EXPAND_FILL; h.add_child(le); h.add_child(Kit.btn("Beitreten", func(): Net.join(le.text.strip_edges()); back(f), 20)); v.add_child(h)
	v.add_child(Kit.lab("Offene Räume", 20, Kit.PAPER, true)); var ol := VBoxContainer.new(); v.add_child(ol); var alt := [""]
	var zeig := func():
		var a = Net.offene(); var k := str(a.map(func(q): return [q.n, q.c, q.p])) + str(Net.treff != null and Net.treff.da()); if k == alt[0]: return
		alt[0] = k; for x in ol.get_children(): x.queue_free()
		for q in a: ol.add_child(Kit.btn("%s  (%d von %d)" % [q.n, q.p, q.m], func(): Net.join(q.c); back(f), 18))
		if a.is_empty(): ol.add_child(Kit.lab("Gerade ist kein Raum offen. Mach selbst einen auf." if Net.treff and Net.treff.da() else "Ich suche ...", 16, Kit.DIM))
	zeig.call(); var ot := Timer.new(); ot.wait_time = .5; ot.autostart = true; p.add_child(ot); ot.timeout.connect(zeig)
	if sl in ["aus", "fehler"]:
		v.add_child(Kit.lab("Server auf diesem PC", 20, Kit.PAPER, true)); txt.call("Läuft weiter, auch wenn du das Spiel zumachst. Bis zu 12 Spieler.", 16, Kit.DIM)
		v.add_child(Kit.btn("Offenen Server starten", func(): Srv.start(true); net(f), 18)); v.add_child(Kit.btn("Server nur mit Code starten", func(): Srv.start(); net(f), 18))
	v.add_child(Kit.lab("Im gleichen WLAN", 20, Kit.PAPER, true)); if sl in ["aus", "fehler"]: v.add_child(Kit.btn("Spiel im WLAN öffnen", func(): Net.start_host(); net(f), 20))
	var fl := VBoxContainer.new(); v.add_child(Kit.lab("Gefundene Spiele", 16, Kit.DIM)); v.add_child(fl); v.add_child(Kit.btn("Zurück", func(): back(f), 18)); open(p)
	Net.search(func(n: String, ip: String): if is_instance_valid(fl) and not (sl == "an" and ip in IP.get_local_addresses()): fl.add_child(Kit.btn("%s  (%s)" % [n, ip], func(): Net.join(ip); back(f), 18)))
func chat() -> void:
	var p := Kit.panel(); p.set_anchors_and_offsets_preset(Control.PRESET_CENTER_BOTTOM); p.offset_left = -340; p.offset_right = 340; p.offset_top = -330; p.offset_bottom = -40; var v := VBoxContainer.new(); v.alignment = BoxContainer.ALIGNMENT_END; p.add_child(v)
	for t in Net.log: v.add_child(Kit.lab(t, 16))
	var le := LineEdit.new(); le.placeholder_text = "Nachricht, Enter schickt ab"; le.max_length = 140; v.add_child(le); open(p); le.text_submitted.connect(func(t: String): close(); Net.say(t)); le.grab_focus.call_deferred()
func net_fight() -> void:
	var l := []; for id in Net.peers: l.append([Net.peers[id].name, "Herausfordern", func(): Net.challenge(id); close()])
	if l.is_empty(): l.append(["Gerade ist niemand sonst da", "", null])
	list("Online-Kampf", "Der andere muss die Herausforderung annehmen", l)
# ---- Karten
class MiniMap extends Control:
	var t := 0.0
	func _process(dt: float) -> void: t -= dt; if t <= 0 and is_visible_in_tree(): t = .05; queue_redraw()
	func _draw() -> void:
		if not is_instance_valid(G.world) or not is_instance_valid(G.player): return
		var c := size / 2; var R := size.x / 2; draw_circle(c, R, Color(.10, .125, .115, .86)); var cam := get_viewport().get_camera_3d(); var p: Vector3 = G.player.veh.global_position if G.player.veh else G.player.global_position; var y := cam.global_rotation.y if cam else 0.0; var k := .62 if not G.player.veh else .36; var o := Vector2(p.x, p.z); var ck := G.world.key(p)
		for dz in range(-1, 2): for dx in range(-1, 2):
			var q: World.Chunk = G.world.chunks.get(ck + Vector2i(dx, dz)); if q == null: continue
			for g in q.graph:
				var a: Array = g.p; var pr := Vector2.INF; var w: float = clampf(g.w * k * 1.6, 1.0, 8)
				for i in range(0, a.size(), 3):
					var v := ((Vector2(a[i], a[i + 2]) - o) * k).rotated(y)
					if pr != Vector2.INF:
						var ina := pr.length() < R - 3; var inb := v.length() < R - 3; var cl := Color(.80, .80, .76, .9) if g.w > 2.4 else Color(.55, .58, .5, .7)
						if ina and inb: draw_line(c + pr, c + v, cl, w)
						elif ina or inb: var e := v if ina else pr; var i0 := pr if ina else v; draw_line(c + i0, c + i0.lerp(e, clampf((R - 3 - i0.length()) / maxf(.1, i0.distance_to(e)), 0, 1)), cl, w)
					pr = v
		for n in G.main.sites.pos: _pt(G.main.sites.pos[n], o, y, k, c, R, {"gym": Kit.RED, "home": Color(.4, .8, .4), "netto": Color(.95, .85, .1), "fsh": Color(.8, .3, .9), "rest": Color(.95, .55, .2)}.get(n, Color(.6, .7, .9)), 5, false)
		for v in get_tree().get_nodes_in_group("cop"): _pt(v.global_position, o, y, k, c, R, Color(.3, .5, 1), 5, false)
		for q in Net.peers.values(): if q.has("p") and q.get("reg", "") == G.world.region: _pt(q.p, o, y, k, c, R, Color(.2, .95, .75), 6, true)
		var m = G.ui.mark_pos(); if m != null: _pt(m, o, y, k, c, R, Kit.GOLD, 7, true)
		draw_arc(c, R - 1, 0, TAU, 64, Color(.93, .92, .89, .55), 2, true); draw_colored_polygon(PackedVector2Array([c + Vector2(0, -9), c + Vector2(6, 7), c + Vector2(0, 3), c + Vector2(-6, 7)]), Color.WHITE); draw_string(Kit.font(700), c + Vector2(0, -R + 14).rotated(y) - Vector2(4, -5), "N", HORIZONTAL_ALIGNMENT_LEFT, -1, 14, Kit.PAPER)
	func _pt(p: Vector3, o: Vector2, y: float, k: float, c: Vector2, R: float, col: Color, r: float, edge: bool) -> void:
		var v := ((Vector2(p.x, p.z) - o) * k).rotated(y); if v.length() > R - 8 and not edge: return
		if v.length() > R - 8: v = v.normalized() * (R - 8)
		draw_circle(c + v, r + 1.5, Color(0, 0, 0, .7)); draw_circle(c + v, r, col)
class MapView extends Control:
	var z := .11
	var o := Vector2.ZERO
	static var lines: Array = []
	const NM := {"paris": "Arena im Louvre", "eiffel": "Eiffelturm", "home": "Zuhause", "gym": "Stahlwerk", "netto": "Netto", "fsh": "Festspielhaus", "rest": "Restaurant", "loft": "Loft", "villa": "Villa", "victoria": "Haus Victoria", "term": "Flughafen", "para": "Gleitschirm", "stunt": "Stunt-Park Flugplatz Oos", "pedro": "Pedro und Bomsch"}
	func _ready() -> void:
		clip_contents = true; o = Vector2(G.player.global_position.x, G.player.global_position.z)
		if not lines.is_empty() or not FileAccess.file_exists("res://data/bb/roads.bin"): return
		var p := Pack.open("res://data/bb/roads.bin"); var pts := p.v2("p"); var ix := p.i32("i"); var cl := p.raw("c")
		for i in ix.size() - 1:
			var r := Rect2(pts[ix[i]], Vector2.ZERO); for q in range(ix[i], ix[i + 1]): r = r.expand(pts[q])
			lines.append([pts.slice(ix[i], ix[i + 1]), cl[i], r])
	func _gui_input(e: InputEvent) -> void:
		if e is InputEventMouseMotion and e.button_mask & 1: o -= e.relative / z; queue_redraw()
		elif e is InputEventMouseButton and e.pressed:
			if e.button_index in [MOUSE_BUTTON_WHEEL_UP, MOUSE_BUTTON_WHEEL_DOWN]: var w: Vector2 = o + (e.position - size / 2) / z; z = clampf(z * (1.2 if e.button_index == MOUSE_BUTTON_WHEEL_UP else 1 / 1.2), .018, 2.5); o = w - (e.position - size / 2) / z; queue_redraw()
			elif e.button_index == MOUSE_BUTTON_RIGHT: var w: Vector2 = o + (e.position - size / 2) / z; G.ui.mark = Vector3(w.x, G.world.height(w.x, w.y), w.y); queue_redraw()
	func _draw() -> void:
		var c := size / 2; draw_rect(Rect2(Vector2.ZERO, size), Color(.13, .15, .16)); if G.world.over: draw_texture_rect(G.world.over, Rect2(c + (Vector2(-15360, -15360) - o) * z, Vector2(30720, 30720) * z), false, Color(.8, .8, .8))
		var vr := Rect2(o - c / z, size / z)
		for l in lines:
			if l[1] > (3 if z > .25 else 2 if z > .09 else 1) or not vr.intersects(l[2]): continue
			var a := PackedVector2Array(); for p in l[0]: a.append(c + (p - o) * z)
			if a.size() > 1: draw_polyline(a, [Color(.98, .75, .35), Color(.98, .9, .6), Color(.95, .95, .92), Color(.8, .8, .78)][l[1]], maxf(1.0, [14.0, 9.0, 7.0, 5.0][l[1]] * z))
		var f := Kit.font(700); for n in G.main.sites.pos: if NM.has(n): var v: Vector3 = G.main.sites.pos[n]; var q := c + (Vector2(v.x, v.z) - o) * z; draw_circle(q, 6, Color.BLACK); draw_circle(q, 4.5, Kit.RED); draw_string_outline(f, q + Vector2(9, 5), NM[n], HORIZONTAL_ALIGNMENT_LEFT, -1, 15, 5, Color(0, 0, 0, .8)); draw_string(f, q + Vector2(9, 5), NM[n], HORIZONTAL_ALIGNMENT_LEFT, -1, 15, Kit.PAPER)
		var m = G.ui.mark_pos(); if m != null: draw_arc(c + (Vector2(m.x, m.z) - o) * z, 11, 0, TAU, 24, Kit.GOLD, 3, true)
		for q in Net.peers.values(): if q.has("p") and q.get("reg", "") == G.world.region:
				var pv := c + (Vector2(q.p.x, q.p.z) - o) * z; draw_circle(pv, 8, Color.BLACK); draw_circle(pv, 6, Color(.2, .95, .75)); draw_string(f, pv + Vector2(10, 5), str(q.name), HORIZONTAL_ALIGNMENT_LEFT, -1, 15, Kit.PAPER)
		var p := c + (Vector2(G.player.global_position.x, G.player.global_position.z) - o) * z; draw_circle(p, 8, Color.BLACK); draw_circle(p, 6, Color(.3, .7, 1)); draw_string_outline(f, Vector2(14, size.y - 14), "Ziehen: verschieben   Mausrad: Zoom   Rechtsklick: Ziel setzen", HORIZONTAL_ALIGNMENT_LEFT, -1, 16, 5, Color(0, 0, 0, .8)); draw_string(f, Vector2(14, size.y - 14), "Ziehen: verschieben   Mausrad: Zoom   Rechtsklick: Ziel setzen", HORIZONTAL_ALIGNMENT_LEFT, -1, 16, Kit.PAPER)
