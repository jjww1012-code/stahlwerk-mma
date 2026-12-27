class_name Props
## Stadtmoebel: Laternen, Baenke, Haltestellen, geparkte Autos ... als MultiMesh pro Stueck
static var cache := {}
const CARC := [Color(.75, .76, .78), Color(.06, .06, .07), Color(.30, .31, .33), Color(.88, .88, .86), Color(.10, .16, .30), Color(.42, .05, .05), Color(.20, .24, .22), Color(.45, .40, .33)]
static var _mx := Mutex.new() # wird auch aus Hintergrund-Threads gerufen
static func mesh(t: int) -> ArrayMesh: _mx.lock(); var m := _mesh(t); _mx.unlock(); return m
static func _mesh(t: int) -> ArrayMesh:
	if cache.has(t): return cache[t]
	var b := MB.new(); var dk := Color(.07, .08, .08); var wood := Color(.42, .27, .15)
	match t:
		1:
			b.lathe(Vector3.ZERO, [Vector2(.13, 0), Vector2(.12, .5), Vector2(.075, .62), Vector2(.05, 3.6), Vector2(.09, 3.7), Vector2(.05, 3.8)], dk, 8, "metal")
			b.lathe(Vector3(0, 3.8, 0), [Vector2(.10, 0), Vector2(.21, .52)], Color(1, .88, .66), 6, "emit"); b.lathe(Vector3(0, 4.32, 0), [Vector2(.25, 0), Vector2(.09, .19), Vector2(0, .33)], dk, 6, "metal")
		2, 20, 21, 22, 23, 24, 25, 26, 27: b = parked(CARC[maxi(0, t - 20)] if t >= 20 else CARC[0], t % 3)
		3:
			for i in 3: b.box(Vector3(0, .45, -.16 + i * .16), Vector3(1.7, .04, .13), wood, "wood")
			for i in 2: b.box(Vector3(0, .66 + i * .18, -.27 - i * .03), Vector3(1.7, .13, .035), wood, "wood")
			for x in [-.65, .65]: b.box(Vector3(x, .22, 0), Vector3(.06, .44, .42), dk, "metal"); b.box(Vector3(x, .66, -.26), Vector3(.05, .5, .05), dk, "metal")
		4: b.cyl(Vector3(0, .25, 0), .2, .62, Color(.16, .24, .18), 10, "metal"); b.rod(Vector3(0, 0, -.22), Vector3(0, 1.1, -.22), .03, dk, 6, "metal")
		5: b.box(Vector3(0, 1.0, 0), Vector3(.42, .62, .32), Color(.95, .76, .05)); b.box(Vector3(0, .35, 0), Vector3(.08, .7, .08), dk, "metal")
		6: for i in 3: b.box(Vector3(-1.5 + i * 1.5, .8, 0), Vector3(1.35, 1.6, 1.2), [Color(.15, .35, .2), Color(.8, .8, .78), Color(.35, .2, .1)][i], "metal")
		7: b.box(Vector3(0, .9, 0), Vector3(.8, 1.8, .5), Color(.55, .1, .1), "metal"); b.box(Vector3(0, 1.1, .255), Vector3(.6, .9, .01), Color(.6, .8, .9), "emit")
		8: for i in 4: b.torus(Vector3(i * .8 - 1.2, .4, 0), .4, .025, Color(.6, .6, .62), 12, "metal", Basis(Vector3.RIGHT, PI / 2) * Basis(Vector3.UP, 0), TAU)
		9: b.box(Vector3(0, .7, 0), Vector3(.3, 1.4, .22), Color(.3, .32, .36), "metal")
		10: # Haltestelle mit Haeuschen (Vorderseite +z)
			for x in [-1.9, 1.9]: b.rod(Vector3(x, 0, -.9), Vector3(x, 2.35, -.9), .04, dk, 6, "metal"); b.rod(Vector3(x, 0, .35), Vector3(x, 2.35, .35), .04, dk, 6, "metal"); b.box(Vector3(x, 1.25, -.28), Vector3(.02, 1.8, 1.1), Color(.75, .85, .85), "glass")
			b.box(Vector3(0, 2.4, -.25), Vector3(4.1, .08, 1.6), Color(.24, .26, .27), "metal"); b.box(Vector3(0, 1.25, -.9), Vector3(3.8, 1.8, .02), Color(.75, .85, .85), "glass"); b.box(Vector3(-.4, .47, -.6), Vector3(2.4, .05, .38), wood, "wood"); b.box(Vector3(-.4, .23, -.6), Vector3(2.0, .44, .06), dk, "metal")
			b.box(Vector3(1.86, 1.25, -.28), Vector3(.07, 1.6, 1.05), Color(.9, .5, .2), "emit"); _stop(b, Vector3(2.5, 0, .5))
		11: _stop(b, Vector3.ZERO)
		12: 
			b.rod(Vector3.ZERO, Vector3(0, 3.4, 0), .06, Color(.35, .36, .36), 8, "metal"); b.box(Vector3(0, 3.0, .12), Vector3(.3, .95, .2), dk)
			for i in 3: b.ball(Vector3(0, 3.3 - i * .3, .21), .1, [Color(1, .08, .03), Color(.18, .13, .02), Color(.03, .16, .06)][i], 8, "emit" if i == 0 else "std", Vector3(1, 1, .4))
		13:
			for x in [-.7, .7]: for z in [-.7, .7]: b.rod(Vector3(x * 1.3, 0, z * 1.3), Vector3(x, 3.4, z), .07, wood, 6, "wood")
			b.box(Vector3(0, 3.4, 0), Vector3(1.7, .08, 1.7), wood, "wood"); for s in [[0, .8, 1.6, .05], [0, -.8, 1.6, .05], [.8, 0, .05, 1.6]]: b.box(Vector3(s[0], 3.9, s[1]), Vector3(s[2], .95, s[3]), wood, "wood")
			b.box(Vector3(0, 5.4, 0), Vector3(2, .07, 2), wood.darkened(.4), "wood"); for x in [-.75, .75]: for z in [-.75, .75]: b.rod(Vector3(x, 3.4, z), Vector3(x, 5.4, z), .05, wood, 6, "wood")
		14: 
			b.lathe(Vector3.ZERO, [Vector2(1.55, 0), Vector2(1.5, .1), Vector2(1.45, .6), Vector2(1.55, .68), Vector2(1.35, .68), Vector2(1.3, .35), Vector2(0, .35)], Color(.72, .64, .54), 20, "stone"); b.lathe(Vector3(0, .35, 0), [Vector2(.25, 0), Vector2(.17, .9), Vector2(.5, 1.05), Vector2(.55, 1.12), Vector2(.12, 1.1), Vector2(.08, 1.6), Vector2(0, 1.75)], Color(.72, .64, .54), 14, "stone"); b.cyl(Vector3(0, .5, 0), 1.34, .02, Color(.25, .42, .45), 20, "water")
		15: b.ball(Vector3(0, .4, 0), 1.1, Color(.45, .41, .37), 8, "stone", Vector3(1.2, .8, .9))
	cache[t] = b.mesh(); return cache[t]
