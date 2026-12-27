class_name OrtAugust
## Augustaplatz: Brunnen, Augustasee, Uhr, Pflaster, Platanen, Goldenes Kreuz, Stahlbad, Kongresshaus, KVV-Pavillon.
## Umrisse aus OpenStreetMap, Hoehen aus LoD2, Aussehen nach freien Fotos (Wikimedia Commons).
const HIDE := [89133278, 114804488, 264005742, 240691500, 263137615]
const F1 := [Vector2(142.5, -3.9), Vector2(151.5, -8.1), Vector2(168.1, 23.3), Vector2(167.5, 26.1), Vector2(164.9, 27.5), Vector2(160.9, 27.8), Vector2(158.5, 26.5), Vector2(157.9, 24.1), Vector2(159.5, 21.6), Vector2(161.5, 20.1), Vector2(153.5, 5.0), Vector2(146.4, 7.8), Vector2(142.5, 6.6), Vector2(140.8, 2.9), Vector2(140.7, -1.4)]
const LK := [Vector2(175.7, 42.7), Vector2(195.4, 84.7), Vector2(194.6, 88.3), Vector2(192.5, 90.8), Vector2(189.6, 93.7), Vector2(185.2, 98.8), Vector2(185.7, 104.7), Vector2(185.6, 108.2), Vector2(184.0, 111.0), Vector2(179.1, 114.5), Vector2(172.8, 114.8), Vector2(168.1, 111.8), Vector2(165.1, 107.8), Vector2(165.3, 92.5), Vector2(170.1, 91.9), Vector2(172.5, 91.5), Vector2(172.6, 89.4), Vector2(170.9, 86.3), Vector2(165.3, 86.4), Vector2(155.5, 86.7), Vector2(153.6, 82.9), Vector2(153.5, 75.4), Vector2(156.6, 72.0), Vector2(175.2, 70.7), Vector2(179.3, 68.6), Vector2(180.7, 65.1), Vector2(180.7, 60.7), Vector2(176.2, 50.3), Vector2(173.2, 51.2), Vector2(170.5, 50.4), Vector2(169.2, 48.5), Vector2(169.8, 45.6)]
const P1 := [Vector2(133, -9), Vector2(149.5, -13.5), Vector2(152.5, -9.5), Vector2(169.8, 22.5), Vector2(171.5, 28.5), Vector2(165.5, 35), Vector2(157, 29.5), Vector2(150, 22), Vector2(141, 8), Vector2(136.5, 0)]
const P2 := [Vector2(153.5, 99.5), Vector2(165.1, 107.8), Vector2(168.1, 111.8), Vector2(172.8, 114.8), Vector2(179.1, 114.5), Vector2(184.0, 111.0), Vector2(185.6, 108.2), Vector2(185.7, 104.7), Vector2(185.2, 98.8), Vector2(189.6, 93.7), Vector2(192.5, 90.8), Vector2(195.4, 84.7), Vector2(201.5, 84.5), Vector2(200.2, 90.5), Vector2(198.6, 93.5), Vector2(198, 99), Vector2(200, 106), Vector2(203.2, 113), Vector2(204.6, 119.5), Vector2(201.5, 123.5), Vector2(197, 125.8), Vector2(192.6, 125.4), Vector2(190.3, 130.4), Vector2(186, 137), Vector2(179.5, 137.5), Vector2(178.5, 131.6), Vector2(162, 131.6), Vector2(159, 131), Vector2(156, 118)]
const P3 := [Vector2(150.6, 31.9), Vector2(160.9, 52.4), Vector2(167.5, 54), Vector2(170, 51), Vector2(169, 48), Vector2(169.4, 46), Vector2(165.5, 35), Vector2(157, 29.5), Vector2(153.5, 26.5)]
const PLAT := [Vector2(178.5, 43.9), Vector2(181.5, 49.5), Vector2(184.5, 55.1), Vector2(187.5, 60.7), Vector2(190.5, 66.3), Vector2(193.5, 71.9), Vector2(181.9, 22.6), Vector2(178.7, 16.9), Vector2(175.6, 11.3), Vector2(172.4, 5.7), Vector2(169.3, 0.0), Vector2(166.2, -5.6), Vector2(163.0, -11.3), Vector2(187.6, 33.3), Vector2(190.7, 39.2), Vector2(193.8, 45.1), Vector2(196.9, 51.0), Vector2(201.2, 58.8), Vector2(204.0, 64.2), Vector2(206.8, 69.6), Vector2(217.6, 88.7), Vector2(220.8, 94.5), Vector2(230.3, 111.8), Vector2(233.5, 117.5), Vector2(240.1, 130.7), Vector2(244.0, 136.5), Vector2(216.4, 138.6), Vector2(223.6, 149.9), Vector2(227.2, 155.5), Vector2(226.3, 135.4), Vector2(229.0, 140.3), Vector2(195.7, 104.9), Vector2(198.8, 110.5), Vector2(207.4, 101.2), Vector2(210.1, 106.6), Vector2(212.9, 112.0)]
const GKP := [Vector2(161.0, -29.28), Vector2(177.78, 6.97), Vector2(192.73, 6.27), Vector2(200.14, 5.48), Vector2(212.3, 4.56), Vector2(211.9, -3.1), Vector2(194.0, -2.23), Vector2(190.03, -3.09), Vector2(182.78, -18.82), Vector2(210.3, -25.16), Vector2(209.5, -33.57), Vector2(187.98, -28.95), Vector2(179.03, -26.8), Vector2(177.86, -29.77), Vector2(175.86, -29.3)]
const SBP := [Vector2(107.76, -11.08), Vector2(121.5, -1.75), Vector2(128.9, -6.8), Vector2(131.23, -8.22), Vector2(122.6, -13.77), Vector2(122.9, -14.31), Vector2(114.07, -19.61)]
const KGP := [Vector2(178.2, 166.2), Vector2(131.3, 163.95), Vector2(130.3, 182.6), Vector2(129.3, 200.1), Vector2(128.9, 209.7), Vector2(144.1, 210.4), Vector2(152.5, 214.0), Vector2(160.9, 214.4), Vector2(177.9, 211.8), Vector2(190.2, 212.4), Vector2(191.9, 203.6), Vector2(191.3, 186.7), Vector2(181.0, 186.2), Vector2(178.0, 170.2)]
const KOLD := [Vector2(195.24, 165.27), Vector2(183.31, 164.47), Vector2(180.99, 166.39), Vector2(180.8, 186.2), Vector2(191.33, 186.67), Vector2(197.14, 167.83)]
const SAND := Color(.80, .73, .62)
const SAND2 := Color(.86, .80, .69)
const GRAN := Color(.40, .25, .22)
const ZN := Color(.46, .50, .55)
const DG := Color(.05, .065, .075)
const IR := Color(.10, .11, .11)
const SETT := Color(.48, .37, .32)
const GOLD := Color(.80, .62, .28)
static var _hc := {}

static func build(_S: Sites, n: Node3D) -> void:
	_hc.clear()
	_pflaster(n)
	await Engine.get_main_loop().process_frame
	if not is_instance_valid(n): return
	_brunnen(n)
	await Engine.get_main_loop().process_frame
	if not is_instance_valid(n): return
	_see(n)
	await Engine.get_main_loop().process_frame
	if not is_instance_valid(n): return
	_moebel(n)
	await Engine.get_main_loop().process_frame
	if not is_instance_valid(n): return
	_gruen(n)
	await Engine.get_main_loop().process_frame
	if not is_instance_valid(n): return
	_kreuz(n)
	await Engine.get_main_loop().process_frame
	if not is_instance_valid(n): return
	_stahlbad(n)
	await Engine.get_main_loop().process_frame
	if not is_instance_valid(n): return
	_kongress(n)
	await Engine.get_main_loop().process_frame
	if not is_instance_valid(n): return
	_kvv(n)
	await OrtKirche.build(n)
	if not is_instance_valid(n): return
	await Engine.get_main_loop().process_frame
	if not is_instance_valid(n): return
	_hc.clear()

# ---------------------------------------------------------------- Helfer
static func H(x: float, z: float) -> float:
	var k := Vector2i(floori(x / 512.0), floori(z / 512.0))
	if not _hc.has(k):
		var a := PackedFloat32Array()
		var c: World.Chunk = G.world.chunks.get(k)
		if c != null and c.h.size() > 0:
			a = c.h
		else:
			var p := Pack.open("%sm_%d_%d.bin" % [G.world.dir, k.x, k.y])
			if p != null:
				a = p.f32("h")
		_hc[k] = a
	var h: PackedFloat32Array = _hc[k]
	if h.size() == 0:
		return 160.5
	return World.hsamp(h, x - k.x * 512.0, z - k.y * 512.0)
## lokale Achsen: x von a nach b (von aussen gesehen nach rechts), z nach aussen
static func _frame(a: Vector2, b: Vector2, y: float) -> Transform3D:
	var d := (b - a).normalized()
	return Transform3D(Basis(Vector3(d.x, 0, d.y), Vector3.UP, Vector3(-d.y, 0, d.x)), Vector3(a.x, y, a.y))
static func _at(p: Vector3, r := 0.0, s := 1.0) -> Transform3D:
	return Transform3D(Basis(Vector3.UP, r) * Basis.from_scale(Vector3(s, s, s)), p)
static func _ori(p: Array) -> Array:
	var s := 0.0
	for i in p.size():
		var a: Vector2 = p[i]
		var b: Vector2 = p[(i + 1) % p.size()]
		s += a.x * b.y - b.x * a.y
	var q := p.duplicate()
	if s > 0.0:
		q.reverse()
	return q
static func _smooth(p: Array) -> Array:
	var o := p
	for _k in 2:
		var q := []
		for i in o.size():
			var a: Vector2 = o[i]
			var b: Vector2 = o[(i + 1) % o.size()]
			var t := minf(.25, .8 / maxf(a.distance_to(b), .01))
			q.append(a.lerp(b, t))
			q.append(a.lerp(b, 1.0 - t))
		o = q
	return o
## Umriss um d nach aussen versetzen (Umriss aus _ori)
static func _off(p: Array, d: float) -> Array:
	var o := []
	var m := p.size()
	for i in m:
		var a: Vector2 = p[(i + m - 1) % m]
		var b: Vector2 = p[i]
		var c: Vector2 = p[(i + 1) % m]
		var e := (b - a).normalized()
		var f := (c - b).normalized()
		var n1 := Vector2(-e.y, e.x)
		var n2 := Vector2(-f.y, f.x)
		o.append(b + (n1 + n2) * (d / maxf(1.0 + n1.dot(n2), .4)))
	return o
static func _v(p: Vector2, y: float) -> Vector3:
	return Vector3(p.x, y, p.y)
static func _prism(b: MB, p: Array, y0: float, y1: float, col: Color, m: String, skip := -1) -> void:
	for i in p.size():
		if i == skip:
			continue
		var a: Vector2 = p[i]
		var c: Vector2 = p[(i + 1) % p.size()]
		b.quad(_v(a, y0), _v(c, y0), _v(c, y1), _v(a, y1), col, m)
static func _top(b: MB, p: Array, y: float, col: Color, m: String) -> void:
	var q := PackedVector2Array(p)
	var ix := Geometry2D.triangulate_polygon(q)
	for i in range(0, ix.size(), 3):
		_up(b, _v(q[ix[i]], y), _v(q[ix[i + 1]], y), _v(q[ix[i + 2]], y), col, m)
static func _up(b: MB, u: Vector3, v: Vector3, w: Vector3, col: Color, m: String) -> void:
	if (v - u).cross(w - u).y < 0.0:
		b.tri(u, w, v, col, m)
	else:
		b.tri(u, v, w, col, m)
## Schraege Dachflaeche zwischen zwei Umrissen gleicher Punktzahl
static func _skirt(b: MB, p: Array, q: Array, y0: float, y1: float, col: Color, m: String) -> void:
	for i in p.size():
		var j := (i + 1) % p.size()
		b.quad(_v(p[i], y0), _v(p[j], y0), _v(q[j], y1), _v(q[i], y1), col, m)
static func _rim(b: MB, p: Array, w: float, yt: float, yw: float, col: Color, m: String, ground := true, yb := 0.0) -> void:
	var o := _off(p, w * .5)
	var i2 := _off(p, -w * .5)
	for i in p.size():
		var j := (i + 1) % p.size()
		var a: Vector2 = o[i]
		var c: Vector2 = o[j]
		var a2: Vector2 = i2[i]
		var c2: Vector2 = i2[j]
		var ya := yb
		var yc := yb
		if ground:
			ya = H(a.x, a.y) - .15
			yc = H(c.x, c.y) - .15
		b.quad(_v(a, yt), _v(c, yt), _v(c2, yt), _v(a2, yt), col.lightened(.06), m)
		b.quad(_v(a, ya), _v(c, yc), _v(c, yt), _v(a, yt), col, m)
		b.quad(_v(c2, yw), _v(a2, yw), _v(a2, yt), _v(c2, yt), col.darkened(.25), m)
