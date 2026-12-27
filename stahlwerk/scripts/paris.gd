class_name Paris extends RefCounted
## Wahrzeichen von Paris: Glaspyramide mit Arena, Triumphbogen am Karussell, Obelisk, Eiffelturm, Flugzeug
const AX := [-.949, -.315]
const ST := Color(.80, .74, .62)
const EI := Color(.40, .31, .23)
const FR := Color(.62, .64, .66)
static func setup(S: Sites, w: World) -> void:
	S.cfg = {"sites": []}
	var n := Node3D.new(); n.transform = Sites.frame({"d": AX, "o": [0.0, w.far_height(0, 0), 0.0]}); S.add_child(n); S.live["paris"] = n
	_pyramid(S, n); _court(S, n); S._far(n, "fsh")
	var a := Node3D.new(); a.transform = Sites.frame({"d": AX, "o": [-215.0, w.far_height(-215, -82), -82.0]}); S.add_child(a); _arc(a)
	var o := Node3D.new(); o.position = Vector3(-1075, w.far_height(-1075, -505), -505); o.rotation.y = .32; S.add_child(o); _obelisk(o)
	var e := Node3D.new(); e.position = Vector3(-3035, w.far_height(-3035, 280), 280); e.rotation.y = PI / 4; S.add_child(e); _eiffel(e)
	_openair(S, w)
	S.pos["paris"] = n.transform * Vector3(0, .1, 30); S.pos["term"] = n.transform * Vector3(15, .1, 31)
## Ring unter freiem Himmel vor dem Eiffelturm: hier kann man jederzeit kaempfen
static func _openair(S: Sites, w: World) -> void:
	var p := Vector3(-3035, 0, 280) + Vector3(sin(PI / 4), 0, cos(PI / 4)) * 118.0; p.y = w.far_height(p.x, p.z); var n := Node3D.new(); n.position = p; n.rotation.y = PI / 4; S.add_child(n)
	var b := MB.new(); b.box(Vector3(0, -.35, 0), Vector3(13, .9, 13), Color(.14, .14, .16), "mat"); Sites.fin(n, b)
	var rn := Gear.part(n, "gym_ring", func(x): Gear.ring(x, 5.6, .55), [[Vector3(0, .287, 0), Vector3(6.8, .575, 6.8)]]); rn.position = Vector3(0, .1, 0); S.eiffel = {"c": n.transform * Vector3(0, .675, 0), "r": 2.75, "sq": true, "basis": n.transform.basis}
	b = MB.new(); for q: float in [-1.0, 1.0]: for e: float in [-1.0, 1.0]:
		b.rod(Vector3(q * 6, 0, e * 6), Vector3(q * 6, 6.5, e * 6), .09, Color(.2, .2, .22), 8, "metal"); b.rod(Vector3(q * 6, 6.5, -6), Vector3(q * 6, 6.5, 6), .07, Color(.2, .2, .22), 8, "metal"); b.rod(Vector3(-6, 6.5, e * 6), Vector3(6, 6.5, e * 6), .07, Color(.2, .2, .22), 8, "metal")
	for i in 8: var x := -4.9 + (i % 4) * 3.26; var z := 6.0 if i < 4 else -6.0; b.cyl(Vector3(x, 6.1, z), .22, .3, Color(1, .96, .88), 12, "emit3")
	for s in 4: for i in 3: # Tribuenen
		var r := Basis(Vector3.UP, PI * .5 * s); if s == 0: continue
		b.xf = Transform3D(r, r * Vector3(0, 0, 8.6 + i * .9)); b.box(Vector3(0, .22 + i * .4, 0), Vector3(12, .45 + i * .8, .9), Color(.30, .31, .34), "metal"); b.box(Vector3(0, .50 + i * .8, -.1), Vector3(11.8, .06, .4), Color(.55, .10, .10)); b.xf = Transform3D()
	Sites.fin(n, b); for i in 14: var s := 1 + i % 3; var r := Basis(Vector3.UP, PI * .5 * s); Npc.make(n, "", Looks.rnd(700 + i, "npc"), r * Vector3(-4.8 + (i / 3) * 2.1, .1, 7.7), PI * .5 * s + PI, "look")
	for q: float in [-4.0, 4.0]: Sites.lamp(n, Vector3(q, 6, 0), 2.6, 13, Color(1, .96, .9))
	Sites.sign_(n, Vector3(0, 7.0, 6.1), "UFB PARIS OPEN AIR", .75, Color(1, .9, .6)); Npc.make(n, "Claire Dubois", Looks.mk(64, {"sex": 1.0, "outfit": "female_elegantsuit01", "hair": "bob01", "shoes": "shoes06", "skin": "young_caucasian_female"}), Vector3(4.6, .1, 7.6), 0, "idle", func(): Story.openair(), "Kampf ansetzen")
	S.pos["eiffel"] = n.transform * Vector3(0, .2, 12)
