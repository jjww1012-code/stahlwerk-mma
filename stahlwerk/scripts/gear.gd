class_name Gear
## Detaillierte Gym-Geraete
const BK := Color(.075, .077, .082)
const GR := Color(.17, .175, .185)
const RD := Color(.70, .07, .055)
const CH := Color(.80, .81, .83)
const AX := Basis(Vector3(0, -1, 0), Vector3(1, 0, 0), Vector3(0, 0, 1))   # Lathe-Achse y -> x
static var lbl: Array = []     # [Transform, Text, Hoehe, Farbe]
static func at(b: MB, p: Vector3, r: float, f: Callable) -> void:
	var o := b.xf; b.xf = o * Transform3D(Basis(Vector3.UP, r), p); f.call(); b.xf = o
static func tx(b: MB, p: Vector3, bs: Basis, s: String, h: float, c := Color(.9, .9, .88)) -> void: lbl.append([b.xf * Transform3D(bs, p), s, h, c])
static func flush(n: Node3D) -> void:
	for l in lbl: var t := Label3D.new(); t.text = l[1]; t.font = Kit.font(800); t.font_size = 72; t.pixel_size = l[2] / 72.0; t.modulate = l[3]; t.outline_size = 0; t.double_sided = false; t.shaded = true; t.transform = l[0]; t.visibility_range_end = maxf(5.0, l[2] * 110); n.add_child(t)
	lbl.clear()
## Fertig gebackenes Netz laden oder (nur in der Entwicklung) bauen, vereinfachen und speichern
static func part(n: Node3D, k: String, f: Callable, boxes := []) -> MeshInstance3D:
	var p := "res://data/mesh/%s.res" % k; var m: ArrayMesh; var old := lbl; lbl = []
	if ResourceLoader.exists(p): m = load(p); lbl = (m.get_meta("lbl", []) as Array).duplicate()
	else:
		var b := MB.new(); f.call(b); m = bake(b); m.set_meta("lbl", lbl.duplicate()); DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path("res://data/mesh")); ResourceSaver.save(m, p, ResourceSaver.FLAG_COMPRESS)
	var ms: Array = m.get_meta("mats"); for i in ms.size(): m.surface_set_material(i, MB.mat(ms[i]))
	var mi := MeshInstance3D.new(); mi.mesh = m; n.add_child(mi); flush(mi); lbl = old
	if boxes.size():
		var sb := StaticBody3D.new(); mi.add_child(sb)
		for q in boxes: var c := CollisionShape3D.new(); var bs := BoxShape3D.new(); bs.size = q[1]; c.shape = bs; c.position = q[0]; sb.add_child(c)
	return mi
static func bake(b: MB) -> ArrayMesh:
	var im := ImporterMesh.new(); var ms := []
	for k in b.s:
		if b.s[k][0].size() == 0: continue
		var q: Array = b.s[k]; var ar := []; ar.resize(Mesh.ARRAY_MAX); ar[Mesh.ARRAY_VERTEX] = q[0]; ar[Mesh.ARRAY_NORMAL] = q[1]; ar[Mesh.ARRAY_COLOR] = q[2]; ar[Mesh.ARRAY_TEX_UV] = q[3]; var st := SurfaceTool.new(); st.create_from_arrays(ar); st.index(); im.add_surface(Mesh.PRIMITIVE_TRIANGLES, st.commit_to_arrays()); ms.append(k)
	im.generate_lods(40.0, 60.0, []); var m := im.get_mesh(); m.set_meta("mats", ms); return m
## Quader mit gebrochenen Kanten
static func bev(b: MB, c: Vector3, s: Vector3, r: float, col: Color, m := "std") -> void:
	var h := s * .5; r = minf(r, minf(h.x, minf(h.y, h.z)) * .95); var i := h - Vector3(r, r, r)
	for ax in 3:
		var u := (ax + 1) % 3; var v := (ax + 2) % 3
		for sg in [-1.0, 1.0]:
			var P := []
			for q in [[-1, -1], [1, -1], [1, 1], [-1, 1]]: var p := Vector3.ZERO; p[ax] = sg * h[ax]; p[u] = q[0] * i[u]; p[v] = q[1] * i[v]; P.append(c + p)
			if sg < 0: P.reverse()
			b.quad(P[0], P[1], P[2], P[3], col, m, Rect2(0, 0, s[u], s[v]))
		for a in [-1.0, 1.0]: for e in [-1.0, 1.0]:
			var p0 := Vector3.ZERO; p0[u] = a * h[u]; p0[v] = e * i[v]; var p1 := Vector3.ZERO; p1[u] = a * i[u]; p1[v] = e * h[v]; var A := p0; var B := p0; var C := p1; var D := p1; A[ax] = -i[ax]; B[ax] = i[ax]; C[ax] = i[ax]; D[ax] = -i[ax]
			var nn := (B - A).cross(D - A); if nn.dot(p0 + p1) > 0: b.quad(c + A, c + B, c + C, c + D, col, m)
			else: b.quad(c + D, c + C, c + B, c + A, col, m)
	for x in [-1.0, 1.0]: for y in [-1.0, 1.0]: for z in [-1.0, 1.0]:
		var A := c + Vector3(x * h.x, y * i.y, z * i.z); var B := c + Vector3(x * i.x, y * h.y, z * i.z); var C := c + Vector3(x * i.x, y * i.y, z * h.z)
		if x * y * z > 0: b.tri(A, B, C, col, m)
		else: b.tri(A, C, B, col, m)
## Vieleck-Koerper mit scharfen Flaechen, Profil [(r,y)]
static func prism(b: MB, c: Vector3, prof: Array, col: Color, seg: int, m := "std", ax := Basis(), rot := 0.0) -> void:
	for i in prof.size() - 1:
		var p: Vector2 = prof[i]; var q: Vector2 = prof[i + 1]
		for k in seg:
			var t0 := TAU * k / seg + rot; var t1 := TAU * (k + 1) / seg + rot; var e0 := Vector3(cos(t0), 0, sin(t0)); var e1 := Vector3(cos(t1), 0, sin(t1)); var u := Vector3.UP
			var A := c + ax * (e1 * p.x + u * p.y); var B := c + ax * (e0 * p.x + u * p.y); var C := c + ax * (e0 * q.x + u * q.y); var D := c + ax * (e1 * q.x + u * q.y)
			if p.x < 1e-5: b.tri(B, C, D, col, m)
			elif q.x < 1e-5: b.tri(A, B, C, col, m)
			else: b.quad(A, B, C, D, col, m)
static func bolt(b: MB, p: Vector3, n: Vector3, r := .011) -> void:
	var y := n.normalized(); var x := (Vector3.RIGHT if absf(y.x) < .9 else Vector3.UP).cross(y).normalized(); prism(b, p, [Vector2(r * 1.5, 0), Vector2(r * 1.5, .002), Vector2(r, .002), Vector2(r, .008), Vector2(0, .008)], CH.darkened(.2), 6, "metal", Basis(x, y, x.cross(y)))
