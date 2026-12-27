class_name Flieger
## Verkehrsflugzeug: Rumpf, Fluegel mit Profil, Triebwerke, Fahrwerk, Kabine mit Sitzreihen und Fluggaesten. Nase zeigt nach +z.
const W := Color(.94, .95, .96); const BL := Color(.04, .17, .40); const RD := Color(.78, .10, .10); const GR := Color(.62, .64, .67); const WG := Color(.72, .74, .77); const DK := Color(.05, .055, .065)
# Rumpfringe von hinten nach vorn: z, Radius, Mittelhoehe
const RG := [[-19.6, .12, 1.25], [-19.0, .34, 1.18], [-17.5, .72, 1.0], [-15.5, 1.12, .74], [-13.0, 1.52, .42], [-10.5, 1.84, .15], [-8.5, 1.98, .02], [-7.0, 2.0, 0.0], [13.2, 2.0, 0.0], [14.6, 1.94, -.04], [15.8, 1.80, -.12], [16.8, 1.58, -.22], [17.6, 1.30, -.33], [18.3, .96, -.44], [18.8, .60, -.52], [19.1, .28, -.56], [19.2, .02, -.57]]
static func ring(z: float) -> Vector2:
	for i in RG.size() - 1:
		if z <= RG[i + 1][0]: var f: float = clampf((z - RG[i][0]) / (RG[i + 1][0] - RG[i][0]), 0, 1); return Vector2(lerpf(RG[i][1], RG[i + 1][1], f), lerpf(RG[i][2], RG[i + 1][2], f))
	return Vector2(.02, -.57)
## Punkt auf der Aussenhaut; a = 0 rechts (+x), PI/2 oben
static func skin(z: float, a: float, off := 0.0) -> Vector3: var r := ring(z); return Vector3(cos(a) * (r.x + off), r.y + sin(a) * (r.x + off), z)
static func patch(b: MB, z0: float, z1: float, a0: float, a1: float, off: float, c: Color, m := "paint", nz := 1, na := 3) -> void:
	for i in nz: for j in na:
		var y0 := lerpf(z0, z1, float(i) / nz); var y1 := lerpf(z0, z1, float(i + 1) / nz); var e0 := lerpf(a0, a1, float(j) / na); var e1 := lerpf(a0, a1, float(j + 1) / na)
		b.quad(skin(y1, e0, off), skin(y0, e0, off), skin(y0, e1, off), skin(y1, e1, off), c, m)
static func hull(b: MB) -> void:
	var zs := []; var z := -19.6
	while z < 19.2: zs.append(z); z += .55 if z < -7.0 or z > 13.0 else 1.6
	zs.append(19.2); var q := b._q("paint"); var seg := 40
	for i in zs.size() - 1: for k in seg:
		var a := TAU * k / seg; var e := TAU * (k + 1) / seg; var zm: float = (zs[i] + zs[i + 1]) / 2; var up := sin((a + e) / 2); var c := W
		if up < -.55: c = GR
		elif up < -.42: c = RD
		if zm < -8.6: c = BL
		elif zm < -7.6 and up > -.42: c = RD
		var n0 := Vector3(cos(a), sin(a), 0); var n1 := Vector3(cos(e), sin(e), 0); var s0 = (ring(zs[i]).x - ring(zs[i + 1]).x) / (zs[i + 1] - zs[i])
		for p in [[1, 0], [0, 1], [0, 0], [1, 0], [1, 1], [0, 1]]: var nn := n0 if p[1] == 0 else n1; b.vert(q, skin(zs[i + p[0]], a if p[1] == 0 else e), (nn + Vector3(0, 0, s0)).normalized(), c, Vector2(p[0], p[1]))
	for s in [-1.0, 1.0]: # Fenster, Tueren, Cockpit
		for i in 24:
			var zc := -7.6 + i * .86; if absf(zc - 2.6) < .3: continue
			for l in [[.17, .13, .012, GR, "metal"], [.135, .095, .020, DK, "dglass"]]:
				var p := skin(zc, .27 if s > 0 else PI - .27, l[2]); var up := Vector3(-sin(.27) * s, cos(.27), 0); var fw := Vector3(0, 0, 1); var pts := []
				for k in 12: var t := TAU * k / 12; pts.append(p + up * sin(t) * l[0] * (1.0 + .12 * absf(sin(t))) + fw * cos(t) * l[1])
				for k in 12: b.tri(p, pts[k] if s < 0 else pts[(k + 1) % 12], pts[(k + 1) % 12] if s < 0 else pts[k], l[3], l[4])
		for d in [[12.3, .9], [-9.6, .8]]:
			var a0 := -.22; var a1 := .62; var zz: float = d[0]; var w: float = d[1]
			for g in [[zz - w / 2, zz - w / 2 + .03, a0, a1], [zz + w / 2 - .03, zz + w / 2, a0, a1], [zz - w / 2, zz + w / 2, a0, a0 + .02], [zz - w / 2, zz + w / 2, a1 - .02, a1]]: patch(b, g[0], g[1], g[2] if s > 0 else PI - g[3], g[3] if s > 0 else PI - g[2], .008, Color(.30, .31, .33), "std", 1, 4)
		for g in [[16.55, 17.45, .98, 1.50, .50, .95], [15.75, 16.5, .50, .98, .28, .55]]:
			patch(b, g[0], g[1], g[4] if s > 0 else PI - g[5] - .5, g[5] + .5 if s > 0 else PI - g[4], .012, DK, "dglass", 2, 4)
	patch(b, 18.35, 19.15, 0, TAU, .004, GR, "paint", 4, 24)
