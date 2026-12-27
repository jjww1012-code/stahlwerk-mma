
# ---- Bergstation: Wagenhalle am Hang, darueber Empfangsraum und Merkurstueble
static func _bt() -> Transform3D: return Transform3D(Basis(Vector3(.99765, 0, -.0685), Vector3.UP, Vector3(.0685, 0, .99765)), Vector3(3032.1, BY, -595.5))
## Schienenhoehe in Koordinaten der Bergstation
static func _br(x: float) -> float: return gl(1102.6 + x).y - BY
static func _berg(n: Node3D) -> void:
	var t := _bt(); var b := MB.new(); var d := MB.new(); var g := MB.new(); var r := MB.new(); b.xf = t; d.xf = t; g.xf = t; r.xf = t; var y0 := _br(0.0); var yk := y0 + 5.0; var yh := 2.75; var PF := Color(.50, .48, .44)
	# Westportal: Sandsteinsockel, geriffelte Pfeiler, Sturz
	for s: float in [-1.0, 1.0]:
		var za := minf(s * 1.72, s * 3.72); var ze := maxf(s * 1.72, s * 3.72); _bx(b, -.35, .45, y0 - 3.0, y0 + 2.0, za, ze, FELS, "stone"); _bx(b, -.42, .50, y0 + 1.95, y0 + 2.08, za - .05, ze + .05, FELS.lightened(.1), "stone")
		for i in 3: _bx(b, -.25, .35, y0 + 2.08, y0 + 4.5, s * (2.02 + i * .68) - .23, s * (2.02 + i * .68) + .23, PF, "stone"); _bx(b, -.12, .22, y0 + 2.08, y0 + 4.5, s * (2.02 + i * .68) - .33, s * (2.02 + i * .68) + .33, PF.darkened(.45), "stone")
		_bx(b, .46, .50, y0 + .5, y0 + 1.9, za + .15, ze - .15, Color(.17, .33, .37), "tile")
	_bx(b, -.35, .45, y0 + 4.5, yk + .05, -3.75, 3.75, BEI, "plaster"); _bx(d, -.38, -.34, y0 + 4.62, y0 + 4.95, -1.7, 1.7, Color(.36, .45, .38)); d.rod(Vector3(-.62, yk + .02, -4.0), Vector3(-.62, yk + .02, 4.0), .08, VERZ, 6, "zinc"); d.rod(Vector3(-.5, yk, 3.95), Vector3(-.5, y0 - .5, 3.95), .05, VERZ, 6, "zinc")
	# Seitenwaende mit Bogenfenstern, die mit der Treppe steigen
	for i in 4:
		var xa := i * 3.3; var xe := xa + 3.3; var yb := _br(xa + 1.65) + .77; var ob := lerpf(yk, yh, xa / 13.2) - .1; var oe := lerpf(yk, yh, xe / 13.2) - .1; var y1 := yb + 3.15
		for s: float in [1.0, -1.0]:
			b.xf = _sd(t, xa, 3.7, xe, 3.7) if s > 0.0 else _sd(t, xe, -3.7, xa, -3.7); b.arch_wall(0, 3.3, yb + .9, y1, 0, 1.12, yb + 1.95, .3, BEI, "two", 10); b.box(Vector3(1.65, yb - 1.6, -.15), Vector3(3.3, 5.0, .34), FELS, "stone"); b.box(Vector3(1.65, yb + .93, -.12), Vector3(2.5, .09, .5), BEI.lightened(.12), "plaster")
			var l := ob if s > 0.0 else oe; var q := oe if s > 0.0 else ob; b.quad(Vector3(0, y1, 0), Vector3(3.3, y1, 0), Vector3(3.3, q, 0), Vector3(0, l, 0), BEI, "two"); g.xf = b.xf; _bx(g, 1.62, 1.68, yb + .95, yb + 3.05, -.2, -.15, DUN); _bx(g, .55, 2.75, yb + 1.92, yb + 1.98, -.2, -.15, DUN)
	b.xf = t; g.xf = t
	# Hallendach faellt mit dem Gleis
	b.quad(Vector3(-.75, yk + .1, 4.05), Vector3(13.2, yh + .1, 4.05), Vector3(13.2, yh + .1, -4.05), Vector3(-.75, yk + .1, -4.05), VERZ.darkened(.1), "zinc"); b.quad(Vector3(13.2, yh - .12, 4.05), Vector3(-.75, yk - .12, 4.05), Vector3(-.75, yk - .12, -4.05), Vector3(13.2, yh - .12, -4.05), Color(.62, .47, .32), "wood")
	for s: float in [-1.0, 1.0]: b.quad(Vector3(-.75, yk - .14, s * 4.05), Vector3(13.2, yh - .14, s * 4.05), Vector3(13.2, yh + .1, s * 4.05), Vector3(-.75, yk + .1, s * 4.05), BEI.darkened(.1), "two")
	# Treppe suedlich bis auf den Boden, Dienststufen noerdlich
	var x := .5; var xe := .5; var STU := Color(.68, .65, .59)
	while x < 23.0:
		var y := minf(st(1102.6 + x + .25) - BY, 0.0); xe = x
		if y > -.02: break
		_bx(b, x, x + .5, y - .6, y, 1.36, 3.42, STU, "stone", "db")
		if x < 12.7: _bx(b, x, x + .5, y - .6, y, -3.42, -1.36, STU.darkened(.12), "stone", "df")
		x += .5
	var h0 := st(1103.1) - BY; r.quad(Vector3(.5, h0, 3.5), Vector3(xe + .1, .0, 3.5), Vector3(xe + .1, .0, 1.3), Vector3(.5, h0, 1.3), DUN); r.quad(Vector3(.5, h0, -1.3), Vector3(12.9, st(1115.5) - BY, -1.3), Vector3(12.9, st(1115.5) - BY, -3.5), Vector3(.5, h0, -3.5), DUN)
	for i in 21:
		var a := .7 + i * 1.0; var y := st(1102.6 + a) - BY
		if a > xe - .2: break
		g.rod(Vector3(a, y - .1, 3.36), Vector3(a, y + .95, 3.36), .02, VERZ, 5, "metal"); g.rod(Vector3(a, y + .95, 3.36), Vector3(a + 1.0, st(1103.6 + a) - BY + .95, 3.36), .024, VERZ, 5, "metal")
		if a > 10.5: g.rod(Vector3(a, y - .1, 1.42), Vector3(a, y + .95, 1.42), .02, VERZ, 5, "metal"); g.rod(Vector3(a, y + .95, 1.42), Vector3(a + 1.0, st(1103.6 + a) - BY + .95, 1.42), .024, VERZ, 5, "metal")
	# Prellbock und Schachtwand
	_bx(b, 13.5, 13.9, _br(13.2) - 1.0, .0, -3.7, 1.3, BET, "plaster"); _bx(b, 13.0, 13.4, _br(13.0) - .2, _br(13.0) + 1.0, -1.0, 1.0, Color(.30, .31, .33), "metal"); _bx(b, 12.85, 13.0, _br(13.0) + .45, _br(13.0) + .8, -.75, -.4, DUN, "rubber"); _bx(b, 12.85, 13.0, _br(13.0) + .45, _br(13.0) + .8, .4, .75, DUN, "rubber")
	_bx(b, 13.9, 23.0, -4.5, -.3, 1.0, 1.3, BET, "plaster"); _bx(b, 13.2, 23.0, -5.2, -.3, 3.5, 3.75, BET, "plaster")
	# Boden des Empfangsraums, Oeffnung ueber der Treppe
	var FB := Color(.60, .46, .36); _bx(b, 13.1, 33.6, -.35, .0, -7.45, -1.4, FB, "tile"); _bx(b, 13.9, 33.6, -.35, .0, -1.4, 1.3, FB, "tile"); _bx(b, xe, 33.6, -.35, .0, 1.3, 3.75, FB, "tile"); _bx(b, 12.9, 23.7, -.35, .0, 3.75, 10.2, FB, "tile"); _bx(b, 23.7, 33.6, -.35, .0, 3.75, 7.2, FB, "tile")
	for q: Array in [[13.9, 1.27, xe - .05, 1.33], [13.3, 3.60, xe - .9, 3.66], [13.15, -3.6, 13.21, 1.3]]: _bx(g, q[0], q[2], .06, 1.02, q[1], q[3], Color(.7, .8, .8), "glass"); _bx(g, float(q[0]) - .02, float(q[2]) + .02, 1.02, 1.08, float(q[1]) - .02, float(q[3]) + .02, VERZ, "metal"); _bx(g, float(q[0]) - .02, float(q[2]) + .02, .0, .06, float(q[1]) - .02, float(q[3]) + .02, VERZ, "metal")
	_bx(b, 13.0, 33.6, 3.25, 3.38, -7.4, 7.2, Color(.88, .84, .74), "plaster", "t"); _bx(b, 13.0, 23.7, 3.25, 3.38, 7.2, 10.2, Color(.88, .84, .74), "plaster", "t")
	# Aussenwaende: Sockel aus Sandstein, darueber Putz
	b.xf = _sd(t, 13.05, -7.45, 13.05, -3.7); _wand(b, 0, 3.75, 0, 3.4, [[1.7, 1.1, 1.0, 1.4, false]], BEI); _fq(b, 0, -7, 3.75, 0, .03, FELS, "stone")
	b.xf = _sd(t, 13.05, -3.7, 13.05, 3.7); _fq(b, 0, yh, 7.4, 3.4, 0, BEI, "two")
	b.xf = _sd(t, 13.05, 3.7, 12.95, 10.2); _fq(b, 0, -7, 6.5, 0, .03, FELS, "stone"); _bogen(b, 0, 3.25, 0, .75, 3.4, 1.12, 1.75, BEI, 1); _bogen(b, 3.25, 6.5, 0, .75, 3.4, 1.12, 1.75, BEI, 1)
	b.xf = _sd(t, 12.95, 10.2, 23.7, 10.3); _fq(b, 0, -5, 10.75, 0, .03, FELS, "stone"); _bogen(b, 0, 3.55, 0, .75, 3.4, 1.22, 1.75, BEI, 1); _bogen(b, 3.55, 7.2, -.0, .0, 3.4, 1.22, 1.75, BEI, 0); _bogen(b, 7.2, 10.75, 0, .75, 3.4, 1.22, 1.75, BEI, 1)
	_bx(g, 0, .01, 0, .01, 0, .01, DUN); g.xf = b.xf
	for s: float in [-1.0, 1.0]: _bx(g, 5.375 + s * 1.17 - .04, 5.375 + s * 1.17 + .04, 0, 1.8, -.24, -.16, DUN); _bx(g, 5.375 + s * .62 - .03, 5.375 + s * .62 + .03, 0, 2.3, -.24, -.16, DUN); _bx(g, minf(5.375 + s * 1.15, 5.375 + s * .62), maxf(5.375 + s * 1.15, 5.375 + s * .62), .05, 1.8, -.21, -.19, Color(.7, .8, .8), "glass")
	_bx(g, 4.2, 6.55, 2.28, 2.36, -.24, -.16, DUN)
	for q: float in [0.1, 3.55, 7.2, 10.65]: d.xf = b.xf; _bx(d, q - .07, q + .07, 2.0, 2.35, .05, .22, Color(1, .86, .6), "emit"); _bx(d, q - .10, q + .10, 2.35, 2.42, .02, .25, EIS); _bx(d, q - .03, q + .03, 1.75, 2.0, .05, .12, EIS)
	b.xf = _sd(t, 23.7, 10.3, 23.7, 7.2); _wand(b, 0, 3.1, 0, 3.4, [], BEI); _fq(b, 0, -3, 3.1, 0, .02, FELS, "stone")
	b.xf = _sd(t, 23.7, 7.2, 33.6, 7.2); _wand(b, 0, 9.9, 0, 3.4, [[1.4, .9, .9, 1.4, true], [3.9, 0.05, 1.1, 2.25, false], [6.4, .9, .9, 1.4, true], [8.6, .9, .9, 1.4, true]], BEI); _fq(b, 0, -2, 9.9, .35, .025, FELS, "stone")
	b.xf = _sd(t, 33.6, 7.2, 33.6, -7.3); _wand(b, 0, 14.5, 0, 3.4, [], BEI); _fq(b, 0, -2, 14.5, .35, .02, FELS, "stone")
	b.xf = _sd(t, 33.6, -7.3, 13.05, -7.45); _wand(b, 0, 20.55, 0, 3.4, [[2.2, 1.0, .9, 1.35, false], [5.6, 1.0, .9, 1.35, false], [9.0, 1.0, .9, 1.35, false], [12.4, 1.0, .9, 1.35, false], [15.8, 1.0, .9, 1.35, false]], BEI); _fq(b, 0, -6, 20.55, .35, .025, FELS, "stone")
	# innen: Trennwand zur Gaststube, Innenputz
	b.xf = _sd(t, 23.75, -7.3, 23.75, 7.2); Furn.wall(b, 0, 14.5, 0, 3.3, 0, 1, [], Color(.86, .81, .70), "plaster"); b.xf = _sd(t, 13.35, 3.7, 13.35, -7.3); Furn.wall(b, 0, 11, 0, 3.3, 0, 1, [[8.2, 9.2, 1.1, 2.5]], Color(.86, .81, .70), "plaster"); b.xf = _sd(t, 13.05, -7.15, 23.7, -7.15); Furn.wall(b, 0, 10.65, 0, 3.3, 0, 1, [[2.9, 3.8, 1.0, 2.35], [6.3, 7.2, 1.0, 2.35]], Color(.86, .81, .70), "plaster"); b.xf = t
	_dach_berg(b, d)
	_add(n, b, 1200); _add(n, d, 400, false); _add(n, g, 200, true, false); n.add_child(MB.body(r.mesh()))
	for q: Array in [[3.0, -4.6], [9.0, -1.6], [18.0, 2.9]]: Sites.lamp(n, t * Vector3(q[0], q[1], 0), 1.3, 11.0, Color(1, .88, .68))
	Sites.lamp(n, t * Vector3(18.3, 2.8, 7.0), 1.2, 9.0, Color(1, .88, .68)); _tafel(n, t * Transform3D(Basis(Vector3.UP, -PI / 2), Vector3(23.68, 2.3, 2.4)), "MERKUR-BERGSTATION")
	Sites.act(n, t * Vector3(23.5, 2.2, 2.4), Vector3(.4, 1.6, 2.2), "Fahrplan der Merkur-Bergbahn", func(): _auskunft())
