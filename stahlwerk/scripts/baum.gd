class_name Baum extends RefCounted
## Baummodelle: verzweigter Stamm + Aeste als Geometrie, Laub als Zweigkarten (assets/flora2.png, shaders/leaf2.gdshader)
## Arten: 0 Fichte, 1 Buche, 2 Linde (v 0) / Kastanie (v 1), 3 Busch (v 1: Rhododendron), 4 Weisstanne (v 1: Douglasie), 5 Platane gestutzt, 6 Birke, 7 Ahorn
## Vertexfarbe: rgb = Selbstverschattung, a = Windstaerke (0 = Rinde). Ursprung = Stammfuss, y nach oben, Meter.
const N := 8
## Hoehe je Art = Kantenlaenge des Fernbilds in Metern (Busch: 1.9 m hoch, aber 2.7 m breites Bild)
const H := [22.0, 17.0, 14.0, 2.7, 26.0, 11.0, 15.0, 14.5]
const PX := 1.0 / 2048.0
## Zweige in flora2.png: [x, y, Breite, Hoehe] in Pixeln, Zweigansatz unten Mitte
const ZWEIG := [[0, 0, 512, 512], [512, 0, 512, 512], [1024, 0, 512, 512], [1536, 0, 256, 256], [0, 512, 512, 512], [512, 512, 512, 512], [1024, 512, 512, 512], [1536, 512, 512, 512]]
const KASTANIE := [1536, 1024, 512, 512]
const BUSCH2 := [1792, 0, 256, 256]
const RHODO := [1536, 256, 256, 256]
const RHODO_BLUETE := [1792, 256, 256, 256]
## Rinde der Art t: Streifen x = t * 192, y = 1024, 192 x 1024 (waagrecht kachelbar)
## Gras und Blumenwiese fuer Flora (Karte 2 : 1)
const GRAS := Rect2(.7520, .8770, .2460, .1225)
const BLUMEN := Rect2(.7520, .7520, .2460, .1225)
class Bau:
	var v := PackedVector3Array()
	var n := PackedVector3Array()
	var u := PackedVector2Array()
	var c := PackedColorArray()
	var ix := PackedInt32Array()
	var s := 1
	var tubes := []
	var cards := []
	var cc := Vector3.ZERO
	var cr := Vector3.ONE
	var cone := false
	var h := 1.0
static func mesh(t: int, v: int) -> ArrayMesh:
	return _fertig(_bau(t, v, 0))
static func mesh_lod(t: int, v: int) -> ArrayMesh:
	return _fertig(_bau(t, v, 1))
static func _fertig(b: Bau) -> ArrayMesh:
	var ar := []
	ar.resize(Mesh.ARRAY_MAX)
	ar[Mesh.ARRAY_VERTEX] = b.v
	ar[Mesh.ARRAY_NORMAL] = b.n
	ar[Mesh.ARRAY_TEX_UV] = b.u
	ar[Mesh.ARRAY_COLOR] = b.c
	ar[Mesh.ARRAY_INDEX] = b.ix
	var m := ArrayMesh.new()
	m.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, ar)
	return m
## Loser Laubballen (80 Dreiecke, Radius ca. 1.2 m, y -0.2 bis 1.7) mit dem Laub der Art t: Ersatz fuer den alten Flora.kinds[3]
static func ball(t: int) -> ArrayMesh:
	return _fertig(_ball(t))
#--- Anbindung an Flora ---
const R_NAH := 49.0 # Listenradius volle Modelle (Shader blendet bei 33..38 m um, Rest = Laufweg + Kameraabstand)
const R_FERN := 96.0 # Fernmodelle (Shader blendet bei 79..85 m zum Fernbild)
const R_SCHATTEN := 78.0
static func laubmat(ein: Vector2, aus: Vector2) -> ShaderMaterial:
	var m := ShaderMaterial.new()
	m.shader = load("res://shaders/leaf2.gdshader")
	m.set_shader_parameter("tex", World.load_tex("res://assets/flora2.png"))
	m.set_shader_parameter("ein", ein)
	m.set_shader_parameter("aus", aus)
	return m
## fuer einzeln gesetzte Baeume (Flora.kinds): Fichte, Buche, Kastanie, Laubballen, sparsame Modelle ohne Ueberblendung
static func einzeln() -> Array[ArrayMesh]:
	var L: Array[ArrayMesh] = [mesh_lod(0, 0), mesh_lod(1, 0), mesh_lod(2, 1), ball(3)]
	var lm := laubmat(Vector2(-2, -1), Vector2(100000, 100001))
	for m in L: m.surface_set_material(0, lm)
	return L
