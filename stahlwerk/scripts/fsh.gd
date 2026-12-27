class_name Fsh
## Festspielhaus Baden-Baden: Alter Bahnhof (Front) + Halle dahinter, innen die Kampf-Arena
const ST := Color(.80, .715, .59); const S2 := Color(.86, .785, .66); const RS := Color(.56, .35, .29); const ZN := Color(.50, .575, .65); const CR := Color(.90, .845, .73); const TE := Color(.47, .62, .64); const DG := Color(.05, .065, .075); const FR := Color(.13, .14, .14)
const MX := -15.75      # Achse Mittelbau
const C := Vector3(1.5, 0, -46)   # Arena-Mitte
static func _loft(b: MB, o: Vector3, rings: Array, col: Color, m := "zinc", ribs := false) -> void:
	for k in rings.size() - 1:
		var p: Array = rings[k]; var q: Array = rings[k + 1]; var c := [[-1, 1], [1, 1], [1, -1], [-1, -1]]
		for i in 4:
			var e: Array = c[i]; var f: Array = c[(i + 1) % 4]
			b.quad(o + Vector3(e[0] * p[0], p[2], e[1] * p[1]), o + Vector3(f[0] * p[0], p[2], f[1] * p[1]), o + Vector3(f[0] * q[0], q[2], f[1] * q[1]), o + Vector3(e[0] * q[0], q[2], e[1] * q[1]), col, m)
	if ribs:
		var hx: float = rings[0][0]; var hz: float = rings[0][1]
		for s in [-1, 1]:
			var x := -hx + .6; while x < hx: _rib(b, o, rings, x / hx, float(s), true, col); x += .75
			var z := -hz + .6; while z < hz: _rib(b, o, rings, z / hz, float(s), false, col); z += .75
static func _rib(b: MB, o: Vector3, r: Array, t: float, s: float, front: bool, col: Color) -> void:
	for k in r.size() - 1:
		var p := Vector3(t * r[k][0], r[k][2], s * r[k][1]) if front else Vector3(s * r[k][0], r[k][2], t * r[k][1]); var q := Vector3(t * r[k + 1][0], r[k + 1][2], s * r[k + 1][1]) if front else Vector3(s * r[k + 1][0], r[k + 1][2], t * r[k + 1][1]); b.rod(o + p, o + q, .035, col.lightened(.12), 4, "metal")
static func _corn(b: MB, x0: float, x1: float, z0: float, z1: float, y: float, c := S2, k := 1.0) -> void:
	var cx := (x0 + x1) / 2; var cz := (z0 + z1) / 2; var w := x1 - x0; var d := z1 - z0
	for q in [[.10, .16, .0], [.26, .12, .16], [.40, .14, .28]]: b.box(Vector3(cx, y + (q[2] + q[1] / 2) * k, cz), Vector3(w + q[0] * 2 * k, q[1] * k, d + q[0] * 2 * k), c, "stone")
## Bogenfenster mit Sprossen, Schlussstein und Archivolte
static func _bay(b: MB, x0: float, x1: float, y0: float, y1: float, z: float, r: float, sp: float, sill := .9, glass := true) -> void:
	var cx := (x0 + x1) / 2; b.arch_wall(x0, x1, y0, y1, z, r, sp, .45, ST, "stone", 12)
	for i in 14: var a := PI * (i + .5) / 14; b.quad(Vector3(cx + cos(a + .115) * (r + .02), sp + sin(a + .115) * (r + .02), z + .07), Vector3(cx + cos(a - .115) * (r + .02), sp + sin(a - .115) * (r + .02), z + .07), Vector3(cx + cos(a - .115) * (r + .30), sp + sin(a - .115) * (r + .30), z + .07), Vector3(cx + cos(a + .115) * (r + .30), sp + sin(a + .115) * (r + .30), z + .07), S2, "stone")
	b.box(Vector3(cx, sp + r + .18, z + .10), Vector3(.30, .52, .2), S2.lightened(.06), "stone"); for s in [-1, 1]: b.box(Vector3(cx + s * (r + .16), sp - .06, z + .08), Vector3(.42, .16, .18), S2, "stone")
	if not glass: return
	if sill > 0: b.box(Vector3(cx, y0 + sill / 2, z - .22), Vector3(r * 2, sill, .4), ST.darkened(.06), "stone"); b.box(Vector3(cx, y0 + sill + .04, z + .02), Vector3(r * 2 + .3, .1, .22), S2, "stone")
	b.box(Vector3(cx, (y0 + sill + sp + r) / 2, z - .42), Vector3(r * 2, sp + r - y0 - sill, .04), DG, "dglass")
	for t in [-.36, .36]: b.box(Vector3(cx + t * r * 1.0, (y0 + sill + sp) / 2 + r * .42, z - .36), Vector3(.07, sp - y0 - sill + r * .84, .06), FR)
	b.box(Vector3(cx, sp, z - .36), Vector3(r * 2, .10, .08), FR); b.box(Vector3(cx, (y0 + sill + sp) / 2, z - .36), Vector3(r * 2, .05, .05), FR)