static func _pyr(n: Node3D, c: Vector3, B: float, H: float, k: int, gap: float) -> void:
	var g := MB.new(); var f := MB.new(); var L := sqrt(B * B + H * H)
	for s in 4:
		var bs := Basis(Vector3.UP, s * PI / 2); var top := c + Vector3(0, H, 0); g.xf = Transform3D(); var door := gap if s == 0 else 0.0
		var P := func(x: float, y: float) -> Vector3: return c + bs * Vector3(x, y, B * (1.0 - y / H))
		for r in k:
			var y0 := H * r / k; var y1 := H * (r + 1) / k; var w0 := B * (1 - y0 / H); var w1 := B * (1 - y1 / H)
			if door > 0 and y0 < 3.2:
				g.quad(P.call(-w0, y0), P.call(-door, y0), P.call(-door, y1), P.call(-w1, y1), Color.WHITE); g.quad(P.call(door, y0), P.call(w0, y0), P.call(w1, y1), P.call(door, y1), Color.WHITE)
			elif r == k - 1: g.tri(P.call(-w0, y0), P.call(w0, y0), top, Color.WHITE)
			else: g.quad(P.call(-w0, y0), P.call(w0, y0), P.call(w1, y1), P.call(-w1, y1), Color.WHITE)
		f.rod(P.call(B, 0), top, .11 if gap > 0 else .05, FR, 6, "metal"); f.rod(P.call(-B, 0), P.call(B, 0), .10 if gap > 0 else .05, FR, 6, "metal")
		# Rautennetz: Streben parallel zu den beiden Kanten
		for i in range(1, k):
			for m in [-1.0, 1.0]:
				var x0: float = m * (B - 2.0 * B * i / k); var y1 := H * (1.0 - float(i) / k); var ys := 0.0
				if door > 0 and (absf(x0) < door or absf(x0 + m * -B * 3.6 / H) < door or (x0 * (x0 - m * B * 3.6 / H) < 0)): ys = minf(3.6, y1)
				if y1 - ys > .2: f.rod(P.call(x0 - m * B * ys / H, ys), P.call(x0 - m * B * y1 / H, y1), .045 if gap > 0 else .025, FR, 4, "metal")
	var mt := StandardMaterial3D.new(); mt.albedo_color = Color(.62, .76, .82, .20); mt.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA; mt.cull_mode = BaseMaterial3D.CULL_DISABLED; mt.roughness = .04; mt.metallic = .3; mt.metallic_specular = .9
	var gm := MeshInstance3D.new(); gm.mesh = g.mesh(); gm.material_override = mt; gm.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; n.add_child(gm)
	var bd := StaticBody3D.new(); bd.collision_layer = 4; bd.collision_mask = 0; var cs := CollisionShape3D.new(); var sh: ConcavePolygonShape3D = gm.mesh.create_trimesh_shape(); sh.backface_collision = true; cs.shape = sh; bd.add_child(cs); n.add_child(bd); Sites.fin(n, f, false)