static func tube(b: MB, a: Vector3, e: Vector3, w: float, col: Color, m := "metal", d := -1.0) -> void:
	# Vierkantrohr mit Fase zwischen zwei Punkten
	var dir := e - a; var l := dir.length(); var y := dir / l; var x := (Vector3.RIGHT if absf(y.x) < .9 else Vector3(0, 0, 1)); x = (x - y * x.dot(y)).normalized(); var o := b.xf; b.xf = o * Transform3D(Basis(x, y, x.cross(y)), (a + e) / 2); bev(b, Vector3.ZERO, Vector3(w, l, d if d > 0 else w), w * .14, col, m); b.xf = o
static func foot(b: MB, p: Vector3) -> void: bev(b, p + Vector3(0, .012, 0), Vector3(.11, .024, .11), .008, BK, "rubber")
# ---- Gewichte
const KG := {25: [Color(.72, .05, .05), .225, .062], 20: [Color(.05, .13, .52), .225, .054], 15: [Color(.86, .62, .04), .2, .045], 10: [Color(.05, .40, .14), .1625, .036], 5: [Color(.82, .82, .80), .114, .028]}
static func plate(b: MB, c: Vector3, kg: int, bs := AX, text := 0) -> void:
	var k: Array = KG[kg]; var r: float = k[1]; var t: float = k[2] * .5; var col: Color = k[0]; var g := 34
	b.lathe(c, [Vector2(.052, -t * .55), Vector2(r * .40, -t * .55), Vector2(r * .46, -t * .78), Vector2(r * .52, -t * .55), Vector2(r * .78, -t * .55), Vector2(r * .84, -t), Vector2(r * .965, -t), Vector2(r, -t * .72), Vector2(r, t * .72), Vector2(r * .965, t), Vector2(r * .84, t), Vector2(r * .78, t * .55), Vector2(r * .52, t * .55), Vector2(r * .46, t * .78), Vector2(r * .40, t * .55), Vector2(.052, t * .55)], col, g, "leather", bs)
	b.lathe(c, [Vector2(.0255, -t * 1.02), Vector2(.050, -t * 1.02), Vector2(.053, -t * .8), Vector2(.053, t * .8), Vector2(.050, t * 1.02), Vector2(.0255, t * 1.02)], CH, 22, "chrome", bs)
	b.lathe(c, [Vector2(r * .985, -t * .3), Vector2(r * 1.004, -t * .2), Vector2(r * 1.004, t * .2), Vector2(r * .985, t * .3)], col.darkened(.35), g, "rubber", bs)
	for i in 6: var a := TAU * i / 6; for s in [-1, 1]: bolt(b, c + bs * Vector3(cos(a) * .041, s * t * 1.0, sin(a) * .041), bs * Vector3(0, s, 0), .0035)
	if text != 0 and r > .15:
		var nn := bs * Vector3(0, text, 0); var up := Vector3.UP if absf(nn.y) < .5 else Vector3(0, 0, -1); var x := up.cross(nn).normalized(); var B := Basis(x, nn.cross(x), nn); var W := Color(.94, .94, .92) if kg != 15 else Color(.1, .1, .1)
		tx(b, c + nn * (t * .57 + .001) + B.y * r * .65, B, str(kg) + " KG", r * .22, W); tx(b, c + nn * (t * .57 + .001) - B.y * r * .65, B, "STAHLWERK", r * .13, W)
static func barbell(b: MB, p: Vector3, plates: Array, clips := true) -> void:
	b.rod(p - Vector3(.655, 0, 0), p + Vector3(.655, 0, 0), .0142, CH, 14, "metal")
	for q in [[-.42, .36], [.42, .36], [0.0, .12]]:      # Raendelung
		var n := int(q[1] / .012); for i in n: var x: float = q[0] - q[1] / 2 + i * .012; b.lathe(p + Vector3(x, 0, 0), [Vector2(.0142, 0), Vector2(.0151, .003), Vector2(.0142, .006)], CH.darkened(.35), 12, "metal", AX)
	for s in [-1.0, 1.0]:
		b.lathe(p + Vector3(s * .655, 0, 0), [Vector2(.014, -.014), Vector2(.036, -.014), Vector2(.039, -.01), Vector2(.039, .01), Vector2(.036, .014), Vector2(.014, .014)], CH, 22, "chrome", AX); b.rod(p + Vector3(s * .66, 0, 0), p + Vector3(s * 1.09, 0, 0), .025, CH, 18, "metal"); b.lathe(p + Vector3(s * 1.09, 0, 0), [Vector2(.0, -.006), Vector2(.022, -.006), Vector2(.0262, -.002), Vector2(.0262, .002), Vector2(.022, .006), Vector2(0, .006)], CH.darkened(.15), 18, "chrome", AX)
		for g in 3: b.lathe(p + Vector3(s * (1.02 + g * .02), 0, 0), [Vector2(.025, -.002), Vector2(.0256, 0), Vector2(.025, .002)], GR, 18, "metal", AX)
		var x := .672; for kg in plates: var t: float = KG[kg][2]; plate(b, p + Vector3(s * (x + t / 2), 0, 0), kg, AX, int(s) if kg == plates[-1] else 0); x += t + .002
		if clips and plates.size(): b.lathe(p + Vector3(s * (x + .018), 0, 0), [Vector2(.025, -.016), Vector2(.036, -.016), Vector2(.039, -.012), Vector2(.039, .012), Vector2(.036, .016), Vector2(.025, .016)], RD, 18, "leather", AX); bev(b, p + Vector3(s * (x + .018), .045, 0), Vector3(.018, .03, .014), .004, BK)
