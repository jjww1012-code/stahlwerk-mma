class_name VModel
## Fahrzeugmodelle: Karosserie (Loft + Lack-Shader), Raeder, Innenraum, Motorrad, Roller, Bus
static var cache := {}
const DK := Color(.022, .022, .025)
const SPECS := {"car": {"st": "SPORT", "wz": [-1.36, 1.38], "r": .345, "tw": .84, "win": Vector4(-.98, .78, .30, 0), "scr": Vector4(.27, 1.0, -1.55, -.72), "z": 2.27}, "sedan": {"st": "SEDAN", "wz": [-1.36, 1.36], "r": .325, "tw": .81, "win": Vector4(-1.35, .92, .35, 0), "scr": Vector4(.40, 1.02, -1.55, -1.08), "z": 2.22}, "hatch": {"st": "HATCH", "wz": [-1.28, 1.26], "r": .315, "tw": .79, "win": Vector4(-1.62, .90, .12, 0), "scr": Vector4(.36, .98, -1.95, -1.62), "z": 2.0}, "van": {"st": "VAN", "wz": [-1.5, 1.62], "r": .345, "tw": .84, "win": Vector4(.55, 1.70, .02, 0), "scr": Vector4(1.12, 1.92, -2.6, -2.5), "z": 2.46}}
static func shell(k: String) -> ArrayMesh:
	if not cache.has(k): cache[k] = Loft.build({"SPORT": Loft.SPORT, "SEDAN": Loft.SEDAN, "HATCH": Loft.HATCH, "VAN": Loft.VAN}[SPECS[k].st], Loft.car, 84 if k == "car" else 62, 40 if k == "car" else 32)
	return cache[k]
static func paint(k: String, col: Color) -> ShaderMaterial:
	var s: Dictionary = SPECS[k]; var m := ShaderMaterial.new(); m.shader = load("res://shaders/car.gdshader"); m.set_shader_parameter("paint", col); m.set_shader_parameter("wz", Vector2(s.wz[0], s.wz[1])); m.set_shader_parameter("wr", s.r); m.set_shader_parameter("wy", s.r - .01); m.set_shader_parameter("win", s.win); m.set_shader_parameter("scr", s.scr); m.set_shader_parameter("zf", s.z); m.set_shader_parameter("zr", -s.z); return m
static func wheel(r: float, w: float, sport: bool) -> ArrayMesh:
	var key := "w%.3f%s" % [r, sport]
	if cache.has(key): return cache[key]
	var b := MB.new(); var ax := Basis(Vector3(0, 0, 1), -PI / 2); var h := w / 2
	b.lathe(Vector3.ZERO, [Vector2(r * .74, -h), Vector2(r * .93, -h), Vector2(r, -h * .72), Vector2(r, h * .72), Vector2(r * .93, h), Vector2(r * .74, h)], Color(.018, .018, .02), 36, "rubber", ax); b.lathe(Vector3.ZERO, [Vector2(r * .74, h * .98), Vector2(r * .70, h * .8), Vector2(r * .69, -h * .6), Vector2(r * .1, -h * .6)], Color(.10, .10, .11), 32, "two", ax)
	var c := Color(.09, .09, .10) if sport else Color(.62, .63, .65); var n := 10 if sport else 5
	for i in n:
		var a := TAU * i / n; var p := Vector3(h * .55, cos(a) * r * .10, sin(a) * r * .10); var a2 := a + (.10 if sport and i % 2 else -.10 if sport else 0.0); b.rod(p, Vector3(h * .86, cos(a2) * r * .72, sin(a2) * r * .72), .013 if sport else .028, c, 6, "metal")
	b.lathe(Vector3(h * .5, 0, 0), [Vector2(r * .17, -.02), Vector2(r * .17, .02), Vector2(0, .03)], c, 16, "metal", ax); b.torus(Vector3(h * .88, 0, 0), r * .725, .011, Color(.75, .1, .06) if sport else c, 40, "metal", ax); b.lathe(Vector3(-h * .1, 0, 0), [Vector2(0, -.012), Vector2(r * .52, -.012), Vector2(r * .52, .012), Vector2(0, .012)], Color(.42, .42, .44), 28, "metal", ax)
	cache[key] = b.mesh(); return cache[key]
