class_name OrtMerkur
## Merkurstrasse 6, Ecke Feuerhausstrasse: nach freiem Foto (Gerd Eichmann, CC BY 4.0, siehe CREDITS.md), Eingang an der Seite, Treppenhaus und Wohnung im 1. Stock
const Y := 162.86
const C := Vector2(241.76, 37.62)
const B1 := Vector2(241.965, 23.81)
const B2 := Vector2(239.744, 21.96)
const A := Vector2(232.79, 23.35)
const W1 := Vector2(232.77, 28.74)
const W2 := Vector2(234.92, 29.03)
const W3 := Vector2(234.79, 33.89)
const W4 := Vector2(232.82, 33.79)
const D := Vector2(233.47, 41.18)
const E0 := .36
const F1 := 4.0
const F2 := 7.2
const TR := 10.55
const T := .32
const ROSA := Color(.88, .66, .57)
const SA := Color(.80, .70, .54)
const BR := Color(.66, .53, .41)
const LA := Color(.80, .85, .78)
const SF := Color(.13, .125, .13)
const ZI := Color(.20, .21, .23)
const EI := Color(.05, .05, .055)
static func build(S: Sites, n: Node3D, s: Dictionary) -> void:
	var w := Node3D.new(); w.transform = Sites.frame(s).affine_inverse() * Transform3D(Basis(), Vector3(0, Y, 0)); n.add_child(w); var o := Transform3D()
	var b := MB.new(); _aussen(b, o); var m := Sites.fin(w, b, true); m.visibility_range_end = 1400.0
	b = MB.new(); _innen(b, o, w); m = Sites.fin(w, b, true); m.visibility_range_end = 60.0
	b = MB.new(); _moebel(b, w); m = Sites.fin(w, b, true); m.visibility_range_end = 45.0
	# Treppe: sichtbare Stufen ohne Stoss, darunter glatte Rampen
	b = MB.new(); _treppe(b); m = Sites.fin(w, b, false); m.visibility_range_end = 60.0
	b = MB.new(); b.quad(Vector3(236.45, 2.18, 32.3), Vector3(239.45, E0, 32.3), Vector3(239.45, E0, 30.7), Vector3(236.45, 2.18, 30.7), SA); b.quad(Vector3(236.45, 2.18, 30.5), Vector3(239.45, F1, 30.5), Vector3(239.45, F1, 28.9), Vector3(236.45, 2.18, 28.9), SA); b.quad(Vector3(241.7, E0, 31.5), Vector3(242.6, 0, 31.5), Vector3(242.6, 0, 29.9), Vector3(241.7, E0, 29.9), SA); w.add_child(MB.body(b.mesh()))
	var t := Node3D.new(); t.transform = Transform3D(Basis(Vector3.UP, PI / 2), Vector3(240.95, E0, 30.72)); w.add_child(t); S.door(t, 0, 1.1, 2.35, Color(.30, .17, .10))
	t = Node3D.new(); t.position = Vector3(240.6, F1, 28.86); w.add_child(t); S.door(t, 0, .95, 2.1, Color(.80, .78, .72))
	Sites.sign_(w, Vector3(242.0, 2.3, 31.9), "Merkurstraße", .13, Color(.36, .25, .17), PI / 2, false); Sites.sign_(w, Vector3(242.0, 2.05, 31.9), "6", .24, Color(.36, .25, .17), PI / 2, false)
	for q: float in [-.03, .03]: Sites.sign_(w, B2X(q), "FRISEUR", .14, Color(.05, .05, .05), sw(q), false)
	Sites.lamp(w, Vector3(240.4, 3.2, 30.7), 1.1, 6, Color(1, .88, .7)); Sites.lamp(w, Vector3(238, 6.4, 30.7), 1.1, 7, Color(1, .88, .7)); Sites.probe(w, Vector3(237.4, 5.4, 25.6), Vector3(9.4, 3.1, 7.2)); Sites.probe(w, Vector3(238.4, 3.6, 30.6), Vector3(7.2, 7.2, 3.8))
	var nb := func(p: Vector3, z: Vector3, tx: String, f: Callable) -> void: Sites.act(w, p, z, tx, f)
	nb.call(Vector3(234.3, F1 + .5, 24.55), Vector3(1.7, .8, 2.2), "Schlafen und speichern", func(): Story.sleep()); nb.call(Vector3(236.9, F1 + 1, 24.0), Vector3(.7, 2, 1.4), "Kleiderschrank", func(): Story.wardrobe()); nb.call(Vector3(237.75, F1 + .9, 25.0), Vector3(.7, 1.8, .7), "Kühlschrank", func(): G.ui.inventory()); nb.call(Vector3(235.0, F1 + 1.5, 28.6), Vector3(.9, 1, .3), "Spiegel (Aussehen ändern)", func(): Story.mirror()); nb.call(Vector3(239.1, F1 + 1.4, 28.6), Vector3(.7, .7, .3), "Wohnung einrichten", func(): Wohnen.menu("home"))
	nb.call(Vector3(241.35, F1 + .9, 27.95), Vector3(.5, .9, 1.2), "Fernsehen", func(): G.toast.emit(Story.tv())); nb.call(Vector3(240.7, E0 + 1.3, 32.15), Vector3(1.2, .9, .4), "Briefkasten", func(): G.toast.emit(["Nur Werbung.", "Post vom Vermieter: Die Miete ist überwiesen, alles gut.", "Ein Flyer: Stahlwerk Baden-Baden, Probetraining kostenlos."].pick_random()))
