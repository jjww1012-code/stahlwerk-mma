class_name Training extends Control
## Trainings-Minispiel: im richtigen Moment die richtige Taste. Man sieht sich dabei selbst trainieren.
const K := {
	"bag": {"n": "Boxsack", "clip": "stance", "g": {"tec": 1.5, "str": .8, "spd": 1.0}, "keys": ["hitL", "hitR", "kickL", "kickR"], "gap": .82, "n2": 26, "e": 13},
	"pads": {"n": "Pratzen mit Oleg", "clip": "stance", "g": {"tec": 2.2, "spd": 1.2, "def": 1.0}, "keys": ["hitL", "hitR", "jump", "kickR"], "gap": .74, "n2": 28, "e": 15},
	"grap": {"n": "Ringen auf der Matte", "clip": "stance", "g": {"grd": 2.6, "str": .7}, "keys": ["grap", "hitL", "hitR", "jump"], "gap": .9, "n2": 22, "e": 16},
	"bench": {"n": "Bankdrücken", "clip": "bench", "g": {"str": 2.4, "cond": .5}, "keys": ["jump"], "gap": 1.60, "n2": 12, "e": 16},
	"squat": {"n": "Kniebeugen", "clip": "squat", "g": {"str": 2.2, "sta": .6, "cond": .5}, "keys": ["jump"], "gap": 2.0, "n2": 12, "e": 17},
	"curl": {"n": "Kurzhanteln", "clip": "curl", "g": {"str": 1.7}, "keys": ["left", "right"], "gap": .9, "n2": 18, "e": 11},
	"run": {"n": "Laufband", "clip": "run", "g": {"sta": 2.4, "cond": 1.5}, "keys": ["left", "right"], "gap": .42, "n2": 46, "e": 16},
	"rope": {"n": "Seilspringen", "clip": "rope", "g": {"sta": 1.5, "spd": 1.4, "cond": .9}, "keys": ["jump"], "gap": .5, "n2": 38, "e": 13},
	"push": {"n": "Liegestütze", "clip": "pushup", "g": {"str": 1.3, "sta": 1.0, "cond": .5}, "keys": ["jump"], "gap": 1.45, "n2": 14, "e": 12}}
const LB := {"hitL": "LINKS\nMaus", "hitR": "RECHTS\nMaus", "kickL": "Q", "kickR": "E", "jump": "LEER", "grap": "F", "left": "A", "right": "D"}
var k := ""
var c: Dictionary
var seq := []          # [Zeit, Taste, Zustand 0 offen 1 gut 2 perfekt -1 daneben]
var t := -1.6
var score := 0.0
var combo := 0
var best := 0
var cam := Camera3D.new()
var h: Human
var pos: Vector3
var yaw := 0.0
var txt := ""
var txt_t := 0.0
var bag: Node3D
var ended := false
var swing := Vector2.ZERO
var sv := Vector2.ZERO
var auto := false
var bar: Node3D
func start(kind: String, p: Vector3, y: float) -> void:
	k = kind; c = K[k]; pos = p; yaw = y; set_anchors_and_offsets_preset(PRESET_FULL_RECT); mouse_filter = MOUSE_FILTER_IGNORE; theme = Kit.theme(); var P := G.player; P.mode = "off"; P.visible = false; P.col.disabled = true; G.ui.hud.visible = false; h = Human.new(); G.main.add_child(h); var a := G.body_look(); a.outfit = "gym"; a.wrap = k in ["bag", "pads", "grap"]; if a.get("shoes", "") == "": a.shoes = "shoes03"
	h.setup(a, {"expr": true}); h.global_position = pos; h.rotation.y = yaw; h.play(c.clip); h.built.connect(func(): h._fist(1.0)); G.main.add_child(cam); cam.near = .05; cam.far = 6000; cam.fov = 52; cam.make_current(); _cam(1.0)
	var tm := 0.0; for i in c.n2: seq.append([tm, c.keys[i % 2] if c.keys.size() == 2 else c.keys.pick_random(), 0]); tm += c.gap * (1.0 if c.keys.size() < 3 or i % 4 == 3 else .72)
	if k in ["bench", "squat"]: _bar()
