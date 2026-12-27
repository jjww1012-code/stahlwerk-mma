class_name OrtKur
## Kurhaus mit Kolonnaden, Trinkhalle und Stiftskirche, nach freien Fotos und dem echten Umriss gebaut
const HIDE := [7510277, 141973899, 207216644, 207216643, 264217322, 1391891551, 43326656, 114805398]
const WH := Color(.945, .935, .905)
const WD := Color(.88, .87, .84)
const CO := Color(.93, .90, .80)
const SL := Color(.30, .27, .265)
const PA := Color(.80, .785, .75)
const DG := Color(.05, .06, .07)
const HO := Color(.23, .12, .07)
const GO := Color(.80, .62, .27)
const IR := Color(.06, .065, .07)
const RS := Color(.60, .38, .32)
const ZK := Color(.55, .57, .58)
const BR := Color(.80, .71, .57)
const TK := Color(.76, .45, .33)
const SA := Color(.85, .78, .66)
const ZG := Color(.60, .27, .19)
const RO := Color(.68, .39, .32)
const TW := Color(.52, .37, .30)
const OT := Color(.86, .60, .52)
const DS := Color(.21, .22, .245)
const KU := Color(.38, .58, .50)

static func build(_S: Sites, n: Node3D) -> void:
	kurhaus(n)
	await Engine.get_main_loop().process_frame
	if not is_instance_valid(n): return
	kolonnaden(n)
	await Engine.get_main_loop().process_frame
	if not is_instance_valid(n): return
	trinkhalle(n)
	await Engine.get_main_loop().process_frame
	if not is_instance_valid(n): return
	stiftskirche(n)
	await Engine.get_main_loop().process_frame
	if not is_instance_valid(n): return

# ---------------------------------------------------------------- Helfer
## Achsenkreuz: x laeuft vor der Fassade nach rechts, z zeigt aus der Fassade heraus
static func frame(o: Vector2, x: Vector2, y: float) -> Transform3D:
	return Transform3D(Basis(Vector3(x.x, 0, x.y), Vector3.UP, Vector3(-x.y, 0, x.x)), Vector3(o.x, y, o.y))
static func gy(t: Transform3D, x: float, z: float) -> float:
	var p := t * Vector3(x, 0, z)
	return G.world.height(p.x, p.z)
static func add(n: Node3D, b: MB, vis: float, coll := true, shadow := true) -> MeshInstance3D:
	var m := Sites.fin(n, b, coll)
	m.visibility_range_end = vis
	if not shadow: m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	return m
static func multi(n: Node3D, me: Mesh, xs: Array, vis: float, shadow := true, cs := []) -> void:
	if xs.size() == 0: return
	var m := MultiMesh.new()
	m.transform_format = MultiMesh.TRANSFORM_3D
	m.use_colors = cs.size() > 0
	m.mesh = me
	m.instance_count = xs.size()
	for i in xs.size():
		m.set_instance_transform(i, xs[i])
		if cs.size() > 0: m.set_instance_color(i, cs[i])
	var mi := MultiMeshInstance3D.new()
	mi.multimesh = m
	mi.visibility_range_end = vis
	if not shadow: mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	n.add_child(mi)
static func at(p: Vector3, r := 0.0, s := 1.0) -> Transform3D:
	return Transform3D(Basis(Vector3.UP, r).scaled(Vector3(s, s, s)), p)
static func bx(b: MB, x0: float, x1: float, y0: float, y1: float, z0: float, z1: float, c: Color, m := "std", skip := "") -> void:
	b.box(Vector3((x0 + x1) * .5, (y0 + y1) * .5, (z0 + z1) * .5), Vector3(x1 - x0, y1 - y0, z1 - z0), c, m, skip)
## b.xf auf eine Seite des Rechtecks drehen: 0 vorn, 1 rechts, 2 hinten, 3 links; gibt die Breite zurueck
static func side(b: MB, t: Transform3D, x0: float, x1: float, z0: float, z1: float, k: int) -> float:
	if k == 0:
		b.xf = t * Transform3D(Basis(), Vector3(x0, 0, z1))
		return x1 - x0
	if k == 1:
		b.xf = t * Transform3D(Basis(Vector3.UP, PI * .5), Vector3(x1, 0, z1))
		return z1 - z0
	if k == 2:
		b.xf = t * Transform3D(Basis(Vector3.UP, PI), Vector3(x1, 0, z0))
		return x1 - x0
	b.xf = t * Transform3D(Basis(Vector3.UP, -PI * .5), Vector3(x0, 0, z0))
	return z1 - z0
static func hip(b: MB, x0: float, x1: float, z0: float, z1: float, y: float, h: float, c: Color, m := "brick", under := WD) -> void:
	var r := minf(x1 - x0, z1 - z0) * .5
	var A := Vector3(x0, y, z1)
	var B := Vector3(x1, y, z1)
	var C := Vector3(x1, y, z0)
	var D := Vector3(x0, y, z0)
	if x1 - x0 >= z1 - z0:
		var p := Vector3(x0 + r, y + h, (z0 + z1) * .5)
		var q := Vector3(x1 - r, y + h, (z0 + z1) * .5)
		b.quad(A, B, q, p, c, m)
		b.tri(B, C, q, c, m)
		b.quad(C, D, p, q, c, m)
		b.tri(D, A, p, c, m)
	else:
		var p := Vector3((x0 + x1) * .5, y + h, z1 - r)
		var q := Vector3((x0 + x1) * .5, y + h, z0 + r)
		b.tri(A, B, p, c, m)
		b.quad(B, C, q, p, c, m)
		b.tri(C, D, q, c, m)
		b.quad(D, A, p, q, c, m)
	b.quad(D, C, B, A, under, "std")
## Satteldachstueck, First laeuft in z
static func gable(b: MB, cx: float, hw: float, y: float, h: float, z0: float, z1: float, c: Color, m := "brick") -> void:
	b.quad(Vector3(cx + hw, y, z1), Vector3(cx + hw, y, z0), Vector3(cx, y + h, z0), Vector3(cx, y + h, z1), c, m)
	b.quad(Vector3(cx - hw, y, z0), Vector3(cx - hw, y, z1), Vector3(cx, y + h, z1), Vector3(cx, y + h, z0), c, m)
## Gesims aus gestapelten Leisten [Ausladung, Hoehe]
static func corn(b: MB, x0: float, x1: float, z0: float, z1: float, y: float, l: Array, c: Color, m := "plaster") -> float:
	for q: Array in l:
		var o: float = q[0]
		var h: float = q[1]
		bx(b, x0 - o, x1 + o, y, y + h, z0 - o, z1 + o, c, m)
		y += h
	return y
## Fenster auf der Wand (Ebene z)
static func fen(b: MB, x: float, y: float, w: float, h: float, z: float, c: Color, m := "plaster") -> void:
	b.box(Vector3(x, y + h * .5, z + .03), Vector3(w + .3, h + .3, .06), c, m, "b")
	b.box(Vector3(x, y - .2, z + .09), Vector3(w + .5, .12, .18), c, m, "b")
	b.box(Vector3(x, y + h * .5, z + .035), Vector3(w, h, .06), DG, "dglass", "b")
	b.box(Vector3(x, y + h * .5, z + .07), Vector3(.06, h, .04), WH, "std", "b")
	b.box(Vector3(x, y + h * .66, z + .07), Vector3(w, .05, .04), WH, "std", "b")
## Flacher Bogen: Feld x0..x1 zwischen Kaempfer und y1, Oeffnung 2*half breit, Stich rise
static func seg(b: MB, x0: float, x1: float, half: float, spring: float, rise: float, y1: float, z: float, dep: float, c: Color, m: String, k := 10) -> void:
	var cx := (x0 + x1) * .5
	var R := (half * half + rise * rise) / (2.0 * rise)
	var cy := spring + rise - R
	for f: float in [0.0, 1.0]:
		var zz := z - dep * f
		if f < .5:
			b.quad(Vector3(x0, spring, zz), Vector3(cx - half, spring, zz), Vector3(cx - half, y1, zz), Vector3(x0, y1, zz), c, m)
			b.quad(Vector3(cx + half, spring, zz), Vector3(x1, spring, zz), Vector3(x1, y1, zz), Vector3(cx + half, y1, zz), c, m)
		else:
			b.quad(Vector3(cx - half, spring, zz), Vector3(x0, spring, zz), Vector3(x0, y1, zz), Vector3(cx - half, y1, zz), c, m)
			b.quad(Vector3(x1, spring, zz), Vector3(cx + half, spring, zz), Vector3(cx + half, y1, zz), Vector3(x1, y1, zz), c, m)
	b.quad(Vector3(x0, spring, z - dep), Vector3(cx - half, spring, z - dep), Vector3(cx - half, spring, z), Vector3(x0, spring, z), c, m)
	b.quad(Vector3(cx + half, spring, z - dep), Vector3(x1, spring, z - dep), Vector3(x1, spring, z), Vector3(cx + half, spring, z), c, m)
	for i in k:
		var a := -half + 2.0 * half * i / k
		var e := -half + 2.0 * half * (i + 1) / k
		var p := Vector3(cx + a, cy + sqrt(maxf(0.0, R * R - a * a)), z)
		var q := Vector3(cx + e, cy + sqrt(maxf(0.0, R * R - e * e)), z)
		var d := Vector3(0, 0, dep)
		b.quad(p, q, Vector3(q.x, y1, z), Vector3(p.x, y1, z), c, m)
		b.quad(q - d, p - d, Vector3(p.x, y1, z - dep), Vector3(q.x, y1, z - dep), c, m)
		b.quad(q, p, p - d, q - d, c.darkened(.12), m)
		var up := Vector3(0, .34, .06)
		b.quad(p + Vector3(0, .03, .06), q + Vector3(0, .03, .06), q + up, p + up, c.lightened(.18), m)
## Korinthisches Kapitell, unten Radius r, Hoehe h
static func capital(b: MB, y: float, r: float, h: float, c: Color) -> void:
	b.lathe(Vector3(0, y, 0), [Vector2(r * 1.12, 0), Vector2(r * 1.16, h * .05), Vector2(r * .98, h * .1), Vector2(r, h * .5), Vector2(r * 1.3, h * .86)], c.darkened(.06), 16, "std")
	for row in 2:
		for i in 8:
			var a := TAU * (i + row * .5) / 8.0
			var d := Vector3(cos(a), 0, sin(a))
			var s := Vector3(-sin(a), 0, cos(a)) * r * .34
			var y0 := y + h * (.1 + row * .28)
			var p := d * r * 1.02 + Vector3(0, y0, 0)
			var q := d * r * (1.2 + row * .06) + Vector3(0, y0 + h * .27, 0)
			var t := d * r * (1.48 + row * .06) + Vector3(0, y0 + h * .3, 0)
			b.quad(p + s, p - s, q - s * .9, q + s * .9, c, "two")
			b.quad(q + s * .9, q - s * .9, t - s * .35, t + s * .35, c.lightened(.1), "two")
	for i in 4:
		var a := TAU * (i + .5) / 4.0
		b.ball(Vector3(cos(a) * r * 1.55, y + h * .78, sin(a) * r * 1.55), r * .24, c, 6, "std")
	b.box(Vector3(0, y + h * .93, 0), Vector3(r * 2.75, h * .14, r * 2.75), c, "std")
## Saeule mit attischer Basis, Gesamthoehe h
static func column(b: MB, h: float, r: float, c: Color, k := 20) -> void:
	var ch := r * 2.3
	b.box(Vector3(0, r * .16, 0), Vector3(r * 2.8, r * .32, r * 2.8), c, "std", "d")
	b.lathe(Vector3.ZERO, [Vector2(r * 1.36, r * .32), Vector2(r * 1.42, r * .45), Vector2(r * 1.32, r * .6), Vector2(r * 1.12, r * .72), Vector2(r * 1.2, r * .86), Vector2(r * 1.02, r * .98), Vector2(r, r * 1.3), Vector2(r * .99, h * .35), Vector2(r * .86, h - ch)], c, k, "plaster")
	b.xf = b.xf * Transform3D(Basis(), Vector3(0, h - ch, 0))
	capital(b, 0, r * .87, ch, c)
