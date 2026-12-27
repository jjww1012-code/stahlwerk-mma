class_name Furn
## Moebel und Bauteile fuer Innenraeume (auf MB-Baukasten)
const WD := Color(.45, .29, .17); const DK := Color(.09, .09, .10); const WH := Color(.88, .87, .84); const CH := Color(.7, .7, .72)
## Wand mit Loechern in Ebene z=const (normal n = +1/-1), holes=[[x0,x1,y0,y1]]
static func wall(b: MB, x0: float, x1: float, y0: float, y1: float, z: float, n: float, holes: Array, c: Color, m: String) -> void:
	var xs := [x0, x1]; for h in holes: xs.append(clampf(h[0], x0, x1)); xs.append(clampf(h[1], x0, x1))
	xs.sort()
	for i in xs.size() - 1:
		if xs[i + 1] - xs[i] < .002: continue
		var mid: float = (xs[i] + xs[i + 1]) / 2; var ys := [[y0, y1]]
		for h in holes:
			if mid > h[0] and mid < h[1]:
				var o := []
				for y in ys:
					if h[2] > y[0]: o.append([y[0], minf(h[2], y[1])])
					if h[3] < y[1]: o.append([maxf(h[3], y[0]), y[1]])
				ys = o
		for y in ys:
			if y[1] - y[0] < .002: continue
			if n > 0: b.quad(Vector3(xs[i], y[0], z), Vector3(xs[i + 1], y[0], z), Vector3(xs[i + 1], y[1], z), Vector3(xs[i], y[1], z), c, m)
			else: b.quad(Vector3(xs[i + 1], y[0], z), Vector3(xs[i], y[0], z), Vector3(xs[i], y[1], z), Vector3(xs[i + 1], y[1], z), c, m)
## Raumhuelle: Front bei z=0 mit Oeffnungen, Rest geschlossen
static func shell(b: MB, x0: float, x1: float, d: float, h: float, ops: Array, wc: Color, wm: String, fc: Color, fm: String, cc := Color(.9, .9, .88), tuer := []) -> void:
	var ho := []; for o in ops: ho.append([o[0] - o[1] / 2, o[0] + o[1] / 2, o[2], o[3]])
	wall(b, x0, x1, 0, h, -.22, -1, ho, wc, wm); b.quad(Vector3(x0, 0, -d), Vector3(x1, 0, -d), Vector3(x1, h, -d), Vector3(x0, h, -d), wc, wm)
	b.quad(Vector3(x0, 0, -.2), Vector3(x0, 0, -d), Vector3(x0, h, -d), Vector3(x0, h, -.2), wc, wm); 
	if tuer.is_empty(): b.quad(Vector3(x1, 0, -d), Vector3(x1, 0, -.2), Vector3(x1, h, -.2), Vector3(x1, h, -d), wc, wm)
	else: # Durchgang in der rechten Wand: [z, Breite, Hoehe]
		var ta: float = tuer[0] - tuer[1] / 2; var te: float = tuer[0] + tuer[1] / 2
		for q in [[-d, ta, 0.0, h], [te, -.2, 0.0, h], [ta, te, tuer[2], h]]: b.quad(Vector3(x1, q[2], q[0]), Vector3(x1, q[2], q[1]), Vector3(x1, q[3], q[1]), Vector3(x1, q[3], q[0]), wc, wm)
	b.quad(Vector3(x0, 0, -.2), Vector3(x1, 0, -.2), Vector3(x1, 0, -d), Vector3(x0, 0, -d), fc, fm); b.quad(Vector3(x0, h, -d), Vector3(x1, h, -d), Vector3(x1, h, -.2), Vector3(x0, h, -.2), cc, "plaster")
	for i in ops.size():
		var o: Array = ops[i]; var a: float = o[0] - o[1] / 2; var e: float = o[0] + o[1] / 2; var rc := Color(.75, .73, .7)
		b.quad(Vector3(a, o[2], .02), Vector3(a, o[2], -.22), Vector3(a, o[3], -.22), Vector3(a, o[3], .02), rc, "plaster"); b.quad(Vector3(e, o[2], -.22), Vector3(e, o[2], .02), Vector3(e, o[3], .02), Vector3(e, o[3], -.22), rc, "plaster"); b.quad(Vector3(a, o[3], -.22), Vector3(e, o[3], -.22), Vector3(e, o[3], .02), Vector3(a, o[3], .02), rc, "plaster"); b.quad(Vector3(a, o[2], .02), Vector3(e, o[2], .02), Vector3(e, o[2], -.22), Vector3(a, o[2], -.22), rc, "stone")
		if i == 0: b.box(Vector3(o[0], -.09, .45), Vector3(o[1] + .5, .16, 1.0), Color(.5, .48, .45), "stone"); b.box(Vector3(o[0], -.22, .9), Vector3(o[1] + 1.0, .2, 1.2), Color(.5, .48, .45), "stone")
		else: glaze(b, o[0], o[1], o[2], o[3], -.1)