## Fluegelprofil: Schnitt an Wurzel und Spitze, dazwischen gerade; s = Seite
static func foil(b: MB, r: Vector3, t: Vector3, cr: float, ct: float, tr: float, tt: float, col: Color, up := Vector3.UP, n := 6) -> void:
	var P := [Vector2(0, 0), Vector2(.03, .32), Vector2(.12, .5), Vector2(.32, .5), Vector2(.62, .3), Vector2(1, .03), Vector2(1, -.03), Vector2(.62, -.18), Vector2(.32, -.38), Vector2(.12, -.36), Vector2(.03, -.22)]; var N := P.size()
	var f := func(k: float, i: int) -> Vector3: return r.lerp(t, k) + Vector3(0, 0, -P[i].x * lerpf(cr, ct, k)) + up * P[i].y * lerpf(tr, tt, k)
	for j in n: for i in N:
		var k0 := float(j) / n; var k1 := float(j + 1) / n; var i1 := (i + 1) % N; var c := col if i > 0 and i != N - 1 else GR
		b.quad(f.call(k0, i), f.call(k1, i), f.call(k1, i1), f.call(k0, i1), c, "two")
	for i in range(1, N - 1): b.tri(f.call(1.0, 0), f.call(1.0, i), f.call(1.0, i + 1), col, "two")
static func wing(b: MB, s: float) -> void:
	var r := Vector3(s * 1.5, -1.05, 4.8); var k := Vector3(s * 5.6, -.62, 2.4); var t := Vector3(s * 16.6, .55, -4.6)
	foil(b, r, k, 7.2, 4.6, .95, .55, WG); foil(b, k, t, 4.6, 1.65, .55, .2, WG); foil(b, t, t + Vector3(s * .75, 2.2, -1.5), 1.6, .7, .16, .08, BL, Vector3.RIGHT * s, 3)
	for q in [[4.0, 1.0], [8.2, .8], [11.6, .7]]: # Klappenverkleidungen
		var f: float = (q[0] - 5.6) / 11.0; var p := k.lerp(t, clampf(f, 0, 1)); var l := lerpf(4.6, 1.65, clampf(f, 0, 1)); b.lathe(p + Vector3(0, -.26, -l * 1.10), [Vector2(0, 0), Vector2(.13 * q[1], .5), Vector2(.17 * q[1], 1.4), Vector2(0, 2.5 * q[1])], GR, 10, "paint", Basis(Vector3.RIGHT, PI / 2))
	for q in [[.10, .55, 1.0], [.60, .92, .62]]: # Spalt der Klappen und Querruder
		var a := k.lerp(t, q[0]); var e := k.lerp(t, q[1]); a += Vector3(0, .14, -lerpf(4.6, 1.65, q[0]) * .72); e += Vector3(0, .07, -lerpf(4.6, 1.65, q[1]) * .72); b.rod(a, e, .018, Color(.25, .26, .28), 4)
	b.ball(t + Vector3(0, .02, .02), .09, Color(.1, 1, .25) if s < 0 else Color(1, .1, .08), 8, "emit3")