## Gaslaterne auf Mast, eine Haube
static func lantern(b: MB, o: Vector3, s: float) -> void:
	b.lathe(o, [Vector2(.09 * s, 0), Vector2(.19 * s, .46 * s)], Color(1, .87, .62), 6, "emit")
	b.lathe(o + Vector3(0, .46 * s, 0), [Vector2(.24 * s, 0), Vector2(.2 * s, .06 * s), Vector2(.1 * s, .2 * s), Vector2(.03 * s, .24 * s), Vector2(.05 * s, .3 * s), Vector2(0, .38 * s)], IR, 6, "metal")
	b.lathe(o - Vector3(0, .1 * s, 0), [Vector2(.02 * s, 0), Vector2(.1 * s, .1 * s)], IR, 6, "metal")
	for i in 6:
		var a := TAU * i / 6.0
		b.rod(o + Vector3(cos(a) * .095, 0, sin(a) * .095) * s, o + Vector3(cos(a) * .2 * s, .46 * s, sin(a) * .2 * s), .009 * s, IR, 3, "metal")
static func post(b: MB) -> void:
	b.lathe(Vector3.ZERO, [Vector2(.2, 0), Vector2(.2, .1), Vector2(.13, .16), Vector2(.12, .7), Vector2(.15, .76), Vector2(.07, .9), Vector2(.05, 3.1), Vector2(.085, 3.16), Vector2(.05, 3.24), Vector2(.04, 3.4)], IR, 10, "metal")
	b.rod(Vector3(-.32, 3.05, 0), Vector3(.32, 3.05, 0), .015, IR, 5, "metal")
	lantern(b, Vector3(0, 3.5, 0), 1.25)
## Grosser Kandelaber vor dem Kurhaus
static func candelabra(b: MB) -> void:
	Gear.prism(b, Vector3.ZERO, [Vector2(1.0, -.6), Vector2(1.0, .18), Vector2(.8, .3), Vector2(.7, .36), Vector2(.66, .98), Vector2(.78, 1.08), Vector2(.78, 1.2), Vector2(0, 1.2)], RS, 8, "stone", Basis(), PI / 8.0)
	b.lathe(Vector3(0, 1.2, 0), [Vector2(.5, 0), Vector2(.44, .12), Vector2(.3, .22), Vector2(.17, .4), Vector2(.13, .6), Vector2(.2, .72), Vector2(.12, .85), Vector2(.1, 1.7), Vector2(.17, 1.8), Vector2(.09, 1.92), Vector2(.075, 2.9), Vector2(.15, 3.0), Vector2(.2, 3.12), Vector2(.08, 3.24), Vector2(.06, 3.9)], IR, 12, "metal")
	for i in 5:
		var a := TAU * i / 5.0
		var d := Vector3(cos(a), 0, sin(a))
		var p := Vector3(0, 4.2, 0) + d * .1
		var pts := [p, Vector3(0, 4.05, 0) + d * .42, Vector3(0, 4.2, 0) + d * .74, Vector3(0, 4.52, 0) + d * .82]
		for k in 3: b.rod(pts[k], pts[k + 1], .03, IR, 6, "metal")
		lantern(b, Vector3(0, 4.62, 0) + d * .82, 1.05)
	lantern(b, Vector3(0, 5.25, 0), 1.15)
	b.rod(Vector3(0, 5.05, 0), Vector3(0, 5.2, 0), .04, IR, 6, "metal")

# ---------------------------------------------------------------- Kurhaus
static func kdoor(b: MB, x: float, w: float, h: float, z: float) -> void:
	b.box(Vector3(x, h * .5, z + .05), Vector3(w + .4, h + .2, .1), WD, "plaster", "bd")
	b.box(Vector3(x, h * .5, z + .07), Vector3(w, h, .1), HO, "wood", "bd")
	b.box(Vector3(x, h * .8, z + .11), Vector3(w * .86, h * .3, .05), Color(.62, .43, .16), "emit", "b")
	for i in 5: b.box(Vector3(x - w * .36 + i * w * .18, h * .8, z + .14), Vector3(.035, h * .3, .02), GO, "metal", "b")
	for i in 4: b.box(Vector3(x, h * (.69 + i * .073), z + .14), Vector3(w * .86, .035, .02), GO, "metal", "b")
	for s: float in [-1.0, 1.0]:
		b.box(Vector3(x + s * w * .235, h * .42, z + .11), Vector3(w * .32, h * .36, .04), DG, "dglass", "b")
		b.box(Vector3(x + s * w * .235, h * .1, z + .12), Vector3(w * .32, h * .11, .04), HO.lightened(.1), "wood", "b")
		b.rod(Vector3(x + s * .07, h * .28, z + .17), Vector3(x + s * .07, h * .42, z + .17), .018, GO, 6, "metal")
static func pilaster(b: MB, x: float, w: float, h: float, z: float, c: Color) -> void:
	b.box(Vector3(x, h * .5, z + .08), Vector3(w, h, .16), c, "plaster", "b")
	b.box(Vector3(x, .18, z + .11), Vector3(w + .14, .36, .22), c, "plaster", "b")
	b.box(Vector3(x, h - .12, z + .13), Vector3(w + .24, .24, .26), c, "plaster", "b")
	b.box(Vector3(x, h - .42, z + .1), Vector3(w + .1, .09, .2), c, "plaster", "b")
## Fluegel mit Halbsaeulen, Glasfeldern und Giebel in der Mitte
static func kwing(b: MB, t: Transform3D, x0: float, x1: float, z1: float, cols: Array) -> void:
	b.xf = t
	var cx := (x0 + x1) * .5
	bx(b, x0, x1, -3.2, 4.4, z1 - 14.0, z1 - .35, WH, "plaster", "t")
	bx(b, x0, x1, -3.2, .5, z1 - .4, z1, WD, "stone", "b")
	bx(b, x0, x1, 3.75, 4.75, z1 - .5, z1 + .02, WH, "plaster", "b")
	var y := corn(b, x0, x1, z1 - 14.0, z1, 4.75, [[.12, .12], [.45, .1], [.55, .14]], WH)
	hip(b, x0 - .6, x1 + .6, z1 - 14.6, z1 + .6, y, 3.4, SL)
	var ps := [x0 + .3]
	ps.append_array(cols)
	ps.append(x1 - .3)
	ps.sort()
	for i in ps.size() - 1:
		var a: float = ps[i]
		var e: float = ps[i + 1]
		var w := e - a - .7
		if w < .8: continue
		b.box(Vector3((a + e) * .5, 2.12, z1 - .3), Vector3(w, 3.25, .06), Color(.10, .09, .07), "dglass", "b")
		b.box(Vector3((a + e) * .5, 3.35, z1 - .26), Vector3(w, .75, .04), Color(.34, .24, .12), "emit", "b")
		for k in 4: b.box(Vector3(a + .35 + w * k / 3.0, 2.12, z1 - .24), Vector3(.07, 3.25, .08), WH, "std", "b")
		for q: float in [.53, 2.92, 3.72]: b.box(Vector3((a + e) * .5, q, z1 - .24), Vector3(w, .07, .08), WH, "std", "b")
	for q: float in cols:
		b.cyl(Vector3(q, .5, z1 - .02), .33, 2.95, WH, 14, "plaster", .29)
		b.box(Vector3(q, .6, z1), Vector3(.86, .2, .86), WH, "plaster")
		b.box(Vector3(q, 3.55, z1), Vector3(.84, .2, .84), WH, "plaster")
		b.lathe(Vector3(q, 3.3, z1 - .02), [Vector2(.29, 0), Vector2(.42, .16)], WH, 12, "plaster")
	# Giebel
	var gw := 5.6
	b.tri(Vector3(cx - gw, y, z1 + .3), Vector3(cx + gw, y, z1 + .3), Vector3(cx, y + 2.9, z1 + .3), WH, "plaster")
	gable(b, cx, gw + .5, y - .1, 3.25, z1 - 7.0, z1 + .75, SL)
	for s: float in [-1.0, 1.0]:
		var o := b.xf
		b.xf = o * Transform3D(Basis(Vector3(0, 0, 1), -s * atan2(3.25, gw + .5)), Vector3(cx + s * (gw + .5) * .5, y + 1.5, z1 + .55))
		b.box(Vector3.ZERO, Vector3(7.0, .24, .5), WH, "plaster")
		b.xf = o
	b.box(Vector3(cx, y + .1, z1 + .5), Vector3(gw * 2.0 + .7, .2, .5), WH, "plaster")
	for i in 8:
		var a := PI * i / 8.0
		var e := PI * (i + 1) / 8.0
		b.tri(Vector3(cx, y + .5, z1 + .34), Vector3(cx + cos(a) * 1.45, y + .5 + sin(a) * 1.45, z1 + .34), Vector3(cx + cos(e) * 1.45, y + .5 + sin(e) * 1.45, z1 + .34), Color(.55, .42, .2), "emit")
		b.quad(Vector3(cx + cos(a) * 1.4, y + .5 + sin(a) * 1.4, z1 + .37), Vector3(cx + cos(a) * 1.75, y + .5 + sin(a) * 1.75, z1 + .37), Vector3(cx + cos(e) * 1.75, y + .5 + sin(e) * 1.75, z1 + .37), Vector3(cx + cos(e) * 1.4, y + .5 + sin(e) * 1.4, z1 + .37), WD, "plaster")
	for i in 3:
		var a := PI * (i + 1) / 4.0
		b.rod(Vector3(cx, y + .5, z1 + .37), Vector3(cx + cos(a) * 1.4, y + .5 + sin(a) * 1.4, z1 + .37), .03, WH, 4)
static func kbody(b: MB, t: Transform3D, x0: float, x1: float, z0: float, z1: float, h: float, rh: float, sides: Array) -> void:
	b.xf = t
	bx(b, x0, x1, -4.0, h, z0, z1, WH, "plaster", "td")
	var y := corn(b, x0, x1, z0, z1, h, [[.1, .15], [.45, .22]], WH)
	hip(b, x0 - .5, x1 + .5, z0 - .5, z1 + .5, y, rh, SL)
	for k: int in sides:
		var w := side(b, t, x0, x1, z0, z1, k)
		var c := int(w / 4.2)
		for i in c:
			var x := w * (i + .5) / c
			fen(b, x, 1.9, 1.3, 2.4, 0, WD)
			if h > 7.0: fen(b, x, 5.3, 1.3, 1.6, 0, WD)
	b.xf = t
