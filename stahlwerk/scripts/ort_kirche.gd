class_name OrtKirche
## Evangelische Stadtkirche am Augustaplatz, aussen und innen begehbar.
## Umriss aus OpenStreetMap, Aussehen nach freien Fotos (Wikimedia Commons, Gerd Eichmann u. a., siehe CREDITS.md).
## Lokal: Ursprung Mitte der Turmfront, z nach aussen (Norden, zum Platz), x nach rechts von vorn gesehen
const S := Color(.80, .715, .575)
const S2 := Color(.72, .635, .50)
const RS := Color(.50, .37, .32)
const SL := Color(.27, .275, .30)
const IN := Color(.90, .875, .81)
const IS := Color(.80, .745, .67)
const OAK := Color(.88, .68, .44)
const DK := Color(.03, .035, .045)
const BZ := Color(.09, .08, .07)
const FL := 1.0
const EA := 15.4
const RI := 24.6
static func frame() -> Transform3D:
	var a := Vector3(.0137, 0, .9999).normalized(); return Transform3D(Basis(Vector3.UP.cross(-a), Vector3.UP, -a), Vector3(217.42, 162.85, 192.05))
static func build(n: Node3D) -> void:
	var t := frame(); var nn := Node3D.new(); nn.transform = t; n.add_child(nn)
	var tr: SceneTree = Engine.get_main_loop();
	var b := MB.new(); _schiff(b); _chor(b); var m := Sites.fin(nn, b, true); m.visibility_range_end = 1600.0; await tr.process_frame
	if not is_instance_valid(nn): return
	b = MB.new(); _front(b); m = Sites.fin(nn, b, true); m.visibility_range_end = 1600.0; await tr.process_frame
	if not is_instance_valid(nn): return
	b = MB.new(); for s in [-1.0, 1.0]: _turm(b, s)
	m = Sites.fin(nn, b, true); m.visibility_range_end = 3000.0; await tr.process_frame
	if not is_instance_valid(nn): return
	b = MB.new(); _innen(b); m = Sites.fin(nn, b, true); m.visibility_range_end = 90.0; await tr.process_frame
	if not is_instance_valid(nn): return
	b = MB.new(); _einrichtung(b); m = Sites.fin(nn, b, true); m.visibility_range_end = 75.0; m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	for z: float in [-12.0, -19.5, -27.0]: Sites.lamp(nn, Vector3(0, 8.3, z), 2.2, 15.0, Color(1, .92, .80))
	Sites.lamp(nn, Vector3(0, 6, -35.5), 1.6, 9.0, Color(1, .9, .74)); Sites.lamp(nn, Vector3(0, 4.2, -1.7), .35, 4.5, Color(1, .82, .58))
	Sites.probe(nn, Vector3(0, 9, -22), Vector3(20, 20, 38), Color(.40, .37, .33))
# ---------------------------------------------------------------- Bausteine
## Spitzbogen: Punkt k von K auf der linken Seite, relativ zu (x, Kaempfer)
static func _sb(w: float, k: int, K: int, o := 0.0) -> Vector2:
	var a := PI - PI / 3.0 * k / K; var p := Vector2(w * .5 + (w + o) * cos(a), (w + o) * sin(a)); if k == K or p.x > 0: p = Vector2(0, sqrt((w + o) * (w + o) - w * w * .25))
	return p
## Wandfeld mit spitzbogiger Oeffnung: x0..x1, y0..y1, Oeffnung Mitte x, Breite w, Sohle ys, Hoehe h, Laibung dep nach innen
static func feld(b: MB, x0: float, x1: float, y0: float, y1: float, z: float, x: float, w: float, ys: float, h: float, dep: float, c: Color, m := "stone") -> void:
	var hw := w * .5; var sp := ys + h - w * .866; var K := 6; var L := x - hw; var R := x + hw
	if ys > y0: b.quad(Vector3(x0, y0, z), Vector3(x1, y0, z), Vector3(x1, ys, z), Vector3(x0, ys, z), c, m)
	b.quad(Vector3(x0, ys, z), Vector3(L, ys, z), Vector3(L, sp, z), Vector3(x0, sp, z), c, m); b.quad(Vector3(R, ys, z), Vector3(x1, ys, z), Vector3(x1, sp, z), Vector3(R, sp, z), c, m)
	if y1 > ys + h: b.quad(Vector3(x0, ys + h, z), Vector3(x1, ys + h, z), Vector3(x1, y1, z), Vector3(x0, y1, z), c, m)
	for k in K:
		var p := _sb(w, k, K); var q := _sb(w, k + 1, K)
		b.quad(Vector3(x0, sp + p.y, z), Vector3(x + p.x, sp + p.y, z), Vector3(x + q.x, sp + q.y, z), Vector3(x0, sp + q.y, z), c, m); b.quad(Vector3(x - p.x, sp + p.y, z), Vector3(x1, sp + p.y, z), Vector3(x1, sp + q.y, z), Vector3(x - q.x, sp + q.y, z), c, m)
	if dep <= 0: return
	var d := Vector3(0, 0, -dep); var e := c.darkened(.08)
	b.quad(Vector3(L, ys, z), Vector3(L, ys, z) + d, Vector3(L, sp, z) + d, Vector3(L, sp, z), e, m); b.quad(Vector3(R, ys, z) + d, Vector3(R, ys, z), Vector3(R, sp, z), Vector3(R, sp, z) + d, e, m); b.quad(Vector3(L, ys, z), Vector3(R, ys, z), Vector3(R, ys, z) + d, Vector3(L, ys, z) + d, e, m)
	for k in K:
		var p := _sb(w, k, K); var q := _sb(w, k + 1, K)
		b.quad(Vector3(x + p.x, sp + p.y, z), Vector3(x + p.x, sp + p.y, z) + d, Vector3(x + q.x, sp + q.y, z) + d, Vector3(x + q.x, sp + q.y, z), e, m); b.quad(Vector3(x - p.x, sp + p.y, z) + d, Vector3(x - p.x, sp + p.y, z), Vector3(x - q.x, sp + q.y, z), Vector3(x - q.x, sp + q.y, z) + d, e, m)
## runder Stab entlang eines Spitzbogens
static func stab(b: MB, x: float, sp: float, w: float, z: float, r: float, c: Color, ys := -1.0, m := "std", K := 6) -> void:
	for k in K:
		var p := _sb(w, k, K); var q := _sb(w, k + 1, K)
		for s: float in [1.0, -1.0]: b.rod(Vector3(x + p.x * s, sp + p.y, z), Vector3(x + q.x * s, sp + q.y, z), r, c, 6, m)
	if ys > -1.0 and ys < sp: for s: float in [1.0, -1.0]: b.rod(Vector3(x + w * .5 * s, ys, z), Vector3(x + w * .5 * s, sp, z), r, c, 6, m)
## flache Rahmung um die Oeffnung (Gewaende), steht pro vor
static func rahmen(b: MB, x: float, w: float, ys: float, h: float, z: float, br: float, pro: float, c: Color) -> void:
	var sp := ys + h - w * .866; var K := 6; var zz := z + pro
	for s: float in [-1.0, 1.0]:
		b.box(Vector3(x + s * (w * .5 + br * .5), (ys + sp) * .5, z + pro * .5), Vector3(br, sp - ys, pro), c, "std", "btd")
		for k in K:
			var p := _sb(w, k, K); var q := _sb(w, k + 1, K); var po := _sb(w, k, K, br); var qo := _sb(w, k + 1, K, br); if s > 0: p.x = -p.x; q.x = -q.x; po.x = -po.x; qo.x = -qo.x
			var P := [Vector3(x + po.x, sp + po.y, zz), Vector3(x + p.x, sp + p.y, zz), Vector3(x + q.x, sp + q.y, zz), Vector3(x + qo.x, sp + qo.y, zz)]
			if s < 0: b.quad(P[0], P[1], P[2], P[3], c)
			else: b.quad(P[1], P[0], P[3], P[2], c)
			var d := Vector3(0, 0, -pro); if s < 0: b.quad(P[0] + d, P[0], P[3], P[3] + d, c.darkened(.05))
			else: b.quad(P[0], P[0] + d, P[3] + d, P[3], c.darkened(.05))
	b.box(Vector3(x, ys - .10, z + pro * .8), Vector3(w + br * 2.4, .20, pro * 1.6), c, "std", "b")