static func _dach_berg(b: MB, d: MB) -> void:
	var GR := Color(.55, .22, .17); var TR := Color(.66, .66, .58)
	# Hauptdach bis zum Schiefergeschoss, darueber zweites Walmdach
	var P := [Vector3(12.4, 3.5, -8.1), Vector3(34.3, 3.5, -8.1), Vector3(34.3, 3.5, 7.8), Vector3(12.4, 3.5, 7.8)]; var Q := [Vector3(14.6, 4.75, -5.0), Vector3(32.2, 4.75, -5.0), Vector3(32.2, 4.75, 5.4), Vector3(14.6, 4.75, 5.4)]
	for i in 4:
		var j := (i + 1) % 4; b.quad(P[j], P[i], Q[i], Q[j], DACH, "bahn_dach"); b.rod(P[i], Q[i], .08, GR, 5)
	b.box(Vector3(23.35, 3.41, -.15), Vector3(21.9, .17, 15.9), TR, "std", "t"); _rinne(d, 12.4, 34.3, -8.1, 7.8, 3.5); var o := b.xf
	b.xf = _sd(o, 14.6, -4.6, 14.6, 5.0); _wand(b, 0, 9.6, 4.3, 7.0, [[2.6, 5.15, 1.1, 1.15, false], [4.8, 5.15, 1.1, 1.15, false], [7.0, 5.15, 1.1, 1.15, false]], SLA, "brick")
	b.xf = _sd(o, 14.6, 5.0, 32.2, 5.0); _wand(b, 0, 17.6, 4.3, 7.0, [[8.2, 5.15, 1.1, 1.2, false], [10.4, 5.15, 1.1, 1.2, false], [12.6, 5.15, 1.1, 1.2, false], [15.6, 5.15, .8, 1.2, false]], SLA, "brick")
	b.xf = _sd(o, 32.2, 5.0, 32.2, -4.6); _wand(b, 0, 9.6, 4.3, 7.0, [[3.0, 5.15, 1.0, 1.15, false], [6.6, 5.15, 1.0, 1.15, false]], SLA, "brick"); b.xf = _sd(o, 32.2, -4.6, 14.6, -4.6); _wand(b, 0, 17.6, 4.3, 7.0, [[4.0, 5.15, 1.0, 1.15, false], [8.8, 5.15, 1.0, 1.15, false], [13.6, 5.15, 1.0, 1.15, false]], SLA, "brick"); b.xf = o
	_walm(b, 13.9, 32.9, -5.4, 5.8, 7.1, 3.7, 19.8, 27.0, .2, DACH, GR, TR)
	# Pavillon mit Zeltdach und kleiner Gaube
	_walm(b, 12.3, 24.35, 1.4, 10.95, 3.52, 4.6, 18.3, 18.3, 3.6, DACH, GR, TR); _bx(b, 17.7, 18.9, 4.7, 5.75, 6.6, 8.6, DACH.darkened(.2), "stone"); _fq(b, 17.95, 4.95, 18.65, 5.55, 8.62, WEI); _fq(b, 18.03, 5.03, 18.57, 5.47, 8.63, GLA, "dglass")
	b.quad(Vector3(17.5, 5.7, 8.85), Vector3(18.3, 6.25, 8.85), Vector3(18.3, 6.25, 5.6), Vector3(17.5, 5.7, 5.6), DACH, "two"); b.quad(Vector3(18.3, 6.25, 8.85), Vector3(19.1, 5.7, 8.85), Vector3(19.1, 5.7, 5.6), Vector3(18.3, 6.25, 5.6), DACH, "two"); b.tri(Vector3(17.7, 5.75, 8.6), Vector3(18.9, 5.75, 8.6), Vector3(18.3, 6.2, 8.6), DACH.darkened(.2), "stone")
	# rote Kugel und Antenne auf dem First
	d.cyl(Vector3(24.5, 10.75, .2), .03, .5, VERZ, 6, "zinc"); d.ball(Vector3(24.5, 11.5, .2), .42, Color(.78, .16, .10), 14); d.torus(Vector3(24.5, 11.5, .2), .42, .035, WEI, 18); d.cyl(Vector3(23.4, 10.7, .2), .02, 2.6, VERZ, 5, "zinc")
	_bx(b, 30.4, 31.2, 7.4, 11.0, -2.4, -1.6, Color(.60, .30, .23), "brick"); _bx(b, 30.3, 31.3, 11.0, 11.12, -2.5, -1.5, BET)