## 48 MultiMeshes: 0-15 nah, 16-31 fern, 32-47 nur Schatten; Platz = Art * 2 + Variante
static func knoten(eltern: Node3D) -> Array[MultiMeshInstance3D]:
	var L: Array[MultiMeshInstance3D] = []
	var nah := laubmat(Vector2(-2, -1), Vector2(33, 38))
	var fern := laubmat(Vector2(33, 38), Vector2(79, 85))
	var frei := laubmat(Vector2(-2, -1), Vector2(100000, 100001))
	for k in 48:
		var me: Mesh
		if k < 16: me = mesh(k >> 1, k & 1)
		elif k < 32: me = mesh_lod((k - 16) >> 1, k & 1)
		else: me = L[k - 16].multimesh.mesh
		var i := MultiMeshInstance3D.new()
		i.multimesh = MultiMesh.new()
		i.multimesh.transform_format = MultiMesh.TRANSFORM_3D
		i.multimesh.mesh = me
		i.material_override = nah if k < 16 else (fern if k < 32 else frei)
		i.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_SHADOWS_ONLY if k >= 32 else GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		i.custom_aabb = AABB(Vector3(-20000, -100, -20000), Vector3(40000, 2000, 40000))
		i.visible = false
		eltern.add_child(i)
		L.append(i)
	return L
## zellen: PackedFloat32Arrays mit je 5 Werten [x, y, z, Skala, Art]; p = Spielerposition
static func verteile(mm: Array[MultiMeshInstance3D], zellen: Array, p: Vector3) -> void:
	var L := []
	for k in 48: L.append(PackedFloat32Array())
	for q in zellen:
		var cell: PackedFloat32Array = q
		for i in range(0, cell.size(), 5):
			var e := Vector2(cell[i] - p.x, cell[i + 2] - p.z).length()
			if e > R_FERN: continue
			var ty := int(cell[i + 4])
			var a := fposmod(cell[i] * 3.7, TAU)
			var s := cell[i + 3]
			var sa := sin(a) * s
			var ca := cos(a) * s
			var k := ty * 2 + variante(cell[i], cell[i + 2], ty)
			var tf := PackedFloat32Array([ca, 0, sa, cell[i], 0, s, 0, cell[i + 1] - .1, -sa, 0, ca, cell[i + 2]])
			if e < R_NAH: L[k].append_array(tf)
			if e > 22.0: L[16 + k].append_array(tf)
			if e < R_SCHATTEN: L[32 + k].append_array(tf)
	for k in 48:
		var m := mm[k].multimesh
		var b: PackedFloat32Array = L[k]
		var n := int(b.size() / 12.0)
		mm[k].visible = n > 0
		if m.instance_count < n: m.instance_count = n + 60
		if n > 0:
			b.resize(m.instance_count * 12)
			m.buffer = b
		m.visible_instance_count = n
#--- ab hier auch als Python lauffaehig (Vorschau) ---
static func _r(b: Bau, a: float, c: float) -> float:
	b.s = (b.s * 1103515245 + 12345) & 0x7fffffff
	return a + (c - a) * float(b.s >> 8) / 8388607.0
static func _rv(b: Bau) -> Vector3:
	var y := _r(b, -1.0, 1.0)
	var a := _r(b, 0.0, TAU)
	var q := sqrt(maxf(0.0, 1.0 - y * y))
	return Vector3(cos(a) * q, y, sin(a) * q)
static func _bau(t: int, v: int, lod: int) -> Bau:
	var b := Bau.new()
	b.s = 9173 + t * 7919 + v * 104729
	b.h = H[t] if t != 3 else 1.9
	for i in 5: _r(b, 0.0, 1.0)
	if t == 0 or t == 4: _nadelbaum(b, t, v)
	elif t == 3: _busch(b, v)
	else: _laubbaum(b, t, v)
	for q in b.tubes: _tube(b, q[0], q[1], q[2], q[3], t, lod)
	var ziel := 200
	if lod == 1:
		var frei := 496 - int(b.ix.size() / 3.0)
		ziel = int(frei / 2.0)
	var nk := b.cards.size()
	var schritt := maxf(1.0, float(nk) / float(ziel)) if lod == 1 else 1.0
	var gr := pow(schritt, .40) if lod == 1 else 1.0
	var pos := 0.0
	while int(pos) < nk:
		var k: Array = b.cards[int(pos)]
		_karte(b, k[0], k[1], k[2], k[3], k[4], gr)
		pos += schritt
	return b
