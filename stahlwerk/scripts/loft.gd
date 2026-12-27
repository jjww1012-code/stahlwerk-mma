class_name Loft
## Karosserie aus Querschnitten: weiche Flaechen, UV.x = Profil unten->oben, UV.y = Laengsposition in Metern
static func build(st: Array, prof: Callable, nz := 72, nu := 34) -> ArrayMesh:
	# st: Stuetzstellen [z, werte...] ; prof(werte) -> PackedVector2Array (x,y) rechte Haelfte unten->oben
	var P: Array = []; var z0: float = st[0][0]; var z1: float = st[-1][0]
	for i in nz + 1:
		var z := lerpf(z0, z1, i / float(nz)); var v := _at(st, z); var c: PackedVector2Array = _res(prof.call(v), nu); var row := PackedVector3Array(); for q in c: row.append(Vector3(q.x, q.y, z))
		P.append(row)
	var V := PackedVector3Array(); var N := PackedVector3Array(); var U := PackedVector2Array(); var I := PackedInt32Array()
	for s in [1.0, -1.0]:
		var b := V.size()
		for i in nz + 1:
			for j in nu + 1:
				var p: Vector3 = P[i][j]; var dz: Vector3 = P[mini(i + 1, nz)][j] - P[maxi(i - 1, 0)][j]; var du: Vector3 = P[i][mini(j + 1, nu)] - P[i][maxi(j - 1, 0)]; var n := du.cross(dz).normalized(); if n.x * p.x < -.001 and absf(n.x) > .5: n = -n
				if j >= nu - 1 and n.y < 0: n = -n
				V.append(Vector3(p.x * s, p.y, p.z)); N.append(Vector3(n.x * s, n.y, n.z)); U.append(Vector2(j / float(nu), p.z))
		for i in nz: for j in nu:
			var a := b + i * (nu + 1) + j; var c := a + 1; var d := a + nu + 1; var e := d + 1
			if s > 0: I.append_array([a, d, c, c, d, e])
			else: I.append_array([a, c, d, c, e, d])
	# Kappen vorn und hinten
	for k in [0, nz]:
		var b := V.size(); var row: PackedVector3Array = P[k]; var nn := Vector3(0, 0, -1 if k == 0 else 1); var cy := 0.0; for q in row: cy += q.y / row.size()
		V.append(Vector3(0, cy, row[0].z)); N.append(nn); U.append(Vector2(-1, row[0].z))
		for s in [1.0, -1.0]: for q in row: V.append(Vector3(q.x * s, q.y, q.z)); N.append(nn); U.append(Vector2(-1, q.z))
		for h in 2: for j in row.size() - 1:
			var a := b + 1 + h * row.size() + j; if (h == 0) == (k == 0): I.append_array([b, a, a + 1])
			else: I.append_array([b, a + 1, a])
	var ar := []; ar.resize(Mesh.ARRAY_MAX); ar[0] = V; ar[1] = N; ar[4] = U; ar[Mesh.ARRAY_INDEX] = I; var m := ArrayMesh.new(); m.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, ar); return m
static func _at(st: Array, z: float) -> Array:
	var i := 0; while i < st.size() - 2 and z > st[i + 1][0]: i += 1
	var a: Array = st[i]; var b: Array = st[i + 1]; var t: float = clampf((z - a[0]) / (b[0] - a[0]), 0, 1); var p: Array = st[maxi(i - 1, 0)]; var q: Array = st[mini(i + 2, st.size() - 1)]; var o := []
	for k in range(1, a.size()):
		var h: float = b[0] - a[0]; var ma: float = (b[k] - p[k]) / maxf(.001, b[0] - p[0]) if i > 0 else (b[k] - a[k]) / h; var mb: float = (q[k] - a[k]) / maxf(.001, q[0] - a[0]) if i < st.size() - 2 else (b[k] - a[k]) / h; if (b[k] - a[k]) * ma <= 0: ma = 0
		if (b[k] - a[k]) * mb <= 0: mb = 0
		var lim: float = 3 * absf((b[k] - a[k]) / h); ma = clampf(ma, -lim, lim); mb = clampf(mb, -lim, lim); var t2 := t * t; var t3 := t2 * t; o.append((2 * t3 - 3 * t2 + 1) * a[k] + (t3 - 2 * t2 + t) * h * ma + (-2 * t3 + 3 * t2) * b[k] + (t3 - t2) * h * mb)
	return o