## Pflasterflaeche, die dem Gelaende folgt
static func _lay(b: MB, poly: Array, off: float, col: Color, m: String, st := 2.0) -> void:
	var pp := PackedVector2Array(poly)
	var lo := pp[0]
	var hi := pp[0]
	for v in pp:
		lo = lo.min(v)
		hi = hi.max(v)
	var i0 := floori(lo.x / st)
	var i1 := ceili(hi.x / st)
	var j0 := floori(lo.y / st)
	var j1 := ceili(hi.y / st)
	for j in range(j0, j1):
		for i in range(i0, i1):
			var x0 := i * st
			var z0 := j * st
			var x1 := x0 + st
			var z1 := z0 + st
			var c := PackedVector2Array([Vector2(x0, z1), Vector2(x1, z1), Vector2(x1, z0), Vector2(x0, z0)])
			var k := 0
			for v in c:
				if Geometry2D.is_point_in_polygon(v, pp):
					k += 1
			if k == 4:
				b.quad(Vector3(x0, H(x0, z1) + off, z1), Vector3(x1, H(x1, z1) + off, z1), Vector3(x1, H(x1, z0) + off, z0), Vector3(x0, H(x0, z0) + off, z0), col, m)
				continue
			for r in Geometry2D.intersect_polygons(c, pp):
				var q: PackedVector2Array = r
				var ix := Geometry2D.triangulate_polygon(q)
				for t in range(0, ix.size(), 3):
					var u: Vector2 = q[ix[t]]
					var v2: Vector2 = q[ix[t + 1]]
					var w: Vector2 = q[ix[t + 2]]
					_up(b, Vector3(u.x, H(u.x, u.y) + off, u.y), Vector3(v2.x, H(v2.x, v2.y) + off, v2.y), Vector3(w.x, H(w.x, w.y) + off, w.y), col, m)
static func _mm(n: Node3D, m: Mesh, xs: Array, far: float, cs := [], shadow := true) -> void:
	if xs.size() == 0:
		return
	var mm := MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	mm.use_colors = cs.size() > 0
	mm.mesh = m
	mm.instance_count = xs.size()
	for i in xs.size():
		var t: Transform3D = xs[i]
		mm.set_instance_transform(i, t)
		if cs.size() > 0:
			var c: Color = cs[i % cs.size()]
			mm.set_instance_color(i, c)
	var mi := MultiMeshInstance3D.new()
	mi.multimesh = mm
	mi.visibility_range_end = far
	if not shadow:
		mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	n.add_child(mi)
static func _fin(n: Node3D, b: MB, coll: bool, far: float) -> void:
	var mi := Sites.fin(n, b, coll)
	mi.visibility_range_end = far
static func _sg(n: Node3D, f: Transform3D, p: Vector3, s: String, h: float, c: Color, w := 700) -> Label3D:
	return Sites.sign_(n, f * p, s, h, c, atan2(f.basis.z.x, f.basis.z.z), false, w)
static func _solid(n: Node3D, ps: Array, r: float, h: float) -> void:
	var sb := StaticBody3D.new()
	for p in ps:
		var c := CollisionShape3D.new()
		var s := CylinderShape3D.new()
		s.radius = r
		s.height = h
		c.shape = s
		var q: Vector3 = p
		c.position = q + Vector3(0, h * .5, 0)
		sb.add_child(c)
	n.add_child(sb)
## Ring aus senkrechten Strahlen (r = 0: ein Strahl)
static func _spray(n: Node3D, p: Vector3, r: float, h: float, amount: int, size: float) -> void:
	var g := GPUParticles3D.new()
	var v := sqrt(2.0 * 9.8 * h)
	g.amount = amount
	g.lifetime = 2.0 * v / 9.8 * .98
	var m := ParticleProcessMaterial.new()
	m.direction = Vector3.UP
	m.spread = 1.6
	m.initial_velocity_min = v * .88
	m.initial_velocity_max = v
	m.gravity = Vector3(0, -9.8, 0)
	m.scale_min = .5
	m.scale_max = 1.3
	if r > 0.0:
		m.emission_shape = ParticleProcessMaterial.EMISSION_SHAPE_RING
		m.emission_ring_axis = Vector3.UP
		m.emission_ring_radius = r + .06
		m.emission_ring_inner_radius = r - .06
		m.emission_ring_height = .05
	g.process_material = m
	var q := QuadMesh.new()
	q.size = Vector2(.30, .60) * size
	var s := StandardMaterial3D.new()
	s.albedo_color = Color(.90, .95, 1, .36)
	s.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	s.billboard_mode = BaseMaterial3D.BILLBOARD_PARTICLES
	s.shading_mode = BaseMaterial3D.SHADING_MODE_PER_VERTEX
	var gr := GradientTexture2D.new()
	gr.fill = GradientTexture2D.FILL_RADIAL
	gr.fill_from = Vector2(.5, .5)
	gr.fill_to = Vector2(.5, 0)
	gr.width = 32
	gr.height = 32
	var gg := Gradient.new()
	gg.set_color(0, Color.WHITE)
	gg.set_color(1, Color(1, 1, 1, 0))
	gr.gradient = gg
	s.albedo_texture = gr
	q.material = s
	g.draw_pass_1 = q
	g.position = p
	g.visibility_aabb = AABB(Vector3(-r - 3, -1, -r - 3), Vector3(r * 2 + 6, h + 3, r * 2 + 6))
	g.preprocess = 4
	g.visibility_range_end = 280
	n.add_child(g)
## weisse Wassersaeulen am Fuss der Strahlen
static func _saeulen(n: Node3D, ps: Array, h: float, r: float) -> void:
	var b := MB.new()
	b.lathe(Vector3.ZERO, [Vector2(r, 0), Vector2(r * 1.25, h * .5), Vector2(r * .5, h)], Color.WHITE, 7)
	var m := b.mesh()
	var s := StandardMaterial3D.new()
	s.albedo_color = Color(.93, .97, 1, .30)
	s.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	s.roughness = .4
	s.cull_mode = BaseMaterial3D.CULL_DISABLED
	m.surface_set_material(0, s)
	var xs := []
	for p in ps:
		var q: Vector3 = p
		xs.append(_at(q))
	_mm(n, m, xs, 280.0, [], false)

# ---------------------------------------------------------------- Platz
static func _pflaster(n: Node3D) -> void:
	var b := MB.new()
	for p in [P1, P2, P3]:
		var q: Array = p
		_lay(b, q, .05, SETT, "brick")
	_fin(n, b, false, 420.0)
	_bemalen()
## Bodenkarte der Kachel im Speicher auf "Platz" stellen: kein Gras auf dem Pflaster, auch von weitem grau statt gruen
static func _bemalen() -> void:
	var c: World.Chunk = G.world.chunks.get(Vector2i(0, 0))
	if c == null or c.mapb.size() != 514 * 514 * 4 or c.ter == null:
		return
	var mb: PackedByteArray = c.mapb.duplicate()
	for p in [P1, P2, P3]:
		var pa: Array = p
		var pp := PackedVector2Array(pa)
		var lo := pp[0]
		var hi := pp[0]
		for v in pp:
			lo = lo.min(v)
			hi = hi.max(v)
		for z in range(maxi(0, floori(lo.y)), ceili(hi.y) + 1):
			for x in range(floori(lo.x), ceili(hi.x) + 1):
				var i := ((z + 1) * 514 + x + 1) * 4 + 1
				if mb[i] < 170 and Geometry2D.is_point_in_polygon(Vector2(x, z), pp):
					mb[i] = 170
	c.mapb = mb
	var sm: ShaderMaterial = c.ter.material_override
	sm.set_shader_parameter("map", ImageTexture.create_from_image(Image.create_from_data(514, 514, false, Image.FORMAT_RGBA8, mb)))

static func _brunnen(n: Node3D) -> void:
	var b := MB.new()
	var st := Color(.76, .72, .64)
	var p := _ori(_smooth(F1))
	var yt := 161.0
	var yw := 160.84
	_rim(b, _off(p, .15), .44, yt, yw - .5, st, "plaster")
	_top(b, p, yw, Color(.20, .30, .28), "water")
	# hohe Rueckwand an der Strassenseite
	var f := _frame(Vector2(151.5, -8.1), Vector2(168.1, 23.3), 0.0)
	b.xf = f
	b.box(Vector3(17.6, 160.75, -.42), Vector3(33.0, 1.1, .5), st, "stone")
	b.box(Vector3(17.6, 161.34, -.42), Vector3(33.2, .1, .62), st.lightened(.08), "plaster")
	b.xf = Transform3D()
	# oberes Becken mit Ausguss (Nordteil)
	var o := []
	var c := Vector2(150.4, -2.4)
	var ax := Vector2(.467, .884)
	var ay := Vector2(.884, -.467)
	for i in 22:
		var a := TAU * i / 22
		o.append(c + ax * cos(a) * 3.1 + ay * sin(a) * 1.75)
	o = _ori(o)
	_rim(b, o, .30, 161.52, 161.2, st, "plaster", false, 160.5)
	_top(b, _off(o, -.1), 161.44, Color(.20, .30, .28), "water")
	var s := c - ay * 2.05
	b.xf = Transform3D(Basis(Vector3(ax.x, 0, ax.y), Vector3.UP, Vector3(-ax.y, 0, ax.x)), Vector3(s.x, 0, s.y))
	b.box(Vector3(0, 161.42, 0), Vector3(1.5, .16, .8), st.lightened(.05), "plaster")
	for q in [-.62, .62]:
		b.box(Vector3(q, 161.58, 0), Vector3(.22, .22, .8), st, "plaster")
	b.quad(Vector3(-.5, 160.85, .55), Vector3(.5, 160.85, .55), Vector3(.5, 161.5, .4), Vector3(-.5, 161.5, .4), Color(.85, .92, .96), "glass")
	b.xf = Transform3D()
	# Suedteil: Steinplatten im Wasser, Gruppe von Strahlen
	for q in [[160.0, 23.4, .3], [165.4, 23.0, -.5], [162.2, 26.3, 1.2]]:
		var x: float = q[0]
		var z: float = q[1]
		var r: float = q[2]
		b.xf = _at(Vector3(x, 0, z), r)
		b.box(Vector3(0, 160.9, 0), Vector3(1.9, .5, .9), st.darkened(.08), "stone")
	b.xf = Transform3D()
	_fin(n, b, true, 400.0)
	var js := []
	for i in 6:
		var a := TAU * i / 6
		js.append(Vector3(162.9 + cos(a) * .95, yw, 23.6 + sin(a) * .95))
	_saeulen(n, js, 1.3, .07)
	_spray(n, Vector3(162.9, yw, 23.6), .95, 2.0, 170, .55)
	_spray(n, Vector3(162.9, yw, 23.6), 0.0, 3.0, 80, .6)
	Sites.lamp(n, Vector3(162.9, 162.6, 23.6), .9, 11.0, Color(.75, .88, 1))

static func _see(n: Node3D) -> void:
	var b := MB.new()
	var p := _ori(_smooth(LK))
	var yw := 161.32
	_rim(b, _off(p, .15), .42, yw + .11, yw - .5, Color(.56, .49, .43), "plaster")
	_top(b, p, yw, Color(.27, .35, .27), "water")
	var c := Vector3(174.5, yw, 80.0)
	b.torus(c + Vector3(0, -.02, 0), 2.55, .09, Color(.2, .2, .19), 40, "metal")
	b.lathe(c + Vector3(0, .015, 0), [Vector2(3.5, 0), Vector2(0, .004)], Color(.88, .94, .96), 28, "glass")
	_fin(n, b, true, 400.0)
	var js := []
	for i in 24:
		var a := TAU * i / 24
		js.append(c + Vector3(cos(a) * 2.55, 0, sin(a) * 2.55))
	_saeulen(n, js, 4.6, .085)
	_saeulen(n, [c], 9.5, .30)
	_spray(n, c, 2.55, 6.8, 900, 1.0)
	_spray(n, c, .12, 14.0, 420, 1.7)
	# Sitzsteine aus dunklem Granit am Suedostufer
	var g := MB.new()
	g.lathe(Vector3.ZERO, [Vector2(.46, 0), Vector2(.60, .08), Vector2(.655, .24), Vector2(.62, .38), Vector2(.50, .47), Vector2(0, .49)], Color(.33, .315, .31), 18, "plaster")
	var way := _ori([Vector2(195.4, 84.7), Vector2(194.6, 88.3), Vector2(192.5, 90.8), Vector2(189.6, 93.7), Vector2(185.2, 98.8), Vector2(185.7, 104.7), Vector2(185.6, 108.2), Vector2(184.0, 111.0), Vector2(179.1, 114.5), Vector2(172.8, 114.8), Vector2(168.1, 111.8), Vector2(165.1, 107.8), Vector2(175.0, 95.0)])
	way = _off(way, 1.45)
	var xs := []
	var ps := []
	var run := 0.0
	for i in way.size():
		var a: Vector2 = way[i]
		var e: Vector2 = way[(i + 1) % way.size()]
		var mid := (a + e) * .5
		if mid.distance_to(Vector2(175, 95)) < 12.0:
			continue
		var l := a.distance_to(e)
		while run < l:
			var q := a.lerp(e, run / l)
			var pos := Vector3(q.x, H(q.x, q.y) + .04, q.y)
			ps.append(pos)
			xs.append(_at(pos, run, .92 + .22 * fposmod(q.x * 3.7, 1.0)))
			run += 3.1
		run -= l
	_mm(n, g.mesh(), xs, 200.0)
	_solid(n, ps, .6, .5)