## Merkurstueble: Anbau aus Holz, Glasdach ueber der Terrasse
static func _gast(n: Node3D) -> void:
	var t := _bt(); var b := MB.new(); var d := MB.new(); b.xf = t; d.xf = t; var hb := Color(.36, .22, .14); var rd := Color(.50, .27, .20)
	_bx(b, 33.6, 35.6, -2.0, 3.0, -.2, 3.7, BEI, "plaster"); _bx(b, 33.4, 35.8, 3.0, 3.15, -.5, 4.0, rd, "zinc")
	b.xf = _sd(t, 35.55, -8.05, 35.55, 11.1); _wand(b, 0, 19.15, -.4, 2.9, [[3.0, 1.0, 1.1, 1.2, false], [14.6, .9, 1.2, 1.4, false], [17.0, .9, 1.2, 1.4, false]], hb, "wood")
	b.xf = _sd(t, 35.55, 11.1, 43.85, 11.3); _wand(b, 0, 8.3, -.4, 2.9, [[1.5, .9, 1.5, 1.5, false], [4.0, .05, 1.1, 2.2, false], [6.6, .9, 1.5, 1.5, false]], hb, "wood")
	b.xf = _sd(t, 43.85, 11.3, 43.85, -8.0); _wand(b, 0, 19.3, -.4, 2.9, [[16.0, 1.0, 1.0, 1.2, false]], hb, "wood"); b.xf = _sd(t, 43.85, -8.0, 35.55, -8.05); _wand(b, 0, 8.3, -.4, 2.9, [[2.2, 1.2, .9, 1.0, false], [6.0, 1.2, .9, 1.0, false]], hb, "wood")
	b.xf = _sd(t, 43.8, 9.8, 48.3, 9.8); _wand(b, 0, 4.5, -.4, 2.6, [[2.2, 1.1, .9, 1.0, false]], BEI); b.xf = _sd(t, 48.3, 9.8, 48.3, -.15); _wand(b, 0, 9.95, -.4, 2.6, [[2.5, 1.4, .7, .7, false], [7.0, 1.4, .7, .7, false]], BEI); b.xf = _sd(t, 48.3, -.15, 43.8, -.15); _wand(b, 0, 4.5, -.4, 2.6, [], BEI); b.xf = t
	_walm(b, 34.8, 44.6, -8.8, 12.0, 3.0, 2.7, 39.7, 39.7, 1.6, rd, rd.lightened(.1), hb); b.quad(Vector3(43.5, 3.1, 10.4), Vector3(48.9, 2.6, 10.4), Vector3(48.9, 2.6, -.75), Vector3(43.5, 3.1, -.75), rd, "zinc"); b.quad(Vector3(48.9, 2.55, 10.4), Vector3(43.5, 2.9, 10.4), Vector3(43.5, 2.9, -.75), Vector3(48.9, 2.55, -.75), hb); _bx(b, 48.2, 48.4, 2.5, 2.62, -.4, 10.1, rd)
	# Stahl-Glas-Vordach
	for i in 7:
		var x := 24.2 + i * 1.5; d.rod(Vector3(x, 3.2, 7.25), Vector3(x, 2.5, 10.4), .035, VERZ, 5, "zinc")
		if i % 2 == 0: d.rod(Vector3(x, -.1, 10.3), Vector3(x, 2.5, 10.3), .045, VERZ, 6, "zinc")
	d.rod(Vector3(24.0, 2.5, 10.4), Vector3(33.4, 2.5, 10.4), .05, VERZ, 6, "zinc"); d.quad(Vector3(24.0, 2.56, 10.6), Vector3(33.4, 2.56, 10.6), Vector3(33.4, 3.27, 7.25), Vector3(24.0, 3.27, 7.25), Color(.75, .85, .85), "glass")
	_add(n, b, 900); _add(n, d, 260, false)
	var l := Sites.sign_(n, Vector3.ZERO, "MERKURSTÜBLE", .34, Color(.20, .13, .08), 0, false); l.transform = _sd(t, 35.55, 11.1, 43.85, 11.3) * Transform3D(Basis(), Vector3(4.1, 2.58, .05)); l.visibility_range_end = 120
