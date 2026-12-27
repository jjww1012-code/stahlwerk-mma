class_name Facade
## Echte 3D-Bauteile an den Fassaden: Fenster in der Laibung, Laeden, Balkone, Gesimse, Schaufenster, Markisen, Rinnen
const CELL := 42.67
const T := ["old", "arch", "new", "wide", "ind", "church", "door", "garage", "shop", "awn", "sign", "balc", "shut", "corn", "eave", "band", "gut", "pipe", "quoin", "fk", "fz", "fe", "fs", "uf", "ug", "up", "sb", "balg", "bals", "rail", "gau", "pil", "sock", "fuge", "dglas", "arf", "sf", "tafel", "later"]
const ID := {"stone": 0, "wall": 1, "white": 2, "glass": 3, "iron": 4, "door": 5, "cloth": 6, "sign": 7, "granite": 8, "zinc": 9, "shutter": 10, "dark": 11, "sglass": 12, "garage": 13, "slate": 14, "bglass": 15}
const FAR := {"old": 80.0, "arch": 80.0, "new": 80.0, "wide": 80.0, "ind": 80.0, "church": 95.0, "door": 80.0, "garage": 80.0, "shop": 80.0, "awn": 110.0, "sign": 80.0, "balc": 75.0, "shut": 80.0, "corn": 120.0, "eave": 150.0, "band": 65.0, "gut": 70.0, "pipe": 55.0, "quoin": 60.0, "fk": 80.0, "fz": 80.0, "fe": 80.0, "fs": 80.0, "uf": 95.0, "ug": 110.0, "up": 110.0, "sb": 80.0, "balg": 110.0, "bals": 110.0, "rail": 75.0, "gau": 230.0, "pil": 120.0, "sock": 90.0, "fuge": 45.0, "dglas": 80.0, "arf": 100.0, "sf": 80.0, "tafel": 130.0, "later": 90.0}
static var M := {}
static var mt: ShaderMaterial
static var mx := Mutex.new()
static var tor := [Vector4.ZERO, Vector4.ZERO, Vector4.ZERO, Vector3.ZERO] # Kellereingang: hier ist die Fassade offen
static func hh(a: int, b: int) -> float:
	var h := ((a * 73856093) & 0xffffffff) ^ ((b * 19349663) & 0xffffffff); h = ((h ^ (h >> 13)) * 1274126177) & 0xffffffff; return float((h ^ (h >> 16)) & 0xffff) / 65535.0
## Blechhallen gibt es in der Innenstadt nicht: Gewerbebau dort als Geschaeftshaus zeigen
static func town(ar: Array) -> void:
	var v: PackedVector3Array = ar[Mesh.ARRAY_VERTEX]; var c: PackedByteArray = ar[Mesh.ARRAY_CUSTOM0]
	for i in v.size():
		var a := c[i * 4 + 3]
		if a >= 24 and a < 32 and Vector2(v[i].x - 60, v[i].z).length() < 650: c[i * 4 + 3] = 48 + a % 8
	ar[Mesh.ARRAY_CUSTOM0] = c
# ---- Waende aus dem Kartennetz lesen: [ox, oy, oz, nx, nz, L, e, a, farbe]
static func walls(ar: Array) -> Array:
	var v: PackedVector3Array = ar[Mesh.ARRAY_VERTEX]; var n: PackedVector3Array = ar[Mesh.ARRAY_NORMAL]; var u: PackedVector2Array = ar[Mesh.ARRAY_TEX_UV]; var w: PackedVector2Array = ar[Mesh.ARRAY_TEX_UV2]; var c: PackedByteArray = ar[Mesh.ARRAY_CUSTOM0]
	var o := []; var ln := Vector3.ZERO; var lw := Vector2.ZERO; var i := 0; var N := v.size(); var grid := {}
	while i < N:
		var a := c[i * 4 + 3]
		if a >= 200: i += 3; continue
		if n[i] == ln and w[i] == lw: i += 1; continue
		ln = n[i]; lw = w[i]; var d := Vector3(ln.z, 0, -ln.x).normalized(); o.append([v[i] - d * u[i].x - Vector3(0, u[i].y, 0), Vector3(ln.x, 0, ln.z).normalized(), lw.x, lw.y, a, Color8(c[i * 4], c[i * 4 + 1], c[i * 4 + 2]), i, d]); i += 1
	for q in o:
		var s := .4
		while s < q[2]: var p: Vector3 = q[0] + q[7] * s; var k := Vector2i(floori(p.x), floori(p.z)); grid[k] = q[1] if not grid.has(k) else (grid[k] if grid[k] is Array else [grid[k]]) + [q[1]]; s += .8
	# Brandwaende: direkt davor steht eine Gegenwand
	for q in o:
		if q[2] < 1.2 or q[3] < 2: continue
		var hit := 0; var m := 0
		for f in [.12, .3, .5, .7, .88]:
			var p: Vector3 = q[0] + q[7] * (q[2] * f); m += 1; var bl := false
			for t in [.25, .9, 1.6]:
				var e: Vector3 = p + q[1] * t; var k := Vector2i(floori(e.x), floori(e.z)); if not grid.has(k): continue
				for nn in (grid[k] if grid[k] is Array else [grid[k]]): if nn.dot(q[1]) < -.7: bl = true
			if bl: hit += 1
		if hit * 2 > m:
			var a: int = 72 + q[4] % 8; var j: int = q[6]; var n0 := n[j]; var w0 := w[j]; q[4] = a
			while j < N and n[j] == n0 and w[j] == w0 and c[j * 4 + 3] < 200: c[j * 4 + 3] = a; j += 1
	ar[Mesh.ARRAY_CUSTOM0] = c; return o
# ---- Bauteile
static func frame(b: MB, hx: float, hy: float, z: float, t: float, m := "white") -> void:
	for s in [-1.0, 1.0]: Gear.bev(b, Vector3(s * (hx - t / 2), 0, z), Vector3(t, hy * 2, .06), .008, Color.WHITE, m); Gear.bev(b, Vector3(0, s * (hy - t / 2), z), Vector3(hx * 2 - t * 2, t, .06), .008, Color.WHITE, m)
static func reveal(b: MB, hx: float, hy: float, d: float, m := "wall") -> void:
	var W := Color.WHITE; b.quad(Vector3(-hx, -hy, 0), Vector3(-hx, -hy, -d), Vector3(-hx, hy, -d), Vector3(-hx, hy, 0), W, m); b.quad(Vector3(hx, -hy, -d), Vector3(hx, -hy, 0), Vector3(hx, hy, 0), Vector3(hx, hy, -d), W, m); b.quad(Vector3(-hx, hy, 0), Vector3(-hx, hy, -d), Vector3(hx, hy, -d), Vector3(hx, hy, 0), W, m); b.quad(Vector3(-hx, -hy, -d), Vector3(-hx, -hy, 0), Vector3(hx, -hy, 0), Vector3(hx, -hy, -d), W, m)
