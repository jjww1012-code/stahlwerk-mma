class_name Sites extends Node
## Betretbare Orte, ohne Ladebildschirm: werden gebaut, sobald das Kartenstueck nah ist
var cfg: Dictionary = {}
var live := {}
var pos := {}     # Name -> globale Position (Tuer)
var arena: Dictionary = {}
var gymring: Dictionary = {}
var eiffel: Dictionary = {}
var bags: Array = []
func _bag(n: Node3D, p: Vector3, h: float) -> Node3D:
	var b := MB.new(); b.xf = Transform3D(Basis(), Vector3(0, -h, 0)); Furn.bag(b, h); var x := b.node(); n.add_child(x); x.position = p; return x
func _init() -> void: name = "Sites"
func setup(w: World) -> void:
	cfg = JSON.parse_string(FileAccess.get_file_as_string("res://data/bb/sites.json")); w.chunk_near.connect(_near)
	for s in cfg.sites: if s.op.size(): var t := frame(s); var o: Array = s.op[0]; pos["gym" if s.n == "gymtor" else s.n] = t * Vector3(o[0], 0, 1.6)
	pos["fsh"] = frame(cfg.fsh) * Vector3(0, 0, 6)
static func frame(s: Dictionary) -> Transform3D: var d: Array = s.d; return Transform3D(Basis(Vector3(d[1], 0, -d[0]), Vector3.UP, Vector3(d[0], 0, d[1])).orthonormalized(), Vector3(s.o[0], s.o[1], s.o[2]))
## Nach Fotos gebaute Orte und der Kartenteil, in dem sie stehen
const ORTE := [["ort_leo", Vector2i(0, -1)], ["ort_august", Vector2i(0, 0)], ["ort_kur", Vector2i(-1, -1)]]
const BEZIRKE := ["ort_licht", "ort_bahn", "ort_west"]
func _near(c: World.Chunk) -> void:
	if G.world.region != "bb": return
	for s in cfg.sites + [cfg.fsh]:
		if Vector2i(floori(s.o[0] / 512.0), floori(s.o[2] / 512.0)) != c.k: continue
		var n := Node3D.new(); n.transform = frame(s); c.nn.add_child(n); live[s.n] = n; var tm := Time.get_ticks_msec(); call("_" + s.n, n, s); _far(n, s.n); if OS.get_cmdline_user_args().size(): print("BAU ", s.n, " ", Time.get_ticks_msec() - tm, " ms")
	if c.k == Vector2i(0, 0): _plaza(c.nn)
	for q in ORTE:
		if c.k != q[1] or not ResourceLoader.exists("res://scripts/%s.gd" % q[0]): continue
		var on := Node3D.new(); c.nn.add_child(on); var t0 := Time.get_ticks_msec(); load("res://scripts/%s.gd" % q[0]).build(self, on)
		if OS.get_cmdline_user_args().size(): print("BAU ", q[0], " ", Time.get_ticks_msec() - t0, " ms")
	for nm in BEZIRKE:
		var sk: GDScript = load("res://scripts/%s.gd" % nm)
		if not c.k in sk.get_script_constant_map()["KACHELN"]: continue
		var bn := Node3D.new(); c.nn.add_child(bn); sk.build_k(self, bn, c.k)
	if c.k == Vector2i(6, -2): _merkur(c.nn)
## Wohnungen neu einrichten (neuer Spielstand oder Kauf)
func redo() -> void:
	for s in cfg.get("sites", []):
		if not s.n in ["home", "loft", "villa", "victoria"] or not live.has(s.n) or not is_instance_valid(live[s.n]): continue
		var o: Node3D = live[s.n]; var n := Node3D.new(); n.transform = o.transform; o.get_parent().add_child(n); o.queue_free(); live[s.n] = n; call("_" + s.n, n, s); _far(n, s.n)
## Einrichtung nur zeichnen, wenn man nah genug ist, um sie zu sehen
func _far(n: Node, k: String) -> void:
	for c in n.get_children():
		if c is Human: continue
		if c is GeometryInstance3D and c.visibility_range_end == 0.0:
			var z: float = c.get_aabb().size.length()
			if k != "fsh": c.visibility_range_end = 45.0 + z * 4.0
			elif z < 12.0: c.visibility_range_end = 60.0 + z * 10.0
		_far(c, k)
# ---- Helfer
static func fin(n: Node3D, b: MB, collide := true) -> MeshInstance3D:
	var m := b.node(collide); n.add_child(m); return m
static func act(n: Node3D, p: Vector3, sz: Vector3, txt: String, f: Callable) -> StaticBody3D:
	var a := StaticBody3D.new(); a.collision_layer = 32; a.collision_mask = 0; var c := CollisionShape3D.new(); var s := BoxShape3D.new(); s.size = sz; c.shape = s; a.add_child(c); a.position = p; a.set_meta("act", f); a.set_meta("txt", txt); n.add_child(a); return a
static func lamp(n: Node3D, p: Vector3, e := 1.6, r := 9.0, c := Color(1, .93, .82), sh := false) -> OmniLight3D:
	var l := OmniLight3D.new(); l.position = p; l.light_energy = e; l.omni_range = r; l.light_color = c; l.shadow_enabled = sh; l.omni_attenuation = 1.2; l.distance_fade_enabled = true; l.distance_fade_begin = 45; l.distance_fade_length = 15; n.add_child(l); return l
static func sign_(n: Node3D, p: Vector3, s: String, h: float, c: Color, ry := 0.0, glow := true, w := 700) -> Label3D:
	var l := Label3D.new(); l.text = s; l.font = Kit.font(w); l.font_size = 128; l.pixel_size = h / 128.0; l.position = p; l.rotation.y = ry; l.modulate = c; l.outline_size = 0; l.double_sided = false; l.shaded = not glow; l.visibility_range_end = 180; n.add_child(l); return l
static func probe(n: Node3D, c: Vector3, sz: Vector3, amb := Color(.36, .35, .34)) -> void:
	var r := ReflectionProbe.new(); r.size = sz; r.position = c; r.interior = true; r.box_projection = false; r.ambient_mode = ReflectionProbe.AMBIENT_COLOR; r.ambient_color = amb; r.ambient_color_energy = 1.0; r.update_mode = ReflectionProbe.UPDATE_ONCE; r.max_distance = 60; n.add_child(r)
func door(n: Node3D, x: float, w: float, h: float, c: Color, glass := false) -> void:
	var piv := Node3D.new(); piv.position = Vector3(x - w / 2 + .03, 0, -.12); n.add_child(piv); var b := MB.new()
	if glass: Furn.glaze(b, w / 2, w - .06, 0, h - .02, 0)
	else: b.box(Vector3(w / 2, h / 2, 0), Vector3(w - .06, h - .03, .06), c, "wood"); b.box(Vector3(w / 2, h * .72, .035), Vector3(w * .6, h * .3, .012), c.darkened(.25), "wood"); b.box(Vector3(w / 2, h * .3, .035), Vector3(w * .6, h * .35, .012), c.darkened(.25), "wood")
	b.rod(Vector3(w - .16, 1.05, .09), Vector3(w - .30, 1.05, .09), .014, Color(.7, .7, .7), 8, "chrome"); piv.add_child(b.node()); var d := DoorArea.new(); d.piv = piv; d.position = Vector3(x, 1, 0); n.add_child(d)
class DoorArea extends Node3D:
	var piv: Node3D
	var o := false
	func _process(dt: float) -> void:
		if not is_instance_valid(G.player): return
		var d := to_local(G.player.global_position); var w := absf(d.x) < 1.6 and absf(d.z) < 2.2 and absf(d.y) < 3
		if w != o: o = w; Sfx.at("door", global_position, -6)
		piv.rotation.y = lerpf(piv.rotation.y, 1.75 if o else 0.0, minf(1, dt * 5))