static func _pyramid(S: Sites, n: Node3D) -> void:
	_pyr(n, Vector3(0, .05, 0), 17.7, 21.65, 18, 2.4)
	var b := MB.new(); var C := Vector3.ZERO
	b.quad(Vector3(-17.4, .06, 17.4), Vector3(17.4, .06, 17.4), Vector3(17.4, .06, -17.4), Vector3(-17.4, .06, -17.4), Color(.62, .58, .50), "tile")
	b.box(Vector3(0, .07, 12.2), Vector3(3.0, .03, 13), Color(.60, .05, .05), "carpet")
	for s in [-2.5, 2.5]: b.box(Vector3(s, 1.7, 16.6), Vector3(.16, 3.4, 3.2), FR, "metal")
	b.box(Vector3(0, 3.45, 16.6), Vector3(5.2, .16, 3.4), FR, "metal")
	var seats := []
	for q in [[Vector3(1, 0, 0), 0.0, 8.6], [Vector3(-1, 0, 0), 0.0, 8.6], [Vector3(0, 0, -1), 0.0, 8.0], [Vector3(0, 0, 1), 5.6, 2.6], [Vector3(0, 0, 1), -5.6, 2.6]]:
		var d: Vector3 = q[0]; var sd := Vector3(d.z, 0, -d.x); var hw: float = q[2]
		for r in 6:
			var c: Vector3 = d * (8.3 + r * .95 + .47) + sd * float(q[1]); var h: float = .3 + r * .4; b.box(c + Vector3(0, h / 2, 0), Vector3(hw * 2, h, .95) if absf(d.z) > .5 else Vector3(.95, h, hw * 2), Color(.13, .13, .145), "std", "d"); var u := -hw + .1
			while u < hw - .5: u += .62; seats.append(Transform3D(Basis(sd * -1.0, Vector3.UP, -d).orthonormalized(), c + sd * u + Vector3(0, h, 0)))
	Sites.fin(n, b); var scr := Fsh.cage(n, C, "PARIS", 3.5)
	for g in 4: Sites.lamp(n, Vector3(cos(g * PI / 2 + .8) * 9, 8, sin(g * PI / 2 + .8) * 9), 2.4, 20, [Color(.55, .65, 1), Color(1, .5, .4)][g % 2])
	var cr := Fsh.crowd(n, seats); S.arena = {"c": n.transform * (C + Vector3(0, 1.05, 0)), "r": 4.35, "sq": false, "basis": n.transform.basis, "crowd": cr, "node": n, "screens": scr}
	Sites.act(n, Vector3(5.2, 1.2, 20.5), Vector3(2.0, 2.0, 2.0), "Kampf-Anmeldung", func(): Story.events()); Npc.make(n, "Leon Falkner", Looks.cast("Leon Falkner"), Vector3(-4.6, .03, 20.4), .2, "idle", func(): Story.talk("Leon")); Npc.make(n, "", Looks.mk(90, {"sex": 1.0, "outfit": "female_elegantsuit01", "hair": "bob02"}), Vector3(5.2, .03, 20.0), 0, "idle", func(): Story.events(), "Kampf-Anmeldung")
	b = MB.new(); b.box(Vector3(5.2, .55, 21.0), Vector3(2.0, 1.1, .5), Color(.07, .07, .08), "wood"); Sites.fin(n, b); Sites.sign_(n, Vector3(5.2, .65, 21.27), "UFB PARIS", .34, Kit.PAPER, 0, false); Sites.sign_(n, Vector3(0, 4.1, 18.3), "UFB PARIS", .9, Color(1, .25, .18))