static func kurhaus(n: Node3D) -> void:
	var t := frame(Vector2(-100.28, -100.935), Vector2(-.32105, -.94706), 0)
	t.origin.y = gy(t, 0, 10) + 1.15
	var b := MB.new()
	b.xf = t
	var P := 4.37
	# Mittelbau hinter dem Portikus
	var bz := -4.9
	for i in 7:
		var c := (i - 3) * P
		if i % 2 == 1:
			b.arch_wall(c - P * .5, c + P * .5, 0, 4.4, bz, .88, 2.55, .4, WH, "plaster", 12)
			b.box(Vector3(c, 1.75, bz - .36), Vector3(1.8, 3.5, .06), DG, "dglass", "b")
			for s: float in [-1.0, 0.0, 1.0]: b.box(Vector3(c + s * .84, 1.25, bz - .28), Vector3(.12, 2.5, .1), HO, "wood", "b")
			b.box(Vector3(c, 2.52, bz - .28), Vector3(1.76, .14, .12), HO, "wood", "b")
			b.box(Vector3(c, .35, bz - .28), Vector3(1.7, .7, .08), HO, "wood", "b")
			for k in 3:
				var a := PI * (k + 1) / 4.0
				b.rod(Vector3(c, 2.56, bz - .28), Vector3(c + cos(a) * .86, 2.56 + sin(a) * .86, bz - .28), .025, HO, 4, "wood")
		else: bx(b, c - P * .5, c + P * .5, 0, 4.4, bz - .3, bz, WH, "plaster", "btlrd")
		b.box(Vector3(c, 7.25, bz + .02), Vector3(1.55, 1.6, .08), WD, "plaster", "b")
		b.box(Vector3(c, 7.25, bz + .04), Vector3(1.2, 1.25, .08), DG, "dglass", "b")
		b.box(Vector3(c, 7.25, bz + .09), Vector3(.05, 1.25, .03), HO, "wood", "b")
		b.box(Vector3(c, 7.25, bz + .09), Vector3(1.2, .05, .03), HO, "wood", "b")
	bx(b, -15.3, 15.3, 4.4, 10, bz - .3, bz, WH, "plaster", "btlrd")
	for i in 8: pilaster(b, (i - 3.5) * P, .95, 9.1, bz, WH)
	for s: float in [-1.0, 1.0]: bx(b, minf(s * 15.3, s * 15.85), maxf(s * 15.3, s * 15.85), 0, 10, bz - .3, bz, WH, "plaster", "bt")
	bx(b, -15.85, 15.85, -4, 10, -25, bz - .28, WH, "plaster", "ftd")
	b.box(Vector3(0, 5.0, bz + .03), Vector3(31.7, .1, .06), WD, "plaster", "b")
	# Gebaelk, Fries, Kranzgesims, Dach
	bx(b, -15.95, 15.95, 9.1, 10, -1.12, 0, WH, "plaster")
	bx(b, -15.99, 15.99, 9.55, 9.62, -1.16, .04, WD, "plaster")
	for s: float in [-1.0, 1.0]: bx(b, minf(s * 14.8, s * 15.95), maxf(s * 14.8, s * 15.95), 9.1, 10, bz, -1.12, WH, "plaster", "fb")
	for i in 8: bx(b, (i - 3.5) * P - .3, (i - 3.5) * P + .3, 9.5, 10, bz, -1.12, WH, "plaster", "fbt")
	bx(b, -15.9, 15.9, 10, 10.95, -25, -.05, Color(.84, .60, .47), "plaster", "t")
	b.box(Vector3(0, 9.97, -2.9), Vector3(31.0, .04, 4.0), WD, "plaster", "t")
	for q: float in [10.0, 10.89]: bx(b, -15.95, 15.95, q, q + .06, -25.05, 0, CO, "plaster")
	var y := corn(b, -15.9, 15.9, -25, -.05, 10.95, [[.12, .12], [.3, .1], [1.5, .16], [1.62, .2]], CO)
	hip(b, -17.7, 17.7, -26.8, 1.75, y, 5.8, SL, "brick", CO)
	bx(b, -15.85, 15.85, -4, 8.6, -52.2, -25, WH, "plaster", "ftd")
	hip(b, -16.4, 16.4, -53, -20, 8.6, 3.6, SL)
	# Seitenteile mit den Casino-Tueren
	for s: float in [-1.0, 1.0]:
		var x0 := minf(s * 15.85, s * 27.7)
		var x1 := maxf(s * 15.85, s * 27.7)
		var zz := -52.2 if s < 0 else -40.5
		b.xf = t
		bx(b, x0, x1, -4, 7.3, zz, -5.35, WH, "plaster", "td")
		for q: float in [17.2, 20.9, 24.6]: kdoor(b, s * q, 1.6, 3.7, -5.35)
		b.xf = t * Transform3D(Basis(), Vector3(0, 0, -5.35))
		for q: float in [19.05, 22.75, 27.1]: pilaster(b, s * q, .8, 6.0, 0, WH)
		b.xf = t
		bx(b, x0, x1, 6.0, 6.12, -5.4, -5.22, WD, "plaster", "b")
		bx(b, x0, x1, 4.35, 4.43, -5.4, -5.27, WD, "plaster", "b")
		var yy := corn(b, x0, x1, zz, -5.35, 7.0, [[.1, .16], [.4, .12], [.55, .16]], WH)
		hip(b, x0 - (13.0 if s > 0 else .65), x1 + (.65 if s > 0 else 13.0), zz - .6, -4.95, yy, 3.9, SL)
	var tw := t * Transform3D(Basis(), Vector3(0, -.65, 0))
	kwing(b, tw, -69.15, -27.72, 1.8, [-66.0, -62.25, -58.5, -54.75, -51.0, -47.15, -43.4, -39.55, -35.6, -31.6])
	kwing(b, tw, 27.7, 71.2, 2.66, [32.1, 36.05, 40.05, 43.95, 47.8, 51.7, 55.5, 59.3, 63.0, 66.85, 70.7])
	kbody(b, t, -69.15, -27.72, -52.2, -12.2, 7.6, 3.6, [2, 3])
	kbody(b, t, 27.7, 71.2, -40.5, -11.4, 7.2, 3.6, [1, 2])
	kbody(b, t, -38.5, 14, -63.9, -52.2, 8.4, 2.6, [1, 3])
	kbody(b, t, -38.5, -7.4, -93.4, -63.9, 8.4, 4.0, [1, 2, 3])
	# Terrasse, Stufen, Beete
	bx(b, -27.7, 27.7, -3, 0, -5.35, 1.3, PA, "stone", "bd")
	bx(b, -15.85, 15.85, -.02, .02, -4.9, .1, WD, "tile", "bd")
	for s: float in [-1.0, 1.0]:
		for i in 6: bx(b, minf(s * 17.7, s * 27.7), maxf(s * 17.7, s * 27.7), -3, -.17 * (i + 1), 1.3, 1.3 + .36 * (i + 1), PA, "stone", "bd")
		bx(b, minf(s * 15.9, s * 17.7), maxf(s * 15.9, s * 17.7), -3, .1, 1.3, 3.3, PA.lightened(.1), "stone", "bd")
		b.box(Vector3(s * 16.8, .12, 2.3), Vector3(1.6, .06, 1.8), Color(.16, .11, .07), "mat", "d")
		b.rod(Vector3(s * 17.9, .9, 1.2), Vector3(s * 17.9, -.1, 3.4), .025, IR, 6, "metal")
		b.rod(Vector3(s * 17.9, 0, 1.2), Vector3(s * 17.9, .9, 1.2), .025, IR, 6, "metal")
		b.rod(Vector3(s * 17.9, -1.0, 3.4), Vector3(s * 17.9, -.1, 3.4), .025, IR, 6, "metal")
	bx(b, -15.9, 15.9, -3, -.95, 1.3, 3.9, Color(.17, .12, .08), "mat", "bd")
	add(n, b, 900.0)
	# Feines ohne Kollision
	b = MB.new()
	b.xf = t
	for s: float in [-1.0, 1.0]:
		bx(b, minf(s * 1.2, s * 15.7), maxf(s * 1.2, s * 15.7), -1.0, .05, 1.5, 2.2, Color(.12, .20, .08), "mat", "bd")
	for i in 17:
		var x := (i - 8) * 1.9
		b.rod(Vector3(x, 0, 1.15), Vector3(x, .85, 1.15), .016, IR, 5, "metal")
	for q: float in [.45, .85]: b.rod(Vector3(-15.2, q, 1.15), Vector3(15.2, q, 1.15), .014, IR, 5, "metal")
	add(n, b, 170.0, false, false)
	b = MB.new()
	column(b, 9.1, .46, WH, 24)
	var xs := []
	for i in 8: xs.append(t * at(Vector3((i - 3.5) * P, 0, -.56)))
	multi(n, b.mesh(), xs, 700.0)
	for i in 8: Sites._wall(n, t * Vector3((i - 3.5) * P, 2, -.56), Vector3(.8, 4, .8))
	# Fries: Greifen-Ornament stark vereinfacht
	b = MB.new()
	b.lathe(Vector3(0, 0, .01), [Vector2(.25, 0), Vector2(.21, .04), Vector2(.15, .02)], CO, 10, "std", Basis(Vector3.RIGHT, PI * .5))
	b.ball(Vector3(0, 0, .02), .1, Color(.74, .36, .25), 6, "std", Vector3(1, 1, .4))
	for s: float in [-1.0, 1.0]:
		b.quad(Vector3(s * .5, -.3, .03), Vector3(s * .5 + .13, -.05, .03), Vector3(s * .5, .32, .03), Vector3(s * .5 - .13, -.05, .03), CO, "std")
		b.quad(Vector3(s * .33 - .09, -.33, .03), Vector3(s * .33 + .09, -.33, .03), Vector3(s * .33 + .05, .02, .03), Vector3(s * .33 - .05, .02, .03), CO, "std")
		b.box(Vector3(s * .33, .12, .03), Vector3(.13, .13, .03), CO, "std", "b")
	xs = []
	for i in 27: xs.append(t * at(Vector3((i - 13) * 1.165, 10.475, -.04)))
	for i in 20:
		xs.append(t * at(Vector3(15.91, 10.475, -1.0 - i * 1.165), PI * .5))
		xs.append(t * at(Vector3(-15.91, 10.475, -1.0 - i * 1.165), -PI * .5))
	multi(n, b.mesh(), xs, 260.0, false)
	b = MB.new()
	b.box(Vector3(0, -.09, .55), Vector3(.2, .18, 1.1), CO, "std", "bt")
	b.box(Vector3(.37, -.02, .6), Vector3(.4, .04, .85), Color(.72, .60, .36), "std", "bt")
	xs = []
	for i in 43: xs.append(t * at(Vector3((i - 21) * .745, 11.17, .2)))
	for i in 33:
		xs.append(t * at(Vector3(16.15, 11.17, -.4 - i * .745), PI * .5))
		xs.append(t * at(Vector3(-16.15, 11.17, -.4 - i * .745), -PI * .5))
	multi(n, b.mesh(), xs, 260.0, false)
	# Kandelaber
	b = MB.new()
	candelabra(b)
	xs = []
	for q: Vector2 in [Vector2(-12.8, 13), Vector2(12.8, 13), Vector2(-38, 11), Vector2(38, 11), Vector2(-60, 11), Vector2(60, 11)]:
		var p := t * Vector3(q.x, 0, q.y)
		p.y = G.world.height(p.x, p.z)
		xs.append(Transform3D(t.basis, p))
		Sites._wall(n, p + Vector3(0, 1.5, 0), Vector3(1.4, 4, 1.4))
	multi(n, b.mesh(), xs, 380.0)
	for i in 2: Sites.lamp(n, (xs[i] as Transform3D).origin + Vector3(0, 5.6, 0), 1.3, 16, Color(1, .86, .62))
	# Blumen im Beet
	var r := RandomNumberGenerator.new()
	r.seed = 11
	xs = []
	var cs := []
	for i in 104:
		var x := r.randf_range(1.3, 15.6) * (1.0 if i % 2 == 0 else -1.0)
		var front := i % 3 > 0
		xs.append(t * at(Vector3(x, -.88 if front else .0, r.randf_range(2.7, 3.7) if front else r.randf_range(1.5, 2.3)), r.randf() * TAU, r.randf_range(.8, 1.5)))
		cs.append([Color(.92, .92, .82), Color(.22, .36, .12), Color(.80, .16, .20), Color(.30, .44, .16), Color(.93, .80, .30)][i % 5])
	for s: float in [-1.0, 1.0]:
		for i in 9:
			xs.append(t * at(Vector3(s * 16.8 + r.randf_range(-.6, .6), .35, 2.3 + r.randf_range(-.7, .7)), r.randf() * TAU, 1.7))
			cs.append(Color(.93, .78, .16) if i % 2 == 0 else Color(.24, .42, .14))
	multi(n, tuft(), xs, 130.0, false, cs)
	var lab := Node3D.new()
	lab.transform = t
	n.add_child(lab)
	Sites.sign_(lab, Vector3(-21.6, 6.55, -5.2), "K U R H A U S", .72, Color(.68, .52, .25), 0, false)
	Sites.sign_(lab, Vector3(-20.9, 5.0, -5.2), "CASINO", .28, Color(.55, .42, .22), 0, false)
static var _tuft: ArrayMesh
static func tuft() -> ArrayMesh:
	if _tuft: return _tuft
	var b := MB.new()
	for i in 3:
		var a := TAU * i / 3.0
		b.ball(Vector3(cos(a) * .15, .08 + .05 * (i % 2), sin(a) * .15), .11, Color(1, 1, 1) if i % 2 == 0 else Color(.8, .85, .75), 6)
	_tuft = b.mesh()
	return _tuft