# ---- Wohnung Merkurstrasse 6
func _home(n: Node3D, s: Dictionary) -> void: OrtMerkur.build(self, n, s)
# ---- Stahlwerk
func _gym(n: Node3D, s: Dictionary) -> void:
	var b := MB.new(); var h: float = s.h; Furn.shell(b, -11.5, 5.2, 16, h, s.op, Color(.42, .24, .18), "brick", Color(.12, .12, .13), "mat", Color(.16, .16, .17), [-1.5, 1.2, 2.15]); fin(n, b); var rc := Vector3(-6.6, 0, -10.4); gymring = {"c": n.transform * (rc + Vector3(0, .575, 0)), "r": 2.75, "sq": true, "basis": n.transform.basis}
	Gear.part(n, "gym_bau", _gym_bau.bind(h)); Gear.part(n, "gym_ring", func(x): Gear.ring(x, 5.6, .55), [[Vector3(0, .287, 0), Vector3(6.8, .575, 6.8)], [Vector3(2.4, .10, 4.1), Vector3(.9, .2, .3)], [Vector3(2.4, .19, 3.85), Vector3(.9, .38, .3)]]).position = rc
	for i in 4: for k in 1: var w := Vector3([2.9, 0, -2.9, 0][i], 1.25, [0, 2.9, 0, -2.9][i]); _wall(n, rc + w, Vector3(.1, 1.3, 5.8) if i % 2 == 0 else Vector3(5.8, 1.3, .1))
	bags.clear()
	for i in 4:
		var x := .4 + i * 1.35; var bn := Gear.part(n, "gym_sack", func(q): q.xf = Transform3D(Basis(), Vector3(0, .36 - h, 0)); Gear.bag(q, h - .36)); bn.position = Vector3(x, h - .36, -13.6); bags.append(bn)
		act(n, Vector3(x, 1.2, -13.6), Vector3(.7, 1.5, .7), "Am Boxsack trainieren", func(): Story.train("bag", n.global_transform * Vector3(x, 0, -13.6)))
	for q in [["bank", Vector3(3.6, 0, -6.2), PI / 2, Gear.bench, [[Vector3(0, .3, .1), Vector3(.5, .6, 1.4)], [Vector3(0, .6, -.5), Vector3(1.4, 1.2, .3)]]], ["rack", Vector3(3.9, 0, -8.8), -PI / 2, Gear.rack, [[Vector3(-.7, 1.2, 0), Vector3(.3, 2.4, 1.3)], [Vector3(.7, 1.2, 0), Vector3(.3, 2.4, 1.3)]]], ["hanteln", Vector3(4.86, 0, -11.2), -PI / 2, func(x): Gear.dumbs(x, 2.5), [[Vector3(0, .55, 0), Vector3(2.6, 1.1, .6)]]], ["lauf1", Vector3(-.9, 0, -2.0), PI, Gear.mill, [[Vector3(0, .1, .1), Vector3(.75, .2, 1.7)], [Vector3(0, .7, -.8), Vector3(.8, 1.4, .2)]]], ["lauf2", Vector3(.25, 0, -2.0), PI, Gear.mill, [[Vector3(0, .1, .1), Vector3(.75, .2, 1.7)], [Vector3(0, .7, -.8), Vector3(.8, 1.4, .2)]]], ["kabel", Vector3(4.55, 0, -3.75), -PI / 2, Gear.cable, [[Vector3(0, 1.1, -.3), Vector3(.7, 2.3, .3)], [Vector3(0, .3, .5), Vector3(.5, .6, 1.0)]]], ["kugeln", Vector3(-4.1, 0, -.42), PI, Gear.ballrack, [[Vector3(0, .45, 0), Vector3(2.0, .9, .45)]]], ["moebel", Vector3.ZERO, 0.0, _gym_moebel, [[Vector3(-9.2, .55, -2.4), Vector3(2.95, 1.1, .8)], [Vector3(-10.1, 1.1, -.24), Vector3(2.3, 2.2, .45)], [Vector3(-11.22, 1, -6.1), Vector3(.55, 2, 3.5)], [Vector3(-10.4, .25, -6.0), Vector3(.4, .5, 2.3)], [Vector3(-2.4, .3, -15.35), Vector3(.8, .6, .6)], [Vector3(-6.7, .7, -.35), Vector3(.35, 1.4, .35)]]]]:
		var gp := Gear.part(n, "gym_" + q[0].trim_suffix("1").trim_suffix("2"), q[3], q[4]); gp.position = q[1]; gp.rotation.y = q[2]
	for q in [Vector3(-7, h - .9, -10.4), Vector3(2, h - .9, -10), Vector3(-1.5, h - .9, -3.6), Vector3(-8.6, h - .9, -3.4)]: lamp(n, q, 3.4, 12, Color(1, .95, .88), q.x < -5)
	for q in [[-11.46, -14.0, PI / 2, "STAHLWERK\nFIGHT NIGHT"], [-1.7, -15.96, 0.0, "STAHLWERK BADEN-BADEN"], [-11.46, -11.9, PI / 2, "OHNE FLEISS\nKEIN STAHL"]]: sign_(n, Vector3(q[0], 3.05 if q[2] == 0.0 else 2.6, q[1]) + (Vector3(.03, 0, 0) if q[2] != 0.0 else Vector3(0, 0, .03)), q[3], .46 if q[2] == 0.0 else .2, Kit.PAPER, q[2], false)
	Mirror.make(n, Vector3(5.146, 1.5, -7.9), -PI / 2, Vector2(6.96, 2.18), 300); probe(n, Vector3(-3.1, h / 2, -8), Vector3(16.9, h, 16));
	act(n, Vector3(3.6, .6, -6.2), Vector3(1.6, 1.2, 1.4), "Bankdrücken", func(): Story.train("bench", n.global_transform * Vector3(3.6, 0, -6.2))); act(n, Vector3(3.9, 1.2, -8.8), Vector3(1.3, 2.2, 1.5), "Kniebeugen", func(): Story.train("squat", n.global_transform * Vector3(3.0, 0, -8.8))); act(n, Vector3(4.86, .7, -11.2), Vector3(.7, 1.3, 2.5), "Kurzhanteln", func(): Story.train("curl", n.global_transform * Vector3(4.0, 0, -11)))
	for i in 2: act(n, Vector3(-.8 + i * 1.1, .8, -2.1), Vector3(.9, 1.6, 1.8), "Laufband", func(): Story.train("run", n.global_transform * Vector3(-.8 + i * 1.1, .2, -2.1)))
	act(n, Vector3(.3, .3, -8.4), Vector3(2.4, .7, 3.2), "Seilspringen und Liegestütze", func(): Story.train("rope", n.global_transform * Vector3(.3, 0, -8.4))); act(n, rc + Vector3(3.4, 1.0, 2.4), Vector3(1.6, 2.4, 2.6), "In den Ring (Sparring)", func(): Story.sparring()); act(n, Vector3(-11.1, 1, -6.5), Vector3(.7, 2, 3.6), "Spind (Outfit)", func(): Story.wardrobe())
	Npc.make(n, "Simon", Looks.cast("Simon"), Vector3(-9.2, 0, -1.5), PI, "idle", func(): Story.talk("Simon")); Npc.make(n, "Oleg", Looks.cast("Oleg"), Vector3(-2.2, 0, -7.4), .4, "look", func(): Story.talk("Oleg"))
	for q in [[21, Vector3(1.75, 0, -13.0), PI, "stance"], [22, Vector3(-.6, 0, -9.6), 1.0, "rope"], [23, Vector3(1.6, 0, -9.3), -1.5, "pushup"]]: var x := Npc.make(n, "", Looks.mk(q[0], {"outfit": "gym", "shoes": "shoes02"}, "any"), q[1], q[2], q[3]); x.face = false
	gymring.npc = Npc.make(n, "Denis", Looks.mk(24, {"outfit": "gym", "wrap": true, "name": "Denis"}, "any"), rc + Vector3(1.6, .575, .8), -.5, "stance", func(): Story.sparring(), "Sparring mit Denis"); gymring.npc.face = false