static func pane(b: MB, hx: float, hy: float, z: float, m := "glass") -> void: b.quad(Vector3(-hx, -hy, z), Vector3(hx, -hy, z), Vector3(hx, hy, z), Vector3(-hx, hy, z), Color.WHITE, m)
static func unit(k: String) -> MB:
	var b := MB.new(); var W := Color.WHITE
	match k:
		"old", "arch":
			var hx := .56; var hy := 1.02; pane(b, hx, hy, -.17)
			if k == "old": reveal(b, hx, hy, .2)
			else:
				reveal(b, hx, hy - hx, .2); b = MB.new(); pane(b, hx, hy, -.17); var y0 := hy - hx
				for s in [-1.0, 1.0]:
					var p := Vector3(s * hx, -hy, 0); var q := Vector3(s * hx, y0, 0); var z := Vector3(0, 0, -.2)
					if s < 0: b.quad(p, p + z, q + z, q, W, "wall")
					else: b.quad(p + z, p, q, q + z, W, "wall")
				b.quad(Vector3(-hx, -hy, -.2), Vector3(-hx, -hy, 0), Vector3(hx, -hy, 0), Vector3(hx, -hy, -.2), W, "wall")
				for i in 12: var a := PI * i / 12; var e := PI * (i + 1) / 12; var p := Vector3(cos(a) * hx, y0 + sin(a) * hx, 0); var q := Vector3(cos(e) * hx, y0 + sin(e) * hx, 0); var z := Vector3(0, 0, -.2); b.quad(p + z, p, q, q + z, W, "wall"); var P := Vector3(cos(a) * (hx + .18), y0 + sin(a) * (hx + .18), .07); var Q := Vector3(cos(e) * (hx + .18), y0 + sin(e) * (hx + .18), .07); var f := Vector3(0, 0, .07); b.quad(p + f, P, Q, q + f, W, "stone"); b.quad(P, P - f, Q - f, Q, W, "stone"); b.quad(p, p + f, q + f, q, W, "stone"); b.quad(p + z * .75, p * Vector3(.89, 1, 1) + Vector3(0, -.05 * sin(a), 0) + z * .75, q * Vector3(.89, 1, 1) + Vector3(0, -.05 * sin(e), 0) + z * .75, q + z * .75, W, "white")
			var top := hy if k == "old" else hy - hx
			for s in [-1.0, 1.0]: Gear.bev(b, Vector3(s * (hx + .085), (top - hy) / 2, .03), Vector3(.17, top + hy, .10), .012, W, "stone")
			if k == "old": Gear.bev(b, Vector3(0, hy + .10, .035), Vector3(hx * 2 + .34, .20, .11), .012, W, "stone"); Gear.bev(b, Vector3(0, hy + .26, .09), Vector3(hx * 2 + .56, .09, .24), .025, W, "stone"); Gear.bev(b, Vector3(0, hy + .12, .07), Vector3(.17, .23, .14), .02, W, "stone")
			else: Gear.bev(b, Vector3(0, hy + .10, .07), Vector3(.18, .30, .15), .02, W, "stone")
			Gear.bev(b, Vector3(0, -hy - .05, .075), Vector3(hx * 2 + .44, .09, .21), .02, W, "stone"); for s in [-1.0, 1.0]: Gear.bev(b, Vector3(s * (hx - .02), -hy - .17, .05), Vector3(.13, .15, .12), .02, W, "stone")
			frame(b, hx, hy, -.13, .065) if k == "old" else null; Gear.bev(b, Vector3(0, 0, -.115), Vector3(.085, hy * 2 - .06, .055), .012, W, "white"); Gear.bev(b, Vector3(0, hy * .35, -.11), Vector3(hx * 2 - .06, .085, .065), .012, W, "white"); for s in [-1.0, 1.0]: Gear.bev(b, Vector3(s * hx * .5, -hy * .32, -.14), Vector3(hx - .1, .025, .03), .004, W, "white")
		"new":
			var hx := .62; var hy := .68; reveal(b, hx, hy, .16); pane(b, hx, hy, -.13); frame(b, hx, hy, -.10, .075); Gear.bev(b, Vector3(.05, 0, -.085), Vector3(.10, hy * 2 - .1, .055), .01, W, "white"); Gear.bev(b, Vector3(0, hy - .09, -.045), Vector3(hx * 2, .18, .09), .01, W, "white"); Gear.bev(b, Vector3(0, -hy - .025, .05), Vector3(hx * 2 + .16, .035, .20), .008, W, "zinc")
			for s in [-1.0, 1.0]: Gear.bev(b, Vector3(s * (hx + .05), 0, .008), Vector3(.10, hy * 2 + .1, .03), .006, W, "white"); Gear.bev(b, Vector3(0, hy + .05, .008), Vector3(hx * 2 + .2, .10, .03), .006, W, "white"); Gear.bev(b, Vector3(.10, -.05, -.05), Vector3(.02, .12, .03), .004, W, "zinc")
		"shut":
			for s in [-1.0, 1.0]:
				var c := Vector3(s * .95, 0, .035); for q in [-1.0, 1.0]: Gear.bev(b, c + Vector3(q * .255, 0, 0), Vector3(.06, 1.40, .04), .006, W, "shutter"); Gear.bev(b, c + Vector3(0, q * .67, 0), Vector3(.5, .07, .04), .006, W, "shutter")
				Gear.bev(b, c, Vector3(.5, .07, .04), .006, W, "shutter"); for i in 22: var y := -.60 + i * .0571; var z := c.z; b.quad(c + Vector3(-.23, y - .02, .014), c + Vector3(.23, y - .02, .014), c + Vector3(.23, y + .026, -.010), c + Vector3(-.23, y + .026, -.010), W, "shutter"); b.quad(c + Vector3(-.23, y - .02, -.012), c + Vector3(.23, y - .02, -.012), c + Vector3(.23, y - .02, .014), c + Vector3(-.23, y - .02, .014), W, "shutter")
				Gear.bev(b, Vector3(s * .66, .45, .03), Vector3(.05, .03, .06), .004, W, "iron"); Gear.bev(b, Vector3(s * .66, -.45, .03), Vector3(.05, .03, .06), .004, W, "iron")
		"wide", "ind":
			var hy := .95 if k == "wide" else .6; reveal(b, 1, hy, .2); pane(b, 1, hy, -.16); frame(b, 1, hy, -.12, .05, "dark"); for x in ([-.34, .34] if k == "wide" else [-.6, -.2, .2, .6]): Gear.bev(b, Vector3(x, 0, -.11), Vector3(.035, hy * 2 - .06, .07), .008, W, "dark"); Gear.bev(b, Vector3(0, hy * .45, -.11), Vector3(1.94, .045, .06), .008, W, "dark"); Gear.bev(b, Vector3(0, -hy - .025, .04), Vector3(2.04, .035, .18), .008, W, "zinc"); Gear.bev(b, Vector3(0, hy + .06, .03), Vector3(2.04, .10, .10), .012, W, "zinc")
		"church":
			var hx := .55; var hy := 2.4; var y0 := hy - hx; pane(b, hx, hy, -.28); for s in [-1.0, 1.0]: Gear.bev(b, Vector3(s * (hx + .06), -hx / 2, -.05), Vector3(.14, hy * 2 - hx, .40), .04, W, "stone")
			for i in 12: var a := PI * i / 12; var e := PI * (i + 1) / 12; var p := Vector3(cos(a) * hx, y0 + sin(a) * hx, .10); var q := Vector3(cos(e) * hx, y0 + sin(e) * hx, .10); var z := Vector3(0, 0, -.4); var P := Vector3(cos(a) * (hx + .2), y0 + sin(a) * (hx + .2), .10); var Q := Vector3(cos(e) * (hx + .2), y0 + sin(e) * (hx + .2), .10); b.quad(p + z, p, q, q + z, W, "stone"); b.quad(p, P, Q, q, W, "stone"); b.quad(P, P + z * .3, Q + z * .3, Q, W, "stone")
			Gear.bev(b, Vector3(0, -hy - .06, .08), Vector3(hx * 2 + .4, .14, .4), .03, W, "stone"); Gear.bev(b, Vector3(0, -.2, -.22), Vector3(.07, hy * 2 - .5, .08), .01, W, "stone"); for i in 6: b.rod(Vector3(-hx, -hy + .5 + i * .65, -.25), Vector3(hx, -hy + .5 + i * .65, -.25), .012, W, 5, "iron")
		"door":
			var hx := .62; var hy := 1.15; reveal(b, hx, hy, .28, "stone"); for s in [-1.0, 1.0]: Gear.bev(b, Vector3(s * (hx + .11), -.02, .05), Vector3(.22, hy * 2 + .04, .14), .02, W, "stone"); Gear.bev(b, Vector3(s * (hx + .11), -hy + .12, .06), Vector3(.27, .26, .18), .02, W, "granite")
			Gear.bev(b, Vector3(0, hy + .12, .06), Vector3(hx * 2 + .5, .24, .16), .02, W, "stone"); Gear.bev(b, Vector3(0, hy + .30, .15), Vector3(hx * 2 + .8, .11, .36), .03, W, "stone"); for i in 1: Gear.bev(b, Vector3(0, -hy - .02, .24), Vector3(1.5, .10, .50), .015, W, "granite")
			pane(b, hx, .25, -.2); b.xf = Transform3D(Basis(), Vector3(0, hy - .25, 0)); pane(b, hx - .02, .23, -.19); Gear.bev(b, Vector3(0, -.25, -.16), Vector3(hx * 2, .07, .08), .01, W, "door"); b.xf = Transform3D(); b.quad(Vector3(-hx, -hy, -.24), Vector3(hx, -hy, -.24), Vector3(hx, hy, -.24), Vector3(-hx, hy, -.24), W, "door")
			for s in [-1.0, 1.0]: Gear.bev(b, Vector3(s * .30, -.26, -.20), Vector3(.57, 1.76, .06), .01, W, "door"); for q in [[.28, .62], [-.62, .62], [-.17, .16]]: Gear.bev(b, Vector3(s * .30, q[0] - .05, -.165), Vector3(.40, q[1] - .04, .03), .014, W, "door")
			b.rod(Vector3(.06, -.42, -.16), Vector3(.06, -.02, -.16), .014, W, 8, "zinc"); Gear.bev(b, Vector3(hx + .11, .1, .125), Vector3(.10, .22, .02), .005, W, "zinc"); for i in 4: b.box(Vector3(hx + .11, .17 - i * .045, .137), Vector3(.06, .022, .004), W, "white")
		"garage":
			reveal(b, 1, 1.05, .22); b.quad(Vector3(-1, -1.05, -.2), Vector3(1, -1.05, -.2), Vector3(1, 1.05, -.2), Vector3(-1, 1.05, -.2), W, "garage"); for i in 5: for j in 4: Gear.bev(b, Vector3(-.78 + j * .52, -.84 + i * .42, -.19), Vector3(.47, .36, .03), .012, W, "garage"); Gear.bev(b, Vector3(0, -.86, -.16), Vector3(.10, .03, .04), .006, W, "iron")
			frame(b, 1.06, 1.1, .0, .07, "white")
		"shop":
			# Einheitsbreite 2 m (halbe Breite 1), Ursprung unten
			var y0 := .40; var y1 := 3.30; b.xf = Transform3D(Basis(), Vector3(0, 1.85, 0)); reveal(b, 1, 1.45, .32, "dark"); pane(b, 1, 1.45, -.26, "sglass"); frame(b, 1, 1.45, -.22, .05, "dark"); Gear.bev(b, Vector3(.33, 0, -.22), Vector3(.03, 2.86, .07), .006, W, "dark"); Gear.bev(b, Vector3(0, .92, -.22), Vector3(1.96, .05, .07), .006, W, "dark"); b.xf = Transform3D()
			Gear.bev(b, Vector3(0, .20, -.10), Vector3(2.02, .40, .26), .015, W, "granite"); Gear.bev(b, Vector3(0, .42, -.10), Vector3(2.04, .05, .32), .012, W, "stone")
			for s in [-1.0, 1.0]: Gear.bev(b, Vector3(s * 1.075, 1.72, .05), Vector3(.17, 3.44, .16), .018, W, "stone"); Gear.bev(b, Vector3(s * 1.075, .22, .06), Vector3(.21, .44, .20), .02, W, "granite"); Gear.bev(b, Vector3(s * 1.075, 3.36, .08), Vector3(.22, .16, .22), .025, W, "stone")
		"sign": Gear.bev(b, Vector3(0, 3.68, .10), Vector3(2.0, .50, .16), .02, W, "sign"); Gear.bev(b, Vector3(0, 3.97, .13), Vector3(2.02, .07, .30), .02, W, "stone"); Gear.bev(b, Vector3(0, 3.40, .12), Vector3(2.0, .05, .22), .015, W, "stone")
		"awn":
			var D := 1.15; for i in 10:
				var x := -1.0 + i * .2; var e := x + .2; var a := Vector3(x, 3.38, .16); var p := Vector3(e, 3.38, .16); var q := Vector3(e, 2.88, D); var r := Vector3(x, 2.88, D); b.quad(r, q, p, a, W, "cloth", Rect2(x, 0, .2, 1)); b.quad(a - Vector3(0, .01, 0), p - Vector3(0, .01, 0), q - Vector3(0, .01, 0), r - Vector3(0, .01, 0), W, "cloth", Rect2(x, 0, .2, 1)); var m := (x + e) / 2
				b.quad(Vector3(x, 2.72, D), Vector3(e, 2.72, D), q, r, W, "cloth", Rect2(x, 0, .2, 1)); b.quad(Vector3(e, 2.72, D - .004), Vector3(x, 2.72, D - .004), r - Vector3(0, 0, .004), q - Vector3(0, 0, .004), W, "cloth", Rect2(x, 0, .2, 1)); for u in 4: var t0 := PI * u / 4; var t1 := PI * (u + 1) / 4; b.tri(Vector3(m, 2.72, D), Vector3(m - cos(t1) * .1, 2.72 - sin(t1) * .06, D), Vector3(m - cos(t0) * .1, 2.72 - sin(t0) * .06, D), W, "cloth"); b.tri(Vector3(m, 2.72, D), Vector3(m - cos(t0) * .1, 2.72 - sin(t0) * .06, D), Vector3(m - cos(t1) * .1, 2.72 - sin(t1) * .06, D), W, "cloth")
			b.rod(Vector3(-1, 2.89, D - .02), Vector3(1, 2.89, D - .02), .02, W, 8, "zinc"); b.rod(Vector3(-1, 3.40, .17), Vector3(1, 3.40, .17), .05, W, 10, "zinc"); for s in [-.92, .92]: b.rod(Vector3(s, 3.0, .10), Vector3(s, 2.88, D - .05), .013, W, 6, "zinc")
		"balc":
			Gear.bev(b, Vector3(0, -.09, .42), Vector3(1.96, .16, .92), .03, W, "stone"); Gear.bev(b, Vector3(0, -.20, .36), Vector3(1.80, .08, .76), .02, W, "stone"); for s in [-.7, .7]: Gear.bev(b, Vector3(s, -.42, .16), Vector3(.17, .40, .30), .05, W, "stone"); Gear.bev(b, Vector3(s, -.32, .40), Vector3(.17, .20, .34), .05, W, "stone")
			for y in [.08, .98]: b.rod(Vector3(-.92, y, .82), Vector3(.92, y, .82), .018 if y > .5 else .013, W, 5, "iron"); for s in [-.92, .92]: b.rod(Vector3(s, y, 0), Vector3(s, y, .82), .018 if y > .5 else .013, W, 5, "iron")
			for i in 15: var x := -.91 + i * .13; b.rod(Vector3(x, 0.0, .82), Vector3(x, .98, .82), .0085, W, 3, "iron"); if i < 14: for e in [-1.0, 1.0]: b.rod(Vector3(x + .065 - e * .06, .79, .82), Vector3(x + .065 + e * .06, .97, .82), .007, W, 3, "iron")
			for s in [-.92, .92]: for i in 6: b.rod(Vector3(s, 0, .10 + i * .13), Vector3(s, .98, .10 + i * .13), .0085, W, 3, "iron")
			b.ball(Vector3(-.92, 1.03, .82), .035, W, 8, "iron"); b.ball(Vector3(.92, 1.03, .82), .035, W, 8, "iron")
		# Laengsprofile, Einheitslaenge 1 (x), Ursprung Wand
		"corn", "eave", "band":
			var P: Array = {"corn": [[0, -.30], [.05, -.30], [.06, -.20], [.10, -.16], [.12, -.06], [.22, -.02], [.24, .06], [.02, .11], [0, .11]], "eave": [[0, -.62], [.05, -.62], [.05, -.40], [.10, -.36], [.13, -.24], [.26, -.16], [.30, -.13], [.30, -.02], [.36, .02], [.38, .10], [0, .13]], "band": [[0, -.08], [.05, -.07], [.07, -.02], [.07, .06], [0, .09]]}[k]
			for i in P.size() - 1: b.quad(Vector3(0, P[i][1], P[i][0]), Vector3(1, P[i][1], P[i][0]), Vector3(1, P[i + 1][1], P[i + 1][0]), Vector3(0, P[i + 1][1], P[i + 1][0]), W, "stone")
			for x in [0.0, 1.0]:
				for i in range(1, P.size() - 1):
					var a := Vector3(x, P[0][1], P[0][0]); var p := Vector3(x, P[i][1], P[i][0]); var q := Vector3(x, P[i + 1][1], P[i + 1][0])
					if x < .5: b.tri(a, p, q, W, "stone")
					else: b.tri(a, q, p, W, "stone")
		"gut":
			for i in 6: var a := PI + PI * i / 6; var e := PI + PI * (i + 1) / 6; var p := Vector2(cos(a), sin(a)) * .075; var q := Vector2(cos(e), sin(e)) * .075; var o := Vector3(0, .10, .22); b.quad(o + Vector3(0, p.y, p.x), o + Vector3(1, p.y, p.x), o + Vector3(1, q.y, q.x), o + Vector3(0, q.y, q.x), W, "zinc"); b.quad(o + Vector3(1, p.y, p.x * .95), o + Vector3(0, p.y, p.x * .95), o + Vector3(0, q.y, q.x * .95), o + Vector3(1, q.y, q.x * .95), W, "zinc")
		"pipe": b.rod(Vector3(0, 0, .10), Vector3(0, 1, .10), .048, W, 10, "zinc")
		"quoin": Gear.bev(b, Vector3(.24, .225, .012), Vector3(.48, .41, .06), .018, W, "stone"); Gear.bev(b, Vector3(.16, .675, .012), Vector3(.32, .41, .06), .018, W, "stone")
		# ---- Bauteile fuer nach Foto gebaute Haeuser (haus.py). Fenster: Einheit 1 x 1.8 m, Mitte im Ursprung
		"fk", "fz", "fe", "fs":
			pane(b, .5, .9, -.17); frame(b, .5, .9, -.13, .06)
			if k != "fe": Gear.bev(b, Vector3(0, 0, -.115), Vector3(.075, 1.74, .055), .012, W, "white")
			if k in ["fk", "fs"]: Gear.bev(b, Vector3(0, .34, -.11), Vector3(.94, .075, .065), .012, W, "white")
			if k == "fs":
				for s in [-.25, .25]: Gear.bev(b, Vector3(s, 0, -.14), Vector3(.022, 1.74, .03), .004, W, "white")
				for y in [-.55, -.12, .64]: Gear.bev(b, Vector3(0, y, -.14), Vector3(.94, .022, .03), .004, W, "white")
			if k == "fz": Gear.bev(b, Vector3(.07, -.05, -.075), Vector3(.02, .12, .03), .004, W, "zinc")
		"sf": # Schaufensterfeld: Einheit 1 x 1, Ursprung unten Mitte
			b.xf = Transform3D(Basis(), Vector3(0, .5, 0)); pane(b, .5, .5, -.26, "sglass"); for s in [-1.0, 1.0]: Gear.bev(b, Vector3(s * .485, 0, -.21), Vector3(.03, 1, .07), .004, W, "white"); Gear.bev(b, Vector3(0, s * .488, -.21), Vector3(.94, .024, .07), .004, W, "white")
			b.xf = Transform3D(); Gear.bev(b, Vector3(0, -.03, .0), Vector3(1.02, .06, .16), .006, W, "stone")
		"uf", "ug", "up": # Umrahmungen um 1 x 1.8
			for s in [-1.0, 1.0]: Gear.bev(b, Vector3(s * .585, 0, .03), Vector3(.17, 1.8, .10), .012, W, "stone")
			Gear.bev(b, Vector3(0, .99, .035), Vector3(1.34, .18, .11), .012, W, "stone")
			if k != "uf":
				Gear.bev(b, Vector3(0, 1.13, .06), Vector3(1.24, .10, .13), .02, W, "stone"); Gear.bev(b, Vector3(0, 1.22, .11), Vector3(1.62, .09, .28), .025, W, "stone"); for s in [-1.0, 1.0]: Gear.bev(b, Vector3(s * .62, 1.02, .10), Vector3(.13, .32, .20), .035, W, "stone")
			if k == "up":
				b.tri(Vector3(-.78, 1.265, .10), Vector3(.78, 1.265, .10), Vector3(0, 1.58, .10), W, "stone")
				for s in [-1.0, 1.0]: b.xf = Transform3D(Basis(Vector3.BACK, -s * .385), Vector3(s * .40, 1.44, .13)); Gear.bev(b, Vector3.ZERO, Vector3(.92, .085, .28), .02, W, "stone")
				b.xf = Transform3D()
				b.ball(Vector3(0, 1.37, .11), .07, W, 8, "stone")
			else: Gear.bev(b, Vector3(0, 1.0, .07), Vector3(.15, .22, .14), .02, W, "stone")
		"sb": Gear.bev(b, Vector3(0, -.045, .075), Vector3(1, .08, .21), .02, W, "stone")
		"arf": # Bogenumrahmung: Einheit 1 x 1, Ursprung unten Mitte, Scheitel bei 1
			var y0 := .62
			for s in [-1.0, 1.0]: Gear.bev(b, Vector3(s * .555, y0 / 2, .035), Vector3(.11, y0, .12), .012, W, "stone"); Gear.bev(b, Vector3(s * .555, y0, .05), Vector3(.15, .04, .16), .012, W, "stone")
			for i in 14:
				var a := PI * i / 14; var e := PI * (i + 1) / 14; var p := Vector3(cos(a) * .5, y0 + sin(a) * .38, .09); var q := Vector3(cos(e) * .5, y0 + sin(e) * .38, .09); var P := Vector3(cos(a) * .61, y0 + sin(a) * .46, .09); var Q := Vector3(cos(e) * .61, y0 + sin(e) * .46, .09); var z := Vector3(0, 0, -.12)
				b.quad(p, P, Q, q, W, "stone"); b.quad(P, P + z, Q + z, Q, W, "stone"); b.quad(p + z, p, q, q + z, W, "stone")
			Gear.bev(b, Vector3(0, 1.03, .09), Vector3(.13, .13, .16), .02, W, "stone")
		"tafel": Gear.bev(b, Vector3(0, 0, .06), Vector3(1, 1, .12), .012, W, "sign")
		"later": # Wandlaterne
			Gear.bev(b, Vector3(0, .05, .02), Vector3(.10, .30, .04), .01, W, "iron"); b.rod(Vector3(0, .12, .03), Vector3(0, .30, .30), .014, W, 6, "iron"); b.rod(Vector3(0, .30, .30), Vector3(0, .30, .46), .014, W, 6, "iron"); b.rod(Vector3(0, -.05, .03), Vector3(0, .30, .40), .009, W, 5, "iron")
			b.lathe(Vector3(0, -.22, .46), [Vector2(.05, 0), Vector2(.10, .36)], W, 6, "white"); b.lathe(Vector3(0, .14, .46), [Vector2(.13, 0), Vector2(.12, .03), Vector2(.03, .14), Vector2(.0, .17)], W, 6, "iron"); b.lathe(Vector3(0, -.27, .46), [Vector2(.02, 0), Vector2(.055, .05)], W, 6, "iron")
		"sock": Gear.bev(b, Vector3(.5, .5, .015), Vector3(1, 1, .07), .012, W, "stone")
		"fuge": b.box(Vector3(.5, 0, .002), Vector3(1, .028, .008), W, "dark")
		"pil": # Pilaster: Einheit .4 breit, 1 hoch
			Gear.bev(b, Vector3(0, .5, .05), Vector3(.40, 1, .12), .014, W, "stone"); Gear.bev(b, Vector3(0, .975, .075), Vector3(.52, .05, .19), .012, W, "stone"); Gear.bev(b, Vector3(0, .02, .07), Vector3(.50, .04, .17), .012, W, "stone")
		"rail": # Gitter vor dem Fenster, Einheit 1.96 breit
			for y in [.06, .5, .92]: b.rod(Vector3(-.98, y, .12), Vector3(.98, y, .12), .015 if y > .9 else .011, W, 5, "iron")
			for i in 17: var x := -.96 + i * .12; b.rod(Vector3(x, .06, .12), Vector3(x, .92, .12), .008, W, 3, "iron"); if i < 16: b.rod(Vector3(x, .5, .12), Vector3(x + .12, .92, .12), .006, W, 3, "iron")
		"balg":
			Gear.bev(b, Vector3(0, -.10, .62), Vector3(1.96, .20, 1.24), .012, W, "white"); b.quad(Vector3(-.97, .04, 1.20), Vector3(.97, .04, 1.20), Vector3(.97, .98, 1.20), Vector3(-.97, .98, 1.20), W, "bglass"); b.quad(Vector3(.97, .04, 1.19), Vector3(-.97, .04, 1.19), Vector3(-.97, .98, 1.19), Vector3(.97, .98, 1.19), W, "bglass")
			b.rod(Vector3(-.98, 1.02, 1.2), Vector3(.98, 1.02, 1.2), .022, W, 6, "zinc"); for s in [-.97, 0.0, .97]: Gear.bev(b, Vector3(s, .5, 1.2), Vector3(.04, 1.04, .04), .006, W, "zinc")
			for s in [-.97, .97]: b.rod(Vector3(s, 1.02, 0), Vector3(s, 1.02, 1.2), .022, W, 6, "zinc")
		"bals":
			Gear.bev(b, Vector3(0, -.10, .48), Vector3(1.96, .20, 1.0), .035, W, "stone"); for s in [-.7, .0, .7]: Gear.bev(b, Vector3(s, -.42, .18), Vector3(.20, .46, .34), .05, W, "stone"); Gear.bev(b, Vector3(s, -.33, .48), Vector3(.20, .26, .40), .05, W, "stone")
			Gear.bev(b, Vector3(0, .05, .86), Vector3(1.96, .10, .20), .02, W, "stone"); Gear.bev(b, Vector3(0, .92, .86), Vector3(1.96, .12, .24), .03, W, "stone"); for i in 9: b.lathe(Vector3(-.88 + i * .22, .10, .86), [Vector2(.045, 0), Vector2(.075, .18), Vector2(.068, .30), Vector2(.032, .52), Vector2(.032, .64), Vector2(.05, .76)], W, 7, "stone")
		"gau": # Dachgaube: 1.4 breit, 1.5 hoch, Ursprung unten Mitte, Koerper laeuft ins Dach
			for s in [-1.0, 1.0]: Gear.bev(b, Vector3(s * .60, .72, -1.0), Vector3(.18, 1.44, 2.2), .012, W, "slate"); Gear.bev(b, Vector3(s * .59, .70, .10), Vector3(.15, 1.40, .10), .012, W, "stone")
			b.xf = Transform3D(Basis().scaled(Vector3(1.04, .68, 1)), Vector3(0, .74, .12)); pane(b, .5, .9, -.10); frame(b, .5, .9, -.06, .07); Gear.bev(b, Vector3(0, 0, -.05), Vector3(.08, 1.74, .05), .01, W, "white"); b.xf = Transform3D()
			Gear.bev(b, Vector3(0, .06, .12), Vector3(1.36, .10, .16), .015, W, "stone"); Gear.bev(b, Vector3(0, 1.42, .10), Vector3(1.44, .12, .22), .02, W, "stone"); b.tri(Vector3(-.76, 1.47, .14), Vector3(.76, 1.47, .14), Vector3(0, 1.88, .14), W, "stone")
			for s in [-1.0, 1.0]:
				var e := Vector3(s * .84, 1.45, .26); var r := Vector3(0, 1.93, .26); var zz := Vector3(0, 0, -2.5)
				if s > 0: b.quad(e, e + zz, r + zz, r, W, "slate")
				else: b.quad(e + zz, e, r, r + zz, W, "slate")
		"dglas":
			reveal(b, .62, 1.15, .22, "dark"); pane(b, .60, 1.13, -.18, "sglass"); frame(b, .62, 1.15, -.14, .06, "dark"); Gear.bev(b, Vector3(0, 0, -.13), Vector3(.06, 2.2, .06), .008, W, "dark"); Gear.bev(b, Vector3(0, .80, -.13), Vector3(1.18, .05, .06), .008, W, "dark"); for s in [-.09, .09]: b.rod(Vector3(s, -.45, -.07), Vector3(s, .25, -.07), .014, W, 8, "zinc")
			Gear.bev(b, Vector3(0, -1.17, .18), Vector3(1.4, .08, .44), .012, W, "granite")
	return b