static func glaze(b: MB, x: float, w: float, y0: float, y1: float, z: float, c := DK) -> void:
	var n := maxi(1, int(w / 1.6)); for i in n + 1: b.box(Vector3(x - w / 2 + w * i / n, (y0 + y1) / 2, z), Vector3(.06, y1 - y0, .07), c, "metal")
	for y in [y0 + .03, y1 - .03]: b.box(Vector3(x, y, z), Vector3(w, .06, .07), c, "metal")
	b.box(Vector3(x, (y0 + y1) / 2, z), Vector3(w, y1 - y0, .012), Color(.75, .85, .85), "glass")
static func inner(b: MB, x0: float, z0: float, x1: float, z1: float, h: float, c: Color, m := "plaster", door := -1.0) -> void:
	# Trennwand (achsparallel), door = Abstand der Tuermitte vom Anfang
	var L := Vector2(x1 - x0, z1 - z0); var l := L.length(); var ang := atan2(-(z1 - z0), x1 - x0); var o := b.xf; b.xf = o * Transform3D(Basis(Vector3.UP, ang), Vector3(x0, 0, z0)); var ho := [[door - .48, door + .48, -1, 2.1]] if door > 0 else []
	wall(b, 0, l, 0, h, .06, 1, ho, c, m); wall(b, 0, l, 0, h, -.06, -1, ho, c, m)
	if door > 0: for s in [-.5, .5]: b.box(Vector3(door + s, 1.05, 0), Vector3(.05, 2.1, .16), WH)
	if door > 0: b.box(Vector3(door, 2.12, 0), Vector3(1.05, .06, .16), WH)
	b.xf = o
static func at(b: MB, p: Vector3, r: float, f: Callable) -> void: var o := b.xf; b.xf = o * Transform3D(Basis(Vector3.UP, r), p); f.call(); b.xf = o
static func bed(b: MB, w: float, c: Color, poor := false) -> void:
	if poor: b.box(Vector3(0, .10, 0), Vector3(w, .18, 2.0), Color(.75, .73, .68)); b.box(Vector3(0, .22, .25), Vector3(w * .96, .08, 1.45), c, "carpet"); b.ball(Vector3(0, .25, -.78), .3, Color(.8, .8, .78), 10, "std", Vector3(1.1, .35, .6)); return
	b.box(Vector3(0, .22, 0), Vector3(w + .1, .28, 2.15), WD.darkened(.3), "wood"); b.box(Vector3(0, .45, 0), Vector3(w, .22, 2.05), WH); b.box(Vector3(0, .58, .3), Vector3(w + .04, .10, 1.5), c, "carpet"); b.box(Vector3(0, .75, -1.1), Vector3(w + .2, 1.1, .12), c.darkened(.4), "leather")
	for s in [-1, 1]: b.ball(Vector3(s * w * .24, .62, -.72), .3, WH, 10, "std", Vector3(1.1, .4, .7))
static func sofa(b: MB, w: float, c: Color) -> void:
	b.box(Vector3(0, .22, 0), Vector3(w, .28, .92), c, "leather"); b.box(Vector3(0, .58, -.36), Vector3(w, .55, .22), c, "leather"); for s in [-1, 1]: b.box(Vector3(s * (w / 2 - .1), .42, .02), Vector3(.2, .5, .9), c, "leather")
	for i in 2: b.box(Vector3((i - .5) * (w - .45) / 2 * 1.02, .42, .08), Vector3((w - .5) / 2, .16, .72), c.lightened(.06), "leather")