func _bar() -> void:
	var b := MB.new(); b.rod(Vector3(-1.05, 0, 0), Vector3(1.05, 0, 0), .014, Color(.75, .76, .78), 10, "metal"); for s in [-1, 1]: for i in 1 + int(G.S.str / 28.0): b.rod(Vector3(s * (.78 + i * .06), 0, 0), Vector3(s * (.82 + i * .06), 0, 0), .225, Color(.62, .06, .06) if i % 2 == 0 else Color(.06, .09, .25), 24, "rubber")
	bar = b.node(); G.main.add_child(bar)
func _cam(w: float) -> void:
	var a := yaw + (.75 if k != "bench" else 2.3) + sin(t * .13) * .35; var R := 2.9 if k not in ["bench", "push"] else 2.5; var f := pos + Vector3(0, 1.05 if k not in ["bench", "push"] else .6, 0); var e := f + Vector3(sin(a) * R, .55, cos(a) * R); cam.global_position = cam.global_position.lerp(e, w); cam.look_at(f)
func _unhandled_input(e: InputEvent) -> void:
	if ended: return
	if e.is_action_pressed("pause"): get_viewport().set_input_as_handled(); _end(); return
	for q in LB: if e.is_action_pressed(q) and not e.is_echo(): _hit(q); get_viewport().set_input_as_handled(); return
func _hit(q: String) -> void:
	for s in seq:
		if s[2] != 0: continue
		var d: float = absf(s[0] - t); if s[0] - t > .30: return
		if s[1] != q: s[2] = -1; _miss("Falsche Taste"); return
		if d < .075: s[2] = 2; score += 1.0; txt = "PERFEKT"
		elif d < .19: s[2] = 1; score += .6; txt = "Gut"
		else: s[2] = -1; _miss("Zu früh" if s[0] > t else "Zu spät"); return
		combo += 1; best = maxi(best, combo); txt_t = .5; _fx(q); return
func _miss(s: String) -> void: combo = 0; txt = s; txt_t = .5; Sfx.play("block", -10)
func _fx(q: String) -> void:
	if k in ["bag", "pads", "grap"]:
		var mv: Dictionary = {"hitL": ["jab", "hookL", "upperL"], "hitR": ["cross", "hookR", "upperR"], "kickL": ["frontL", "roundL"], "kickR": ["roundR", "frontR"], "jump": ["guard"], "grap": ["shoot"]}; var a: String = mv[q].pick_random(); h.do(a, 1.35); if q != "jump": sv += Vector2(randf_range(-.3, .3), .9 if q.begins_with("kick") else .55); get_tree().create_timer(maxf(.02, Human.contact(a) / 1.35)).timeout.connect(func(): Sfx.at("bag" if k == "bag" else "slap", pos + Vector3(0, 1.3, 0), 0, randf_range(.9, 1.1)))
	else: Sfx.at("step" if k in ["run", "rope"] else "swish", pos + Vector3(0, .3, 0), -6)
func _process(dt: float) -> void:
	t += dt; txt_t -= dt; _cam(minf(1, dt * 3)); if ended: return
	if auto: for s in seq: if s[2] == 0 and t >= s[0]: _hit(s[1])
	for s in seq: if s[2] == 0 and t - s[0] > .19: s[2] = -1; _miss("Verpasst")
	if k == "run": h.base_sp = 1.15
	elif k in ["bench", "squat", "push"]: h.base_t = fposmod(t / c.gap, 1.0) * Human.clip_len(c.clip); h.base_sp = 0.0
	if bar and h.ready_: var a := h.bpos("handL"); var b := h.bpos("handR"); bar.global_position = (a + b) / 2 + (Vector3(0, .05, 0)); var d := (a - b).normalized(); if d.length() > .5: bar.global_basis = Basis(d, Vector3.UP, d.cross(Vector3.UP)).orthonormalized()
	if bag and is_instance_valid(bag): sv += (-swing * 22.0 - sv * 1.6) * dt; swing += sv * dt; bag.rotation = Vector3(-swing.y * .16 * cos(yaw), 0, swing.y * .16 * sin(yaw))
	if t > seq.back()[0] + .7: _end()
	queue_redraw()