## Selbstverschattung: innen und unten dunkel, aussen und oben hell
static func _ao(b: Bau, p: Vector3) -> float:
	var r := 0.0
	var y := 0.0
	if b.cone:
		y = clampf(p.y / b.h, 0.0, 1.0)
		r = Vector2(p.x, p.z).length() / maxf(.35, b.cr.x * (1.02 - y))
		r = clampf(r, 0.0, 1.0)
		return lerpf(.34, 1.0, smoothstep(.10, .95, r)) * lerpf(.80, 1.06, y)
	var d := (p - b.cc) / b.cr
	r = clampf(d.length(), 0.0, 1.1)
	y = clampf(d.y * .5 + .5, 0.0, 1.0)
	return lerpf(.38, 1.0, smoothstep(.30, 1.02, r)) * lerpf(.70, 1.08, y)
static func _aussen(b: Bau, p: Vector3) -> Vector3:
	if b.cone: return (Vector3(p.x, 0, p.z).normalized() + Vector3(0, .45, 0)).normalized()
	var d := (p - b.cc) / b.cr
	return (d / b.cr * b.cr.x + Vector3(0, .12, 0)).normalized()
## Rohr entlang der Punkte P mit Radien R. art: 0 Stamm (Wurzelanlauf), 1 Hauptast, 2 Zweig
static func _tube(b: Bau, P0: Array, R0: Array, k0: int, art: int, t: int, lod: int) -> void:
	if lod == 1 and art == 2: return
	var P := P0
	var R := R0
	var k := k0
	if lod == 1:
		P = []
		R = []
		var m := P0.size() - 1
		var idx := [0, 1, int(m * .5), m] if art == 0 else [0, m]
		k = 5 if art == 0 else 3
		for i in idx:
			P.append(P0[i])
			R.append(R0[i])
	var n := P.size()
	var x := Vector3(1, 0, 0)
	var vv := .02 + .3 * absf(sin(float(b.v.size())))
	var ri := 1.0
	var alt := -1
	for i in n:
		var p: Vector3 = P[i]
		var r: float = R[i]
		var p0: Vector3 = P[maxi(i - 1, 0)]
		var p1: Vector3 = P[mini(i + 1, n - 1)]
		var d := (p1 - p0).normalized()
		if absf(d.x) > .95 and i == 0: x = Vector3(0, 0, 1)
		x = (x - d * d.dot(x)).normalized()
		var z := x.cross(d)
		if i > 0:
			var dv := (p - p0).length() / 5.0
			if vv + dv * ri > .985 or vv + dv * ri < .015: ri = -ri
			vv = clampf(vv + dv * ri, .015, .985)
		var sh := lerpf(.62, 1.0, clampf(_ao(b, p), 0.0, 1.0))
		if p.y < b.cc.y - b.cr.y or b.cone: sh = maxf(sh, .86)
		if art == 0 and i == 0: sh = .70
		var spitz := i == n - 1 and r < .012
		var neu := b.v.size()
		var ub := clampf(PI * r / .94, .10, .96)
		for j in (1 if spitz else k):
			var a := TAU * j / k
			var nr := x * cos(a) + z * sin(a)
			var rr := r
			if art == 0 and p.y < .5: rr = r * (1.0 + .22 * (1.0 - p.y / .5) * cos(a * 2.0 + b.h) * cos(a * 3.0 + 1.0))
			b.v.append(p + nr * rr)
			b.n.append(d if spitz else nr)
			var uu := (1.0 - absf(2.0 * j / k - 1.0)) * ub + .02
			b.u.append(Vector2((t + uu) * 192.0 * PX, .5 + vv * .5))
			b.c.append(Color(sh, sh, sh, 0))
		if alt >= 0:
			for j in k:
				var j1 := (j + 1) % k
				if spitz: b.ix.append_array([alt + j, neu, alt + j1])
				else: b.ix.append_array([alt + j, neu + j, neu + j1, alt + j, neu + j1, alt + j1])
		alt = neu