# ---------------------------------------------------------------- Kolonnaden
## Schaukelt das Gelaende mit: x-Achse steigt um dy pro Meter, Senkrechte bleiben senkrecht
static func slope(a: Vector2, x: Vector2, l: float) -> Transform3D:
	var t := frame(a, x, 0)
	var h0 := gy(t, 0, 2)
	var h1 := gy(t, l, 2)
	t.origin.y = h0 + .12
	t.basis.x.y = (h1 - h0) / l
	return t
static func goods(b: MB, x: float, w: float, k: int) -> void:
	var pal := [Color(.70, .10, .10), Color(.12, .25, .35), Color(.82, .76, .62), Color(.45, .15, .30), Color(.85, .55, .15), Color(.18, .35, .25)]
	var bc: Color = pal[k % 6]
	b.box(Vector3(x, 1.95, -1.05), Vector3(w, 2.2, .05), bc.lerp(Color(.9, .8, .6), .5).darkened(.38), "emit", "bdt")
	b.box(Vector3(x, .8, -.6), Vector3(w, .06, 1.0), CO, "wood", "d")
	if k % 3 == 0:
		for i in 2:
			var p := Vector3(x - w * .22 + i * w * .44, .83, -.55)
			var c: Color = pal[(k + i + 1) % 6]
			b.lathe(p, [Vector2(.1, .05), Vector2(.1, .7), Vector2(.19, .8), Vector2(.13, 1.12), Vector2(.2, 1.38), Vector2(.16, 1.5), Vector2(.05, 1.55)], c, 8)
			b.ball(p + Vector3(0, 1.68, 0), .1, Color(.86, .74, .62), 8, "std", Vector3(.85, 1.2, .95))
	else:
		for j in 2:
			b.box(Vector3(x, 1.35 + j * .55, -.8), Vector3(w * .92, .03, .3), Color(.75, .7, .6), "wood")
			for i in 6: b.box(Vector3(x - w * .4 + i * w * .16, 1.48 + j * .55 + .02 * (i % 2), -.8), Vector3(.17, .2 + .06 * ((i + k) % 2), .16), pal[(i + j + k) % 6], "std", "bd")
	b.box(Vector3(x, 1.94, -.05), Vector3(w, 2.2, .015), Color(.8, .88, .88), "glass")
static func row(n: Node3D, t: Transform3D, l: float, bays: int, dep: float, names: Array, seedk: int) -> void:
	var b := MB.new()
	b.xf = t
	var w := l / bays
	bx(b, 0, l, -1.6, 0, 0, 3.5, Color(.62, .61, .59), "tile", "b")
	bx(b, 0, l, -1.6, 3.6, -dep, -1.1, CO, "plaster", "td")
	bx(b, 0, l, -.3, .22, -.3, .03, RS, "stone", "bd")
	bx(b, 0, l, .22, .78, -.3, 0, CO, "plaster", "b")
	bx(b, 0, l, 3.08, 3.6, -1.1, .02, CO, "plaster", "b")
	bx(b, 0, l, 3.02, 3.1, -.2, .1, WH, "plaster", "b")
	bx(b, 0, l, 3.6, 4.12, -.3, 0, CO, "plaster", "b")
	for x: float in [.0, l - .1]: bx(b, x, x + .1, -1.6, 3.6, -1.1, 0, CO, "plaster", "td")
	for i in bays + 1:
		var x := i * w
		b.box(Vector3(x, 1.7, .02), Vector3(.44, 2.9, .3), CO, "plaster", "b")
		b.box(Vector3(x, 1.7, .18), Vector3(.24, 2.0, .03), CO.lightened(.3), "plaster", "b")
		b.box(Vector3(x, 2.98, .06), Vector3(.58, .18, .4), WH, "plaster", "b")
		b.box(Vector3(x, .5, .06), Vector3(.52, .56, .36), CO, "plaster", "b")
		# geschwungene Dachstuetze
		var p := Vector3(x, 2.5, .2)
		for k in 4:
			var u := (k + 1) / 4.0
			var q := Vector3(x, 2.5 + 1.02 * sin(u * PI * .5), .2 + 3.1 * (1.0 - cos(u * PI * .5)))
			b.rod(p, q, .035, WH, 5, "metal")
			p = q
		b.rod(Vector3(x, 3.95, .1), Vector3(x, 3.52, 3.45), .035, WH, 4, "metal")
	for i in bays:
		var c := (i + .5) * w
		if i % 3 == 1:
			var dx := c + w * .5 - .85
			b.box(Vector3(dx, 1.35, -.12), Vector3(1.05, 2.7, .08), HO.darkened(.2), "wood", "b")
			b.box(Vector3(dx, 1.5, -.07), Vector3(.78, 2.1, .03), Color(.24, .2, .14), "dglass", "b")
			b.box(Vector3(dx, 2.85, -.1), Vector3(1.05, .4, .05), Color(.6, .48, .26), "emit", "b")
			goods(b, c - .62, w - 1.75, i + seedk)
			for s: float in [-1.0, 1.0]: b.box(Vector3(c - .62 + s * (w - 1.75) * .5, 1.93, -.03), Vector3(.08, 2.3, .1), IR, "metal", "b")
			bx(b, dx - .73, dx - .53, .2, 3.08, -.3, .045, CO, "plaster", "b")
		else:
			goods(b, c, w - .55, i + seedk)
			for s: float in [-1.0, 0.0, 1.0]: b.box(Vector3(c + s * (w - .55) * .5, 1.93, -.03), Vector3(.07, 2.3, .1), IR, "metal", "b")
			for q: float in [.81, 3.05]: b.box(Vector3(c, q, -.03), Vector3(w - .5, .07, .1), IR, "metal", "b")
		b.box(Vector3(c, 3.33, .05), Vector3(w * .7, .3, .06), [Color(.13, .22, .17), Color(.35, .08, .08), Color(.12, .13, .2)][(i + seedk) % 3], "std", "b")
		if i % 2 == 0:
			b.rod(Vector3(c, 3.75, 1.7), Vector3(c, 3.3, 1.7), .012, IR, 4)
			b.ball(Vector3(c, 3.18, 1.7), .13, Color(1, .9, .7), 8, "emit")
	# Dach: Zink, Unterseite weisse Bretter
	var ov := .45
	b.quad(Vector3(-ov, 3.5, 3.6), Vector3(l + ov, 3.5, 3.6), Vector3(l + ov, 4.95, -dep * .5), Vector3(-ov, 4.95, -dep * .5), ZK, "zinc")
	b.quad(Vector3(l + ov, 3.6, -dep - .3), Vector3(-ov, 3.6, -dep - .3), Vector3(-ov, 4.95, -dep * .5), Vector3(l + ov, 4.95, -dep * .5), ZK, "zinc")
	b.quad(Vector3(-ov, 4.05, 0), Vector3(l + ov, 4.05, 0), Vector3(l + ov, 3.46, 3.58), Vector3(-ov, 3.46, 3.58), WH, "std")
	for e: float in [-ov, l + ov]:
		var A := Vector3(e, 3.5, 3.6)
		var B := Vector3(e, 3.6, -dep - .3)
		var C := Vector3(e, 4.95, -dep * .5)
		if e > 0: b.tri(A, B, C, CO, "plaster")
		else: b.tri(B, A, C, CO, "plaster")
	var sn := int(l / .8)
	for i in sn + 1:
		var x := l * i / sn
		b.rod(Vector3(x, 3.52, 3.6), Vector3(x, 4.97, -dep * .5), .018, ZK.lightened(.15), 3, "metal")
	b.rod(Vector3(-ov, 3.47, 3.68), Vector3(l + ov, 3.47, 3.68), .075, WH, 8, "metal")
	var bw := side(b, t, 0, l, -dep, 0, 2)
	for i in bays: fen(b, bw * (i + .5) / bays, 1.3, 1.2, 1.3, 0, WH)
	add(n, b, 420.0)
	var lab := Node3D.new()
	lab.transform = t
	n.add_child(lab)
	for i in names.size():
		if names[i] != "": Sites.sign_(lab, Vector3((i + .5) * w, 3.33, .09), names[i], .2, Color(.93, .82, .52), 0, false)
## Eckpavillon mit Pyramidendach
static func pavilion(n: Node3D, t: Transform3D, w: float, d: float, nm: String) -> void:
	var b := MB.new()
	b.xf = t
	bx(b, 0, w, -2, 4.6, -d, 0, CO, "plaster", "td")
	bx(b, -.04, w + .04, -2, .3, -d - .04, .04, RS, "stone", "td")
	var y := corn(b, 0, w, -d, 0, 4.4, [[.08, .3], [.3, .1], [.42, .14]], WH)
	hip(b, -.8, w + .8, -d - .8, .8, y, 2.4, ZK, "zinc", WH)
	b.lathe(Vector3(w * .5, y + 2.3, -d * .5), [Vector2(.2, 0), Vector2(.1, .2), Vector2(.2, .4), Vector2(0, .8)], ZK, 10, "zinc")
	for k in 4:
		var u := side(b, t, 0, w, -d, 0, k)
		var c := maxi(2, int(u / 2.6))
		for i in c + 1:
			var x := clampf(u * i / c, .24, u - .24)
			b.box(Vector3(x, 2.35, .05), Vector3(.46, 4.1, .14), CO.lightened(.15), "plaster", "b")
			b.box(Vector3(x, 4.25, .09), Vector3(.6, .2, .22), WH, "plaster", "b")
		for i in c:
			var x := u * (i + .5) / c
			var g := u / c - .8
			b.box(Vector3(x, 2.2, .02), Vector3(g + .16, 2.96, .06), IR, "metal", "b")
			b.box(Vector3(x, 2.2, .035), Vector3(g, 2.8, .06), Color(.16, .14, .11), "dglass", "b")
			b.box(Vector3(x, 3.2, .05), Vector3(g, .7, .05), Color(.42, .33, .18), "emit", "b")
			b.box(Vector3(x, 2.83, .08), Vector3(g, .06, .04), WH, "std", "b")
			b.box(Vector3(x, 2.2, .08), Vector3(.05, 2.8, .04), WH, "std", "b")
	add(n, b, 420.0)
	if nm != "":
		var lab := Node3D.new()
		lab.transform = t
		n.add_child(lab)
		Sites.sign_(lab, Vector3(w * .5, 4.12, .17), nm, .26, Color(.42, .30, .14), 0, false)