static func car(k: String, col: Color, full := true) -> Node3D:
	var s: Dictionary = SPECS[k]; var n := Node3D.new(); var m := MeshInstance3D.new(); m.name = "shell"; m.mesh = shell(k); m.material_override = paint(k, col); n.add_child(m); var r: float = s.r
	var b := MB.new(); b.box(Vector3(0, .30, 0), Vector3(1.1, .24, s.z * 1.8), DK); for z in s.wz: b.box(Vector3(0, .40, z), Vector3(1.55, .44, .80), Color(.01, .01, .012), "std")
	var py: float = {"car": .27, "sedan": .37, "hatch": .37, "van": .41}[k]
	for q in [[py, s.z + .008, 1.0], [.56, -s.z - .012, -1.0]]: b.box(Vector3(0, q[0], q[1]), Vector3(.535, .125, .014), Color(.03, .03, .03)); b.box(Vector3(0, q[0], q[1] + q[2] * .004), Vector3(.52, .11, .012), Color(.86, .87, .86)); b.box(Vector3(q[2] * .24, q[0], q[1] + q[2] * .005), Vector3(.04, .11, .012), Color(.02, .10, .42)); _plate(n, Vector3(-q[2] * .02, q[0], q[1] + q[2] * .0125), 0.0 if q[2] > 0 else PI)
	var my: float = {"car": .90, "sedan": 1.02, "hatch": 1.02, "van": 1.25}[k]; for q in [1.0, -1.0]: b.ball(Vector3(q * 1.02, my, s.win.y - .02), .10, col, 10, "paint", Vector3(1.05, .62, .7)); b.rod(Vector3(q * .84, my - .06, s.win.y), Vector3(q * .98, my - .02, s.win.y), .018, DK, 6)
	if k == "car":
		b.box(Vector3(0, .165, 2.16), Vector3(1.35, .022, .34), DK, "metal"); for q in [1.0, -1.0]: b.box(Vector3(q * .98, .17, .02), Vector3(.10, .03, 1.75), DK, "metal"); b.cyl(Vector3(q * .52, .30, -2.32), .055, .001, DK, 8)
		for q in [.40, .54]: for e in [1.0, -1.0]: b.lathe(Vector3(e * q, .335, -2.29), [Vector2(.055, .05), Vector2(.055, -.05), Vector2(.044, -.05), Vector2(.040, .04)], Color(.7, .7, .72), 18, "chrome", Basis(Vector3.RIGHT, PI / 2))
		for i in 7: b.box(Vector3(-.54 + i * .18, .24, -2.18), Vector3(.014, .14, .28), DK, "metal")
		b.box(Vector3(0, 1.20, -2.05), Vector3(1.66, .028, .32), DK, "metal"); for q in [.52, -.52]: b.box(Vector3(q, 1.05, -2.02), Vector3(.022, .30, .14), DK, "metal")
		for q in [.83, -.83]: b.box(Vector3(q, 1.17, -2.05), Vector3(.018, .12, .36), DK, "metal")
	var x := b.node(); x.name = "parts"; n.add_child(x)
	for i in 4:
		var w := Node3D.new(); w.name = "w%d" % i; var e := 1.0 if i % 2 == 0 else -1.0; w.position = Vector3(e * s.tw, r, s.wz[1] if i < 2 else s.wz[0]); var sp := MeshInstance3D.new(); sp.name = "s"; sp.mesh = wheel(r, .25 if k == "car" else .21, k == "car"); sp.scale.x = e; w.add_child(sp); n.add_child(w)
	if full and k == "car": n.add_child(_inside())
	return n