static func _wall(n: Node3D, p: Vector3, s: Vector3) -> void: var sb := StaticBody3D.new(); var c := CollisionShape3D.new(); var bs := BoxShape3D.new(); bs.size = s; c.shape = bs; sb.position = p; sb.add_child(c); n.add_child(sb)
## Eingang in der Gasse neben Lange Strasse 27: Tuer, Treppenhaus, unten der Durchgang ins alte Stahlwerk
func _gymtor(n: Node3D, s: Dictionary) -> void:
	var T: float = s.t; var N := 30; var st := .27; var x1 := -.7 + N * st; var xe := x1 + 1.5; var xm := x1 + .75; var zb := -1.65; var b := MB.new()
	var W := Color(.70, .67, .60); var R := Color(.47, .36, .30); var BT := Color(.40, .39, .38); var hole := [[-1.975, -.825, 0.0, 2.2]]; var unten := [[xm - .6, xm + .6, -T, -T + 2.15]]
	# Waende: oben verputzt, im Keller Backstein
	Furn.wall(b, -2.7, 3.3, 0, 2.6, -.22, -1, hole, W, "plaster"); Furn.wall(b, -.7, 3.3, -T, 0, -.22, -1, [], R, "brick"); Furn.wall(b, 3.3, xe, -T, -.06, -.22, -1, [], R, "brick")
	Furn.wall(b, -2.7, 3.3, 0, 2.6, zb, 1, [], W, "plaster"); Furn.wall(b, -.7, 3.3, -T, 0, zb, 1, [], R, "brick"); Furn.wall(b, 3.3, xe, -T, -.06, zb, 1, unten, R, "brick")
	b.quad(Vector3(-2.7, 0, -.22), Vector3(-2.7, 0, zb), Vector3(-2.7, 2.6, zb), Vector3(-2.7, 2.6, -.22), W, "plaster"); b.quad(Vector3(xe, -T, zb), Vector3(xe, -T, -.22), Vector3(xe, -.06, -.22), Vector3(xe, -.06, zb), R, "brick")
	# Decke folgt der Treppe
	var ya := 2.5; var yb := -T + 2.4; b.quad(Vector3(-2.7, ya, zb), Vector3(-.7, ya, zb), Vector3(-.7, ya, -.22), Vector3(-2.7, ya, -.22), W, "plaster"); b.quad(Vector3(-.7, ya, zb), Vector3(x1, yb, zb), Vector3(x1, yb, -.22), Vector3(-.7, ya, -.22), W, "plaster"); b.quad(Vector3(x1, yb, zb), Vector3(xe, yb, zb), Vector3(xe, yb, -.22), Vector3(x1, yb, -.22), W, "plaster")
	# Laibungen: Haustuer und Durchgang zum Gym
	for q in [[-1.975, 1.0], [-.825, -1.0]]:
		var x: float = q[0]; if q[1] > 0: b.quad(Vector3(x, 0, .06), Vector3(x, 0, -.22), Vector3(x, 2.2, -.22), Vector3(x, 2.2, .06), W, "plaster")
		else: b.quad(Vector3(x, 0, -.22), Vector3(x, 0, .06), Vector3(x, 2.2, .06), Vector3(x, 2.2, -.22), W, "plaster")
	b.quad(Vector3(-1.975, 2.2, -.22), Vector3(-.825, 2.2, -.22), Vector3(-.825, 2.2, .06), Vector3(-1.975, 2.2, .06), W, "plaster")
	b.quad(Vector3(xm - .6, -T, zb), Vector3(xm - .6, -T, -1.92), Vector3(xm - .6, -T + 2.15, -1.92), Vector3(xm - .6, -T + 2.15, zb), R, "brick"); b.quad(Vector3(xm + .6, -T, -1.92), Vector3(xm + .6, -T, zb), Vector3(xm + .6, -T + 2.15, zb), Vector3(xm + .6, -T + 2.15, -1.92), R, "brick"); b.quad(Vector3(xm - .6, -T + 2.15, -1.92), Vector3(xm + .6, -T + 2.15, -1.92), Vector3(xm + .6, -T + 2.15, zb), Vector3(xm - .6, -T + 2.15, zb), R, "brick")
	# Sandsteinfeld mit Tuergewaende an der Stelle des alten Fensters
	var SA := Color(.60, .52, .37); Furn.wall(b, -2.07, .09, -.3, 3.26, .0, 1, [[-1.975, -.825, 0.0, 2.2]], SA, "stone"); b.box(Vector3(-1.4, 2.29, .03), Vector3(1.50, .18, .14), SA.lightened(.18), "stone"); b.box(Vector3(-.74, 1.1, .03), Vector3(.17, 2.2, .14), SA.lightened(.18), "stone"); b.box(Vector3(-2.02, 1.1, .03), Vector3(.10, 2.2, .14), SA.lightened(.18), "stone"); b.box(Vector3(-.28, .22, .02), Vector3(.74, .72, .10), Color(.33, .40, .42), "stone")
	fin(n, b)
	# Boeden, Stufen mit Kantenprofil, Handlauf; gelaufen wird auf einer glatten Schraege
	var k := MB.new(); k.box(Vector3(-1.7, -.10, -.93), Vector3(2.0, .20, 1.46), BT, "stone"); k.box(Vector3(xm, -T - .1, -1.07), Vector3(1.5, .20, 1.76), BT, "stone"); k.box(Vector3(-1.4, -.10, .02), Vector3(1.15, .19, .5), BT, "stone"); k.box(Vector3(-1.4, -.14, .60), Vector3(1.7, .22, .7), BT, "stone")
	for i in range(1, N): var y := -T * i / N; var x := -.7 + (i - .5) * st; k.box(Vector3(x, y - .16, -.935), Vector3(st + .02, .32, 1.43), BT, "stone"); k.box(Vector3(x + st / 2 - .012, y - .004, -.935), Vector3(.035, .014, 1.42), Color(.16, .16, .17), "metal")
	var v0 := Vector3(-.7, .92, -.30); var v1 := Vector3(x1, .92 - T, -.30); k.rod(v0 - Vector3(.5, 0, 0), v0, .021, Color(.55, .08, .06), 12, "metal"); k.rod(v0, v1, .021, Color(.55, .08, .06), 12, "metal"); k.rod(v1, v1 + Vector3(.5, 0, 0), .021, Color(.55, .08, .06), 12, "metal")
	for i in 7: var p := v0.lerp(v1, (i + .5) / 7.0); k.rod(p, p + Vector3(0, -.05, .075), .009, Color(.3, .3, .31), 8, "metal")
	for q in [[-.42, .030, Color(.62, .06, .05)], [-.52, .018, Color(.55, .36, .2)]]: k.rod(Vector3(-.7, ya - .10, zb + .08 - (q[0] + .42) * .8), Vector3(x1, yb - .10, zb + .08 - (q[0] + .42) * .8), q[1], q[2], 10, "metal")
	# Plakate, Schilder, Leuchten
	for i in 4: var x := .9 + i * 1.75; var y := 1.55 - T * (x + .7) / (N * st); Gear.bev(k, Vector3(x, y, zb + .012), Vector3(.62, .86, .02), .004, [Color(.60, .07, .055), Color(.10, .10, .11), Color(.80, .78, .72), Color(.10, .10, .11)][i], "carpet"); sign_(n, Vector3(x, y, zb + .03), ["BOXEN\nMMA\nK1", "FIGHT\nNIGHT", "OHNE FLEISS\nKEIN STAHL", "STAHL\nWERK"][i], [.15, .17, .085, .17][i], Kit.PAPER if i != 2 else Color(.12, .1, .1), 0.0, false)
	k.box(Vector3(xm - .4, yb - .05, -.60), Vector3(1.1, .05, .10), Color(1, .98, .94), "emit3"); k.box(Vector3(-1.7, ya - .05, -.95), Vector3(1.1, .05, .10), Color(1, .98, .94), "emit3"); k.box(Vector3(2.6, ya - .65 * 3.3 - .07, -.95), Vector3(.12, .06, .6), Color(1, .95, .85), "emit3")
	Gear.bev(k, Vector3(-1.0, 2.76, .06), Vector3(2.0, .52, .07), .012, Color(.05, .05, .055), "metal"); Gear.bev(k, Vector3(-2.62, 3.25, .55), Vector3(.05, .75, .95), .012, Color(.05, .05, .055), "metal"); k.rod(Vector3(-2.62, 3.5, 0), Vector3(-2.62, 3.5, .1), .02, Furn.DK, 8, "metal"); k.box(Vector3(xe - .02, -T + 1.75, -.93), Vector3(.02, .42, 1.2), Color(.05, .05, .055), "metal")
	fin(n, k, false); sign_(n, Vector3(-1.0, 2.85, .105), "STAHLWERK", .26, Color(1.0, .25, .16)); sign_(n, Vector3(-1.0, 2.61, .105), "BOXEN & MMA IM KELLER", .10, Kit.PAPER)
	for q in [[.03, PI / 2], [-.03, -PI / 2]]: sign_(n, Vector3(-2.62 + q[0], 3.38, .55), "STAHL\nWERK", .20, Color(1.0, .25, .16), q[1]); sign_(n, Vector3(-2.62 + q[0], 3.0, .55), "Keller", .12, Kit.PAPER, q[1])
	sign_(n, Vector3(xe - .035, -T + 1.75, -.93), "STAHLWERK", .19, Color(1.0, .25, .16), -PI / 2)
	door(n, -1.4, 1.15, 2.2, Color(.20, .21, .23)); lamp(n, Vector3(-1.7, 2.0, -.95), 1.5, 5); lamp(n, Vector3(2.4, -.4, -.95), 1.5, 5.5, Color(1, .93, .82)); lamp(n, Vector3(xm, yb - .4, -1.0), 1.6, 5.5, Color(1, .93, .82)); lamp(n, Vector3(-1.7, 3.1, 1.1), 1.0, 5, Color(1, .8, .6))
	# Kollision
	_wall(n, Vector3(-1.7, -.25, -.7), Vector3(2.0, .5, 2.0)); _wall(n, Vector3(-1.4, -.16, .6), Vector3(1.9, .24, .75)); _wall(n, Vector3(xm, -T - .25, -1.2), Vector3(1.9, .5, 2.2))
	var L := Vector2(N * st, T).length(); var sb := StaticBody3D.new(); var c := CollisionShape3D.new(); var bs := BoxShape3D.new(); bs.size = Vector3(L + .1, .3, 1.7); c.shape = bs; sb.add_child(c); var a := -atan2(T, N * st); sb.basis = Basis(Vector3.BACK, a); sb.position = Vector3(-.7 + N * st / 2, -T / 2, -.93) - sb.basis.y * .15; n.add_child(sb)
	var kz := KellerZone.new(); kz.t = T; kz.xe = xe; n.add_child(kz)
## Im Treppenhaus zaehlt der Gelaendeboden nicht, sonst kaeme man nicht nach unten
class KellerZone extends Node3D:
	var t := 5.0
	var xe := 9.0
	var bo: StaticBody3D
	func _physics_process(_dt: float) -> void:
		var P := G.player; if not is_instance_valid(P): return
		var q := to_local(P.global_position); var drin := q.x > -2.7 and q.x < xe + .3 and q.z > -2.2 and q.z < -.12 and q.y < 1.5 and q.y > -t - 1.0
		if drin == (bo != null): return
		if drin:
			var c: Node = get_parent().get_parent(); bo = c.get_meta("boden", null) if c.has_meta("boden") else null
			if bo: P.add_collision_exception_with(bo); P.keller = [bo.get_rid()]
		else: _raus()
	func _raus() -> void:
		if bo and is_instance_valid(bo) and is_instance_valid(G.player): G.player.remove_collision_exception_with(bo)
		if is_instance_valid(G.player): G.player.keller = []
		bo = null
	func _exit_tree() -> void: _raus()
static func _gym_bau(b: MB, h: float) -> void:
	var P := Color(.10, .105, .115); var RD := Gear.RD
	# Sockel gestrichen, roter Streifen, Leiste
	for q in [[Vector3(-3.15, .62, -15.985), Vector3(16.7, 1.24, .02)], [Vector3(-11.485, .62, -8), Vector3(.02, 1.24, 16)], [Vector3(5.185, .62, -9.15), Vector3(.02, 1.24, 13.7)], [Vector3(-8.2, .62, -.015), Vector3(6.6, 1.24, .02)]]: b.box(q[0], q[1], P, "plaster"); b.box(q[0] + Vector3(0, .65, 0), Vector3(maxf(q[1].x, .03), .05, maxf(q[1].z, .03)), RD, "plaster"); b.box(q[0] - Vector3(0, .57, 0), Vector3(maxf(q[1].x, .05), .10, maxf(q[1].z, .05)), Color(.05, .05, .055), "rubber")
	# Stahltraeger als Doppel-T, Lueftung, Rohre, Sprinkler
	for i in 4: var z := -2.4 - i * 3.9; b.box(Vector3(-3.1, h - .05, z), Vector3(16.6, .025, .2), Color(.24, .25, .27), "metal"); b.box(Vector3(-3.1, h - .33, z), Vector3(16.6, .025, .2), Color(.24, .25, .27), "metal"); b.box(Vector3(-3.1, h - .19, z), Vector3(16.6, .27, .02), Color(.20, .21, .23), "metal"); for k in 12: b.box(Vector3(-10.8 + k * 1.4, h - .19, z), Vector3(.02, .27, .18), Color(.20, .21, .23), "metal")
	b.rod(Vector3(-11.4, h - .62, -6.6), Vector3(5.1, h - .62, -6.6), .20, Color(.62, .63, .65), 22, "metal"); for i in 14: b.torus(Vector3(-11 + i * 1.2, h - .62, -6.6), .205, .012, Color(.7, .71, .73), 22, "metal", Gear.AX)
	for i in 5: var x := -9.6 + i * 3.2; b.box(Vector3(x, h - .84, -6.6), Vector3(.42, .05, .26), Color(.5, .51, .53), "metal"); for k in 5: b.box(Vector3(x, h - .87, -6.69 + k * .045), Vector3(.38, .008, .012), Color(.15, .15, .16), "metal")
	for q in [[-.35, .024, Color(.62, .06, .05)], [-.47, .018, Color(.55, .36, .2)], [-.56, .018, Color(.5, .5, .52)]]: b.rod(Vector3(-11.4, h - .45, q[0] - 14.6), Vector3(5.1, h - .45, q[0] - 14.6), q[1], q[2], 10, "metal"); for i in 9: b.box(Vector3(-10.6 + i * 1.9, h - .43, q[0] - 14.6), Vector3(.03, .08, .06), Color(.4, .4, .42), "metal")
	# Haengeleuchten
	for i in 3: for k in 3: var c := Vector3(-9.2 + i * 6.2, h - .52, -3 - k * 5); Gear.bev(b, c + Vector3(0, .05, 0), Vector3(1.86, .07, .20), .02, Color(.13, .13, .14), "metal"); b.box(c + Vector3(0, .008, 0), Vector3(1.78, .012, .14), Color(1, .98, .94), "emit3"); for x in [-.7, .7]: b.rod(c + Vector3(x, .08, 0), c + Vector3(x, .52, 0), .004, Furn.CH, 5, "chrome")