## Fuenfarmiger Kandelaber
static func _kandelaber() -> ArrayMesh:
	var b := MB.new()
	b.lathe(Vector3.ZERO, [Vector2(.34, 0), Vector2(.34, .12), Vector2(.24, .2), Vector2(.22, .7), Vector2(.13, .85), Vector2(.10, 1.0), Vector2(.065, 2.6), Vector2(.11, 2.7), Vector2(.05, 2.8), Vector2(.04, 3.5)], IR, 10, "metal")
	for i in 5:
		var a := TAU * i / 4
		var o := Vector3(cos(a) * .62, 3.05, sin(a) * .62)
		if i == 4:
			o = Vector3(0, 3.5, 0)
		else:
			b.rod(Vector3(0, 2.65, 0), Vector3(cos(a) * .4, 2.72, sin(a) * .4), .022, IR, 5, "metal")
			b.rod(Vector3(cos(a) * .4, 2.72, sin(a) * .4), o, .022, IR, 5, "metal")
		b.lathe(o, [Vector2(.03, 0), Vector2(.09, .03), Vector2(.175, .42)], Color(1, .90, .70), 6, "emit")
		b.lathe(o + Vector3(0, .42, 0), [Vector2(.21, 0), Vector2(.10, .14), Vector2(.05, .18), Vector2(.04, .26), Vector2(0, .34)], IR, 6, "metal")
	return b.mesh()
## Moderne Bogenleuchte mit eingerolltem Hals
static func _bogen() -> ArrayMesh:
	var b := MB.new()
	var c := Color(.33, .37, .39)
	b.rod(Vector3.ZERO, Vector3(0, 6.0, 0), .075, c, 8, "metal", .045)
	b.torus(Vector3(0, 6.0, .62), .62, .035, c, 12, "metal", Basis(Vector3(0, 0, -1), Vector3(1, 0, 0), Vector3(0, 1, 0)), PI * 1.15)
	b.lathe(Vector3(0, 5.55, 1.12), [Vector2(.30, 0), Vector2(.24, .18), Vector2(.05, .28), Vector2(.03, .45)], c, 12, "two")
	b.ball(Vector3(0, 5.55, 1.12), .2, Color(1, .95, .85), 8, "emit", Vector3(1, .5, 1))
	return b.mesh()

static func _moebel(n: Node3D) -> void:
	var b := MB.new()
	_uhr(b, 198.4, 83.2)
	_litfass(b, n, 222.5, 97.5)
	_buberl(b, 135.5, 16.2)
	# Obelisk-Poller mit Ketten vor dem Palais Gagarin
	var ol := [Vector2(158.6, 29.6), Vector2(161.4, 34.4), Vector2(166.0, 42.6), Vector2(168.0, 46.2)]
	for i in 4:
		var p: Vector2 = ol[i]
		var y := H(p.x, p.y)
		b.xf = _at(Vector3(p.x, y, p.y), .52)
		var g := Color(.36, .33, .31)
		b.box(Vector3(0, .12, 0), Vector3(.62, .24, .62), g, "plaster")
		b.lathe(Vector3(0, .24, 0), [Vector2(.36, 0), Vector2(.24, 1.15), Vector2(.28, 1.2), Vector2(0, 1.48)], g, 4, "plaster", Basis(Vector3.UP, PI / 4))
		b.xf = Transform3D()
		if i == 0 or i == 2:
			var q: Vector2 = ol[i + 1]
			var u := Vector3(p.x, y + 1.1, p.y)
			var w := Vector3(q.x, H(q.x, q.y) + 1.1, q.y)
			for k in 8:
				var t0 := k / 8.0
				var t1 := (k + 1) / 8.0
				b.rod(u.lerp(w, t0) - Vector3(0, sin(PI * t0) * .45, 0), u.lerp(w, t1) - Vector3(0, sin(PI * t1) * .45, 0), .028, IR, 5, "metal")
	# rundes Hochbeet in der Schleife vor dem Kongresshaus
	var o := []
	for i in 28:
		var a := TAU * i / 28
		o.append(Vector2(173.0 + cos(a) * 7.0, 144.6 + sin(a) * 3.1))
	o = _ori(o)
	_rim(b, o, .35, 162.15, 161.9, Color(.50, .44, .40), "stone")
	_top(b, _off(o, -.1), 162.02, Color(.17, .13, .09), "carpet")
	_fin(n, b, true, 260.0)
	var ks := []
	var kp := []
	for q in [Vector2(163.4, 56.4), Vector2(165.8, 33.6), Vector2(149.5, 27.0), Vector2(136.5, -4.5), Vector2(156.8, 98.2), Vector2(191.6, 102.0), Vector2(187.0, 132.5), Vector2(166.5, 160.0)]:
		var v: Vector2 = q
		var pos := Vector3(v.x, H(v.x, v.y), v.y)
		kp.append(pos)
		ks.append(_at(pos, v.x))
	_mm(n, _kandelaber(), ks, 240.0)
	_solid(n, kp, .3, 3.0)
	for i in [0, 1, 4, 5, 6]:
		var q: Vector3 = kp[i]
		Sites.lamp(n, q + Vector3(0, 4.2, 0), 1.3, 11.0, Color(1, .86, .62))
	var bs := []
	var bp := []
	for q in [Vector2(180.6, 44.6), Vector2(190.0, 62.4), Vector2(200.0, 87.0), Vector2(203.6, 111.0)]:
		var v: Vector2 = q
		var pos := Vector3(v.x, H(v.x, v.y), v.y)
		bp.append(pos)
		bs.append(_at(pos, 2.65))
	_mm(n, _bogen(), bs, 240.0)
	_solid(n, bp, .12, 5.0)
	# flache Pflanzschalen
	var s := MB.new()
	s.lathe(Vector3.ZERO, [Vector2(.35, 0), Vector2(.5, .06), Vector2(1.05, .40), Vector2(1.08, .47), Vector2(.98, .47), Vector2(.9, .38), Vector2(0, .38)], Color(.36, .34, .33), 22, "plaster")
	var ss := []
	var sp := []
	for q in [Vector2(171.0, 120.8), Vector2(178.4, 121.6), Vector2(184.4, 119.0), Vector2(189.6, 115.6), Vector2(145.0, 12.0), Vector2(148.6, 16.8)]:
		var v: Vector2 = q
		var pos := Vector3(v.x, H(v.x, v.y) + .04, v.y)
		sp.append(pos)
		ss.append(_at(pos))
	_mm(n, s.mesh(), ss, 180.0)
	_solid(n, sp, 1.0, .47)

static func _uhr(b: MB, x: float, z: float) -> void:
	var c := Color(.17, .175, .185)
	b.xf = _at(Vector3(x, H(x, z) - .05, z), .62)
	b.lathe(Vector3.ZERO, [Vector2(.30, 0), Vector2(.30, .14), Vector2(.20, .24), Vector2(.17, .42), Vector2(.21, .56), Vector2(.12, .72), Vector2(.085, .95), Vector2(.07, 2.55), Vector2(.12, 2.62), Vector2(.07, 2.70), Vector2(.10, 2.86)], c, 14, "metal")
	for s in [-1.0, 1.0]:
		b.rod(Vector3(0, 2.6, 0), Vector3(s * .22, 2.86, 0), .02, c, 5, "metal")
		b.rod(Vector3(0, 2.6, 0), Vector3(0, 2.86, s * .22), .02, c, 5, "metal")
	Fsh._loft(b, Vector3(0, 2.84, 0), [[.24, .24, 0], [.33, .33, .10], [.41, .41, .98], [.49, .49, 1.02], [.50, .50, 1.08], [.20, .20, 1.30], [.17, .17, 1.42], [.21, .21, 1.45], [0, 0, 1.58]], c, "metal")
	var o := b.xf
	for i in 4:
		b.xf = o * Transform3D(Basis(Vector3.UP, i * PI / 2), Vector3.ZERO) * Transform3D(Basis(Vector3.RIGHT, .09), Vector3(0, 3.38, .385))
		var fl := Basis(Vector3.RIGHT, PI / 2)
		b.lathe(Vector3.ZERO, [Vector2(.31, 0), Vector2(0, .004)], Color(.93, .93, .88), 24, "emit", fl)
		b.torus(Vector3(0, 0, .01), .31, .022, c, 20, "metal", fl)
		for k in 12:
			var a := TAU * k / 12
			var w := .018
			if k % 3 == 0:
				w = .034
			b.quad(Vector3(sin(a) * .20 - cos(a) * w * .5, cos(a) * .20 + sin(a) * w * .5, .012), Vector3(sin(a) * .20 + cos(a) * w * .5, cos(a) * .20 - sin(a) * w * .5, .012), Vector3(sin(a) * .27 + cos(a) * w * .5, cos(a) * .27 - sin(a) * w * .5, .012), Vector3(sin(a) * .27 - cos(a) * w * .5, cos(a) * .27 + sin(a) * w * .5, .012), Color(.03, .03, .03))
		b.rod(Vector3(0, 0, .02), Vector3(-.105, .085, .02), .012, Color(.02, .02, .02), 5)
		b.rod(Vector3(0, 0, .02), Vector3(.15, .175, .02), .009, Color(.02, .02, .02), 5)
	b.xf = Transform3D()

static func _litfass(b: MB, n: Node3D, x: float, z: float) -> void:
	var y := H(x, z)
	b.xf = _at(Vector3(x, y, z))
	b.cyl(Vector3.ZERO, .76, .42, Color(.42, .41, .39), 22, "plaster")
	b.cyl(Vector3(0, .42, 0), .68, 2.55, Color(.86, .85, .80), 22)
	b.lathe(Vector3(0, 2.97, 0), [Vector2(.72, 0), Vector2(.98, .04), Vector2(.98, .12), Vector2(.12, .62), Vector2(.05, .7), Vector2(0, .85)], Color(.10, .15, .16), 22, "metal")
	var cs := [Color(.72, .12, .10), Color(.12, .28, .55), Color(.88, .72, .20), Color(.90, .88, .84), Color(.10, .12, .30), Color(.75, .35, .12), Color(.20, .42, .30), Color(.55, .10, .28)]
	for i in 8:
		var a := TAU * i / 8
		b.xf = _at(Vector3(x, y, z), a)
		var h := .55 + .35 * fposmod(i * .37, 1.0)
		var c: Color = cs[i]
		var c2: Color = cs[(i + 3) % 8]
		b.box(Vector3(0, 2.75 - h * .5, .66), Vector3(.44, h, .05), c)
		b.box(Vector3(0, 2.75 - h * .3, .69), Vector3(.34, h * .2, .01), Color(.95, .94, .90))
		b.box(Vector3(0, 1.25, .66), Vector3(.44, .8, .05), c2)
		b.box(Vector3(0, 1.05, .69), Vector3(.34, .16, .01), Color(.95, .94, .90))
	b.xf = Transform3D()
	Sites.sign_(n, Vector3(x, y + 3.03, z) + Vector3(-.99, 0, 0), "AUGUSTAPLATZ", .09, Color(.85, .8, .6), -PI / 2, false)