static func _wing(b: MB, x0: float, x1: float, n: int, z0 := 0.0, zb := -18.6) -> void:
	var w := (x1 - x0) / n
	for i in n:
		var a := x0 + i * w; _bay(b, a, a + w, 0, 6.7, z0, minf(1.38, w * .36), 3.75, .75); b.box(Vector3(a, 3.35, z0 + .07), Vector3(.62, 6.7, .16), S2, "stone"); b.box(Vector3(a, 5.95, z0 + .12), Vector3(.78, .22, .24), S2, "stone"); b.box(Vector3(a + w / 2, 7.95, z0 - .25), Vector3(.9, .75, .35), S2, "stone"); b.ball(Vector3(a + w / 2, 8.3, z0 - .25), .45, S2, 10, "stone", Vector3(1, .8, .4))
		_bay_back(b, a, a + w, zb)
	b.box(Vector3(x1, 3.35, z0 + .07), Vector3(.62, 6.7, .16), S2, "stone"); b.box(Vector3((x0 + x1) / 2, .33, z0 + .08), Vector3(x1 - x0, .66, .22), RS, "stone"); _corn(b, x0, x1, zb, z0, 6.7)
	var cz := (z0 + zb) / 2; var hz := (z0 - zb) / 2; _loft(b, Vector3((x0 + x1) / 2, 7.25, cz), [[(x1 - x0) / 2, hz, 0], [(x1 - x0) / 2, hz - 3.2, 1.7], [(x1 - x0) / 2, 1.0, 2.7], [(x1 - x0) / 2, 0, 2.75]], ZN); var x := x0 + .4
	while x < x1:
		for s in [-1, 1]: b.rod(Vector3(x, 7.25, cz + s * hz), Vector3(x, 8.95, cz + s * (hz - 3.2)), .03, ZN.lightened(.12), 4, "metal")
		x += .7
static func _bay_back(b: MB, a: float, e: float, z: float) -> void: b.quad(Vector3(e, 0, z), Vector3(a, 0, z), Vector3(a, 6.7, z), Vector3(e, 6.7, z), ST, "stone"); b.box(Vector3((a + e) / 2, 2.6, z - .02), Vector3(1.7, 3.6, .06), DG, "dglass")
static func _pav(b: MB, x0: float, x1: float, zf: float, zb: float, open: bool) -> void:
	var cx := (x0 + x1) / 2; var hw := (x1 - x0) / 2; var m := 3.1 if open else hw * .36; var cz := (zf + zb) / 2; var H := 11.4
	for s in [-1, 1]:
		var a := cx + (m if s > 0 else -hw); var e := cx + (hw if s > 0 else -m); _bay(b, a, e, 0, 4.15, zf, .85, 2.55, .85); _bay(b, a, e, 6.95, H, zf, .78, 9.15, .75)
		b.quad(Vector3(a, 4.15, zf), Vector3(e, 4.15, zf), Vector3(e, 6.95, zf), Vector3(a, 6.95, zf), ST, "stone"); var o := Vector3((a + e) / 2, 5.45, zf); b.torus(o + Vector3(0, 0, .04), .62, .13, S2, 20, "stone", Basis(Vector3.RIGHT, PI / 2)); b.lathe(o + Vector3(0, 0, .02), [Vector2(.56, 0), Vector2(0, .01)], DG, 18, "dglass", Basis(Vector3.RIGHT, PI / 2)); b.box(o + Vector3(0, .95, .05), Vector3(2.4, .10, .12), S2, "stone"); b.box(o + Vector3(0, -.95, .05), Vector3(2.4, .10, .12), S2, "stone")
		for q in [a, e]: b.box(Vector3(q, H / 2, zf + .09), Vector3(.7, H, .22), S2, "stone")
		b.box(Vector3((a + e) / 2, 7.35, zf + .14), Vector3(1.9, .75, .2), S2, "stone")
		# Seitenwaende
		var wx = cx + s * hw; var L := zf - zb; if s > 0: b.quad(Vector3(wx, 0, zf), Vector3(wx, 0, zb), Vector3(wx, H, zb), Vector3(wx, H, zf), ST, "stone")
		else: b.quad(Vector3(wx, 0, zb), Vector3(wx, 0, zf), Vector3(wx, H, zf), Vector3(wx, H, zb), ST, "stone")
		for i in 4: b.box(Vector3(wx, 9.3, zb + L * (i + .5) / 4), Vector3(.08, 2.1, 1.1), DG, "dglass")
	if open:
		_bay(b, cx - m, cx + m, 0, 6.95, zf, 2.05, 3.3, 0, false); for q in [-1.25, 1.25]: _bay(b, cx + q - 1.25, cx + q + 1.25, 6.95, H, zf, .82, 9.15, .75)
		b.quad(Vector3(cx - m, 6.95, zf), Vector3(cx - 2.5, 6.95, zf), Vector3(cx - 2.5, H, zf), Vector3(cx - m, H, zf), ST, "stone"); b.quad(Vector3(cx + 2.5, 6.95, zf), Vector3(cx + m, 6.95, zf), Vector3(cx + m, H, zf), Vector3(cx + 2.5, H, zf), ST, "stone")
	else: _bay(b, cx - m, cx + m, 0, 4.15, zf, .95, 2.55, 0); _bay(b, cx - m, cx + m, 6.95, H, zf, .8, 9.15, .75); b.quad(Vector3(cx - m, 4.15, zf), Vector3(cx + m, 4.15, zf), Vector3(cx + m, 6.95, zf), Vector3(cx - m, 6.95, zf), ST, "stone"); for i in 3: b.box(Vector3(cx + (i - 1) * .9, 5.6, zf + .01), Vector3(.62, 1.35, .05), DG, "dglass")
	b.box(Vector3(cx, .33, zf + .08), Vector3(x1 - x0, .66, .22), RS, "stone") if not open else null; _corn(b, x0, x1, zb, zf, 6.55, S2, .7); _corn(b, x0, x1, zb, zf, H)
	var r := []; var hz := (zf - zb) / 2; var top := 4.9 if open else 3.0; for k in 9: var t := PI / 2 * k / 8; r.append([hw - (1 - cos(t)) * (hw * .62), hz - (1 - cos(t)) * (hz * .55), sin(t) * top])
	r.append([0, 0, top + .1]); _loft(b, Vector3(cx, H + .55, cz), r, ZN, "zinc", true)
	# Giebel mit Schriftfeld
	b.box(Vector3(cx, H + 1.35, zf + .05), Vector3(minf(5.6, hw * 1.1), 1.6, .5), S2, "stone"); b.lathe(Vector3(cx, H + 2.1, zf - .2), [Vector2(1.7, 0), Vector2(1.7, .5), Vector2(0, .5)], S2, 24, "stone", Basis(Vector3.RIGHT, PI / 2)); for s in [-1, 1]: b.lathe(Vector3(cx + s * minf(3.0, hw * .6), H + .55, zf), [Vector2(.35, 0), Vector2(.3, 1.2), Vector2(.15, 1.3), Vector2(.34, 1.7), Vector2(0, 2.1)], S2, 10, "stone")
	b.ball(Vector3(cx, H + 4.1, zf + .1), .3, S2, 10, "stone")
	if open: var y := H + .55 + top; b.box(Vector3(cx, y + .5, cz), Vector3(4.6, 1.0, 4.6), S2.darkened(.2), "stone"); b.box(Vector3(cx, y + 1.1, cz), Vector3(5.2, .2, 5.2), S2.darkened(.1), "stone"); b.rod(Vector3(cx, y + 1.2, cz), Vector3(cx, y + 6.4, cz), .05, Color.WHITE, 8, "metal"); b.quad(Vector3(cx, y + 4.4, cz), Vector3(cx + .02, y + 4.4, cz + 1.9), Vector3(cx + .02, y + 5.3, cz + 1.9), Vector3(cx, y + 5.3, cz), Color(.95, .75, .1), "two"); b.quad(Vector3(cx, y + 5.3, cz), Vector3(cx + .02, y + 5.3, cz + 1.9), Vector3(cx + .02, y + 6.2, cz + 1.9), Vector3(cx, y + 6.2, cz), Color(.75, .08, .06), "two")