static func _gym_moebel(b: MB) -> void:
	var P := Color(.10, .105, .115)
	Gear.at(b, Vector3(-2.4, 0, -15.35), 0, func(): Gear.plyo(b)); Gear.at(b, Vector3(-1.05, 0, -15.95), 0, func(): Gear.speedbag(b)); for i in 2: Gear.at(b, Vector3(-9.4 + i * .96, 0, -15.95), 0, func(): Gear.bars(b))
	Gear.at(b, Vector3(-2.9, 0, -5.6), 0, func(): Gear.rope_coil(b)); Gear.at(b, Vector3(-3.0, 0, -12.9), 0, func(): Gear.stool(b)); Gear.at(b, Vector3(-6.7, 0, -.35), PI, func(): Gear.cooler(b)); for q in [[Vector3(-11.45, 3.3, -9.4), PI / 2], [Vector3(5.15, 3.3, -5.0), -PI / 2]]: Gear.at(b, q[0], q[1], func(): Gear.fan(b))
	for i in 8: Gear.at(b, Vector3(-11.22, 0, -4.6 - i * .42), PI / 2, func(): Gear.locker(b, Color(.40, .055, .045) if i % 2 else Color(.16, .17, .18), i + 1))
	# Uebungsmatte, Springseile, Hantelbank frei, Faszienrollen
	Gear.bev(b, Vector3(.3, .02, -8.4), Vector3(3.4, .04, 4.2), .012, Color(.46, .07, .055), "mat"); Gear.bev(b, Vector3(.3, .0415, -8.4), Vector3(2.9, .002, 3.7), .001, Color(.13, .13, .14), "mat"); Gear.tx(b, Vector3(.3, .046, -8.4), Basis(Vector3.RIGHT, -PI / 2), "STAHLWERK", .34, Color(.55, .08, .06))
	for i in 3: b.rod(Vector3(-1.75, .075, -7.0 - i * .2), Vector3(-1.75, .075, -7.0 - i * .2) + Vector3(.5, 0, .02), .075, [Color(.08, .3, .6), Color(.1, .1, .11), Color(.75, .3, .05)][i], 22, "rubber")
	for i in 4: var x := -4.3 + i * .16; b.rod(Vector3(x, 1.85, -15.94), Vector3(x, 1.85, -15.86), .008, Furn.CH, 8, "chrome"); for sd in [-.03, .03]: b.rod(Vector3(x + sd, 1.84, -15.88), Vector3(x + sd * .6, 1.02, -15.88), .0035, [Color(.8, .1, .07), Color(.1, .1, .1), Color(.1, .3, .8), Color(.85, .7, .1)][i], 6, "leather"); b.rod(Vector3(x + sd, 1.72, -15.88), Vector3(x + sd, 1.86, -15.88), .011, Furn.DK, 10, "rubber")
	# Handschuhregal
	Gear.bev(b, Vector3(-5.3, 1.35, -15.85), Vector3(1.3, .03, .26), .006, Color(.45, .30, .17), "wood"); Gear.bev(b, Vector3(-5.3, 1.78, -15.85), Vector3(1.3, .03, .26), .006, Color(.45, .30, .17), "wood"); for k in 2: for i in 5: Gear.glove(b, Vector3(-5.82 + i * .26, 1.366 + k * .43, -15.84), [Gear.RD, Color(.09, .09, .1), Color(.08, .2, .55), Color(.85, .84, .8), Color(.75, .5, .08)][(i + k * 2) % 5], .3 * sin(i * 2.0 + k))
	# Empfang
	Gear.bev(b, Vector3(-9.2, .53, -2.4), Vector3(2.7, 1.06, .62), .02, Color(.12, .12, .13), "metal"); for i in 9: b.box(Vector3(-10.4 + i * .3, .55, -2.715), Vector3(.02, .92, .012), Color(.32, .20, .12), "wood"); b.box(Vector3(-9.2, .98, -2.716), Vector3(2.6, .02, .01), Gear.RD, "emit"); Gear.bev(b, Vector3(-9.2, 1.085, -2.42), Vector3(2.95, .055, .82), .012, Color(.42, .27, .15), "wood"); Gear.tx(b, Vector3(-9.2, .62, -2.735), Basis(Vector3.UP, PI), "STAHLWERK", .26)
	Gear.bev(b, Vector3(-8.5, 1.30, -2.32), Vector3(.52, .33, .025), .008, Furn.DK); b.box(Vector3(-8.5, 1.30, -2.306), Vector3(.49, .30, .002), Color(.12, .3, .5), "emit"); b.rod(Vector3(-8.5, 1.12, -2.33), Vector3(-8.5, 1.2, -2.33), .02, Furn.DK, 10); b.cyl(Vector3(-8.5, 1.112, -2.33), .11, .012, Furn.DK, 20); Gear.bev(b, Vector3(-8.5, 1.122, -2.12), Vector3(.42, .018, .13), .005, Color(.08, .08, .09)); for r in 4: for k in 12: b.box(Vector3(-8.685 + k * .0335, 1.133, -2.165 + r * .03), Vector3(.027, .006, .023), Color(.2, .2, .21))
	Gear.bev(b, Vector3(-9.7, 1.17, -2.4), Vector3(.24, .11, .2), .015, Color(.16, .16, .17)); b.box(Vector3(-9.7, 1.235, -2.36), Vector3(.16, .02, .07), Color(.1, .3, .2), "emit"); b.cyl(Vector3(-10.2, 1.113, -2.5), .045, .1, Color(.85, .85, .82), 18, "tile"); b.torus(Vector3(-10.15, 1.165, -2.5), .03, .006, Color(.85, .85, .82), 14, "tile", Basis(Vector3.RIGHT, PI / 2)); for i in 3: b.box(Vector3(-9.2 + i * .02, 1.115 + i * .004, -2.55), Vector3(.21, .003, .30), Color(.93, .92, .88))
	Gear.bev(b, Vector3(-10.1, 1.1, -.24), Vector3(2.3, 2.2, .42), .01, Color(.17, .17, .18), "wood"); for k in 4: b.box(Vector3(-10.1, .42 + k * .47, -.452), Vector3(2.16, .42, .01), Color(.07, .07, .075)); Gear.bev(b, Vector3(-10.1, .22 + k * .47, -.40), Vector3(2.2, .025, .30), .005, Color(.42, .27, .15), "wood")
	for i in 6: Gear.trophy(b, Vector3(-11.0 + i * .36, 1.645, -.42 + .03 * (i % 2)), 1.0 + .35 * absf(sin(i * 2.1)), i % 3 != 1); b.rod(Vector3(-11.02 + i * .36, 1.175, -.42), Vector3(-11.02 + i * .36, 1.40, -.42), .04, [Color(.1, .3, .7), Color(.8, .4, .05), Color(.2, .6, .25)][i % 3], 16, "leather"); b.rod(Vector3(-11.02 + i * .36, 1.40, -.42), Vector3(-11.02 + i * .36, 1.44, -.42), .032, Color(.9, .9, .88), 14); Gear.bev(b, Vector3(-11.0 + i * .36, .80, -.42), Vector3(.28, .12, .22), .03, [Color(.85, .85, .83), Color(.15, .15, .17), Gear.RD][i % 3], "carpet")
	# Bilder, Uhr, Feuerloescher, Verbandskasten, Steckdosen, Schilder
	for i in 5: var p := Vector3(-11.44, 1.75 + .55 * (i % 2), -8.35 - i * .42); Gear.bev(b, p, Vector3(.03, .46, .36), .006, Color(.05, .05, .055), "wood"); b.box(p + Vector3(.0165, 0, 0), Vector3(.001, .40, .30), Color(.85, .84, .8)); b.box(p + Vector3(.0175, .02, 0), Vector3(.001, .28, .24), Color(.2 + .1 * i, .16, .14)); b.ball(p + Vector3(.012, .08, 0), .035, Color(.62, .42, .32), 10); b.box(p + Vector3(.0185, -.05, 0), Vector3(.001, .13, .13), Color(.55, .1, .08) if i % 2 else Color(.1, .2, .4))
	Gear.bev(b, Vector3(-7.4, 3.35, -15.93), Vector3(1.3, .44, .09), .02, Color(.04, .04, .045), "metal"); b.lathe(Vector3(4.95, .28, -.35), [Vector2(0, 0), Vector2(.075, 0), Vector2(.08, .02), Vector2(.08, .42), Vector2(.05, .50), Vector2(.025, .52), Vector2(.025, .56), Vector2(0, .56)], Color(.78, .05, .04), 20, "leather"); b.rod(Vector3(4.95, .82, -.35), Vector3(4.88, .45, -.28), .012, Furn.DK, 8, "rubber"); Gear.bev(b, Vector3(5.14, 1.7, -1.3), Vector3(.10, .3, .38), .015, Color(.92, .92, .9)); b.box(Vector3(5.088, 1.7, -1.3), Vector3(.002, .16, .05), Color(.05, .55, .2)); b.box(Vector3(5.088, 1.7, -1.3), Vector3(.002, .05, .16), Color(.05, .55, .2))
	for q in [Vector3(5.17, .35, -2.6), Vector3(5.17, .35, -7.4), Vector3(-11.47, .35, -3.6)]: Gear.bev(b, q, Vector3(.012, .08, .15), .004, Color(.9, .9, .88)); for sd in [-.035, .035]: b.rod(q + Vector3(0, 0, sd), q + Vector3(-.0075 * signf(q.x), 0, sd), .021, Color(.75, .75, .73), 14)
	# Sitzbank
	for i in 3: Gear.bev(b, Vector3(-10.5 + i * .11, .45, -6.0), Vector3(.09, .03, 2.3), .006, Color(.55, .36, .20), "wood")
	for z in [-7.0, -5.0]: Gear.tube(b, Vector3(-10.52, .42, z), Vector3(-10.26, .42, z), .035, Gear.BK); Gear.tube(b, Vector3(-10.5, 0, z), Vector3(-10.5, .42, z), .035, Gear.BK); Gear.tube(b, Vector3(-10.28, 0, z), Vector3(-10.28, .42, z), .035, Gear.BK)
	Gear.bev(b, Vector3(-10.4, .59, -5.5), Vector3(.28, .25, .52), .07, Color(.12, .12, .13), "leather"); b.torus(Vector3(-10.4, .70, -5.5), .11, .012, Gear.RD, 16, "leather", Basis(Vector3.UP, PI / 2) * Basis(Vector3.RIGHT, PI / 2), PI); b.box(Vector3(-10.38, .47, -6.6), Vector3(.30, .012, .55), Color(.86, .86, .84), "carpet")
	for q in [[-11.46, -14.0, PI / 2, Color(.1, .1, .11), "STAHLWERK\nFIGHT NIGHT"], [-1.7, -15.96, 0.0, Color(.60, .07, .055), "STAHLWERK BADEN-BADEN"], [-11.46, -11.9, PI / 2, Color(.60, .07, .055), "OHNE FLEISS\nKEIN STAHL"]]:
		var w := 6.0 if q[2] == 0.0 else 1.6; var pp := Vector3(q[0], 3.05 if q[2] == 0.0 else 2.6, q[1]); Gear.bev(b, pp, Vector3(w, .8, .03) if q[2] == 0.0 else Vector3(.03, 1.4, w), .01, q[3], "carpet")
	# Spiegelwand
	for i in 3: var z := -5.55 - i * 2.35; Gear.bev(b, Vector3(5.165, 1.5, z), Vector3(.03, 2.24, 2.32), .008, Color(.12, .12, .13), "metal")
	pass; 