## Buberlbrunnen: Kugel auf Pfeiler, darauf der Bronzeknabe (Becken steht schon auf der Karte)
static func _buberl(b: MB, x: float, z: float) -> void:
	var g := Color(.56, .54, .49)
	var br := Color(.27, .47, .43)
	b.xf = _at(Vector3(x, H(x, z), z), 2.4)
	b.lathe(Vector3(0, .35, 0), [Vector2(.62, 0), Vector2(.58, .16), Vector2(.40, .30), Vector2(.36, .78), Vector2(.44, .82)], g, 8, "plaster")
	b.ball(Vector3(0, 1.55, 0), .56, g, 16, "plaster", Vector3(1, .88, 1))
	for i in 8:
		var a := TAU * i / 8
		b.ball(Vector3(cos(a) * .55, 1.55, sin(a) * .55), .055, IR, 6, "metal")
	b.cyl(Vector3(0, 2.02, 0), .34, .07, br.darkened(.2), 8, "metal")
	for s in [-1.0, 1.0]:
		b.rod(Vector3(s * .15, 2.12, .05), Vector3(s * .13, 2.36, .0), .055, br, 7, "metal", .075)
		b.rod(Vector3(s * .13, 2.36, 0), Vector3(s * .08, 2.62, 0), .078, br, 7, "metal", .10)
		b.ball(Vector3(s * .16, 2.11, .09), .06, br, 6, "metal", Vector3(.8, .6, 1.5))
		b.rod(Vector3(s * .15, 2.98, 0), Vector3(s * .30, 2.80, .05), .055, br, 7, "metal", .045)
		b.rod(Vector3(s * .30, 2.80, .05), Vector3(s * .26 + .06, 2.74, .24), .045, br, 7, "metal", .035)
		b.ball(Vector3(s * .26 + .06, 2.74, .26), .05, br, 6, "metal")
	b.ball(Vector3(0, 2.80, .01), .19, br, 12, "metal", Vector3(.95, 1.35, .85))
	b.ball(Vector3(0, 3.20, .02), .165, br, 12, "metal", Vector3(.95, 1.1, 1))
	b.ball(Vector3(0, 3.27, -.02), .17, br.darkened(.15), 10, "metal", Vector3(1.02, .85, 1))
	b.xf = Transform3D()

# ---------------------------------------------------------------- Gruen
static func _platane() -> ArrayMesh:
	var b := MB.new()
	var c := Color(.60, .57, .46)
	b.rod(Vector3(0, -.1, 0), Vector3(.05, 1.3, .02), .19, c, 8, "plaster", .15)
	b.rod(Vector3(.05, 1.3, .02), Vector3(0, 2.75, 0), .15, c.darkened(.08), 8, "plaster", .17)
	for i in 6:
		var a := TAU * i / 6 + .3
		var m := Vector3(cos(a) * .9, 3.05 + .12 * (i % 2), sin(a) * .9)
		var e := Vector3(cos(a + .25) * 2.0, 3.25 + .2 * (i % 3), sin(a + .25) * 2.0)
		b.rod(Vector3(0, 2.6, 0), m, .09, c.darkened(.12), 5, "plaster", .065)
		b.rod(m, e, .065, c.darkened(.18), 5, "plaster", .045)
		b.ball(e, .09, c.darkened(.25), 6, "plaster")
	return b.mesh()
static func _reihe(xs: Array, a: Vector2, b: Vector2, st: float, sx: float, sy: float, wob: float) -> void:
	var l := a.distance_to(b)
	var k := int(l / st)
	var nr := (b - a).normalized()
	for i in k + 1:
		var r := fposmod(sin(i * 12.9 + a.x) * 43.7, 1.0)
		var p := a.lerp(b, float(i) / maxf(k, 1)) + Vector2(-nr.y, nr.x) * (r - .5) * wob
		xs.append(Transform3D(Basis(Vector3.UP, r * TAU) * Basis.from_scale(Vector3(sx, sy * (.85 + .3 * r), sx)), Vector3(p.x, H(p.x, p.y) - .05, p.y)))
static func _gruen(n: Node3D) -> void:
	var bush: ArrayMesh = G.world.flora.kinds[3]
	var ts := []
	var cs := []
	var ps := []
	for i in PLAT.size():
		var p: Vector2 = PLAT[i]
		var o := Vector3(p.x, H(p.x, p.y), p.y)
		var r := p.x * 1.7
		var s := .95 + .15 * fposmod(p.y * .37, 1.0)
		ps.append(o)
		ts.append(_at(o, r, s))
		for k in 6:
			var a := TAU * k / 5 + r
			var q := Vector3(cos(a) * 1.5, 2.95 + .1 * (k % 2), sin(a) * 1.5)
			if k == 5:
				q = Vector3(0, 3.2, 0)
			cs.append(Transform3D(Basis(Vector3.UP, a) * Basis.from_scale(Vector3(1.12, .72, 1.12) * s), o + q * s))
	_mm(n, _platane(), ts, 260.0)
	_mm(n, bush, cs, 260.0)
	_solid(n, ps, .2, 3.0)
	# Hecken und Straeucher
	var h := []
	_reihe(h, Vector2(177.6, 41.8), Vector2(196.6, 82.4), 1.15, .80, .62, .3)
	_reihe(h, Vector2(179.0, 41.4), Vector2(197.6, 81.0), 1.35, .85, .70, .5)
	_reihe(h, Vector2(153.2, -8.6), Vector2(169.7, 22.4), 1.15, .70, .58, .25)
	_reihe(h, Vector2(158.2, 88.2), Vector2(169.8, 88.0), 1.5, 1.0, .75, .8)
	_reihe(h, Vector2(158.0, 90.6), Vector2(163.6, 90.6), 1.5, .95, .7, .6)
	_reihe(h, Vector2(158.0, 70.2), Vector2(174.0, 69.0), 1.4, .8, .6, .5)
	_reihe(h, Vector2(151.6, 74.5), Vector2(151.8, 84.0), 1.4, .8, .6, .5)
	_reihe(h, Vector2(162.8, 93.0), Vector2(162.8, 104.5), 1.4, .85, .65, .5)
	_reihe(h, Vector2(171.6, 41.4), Vector2(176.4, 39.6), 1.2, .8, .7, .3)
	_reihe(h, Vector2(188.4, 113.0), Vector2(195.8, 121.6), 1.4, .9, .8, .6)
	_reihe(h, Vector2(167.6, 144.6), Vector2(178.4, 144.6), 1.7, .95, .8, 1.6)
	_mm(n, bush, h, 200.0)
	# Rhododendron: Strauch mit rosa Blueten
	var f := MB.new()
	for i in 90:
		var a := i * 2.39996
		var t := (i + .5) / 90.0
		var d := Vector3(cos(a) * sqrt(1 - t * t), t, sin(a) * sqrt(1 - t * t))
		var p := d * Vector3(1.32, 1.35, 1.32) + Vector3(0, .25, 0)
		var u := d.cross(Vector3(.3, 1, .2)).normalized() * .10
		var w := u.cross(d).normalized() * .10
		var c := Color(.80, .33, .62).lightened(.25 * fposmod(i * .61, 1.0))
		f.quad(p - u - w, p + u - w, p + u + w, p - u + w, c, "two")
	var rs := []
	var rb := []
	for q in [Vector2(170.6, 63.6), Vector2(168.4, 65.6), Vector2(172.8, 61.8), Vector2(151.0, 87.8), Vector2(160.8, 89.4), Vector2(155.0, 69.4), Vector2(190.2, 117.6), Vector2(147.0, 25.6)]:
		var v: Vector2 = q
		var o := Vector3(v.x, H(v.x, v.y) - .05, v.y)
		rs.append(_at(o, v.x))
		rb.append(Transform3D(Basis(Vector3.UP, v.y), o))
	_mm(n, f.mesh(), rs, 200.0, [], false)
	_mm(n, bush, rb, 200.0)
	# Blumenbeete: Tupfen aus kleinen Blueten
	var g := MB.new()
	for k in 3:
		var a := TAU * k / 3
		var o := Vector3(cos(a) * .10, .22 + .05 * k, sin(a) * .10)
		g.tri(Vector3(o.x - .02, 0, o.z), Vector3(o.x + .02, 0, o.z), o, Color(.25, .45, .18), "two")
		g.quad(o + Vector3(-.07, 0, -.07), o + Vector3(-.07, .02, .07), o + Vector3(.07, .03, .07), o + Vector3(.07, .01, -.07), Color.WHITE, "two")
	var fs := []
	var fc := []
	var pal := [Color(.95, .80, .15), Color(.90, .88, .84), Color(.78, .14, .16), Color(.85, .40, .60), Color(.95, .55, .12), Color(.50, .30, .65)]
	for bed in [[173.0, 144.6, 6.2, 2.5, 150, 162.02], [171.0, 120.8, .8, .8, 16, -.4], [178.4, 121.6, .8, .8, 16, -.4], [184.4, 119.0, .8, .8, 16, -.4], [189.6, 115.6, .8, .8, 16, -.4], [145.0, 12.0, .8, .8, 16, -.4], [148.6, 16.8, .8, .8, 16, -.4], [161.5, 72.8, 4.0, .5, 40, 0.0], [198.4, 83.2, 1.5, 1.2, 40, 0.0], [160.2, 86.0, 3.6, .3, 24, 0.0]]:
		var cx: float = bed[0]
		var cz: float = bed[1]
		var rx: float = bed[2]
		var rz: float = bed[3]
		var cnt: int = bed[4]
		var yy: float = bed[5]
		for i in cnt:
			var a := i * 2.39996
			var r := sqrt((i + .5) / cnt)
			var x := cx + cos(a) * r * rx
			var z := cz + sin(a) * r * rz
			var y := yy
			if yy < 100.0:
				y = H(x, z) - yy
			fs.append(_at(Vector3(x, y, z), a, 1.1 + .5 * fposmod(i * .37, 1.0)))
			var col: Color = pal[(int(cx) + int(r * 3.0)) % 6]
			fc.append(col)
	_mm(n, g.mesh(), fs, 180.0, fc, false)

# ---------------------------------------------------------------- Bauteile
static func _giebel(b: MB, w: float, h: float, y: float, z0: float, z1: float, col: Color, m := "stone") -> void:
	b.tri(Vector3(-w, y, z1), Vector3(w, y, z1), Vector3(0, y + h, z1), col, m)
	b.quad(Vector3(-w, y, z0), Vector3(-w, y, z1), Vector3(0, y + h, z1), Vector3(0, y + h, z0), col, m)
	b.quad(Vector3(0, y + h, z0), Vector3(0, y + h, z1), Vector3(w, y, z1), Vector3(w, y, z0), col, m)
## Fenster: Ursprung Mitte, Wandebene z = 0. dep > 0: in der Laibung, dep < 0: vor die Wand gesetzt. kind 0 schlicht, 1 Dreiecksgiebel, 2 Gesims, 3 Segmentgiebel mit Kartusche
static func _win(hx: float, hy: float, kind: int, dep: float, st: Color, fr := Color(.88, .87, .83)) -> ArrayMesh:
	var b := MB.new()
	var z := -dep
	if dep > 0.0:
		b.quad(Vector3(-hx, -hy, 0), Vector3(-hx, -hy, z), Vector3(-hx, hy, z), Vector3(-hx, hy, 0), st, "plaster")
		b.quad(Vector3(hx, -hy, z), Vector3(hx, -hy, 0), Vector3(hx, hy, 0), Vector3(hx, hy, z), st, "plaster")
		b.quad(Vector3(-hx, hy, z), Vector3(hx, hy, z), Vector3(hx, hy, 0), Vector3(-hx, hy, 0), st.darkened(.2), "plaster")
		b.quad(Vector3(-hx, -hy, 0), Vector3(hx, -hy, 0), Vector3(hx, -hy, z), Vector3(-hx, -hy, z), st, "plaster")
	b.quad(Vector3(-hx, -hy, z), Vector3(hx, -hy, z), Vector3(hx, hy, z), Vector3(-hx, hy, z), DG, "dglass")
	for s in [-1.0, 1.0]:
		b.box(Vector3(s * (hx - .04), 0, z + .03), Vector3(.08, hy * 2, .06), fr, "std", "bd")
		b.box(Vector3(0, s * (hy - .04), z + .03), Vector3(hx * 2, .08, .06), fr, "std", "b")
		b.box(Vector3(s * (hx + .09), 0, .04), Vector3(.18, hy * 2 + .04, .12), st, "plaster", "bd")
	b.box(Vector3(0, 0, z + .035), Vector3(.09, hy * 2, .06), fr, "std", "bdt")
	b.box(Vector3(0, hy * .38, z + .035), Vector3(hx * 2, .08, .06), fr, "std", "blr")
	b.box(Vector3(0, -hy - .06, .08), Vector3(hx * 2 + .5, .12, .24), st, "plaster", "b")
	b.box(Vector3(0, hy + .11, .06), Vector3(hx * 2 + .40, .22, .16), st, "plaster", "b")
	if kind == 1:
		b.box(Vector3(0, hy + .29, .13), Vector3(hx * 2 + .72, .10, .32), st, "plaster", "b")
		_giebel(b, hx + .38, .42, hy + .34, 0.0, .28, st, "plaster")
	if kind == 2:
		b.box(Vector3(0, hy + .29, .12), Vector3(hx * 2 + .62, .12, .30), st, "plaster", "b")
		b.box(Vector3(0, hy + .12, .12), Vector3(.24, .30, .14), st.lightened(.05), "plaster", "b")
	if kind == 3:
		b.box(Vector3(0, hy + .29, .15), Vector3(hx * 2 + .8, .12, .36), st, "plaster", "b")
		for i in 8:
			var a := PI * i / 8
			var e := PI * (i + 1) / 8
			var r := hx + .38
			b.quad(Vector3(cos(e) * r, hy + .35 + sin(e) * .55, .30), Vector3(cos(e) * r * .82, hy + .35 + sin(e) * .38, .30), Vector3(cos(a) * r * .82, hy + .35 + sin(a) * .38, .30), Vector3(cos(a) * r, hy + .35 + sin(a) * .55, .30), st, "plaster")
			b.quad(Vector3(cos(a) * r, hy + .35 + sin(a) * .55, 0), Vector3(cos(e) * r, hy + .35 + sin(e) * .55, 0), Vector3(cos(e) * r, hy + .35 + sin(e) * .55, .30), Vector3(cos(a) * r, hy + .35 + sin(a) * .55, .30), st, "plaster")
		b.ball(Vector3(0, hy + .52, .16), .26, st.lightened(.05), 8, "plaster", Vector3(1, 1.1, .6))
	return b.mesh()