static func _stop(b: MB, o: Vector3) -> void:
	b.rod(o, o + Vector3(0, 2.7, 0), .035, Color(.55, .56, .57), 8, "metal"); b.lathe(o + Vector3(0, 2.7, -.02), [Vector2(0, 0), Vector2(.24, 0), Vector2(.24, .04), Vector2(0, .04)], Color(.98, .82, .08), 18, "std", Basis(Vector3.RIGHT, PI / 2))
	b.torus(o + Vector3(0, 2.7, .03), .2, .02, Color(.02, .4, .18), 18, "std", Basis(Vector3.RIGHT, PI / 2)); b.box(o + Vector3(-.07, 2.7, .03), Vector3(.04, .22, .01), Color(.02, .4, .18)); b.box(o + Vector3(.07, 2.7, .03), Vector3(.04, .22, .01), Color(.02, .4, .18)); b.box(o + Vector3(0, 2.7, .03), Vector3(.14, .04, .01), Color(.02, .4, .18)); b.box(o + Vector3(0, 1.5, .04), Vector3(.35, .5, .02), Color(.92, .92, .9))
## einfache aber runde Autos fuer Verkehr / Parkplaetze.  Nase = +z
static func parked(col: Color, kind := 0) -> MB:
	var b := MB.new(); var L := 4.3 + kind * .22; var W := 1.80; var h: float = [1.44, 1.46, 1.62][kind]; var gl := Color(.025, .03, .035)
	var y0 := .22; var belt := .88 + (.1 if kind == 2 else 0.0); var pr: Array = [[-L / 2, .50, .72, .80], [-L / 2 + .10, .30, .86, .90], [-L / 2 + .55, y0, belt, .985], [-.3, y0, belt - .01, 1.0], [L / 2 - 1.25, y0, belt - .04, 1.0], [L / 2 - .45, .24, .74, .95], [L / 2 - .06, .32, .62, .80], [L / 2, .42, .52, .70]]
	for i in pr.size() - 1:
		var p: Array = pr[i]; var q: Array = pr[i + 1]; var w0: float = W / 2 * p[3]; var w1: float = W / 2 * q[3]; var m0: float = lerpf(p[1], p[2], .62); var m1: float = lerpf(q[1], q[2], .62)
		for s in [1.0, -1.0]:
			var A := [Vector3(s * w0 * .95, p[1], p[0]), Vector3(s * w1 * .95, q[1], q[0]), Vector3(s * w1, m1, q[0]), Vector3(s * w0, m0, p[0]), Vector3(s * w1 * .9, q[2], q[0]), Vector3(s * w0 * .9, p[2], p[0])]
			if s > 0: b.quad(A[1], A[0], A[3], A[2], col, "paint"); b.quad(A[2], A[3], A[5], A[4], col, "paint"); b.quad(Vector3(0, q[2] + .02, q[0]), A[4], A[5], Vector3(0, p[2] + .02, p[0]), col, "paint")
			else: b.quad(A[0], A[1], A[2], A[3], col, "paint"); b.quad(A[3], A[2], A[4], A[5], col, "paint"); b.quad(Vector3(0, p[2] + .02, p[0]), A[5], A[4], Vector3(0, q[2] + .02, q[0]), col, "paint")
	var r0 := -L / 2 + (.75 if kind == 1 else .18); var r1 := -L / 2 + (1.45 if kind == 1 else .62); var r2 := .15; var r3 := .98; var t := W / 2 * .78; var u := W / 2 * .90
	b.quad(Vector3(-u, belt - .02, r3), Vector3(u, belt - .02, r3), Vector3(t, h - .04, r2), Vector3(-t, h - .04, r2), gl, "dglass"); b.quad(Vector3(u, belt - .02, r0), Vector3(-u, belt - .02, r0), Vector3(-t, h - .05, r1), Vector3(t, h - .05, r1), gl, "dglass")
	for s in [1.0, -1.0]:
		var a := Vector3(s * u, belt - .02, r3); var c := Vector3(s * u, belt - .02, r0); var d := Vector3(s * t, h - .05, r1); var e := Vector3(s * t, h - .04, r2)
		if s > 0: b.quad(a, c, d, e, gl, "dglass")
		else: b.quad(c, a, e, d, gl, "dglass")
		for z in [-.35, r1 + .1]: b.rod(Vector3(s * (u + .005), belt, z), Vector3(s * (t + .01), h - .05, z + (.05 if z > -.5 else .1)), .035, col.darkened(.3) if kind else gl, 5, "paint")
		b.rod(Vector3(s * u, belt, r3), Vector3(s * t, h - .03, r2), .035, col, 5, "paint"); b.box(Vector3(s * (W / 2 + .07), belt + .08, r3 - .28), Vector3(.18, .12, .10), col, "paint")
		b.box(Vector3(s * .62, .62, L / 2 - .16), Vector3(.36, .13, .16), Color(.95, .95, .9), "emit"); b.box(Vector3(s * .66, .74, -L / 2 + .06), Vector3(.30, .13, .1), Color(.8, .03, .02), "emit")
		for z in [L / 2 - .84, -L / 2 + .80]:
			var ax := Basis(Vector3(0, 0, 1), PI / 2); b.lathe(Vector3(s * (W / 2 - .10) - .105, .32, z) if s > 0 else Vector3(s * (W / 2 - .10) - .105 + .21 - .21, .32, z), [Vector2(0, -.105), Vector2(.30, -.11), Vector2(.325, -.07), Vector2(.325, .07), Vector2(.30, .11), Vector2(0, .105)], Color(.03, .03, .03), 16, "rubber", ax); b.lathe(Vector3(s * (W / 2 + .012) , .32, z), [Vector2(0, -.012), Vector2(.21, -.008), Vector2(.22, .008), Vector2(0, .012)], Color(.5, .5, .52), 10, "metal", ax)
	b.quad(Vector3(-t, h - .04, r2), Vector3(t, h - .04, r2), Vector3(t, h, (r1 + r2) / 2), Vector3(-t, h, (r1 + r2) / 2), col, "paint"); b.quad(Vector3(-t, h, (r1 + r2) / 2), Vector3(t, h, (r1 + r2) / 2), Vector3(t, h - .05, r1), Vector3(-t, h - .05, r1), col, "paint")
	b.box(Vector3(0, .50, L / 2 - .02), Vector3(.9, .14, .05), Color(.03, .03, .03)); b.box(Vector3(0, .42, L / 2 + .012), Vector3(.5, .11, .01), Color(.92, .92, .92)); b.box(Vector3(0, .56, -L / 2 - .005), Vector3(.5, .11, .01), Color(.92, .92, .92)); return b