static func mesh(k: String) -> ArrayMesh:
	mx.lock()
	if M.has(k): var r: ArrayMesh = M[k]; mx.unlock(); return r
	var p := "res://data/mesh/fac_%s.res" % k; var m: ArrayMesh
	if ResourceLoader.exists(p): m = load(p)
	else:
		var b := unit(k); var ar := []; ar.resize(Mesh.ARRAY_MAX); var v := PackedVector3Array(); var n := PackedVector3Array(); var u := PackedVector2Array(); var u2 := PackedVector2Array()
		for q in b.s: var s: Array = b.s[q]; v.append_array(s[0]); n.append_array(s[1]); u.append_array(s[3]); for i in s[0].size(): u2.append(Vector2(ID[q], 0))
		ar[Mesh.ARRAY_VERTEX] = v; ar[Mesh.ARRAY_NORMAL] = n; ar[Mesh.ARRAY_TEX_UV] = u; ar[Mesh.ARRAY_TEX_UV2] = u2; var st := SurfaceTool.new(); st.create_from_arrays(ar); st.index(); var im := ImporterMesh.new(); im.add_surface(Mesh.PRIMITIVE_TRIANGLES, st.commit_to_arrays()); im.generate_lods(30, 60, []); m = im.get_mesh(); DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path("res://data/mesh")); ResourceSaver.save(m, p, ResourceSaver.FLAG_COMPRESS); print("Bauteil ", k, " ", v.size() / 3, " Dreiecke")
	if not mt: mt = ShaderMaterial.new(); mt.shader = load("res://shaders/facade.gdshader"); mt.set_shader_parameter("nz", World.load_tex("res://assets/noise.png")); for i in 4: mt.set_shader_parameter(["tora", "torb", "kelc", "keld"][i], tor[i])
	m.surface_set_material(0, mt); M[k] = m; mx.unlock(); return m