static func _balkon(w: float, d: float, st: Color) -> ArrayMesh:
	var b := MB.new()
	b.box(Vector3(0, -.08, d * .5), Vector3(w, .16, d), st, "plaster", "b")
	b.box(Vector3(0, -.20, d * .42), Vector3(w - .2, .10, d * .8), st, "plaster", "b")
	for s in [-1.0, 1.0]:
		b.box(Vector3(s * (w * .5 - .35), -.50, .16), Vector3(.22, .52, .32), st, "plaster", "b")
		b.box(Vector3(s * (w * .5 - .35), -.36, .46), Vector3(.22, .24, .34), st, "plaster", "b")
		b.box(Vector3(s * (w * .5 - .05), .98, d * .5), Vector3(.05, .05, d), IR, "metal")
		b.box(Vector3(s * (w * .5 - .05), .08, d * .5), Vector3(.03, .03, d), IR, "metal")
		for k in 4:
			b.box(Vector3(s * (w * .5 - .05), .52, d * (k + .5) / 4.0), Vector3(.025, .9, .025), IR, "metal", "td")
	b.box(Vector3(0, .98, d - .05), Vector3(w, .05, .06), IR, "metal")
	b.box(Vector3(0, .80, d - .05), Vector3(w, .025, .025), IR, "metal")
	b.box(Vector3(0, .08, d - .05), Vector3(w, .03, .03), IR, "metal")
	var m := int(w / .17)
	for k in m:
		b.box(Vector3(-w * .5 + w * (k + .5) / m, .52, d - .05 + .03 * (k % 2)), Vector3(.025, .9, .025), IR, "metal", "td")
	return b.mesh()
## Raster aus duennen Fugen auf einer Plattenwand
static func _fugen(b: MB, x0: float, x1: float, y0: float, y1: float, z: float, nx: int, ny: int, col: Color) -> void:
	for i in nx + 1:
		var x := lerpf(x0, x1, float(i) / nx)
		b.quad(Vector3(x - .014, y0, z), Vector3(x + .014, y0, z), Vector3(x + .014, y1, z), Vector3(x - .014, y1, z), col)
	for j in ny + 1:
		var y := lerpf(y0, y1, float(j) / ny)
		b.quad(Vector3(x0, y - .014, z), Vector3(x1, y - .014, z), Vector3(x1, y + .014, z), Vector3(x0, y + .014, z), col)
static func _flagge(b: MB, x: float, y: float, z: float, h: float) -> void:
	var w := Color(.86, .86, .86)
	b.rod(Vector3(x, y, z), Vector3(x, y + h, z), .05, w, 6, "metal", .03)
	b.ball(Vector3(x, y + h + .05, z), .09, GOLD, 6, "metal")
	for i in 6:
		var x0 := x + .04 + i * .28
		var x1 := x0 + .28
		var c := Color(.93, .74, .10)
		if i == 2 or i == 3:
			c = Color(.75, .10, .09)
		var z0 := z + sin(i * .9) * .14
		var z1 := z + sin((i + 1) * .9) * .14
		b.quad(Vector3(x0, y + h - 1.35 - i * .05, z0), Vector3(x1, y + h - 1.40 - i * .05, z1), Vector3(x1, y + h - .20 - i * .05, z1), Vector3(x0, y + h - .15 - i * .05, z0), c, "two")

# ---------------------------------------------------------------- Goldenes Kreuz
static func _kreuz(n: Node3D) -> void:
	var y0 := 160.25
	var f := _frame(GKP[0], GKP[1], y0)
	var L := 39.94
	var b := MB.new()
	_prism(b, GKP, 159.6, y0 + 21.9, Color(.80, .76, .68), "plaster", 0)
	_top(b, GKP, y0 + 21.9, Color(.40, .40, .40), "zinc")
	b.xf = f
	var W1 := []
	var W2 := []
	var W3 := []
	var W4 := []
	var R1 := []
	var R2 := []
	var R3 := []
	var O2 := []
	var O3 := []
	var O4 := []
	var B2 := []
	var B3 := []
	# Abschnitte der Front: [x0, x1, z, Achsen, Art]  0 Fluegel, 1 Risalit, 2 Erkerachse, 3 Mitte
	var seg := [[0.0, 4.67, .05, [2.33], 1], [4.67, 13.0, -.30, [6.05, 8.83, 11.6], 0], [13.0, 17.75, .05, [14.03, 15.38, 16.73], 2], [17.75, 22.0, -.30, [18.85, 20.9], 3], [22.0, 26.94, .05, [23.1, 24.47, 25.84], 2], [26.94, 35.2, -.30, [28.3, 31.07, 33.84], 0], [35.2, 39.94, .05, [37.57], 1]]
	for q in seg:
		var x0: float = q[0]
		var x1: float = q[1]
		var z: float = q[2]
		var ax: Array = q[3]
		var kind: int = q[4]
		var cx := (x0 + x1) * .5
		var holes := []
		for e in ax:
			var x: float = e
			if kind == 1:
				for w in [[7.4, 1.1, R1], [11.15, 1.3, R2], [15.2, 1.2, R3]]:
					var yy: float = w[0]
					var hy: float = w[1]
					var li: Array = w[2]
					holes.append([x - .85, x + .85, yy - hy, yy + hy])
					li.append(f * _at(Vector3(x, yy, z)))
				for s in [-.62, .62]:
					holes.append([x + s - .45, x + s + .45, 18.05, 19.95])
					W4.append(f * _at(Vector3(x + s, 19.0, z)))
				continue
			holes.append([x - .56, x + .56, 6.3, 8.5])
			W1.append(f * _at(Vector3(x, 7.4, z)))
			holes.append([x - .45, x + .45, 18.05, 19.95])
			W4.append(f * _at(Vector3(x, 19.0, z)))
			if kind == 2:
				continue
			holes.append([x - .56, x + .56, 9.85, 12.45])
			W2.append(f * _at(Vector3(x, 11.15, z)))
			holes.append([x - .56, x + .56, 14.0, 16.4])
			W3.append(f * _at(Vector3(x, 15.2, z)))
		Furn.wall(b, x0, x1, 5.0, 20.9, z, 1.0, holes, SAND, "stone")
		# Lisenen an den Abschnittsgrenzen
		var pz := z + .04
		var pt := .22
		if z > 0.0:
			# vorspringende Abschnitte: Lisene schliesst die Stufe zur Nachbarwand
			pz = -.13
			pt = .60
		b.box(Vector3(x0 + .28, 12.95, pz), Vector3(.56, 15.9, pt), SAND2, "stone", "bd")
		b.box(Vector3(x1 - .28, 12.95, pz), Vector3(.56, 15.9, pt), SAND2, "stone", "bd")
		if kind == 2:
			# zweigeschossiger Erker mit abgeschraegten Seiten
			var o := Vector3(cx, 0, z)
			var pr := [Vector2(-2.15, 0), Vector2(-1.55, .95), Vector2(1.55, .95), Vector2(2.15, 0)]
			for i in 3:
				var a: Vector2 = pr[i]
				var c: Vector2 = pr[i + 1]
				b.quad(o + Vector3(a.x, 9.3, a.y), o + Vector3(c.x, 9.3, c.y), o + Vector3(c.x, 17.0, c.y), o + Vector3(a.x, 17.0, a.y), SAND2, "stone")
				b.quad(o + Vector3(a.x * .55, 8.2, a.y * .3), o + Vector3(c.x * .55, 8.2, c.y * .3), o + Vector3(c.x, 9.3, c.y), o + Vector3(a.x, 9.3, a.y), SAND, "stone")
			for y in [9.35, 13.35, 17.0]:
				var yy: float = y
				b.box(o + Vector3(0, yy, .50), Vector3(3.5, .22, 1.1), SAND2, "plaster")
			for s in [-1.0, 1.0]:
				b.xf = f * Transform3D(Basis(Vector3.UP, s * 1.0076), o + Vector3(s * 1.87, 0, .49))
				b.box(Vector3(0, 11.2, 0), Vector3(.55, 2.4, .05), DG, "dglass")
				b.box(Vector3(0, 15.2, 0), Vector3(.55, 2.2, .05), DG, "dglass")
				b.xf = f
				O2.append(f * _at(o + Vector3(s * .76, 11.15, .95)))
				O3.append(f * _at(o + Vector3(s * .76, 15.2, .95)))
			B2.append(f * _at(o + Vector3(0, 17.15, 0)))
		if kind == 0:
			B2.append(f * _at(Vector3(cx, 17.7, z)))
			B3.append(f * _at(Vector3(ax[0], 13.65, z)))
			B3.append(f * _at(Vector3(ax[2], 13.65, z)))
		if kind == 1:
			B3.append(f * _at(Vector3(cx, 9.45, z)))
	_ladenzone(b, L)
	# Baender und Hauptgesims
	for q in [[5.0, .35, .30], [5.35, .15, .45], [8.95, .22, .22], [17.35, .20, .22], [20.7, .35, .28], [21.05, .22, .50], [21.27, .35, .85], [21.62, .22, .98]]:
		var y: float = q[0]
		var hh: float = q[1]
		var d: float = q[2]
		b.box(Vector3(L * .5, y + hh * .5, (d - .8) * .5), Vector3(L + .1, hh, d + .8), SAND2, "plaster", "b")
	_dach(b, f, L, O4)
	b.xf = Transform3D()
	# Brandgiebel aus gelbem Klinker nach Sueden mit Schriftzug
	var g := _frame(GKP[1], GKP[2], y0)
	b.xf = g
	b.box(Vector3(7.0, 20.6, -.18), Vector3(14.0, 12.2, .40), Color(.80, .65, .44), "brick")
	b.box(Vector3(7.0, 26.76, -.18), Vector3(14.1, .12, .52), ZN, "zinc")
	var hf := []
	for i in 2:
		for k in 4:
			hf.append(_frame(GKP[2], GKP[3], y0) * _at(Vector3(2.2 + i * 3.0, 6.2 + k * 3.7, 0)))
	b.xf = Transform3D()
	_fin(n, b, true, 700.0)
	_sg(n, g, Vector3(7.6, 25.2, .06), "Goldenes Kreuz", 1.25, Color(.95, .72, .12), 800)
	_mm(n, _win(.56, 1.1, 0, .28, SAND2), W1, 330.0)
	_mm(n, _win(.56, 1.3, 1, .28, SAND2), W2, 330.0)
	_mm(n, _win(.56, 1.2, 2, .28, SAND2), W3, 330.0)
	_mm(n, _win(.45, .95, 0, .28, SAND2), W4, 330.0)
	_mm(n, _win(.85, 1.1, 0, .28, SAND2), R1, 330.0)
	_mm(n, _win(.85, 1.3, 3, .28, SAND2), R2, 330.0)
	_mm(n, _win(.85, 1.2, 3, .28, SAND2), R3, 330.0)
	_mm(n, _win(.56, 1.25, 0, -.03, SAND2), O2, 330.0)
	_mm(n, _win(.56, 1.1, 0, -.03, SAND2), O3, 330.0)
	_mm(n, _win(.42, .62, 0, -.03, ZN), O4, 330.0)
	_mm(n, _win(.5, .95, 0, -.03, SAND2), hf, 200.0)
	_mm(n, _balkon(3.3, 1.05, SAND2), B2, 260.0)
	_mm(n, _balkon(2.3, 1.0, SAND2), B3, 260.0)
	var br := MB.new()
	br.box(Vector3.ZERO, Vector3(.22, .30, .45), SAND2, "plaster", "b")
	var bx := []
	for i in 46:
		bx.append(f * _at(Vector3(.45 + i * .868, 20.92, .42)))
	_mm(n, br.mesh(), bx, 160.0, [], false)
	for x in [9.0, 20.0, 31.0]:
		var xx: float = x
		Sites.lamp(n, f * Vector3(xx, 3.0, 1.6), 1.1, 9.0, Color(1, .90, .74))
