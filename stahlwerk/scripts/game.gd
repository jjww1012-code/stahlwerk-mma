extends Node
## Spielstand, Zeit, Geld, Beduerfnisse, Einstellungen
var S: Dictionary = {}
var slot := 0
var main: Node3D
var world: World
var player: Node3D
var ui: CanvasLayer
var cfg := {"sens": .0022, "vol": .8, "quality": 1, "shadows": true, "invert": false, "day": false, "nopol": false, "name": "Spieler"}
var playing := false
var t_auto := 0.0
var dirty_t := 0.0
signal toast(s: String)
signal changed
const NEW := {"v": 1, "look": {}, "money": 85.0, "day": 1, "hour": 8.5, "food": 70.0, "drink": 65.0, "energy": 100.0, "hp": 100.0, "str": 12.0, "spd": 12.0, "sta": 12.0, "tec": 10.0, "def": 10.0, "grd": 8.0, "cond": 60.0, "pts": 0, "xp": 0.0, "fame": 0.0, "w": 0, "l": 0, "ko": 0, "rank": 0, "belts": [], "home": "home", "own": ["home"], "veh": {}, "moves": ["jab", "cross", "hookL", "hookR", "lowR"], "inv": {"Wasser": 1, "Banane": 1}, "q": {"stage": 0}, "met": {}, "member": 0, "pos": [], "log": [], "cup": {}, "next": {}, "played": 0.0}
const STN := {"str": "Kraft", "spd": "Tempo", "sta": "Ausdauer", "tec": "Technik", "def": "Deckung", "grd": "Bodenkampf"}
func _ready() -> void:
	S = NEW.duplicate(true)
	process_mode = Node.PROCESS_MODE_ALWAYS; get_tree().auto_accept_quit = false; _input_map(); load_cfg()
func _notification(w: int) -> void:
	if w == NOTIFICATION_WM_CLOSE_REQUEST: save(true); ende()
## Speichern ist erledigt: Verbindung schliessen und das Programm direkt beenden (das normale Aufraeumen der Engine stuerzte auf dem Mac jedes Mal ab)
func ende() -> void:
	Net.stop(); if Net._th and Net._th.is_started(): Net._th.wait_to_finish()
	OS.kill(OS.get_process_id())
func _input_map() -> void:
	var K := {"fwd": [KEY_W, KEY_UP], "back": [KEY_S, KEY_DOWN], "left": [KEY_A, KEY_LEFT], "right": [KEY_D, KEY_RIGHT], "sprint": [KEY_SHIFT], "jump": [KEY_SPACE], "duck": [KEY_CTRL, KEY_C], "use": [KEY_E], "veh": [KEY_F], "map": [KEY_M], "phone": [KEY_TAB], "pause": [KEY_ESCAPE], "kickL": [KEY_Q], "kickR": [KEY_E], "grap": [KEY_F], "horn": [KEY_H], "cam": [KEY_V], "light": [KEY_L], "special": [KEY_R], "inv": [KEY_I], "cheat": [KEY_K], "chat": [KEY_T], "wheelie": [KEY_CTRL], "zeit": [KEY_Y], "consume1": [KEY_1], "consume2": [KEY_2], "consume3": [KEY_3]}
	for a in K:
		InputMap.add_action(a, .3); for k in K[a]: var e := InputEventKey.new(); e.physical_keycode = k; InputMap.action_add_event(a, e)
	for m in [["hitL", MOUSE_BUTTON_LEFT], ["hitR", MOUSE_BUTTON_RIGHT], ["block", MOUSE_BUTTON_MIDDLE]]:
		InputMap.add_action(m[0]); var e := InputEventMouseButton.new(); e.button_index = m[1]; InputMap.action_add_event(m[0], e)
	for j in [["hitL", JOY_BUTTON_X], ["hitR", JOY_BUTTON_Y], ["kickL", JOY_BUTTON_A], ["kickR", JOY_BUTTON_B], ["use", JOY_BUTTON_X], ["veh", JOY_BUTTON_Y], ["jump", JOY_BUTTON_A], ["sprint", JOY_BUTTON_LEFT_STICK], ["duck", JOY_BUTTON_B], ["block", JOY_BUTTON_RIGHT_SHOULDER], ["special", JOY_BUTTON_LEFT_SHOULDER], ["pause", JOY_BUTTON_START], ["phone", JOY_BUTTON_BACK], ["map", JOY_BUTTON_DPAD_UP], ["wheelie", JOY_BUTTON_LEFT_SHOULDER]]:
		var e := InputEventJoypadButton.new(); e.button_index = j[1]; InputMap.action_add_event(j[0], e)
	for j in [["fwd", JOY_AXIS_LEFT_Y, -1], ["back", JOY_AXIS_LEFT_Y, 1], ["left", JOY_AXIS_LEFT_X, -1], ["right", JOY_AXIS_LEFT_X, 1]]:
		var e := InputEventJoypadMotion.new(); e.axis = j[1]; e.axis_value = j[2]; InputMap.action_add_event(j[0], e)