## Kennzeichen, nur aus der Naehe gezeichnet
static func _plate(n: Node3D, p: Vector3, y: float) -> void:
	var l := Label3D.new(); var h := absi(int(n.get_instance_id() / 7)) if not n.has_meta("kz") else 0
	if h > 0: n.set_meta("kz", "BAD %s%s %d" % ["ABCDEFGHJKLMNPRSTUVWXYZ"[h % 23], "ABCDEFGHJKLMNPRSTUVWXYZ"[(h / 23) % 23], 100 + (h / 529) % 899])
	l.text = n.get_meta("kz"); l.font = Kit.font(700); l.font_size = 64; l.pixel_size = .00125; l.outline_size = 0; l.modulate = Color(.02, .02, .02); l.position = p; l.rotation.y = y; l.visibility_range_end = 22; l.double_sided = false; l.name = "kz" if y == 0.0 else "kz2"; n.add_child(l)
static func _inside() -> Node3D:
	var b := MB.new(); var lt := Color(.035, .035, .038); var rd := Color(.38, .03, .025)
	b.box(Vector3(0, .24, -.1), Vector3(1.62, .04, 2.4), Color(.03, .03, .032), "carpet"); b.box(Vector3(0, .755, .78), Vector3(1.50, .05, .36), lt, "leather"); b.box(Vector3(0, .68, .66), Vector3(1.50, .16, .20), lt, "leather"); b.box(Vector3(0, .705, .555), Vector3(1.48, .03, .012), rd, "leather"); b.box(Vector3(0, .42, .1), Vector3(.24, .30, 1.4), lt, "leather")
	b.box(Vector3(0, .745, .60), Vector3(.40, .20, .03), Color(.02, .025, .03), "dglass"); b.cyl(Vector3(0, .57, .12), .022, .10, Color(.7, .7, .72), 10, "chrome"); b.ball(Vector3(0, .70, .12), .032, DK, 12, "leather")
	for q in [.40, -.40]: b.box(Vector3(q, .40, -.22), Vector3(.48, .16, .54), lt, "leather"); b.box(Vector3(q, .72, -.52), Vector3(.46, .62, .15), lt, "leather"); b.box(Vector3(q, .72, -.435), Vector3(.24, .56, .02), rd, "leather"); b.box(Vector3(q, 1.06, -.55), Vector3(.24, .12, .10), lt, "leather")
	for q in [1.0, -1.0]: b.box(Vector3(q * .79, .52, .0), Vector3(.05, .40, 1.3), lt, "leather"); b.box(Vector3(q * .765, .60, -.05), Vector3(.05, .06, .60), rd, "leather"); b.rod(Vector3(q * .74, .80, .90), Vector3(q * .55, 1.10, .28), .022, DK, 6)
	b.box(Vector3(0, 1.165, -.36), Vector3(1.12, .02, .80), Color(.02, .02, .022)); b.box(Vector3(0, 1.10, .28), Vector3(.17, .045, .02), DK)
	var n := b.node(); n.name = "inside"; var w := MB.new(); w.torus(Vector3.ZERO, .175, .017, DK, 40, "leather", Basis(Vector3.RIGHT, PI / 2)); w.box(Vector3.ZERO, Vector3(.10, .08, .03), lt, "leather"); for a in [0.0, PI, -PI / 2]: w.rod(Vector3.ZERO, Vector3(cos(a), sin(a), 0) * .17, .012, Color(.3, .3, .32), 6, "metal")
	var s := Node3D.new(); s.name = "steer"; s.position = Vector3(.40, .80, .35); s.rotation.x = .38; var t := w.node(); t.name = "t"; s.add_child(t); n.add_child(s)
	var g := Label3D.new(); g.name = "speed"; g.position = Vector3(.40, .84, .555); g.rotation = Vector3(-.15, PI, 0); g.pixel_size = .00085; g.font_size = 64; g.font = Kit.font(700); g.modulate = Color(1, .95, .9); g.text = "0"; n.add_child(g); return n