## Glas und Masswerk: n Bahnen; bunt 0..1 im Kopf
static func glas(b: MB, x: float, w: float, ys: float, h: float, z: float, n: int, bunt: float, c: Color, kopf := 1.0) -> void:
	var sp := ys + h - w * .866; var K := 6; var q := b._q("kglas"); var hw := w * .5
	var dr := func(P: Array, a: float) -> void: for v in [0, 2, 1, 0, 3, 2]: b.vert(q, P[v], Vector3(0, 0, 1), Color(1, 1, 1, a), Vector2(P[v].x + 40.0, P[v].y))
	dr.call([Vector3(x - hw, ys, z), Vector3(x + hw, ys, z), Vector3(x + hw, sp - w * .15, z), Vector3(x - hw, sp - w * .15, z)], bunt); dr.call([Vector3(x - hw, sp - w * .15, z), Vector3(x + hw, sp - w * .15, z), Vector3(x + hw, sp, z), Vector3(x - hw, sp, z)], kopf)
	for k in K: var p := _sb(w, k, K); var r := _sb(w, k + 1, K); dr.call([Vector3(x + p.x, sp + p.y, z), Vector3(x - p.x, sp + p.y, z), Vector3(x - r.x, sp + r.y, z), Vector3(x + r.x, sp + r.y, z)], kopf)
	var bw := w / n; for i in range(1, n): b.box(Vector3(x - hw + bw * i, (ys + sp) * .5, z), Vector3(.10, sp - ys, .20), c, "std", "td")
	for i in n: stab(b, x - hw + bw * (i + .5), sp - bw * .1, bw, z, .05, c, -1.0, "std", 4)
	for i in int((sp - ys) / 1.1): b.box(Vector3(x, ys + 1.1 * (i + 1), z), Vector3(w, .035, .05), DK, "metal", "")
	var ax := Basis(Vector3.RIGHT, PI / 2)
	if n >= 4:
		for s: float in [-1.0, 1.0]: _pass(b, Vector3(x + s * w * .25, sp + w * .21, z), w * .165, 4, c)
		_pass(b, Vector3(x, sp + w * .52, z), w * .19, 4, c); b.torus(Vector3(x, sp + w * .52, z), w * .20, .055, c, 20, "std", ax)
		for s: float in [-1.0, 1.0]: b.torus(Vector3(x + s * w * .25, sp + w * .21, z), w * .18, .05, c, 16, "std", ax)
	elif n >= 2: b.torus(Vector3(x, sp + w * .36, z), w * .24, .05, c, 16, "std", ax); _pass(b, Vector3(x, sp + w * .36, z), w * .22, 4, c)
static func _pass(b: MB, p: Vector3, r: float, n: int, c: Color) -> void:
	for i in n: var a := TAU * i / n + PI / n; b.torus(p + Vector3(cos(a), sin(a), 0) * r * .48, r * .46, .032, c, 10, "std", Basis(Vector3.RIGHT, PI / 2))
## Fiale: schlanker Pfeiler mit Helm, Krabben und Kreuzblume
static func fiale(b: MB, p: Vector3, w: float, h1: float, h2: float, c: Color) -> void:
	b.box(p + Vector3(0, h1 * .5, 0), Vector3(w, h1, w), c, "std", "d"); for i in 4: var r := Basis(Vector3.UP, PI * .5 * i); var A := p + r * Vector3(-w * .56, h1, w * .56); var B := p + r * Vector3(w * .56, h1, w * .56); b.tri(A, B, p + Vector3(0, h1 + h2, 0), c); b.tri(p + r * Vector3(-w * .5, h1 - .02, w * .52), p + r * Vector3(w * .5, h1 - .02, w * .52), p + r * Vector3(0, h1 + w * 1.0, w * .52), c)
	for i in 4:
		var r := Basis(Vector3.UP, PI * .5 * i + PI * .25)
		for k in 3: b.ball(p + Vector3(0, h1 + h2 * (.18 + k * .24), 0) + r * Vector3(0, 0, w * .74 * (1 - (.18 + k * .24))), w * .13, c, 6)
	b.ball(p + Vector3(0, h1 + h2, 0), w * .20, c, 6, "std", Vector3(1.5, .7, 1.5)); b.ball(p + Vector3(0, h1 + h2 + w * .22, 0), w * .12, c, 6)
static func pfeiler(b: MB, x: float, z: float, h: float, d: float, w := .95) -> void:
	# Strebepfeiler, steht um d vor der Wand (Ebene z)
	b.box(Vector3(x, .3, z + d * .5 + .06), Vector3(w + .24, 3.0, d + .12), RS, "stone", "b"); b.box(Vector3(x, h * .27 + .9, z + d * .5), Vector3(w, h * .54 - 1.8, d), S, "stone", "b"); _schr(b, x, w, h * .54, z, d, d * .62)
	b.box(Vector3(x, h * .72, z + d * .31), Vector3(w * .92, h * .36, d * .62), S, "stone", "b"); _schr(b, x, w * .92, h * .90, z, d * .62, 0)
static func _schr(b: MB, x: float, w: float, y: float, z: float, d0: float, d1: float) -> void:
	var hw := w * .5 + .05; var hh := (d0 - d1) * 1.25; var A := Vector3(x - hw, y, z + d0 + .06); var B := Vector3(x + hw, y, z + d0 + .06); var C := Vector3(x + hw, y + hh, z + d1); var D := Vector3(x - hw, y + hh, z + d1)
	b.quad(A, B, C, D, S2); b.tri(Vector3(x - hw, y, z + d1), A, D, S2); b.tri(B, Vector3(x + hw, y, z + d1), C, S2)
## Bogenfries unter der Traufe
static func fries(b: MB, x0: float, x1: float, y: float, z: float, c := S2) -> void:
	b.box(Vector3((x0 + x1) * .5, y + .14, z + .16), Vector3(x1 - x0, .28, .32), c, "std", "b"); var n := maxi(1, roundi((x1 - x0) / .62)); var w := (x1 - x0) / n
	for i in n: b.box(Vector3(x0 + w * (i + .5), y - .22, z + .10), Vector3(w * .34, .44, .20), c, "std", "bt"); b.tri(Vector3(x0 + w * i, y, z + .13), Vector3(x0 + w * i, y - .22, z + .13), Vector3(x0 + w * (i + .5), y, z + .13), c)
static func kreuz(b: MB, p: Vector3, h: float, c := S2) -> void:
	b.box(p + Vector3(0, h * .5, 0), Vector3(h * .13, h, h * .13), c); b.box(p + Vector3(0, h * .66, 0), Vector3(h * .62, h * .13, h * .13), c)
static func rose(b: MB, x: float, y: float, z: float, r: float, innen: bool) -> void:
	var ax := Basis(Vector3.RIGHT, PI / 2); b.torus(Vector3(x, y, z), r, .10, IS if innen else S2, 24, "std", ax)
	if innen: for i in 8: var a := TAU * i / 8; b.cyl(Vector3(x + cos(a) * r * .62, y + sin(a) * r * .62, z), r * .22, .01, Color(.75, .85, 1), 10, "emit"); b.torus(Vector3(x + cos(a) * r * .62, y + sin(a) * r * .62, z + .02), r * .25, .03, IS, 10, "std", ax)
	var K := 16
	for i in K: var a := TAU * i / K; var e := TAU * (i + 1) / K; b.tri(Vector3(x, y, z + .02), Vector3(x + cos(a) * r, y + sin(a) * r, z + .02), Vector3(x + cos(e) * r, y + sin(e) * r, z + .02), IN if innen else DK, "std" if innen else "dglass")
# ---------------------------------------------------------------- Langhaus aussen
const JO := [-6.4, -12.95, -19.9, -26.85, -32.7]
static func _wand(s: float) -> Transform3D:
	# Laengswand als lokale Ebene: x laeuft an der Wand entlang, z nach aussen. s=1: rechts (Westen)
	return Transform3D(Basis(Vector3(0, 0, -s), Vector3.UP, Vector3(s, 0, 0)), Vector3(s * 9.3, 0, 0))