static func sw(q: float) -> float: var x := (A - B2).normalized(); return atan2(x.x, x.y) + (0.0 if q > 0 else PI)
static func B2X(q: float) -> Vector3: var x := (A - B2).normalized(); var z := Vector2(-x.y, x.x); var p := B2 + x * (2.05 + q) + z * .58; return Vector3(p.x, 2.8, p.y)
static func achse(i: int) -> float: return 1.38 + 2.762 * i
static func nord(i: int) -> float: return 1.2 + 2.36 * i
# ---- Fassade
static func _fen(b: MB, x: float, w: float, y0: float, y1: float, bogen: bool, laden: bool, echt: bool, t := .2, um := SA) -> void:
	var hw := w * .5; var fr := Color(.92, .91, .88); var z := -t + .06; var my := (y0 + y1) * .5; var h := y1 - y0
	for s: float in [-1.0, 1.0]:
		b.box(Vector3(x + s * (hw + .09), my, .035), Vector3(.18, h, .07), um, "plaster", "b"); b.box(Vector3(x + s * (hw - .035), my, z), Vector3(.07, h, .07), fr); b.box(Vector3(x + s * .03, my, z + .005), Vector3(.055, h, .07), fr)
		if not echt: b.quad(Vector3(x + s * hw, y0, 0), Vector3(x + s * hw, y0, z), Vector3(x + s * hw, y1, z), Vector3(x + s * hw, y1, 0), um, "plaster"); b.quad(Vector3(x + s * hw, y0, z), Vector3(x + s * hw, y0, 0), Vector3(x + s * hw, y1, 0), Vector3(x + s * hw, y1, z), um, "plaster")
		if laden: # Klappladen, offen an der Wand
			var c := x + s * (hw + .20 + hw * .5); b.box(Vector3(c, my, .075), Vector3(hw, h, .04), LA); for q: float in [y0 + .06, my, y1 - .06]: b.box(Vector3(c, q, .10), Vector3(hw, .10, .03), LA)
			for q: float in [-1.0, 1.0]: b.box(Vector3(c + q * (hw * .5 - .04), my, .10), Vector3(.07, h, .03), LA)
			for k in int(h / .085): b.box(Vector3(c, y0 + .05 + k * .085, .10), Vector3(hw - .12, .035, .022), LA.darkened(.12))
	for q: float in [y0 + .035, y1 - .035, y0 + h * .68]: b.box(Vector3(x, q, z), Vector3(w, .07, .07), fr)
	if echt: b.box(Vector3(x, my, z), Vector3(w, h, .012), Color(.78, .87, .88), "glass")
	else:
		b.quad(Vector3(x - hw, y0, z), Vector3(x + hw, y0, z), Vector3(x + hw, y1, z), Vector3(x - hw, y1, z), Color(.05, .06, .075), "dglass"); b.quad(Vector3(x - hw, y1, z), Vector3(x + hw, y1, z), Vector3(x + hw, y1, 0), Vector3(x - hw, y1, 0), um.darkened(.2), "plaster")
	b.box(Vector3(x, y0 - .07, .10), Vector3(w + .5, .13, .26), um, "plaster", "b")
	if bogen:
		for k in 6:
			var a0 := -1.0 + k / 3.0; var a1 := a0 + 1 / 3.0; var g0 := .20 * (1 - a0 * a0); var g1 := .20 * (1 - a1 * a1); b.quad(Vector3(x + a0 * (hw + .18), y1 - .03, .071), Vector3(x + a1 * (hw + .18), y1 - .03, .071), Vector3(x + a1 * (hw + .18), y1 + .14 + g1, .071), Vector3(x + a0 * (hw + .18), y1 + .14 + g0, .071), um, "plaster")
			b.quad(Vector3(x + a0 * (hw + .18), y1 + .14 + g0, .071), Vector3(x + a1 * (hw + .18), y1 + .14 + g1, .071), Vector3(x + a1 * (hw + .18), y1 + .14 + g1, 0), Vector3(x + a0 * (hw + .18), y1 + .14 + g0, 0), um)
	else: b.box(Vector3(x, y1 + .08, .04), Vector3(w + .36, .16, .08), um, "plaster", "b")