static func engine(b: MB, s: float) -> void:
	var o := Vector3(s * 5.6, -1.95, 1.2); var ax := Basis(Vector3.RIGHT, PI / 2)
	b.lathe(o, [Vector2(.62, 0), Vector2(.86, .7), Vector2(1.06, 1.7), Vector2(1.13, 2.9), Vector2(1.10, 3.7)], BL, 30, "paint", ax); b.lathe(o, [Vector2(1.10, 3.7), Vector2(1.06, 3.92), Vector2(.98, 4.0), Vector2(.92, 3.94), Vector2(.90, 3.7)], Color(.85, .86, .88), 30, "chrome", ax); b.lathe(o, [Vector2(.90, 3.7), Vector2(.90, 3.0)], Color(.22, .23, .25), 30, "two", ax)
	b.lathe(o, [Vector2(0, 3.0), Vector2(.9, 3.0)], Color(.03, .03, .035), 30, "two", ax); b.lathe(o, [Vector2(.30, 3.05), Vector2(.2, 3.32), Vector2(0, 3.5)], Color(.12, .12, .13), 18, "metal", ax)
	for i in 22: var a := TAU * i / 22; var d := Vector3(cos(a), sin(a), 0); var u := Vector3(-sin(a), cos(a), 0); var c := o + Vector3(0, 0, 3.12); b.quad(c + d * .26 - u * .05, c + d * .88 - u * .11, c + d * .88 + u * .11 + Vector3(0, 0, -.1), c + d * .26 + u * .05 + Vector3(0, 0, -.1), Color(.34, .35, .38), "two")
	b.lathe(o, [Vector2(.12, -1.0), Vector2(.40, -.3), Vector2(.52, .3)], Color(.30, .28, .26), 18, "metal", ax); Gear.bev(b, Vector3(s * 5.6, -1.0, 2.0), Vector3(.24, .7, 3.6), .08, W, "paint")
static func gear(b: MB) -> void:
	for q in [[0.0, 13.6, .38, 1.55], [-2.75, -1.0, .56, 1.75], [2.75, -1.0, .56, 1.75]]:
		var x: float = q[0]; var z: float = q[1]; var r: float = q[2]; var y := -3.55 + r; b.rod(Vector3(x, -1.5, z), Vector3(x, y, z), .10, Color(.78, .79, .8), 12, "metal"); b.rod(Vector3(x, -1.6, z + .9), Vector3(x, y + .5, z), .05, GR, 8, "metal")
		for k in [-1.0, 1.0]: b.lathe(Vector3(x + k * .26 - .13, y, z), [Vector2(0, .02), Vector2(r * .55, .02), Vector2(r * .62, 0), Vector2(r * .95, 0), Vector2(r, .05), Vector2(r, .21), Vector2(r * .95, .26), Vector2(r * .62, .26), Vector2(r * .55, .24), Vector2(0, .24)], Color(.04, .04, .045), 24, "rubber", Basis(Vector3.BACK, -PI / 2))
		b.box(Vector3(x + (.0 if x == 0 else signf(x) * .5), -1.75, z), Vector3(.05, 1.0, 1.6), W, "paint")