static func kolonnaden(n: Node3D) -> void:
	var o := Vector2(-37.19, -44.17)
	var X := Vector2(.93495, -.35478)
	var Z := Vector2(.35478, .93495)
	# Suedreihe, Schaufenster zur Kastanienallee (Blick nach Norden)
	row(n, slope(o + X * 64.77 - Z * 5.43, -X, 64.77), 64.77, 20, 5.42, ["", "Station Kurhaus", "", "", "Eismanufaktur", "", "", "Kaffeerösterei Rubin", "", "", "Sanatkar", "", "", "MBT & Joya", "", "", "", "Confiserie", "Rumpelmayer", ""], 0)
	pavilion(n, slope(o + X * 71.38 - Z * 5.81, -X, 6.6), 6.6, 6.45, "")
	pavilion(n, slope(o - Z * 6.0, -X, 6.47), 6.47, 6.37, "RUMPELMAYER")
	# Nordreihe
	row(n, slope(o + X * 14.86 - Z * 30.6, X, 28.1), 28.1, 9, 5.75, ["", "Tourist-Information", "", "", "", "Eppli im Kurgarten", "", "", ""], 3)
	pavilion(n, slope(o + X * 5.1 - Z * 30.6, X, 9.7), 9.7, 13.2, "TOURIST-INFORMATION")
	row(n, slope(o + X * 56.34 - Z * 30.43, X, 8.8), 8.8, 3, 5.75, ["", "", ""], 5)
	pavilion(n, slope(o + X * 65.2 - Z * 30.04, X, 6.2), 6.2, 6.45, "")
	# Kastanien, Gaslaternen, Baenke, Caféstuehle
	var f := frame(o, X, 0)
	var tr := []
	var la := []
	var be := []
	var st := []
	for k in 2:
		var z := -9.9 if k == 0 else -26.2
		for i in 10:
			var x := 3.0 + i * 6.6
			var p := f * Vector3(x, 0, z)
			p.y = G.world.height(p.x, p.z) - .1
			tr.append(Transform3D(Basis(Vector3.UP, i * 2.1 + k).scaled(Vector3(.82, .86, .82) * (1.0 + .06 * (i % 3))), p))
			var cy := StaticBody3D.new()
			var sh := CollisionShape3D.new()
			var cs := CylinderShape3D.new()
			cs.radius = .28
			cs.height = 5.0
			sh.shape = cs
			cy.position = p + Vector3(0, 2.4, 0)
			cy.add_child(sh)
			n.add_child(cy)
			if i == 9: continue
			var q := f * Vector3(x + 3.3, 0, z)
			q.y = G.world.height(q.x, q.z)
			if i % 2 == k: la.append(Transform3D(f.basis, q))
			elif i % 4 < 2: be.append(Transform3D(f.basis * Basis(Vector3.UP, PI if k == 0 else 0.0), q))
			else:
				for j in 3:
					var a := TAU * j / 3.0 + i
					var g := q + Vector3(cos(a) * .85, 0, sin(a) * .85)
					st.append(Transform3D(Basis(Vector3.UP, -a - PI * .5), g))
	var kd := G.world.flora.kinds
	if kd.size() > 2: multi(n, kd[2], tr, 420.0)
	var b := MB.new()
	post(b)
	multi(n, b.mesh(), la, 260.0)
	for i in range(0, la.size(), 3): Sites.lamp(n, (la[i] as Transform3D).origin + Vector3(0, 3.6, 0), 1.0, 11, Color(1, .84, .58))
	b = MB.new()
	for i in 4: b.box(Vector3(0, .45, -.18 + i * .12), Vector3(1.8, .03, .09), WH)
	for i in 3: b.box(Vector3(0, .6 + i * .13, -.27 - i * .03), Vector3(1.8, .09, .03), WH)
	for s: float in [-1.0, 1.0]:
		b.box(Vector3(s * .75, .22, 0), Vector3(.05, .44, .4), IR, "metal")
		b.box(Vector3(s * .75, .66, -.3), Vector3(.05, .46, .05), IR, "metal")
	multi(n, b.mesh(), be, 120.0)
	b = MB.new()
	for i in 4: b.box(Vector3(0, .45, -.15 + i * .1), Vector3(.42, .02, .07), WH)
	for i in 4: b.box(Vector3(-.15 + i * .1, .72, -.24), Vector3(.05, .42, .02), WH)
	for s: float in [-1.0, 1.0]:
		b.rod(Vector3(s * .19, 0, .2), Vector3(s * .19, .95, -.26), .012, IR, 5, "metal")
		b.rod(Vector3(s * .19, 0, -.26), Vector3(s * .19, .45, .18), .012, IR, 5, "metal")
	b.cyl(Vector3(0, .72, .85), .4, .025, WH, 14)
	b.cyl(Vector3(0, 0, .85), .03, .72, IR, 6, "metal")
	multi(n, b.mesh(), st, 80.0, false)

# ---------------------------------------------------------------- Trinkhalle
## Wandbild als schlichte Farbflaechen (kein Foto)
static func fresco(b: MB, x: float, y: float, w: float, h: float, z: float, k: int) -> void:
	var sky := [Color(.42, .50, .56), Color(.60, .48, .36), Color(.24, .29, .40), Color(.50, .55, .50)][k % 4] as Color
	var hill := [Color(.24, .30, .20), Color(.30, .24, .18), Color(.20, .27, .28)][k % 3] as Color
	var x0 := x - w * .5
	var x1 := x + w * .5
	b.box(Vector3(x, y + h * .5, z + .03), Vector3(w + .34, h + .34, .06), SA, "stone", "b")
	b.box(Vector3(x, y + h * .5, z + .05), Vector3(w + .1, h + .1, .06), GO.darkened(.35), "metal", "b")
	b.quad(Vector3(x0, y, z + .085), Vector3(x1, y, z + .085), Vector3(x1, y + h, z + .085), Vector3(x0, y + h, z + .085), sky, "plaster")
	var m := x0 + w * (.25 + .5 * fposmod(k * .37, 1.0))
	b.tri(Vector3(x0, y + h * .3, z + .09), Vector3(x1, y + h * .3, z + .09), Vector3(m, y + h * .74, z + .09), hill.lightened(.18), "plaster")
	b.quad(Vector3(x0, y, z + .095), Vector3(x1, y, z + .095), Vector3(x1, y + h * (.3 + .1 * (k % 2)), z + .095), Vector3(x0, y + h * (.4 - .1 * (k % 2)), z + .095), hill, "plaster")
	if k % 2 == 0: # Burg auf dem Huegel
		b.quad(Vector3(m - .16, y + h * .64, z + .1), Vector3(m + .16, y + h * .64, z + .1), Vector3(m + .16, y + h * .86, z + .1), Vector3(m - .16, y + h * .86, z + .1), Color(.55, .45, .36), "plaster")
	for i in 3: # Figuren im Vordergrund
		var fx := x0 + w * (.22 + i * .24 + .05 * (k % 3))
		var c := [Color(.60, .16, .13), Color(.82, .74, .58), Color(.17, .24, .42), Color(.62, .45, .16)][(i + k) % 4] as Color
		var fh := h * (.36 + .05 * ((i + k) % 2))
		b.tri(Vector3(fx - .21, y + h * .08, z + .105), Vector3(fx + .21, y + h * .08, z + .105), Vector3(fx, y + h * .08 + fh, z + .105), c, "plaster")
		b.quad(Vector3(fx - .07, y + h * .06 + fh, z + .11), Vector3(fx + .07, y + h * .06 + fh, z + .11), Vector3(fx + .07, y + h * .06 + fh + .17, z + .11), Vector3(fx - .07, y + h * .06 + fh + .17, z + .11), Color(.80, .62, .48), "plaster")
static func portal(b: MB, x: float, w: float, h: float, z: float, tym: bool) -> void:
	for s: float in [-1.0, 1.0]:
		b.box(Vector3(x + s * (w * .5 + .28), h * .5, z + .12), Vector3(.5, h, .24), SA, "stone", "b")
		b.box(Vector3(x + s * (w * .5 + .28), h - .1, z + .17), Vector3(.64, .2, .34), SA.lightened(.1), "stone", "b")
	b.box(Vector3(x, h + .25, z + .16), Vector3(w + 1.3, .5, .32), SA, "stone", "b")
	b.box(Vector3(x, h + .56, z + .24), Vector3(w + 1.7, .14, .48), SA.lightened(.1), "stone", "b")
	b.box(Vector3(x, h * .5, z + .04), Vector3(w, h, .08), HO, "wood", "b")
	b.box(Vector3(x, h * .5 + .2, z + .07), Vector3(w * .8, h * .78, .06), Color(.10, .14, .22), "dglass", "b")
	for i in 3: b.box(Vector3(x + (i - 1) * w * .4, h * .5, z + .11), Vector3(.09, h, .04), HO, "wood", "b")
	b.box(Vector3(x, h * .7, z + .11), Vector3(w, .09, .04), HO, "wood", "b")
	if tym:
		b.box(Vector3(x, h + 1.15, z + .12), Vector3(w * .95, 1.05, .24), SA, "stone", "b")
		b.box(Vector3(x, h + 1.15, z + .2), Vector3(w * .74, .7, .12), TK, "plaster", "b")
		b.box(Vector3(x, h + 1.74, z + .2), Vector3(w * 1.12, .14, .4), SA.lightened(.1), "stone", "b")
## Terrakottafries mit Kinderfiguren (vereinfacht)
static func putti(b: MB, x: float, y: float, w: float, h: float, z: float) -> void:
	b.box(Vector3(x, y, z + .03), Vector3(w + .24, h + .24, .06), SA, "stone", "b")
	b.box(Vector3(x, y, z + .05), Vector3(w, h, .06), Color(.72, .33, .2), "plaster", "b")
	var c := int(w / .62)
	for i in c:
		var p := Vector3(x - w * .5 + w * (i + .5) / c, y, z + .09)
		b.ball(p + Vector3(0, -.03, 0), h * .22, Color(.93, .76, .60), 6, "std", Vector3(.75, 1.35, .35))
		b.ball(p + Vector3(.03, h * .32, 0), h * .12, Color(.93, .76, .60), 6, "std", Vector3(1, 1, .5))