static func _band(b: MB, L: float, y: float, h: float, d: float, c := SA) -> void: b.box(Vector3(L * .5, y, d * .5), Vector3(L + d * 1.2, h, d), c, "plaster", "b")
static func _aussen(b: MB, o: Transform3D) -> void:
	for f in [[C, B1, 0], [B1, B2, 1], [B2, A, 2]]:
		var L = Wohnen.eb(b, o, f[0], f[1]); var k: int = f[2]; var ax := []
		if k == 0: for i in 5: ax.append(achse(i))
		elif k == 1: ax = [L * .5]
		else: for i in 3: ax.append(nord(i))
		var h0 := []; var h1 := []; var h2 := []; var wf := 1.05
		for i in ax.size():
			var x: float = ax[i]; var q := [x - .5, x + .5, 1.35, 3.15]
			if k == 0: q = [[x - .55, x + .55, .3, 3.1], q, [x - .68, x + .68, E0, 3.1], q, [x - .85, x + .75, .72, 3.2]][i]
			elif k == 1: q = [x - .6, x + .6, .5, 3.2]
			elif i == 0: q = [x - .62, x + .72, .72, 3.2]
			h0.append(q); h1.append([x - (.56 if k == 1 else wf * .5), x + (.56 if k == 1 else wf * .5), F1 + (.06 if k == 1 else .82), F1 + 2.62]); h2.append([x - (.56 if k == 1 else wf * .5), x + (.56 if k == 1 else wf * .5), F2 + (.1 if k == 1 else .78), F2 + 2.55])
		Furn.wall(b, 0, L, .55, F1 - .12, 0, 1, h0, BR, "plaster"); Furn.wall(b, 0, L, F1 - .12, F2 - .1, 0, 1, h1, ROSA, "plaster"); Furn.wall(b, 0, L, F2 - .1, TR, 0, 1, h2, ROSA, "plaster")
		var so := h0.map(func(q): return [q[0], q[1], q[2], q[3]]); Furn.wall(b, 0, L, -1.2, .55, .09, 1, so.filter(func(q): return q[2] < .55), Color(.42, .27, .21), "stone"); b.quad(Vector3(0, .55, .09), Vector3(L, .55, .09), Vector3(L, .60, 0), Vector3(0, .60, 0), Color(.45, .30, .23), "stone")
		for j in 7: # Quaderfugen
			var y := .98 + j * .43; var xs := [0.0]; for q in h0: if y > q[2] - .12 and y < q[3] + .2: xs.append(q[0] - .2); xs.append(q[1] + .2)
			xs.append(L); for i in xs.size() / 2: b.box(Vector3((xs[i * 2] + xs[i * 2 + 1]) * .5, y, .005), Vector3(xs[i * 2 + 1] - xs[i * 2], .045, .02), BR.darkened(.45), "std", "b")
		_band(b, L, F1 - .22, .26, .13); _band(b, L, F1 - .06, .10, .20); _band(b, L, F2 - .22, .20, .10); _band(b, L, F2 - .10, .07, .15)
		_band(b, L, TR - .72, .12, .08); b.box(Vector3(L * .5, TR - .42, .012), Vector3(L - .3, .03, .02), Color(.93, .88, .80)); b.box(Vector3(L * .5, TR - .62, .012), Vector3(L - .3, .03, .02), Color(.93, .88, .80))
		for x: float in ax: b.torus(Vector3(x, TR - .52, .02), .11, .022, Color(.93, .88, .80), 18, "std", Basis(Vector3.RIGHT, PI / 2))
		_band(b, L, TR - .26, .14, .16); var nd := int(L / .42); for i in nd: b.box(Vector3(L * (i + .5) / nd, TR - .12, .24), Vector3(.18, .18, .34), SA, "plaster", "b")
		_band(b, L, TR + .03, .14, .46); _band(b, L, TR + .15, .10, .54); b.box(Vector3(L * .5, TR + .24, .50), Vector3(L + .6, .10, .12), ZI, "zinc")
		for i in ax.size():
			var x: float = ax[i]; var q: Array = h0[i]; var ff := i > 2 and k == 0 or k > 0 or k == 0 and i == 2
			_fen(b, x, h1[i][1] - h1[i][0], h1[i][2], h1[i][3], false, true, ff, T if ff else .2); _fen(b, x, h2[i][1] - h2[i][0], h2[i][2], h2[i][3], true, k != 1, false)
			if k != 1:
				for u: float in [-.42, .42]: b.box(Vector3(x + u, F1 + .60, .12), Vector3(.12, .22, .18), SA, "plaster", "b")
				b.box(Vector3(x, F1 + 2.86, .02), Vector3(1.2, .24, .05), SA.lightened(.08), "plaster", "b")
			if k == 0 and i == 2: _nische(b, x)
			elif k == 0 and i == 0 or k == 1: # Holztuer mit Glas
				var lx := x; var y0: float = q[2]; b.box(Vector3(lx, (y0 + q[3]) * .5, -.16), Vector3(q[1] - q[0], q[3] - y0, .06), Color(.86, .85, .78)); b.box(Vector3(lx, y0 + 1.65, -.125), Vector3(.78, 1.0, .02), Color(.05, .06, .07), "dglass"); b.box(Vector3(lx, y0 + .62, -.12), Vector3(.8, .72, .03), Color(.80, .79, .72)); b.box(Vector3(lx, q[3] - .3, -.125), Vector3(.95, .4, .02), Color(.05, .06, .07), "dglass"); b.rod(Vector3(lx + .43, y0 + .9, -.08), Vector3(lx + .43, y0 + 1.25, -.08), .015, Furn.CH, 6, "chrome"); _lb(b, q)
				for u in 3: b.box(Vector3(lx, y0 - .09 - u * .17, .16 + u * .27), Vector3(1.5, .17, .34), Color(.40, .33, .28), "stone")
			elif q[2] < 1: # Schaufenster
				b.box(Vector3(x, (q[2] + q[3]) * .5, -.14), Vector3(q[1] - q[0] + .1, q[3] - q[2], .02), Color(.05, .06, .07), "dglass"); _lb(b, q)
				for u: float in [q[0] + .03, q[1] - .03]: b.box(Vector3(u, (q[2] + q[3]) * .5, -.11), Vector3(.06, q[3] - q[2], .06), Color(.88, .87, .84)); b.box(Vector3((q[0] + q[1]) * .5, q[2] + .03 if u < x else q[3] - .03, -.11), Vector3(q[1] - q[0], .06, .06), Color(.88, .87, .84))
			else: _fen(b, x, 1.0, q[2], q[3], false, false, false, .2, BR.lightened(.08))
			if q[2] > .6: b.box(Vector3(x, .22, .10), Vector3(.7, .32, .03), Color(.06, .05, .05)); for u in 6: b.box(Vector3(x - .3 + u * .12, .22, .12), Vector3(.015, .32, .015), EI, "metal")
			# Gaube in Zink
			var gy := TR + .55; b.box(Vector3(x, gy + .92, -.25), Vector3(1.26, 1.95, 1.0), ZI, "zinc", "b"); b.box(Vector3(x, gy + 1.98, -.16), Vector3(1.55, .13, 1.35), ZI.darkened(.15), "zinc"); b.box(Vector3(x, gy + .92, .26), Vector3(.86, 1.55, .02), Color(.05, .06, .075), "dglass")
			for u: float in [-.43, .43]: b.box(Vector3(x + u, gy + .92, .28), Vector3(.08, 1.6, .05), Color(.93, .92, .90)); b.box(Vector3(x, gy + .92 + u * 1.8, .28), Vector3(.94, .08, .05), Color(.93, .92, .90))
		if k == 1: for y: float in [F1 - .02, F2 + .02]: _balkon(b, L * .5, y)
		if k == 0: b.rod(Vector3(L - .12, .3, .14), Vector3(L - .12, TR - .1, .14), .055, ROSA.darkened(.1), 10, "metal"); b.rod(Vector3(L - .12, TR - .1, .14), Vector3(L - .12, TR + .2, .46), .055, ROSA.darkened(.1), 10, "metal")
		if k == 2: # Ausleger des Friseurs
			b.rod(Vector3(2.05, 3.2, .02), Vector3(2.05, 3.2, 1.05), .02, EI, 6, "metal"); b.box(Vector3(2.05, 2.8, .58), Vector3(.05, .62, .85), Color(.04, .04, .045)); b.box(Vector3(2.05, 2.8, .58), Vector3(.056, .54, .77), Color(.80, .72, .48), "std", "")
	# Rueckseiten
	for f in [[A, W1], [W1, W2], [W2, W3], [W3, W4], [W4, D], [D, C]]:
		var L = Wohnen.eb(b, o, f[0], f[1]); Furn.wall(b, 0, L, -1.5, TR + .2, 0, 1, [], ROSA.darkened(.06), "plaster")
		if L > 7.5: for x: float in [2.2, 5.8]: for y: float in [1.3, F1 + .85, F2 + .8]: _fen(b, x, 1.0, y, y + 1.7, false, false, false, -.03)
	b.xf = o; _dach(b)