## Laternen, Ampeln, Baenke usw. gehoeren an den Rand: alles, was auf einer Fahrbahn steht, wird zur Seite geschoben oder weggelassen
static func clean(pr: PackedFloat32Array, rd: Dictionary, h: PackedFloat32Array, o: Vector3) -> PackedFloat32Array:
	var out := PackedFloat32Array(); var sig: Array = []
	for i in range(0, pr.size(), 5):
		var t := int(pr[i]); var p := Vector2(pr[i + 1], pr[i + 3]); var ry := pr[i + 4]; var ok := true; var moved := false
		var im := false # nichts in Tunneleinfahrten stellen
		for q in G.world.portals: var w := p - Vector2(q[0], q[2]); if absf(w.x) < 40 and absf(w.y) < 40: var ta: float = w.x * q[3] + w.y * q[4]; if ta > -3.0 and ta < 26.0 and absf(w.x * q[4] - w.y * q[3]) < q[5] + 1.6: im = true
		if im: continue
		if t in [13, 14, 15]: out.append_array(pr.slice(i, i + 5)); continue
		if t == 2:
			var c := _road(p, rd); if c.size() and c.d < c.w - .7: continue
			out.append_array(pr.slice(i, i + 5)); continue
		var gap: float = {10: 1.5, 1: .7, 12: .8}.get(t, .9)
		if t == 12:
			var c := _road(p, rd)
			if c.size() and c.d < c.w + gap: var s := 1.0 if c.hw == 0 else -1.0; p = c.q + c.n * s * (c.w + gap); ry = atan2(-c.n.y * s, c.n.x * s); moved = true
			for q in sig: if q.distance_to(p) < 9.0: ok = false
			if not ok: continue
		for k in 4:
			var c := _road(p, rd); if c.is_empty() or c.d >= c.w + gap - .05: break
			var n: Vector2 = (p - c.q) / c.d if c.d > .05 else c.n; p = c.q + n * (c.w + gap); moved = true
		if moved: var c := _road(p, rd); if c.size() and c.d < c.w + .25: continue
		if p.x < o.x - 6 or p.y < o.z - 6 or p.x > o.x + 518 or p.y > o.z + 518: continue
		if t == 12: sig.append(p)
		var y: float = World.hsamp(h, p.x - o.x, p.y - o.z) if moved else pr[i + 2]; out.append_array(PackedFloat32Array([t, p.x, y, p.y, ry]))
	return out