static func _garnitur_mb() -> MB:
	var b := MB.new(); var h := Color(.42, .23, .13)
	for i in 3: b.box(Vector3(0, .74, -.24 + i * .24), Vector3(1.9, .035, .22), h, "std")
	for s: float in [-1.0, 1.0]:
		for i in 2: b.box(Vector3(0, .45, s * (.62 + i * .16)), Vector3(1.9, .03, .14), h); b.box(Vector3(0, .66 + i * .16, s * (.86 + i * .03)), Vector3(1.9, .12, .025), h)
		for x: float in [-.75, .75]: b.box(Vector3(x, .22, s * .72), Vector3(.04, .45, .28), EIS); b.box(Vector3(x, .65, s * .86), Vector3(.03, .45, .03), EIS); b.box(Vector3(x, .37, s * .2), Vector3(.04, .73, .04), EIS)
	return b
static func _schirm_mb(c: Color) -> MB:
	var b := MB.new(); b.cyl(Vector3.ZERO, .35, .10, Color(.5, .5, .5), 12); b.cyl(Vector3.ZERO, .035, 2.95, VERZ, 7, "zinc"); var r := 2.0
	for i in 4:
		var a := PI / 4 + PI / 2 * i; var e := a + PI / 2; var p := Vector3(cos(a) * r, 2.35, sin(a) * r); var q := Vector3(cos(e) * r, 2.35, sin(e) * r); b.tri(q, p, Vector3(0, 2.98, 0), c, "two"); b.quad(q - Vector3(0, .2, 0), p - Vector3(0, .2, 0), p, q, c.darkened(.08), "two")
	return b
static func _kuebel_mb() -> MB:
	var b := MB.new(); b.lathe(Vector3.ZERO, [Vector2(0, 0), Vector2(.20, 0), Vector2(.27, .48), Vector2(.23, .48), Vector2(0, .42)], Color(.28, .29, .31), 12)
	for i in 3: b.ball(Vector3(sin(i * 2.1) * .12, .72 + i * .13, cos(i * 2.1) * .12), .30 - i * .04, Color(.15, .27, .10).lightened(i * .05), 8, "std", Vector3(1, .9, 1))
	return b