# ---- Netto
func _netto(n: Node3D, s: Dictionary) -> void: NettoIn.build(self, n, s)
# ---- Loft Sophienstrasse 4
func _loft(n: Node3D, s: Dictionary) -> void:
	var b := MB.new(); var h: float = s.h; Furn.shell(b, -.2, 10.6, 11.8, h, s.op, Wohnen.WAND[Wohnen.st("loft", "wand")], "plaster", Wohnen.BODEN[Wohnen.st("loft", "boden")][0], Wohnen.BODEN[Wohnen.st("loft", "boden")][1]); door(n, 1.6, 1.3, 2.4, Color(.08, .09, .10)); b.box(Vector3(5.2, h / 2, -11.74), Vector3(10.7, h, .04), Color(.45, .25, .18), "brick")
	Furn.inner(b, 6.4, -7.4, 10.6, -7.4, h, Furn.WH, "plaster", .9); Furn.inner(b, 6.4, -7.4, 6.4, -11.8, h, Furn.WH); Furn.inner(b, -.2, -8.6, 3.4, -8.6, h, Furn.WH, "plaster", 2.8); Furn.inner(b, 3.4, -8.6, 3.4, -11.8, h, Furn.WH)
	b.box(Vector3(1.6, .008, -10.2), Vector3(3.4, .014, 3.1), Color(.2, .21, .22), "tile"); Furn.at(b, Vector3(1.6, 0, -11.35), 0, func(): Furn.sink(b)); Furn.at(b, Vector3(.3, 0, -9.4), PI / 2, func(): Furn.toilet(b)); b.box(Vector3(2.6, .03, -10.9), Vector3(1.4, .05, 1.4), Color(.3, .31, .32), "stone"); b.box(Vector3(1.6, 1.5, -11.68), Vector3(.9, .9, .02), Color(.6, .65, .67), "chrome"); b.box(Vector3(1.9, 1.1, -10.9), Vector3(.02, 2.0, 1.4), Color(.8, .9, .9), "glass")
	Furn.at(b, Vector3(4.9, 0, -11.3), 0, func(): Furn.kitchen(b, 2.9, Color(.13, .14, .15), Color(.75, .74, .7))); b.box(Vector3(4.9, .46, -9.2), Vector3(2.2, .92, .8), Color(.13, .14, .15)); b.box(Vector3(4.9, .94, -9.2), Vector3(2.5, .05, 1.0), Color(.75, .74, .7), "stone"); for i in 3: b.cyl(Vector3(4.1 + i * .8, .62, -8.3), .18, .06, Furn.WD, 14, "leather"); b.rod(Vector3(4.1 + i * .8, 0, -8.3), Vector3(4.1 + i * .8, .62, -8.3), .025, Furn.CH, 6, "chrome")
	Furn.rug(b, 0, 0, Color.WHITE); Furn.at(b, Vector3(7.2, 0, -3.8), 0, func(): Wohnen.teppich(b, Wohnen.st("loft", "teppich"), 4.2, 3.0); Furn.at(b, Vector3(0, 0, -1.4), 0, func(): Wohnen.sofa(b, Wohnen.st("loft", "sofa"), 2.8)); Furn.at(b, Vector3(0, 0, .1), 0, func(): Wohnen.tisch(b, Wohnen.st("loft", "tisch"))))
	b.box(Vector3(7.2, .25, -.65), Vector3(2.6, .4, .45), Furn.WD, "wood"); Furn.at(b, Vector3(2.2, 0, -5.4), .1, func(): Furn.table(b, 2.0, .95, .75); for i in 4: Furn.at(b, Vector3(-.5 + (i % 2), 0, -.75 if i < 2 else .75), 0.0 if i < 2 else PI, func(): Furn.chair(b, Furn.DK)))
	Furn.at(b, Vector3(8.7, 0, -10.6), 0, func(): Wohnen.bett(b, Wohnen.st("loft", "bett"), 1.8)); b.box(Vector3(10.25, 1.2, -8.8), Vector3(.6, 2.4, 2.2), Furn.WH); for q in [Vector3(10.1, 0, -1.0), Vector3(3.2, 0, -.9)]: Furn.at(b, q, 0, func(): Furn.plant(b, 1.7))
	b.box(Vector3(.0, 1.7, -4.5), Vector3(.03, 1.2, 1.9), Color(.7, .3, .12)); for q in [Vector3(2.2, 0, -5.4), Vector3(4.9, 0, -9.2), Vector3(7.2, 0, -3.8), Vector3(8.7, 0, -9.6), Vector3(1.6, 0, -10)]: Furn.at(b, q, 0, func(): Furn.lampc(b, h, .2, 1.1 if q.z > -9.5 else .5)); lamp(n, q + Vector3(0, h - 1.2, 0), 1.0, 7, Color(1, .87, .7))
	fin(n, b); probe(n, Vector3(5.2, h / 2, -5.9), Vector3(11, h, 12)); _owned(n, "loft", Vector3(8.7, .5, -10.6), Vector3(10.0, 1.2, -8.8), Vector3(1.6, 1.5, -11.5), Vector3(4.0, 1, -11.3))
func _owned(n: Node3D, k: String, bed: Vector3, wd: Vector3, mir: Vector3, fr: Vector3) -> void:
	var need := func(f: Callable) -> void: if k in G.S.own: f.call()
	else: Story.buy_home(k)
	act(n, Vector3(5.2, 1.3, -11.6) if k == "loft" else Vector3(2.6, 1.4, -10.0), Vector3(.9, .9, .5), "Wohnung einrichten", func(): (Wohnen.menu(k) if k in G.S.own else Story.buy_home(k)))
	act(n, bed, Vector3(2, .9, 2.1), "Bett", func(): need.call(Story.sleep)); act(n, wd, Vector3(.9, 2.2, 2.2), "Kleiderschrank", func(): need.call(Story.wardrobe)); act(n, mir, Vector3(1, 1, .4), "Spiegel (Aussehen ändern)", func(): need.call(Story.mirror)); act(n, fr, Vector3(1, 2, .8), "Kühlschrank", func(): need.call(G.ui.inventory))
	if not k in G.S.own: Npc.make(n, "Maklerin", Looks.mk(61 if k == "loft" else 62, {"sex": 1.0, "outfit": "female_elegantsuit01", "hair": "bob01", "shoes": "shoes06", "skin": "young_caucasian_female"}), Vector3(1.8 if k == "loft" else 0.0, 0, -3.0), 0, "idle", func(): Story.buy_home(k), "Wohnung kaufen")