static var _m: Dictionary = {}
static func shape(ground: bool) -> ArrayMesh:
	if _m.has(ground): return _m[ground]
	var b := MB.new(); hull(b)
	for s in [-1.0, 1.0]: wing(b, s); engine(b, s); foil(b, Vector3(s * .7, .95, -14.4), Vector3(s * 6.3, 1.55, -17.6), 3.5, 1.35, .34, .14, W, Vector3.UP, 3)
	Gear.bev(b, Vector3(0, -1.55, 1.2), Vector3(3.3, 1.3, 9.0), .5, GR, "paint"); foil(b, Vector3(0, 1.75, -12.0), Vector3(0, 8.3, -17.4), 5.6, 2.3, .38, .2, BL, Vector3.RIGHT, 4); foil(b, Vector3(0, 1.85, -9.2), Vector3(0, 2.6, -12.8), 3.0, 1.6, .22, .2, BL, Vector3.RIGHT, 2)
	b.box(Vector3(0, 2.18, 6.0), Vector3(.05, .34, .5), W, "paint"); b.ball(Vector3(0, 2.05, 1.0), .11, Color(1, .15, .1), 8, "emit3"); b.lathe(Vector3(0, 1.98, -3.5), [Vector2(.55, 0), Vector2(.48, .18), Vector2(.2, .28), Vector2(0, .3)], W, 18, "paint")
	if ground: gear(b)
	_m[ground] = b.mesh(); return _m[ground]
static func plane(ground := false, collide := false) -> Node3D:
	var n := Node3D.new(); var mi := MeshInstance3D.new(); mi.mesh = shape(ground); n.add_child(mi)
	if collide: mi.add_child(MB.body(mi.mesh))
	for s in [-1, 1]: var l := Sites.sign_(n, skin(8.6, .62 if s > 0 else PI - .62, .03), "AIR BADEN", .95, BL, s * PI / 2, false); l.rotation = Vector3(-.62, s * PI / 2, 0); l.rotation_order = EULER_ORDER_YXZ; l.visibility_range_end = 0
	return n
# ---- Kabine: Kamera sitzt am Fenster links (+x) in Reihe 5
const ROWS := 11
static func seat(b: MB, c: Color) -> void:
	Gear.bev(b, Vector3(0, .43, .02), Vector3(.44, .13, .46), .05, c, "leather"); b.xf = b.xf * Transform3D(Basis(Vector3.RIGHT, -.16), Vector3(0, .46, -.20)); Gear.bev(b, Vector3(0, .32, 0), Vector3(.43, .66, .11), .05, c, "leather"); Gear.bev(b, Vector3(0, .70, .02), Vector3(.30, .19, .10), .045, c.lightened(.12), "leather")
	Gear.bev(b, Vector3(0, .34, -.075), Vector3(.40, .24, .02), .008, Color(.72, .73, .75)); b.box(Vector3(0, .60, -.062), Vector3(.27, .16, .008), Color(.02, .05, .10), "emit"); b.box(Vector3(-.03, .585, -.067), Vector3(.17, .09, .002), Color(.06, .20, .10), "emit"); b.box(Vector3(.07, .625, -.067), Vector3(.09, .05, .002), Color(.05, .16, .30), "emit"); b.rod(Vector3(-.09, .56, -.069), Vector3(.08, .63, -.069), .0022, Color(1, .8, .3), 4, "emit"); b.box(Vector3(0, .667, -.067), Vector3(.25, .012, .002), Color(.55, .60, .65), "emit"); b.box(Vector3(0, .12, -.08), Vector3(.36, .16, .03), Color(.12, .13, .16))