## Aussichtsterrasse mit Stuetzmauer, Gelaender und Weg zum Merkurturm
static func _terrasse(n: Node3D) -> void:
	var t := _bt(); var b := MB.new(); var e := MB.new(); b.xf = t; e.xf = t; var KI := Color(.66, .57, .49); var X0 := 12.95; var X1 := 26.5; var Z0 := 10.3; var Z1 := 22.0
	_bx(b, X0, X1, -.5, -.03, Z0, Z1, KI, "stone"); _bx(b, 23.7, 33.6, -.5, -.03, 7.2, Z0, KI, "stone"); _bx(b, X0 - .4, X0, -8.0, .12, Z0, Z1 + .4, FELS, "stone"); _bx(b, X0 - .4, 21.0, -7.0, .12, Z1, Z1 + .4, FELS, "stone"); _bx(b, 21.0, X1, -3.0, -.03, Z1, Z1 + .2, FELS, "stone"); _bx(b, X1 - .2, X1 + .1, -2.5, -.03, Z0, Z1, FELS, "stone")
	# Rampe am Suedende auf das Gelaende
	var a := t * Vector3(21.2, 0, Z1 + 5.0); var c := t * Vector3(X1, 0, Z1 + 5.0); var ya := G.world.height(a.x, a.z) - BY + .03; var yc := G.world.height(c.x, c.z) - BY + .03
	b.quad(Vector3(21.2, ya, Z1 + 5.0), Vector3(X1, yc, Z1 + 5.0), Vector3(X1, -.03, Z1), Vector3(21.2, -.03, Z1), KI, "stone"); b.quad(Vector3(21.2, -4, Z1), Vector3(21.2, -4, Z1 + 5.0), Vector3(21.2, ya, Z1 + 5.0), Vector3(21.2, -.03, Z1), FELS, "stone"); b.quad(Vector3(X1, -4, Z1 + 5.0), Vector3(X1, -4, Z1), Vector3(X1, -.03, Z1), Vector3(X1, yc, Z1 + 5.0), FELS, "stone")
	var GE := Color(.33, .40, .34)
	for q: Array in [[X0 - .2, Z0 + .1, X0 - .2, Z1 + .2], [X0 - .2, Z1 + .2, 21.0, Z1 + .2]]:
		var p := Vector3(q[0], .12, q[1]); var o := Vector3(q[2], .12, q[3]); var k := roundi(p.distance_to(o) / 1.8); var f := (o - p); var u := f.normalized()
		for y: float in [.12, 1.0]: e.rod(p + Vector3(0, y, 0), o + Vector3(0, y, 0), .025, GE, 5)
		for i in k + 1: b.box(p + f * (float(i) / k) + Vector3(0, .5, 0), Vector3(.06, 1.05, .06), GE)
		for i in int(p.distance_to(o) / .13): var w := p + u * (i * .13 + .05); e.quad(w + Vector3(0, .12, 0) - u * .01, w + Vector3(0, .12, 0) + u * .01, w + Vector3(0, 1.0, 0) + u * .01, w + Vector3(0, 1.0, 0) - u * .01, GE, "two")
	# Fernrohr, Fahnenmasten, Wegweiser
	b.cyl(Vector3(14.0, -.03, 20.5), .06, 1.2, GRA, 8); b.rod(Vector3(14.35, 1.25, 20.5), Vector3(13.6, 1.32, 20.5), .10, GRA, 10, "std", .13)
	for z: float in [14.0, 18.0]: b.cyl(Vector3(13.5, -.03, z), .045, 7.5, WEI, 7, "std", .03)
	var w := t * Vector3(27.6, 0, 20.0); var o2 := Transform3D(Basis(Vector3.UP, -.55), Vector3(w.x, G.world.height(w.x, w.z), w.z)); b.xf = o2; b.cyl(Vector3(0, -.3, 0), .05, 3.0, Color(.45, .33, .22), 8); b.box(Vector3(.38, 2.45, .06), Vector3(1.15, .20, .03), Color(.93, .80, .25)); b.box(Vector3(.38, 2.18, .06), Vector3(1.15, .20, .03), Color(.93, .80, .25))
	_add(n, b, 700); _add(n, e, 140, false)
	for q: Array in [["Merkurturm  100 m", 2.45], ["Gleitschirm-Start", 2.18]]: var l := Sites.sign_(n, Vector3.ZERO, q[0], .10, Color(.05, .05, .05), 0, false); l.transform = o2 * Transform3D(Basis(), Vector3(.38, q[1], .08)); l.visibility_range_end = 40
	var T := []; var S1_ := []; var S2_ := []; var K := []
	for i in 3:
		for j in 3:
			if i == 1 and j == 0: continue
			T.append(t * Transform3D(Basis(Vector3.UP, .05 * (i - j)), Vector3(15.2 + i * 3.6, -.03, 12.9 + j * 3.2)))
	for q: Array in [[26.0, 9.0], [29.5, 9.0]]: T.append(t * Transform3D(Basis(), Vector3(q[0], -.03, q[1])))
	for q: Array in [[17.0, 14.6], [22.2, 17.8]]: S1_.append(t * Transform3D(Basis(Vector3.UP, .1), Vector3(q[0], -.03, q[1])))
	for q: Array in [[16.9, 19.3]]: S2_.append(t * Transform3D(Basis(Vector3.UP, .3), Vector3(q[0], -.03, q[1])))
	for q: Array in [[16.2, 10.9], [20.4, 10.9], [13.6, 11.0], [25.4, 11.0], [33.0, 9.6], [21.4, 21.4]]: K.append(t * Transform3D(Basis(), Vector3(q[0], -.03, q[1])))
	_mm(n, _garnitur_mb(), T, 110, true); _mm(n, _schirm_mb(Color(.92, .90, .83)), S1_, 260, true); _mm(n, _schirm_mb(Color(.10, .33, .20)), S2_, 260, true); _mm(n, _kuebel_mb(), K, 110, true)
	for q: Array in [[15.2, 12.9], [22.4, 12.9], [26.0, 9.0], [29.5, 9.0]]: Sites.act(n, t * Vector3(q[0], .6, q[1]), Vector3(2.0, 1.2, 2.0), "Merkurstüble: Hinsetzen und bestellen", func(): Story.menu())

# ---- Wagen (Holzfront, dunkler Rahmen, helles Dach). Gebaut fuer 40 % Neigung: Koerper als Parallelogramm, Boden in Stufen
const NEI := .40
static func _lot() -> Transform3D: return Transform3D(Basis(Vector3.RIGHT, atan(NEI)), Vector3.ZERO)
static func _schief() -> Transform3D: return _lot() * Transform3D(Basis(Vector3(1, 0, 0), Vector3(0, 1, 0), Vector3(0, NEI, 1)), Vector3.ZERO)
## Auge des Fahrgasts am oberen oder unteren Fenster
static func auge(oben: bool) -> Vector3: return _lot() * (Vector3(-.45, 3.75, 3.55) if oben else Vector3(-.45, .62, -3.65))
static func _stirn(b: MB) -> void:
	var L := 4.6; var bz := func(x: float) -> float: return L - .16 * (x / 1.2) * (x / 1.2)
	for i in 6:
		var x := -1.2 + i * .4; var z0: float = bz.call(x); var z1: float = bz.call(x + .4)
		for q: Array in [[.34, .74, .03, GRA], [1.60, 1.70, .04, GRA], [2.66, 2.74, .03, GRA], [2.74, 2.98, .02, CRE]]:
			var o: float = q[2]; var c: Color = q[3]; var y0: float = q[0]; var y1: float = q[1]; b.quad(Vector3(x, y0, z0 + o), Vector3(x + .4, y0, z1 + o), Vector3(x + .4, y1, z1 + o), Vector3(x, y1, z0 + o), c, "paint" if y1 < 2.8 else "std"); b.quad(Vector3(x, y1, z0 + o), Vector3(x + .4, y1, z1 + o), Vector3(x + .4, y1, z1 - .08), Vector3(x, y1, z0 - .08), c); b.quad(Vector3(x + .4, y0, z1 - .06), Vector3(x, y0, z0 - .06), Vector3(x, y1, z0 - .06), Vector3(x + .4, y1, z1 - .06), c.lightened(.2))
		b.quad(Vector3(x, 1.70, z0), Vector3(x + .4, 1.70, z1), Vector3(x + .4, 2.66, z1), Vector3(x, 2.66, z0), Color(.78, .86, .86), "glass"); b.quad(Vector3(x + .4, .74, z1 - .05), Vector3(x, .74, z0 - .05), Vector3(x, 1.6, z0 - .05), Vector3(x + .4, 1.6, z1 - .05), Color(.72, .71, .67))
	for i in 15:
		var x := -1.12 + i * .16; var z: float = bz.call(x); b.box(Vector3(x, 1.17, z - .01), Vector3(.153, .86, .05), HOLZ.lightened(.06 * fposmod(i * .618, 1.0)).darkened(.08 * fposmod(i * .37, 1.0)), "std", "b")
	for s: float in [-1.0, 1.0]: b.box(Vector3(s * 1.155, 2.18, 4.43), Vector3(.09, .98, .12), GRA, "paint"); b.lathe(Vector3(s * .62, .54, 4.55), [Vector2(0, 0), Vector2(.11, 0), Vector2(.11, .10), Vector2(.09, .115), Vector2(0, .115)], Color(.40, .42, .44), 14, "metal", Basis(Vector3.RIGHT, PI / 2))
	for i in 3: b.box(Vector3(0, 2.80 + i * .055, 4.615), Vector3(1.40 - .02 * i, .03, .02), Color(.33, .34, .34))
	b.lathe(Vector3(0, 1.16, 4.58), [Vector2(0, 0), Vector2(.19, 0), Vector2(.20, .10), Vector2(.165, .13), Vector2(.15, .06), Vector2(0, .05)], Color(.50, .51, .51), 20, "metal", Basis(Vector3.RIGHT, PI / 2)); b.lathe(Vector3(0, 1.16, 4.64), [Vector2(0, 0), Vector2(.05, 0), Vector2(.03, .05), Vector2(0, .06)], Color(1, .96, .85), 10, "emit3", Basis(Vector3.RIGHT, PI / 2))
	b.box(Vector3(0, .24, 4.42), Vector3(1.9, .05, .10), DUN); b.box(Vector3(0, 1.62, 4.62), Vector3(.02, .02, .02), GRA)