static func dumbbell(b: MB, p: Vector3, kg: float, text := true) -> void:
	# Hantelachse = z; sechseckige Gummikoepfe, ergonomischer Griff
	var r := .036 + pow(kg, .42) * .0118; var l := .042 + kg * .00165; var bz := Basis(Vector3(1, 0, 0), Vector3(0, 0, 1), Vector3(0, -1, 0)); var H := .066
	b.lathe(p, [Vector2(.0125, -H), Vector2(.0138, -.045), Vector2(.0172, -.018), Vector2(.0178, 0), Vector2(.0172, .018), Vector2(.0138, .045), Vector2(.0125, H)], CH, 14, "metal", bz)
	for i in 9: var y := -.044 + i * .011; var rr := lerpf(.0179, .0142, absf(y) / .045); b.lathe(p, [Vector2(rr - .0006, y - .003), Vector2(rr + .0006, y), Vector2(rr - .0006, y + .003)], CH.darkened(.42), 14, "metal", bz)
	for s in [-1.0, 1.0]:
		var B := bz if s > 0 else Basis(Vector3(-1, 0, 0), Vector3(0, 0, -1), Vector3(0, -1, 0)); b.lathe(p, [Vector2(.013, H - .008), Vector2(.022, H - .008), Vector2(.024, H - .004), Vector2(.024, H + .002)], CH, 16, "chrome", B)
		prism(b, p, [Vector2(0, H), Vector2(r * .66, H), Vector2(r * .97, H + l * .22), Vector2(r, H + l * .32), Vector2(r, H + l * .78), Vector2(r * .90, H + l * .97), Vector2(r * .72, H + l), Vector2(r * .70, H + l - .003), Vector2(0, H + l - .003)], BK, 6, "rubber", B, 0)
		prism(b, p, [Vector2(r * .985, H + l * .45), Vector2(r * 1.012, H + l * .47), Vector2(r * 1.012, H + l * .62), Vector2(r * .985, H + l * .64)], RD if kg >= 20 else GR, 6, "rubber", B, 0)
		if text: tx(b, p + Vector3(0, 0, s * (H + l - .001)), Basis(Vector3.UP, 0.0 if s > 0 else PI), ("%d" % int(kg)), r * .62, Color(.92, .92, .90))
static func kettle(b: MB, p: Vector3, kg: int, col: Color) -> void:
	var r := .062 + kg * .0019; b.lathe(p, [Vector2(0, 0), Vector2(r * .68, 0), Vector2(r * .74, .006), Vector2(r * .95, r * .45), Vector2(r, r * .85), Vector2(r * .93, r * 1.3), Vector2(r * .70, r * 1.68), Vector2(r * .40, r * 1.86), Vector2(0, r * 1.9)], BK, 24, "leather"); b.lathe(p, [Vector2(r * 1.0, r * .74), Vector2(r * 1.012, r * .78), Vector2(r * 1.012, r * .96), Vector2(r * .998, r * 1.0)], col, 24, "leather")
	b.torus(p + Vector3(0, r * 2.2, 0), r * .66, .0165, GR, 18, "metal", Basis(Vector3(1, 0, 0), Vector3(0, 0, 1), Vector3(0, 1, 0)).orthonormalized(), PI)
	for s in [-1, 1]: b.rod(p + Vector3(s * r * .66, r * 2.2, 0), p + Vector3(s * r * .62, r * 1.45, 0), .0165, GR, 10, "metal", .021)
	tx(b, p + Vector3(0, r * .4, r * .93), Basis(Vector3.RIGHT, .3), "%d kg" % kg, r * .30)
static func medball(b: MB, p: Vector3, r: float, col: Color) -> void:
	b.ball(p, r, col, 22, "leather"); for i in 3: b.torus(p, r * 1.0, .0025, BK, 28, "rubber", Basis(Vector3(0, 1, 0), i * PI / 3) * Basis(Vector3.RIGHT, PI / 2))
	b.torus(p, r, .0025, BK, 28, "rubber")
static func pad(b: MB, c: Vector3, s: Vector3, col := BK) -> void:
	# Polster mit Naht und Keder
	bev(b, c, s, minf(.022, s.y * .4), col, "leather"); var h := s / 2; var y := c.y + s.y * .08
	for q in [[Vector3(-h.x, 0, -h.z), Vector3(h.x, 0, -h.z)], [Vector3(h.x, 0, -h.z), Vector3(h.x, 0, h.z)], [Vector3(h.x, 0, h.z), Vector3(-h.x, 0, h.z)], [Vector3(-h.x, 0, h.z), Vector3(-h.x, 0, -h.z)]]: b.rod(Vector3(c.x, y, c.z) + q[0] * .995, Vector3(c.x, y, c.z) + q[1] * .995, .0035, RD, 6, "leather")
	bev(b, c - Vector3(0, s.y * .5 + .008, 0), Vector3(s.x * .86, .018, s.z * .94), .004, Color(.32, .23, .14), "wood")
# ---- Geraete
static func bench(b: MB) -> void:
	pad(b, Vector3(0, .43, .16), Vector3(.29, .075, 1.22)); var f := RD
	tube(b, Vector3(0, .365, -.42), Vector3(0, .365, .70), .06, f); tube(b, Vector3(0, .365, .62), Vector3(0, .05, .70), .06, f); tube(b, Vector3(-.28, .045, .70), Vector3(.28, .045, .70), .06, f); for s in [-1, 1]: foot(b, Vector3(s * .28, 0, .70)); tube(b, Vector3(0, .34, .25), Vector3(0, .12, .02), .045, f)
	tube(b, Vector3(-.60, .32, -.52), Vector3(.60, .32, -.52), .06, f); tube(b, Vector3(0, .335, -.52), Vector3(0, .365, -.38), .06, f)
	for s in [-1.0, 1.0]:
		tube(b, Vector3(s * .60, .02, -.52), Vector3(s * .60, 1.22, -.52), .065, f); tube(b, Vector3(s * .60, .045, -.95), Vector3(s * .60, .045, -.10), .065, f); foot(b, Vector3(s * .60, 0, -.93)); foot(b, Vector3(s * .60, 0, -.13)); tube(b, Vector3(s * .60, .30, -.52), Vector3(s * .60, .07, -.84), .04, f)
		for y in [.82, .97, 1.12]: jcup(b, Vector3(s * .60, y, -.475), 1.0)
		for y in [.1, .32, .5]: bolt(b, Vector3(s * .634, y, -.52), Vector3(s, 0, 0)); bev(b, Vector3(s * .60, 1.225, -.52), Vector3(.068, .012, .068), .004, BK, "rubber")
		tube(b, Vector3(s * .60, .62, -.52), Vector3(s * .60, .62, -.80), .028, CH, "chrome"); plate(b, Vector3(s * .60, .62, -.66), 10, Basis(Vector3(1, 0, 0), Vector3(0, 0, 1), Vector3(0, -1, 0)))
	barbell(b, Vector3(0, .982 + .028, -.44), [20, 10]); tx(b, Vector3(0, .32, -.553), Basis(Vector3.UP, PI), "STAHLWERK", .05)