static func table(b: MB, w: float, d: float, h: float, c := WD, m := "wood") -> void:
	b.box(Vector3(0, h - .025, 0), Vector3(w, .05, d), c, m); for x in [-1, 1]: for z in [-1, 1]: b.rod(Vector3(x * (w / 2 - .07), 0, z * (d / 2 - .07)), Vector3(x * (w / 2 - .07), h - .04, z * (d / 2 - .07)), .025, DK, 6, "metal")
static func chair(b: MB, c := WD) -> void:
	b.box(Vector3(0, .45, 0), Vector3(.42, .05, .42), c, "wood"); b.box(Vector3(0, .78, -.19), Vector3(.40, .32, .03), c, "wood"); for x in [-.17, .17]: for z in [-.17, .17]: b.rod(Vector3(x, 0, z), Vector3(x, .45, z), .018, DK, 5, "metal")
	for x in [-.17, .17]: b.rod(Vector3(x, .45, -.19), Vector3(x, .9, -.19), .016, DK, 5, "metal")
static func kitchen(b: MB, w: float, c: Color, top := Color(.2, .2, .21)) -> void:
	var n := int(w / .6); for i in n: b.box(Vector3(-w / 2 + .3 + i * .6, .45, 0), Vector3(.585, .78, .58), c); b.box(Vector3(-w / 2 + .3 + i * .6, .76, .30), Vector3(.3, .02, .02), CH, "chrome"); b.box(Vector3(-w / 2 + .3 + i * .6, 1.85, -.13), Vector3(.585, .65, .33), c)
	b.box(Vector3(0, .88, 0), Vector3(w, .05, .62), top, "stone"); b.box(Vector3(0, .05, -.04), Vector3(w, .1, .5), DK); b.box(Vector3(-w * .2, .91, .02), Vector3(.5, .015, .4), CH, "chrome"); b.rod(Vector3(-w * .2, .9, -.2), Vector3(-w * .2, 1.18, -.2), .013, CH, 6, "chrome"); b.rod(Vector3(-w * .2, 1.18, -.2), Vector3(-w * .2, 1.16, -.02), .012, CH, 6, "chrome"); b.box(Vector3(w * .2, .91, 0), Vector3(.56, .012, .5), Color(.02, .02, .02), "dglass"); for i in 4: b.torus(Vector3(w * .2 + (i % 2 - .5) * .26, .918, (i / 2 - .5) * .24), .08, .004, Color(.35, .1, .08), 14)
static func fridge(b: MB, c := WH, h := 1.75) -> void: b.box(Vector3(0, h / 2, 0), Vector3(.6, h, .6), c, "metal" if c != WH else "std"); b.box(Vector3(0, h * .66, .302), Vector3(.58, .012, .01), DK); b.rod(Vector3(-.24, h * .7, .33), Vector3(-.24, h * .92, .33), .012, CH, 6, "chrome")
static func tv(b: MB, w: float, on := true) -> void: b.box(Vector3(0, 0, 0), Vector3(w, w * .57, .05), DK); b.box(Vector3(0, 0, .027), Vector3(w * .97, w * .53, .005), Color(.10, .16, .25) if on else Color(.02, .02, .02), "emit" if on else "dglass")
static func toilet(b: MB) -> void: b.lathe(Vector3(0, 0, .1), [Vector2(.12, 0), Vector2(.14, .2), Vector2(.21, .38), Vector2(.21, .41), Vector2(0, .41)], WH, 14, "tile"); b.box(Vector3(0, .62, -.16), Vector3(.4, .4, .18), WH)
static func sink(b: MB) -> void: b.box(Vector3(0, .8, 0), Vector3(.6, .14, .44), WH); b.box(Vector3(0, .874, .02), Vector3(.44, .005, .28), Color(.7, .7, .7)); b.rod(Vector3(0, .86, -.16), Vector3(0, 1.0, -.16), .014, CH, 6, "chrome"); b.rod(Vector3(0, 1.0, -.16), Vector3(0, .99, -.03), .012, CH, 6, "chrome")
static func plant(b: MB, h := 1.2) -> void:
	b.lathe(Vector3.ZERO, [Vector2(.12, 0), Vector2(.18, .32), Vector2(.16, .33), Vector2(0, .3)], Color(.75, .72, .66), 12)
	for i in 13: var a := i * 2.4; var t := .35 + .45 * fposmod(i * .37, 1); var e := Vector3(cos(a) * t * h * .5, .3 + h * (1.0 - t * .5), sin(a) * t * h * .5); b.tri(Vector3(0, .3, 0), e + Vector3(-sin(a), .0, cos(a)) * .09, e * 1.12 + Vector3(0, .02, 0), Color(.10, .28, .09), "two"); b.tri(Vector3(0, .3, 0), e * 1.12 + Vector3(0, .02, 0), e - Vector3(-sin(a), .0, cos(a)) * .09, Color(.12, .32, .10), "two")