## naechste Fahrbahn, gemessen am Rand: {d Abstand zur Mitte, w halbe Breite, q Punkt, n Normale}
static func _road(p: Vector2, rd: Dictionary) -> Dictionary:
	var best := {}; var bd := 6.0; var c := Vector2i(floori(p.x / Roads.GS), floori(p.y / Roads.GS))
	for dz in range(-1, 2): for dx in range(-1, 2):
		for q in rd.g.get(c + Vector2i(dx, dz), []):
			var e: Dictionary = rd.e[q[0]]; if not e.drv or e.l != 0: continue
			var A: Vector3 = e.p[q[1]]; var B: Vector3 = e.p[q[1] + 1]; var a := Vector2(A.x, A.z); var b := Vector2(B.x, B.z); var x := Geometry2D.get_closest_point_to_segment(p, a, b); var d := x.distance_to(p)
			if d - e.w < bd: var u := (b - a).normalized(); bd = d - e.w; best = {"d": d, "w": e.w, "q": x, "n": Vector2(-u.y, u.x), "hw": absi(int(p.x * 3.0) + int(p.y)) % 2}
	return best
static func place(n: Node3D, body: StaticBody3D, pr: PackedFloat32Array, _o: Vector3) -> void:
	var by := {}; var cars := []; var masten := []
	for i in range(0, pr.size(), 5):
		var t := int(pr[i]); var p := Vector3(pr[i + 1], pr[i + 2], pr[i + 3]); var key := t
		if t == 2: key = 20 + int(fposmod(p.x * 7.13 + p.z * 3.71, 8.0))
		if not by.has(key): by[key] = []
		by[key].append(Transform3D(Basis(Vector3.UP, pr[i + 4]), p)); var cd := {}
		if t == 2: cd = {"t": by[key][-1], "k": key, "i": by[key].size() - 1, "gone": false, "c": null, "mi": null}; cars.append(cd)
		var sh: Shape3D = null; var y := 0.0
		match t:
			2: sh = BoxShape3D.new(); sh.size = Vector3(1.8, 1.4, 4.4); y = .72
			1, 12: sh = CylinderShape3D.new(); sh.radius = .12; sh.height = 4; y = 2
			3: sh = BoxShape3D.new(); sh.size = Vector3(1.7, .5, .5); y = .25
			10: sh = BoxShape3D.new(); sh.size = Vector3(3.9, 2.3, .1); y = 1.2
			14, 15: sh = CylinderShape3D.new(); sh.radius = 1.4; sh.height = .8; y = .4
			6, 7, 5, 9: sh = BoxShape3D.new(); sh.size = Vector3(.8, 1.6, .6); y = .8
		if sh:
			var c := CollisionShape3D.new(); c.shape = sh; c.transform = Transform3D(Basis(Vector3.UP, pr[i + 4]), p + Vector3(0, y, 0) + (Basis(Vector3.UP, pr[i + 4]) * Vector3(0, 0, -.9) if t == 10 else Vector3.ZERO)); body.add_child(c); if t == 2: cd.c = c
			if t in [1, 12]: var ma := {"c": c, "k": key, "i": by[key].size() - 1, "mi": null, "p": p}; c.set_meta("mast", ma); masten.append(ma)
	for t in by:
		var m := MultiMesh.new(); m.transform_format = MultiMesh.TRANSFORM_3D; m.mesh = mesh(t); m.instance_count = by[t].size(); for i in by[t].size(): m.set_instance_transform(i, by[t][i])
		var mi := MultiMeshInstance3D.new(); mi.multimesh = m; mi.name = "pr%d" % t; n.add_child(mi)
		for q in cars + masten: if q.k == t: q.mi = mi
		if t in [3, 4, 5, 9, 13, 15]: mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	n.set_meta("cars", cars); var lp: Array = []; for i in range(0, pr.size(), 5): if int(pr[i]) == 1: lp.append(Vector3(pr[i + 1], pr[i + 2], pr[i + 3]))
	n.set_meta("lamps", lp); n.set_meta("masten", masten)