## Motorrad: Vorderbau (Gabel, Lenker, Vorderrad) dreht sich getrennt
static func bike(col: Color) -> Node3D:
	var n := Node3D.new(); var b := MB.new(); var K := Color(.05, .05, .055); var ax := Basis(Vector3(0, 0, 1), PI / 2); var gold := Color(.75, .52, .16)
	var fp := func(v: Array) -> PackedVector2Array: return PackedVector2Array([Vector2(0, v[0]), Vector2(v[2] * .55, v[0] + .01), Vector2(v[2] * .9, lerpf(v[0], v[1], .25)), Vector2(v[2], lerpf(v[0], v[1], .55)), Vector2(v[2] * .82, lerpf(v[0], v[1], .85)), Vector2(v[2] * .35, v[1]), Vector2(0, v[1] + .004)])
	for q in [[[[-.98, .86, .93, .03], [-.80, .80, .93, .09], [-.45, .74, .89, .13], [-.12, .70, .86, .12]], col], [[[-.14, .66, .86, .10], [-.02, .62, 1.02, .16], [.20, .62, 1.07, .19], [.36, .66, 1.0, .15], [.44, .74, .92, .08]], col], [[[-.16, .24, .44, .10], [.02, .21, .54, .135], [.22, .30, .74, .16], [.42, .52, .93, .165], [.60, .70, 1.02, .155], [.76, .82, 1.01, .11], [.86, .88, .97, .035]], col]]:
		var mi := MeshInstance3D.new(); mi.mesh = Loft.build(q[0], fp, 36, 24); var m := StandardMaterial3D.new(); m.albedo_color = q[1]; m.metallic = .3; m.roughness = .22; m.clearcoat_enabled = true; m.clearcoat = 1.0; m.clearcoat_roughness = .03; mi.material_override = m; mi.name = "pan"; n.add_child(mi)
	b.box(Vector3(0, .895, -.40), Vector3(.24, .06, .44), Color(.03, .03, .032), "leather"); b.box(Vector3(0, .96, -.72), Vector3(.18, .05, .24), Color(.03, .03, .032), "leather"); b.box(Vector3(0, .45, .06), Vector3(.30, .36, .46), Color(.16, .16, .17), "metal"); for s in [1.0, -1.0]: b.rod(Vector3(s * .13, .42, -.12), Vector3(s * .11, .37, -.70), .032, K, 8, "metal"); b.rod(Vector3(s * .14, .55, -.10), Vector3(s * .13, .82, .42), .03, K, 8, "metal"); b.rod(Vector3(s * .16, .40, -.24), Vector3(s * .27, .40, -.24), .013, Color(.6, .6, .62), 6, "metal"); b.cyl(Vector3(s * .165, .36, .10), .085, .001, K)
	b.lathe(Vector3(-.21, .40, -.50), [Vector2(.055, .26), Vector2(.065, .20), Vector2(.065, -.20), Vector2(.045, -.25), Vector2(.038, -.25), Vector2(.03, 0)], Color(.42, .43, .46), 18, "metal", Basis(Vector3.RIGHT, PI / 2 + .22)); b.rod(Vector3(-.19, .30, -.24), Vector3(-.08, .20, .30), .024, Color(.5, .42, .32), 8, "metal")
	b.box(Vector3(0, .90, -.99), Vector3(.12, .035, .03), Color(1, .05, .03), "emit"); b.box(Vector3(0, .70, -1.0), Vector3(.18, .13, .01), Color(.9, .9, .9)); b.rod(Vector3(0, .84, -.90), Vector3(0, .66, -1.0), .012, K, 6)
	b.quad(Vector3(-.13, 1.02, .66), Vector3(.13, 1.02, .66), Vector3(.09, 1.17, .44), Vector3(-.09, 1.17, .44), Color(.1, .12, .14), "dglass"); b.quad(Vector3(.13, 1.02, .66), Vector3(-.13, 1.02, .66), Vector3(-.09, 1.17, .44), Vector3(.09, 1.17, .44), Color(.1, .12, .14), "dglass"); for s in [1.0, -1.0]: b.box(Vector3(s * .075, .925, .785), Vector3(.07, .03, .03), Color(1, .98, .92), "emit3")
	var bm := b.node(); bm.name = "parts"; n.add_child(bm)
	var f := Node3D.new(); f.name = "front"; f.position = Vector3(0, .98, .42); f.rotation.x = -.40; var c := MB.new(); for s in [1.0, -1.0]: c.rod(Vector3(s * .105, .06, 0), Vector3(s * .105, -.36, 0), .027, gold, 12, "metal"); c.rod(Vector3(s * .105, -.36, 0), Vector3(s * .105, -.70, 0), .021, Color(.55, .55, .57), 10, "chrome"); c.rod(Vector3(s * .09, .03, -.02), Vector3(s * .33, .00, -.14), .014, K, 8, "metal"); c.rod(Vector3(s * .22, .012, -.085), Vector3(s * .345, -.002, -.148), .021, Color(.02, .02, .02), 10, "rubber"); c.rod(Vector3(s * .19, .03, -.02), Vector3(s * .33, .015, -.07), .006, Color(.5, .5, .52), 5, "metal"); c.box(Vector3(s * .30, .19, .10), Vector3(.13, .07, .03), K); c.rod(Vector3(s * .16, .05, .12), Vector3(s * .27, .17, .10), .008, K, 5)
	c.box(Vector3(0, .05, 0), Vector3(.26, .035, .07), K, "metal"); c.box(Vector3(0, -.14, 0), Vector3(.26, .035, .07), K, "metal"); c.box(Vector3(0, .115, .06), Vector3(.17, .10, .02), Color(.03, .05, .07), "dglass"); var cm := c.node(); f.add_child(cm); n.add_child(f)
	var g := Label3D.new(); g.name = "speed"; g.position = Vector3(0, .115, .046); g.rotation = Vector3(-.1, PI, 0); g.pixel_size = .0009; g.font_size = 64; g.font = Kit.font(700); g.text = "0"; f.add_child(g)
	for q in [["wf", f, Vector3(0, -.735, .0), .115], ["wb", n, Vector3(0, .315, -.70), .185]]:
		var w := Node3D.new(); w.name = q[0]; w.position = q[2]; var t := MeshInstance3D.new(); t.name = "s"; t.mesh = _bwheel(q[3], gold); w.add_child(t); q[1].add_child(w)
	return n