static func trinkhalle(n: Node3D) -> void:
	var t := frame(Vector2(-88.0, -255.0), Vector2(-.16642, -.98606), 0)
	t = t * Transform3D(Basis(), Vector3(.85, 0, 0))
	t.origin.y = gy(t, 0, -5) + .5
	var b := MB.new()
	b.xf = t
	var L := 40.05
	var D := -9.76
	var SP := 6.8
	var Y1 := 8.55
	# Sockel und Boden
	bx(b, -L - .1, L + .1, -4, -.16, D, .1, SA.darkened(.12), "stone", "td")
	bx(b, -L - .2, L + .2, -.16, 0, D, .22, SA, "stone", "td")
	b.quad(Vector3(-L, .0, .22), Vector3(L, .0, .22), Vector3(L, .0, D), Vector3(-L, .0, D), Color(.50, .51, .55), "tile")
	for i in 20: b.quad(Vector3(-39.0 + i * 4.0, .012, -.5), Vector3(-38.6 + i * 4.0, .012, -.5), Vector3(-38.6 + i * 4.0, .012, -8.4), Vector3(-39.0 + i * 4.0, .012, -8.4), Color(.68, .66, .62), "tile")
	# Bogenreihe
	var cols := []
	var ribs := []
	for s: float in [-1.0, 1.0]:
		for i in 8:
			var a := 7.5 + i * 3.9
			var x0 := minf(s * a, s * (a + 3.9))
			seg(b, x0, x0 + 3.9, 1.5, SP, 1.1, Y1, 0, .75, BR, "stone", 8)
			if i > 0: cols.append(Vector3(s * a, .92, -.38))
			ribs.append(s * a)
			var c := s * (a + 1.95)
			# Bruestung
			bx(b, c - 1.95, c + 1.95, 0, .12, -.62, -.14, SA, "stone", "d")
			bx(b, c - 1.6, c + 1.6, .12, .8, -.45, -.31, TK, "plaster", "td")
			for k in 9: b.box(Vector3(c - 1.44 + k * .36, .46, -.38), Vector3(.09, .68, .2), SA, "stone", "td")
			bx(b, c - 1.95, c + 1.95, .8, .92, -.66, -.1, SA, "stone")
		var e0 := minf(s * 38.7, s * L)
		bx(b, e0, e0 + 1.35, 0, Y1, -.75, 0, BR, "stone", "td")
		bx(b, minf(s * 6.3, s * 7.5), maxf(s * 6.3, s * 7.5), 0, Y1, -.75, .45, BR, "stone", "td")
		bx(b, minf(s * 6.45, s * 7.35), maxf(s * 6.45, s * 7.35), 0, SP, .45, .55, SA, "stone", "b")
		bx(b, minf(s * 6.35, s * 7.45), maxf(s * 6.35, s * 7.45), SP - .3, SP, .45, .65, SA, "stone", "b")
		ribs.append(s * 38.7)
		for i in 8: bx(b, s * (7.5 + i * 3.9) - .45, s * (7.5 + i * 3.9) + .45, 0, .92, -.82, .06, SA, "stone", "d")
	for i in 3:
		var x0 := -6.3 + i * 4.2
		seg(b, x0, x0 + 4.2, 1.65, SP, 1.2, Y1, .45, 1.2, BR, "stone", 10)
		if i != 1:
			bx(b, x0, x0 + 4.2, 0, .12, -.4, .2, SA, "stone", "d")
			bx(b, x0 + .4, x0 + 3.8, .12, .8, -.2, .02, TK, "plaster", "td")
			for k in 9: b.box(Vector3(x0 + .56 + k * .385, .46, -.09), Vector3(.09, .68, .26), SA, "stone", "td")
			bx(b, x0, x0 + 4.2, .8, .92, -.45, .25, SA, "stone")
	for s: float in [-1.0, 1.0]:
		cols.append(Vector3(s * 2.1, .92, -.1))
		bx(b, s * 2.1 - .48, s * 2.1 + .48, 0, .92, -.58, .38, SA, "stone", "d")
		ribs.append(s * 2.1)
	# Gebaelk mit Terrakottaband
	bx(b, -L, L, Y1, Y1 + .5, D, 0, TK, "plaster", "td")
	bx(b, -L, L, Y1 - .12, Y1, -.8, .1, SA, "stone")
	bx(b, -7.5, 7.5, Y1 - .1, Y1 + .5, -.6, .47, TK.lightened(.1), "plaster", "tb")
	var y := corn(b, -L, L, D, 0, Y1 + .5, [[.12, .1], [.3, .12], [.75, .1], [.85, .16]], SA, "stone")
	hip(b, -L - .95, L + .95, D - .95, .95, y, 2.3, SL)
	# Giebel
	var gz := .6
	bx(b, -7.9, 7.9, Y1 + .5, y, -1, gz + .25, SA, "stone")
	b.tri(Vector3(-7.7, y, gz), Vector3(7.7, y, gz), Vector3(0, y + 2.75, gz), SA.darkened(.12), "plaster")
	gable(b, 0, 8.5, y - .05, 3.1, -5.6, gz + .6, SL)
	for s: float in [-1.0, 1.0]:
		b.xf = t * Transform3D(Basis(Vector3(0, 0, 1), -s * atan2(3.1, 8.5)), Vector3(s * 4.25, y + 1.42, gz + .25))
		b.box(Vector3.ZERO, Vector3(9.05, .3, .6), SA, "stone")
		b.xf = t
	b.lathe(Vector3(0, y + 3.0, gz + .1), [Vector2(.4, 0), Vector2(.3, .2), Vector2(.5, .45), Vector2(.25, .6), Vector2(.3, .8), Vector2(0, .95)], SA.darkened(.2), 10, "stone")
	for i in 13: # Figurenrelief
		var x := (i - 6) * 1.02
		var fh := (2.75 * (1.0 - absf(x) / 7.7) - .25) * .8
		if fh < .35: continue
		var lean := .25 if i % 3 == 0 else 0.0
		b.ball(Vector3(x, y + .1 + fh * .42, gz + .04), .5, SA.lightened(.05), 8, "std", Vector3(.42 + lean, fh * .8, .4))
		b.ball(Vector3(x + lean * .5, y + .1 + fh * .9, gz + .1), .14, SA.lightened(.1), 8, "std")
	# Rueckwand innen, Wandbilder, Tueren
	var iz := -8.9
	bx(b, -L, L, -4, Y1, D, iz, TK, "plaster", "td")
	bx(b, -L, L, 0, .9, iz, iz + .08, SA, "stone", "bd")
	bx(b, -L, L, 5.7, 6.0, iz, iz + .14, SA, "stone", "b")
	bx(b, -L, L, SP - .2, SP + .1, iz, iz + .3, SA, "stone", "b")
	for q: float in ribs:
		b.box(Vector3(q, SP * .5, iz + .1), Vector3(.62, SP, .2), SA, "stone", "b")
		b.box(Vector3(q, SP * .5, iz + .21), Vector3(.34, SP - 1.6, .04), TK.lightened(.15), "plaster", "b")
	for i in 7:
		fresco(b, 9.45 + i * 3.9, 1.35, 2.5, 3.9, iz, i)
		fresco(b, -9.45 - i * 3.9, 1.35, 2.5, 3.9, iz, i + 7)
	for i in 3:
		b.xf = t * Transform3D(Basis(), Vector3(0, .0, iz))
		portal(b, (i - 1) * 4.2, 1.7, 3.3, 0, false)
		putti(b, (i - 1) * 4.2, 5.0, 3.0, .85, 0)
	b.xf = t
	# Decke: flache Tonne mit Rippen
	var K := 6
	for i in K:
		var u0 := float(i) / K
		var u1 := float(i + 1) / K
		var p0 := Vector2(lerpf(-.75, iz, u0), SP + .1 + 1.55 * sin(PI * u0))
		var p1 := Vector2(lerpf(-.75, iz, u1), SP + .1 + 1.55 * sin(PI * u1))
		b.quad(Vector3(L, p0.y, p0.x), Vector3(-L, p0.y, p0.x), Vector3(-L, p1.y, p1.x), Vector3(L, p1.y, p1.x), ZG.lightened(.08), "plaster")
		for q: float in ribs: b.rod(Vector3(q, p0.y - .03, p0.x), Vector3(q, p1.y - .03, p1.x), .13, SA.darkened(.08), 4, "std")
	for q: float in ribs: b.rod(Vector3(q, SP + .25, -.75), Vector3(q, SP + .25, iz), .025, IR, 4, "metal")
	# Kopfbauten
	for k: int in [1, 3]:
		var w := side(b, t, -L, L, D, 0, k)
		bx(b, 0, w, 0, Y1, -.6, 0, BR, "stone", "td")
		b.box(Vector3(.45, Y1 * .5, .04), Vector3(.9, Y1, .08), SA, "stone", "b")
		b.box(Vector3(w - .45, Y1 * .5, .04), Vector3(.9, Y1, .08), SA, "stone", "b")
		b.box(Vector3(w * .5, 5.6, .05), Vector3(w, .22, .1), SA, "stone", "b")
		portal(b, w * .5, 1.7, 3.4, 0, true)
		putti(b, w * .5, 7.1, 4.6, 1.0, 0)
		var o := b.xf
		b.xf = o * Transform3D(Basis(Vector3.UP, PI), Vector3(w, 0, -.6))
		portal(b, w * .5, 1.7, 3.4, 0, false)
		b.xf = o
		for i in 7: bx(b, w * .5 - 2.2 - i * .12, w * .5 + 2.2 + i * .12, -4, -.19 * i, 0, .5 + .36 * i, SA.darkened(.08), "stone", "bd")
	b.xf = t
	# Freitreppe
	for i in 14: bx(b, -2.1 - i * .1, 2.1 + i * .1, -4, -.17 * i, 0, .35 + .34 * i, SA.darkened(.1), "stone", "bd")
	for s: float in [-1.0, 1.0]:
		b.quad(Vector3(s * 2.75, .95, .3), Vector3(s * 2.85, .95, .3), Vector3(s * 4.0, -1.35, 5.0), Vector3(s * 3.9, -1.35, 5.0), SA, "two")
		b.rod(Vector3(s * 2.3, .95, .4), Vector3(s * 3.6, -1.35, 5.0), .03, IR, 6, "metal")
		for k in 5: b.rod(Vector3(s * (2.3 + 1.3 * k / 4.0), .95 - 2.3 * k / 4.0, .4 + 1.15 * k), Vector3(s * (2.3 + 1.3 * k / 4.0), -.1 - 2.3 * k / 4.0, .4 + 1.15 * k), .02, IR, 5, "metal")
	# Brunnenraum dahinter
	kbody(b, t, -13.5, 14.1, -24.4, D, 6.2, 2.8, [1, 2, 3])
	add(n, b, 800.0)
	b = MB.new()
	column(b, SP - .92, .33, Color(.88, .84, .77), 18)
	var xs := []
	for p: Vector3 in cols:
		xs.append(t * at(p))
		Sites._wall(n, t * (p + Vector3(0, 1.5, 0)), Vector3(.7, 5, .7))
	multi(n, b.mesh(), xs, 600.0)
	b = MB.new()
	b.rod(Vector3(0, 0, 0), Vector3(0, -1.5, 0), .012, IR, 4)
	b.lathe(Vector3(0, -1.75, 0), [Vector2(.1, .3), Vector2(.14, .22), Vector2(.18, .1)], IR, 10, "two")
	b.lathe(Vector3(0, -1.95, 0), [Vector2(0, 0), Vector2(.13, .06), Vector2(.19, .2), Vector2(.17, .32)], Color(1, .9, .7), 10, "emit")
	xs = []
	for i in 11: xs.append(t * at(Vector3((i - 5) * 7.4, SP + 1.5, -4.7)))
	multi(n, b.mesh(), xs, 220.0, false)
	for i in 4: Sites.lamp(n, t * Vector3(-27.0 + i * 18.0, 5.6, -4.7), 1.5, 13, Color(1, .82, .58))
	# Kaiser-Wilhelm-Bueste und Beete davor
	b = MB.new()
	b.xf = t
	b.xf.origin = t * Vector3(0, 0, 15)
	b.xf.origin.y = G.world.height(b.xf.origin.x, b.xf.origin.z)
	var gr := Color(.17, .17, .18)
	b.box(Vector3(0, -.1, 0), Vector3(2.6, .5, 2.6), Color(.45, .43, .40), "stone", "d")
	b.box(Vector3(0, .5, 0), Vector3(1.7, .7, 1.7), gr, "stone")
	b.box(Vector3(0, .95, 0), Vector3(1.4, .25, 1.4), gr, "stone")
	Gear.prism(b, Vector3(0, 1.07, 0), [Vector2(.76, 0), Vector2(.62, 1.7), Vector2(.85, 1.85), Vector2(.85, 2.0), Vector2(0, 2.0)], gr, 4, "stone", Basis(), PI * .25)
	var ma := Color(.80, .78, .68)
	b.lathe(Vector3(0, 3.07, 0), [Vector2(.3, 0), Vector2(.2, .1), Vector2(.17, .25)], ma, 12, "plaster")
	b.ball(Vector3(0, 3.55, 0), .42, ma, 14, "plaster", Vector3(1.15, .72, .62))
	b.ball(Vector3(0, 4.12, .04), .25, ma, 14, "plaster", Vector3(.85, 1.15, 1.0))
	b.cyl(Vector3(0, 3.75, 0), .12, .25, ma, 10, "plaster")
	b.ball(Vector3(0, 3.97, .2), .13, ma, 8, "plaster", Vector3(1.3, .8, .7))
	add(n, b, 260.0)
	var r := RandomNumberGenerator.new()
	r.seed = 5
	xs = []
	var cs := []
	for i in 130:
		var c: Vector2 = [Vector2(-8, 17), Vector2(8, 17), Vector2(0, 19.5)][i % 3]
		var a := r.randf() * TAU
		var d := sqrt(r.randf())
		var p := t * Vector3(c.x + cos(a) * d * 3.2, 0, c.y + sin(a) * d * 1.5)
		p.y = G.world.height(p.x, p.z) + .04
		xs.append(at(p, a, r.randf_range(1.1, 1.8)))
		cs.append([Color(.90, .26, .06), Color(.95, .52, .08), Color(.80, .10, .08), Color(.28, .44, .14)][i % 4])
	multi(n, tuft(), xs, 140.0, false, cs)