static func _wagen(nr: int) -> Node3D:
	var n := AnimatableBody3D.new(); n.collision_layer = 16; n.collision_mask = 0; n.sync_to_physics = false; var b := MB.new(); var sh := _schief(); var lo := _lot()
	b.xf = sh; _stirn(b); b.xf = sh * Transform3D(Basis(Vector3.UP, PI), Vector3.ZERO); _stirn(b); b.xf = sh; var tz := [-4.44, -3.05, -1.75, -.05, .05, 1.75, 3.05, 4.44]
	for s: float in [-1.0, 1.0]:
		_bx(b, s * 1.17 - .03, s * 1.17 + .03, .34, .74, -4.44, 4.44, GRA, "paint"); _bx(b, s * 1.17 - .03, s * 1.17 + .03, 2.66, 2.76, -4.44, 4.44, GRA, "paint"); _bx(b, s * 1.17 - .03, s * 1.17 + .03, 2.76, 2.98, -4.44, 4.44, CRE)
		for i in 7:
			var z0: float = tz[i]; var z1: float = tz[i + 1]
			if z1 - z0 < .2: _bx(b, s * 1.17 - .035, s * 1.17 + .035, .74, 2.66, z0, z1, GRA, "paint"); continue
			if i == 1 or i == 5:
				for q: float in [z0 + .03, (z0 + z1) * .5 - .03, (z0 + z1) * .5 + .03, z1 - .03]: _bx(b, s * 1.19 - .03, s * 1.19 + .03, .50, 2.66, q - .03, q + .03, DUN)
				_bx(b, s * 1.19 - .01, s * 1.19 + .01, .62, 2.62, z0 + .05, z1 - .05, Color(.75, .84, .84), "glass"); _bx(b, s * 1.19 - .03, s * 1.19 + .03, .50, .62, z0, z1, DUN); _bx(b, s * 1.21 - .02, s * 1.21 + .02, 1.5, 1.75, (z0 + z1) * .5 - .12, (z0 + z1) * .5 - .08, VERZ, "chrome"); continue
			var k := roundi((z1 - z0) / .17)
			for j in k: _bx(b, s * 1.17 - .03, s * 1.17 + .03, .74, 1.60, lerpf(z0, z1, float(j) / k) + .004, lerpf(z0, z1, float(j + 1) / k) - .004, HOLZ.lightened(.06 * fposmod(j * .618 + i, 1.0)))
			_bx(b, s * 1.17 - .035, s * 1.17 + .035, 1.60, 1.70, z0, z1, GRA, "paint"); _bx(b, s * 1.17 - .008, s * 1.17 + .008, 1.70, 2.66, z0, z1, Color(.78, .86, .86), "glass"); _bx(b, s * 1.17 - .03, s * 1.17 + .03, 1.70, 2.66, z0 - .035, z0 + .035, GRA, "paint"); _bx(b, s * 1.17 - .03, s * 1.17 + .03, 1.70, 2.66, z1 - .035, z1 + .035, GRA, "paint")
	# gewoelbtes Dach mit hellen Oberlichtern
	var ro := func(x: float) -> float: return 2.98 + .13 * (1.0 - (x / 1.3) * (x / 1.3))
	for i in 8:
		var x0 := -1.3 + i * .325; var x1 := x0 + .325; var y0: float = ro.call(x0); var y1: float = ro.call(x1); b.quad(Vector3(x0, y0 + .04, 4.78), Vector3(x1, y1 + .04, 4.78), Vector3(x1, y1 + .04, -4.78), Vector3(x0, y0 + .04, -4.78), CRE.lightened(.3)); b.quad(Vector3(x1, y1 - .03, 4.78), Vector3(x0, y0 - .03, 4.78), Vector3(x0, y0 - .03, -4.78), Vector3(x1, y1 - .03, -4.78), Color(.88, .87, .83))
		for s: float in [-1.0, 1.0]: b.quad(Vector3(x0, y0 - .03, s * 4.78), Vector3(x1, y1 - .03, s * 4.78), Vector3(x1, y1 + .04, s * 4.78), Vector3(x0, y0 + .04, s * 4.78), CRE, "two")
		if i in [2, 3, 4, 5]:
			for z: float in [-3.0, 0.0, 3.0]: b.quad(Vector3(x0, y0 + .055, z + .75), Vector3(x1, y1 + .055, z + .75), Vector3(x1, y1 + .055, z - .75), Vector3(x0, y0 + .055, z - .75), Color(.78, .78, .52), "dglass"); b.quad(Vector3(x1, y1 - .04, z + .6), Vector3(x0, y0 - .04, z + .6), Vector3(x0, y0 - .04, z - .6), Vector3(x1, y1 - .04, z - .6), Color(1, .97, .88), "emit")
	for s: float in [-1.0, 1.0]: _bx(b, s * 1.31 - .015, s * 1.31 + .015, 2.94, 3.03, -4.78, 4.78, CRE)
	# Rahmen, Raeder, Zange
	_bx(b, -1.14, 1.14, .30, .36, -4.4, 4.4, DUN)
	for s: float in [-1.0, 1.0]: _bx(b, s * .62 - .05, s * .62 + .05, .12, .30, -3.9, 3.9, DUN, "metal")
	b.xf = Transform3D()
	for z: float in [-3.0, 3.0]:
		b.rod(Vector3(-.75, .20, z), Vector3(.75, .20, z), .045, SCH, 7, "metal")
		for s: float in [-1.0, 1.0]: b.lathe(Vector3(s * .5 - .06, .20, z), [Vector2(0, 0), Vector2(.21, 0), Vector2(.21, .12), Vector2(0, .12)], Color(.36, .34, .32), 18, "metal", Basis(Vector3.BACK, -PI / 2))
	b.box(Vector3(0, .16, 4.3), Vector3(.34, .16, .5), Color(.32, .33, .35), "metal")
	# Stufenboden mit Baenken
	b.xf = lo
	for i in 6:
		var z := -3.75 + i * 1.5; var h := NEI * z + .62; b.box(Vector3(0, h - .04, z), Vector3(2.24, .08, 1.5), Color(.33, .33, .34)); b.box(Vector3(0, h - .3, z - .75), Vector3(2.24, .6, .03), Color(.60, .60, .58)); b.box(Vector3(.0, h + .15, z + .60), Vector3(.62, .30, .28), Color(.42, .42, .43))
		if i == 5: continue
		for s: float in [-1.0, 1.0]:
			for j in 4: b.box(Vector3(s * .73, h + .45, z + .22 + j * .11), Vector3(.72, .03, .095), HOLZ.darkened(.25))
			b.box(Vector3(s * .73, h + .22, z + .52), Vector3(.70, .44, .05), Color(.60, .60, .58)); b.box(Vector3(s * .73, h + .80, z + .69), Vector3(.76, .62, .04), Color(.86, .86, .83)); b.rod(Vector3(s * 1.08, h + 1.22, z + .69), Vector3(s * .38, h + 1.22, z + .69), .02, VERZ, 6, "chrome"); b.rod(Vector3(s * .38, h + 1.22, z + .69), Vector3(s * .38, h + .1, z + .69), .02, VERZ, 6, "chrome")
	var m := b.node(false); m.visibility_range_end = 1600; n.add_child(m); var cs := CollisionShape3D.new(); var bs := BoxShape3D.new(); bs.size = Vector3(2.36, 2.6, 9.0); cs.shape = bs; cs.position.y = 1.6; n.add_child(cs)
	for q: float in [0.0, PI]:
		var f := sh * Transform3D(Basis(Vector3.UP, q), Vector3.ZERO)
		for e: Array in [["MerkurBergbahn", 0.0, 1.46, 4.665, .085], [str(nr), 0.0, .86, 4.665, .13], [str(nr), .82, 2.83, 4.60, .16]]: var l := Sites.sign_(n, Vector3.ZERO, e[0], e[4], Color(.13, .08, .05), 0, false); l.transform = f * Transform3D(Basis(), Vector3(e[1], e[2], e[3])); l.visibility_range_end = 70
	return n