static func _palm(b: MB, p: Vector3, sd: int) -> void:
	b.cyl(p, .62, .75, Color(.46, .34, .22), 16, "wood", .70); for y in [.15, .6]: b.torus(p + Vector3(0, y, 0), .68, .02, FR, 16, "metal")
	b.cyl(p + Vector3(0, .7, 0), .26, .95, Color(.28, .20, .13), 9, "rubber", .34); var r := RandomNumberGenerator.new(); r.seed = sd
	for i in 26:
		var a := i * 2.399; var el := r.randf_range(.15, 1.25); var o := p + Vector3(0, 1.6, 0); var d := Vector3(cos(a), 0, sin(a)); var L := r.randf_range(1.7, 2.3); var pr := o; var sd2 := Vector3(-sin(a), 0, cos(a))
		for k in 5: var t := (k + 1) / 5.0; var q := o + d * L * t * cos(el * (1 - t * .4)) + Vector3(0, L * (sin(el) * t - t * t * .62), 0); var w := .34 * sin(PI * minf(.96, t * .8 + .15)); var w0 := .34 * sin(PI * (t - .2) * .8 + .3); var g := Color(.13, .27, .09).lightened(r.randf() * .12); b.quad(pr - sd2 * w0 + Vector3(0, -.10, 0), pr, q, q - sd2 * w + Vector3(0, -.12, 0), g, "two"); b.quad(pr, pr + sd2 * w0 + Vector3(0, -.10, 0), q + sd2 * w + Vector3(0, -.12, 0), q, g.darkened(.12), "two"); pr = q