static func _schiff(b: MB) -> void:
	for s: float in [-1.0, 1.0]:
		b.xf = _wand(s)
		for i in 4:
			var u0: float = -JO[i] * s; var u1: float = -JO[i + 1] * s; if s < 0: var q := u0; u0 = u1; u1 = q
			var x := (u0 + u1) * .5; var w := 2.3 if i < 3 else 1.9
			b.quad(Vector3(u0, -2.5, .08), Vector3(u1, -2.5, .08), Vector3(u1, 1.5, .08), Vector3(u0, 1.5, .08), RS, "stone"); b.quad(Vector3(u0, 1.5, .08), Vector3(u1, 1.5, .08), Vector3(u1, 1.62, 0), Vector3(u0, 1.62, 0), RS.lightened(.1))
			feld(b, u0, u1, 1.5, EA, 0, x, w, 7.4, 6.2, .42, S); rahmen(b, x, w, 7.4, 6.2, 0, .24, .10, S2); glas(b, x, w, 7.4, 6.2, -.34, 4 if i < 3 else 2, .12, S2)
			b.box(Vector3(x, 6.55, .07), Vector3(u1 - u0, .18, .16), S2, "std", "b"); if i != 1: rose(b, x, 4.1, .02, .72, false)
			else:
				# Seitentuer
				b.box(Vector3(x, 2.5, .10), Vector3(1.9, 3.4, .22), S2, "std", "b"); b.box(Vector3(x, 2.3, .16), Vector3(1.3, 2.7, .16), Color(.30, .13, .08), "wood", "b"); b.box(Vector3(x, .45, .55), Vector3(2.2, 1.0, 1.1), S2, "stone", "b")
			fries(b, u0, u1, EA - .25, 0)
			if i > 0: pfeiler(b, u0 if s > 0 else u1, 0, EA, 1.25)
			b.rod(Vector3(u1 - .75, .5, .12), Vector3(u1 - .75, EA, .12), .055, Color(.20, .19, .17), 6, "metal")
	b.xf = Transform3D()
	# Dach mit Schiefer, Suedgiebel
	var ov := .45; var z0 := -5.6; var z1: float = JO[4] - .1
	for s: float in [-1.0, 1.0]:
		var A := Vector3(s * (9.3 + ov), EA - .10, z0); var B := Vector3(s * (9.3 + ov), EA - .10, z1); var C := Vector3(0, RI, z1); var D := Vector3(0, RI, z0)
		if s > 0: b.quad(A, B, C, D, SL, "brick"); b.quad(A + Vector3(0, -.2, 0), B + Vector3(0, -.2, 0), B, A, SL.darkened(.3)); b.quad(D, C, B, A, SL.darkened(.6))
		else: b.quad(B, A, D, C, SL, "brick"); b.quad(B + Vector3(0, -.2, 0), A + Vector3(0, -.2, 0), A, B, SL.darkened(.3)); b.quad(C, D, A, B, SL.darkened(.6))
		b.box(Vector3(s * (9.3 + ov), EA - .14, (z0 + z1) * .5), Vector3(.16, .14, z0 - z1), Color(.33, .34, .34), "zinc")
	b.box(Vector3(0, RI + .06, (z0 + z1) * .5), Vector3(.35, .16, z0 - z1), SL.darkened(.2), "zinc")
	b.xf = Transform3D(Basis(Vector3.UP, PI), Vector3(0, 0, JO[4]))
	for s: float in [-1.0, 1.0]:
		b.box(Vector3(s * 7.3, 6.5, -.2), Vector3(4.0, 18.0, .4), S, "stone", "b"); b.box(Vector3(s * 7.35, -.4, -.1), Vector3(4.1, 4.0, .4), RS, "stone", "b"); pfeiler(b, s * 8.85, 0, EA + 1.2, 1.2); fiale(b, Vector3(s * 9.2, EA + .3, -.2), .85, 2.6, 2.2, S2)
		kreuz(b, Vector3(s * 7.0, 14.6, .02), 1.1, DK)
	b.tri(Vector3(-9.3, EA, 0), Vector3(9.3, EA, 0), Vector3(0, RI + .3, 0), S, "stone"); b.box(Vector3(0, 14.4, -.2), Vector3(11, 2.2, .4), S, "stone", "b")
	_ortgang(b, 9.55, EA + .1, RI + .55, 0); kreuz(b, Vector3(0, RI + .5, -.1), 1.7); b.xf = Transform3D()
## Giebelschraege mit Bogenfries und Abdeckung
static func _ortgang(b: MB, hw: float, y0: float, y1: float, z: float) -> void:
	var L := Vector2(hw, y1 - y0).length(); var a := atan2(y1 - y0, hw); var o := b.xf
	for s: float in [-1.0, 1.0]:
		b.xf = o * Transform3D(Basis(Vector3.BACK, a if s < 0 else -a), Vector3(s * hw, y0, z)); var x0 := 0.0 if s < 0 else -L; var x1 := L if s < 0 else 0.0
		b.box(Vector3((x0 + x1) * .5, .05, -.02), Vector3(L, .22, .75), S2, "std"); var n := int(L / .72)
		for i in n: b.box(Vector3(x0 + L * (i + .5) / n, -.42, .10), Vector3(.26, .55, .20), S2, "std", "bt"); b.box(Vector3(x0 + L * (i + 1.0) / n, -.16, .08), Vector3(.5, .22, .14), S2, "std", "b")
	b.xf = o
# ---------------------------------------------------------------- Chor
const AP := [Vector2(-5.45, -32.7), Vector2(-5.45, -36.0), Vector2(-2.25, -39.6), Vector2(2.25, -39.6), Vector2(5.45, -36.0), Vector2(5.45, -32.7)]
static func _chor(b: MB) -> void:
	var HC := 13.6; var sp := Vector3(0, 19.2, -34.2)
	for i in 5:
		var p: Vector2 = AP[i]; var q: Vector2 = AP[i + 1]; var u := (p - q).normalized(); var w := p.distance_to(q); var out := Vector2(-u.y, u.x); if out.dot((p + q) * .5 - Vector2(0, -34)) < 0: out = -out
		var X := Vector3(u.x, 0, u.y); var Z := Vector3(out.x, 0, out.y); var org := q; if X.cross(Vector3.UP).dot(Z) < 0: X = -X; org = p
		b.xf = Transform3D(Basis(X, Vector3.UP, Z), Vector3(org.x, 0, org.y))
		b.quad(Vector3(-.05, -2.5, .1), Vector3(w + .05, -2.5, .1), Vector3(w + .05, 1.6, .1), Vector3(-.05, 1.6, .1), RS, "stone"); var gw := 2.0 if i in [1, 2, 3] else 1.3
		feld(b, 0, w, 1.5, HC, 0, w * .5, gw, 5.4, 6.9, .4, S); rahmen(b, w * .5, gw, 5.4, 6.9, 0, .22, .10, S2); glas(b, w * .5, gw, 5.4, 6.9, -.32, 3 if gw > 1.5 else 2, 1.0, S2); b.box(Vector3(w * .5, 4.9, .08), Vector3(w, .2, .2), S2, "std", "b"); fries(b, 0, w, HC - .2, 0)
		b.tri(Vector3(-.35, HC + .02, .45), Vector3(w + .35, HC + .02, .45), b.xf.affine_inverse() * sp, SL, "brick"); b.quad(Vector3(-.35, HC - .1, .45), Vector3(w + .35, HC - .1, .45), Vector3(w + .35, HC + .04, .45), Vector3(-.35, HC + .04, .45), Color(.33, .34, .34), "zinc")
	b.xf = Transform3D()
	for i in range(1, 5):
		var p: Vector2 = AP[i]; var d := (p - Vector2(0, -34.4)).normalized(); b.xf = Transform3D(Basis(Vector3(d.y, 0, -d.x), Vector3.UP, Vector3(d.x, 0, d.y)), Vector3(p.x, 0, p.y)); pfeiler(b, 0, -.25, 11.5, 1.45, .8)
	b.xf = Transform3D()