func _end() -> void:
	ended = true; var n := 0; for s in seq: if s[2] != 0: n += 1
	var q := clampf(score / maxf(1, c.n2), 0, 1); var S: Dictionary = G.S; var l := []; if n >= c.n2 / 3: for g in c.g: var o: float = S[g]; G.gain(g, c.g[g] * (.25 + q * 1.05)); l.append(["%s" % G.STN.get(g, g), "+%.1f" % (S[g] - o), null])
	S.energy = maxf(0, S.energy - c.e * .6 * n / float(c.n2)); S.food = maxf(0, S.food - 4); S.drink = maxf(0, S.drink - 7); G.skip_to(fposmod(S.hour + .75, 24)); if n >= c.n2 / 3: Story.trained()
	var r := "Oleg nickt. Mehr geht nicht." if q > .85 else "Saubere Arbeit." if q > .6 else "Oleg: \"Das war Aufwärmen, oder?\"" if q > .3 else "Oleg schüttelt den Kopf."
	l.append(["Noch eine Runde", "Energie %d" % int(S.energy), _again] if S.energy >= 12 else ["Zu müde für noch eine Runde", "", null]); l.append(["Fertig", "", _leave]); if auto: print("TRAIN ", k, " q ", q, " ", l); _leave(); return
	G.ui.list(c.n, "%s   Treffer %d %%, längste Serie %d" % [r, int(q * 100), best], l); G.ui.done = _leave; G.ui.hud.visible = false
func _again() -> void: _leave(); Story.train(k, pos)
var left_ := false
func _leave() -> void:
	if left_: return
	left_ = true; G.ui.done = Callable(); G.ui.close(); var P := G.player; P.mode = "walk"; P.visible = true; P.col.disabled = false; P.cam.make_current(); G.main.busy = false; P.remake(); h.queue_free(); cam.queue_free(); if bar: bar.queue_free()
	if bag and is_instance_valid(bag): bag.rotation = Vector3.ZERO
	queue_free()
func _draw() -> void:
	if ended: return
	var f := Kit.font(700); var cx := size.x / 2; var y := size.y - 170; draw_rect(Rect2(cx - 420, y - 50, 840, 100), Color(.04, .045, .05, .78)); draw_rect(Rect2(cx - 420, y - 50, 840, 3), Kit.RED); draw_circle(Vector2(cx - 280, y), 42, Color(1, 1, 1, .10)); draw_arc(Vector2(cx - 280, y), 42, 0, TAU, 48, Kit.PAPER, 3, true)
	for s in seq:
		var x: float = cx - 280 + (s[0] - t) * 330.0; if x < cx - 410 or x > cx + 395 or s[2] > 0: continue
		var col: Color = Kit.PAPER if s[2] == 0 else Color(1, .2, .15, .35); draw_circle(Vector2(x, y), 34, Color(.13, .14, .16, .95)); draw_arc(Vector2(x, y), 34, 0, TAU, 40, col, 3, true); var L: PackedStringArray = LB[s[1]].split("\n"); draw_string(f, Vector2(x - 40, y + (8 if L.size() == 1 else 0)), L[0], HORIZONTAL_ALIGNMENT_CENTER, 80, 26 if L[0].length() == 1 else 16, col); if L.size() > 1: draw_string(f, Vector2(x - 40, y + 17), L[1], HORIZONTAL_ALIGNMENT_CENTER, 80, 13, col)
	draw_string(f, Vector2(cx - 420, y - 66), c.n, HORIZONTAL_ALIGNMENT_LEFT, 500, 34, Kit.PAPER); draw_string(f, Vector2(cx + 20, y - 66), "Serie %d" % combo, HORIZONTAL_ALIGNMENT_RIGHT, 400, 26, Kit.GOLD)
	draw_string(f, Vector2(cx - 420, y + 84), "ESC  Training beenden", HORIZONTAL_ALIGNMENT_CENTER, 840, 20, Kit.PAPER)
	if txt_t > 0: draw_string(f, Vector2(cx - 400, y - 110), txt, HORIZONTAL_ALIGNMENT_CENTER, 240, 32, Kit.GOLD if txt == "PERFEKT" else Kit.PAPER)