static func rug(b: MB, w: float, d: float, c: Color) -> void: b.box(Vector3(0, .008, 0), Vector3(w, .016, d), c, "carpet"); b.box(Vector3(0, .01, 0), Vector3(w * .86, .018, d * .8), c.lightened(.12), "carpet")
static func lampc(b: MB, h: float, r := .22, drop := .7) -> void: b.rod(Vector3(0, h, 0), Vector3(0, h - drop, 0), .008, DK, 5); b.lathe(Vector3(0, h - drop - .16, 0), [Vector2(r, 0), Vector2(r * .35, .16), Vector2(0, .17)], DK, 16, "two"); b.ball(Vector3(0, h - drop - .12, 0), .05, Color(1, .85, .6), 8, "emit3")
static func panel_light(b: MB, p: Vector3, w := 1.2, d := .3) -> void: b.box(p, Vector3(w, .04, d), Color(1, .98, .94), "emit3")
# ---- Gym
static func bag(b: MB, h: float) -> void:
	b.rod(Vector3(0, h, 0), Vector3(0, 2.02, 0), .012, CH, 6, "chrome"); for i in 4: var a := TAU * i / 4; b.rod(Vector3(0, 2.02, 0), Vector3(cos(a) * .15, 1.80, sin(a) * .15), .008, CH, 5, "chrome")
	b.lathe(Vector3(0, .62, 0), [Vector2(0, 0), Vector2(.15, .01), Vector2(.17, .05), Vector2(.175, 1.13), Vector2(.15, 1.18), Vector2(0, 1.19)], Color(.10, .10, .11), 20, "leather"); b.lathe(Vector3(0, 1.05, 0), [Vector2(.178, 0), Vector2(.178, .3)], Color(.7, .1, .07), 20, "leather")
static func ring(b: MB, s: float, h := .8) -> void:
	b.box(Vector3(0, h / 2, 0), Vector3(s + 1.2, h, s + 1.2), Color(.10, .10, .11), "mat"); b.box(Vector3(0, h + .01, 0), Vector3(s + 1.1, .03, s + 1.1), Color(.72, .72, .70), "carpet"); var cs := [Color(.75, .1, .07), Color(.85, .85, .83), Color(.08, .18, .6), Color(.85, .85, .83)]; var e := s / 2 + .1
	for i in 4:
		var x := (1 if i in [0, 3] else -1) * e; var z := (1 if i < 2 else -1) * e; b.cyl(Vector3(x, 0, z), .06, h + 1.45, DK, 10, "metal"); b.box(Vector3(x * .97, h + .85, z * .97), Vector3(.2, 1.1, .2), cs[i], "leather"); var x2 := (1 if (i + 1) % 4 in [0, 3] else -1) * e; var z2 := (1 if (i + 1) % 4 < 2 else -1) * e
		for k in 4: b.rod(Vector3(x, h + .40 + k * .30, z), Vector3(x2, h + .40 + k * .30, z2), .018, [Color(.8, .1, .07), Color(.88, .88, .86)][k % 2], 6)
	b.box(Vector3(s / 2 - .2, h * .25, s / 2 + 1.0), Vector3(.9, h * .5, .5), DK, "mat")