# ---- Verteilung, muss zur Aufteilung in building.gdshader passen
static func boxes(cfg: Dictionary) -> Array:
	var B := []
	for s in cfg.get("sites", []):
		var n := Vector2(s.d[0], s.d[1]); var u := Vector2(n.y, -n.x); var x0: float = s.box[0]; var x1: float = s.box[1]; var d: float = s.box[2]; var o := Vector2(s.o[0], s.o[2]); var c := o + u * (x0 + x1) / 2 - n * (d / 2 + .12); var y: float = s.o[1]
		B.append([Vector4(c.x, c.y, u.x, u.y), Vector4((x1 - x0) / 2 + .1, d / 2 - .02, y - 2, y + s.h + .3)])
		for q in s.op: var e: Vector2 = o + u * q[0]; B.append([Vector4(e.x, e.y, u.x, u.y), Vector4(q[1] / 2, .6, y + q[2], y + q[3])])
	return B
static func insite(B: Array, c: Vector3) -> bool:
	for b in B:
		var q := Vector2(c.x - b[0].x, c.z - b[0].y)
		if absf(q.x * b[0].z + q.y * b[0].w) < b[1].x + .45 and absf(-q.x * b[0].w + q.y * b[0].z) < b[1].y + .6 and c.y > b[1].z - 1.0 and c.y < b[1].w + .9: return true
	return false