static func _lb(b: MB, q: Array) -> void:
	# Laibung
	var d := Vector3(0, 0, -.2); var P := [Vector3(q[0], q[2], 0), Vector3(q[1], q[2], 0), Vector3(q[1], q[3], 0), Vector3(q[0], q[3], 0)]; var c := BR.lightened(.06)
	b.quad(P[0], P[0] + d, P[3] + d, P[3], c, "plaster"); b.quad(P[1] + d, P[1], P[2], P[2] + d, c, "plaster"); b.quad(P[3] + d, P[2] + d, P[2], P[3], c, "plaster"); b.quad(P[0], P[1], P[1] + d, P[0] + d, c, "stone")
	b.box(Vector3((q[0] + q[1]) * .5, q[3] + .1, .03), Vector3(q[1] - q[0] + .4, .2, .07), c, "plaster", "b"); for u: float in [q[0] - .1, q[1] + .1]: b.box(Vector3(u, (q[2] + q[3]) * .5, .03), Vector3(.2, q[3] - q[2], .07), c, "plaster", "b")
static func _nische(b: MB, x: float) -> void:
	# tiefer Hauseingang mit Briefkaesten, wie auf dem Foto
	var a := x - .68; var e := x + .68; var d := -1.0; var c := BR.lightened(.05)
	b.quad(Vector3(a, E0, 0), Vector3(a, E0, d), Vector3(a, 3.1, d), Vector3(a, 3.1, 0), c, "plaster"); b.quad(Vector3(e, E0, d), Vector3(e, E0, 0), Vector3(e, 3.1, 0), Vector3(e, 3.1, d), c, "plaster"); b.quad(Vector3(a, 3.1, d), Vector3(e, 3.1, d), Vector3(e, 3.1, 0), Vector3(a, 3.1, 0), c, "plaster")
	b.box(Vector3(x, E0 - .4, -.5), Vector3(1.36, .8, 1.04), Color(.46, .38, .32), "stone"); b.box(Vector3(x, E0 - .37, .24), Vector3(1.7, .4, .48), Color(.46, .38, .32), "stone"); b.box(Vector3(x, 3.2, .03), Vector3(1.76, .2, .07), c, "plaster", "b"); for u: float in [a - .1, e + .1]: b.box(Vector3(u, 1.75, .03), Vector3(.2, 2.7, .07), c, "plaster", "b")
	Furn.wall(b, a, e, E0, 3.1, d, 1, [[x - .56, x + .56, E0, E0 + 2.38]], Color(.80, .74, .62), "plaster")
	for i in 2: for j in 3: b.box(Vector3(a + .07, 1.35 + j * .19, -.30 - i * .38), Vector3(.13, .17, .35), Color(.62, .63, .64), "metal"); b.box(Vector3(a + .14, 1.39 + j * .19, -.30 - i * .38), Vector3(.01, .02, .24), Color(.1, .1, .1))
	b.box(Vector3(e - .02, 1.75, -.35), Vector3(.03, .34, .16), Color(.7, .7, .7), "metal"); for j in 5: b.box(Vector3(e - .04, 1.63 + j * .06, -.35), Vector3(.02, .025, .06), Color(.9, .9, .85))