## Laterne oder Schild knickt um; true, wenn sie noch stand
static func umfahren(ma: Dictionary, f: Vector3) -> bool:
	if not is_instance_valid(ma.c) or ma.c.disabled or not is_instance_valid(ma.mi): return false
	ma.c.set_deferred("disabled", true); var mm: MultiMesh = ma.mi.multimesh; var tr: Transform3D = ma.mi.global_transform * mm.get_instance_transform(ma.i); mm.set_instance_transform(ma.i, Transform3D(Basis().scaled(Vector3.ONE * .0001), Vector3(0, -500, 0)))
	var m := MeshInstance3D.new(); m.mesh = mm.mesh; ma.mi.add_child(m); m.global_transform = tr; var ax := Vector3.UP.cross(Vector3(f.x, 0, f.z).normalized()); if ax.length() < .5: ax = Vector3.RIGHT
	var w := m.create_tween(); w.tween_method(func(u: float): m.global_basis = Basis(ax.normalized(), u) * tr.basis, 0.0, 1.5, .55).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN); Sfx.at("crash", tr.origin, -6, 1.5)
	var nn: Node = ma.mi.get_parent(); if nn.has_meta("lamps"): var l: Array = nn.get_meta("lamps"); for i in range(l.size() - 1, -1, -1): if (l[i] as Vector3).distance_to(ma.p) < .3: l.remove_at(i)
	return true