## Zugseil auf ganzer Laenge; der Shader blendet aus, was unterhalb des Wagens liegt
static func _seil_mb(i: int) -> MB:
	var b := MB.new(); var o := .12 if i == 0 else -.12; var r := .02
	for j in 280:
		var s := -4.0 + j * 4.0; var t := s + 4.0; var x := o + (ab(s) if i == 1 else 0.0); var y := o + (ab(t) if i == 1 else 0.0)
		_band(b, s, t, [[x - r, .27], [x, .27 + r], [x + r, .27], [x, .27 - r], [x - r, .27]], [[y - r, .27], [y, .27 + r], [y + r, .27], [y, .27 - r], [y - r, .27]], [SCH])
	return b
## einfache Fernansicht je Kachel, solange dort noch nichts im Detail steht
static func _fern(k: Vector2i) -> MB:
	var b := MB.new()
	for j in 70:
		var s := j * 16.0
		if kachel(gl(s + 8.0)) != k or (s > 595.0 and s < 636.0): continue
		_band(b, s, minf(s + 16.0, 1112.0), [[ab(s) - 1.9, -.6], [ab(s) - 1.2, .7], [1.2, .7], [2.4, -.6]], [[ab(s + 16.0) - 1.9, -.6], [ab(s + 16.0) - 1.2, .7], [1.2, .7], [2.4, -.6]], [FELS, BET.darkened(.15), FELS])
	if k == Vector2i(3, -1):
		b.xf = _tt(); _bx(b, -20.8, 1.8, -1, 5.9, -3.6, 3.6, BEI); _bx(b, -15.6, -5.4, -1, 3.4, 3.6, 9.5, BEI); _bx(b, -19.2, -8.5, -1, 3.4, -7.0, -3.6, BEI); b.quad(Vector3(-21.3, 5.9, 4.1), Vector3(2.4, 5.9, 4.1), Vector3(2.4, 10.6, 0), Vector3(-21.3, 10.6, 0), DACH); b.quad(Vector3(2.4, 5.9, -4.1), Vector3(-21.3, 5.9, -4.1), Vector3(-21.3, 10.6, 0), Vector3(2.4, 10.6, 0), DACH)
		b.tri(Vector3(-20.8, 5.9, -3.7), Vector3(-20.8, 5.9, 3.7), Vector3(-20.8, 10.2, 0), BEI); b.tri(Vector3(1.8, 5.9, 3.7), Vector3(1.8, 5.9, -3.7), Vector3(1.8, 10.2, 0), BEI); b.tri(Vector3(-16.2, 3.4, 10), Vector3(-4.9, 3.4, 10), Vector3(-10.5, 8.0, 2), DACH); b.tri(Vector3(-16.2, 3.4, 1.6), Vector3(-16.2, 3.4, 10), Vector3(-10.5, 8.0, 2), DACH); b.tri(Vector3(-4.9, 3.4, 10), Vector3(-4.9, 3.4, 1.6), Vector3(-10.5, 8.0, 2), DACH)
	if k == Vector2i(5, -2):
		b.xf = _bt(); _bx(b, 13.0, 33.6, -6, 3.4, -7.4, 7.2, BEI); _bx(b, 13.0, 23.7, -6, 3.4, 7.2, 10.2, BEI); _bx(b, 35.5, 48.0, -2, 3.0, -7.0, 11.0, Color(.36, .22, .14)); _bx(b, 14.6, 32.2, 3.4, 7.0, -4.6, 5.0, SLA); var P := [Vector3(13.9, 7.0, -5.4), Vector3(32.9, 7.0, -5.4), Vector3(32.9, 7.0, 5.8), Vector3(13.9, 7.0, 5.8)]; var a := Vector3(19.8, 10.8, .2); var e := Vector3(27.0, 10.8, .2)
		b.quad(P[3], P[2], e, a, DACH); b.quad(P[1], P[0], a, e, DACH); b.tri(P[0], P[3], a, DACH); b.tri(P[2], P[1], e, DACH); b.tri(Vector3(12.3, 3.5, 11), Vector3(24.3, 3.5, 11), Vector3(18.3, 8.1, 3.6), DACH); b.tri(Vector3(12.3, 3.5, 1.4), Vector3(12.3, 3.5, 11), Vector3(18.3, 8.1, 3.6), DACH); b.tri(Vector3(24.3, 3.5, 11), Vector3(24.3, 3.5, 1.4), Vector3(18.3, 8.1, 3.6), DACH)
		var y0 := _br(0.0); b.quad(Vector3(-.7, y0 + 5.0, 4), Vector3(13.1, 2.8, 4), Vector3(13.1, 2.8, -4), Vector3(-.7, y0 + 5.0, -4), VERZ); b.quad(Vector3(0, y0 - 2, 3.7), Vector3(13.1, -7, 3.7), Vector3(13.1, 2.8, 3.7), Vector3(0, y0 + 5.0, 3.7), BEI); b.quad(Vector3(13.1, -7, -3.7), Vector3(0, y0 - 2, -3.7), Vector3(0, y0 + 5.0, -3.7), Vector3(13.1, 2.8, -3.7), BEI)
	return b