static func _ladenzone(b: MB, L: float) -> void:
	# Hintergrund der Laeden
	b.quad(Vector3(0, -.6, -.75), Vector3(L, -.6, -.75), Vector3(L, 5.0, -.75), Vector3(0, 5.0, -.75), DG, "dglass")
	b.box(Vector3(L * .5, 4.45, -.30), Vector3(L, 1.1, .8), SAND, "stone", "bt")
	b.box(Vector3(L * .5, -.1, -.35), Vector3(L, .9, .84), GRAN, "plaster", "b")
	# Fluegel und Mitte: Schaufenster zwischen Granitpfeilern
	for q in [[4.67, 13.0, 3], [17.75, 22.0, 1], [26.94, 35.2, 3]]:
		var x0: float = q[0]
		var x1: float = q[1]
		var k: int = q[2]
		var w := (x1 - x0) / k
		for i in k + 1:
			b.box(Vector3(x0 + i * w, 2.1, -.28), Vector3(.62, 3.6, .72), GRAN, "plaster", "b")
			b.box(Vector3(x0 + i * w, 3.95, -.25), Vector3(.78, .22, .84), SAND2, "plaster", "b")
		for i in k:
			var cx := x0 + (i + .5) * w
			b.box(Vector3(cx, 1.95, -.62), Vector3(w - .6, 2.9, .04), Color(.75, .72, .62), "emit")
			b.box(Vector3(cx, 1.95, -.55), Vector3(w - .6, 3.0, .02), Color(.6, .7, .7), "glass")
			b.box(Vector3(cx, 3.42, -.50), Vector3(w - .6, .08, .08), IR, "metal")
			b.box(Vector3(cx, 1.95, -.50), Vector3(.05, 3.0, .06), IR, "metal")
			for s in [-.25, .25]:
				b.lathe(Vector3(cx + s * w, .42, -.60), [Vector2(.14, 0), Vector2(.11, .5), Vector2(.17, .95), Vector2(.05, 1.15), Vector2(.09, 1.3), Vector2(0, 1.42)], Color(.55, .42, .30).lightened(.25 + s), 8)
			# weisse Markise
			b.quad(Vector3(cx - w * .5 + .25, 2.75, 1.45), Vector3(cx + w * .5 - .25, 2.75, 1.45), Vector3(cx + w * .5 - .25, 3.75, .10), Vector3(cx - w * .5 + .25, 3.75, .10), Color(.93, .92, .88), "two")
			b.quad(Vector3(cx - w * .5 + .25, 2.52, 1.45), Vector3(cx + w * .5 - .25, 2.52, 1.45), Vector3(cx + w * .5 - .25, 2.75, 1.45), Vector3(cx - w * .5 + .25, 2.75, 1.45), Color(.88, .87, .83), "two")
	# Rundbogenportale unter den Erkern
	for q in [[13.0, 17.75], [22.0, 26.94]]:
		var x0: float = q[0]
		var x1: float = q[1]
		var cx := (x0 + x1) * .5
		b.arch_wall(x0, x1, -.5, 4.9, .08, 1.35, 2.75, .8, SAND, "stone", 12)
		b.box(Vector3(cx, 2.0, -.68), Vector3(2.7, 4.6, .05), Color(.06, .05, .045))
		for s in [-1.0, 1.0]:
			b.cyl(Vector3(cx + s * 1.78, .35, .36), .27, 2.75, Color(.45, .28, .25), 14, "plaster", .24)
			b.box(Vector3(cx + s * 1.78, .05, .34), Vector3(.72, .7, .70), GRAN, "plaster")
			b.box(Vector3(cx + s * 1.78, 3.30, .34), Vector3(.72, .40, .70), SAND2, "plaster")
			b.box(Vector3(cx + s * 1.78, 4.05, .30), Vector3(.60, 1.1, .55), SAND2, "stone")
			b.torus(Vector3(cx + s * .62, 5.0, .52), .30, .10, SAND2, 10, "plaster", Basis(Vector3.RIGHT, PI / 2))
			b.rod(Vector3(cx + s * .85, 5.15, .45), Vector3(cx + s * 2.0, 4.72, .45), .13, SAND2, 7, "plaster", .10)
			b.lathe(Vector3(cx + s * 1.95, 4.8, .35), [Vector2(.16, 0), Vector2(.08, .12), Vector2(.24, .42), Vector2(.22, .6), Vector2(.08, .72), Vector2(0, .86)], Color(.62, .60, .56), 10, "plaster")
			for k in 5:
				b.rod(Vector3(cx + s * (.15 + k * .25), .1, -.6), Vector3(cx + s * (.15 + k * .25), 3.6, -.6), .018, IR, 4, "metal")
		b.ball(Vector3(cx, 5.0, .48), .30, SAND2, 12, "plaster", Vector3(1, 1.15, .7))
		b.ball(Vector3(cx, 5.45, .50), .20, SAND2, 10, "plaster", Vector3(.9, 1.15, .9))
		b.box(Vector3(cx, 4.28, .20), Vector3(.42, .55, .30), SAND2, "plaster")
	# Risalite: Tuer mit Schmiedegitter, daneben Granitpfeiler
	for cx in [2.33, 37.57]:
		var x: float = cx
		for s in [-1.0, 1.0]:
			b.box(Vector3(x + s * 1.72, 2.0, -.22), Vector3(1.15, 4.0, .60), SAND, "stone", "b")
			b.box(Vector3(x + s * 1.72, .25, -.16), Vector3(1.25, .9, .66), GRAN, "plaster", "b")
		b.box(Vector3(x, 1.45, -.45), Vector3(2.3, 2.9, .05), Color(.09, .10, .09), "metal")
		b.box(Vector3(x, 3.42, -.40), Vector3(2.0, .62, .04), GOLD.darkened(.35), "metal")
		for k in 7:
			b.rod(Vector3(x - .9 + k * .3, .4, -.36), Vector3(x - .9 + k * .3, 2.8, -.36), .02, IR, 4, "metal")
		for yy in [.9, 1.6, 2.3]:
			b.box(Vector3(x, yy, -.36), Vector3(2.0, .04, .04), IR, "metal")
static func _dach(b: MB, f: Transform3D, L: float, O4: Array) -> void:
	# Mansarde: das Haus steht schraeg zur Strasse, die Tiefe ist verschoben
	var k := .4625
	var m := .407
	var P := [Vector3(0, 21.9, -.2), Vector3(L, 21.9, -.2), Vector3(L + m * 2.2, 25.7, -2.2), Vector3(k * 2.2, 25.7, -2.2), Vector3(L + m * 11.0, 26.1, -11.0), Vector3(k * 11.0, 26.1, -11.0), Vector3(L + m * 13.4, 21.9, -13.4), Vector3(k * 13.4, 21.9, -13.4)]
	b.quad(P[0], P[1], P[2], P[3], ZN.darkened(.12), "zinc")
	b.quad(P[3], P[2], P[4], P[5], ZN, "zinc")
	b.quad(P[6], P[7], P[5], P[4], ZN.darkened(.12), "zinc")
	b.quad(P[7], P[0], P[3], P[5], SAND.darkened(.1), "plaster")
	b.quad(P[1], P[6], P[4], P[2], SAND.darkened(.1), "plaster")
	# breite Gauben auf den Fluegeln
	for x in [6.4, 8.83, 11.3, 28.6, 31.07, 33.5]:
		var xx: float = x
		b.box(Vector3(xx + .3, 23.3, -1.35), Vector3(1.55, 1.7, 2.0), ZN, "zinc")
		b.box(Vector3(xx + .3, 24.22, -1.25), Vector3(1.85, .16, 2.3), ZN.lightened(.08), "zinc")
		O4.append(f * _at(Vector3(xx + .3, 23.25, -.35)))
	# Eckpavillons mit Haube, Aedikula und Fahne
	for x in [2.4, L - 2.4]:
		var xx: float = x
		var dx := 0.0
		if x < 5.0:
			dx = .45
		Fsh._loft(b, Vector3(xx + dx, 21.9, -1.45), [[1.8, 1.3, 0], [1.7, 1.2, 1.2], [1.25, 1.0, 3.0], [.75, .65, 3.9], [.85, .75, 4.0], [.75, .65, 4.5], [.35, .3, 5.0], [.22, .2, 5.9], [0, 0, 6.3]], ZN, "zinc")
		_aedikula(b, xx, 21.9, .25)
		O4.append(f * _at(Vector3(xx, 23.2, .42)))
		_flagge(b, xx + dx, 27.9, -1.45, 4.6)
	# Tuermchen ueber den Erkern, dazwischen die Kuppel mit Laterne
	for x in [15.38, 24.47]:
		var xx: float = x
		_aedikula(b, xx, 21.9, .30)
		O4.append(f * _at(Vector3(xx, 23.2, .47)))
		Fsh._loft(b, Vector3(xx, 21.9, -1.2), [[1.15, 1.1, 0], [1.05, 1.0, 3.2], [.8, .75, 4.0], [.55, .5, 4.4], [.60, .55, 4.55], [.42, .4, 5.6], [.52, .5, 5.7], [.18, .18, 6.4], [.24, .24, 6.6], [0, 0, 7.2]], ZN.lightened(.06), "zinc")
	var c := Vector3(20.6, 25.4, -3.9)
	b.box(c + Vector3(0, .35, 0), Vector3(7.2, 1.3, 5.6), ZN.darkened(.05), "zinc")
	var pr := []
	for i in 9:
		var t := PI / 2 * i / 8
		pr.append(Vector2(3.25 * cos(t) + .05, 1.0 + 3.0 * sin(t)))
	b.lathe(c, pr, ZN.lightened(.12), 24, "zinc", Basis.from_scale(Vector3(1.0, 1.0, .85)))
	for i in 4:
		var a := TAU * i / 4 + .0
		b.torus(c + Vector3(sin(a) * 2.75, 2.7, cos(a) * 2.35), .42, .09, ZN.lightened(.2), 14, "zinc", Basis(Vector3.UP, a) * Basis(Vector3.RIGHT, PI / 2 - .55))
	b.lathe(c + Vector3(0, 3.95, 0), [Vector2(1.0, 0), Vector2(1.0, .22), Vector2(.72, .3), Vector2(.68, 1.35), Vector2(.92, 1.45), Vector2(.85, 1.6), Vector2(.35, 2.1), Vector2(.12, 2.5), Vector2(.2, 2.7), Vector2(0, 2.9)], ZN.lightened(.1), 12, "zinc")
	_flagge(b, c.x, c.y + 6.6, c.z, 3.8)
static func _aedikula(b: MB, x: float, y: float, z: float) -> void:
	b.box(Vector3(x, y + 1.25, z - .55), Vector3(1.9, 2.5, 1.4), ZN, "zinc")
	for s in [-1.0, 1.0]:
		b.box(Vector3(x + s * .78, y + 1.2, z + .20), Vector3(.24, 2.2, .20), ZN.lightened(.1), "zinc")
		b.ball(Vector3(x + s * 1.05, y + .45, z), .30, ZN.lightened(.05), 8, "zinc", Vector3(.7, 1.2, .7))
	b.box(Vector3(x, y + 2.42, z + .05), Vector3(2.3, .18, .75), ZN.lightened(.12), "zinc")
	var o := b.xf
	b.xf = o * Transform3D(Basis(), Vector3(x, 0, 0))
	_giebel(b, 1.15, .62, y + 2.5, z - .6, z + .40, ZN.lightened(.08), "zinc")
	b.xf = o