static func jcup(b: MB, p: Vector3, z: float) -> void: bev(b, p + Vector3(0, -.005, .032 * z), Vector3(.05, .014, .075), .004, GR, "metal"); bev(b, p + Vector3(0, .002, .032 * z), Vector3(.044, .008, .066), .003, BK, "rubber"); bev(b, p + Vector3(0, .02, .068 * z), Vector3(.05, .045, .012), .004, GR, "metal")
static func rack(b: MB) -> void:
	# Power Rack: gelochte Saeulen, Klimmzugstange, Ablagen, Scheibendorne, Plattform
	bev(b, Vector3(0, .012, .75), Vector3(2.7, .024, 2.9), .008, BK, "rubber"); bev(b, Vector3(0, .027, .85), Vector3(1.24, .012, 2.5), .004, Color(.62, .42, .24), "wood"); tx(b, Vector3(0, .0345, 1.45), Basis(Vector3(-1, 0, 0), Vector3(0, 0, 1), Vector3(0, 1, 0)), "STAHLWERK", .17, RD)
	for s in [-1.0, 1.0]:
		for z in [-.55, .55]:
			tube(b, Vector3(s * .60, .03, z), Vector3(s * .60, 2.36, z), .075, BK); bev(b, Vector3(s * .60, .035, z), Vector3(.16, .014, .16), .004, BK, "metal"); for q in [[-.055, -.055], [.055, .055], [-.055, .055], [.055, -.055]]: bolt(b, Vector3(s * .60 + q[0], .042, z + q[1]), Vector3.UP, .009)
			for i in 40: var y := .18 + i * .052; b.lathe(Vector3(s * .60, y, z + (.0382 if z > 0 else -.0382)), [Vector2(.0, .0002), Vector2(.0088, .0002), Vector2(.012, .0009), Vector2(.0125, 0)], Color(.012, .012, .013) if true else CH, 8, "metal", Basis(Vector3(1, 0, 0), Vector3(0, 0, signf(z)), Vector3(0, -signf(z), 0)))
			for i in range(4, 40, 5): tx(b, Vector3(s * .60 + .026, .18 + i * .052, z + (.0383 if z > 0 else -.0383)), Basis(Vector3.UP, 0.0 if z > 0 else PI), str(i + 1), .016)
		tube(b, Vector3(s * .60, 2.33, -.51), Vector3(s * .60, 2.33, .51), .07, RD); tube(b, Vector3(s * .60, .10, -.51), Vector3(s * .60, .10, .51), .07, RD); for z in [-.42, .42]: bolt(b, Vector3(s * .637, 2.33, z), Vector3(s, 0, 0)); bolt(b, Vector3(s * .637, .10, z), Vector3(s, 0, 0))
		b.rod(Vector3(s * .60, .72, -.62), Vector3(s * .60, .72, .66), .024, GR, 14, "metal"); b.rod(Vector3(s * .60, .72, -.50), Vector3(s * .60, .72, .50), .031, RD, 14, "rubber"); jcup(b, Vector3(s * .60, 1.42, .59), 1.0); bev(b, Vector3(s * .60, 1.42, .56), Vector3(.10, .12, .02), .005, GR, "metal")
		for q in [[.45, 25], [.98, 20], [1.52, 10]]: b.rod(Vector3(s * .63, q[0], -.55), Vector3(s * .92, q[0], -.55), .024, CH, 14, "chrome"); for i in 2: plate(b, Vector3(s * (.70 + i * (KG[q[1]][2] + .006)), q[0], -.55), q[1], AX, int(s) if i == 1 else 0)
	tube(b, Vector3(-.56, 2.33, -.55), Vector3(.56, 2.33, -.55), .07, RD); tube(b, Vector3(-.56, .10, -.55), Vector3(.56, .10, -.55), .07, RD); tx(b, Vector3(0, 2.33, -.512), Basis(), "STAHLWERK", .055)
	b.rod(Vector3(-.58, 2.30, .55), Vector3(.58, 2.30, .55), .0165, CH, 14, "metal"); for s in [-1, 1]: b.rod(Vector3(s * .22, 2.30, .55), Vector3(s * .22, 2.30, .18), .0155, GR, 12, "metal"); b.rod(Vector3(s * .22, 2.30, .40), Vector3(s * .22, 2.30, .20), .019, BK, 12, "rubber")
	barbell(b, Vector3(0, 1.45, .632), [25, 20, 10])
static func dumbs(b: MB, w: float) -> void:
	var n := int(w / .30); var L := [4, 5, 6, 7, 8, 9, 10, 12, 14, 16, 18, 20, 22, 24, 26, 28, 30, 32, 34, 36, 40, 42, 44, 46]
	for s in [-1.0, 1.0]: tube(b, Vector3(s * w / 2, .03, -.20), Vector3(s * w / 2, 1.15, -.20), .07, BK); tube(b, Vector3(s * w / 2, .03, -.30), Vector3(s * w / 2, .03, .34), .07, BK); foot(b, Vector3(s * w / 2, 0, .30)); foot(b, Vector3(s * w / 2, 0, -.26)); bev(b, Vector3(s * w / 2, .62, .0), Vector3(.012, .9, .12), .004, RD, "metal")
	for k in 3:
		var y := .93 - k * .34; var z := -.10 + k * .11; var o := b.xf; b.xf = o * Transform3D(Basis(Vector3.RIGHT, .22), Vector3(0, y, z))
		for zz in [-.105, .105]: tube(b, Vector3(-w / 2 + .03, 0, zz), Vector3(w / 2 - .03, 0, zz), .045, GR); bev(b, Vector3(0, .026, zz), Vector3(w - .08, .008, .05), .003, BK, "rubber")
		for i in n:
			var kg: int = L[mini(k * n + i, L.size() - 1)]; var r := .036 + pow(kg, .42) * .0118; var x := -w / 2 + .17 + i * (w - .34) / maxf(1, n - 1); dumbbell(b, Vector3(x, .031 + r * .866, 0), kg); tx(b, Vector3(x, .0, .1285), Basis(), "%d" % kg, .026)
			for zz in [-.105, .105]: for s in [-1, 1]: bev(b, Vector3(x + s * (r + .006), .036, zz), Vector3(.012, .022, .05), .004, BK, "rubber")
		b.xf = o