static func _bwheel(w: float, c: Color) -> ArrayMesh:
	var b := MB.new(); var r := .315; var ax := Basis(Vector3(0, 0, 1), -PI / 2); var h := w / 2; b.lathe(Vector3.ZERO, [Vector2(r * .70, -h * .7), Vector2(r * .84, -h), Vector2(r * .95, -h * .7), Vector2(r, 0), Vector2(r * .95, h * .7), Vector2(r * .84, h), Vector2(r * .70, h * .7), Vector2(r * .67, 0), Vector2(r * .70, -h * .7)], Color(.02, .02, .022), 40, "rubber", ax)
	for i in 5: for q in [-.12, .12]: var a := TAU * i / 5; b.rod(Vector3(0, cos(a) * .03, sin(a) * .03), Vector3(0, cos(a + q) * r * .70, sin(a + q) * r * .70), .012, c, 6, "metal")
	for x in [-1.0, 1.0]: b.lathe(Vector3(x * h * .55, 0, 0), [Vector2(r * .30, -.003), Vector2(r * .50, -.003), Vector2(r * .50, .003), Vector2(r * .30, .003), Vector2(r * .30, -.003)], Color(.5, .5, .52), 28, "metal", ax)
	b.rod(Vector3(-h - .03, 0, 0), Vector3(h + .03, 0, 0), .028, Color(.3, .3, .32), 10, "metal"); return b.mesh()