## Zweigkarte vormerken: Ansatz o, Laengsvektor y, Quervektor x, UV-Bereich, Helligkeit
static func _k(b: Bau, o: Vector3, y: Vector3, x: Vector3, uv: Array, hell: float) -> void:
	b.cards.append([o, y, x, uv, hell])
static func _karte(b: Bau, o: Vector3, y: Vector3, x: Vector3, uv: Array, hell: float, gr: float) -> void:
	var neu := b.v.size()
	var fl := x.cross(y).normalized()
	var mi := o + y * .5
	if gr > 1.0:
		# Fernmodell: groessere Karten nach innen ruecken, damit der Umriss gleich bleibt
		var au := _aussen(b, mi)
		if b.cone: au = Vector3(au.x, .25, au.z)
		mi -= au * y.length() * (gr - 1.0) * .50
	if fl.dot(_aussen(b, mi)) < 0: fl = -fl
	for j in 4:
		var fx := 0.0 if (j == 0 or j == 3) else 1.0
		var fy := 0.0 if j < 2 else 1.0
		var p := mi + y * ((fy - .5) * gr) + x * ((fx - .5) * gr)
		var nr := (_aussen(b, p) + fl * .35).normalized()
		var sh := _ao(b, p) * hell
		b.v.append(p)
		b.n.append(nr)
		b.u.append(Vector2((float(uv[0]) + 4.0 + fx * (float(uv[2]) - 8.0)) * PX, (float(uv[1]) + 3.0 + (1.0 - fy) * (float(uv[3]) - 6.0)) * PX))
		b.c.append(Color(sh * lerpf(1.03, .97, b.s % 7 / 6.0), sh, sh * .96, lerpf(.30, 1.0, fy)))
	b.ix.append_array([neu, neu + 1, neu + 2, neu, neu + 2, neu + 3])
static func _bez(a: Vector3, c: Vector3, e: Vector3, n: int) -> Array:
	var P := []
	for i in n + 1:
		var f := float(i) / n
		P.append(a.lerp(c, f).lerp(c.lerp(e, f), f))
	return P
static func _auf(P: Array, f: float) -> Vector3:
	var g := clampf(f, 0.0, .9999) * (P.size() - 1)
	var i := int(g)
	var a: Vector3 = P[i]
	var c: Vector3 = P[i + 1]
	return a.lerp(c, g - i)
static func _radien(r0: float, r1: float, n: int, e: float) -> Array:
	var R := []
	for i in n + 1: R.append(lerpf(r0, r1, pow(float(i) / n, e)))
	return R
static func _stamm(b: Bau, oben: float, r0: float, r1: float, schief: float, k: int, n: int) -> Array:
	var P := [Vector3(0, -.25, 0), Vector3(0, .12, 0), Vector3(0, .55, 0)]
	var R := [r0 * 1.75, r0 * 1.42, r0 * 1.08]
	var a := _r(b, 0.0, TAU)
	var a2 := a + _r(b, 1.5, 3.5)
	for i in n:
		var f := float(i + 1) / n
		var y := lerpf(.55, oben, f)
		var q := sin(f * PI * .9) * schief
		var q2 := sin(f * TAU * .8) * schief * .45
		P.append(Vector3(cos(a) * q + cos(a2) * q2, y, sin(a) * q + sin(a2) * q2))
		R.append(lerpf(r0, r1, pow(f, .85)))
	b.tubes.append([P, R, k, 0])
	return P
static func _amstamm(P: Array, y: float) -> Vector3:
	for i in P.size() - 1:
		var a: Vector3 = P[i]
		var c: Vector3 = P[i + 1]
		if y <= c.y: return a.lerp(c, clampf((y - a.y) / (c.y - a.y), 0.0, 1.0))
	return P[P.size() - 1]
## Kronenradius (0..1) auf Kronenhoehe f (0 unten, 1 oben)
static func _form(t: int, v: int, f: float) -> float:
	var g := clampf(f, 0.0, 1.0)
	if t == 6: g = pow(g, .80)
	elif t == 1: g = pow(g, .86)
	elif t == 2: g = pow(g, .78 if v == 0 else .92)
	elif t == 5: g = pow(g, 1.12)
	var e := 2.5
	if t == 6: e = 1.9
	elif t == 5: e = 2.8
	return pow(maxf(0.0, 1.0 - pow(absf(2.0 * g - 1.0), e)), 1.0 / e)