# ---------------------------------------------------------------- Stiftskirche
## Spitzbogenfenster auf der Wand (Ebene z): roter Sandsteinrahmen, dunkles Glas, Masswerk
static func lancet(b: MB, x: float, y: float, w: float, h: float, z: float, bars := 2, glass := DG, gm := "dglass") -> void:
	var hw := w * .5
	var sp := y + h - w * .866
	var K := 5
	b.quad(Vector3(x - hw, y, z + .03), Vector3(x + hw, y, z + .03), Vector3(x + hw, sp, z + .03), Vector3(x - hw, sp, z + .03), glass, gm)
	for k in K:
		var a0 := PI - PI / 3.0 * k / K
		var a1 := PI - PI / 3.0 * (k + 1) / K
		var p := Vector2(hw + w * cos(a0), sp + w * sin(a0))
		var q := Vector2(minf(0.0, hw + w * cos(a1)), sp + w * sin(a1))
		var po := Vector2(minf(0.0, hw + (w + .3) * cos(a0)), sp + (w + .3) * sin(a0))
		var qo := Vector2(minf(0.0, hw + (w + .3) * cos(a1)), sp + (w + .3) * sin(a1))
		if k == K - 1: qo = Vector2(0, sp + sqrt((w + .3) * (w + .3) - hw * hw))
		b.quad(Vector3(x + p.x, p.y, z + .03), Vector3(x - p.x, p.y, z + .03), Vector3(x - q.x, q.y, z + .03), Vector3(x + q.x, q.y, z + .03), glass, gm)
		var zz := z + .12
		var d := Vector3(0, 0, .1)
		# rechts und links je ein Rahmenstueck
		b.quad(Vector3(x - p.x, p.y, zz), Vector3(x - po.x, po.y, zz), Vector3(x - qo.x, qo.y, zz), Vector3(x - q.x, q.y, zz), RO, "std")
		b.quad(Vector3(x + po.x, po.y, zz), Vector3(x + p.x, p.y, zz), Vector3(x + q.x, q.y, zz), Vector3(x + qo.x, qo.y, zz), RO, "std")
		b.quad(Vector3(x - p.x, p.y, zz) - d, Vector3(x - p.x, p.y, zz), Vector3(x - q.x, q.y, zz), Vector3(x - q.x, q.y, zz) - d, RO.darkened(.2), "std")
		b.quad(Vector3(x + p.x, p.y, zz), Vector3(x + p.x, p.y, zz) - d, Vector3(x + q.x, q.y, zz) - d, Vector3(x + q.x, q.y, zz), RO.darkened(.2), "std")
	for s: float in [-1.0, 1.0]: b.box(Vector3(x + s * (hw + .15), (y + sp) * .5, z + .06), Vector3(.3, sp - y, .12), RO, "std", "b")
	b.box(Vector3(x, y - .1, z + .1), Vector3(w + .8, .2, .2), RO, "std", "b")
	for i in bars: b.box(Vector3(x - hw + w * (i + 1) / (bars + 1.0), (y + sp + w * .3) * .5, z + .07), Vector3(.09, sp + w * .3 - y, .08), RO, "std", "b")
	var c := int((sp - y) / 1.3)
	for i in c: b.box(Vector3(x, y + (sp - y) * (i + 1) / (c + 1.0), z + .05), Vector3(w, .04, .04), IR, "metal", "b")
## Strebepfeiler vor der Wand
static func buttress(b: MB, x: float, h: float, z: float, d := 1.4, y0 := -4.0) -> void:
	bx(b, x - .45, x + .45, y0, h * .45, z, z + d, RO, "stone", "b")
	bx(b, x - .42, x + .42, h * .45, h - .8, z, z + d * .7, RO, "stone", "b")
	for q: Vector3 in [Vector3(.45, d, d * .7), Vector3(.99, d * .7, 0)]:
		var y := h * q.x
		if q.x > .9: y = h - .8
		b.quad(Vector3(x - .48, y, z + q.y + .06), Vector3(x + .48, y, z + q.y + .06), Vector3(x + .48, y + .75, z + q.z), Vector3(x - .48, y + .75, z + q.z), RO.darkened(.15), "std")
		for s: float in [-1.0, 1.0]:
			var A := Vector3(x + s * .46, y, z + q.y)
			var B := Vector3(x + s * .46, y, z)
			var C := Vector3(x + s * .46, y + .75, z + q.z)
			if s > 0: b.tri(A, B, C, RO, "std")
			else: b.tri(B, A, C, RO, "std")
static func dormer(b: MB) -> void:
	b.box(Vector3(0, .45, -.7), Vector3(1.0, .9, 1.6), RO, "std", "bd")
	b.box(Vector3(0, .5, .11), Vector3(.62, .55, .04), DG, "dglass", "b")
	b.tri(Vector3(-.5, .9, .1), Vector3(.5, .9, .1), Vector3(0, 1.4, .1), RO)
	gable(b, 0, .72, .82, .72, -2.2, .35, ZG)
static func wallpoly(b: MB, p: Array, y0: float, y1: float, c: Color, m: String) -> void:
	for i in p.size() - 1:
		var a: Vector2 = p[i]
		var e: Vector2 = p[i + 1]
		b.quad(Vector3(a.x, y0, a.y), Vector3(e.x, y0, e.y), Vector3(e.x, y1, e.y), Vector3(a.x, y1, a.y), c, m)
static func stiftskirche(n: Node3D) -> void:
	var t := frame(Vector2(230.77, -357.3), Vector2(.82401, -.56657), 0)
	t.origin.y = gy(t, 22, 2) - .1
	var b := MB.new()
	b.xf = t
	var PL := Color(.93, .915, .88)
	var HN := 9.6
	var HC := 14.6
	var RY := 25.6
	var zm := -14.4
	# Langhaus
	bx(b, .9, 31, -4, HN, -29.2, .4, PL, "plaster", "td")
	bx(b, .8, 31.1, -4, .5, -29.3, .5, RO.darkened(.1), "stone", "td")
	bx(b, .85, 31.06, HN - .35, HN, -29.35, .55, RO, "stone")
	for q: Array in [[.55, 1], [-29.35, -1]]:
		var zz: float = q[0]
		var s: float = q[1]
		var A := Vector3(.6, HN, zz + s * .4)
		var B := Vector3(31.2, HN, zz + s * .4)
		var C := Vector3(31.2, RY, zm)
		var D := Vector3(.6, RY, zm)
		if s > 0: b.quad(A, B, C, D, ZG, "brick")
		else: b.quad(B, A, D, C, ZG, "brick")
	b.tri(Vector3(.9, HN, -29.75), Vector3(.9, HN, .95), Vector3(.9, RY - .03, zm), PL, "plaster")
	b.tri(Vector3(31, HN, .95), Vector3(31, HN, -29.75), Vector3(31, RY - .03, zm), PL, "plaster")
	for k: int in [0, 2]:
		var w := side(b, t, .9, 31, -29.2, .4, k)
		for i in 6:
			# im Westen beginnt die Reihe mit einem Portal
			var x := w * (i + .5) / 6.0
			var j := i if k == 0 else 5 - i
			if j == 1 or j == 4:
				lancet(b, x, 5.9, 1.2, 2.5, 0, 0)
				lancet(b, x, -1.2, 2.2, 5.2, 0, 0, HO, "wood")
			else: lancet(b, x, 2.7, 1.7, 5.7, 0, 1)
		for x: float in [.35, w - .35]: b.box(Vector3(x, HN * .5, .05), Vector3(.7, HN, .1), RO, "stone", "b")
	# Westwand neben dem Turm
	var ww := side(b, t, .9, 31, -29.2, .4, 3)
	for x: float in [4.6, ww - 4.6]: lancet(b, x, 3.0, 1.9, 6.6, 0, 2)
	for x: float in [.4, ww - .4]: b.box(Vector3(x, HN * .5, .05), Vector3(.8, HN, .12), RO, "stone", "b")
	b.xf = t
	# Chor mit Fuenfachtel-Schluss
	var ap := [Vector2(46.8, -5.8), Vector2(51.4, -7.2), Vector2(53.9, -10.8), Vector2(53.9, -14.7), Vector2(51.4, -18.3), Vector2(46.8, -19.7)]
	var po := [Vector2(31, -5.8)]
	po.append_array(ap)
	po.append(Vector2(31, -19.7))
	wallpoly(b, po, -4, HC, PL, "plaster")
	var cz := -12.75
	var po2 := []
	var po3 := []
	for p: Vector2 in po:
		var d := (p - Vector2(minf(p.x, 46.8), cz)).normalized()
		po2.append(p + d * .14)
		po3.append(p + d * .6)
	wallpoly(b, po2, -4, .7, RO.darkened(.1), "stone")
	wallpoly(b, po2, 2.6, 2.85, RO, "stone")
	wallpoly(b, po2, HC - .5, HC, RO, "stone")
	var rc := Vector3(46.8, RY, cz)
	var rw := Vector3(30.8, RY, zm)
	for i in po3.size() - 1:
		var a: Vector2 = po3[i]
		var e: Vector2 = po3[i + 1]
		var A := Vector3(a.x, HC - .1, a.y)
		var B := Vector3(e.x, HC - .1, e.y)
		if i == 0: b.quad(A, B, rc, rw, ZG, "brick")
		elif i == po3.size() - 2: b.quad(A, B, rw, rc, ZG, "brick")
		else: b.tri(A, B, rc, ZG, "brick")
		b.quad(B, A, Vector3(po[i].x, HC - .1, po[i].y), Vector3(po[i + 1].x, HC - .1, po[i + 1].y), RO, "std")
	# Chorfenster und Strebepfeiler
	for i in po.size() - 1:
		var a: Vector2 = po[i]
		var e: Vector2 = po[i + 1]
		var d := e - a
		var w := d.length()
		var u := d / w
		b.xf = t * Transform3D(Basis(Vector3(u.x, 0, u.y), Vector3.UP, Vector3(-u.y, 0, u.x)), Vector3(a.x, 0, a.y))
		if w > 10.0:
			for k in 3:
				if i == 0 or k < 1: lancet(b, w * (k + .5) / 3.0, 3.6 if i > 0 else 7.6, 2.0, 9.4 if i > 0 else 5.6, 0, 2)
				if k > 0 and i > 0 and k < 2: buttress(b, w * k / 3.0, 12.4, 0)
			if i > 0: lancet(b, w * .5, 3.6, 2.0, 9.4, 0, 2)
		else: lancet(b, w * .5, 3.6, 1.9, 9.4, 0, 2)
	for i in 6:
		var p: Vector2 = ap[i]
		var d := (p - Vector2(46.0, cz)).normalized()
		b.xf = t * Transform3D(Basis(Vector3(d.y, 0, -d.x), Vector3.UP, Vector3(d.x, 0, d.y)), Vector3(p.x, 0, p.y))
		buttress(b, 0, 12.6, -.1)
	b.xf = t
	# Suedlicher Anbau (Sakristei) und Vieleck-Kapelle im Norden
	bx(b, 31, 49.6, -4, 5.8, -6.5, .3, PL, "plaster", "td")
	bx(b, 31, 49.7, -4, .6, -6.5, .4, RO.darkened(.1), "stone", "td")
	b.quad(Vector3(31, 5.7, .8), Vector3(50.1, 5.7, .8), Vector3(50.1, 8.4, -5.8), Vector3(31, 8.4, -5.8), ZG, "brick")
	b.tri(Vector3(49.6, 5.7, .3), Vector3(49.6, 5.7, -6.5), Vector3(49.6, 8.3, -5.9), PL, "plaster")
	for i in 4: lancet(b, 33.4 + i * 4.6, 1.8, 1.3, 3.2, .3, 1)
	var kp := [Vector2(39.3, -19.6), Vector2(39.3, -23.8), Vector2(37.4, -26.4), Vector2(33.6, -26.4), Vector2(31.6, -23.8), Vector2(31.6, -19.6)]
	wallpoly(b, kp, -4, 6.6, PL, "plaster")
	wallpoly(b, [Vector2(39.42, -19.6), Vector2(39.42, -23.85), Vector2(37.46, -26.52), Vector2(33.54, -26.52), Vector2(31.48, -23.85), Vector2(31.48, -19.6)], -4, .7, RO, "stone")
	var tip := Vector3(35.45, 11.8, -19.6)
	for i in 5:
		var a: Vector2 = kp[i]
		var e: Vector2 = kp[i + 1]
		var ca := Vector2(35.45, -21)
		var A := a + (a - ca).normalized() * .5
		var B := e + (e - ca).normalized() * .5
		b.tri(Vector3(A.x, 6.5, A.y), Vector3(B.x, 6.5, B.y), tip, ZG, "brick")
		if i > 0 and i < 4:
			var d := e - a
			var u := d.normalized()
			b.xf = t * Transform3D(Basis(Vector3(u.x, 0, u.y), Vector3.UP, Vector3(-u.y, 0, u.x)), Vector3(a.x, 0, a.y))
			lancet(b, d.length() * .5, 2.0, 1.3, 3.9, 0, 1)
			b.box(Vector3(.1, 3.2, .06), Vector3(.45, 6.6, .2), RO, "stone", "b")
			b.box(Vector3(d.length() - .1, 3.2, .06), Vector3(.45, 6.6, .2), RO, "stone", "b")
			b.xf = t
	add(n, b, 900.0)
	turm(n, t)
	# Dachgauben
	b = MB.new()
	dormer(b)
	var xs := []
	var sl := (RY - HN) / 15.35
	for i in 5:
		for k in 2:
			for s: float in [-1.0, 1.0]:
				var z := .95 - 3.2 - k * 4.4 if s > 0 else -29.75 + 3.2 + k * 4.4
				var y := HN + (3.2 + k * 4.4) * sl - .35
				xs.append(t * at(Vector3(13.0 + i * 3.9 + k * 1.6, y, z), 0.0 if s > 0 else PI))
	multi(n, b.mesh(), xs, 420.0)
	# Dachreiter
	b = MB.new()
	b.xf = t * Transform3D(Basis(), Vector3(40, RY - .8, -13.1))
	Gear.prism(b, Vector3.ZERO, [Vector2(.9, 0), Vector2(.8, 1.6), Vector2(1.0, 1.7), Vector2(1.0, 1.85), Vector2(0, 1.9)], KU, 8, "zinc")
	for i in 8:
		var a := TAU * i / 8.0
		b.rod(Vector3(cos(a) * .72, 1.8, sin(a) * .72), Vector3(cos(a) * .72, 3.4, sin(a) * .72), .09, KU.darkened(.3), 5, "zinc")
	b.lathe(Vector3(0, 3.4, 0), [Vector2(1.05, 0), Vector2(1.0, .3), Vector2(.75, .8), Vector2(.3, 1.1), Vector2(.22, 1.4), Vector2(.4, 1.7), Vector2(.3, 2.0), Vector2(.06, 2.4), Vector2(.03, 3.9), Vector2(0, 3.9)], KU, 12, "zinc")
	b.ball(Vector3(0, 6.6, 0), .16, GO, 8, "metal")
	add(n, b, 700.0, false)