# ---------------------------------------------------------------- Mittelbau und Portal
static func _front(b: MB) -> void:
	var z := -.1; var hw := 4.05
	# Mauer mit grossem Fenster
	feld(b, -hw, hw, 6.6, 16.6, z, 0, 3.3, 7.6, 7.0, .5, S); rahmen(b, 0, 3.3, 7.6, 7.0, z, .30, .14, S2); glas(b, 0, 3.3, 7.6, 7.0, z - .4, 4, .05, S2, .1); b.box(Vector3(0, 16.7, z + .12), Vector3(hw * 2, .3, .5), S2)
	b.box(Vector3(0, 18.5, z - .5), Vector3(hw * 2, 3.4, 1.0), S, "stone")
	for i in 9: # Blendbogen-Reihe
		var x := -hw + .5 + i * (hw * 2 - 1.0) / 8.0; b.rod(Vector3(x, 17.0, z + .10), Vector3(x, 18.7, z + .10), .085, S2, 8); b.box(Vector3(x, 18.76, z + .1), Vector3(.26, .16, .26), S2); if i < 8: stab(b, x + (hw * 2 - 1.0) / 16.0, 18.8, (hw * 2 - 1.0) / 8.0 - .06, z + .10, .075, S2)
	feld(b, -.45, .45, 16.9, 18.9, z + .03, 0, .42, 17.2, 1.5, .0, S); b.box(Vector3(0, 17.8, z), Vector3(.42, 1.2, .04), DK, "dglass")
	var gy := 20.2; var gh := 4.55 / 9.3 * (RI + 2.2 - gy) * 1.9; b.tri(Vector3(-hw - .1, gy, z), Vector3(hw + .1, gy, z), Vector3(0, gy + gh, z), S, "stone"); b.tri(Vector3(hw, gy, z - .9), Vector3(-hw, gy, z - .9), Vector3(0, gy + gh, z - .9), S, "stone"); _ortgang(b, hw + .15, gy + .1, gy + gh + .25, z); kreuz(b, Vector3(0, gy + gh + .25, z - .3), 1.7)
	rose(b, 0, gy + 1.35, z + .03, .85, false); _pass(b, Vector3(0, gy + 1.35, z + .08), .85, 6, S2)
	# Dach hinter dem Giebel bis zum Schiff
	for s: float in [-1.0, 1.0]:
		var A := Vector3(s * hw, gy - .1, z - .8); var B := Vector3(s * hw, RI - hw * (RI - EA) / 9.75, -6.6); var C := Vector3(0, RI, -6.6); var D := Vector3(0, gy + gh - .2, z - .8)
		if s > 0: b.quad(A, B, C, D, SL, "brick")
		else: b.quad(B, A, D, C, SL, "brick")
	# Vorhalle: drei Boegen
	var pz := .45; var bw := 2.62
	for i in 3:
		var x := (i - 1) * bw; feld(b, x - bw * .5, x + bw * .5, FL - .1, 6.6, pz, x, 2.0, FL, 4.35, .9, S); feld_innen(b, x - bw * .5, x + bw * .5, FL, 6.4, pz - .9, x, 2.0, FL, 4.35)
		var sp := FL + 4.35 - 2.0 * .866
		for k in 3: stab(b, x, sp, 2.0 + .16 + k * .17, pz + .05 - k * .0, .07, S2 if k % 2 else S)
		for k in 9: for s: float in [-1.0, 1.0]: var p := _sb(2.5, k, 9); b.ball(Vector3(x + p.x * s, sp + p.y, pz + .10), .075, S2, 6)
		# Wimperg mit Blendmasswerk, Krabben, Kreuzblume
		var y0 := sp + .65; var y1 := 7.55; var ap := 1.15 * sqrt(3.0) + sp - .02
		for k in 9:
			var ya := lerpf(y0, ap, k / 9.0); var yb := lerpf(y0, ap, (k + 1) / 9.0); var ga := 1.24 * (y1 - ya) / (y1 - y0); var gb := 1.24 * (y1 - yb) / (y1 - y0); var ba := sqrt(maxf(0, 5.29 - (ya - sp) * (ya - sp))) - 1.15; var bb := maxf(0, sqrt(maxf(0, 5.29 - (yb - sp) * (yb - sp))) - 1.15); if ba >= ga and bb >= gb: continue
			ba = minf(ba, ga); bb = minf(bb, gb); b.quad(Vector3(x - ga, ya, pz + .12), Vector3(x - ba, ya, pz + .12), Vector3(x - bb, yb, pz + .12), Vector3(x - gb, yb, pz + .12), S); b.quad(Vector3(x + ba, ya, pz + .12), Vector3(x + ga, ya, pz + .12), Vector3(x + gb, yb, pz + .12), Vector3(x + bb, yb, pz + .12), S)
		var gt := 1.24 * (y1 - ap) / (y1 - y0); b.tri(Vector3(x - gt, ap, pz + .12), Vector3(x + gt, ap, pz + .12), Vector3(x, y1, pz + .12), S)
		for s: float in [-1.0, 1.0]: b.rod(Vector3(x + s * 1.25, y0, pz + .16), Vector3(x, y1 + .05, pz + .16), .085, S2, 6); for k in 6: var u := (k + .6) / 6.5; b.ball(Vector3(x + s * (1.36 * (1 - u)), y0 + (y1 - y0) * u + .07, pz + .18), .10, S2, 6)
		b.torus(Vector3(x, y0 + 1.15, pz + .16), .42, .05, S2, 18, "std", Basis(Vector3.RIGHT, PI / 2)); _pass(b, Vector3(x, y0 + 1.15, pz + .15), .40, 4, S2); b.rod(Vector3(x, y1, pz + .12), Vector3(x, y1 + .55, pz + .12), .07, S2, 6); b.ball(Vector3(x, y1 + .55, pz + .12), .20, S2, 8, "std", Vector3(1, .6, 1)); b.ball(Vector3(x, y1 + .78, pz + .12), .10, S2, 6)
	b.box(Vector3(0, 6.7, .2), Vector3(hw * 2 + .2, .24, .8), S2)
	for i in 4: # Saeulen, Figuren, Baldachine
		var x := (i - 1.5) * bw; for s: float in [-1.0, 1.0]: b.rod(Vector3(x + s * .20, FL, pz + .10), Vector3(x + s * .20, 3.75, pz + .10), .10, S, 10)
		b.lathe(Vector3(x, 3.6, pz + .08), [Vector2(.20, 0), Vector2(.36, .18), Vector2(.38, .30), Vector2(0, .30)], S2, 12); b.box(Vector3(x, FL + .12, pz + .08), Vector3(.75, .26, .5), RS, "std", "d"); b.lathe(Vector3(x, 4.55, pz + .30), [Vector2(.05, 0), Vector2(.24, .22), Vector2(.26, .32), Vector2(0, .32)], S2, 10)
		_figur(b, Vector3(x, 4.88, pz + .30), i); b.lathe(Vector3(x, 6.75, pz + .30), [Vector2(.30, 0), Vector2(.32, .12), Vector2(.10, .5), Vector2(.05, 1.1), Vector2(0, 1.15)], S2, 8); b.ball(Vector3(x, 7.95, pz + .30), .11, S2, 6)
	# Vorhalle innen, Boden, Stufen
	for s: float in [-1.0, 1.0]: b.box(Vector3(s * 4.0, 3.7, -1.6), Vector3(.25, 5.6, 3.6), S.darkened(.35), "stone", "td"); b.box(Vector3(s * 4.02, 2.8, pz * .5), Vector3(.24, 7.6, pz + .1), S, "stone", "b")
	b.box(Vector3(0, FL - .75, -1.4), Vector3(8.0, 1.5, 4.0), Color(.62, .58, .52), "stone", "db"); b.box(Vector3(0, 6.45, -1.6), Vector3(8, .12, 3.4), S.darkened(.45), "plaster")
	for i in 6: b.box(Vector3(0, FL - .16 * (i + 1) - .55, pz + .1 + .19 + i * .36), Vector3(8.0 + i * .04, 1.1, .40 + i * .01), S2.darkened(.1), "stone", "db")
	for s: float in [-1.0, 1.0]:
		b.rod(Vector3(s * 3.9, FL + .95, pz + .15), Vector3(s * 3.9, .95, pz + 2.3), .028, BZ, 8, "metal"); for q: Vector2 in [Vector2(pz + .15, FL), Vector2(pz + 2.3, 0)]: b.rod(Vector3(s * 3.9, q.y - .1, q.x), Vector3(s * 3.9, q.y + .95, q.x), .025, BZ, 8, "metal")
		# dreiarmige Wandleuchte am Turmpfeiler
		var l := Vector3(s * 5.05, 4.3, 1.45); b.rod(l + Vector3(0, -1.1, -.1), l + Vector3(0, .5, -.1), .04, BZ, 8, "metal"); b.rod(l + Vector3(-.62, 0, .1), l + Vector3(.62, 0, .1), .03, BZ, 8, "metal"); b.rod(l + Vector3(0, 0, -.4), l + Vector3(0, 0, .1), .04, BZ, 8, "metal")
		for k in 3: var q := l + Vector3((k - 1) * .62, .05 + (.12 if k == 1 else 0.0), .1); b.lathe(q, [Vector2(.07, 0), Vector2(.17, .42)], Color(1, .85, .6), 6, "emit"); b.lathe(q + Vector3(0, .42, 0), [Vector2(.25, 0), Vector2(.06, .16), Vector2(0, .22)], Color(.30, .52, .47), 8, "std")
	# Innenwand der Vorhalle mit Tueroeffnung
	feld(b, -4, 4, FL - .1, 6.45, -3.3, 0, 2.1, FL, 3.5, .35, S.darkened(.35)); feld_innen(b, -4, 4, FL, 6.4, -3.65, 0, 2.1, FL, 3.5, IN)
	for s: float in [-1.0, 1.0]: var o := b.xf; b.xf = Transform3D(Basis(Vector3.UP, -s * 1.45), Vector3(s * 1.03, FL, -3.68)); b.box(Vector3(-s * .5, 1.45, -.03), Vector3(1.0, 2.9, .07), Color(.36, .19, .10), "wood"); for k in 3: b.box(Vector3(-s * .5, .5 + k * .95, -.03), Vector3(.96, .07, .10), BZ, "metal"); b.xf = o