static func mill(b: MB) -> void:
	bev(b, Vector3(0, .13, .08), Vector3(.62, .10, 1.72), .02, BK, "metal"); b.box(Vector3(0, .1825, .10), Vector3(.50, .006, 1.50), Color(.035, .035, .037), "rubber"); for i in 14: b.box(Vector3(0, .186, -.58 + i * .105), Vector3(.50, .0008, .006), Color(.09, .09, .09), "rubber")
	for s in [-1.0, 1.0]:
		bev(b, Vector3(s * .305, .195, .10), Vector3(.105, .03, 1.60), .012, GR, "leather"); for i in 12: b.box(Vector3(s * .305, .2115, -.55 + i * .11), Vector3(.075, .002, .012), BK, "rubber")
		b.box(Vector3(s * .356, .19, .1), Vector3(.004, .014, 1.55), RD, "metal"); b.rod(Vector3(s * .25, .115, .90), Vector3(s * .20, .115, .90), .05, BK, 16, "rubber"); foot(b, Vector3(s * .26, .0, .84)); foot(b, Vector3(s * .26, 0, -.66))
		tube(b, Vector3(s * .36, .10, -.66), Vector3(s * .36, 1.18, -.86), .07, CH.darkened(.55), "metal", .045); b.rod(Vector3(s * .36, .98, -.82), Vector3(s * .36, 1.0, -.38), .021, BK, 14, "leather"); b.ball(Vector3(s * .36, 1.0, -.38), .022, BK, 12, "leather"); b.rod(Vector3(s * .36, 1.0, -.55), Vector3(s * .36, 1.0, -.42), .0225, CH, 14, "chrome")
	b.rod(Vector3(-.2, .125, .905), Vector3(.2, .125, .905), .052, Color(.1, .1, .1), 18, "rubber"); bev(b, Vector3(0, .20, -.78), Vector3(.60, .16, .34), .05, BK, "leather"); b.box(Vector3(0, .283, -.78), Vector3(.30, .003, .05), RD); tx(b, Vector3(0, .283, -.70), Basis(Vector3.RIGHT, -PI / 2), "RUN 9000", .035)
	b.rod(Vector3(-.36, .98, -.80), Vector3(.36, .98, -.80), .018, CH, 12, "chrome"); var o := b.xf; b.xf = o * Transform3D(Basis(Vector3.RIGHT, -.35), Vector3(0, 1.27, -.84)); bev(b, Vector3.ZERO, Vector3(.82, .40, .06), .025, BK, "leather"); bev(b, Vector3(0, .05, .031), Vector3(.46, .24, .008), .003, Color(.02, .02, .025), "dglass"); b.box(Vector3(0, .05, .0365), Vector3(.43, .21, .001), Color(.03, .10, .16), "emit")
	for i in 14: b.box(Vector3(-.19 + i * .029, .0 + .012 * absf(sin(i * 1.3)), .0375), Vector3(.018, .02 + .05 * absf(sin(i * 1.3)), .001), Color(.1, .75, .45) if i % 5 else Color(.9, .35, .1), "emit")
	tx(b, Vector3(-.12, .115, .038), Basis(), "12,4 km/h", .034, Color(.6, .95, 1)); tx(b, Vector3(.13, .115, .038), Basis(), "03:27", .034, Color(.6, .95, 1)); for i in 8: b.rod(Vector3(-.18 + i * .051, -.125, .03), Vector3(-.18 + i * .051, -.125, .036), .014, GR if i != 7 else Color(.1, .6, .2), 12)
	b.rod(Vector3(0, -.165, .03), Vector3(0, -.165, .045), .02, Color(.85, .04, .04), 16, "leather"); for s in [-1, 1]: b.lathe(Vector3(s * .34, .06, .035), [Vector2(.045, 0), Vector2(.05, .004), Vector2(.05, .012), Vector2(.042, .012), Vector2(.038, -.02), Vector2(0, -.02)], GR, 18, "std", Basis(Vector3.RIGHT, PI / 2))
	b.xf = o
static func bag(b: MB, h: float) -> void:
	# Ledersack: Naehte, Verstaerkung, Gurte, Kette aus Gliedern, Wirbel
	var y0 := .60; var L := 1.24; var r := .178; var c := Color(.085, .083, .085); var cr := Color(.62, .055, .045)
	b.lathe(Vector3(0, y0, 0), [Vector2(0, 0), Vector2(.12, .0), Vector2(.155, .012), Vector2(.172, .05), Vector2(r, .12), Vector2(r + .003, .30), Vector2(r - .002, .42)], c, 28, "leather"); b.lathe(Vector3(0, y0, 0), [Vector2(r - .002, .42), Vector2(r + .004, .5), Vector2(r + .001, .60), Vector2(r + .003, .74), Vector2(r - .001, .82)], cr, 28, "leather"); b.lathe(Vector3(0, y0, 0), [Vector2(r - .001, .82), Vector2(r + .002, .95), Vector2(r, 1.12), Vector2(.17, L - .03), Vector2(.155, L), Vector2(.12, L + .006), Vector2(0, L + .006)], c, 28, "leather")
	for y in [.055, .42, .82, 1.13, L - .02]: b.torus(Vector3(0, y0 + y, 0), r - .001 if y > .1 and y < 1.2 else .171, .0042, BK if y != .42 and y != .82 else Color(.85, .83, .78), 28, "leather")
	for k in 2: var a := PI * k + .5; for i in 30: var y := y0 + .08 + i * .036; b.box(Vector3(cos(a) * (r + .004), y, sin(a) * (r + .004)), Vector3(.004, .018, .004), Color(.75, .73, .68))
	for i in 4:
		var a := TAU * i / 4 + .4; var e := Vector3(cos(a), 0, sin(a)); var o := b.xf; b.xf = o * Transform3D(Basis(Vector3.UP, -a + PI / 2), e * (r + .003)); bev(b, Vector3(0, y0 + L - .10, 0), Vector3(.05, .24, .007), .002, BK, "leather"); for q in 2: bolt(b, Vector3(0, y0 + L - .16 + q * .05, .003), Vector3(0, 0, 1), .005)
		b.xf = o; b.torus(e * .165 + Vector3(0, y0 + L + .045, 0), .020, .0035, CH, 12, "chrome", Basis(Vector3.UP, -a) * Basis(Vector3.RIGHT, PI / 2)); chain(b, e * .16 + Vector3(0, y0 + L + .06, 0), Vector3(0, y0 + L + .36, 0))
	b.lathe(Vector3(0, y0 + L + .34, 0), [Vector2(0, 0), Vector2(.018, .004), Vector2(.022, .02), Vector2(.022, .05), Vector2(.014, .06), Vector2(.014, .085), Vector2(0, .09)], CH, 14, "chrome"); chain(b, Vector3(0, y0 + L + .42, 0), Vector3(0, h - .04, 0)); bev(b, Vector3(0, h - .015, 0), Vector3(.16, .03, .10), .006, BK, "metal"); for s in [-1, 1]: bolt(b, Vector3(s * .055, h - .03, 0), Vector3.DOWN)
	tx(b, Vector3(0, y0 + .62, r + .008), Basis(), "STAHLWERK", .062); tx(b, Vector3(0, y0 + .62, -r - .008), Basis(Vector3.UP, PI), "STAHLWERK", .062)
static func chain(b: MB, a: Vector3, e: Vector3) -> void:
	var d := e - a; var n := maxi(1, int(d.length() / .034)); var y := d.normalized(); var x := (Vector3.RIGHT if absf(y.x) < .9 else Vector3.UP).cross(y).normalized(); var z := x.cross(y)
	for i in n: var c := a + d * (i + .5) / n; var u := x if i % 2 else z; for s in [-1, 1]: b.rod(c + u * s * .0085 - y * .015, c + u * s * .0085 + y * .015, .003, CH, 5, "chrome")
	for i in n + 1: var c := a + d * i / float(n); b.rod(c - x * .009, c + x * .009, .003, CH, 5, "chrome"); 