# ---- Betrieb: zwei Wagen gegenlaeufig, Mitfahren wie im Linienbus
class Zug extends Node3D:
	var wag: Array[Node3D] = []
	var seil: Array[ShaderMaterial] = []
	var ton: Array[AudioStreamPlayer3D] = []
	var fern := {}
	var takt := 0.0
	var fahrt := -1        # Wagen, in dem der Spieler sitzt
	var oben := false      # Blick aus dem oberen Fenster
	var ly := 0.0
	var lp := 0.0
	var sperre := 0.0      # damit das E vom Einsteigen nicht gleich wieder aussteigt
	var hielt := true
	var gruss := false
	func _ready() -> void:
		physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF; OrtBahn._mats(); OrtBahn.tafeln = OrtBahn.tafeln.filter(func(x): return is_instance_valid(x))
		var sc := Shader.new(); sc.code = OrtBahn.SEIL_SH
		for i in 2:
			var w := OrtBahn._wagen(i + 1); add_child(w); wag.append(w); ton.append(Sfx.loop3("bus", w, 5.0))
			for x: float in [-1.42, 1.42]: Sites.act(w, Vector3(x, 1.5, 0), Vector3(.55, 2.4, 8.8), "Einsteigen: Merkur-Bergbahn (%s)" % G.eur(OrtBahn.PREIS), _ein.bind(i))
			var m := ShaderMaterial.new(); m.shader = sc; var r := OrtBahn._seil_mb(i).node(false); r.material_override = m; r.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; add_child(r); seil.append(m)
		for k: Vector2i in OrtBahn.KACHELN:
			var f := OrtBahn._fern(k).node(false); f.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; add_child(f); fern[k] = f
	func _process(dt: float) -> void:
		if G.world == null or G.world.region != "bb": _raus(); queue_free(); return
		var p := G.player
		if p == null or not is_instance_valid(p): return
		visible = fahrt >= 0 or Vector2(p.global_position.x - 2500.0, p.global_position.z + 480.0).length() < 3200.0
		for w in ton: w.stream_paused = not visible
		if not visible: return
		var z := OrtBahn.lage(OrtBahn.jetzt()); var s: float = z[0]; var v: float = z[1]; var halt: bool = z[2]; var rest: float = z[3]
		for i in 2:
			var q := s if i == 0 else OrtBahn.S0 + OrtBahn.S1 - s; wag[i].global_transform = OrtBahn.lager(q, i); seil[i].set_shader_parameter("s0", q + 4.3)
			ton[i].pitch_scale = 1.25 + absf(v) * .07; ton[i].volume_db = -60.0 if halt else -15.0
		takt -= dt
		if takt <= 0.0: takt = .5; _anzeige(halt, rest)
		if fahrt >= 0: _mit(dt, s if fahrt == 0 else OrtBahn.S0 + OrtBahn.S1 - s, v if fahrt == 0 else -v, halt)
	func _anzeige(halt: bool, rest: float) -> void:
		var tx := "Abfahrt in %d s" % ceili(rest) if halt else "nächste Abfahrt  %d:%02d" % [int(rest) / 60, int(rest) % 60]
		for i in range(OrtBahn.tafeln.size() - 1, -1, -1):
			if is_instance_valid(OrtBahn.tafeln[i]): OrtBahn.tafeln[i].text = tx
			else: OrtBahn.tafeln.remove_at(i)
		for k: Vector2i in fern:
			var c: World.Chunk = G.world.chunks.get(k); fern[k].visible = c == null or not c.near
	func _ein(i: int) -> void:
		var p := G.player; var z := OrtBahn.lage(OrtBahn.jetzt())
		if p.mode != "walk" or fahrt >= 0: return
		if not z[2]: G.toast.emit("Einsteigen geht nur in den Stationen"); return
		if not G.pay(OrtBahn.PREIS, "Merkur-Bergbahn"): return
		var s: float = z[0] if i == 0 else OrtBahn.S0 + OrtBahn.S1 - float(z[0]); fahrt = i; oben = s < 555.0; ly = 0.0; lp = .12 if oben else -.12; sperre = .6; hielt = true; gruss = false; p.mode = "off"; p.visible = false; p.col.disabled = true; G.ui.set_focus(""); Sfx.play("door")
		G.toast.emit("Merkur-Bergbahn %s, Abfahrt in %d Sekunden. Aussteigen mit E, wenn der Wagen hält." % ["zum Gipfel" if oben else "ins Tal", ceili(float(z[3]))])
	func _mit(dt: float, s: float, v: float, halt: bool) -> void:
		var p := G.player; sperre -= dt
		if p.mode != "off": fahrt = -1; return   # etwas anderes hat den Spieler uebernommen
		var w := wag[fahrt]; p.global_position = w.global_position; var d := w.global_basis.z; var yaw := atan2(d.x, d.z) + (PI if oben else 0.0)
		p.cam.global_transform = Transform3D(Basis(Vector3.UP, yaw + ly) * Basis(Vector3.RIGHT, lp), w.global_transform * OrtBahn.auge(oben)); p.cam.fov = lerpf(p.cam.fov, 78.0, minf(1.0, dt * 4.0))
		if not halt and not gruss and absf(s - (OrtBahn.S0 + OrtBahn.S1) * .5) < 40.0: gruss = true; G.toast.emit("Ausweiche: hier kommt der andere Wagen entgegen")
		if halt and not hielt: G.toast.emit("%s   (E: aussteigen)" % ("Merkur-Bergstation, 657 m" if s > 555.0 else "Talstation Bahnhof Merkurwald")); Sfx.play("door"); gruss = false
		if not halt and hielt: oben = v > 0.0; lp = .12 if oben else -.12; ly = 0.0
		hielt = halt
		if sperre < 0.0 and Input.is_action_just_pressed("use") and Input.mouse_mode == Input.MOUSE_MODE_CAPTURED:
			if halt: _raus()
			else: G.toast.emit("Der Wagen hält erst an der %s" % ("Bergstation" if v > 0.0 else "Talstation"))
	func _unhandled_input(e: InputEvent) -> void:
		if fahrt >= 0 and e is InputEventMouseMotion and Input.mouse_mode == Input.MOUSE_MODE_CAPTURED: ly = wrapf(ly - e.relative.x * G.cfg.sens, -PI, PI); lp = clampf(lp - e.relative.y * G.cfg.sens * (-1 if G.cfg.invert else 1), -1.2, 1.2)
	func _raus() -> void:
		if fahrt < 0: return
		var w := wag[fahrt]; fahrt = -1; var p := G.player
		if p == null or not is_instance_valid(p) or p.mode != "off": return
		var s := OrtBahn.nah(w.global_position.x, w.global_position.z); var q := OrtBahn.at(s, 2.35); q.y = OrtBahn.st(s) + .25; var d := w.global_basis.z; Sfx.play("door"); p.leave(q); p.rotation.y = atan2(d.x, d.z) + (0.0 if s > 555.0 else PI); p.pitch = 0.0