static func build(S: Sites, n: Node3D) -> void:
	var b := MB.new(); var w := G.world
	# ---- Alter Bahnhof
	_wing(b, -41.7, -23.1, 5); _wing(b, -8.4, 10.6, 5); _pav(b, -23.1, -8.4, 1.3, -19.0, true); _pav(b, -55.0, -45.8 + 3.9, 1.1, -18.5, false); _pav(b, 10.6, 23.9, .8, -19.0, false)
	b.box(Vector3(-48.7, 3.6, -30.2), Vector3(10.6, 7.2, 23.4), ST, "stone"); _loft(b, Vector3(-48.7, 7.2, -30.2), [[5.4, 11.8, 0], [2, 8.5, 1.8], [0, 6.5, 2.2]], ZN); for i in 6: b.box(Vector3(-54.0, 3.0, -21.5 - i * 3.4), Vector3(.08, 3.2, 1.4), DG, "dglass")
	for i in 3: var a := 23.9 + i * 3.25; _bay(b, a, a + 3.25, 0, 4.3, -3.8, .8, 2.45, .8); b.quad(Vector3(a, 4.3, -3.8), Vector3(a + 3.25, 4.3, -3.8), Vector3(a + 3.25, 6.7, -3.8), Vector3(a, 6.7, -3.8), ST, "stone"); for s in [-.45, .45]: b.box(Vector3(a + 1.62 + s, 5.4, -3.79), Vector3(.62, 1.1, .05), DG, "dglass")
	_bay_back(b, 23.9, 33.65, -18.5); _corn(b, 23.9, 33.6, -18.5, -3.8, 6.7); _loft(b, Vector3(28.75, 7.25, -11.1), [[4.9, 7.4, 0], [4.9, 4, 1.4], [4.9, 0, 2]], ZN)
	# Eckturm mit Haube
	var t := Vector3(36.9, 0, -5.4); b.box(t + Vector3(0, 3.4, 0), Vector3(6.4, 6.8, 7.0), ST, "stone"); b.box(t + Vector3(0, 8.4, 0), Vector3(5.6, 3.2, 6.0), ST, "stone"); _corn(b, t.x - 3.2, t.x + 3.2, t.z - 3.5, t.z + 3.5, 6.6, S2, .7); _corn(b, t.x - 2.8, t.x + 2.8, t.z - 3.0, t.z + 3.0, 10.0)
	var pr := []; for k in 9: var q := PI / 2 * k / 8; pr.append(Vector2(2.75 * cos(q) + .06, 2.9 * sin(q)))
	pr.append(Vector2(.3, 3.0)); pr.append(Vector2(.4, 3.4)); pr.append(Vector2(.1, 3.7)); pr.append(Vector2(.22, 4.1)); pr.append(Vector2(0, 4.7)); b.lathe(t + Vector3(0, 10.5, 0), pr, ZN, 28, "zinc"); for i in 14: var a := TAU * i / 14; for k in 7: b.rod(t + Vector3(cos(a) * pr[k].x, 10.52 + pr[k].y, sin(a) * pr[k].x), t + Vector3(cos(a) * pr[k + 1].x, 10.52 + pr[k + 1].y, sin(a) * pr[k + 1].x), .04, ZN.lightened(.1), 4, "metal")
	for i in 3: b.box(t + Vector3((i - 1) * 1.1, 8.6, 3.01), Vector3(.6, 1.6, .05), DG, "dglass")
	b.box(t + Vector3(0, 1.9, 3.52), Vector3(1.9, 3.8, .06), DG, "dglass"); for s in [-1, 1]: b.cyl(t + Vector3(s * 1.5, .5, 3.8), .24, 3.6, S2, 14, "stone"); b.box(t + Vector3(s * 1.5, .25, 3.8), Vector3(.7, .5, .7), RS, "stone"); b.box(t + Vector3(s * 2.9, 3.3, 3.55), Vector3(.5, 6.6, .14), S2, "stone")
	b.box(t + Vector3(0, 4.4, 3.8), Vector3(4.0, .55, .9), S2, "stone"); b.box(Vector3(36.6, 3.4, -13.7), Vector3(5.4, 6.8, 9.6), ST, "stone"); _loft(b, Vector3(36.6, 6.8, -13.7), [[2.8, 4.9, 0], [0, 2.5, 1.8]], ZN)
	# Vordach, roter Teppich, Vorplatz
	b.box(Vector3(MX, 4.95, 2.9), Vector3(7.4, .14, 3.2), FR, "metal"); b.box(Vector3(MX, 5.03, 2.9), Vector3(7.0, .04, 2.9), Color(.7, .8, .8), "glass"); for s in [-1, 1]: b.rod(Vector3(MX + s * 3.2, 5.0, 4.3), Vector3(MX + s * 3.2, 7.4, 1.4), .025, FR, 6, "metal"); b.rod(Vector3(MX + s * 3.3, 0, 4.2), Vector3(MX + s * 3.3, 4.9, 4.2), .07, FR, 10, "metal")
	b.box(Vector3(MX, .06, 6.4), Vector3(3.0, .03, 10.4), Color(.66, .05, .05), "carpet"); b.box(Vector3(-7.5, -.07, 8.5), Vector3(100, .22, 17), Color(.46, .33, .29), "brick"); fin(n, b); b = MB.new()
	for i in 6: _palm(b, Vector3([-50, -37, -25, -6, 4, 17][i], .05, 6.4), i)
	var nm := ["UFB", "HAUS", "SPIEL", "FEST", "UFB"]
	for i in 5:
		var x: float = [-47.0, -30.5, -4.5, 9.5, 25.5][i]; b.rod(Vector3(x, 0, 9.5), Vector3(x, 10.2, 9.5), .055, Color(.8, .8, .82), 8, "metal"); b.quad(Vector3(x + .1, 4.4, 9.5), Vector3(x + 1.75, 4.4, 9.5), Vector3(x + 1.75, 10.0, 9.5), Vector3(x + .1, 10.0, 9.5), Color(.72, .06, .06) if i % 4 else Color(.06, .06, .07), "two")
		for s in [0, PI]: var l := Sites.sign_(n, Vector3(x + .92, 7.2, 9.5 + (.02 if s == 0 else -.02)), nm[i], 1.15, Color(.96, .93, .86), s, false); l.rotation = Vector3(0, s, PI / 2)
	b.box(Vector3(MX, 9.0, 1.55), Vector3(3.9, 4.9, .05), Color(.05, .05, .06)); b.box(Vector3(MX, 6.75, 1.59), Vector3(3.9, .35, .02), Color(.75, .1, .07)); Sites.sign_(n, Vector3(MX, 10.3, 1.6), "UFB", 1.6, Color(.92, .16, .12), 0, false); Sites.sign_(n, Vector3(MX, 8.55, 1.6), "FIGHT NIGHT\nBADEN-BADEN", .62, Kit.PAPER, 0, false); Sites.sign_(n, Vector3(MX, 12.75, 1.62), "BADEN", .8, Color(.42, .33, .25), 0, false)
	fin(n, b, false); _hall(n); _inside(S, n)