static func ring(b: MB, s: float, h := .8) -> void:
	var e := s / 2 + .1; var W := s + 1.2; bev(b, Vector3(0, h - .03, 0), Vector3(W, .06, W), .02, Color(.10, .10, .11), "mat"); b.box(Vector3(0, h + .008, 0), Vector3(W - .06, .02, W - .06), Color(.70, .71, .70), "carpet"); b.torus(Vector3(0, h + .0165, 0), .92, .014, RD, 48, "mat"); tx(b, Vector3(0, h + .020, 0), Basis(Vector3.RIGHT, -PI / 2), "STAHLWERK", .42, Color(.62, .06, .05)); tx(b, Vector3(0, h + .020, .34), Basis(Vector3.RIGHT, -PI / 2), "BADEN-BADEN", .15, Color(.12, .12, .13))
	var cs := [RD, Color(.85, .85, .83), Color(.06, .15, .55), Color(.85, .85, .83)]
	for i in 4:
		var a := i * PI / 2; at(b, Vector3.ZERO, a, func():
			b.quad(Vector3(-W / 2, 0, W / 2 - .02), Vector3(W / 2, 0, W / 2 - .02), Vector3(W / 2, h - .06, W / 2 - .02), Vector3(-W / 2, h - .06, W / 2 - .02), Color(.055, .055, .06), "leather"); b.box(Vector3(0, h - .10, W / 2 - .012), Vector3(W, .05, .006), RD, "leather")
			for k in 13: b.box(Vector3(-W / 2 + .1 + k * (W - .2) / 12, h * .45, W / 2 - .014), Vector3(.012, h * .75, .012), Color(.035, .035, .04), "leather")
			tx(b, Vector3(0, h * .42, W / 2 - .005), Basis(), "STAHLWERK  BADEN-BADEN" if i % 2 == 0 else "OHNE FLEISS KEIN STAHL", h * .34)
			var p := Vector3(e, 0, e); b.cyl(p, .055, h + 1.42, BK, 18, "metal"); b.lathe(p + Vector3(0, h + 1.42, 0), [Vector2(.055, 0), Vector2(.06, .01), Vector2(.05, .04), Vector2(0, .05)], CH, 18, "chrome"); bev(b, p + Vector3(0, h + .025, 0), Vector3(.24, .02, .24), .006, GR, "metal"); for q in [[1, 1], [-1, 1], [1, -1], [-1, -1]]: bolt(b, p + Vector3(q[0] * .09, h + .035, q[1] * .09), Vector3.UP)
			var o := b.xf; b.xf = o * Transform3D(Basis(Vector3.UP, PI / 4), p - Vector3(.12, 0, .12)); bev(b, Vector3(0, h + .84, 0), Vector3(.26, 1.10, .13), .045, cs[i], "leather"); for y in [.45, .84, 1.22]: b.box(Vector3(0, h + y, -.067), Vector3(.262, .006, .002), cs[i].darkened(.4), "leather")
			tx(b, Vector3(0, h + .84, -.0665), Basis(Vector3.UP, PI) * Basis(Vector3(0, 0, 1), PI / 2), "STAHLWERK", .10, Color(.95, .95, .93) if i % 2 == 0 else RD); b.xf = o
			for k in 4:
				var y := h + .40 + k * .30; var col: Color = [RD, Color(.88, .88, .86)][k % 2]; var x0 := -e + .24; var x1 := e - .24
				for sd in [-1.0, 1.0]: var q := Vector3(sd * e, y, e); var t := Vector3(sd * (e - .24), y, e); b.rod(q, t, .007, CH, 8, "chrome"); b.rod(q.lerp(t, .3), q.lerp(t, .72), .015, CH, 10, "metal"); b.lathe(t, [Vector2(0, -.02), Vector2(.022, -.018), Vector2(.026, 0), Vector2(.022, .03), Vector2(0, .03)], BK, 12, "rubber", AX)
				var pr := Vector3(x0, y, e); for j in 8: var f := (j + 1) / 8.0; var nx := Vector3(lerpf(x0, x1, f), y - sin(f * PI) * .018, e); b.rod(pr, nx, .0185, col, 14, "leather"); pr = nx
			for x in [-e * .34, e * .34]: b.box(Vector3(x, h + .85, e), Vector3(.03, .94, .008), Color(.9, .9, .88), "leather"); for k in 4: b.torus(Vector3(x, h + .40 + k * .30 - .016, e), .021, .004, Color(.9, .9, .88), 12, "leather", AX))
	for i in 3: bev(b, Vector3(s / 2 - .4, h * (i + .5) / 3 - .0, s / 2 + 1.42 - i * .26), Vector3(.9, h / 3 * (1 if i == 0 else 1), .28), .012, GR, "metal"); bev(b, Vector3(s / 2 - .4, h * (i + 1) / 3 + .002, s / 2 + 1.42 - i * .26), Vector3(.86, .008, .24), .003, BK, "rubber")
	var cp := Vector3(-e - .28, h, e + .12); b.lathe(cp, [Vector2(0, 0), Vector2(.12, 0), Vector2(.15, .26), Vector2(.158, .27), Vector2(.148, .27), Vector2(.118, .02), Vector2(0, .02)], Color(.08, .2, .6), 22); b.torus(cp + Vector3(0, .27, 0), .152, .006, CH, 22, "chrome")