## Hof: kleine Pyramiden, Wasserbecken, Creperie, Shuttle zum Flughafen
static func _court(_S: Sites, n: Node3D) -> void:
	for p in [Vector3(45, .05, 1), Vector3(-45, .05, -3), Vector3(3, .05, -47)]: _pyr(n, p, 2.9, 3.6, 5, 0.0)
	var b := MB.new(); var gr := Color(.34, .33, .33)
	for s in [-1.0, 1.0]:
		var t := [Vector3(s * 21, 0, 15), Vector3(s * 21, 0, -15), Vector3(s * 34, 0, 13)]; if s < 0: t = [t[1], t[0], t[2]]
		b.tri(t[0] + Vector3(0, .34, 0), t[2] + Vector3(0, .34, 0), t[1] + Vector3(0, .34, 0), Color(.16, .26, .28), "water")
		for i in 3: var a: Vector3 = t[i]; var c: Vector3 = t[(i + 1) % 3]; var m := (a + c) / 2; b.xf = Transform3D(Basis(Vector3.UP, atan2(c.x - a.x, c.z - a.z)), m); b.box(Vector3(0, .22, 0), Vector3(.7, .46, a.distance_to(c) + .5), gr, "stone")
		b.xf = Transform3D()
	for q in [[-14.0, Color(.55, .10, .10), "CRÊPERIE"], [15.0, Color(.05, .20, .45), "AIR BADEN"]]:
		var x: float = q[0]; var c: Color = q[1]; b.box(Vector3(x, .5, 28.6), Vector3(3.6, 1.0, .12), c, "wood"); b.box(Vector3(x, 1.06, 28.7), Vector3(3.8, .07, .6), Color(.75, .72, .66), "stone"); b.box(Vector3(x, 1.3, 26.0), Vector3(3.6, 2.6, .1), c, "wood"); b.box(Vector3(x, 2.65, 27.5), Vector3(4.0, .1, 3.6), c.darkened(.2), "zinc")
		for s in [-1.75, 1.75]: b.box(Vector3(x + s, 1.3, 27.3), Vector3(.1, 2.6, 2.7), c, "wood")
		for i in 8: b.quad(Vector3(x - 2 + i * .5, 2.1, 30.2), Vector3(x - 1.5 + i * .5, 2.1, 30.2), Vector3(x - 1.5 + i * .5, 2.6, 29.2), Vector3(x - 2 + i * .5, 2.6, 29.2), Color(.92, .90, .85) if i % 2 else c, "two")
		Sites.sign_(n, Vector3(x, 2.86, 29.32), q[2], .42, Kit.PAPER)
	Sites.fin(n, b); Sites.lamp(n, Vector3(-14, 2.4, 27.6), 1.2, 6); Sites.lamp(n, Vector3(15, 2.4, 27.6), 1.2, 6)
	Npc.make(n, "", Looks.rnd(77, "npc"), Vector3(-14, .03, 27.4), 0, "idle", func(): Story.crepe(), "Crêpes kaufen"); Sites.act(n, Vector3(-14, 1.2, 28.8), Vector3(3.6, 1.6, 1.2), "Crêpes kaufen", func(): Story.crepe())
	Npc.make(n, "", Looks.mk(91, {"sex": 1.0, "outfit": "female_elegantsuit01"}), Vector3(15, .03, 27.4), 0, "idle", func(): Story.fly(), "Shuttle zum Flughafen"); Sites.act(n, Vector3(15, 1.2, 28.8), Vector3(3.6, 1.6, 1.2), "Shuttle zum Flughafen", func(): Story.fly())