static func _laubbaum(b: Bau, t: int, v: int) -> void:
	# [Kronenansatz, Kronenradius, Stammradius, Hauptaeste, Seitenzweige, Kartengroesse, Karten je Stelle, Anstieg, Schiefe, Haengen]
	var p: Array = [6, 5.0, .34, 14, 3, 1.95, 4, .30, .25, .0]
	if t == 1: p = [3.6, 5.3, .36, 15, 3, 1.90, 5, .26, .25, .05] if v == 0 else [4.6, 4.7, .33, 14, 3, 1.90, 5, .30, .40, .05]
	elif t == 2: p = [2.7, 4.6, .32, 14, 3, 1.75, 5, .24, .20, .12] if v == 0 else [2.9, 5.0, .38, 13, 3, 2.00, 5, .22, .15, .15]
	elif t == 5: p = [3.2, 5.0, .40, 8, 5, 1.75, 5, .40, .16, .0] if v == 0 else [3.4, 4.5, .36, 7, 6, 1.75, 5, .42, .28, .0]
	elif t == 6: p = [3.0, 3.1, .17, 18, 3, 1.55, 3, .34, .45, .80] if v == 0 else [3.6, 2.8, .16, 17, 3, 1.60, 3, .36, .70, .85]
	elif t == 7: p = [2.8, 4.7, .29, 14, 3, 1.80, 5, .30, .22, .0] if v == 0 else [3.3, 4.3, .27, 13, 3, 1.80, 5, .32, .35, .0]
	var y0: float = p[0]
	var rad: float = p[1]
	var r0: float = p[2]
	var na: int = p[3]
	var nz: int = p[4]
	var kg: float = p[5]
	var nk: int = p[6]
	var rise: float = p[7]
	var hang: float = p[9]
	var h := b.h
	var uv: Array = KASTANIE if t == 2 and v == 1 else ZWEIG[t]
	b.cc = Vector3(0, (y0 + h) * .5, 0)
	b.cr = Vector3(rad, (h - y0) * .5, rad)
	var top := lerpf(y0, h, .80)
	if t == 5: top = y0 + .45
	var S := _stamm(b, top, r0, r0 * (.72 if t == 5 else .16), p[8], 9 if r0 > .25 else 7, 3 if t == 5 else 6)
	var ri := rad - kg * .42
	var az := _r(b, 0.0, TAU)
	for i in na:
		var f := (i + .35) / na
		var ys := lerpf(y0 * .92, top * .97, pow(f, .92))
		if t == 5: ys = lerpf(y0 - .5, top, f)
		az += 2.39996 + _r(b, -.35, .35)
		if t == 5: az = TAU * i / na + _r(b, -.25, .25)
		var a := _amstamm(S, ys)
		var fe := clampf((ys - y0) / (h - y0) + rise * _r(b, .55, 1.25), .10, .93)
		if t == 5: fe = _r(b, .30, .44)
		var L := ri * _form(t, v, fe) * _r(b, .74, .98)
		if t == 5: L = ri * _r(b, .52, .68) if i > 0 else .5
		var e := Vector3(a.x * .5 + cos(az) * L, lerpf(y0, h - kg * .5, fe), a.z * .5 + sin(az) * L)
		if t == 5 and i == 0: e.y = lerpf(y0, h, .50)
		var m := a.lerp(e, .5) + Vector3(0, (e - a).length() * (.13 if hang > .5 or t == 5 else -.10), 0) + _rv(b) * .22
		var ns := 4 if t == 5 else 3
		var P := _bez(a, m, e, ns)
		var rs := lerpf(r0, r0 * .22, clampf((ys - .5) / (top - .5), 0.0, 1.0)) * .46 + .015
		var R := _radien(rs, .010, ns, .8)
		if t == 5: R = [rs * 1.35, rs * 1.1, rs * .95, rs * .85, rs * 1.25]
		b.tubes.append([P, R, 6 if t == 5 else 4, 1])
		var ton := _r(b, .90, 1.09)
		# Seitenzweige
		for j in nz:
			var q := .34 + .56 * (j + _r(b, .1, .9)) / nz
			var da := (1.0 if (i + j) % 2 == 0 else -1.0) * _r(b, .55, 1.15)
			if t == 5:
				q = .99
				da = _r(b, -1.5, 1.5)
			var a2 := _auf(P, q)
			var fr := clampf((a2.y - y0) / (h - y0) + _r(b, -.10, .26), .06, .96)
			var rz := ri * _form(t, v, fr) * _r(b, .80, 1.04)
			if t == 5:
				fr = _r(b, .50, .95)
				rz = ri * _form(t, v, fr) * _r(b, .35, 1.0)
			var e2 := Vector3(cos(az + da) * rz, lerpf(y0, h - kg * .45, fr), sin(az + da) * rz)
			var mx := rad * (.62 if t != 5 else .85)
			var w := e2 - a2
			if w.length() > mx: e2 = a2 + w.normalized() * mx
			if hang > .5: e2.y -= .5
			var P2 := _bez(a2, a2.lerp(e2, .5) + Vector3(0, .22 + hang * .5, 0), e2, 2)
			b.tubes.append([P2, _radien(maxf(.022, rs * .36), .008, 2, 1.0), 3, 2])
			for g in 3: _laub(b, _auf(P2, .30 + .35 * g), (e2 - a2).normalized(), kg, nk if g > 0 else nk - 1, uv, ton, hang)
		if t != 5:
			for g in 2: _laub(b, _auf(P, .66 + .34 * g), (e - m).normalized(), kg, nk, uv, ton, hang)
	if t != 5:
		var sp: Vector3 = S[S.size() - 1]
		var P3 := [sp, sp + Vector3(.1, (h - kg * .7 - sp.y) * .5, .05), Vector3(sp.x * .8, h - kg * .75, sp.z * .8)]
		b.tubes.append([P3, [r0 * .16, r0 * .09, .008], 3, 2])
		for g in 3: _laub(b, _auf(P3, .3 + .35 * g), Vector3.UP, kg, nk + 1, uv, 1.05, hang * .4)