static func _balkon(b: MB, x: float, y: float) -> void:
	var w := 2.1; b.box(Vector3(x, y - .09, .42), Vector3(w + .2, .17, .92), SA, "plaster", "b"); b.box(Vector3(x, y - .21, .36), Vector3(w, .09, .76), SA, "plaster", "b"); for s: float in [-1.0, 1.0]: b.box(Vector3(x + s * .78, y - .48, .16), Vector3(.22, .50, .30), SA, "plaster", "b"); b.box(Vector3(x + s * .78, y - .34, .42), Vector3(.22, .22, .32), SA, "plaster", "b"); b.rod(Vector3(x + s * .78 - .11, y - .62, .24), Vector3(x + s * .78 + .11, y - .62, .24), .09, SA, 10)
	var pr := [Vector2(.0, .02), Vector2(.13, .16), Vector2(.17, .34), Vector2(.10, .56), Vector2(.02, .78), Vector2(.0, .98)]; var hw := w * .5; var z1 := .80
	var pt := func(u: float, k: int) -> Vector3: # u laeuft um das U
		var g: float = pr[k].x; var h: float = y + pr[k].y; var l := z1 * 2 + w
		if u * l < z1: return Vector3(x - hw - g, h, u * l)
		if u * l > z1 + w: return Vector3(x + hw + g, h, l - u * l)
		return Vector3(x + clampf(-hw + u * l - z1, -hw, hw) + g * signf(u - .5) * (1.0 if absf(u - .5) * l > hw - .05 else 0.0), h, z1 + g)
	for i in 25: for k in 5: b.rod(pt.call(i / 24.0, k), pt.call(i / 24.0, k + 1), .010, EI, 5, "metal")
	for k: int in [0, 4, 5]:
		for i in 24: b.rod(pt.call(i / 24.0, k), pt.call((i + 1) / 24.0, k), .013 if k < 5 else .022, EI, 6, "metal")
	for i in 11: var p := Vector3(x - hw + .1 + i * (w - .2) / 10.0, y + .45, z1 + .155); b.torus(p + Vector3(0, .12, 0), .065, .009, EI, 12, "metal", Basis(Vector3.RIGHT, PI / 2)); b.torus(p + Vector3(0, -.10, .01), .075, .009, EI, 12, "metal", Basis(Vector3.RIGHT, PI / 2))