static func fin(n: Node3D, b: MB, c := true) -> MeshInstance3D: return Sites.fin(n, b, c)
static func _hall(n: Node3D) -> void:
	var b := MB.new(); var x0 := -38.4; var x1 := 41.4; var zf := -23.2; var zb := -69.5; var H := 20.0
	# Front (mit Durchgang), Terrasse, Rueckseite
	Furn.wall(b, x0, x1, 0, 16.4, zf, 1, [[MX - 2.4, MX + 2.4, 0, 3.6]], CR, "stone"); b.quad(Vector3(x0, 16.4, zf), Vector3(x1, 16.4, zf), Vector3(x1, 16.4, zf - 5), Vector3(x0, 16.4, zf - 5), CR.darkened(.2), "stone"); b.quad(Vector3(x0, 16.4, zf - 5), Vector3(x1, 16.4, zf - 5), Vector3(x1, H, zf - 5), Vector3(x0, H, zf - 5), CR, "stone"); b.quad(Vector3(x1, 0, zb), Vector3(x0, 0, zb), Vector3(x0, H, zb), Vector3(x1, H, zb), CR, "stone")
	b.quad(Vector3(x1, 0, zf), Vector3(x1, 0, zb), Vector3(x1, H, zb), Vector3(x1, H, zf - 5), CR, "stone"); b.quad(Vector3(x1, 0, zf), Vector3(x1, 0, zf - 5), Vector3(x1, 16.4, zf - 5), Vector3(x1, 16.4, zf), CR, "stone"); b.quad(Vector3(x0, 0, zf - 5), Vector3(x0, 0, zf), Vector3(x0, 16.4, zf), Vector3(x0, 16.4, zf - 5), CR, "stone"); b.quad(Vector3(x0, 0, zb), Vector3(x0, 0, zf - 5), Vector3(x0, H, zf - 5), Vector3(x0, H, zb), CR, "stone"); b.quad(Vector3(x0, H, zf - 5), Vector3(x1, H, zf - 5), Vector3(x1, H, zb), Vector3(x0, H, zb), Color(.4, .4, .4), "stone")
	for y in 13: b.box(Vector3(x0 - .012, 1.4 + y * 1.45, (zf + zb) / 2 - 2.5), Vector3(.03, .035, 41.3), CR.darkened(.28), "std", "lrtd" if false else ""); b.box(Vector3(1.5, 1.4 + y * 1.45, zb - .012), Vector3(79.8, .035, .03), CR.darkened(.28)); b.box(Vector3(x1 + .012, 1.4 + y * 1.45, (zf + zb) / 2 - 2.5), Vector3(.03, .035, 41.3), CR.darkened(.28))
	# Glasfront Suedost mit sichtbarer Treppe
	var gz := -43.8; b.box(Vector3(x0 - .05, 10.6, gz), Vector3(.12, 17.0, 32.0), Color(.10, .20, .24), "dglass"); b.box(Vector3(x0 - .08, 1.2, gz), Vector3(.14, 2.4, 32.0), Color(.4, .42, .44), "metal")
	for i in 21: b.box(Vector3(x0 - .18, 9.6, gz - 16 + i * 1.6), Vector3(.10, 19.0, .06), Color(.85, .87, .87), "metal")
	for i in 11: b.box(Vector3(x0 - .18, 2.4 + i * 1.68, gz), Vector3(.10, .06, 32), Color(.85, .87, .87), "metal")
	for k in 4: var s := 1 if k % 2 else -1; b.xf = Transform3D(Basis(Vector3.RIGHT, s * .20), Vector3(x0 - .14, 4.6 + k * 3.9, gz)); b.box(Vector3.ZERO, Vector3(.06, .35, 24), Color(.55, .75, .75), "emit"); b.xf = Transform3D()
	for i in 4: b.box(Vector3(x0 - .03, 12.6, -62.0 - i * 1.7), Vector3(.08, 7.0, .7), Color(.16, .17, .18), "dglass")
	# Rueckseite Suedwest: Balkone, Tor, Vorbau
	for i in 3: for k in 3: b.box(Vector3(-24 + i * 5.2, 4.8 + k * 3.7, zb - .03), Vector3(3.6, 2.7, .08), DG, "dglass"); b.box(Vector3(-24 + i * 5.2, 4.1 + k * 3.7, zb - .7), Vector3(4.0, 1.0, 1.4), CR.darkened(.08), "stone")
	for i in 6: b.box(Vector3(-25.5 + i * 3.0, 16.6, zb - .03), Vector3(1.7, 1.9, .08), DG, "dglass")
	b.box(Vector3(19, 8, zb - .02), Vector3(9, 15, .1), TE.darkened(.3)); b.box(Vector3(7, 7.5, zb - 1), Vector3(6.5, 3.4, 2.2), TE, "metal"); b.box(Vector3(17, 2.3, zb - 3), Vector3(16, 4.6, 6), CR.darkened(.08), "stone"); b.box(Vector3(12, 1.9, zb - 6.03), Vector3(4, 3.6, .08), Color(.3, .32, .33), "metal")
	# Buehnenturm (blaugruen) + Fensterband + Zypressen auf der Terrasse
	b.box(Vector3(23, 23, -55), Vector3(24, 6.4, 23), TE); b.box(Vector3(23, 26.3, -55), Vector3(24.3, .2, 23.3), TE.darkened(.25)); for i in 18: b.box(Vector3(-34 + i * 4.3, 18.4, zf - 4.97), Vector3(1.5, .8, .06), DG, "dglass"); if i % 2 == 0: b.lathe(Vector3(-34 + i * 4.3 + 2.1, 16.4, zf - 1.2), [Vector2(.3, 0), Vector2(.42, .7), Vector2(.36, 2.0), Vector2(0, 2.9)], Color(.10, .24, .08), 8, "rubber")
	# Glasgang zwischen Bahnhof und Halle
	b.box(Vector3(MX, 4.2, -21.1), Vector3(5.6, .1, 4.4), Color(.7, .8, .82), "glass"); for s in [-1, 1]: b.box(Vector3(MX + s * 2.7, 2.1, -21.1), Vector3(.05, 4.2, 4.3), Color(.7, .8, .82), "glass"); for k in 3: b.rod(Vector3(MX + s * 2.7, 0, -19.1 - k * 2), Vector3(MX + s * 2.7, 4.2, -19.1 - k * 2), .05, Color.WHITE, 8, "metal")
	fin(n, b)