# ---- Villa Lichtentaler Allee
func _villa(n: Node3D, s: Dictionary) -> void:
	var b := MB.new(); var h: float = s.h; Furn.shell(b, -9.6, 9.6, 12.8, h, s.op, Wohnen.WAND[Wohnen.st("villa", "wand")], "plaster", Wohnen.BODEN[Wohnen.st("villa", "boden")][0], Wohnen.BODEN[Wohnen.st("villa", "boden")][1]); door(n, 0, 2.0, 2.7, Color(.05, .055, .06), true); var g := Color(.75, .62, .35)
	Furn.inner(b, 2.6, -8.4, 9.6, -8.4, h, Furn.WH, "plaster", 1.2); Furn.inner(b, 2.6, -8.4, 2.6, -12.8, h, Furn.WH); Furn.inner(b, -9.6, -8.6, -5.4, -8.6, h, Furn.WH, "plaster", 3.4); Furn.inner(b, -5.4, -8.6, -5.4, -12.8, h, Furn.WH)
	for x in [-2.4, 2.4]: b.cyl(Vector3(x, 0, -3.4), .2, h, Color(.88, .86, .82), 18, "stone"); b.lathe(Vector3(x, h - .4, -3.4), [Vector2(.2, 0), Vector2(.34, .3), Vector2(.34, .4)], g, 18, "metal")
	Furn.at(b, Vector3(-6, 0, -4), 0, func(): Wohnen.teppich(b, Wohnen.st("villa", "teppich"), 5.2, 4.0); Furn.at(b, Vector3(0, 0, -1.7), 0, func(): Wohnen.sofa(b, Wohnen.st("villa", "sofa"), 3.2)); Furn.at(b, Vector3(-2.2, 0, .3), PI / 2, func(): Furn.sofa(b, 2.2, Color(.85, .82, .76))); Wohnen.tisch(b, Wohnen.st("villa", "tisch")))
	Furn.at(b, Vector3(6, 0, -4.2), 0, func(): Furn.rug(b, 4.6, 3.6, Color(.35, .08, .07)); Furn.table(b, 3.0, 1.2, .76, Color(.10, .07, .05)); for i in 8: Furn.at(b, Vector3(-1.1 + (i % 4) * .74, 0, -.95 if i < 4 else .95), 0.0 if i < 4 else PI, func(): Furn.chair(b, Color(.1, .07, .05))))
	Furn.at(b, Vector3(-1.4, 0, -12.3), 0, func(): Furn.kitchen(b, 4.8, Furn.WH, Color(.1, .1, .11))); b.box(Vector3(-1.4, .47, -9.6), Vector3(3.2, .94, 1.0), Color(.1, .1, .11), "stone"); b.box(Vector3(-1.4, .96, -9.6), Vector3(3.4, .05, 1.2), Color(.88, .87, .85), "stone"); Furn.at(b, Vector3(1.6, 0, -12.3), 0, func(): Furn.fridge(b, Furn.CH, 2.0))
	Furn.at(b, Vector3(6.2, 0, -11.6), 0, func(): Wohnen.bett(b, Wohnen.st("villa", "bett"), 2.0)); b.box(Vector3(9.2, 1.3, -10.6), Vector3(.7, 2.6, 3.2), Color(.10, .10, .11), "metal"); b.box(Vector3(-7.5, .01, -10.7), Vector3(4.1, .015, 4.1), Color(.15, .16, .17), "tile"); b.lathe(Vector3(-8.2, 0, -11.6), [Vector2(.5, 0), Vector2(.75, .55), Vector2(.68, .56), Vector2(.5, .15), Vector2(0, .12)], Furn.WH, 24, "tile"); Furn.at(b, Vector3(-6.4, 0, -12.4), 0, func(): Furn.sink(b)); b.box(Vector3(-6.4, 1.6, -12.74), Vector3(1.4, 1.0, .02), Color(.6, .65, .67), "chrome")
	Furn.at(b, Vector3(-9.4, 1.8, -4), PI / 2, func(): Furn.tv(b, 2.2)); b.box(Vector3(9.5, 1.9, -4.2), Vector3(.04, 1.6, 2.6), Color(.12, .25, .45)); b.box(Vector3(0, 2.0, -8.0), Vector3(.01, .01, .01), g); for q in [Vector3(-9, 0, -1), Vector3(9, 0, -1), Vector3(-3.3, 0, -.8), Vector3(3.3, 0, -.8)]: Furn.at(b, q, 0, func(): Furn.plant(b, 2.0))
	for q in [Vector3(-6, 0, -4), Vector3(6, 0, -4.2), Vector3(0, 0, -5), Vector3(-1.4, 0, -9.6), Vector3(6, 0, -10.6), Vector3(-7.5, 0, -10.7)]: b.torus(q + Vector3(0, h - .8, 0), .5, .025, g, 24, "metal"); b.torus(q + Vector3(0, h - .8, 0), .5, .012, Color(1, .9, .72), 24, "emit3"); b.rod(q + Vector3(0, h - .8, 0), q + Vector3(0, h, 0), .01, g, 5, "metal"); lamp(n, q + Vector3(0, h - 1.0, 0), 1.3, 8, Color(1, .9, .76))
	fin(n, b); probe(n, Vector3(0, h / 2, -6.4), Vector3(19.4, h, 13)); _owned(n, "villa", Vector3(6.2, .5, -11.6), Vector3(9.0, 1.3, -10.6), Vector3(-6.4, 1.6, -12.5), Vector3(1.6, 1, -12.2))