static func _dach(b: MB) -> void:
	var P := [C, B1, B2, A, D]; var ins := [1.35, 1.35, 1.35, .02, 1.35]; var H := 3.75; var Q := []; var y := TR + .2; var U := []; var out := .42
	for w in 2:
		var R := []
		for i in 5:
			var p: Vector2 = P[(i + 4) % 5]; var q: Vector2 = P[i]; var r: Vector2 = P[(i + 1) % 5]; var a := (q - p).normalized(); var c := (r - q).normalized(); var na := Vector2(a.y, -a.x); var nc := Vector2(c.y, -c.x); var da: float = ins[(i + 4) % 5] if w == 1 else (-out if (i + 4) % 5 < 3 else 0.0); var dc: float = ins[i] if w == 1 else (-out if i < 3 else 0.0)
			R.append(Geometry2D.line_intersects_line(p + na * da, a, q + nc * dc, c))
		if w == 0: U = R
		else: Q = R
	for i in 5:
		var j := (i + 1) % 5; var A0 := Vector3(U[i].x, y, U[i].y); var B0 := Vector3(U[j].x, y, U[j].y); var B9 := Vector3(Q[j].x, y + H, Q[j].y); var A9 := Vector3(Q[i].x, y + H, Q[i].y); b.quad(A0, B0, B9, A9, SF, "brick"); b.rod(A9, B9, .10, ZI, 8, "zinc"); if i < 4: b.rod(B0, B9, .06, ZI, 6, "zinc")
	Wohnen.flaeche(b, Q, y + H, ZI, "zinc"); Wohnen.flaeche(b, U, y - .02, SF, "std", false); b.box(Vector3(235.6, y + H + .5, 33), Vector3(.7, 1.3, 1.5), Color(.45, .24, .18), "brick"); for i in 3: b.cyl(Vector3(235.6, y + H + 1.15, 32.5 + i * .5), .11, .35, Color(.55, .30, .2), 10)
# ---- innen
static func _tw(b: MB, a: Vector2, e: Vector2, y0: float, y1: float, holes: Array, c1: Color, c2: Color, m1 := "plaster", m2 := "plaster", t := .14) -> void:
	var L = Wohnen.eb(b, Transform3D(), a, e); Wohnen.wand(b, L, y0, y1, holes, t, c1, m1, c2, m2, Furn.WH); for h in holes: for s: float in [0.0, 1.0]: b.box(Vector3(lerpf(h[0], h[1], s), (h[2] + h[3]) * .5, -t * .5), Vector3(.06, h[3] - h[2], t + .05), Furn.WH); b.box(Vector3((h[0] + h[1]) * .5, h[3], -t * .5), Vector3(h[1] - h[0] + .06, .07, t + .05), Furn.WH)
	b.xf = Transform3D()