static func feld_innen(b: MB, x0: float, x1: float, y0: float, y1: float, z: float, x: float, w: float, ys: float, h: float, c := S, m := "stone") -> void:
	# Rueckseite eines Felds, schaut nach -z
	var o := b.xf; b.xf = o * Transform3D(Basis(Vector3.UP, PI), Vector3(0, 0, z)); feld(b, -x1, -x0, y0, y1, 0, -x, w, ys, h, 0, c, "plaster" if c == IN else m); b.xf = o
static func _figur(b: MB, p: Vector3, i: int) -> void:
	var c := S2.lightened(.06); b.lathe(p, [Vector2(.17, 0), Vector2(.19, .1), Vector2(.15, .7), Vector2(.17, 1.05), Vector2(.20, 1.18), Vector2(.07, 1.30), Vector2(.06, 1.36)], c, 12); b.ball(p + Vector3(0, 1.47, .01), .105, c, 10, "std", Vector3(.9, 1.15, 1)); b.ball(p + Vector3(0, 1.49, -.03), .118, c.darkened(.1), 8)
	for s: float in [-1.0, 1.0]: b.rod(p + Vector3(s * .19, 1.12, 0), p + Vector3(s * .22, .82, .08), .05, c, 6); b.rod(p + Vector3(s * .22, .82, .08), p + Vector3(s * .05 * (1 if i % 2 else -1), .92 + .05 * i, .20), .042, c, 6)
	for k in 6: var a := -1.1 + k * .44; b.rod(p + Vector3(sin(a) * .185, .03, cos(a) * .185), p + Vector3(sin(a) * .15, .85, cos(a) * .15), .018, c.darkened(.12), 5)
	if i % 2: b.box(p + Vector3(0, .95, .22), Vector3(.16, .20, .05), c.darkened(.1))
	else: b.rod(p + Vector3(.20, .1, .16), p + Vector3(.20, 1.6, .12), .018, c.darkened(.1), 5)
# ---------------------------------------------------------------- Tuerme
static func _turm(b: MB, s: float) -> void:
	var cx := s * 6.95; var cz := -3.1; var h := 3.1; var o := b.xf
	for i in 4:
		var T := Transform3D(Basis(Vector3.UP, PI * .5 * i), Vector3(cx, 0, cz)) * Transform3D(Basis(), Vector3(0, 0, h)); b.xf = T
		var innen := (i == 1 and s < 0) or (i == 3 and s > 0); var sued := i == 2
		if not innen and not sued:
			b.quad(Vector3(-h, -2.5, .08), Vector3(h, -2.5, .08), Vector3(h, 1.5, .08), Vector3(-h, 1.5, .08), RS, "stone"); feld(b, -h, h, 1.5, 6.6, 0, 0, .75, 3.3, 2.1, .3, S); b.box(Vector3(0, 4.2, -.3), Vector3(.8, 2.4, .02), DK, "dglass"); b.box(Vector3(0, 6.7, .1), Vector3(h * 2 + .1, .24, .4), S2)
			feld(b, -h, h, 6.6, 16.6, 0, 0, 1.15, 7.9, 6.0, .4, S); rahmen(b, 0, 1.15, 7.9, 6.0, 0, .22, .10, S2); glas(b, 0, 1.15, 7.9, 6.0, -.33, 2, .1, S2, .3)
		else: b.quad(Vector3(-h, FL if innen else 14.0, 0), Vector3(h, FL if innen else 14.0, 0), Vector3(h, 16.6, 0), Vector3(-h, 16.6, 0), S, "stone")
		b.box(Vector3(0, 16.7, .1), Vector3(h * 2 + .2, .3, .5), S2); b.quad(Vector3(-h, 16.6, 0), Vector3(h, 16.6, 0), Vector3(h, 23.6, 0), Vector3(-h, 23.6, 0), S, "stone")
		for k in 5: var x := -h + .75 + k * (h * 2 - 1.5) / 4.0; b.rod(Vector3(x, 17.0, .10), Vector3(x, 18.6, .10), .085, S2, 8); if k < 4: stab(b, x + (h * 2 - 1.5) / 8.0, 18.7, (h * 2 - 1.5) / 4.0 - .06, .10, .075, S2)
		b.box(Vector3(0, 17.9, .03), Vector3(.45, 1.5, .02), DK, "dglass"); _uhr(b, Vector3(0, 21.4, .06)); fries(b, -h, h, 23.2, 0); b.box(Vector3(0, 23.7, .05), Vector3(h * 2 + .3, .26, .5), S2)
		# Eckpfeiler mit Giebelchen
		for q: float in [-1.0, 1.0]:
			if sued or innen and q * s * (1 if i == 1 else -1) > 9: continue
			var px := q * (h - .5); var u := .95 if not innen else 0.0
			if u > 0: b.box(Vector3(px, .1, u * .5 + .05), Vector3(1.24, 3.2, u + .2), RS, "stone", "b"); b.box(Vector3(px, 4.2, u * .5), Vector3(1.0, 5.2, u), S, "stone", "b"); _schr(b, px, 1.0, 6.8, 0, u, u * .6); b.box(Vector3(px, 11.8, u * .3), Vector3(.95, 10.2, u * .6), S, "stone", "b"); _schr(b, px, .95, 16.8, 0, u * .6, .2)
			b.box(Vector3(px, 19.8, .16), Vector3(.95, 6.2, .36), S, "stone", "b"); b.tri(Vector3(px - .58, 22.6, .40), Vector3(px + .58, 22.6, .40), Vector3(px, 23.9, .40), S2); b.quad(Vector3(px - .58, 22.6, 0), Vector3(px - .58, 22.6, .42), Vector3(px, 23.9, .42), Vector3(px, 23.9, 0), S2); b.quad(Vector3(px + .58, 22.6, .42), Vector3(px + .58, 22.6, 0), Vector3(px, 23.9, 0), Vector3(px, 23.9, .42), S2)
	b.xf = Transform3D(Basis(), Vector3(cx, 0, cz)); b.box(Vector3(0, 23.75, 0), Vector3(h * 2, .2, h * 2), S2, "stone")
	# Achteckige Glockenstube, vier Seiten offen
	var r := 2.55; var wb := 2.75; var y0 := 23.8; var y1 := 33.2; var e := r - wb * .5   # Eckschraege
	for i in 4:
		var T := Transform3D(Basis(Vector3.UP, PI * .5 * i), Vector3(cx, 0, cz)); b.xf = T * Transform3D(Basis(), Vector3(0, 0, r)); feld(b, -wb * .5, wb * .5, y0, y1, 0, 0, 1.55, 24.6, 7.9, .45, S); feld_innen(b, -wb * .5, wb * .5, y0, y1, -.45, 0, 1.55, 24.6, 7.9); rahmen(b, 0, 1.55, 24.6, 7.9, 0, .2, .10, S2)
		var sp := 24.6 + 7.9 - 1.55 * .866; b.rod(Vector3(0, 24.6, -.2), Vector3(0, sp + .2, -.2), .07, S2, 8); for q: float in [-.39, .39]: stab(b, q, sp - .1, .76, -.2, .06, S2, -1.0, "std", 4)
		_pass(b, Vector3(0, sp + .62, -.2), .42, 4, S2); for k in 5: b.box(Vector3(0, 25.4 + k * 1.1, -.25), Vector3(1.5, .07, .30), Color(.25, .22, .2), "wood")
		# Wimperg darueber
		b.tri(Vector3(-1.15, 32.0, .16), Vector3(1.15, 32.0, .16), Vector3(0, 35.2, -.10), S2); b.tri(Vector3(1.15, 32.0, .10), Vector3(-1.15, 32.0, .10), Vector3(0, 35.2, -.16), S2); for q: float in [-1.0, 1.0]: for k in 5: var u := (k + .5) / 5.5; b.ball(Vector3(q * 1.2 * (1 - u), 32.0 + 3.2 * u, .12 - .22 * u), .11, S2, 6)
		b.ball(Vector3(0, 35.35, -.12), .2, S2, 8, "std", Vector3(1, .7, 1))
		# Schraegseite mit Fiale
		b.xf = T; var A := Vector3(wb * .5, 0, r); var B := Vector3(r, 0, wb * .5); b.quad(A + Vector3(0, y0, 0), B + Vector3(0, y0, 0), B + Vector3(0, y1, 0), A + Vector3(0, y1, 0), S, "stone"); b.quad(Vector3(r - .45, y0, wb * .5), Vector3(wb * .5, y0, r - .45), Vector3(wb * .5, y1, r - .45), Vector3(r - .45, y1, wb * .5), S, "stone")
		var M := (A + B) * .5 + Vector3(.18, 0, .18); b.xf = T * Transform3D(Basis(Vector3.UP, PI * .25), M); b.box(Vector3(0, 27.0, .1), Vector3(.95, 6.4, .7), S, "stone", "d"); fiale(b, Vector3(0, 30.0, .12), .62, 1.0, 2.6, S2); b.box(Vector3(0, 31.8, -.1), Vector3(.7, 3.2, .4), S, "stone", "d"); fiale(b, Vector3(0, y1 - .1, -.05), .52, 1.5, 2.2, S2)
	b.xf = Transform3D(Basis(), Vector3(cx, 0, cz)); b.lathe(Vector3(0, y1 - .1, 0), [Vector2(2.75, 0), Vector2(2.95, .2), Vector2(2.95, .42), Vector2(2.4, .55)], S2, 8, "std", Basis(Vector3.UP, PI / 8)); b.lathe(Vector3(0, 27.0, 0), [Vector2(.62, 0), Vector2(.56, .15), Vector2(.36, .7), Vector2(.30, .95), Vector2(0, 1.0)], Color(.28, .22, .12), 16, "metal"); b.box(Vector3(0, 28.3, 0), Vector3(4.6, .22, .25), Color(.25, .16, .1), "wood")
	# Helm: acht Seiten, Schlitze, Krabben, doppelte Kreuzblume
	var hy := 33.6; var HH := 13.6; var R0 := 2.35; var R1 := .34
	for i in 8:
		var a0 := TAU * (i - .5) / 8; var a1 := TAU * (i + .5) / 8; var P := Vector3(sin(a0), 0, cos(a0)); var Q := Vector3(sin(a1), 0, cos(a1)); b.quad(P * R0 + Vector3(0, hy, 0), Q * R0 + Vector3(0, hy, 0), Q * R1 + Vector3(0, hy + HH, 0), P * R1 + Vector3(0, hy + HH, 0), S.darkened(.06), "stone")
		var N := (P + Q) * .5; for k in 5: # Schlitzfenster im Helm
			var u0 := .10 + k * .165; var u1 := u0 + .10; var ra := lerpf(R0, R1, u0) + .02; var rb := lerpf(R0, R1, u1) + .02; var sd := Vector3(N.z, 0, -N.x).normalized(); var ww := .13 * (1 - u0 * .7); b.quad(N * ra - sd * ww + Vector3(0, hy + HH * u0, 0), N * ra + sd * ww + Vector3(0, hy + HH * u0, 0), N * rb + sd * ww * .7 + Vector3(0, hy + HH * u1, 0), N * rb - sd * ww * .7 + Vector3(0, hy + HH * u1, 0), DK)
		b.rod(P * (R0 + .03) + Vector3(0, hy, 0), P * (R1 + .03) + Vector3(0, hy + HH, 0), .075, S2, 6)
		for k in 13: var u := (k + .6) / 13.5; b.ball(P * (lerpf(R0, R1, u) + .16) + Vector3(0, hy + HH * u, 0), .125 - .03 * u, S2, 6, "std", Vector3(1.25, .7, 1.25))
	for q: Vector3 in [Vector3(.5, hy + HH - .1, .3), Vector3(.98, hy + HH + 1.0, .46), Vector3(.52, hy + HH + 1.8, .36)]: b.lathe(Vector3(0, q.y, 0), [Vector2(.18, -.35), Vector2(q.x, 0), Vector2(q.x * .92, q.z * .5), Vector2(.16, q.z)], S2, 8); for k in 8: b.ball(Vector3(sin(TAU * k / 8) * q.x, q.y + .05, cos(TAU * k / 8) * q.x), q.x * .20, S2, 6)
	b.rod(Vector3(0, hy + HH, 0), Vector3(0, hy + HH + 2.5, 0), .2, S2, 8, "std", .1); b.ball(Vector3(0, hy + HH + 2.55, 0), .2, S2, 8); b.rod(Vector3(0, hy + HH + 2.5, 0), Vector3(0, hy + HH + 4.0, 0), .025, BZ, 6, "metal", .01); b.xf = o