func path(i: int) -> String: return "user://stand_%d.json" % i
func new_game(look: Dictionary, i: int) -> void:
	S = NEW.duplicate(true); S.look = look; slot = i; playing = true; save(true)
func load_slot(i: int) -> bool:
	for p in [path(i), path(i) + ".bak"]:
		if not FileAccess.file_exists(p): continue
		var d = JSON.parse_string(FileAccess.get_file_as_string(p))
		if d is Dictionary and d.has("look"):
			S = NEW.duplicate(true); for k in d: S[k] = d[k]
			slot = i; playing = true; return true
	return false
func peek(i: int) -> Dictionary:
	for p in [path(i), path(i) + ".bak"]:
		if FileAccess.file_exists(p): var d = JSON.parse_string(FileAccess.get_file_as_string(p)); if d is Dictionary and d.has("look"): return d
	return {}
func erase(i: int) -> void:
	for p in [path(i), path(i) + ".bak"]: if FileAccess.file_exists(p): DirAccess.remove_absolute(ProjectSettings.globalize_path(p))
## schreibt erst eine neue Datei und tauscht dann, der vorige Stand bleibt als .bak
func save(quiet := false) -> void:
	if not playing or S.is_empty(): return
	if is_instance_valid(player) and player.has_method("save_pos"): player.save_pos()
	var p := path(slot); var f := FileAccess.open(p + ".neu", FileAccess.WRITE); if not f: toast.emit("Speichern fehlgeschlagen!"); return
	S["when"] = Time.get_datetime_string_from_system(false, true); f.store_string(JSON.stringify(S)); f.close(); var d := DirAccess.open("user://")
	if FileAccess.file_exists(p): d.rename(p.get_file(), p.get_file() + ".bak")
	d.rename(p.get_file() + ".neu", p.get_file())
	if not quiet: toast.emit("Gespeichert")
func load_cfg() -> void:
	var d = JSON.parse_string(FileAccess.get_file_as_string("user://einstellungen.json")) if FileAccess.file_exists("user://einstellungen.json") else null
	if d is Dictionary: for k in d: cfg[k] = d[k]
	AudioServer.set_bus_volume_db(0, linear_to_db(maxf(.001, cfg.vol)))
func save_cfg() -> void:
	var f := FileAccess.open("user://einstellungen.json", FileAccess.WRITE); f.store_string(JSON.stringify(cfg)); AudioServer.set_bus_volume_db(0, linear_to_db(maxf(.001, cfg.vol)))
func pay(x: float, what := "") -> bool:
	if S.money + .001 < x: toast.emit("Zu wenig Geld (%s fehlen)" % eur(x - S.money)); return false
	S.money -= x; if what != "": toast.emit("-%s  %s" % [eur(x), what])
	changed.emit(); return true
func earn(x: float, what := "") -> void: S.money += x; toast.emit("+%s  %s" % [eur(x), what]); changed.emit()
func eur(x: float) -> String:
	var s := "%d" % int(x); var o := ""; for i in s.length(): o += s[i]; if (s.length() - i - 1) % 3 == 0 and i < s.length() - 1 and s[i] != "-": o += "."
	return o + (",%02d €" % int(fposmod(x, 1.0) * 100) if absf(x) < 100 else " €")
func gain(k: String, x: float) -> void:
	var cap := 100.0; var f := .35 + .65 * clampf(minf(S.food, S.drink) / 60.0, 0, 1); var old: float = S[k]; S[k] = minf(cap, S[k] + x * f * (1.0 - S[k] / 125.0)); var x0: int = int(S.xp / 30.0); S.xp += x * 4.0; if int(S.xp / 30.0) > x0: S.pts += 1; toast.emit("Technikpunkt verdient (Handy, Technik)")
	if int(old) != int(S[k]): toast.emit("%s %d" % [STN[k], int(S[k])])
	changed.emit()
func ovr() -> int: return int((S.str + S.spd + S.sta + S.tec + S.def + S.grd) / 6.0)
## Koerper passt sich dem Training an
func body_look() -> Dictionary:
	var l: Dictionary = S.look.duplicate(true); l["muscle"] = clampf(float(l.get("muscle", .6)) + (S.str - 12.0) / 100.0 * .55, 0, 1); l["weight"] = clampf(float(l.get("weight", .5)) + (55.0 - S.cond) / 100.0 * .18, 0, 1.2); return l