## Kurve durch die Punkte, gleichmaessig pro Abschnitt
static func _res(c: PackedVector2Array, n: int) -> PackedVector2Array:
	var o := PackedVector2Array(); var s := c.size() - 1
	for i in n + 1:
		var f := i / float(n) * s; var k := mini(int(f), s - 1); var t := f - k; o.append(c[k].cubic_interpolate(c[k + 1], c[maxi(k - 1, 0)], c[mini(k + 2, s)], t * .999) if k > 1 else c[k].lerp(c[k + 1], t))
	return o
## Profil fuer Autos: [Boden, Schulterhoehe, Dachhoehe, halbe Breite, halbe Dachbreite]
static func car(v: Array) -> PackedVector2Array:
	var yb: float = v[0]; var ys: float = v[1]; var yt: float = v[2]; var w: float = v[3]; var r: float = v[4]; var m := lerpf(yb, ys, .45)
	return PackedVector2Array([Vector2(0, yb), Vector2(w * .90, yb), Vector2(w * .985, yb + .06), Vector2(w, m), Vector2(w * .985, lerpf(m, ys, .6)), Vector2(w * .93, ys), Vector2(lerpf(w * .9, r, .35), lerpf(ys, yt, .33)), Vector2(lerpf(w * .9, r, .75), lerpf(ys, yt, .72)), Vector2(r, lerpf(ys, yt, .94)), Vector2(r * .6, yt), Vector2(0, yt + .008)])
const SPORT := [[-2.27, .42, .74, .76, .74, .60], [-2.20, .34, .84, .86, .89, .62], [-1.90, .24, .90, .94, .97, .62], [-1.38, .17, .90, 1.03, 1.005, .58], [-.80, .15, .82, 1.15, .97, .56], [-.15, .14, .79, 1.215, .935, .57], [.30, .14, .77, 1.16, .93, .58], [.95, .14, .76, .86, .945, .66], [1.38, .15, .77, .79, .985, .68], [1.80, .16, .67, .69, .95, .62], [2.12, .18, .53, .555, .82, .55], [2.27, .23, .42, .43, .60, .42]]
const SEDAN := [[-2.25, .40, .86, .90, .78, .60], [-2.18, .30, .98, 1.02, .87, .62], [-1.5, .20, 1.00, 1.12, .92, .60], [-1.0, .18, .98, 1.40, .92, .56], [-.2, .18, .95, 1.47, .92, .58], [.35, .18, .93, 1.42, .92, .58], [1.0, .18, .91, .99, .92, .68], [1.8, .20, .84, .86, .90, .66], [2.12, .24, .74, .76, .82, .6], [2.22, .32, .62, .64, .70, .5]]
const HATCH := [[-1.98, .40, .92, 1.0, .78, .55], [-1.92, .28, .98, 1.22, .86, .58], [-1.55, .20, .98, 1.46, .89, .57], [-.4, .18, .95, 1.52, .89, .58], [.3, .18, .93, 1.45, .89, .58], [.95, .18, .92, 1.02, .89, .66], [1.6, .20, .86, .88, .88, .64], [1.92, .24, .74, .76, .8, .58], [2.0, .32, .62, .64, .70, .5]]
const VAN := [[-2.45, .40, 1.1, 1.9, .88, .74], [-2.38, .26, 1.15, 2.0, .95, .78], [-1.0, .2, 1.15, 2.04, .97, .78], [1.0, .2, 1.12, 2.0, .97, .76], [1.45, .2, 1.10, 1.72, .97, .74], [1.95, .2, 1.05, 1.16, .96, .72], [2.35, .24, .9, .94, .9, .66], [2.46, .34, .7, .72, .8, .6]]