static func _arc(n: Node3D) -> void:
	var b := MB.new(); var pk := Color(.70, .47, .42)
	for k in 2:
		b.xf = Transform3D(Basis(Vector3.UP, k * PI), Vector3.ZERO); b.arch_wall(-3.1, 3.1, 0, 9.4, 3.3, 2.1, 4.8, 3.3, ST, "stone", 14)
		for s in [-1, 1]: b.arch_wall(minf(s * 3.1, s * 9.6), maxf(s * 3.1, s * 9.6), 0, 9.4, 3.3, 1.35, 3.2, 3.3, ST, "stone", 12)
		b.quad(Vector3(9.6, 0, 3.3), Vector3(9.6, 0, -3.3), Vector3(9.6, 9.4, -3.3), Vector3(9.6, 9.4, 3.3), ST, "stone")
		for x in [-9.0, -3.1, 3.1, 9.0]:
			b.box(Vector3(x, .8, 4.0), Vector3(1.0, 1.6, 1.0), ST, "stone"); b.lathe(Vector3(x, 1.6, 4.0), [Vector2(.42, 0), Vector2(.36, .2), Vector2(.35, 3), Vector2(.30, 5.9), Vector2(.46, 6.4), Vector2(.46, 6.6)], pk, 14, "stone"); b.box(Vector3(x, 8.75, 3.9), Vector3(1.05, 1.1, 1.2), ST, "stone")
			b.lathe(Vector3(x, 9.95, 4.0), [Vector2(.30, 0), Vector2(.34, .7), Vector2(.22, 1.2), Vector2(.30, 1.7), Vector2(.10, 2.0), Vector2(.15, 2.2), Vector2(0, 2.4)], ST.darkened(.1), 10, "stone")
		b.box(Vector3(0, 11.6, 3.05), Vector3(5.6, 2.4, .1), ST.darkened(.18), "stone")
	b.xf = Transform3D(); b.box(Vector3(0, 9.65, 0), Vector3(20.4, .55, 7.8), ST, "stone"); b.box(Vector3(0, 11.8, 0), Vector3(17.6, 3.8, 6.0), ST, "stone"); b.box(Vector3(0, 13.85, 0), Vector3(18.4, .4, 6.8), ST, "stone"); b.box(Vector3(0, 14.4, 0), Vector3(6.5, .8, 4.6), ST, "stone")
	var bz := Color(.24, .33, .28)
	for x in [-1.8, -.6, .6, 1.8]:
		b.ball(Vector3(x, 16.3, 1.0), .5, bz, 10, "metal", Vector3(.7, .8, 1.7)); b.rod(Vector3(x, 16.5, 1.7), Vector3(x, 17.4, 2.2), .22, bz, 8, "metal"); b.rod(Vector3(x, 17.4, 2.1), Vector3(x, 17.1, 2.75), .15, bz, 8, "metal")
		for l in [[-.2, 1.6], [.2, 1.6], [-.2, .3], [.2, .3]]: b.rod(Vector3(x + l[0], 16.1, l[1]), Vector3(x + l[0], 14.8, l[1]), .08, bz, 6, "metal")
	b.box(Vector3(0, 15.6, -1.1), Vector3(1.6, 1.3, 1.2), bz, "metal"); b.lathe(Vector3(0, 15.8, -1.1), [Vector2(.4, 0), Vector2(.35, 1.2), Vector2(.12, 1.7), Vector2(.2, 1.95), Vector2(0, 2.2)], bz, 10, "metal"); Sites.fin(n, b)
static func _obelisk(n: Node3D) -> void:
	var b := MB.new(); var c := Color(.66, .45, .36); var g := Color(.62, .56, .50)
	b.box(Vector3(0, .5, 0), Vector3(9, 1.0, 9), g, "stone"); b.box(Vector3(0, 2.0, 0), Vector3(5.4, 2.4, 5.4), g, "stone"); b.box(Vector3(0, 5.4, 0), Vector3(3.8, 4.4, 3.8), g, "stone"); b.box(Vector3(0, 7.8, 0), Vector3(4.3, .4, 4.3), g, "stone")
	for i in 4:
		var q := Basis(Vector3.UP, i * PI / 2); b.quad(q * Vector3(-1.22, 8, 1.22), q * Vector3(1.22, 8, 1.22), q * Vector3(.85, 29, .85), q * Vector3(-.85, 29, .85), c, "stone"); b.tri(q * Vector3(-.85, 29, .85), q * Vector3(.85, 29, .85), Vector3(0, 31.2, 0), Color(.95, .74, .25), "metal")
		for k in 13: for x in [-.45, 0.0, .45]: b.xf = Transform3D(q, Vector3.ZERO); b.box(Vector3(x, 9.4 + k * 1.45, 1.235 - .0176 * (1.45 * k + 1.4)), Vector3(.22, .5 + .3 * float((k + int(x * 3)) % 2), .03), c.darkened(.35)); b.xf = Transform3D()
	Sites.fin(n, b)
## halbe Breite des Turms in der Hoehe y
static func _ew(y: float) -> float:
	var K := [[0, 62.5], [57, 35.5], [115, 20.0], [160, 13.0], [210, 8.6], [276, 5.2], [300, 3.0]]
	for i in 6: if y <= K[i + 1][0]: return lerpf(K[i][1], K[i + 1][1], (y - K[i][0]) / float(K[i + 1][0] - K[i][0]))
	return 3.0