static func cabin() -> Node3D:
	var n := Node3D.new(); var b := MB.new(); var z0 := -5.2; var z1 := 5.6; var fl := -.62; var CR := Color(.90, .89, .86); var SE := Color(.10, .16, .28)
	b.box(Vector3(0, fl - .03, .2), Vector3(3.5, .06, z1 - z0), Color(.10, .13, .20), "carpet"); b.box(Vector3(0, fl + .004, .2), Vector3(.46, .008, z1 - z0), Color(.16, .20, .30), "carpet")
	for s in [-1.0, 1.0]:
		var pr := [Vector2(1.72, fl), Vector2(1.90, .02), Vector2(1.90, .72), Vector2(1.72, 1.08)]
		for i in [0, 2]: var p: Vector2 = pr[i]; var q: Vector2 = pr[i + 1]; _wq(b, s, p, q, z0, z1, CR)
		# Fensterband: Streben zwischen den Oeffnungen
		_wq(b, s, Vector2(1.90, .02), Vector2(1.90, .16), z0, z1, CR); _wq(b, s, Vector2(1.90, .56), Vector2(1.90, .72), z0, z1, CR); var z := z0; var i := 0
		while z < z1:
			var zc := z0 + .43 + i * .86; var e := minf(zc - .15, z1); if e > z: _wq(b, s, Vector2(1.90, .16), Vector2(1.90, .56), z, e, CR)
			if zc + .15 < z1: # tiefe Laibung mit rundem Rahmen und halb offener Blende
				for g in [[Vector3(1.94, .165, zc), Vector3(.08, .02, .30)], [Vector3(1.94, .555, zc), Vector3(.08, .02, .30)], [Vector3(1.94, .36, zc - .15), Vector3(.08, .40, .02)], [Vector3(1.94, .36, zc + .15), Vector3(.08, .40, .02)]]: var v: Vector3 = g[0]; Gear.bev(b, Vector3(v.x * s, v.y, v.z), g[1], .008, Color(.78, .78, .76))
				for cy in [-1.0, 1.0]: for cz in [-1.0, 1.0]: var q0 := Vector3(1.915 * s, .36 + cy * .2, zc + cz * .15); b.tri(q0, q0 - Vector3(0, cy * .075, 0), q0 - Vector3(0, 0, cz * .075), CR, "two")
				b.box(Vector3(1.975 * s, .36, zc), Vector3(.004, .40, .30), Color(.75, .85, .95), "glass"); if i % 3 == 1: b.box(Vector3(1.955 * s, .47, zc), Vector3(.008, .18, .29), Color(.86, .86, .83))
			z = zc + .15; i += 1
		# Gepaeckfaecher, Lichtleiste, Bedienfeld
		for k in 7: Gear.bev(b, Vector3(1.28 * s, 1.20, z0 + .77 + k * 1.54), Vector3(.76, .42, 1.50), .10, Color(.93, .93, .91)); b.box(Vector3(.90 * s, 1.09, z0 + .77 + k * 1.54), Vector3(.02, .035, .22), GR, "metal")
		b.box(Vector3(.80 * s, 1.44, .2), Vector3(.10, .03, z1 - z0), Color(.80, .88, 1), "emit3"); b.box(Vector3(1.70 * s, 1.0, .2), Vector3(.05, .03, z1 - z0), Color(1, .93, .82), "emit")
	b.quad(Vector3(-1.95, 1.50, z1), Vector3(-1.95, 1.50, z0), Vector3(1.95, 1.50, z0), Vector3(1.95, 1.50, z1), Color(.92, .92, .90), "two"); b.box(Vector3(0, .5, z1), Vector3(4.0, 2.4, .06), Color(.84, .83, .80)); b.box(Vector3(0, .5, z0), Vector3(4.0, 2.4, .06), Color(.84, .83, .80)); b.box(Vector3(0, .42, z1 - .05), Vector3(.66, 2.0, .05), Color(.62, .63, .66)); b.box(Vector3(0, 1.36, z1 - .10), Vector3(.7, .13, .04), Color(.2, .9, .4), "emit"); n.add_child(b.node())
	var sb := MB.new(); seat(sb, SE); var sm := sb.mesh(); var mm := MultiMesh.new(); mm.transform_format = MultiMesh.TRANSFORM_3D; mm.mesh = sm; mm.instance_count = ROWS * 6; var arm := MB.new()
	for r in ROWS: for k in 6: var x := (.50 + (k % 3) * .50) * (1 if k < 3 else -1); mm.set_instance_transform(r * 6 + k, Transform3D(Basis(), Vector3(x, fl, -4.3 + r * .86))); Gear.bev(arm, Vector3(x - .25 * signf(x), fl + .62, -4.26 + r * .86), Vector3(.045, .04, .36), .012, Color(.16, .17, .19)); arm.box(Vector3(x, fl + .2, -4.3 + r * .86), Vector3(.04, .4, .36), GR, "metal")
	var mi := MultiMeshInstance3D.new(); mi.multimesh = mm; n.add_child(mi); n.add_child(arm.node())
	for q in [[5, 1], [6, 0], [6, 2], [7, 4], [6, 5], [8, 1], [7, 0], [8, 3]]: # Fluggaeste
		var k: int = q[1]; var h := Human.new(); n.add_child(h); h.setup(Looks.rnd(900 + int(q[0]) * 7 + k, "npc"), {}); h.play("sit"); h.position = Vector3((.50 + (k % 3) * .50) * (1 if k < 3 else -1), fl - .02, -4.28 + int(q[0]) * .86)
	var st := Human.new(); n.add_child(st); st.setup(Looks.mk(811, {"sex": 1.0, "outfit": "female_elegantsuit01", "hair": "bob02", "skin": "young_caucasian_female"}), {}); st.play("idle"); st.position = Vector3(0, fl, 4.4); st.rotation.y = PI; st.scale = Vector3.ONE * .96
	for z in [-3.0, 0.4, 3.8]: Sites.lamp(n, Vector3(0, 1.3, z), .55, 4.2, Color(1, .95, .88))
	var wb := MB.new(); for s in [-1.0, 1.0]: wing(wb, s); engine(wb, s)
	var wn := wb.node(); wn.position = Vector3(0, -.35, 5.4); n.add_child(wn); return n