static func _uhr(b: MB, p: Vector3) -> void:
	var ax := Basis(Vector3.RIGHT, PI / 2); b.lathe(p + Vector3(0, 0, .06), [Vector2(1.02, -.12), Vector2(1.02, .0), Vector2(0, .0)], Color(.025, .025, .03), 32, "std", ax); b.torus(p + Vector3(0, 0, .06), 1.0, .05, Color(.80, .62, .28), 32, "metal", ax); var o := b.xf
	for i in 12: b.xf = o * Transform3D(Basis(Vector3.BACK, TAU * i / 12), p); b.box(Vector3(0, .80, .09), Vector3(.05 if i % 3 else .10, .22, .02), Color(.85, .66, .28), "metal")
	for q: Vector3 in [Vector3(-2.2, .52, .08), Vector3(.35, .78, .05)]: b.xf = o * Transform3D(Basis(Vector3.BACK, q.x), p); b.box(Vector3(0, q.y * .5 - .08, .11), Vector3(q.z, q.y, .02), Color(.88, .70, .32), "metal")
	b.xf = o
# ---------------------------------------------------------------- Innenraum
const JI := [-6.4, -12.95, -19.9, -26.85, -32.5]
const VS := 11.2
const VA := 17.0
static func _gw(u: float) -> float: # Spitztonne, u 0 am Rand, 1 in der Mitte
	return VS + (VA - VS) * sqrt(clampf(1.0 - pow(1.0 - u, 1.75), 0, 1))
static func _hoehe(x: float, z: float) -> float:
	var i := 0; for k in 4: if z <= JI[k] and z >= JI[k + 1]: i = k
	var u: float = 1.0 - absf((z - (JI[i] + JI[i + 1]) * .5) / ((JI[i] - JI[i + 1]) * .5)); var fz := _gw(u); var fx := _gw(1.0 - absf(x) / 6.3) if absf(x) < 6.3 else 0.0; return maxf(fx, fz)