# ---- Wohnung im Haus Victoria am Leopoldsplatz: Haustuer, Aufzug, 1. Stock mit Balkon zum Platz
func _victoria(n: Node3D, s: Dictionary) -> void:
	var b := MB.new(); b.box(Vector3(0, 1.45, .06), Vector3(2.1, 2.9, .22), Color(.42, .20, .16), "leather"); b.box(Vector3(0, 1.3, .16), Vector3(1.4, 2.6, .10), Color(.10, .08, .07), "wood"); for q: float in [-.35, .35]: b.box(Vector3(q, 1.45, .215), Vector3(.5, 1.9, .015), Color(.08, .09, .10), "dglass"); b.rod(Vector3(q * .25, .95, .27), Vector3(q * .25, 1.5, .27), .018, Color(.8, .65, .3), 8, "metal")
	b.box(Vector3(0, -.1, .55), Vector3(2.0, .26, .9), Color(.5, .47, .44), "stone"); b.box(Vector3(1.28, 1.4, .1), Vector3(.24, .5, .06), Color(.8, .65, .3), "metal"); fin(n, b); sign_(n, Vector3(0, 2.68, .19), "HAUS VICTORIA", .15, Color(.88, .72, .30), 0, false)
	var w := Node3D.new(); w.transform = n.transform.affine_inverse() * OrtLeo._side(Vector2(143.3, -196.6), Vector2(152.7, -191.6)) * Transform3D(Basis(), Vector3(0, OrtLeo.F1 + .05, 0)); n.add_child(w); var o := w.transform
	var W := 10.647; var h := 3.35; var x0 := .45; var x1 := W - .45; var d := 11.0; var mi := W * .5; var wc: Color = Wohnen.WAND[Wohnen.st("victoria", "wand")]; var bo: Array = Wohnen.BODEN[Wohnen.st("victoria", "boden")]; var ho := []; for q: float in [-2.75, 0.0, 2.75]: var br := 1.35 if q == 0 else 1.25; ho.append([mi + q - br * .5, mi + q + br * .5, 0.0, 2.75])
	b = MB.new(); Furn.wall(b, x0, x1, 0, h, -.45, -1, ho, wc, "plaster")
	for q: Array in ho:
		b.quad(Vector3(q[0], 0, -.12), Vector3(q[0], 0, -.45), Vector3(q[0], 2.75, -.45), Vector3(q[0], 2.75, -.12), Furn.WH, "plaster"); b.quad(Vector3(q[1], 0, -.45), Vector3(q[1], 0, -.12), Vector3(q[1], 2.75, -.12), Vector3(q[1], 2.75, -.45), Furn.WH, "plaster"); b.quad(Vector3(q[0], 2.75, -.45), Vector3(q[1], 2.75, -.45), Vector3(q[1], 2.75, -.12), Vector3(q[0], 2.75, -.12), Furn.WH, "plaster"); b.quad(Vector3(q[0], 0, -.12), Vector3(q[1], 0, -.12), Vector3(q[1], 0, -.45), Vector3(q[0], 0, -.45), Furn.WH, "stone"); Furn.glaze(b, (q[0] + q[1]) * .5, q[1] - q[0], 0, 2.75, -.40, Furn.WH)
		for u: float in [q[0] - .18, q[1] + .18]: for k in 5: b.rod(Vector3(u - .14 + k * .07, .03, -.54 - .02 * (k % 2)), Vector3(u - .14 + k * .07, 2.95, -.54 - .02 * (k % 2)), .036, Color(.80, .74, .62), 6, "carpet")
	b.quad(Vector3(x0, 0, -d), Vector3(x1, 0, -d), Vector3(x1, h, -d), Vector3(x0, h, -d), wc, "plaster"); b.quad(Vector3(x0, 0, -.45), Vector3(x0, 0, -d), Vector3(x0, h, -d), Vector3(x0, h, -.45), wc, "plaster"); b.quad(Vector3(x1, 0, -d), Vector3(x1, 0, -.45), Vector3(x1, h, -.45), Vector3(x1, h, -d), wc, "plaster"); b.quad(Vector3(x0, 0, -.45), Vector3(x1, 0, -.45), Vector3(x1, 0, -d), Vector3(x0, 0, -d), bo[0], bo[1]); b.quad(Vector3(x0, h, -d), Vector3(x1, h, -d), Vector3(x1, h, -.45), Vector3(x0, h, -.45), Color(.93, .92, .90), "plaster")
	for q: Array in [[Vector3(mi, h - .05, -.50), Vector3(x1 - x0, .10, .10)], [Vector3(mi, h - .05, -d + .05), Vector3(x1 - x0, .10, .10)], [Vector3(x0 + .05, h - .05, -d * .5), Vector3(.10, .10, d)], [Vector3(x1 - .05, h - .05, -d * .5), Vector3(.10, .10, d)]]: b.box(q[0], q[1], Color(.95, .94, .92)) # Stuck
	Furn.inner(b, x0, -6.6, x1, -6.6, h, wc, "plaster", 4.85); Furn.inner(b, 4.0, -6.6, 4.0, -d, h, wc, "plaster", 1.0); Furn.inner(b, 6.6, -6.6, 6.6, -d, h, wc, "plaster", 1.0)
	fin(w, b)
	b = MB.new(); var st := func(q: String) -> int: return Wohnen.st("victoria", q)
	Furn.at(b, Vector3(3.0, 0, -3.4), 0, func(): Wohnen.teppich(b, st.call("teppich"), 3.8, 3.0)); Furn.at(b, Vector3(3.0, 0, -4.5), 0, func(): Wohnen.sofa(b, st.call("sofa"), 2.5)); Furn.at(b, Vector3(3.0, 0, -3.2), 0, func(): Wohnen.tisch(b, st.call("tisch"))); Furn.at(b, Vector3(.75, 1.25, -2.2), PI / 2, func(): Furn.tv(b, 1.7)); b.box(Vector3(.75, .22, -2.2), Vector3(.42, .44, 2.1), Color(.16, .14, .13), "wood")
	Furn.at(b, Vector3(9.8, 0, -3.8), -PI / 2, func(): Furn.kitchen(b, 3.4, Color(.12, .20, .17), Color(.88, .87, .85))); Furn.at(b, Vector3(9.8, 0, -6.1), -PI / 2, func(): Furn.fridge(b, Furn.CH, 1.95)); b.box(Vector3(7.8, .46, -3.8), Vector3(.8, .92, 2.2), Color(.12, .20, .17)); b.box(Vector3(7.8, .945, -3.8), Vector3(1.0, .05, 2.4), Color(.88, .87, .85), "stone"); for k in 3: b.cyl(Vector3(7.0, .62, -4.5 + k * .7), .18, .07, Color(.55, .30, .16), 14, "leather"); b.rod(Vector3(7.0, 0, -4.5 + k * .7), Vector3(7.0, .62, -4.5 + k * .7), .02, Furn.CH, 6, "chrome")
	Furn.at(b, Vector3(2.0, 0, -9.7), 0, func(): Wohnen.bett(b, st.call("bett"), 1.8)); b.box(Vector3(.80, 1.2, -7.6), Vector3(.6, 2.4, 1.6), Furn.WH); b.box(Vector3(1.105, 1.2, -7.6), Vector3(.012, 2.3, .02), Furn.DK)
	b.box(Vector3(8.4, .008, -8.8), Vector3(3.55, .014, 4.3), Color(.20, .21, .22), "tile"); Furn.at(b, Vector3(9.6, 0, -8.0), -PI / 2, func(): Furn.toilet(b)); Furn.at(b, Vector3(8.0, 0, -10.6), 0, func(): Furn.sink(b)); b.box(Vector3(8.0, 1.6, -10.97), Vector3(1.0, .9, .02), Color(.6, .65, .67), "chrome"); b.lathe(Vector3(9.4, 0, -10.0), [Vector2(.45, 0), Vector2(.68, .55), Vector2(.62, .56), Vector2(.45, .15), Vector2(0, .12)], Furn.WH, 24, "tile")
	b.box(Vector3(5.3, 1.15, -10.95), Vector3(1.3, 2.3, .06), Color(.62, .63, .65), "metal"); b.box(Vector3(5.3, 1.15, -10.91), Vector3(.015, 2.2, .01), Furn.DK); b.box(Vector3(5.3, 2.42, -10.95), Vector3(1.5, .12, .10), Color(.4, .4, .42), "metal"); Furn.at(b, Vector3(9.6, 0, -1.3), 0, func(): Wohnen.deko(b, st.call("deko"), h)); Furn.at(b, Vector3(1.0, 0, -5.9), 0, func(): Furn.plant(b, 1.7))
	for q: Vector3 in [Vector3(3.0, 0, -3.2), Vector3(7.8, 0, -3.8), Vector3(2.2, 0, -8.6), Vector3(5.3, 0, -9.2), Vector3(8.4, 0, -9.0)]: Wohnen.lampe(w, b, st.call("licht"), q, h)
	fin(w, b); probe(w, Vector3(mi, h * .5, -3.5), Vector3(11, h + .8, 7)); probe(w, Vector3(mi, h * .5, -8.9), Vector3(11, h + .8, 5))
	var need := func(f: Callable) -> void: if "victoria" in G.S.own: f.call()
	else: Story.buy_home("victoria")
	var g := func(p: Vector3, y: float) -> void: Sfx.play("door"); G.main.ui.fade(func(): G.player.place(w.global_transform * p, w.global_rotation.y + y))
	act(n, Vector3(0, 1.2, .4), Vector3(1.6, 2.2, .6), "Haus Victoria: Aufzug in den 1. Stock", func(): g.call(Vector3(5.3, .1, -9.8), PI)); act(w, Vector3(5.3, 1.2, -10.9), Vector3(1.4, 2.2, .3), "Aufzug nach unten", func(): Sfx.play("door"); G.main.ui.fade(func(): G.player.place(n.global_transform * Vector3(0, .2, 1.8), n.global_rotation.y)))
	act(w, Vector3(mi, 1.3, -.45), Vector3(1.3, 2.4, .2), "Auf den Balkon", func(): g.call(Vector3(mi, .1, .55), PI)); act(w, Vector3(mi, 1.3, -.1), Vector3(1.3, 2.4, .2), "Zurück in die Wohnung", func(): g.call(Vector3(mi, .1, -1.2), 0.0))
	act(w, Vector3(2.0, .5, -9.7), Vector3(2, .9, 2.1), "Bett", func(): need.call(Story.sleep)); act(w, Vector3(.85, 1.2, -7.6), Vector3(.7, 2.2, 1.6), "Kleiderschrank", func(): need.call(Story.wardrobe)); act(w, Vector3(8.0, 1.5, -10.9), Vector3(1, 1, .4), "Spiegel (Aussehen ändern)", func(): need.call(Story.mirror)); act(w, Vector3(9.7, 1, -6.1), Vector3(.8, 2, .7), "Kühlschrank", func(): need.call(G.ui.inventory)); act(w, Vector3(3.0, .5, -3.2), Vector3(1.2, .7, .8), "Wohnung einrichten", func(): need.call(Wohnen.menu.bind("victoria"))); act(w, Vector3(.8, 1.2, -2.2), Vector3(.4, 1.0, 1.8), "Fernsehen", func(): G.toast.emit(Story.tv()))
	if not "victoria" in G.S.own: Npc.make(w, "Maklerin", Looks.mk(63, {"sex": 1.0, "outfit": "female_elegantsuit01", "hair": "bob01", "shoes": "shoes06", "skin": "young_caucasian_female"}), Vector3(5.6, 0, -5.4), 0, "idle", func(): Story.buy_home("victoria"), "Wohnung kaufen")
	if o == Transform3D(): return
# ---- Restaurant
func _rest(n: Node3D, s: Dictionary) -> void:
	var b := MB.new(); var h: float = s.h; Furn.shell(b, -7, 7, 10.5, h, s.op, Color(.30, .16, .11), "wood", Color(.30, .18, .10), "wood", Color(.85, .80, .70)); door(n, 0, 1.6, 2.4, Color(.1, .2, .13), true); b.box(Vector3(0, 2.6, -10.44), Vector3(14, 1.8, .04), Color(.86, .80, .68), "plaster")
	b.box(Vector3(-2, .55, -8.6), Vector3(6.4, 1.1, .7), Color(.22, .11, .06), "wood"); b.box(Vector3(-2, 1.12, -8.6), Vector3(6.6, .05, .85), Color(.12, .12, .12), "stone"); for k in 3: b.box(Vector3(-2, 1.4 + k * .45, -10.2), Vector3(5.6, .04, .3), Color(.22, .11, .06), "wood"); for i in 22: b.cyl(Vector3(-4.6 + i * .25, 1.42 + k * .45, -10.2), .035, .27, Color.from_hsv(fposmod(i * .31 + k * .2, 1) * .4, .7, .3), 6, "dglass")
	var ti := 0
	for q in [[-4.8, -2.4], [-4.8, -5.4], [4.8, -2.4], [4.8, -5.4], [1.8, -5.6], [4.6, -8.4]]:
		Furn.at(b, Vector3(q[0], 0, q[1]), 0, func(): Furn.table(b, 1.1, .8, .75); b.box(Vector3(0, .755, 0), Vector3(1.0, .008, .7), Color(.6, .08, .07), "carpet"); b.cyl(Vector3(0, .76, 0), .03, .12, Color(.95, .9, .8), 8); b.ball(Vector3(0, .90, 0), .016, Color(1, .75, .3), 6, "emit3"); for a in [-1, 1]: Furn.at(b, Vector3(0, 0, a * .72), 0.0 if a < 0 else PI, func(): Furn.chair(b, Color(.22, .11, .06))))
		if ti in [0, 3, 4]: Npc.make(n, "", Looks.rnd(500 + ti, "npc"), Vector3(q[0], .0, q[1] - .62), 0, "sit").face = false
		else: act(n, Vector3(q[0], .7, q[1]), Vector3(1.4, 1.2, 1.9), "Hinsetzen und bestellen", func(): Story.menu())
		lamp(n, Vector3(q[0], h - 1.2, q[1]), .8, 4.5, Color(1, .74, .45)); Furn.at(b, Vector3(q[0], 0, q[1]), 0, func(): Furn.lampc(b, h, .2, 1.1)); ti += 1
	b.box(Vector3(0, 3.2, .1), Vector3(9, .6, .08), Color(.05, .16, .10)); fin(n, b); probe(n, Vector3(0, h / 2, -5.2), Vector3(14.2, h, 10.6), Color(.25, .2, .15)); sign_(n, Vector3(0, 3.2, .16), "Zum Schwarzwälder", .42, Color(.95, .85, .6)); Npc.make(n, "Wirtin", Looks.mk(71, {"sex": 1.0, "outfit": "female_casualsuit02", "hair": "braid01", "skin": "young_caucasian_female2"}), Vector3(-1.6, 0, -9.4), 0, "idle", func(): Story.menu(), "Bestellen")