static func _wq(b: MB, s: float, p: Vector2, q: Vector2, z0: float, z1: float, c: Color) -> void: b.quad(Vector3(p.x * s, p.y, z0), Vector3(p.x * s, p.y, z1), Vector3(q.x * s, q.y, z1), Vector3(q.x * s, q.y, z0), c, "two")
static func eye() -> Vector3: return Vector3(1.38, .52, -4.3 + 4 * .86 + .12)
## Wolkenfeld um einen Punkt
static func clouds(c: Vector3, n := 170) -> MultiMeshInstance3D:
	var r := RandomNumberGenerator.new(); r.seed = 5; var mm := MultiMesh.new(); mm.transform_format = MultiMesh.TRANSFORM_3D; var q := QuadMesh.new(); q.size = Vector2.ONE; mm.mesh = q; mm.instance_count = n
	for i in n:
		var a := r.randf() * TAU; var d := r.randf_range(90, 1500); var g := i % 6; if g > 0: a = float(mm.get_meta("a", a)) + r.randf_range(-.09, .09); d = float(mm.get_meta("d", d)) + r.randf_range(-60, 60)
		mm.set_meta("a", a); mm.set_meta("d", d); mm.set_instance_transform(i, Transform3D(Basis.from_scale(Vector3.ONE * r.randf_range(90, 240)), c + Vector3(cos(a) * d, r.randf_range(-150, -45) + (r.randf_range(60, 190) if d > 700 else 0.0), sin(a) * d)))
	var m := MultiMeshInstance3D.new(); m.multimesh = mm; var s := ShaderMaterial.new(); s.shader = load("res://shaders/cloud.gdshader"); s.set_shader_parameter("nz", World.load_tex("res://assets/noise.png")); m.material_override = s; m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; m.custom_aabb = AABB(c - Vector3(1800, 400, 1800), Vector3(3600, 900, 3600)); return m