static func barbell(b: MB, p: Vector3, n := 2) -> void:
	b.rod(p - Vector3(1.05, 0, 0), p + Vector3(1.05, 0, 0), .015, CH, 8, "chrome"); var ax := Basis(Vector3(0, 0, 1), PI / 2)
	for s in [-1, 1]: for i in n: b.lathe(p + Vector3(s * (.72 + i * .05), 0, 0), [Vector2(0, -.02), Vector2(.22 - i * .02, -.02), Vector2(.22 - i * .02, .02), Vector2(0, .02)], [DK, Color(.6, .08, .06), Color(.1, .2, .5)][i % 3], 20, "rubber", ax)
static func benchp(b: MB) -> void:
	b.box(Vector3(0, .43, .1), Vector3(.30, .09, 1.25), DK, "leather"); for z in [-.35, .6]: b.box(Vector3(0, .2, z), Vector3(.08, .4, .08), Color(.6, .08, .06), "metal"); b.box(Vector3(0, .03, z), Vector3(.5, .05, .08), Color(.6, .08, .06), "metal")
	for s in [-1, 1]: b.box(Vector3(s * .5, .55, -.5), Vector3(.07, 1.1, .07), Color(.6, .08, .06), "metal"); b.box(Vector3(s * .5, .03, -.4), Vector3(.07, .06, .6), Color(.6, .08, .06), "metal")
	barbell(b, Vector3(0, 1.06, -.5), 3)
static func rack(b: MB) -> void:
	for s in [-1, 1]: for z in [-.5, .5]: b.box(Vector3(s * .6, 1.15, z), Vector3(.08, 2.3, .08), DK, "metal")
	for s in [-1, 1]: b.box(Vector3(s * .6, 2.28, 0), Vector3(.08, .08, 1.0), DK, "metal"); b.box(Vector3(s * .6, .7, 0), Vector3(.05, .05, 1.0), Color(.6, .08, .06), "metal")
	b.box(Vector3(0, 2.28, -.5), Vector3(1.2, .08, .08), DK, "metal"); b.rod(Vector3(-.6, 2.2, .5), Vector3(.6, 2.2, .5), .017, CH, 6, "chrome"); barbell(b, Vector3(0, 1.45, .56), 3)
static func dumbs(b: MB, w: float) -> void:
	for k in 2:
		b.box(Vector3(0, .35 + k * .45, 0), Vector3(w, .05, .35), DK, "metal"); var n := int(w / .42)
		for i in n: var x := -w / 2 + .22 + i * .42; var r := .055 + .004 * i + .02 * k; b.rod(Vector3(x, .42 + k * .45, -.1), Vector3(x, .42 + k * .45, .1), .013, CH, 6, "chrome"); for s in [-1, 1]: b.rod(Vector3(x, .42 + k * .45, s * .07), Vector3(x, .42 + k * .45, s * .16), r, DK, 8, "rubber")
	for s in [-1, 1]: b.box(Vector3(s * w / 2, .45, 0), Vector3(.06, .9, .4), DK, "metal")
static func mill(b: MB) -> void:
	b.box(Vector3(0, .12, 0), Vector3(.7, .16, 1.7), DK, "metal"); b.box(Vector3(0, .205, .05), Vector3(.5, .01, 1.5), Color(.04, .04, .04), "rubber"); for s in [-1, 1]: b.rod(Vector3(s * .34, .15, -.7), Vector3(s * .34, 1.25, -.82), .03, CH, 8, "metal"); b.rod(Vector3(s * .34, 1.0, -.8), Vector3(s * .34, 1.0, -.2), .02, DK, 8)
	b.box(Vector3(0, 1.3, -.84), Vector3(.75, .3, .06), DK); b.box(Vector3(0, 1.32, -.80), Vector3(.5, .18, .01), Color(.2, .6, .9), "emit")