static func scooter(col: Color) -> Node3D:
	var n := Node3D.new(); var b := MB.new(); var K := Color(.05, .05, .055); var cr := Color(.8, .8, .82)
	var fp := func(v: Array) -> PackedVector2Array: return PackedVector2Array([Vector2(0, v[0]), Vector2(v[2] * .8, v[0] + .01), Vector2(v[2], lerpf(v[0], v[1], .35)), Vector2(v[2] * .95, lerpf(v[0], v[1], .7)), Vector2(v[2] * .6, v[1]), Vector2(0, v[1] + .005)])
	var mi := MeshInstance3D.new(); mi.mesh = Loft.build([[-.86, .42, .62, .06], [-.72, .34, .72, .19], [-.40, .30, .74, .23], [-.10, .30, .72, .17], [.02, .30, .60, .13]], fp, 30, 22); var m := StandardMaterial3D.new(); m.albedo_color = col; m.roughness = .22; m.clearcoat_enabled = true; m.clearcoat = 1.0; m.clearcoat_roughness = .03; mi.material_override = m; n.add_child(mi)
	b.box(Vector3(0, .26, .16), Vector3(.36, .05, .52), K, "rubber"); b.box(Vector3(0, .775, -.38), Vector3(.30, .09, .66), Color(.16, .08, .04), "leather"); b.box(Vector3(0, .56, -.885), Vector3(.12, .06, .04), Color(1, .05, .03), "emit"); b.box(Vector3(0, .44, -.90), Vector3(.13, .11, .01), Color(.9, .9, .6)); b.rod(Vector3(-.20, .24, -.30), Vector3(-.20, .30, -.72), .045, cr, 12, "chrome"); b.rod(Vector3(-.16, .80, -.76), Vector3(.16, .80, -.76), .010, cr, 6, "chrome"); n.add_child(b.node())
	var f := Node3D.new(); f.name = "front"; f.position = Vector3(0, .92, .44); f.rotation.x = -.28; var c := MB.new(); var sh := [Vector3(-.21, -.02, -.03), Vector3(.21, -.02, -.03), Vector3(.19, -.62, .0), Vector3(-.19, -.62, .0), Vector3(0, .0, .07), Vector3(0, -.64, .10)]
	for q in [[0, 4, 5, 3], [4, 1, 2, 5]]: c.quad(sh[q[0]], sh[q[1]], sh[q[2]], sh[q[3]], col, "two"); c.quad(sh[q[3]], sh[q[2]], sh[q[1]], sh[q[0]], col, "two")
	c.box(Vector3(0, .08, .02), Vector3(.24, .11, .15), col, "paint"); c.lathe(Vector3(0, .09, .10), [Vector2(.075, -.02), Vector2(.075, .01), Vector2(0, .025)], Color(1, .98, .9), 20, "emit", Basis(Vector3.RIGHT, PI / 2)); c.torus(Vector3(0, .09, .11), .078, .008, cr, 24, "chrome", Basis(Vector3.RIGHT, PI / 2)); for s in [1.0, -1.0]: c.rod(Vector3(s * .10, .09, -.02), Vector3(s * .34, .10, -.09), .014, cr, 8, "chrome"); c.rod(Vector3(s * .24, .097, -.062), Vector3(s * .355, .10, -.095), .02, K, 10, "rubber"); c.rod(Vector3(s * .22, .10, -.04), Vector3(s * .28, .30, -.03), .006, cr, 5, "chrome"); c.lathe(Vector3(s * .28, .33, -.03), [Vector2(0, -.01), Vector2(.05, -.01), Vector2(.05, .01), Vector2(0, .012)], K, 14, "std", Basis(Vector3.RIGHT, PI / 2))
	c.rod(Vector3(0, -.3, .06), Vector3(0, -.70, .06), .03, cr, 10, "chrome"); c.lathe(Vector3(0, -.60, .08), [Vector2(.0, .14), Vector2(.10, .10), Vector2(.13, 0)], col, 18, "two", Basis()); f.add_child(c.node()); n.add_child(f)
	var g := Label3D.new(); g.name = "speed"; g.position = Vector3(0, .15, -.02); g.rotation = Vector3(-1.0, PI, 0); g.pixel_size = .0008; g.font_size = 48; g.font = Kit.font(700); g.text = "0"; f.add_child(g)
	for q in [["wf", f, Vector3(0, -.72, .06)], ["wb", n, Vector3(0, .215, -.62)]]:
		var w := Node3D.new(); w.name = q[0]; w.position = q[2]; var t := MeshInstance3D.new(); t.name = "s"; t.mesh = _bwheel(.10, cr); t.scale = Vector3(1, .68, .68); w.add_child(t); q[1].add_child(w)
	return n