# ---- Vorfeld hinter dem Terminal (n = Terminal, Boden folgt dem Gelaende)
static func apron(term: Node3D) -> void:
	var n := Node3D.new(); n.position = Vector3(0, 0, -82); term.add_child(n); var T := term.transform * n.transform; G.main.sites.set_meta("apron", T)
	var gh := func(x: float, z: float) -> float: var p := T * Vector3(x, 0, z); return G.world.height(p.x, p.z) - T.origin.y
	var b := MB.new(); var st := 7.5
	for i in 20: for j in 8:
		var x := -75.0 + i * st; var z := -36.0 - j * st; var c := Color(.50, .50, .49) * (.94 + .06 * ((i * 7 + j * 3) % 3)); c.a = 1; var v := func(a: float, e: float) -> Vector3: return Vector3(a, float(gh.call(a, e)) + .15, e)
		b.quad(v.call(x + .02, z), v.call(x + st - .02, z), v.call(x + st - .02, z - st + .04), v.call(x + .02, z - st + .04), c, "stone")
	var k := 0
	for x in [-46.0, 0.0, 46.0]:
		var y: float = gh.call(x, -64.0); var p := plane(true, true); n.add_child(p); p.position = Vector3(x, y + 3.62, -66); for z in 16: b.box(Vector3(x, float(gh.call(x, -40.0 - z * 2.6)) + .165, -40.0 - z * 2.6), Vector3(.16, .02, 1.6), Color(.95, .78, .10))
		# Treppe, Gepaeckwagen, Tankwagen, Kegel
		var sx = x + 2.6; for i in 14: b.box(Vector3(sx + 3.4 - i * .25, y + .12 + i * .2, -53.7), Vector3(.28, .05, 1.2), GR, "metal")
		for e in [-.62, .62]: b.rod(Vector3(sx + 3.5, y + 1.0, -53.7 + e), Vector3(sx + .1, y + 3.7, -53.7 + e), .03, W, 8, "metal"); b.rod(Vector3(sx + 3.5, y + .1, -53.7 + e), Vector3(sx + .1, y + 2.8, -53.7 + e), .05, BL, 8, "paint")
		for i in 3:
			var cx = x - 6.5; var cz := -55.0 - i * 2.9; b.box(Vector3(cx, y + .5, cz), Vector3(1.5, .1, 2.3), Color(.85, .65, .08), "paint")
			for w in [-.8, .8]: for u in [-.7, .7]: b.lathe(Vector3(cx + u - .06, y + .2, cz + w), [Vector2(0, 0), Vector2(.2, 0), Vector2(.2, .12), Vector2(0, .12)], DK, 12, "rubber", Basis(Vector3.BACK, -PI / 2))
			for g in 5: Gear.bev(b, Vector3(cx - .4 + (g % 2) * .75, y + .74 + (g / 2) * .36, cz - .7 + (g % 3) * .65), Vector3(.62, .34, .5), .05, [Color(.12, .13, .16), Color(.45, .08, .08), Color(.10, .22, .35), Color(.30, .32, .34)][(g + i) % 4])
		for e in [Vector2(-17.5, -71), Vector2(17.5, -71), Vector2(0, -45), Vector2(3, -87)]: b.lathe(Vector3(x + e.x, float(gh.call(x + e.x, e.y)) + .07, e.y), [Vector2(.22, 0), Vector2(.22, .03), Vector2(.14, .04), Vector2(.03, .6), Vector2(0, .6)], Color(1, .35, .05), 12)
		if k == 1: Gear.bev(b, Vector3(x + 11, y + 1.75, -60), Vector3(2.4, 2.1, 6.2), .5, Color(.92, .93, .94), "paint"); Gear.bev(b, Vector3(x + 11, y + 1.45, -55.4), Vector3(2.3, 2.0, 1.9), .25, RD, "paint"); b.box(Vector3(x + 11, y + 1.95, -54.43), Vector3(1.9, .7, .04), DK, "dglass"); for w in [-62.0, -60.6, -55.4]: for u in [-1.0, 1.0]: b.lathe(Vector3(x + 11 + u * 1.05 - .15, y + .5, w), [Vector2(0, 0), Vector2(.48, 0), Vector2(.5, .05), Vector2(.5, .28), Vector2(0, .3)], DK, 18, "rubber", Basis(Vector3.BACK, -PI / 2))
		Npc.make(n, "", Looks.mk(830 + k, {"sex": 0.0, "outfit": "male_worksuit01"}), Vector3(x - 4.6, y + .1, -56.5), 1.2 + k, "look").face = false; k += 1
	for x in [-70.0, -23.0, 23.0, 70.0]: # Lichtmasten
		var y: float = gh.call(x, -38.0); b.rod(Vector3(x, y, -38), Vector3(x, y + 14, -38), .16, GR, 12, "metal", .09); b.box(Vector3(x, y + 14, -38.3), Vector3(2.2, .16, .6), GR, "metal"); b.box(Vector3(x, y + 13.9, -38.3), Vector3(2.0, .04, .5), Color(1, .96, .88), "emit3")
	Sites.fin(n, b)