## Buendel von nk Zweigkarten an Punkt p, Hauptrichtung d
static func _laub(b: Bau, p: Vector3, d: Vector3, kg: float, nk: int, uv: Array, ton: float, hang: float) -> void:
	for i in nk:
		var au := _aussen(b, p)
		var y := (d * .55 + au * .55 + _rv(b) * .95 + Vector3(0, .12, 0)).normalized()
		if hang > .5: y = (Vector3(0, -1.0, 0) * hang + au * .35 + _rv(b) * .42).normalized()
		elif hang > 0: y = (y - Vector3(0, hang * 1.6, 0)).normalized()
		var fl := (au * .9 + _rv(b) * .9 + Vector3(0, .35, 0)).normalized()
		var x := y.cross(fl)
		if x.length() < .15: x = y.cross(Vector3(.3, .2, .9))
		x = x.normalized()
		var g := kg * _r(b, .78, 1.18)
		var o := p - y * g * .22 + _rv(b) * .12
		var top := maxf(o.y, o.y + y.y * g) + absf(x.y) * g * .5
		if top > b.h: o.y -= top - b.h
		_k(b, o, y * g, x * (g if _r(b, 0.0, 1.0) < .5 else -g), uv, ton * _r(b, .93, 1.07))
static func _busch(b: Bau, v: int) -> void:
	var h := b.h
	b.cc = Vector3(0, h * .40, 0)
	b.cr = Vector3(1.0, h * .58, 1.0)
	var kg := .56 if v == 0 else .60
	for i in 9:
		var az := i * 2.39996 + _r(b, -.3, .3)
		var f := (i + .5) / 9.0
		var L := sqrt(f) * .58
		var e := Vector3(cos(az) * L, lerpf(h * .68, h * .24, pow(f, 1.25)), sin(az) * L)
		var a := Vector3(cos(az) * .12, -.1, sin(az) * .12)
		var P := _bez(a, Vector3(e.x * .35, e.y * .6, e.z * .35), e, 3)
		b.tubes.append([P, _radien(.035, .008, 3, 1.0), 3, 1])
		var ton := _r(b, .90, 1.10)
		for j in 3:
			var e2 := e + Vector3(cos(az + (j - 1) * 1.2) * .26, _r(b, -.40, .16), sin(az + (j - 1) * 1.2) * .26)
			var P2 := _bez(_auf(P, .45 + .2 * j), e.lerp(e2, .3), e2, 2)
			b.tubes.append([P2, _radien(.016, .006, 2, 1.0), 3, 2])
			for g in 3:
				var uv: Array = ZWEIG[3] if (g + j) % 2 == 0 else BUSCH2
				var q := _auf(P2, .3 + .35 * g)
				if v == 1: uv = RHODO_BLUETE if (g == 2 and j != 1) or _r(b, 0.0, 1.0) < .25 else RHODO
				_laub(b, q, (e2 - a).normalized(), kg, 4, uv, ton, 0.0)
	# unten herum geschlossen
	for i in 20:
		var az := TAU * i / 20.0
		var q := Vector3(cos(az), 0, sin(az)) * _r(b, .56, .76)
		q.y = _r(b, .0, .30)
		for j in 2:
			var aus := Vector3(cos(az + _r(b, -.4, .4)), 0, sin(az + _r(b, -.4, .4))).normalized()
			var y := (Vector3(0, 1, 0) + aus * _r(b, .1, .7) + _rv(b) * .3).normalized()
			_k(b, q + Vector3(0, .35 * j - .2, 0), y * kg * 1.15, y.cross(aus).normalized() * kg * 1.15, ZWEIG[3] if v == 0 else RHODO, 1.0)
	for i in b.cards.size():
		var k: Array = b.cards[i]
		var o: Vector3 = k[0]
		var y: Vector3 = k[1]
		if o.y < -.22: o.y = -.22
		if o.y + y.y < .10: y.y = absf(y.y) + .10
		k[0] = o
		k[1] = y