static func _innen(b: MB) -> void:
	var FB := Color(.86, .66, .42); b.box(Vector3(0, FL - .1, -19.5), Vector3(17.9, .2, 26.2), FB, "wood", "d"); b.box(Vector3(0, FL - .1, -5.0), Vector3(7.8, .2, 2.9), Color(.74, .69, .62), "stone", "d"); b.box(Vector3(0, FL - .16, -3.45), Vector3(2.1, .32, .5), Color(.74, .69, .62), "stone", "d"); b.box(Vector3(0, FL + .003, -18.6), Vector3(2.1, .02, 30.0), Color(.80, .74, .63), "stone", "d")
	for s: float in [-1.0, 1.0]:
		var W := Transform3D(Basis(Vector3(0, 0, s), Vector3.UP, Vector3(-s, 0, 0)), Vector3(s * 8.86, 0, 0)); b.xf = W
		for i in 4:
			var u0: float = JO[i] * s; var u1: float = JO[i + 1] * s; if u0 > u1: var q := u0; u0 = u1; u1 = q
			var x := (u0 + u1) * .5; var w := 2.3 if i < 3 else 1.9; feld(b, u0, u1, FL, 17.4, 0, x, w, 7.4, 6.2, .12, IN, "plaster"); rahmen(b, x, w, 7.4, 6.2, 0, .20, .04, IS); b.box(Vector3(x, FL + .75, .03), Vector3(u1 - u0, 1.5, .06), Color(.33, .15, .08), "wood", "b"); b.box(Vector3(x, FL + 1.52, .06), Vector3(u1 - u0, .07, .12), Color(.30, .13, .07), "wood"); rose(b, x, 4.1, .05, .70, true)
		b.xf = Transform3D(Basis(Vector3(0, 0, s), Vector3.UP, Vector3(-s, 0, 0)), Vector3(s * 6.35, 0, 0))   # Arkade
		for i in 4:
			var u0: float = JI[i] * s; var u1: float = JI[i + 1] * s; if u0 > u1: var q := u0; u0 = u1; u1 = q
			var n := 3 if i < 3 else 2; var a := .45; var bw := (u1 - u0 - a * 2) / n
			for k in n:
				var x0 := u0 + a + bw * k; var c := x0 + bw * .5; feld(b, x0, x0 + bw, FL, 6.35, 0, c, bw - .30, FL, 4.0, .34, IN, "plaster"); feld_innen(b, x0, x0 + bw, FL, 6.35, -.34, c, bw - .30, FL, 4.0, IN); stab(b, c, FL + 4.0 - (bw - .3) * .866, bw - .26, .03, .085, IS)
				if k > 0: b.cyl(Vector3(x0, FL, -.17), .17, 2.15, IS, 14, "std"); b.lathe(Vector3(x0, FL + 2.1, -.17), [Vector2(.17, 0), Vector2(.20, .05), Vector2(.18, .1), Vector2(.30, .36), Vector2(.31, .44)], IS, 12); b.lathe(Vector3(x0, FL, -.17), [Vector2(.30, 0), Vector2(.30, .14), Vector2(.21, .24), Vector2(.17, .30)], IS, 14)
			b.box(Vector3((u0 + u1) * .5, 6.45, -.05), Vector3(u1 - u0, .2, .5), IS); b.box(Vector3((u0 + u1) * .5, 7.42, -.05), Vector3(u1 - u0, .14, .34), IS); var m := roundi((u1 - u0 - .9) / 1.05); var mw := (u1 - u0 - .9) / m
			for k in m: # durchbrochene Bruestung mit Vierpaessen
				var c := Vector3(u0 + .45 + mw * (k + .5), 6.95, -.05); _pass(b, c, .40, 4, IS); b.torus(c, .43, .045, IS, 16, "std", Basis(Vector3.RIGHT, PI / 2)); b.box(Vector3(u0 + .45 + mw * k, 6.95, -.05), Vector3(.12, .82, .22), IS, "std", "td")
		b.xf = Transform3D()
		b.box(Vector3(s * 7.7, 6.42, -19.5), Vector3(2.4, .2, 26.4), Color(.36, .22, .13), "wood"); for i in 18: b.box(Vector3(s * 7.7, 6.25, -7.2 - i * 1.45), Vector3(2.4, .16, .14), Color(.28, .16, .09), "wood", "t")
		for i in 5: # Wandpfeiler bis zum Gewoelbe
			var z: float = JI[i]; if i == 0: z -= .35
			if i == 4: z += .3
			b.box(Vector3(s * 6.35, (FL + VS) * .5, z), Vector3(.62, VS - FL, .72), IS, "stone", "td"); b.rod(Vector3(s * 6.0, FL, z), Vector3(s * 6.0, VS, z), .16, IS, 12); b.box(Vector3(s * 6.2, FL + .3, z), Vector3(1.1, .6, 1.05), IS, "stone", "d"); b.lathe(Vector3(s * 6.15, VS - .55, z), [Vector2(.34, 0), Vector2(.40, .1), Vector2(.36, .2), Vector2(.58, .5), Vector2(.60, .62), Vector2(0, .62)], IS, 12)
			b.box(Vector3(s * 8.75, 9.4, z), Vector3(.3, 5.4, .45), IS, "stone", "td")
	# Kreuzrippengewoelbe
	var q := b._q("plaster"); var NX := 28; var hd := .02
	var nrm := func(x: float, z: float) -> Vector3: return Vector3(_hoehe(x + hd, z) - _hoehe(x - hd, z), -2 * hd, _hoehe(x, clampf(z + hd, -32.5, -6.4)) - _hoehe(x, clampf(z - hd, -32.5, -6.4))).normalized()
	for i in 4:
		var NZ := 12
		for a in NX: for c in NZ:
			var xa := lerpf(-8.86, 8.86, float(a) / NX); var xb := lerpf(-8.86, 8.86, float(a + 1) / NX); var za := lerpf(JI[i], JI[i + 1], float(c) / NZ); var zb := lerpf(JI[i], JI[i + 1], float(c + 1) / NZ); var P := [Vector3(xa, _hoehe(xa, za), za), Vector3(xb, _hoehe(xb, za), za), Vector3(xb, _hoehe(xb, zb), zb), Vector3(xa, _hoehe(xa, zb), zb)]
			var fn: Vector3 = nrm.call((xa + xb) * .5, (za + zb) * .5); for v in [0, 1, 2, 0, 2, 3]: b.vert(q, P[v], fn, IN)
		var mz: float = (JI[i] + JI[i + 1]) * .5; var hz: float = (JI[i] - JI[i + 1]) * .5
		for sx: float in [-1.0, 1.0]: for sz: float in [-1.0, 1.0]:
			var vor := Vector3(sx * 6.2, VS, mz + sz * hz); for k in range(1, 13): var u := k / 12.0; var p := Vector3(sx * 6.2 * (1 - u), _gw(u) - .04, mz + sz * hz * (1 - u)); b.rod(vor, p, .085, IS, 6); vor = p
		b.ball(Vector3(0, VA - .1, mz), .30, IS, 12, "std", Vector3(1, .5, 1)); b.torus(Vector3(0, VA - .12, mz), .42, .05, IS, 16)
	for i in range(1, 5):
		for s: float in [-1.0, 1.0]: var vor := Vector3(s * 6.1, VS, JI[i]); for k in range(1, 13): var u := k / 12.0; var p := Vector3(s * 6.1 * (1 - u), _gw(u) - .05, JI[i]); b.rod(vor, p, .15, IS, 8); vor = p
	# Nordwand: Orgelempore, Seiten neben dem Durchgang
	for s: float in [-1.0, 1.0]: b.box(Vector3(s * 6.45, 9.2, -6.25), Vector3(4.9, 16.4, .3), IN, "plaster", "f")
	b.box(Vector3(0, 11.9, -4.45), Vector3(8.2, 11.0, .2), IN, "plaster", "f"); b.box(Vector3(0, 16.2, -5.4), Vector3(8.0, 1.8, 2.0), IN, "plaster"); b.box(Vector3(0, 6.38, -4.9), Vector3(8.0, .22, 3.0), IS, "stone")
	for s: float in [-1.0, 1.0]: b.box(Vector3(s * 3.9, 3.7, -5.0), Vector3(.2, 5.5, 2.9), IN, "plaster"); b.box(Vector3(s * 3.9, 9.4, -4.6), Vector3(.2, 6.2, 3.4), IN, "plaster")
	var E := [Vector2(-4, -6.4), Vector2(-2.6, -7.8), Vector2(2.6, -7.8), Vector2(4, -6.4)]
	for i in 3:
		var p: Vector2 = E[i]; var r: Vector2 = E[i + 1]; var L := p.distance_to(r); var d := (r - p) / L; b.xf = Transform3D(Basis(Vector3(-d.x, 0, -d.y), Vector3.UP, Vector3(d.y, 0, -d.x)), Vector3(r.x, 0, r.y)); b.box(Vector3(L * .5, 6.45, 0), Vector3(L, .3, .3), IS); b.box(Vector3(L * .5, 7.45, 0), Vector3(L + .1, .14, .3), IS); var m := maxi(2, roundi(L / .85)); for k in m: var c := Vector3(L * (k + .5) / m, 6.98, 0); _pass(b, c, .36, 4, IS); b.torus(c, .38, .045, IS, 14, "std", Basis(Vector3.RIGHT, PI / 2)); b.box(Vector3(L * k / m, 6.98, 0), Vector3(.10, .8, .2), IS)
	b.xf = Transform3D(); b.quad(Vector3(-4, 6.45, -6.4), Vector3(4, 6.45, -6.4), Vector3(2.6, 6.45, -7.8), Vector3(-2.6, 6.45, -7.8), IS); b.quad(Vector3(-2.6, 6.3, -7.8), Vector3(2.6, 6.3, -7.8), Vector3(4, 6.3, -6.4), Vector3(-4, 6.3, -6.4), IS)
	for s: float in [-1.0, 1.0]: b.xf = Transform3D(Basis(Vector3.UP, PI), Vector3(0, 0, -6.42)); stab(b, s * 2.62, 3.6, 2.4, 0, .1, IS, FL); b.xf = Transform3D()
	b.xf = Transform3D(Basis(Vector3.UP, PI), Vector3(0, 0, -6.42)); stab(b, 0, 3.6, 2.5, 0, .12, IS, FL); b.xf = Transform3D()
	# Chorraum: Waende, Fenster, Gewoelbe
	for i in 5:
		var p: Vector2 = AP[i]; var r: Vector2 = AP[i + 1]; var mid := (p + r) * .5; var inn := (Vector2(0, -34) - mid).normalized(); var u := (r - p).normalized(); var nn := Vector2(-u.y, u.x); if nn.dot(inn) < 0: nn = -nn
		var X := Vector3.UP.cross(Vector3(nn.x, 0, nn.y)); var org := p if X.dot(Vector3(u.x, 0, u.y)) > 0 else r; b.xf = Transform3D(Basis(X, Vector3.UP, Vector3(nn.x, 0, nn.y)), Vector3(org.x, 0, org.y) + Vector3(nn.x, 0, nn.y) * .42); var L := p.distance_to(r); var gw := 2.0 if i in [1, 2, 3] else 1.3
		feld(b, .0, L, FL, 13.4, 0, L * .5, gw, 5.4, 6.9, .1, IN, "plaster"); rahmen(b, L * .5, gw, 5.4, 6.9, 0, .16, .04, IS); b.rod(Vector3(.1, FL, .02), Vector3(.1, 11.0, .02), .10, IS, 8); b.xf = Transform3D()
		var top := Vector3(0, 15.6, -34.6); var k0 := Vector3(p.x, 11.0, p.y).lerp(Vector3(0, 11.0, -34.6), .08); var k1 := Vector3(r.x, 11.0, r.y).lerp(Vector3(0, 11.0, -34.6), .08)
		for k in 8:
			var a0 := k / 8.0; var a1 := (k + 1) / 8.0; var hf := func(v: Vector3, a: float) -> Vector3: var z := v.lerp(top, a); z.y = lerpf(11.0, top.y, sqrt(1 - pow(1 - a, 1.8))); return z
			var P := [hf.call(k0, a0), hf.call(k1, a0), hf.call(k1, a1), hf.call(k0, a1)]; b.quad(P[0], P[1], P[2], P[3], IN, "plaster"); b.quad(P[1], P[0], P[3], P[2], IN, "plaster"); b.rod(P[0], P[3], .08, IS, 6)
	feld(b, -8.95, 8.95, FL, 17.4, -32.4, 0, 10.1, FL, 14.5, .5, IN, "plaster"); stab(b, 0, FL + 14.5 - 10.1 * .866, 10.1, -32.4, .16, IS, FL)
	for i in 5: var p: Vector2 = AP[i]; var r: Vector2 = AP[i + 1]; b.tri(Vector3(r.x, FL + .33, r.y), Vector3(p.x, FL + .33, p.y), Vector3(0, FL + .33, -34), Color(.74, .69, .62), "stone")
	b.box(Vector3(0, FL + .16, -33.0), Vector3(9.8, .34, 2.4), Color(.74, .69, .62), "stone", "d"); b.box(Vector3(0, FL + .08, -30.2), Vector3(9.5, .17, 1.2), Color(.74, .69, .62), "stone", "d"); b.box(Vector3(0, FL + .16, -31.2), Vector3(9.5, .34, 1.4), Color(.74, .69, .62), "stone", "d")