# ---------------------------------------------------------------- Stahlbad
static func _stahlbad(n: Node3D) -> void:
	var y0 := 160.15
	var c := Color(.82, .755, .69)
	var c2 := Color(.88, .83, .77)
	var f := _frame(SBP[0], SBP[1], y0)
	var L := 16.6
	var b := MB.new()
	_prism(b, SBP, 159.4, y0 + 16.6, c, "stone", 0)
	b.xf = f
	var A1 := []
	var A2 := []
	var A3 := []
	var ho := []
	for i in 4:
		var x := 2.4 + i * 3.75
		for q in [[6.9, 1.05, A1], [10.7, 1.2, A2], [14.45, .85, A3]]:
			var yy: float = q[0]
			var hy: float = q[1]
			var li: Array = q[2]
			ho.append([x - .6, x + .6, yy - hy, yy + hy])
			li.append(f * _at(Vector3(x, yy, 0)))
		# halb geschlossene Rolllaeden wie auf den Fotos
		if i % 2 == 0:
			b.box(Vector3(x, 14.85, -.16), Vector3(1.15, .9, .04), Color(.86, .86, .84))
			b.box(Vector3(x, 11.4, -.16), Vector3(1.15, 1.0, .04), Color(.86, .86, .84))
		if i < 3:
			# Stuckrelief zwischen den Fenstern
			var r := Vector3(x + 1.87, 10.8, .02)
			b.ball(r, .42, c2, 10, "plaster", Vector3(1, 1.25, .3))
			b.ball(r + Vector3(0, -.75, 0), .26, c2, 8, "plaster", Vector3(1.4, 1, .4))
			b.torus(r + Vector3(0, .15, .06), .46, .07, c2, 10, "plaster", Basis(Vector3.RIGHT, PI / 2))
			for s in [-1.0, 1.0]:
				b.ball(r + Vector3(s * .42, .62, .03), .17, c2, 8, "plaster", Vector3(1, 1, .5))
	Furn.wall(b, 0, L, -.8, 16.2, 0, 1.0, ho, c, "stone")
	for q in [[4.6, .25, .22], [8.55, .18, .14], [8.95, .22, .26], [12.75, .22, .24], [15.95, .25, .22], [16.2, .3, .45]]:
		var y: float = q[0]
		var hh: float = q[1]
		var d: float = q[2]
		b.box(Vector3(L * .5, y + hh * .5, (d - .3) * .5), Vector3(L + .1, hh, d + .3), c2, "plaster", "b")
	for i in 46:
		b.box(Vector3(.2 + i * .36, 8.82, .10), Vector3(.18, .18, .2), c2, "plaster", "bt")
	_veranda(b)
	b.xf = Transform3D()
	# weit ausladendes flaches Dach
	var o := _off(_ori(SBP), .85)
	_top(b, o, y0 + 16.78, Color(.30, .22, .18), "zinc")
	_prism(b, o, y0 + 16.55, y0 + 16.78, Color(.34, .25, .20), "wood")
	var q2 := PackedVector2Array(o)
	var ix := Geometry2D.triangulate_polygon(q2)
	for i in range(0, ix.size(), 3):
		var u := _v(q2[ix[i]], y0 + 16.55)
		var v := _v(q2[ix[i + 1]], y0 + 16.55)
		var w := _v(q2[ix[i + 2]], y0 + 16.55)
		if (v - u).cross(w - u).y > 0.0:
			b.tri(u, w, v, Color(.45, .33, .25), "wood")
		else:
			b.tri(u, v, w, Color(.45, .33, .25), "wood")
	b.xf = f
	b.box(Vector3(6.0, 18.0, -6.5), Vector3(5.0, 2.4, 3.4), Color(.20, .25, .22), "metal")
	b.box(Vector3(5.0, 19.1, -6.0), Vector3(1.6, 2.6, 1.6), Color(.24, .29, .26), "metal")
	b.xf = Transform3D()
	# Rundturm an der Ecke
	var t := Vector3(125.5, y0, -4.7)
	b.lathe(t, [Vector2(4.02, -.8), Vector2(4.02, 4.55), Vector2(4.20, 4.6), Vector2(4.20, 4.85), Vector2(3.98, 4.9), Vector2(3.98, 8.6), Vector2(4.22, 8.7), Vector2(4.22, 8.95), Vector2(3.96, 9.0), Vector2(3.96, 12.2), Vector2(4.10, 12.3), Vector2(4.42, 12.7), Vector2(4.42, 12.95), Vector2(4.0, 13.0), Vector2(0, 13.05)], c, 36, "plaster")
	b.lathe(t, [Vector2(4.05, 13.75), Vector2(4.2, 13.8), Vector2(4.2, 13.95), Vector2(3.9, 13.95), Vector2(3.9, 13.75)], c2, 36, "plaster")
	b.lathe(t, [Vector2(4.0, 8.78), Vector2(5.0, 8.82), Vector2(5.0, 9.0), Vector2(4.0, 9.02)], c2, 36, "plaster")
	var bp := []
	for i in 40:
		var a := TAU * i / 40
		bp.append(_at(t + Vector3(cos(a) * 4.05, 13.0, sin(a) * 4.05)))
	for i in 34:
		var a := -.9 + i * .085
		var e := a + .085
		var p := t + Vector3(cos(a) * 4.92, 9.0, sin(a) * 4.92)
		var q := t + Vector3(cos(e) * 4.92, 9.0, sin(e) * 4.92)
		b.rod(p, p + Vector3(0, .95, 0), .014, IR, 4, "metal")
		b.rod(p + Vector3(0, .95, 0), q + Vector3(0, .95, 0), .025, IR, 4, "metal")
		b.rod(p + Vector3(0, .12, 0), q + Vector3(0, .12, 0), .015, IR, 4, "metal")
	_fin(n, b, true, 600.0)
	var bl := MB.new()
	bl.lathe(Vector3.ZERO, [Vector2(.08, 0), Vector2(.06, .1), Vector2(.13, .35), Vector2(.05, .62), Vector2(.09, .75)], c2, 7, "plaster")
	_mm(n, bl.mesh(), bp, 140.0, [], false)
	var T1 := []
	var T2 := []
	for a in [-.55, .35, 1.25, 2.1]:
		var aa: float = a
		var r := Transform3D(Basis(Vector3.UP, PI / 2 - aa), t + Vector3(cos(aa) * 3.93, 0, sin(aa) * 3.93))
		T1.append(r * _at(Vector3(0, 6.75, .1)))
		T2.append(r * _at(Vector3(0, 10.55, .1)))
		T1.append(r * _at(Vector3(0, 2.6, .12)))
	_mm(n, _win(.6, 1.05, 2, .22, c2), A1, 300.0)
	_mm(n, _win(.6, 1.2, 1, .22, c2), A2, 300.0)
	_mm(n, _win(.6, .85, 0, .22, c2), A3, 300.0)
	_mm(n, _win(.62, 1.1, 2, -.02, c2), T1, 300.0)
	_mm(n, _win(.62, 1.2, 0, -.02, c2), T2, 300.0)
	var sf := Transform3D(Basis(Vector3.UP, PI / 2 - .8), t + Vector3(cos(.8) * 4.3, 0, sin(.8) * 4.3))
	var lb := Sites.sign_(n, sf * Vector3(0, 4.35, .05), "Restaurant Stahlbad", .5, Color(.90, .92, .30), PI / 2 - .8, true, 600)
	lb.visibility_range_end = 140
	Sites.lamp(n, f * Vector3(8, 2.9, 3), 1.3, 9.0, Color(1, .85, .62))
	# beschnittene Buchskugeln im Vorgarten
	var bs := []
	for i in 9:
		var p := f * Vector3(1.0 + i * 1.8, 0, 7.0 + .5 * (i % 2))
		bs.append(Transform3D(Basis(Vector3.UP, i * 1.3) * Basis.from_scale(Vector3(.62, .62, .62)), Vector3(p.x, H(p.x, p.z), p.z)))
	var bush: ArrayMesh = G.world.flora.kinds[3]
	_mm(n, bush, bs, 160.0)
## Glasveranda mit geschwungenem Kupferdach, Achsen wie die Fassade
static func _veranda(b: MB) -> void:
	var cu := Color(.42, .67, .62)
	var x0 := 1.6
	var x1 := 15.6
	var pr := []
	for i in 7:
		var t := i / 6.0
		pr.append(Vector2(5.7 - 5.2 * (1.0 - cos(t * PI / 2)) - .3 * t, 2.65 + 1.85 * sin(t * PI / 2)))
	for i in 6:
		var a: Vector2 = pr[i]
		var e: Vector2 = pr[i + 1]
		var ia := i * .28
		var ie := (i + 1) * .28
		b.quad(Vector3(x0 + ia, a.y, a.x), Vector3(x1 - ia, a.y, a.x), Vector3(x1 - ie, e.y, e.x), Vector3(x0 + ie, e.y, e.x), cu, "zinc")
		b.quad(Vector3(x1 - ia, a.y, a.x), Vector3(x1 - ia, a.y, .1), Vector3(x1 - ie, e.y, .1), Vector3(x1 - ie, e.y, e.x), cu.darkened(.08), "zinc")
		b.quad(Vector3(x0 + ia, a.y, .1), Vector3(x0 + ia, a.y, a.x), Vector3(x0 + ie, e.y, e.x), Vector3(x0 + ie, e.y, .1), cu.darkened(.08), "zinc")
		for k in 14:
			var x := x0 + .7 + k * .97
			b.rod(Vector3(x, a.y + .02, a.x), Vector3(x, e.y + .02, e.x), .025, cu.lightened(.12), 4, "zinc")
	b.box(Vector3((x0 + x1) * .5, 2.6, 5.62), Vector3(x1 - x0 + .2, .16, .12), cu.darkened(.2), "zinc")
	for i in 9:
		var x := x0 + .2 + (x1 - x0 - .4) * i / 8.0
		b.rod(Vector3(x, -.4, 5.3), Vector3(x, 2.6, 5.3), .055, cu.darkened(.15), 8, "metal")
		if i < 8:
			var w := (x1 - x0 - .4) / 8.0
			b.box(Vector3(x + w * .5, .35, 5.3), Vector3(w, .9, .06), Color(.24, .33, .30), "metal")
			b.box(Vector3(x + w * .5, 1.65, 5.3), Vector3(w, 1.75, .015), Color(.72, .82, .80), "glass")
	for s in [x0 + .2, x1 - .2]:
		var xx: float = s
		b.box(Vector3(xx, .35, 2.7), Vector3(.06, .9, 5.2), Color(.24, .33, .30), "metal")
		b.box(Vector3(xx, 1.65, 2.7), Vector3(.015, 1.75, 5.2), Color(.72, .82, .80), "glass")
	b.box(Vector3((x0 + x1) * .5, .12, 2.7), Vector3(x1 - x0 - .4, .20, 5.2), Color(.45, .33, .24), "wood")
	for i in 5:
		var o := b.xf
		b.xf = o * Transform3D(Basis(), Vector3(x0 + 1.6 + i * 2.7, .22, 3.4))
		b.cyl(Vector3(0, .70, 0), .5, .04, Furn.WH, 14)
		b.cyl(Vector3.ZERO, .05, .7, Furn.DK, 6, "metal")
		for s in [-1.0, 1.0]:
			b.xf = o * Transform3D(Basis(Vector3.UP, -s * PI / 2), Vector3(x0 + 1.6 + i * 2.7 + s * .8, .22, 3.4))
			Furn.chair(b)
		b.xf = o