## von Fotos abgelesene Haeuser: Balkone, Markisen, Ladennamen
static var spec: Array = []
static var spec_on := false
static func _spec() -> void:
	mx.lock()
	if not spec_on:
		spec_on = true; var a := []
		for fn in ["haus", "fass"]:
			var t := FileAccess.get_file_as_string("res://data/bb/%s.json" % fn); var r = JSON.parse_string(t) if t != "" else null; if r is Array: a.append_array(r)
		if a.size():
			for q in a:
				var pl := PackedVector2Array(); for e in q.p: pl.append(Vector2(e[0], e[1]))
				var bb := Rect2(pl[0], Vector2.ZERO); for e in pl: bb = bb.expand(e)
				spec.append({"p": pl, "r": bb.grow(.5), "bal": q.get("bal"), "awn": q.get("awn"), "shop": q.get("shop"), "hide": q.get("hide", false)})
	mx.unlock()
static func at_house(c: Vector2, near: Array) -> Dictionary:
	for q in near: if (q.r as Rect2).has_point(c) and Geometry2D.is_point_in_polygon(c, q.p): return q
	return {}
## Vorab gerechnete Haeuser nach Foto (h_x_z.bin): alte Waende raus, neue mit echten Oeffnungen rein
static func inset(ar: Array) -> PackedVector3Array:
	# Verdeckungswaende etwas ins Haus ruecken, sonst verdeckt sich ein Haus selbst
	var v: PackedVector3Array = ar[Mesh.ARRAY_VERTEX].duplicate(); var n: PackedVector3Array = ar[Mesh.ARRAY_NORMAL]
	for i in v.size(): v[i] -= n[i] * .7
	return v