static func _einrichtung(b: MB) -> void:
	# Eichenbaenke mit grauen Polstern
	for r in 16:
		var z := -9.4 - r * 1.22
		for s: float in [-1.0, 1.0]:
			for k in 4:
				var x := s * (1.75 + k * 1.08); b.box(Vector3(x, FL + .44, z), Vector3(1.04, .05, .42), OAK, "wood"); b.box(Vector3(x, FL + .485, z), Vector3(.98, .045, .38), Color(.52, .51, .49), "carpet", "d"); b.box(Vector3(x, FL + .76, z + .23), Vector3(1.04, .40, .035), OAK, "wood"); for q: float in [-.48, .48]: b.box(Vector3(x + q, FL + .21, z - .17), Vector3(.05, .42, .05), OAK, "std", "td"); b.box(Vector3(x + q, FL + .47, z + .22), Vector3(.05, .94, .05), OAK, "std", "d")
	# Radleuchter
	for z: float in [-12.0, -19.5, -27.0]:
		var c := Vector3(0, 8.8, z); b.torus(c, 1.25, .05, BZ, 32, "metal"); b.torus(c + Vector3(0, .26, 0), 1.25, .03, BZ, 32, "metal"); b.torus(c + Vector3(0, 1.5, 0), .45, .035, BZ, 20, "metal"); b.rod(c + Vector3(0, 1.5, 0), Vector3(0, 16.8, z), .02, BZ, 6, "metal")
		for i in 16: var a := TAU * i / 16; var p := c + Vector3(cos(a) * 1.25, 0, sin(a) * 1.25); b.lathe(p + Vector3(0, -.42, 0), [Vector2(0, 0), Vector2(.055, .03), Vector2(.055, .28), Vector2(.03, .32)], Color(1, .86, .62), 8, "emit3"); b.rod(p + Vector3(0, -.12, 0), p + Vector3(0, .26, 0), .02, BZ, 5, "metal"); if i % 2 == 0: b.rod(p + Vector3(0, .26, 0), c + Vector3(cos(a) * .45, 1.5, sin(a) * .45), .012, BZ, 4, "metal")
	# Orgel: rote Holzpfeifen in der Mitte, Zinnpfeifen aussen
	b.box(Vector3(0, 7.3, -5.0), Vector3(6.6, 1.5, .9), Color(.22, .12, .08), "wood")
	for t in [[-2.65, 9, .15, 4.0, 0], [-1.35, 8, .14, 5.0, 0], [0.0, 13, .14, 6.6, 1], [1.35, 8, .14, 5.0, 0], [2.65, 9, .15, 4.0, 0]]:
		var n: int = t[1]; for i in n:
			var u := (i - (n - 1) * .5) / (n * .5); var h: float = t[3] * (1.0 - .30 * absf(u)); var x: float = t[0] + (i - (n - 1) * .5) * t[2]; var rot: bool = t[4] == 1 and i % 2 == 0; b.cyl(Vector3(x, 8.15, -5.35 - .1 * (1 - absf(u))), .06, h, Color(.55, .16, .07) if rot else Color(.72, .73, .74), 8, "std" if rot else "metal"); b.cyl(Vector3(x, 7.95, -5.35 - .1 * (1 - absf(u))), .02, .2, Color(.6, .6, .6), 6, "metal", .06)
		for s: float in [-1.0, 1.0]: b.box(Vector3(t[0] + s * (n * .5 + .2) * t[2], 8.0 + t[3] * .4, -5.2), Vector3(.05, t[3] * .85, .4), Color(.80, .79, .75), "std")
	# Kanzel links, Altar, Taufstein, Liedertafel, Lesepult
	var k := Vector3(-5.0, FL, -29.2); b.lathe(k, [Vector2(.35, 0), Vector2(.30, .2), Vector2(.22, .4), Vector2(.22, 1.4), Vector2(.75, 1.9), Vector2(.80, 2.0), Vector2(.80, 3.0), Vector2(.88, 3.05), Vector2(.88, 3.18), Vector2(.72, 3.18), Vector2(.72, 2.05), Vector2(0, 2.05)], IS, 8); b.lathe(k + Vector3(0, 5.2, 0), [Vector2(1.05, 0), Vector2(1.1, .15), Vector2(.7, .4), Vector2(.2, 1.2), Vector2(.05, 1.8), Vector2(0, 1.85)], Color(.24, .13, .08), 8, "wood"); b.lathe(k + Vector3(0, 5.2, 0), [Vector2(0, .0), Vector2(1.05, 0)], Color(.24, .13, .08), 8, "wood")
	for i in 8: b.box(k + Vector3(-1.0 + .0 * i, .16 + i * .24, 1.0 + (8 - i) * .28), Vector3(.8, .3, .3), IS, "stone")
	var a := Vector3(0, FL + .33, -35.8); b.box(a + Vector3(0, .5, 0), Vector3(2.2, 1.0, .9), IS, "stone", "d"); b.box(a + Vector3(0, 1.04, 0), Vector3(2.5, .10, 1.1), Color(.82, .77, .69), "stone"); b.box(a + Vector3(0, 1.10, .1), Vector3(1.0, .012, 1.0), Color(.95, .94, .92)); kreuz(b, a + Vector3(0, 1.09, -.1), .85, Color(.75, .58, .25)); for s: float in [-.8, .8]: b.cyl(a + Vector3(s, 1.09, 0), .035, .42, Color(.96, .94, .88), 10); b.ball(a + Vector3(s, 1.56, 0), .025, Color(1, .75, .35), 6, "emit3", Vector3(1, 1.8, 1))
	b.lathe(Vector3(2.7, FL + .33, -33.0), [Vector2(.42, 0), Vector2(.40, .1), Vector2(.18, .25), Vector2(.16, .65), Vector2(.48, .85), Vector2(.52, 1.05), Vector2(.42, 1.05), Vector2(.36, .95), Vector2(0, .92)], IS, 8); b.box(Vector3(-2.3, FL + .9, -32.6), Vector3(.6, 1.15, .4), OAK, "wood", "d"); b.xf = Transform3D(Basis(Vector3.RIGHT, .4), Vector3(-2.3, FL + 1.5, -32.5)); b.box(Vector3.ZERO, Vector3(.7, .04, .5), OAK, "wood"); b.xf = Transform3D()
	for s: float in [-1.0, 1.0]: b.box(Vector3(s * 5.98, FL + 2.2, -13.35), Vector3(.05, 1.4, .7), OAK, "wood"); for i in 6: b.box(Vector3(s * 5.945, FL + 2.72 - i * .21, -13.35), Vector3(.012, .14, .52), Color(.94, .93, .9))
