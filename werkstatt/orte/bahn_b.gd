
# ---- Talstation "Bahnhof Merkurwald"
static func _tt() -> Transform3D: return Transform3D(Basis(Vector3(.9243, 0, -.3817), Vector3.UP, Vector3(.3817, 0, .9243)), Vector3(1962.5, TY, -370.4))
static func _tal(n: Node3D) -> void:
	var t := _tt(); var b := MB.new(); var d := MB.new(); var EV := 5.9
	# Giebelfront nach Westen mit Rundbogen und Pfeilern
	b.xf = _sd(t, -20.85, -3.7, -20.85, 3.6); d.xf = b.xf; b.arch_wall(1.75, 5.55, 0, EV, 0, 1.62, 2.95, .5, BEI, "plaster", 16)
	for q: float in [0.0, 5.55]:
		var ho := [[q + .30, q + .78, 1.15, 2.78], [q + 1.0, q + 1.48, 1.15, 2.78]]; Furn.wall(b, q, q + 1.75, 0, EV, 0, 1, ho, BEI, "plaster"); Furn.wall(b, q, q + 1.75, 0, EV, -.4, -1, ho, BEI, "plaster")
		for h: Array in ho: _lb(b, h[0], h[1], h[2], h[3], .4, GEW)
		_bx(d, q, q + 1.75, 0, 1.08, 0, .05, SOCK, "stone", "b"); _bx(d, q - .03, q + 1.78, 1.06, 1.17, -.42, .09, GEW, "plaster"); _bx(d, q - .03, q + 1.78, 2.78, 3.02, -.02, .10, GEW, "plaster", "b"); _bx(d, q - .06, q + 1.81, 3.0, 3.09, -.02, .15, GEW.lightened(.1), "plaster", "b")
		for x: float in [.15, .89, 1.62]: _bx(d, q + x - .11, q + x + .11, 1.17, 2.68, -.02, .07, GEW, "plaster", "b"); _bx(d, q + x - .15, q + x + .15, 2.64, 2.78, -.02, .11, GEW.lightened(.08), "plaster", "b")
	for i in 16:
		var a := PI - PI * i / 16.0; var e := PI - PI * (i + 1) / 16.0; var p := Vector3(cos(a), sin(a), 0); var q := Vector3(cos(e), sin(e), 0); var o := Vector3(3.65, 2.95, .07); d.quad(o + p * 1.62, o + q * 1.62, o + q * 1.92, o + p * 1.92, GEW.lightened(.06), "plaster"); d.quad(o + p * 1.92, o + q * 1.92, o + q * 1.92 - Vector3(0, 0, .07), o + p * 1.92 - Vector3(0, 0, .07), GEW, "plaster")
		if i % 2 == 0: d.rod(o + p * .1 - Vector3(0, 0, .3), o + p * 1.6 - Vector3(0, 0, .3), .014, EIS, 4)
	for r: float in [.5, .85, 1.2, 1.55]: d.torus(Vector3(3.65, 2.95, -.23), r, .013, EIS, 16, "std", Basis(Vector3.RIGHT, -PI / 2), PI)
	_bx(d, 2.03, 5.27, 2.92, 2.99, -.27, -.19, EIS); _bx(d, 3.5, 3.8, 4.52, 4.98, -.02, .16, GEW.lightened(.12), "plaster", "b")
	d.box(Vector3(3.65, 4.62, .34), Vector3(.16, .26, .16), Color(1, .84, .55), "emit"); d.box(Vector3(3.65, 4.79, .34), Vector3(.24, .06, .24), EIS); d.box(Vector3(3.65, 4.47, .34), Vector3(.10, .05, .10), EIS); d.rod(Vector3(3.65, 4.83, .34), Vector3(3.65, 4.95, .05), .015, EIS, 4)
	b.tri(Vector3(0, EV, 0), Vector3(7.3, EV, 0), Vector3(3.65, 10.2, 0), BEI, "plaster"); _bx(d, -.12, 7.42, EV - .10, EV + .08, -.02, .16, GEW, "plaster", "b"); _bx(d, -.06, 7.36, EV - .2, EV - .10, -.02, .09, GEW.darkened(.06), "plaster", "b")
	# aufgesetztes Giebeldreieck, Fensterchen und Merkurzeichen
	for s: Array in [[1.35, 6.35, 5.95, 6.35], [5.95, 6.35, 3.65, 9.05], [3.65, 9.05, 1.35, 6.35]]:
		var p := Vector3(s[0], s[1], .04); var q := Vector3(s[2], s[3], .04); var o := (q - p).normalized().cross(Vector3(0, 0, 1)) * .10; d.quad(p + o, q + o, q, p, GEW, "plaster")
	_fq(d, 3.5, 7.75, 3.8, 8.4, .05, DUN); _fq(d, 3.38, 8.4, 3.92, 8.5, .055, WEI); _fq(d, 3.38, 7.64, 3.92, 7.74, .055, WEI)
	for x: float in [2.72, 4.58]:
		_fq(d, x - .035, 6.75, x + .035, 7.25, .05, WEI)
		for s: float in [-1.0, 1.0]:
			for i in 3: d.box(Vector3(x + s * (.17 + i * .03), 7.2 - i * .075, .05), Vector3(.26 - i * .05, .04, .02), WEI)
	# Laengswaende: Vorhalle Sued mit Tuer, dahinter geschlossen
	b.xf = _sd(t, -20.85, 3.6, -15.68, 3.6); d.xf = b.xf; var hs := [[.35, .9, 1.15, 2.78], [1.2, 1.75, 1.15, 2.78], [2.35, 3.85, 0, 2.78], [4.2, 4.75, 1.15, 2.78]]
	Furn.wall(b, 0, 5.17, 0, EV, 0, 1, hs, BEI, "plaster"); Furn.wall(b, 0, 5.17, 0, EV, -.4, -1, hs, BEI, "plaster")
	for h: Array in hs: _lb(b, h[0], h[1], h[2], h[3], .4, GEW)
	for q: Array in [[0.0, 2.35], [3.85, 5.17]]: _bx(d, q[0], q[1], 0, 1.08, 0, .05, SOCK, "stone", "b"); _bx(d, q[0], q[1], 1.06, 1.17, -.42, .09, GEW, "plaster")
	_bx(d, 0, 5.17, 2.78, 3.02, -.02, .10, GEW, "plaster", "b"); _bx(d, 0, 5.17, 3.0, 3.09, -.02, .15, GEW.lightened(.1), "plaster", "b")
	for x: float in [2.42, 3.78]: _bx(d, x - .08, x + .08, 0, 2.78, -.06, .02, Color(.13, .17, .23))
	b.xf = _sd(t, -15.68, 3.62, 1.88, 3.79); Furn.wall(b, 0, 17.56, 0, EV, 0, 1, [], BEI, "plaster"); Furn.wall(b, 0, 17.4, 0, EV, -.35, -1, [], BEI, "plaster")
	b.xf = _sd(t, 1.88, -3.5, -20.85, -3.7); Furn.wall(b, 0, 22.73, 0, EV, 0, 1, [], BEI, "plaster"); Furn.wall(b, .1, 22.6, 0, EV, -.35, -1, [], BEI, "plaster")
	# Rueckwand mit grossem Bogen ueber dem Gleis
	b.xf = _sd(t, 1.88, 3.79, 1.88, -3.5); b.arch_wall(.05, 7.24, -1, 6.5, 0, 2.72, 3.55, .5, BEI, "two", 16); b.tri(Vector3(.45, 6.5, 0), Vector3(6.85, 6.5, 0), Vector3(3.65, 10.2, 0), BEI, "two")
	# Dach: durchgehendes Satteldach mit dunkler Untersicht
	b.xf = t; var f := 10.62; var tr := 5.92; var hz := 4.12
	b.quad(Vector3(-21.35, tr, hz), Vector3(2.4, tr, hz), Vector3(2.4, f, .0), Vector3(-21.35, f, .0), DACH, "bahn_dach"); b.quad(Vector3(2.4, tr, -hz), Vector3(-21.35, tr, -hz), Vector3(-21.35, f, .0), Vector3(2.4, f, .0), DACH, "bahn_dach"); b.rod(Vector3(-21.35, f, 0), Vector3(2.4, f, 0), .10, DACH.darkened(.15), 6)
	for s: float in [-1.0, 1.0]:
		d.xf = t; var k := Vector3(0, -.20, 0); var p := Vector3(-21.35, tr, s * hz); var q := Vector3(2.4, tr, s * hz); var fa := Vector3(-21.35, f, 0); var fb := Vector3(2.4, f, 0); d.quad(p + k, q + k, fb + k, fa + k, Color(.34, .24, .17), "two"); d.quad(p + k, fa + k, fa, p, GEW, "two"); d.quad(q + k, fb + k, fb, q, GEW, "two"); d.quad(p + k, q + k, q, p, GEW, "two")
		d.rod(p + Vector3(0, -.04, s * .06), q + Vector3(0, -.04, s * .06), .065, VERZ, 6, "zinc")
	d.rod(Vector3(-15.95, 5.8, 3.72), Vector3(-15.95, 0, 3.72), .045, VERZ, 6, "zinc")
	# Suedfluegel mit Klapplaeden und Fledermausgaube
	b.xf = _sd(t, -15.68, 3.6, -15.68, 9.54); _wand(b, 0, 5.94, 0, 3.3, [[1.2, 1.5, .75, 1.15, true], [2.95, 1.5, .75, 1.15, true], [4.7, 1.5, .75, 1.15, true]], BEI); _bx(d, 0, 0.01, 0, .01, 0, .01, BEI)
	b.xf = _sd(t, -15.68, 9.54, -5.4, 9.54); _wand(b, 0, 10.28, 0, 3.3, [[2.6, 1.5, .8, 1.15, true], [5.0, 1.5, .8, 1.15, true], [7.6, 1.5, .8, 1.15, true]], BEI)
	b.xf = _sd(t, -5.4, 9.54, -5.4, 3.6); _wand(b, 0, 5.94, 0, 3.3, [[3.0, 1.5, .8, 1.15, false]], BEI); b.xf = t; d.xf = t
	_bx(d, -15.74, -5.34, -.4, 1.1, 9.5, 9.60, SOCK, "stone"); _bx(d, -15.74, -15.64, -.4, 1.1, 3.65, 9.60, SOCK, "stone"); _bx(d, -15.75, -5.33, 1.1, 1.17, 9.5, 9.64, GEW, "plaster"); _bx(d, -15.78, -15.64, 1.1, 1.17, 3.65, 9.64, GEW, "plaster")
	d.rod(Vector3(-15.86, .95, 3.9), Vector3(-15.86, .95, 9.3), .025, EIS, 5); _walm(b, -16.2, -4.9, 1.6, 10.05, 3.42, 4.7, -10.55, -10.55, 2.0, DACH, DACH.lightened(.1), GEW)
	var az := 7.6; var ay := 3.42 + 4.7 * (10.05 - az) / 8.05
	for i in 8:
		var a := PI * i / 8.0; var e := PI * (i + 1) / 8.0; var p := Vector3(-10.55 - cos(a) * 1.15, ay + sin(a) * .62, az + .25); var q := Vector3(-10.55 - cos(e) * 1.15, ay + sin(e) * .62, az + .25); var o := Vector3(-10.55, ay, az + .25)
		b.quad(p, q, Vector3(q.x, q.y + .1, az - 1.6), Vector3(p.x, p.y + .1, az - 1.6), DACH, "two"); d.tri(o, q, p, GEW, "two"); var vz := Vector3(0, 0, .02); d.tri(o + vz, o + vz + (q - o) * .78, o + vz + (p - o) * .78, GLA, "two")
	for x: float in [-.38, 0.0, .38]: _bx(d, -10.55 + x - .02, -10.55 + x + .02, ay, ay + .42, az + .27, az + .30, WEI)
	# Nordfluegel
	b.xf = _sd(t, -19.28, -7.0, -19.28, -3.7); _wand(b, 0, 3.3, 0, 3.3, [[1.65, 1.5, .8, 1.15, true]], BEI); b.xf = _sd(t, -14.58, -7.0, -19.28, -7.0); _wand(b, 0, 4.7, 0, 3.3, [[1.4, 1.5, .8, 1.15, true], [3.3, 1.5, .8, 1.15, true]], BEI)
	b.xf = _sd(t, -14.58, -9.37, -14.58, -7.0); _wand(b, 0, 2.37, 0, 3.3, [], BEI); b.xf = _sd(t, -8.5, -9.37, -14.58, -9.37); _wand(b, 0, 6.08, 0, 3.3, [[1.6, 1.6, .8, 1.0, false], [4.3, 1.6, .8, 1.0, false]], BEI); b.xf = _sd(t, -8.5, -3.5, -8.5, -9.37); _wand(b, 0, 5.87, 0, 3.3, [], BEI); b.xf = t
	_bx(d, -19.34, -14.6, -.4, 1.1, -7.06, -6.96, SOCK, "stone"); _bx(d, -19.34, -19.24, -.4, 1.1, -7.06, -3.7, SOCK, "stone"); _walm(b, -19.75, -8.05, -7.45, -1.9, 3.42, 3.5, -14.0, -14.0, -2.2, DACH, DACH.lightened(.1), GEW); _walm(b, -15.0, -8.05, -9.85, -4.0, 3.41, 2.5, -11.5, -11.5, -5.0, DACH, DACH.lightened(.1), GEW)
	_add(n, b, 900); _add(n, d, 320, false)
	var l := Sites.sign_(n, Vector3.ZERO, "BAHNHOF  MERKURWALD", .40, WEI, 0, false, 500); l.transform = _sd(t, -20.85, -3.7, -20.85, 3.6) * Transform3D(Basis(), Vector3(3.65, 5.42, .02)); l.visibility_range_end = 160
	_talhalle(n, t)