static func shelf(b: MB, w: float, sd: int, h := 1.9, both := true) -> void:
	# Supermarkt-Regal mit bunten Packungen
	var r := RandomNumberGenerator.new(); r.seed = sd; b.box(Vector3(0, h / 2, 0), Vector3(w, h, .04), Color(.8, .8, .78)); b.box(Vector3(0, .08, 0), Vector3(w, .16, .9 if both else .5), Color(.35, .35, .36))
	for s in ([-1, 1] if both else [1]):
		for k in 5:
			var y := .17 + k * (h - .15) / 5; b.box(Vector3(0, y, s * .23), Vector3(w, .025, .42), Color(.85, .85, .83), "metal"); b.box(Vector3(0, y - .02, s * .445), Vector3(w, .045, .01), Color(.95, .82, .08)); var x := -w / 2 + .05
			while x < w / 2 - .2:
				var pw := r.randf_range(.09, .22); var ph := r.randf_range(.13, .27); var c := Color.from_hsv(r.randf(), r.randf_range(.35, .95), r.randf_range(.35, .95)); var n := r.randi_range(1, 4); var rd := r.randf() < .3
				for i in n:
					if x > w / 2 - pw: break
					if rd: b.cyl(Vector3(x + pw / 2, y + .015, s * .30), pw * .42, ph, c, 7); b.cyl(Vector3(x + pw / 2, y + .015 + ph, s * .30), pw * .16, .04, Color.WHITE, 6)
					else: b.box(Vector3(x + pw / 2, y + .015 + ph / 2, s * .28), Vector3(pw * .92, ph, .26), c, "std", "bd" if s > 0 else "fd"); b.box(Vector3(x + pw / 2, y + .015 + ph * .6, s * .412), Vector3(pw * .7, ph * .3, .002), Color(.95, .95, .9), "std", "bdlrt" if s > 0 else "fdlrt")
					x += pw
static func cooler(b: MB, w: float, sd: int) -> void:
	b.box(Vector3(0, 1.05, -.3), Vector3(w, 2.1, .08), WH); b.box(Vector3(0, 2.1, 0), Vector3(w, .12, .7), WH); b.box(Vector3(0, .12, 0), Vector3(w, .24, .7), DK); for s in [-1, 1]: b.box(Vector3(s * w / 2, 1.05, 0), Vector3(.05, 2.1, .7), WH)
	b.box(Vector3(0, 2.02, .1), Vector3(w * .96, .02, .06), Color(.95, .98, 1), "emit3"); var r := RandomNumberGenerator.new(); r.seed = sd
	for k in 4:
		b.box(Vector3(0, .3 + k * .44, 0), Vector3(w * .97, .02, .5), Color(.85, .88, .9), "metal"); var x := -w / 2 + .1; while x < w / 2 - .12: var c := Color.from_hsv(r.randf_range(.45, .7) if r.randf() < .6 else r.randf(), r.randf_range(.1, .8), r.randf_range(.5, 1)); for i in r.randi_range(2, 5): if x < w / 2 - .12: b.cyl(Vector3(x, .31 + k * .44, .1), .042, .22, c, 7); x += .095
	for i in int(w / .8): b.box(Vector3(-w / 2 + .4 + i * .8, 1.1, .35), Vector3(.78, 1.75, .01), Color(.8, .9, .92), "glass")
static func till(b: MB) -> void:
	b.box(Vector3(0, .42, 0), Vector3(.75, .84, 2.6), Color(.35, .36, .38)); b.box(Vector3(0, .85, .35), Vector3(.52, .02, 1.7), Color(.05, .05, .05), "rubber"); b.box(Vector3(0, .87, -.75), Vector3(.7, .04, .7), CH, "metal"); b.box(Vector3(.25, 1.2, -.55), Vector3(.05, .35, .4), DK); b.box(Vector3(.22, 1.22, -.55), Vector3(.01, .28, .34), Color(.5, .7, .9), "emit"); b.rod(Vector3(-.3, .85, -1.2), Vector3(-.3, 2.3, -1.2), .02, CH, 6, "metal"); b.box(Vector3(-.3, 2.3, -1.2), Vector3(.3, .3, .1), Color(.95, .82, .08), "emit")