static func _nadelbaum(b: Bau, t: int, v: int) -> void:
	var h := b.h
	b.cone = true
	var rad := 3.5
	var y := 1.5
	var dy := .90
	var spr := 1.85
	if t == 0 and v == 1:
		rad = 3.1
		y = 2.2
	elif t == 4:
		rad = 4.0 if v == 0 else 4.4
		y = 2.6 if v == 0 else 3.4
		dy = 1.10 if v == 0 else 1.18
		spr = 2.25
	b.cr = Vector3(rad, h * .5, rad)
	b.cc = Vector3(0, h * .5, 0)
	var S := _stamm(b, h - .5, .26 if t == 0 else .34, .015, .10, 8, 5)
	var uv: Array = ZWEIG[t]
	var az := 0.0
	var y0 := y
	while y < h - .7:
		var f := (y - y0) / (h - y0)
		var L := rad * pow(1.0 - f, .82) + .28
		if t == 0: L *= smoothstep(-.22, .10, f)
		elif v == 0: L = rad * pow(maxf(0.0, 1.0 - pow(f, 1.7)), .85) * lerpf(.80, 1.0, smoothstep(0.0, .2, f)) + .30
		var na := 6 if f < .7 else 5
		az += .55 + _r(b, -.2, .2)
		var ton := _r(b, .90, 1.10)
		for i in na:
			var a := az + TAU * i / na + _r(b, -.16, .16)
			var l := L * _r(b, .84, 1.12)
			if t == 4 and v == 1: l = L * _r(b, .66, 1.18)
			var neig := lerpf(-.34, .62, pow(f, 1.3)) + _r(b, -.08, .08)
			if t == 4: neig = lerpf(-.12, .42, f * f) + _r(b, -.07, .07)
			var aus := Vector3(cos(a), 0, sin(a))
			var quer := Vector3(-sin(a), 0, cos(a))
			var o := _amstamm(S, y) + Vector3(0, _r(b, -.42, .42), 0)
			var e := o + aus * l * cos(neig) + Vector3(0, l * sin(neig) + (.10 * l if t == 0 else .03 * l), 0)
			var m := o + aus * l * .55 + Vector3(0, l * .5 * sin(neig) - .05 * l, 0)
			var B := _bez(o, m, e, 3)
			if l > 2.0: b.tubes.append([[o, e], [.04, .006], 3, 2])
			_ast(b, B, l, spr, quer, uv, ton, .95 if t == 0 else .55)
		y += dy * lerpf(1.0, .62, f)
	# Wipfel
	for i in 3:
		var a := PI * i / 3.0
		_k(b, Vector3(0, h - 1.75, 0), Vector3(0, 1.75, 0), Vector3(cos(a), 0, sin(a)) * .85, uv, 1.0)