## Halle innen: Boden, Glaswand, Stufen beiderseits des Wagens
static func _talhalle(n: Node3D, t: Transform3D) -> void:
	var b := MB.new(); var g := MB.new(); var r := MB.new(); b.xf = t; g.xf = t; r.xf = t
	_bx(b, -22.3, -20.8, -.4, -.04, -4.2, 4.2, Color(.66, .64, .60), "stone"); _bx(b, -20.85, -5.0, -.4, .0, -3.6, 3.6, Color(.55, .36, .28), "tile"); _bx(b, -20.4, -8.4, 5.1, 5.25, -3.4, 3.4, Color(.86, .82, .72), "plaster")
	for x: float in [-19.0, -16.0, -13.0, -10.0]: _bx(b, x - .12, x + .12, 4.85, 5.1, -3.35, 3.35, Color(.36, .25, .17), "wood")
	var sx := -8.0; var k := 23
	for s: float in [-1.0, 1.0]:
		for i in k:
			var x := sx + i * .6; var y := maxf(.03, st(x + .3) - TY); _bx(b, x, x + .6, y - .5 if x < 2.0 else y - .12, y, minf(s * 1.36, s * 3.32), maxf(s * 1.36, s * 3.32), Color(.62, .59, .55) if x < 2.0 else Color(.45, .47, .48), "stone" if x < 2.0 else "metal")
		var z0 := minf(s * 1.34, s * 3.34); var z1 := maxf(s * 1.34, s * 3.34); r.quad(Vector3(sx - .3, 0, z1), Vector3(5.8, st(5.8) - TY, z1), Vector3(5.8, st(5.8) - TY, z0), Vector3(sx - .3, 0, z0), DUN)
		for i in 7:
			var x := 2.3 + i * .58; var y := st(x) - TY; g.rod(Vector3(x, y, s * 3.28), Vector3(x, y + 1.0, s * 3.28), .022, VERZ, 5, "metal")
			if i < 6: g.rod(Vector3(x, y + 1.0, s * 3.28), Vector3(x + .58, st(x + .58) - TY + 1.0, s * 3.28), .025, VERZ, 5, "metal")
		g.rod(Vector3(5.75, st(5.8) - TY + 1.0, s * 1.4), Vector3(5.75, st(5.8) - TY + 1.0, s * 3.28), .025, VERZ, 5, "metal"); g.rod(Vector3(5.75, st(5.8) - TY + .5, s * 1.4), Vector3(5.75, st(5.8) - TY + .5, s * 3.28), .02, VERZ, 5, "metal")
		# Glaswand mit offener Tuer
		for z: float in [1.30, 2.75, 3.25]: _bx(g, -8.45, -8.35, 0, 3.0, s * z - .05, s * z + .05, DUN)
		_bx(g, -8.45, -8.35, 2.3, 2.42, minf(s * 1.3, s * 3.3), maxf(s * 1.3, s * 3.3), DUN); _bx(g, -8.42, -8.40, 2.42, 3.0, minf(s * 1.3, s * 3.3), maxf(s * 1.3, s * 3.3), Color(.7, .8, .8), "glass"); _bx(g, -8.35, -7.1, .05, 2.25, s * 2.72 - .02, s * 2.72 + .02, Color(.7, .8, .8), "glass")
		_bx(b, -15.0 - s * 1.2, -13.0 - s * 1.2, .42, .48, s * 3.0 - .2, s * 3.0 + .2, HOLZ, "wood"); _bx(b, -14.8 - s * 1.2, -14.7 - s * 1.2, 0, .42, s * 3.0 - .17, s * 3.0 + .17, DUN); _bx(b, -13.3 - s * 1.2, -13.2 - s * 1.2, 0, .42, s * 3.0 - .17, s * 3.0 + .17, DUN)
	_bx(g, -8.45, -8.35, .0, .12, -1.3, 1.3, DUN); _bx(g, -8.45, -8.35, 2.95, 3.07, -3.3, 3.3, DUN); _bx(g, -8.42, -8.40, .12, 2.95, -1.3, 1.3, Color(.7, .8, .8), "glass"); _bx(g, -8.45, -8.35, 1.05, 1.11, -1.3, 1.3, DUN)
	# Fahrkartenautomat, Aushang, Prellbock
	_bx(b, -12.2, -11.4, 0, 1.75, 2.75, 3.25, Color(.55, .10, .12), "paint"); _bx(g, -12.05, -11.75, 1.1, 1.45, 2.73, 2.75, Color(.45, .65, .85), "emit"); _bx(b, -18.6, -17.2, 1.1, 2.1, -3.35, -3.28, WEI); _bx(b, -18.65, -17.15, 1.05, 2.15, -3.36, -3.30, DUN)
	_bx(b, -6.2, -5.9, 0, .75, -1.0, 1.0, Color(.30, .31, .33), "metal"); _bx(b, -5.9, -5.75, .4, .7, -.75, -.45, DUN, "rubber"); _bx(b, -5.9, -5.75, .4, .7, .45, .75, DUN, "rubber")
	_add(n, b, 160); _add(n, g, 120, true, false); n.add_child(MB.body(r.mesh()))
	for x: float in [-17.5, -12.0, -5.5]: Sites.lamp(n, t * Vector3(x, 4.4, 0), 1.3, 9.0, Color(1, .88, .68))
	_tafel(n, t * Transform3D(Basis(Vector3.UP, -PI / 2), Vector3(-8.52, 2.68, 0)), "TALSTATION")
	Sites.act(n, t * Vector3(-11.8, 1.1, 2.7), Vector3(1.0, 1.6, .8), "Fahrplan der Merkur-Bergbahn", func(): _auskunft())