static func _lat(b: MB, A: Array, B: Array, r: float, r2: float) -> void:
	for i in 4:
		var j := (i + 1) % 4; b.rod(A[i], B[i], r, EI, 4); b.rod(B[i], B[j], r2, EI, 4)
		for k in 2: var t0 := k / 2.0; var t1 := (k + 1) / 2.0; b.rod(A[i].lerp(B[i], t0), A[j].lerp(B[j], t1), r2, EI, 4); b.rod(A[j].lerp(B[j], t0), A[i].lerp(B[i], t1), r2, EI, 4)
static func _eiffel(n: Node3D) -> void:
	var b := MB.new(); var f := MB.new(); var Y := [0.0, 14.0, 28.0, 42.0, 57.0, 72.0, 86.0, 100.0, 115.0]
	for sx in [-1.0, 1.0]:
		for sz in [-1.0, 1.0]:
			var R := func(y: float) -> Array: var o := _ew(y); var w := lerpf(25.0, 14.5, minf(1, y / 57.0)) if y < 57.1 else lerpf(14.5, 9.5, (y - 57) / 58.0); return [Vector3(sx * o, y, sz * o), Vector3(sx * (o - w), y, sz * o), Vector3(sx * (o - w), y, sz * (o - w)), Vector3(sx * o, y, sz * (o - w))]
			for i in 8: _lat(b, R.call(Y[i]), R.call(Y[i + 1]), .85, .42)
			for p in R.call(0.0): f.box(p + Vector3(0, .8, 0), Vector3(6, 3.6, 6), Color(.62, .58, .50), "stone")
	var y := 115.0
	while y < 275:
		var z := minf(276, y + maxf(7.0, _ew(y) * .85)); if 276 - z < 4: z = 276
		var a := _ew(y); var c := _ew(z); _lat(b, [Vector3(a, y, a), Vector3(-a, y, a), Vector3(-a, y, -a), Vector3(a, y, -a)], [Vector3(c, z, c), Vector3(-c, z, c), Vector3(-c, z, -c), Vector3(c, z, -c)], .62, .28); y = z
	for q in [[57.0, 37.5, 4.0], [115.0, 22.0, 3.6], [276.0, 8.2, 3.0]]:
		for i in 4: b.xf = Transform3D(Basis(Vector3.UP, i * PI / 2), Vector3.ZERO); b.box(Vector3(0, q[0], q[1] - 3.0 * q[1] / 37.5), Vector3(q[1] * 2, q[2], 6.0 * q[1] / 37.5), EI.darkened(.12)); b.box(Vector3(0, q[0] + q[2] * .5 + .6, q[1]), Vector3(q[1] * 2, 1.2, .2), EI.lightened(.08))
	for i in 4:
		b.xf = Transform3D(Basis(Vector3.UP, i * PI / 2), Vector3.ZERO); var p0 := Vector3.ZERO
		for k in 25:
			var g := PI * k / 24.0; var hy := 12.0 + 40.0 * sin(g); var p := Vector3(-cos(g) * 37.0, hy, _ew(hy) - .8)
			if k: b.rod(p0, p, .7, EI, 4); b.rod(p0 + Vector3(0, 3, 0), p + Vector3(0, 3, 0), .4, EI, 4); b.rod(p, p + Vector3(0, 3, 0), .25, EI, 4)
			p0 = p
	b.xf = Transform3D(); b.box(Vector3(0, 283, 0), Vector3(10, 10, 10), EI); b.lathe(Vector3(0, 288, 0), [Vector2(5, 0), Vector2(4, 5), Vector2(1.5, 9), Vector2(1.2, 14), Vector2(.4, 15), Vector2(.3, 42), Vector2(0, 42.2)], EI, 10); b.ball(Vector3(0, 304, 0), .8, Color(1, .85, .5), 8, "emit3"); Sites.fin(n, b, false); Sites.fin(n, f)
## Air-Baden-Maschine fuer den Flug, Nase nach +z