func eat(n: String) -> bool:
	var it: Dictionary = ITEMS.get(n, {}); if it.is_empty() or S.inv.get(n, 0) < 1: return false
	S.inv[n] -= 1; if S.inv[n] <= 0: S.inv.erase(n)
	consume(it); toast.emit("%s verzehrt" % n); return true
func consume(it: Dictionary) -> void:
	S.food = clampf(S.food + it.get("f", 0), 0, 100); S.drink = clampf(S.drink + it.get("d", 0), 0, 100); S.energy = clampf(S.energy + it.get("e", 0), 0, 100); S.cond = clampf(S.cond + it.get("c", 0), 0, 100); S.hp = minf(100, S.hp + 4); changed.emit()
## p Preis, f Essen, d Trinken, e Energie, c Kondition/Fitness
const ITEMS := {"Wasser": {"p": .29, "d": 35, "c": .2}, "Banane": {"p": .35, "f": 10, "e": 6, "c": .3}, "Apfel": {"p": .4, "f": 7, "d": 4, "c": .3}, "Vollkornbrot": {"p": 1.29, "f": 28, "c": .2}, "Brezel": {"p": .69, "f": 16}, "Magerquark": {"p": 1.19, "f": 24, "c": .8}, "Hähnchenbrust": {"p": 4.49, "f": 42, "c": 1.0}, "Reis": {"p": 1.49, "f": 30, "e": 6, "c": .4}, "Protein-Riegel": {"p": 1.99, "f": 15, "e": 6, "c": .5}, "Eier (10er)": {"p": 2.19, "f": 35, "c": .8}, "Milch": {"p": 1.05, "f": 10, "d": 22, "c": .2}, "Apfelschorle": {"p": .89, "d": 30, "e": 4}, "Energy-Drink": {"p": 1.29, "d": 14, "e": 22, "c": -.6}, "Cola": {"p": 1.19, "d": 20, "e": 10, "c": -.5}, "Tiefkühlpizza": {"p": 2.79, "f": 48, "c": -1.0}, "Schokolade": {"p": 1.09, "f": 14, "e": 8, "c": -.6}, "Chips": {"p": 1.79, "f": 16, "d": -8, "c": -.8}, "Salat": {"p": 1.99, "f": 18, "d": 8, "c": .9}, "Nudeln": {"p": .99, "f": 34, "e": 8}, "Iso-Drink": {"p": 1.49, "d": 32, "e": 12, "c": .3}}
func _process(dt: float) -> void:
	if not playing or S.is_empty() or get_tree().paused or not is_instance_valid(player): return
	var k := dt / 60.0; S.played += dt; var o: float = S.hour; if not Net.on or Net.host: S.hour += k * (.36 if S.hour > 6 and S.hour < 21 else .9) # Tag rund 42 Minuten, Nacht 10
	if S.hour >= 24.0: S.hour -= 24.0; S.day += 1; if S.member > 0: S.member -= 1
	S.food = maxf(0, S.food - k * 1.5); S.drink = maxf(0, S.drink - k * 2.0); S.energy = clampf(S.energy + k * (20.0 if S.food > 10 and S.drink > 10 else 7.0), 0, 100)
	if S.food <= 0 or S.drink <= 0: S.hp = maxf(20, S.hp - k * 4); S.cond = maxf(0, S.cond - k * .5)
	else: S.hp = minf(100, S.hp + k * 3)
	for w in [["food", "Du hast Hunger. Iss etwas (I)."], ["drink", "Du hast Durst. Trink etwas (I)."]]:
		if S[w[0]] < 20 and not S.q.has("w_" + w[0]): S.q["w_" + w[0]] = 1; toast.emit(w[1])
		elif S[w[0]] > 40: S.q.erase("w_" + w[0])
	t_auto += dt; if t_auto > 60: t_auto = 0; save(true)
func skip_to(h: float) -> void:
	var d := fposmod(h - S.hour, 24.0); if S.hour + d >= 24.0: S.day += 1
	S.hour = h; S.food = maxf(5, S.food - d * 2.2); S.drink = maxf(5, S.drink - d * 2.6)
## Uhrzeit fuer Himmel und Licht (Cheat: immer Tag)
func hr() -> float: return 13.0 if cfg.day and (not Net.on or Net.host) else float(S.hour)
func clock() -> String: return "%02d:%02d" % [int(S.hour), int(fposmod(S.hour, 1.0) * 60)]
func hint(k: String, n: float) -> void: pass