## Einfahrt Michaelstunnel: Sandstein mit Bogen, Betonring, Schild, Ampeln, Hoehenbegrenzung
static func _michael(n: Node3D, body: StaticBody3D, b: MB, hw: float) -> void:
	var S := Color(.64, .47, .38); var B := Color(.62, .61, .58); var H := 8.6; var W := hw + 6.5; var a := 5.08; var P := []; for i in 17: var w := PI - PI * i / 16.0; P.append(Vector2(a * cos(w), 3.15 + 2.28 * sin(w)))
	P.push_front(Vector2(-a, -.6)); P.append(Vector2(a, -.6))
	for i in P.size() - 1:
		var p: Vector2 = P[i]; var q: Vector2 = P[i + 1]; var pp := Vector2(p.x, H) if p.y > 3 and q.y > 3 else p; var qq := Vector2(q.x, H) if p.y > 3 and q.y > 3 else q
		if p.y > 3 and q.y > 3: b.quad(Vector3(p.x, p.y, .3), Vector3(q.x, q.y, .3), Vector3(qq.x, qq.y, .3), Vector3(pp.x, pp.y, .3), S, "stone")
		b.quad(Vector3(p.x, p.y, .62), Vector3(p.x, p.y, -1.6), Vector3(q.x, q.y, -1.6), Vector3(q.x, q.y, .62), B, "plaster"); b.quad(Vector3(q.x, q.y, .62), Vector3(q.x, q.y, -1.6), Vector3(p.x, p.y, -1.6), Vector3(p.x, p.y, .62), B, "plaster")
		var m := Vector2(0, 2.6); var p2 := p + (p - m).normalized() * .55; var q2 := q + (q - m).normalized() * .55; if p.y < 0: p2.y = p.y
		if q.y < 0: q2.y = q.y
		b.quad(Vector3(p.x, p.y, .62), Vector3(q.x, q.y, .62), Vector3(q2.x, q2.y, .62), Vector3(p2.x, p2.y, .62), B, "stone"); b.quad(Vector3(p2.x, p2.y, .62), Vector3(q2.x, q2.y, .62), Vector3(q2.x, q2.y, .2), Vector3(p2.x, p2.y, .2), B, "stone")
	for s in [-1.0, 1.0]:
		b.box(Vector3(s * (a + W) / 2, H / 2 - 1.5, -.5), Vector3(W - a, H + 3, 1.6), S, "stone"); b.box(Vector3(s * (W - .5), H / 2 - 1.4, -.3), Vector3(1.2, H + 3.4, 2.0), S.lightened(.08), "stone")
		b.box(Vector3(s * (a + 1.25), 2.9, .75), Vector3(.34, 1.0, .28), Color(.05, .05, .055), "metal"); for k in 3: b.ball(Vector3(s * (a + 1.25), 3.2 - k * .3, .90), .10, [Color(.25, .03, .02), Color(.25, .17, .02), Color(.1, 1.0, .35)][k], 12, "std" if k < 2 else "emit")
	b.box(Vector3(0, H + .2, -.4), Vector3(W * 2 + .5, .45, 2.3), S.lightened(.14), "stone"); b.box(Vector3(0, H + .5, -.4), Vector3(W * 2 + .1, .2, 1.9), S, "stone"); b.box(Vector3(0, 6.75, .72), Vector3(6.4, .85, .10), Color(.04, .13, .40), "std"); b.box(Vector3(0, 6.75, .70), Vector3(6.55, 1.0, .09), Color(.9, .9, .9), "std")
	var mi := MeshInstance3D.new(); mi.mesh = b.mesh(); n.add_child(mi); var cs := CollisionShape3D.new(); var sh := mi.mesh.create_trimesh_shape(); sh.backface_collision = true; cs.shape = sh; body.add_child(cs)
	var l := Label3D.new(); l.text = "Michaelstunnel  2,5 km"; l.font = Kit.font(700); l.font_size = 96; l.pixel_size = .0052; l.outline_size = 0; l.double_sided = false; l.visibility_range_end = 220; l.transform = b.xf * Transform3D(Basis(), Vector3(0, 6.75, .79)); n.add_child(l)