static func _inside(S: Sites, n: Node3D) -> void:
	# Foyer im Mittelbau
	var b := MB.new(); var a := MX - 7.1; var e := MX + 7.1; var gd := Color(.72, .58, .32); var wl := Color(.74, .70, .55)
	b.quad(Vector3(a, .03, .9), Vector3(e, .03, .9), Vector3(e, .03, -23.3), Vector3(a, .03, -23.3), Color(.62, .55, .46), "tile"); b.quad(Vector3(a, 9.6, -18.8), Vector3(e, 9.6, -18.8), Vector3(e, 9.6, .9), Vector3(a, 9.6, .9), Color(.86, .82, .70), "plaster")
	Furn.wall(b, a, e, 0, 9.6, .85, -1, [[MX - 2.05, MX + 2.05, 0, 5.3]], wl, "plaster"); Furn.wall(b, a, e, 0, 9.6, -18.75, 1, [[MX - 2.3, MX + 2.3, 0, 3.6]], wl, "plaster"); Furn.wall(b, a - .3, e + .3, 0, 11, -19.02, -1, [[MX - 2.3, MX + 2.3, 0, 3.6]], ST, "stone")
	b.quad(Vector3(a, 0, .9), Vector3(a, 0, -18.8), Vector3(a, 9.6, -18.8), Vector3(a, 9.6, .9), wl, "plaster"); b.quad(Vector3(e, 0, -18.8), Vector3(e, 0, .9), Vector3(e, 9.6, .9), Vector3(e, 9.6, -18.8), wl, "plaster")
	for i in 5: for s in [-1, 1]: b.box(Vector3(MX + s * 7.0, 4.8, -1.2 - i * 4.2), Vector3(.35, 9.6, .7), Color(.55, .60, .62), "stone"); b.box(Vector3(MX + s * 6.95, 8.8, -1.2 - i * 4.2), Vector3(.6, .5, .95), gd, "metal")
	for s in [-1, 1]: b.box(Vector3(MX + s * 7.0, 6.0, -9), Vector3(.3, .25, 19), gd, "metal"); b.box(Vector3(MX + s * 7.0, 9.3, -9), Vector3(.5, .4, 19.4), gd.lightened(.1), "stone")
	b.box(Vector3(MX, .05, -9), Vector3(3.0, .03, 28), Color(.60, .05, .05), "carpet"); b.box(Vector3(MX + 4.9, .55, -9), Vector3(1.0, 1.1, 5), Color(.2, .11, .07), "wood"); b.box(Vector3(MX + 4.9, 1.13, -9), Vector3(1.2, .06, 5.2), gd, "stone")
	for z in [-5.0, -14.0]: b.rod(Vector3(MX, 9.6, z), Vector3(MX, 7.2, z), .02, gd, 6, "metal"); for k in 2: b.torus(Vector3(MX, 7.1 - k * .4, z), 1.3 - k * .45, .03, gd, 24, "metal"); for i in 12 - k * 4: var q := TAU * i / (12 - k * 4); b.ball(Vector3(MX + cos(q) * (1.3 - k * .45), 7.2 - k * .4, z + sin(q) * (1.3 - k * .45)), .07, Color(1, .88, .66), 6, "emit3")
	fin(n, b); for z in [-4.0, -14.0]: Sites.lamp(n, Vector3(MX, 6.4, z), 2.4, 13, Color(1, .86, .64), z > -5)
	Sites.probe(n, Vector3(MX, 4.7, -9), Vector3(14.4, 9.6, 20), Color(.32, .28, .22)); _arena(S, n)