static func _innen(b: MB, o: Transform3D, n: Node3D) -> void:
	var wc: Color = Wohnen.WAND[Wohnen.st("home", "wand")]; var bo: Array = Wohnen.BODEN[Wohnen.st("home", "boden")]; var H := F2 - .28; var tc := Color(.84, .80, .70); var bad := Color(.82, .86, .87)
	# Innenseiten der Aussenwaende im 1. Stock
	for f in [[C, B1, 0], [B1, B2, 1], [B2, A, 2]]:
		var L = Wohnen.eb(b, o, f[0], f[1]); var k: int = f[2]; var hs := []
		if k == 0: for i in range(2, 5): hs.append(achse(i))
		elif k == 1: hs = [L * .5]
		else: for i in 3: hs.append(nord(i))
		var ho := hs.map(func(x): return [x - (.56 if k == 1 else .525), x + (.56 if k == 1 else .525), F1 + (.06 if k == 1 else .82), F1 + 2.62]); var x0 := 0.0
		if k == 0: x0 = C.y - 32.35; Furn.wall(b, x0, C.y - 28.86, E0, H, -T, -1, [ho[0], [achse(2) - .68, achse(2) + .68, E0, 3.1]], tc, "plaster"); Furn.wall(b, C.y - 28.86, L, F1, H, -T, -1, [ho[1], ho[2]], wc, "plaster")
		else: Furn.wall(b, 0, L, F1, H, -T, -1, ho, wc, "plaster")
		for h in ho: for q in [[h[0], 1], [h[1], -1]]: var P := [Vector3(q[0], h[2], 0), Vector3(q[0], h[2], -T), Vector3(q[0], h[3], -T), Vector3(q[0], h[3], 0)]; b.quad(P[0], P[1], P[2], P[3], Furn.WH, "plaster") if q[1] == 1 else b.quad(P[1], P[0], P[3], P[2], Furn.WH, "plaster")
		for h in ho: b.quad(Vector3(h[0], h[3], -T), Vector3(h[1], h[3], -T), Vector3(h[1], h[3], 0), Vector3(h[0], h[3], 0), Furn.WH, "plaster"); b.box(Vector3((h[0] + h[1]) * .5, h[2] - .02, -T * .5), Vector3(h[1] - h[0] + (.0 if k == 1 else .16), .05, T + (.0 if k == 1 else .16)), Furn.WH)
		if k != 1: for h in ho: b.box(Vector3((h[0] + h[1]) * .5, F1 + .42, -T - .07), Vector3(.95, .55, .09), Furn.WH); for u in 9: b.box(Vector3(h[0] + .09 + u * .108, F1 + .42, -T - .125), Vector3(.05, .5, .02), Furn.WH.darkened(.05))
	b.xf = o
	# Westwand innen, Boden, Decke
	_tw(b, Vector2(233.09, 28.9), Vector2(233.09, 23.0), F1, H, [], wc, wc); var P := [Vector2(233.0, 28.86), Vector2(241.75, 28.86), B1, B2, Vector2(233.0, 23.25)]
	Wohnen.flaeche(b, P, F1, bo[0], bo[1]); Wohnen.flaeche(b, P, H, Color(.90, .89, .86), "plaster", false)
	var stu := Vector2(241.75, 28.86) # Wand zum Treppenhaus: Sued = Treppenhaus
	_tw(b, Vector2(232.95, 28.86), stu, E0, H, [[7.17, 8.13, F1, F1 + 2.1]], tc, wc)
	_tw(b, Vector2(237.38, 28.8), Vector2(237.38, 26.6), F1, H, [[.55, 1.55, F1, F1 + 2.1]], wc, wc); _tw(b, Vector2(237.38, 26.6), Vector2(237.38, 22.3), F1, H, [], wc, wc)
	_tw(b, Vector2(233.0, 26.75), Vector2(237.38, 26.75), F1, H, [[3.2, 4.1, F1, F1 + 2.1]], wc, wc); _tw(b, Vector2(235.85, 26.75), Vector2(235.85, 28.75), F1, H, [[.55, 1.4, F1, F1 + 2.1]], bad, wc, "tile")
	b.box(Vector3(234.4, F1 + .005, 27.75), Vector3(2.75, .014, 1.95), Color(.75, .78, .78), "tile")
	for q in [[Vector2(233.1, 26.77), Vector2(235.7, 26.77)], [Vector2(235.7, 28.71), Vector2(233.1, 28.71)], [Vector2(233.12, 28.7), Vector2(233.12, 26.8)]]: var L = Wohnen.eb(b, o, q[0], q[1]); b.quad(Vector3(0, F1, 0), Vector3(L, F1, 0), Vector3(L, F1 + 2.0, 0), Vector3(0, F1 + 2.0, 0), bad, "tile")
	b.xf = o
	for q in [[Vector2(237.46, 28.7), Vector2(241.6, 28.7), 0]]: pass
	# Treppenhaus
	_tw(b, Vector2(241.75, 32.35), Vector2(234.95, 32.35), E0, H, [], tc, tc); _tw(b, Vector2(235.12, 32.5), Vector2(235.12, 28.8), E0, H, [], tc, tc); b.box(Vector3(238.4, E0 - .06, 30.6), Vector3(7.0, .12, 3.6), Color(.62, .56, .48), "tile"); b.box(Vector3(238.4, H + .06, 30.6), Vector3(7.0, .12, 3.6), Color(.9, .89, .86), "plaster")
	b.box(Vector3(235.8, 2.09, 30.6), Vector3(1.3, .18, 3.5), Color(.55, .40, .26), "wood"); b.box(Vector3(240.55, F1 - .1, 30.6), Vector3(2.2, .2, 3.5), Color(.55, .40, .26), "wood")
	for y in 2: b.box(Vector3(238.4, E0 + .55 if y == 0 else E0 + 1.12, 32.19), Vector3(6.6, 1.1 if y == 0 else .05, .02), Color(.52, .60, .52) if y == 0 else Color(.35, .22, .13), "plaster" if y == 0 else "wood")
	b.box(Vector3(239.0 + .6, F1 + 1.05, 32.17), Vector3(.95, 2.1, .06), Color(.45, .30, .19), "wood"); b.box(Vector3(239.6, F1 + 1.05, 32.13), Vector3(1.1, .02, .02), Furn.CH, "chrome"); if n: pass
	# Gelaender oben am Treppenauge
	b.box(Vector3(239.48, F1 + .5, 31.5), Vector3(.05, 1.0, 1.7), Color(.30, .18, .10), "wood", ""); b.rod(Vector3(239.48, F1 + 1.02, 30.6), Vector3(239.48, F1 + 1.02, 32.3), .035, Color(.30, .18, .10), 8, "wood")