static func portal(n: Node3D, body: StaticBody3D, t: Array) -> void:
	# t: x,y,z,dx,dz(in den Berg),halbe Breite
	var b := MB.new(); var hw: float = t[5] + 1.0; var c := Color(.62, .58, .52); var f := Vector3(-t[3], 0, -t[4]); b.xf = Transform3D(Basis(Vector3.UP.cross(f), Vector3.UP, f), Vector3(t[0], t[1], t[2]))
	var W := hw + 5.0; var H := 9.5; var o := 5.5
	if t[5] > 4.1 and (absf(t[0] + 543.62) < 2 or absf(t[0] - 721.87) < 2): _michael(n, body, b, hw); return
	for s in [-1.0, 1.0]: b.box(Vector3(s * (hw + W) / 2, H / 2 - 1.5, -.5), Vector3(W - hw, H + 3, 1.6), c, "stone"); b.box(Vector3(s * (hw + .3), 2.7, -11), Vector3(.5, 6.5, 22), c.darkened(.2), "stone")
	b.box(Vector3(0, (o + H) / 2, -.5), Vector3(hw * 2, H - o, 1.6), c, "stone"); b.box(Vector3(0, H + .15, -.4), Vector3(W * 2 + .6, .5, 2.2), c.lightened(.1), "stone"); b.box(Vector3(0, o + .3, -11), Vector3(hw * 2 + 1, .5, 22), c.darkened(.3), "stone")
	b.box(Vector3(0, o + 1.3, .33), Vector3(minf(hw * 1.4, 6), .8, .06), Color(.05, .16, .42), "std")
	var mi := MeshInstance3D.new(); mi.mesh = b.mesh(); n.add_child(mi); var cs := CollisionShape3D.new(); var sh := mi.mesh.create_trimesh_shape(); sh.backface_collision = true; cs.shape = sh; body.add_child(cs)