static func _arena(S: Sites, n: Node3D) -> void:
	var b := MB.new(); var dk := Color(.055, .055, .065); var x0 := -37.6; var x1 := 40.7; var z0 := -23.5; var z1 := -68.8; var H := 18.6
	b.quad(Vector3(x0, .03, z0), Vector3(x1, .03, z0), Vector3(x1, .03, z1), Vector3(x0, .03, z1), Color(.09, .09, .10), "mat"); b.quad(Vector3(x0, H, z1), Vector3(x1, H, z1), Vector3(x1, H, z0 - 5), Vector3(x0, H, z0 - 5), dk, "plaster"); b.quad(Vector3(x0, 15.6, z0 - 5), Vector3(x1, 15.6, z0 - 5), Vector3(x1, 15.6, z0), Vector3(x0, 15.6, z0), dk, "plaster"); b.quad(Vector3(x1, 15.6, z0 - 4.99), Vector3(x0, 15.6, z0 - 4.99), Vector3(x0, H, z0 - 4.99), Vector3(x1, H, z0 - 4.99), dk, "plaster")
	Furn.wall(b, x0, x1, 0, 15.6, z0, -1, [[MX - 2.4, MX + 2.4, 0, 3.6]], dk, "plaster"); b.quad(Vector3(x0, 0, z1), Vector3(x1, 0, z1), Vector3(x1, H, z1), Vector3(x0, H, z1), dk, "plaster"); b.quad(Vector3(x0, 0, z0), Vector3(x0, 0, z1), Vector3(x0, H, z1), Vector3(x0, H, z0), dk, "plaster"); b.quad(Vector3(x1, 0, z1), Vector3(x1, 0, z0), Vector3(x1, H, z0), Vector3(x1, H, z1), dk, "plaster")
	b.box(Vector3(MX, .05, -31), Vector3(3.0, .03, 15), Color(.60, .05, .05), "carpet")
	# Tribuenen: [Anfang innen, Richtung, halbe Breite, Reihen]
	var seats := []
	for q in [[Vector3(C.x, 0, C.z + 11.4), Vector3(0, 0, 1), 14.2, 11], [Vector3(C.x, 0, C.z - 11.4), Vector3(0, 0, -1), 14.2, 11], [Vector3(C.x - 21, 0, C.z), Vector3(-1, 0, 0), 21.5, 17], [Vector3(C.x + 17, 0, C.z), Vector3(1, 0, 0), 21.5, 21]]:
		var d: Vector3 = q[1]; var sd := Vector3(d.z, 0, -d.x); var hw: float = q[2]
		for r in q[3]:
			var c: Vector3 = q[0] + d * (r * .95 + .47); var h: float = .35 + r * .42; b.box(c + Vector3(0, h / 2, 0), Vector3(hw * 2, h, .95) if absf(d.z) > .5 else Vector3(.95, h, hw * 2), Color(.13, .13, .145), "std", "d"); var u := -hw + .4
			while u < hw - .3:
				u += .62
				if absf(fposmod(u + 100.0, 9.5) - .6) > .75 and u < hw - .3: seats.append(Transform3D(Basis(sd * -1.0, Vector3.UP, -d).orthonormalized(), c + sd * u + Vector3(0, h, 0)))
	for r in 3: for s in 40: var ang := TAU * s / 40; var p := C + Vector3(cos(ang), 0, sin(ang)) * (7.6 + r * .95); if absf(ang - PI) > .3: seats.append(Transform3D(Basis(Vector3.UP, atan2(C.x - p.x, C.z - p.z)), p + Vector3(0, .04, 0)))
	fin(n, b)
	var fh := 1.05; var scr := cage(n, C, "BADEN-BADEN")
	for g in 4: Sites.lamp(n, C + Vector3(cos(g * PI / 2 + .8) * 20, 10, sin(g * PI / 2 + .8) * 15), 3.2, 30, [Color(.55, .65, 1), Color(1, .4, .35)][g % 2])
	Sites.probe(n, Vector3(1.5, 9.3, -46.2), Vector3(78.5, 18.8, 45.5), Color(.42, .42, .50))
	var cr := crowd(n, seats)
	S.arena = {"c": n.transform * (C + Vector3(0, fh, 0)), "r": 4.35, "sq": false, "basis": n.transform.basis, "crowd": cr, "node": n, "screens": scr}
	S.pos["fsh"] = n.transform * Vector3(MX, 0, 9)
	Sites.act(n, Vector3(MX + 4.7, 1.2, -9), Vector3(1.6, 1.4, 5), "Kampf-Anmeldung", func(): Story.events()); Npc.make(n, "Leon Falkner", Looks.cast("Leon Falkner"), Vector3(MX + 3.2, .03, -14.5), -.9, "idle", func(): Story.talk("Leon")); Npc.make(n, "", Looks.mk(90, {"sex": 1.0, "outfit": "female_elegantsuit01", "hair": "bob02"}), Vector3(MX + 5.9, .03, -9), -PI / 2, "idle", func(): Story.events(), "Kampf-Anmeldung")
static func _fan() -> ArrayMesh:
	var b := MB.new(); b.box(Vector3(0, .72, -.02), Vector3(.38, .52, .22), Color(1, 0, 0), "std", "d"); b.box(Vector3(0, .47, .18), Vector3(.36, .15, .42), Color(0, 0, 1)); b.box(Vector3(0, .24, .36), Vector3(.30, .44, .13), Color(0, 0, 1)); for s in [-1, 1]: b.box(Vector3(s * .24, .74, .04), Vector3(.09, .44, .13), Color(1, .3, 0)); b.box(Vector3(s * .22, .56, .2), Vector3(.08, .08, .26), Color(0, 1, 0))
	b.ball(Vector3(0, 1.13, 0), .115, Color(0, 1, 0), 8, "std", Vector3(.9, 1.15, 1)); b.ball(Vector3(0, 1.17, -.025), .122, Color(0, 0, 0), 8, "std", Vector3(.95, 1.1, 1)); return b.mesh()
static func _multi(m: Mesh, xs: Array, prob: float, sh: Shader) -> MultiMeshInstance3D:
	var r := RandomNumberGenerator.new(); r.seed = 5; var k := []; for x in xs: if r.randf() < prob: k.append(x)
	var mm := MultiMesh.new(); mm.transform_format = MultiMesh.TRANSFORM_3D; mm.use_custom_data = true; mm.mesh = m; mm.instance_count = k.size()
	for i in k.size(): var s := r.randf_range(.93, 1.07); mm.set_instance_transform(i, k[i].scaled_local(Vector3(s, s, s)) if sh else k[i]); mm.set_instance_custom_data(i, Color(r.randf(), r.randf(), r.randf(), r.randf()))
	var mi := MultiMeshInstance3D.new(); mi.multimesh = mm; mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; mi.visibility_range_end = 130; if sh: var q := ShaderMaterial.new(); q.shader = sh; mi.material_override = q
	return mi