static func _treppe(b: MB) -> void:
	var c := Color(.55, .40, .26)
	for l in 2:
		var z := 31.45 if l == 0 else 29.7; var y0 := E0 if l == 0 else 2.18; var x0 := 239.45 if l == 0 else 236.45; var r := -1.0 if l == 0 else 1.0
		for i in 10:
			var y := y0 + .182 * (i + 1); var x := x0 + r * .3 * (i + .5); b.box(Vector3(x, y - .02, z), Vector3(.33, .04, 1.55), c, "wood"); b.box(Vector3(x - r * .14, y - .11, z), Vector3(.02, .16, 1.5), Color(.82, .79, .72))
			var gz := 30.62 if l == 0 else 30.55; b.rod(Vector3(x, y, gz), Vector3(x, y + .88, gz), .014, Color(.12, .12, .12), 6, "metal")
		b.rod(Vector3(x0, y0 + .95, 30.62 if l == 0 else 30.55), Vector3(x0 + r * 3.0, y0 + 2.77, 30.62 if l == 0 else 30.55), .03, Color(.30, .18, .10), 8, "wood"); b.quad(Vector3(x0, y0 - .02, z - .75), Vector3(x0 + r * 3.0, y0 + 1.78, z - .75), Vector3(x0 + r * 3.0, y0 + 1.78, z + .75), Vector3(x0, y0 - .02, z + .75), Color(.85, .82, .75)); b.quad(Vector3(x0, y0 - .02, z + .75), Vector3(x0 + r * 3.0, y0 + 1.78, z + .75), Vector3(x0 + r * 3.0, y0 + 1.78, z - .75), Vector3(x0, y0 - .02, z - .75), Color(.85, .82, .75))
static func _moebel(b: MB, n: Node3D) -> void:
	var s := func(w: String) -> int: return Wohnen.st("home", w)
	var at := func(x: float, z: float, r: float, f: Callable) -> void: Furn.at(b, Vector3(x, F1, z), r, f)
	at.call(238.95, 26.45, 0.0, func(): Wohnen.teppich(b, s.call("teppich"), 2.6, 2.0)); at.call(240.0, 25.3, 0.0, func(): Wohnen.sofa(b, s.call("sofa"), 1.9)); at.call(240.0, 26.45, 0.0, func(): Wohnen.tisch(b, s.call("tisch")))
	b.box(Vector3(241.3, F1 + .25, 27.95), Vector3(.4, .5, 1.3), Furn.WD, "wood"); at.call(241.28, 27.95, -PI / 2, func(): b.xf = b.xf * Transform3D(Basis(), Vector3(0, .85, 0)); Furn.tv(b, 1.0))
	at.call(237.78, 25.0, PI / 2, func(): Furn.fridge(b, Furn.WH, 1.7)); at.call(237.75, 23.85, PI / 2, func(): Furn.kitchen(b, 1.6, Color(.72, .68, .56), Color(.35, .28, .2)))
	at.call(234.3, 24.75, 0.0, func(): Wohnen.bett(b, s.call("bett"), 1.45)); b.box(Vector3(236.95, F1 + 1.0, 24.0), Vector3(.58, 2.0, 1.4), Color(.55, .42, .28), "wood"); b.box(Vector3(236.655, F1 + 1.0, 24.0), Vector3(.012, 1.9, .02), Furn.DK); at.call(236.2, 26.2, PI, func(): Furn.table(b, .5, .4, .5))
	at.call(233.6, 28.2, PI / 2, func(): Furn.toilet(b)); at.call(235.0, 28.45, PI, func(): Furn.sink(b)); b.box(Vector3(235.0, F1 + 1.55, 28.69), Vector3(.6, .8, .02), Color(.6, .65, .67), "chrome"); b.box(Vector3(233.65, F1 + .06, 27.2), Vector3(.95, .1, .8), Furn.WH); b.rod(Vector3(233.2, F1, 26.85), Vector3(233.2, F1 + 2.1, 26.85), .015, Furn.CH, 6, "chrome"); b.box(Vector3(234.14, F1 + 1.05, 27.2), Vector3(.02, 1.9, .8), Color(.8, .9, .9), "glass")
	at.call(238.1, 28.25, 0.0, func(): Wohnen.deko(b, s.call("deko"), F2 - .28 - F1)); b.box(Vector3(239.1, F1 + 1.4, 28.7), Vector3(.5, .4, .03), Color(.85, .84, .78)); b.box(Vector3(239.1, F1 + 1.4, 28.68), Vector3(.42, .32, .01), Color(.30, .45, .55))
	for q in [Vector3(239.8, F1, 25.6), Vector3(235.0, F1, 25.0), Vector3(234.7, F1, 27.8)]: Wohnen.lampe(n, b, s.call("licht"), q, F2 - .28 - F1)