static func _auskunft() -> void:
	var z := lage(jetzt()); var r: float = z[3]
	G.toast.emit("Die Bahn steht, Abfahrt in %d Sekunden. Einsteigen mit E am Wagen." % int(r) if z[2] else "Nächste Abfahrt in %d:%02d. Es fährt immer ein Wagen hinauf und einer herunter." % [int(r) / 60, int(r) % 60])
## Abfahrtsanzeige, der Text kommt vom Bahn-Knoten
static func _tafel(n: Node3D, t: Transform3D, s: String) -> void:
	var b := MB.new(); b.xf = t; b.box(Vector3(0, 0, -.03), Vector3(2.3, .56, .06), DUN); _add(n, b, 90, false); var l := Sites.sign_(n, Vector3.ZERO, s, .13, Color(1, .72, .2)); l.transform = t * Transform3D(Basis(), Vector3(0, .13, .01)); l.visibility_range_end = 60
	var a := Sites.sign_(n, Vector3.ZERO, "", .15, Color(1, .72, .2)); a.transform = t * Transform3D(Basis(), Vector3(0, -.12, .01)); a.visibility_range_end = 60; tafeln.append(a)
## Vorplatz: altes Antriebsrad, Merkurbrunnen, roter Schuppen, Gittermast, Laterne, Fahnen
static func _talplatz(n: Node3D) -> void:
	var t := _tt(); var b := MB.new(); var rb := Color(.40, .17, .12); var hy := G.world.height(1936.5, -329.7); var rad := Basis(Vector3.UP, -.55) * Basis(Vector3.RIGHT, PI / 2); b.xf = Transform3D(rad, Vector3(1936.5, hy + 2.12, -329.7))
	b.lathe(Vector3.ZERO, [Vector2(1.66, -.10), Vector2(1.95, -.10), Vector2(1.95, .10), Vector2(1.66, .10), Vector2(1.66, -.10)], rb, 48); b.lathe(Vector3.ZERO, [Vector2(0, -.26), Vector2(.30, -.26), Vector2(.30, .26), Vector2(0, .26)], rb.darkened(.1), 20); b.lathe(Vector3.ZERO, [Vector2(0, -.34), Vector2(.12, -.34), Vector2(.12, .34), Vector2(0, .34)], DUN, 12)
	var o := b.xf
	for i in 72:
		b.xf = o * Transform3D(Basis(Vector3.UP, TAU * i / 72.0), Vector3.ZERO); b.box(Vector3(1.99, 0, 0), Vector3(.10, .18, .085), rb.darkened(.12), "std", "l")
		if i % 9 == 0: b.box(Vector3(.98, .07, .055), Vector3(1.40, .035, .05), rb); b.box(Vector3(.98, -.07, .055), Vector3(1.40, .035, .05), rb); b.box(Vector3(.98, 0, -.03), Vector3(1.40, .15, .03), rb.lightened(.05))
	b.xf = Transform3D(Basis(Vector3.UP, -.55), Vector3(1936.5, hy, -329.7)); b.box(Vector3(0, .05, 0), Vector3(1.6, .34, .8), Color(.6, .58, .54), "stone"); b.cyl(Vector3(-2.7, 0, 0), .10, 1.7, rb, 10); b.lathe(Vector3(-2.7, 1.45, -.2), [Vector2(0, 0), Vector2(.26, 0), Vector2(.26, .4), Vector2(0, .4)], rb, 14, "std", Basis(Vector3.RIGHT, PI / 2))
	# Brunnenwand (halbrund) hinter dem Becken
	var w := Color(.72, .69, .63); b.xf = Transform3D(Basis(Vector3(0, 0, 1), Vector3.UP, Vector3(-1, 0, 0)), Vector3(1958.75, 286.9, -348.9)); b.box(Vector3(0, -.1, -.3), Vector3(4.0, 1.0, .6), w, "stone")
	for i in 14:
		var a := PI - PI * i / 14.0; var e := PI - PI * (i + 1) / 14.0; var p := Vector3(cos(a), sin(a), 0); var q := Vector3(cos(e), sin(e), 0); var c := Vector3(0, .4, 0); var z := Vector3(0, 0, -.6)
		b.tri(c + Vector3(0, 0, -.12), c + q * 1.55 + Vector3(0, 0, -.12), c + p * 1.55 + Vector3(0, 0, -.12), w.lightened(.1), "plaster"); b.quad(c + p * 1.55, c + q * 1.55, c + q * 1.95, c + p * 1.95, w, "stone"); b.quad(c + p * 1.95, c + q * 1.95, c + q * 1.95 + z, c + p * 1.95 + z, w.lightened(.05), "stone"); b.quad(c + q * 1.55, c + p * 1.55, c + p * 1.55 + Vector3(0, 0, -.12), c + q * 1.55 + Vector3(0, 0, -.12), w, "stone")
	for i in 5:
		var a := PI * (i + 1) / 6.0; b.rod(Vector3(cos(a) * .35, .4 + sin(a) * .35, -.1), Vector3(cos(a) * 1.5, .4 + sin(a) * 1.5, -.1), .02, w.darkened(.15), 4)
	b.ball(Vector3(0, .95, -.05), .20, w.lightened(.1), 10); b.rod(Vector3(0, .72, 0), Vector3(0, .68, .28), .025, Color(.45, .35, .2), 6, "metal")
	for x: float in [-3.4, 3.4]: b.box(Vector3(x, .2, .1), Vector3(2.6, 1.0, .5), w, "stone"); b.box(Vector3(x, .73, .1), Vector3(2.7, .10, .6), w.lightened(.08), "stone"); b.ball(Vector3(x * .72, .98, .1), .22, w, 10)
	# Laterne mit Kandelaber
	for q: Array in [[1949.5, -338.6], [1936.6, -352.4]]:
		var x: float = q[0]; var z: float = q[1]; b.xf = Transform3D(Basis(), Vector3(x, G.world.height(x, z), z)); b.lathe(Vector3.ZERO, [Vector2(.20, 0), Vector2(.20, .25), Vector2(.13, .35), Vector2(.12, .8), Vector2(.06, .95), Vector2(.045, 3.0), Vector2(.09, 3.05), Vector2(.05, 3.15)], EIS, 12); b.lathe(Vector3(0, 3.15, 0), [Vector2(.10, 0), Vector2(.19, .48), Vector2(.0, .48)], Color(1, .9, .7), 6, "emit"); b.lathe(Vector3(0, 3.63, 0), [Vector2(.23, 0), Vector2(.08, .2), Vector2(.03, .34), Vector2(0, .36)], EIS, 6); Sites.lamp(n, Vector3(x, G.world.height(x, z) + 3.4, z), 1.2, 12.0, Color(1, .88, .66))
	# Fahnenmasten
	for i in 3:
		var x := 1940.4 + i * 1.7; var z := -327.0 - i * .9; b.xf = Transform3D(Basis(Vector3.UP, .4), Vector3(x, G.world.height(x, z), z)); b.cyl(Vector3.ZERO, .05, 7.2, WEI, 7, "std", .03); var c: Color = [Color(.70, .12, .45), Color(.20, .48, .22), Color(.93, .78, .18)][i]
		for j in 6: b.quad(Vector3(.05 + sin(j * .9) * .03, 3.4 + j * .6, sin(j * .9) * .06), Vector3(1.15, 3.4 + j * .6, sin(j * .9 + 1.0) * .12), Vector3(1.15, 4.0 + j * .6, sin(j * .9 + 1.9) * .12), Vector3(.05 + sin(j * .9 + .9) * .03, 4.0 + j * .6, sin(j * .9 + .9) * .06), WEI if j == 2 or j == 3 else c, "two")
	# roter Holzschuppen suedlich des Gleises
	b.xf = t; var sy := gl(8.0).y - TY + .1; var rot := Color(.40, .13, .10); _bx(b, 4.0, 12.1, sy - 2.5, sy, 4.2, 11.3, FELS, "stone"); _bx(b, 4.05, 12.05, sy, sy + 2.9, 4.25, 11.25, rot, "wood"); _fq(b, 5.2, sy + .05, 6.6, sy + 2.2, 11.27, rot.darkened(.3), "wood")
	for x: float in [4.1, 6.7, 9.4, 12.0]: _bx(b, x - .07, x + .07, sy, sy + 2.9, 4.18, 4.26, rot.darkened(.35)); _bx(b, x - .07, x + .07, sy, sy + 2.9, 11.24, 11.32, rot.darkened(.35))
	b.tri(Vector3(4.05, sy + 2.9, 4.25), Vector3(4.05, sy + 2.9, 11.25), Vector3(4.05, sy + 5.0, 7.75), rot, "wood"); b.tri(Vector3(12.05, sy + 2.9, 11.25), Vector3(12.05, sy + 2.9, 4.25), Vector3(12.05, sy + 5.0, 7.75), rot, "wood")
	b.quad(Vector3(3.4, sy + 2.6, 11.85), Vector3(12.7, sy + 2.6, 11.85), Vector3(12.7, sy + 5.1, 7.75), Vector3(3.4, sy + 5.1, 7.75), DACH, "bahn_dach"); b.quad(Vector3(12.7, sy + 2.6, 3.65), Vector3(3.4, sy + 2.6, 3.65), Vector3(3.4, sy + 5.1, 7.75), Vector3(12.7, sy + 5.1, 7.75), DACH, "bahn_dach")
	for s: float in [-1.0, 1.0]: b.quad(Vector3(3.4, sy + 2.5, 7.75 + s * 4.1), Vector3(12.7, sy + 2.5, 7.75 + s * 4.1), Vector3(12.7, sy + 5.0, 7.75), Vector3(3.4, sy + 5.0, 7.75), rot.darkened(.4), "two")
	# Gittermast links vom Gleis
	var gx := 7.5; var gz := -3.9; var gy := gl(7.5).y - TY
	for x: float in [-.45, .45]:
		for z: float in [-.45, .45]: _bx(b, gx + x - .035, gx + x + .035, gy - 1.0, gy + 7.0, gz + z - .035, gz + z + .035, VERZ, "zinc", "td")
	for i in 7:
		for z: float in [-.45, .45]: b.rod(Vector3(gx - .45, gy + i, gz + z), Vector3(gx + .45, gy + i + 1.0, gz + z), .02, VERZ, 4, "zinc"); b.rod(Vector3(gx + z, gy + i, gz + .45), Vector3(gx + z, gy + i + 1.0, gz - .45), .02, VERZ, 4, "zinc")
	_bx(b, gx - .7, gx + .7, gy + 7.0, gy + 7.08, gz - .7, gz + .7, VERZ, "zinc"); _add(n, b, 420)