static func keep(ar: Array, hp: Pack) -> Array:
	# Kartenhaeuser ohne die, die nach Foto gebaut sind
	var o := ar.duplicate(); o[Mesh.ARRAY_INDEX] = hp.i32("ki"); return o
static func cells(hp: Pack, m: Material) -> Array:
	# Foto-Haeuser in 64-m-Stuecken; kleine Teile fallen erst in der Ferne weg
	var out := []; var hz := hp.i32("hz"); var v := hp.v3("hv"); var n := hp.v3("hn"); var u := hp.v2("hu"); var w := hp.v2("hw"); var c := hp.raw("hc"); var ix := hp.i32("hi")
	for k in range(0, hz.size(), 6):
		var a := hz[k]; var e := a + hz[k + 1]; var i := hz[k + 2]; var ar := []; ar.resize(Mesh.ARRAY_MAX)
		ar[Mesh.ARRAY_VERTEX] = v.slice(a, e); ar[Mesh.ARRAY_NORMAL] = n.slice(a, e); ar[Mesh.ARRAY_TEX_UV] = u.slice(a, e); ar[Mesh.ARRAY_TEX_UV2] = w.slice(a, e); ar[Mesh.ARRAY_CUSTOM0] = c.slice(a * 4, e * 4); ar[Mesh.ARRAY_INDEX] = ix.slice(i, i + hz[k + 3])
		var L := {}
		if hz[k + 4] > 0 and hz[k + 4] < hz[k + 3]: L[.5] = ix.slice(i, i + hz[k + 4])
		if hz[k + 5] > 0 and hz[k + 5] < hz[k + 4]: L[1.5] = ix.slice(i, i + hz[k + 5])
		var me := ArrayMesh.new(); me.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, ar, [], L, Mesh.ARRAY_CUSTOM_RGBA8_UNORM << Mesh.ARRAY_FORMAT_CUSTOM0_SHIFT)
		var mi := MeshInstance3D.new(); mi.mesh = me; mi.material_override = m; mi.ignore_occlusion_culling = true; mi.set_instance_shader_parameter("d3", 1.0); out.append(mi)
	return out