# ---------------------------------------------------------------- Kongresshaus
static func _kongress(n: Node3D) -> void:
	var y0 := 162.05
	var f := _frame(KGP[0], KGP[1], y0)
	var L := 46.95
	var wp := Color(.87, .88, .88)
	var gr := Color(.70, .665, .61)
	var fu := Color(.52, .53, .54)
	var b := MB.new()
	_prism(b, KGP, 158.2, y0 + 16.6, wp, "std", 0)
	_top(b, KGP, y0 + 16.3, Color(.40, .41, .42), "zinc")
	b.xf = f
	# Pfeiler links: unten Sandsteinplatten mit Schriftzug, oben weisse Paneele
	b.box(Vector3(3.65, 1.7, -1.5), Vector3(7.3, 3.8, 3.0), gr, "stone", "b")
	b.box(Vector3(3.65, 10.15, -1.5), Vector3(7.3, 12.9, 3.0), wp, "std", "bt")
	b.box(Vector3(3.65, 3.65, -1.5), Vector3(7.24, .10, 2.94), Color(.25, .25, .26))
	_fugen(b, .02, 7.28, 3.72, 16.58, .006, 4, 9, fu)
	b.xf = f * Transform3D(Basis(Vector3.UP, PI / 2), Vector3(7.3, 0, 0))
	_fugen(b, .02, 2.98, 3.72, 14.9, .006, 2, 8, fu)
	b.xf = f
	# umlaufender Rahmen: oberes Band, Untersicht, Bruestungsband, schmale rechte Wange
	var xa := 7.3
	var xe := L
	var xm := (xa + xe) * .5
	b.box(Vector3(xm, 15.75, -1.4), Vector3(xe - xa, 1.7, 2.8), wp, "std", "bd")
	b.quad(Vector3(xa, 14.35, -2.7), Vector3(xe, 14.35, -2.7), Vector3(xe, 14.9, 0), Vector3(xa, 14.9, 0), Color(.60, .61, .62))
	_fugen(b, xa, xe, 14.9, 16.6, .006, 21, 1, fu)
	b.box(Vector3(xm, 4.6, -1.4), Vector3(xe - xa, 1.4, 2.8), wp, "std", "b")
	_fugen(b, xa, xe, 3.9, 5.3, .006, 21, 1, fu)
	b.box(Vector3(xe - .5, 8.0, -1.4), Vector3(1.0, 17.2, 2.8), wp, "std", "bt")
	# Dachrand
	b.box(Vector3(L * .5, 16.66, -.35), Vector3(L + .1, .12, .8), Color(.72, .73, .74), "metal")
	# Glasfront: zwei Reihen oben, Eingang darunter zurueckgesetzt
	var g := MB.new()
	g.xf = f
	g.quad(Vector3(xa, 5.3, -2.6), Vector3(xe - 1.0, 5.3, -2.6), Vector3(xe - 1.0, 14.6, -2.6), Vector3(xa, 14.6, -2.6), Color(.62, .74, .80), "glass")
	g.quad(Vector3(xa, 0, -3.1), Vector3(xe - 1.0, 0, -3.1), Vector3(xe - 1.0, 3.95, -3.1), Vector3(xa, 3.95, -3.1), Color(.62, .74, .78), "glass")
	var fr := Color(.30, .32, .34)
	for i in 20:
		var x := xa + (xe - 1.0 - xa) * i / 19.0
		g.box(Vector3(x, 9.9, -2.58), Vector3(.06, 9.3, .14), fr, "metal", "btd")
		g.box(Vector3(x, 1.95, -3.08), Vector3(.06, 3.95, .14), fr, "metal", "btd")
	for y in [5.34, 8.95, 9.10, 14.5]:
		var yy: float = y
		g.box(Vector3((xa + xe - 1.0) * .5, yy, -2.57), Vector3(xe - 1.0 - xa, .07, .13), fr, "metal", "blr")
	g.box(Vector3((xa + xe - 1.0) * .5, 2.75, -3.07), Vector3(xe - 1.0 - xa, .06, .13), fr, "metal", "blr")
	# zwei goldene Portalrahmen
	for x in [13.7, 19.7]:
		var xx: float = x
		var go := Color(.76, .57, .30)
		for s in [-1.0, 1.0]:
			g.box(Vector3(xx + s * 1.95, 1.45, -2.45), Vector3(.42, 2.9, 1.5), go, "wood")
		g.box(Vector3(xx, 2.98, -2.45), Vector3(4.32, .36, 1.5), go, "wood")
		g.box(Vector3(xx, 1.4, -2.9), Vector3(3.5, 2.8, .03), Color(.6, .72, .74), "glass")
		for s in [-.9, 0.0, .9]:
			g.box(Vector3(xx + s, 1.4, -2.86), Vector3(.07, 2.8, .08), go, "wood")
			g.rod(Vector3(xx + s + .12, .7, -2.78), Vector3(xx + s + .12, 1.7, -2.78), .018, Color(.75, .75, .76), 6, "chrome")
	# Foyer dahinter
	var wo := Color(.62, .47, .31)
	b.box(Vector3(xm, .04, -7.0), Vector3(xe - xa, .26, 8.6), Color(.56, .52, .47), "floor")
	b.quad(Vector3(xa, 0, -11.2), Vector3(xe, 0, -11.2), Vector3(xe, 14.9, -11.2), Vector3(xa, 14.9, -11.2), wo, "wood")
	b.box(Vector3(xe - .2, 7.3, -7.0), Vector3(.3, 15.0, 8.7), Color(.86, .85, .82), "plaster")
	b.box(Vector3(xa - .1, 7.3, -7.0), Vector3(.3, 15.0, 8.7), Color(.86, .85, .82), "plaster")
	b.box(Vector3(xm, 4.4, -7.0), Vector3(xe - xa, .5, 8.6), Color(.86, .85, .82), "plaster")
	b.box(Vector3(xm, 9.0, -8.6), Vector3(xe - xa, .4, 5.2), Color(.86, .85, .82), "plaster")
	b.box(Vector3(xm, 14.8, -7.0), Vector3(xe - xa, .2, 8.6), Color(.80, .80, .79), "plaster")
	b.box(Vector3(xm, 9.75, -6.05), Vector3(xe - xa, 1.0, .03), Color(.7, .8, .8), "glass")
	for i in 7:
		var x := xa + 2.6 + i * 5.7
		b.cyl(Vector3(x, 0, -4.6), .24, 14.8, Color(.88, .88, .86), 12)
		for k in 2:
			b.box(Vector3(x + 2.8, 4.13, -4.6 - k * 3.4), Vector3(2.4, .04, .28), Color(1, .95, .86), "emit3")
			b.box(Vector3(x + 2.8, 14.68, -4.6 - k * 3.4), Vector3(2.4, .04, .28), Color(1, .95, .86), "emit3")
		b.box(Vector3(x + 2.8, 8.78, -8.0), Vector3(2.4, .04, .28), Color(1, .95, .86), "emit3")
	# Treppe im Foyer
	for i in 16:
		b.box(Vector3(29.0 + i * .34, .14 + i * .28, -9.4), Vector3(.36, .28, 2.2), Color(.70, .67, .62), "stone")
	b.box(Vector3(24.0, .55, -9.6), Vector3(5.0, 1.1, .8), wo.darkened(.25), "wood")
	# glaeserne Fuge zum Altbau, Fahnen
	g.quad(Vector3(-3.0, 0, -1.8), Vector3(0, 0, -1.8), Vector3(0, 13.2, -1.8), Vector3(-3.0, 13.2, -1.8), Color(.5, .66, .68), "glass")
	for y in [.1, 3.3, 6.6, 9.9, 13.1]:
		var yy: float = y
		g.box(Vector3(-1.5, yy, -1.78), Vector3(3.0, .08, .1), fr, "metal")
	for x in [-2.2, -.9, .6]:
		var xx: float = x
		g.rod(Vector3(xx, -.2, 2.2), Vector3(xx, 8.4, 2.2), .06, Color(.9, .9, .9), 8, "metal", .04)
		g.quad(Vector3(xx + .06, 3.4, 2.2), Vector3(xx + 1.0, 3.3, 2.3), Vector3(xx + 1.0, 8.1, 2.3), Vector3(xx + .06, 8.2, 2.2), Color(.11, .14, .36), "two")
	# Seiten: Paneelfugen und Fensterbaender
	b.xf = Transform3D()
	for q in [[1, 7], [2, 7], [3, 4], [4, 6], [7, 6], [8, 7], [9, 5]]:
		var i: int = q[0]
		var k: int = q[1]
		var a: Vector2 = KGP[i]
		var c: Vector2 = KGP[i + 1]
		var w := a.distance_to(c)
		b.xf = _frame(a, c, y0)
		_fugen(b, 0, w, 0, 16.6, .02, k, 9, fu)
		if w > 8.0:
			for y in [1.9, 6.6, 11.4]:
				var yy: float = y
				b.box(Vector3(w * .5, yy + .9, .02), Vector3(w - 2.4, 2.4, .06), DG, "dglass", "b")
				for m in k * 2:
					b.box(Vector3(1.2 + (w - 2.4) * m / (k * 2.0), yy + .9, .05), Vector3(.06, 2.4, .08), fr, "metal", "b")
	# Technik auf dem Dach
	b.xf = f
	b.box(Vector3(30, 17.5, -22), Vector3(12, 2.4, 7), Color(.62, .64, .65), "metal")
	b.box(Vector3(14, 17.2, -28), Vector3(7, 1.8, 5), Color(.58, .60, .61), "metal")
	b.xf = Transform3D()
	_altbau(b, n, y0)
	_fin(n, b, true, 700.0)
	_fin(n, g, true, 500.0)
	_sg(n, f, Vector3(3.3, 2.85, .03), "KONGRESSHAUS", .62, Color(.82, .67, .36), 500)
	for x in [-2.2, -.9, .6]:
		var xx: float = x
		var l := _sg(n, f, Vector3(xx + .55, 5.7, 2.32), "BADEN-BADEN", .42, Color(.86, .88, .95), 500)
		l.rotation.z = PI / 2
	for x in [14.0, 26.0, 38.0]:
		var xx: float = x
		Sites.lamp(n, f * Vector3(xx, 3.4, -5.5), 1.6, 12.0, Color(1, .90, .72))
		Sites.lamp(n, f * Vector3(xx, 11.5, -5.0), 1.3, 12.0, Color(1, .92, .78))
## Altbau neben dem Neubau: roter Sandsteinsockel, helle Fassade, Mansarddach
static func _altbau(b: MB, n: Node3D, y0: float) -> void:
	var p := _ori(KOLD)
	var c := Color(.87, .85, .79)
	var st := Color(.60, .58, .53)
	_prism(b, p, 160.5, y0 + 4.2, Color(.63, .39, .33), "stone")
	_prism(b, p, y0 + 4.2, y0 + 12.4, c, "plaster")
	for q in [[4.1, .3, .16], [8.2, .18, .10], [12.1, .4, .45]]:
		var y: float = q[0]
		var h: float = q[1]
		var d: float = q[2]
		var o := _off(p, d)
		_prism(b, o, y0 + y, y0 + y + h, st.lightened(.25), "plaster")
		_top(b, o, y0 + y + h, st.lightened(.25), "plaster")
	var i2 := _off(p, -2.1)
	_skirt(b, _off(p, .2), i2, y0 + 12.5, y0 + 17.2, Color(.23, .19, .19), "zinc")
	_top(b, i2, y0 + 17.2, Color(.30, .28, .28), "zinc")
	var e0 := []
	var e1 := []
	var e2 := []
	var e3 := []
	for i in p.size():
		var a: Vector2 = p[i]
		var d: Vector2 = p[(i + 1) % p.size()]
		var w := a.distance_to(d)
		if w < 2.9 or (a.x < 181.5 and d.x < 181.5):
			continue
		var f := _frame(a, d, y0)
		var k := maxi(1, int(w / 2.7))
		for j in k:
			var x := w * (j + .5) / k
			e0.append(f * _at(Vector3(x, 2.2, 0)))
			e1.append(f * _at(Vector3(x, 6.25, 0)))
			e2.append(f * _at(Vector3(x, 10.2, 0)))
			if j % 2 == 0 and k > 1:
				e3.append(f * _at(Vector3(x, 14.3, -.35)))
				b.xf = f
				b.box(Vector3(x, 14.3, -1.3), Vector3(1.5, 2.0, 1.85), Color(.27, .23, .23), "zinc")
				b.xf = f * _at(Vector3(x, 0, 0))
				_giebel(b, .95, .6, 15.3, -2.2, -.2, Color(.27, .23, .23), "zinc")
				b.xf = Transform3D()
	_mm(n, _win(.55, 1.05, 0, -.02, st.lightened(.2)), e0, 300.0)
	_mm(n, _win(.55, 1.2, 2, -.02, st.lightened(.2)), e1, 300.0)
	_mm(n, _win(.55, 1.05, 0, -.02, st.lightened(.2)), e2, 300.0)
	_mm(n, _win(.45, .75, 0, -.02, st.lightened(.2)), e3, 300.0)

# ---------------------------------------------------------------- KVV-Pavillon: roter Klinker, braunes Flachdach
static func _kvv(n: Node3D) -> void:
	var p := _ori([Vector2(197.11, 126.68), Vector2(200.3, 124.99), Vector2(202.57, 129.26), Vector2(204.59, 129.81), Vector2(203.31, 133.57), Vector2(202.05, 136.83), Vector2(197.36, 135.28), Vector2(193.5, 136.47), Vector2(190.23, 130.38), Vector2(191.55, 129.62), Vector2(192.66, 125.33)])
	var b := MB.new()
	var y0 := 161.65
	var br := Color(.60, .27, .19)
	var da := Color(.27, .18, .14)
	_prism(b, p, 160.6, y0 + 2.75, br, "brick")
	var o := _off(p, .38)
	_prism(b, o, y0 + 2.7, y0 + 3.25, da, "zinc")
	_top(b, o, y0 + 3.25, da.lightened(.08), "zinc")
	var u := PackedVector2Array(o)
	var ix := Geometry2D.triangulate_polygon(u)
	for i in range(0, ix.size(), 3):
		var q := _v(u[ix[i]], y0 + 2.7)
		var r := _v(u[ix[i + 1]], y0 + 2.7)
		var s := _v(u[ix[i + 2]], y0 + 2.7)
		if (r - q).cross(s - q).y > 0.0:
			b.tri(q, s, r, Color(.55, .52, .48))
		else:
			b.tri(q, r, s, Color(.55, .52, .48))
	for i in p.size():
		var a: Vector2 = p[i]
		var c: Vector2 = p[(i + 1) % p.size()]
		var w := a.distance_to(c)
		if w < 3.4:
			continue
		b.xf = _frame(a, c, y0)
		b.box(Vector3(w * .5, 1.45, .01), Vector3(w * .62, 2.1, .06), DG, "dglass", "b")
		for k in 4:
			b.box(Vector3(w * .5 + w * .62 * (k / 3.0 - .5), 1.45, .04), Vector3(.07, 2.1, .08), da, "metal", "b")
		b.box(Vector3(w * .5, 2.5, .04), Vector3(w * .62 + .07, .07, .08), da, "metal", "b")
		b.box(Vector3(w * .5, .4, .04), Vector3(w * .62 + .07, .07, .08), da, "metal", "b")
		if w > 4.5:
			_sg(n, b.xf, Vector3(w * .5, 2.98, .42), "KVV  KUNDENZENTRUM", .26, Color(.95, .94, .9), 700)
	b.xf = Transform3D()
	_fin(n, b, true, 400.0)