static func stool(b: MB) -> void: b.lathe(Vector3(0, .44, 0), [Vector2(0, 0), Vector2(.17, 0), Vector2(.18, .02), Vector2(.18, .05), Vector2(.165, .07), Vector2(0, .075)], RD, 24, "leather"); for i in 4: var a := TAU * i / 4 + .4; var e := Vector3(cos(a), 0, sin(a)); b.rod(e * .13 + Vector3(0, .44, 0), e * .2, .013, CH, 10, "chrome")
static func cable(b: MB) -> void:
	# Latzug / Kabelturm mit Gewichtsblock
	for s in [-1.0, 1.0]: tube(b, Vector3(s * .28, .02, -.30), Vector3(s * .28, 2.28, -.30), .07, BK); tube(b, Vector3(s * .28, .045, -.42), Vector3(s * .28, .045, 1.05), .07, BK); foot(b, Vector3(s * .28, 0, 1.02)); b.rod(Vector3(s * .09, .06, -.30), Vector3(s * .09, 2.25, -.30), .0125, CH, 12, "chrome")
	tube(b, Vector3(-.32, 2.27, -.30), Vector3(.32, 2.27, -.30), .07, BK); tube(b, Vector3(0, 2.27, -.30), Vector3(0, 2.27, .52), .07, RD); tube(b, Vector3(-.28, .045, 1.02), Vector3(.28, .045, 1.02), .07, BK); tube(b, Vector3(0, .045, .1), Vector3(0, .045, 1.02), .07, BK)
	for i in 16: var y := .13 + i * .051; bev(b, Vector3(0, y, -.30), Vector3(.30, .046, .12), .006, GR, "metal"); b.rod(Vector3(0, y, -.241), Vector3(0, y, -.236), .009, Color(.01, .01, .01), 10); tx(b, Vector3(.095, y, -.2395), Basis(), str((i + 1) * 5) if i < 0 else str((16 - i) * 5), .026)
	b.rod(Vector3(0, .13 + 9 * .051, -.24), Vector3(0, .13 + 9 * .051, -.17), .006, CH, 10, "chrome"); b.ball(Vector3(0, .13 + 9 * .051, -.165), .017, RD, 12, "leather"); b.rod(Vector3(0, .95, -.30), Vector3(0, 2.2, -.30), .0035, BK, 6)
	for q in [Vector3(0, 2.19, -.24), Vector3(0, 2.19, .46)]: b.lathe(q - Vector3(.014, 0, 0), [Vector2(0, 0), Vector2(.052, 0), Vector2(.055, .004), Vector2(.046, .010), Vector2(.046, .018), Vector2(.055, .024), Vector2(.052, .028), Vector2(0, .028)], BK, 22, "leather", Basis(Vector3(0, 1, 0), Vector3(1, 0, 0), Vector3(0, 0, -1))); bolt(b, q + Vector3(.015, 0, 0), Vector3.RIGHT)
	b.rod(Vector3(0, 2.243, -.24), Vector3(0, 2.243, .46), .0035, BK, 6); b.rod(Vector3(0, 2.19, .512), Vector3(0, 1.93, .512), .0035, BK, 6); b.torus(Vector3(0, 1.91, .512), .016, .004, CH, 12, "chrome", AX); b.rod(Vector3(-.36, 1.88, .512), Vector3(.36, 1.88, .512), .014, CH, 12, "metal")
	for s in [-1.0, 1.0]: b.rod(Vector3(s * .36, 1.88, .512), Vector3(s * .56, 1.79, .512), .014, CH, 12, "metal"); b.rod(Vector3(s * .42, 1.853, .512), Vector3(s * .565, 1.788, .512), .0185, BK, 12, "rubber")
	pad(b, Vector3(0, .48, .55), Vector3(.34, .08, .34)); tube(b, Vector3(0, .07, .55), Vector3(0, .42, .55), .06, RD); b.rod(Vector3(-.24, .66, .30), Vector3(.24, .66, .30), .055, BK, 20, "leather"); tube(b, Vector3(0, .07, .28), Vector3(0, .66, .28), .05, RD)
	for s in [-1, 1]: b.rod(Vector3(s * .241, .66, .30), Vector3(s * .25, .66, .30), .05, RD, 20, "leather")
	tx(b, Vector3(0, 2.27, -.262), Basis(), "STAHLWERK", .045)
static func ballrack(b: MB) -> void:
	for s in [-1.0, 1.0]: tube(b, Vector3(s * .95, .02, -.16), Vector3(s * .95, .86, -.16), .05, BK); tube(b, Vector3(s * .95, .03, -.2), Vector3(s * .95, .03, .22), .05, BK)
	var ks := [[8, Color(.85, .3, .5)], [12, Color(.08, .2, .65)], [16, Color(.85, .65, .05)], [20, Color(.5, .15, .55)], [24, Color(.08, .5, .18)], [28, Color(.85, .4, .05)], [32, RD]]; bev(b, Vector3(0, .20, .02), Vector3(1.88, .03, .36), .006, GR, "metal"); bev(b, Vector3(0, .222, .02), Vector3(1.84, .012, .32), .003, BK, "rubber"); for i in 7: kettle(b, Vector3(-.80 + i * .266, .228, .03), ks[i][0], ks[i][1])
	for z in [-.08, .10]: b.rod(Vector3(-.95, .66, z), Vector3(.95, .66, z), .016, GR, 12, "metal")
	for i in 6: medball(b, Vector3(-.75 + i * .30, .66 + .115, .01), .125, [Color(.62, .06, .05), Color(.13, .13, .14), Color(.08, .2, .55), Color(.13, .13, .14), Color(.75, .55, .05), Color(.1, .4, .2)][i])
static func plyo(b: MB) -> void:
	for q in [[Vector3(0, .30, 0), Vector3(.76, .60, .61), 0.0, "60"], [Vector3(.05, .75, .02), Vector3(.50, .30, .45), .25, "30"]]: at(b, q[0], q[2], func(): bev(b, Vector3.ZERO, q[1], .008, Color(.72, .53, .33), "wood"); for s in [-1, 1]: b.rod(Vector3(s * .03, q[1].y * .2, q[1].z / 2 + .0005), Vector3(s * .03, q[1].y * .2, q[1].z / 2 + .001), .018, Color(.05, .04, .03), 12); b.box(Vector3(0, q[1].y * .2, q[1].z / 2 + .0008), Vector3(.06, .036, .001), Color(.05, .04, .03)); tx(b, Vector3(0, -q[1].y * .2, q[1].z / 2 + .002), Basis(), q[3], .13, Color(.15, .1, .06)); for x in [-1, 1]: for y in [-1, 1]: bolt(b, Vector3(x * (q[1].x / 2 - .03), y * (q[1].y / 2 - .03), q[1].z / 2), Vector3(0, 0, 1), .005))
static func speedbag(b: MB) -> void:
	# Plattform an der Wand (z = 0), Birne darunter
	for s in [-1.0, 1.0]: tube(b, Vector3(s * .28, 1.62, .03), Vector3(s * .28, 2.32, .03), .05, BK); tube(b, Vector3(s * .28, 2.06, .03), Vector3(s * .28, 2.06, .78), .05, BK); tube(b, Vector3(s * .28, 1.66, .04), Vector3(s * .28, 2.04, .55), .035, BK)
	b.lathe(Vector3(0, 1.99, .48), [Vector2(0, 0), Vector2(.36, 0), Vector2(.37, .008), Vector2(.37, .04), Vector2(.36, .046), Vector2(0, .046)], Color(.66, .46, .27), 36, "wood"); b.lathe(Vector3(0, 1.955, .48), [Vector2(0, 0), Vector2(.022, .004), Vector2(.03, .03), Vector2(.03, .036)], CH, 16, "chrome")
	b.lathe(Vector3(0, 1.62, .48), [Vector2(0, 0), Vector2(.05, .008), Vector2(.088, .045), Vector2(.10, .095), Vector2(.088, .15), Vector2(.058, .22), Vector2(.03, .29), Vector2(.012, .33), Vector2(0, .335)], Color(.55, .06, .045), 24, "leather"); for i in 4: var a := TAU * i / 4; var pr := Vector3.ZERO; for k in 8: var q: Vector2 = [Vector2(0, 0), Vector2(.051, .008), Vector2(.089, .045), Vector2(.101, .095), Vector2(.089, .15), Vector2(.059, .22), Vector2(.031, .29), Vector2(.013, .33)][k]; var p := Vector3(cos(a) * q.x, 1.62 + q.y, .48 + sin(a) * q.x); b.rod(pr if k else p, p, .0025, Color(.85, .8, .7), 5, "leather"); pr = p