static func build(wl: Array, o: Vector3, SB: Array, shops: Array, hp: Pack = null) -> Node3D:
	_spec(); var near: Array = spec.filter(func(q): return (q.r as Rect2).intersects(Rect2(o.x - 30, o.z - 30, 572, 572))) if G.world.region == "bb" else []
	var C := {}; var L3 := []
	var put := func(k: String, p: Vector3, d: Vector3, n: Vector3, sx: float, sy: float, col: Color, c: Color) -> void:
		var ck := Vector3i(clampi(int((p.x - o.x) / CELL), 0, 11), clampi(int((p.z - o.z) / CELL), 0, 11), T.find(k))
		if not C.has(ck): C[ck] = PackedFloat32Array()
		C[ck].append_array([d.x * sx, 0, n.x, p.x, 0, sy, 0, p.y, d.z * sx, 0, n.z, p.z, col.r, col.g, col.b, 1, c.r, c.g, c.b, c.a])
	for w in wl:
		var st: int = w[4] / 8; var sv: int = w[4] % 8; var L: float = w[2]; var ev: float = w[3]; var P: Vector3 = w[0]; var n: Vector3 = w[1]; var d: Vector3 = w[7]; var col: Color = w[5]
		if st == 9 or st == 7 or L < 1.2 or ev < 1.8: continue
		var hs: Dictionary = {} if near.is_empty() else at_house(Vector2(P.x, P.z) + Vector2(d.x, d.z) * L * .5 - Vector2(n.x, n.z) * .5, near)
		if hs.get("hide", false): continue
		var old := st == 1 or st == 6; var kL := int(floor(L * 7.0)); var K := Color(hh(kL, sv), sv / 8.0, st / 16.0, 0)
		if old and ev > 5: put.call("eave", P + Vector3(0, ev, 0), d, n, L, 1.0, col, K); put.call("corn", P + Vector3(0, 4.3 if st == 6 else 4.0, 0), d, n, L, 1.0, col, K)
		if st in [0, 8] and ev > 2.6: put.call("gut", P + Vector3(0, ev, 0), d, n, L, 1.0, col, K)
		if L > 5.5 and ev > 5 and st in [0, 1, 6, 8]: put.call("pipe", P + d * .16, d, n, 1.0, ev - .1, col, K)
		if old and sv > 1 and L > 3:
			var y := .45 if st == 1 else 4.5
			while y + .9 < ev - .5: put.call("quoin", P + Vector3(0, y, 0), d, n, 1.0, 1.0, col, K); put.call("quoin", P + d * L + Vector3(0, y, 0), -d, n, 1.0, 1.0, col, K); y += .9
		if st == 4:
			if L > 2.2 and L < 7.5 and ev > 2.2: var hw := minf(L * .5 - .25, 2.6); put.call("garage", P + d * L * .5 + Vector3(0, 1.07, 0), d, n, hw, 1.0, col, K)
			continue
		var fh := 3.55 if old else 3.4 if st == 2 else 5.5 if st == 3 else 9.0 if st == 5 else 2.85; var gf := 4.3 if st == 6 else 4.0 if old else fh; var nf := floorf((ev - gf + .7) / fh)
		if nf > 0: fh = clampf((ev - gf - (.55 if old else .25)) / nf, fh * .8, fh * 1.25)
		var sp := 2.35 if old else 2.0 if st == 2 else 5.0 if st == 5 else 6.0 if st == 3 else 2.9 + .2 * sv; var N := int(floorf((L - .6) / sp)); if N < 1: continue
		var cw := L / N; var dr := int(floor(N * hh(kL, sv + 11))); var balrow := hh(kL, sv + 3)
		for f in range(0, int(maxf(nf, 0)) + 1):
			var y0 := 0.0 if f == 0 else gf + (f - 1) * fh; var cfh := gf if f == 0 else fh; if y0 + cfh > ev + .8: break
			if old and f >= 2: put.call("band", P + Vector3(0, y0, 0), d, n, L, 1.0, col, K)
			var bal := old and f >= 1 and sv < 6 and hh(f, sv * 31 + kL) > .45
			if hs.get("bal") is Array: bal = f >= 1 and L > 4.0 and (float(f) in hs.bal)
			for c in N:
				var B: Vector3 = P + d * ((c + .5) * cw) + Vector3(0, y0, 0); var id := hh(c + kL * 13, f + 7 * sv); var Q := Color(id, sv / 8.0, st / 16.0, cw / 10.0)
				if f <= 1 and SB.size():
					var isd := f == 0 and st != 6 and st != 3 and c == dr and L > 5.0
					var cy := 1.85 if st == 6 and f == 0 else 1.17 if isd else 1.64 if old else 4.6 if st == 5 else cfh - 1.2 if st == 3 else 1.85 if st == 2 else 1.58
					if insite(SB, B + Vector3(0, cy, 0)): continue
				if st == 6 and f == 0:
					if ev < 3.6: continue
					var hx := cw * .5 - .16; put.call("shop", B, d, n, hx, 1.0, col, Q); put.call("sign", B, d, n, cw * .5, 1.0, col, Color(K.r, sv / 8.0, .375, cw / 10.0)); var aw := hh(c + kL, 5) > .45; var ac := col; var as_ := .375
					if hs.has("awn"):
						aw = hs.awn is String and hs.awn != ""
						if aw: ac = Color(str(hs.awn)); as_ = .4375
					if aw: put.call("awn", B, d, n, cw * .5 - .06, 1.0, ac, Color(K.r, sv / 8.0, as_, cw / 10.0))
					if c == N / 2: L3.append([B + Vector3(0, 3.68, 0) + n * .19, atan2(n.x, n.z), L, hs.get("shop")])
					continue
				if f == 0 and st != 3 and c == dr and L > 5.0: put.call("door", B + Vector3(0, 1.17, 0), d, n, 1.0, 1.0, col, Q); continue
				if st == 5:
					if ev > 7.2: put.call("church", B + Vector3(0, 4.6, 0), d, n, 1.0, 1.0, col, Q)
					continue
				if old:
					var ar := f == 1 and sv > 4; if y0 + 2.75 > ev: continue
					put.call("arch" if ar else "old", B + Vector3(0, 1.64, 0), d, n, 1.0, 1.0, col, Q); if bal: put.call("balc", B + Vector3(0, .16, 0), d, n, 1.0, 1.0, col, Q)
				elif st == 2: put.call("wide", B + Vector3(0, 1.85, 0), d, n, cw * .5 - .14, 1.0, col, Q)
				elif st == 3: put.call("ind", B + Vector3(0, cfh - 1.2, 0), d, n, cw * .42, 1.0, col, Q)
				else: put.call("new", B + Vector3(0, 1.58, 0), d, n, 1.0, 1.0, col, Q); if sv < 3 or st == 8: put.call("shut", B + Vector3(0, 1.58, 0), d, n, 1.0, 1.0, col, Q)
	if hp:
		var pf := hp.f32("p"); var at := 0
		for r in hp.meta["r"]:
			var ck := Vector3i(int(r[0]), int(r[1]), int(r[2])); var m := int(r[3]) * 20; var sl := pf.slice(at, at + m); at += m
			if C.has(ck): (C[ck] as PackedFloat32Array).append_array(sl); sl = C[ck]
			C[ck] = sl
	var R := Node3D.new()
	if hp:
		for q in hp.meta["la"]:
			var tx := str(q[5]); if tx == "": continue
			var hh_: float = q[6] if q.size() > 6 else .5; var l := Label3D.new(); l.text = tx; l.font = Kit.font(700); l.font_size = 64; l.pixel_size = minf(hh_ * .74 / 46.0, maxf(.4, float(q[4]) * .94) / (tx.length() * 36.0)); l.position = Vector3(q[0], q[1], q[2]); l.rotation.y = q[3]; l.modulate = Color(str(q[7])) if q.size() > 7 else Color(.95, .93, .88); l.outline_size = 0; l.double_sided = false; l.shaded = true; l.visibility_range_end = 95; R.add_child(l)
	for k in C:
		var b: PackedFloat32Array = C[k]; var t: String = T[k.z]; var mm := MultiMesh.new(); mm.transform_format = MultiMesh.TRANSFORM_3D; mm.use_colors = true; mm.use_custom_data = true; mm.mesh = mesh(t); mm.instance_count = b.size() / 20; mm.buffer = b
		var mi := MultiMeshInstance3D.new(); mi.multimesh = mm; mi.visibility_range_end = FAR[t] + CELL * .5; mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON if t in ["awn", "balc"] else GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; R.add_child(mi)
	# echte Ladennamen aus der Karte auf die Schilder
	var used := {}
	for q in L3:
		var bn := ""; var bd := 13.0
		for s in shops:
			if priv(str(s.n)): continue
			var dd := Vector2(s.p[0] - q[0].x, s.p[1] - q[0].z).length(); if dd < bd and not used.has(s.n): bd = dd; bn = s.n
		if q[3] is String and q[3] != "" and not used.has(q[3]): bn = q[3]
		if bn == "": continue
		used[bn] = 1; var l := Label3D.new(); l.text = bn; l.font = Kit.font(700); l.font_size = 64; l.pixel_size = minf(.34 / 64.0, maxf(2.0, q[2] - .8) / (bn.length() * 34.0)); l.position = q[0]; l.rotation.y = q[1]; l.modulate = Color(.95, .93, .88); l.outline_size = 0; l.double_sided = false; l.shaded = true; l.visibility_range_end = 90; R.add_child(l)
	return R
## Praxen und Kanzleien tragen Namen echter Leute: nicht auf Schilder schreiben
static var _pr: RegEx
static func priv(t: String) -> bool:
	mx.lock()
	if not _pr: _pr = RegEx.create_from_string("(?i)\\bdr\\b|dr\\.|prof\\.|arzt|ärzt|praxis|psych|therap|heilpr|anwalt|anwält|kanzlei|notar|steuerb|hebamme|budapest")
	var r := _pr.search(t) != null; mx.unlock(); return r