## Achteck mit Zaun, Lichttraverse und Videowuerfel (auch fuer Paris); gibt die Bildschirme zurueck
static func cage(n: Node3D, C: Vector3, city: String, e := 11.0) -> Array:
	# Kaefig
	var b := MB.new(); var R := 4.95; var fh := 1.05; var oc := []; for i in 8: var g := TAU * (i + .5) / 8; oc.append(Vector3(cos(g) * R, 0, sin(g) * R))
	for i in 8:
		var p: Vector3 = C + oc[i]; var q: Vector3 = C + oc[(i + 1) % 8]; var u := Vector3(0, fh, 0); b.tri(C + u, q + u, p + u, Color(.80, .80, .78), "carpet"); b.quad(q + (q - C) * .14, p + (p - C) * .14, p + (p - C) * .14 + u, q + (q - C) * .14 + u, Color(.07, .07, .08), "mat"); b.quad(q + (q - C) * .14 + u, p + (p - C) * .14 + u, p + u, q + u, Color(.07, .07, .08), "mat")
		b.rod(p, p + Vector3(0, fh + 1.85, 0), .05, FR, 8, "metal"); b.rod(p + u + Vector3(0, .1, 0), p + Vector3(0, fh + 1.8, 0), .13, [Color(.72, .08, .06), Color(.07, .07, .08)][i % 2], 10, "leather"); b.rod(p + Vector3(0, fh + 1.8, 0), q + Vector3(0, fh + 1.8, 0), .075, Color(.07, .07, .08), 8, "leather"); b.rod(p + u + Vector3(0, .07, 0), q + u + Vector3(0, .07, 0), .08, Color(.07, .07, .08), 8, "leather")
	for i in 4: b.box(C + Vector3(-R - .95 - i * .32, fh * (3 - i) / 8.0 + .1, 0), Vector3(.34, fh * (4 - i) / 4.0 - .05, 1.3), Color(.1, .1, .11), "mat")
	b.torus(C + Vector3(0, fh + .012, 0), 1.35, .02, Color(.75, .1, .07), 40, "mat"); fin(n, b)
	var fm := MeshInstance3D.new(); var im := MB.new(); for i in 8: var p: Vector3 = C + oc[i]; var q: Vector3 = C + oc[(i + 1) % 8]; im.quad(q + Vector3(0, fh, 0), p + Vector3(0, fh, 0), p + Vector3(0, fh + 1.8, 0), q + Vector3(0, fh + 1.8, 0), Color.WHITE, "std", Rect2(0, 0, 3.8, 1.8))
	fm.mesh = im.mesh(); var sm := ShaderMaterial.new(); sm.shader = load("res://shaders/fence.gdshader"); fm.material_override = sm; fm.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; n.add_child(fm)
	var lg := Sites.sign_(n, C + Vector3(0, fh + .02, 0), "UFB", 1.9, Color(.72, .1, .07), 0, false); lg.rotation = Vector3(-PI / 2, PI / 2, 0); for i in 8: var g := TAU * i / 8; if i != 4: var l := Sites.sign_(n, C + Vector3(cos(g), 0, sin(g)) * (R * .93 * 1.14 + .03) + Vector3(0, .55, 0), "STAHLWERK" if i % 2 else city, .42, Kit.PAPER, -g + PI / 2, false)
	# Lichttraverse + Videowuerfel
	b = MB.new(); for k in 2: for i in 8: var p: Vector3 = C + oc[i] * (1.35 + k * .25) + Vector3(0, 8.6 + k * .5, 0); var q: Vector3 = C + oc[(i + 1) % 8] * (1.35 + k * .25) + Vector3(0, 8.6 + k * .5, 0); b.rod(p, q, .05, Color(.5, .5, .52), 6, "metal"); if k == 0: for j in 3: b.lathe(p.lerp(q, (j + .5) / 3.0) + Vector3(0, -.35, 0), [Vector2(.2, 0), Vector2(.12, .35), Vector2(0, .36)], FR, 10, "metal"); b.cyl(p.lerp(q, (j + .5) / 3.0) + Vector3(0, -.37, 0), .17, .02, Color(1, .97, .92), 10, "emit3")
	for i in 4: var g := TAU * i / 4; var v := Vector3(cos(g), 0, sin(g)); b.xf = Transform3D(Basis(Vector3.UP, -g + PI / 2), C + v * 2.6 + Vector3(0, 12.2, 0)); b.box(Vector3.ZERO, Vector3(5.0, 3.0, .15), FR); b.box(Vector3(0, 0, .09), Vector3(4.8, 2.8, .01), Color(.16, .03, .03), "emit")
	b.xf = Transform3D(); fin(n, b, false); var scr := []; for i in 4: var g := TAU * i / 4; scr.append(Sites.sign_(n, C + Vector3(cos(g), 0, sin(g)) * 2.73 + Vector3(0, 12.2, 0), "UFB\nFIGHT NIGHT", .75, Kit.PAPER, -g + PI / 2))
	var sp := SpotLight3D.new(); sp.position = C + Vector3(0, 11, 0); sp.rotation.x = -PI / 2; sp.spot_range = 15; sp.spot_angle = 38; sp.light_energy = e; sp.light_color = Color(1, .97, .92); sp.shadow_enabled = true; sp.spot_attenuation = .6; sp.distance_fade_enabled = true; sp.distance_fade_begin = 60; n.add_child(sp)
	return scr
static func crowd(n: Node3D, seats: Array) -> MultiMeshInstance3D:
	var sb := MB.new(); sb.box(Vector3(0, .42, .02), Vector3(.48, .07, .42), Color(.30, .05, .05)); sb.box(Vector3(0, .72, -.22), Vector3(.48, .55, .06), Color(.30, .05, .05)); sb.box(Vector3(0, .2, -.05), Vector3(.08, .4, .3), FR); n.add_child(_multi(sb.mesh(), seats, 1.0, null)); var cr := _multi(_fan(), seats, .86, load("res://shaders/crowd.gdshader")); cr.visible = false; n.add_child(cr)
	return cr