static func turm(n: Node3D, t: Transform3D) -> void:
	var b := MB.new()
	var c := t * Transform3D(Basis(), Vector3(5.4, 0, -14.85))
	b.xf = c
	var W := 5.2
	# romanischer Schaft in Stufen
	bx(b, -W, W, -5, 12, -W, W, TW, "stone", "td")
	bx(b, -W + .12, W - .12, 12, 21, -W + .12, W - .12, TW.lightened(.05), "stone", "td")
	bx(b, -W + .24, W - .24, 21, 29.4, -W + .24, W - .24, TW.lightened(.1), "stone", "td")
	for y: float in [12.0, 21.0, 29.2]: bx(b, -W - .08, W + .08, y - .18, y + .18, -W - .08, W + .08, RO, "stone")
	# Uebergang ins Achteck
	var R8 := 4.55
	var oc := []
	for i in 8:
		var a := TAU * (i + .5) / 8.0
		oc.append(Vector2(cos(a), sin(a)) * R8 / cos(PI / 8.0))
	var h0 := 29.4
	var h1 := 31.4
	var v := W - .24
	for i in 4:
		# Achteckseite i*2 liegt parallel zur Turmseite, dazwischen Eckschraegen
		var p0: Vector2 = oc[(i * 2 + 7) % 8]
		var p1: Vector2 = oc[i * 2]
		var p2: Vector2 = oc[i * 2 + 1]
		var n0 := Vector2(cos(TAU * i / 4.0), sin(TAU * i / 4.0))
		var s0 := Vector2(-n0.y, n0.x)
		var c0 := (n0 - s0) * v
		var c1 := (n0 + s0) * v
		b.quad(Vector3(c1.x, h0, c1.y), Vector3(c0.x, h0, c0.y), Vector3(p0.x, h1, p0.y), Vector3(p1.x, h1, p1.y), TW.lightened(.08), "stone")
		b.tri(Vector3(c1.x, h0, c1.y), Vector3(p1.x, h1, p1.y), Vector3(p2.x, h1, p2.y), TW.darkened(.1), "stone")
	# Achteck
	var H8 := 43.6
	for i in 8:
		var a := TAU * i / 8.0
		var u := Vector2(cos(a), sin(a))
		b.xf = c * Transform3D(Basis(Vector3(u.y, 0, -u.x), Vector3.UP, Vector3(u.x, 0, u.y)), Vector3(u.x, 0, u.y) * R8)
		var hw := R8 * tan(PI / 8.0)
		b.quad(Vector3(-hw, h1 - .1, 0), Vector3(hw, h1 - .1, 0), Vector3(hw, H8, 0), Vector3(-hw, H8, 0), OT, "plaster")
		for s: float in [-1.0, 1.0]: b.box(Vector3(s * (hw - .2), (h1 + H8) * .5, .04), Vector3(.42, H8 - h1, .1), OT.darkened(.16), "plaster", "b")
		for y: float in [h1 + .2, 38.4, H8 - .5]: b.box(Vector3(0, y, .07), Vector3(hw * 2.05, .3, .16), OT.lightened(.2), "plaster", "b")
		# Klangarkade unten, Uhr oder Fenster oben
		belfry(b, 0, 32.9, 1.35, 4.3)
		if i % 2 == 0: clock(b, 40.7, 1.3)
		else: belfry(b, 0, 39.4, 1.1, 2.6)
	b.xf = c
	Gear.prism(b, Vector3(0, H8, 0), [Vector2(5.0, 0), Vector2(5.35, .3), Vector2(5.35, .55), Vector2(4.95, .6)], RO, 8, "stone", Basis(), PI / 8.0)
	# Welsche Haube, zwei Laternen, Kupferspitze
	var e := PI / 8.0
	Gear.prism(b, Vector3(0, H8 + .55, 0), [Vector2(5.3, 0), Vector2(5.15, .5), Vector2(4.85, 1.4), Vector2(4.2, 2.5), Vector2(3.2, 3.4), Vector2(2.5, 3.9), Vector2(2.3, 4.4), Vector2(2.55, 4.5), Vector2(2.55, 4.75), Vector2(0, 4.8)], DS, 8, "zinc", Basis(), e)
	for i in 8:
		var a := TAU * (i + .5) / 8.0
		var d := Vector3(cos(a), 0, sin(a))
		b.rod(d * 2.0 + Vector3(0, H8 + 5.2, 0), d * 2.0 + Vector3(0, H8 + 8.2, 0), .22, DS, 6, "zinc")
		b.rod(d * 1.1 + Vector3(0, H8 + 11.2, 0), d * 1.1 + Vector3(0, H8 + 13.0, 0), .13, DS, 5, "zinc")
	b.cyl(Vector3(0, H8 + 5.2, 0), .8, 3.0, DS.darkened(.3), 8, "zinc")
	Gear.prism(b, Vector3(0, H8 + 8.1, 0), [Vector2(2.3, 0), Vector2(2.65, .15), Vector2(2.6, .4), Vector2(2.2, 1.0), Vector2(1.6, 1.6), Vector2(1.3, 2.2), Vector2(1.25, 2.9), Vector2(1.4, 3.0), Vector2(1.4, 3.15), Vector2(0, 3.2)], DS, 8, "zinc", Basis(), e)
	Gear.prism(b, Vector3(0, H8 + 12.9, 0), [Vector2(1.3, 0), Vector2(1.6, .15), Vector2(1.45, .5), Vector2(.8, 1.1), Vector2(.45, 1.5), Vector2(.6, 1.9), Vector2(.6, 2.2), Vector2(.25, 2.8), Vector2(.12, 3.4), Vector2(.05, 5.2), Vector2(0, 5.2)], KU, 8, "zinc", Basis(), e)
	b.ball(Vector3(0, H8 + 18.1, 0), .32, GO, 10, "metal")
	b.box(Vector3(0, H8 + 19.3, 0), Vector3(.1, 2.0, .1), GO, "metal")
	b.box(Vector3(0, H8 + 19.6, 0), Vector3(1.1, .1, .1), GO, "metal")
	b.xf = c * Transform3D(Basis(Vector3.UP, -PI * .5), Vector3(-W, 0, 0))
	# Westportal mit Wimperg und Figuren
	b.box(Vector3(0, 4.6, .35), Vector3(4.4, 11.5, .7), TW.darkened(.06), "stone", "b")
	for k in 3: lancet(b, 0, -1.4, 2.6 + k * .55, 5.6 + k * .5, .68 - k * .02, 0, HO if k == 0 else TW.darkened(.25), "wood" if k == 0 else "stone")
	lancet(b, 0, -1.4, 2.4, 5.4, .74, 1, HO, "wood")
	for s: float in [-1.0, 1.0]:
		b.rod(Vector3(s * 2.6, 4.6, .8), Vector3(0, 10.2, .8), .16, SA.darkened(.2), 6, "stone")
		b.lathe(Vector3(s * 2.35, 5.0, .95), [Vector2(.28, 0), Vector2(.2, .2), Vector2(.3, .5), Vector2(.22, 1.5), Vector2(.12, 1.6), Vector2(.17, 1.8), Vector2(0, 2.0)], SA, 10, "stone")
		b.lathe(Vector3(s * 2.35, 7.6, .95), [Vector2(.36, 0), Vector2(.3, .4), Vector2(.1, 1.2), Vector2(0, 2.0)], TW, 6, "stone")
	b.lathe(Vector3(0, 10.0, .85), [Vector2(.2, 0), Vector2(.3, .3), Vector2(.12, .6), Vector2(.25, .9), Vector2(0, 1.3)], SA, 8, "stone")
	for k in 4:
		b.xf = c * Transform3D(Basis(Vector3.UP, k * PI * .5), Vector3.ZERO) * Transform3D(Basis(), Vector3(0, 0, W - .12))
		for x: float in [-1.6, 1.6]: belfry(b, x, 15.0, .55, 2.0)
		b.xf = c * Transform3D(Basis(Vector3.UP, k * PI * .5), Vector3.ZERO) * Transform3D(Basis(), Vector3(0, 0, W - .24))
		for x: float in [-1.9, 0.0, 1.9]: belfry(b, x, 24.2, .8, 2.7)
	add(n, b, 1500.0)
## Rundbogenfenster mit Schalllamellen
static func belfry(b: MB, x: float, y: float, w: float, h: float) -> void:
	var hw := w * .5
	var sp := y + h - hw
	b.quad(Vector3(x - hw, y, .05), Vector3(x + hw, y, .05), Vector3(x + hw, sp, .05), Vector3(x - hw, sp, .05), DS.darkened(.3), "std")
	for i in 6:
		var a := PI * i / 6.0
		var e := PI * (i + 1) / 6.0
		var p := Vector3(cos(a), sin(a), 0)
		var q := Vector3(cos(e), sin(e), 0)
		var o := Vector3(x, sp, .05)
		b.tri(o, o + p * hw, o + q * hw, DS.darkened(.3), "std")
		var z := Vector3(0, 0, .07)
		b.quad(o + z + p * hw, o + z + p * (hw + .2), o + z + q * (hw + .2), o + z + q * hw, OT.lightened(.2), "std")
	for s: float in [-1.0, 1.0]: b.box(Vector3(x + s * (hw + .1), (y + sp) * .5, .06), Vector3(.2, sp - y, .12), OT.lightened(.2), "std", "b")
	b.box(Vector3(x, y - .08, .1), Vector3(w + .6, .16, .2), OT.lightened(.2), "std", "b")
	var c := int((sp - y) / .32)
	for i in c: b.box(Vector3(x, y + .2 + i * .32, .08), Vector3(w, .07, .08), DS.lightened(.12), "std", "b")
static func clock(b: MB, y: float, r: float) -> void:
	var A := Basis(Vector3.RIGHT, PI * .5)
	b.lathe(Vector3(0, y, .06), [Vector2(r, 0), Vector2(r, .06), Vector2(0, .08)], Color(.05, .05, .06), 24, "std", A)
	b.torus(Vector3(0, y, .12), r, .06, GO, 24, "metal", A)
	for i in 12:
		var a := TAU * i / 12.0
		var o := b.xf
		b.xf = o * Transform3D(Basis(Vector3(0, 0, 1), a), Vector3(0, y, .16))
		b.box(Vector3(0, r * .82, 0), Vector3(.07 if i % 3 > 0 else .13, r * .22, .02), GO, "metal", "b")
		b.xf = o
	b.rod(Vector3(0, y, .2), Vector3(r * .42, y + r * .3, .2), .05, GO, 4, "metal")
	b.rod(Vector3(0, y, .2), Vector3(-r * .1, y + r * .78, .2), .035, GO, 4, "metal")