## Nadelast: Mittelzweig und seitliche Zweige, dachfoermig haengend
static func _ast(b: Bau, B: Array, l: float, spr: float, quer: Vector3, uv: Array, ton: float, dach: float) -> void:
	var o: Vector3 = B[0]
	var e: Vector3 = B[3]
	var d := (e - o).normalized()
	var s := minf(spr, l * .80 + .12)
	# Spitze
	var q := (quer + Vector3(0, _r(b, -.3, .3), 0)).normalized()
	_k(b, e - d * s * .80, (d + Vector3(0, .10, 0)).normalized() * s, q * s * .92, uv, ton * 1.03)
	if l < 1.0: return
	# haengende Zweige quer zum Ast: schliessen den Baum von vorn
	var aus := Vector3(d.x, 0, d.z).normalized()
	var vh := 1 if l < 2.4 else 2
	for i in vh:
		var gh := minf(spr * .92, l * .62 + .15) * _r(b, .85, 1.12)
		var yh := (aus * (.95 - dach * .45) + quer * _r(b, -.35, .35) + Vector3(0, -.35 - dach * .55, 0)).normalized()
		var xh := yh.cross(Vector3(0, 1, 0)).normalized()
		_k(b, _auf(B, .22 + .38 * i + _r(b, 0.0, .12)) + Vector3(0, .08, 0), yh * gh, xh * gh * 1.05, uv, ton * .95)
	var st := 1 if l < 2.6 else 2
	for i in st:
		var f := (i + .55) / (st + .35)
		var p := _auf(B, f)
		for sg: float in [-1.0, 1.0]:
			var roll := dach * _r(b, .5, 1.5)
			var g := s * lerpf(1.0, .72, f) * _r(b, .84, 1.12)
			var y := (d * .72 + quer * sg * _r(b, .72, 1.0) + Vector3(0, _r(b, -.38, -.10), 0)).normalized()
			var x := y.cross(Vector3(quer.x * sg * roll, 1.0, quer.z * sg * roll)).normalized()
			_k(b, p - y * .08, y * g, x * g * .92 * sg, uv, ton * _r(b, .92, 1.06))
static func _ball(t: int) -> Bau:
	var b := Bau.new()
	b.s = 4711 + t * 97
	b.h = 1.75
	b.cc = Vector3(0, .55, 0)
	b.cr = Vector3(1.1, 1.0, 1.1)
	for i in 40:
		var d := _rv(b)
		d.y = absf(d.y) - .32
		_laub(b, Vector3(d.x * .62, .50 + d.y * .62, d.z * .62), d.normalized(), 1.0, 1, ZWEIG[t], 1.0, 0.0)
	for k in b.cards: _karte(b, k[0], k[1], k[2], k[3], k[4], 1.0)
	return b
## Zufallszahl 0..1 aus dem Standort
static func _h(x: float, z: float) -> float:
	return fposmod(sin(x * 12.9898 + z * 78.233) * 43758.5453, 1.0)
## Artenwahl Wald: Schwarzwaldmischung. y = Gelaendehoehe
static func wald(x: float, z: float, y: float, nadel: bool) -> int:
	var h := _h(x, z)
	if nadel: return 4 if h < lerpf(.50, .28, clampf((y - 300.0) / 500.0, 0.0, 1.0)) else 0
	if h < .72: return 1
	return 7 if h < .89 else 6
## liegt der Punkt im Kurgarten, an der Lichtentaler Allee oder in der Gönneranlage?
static func kurpark(x: float, z: float) -> bool:
	if x > -260.0 and x < 40.0 and z > -340.0 and z < 40.0: return true
	return z >= 40.0 and z < 1060.0 and x > -110.0 + maxf(0.0, z - 700.0) * .9 and x < 130.0 + maxf(0.0, z - 750.0) * 1.35
## Artenwahl Stadt: Strassenzuege (Raster 70 m) bekommen eine einheitliche Hauptart, Kuranlagen eine Parkmischung
static func stadt(x: float, z: float, nadel: bool) -> int:
	var h := _h(x, z)
	if nadel: return 4 if h < .55 else 0
	if kurpark(x, z):
		if h < .36: return 2
		if h < .58: return 5
		if h < .74: return 1
		if h < .90: return 7
		return 6 if h < .95 else 4
	if h > .90: return 6
	var g := _h(floorf(x / 70.0) * 3.7, floorf(z / 70.0) * 5.3)
	if g < .58: return 2
	return 7 if g < .82 else 5
## Variante 0/1; Linde/Kastanie wechseln strassenweise, damit Alleen einheitlich sind
static func variante(x: float, z: float, t: int) -> int:
	if t == 2: return 1 if _h(floorf(x / 90.0) * 7.1, floorf(z / 90.0) * 2.9) < .5 else 0
	return 1 if _h(z, x) < .5 else 0