# ---- Flughafen-Terminal
func _term(n: Node3D, s: Dictionary) -> void:
	var b := MB.new(); var h: float = s.h; Furn.shell(b, -38, 38, 34, h, s.op, Color(.88, .89, .90), "plaster", Color(.55, .56, .57), "tile", Color(.9, .9, .9)); door(n, 0, 4.4, 2.8, Furn.DK, true); var bl := Color(.05, .2, .45)
	for i in 10:
		var x := -30.0 + i * 4.2 + (22.0 if i > 4 else 0.0); b.box(Vector3(x, .55, -18), Vector3(2.8, 1.1, .7), Color(.82, .83, .85)); b.box(Vector3(x, 1.12, -18), Vector3(3.0, .05, .9), bl); b.box(Vector3(x, 2.6, -18.6), Vector3(2.8, .6, .1), Color(.05, .07, .1)); b.box(Vector3(x, 2.6, -18.54), Vector3(2.6, .45, .01), Color(.15, .35, .7), "emit"); b.box(Vector3(x + 1.7, .2, -18), Vector3(.5, .4, 1.4), Furn.DK, "rubber")
		if i % 3 == 0: Npc.make(n, "", Looks.mk(800 + i, {"sex": 1.0, "outfit": "female_elegantsuit01", "hair": "bob02", "skin": "young_caucasian_female"}), Vector3(x, 0, -18.9), 0, "idle").face = false
	for i in 6: for k in 2: Furn.at(b, Vector3(-28 + i * 5 + (28 if i > 2 else 0), 0, -7 - k * 1.6), PI * k, func(): b.box(Vector3(0, .42, 0), Vector3(3.4, .08, .5), Color(.15, .16, .18), "leather"); b.box(Vector3(0, .75, -.26), Vector3(3.4, .55, .06), Color(.15, .16, .18), "leather"); for x in [-1.4, 1.4]: b.box(Vector3(x, .2, 0), Vector3(.06, .4, .45), Furn.CH, "metal"))
	for i in 6: for k in 4: b.cyl(Vector3(-32 + i * 12.8, 0, -4 - k * 8.6), .22, h, Color(.8, .81, .83), 14, "metal")
	b.box(Vector3(0, 3.5, -20), Vector3(9, 1.5, .15), Color(.03, .035, .045)); fin(n, b); b = MB.new(); for i in 9: for k in 5: Furn.panel_light(b, Vector3(-34 + i * 8.5, h - .03, -4 - k * 6.4), 3, .3)
	fin(n, b, false); for i in 5: for k in 2: lamp(n, Vector3(-30 + i * 15, h - .6, -8 - k * 15), 2.0, 16, Color(.95, .97, 1))
	sign_(n, Vector3(0, 4.0, -19.9), "ABFLUG", .32, Color(1, .8, .2)); sign_(n, Vector3(0, 3.35, -19.9), "PARIS CDG      BOARDING      GATE 3\nLAS VEGAS      VERSPÄTET\nABU DHABI      AUSGEBUCHT", .2, Color(.95, .9, .75)); sign_(n, Vector3(0, 4.45, .16), "FLUGHAFEN KARLSRUHE / BADEN-BADEN", .75, bl); probe(n, Vector3(0, h / 2, -17), Vector3(76.4, h, 34.2), Color(.6, .62, .65))
	Flieger.apron(n); act(n, Vector3(0, 1.2, -20), Vector3(9, 2.4, 1), "Flug buchen", func(): Story.fly()); Npc.make(n, "Viktor Lang", Looks.cast("Manager"), Vector3(4.6, 0, -9), PI * .9, "idle", func(): Story.talk("Manager")); for i in 9: Npc.make(n, "", Looks.rnd(820 + i, "npc"), Vector3(-26 + i * 6.3, 0, -11 - (i * 3) % 6), i * 1.7, "look" if i % 2 else "idle").face = false
# ---- Augustaplatz, Leopoldsplatz
func _plaza(n: Node3D) -> void:
	var w := G.world; var b := MB.new()
	var im := Transform3D(Basis(Vector3.UP, 1.9), Vector3(206, w.height(206, 128), 128)); b.xf = im; b.box(Vector3(0, 1.25, -1), Vector3(3.6, 2.5, 2.2), Color(.65, .12, .08)); b.box(Vector3(0, 1.55, .115), Vector3(2.8, 1.0, .02), Color(.9, .75, .5), "emit"); b.box(Vector3(0, 1.0, .3), Vector3(3.2, .06, .5), Furn.WD, "wood"); b.box(Vector3(0, 2.65, -.6), Vector3(4.2, .12, 3.6), Color(.9, .88, .8)); b.xf = Transform3D(); fin(n, b)
	var im2 := Node3D.new(); im2.transform = im; n.add_child(im2); sign_(im2, Vector3(0, 2.28, .13), "BOMSCHS IMBISS", .32, Color(1, .85, .3)); act(im2, Vector3(0, 1.3, .4), Vector3(3.2, 1.2, .6), "Imbiss", func(): Story.snack())
	var y := func(x: float, z: float) -> Vector3: return Vector3(x, w.height(x, z), z)
	Npc.make(n, "Pedro", Looks.cast("Pedro"), y.call(212.5, 121.0), -2.2, "talk", func(): Story.talk("Pedro")); Npc.make(n, "Bomsch", Looks.cast("Bomsch"), y.call(210.6, 123.2), 1.0, "talk", func(): Story.talk("Bomsch"))
	var dw: World.Chunk = w.chunks.get(Vector2i(0, 0)); if dw: pos["pedro"] = Vector3(212, w.height(212, 122), 122)
static func _basin(b: MB, rx: float, rz: float, h: float, c: Color) -> void:
	for i in 40:
		var a := TAU * i / 40; var e := TAU * (i + 1) / 40; var p := Vector3(cos(a) * rx, 0, sin(a) * rz); var q := Vector3(cos(e) * rx, 0, sin(e) * rz); var u := Vector3(0, h, 0); var ip := p * .95; var iq := q * .95; b.quad(q, p, p + u, q + u, c, "stone"); b.quad(q + u, p + u, ip + u, iq + u, c.lightened(.1), "stone"); b.quad(ip, iq, iq + u, ip + u, c.darkened(.1), "stone"); b.tri(Vector3(0, h * .7, 0), iq + Vector3(0, h * .7, 0), ip + Vector3(0, h * .7, 0), Color(.15, .3, .33), "water")
static func jet(n: Node3D, p: Vector3, h: float, big := false) -> void:
	var g := GPUParticles3D.new(); g.amount = 260 if big else 70; var v := sqrt(2 * 9.8 * h); g.lifetime = 2 * v / 9.8 * .98; var m := ParticleProcessMaterial.new(); m.direction = Vector3.UP; m.spread = 2.2 if big else 4.0; m.initial_velocity_min = v * .9; m.initial_velocity_max = v; m.gravity = Vector3(0, -9.8, 0); m.scale_min = .5; m.scale_max = 1.3; g.process_material = m
	var q := QuadMesh.new(); q.size = Vector2(.30, .55) * (1.6 if big else .45); var s := StandardMaterial3D.new(); s.albedo_color = Color(.86, .93, 1, .34); s.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA; s.billboard_mode = BaseMaterial3D.BILLBOARD_PARTICLES; s.shading_mode = BaseMaterial3D.SHADING_MODE_PER_VERTEX; var gr := GradientTexture2D.new(); gr.fill = GradientTexture2D.FILL_RADIAL; gr.fill_from = Vector2(.5, .5); gr.fill_to = Vector2(.5, 0); gr.width = 32; gr.height = 32; var gg := Gradient.new(); gg.set_color(0, Color.WHITE); gg.set_color(1, Color(1, 1, 1, 0)); gr.gradient = gg; s.albedo_texture = gr; q.material = s; g.draw_pass_1 = q; g.position = p; g.visibility_aabb = AABB(Vector3(-4, -1, -4), Vector3(8, h + 3, 8)); g.preprocess = 3; g.visibility_range_end = 260; n.add_child(g)
# ---- Merkur-Gipfel: Turm + Startrampe
func _merkur(n: Node3D) -> void:
	var w := G.world; var c := Vector3(3108.5, w.height(3108.5, -533.5), -533.5); var b := MB.new(); b.xf = Transform3D(Basis(Vector3.UP, .4), c + Vector3(0, -.4, 0)); var st := Color(.52, .36, .29)
	b.box(Vector3(0, 11.5, 0), Vector3(5.2, 23, 5.2), st, "stone"); b.box(Vector3(0, 1.4, 0), Vector3(6.4, 2.8, 6.4), st.darkened(.1), "stone"); b.box(Vector3(0, 23.3, 0), Vector3(6.4, .6, 6.4), st.lightened(.1), "stone"); for i in 5: for s in [-1, 1]: b.box(Vector3(-2.7 + i * 1.35, 24.2, s * 3.0), Vector3(.7, 1.2, .35), st, "stone"); b.box(Vector3(s * 3.0, 24.2, -2.7 + i * 1.35), Vector3(.35, 1.2, .7), st, "stone")
	for y in [6, 12, 18]: for s in [-1, 1]: b.box(Vector3(0, y, s * 2.62), Vector3(.7, 1.6, .05), Color(.03, .04, .05), "dglass")
	b.xf = Transform3D(); var p := Vector3(3085, w.height(3085, -505), -505); var dir := Vector3(-.5, 0, .85).normalized(); b.xf = Transform3D(Basis(Vector3.UP.cross(dir), Vector3.UP, dir), p); b.box(Vector3(0, .3, -2), Vector3(6, .25, 9), Furn.WD, "wood"); for x in [-2.8, 2.8]: b.box(Vector3(x, .0, -2), Vector3(.2, .8, 9), Furn.WD, "wood")
	b.rod(Vector3(4.5, 0, 1), Vector3(4.5, 6, 1), .05, Furn.CH, 8, "metal"); b.lathe(Vector3(4.5, 5.6, 1), [Vector2(.4, 0), Vector2(.2, 1.6)], Color(1, .35, .05), 12, "two", Basis(Vector3.RIGHT, 1.35)); fin(n, b); var g := Node3D.new(); g.transform = Transform3D(Basis(Vector3.UP.cross(dir), Vector3.UP, dir), p); n.add_child(g); pos["para"] = p; act(g, Vector3(0, 1.2, 0), Vector3(3, 1.8, 3), "Mit dem Gleitschirm starten", func(): Story.para(g.global_transform)); sign_(g, Vector3(-4.2, 2.0, -1), "GLEITSCHIRM-START\nMERKUR 668 m", .3, Kit.PAPER, 0, false)
# ---- Festspielhaus (Alter Bahnhof + Halle) mit Arena
func _fsh(n: Node3D, s: Dictionary) -> void: Fsh.build(self, n)