static func bars(b: MB) -> void:
	for s in [-1.0, 1.0]: bev(b, Vector3(s * .46, 1.25, .07), Vector3(.04, 2.5, .12), .006, Color(.68, .47, .27), "wood")
	for i in 14: b.rod(Vector3(-.46, .18 + i * .165, .10 + (.05 if i == 13 else 0.0)), Vector3(.46, .18 + i * .165, .10 + (.05 if i == 13 else 0.0)), .018, Color(.76, .56, .34), 12, "wood")
static func locker(b: MB, col: Color, nr: int) -> void:
	bev(b, Vector3(0, .98, 0), Vector3(.40, 1.84, .5), .006, GR, "metal"); bev(b, Vector3(0, .99, .253), Vector3(.375, 1.78, .018), .006, col, "metal"); for y in [1.62, 1.66, 1.70, .30, .34, .38]: b.box(Vector3(0, y, .2625), Vector3(.17, .010, .002), Color(.02, .02, .02))
	bev(b, Vector3(.13, 1.0, .268), Vector3(.03, .11, .014), .005, CH, "metal"); b.rod(Vector3(.13, .91, .262), Vector3(.13, .91, .270), .012, CH, 12, "chrome"); for y in [.25, .98, 1.72]: b.rod(Vector3(-.19, y - .035, .262), Vector3(-.19, y + .035, .262), .006, CH, 8, "metal")
	b.box(Vector3(0, 1.50, .2628), Vector3(.075, .04, .002), Color(.88, .88, .85)); tx(b, Vector3(0, 1.50, .2645), Basis(), "%02d" % nr, .03, BK); for x in [-.16, .16]: b.box(Vector3(x, .03, .1), Vector3(.03, .06, .03), BK)
	bev(b, Vector3(0, 1.915, -.02), Vector3(.40, .03, .54), .006, GR, "metal")
static func glove(b: MB, p: Vector3, c: Color, r := 0.0) -> void:
	at(b, p, r, func(): b.lathe(Vector3.ZERO, [Vector2(0, 0), Vector2(.042, .0), Vector2(.048, .02), Vector2(.046, .10), Vector2(.05, .115)], Color(.9, .9, .88), 16, "leather"); b.ball(Vector3(0, .19, .012), .075, c, 18, "leather", Vector3(.86, 1.22, .92)); b.ball(Vector3(.062, .165, .035), .034, c, 12, "leather", Vector3(.85, 1.4, .9)); b.box(Vector3(0, .055, .0475), Vector3(.05, .05, .004), c.darkened(.4)))
static func cooler(b: MB) -> void:
	bev(b, Vector3(0, .5, 0), Vector3(.32, 1.0, .33), .02, Color(.88, .89, .9)); bev(b, Vector3(0, .82, .16), Vector3(.24, .22, .02), .006, Color(.2, .21, .23)); b.box(Vector3(0, .705, .18), Vector3(.2, .012, .07), GR, "metal"); for s in [-1, 1]: b.rod(Vector3(s * .05, .88, .16), Vector3(s * .05, .88, .20), .009, CH, 8, "chrome"); b.rod(Vector3(s * .05, .88, .20), Vector3(s * .05, .85, .20), .008, Color(.1, .3, .8) if s < 0 else Color(.8, .1, .08), 8)
	b.lathe(Vector3(0, 1.0, 0), [Vector2(.04, 0), Vector2(.05, .02), Vector2(.13, .06), Vector2(.135, .12), Vector2(.130, .14), Vector2(.135, .16), Vector2(.135, .26), Vector2(.130, .28), Vector2(.135, .30), Vector2(.13, .37), Vector2(.10, .40), Vector2(0, .41)], Color(.35, .6, .85), 26, "glass")
static func fan(b: MB) -> void:
	bev(b, Vector3(0, 0, .02), Vector3(.12, .16, .04), .01, BK, "metal"); b.rod(Vector3(0, 0, .03), Vector3(0, 0, .16), .02, BK, 10, "metal"); var bz := Basis(Vector3(1, 0, 0), Vector3(0, 0, 1), Vector3(0, -1, 0)); b.lathe(Vector3(0, 0, .14), [Vector2(0, 0), Vector2(.06, .0), Vector2(.065, .02), Vector2(.05, .10), Vector2(0, .11)], BK, 18, "leather", bz)
	for z in [.18, .30]: for q in [.12, .2, .28]: b.torus(Vector3(0, 0, z), q, .002, CH, 28, "metal", bz)
	for i in 20: var a := TAU * i / 20; var e := Vector3(cos(a), sin(a), 0); b.rod(e * .05 + Vector3(0, 0, .31), e * .28 + Vector3(0, 0, .30), .0015, CH, 4, "metal"); b.rod(e * .28 + Vector3(0, 0, .30), e * .28 + Vector3(0, 0, .18), .0015, CH, 4, "metal")
	b.torus(Vector3(0, 0, .24), .285, .008, BK, 32, "metal", bz); for i in 3: var a := TAU * i / 3; var o := b.xf; b.xf = o * Transform3D(Basis(Vector3(0, 0, 1), a) * Basis(Vector3.UP, .4), Vector3(0, 0, .24)); bev(b, Vector3(0, .14, 0), Vector3(.11, .22, .006), .002, GR); b.xf = o
static func trophy(b: MB, p: Vector3, s: float, gold := true) -> void:
	var c := Color(.86, .62, .18) if gold else Color(.78, .78, .8); bev(b, p + Vector3(0, .025 * s, 0), Vector3(.09, .05, .09) * s, .004, Color(.12, .07, .05), "wood"); b.lathe(p + Vector3(0, .05 * s, 0), [Vector2(.03 * s, 0), Vector2(.012 * s, .02 * s), Vector2(.009 * s, .07 * s), Vector2(.02 * s, .09 * s), Vector2(.045 * s, .13 * s), Vector2(.055 * s, .20 * s), Vector2(.058 * s, .205 * s), Vector2(.05 * s, .2 * s), Vector2(0, .13 * s)], c, 20, "chrome"); for q in [-1, 1]: b.torus(p + Vector3(q * .058 * s, .20 * s, 0), .025 * s, .004 * s, c, 14, "chrome", Basis(Vector3.RIGHT, PI / 2))
static func rope_coil(b: MB) -> void: for i in 5: b.torus(Vector3(0, .025 + i * .038, 0), .26 - i * .012, .021, Color(.09, .09, .10), 34, "carpet"); 