## Linienbus (12 m)
static func bus() -> ArrayMesh:
	if cache.has("bus"): return cache.bus
	var b := MB.new(); var L := 12.0; var W := 2.55; var H := 3.05; var wh := Color(.88, .88, .86); var rd := Color(.72, .05, .06); var gl := Color(.02, .025, .03)
	b.box(Vector3(0, .62, 0), Vector3(W, .62, L), rd, "paint"); b.box(Vector3(0, 2.86, 0), Vector3(W - .04, .38, L - .06), wh, "paint"); b.box(Vector3(0, 3.12, -1), Vector3(1.9, .18, 5), Color(.75, .75, .73), "paint"); b.box(Vector3(0, .28, 0), Vector3(W - .3, .2, L - .5), DK)
	for s in [1.0, -1.0]:
		b.box(Vector3(s * (W / 2 - .02), 1.02, 0), Vector3(.05, .22, L - .04), wh, "paint"); for i in 8: b.box(Vector3(s * (W / 2 - .03), 1.90, -L / 2 + .75 + i * 1.5), Vector3(.05, 1.56, 1.42), gl, "dglass")
		for i in 9: b.box(Vector3(s * (W / 2 - .02), 1.90, -L / 2 + .02 + i * 1.495), Vector3(.05, 1.58, .07), DK, "paint")
		for z in [3.35, -3.0]: b.box(Vector3(s * (W / 2 - .10), .62, z), Vector3(.24, .66, 1.18), Color(.01, .01, .01))
	for z in [4.9, .15, -4.6]: b.box(Vector3(-W / 2 - .003, 1.36, z), Vector3(.03, 2.16, 1.22), gl, "dglass"); b.box(Vector3(-W / 2 - .014, 1.36, z), Vector3(.02, 2.16, .05), DK)
	b.box(Vector3(0, 1.72, L / 2 - .01), Vector3(W - .1, 1.9, .05), gl, "dglass"); b.box(Vector3(0, 1.95, -L / 2 + .01), Vector3(W - .3, 1.2, .05), gl, "dglass"); for s in [1.0, -1.0]: b.box(Vector3(s * .98, .72, L / 2 + .01), Vector3(.40, .18, .04), Color(1, .97, .9), "emit"); b.box(Vector3(s * 1.08, .95, -L / 2 - .01), Vector3(.18, .42, .04), Color(.9, .04, .03), "emit"); b.box(Vector3(s * 1.45, 2.3, L / 2 - .05), Vector3(.2, .42, .08), DK)
	b.box(Vector3(0, .42, L / 2 + .02), Vector3(.52, .11, .01), Color(.9, .9, .9)); cache.bus = b.mesh(); return cache.bus
